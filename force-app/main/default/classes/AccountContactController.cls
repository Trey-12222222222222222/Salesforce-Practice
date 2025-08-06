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
}