@isTest
public class AccountContactControllerTest {
    
    @testSetup
    static void setupTestData() {
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;
        
        List<Contact> testContacts = new List<Contact>();
        for(Integer i = 1; i <= 3; i++) {
            testContacts.add(new Contact(
                FirstName = 'Test',
                LastName = 'Contact ' + i,
                AccountId = testAccount.Id,
                Phone = '555-000-000' + i,
                Email = 'test' + i + '@example.com'
            ));
        }
        insert testContacts;
    }
    
    @isTest
    static void testGetAccountContacts() {
        Account testAccount = [SELECT Id FROM Account LIMIT 1];
        
        Test.startTest();
        List<Contact> result = AccountContactController.getAccountContacts(testAccount.Id);
        Test.stopTest();
        
        System.assertEquals(3, result.size(), 'Should return 3 contacts');
        System.assertNotEquals(null, result[0].Name, 'First contact Name should be populated');
        System.assertEquals('Test Contact 1', result[0].Name, 'First contact should be Test Contact 1');
    }
    
    @isTest
    static void testUpdateContacts() {
        List<Contact> testContacts = [SELECT Id, Phone, Email FROM Contact];
        
        for(Contact c : testContacts) {
            c.Phone = '555-999-999' + c.Id.toString().substring(15, 16);
            c.Email = 'updated' + c.Id.toString().substring(15, 16) + '@example.com';
        }
        
        Test.startTest();
        String result = AccountContactController.updateContacts(testContacts);
        Test.stopTest();
        
        System.assertEquals('Contacts updated successfully', result, 'Should return success message');
        
        List<Contact> updatedContacts = [SELECT Id, Phone, Email FROM Contact];
        for(Contact c : updatedContacts) {
            System.assert(c.Phone.startsWith('555-999-999'), 'Phone should be updated');
            System.assert(c.Email.startsWith('updated'), 'Email should be updated');
        }
    }
    
    @isTest
    static void testUpdateContactsError() {
        // Get an existing contact and set an email that's too long to force an error
        Contact existingContact = [SELECT Id, Email FROM Contact LIMIT 1];
        // Create a string longer than 80 characters (email field limit)
        existingContact.Email = 'verylongemailaddressthatwillexceedthemaximumlengthallowedforemailfield@verylongdomainnamethatwillcauseanerror.com';
        
        Test.startTest();
        try {
            String result = AccountContactController.updateContacts(new List<Contact>{existingContact});
            System.assert(false, 'Should have thrown an exception');
        } catch (AuraHandledException e) {
            System.assertNotEquals(null, e.getMessage(), 'Error message should not be null');
            System.assert(e.getMessage().length() > 0, 'Error message should not be empty');
        }
        Test.stopTest();
    }
    
    @isTest
    static void testGetAccountContactsError() {
        Id invalidAccountId = '001000000000000AAA';
        
        Test.startTest();
        try {
            List<Contact> result = AccountContactController.getAccountContacts(invalidAccountId);
        } catch (AuraHandledException e) {
            System.assertNotEquals(null, e.getMessage(), 'Error message should not be null');
            System.assert(e.getMessage().contains('Error retrieving contacts'), 'Error message should contain expected text');
        }
        Test.stopTest();
    }
    
    @isTest
    static void testUpdateContactsEmptyList() {
        Test.startTest();
        String result = AccountContactController.updateContacts(new List<Contact>());
        Test.stopTest();
        
        System.assertEquals('No contacts to update', result, 'Should return appropriate message for empty list');
    }
    
    @isTest
    static void testUpdateContactsNullList() {
        Test.startTest();
        String result = AccountContactController.updateContacts(null);
        Test.stopTest();
        
        System.assertEquals('No contacts to update', result, 'Should return appropriate message for null list');
    }
    
