public with sharing class AccountContactController {
    
    @AuraEnabled(cacheable=true)
    public static List<Contact> getAccountContacts(Id accountId) {
        try {
            return [
                SELECT Id, Name, Title, Phone, Email, AccountId
                FROM Contact
                WHERE AccountId = :accountId
                ORDER BY Name
            ];
        } catch (Exception e) {
            throw new AuraHandledException('Error retrieving contacts: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static String updateContacts(List<Contact> contacts) {
        try {
            if (contacts == null || contacts.isEmpty()) {
                return 'No contacts to update';
            }
            
            update contacts;
            return 'Contacts updated successfully';
        } catch (DmlException e) {
            throw new AuraHandledException('Error updating contacts: ' + e.getMessage());
        } catch (Exception e) {
            throw new AuraHandledException('Unexpected error: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static List<Contact> searchAccountContacts(Id accountId, String searchTerm) {
        try {
            String searchQuery = '%' + String.escapeSingleQuotes(searchTerm) + '%';
            
            if (String.isBlank(searchTerm)) {
                return getAccountContacts(accountId);
            }
            
            return [
                SELECT Id, Name, Title, Phone, Email, AccountId
                FROM Contact
                WHERE AccountId = :accountId
                AND (Name LIKE :searchQuery 
                    OR Email LIKE :searchQuery 
                    OR Phone LIKE :searchQuery)
                ORDER BY Name
            ];
        } catch (Exception e) {
            throw new AuraHandledException('Error searching contacts: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static String deleteContact(Id contactId) {
        try {
            List<Contact> contactToDelete = [
                SELECT Id, AccountId 
                FROM Contact 
                WHERE Id = :contactId
                LIMIT 1
            ];
            
            if (contactToDelete.isEmpty()) {
                throw new AuraHandledException('Contact not found');
            }
            
            delete contactToDelete;
            return 'Contact deleted successfully';
        } catch (DmlException e) {
            throw new AuraHandledException('Error deleting contact: ' + e.getMessage());
        } catch (Exception e) {
            throw new AuraHandledException('Unexpected error: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static String updateSingleContact(Contact contact) {
        try {
            if (contact == null) {
                throw new AuraHandledException('No contact provided for update');
            }
            
            if (String.isBlank(contact.LastName)) {
                throw new AuraHandledException('Last Name is required');
            }
            
            if (!String.isBlank(contact.Email)) {
                Pattern emailPattern = Pattern.compile('^[\\w\\.\\-]+@[\\w\\-]+(\\.[\\w\\-]+)+$');
                if (!emailPattern.matcher(contact.Email).matches()) {
                    throw new AuraHandledException('Invalid email format');
                }
            }
            
            update contact;
            return 'Contact updated successfully';
        } catch (DmlException e) {
            throw new AuraHandledException('Error updating contact: ' + e.getMessage());
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
}