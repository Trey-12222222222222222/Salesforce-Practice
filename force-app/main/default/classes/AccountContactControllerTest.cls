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
}