    @isTest
    static void testSearchAccountContacts() {
        Account testAccount = [SELECT Id FROM Account LIMIT 1];
        
        Test.startTest();
        // Test with valid search term
        List<Contact> result1 = AccountContactController.searchAccountContacts(testAccount.Id, 'Contact 1');
        System.assertEquals(1, result1.size(), 'Should find 1 contact matching "Contact 1"');
        System.assertEquals('Test Contact 1', result1[0].Name, 'Should find the correct contact');
        
        // Test with email search
        List<Contact> result2 = AccountContactController.searchAccountContacts(testAccount.Id, 'test2@');
        System.assertEquals(1, result2.size(), 'Should find 1 contact matching email');
        
        // Test with phone search
        List<Contact> result3 = AccountContactController.searchAccountContacts(testAccount.Id, '555-000-0002');
        System.assertEquals(1, result3.size(), 'Should find 1 contact matching phone');
        
        // Test with no results
        List<Contact> result4 = AccountContactController.searchAccountContacts(testAccount.Id, 'NonExistent');
        System.assertEquals(0, result4.size(), 'Should find no contacts');
        
        // Test with empty search term
        List<Contact> result5 = AccountContactController.searchAccountContacts(testAccount.Id, '');
        System.assertEquals(3, result5.size(), 'Should return all contacts when search is empty');
        
        // Test with null search term
        List<Contact> result6 = AccountContactController.searchAccountContacts(testAccount.Id, null);
        System.assertEquals(3, result6.size(), 'Should return all contacts when search is null');
        Test.stopTest();
    }
    
    @isTest
    static void testDeleteContact() {
        Contact testContact = [SELECT Id FROM Contact LIMIT 1];
        
        Test.startTest();
        String result = AccountContactController.deleteContact(testContact.Id);
        Test.stopTest();
        
        System.assertEquals('Contact deleted successfully', result, 'Should return success message');
        
        List<Contact> remainingContacts = [SELECT Id FROM Contact];
        System.assertEquals(2, remainingContacts.size(), 'Should have 2 contacts remaining');
    }
    
    @isTest
    static void testDeleteContactNotFound() {
        Id nonExistentId = '003000000000000AAA';
        
        Test.startTest();
        try {
            String result = AccountContactController.deleteContact(nonExistentId);
            System.assert(false, 'Should have thrown an exception');
        } catch (AuraHandledException e) {
            System.assertEquals('Contact not found', e.getMessage(), 'Should return contact not found error');
        }
        Test.stopTest();
    }
    
    @isTest
    static void testUpdateSingleContact() {
        Contact testContact = [SELECT Id, FirstName, LastName, Email, Phone FROM Contact LIMIT 1];
        testContact.FirstName = 'Updated';
        testContact.Email = 'updated@example.com';
        testContact.Phone = '555-111-1111';
        
        Test.startTest();
        String result = AccountContactController.updateSingleContact(testContact);
        Test.stopTest();
        
        System.assertEquals('Contact updated successfully', result, 'Should return success message');
        
        Contact updatedContact = [SELECT Id, FirstName, Email, Phone FROM Contact WHERE Id = :testContact.Id];
        System.assertEquals('Updated', updatedContact.FirstName, 'FirstName should be updated');
        System.assertEquals('updated@example.com', updatedContact.Email, 'Email should be updated');
        System.assertEquals('555-111-1111', updatedContact.Phone, 'Phone should be updated');
    }
    
    @isTest
    static void testValidationErrors() {
        Contact testContact = [SELECT Id, FirstName, LastName FROM Contact LIMIT 1];
        
        Test.startTest();
        // Test null contact
        try {
            String result1 = AccountContactController.updateSingleContact(null);
            System.assert(false, 'Should have thrown an exception for null contact');
        } catch (AuraHandledException e) {
            System.assertEquals('No contact provided for update', e.getMessage(), 'Should return appropriate error');
        }
        
        // Test empty LastName
        testContact.LastName = '';
        try {
            String result2 = AccountContactController.updateSingleContact(testContact);
            System.assert(false, 'Should have thrown an exception for empty LastName');
        } catch (AuraHandledException e) {
            System.assertEquals('Last Name is required', e.getMessage(), 'Should return LastName required error');
        }
        
        // Test invalid email format
        testContact.LastName = 'Contact 1';
        testContact.Email = 'invalid-email';
        try {
            String result3 = AccountContactController.updateSingleContact(testContact);
            System.assert(false, 'Should have thrown an exception for invalid email');
        } catch (AuraHandledException e) {
            System.assertEquals('Invalid email format', e.getMessage(), 'Should return email format error');
        }
        Test.stopTest();
    }
}