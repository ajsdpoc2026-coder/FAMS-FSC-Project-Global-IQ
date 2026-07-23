@isTest
private class one {

    // 1. Cover happy path where ContactId is set and records exist
    @isTest
    static void testGetMyApplicants_Success() {
        // Create a Contact for the user
        Contact con = new Contact(FirstName = 'Test', LastName = 'User');
        insert con;

        // Query a Customer Community/Portal profile so ContactId can be set
        Profile p = [
            SELECT Id 
            FROM Profile 
            WHERE UserType IN ('PowerCustomerSuccess', 'CSPLiteUser', 'CustomerSuccess', 'PowerPartner') 
            LIMIT 1
        ];

        // Create a test Portal/Community User linked to the Contact
        User testUser = new User(
            Alias = 'tuser',
            Email = 'testuser@example.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'Testing',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = p.Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            UserName = 'testuser_' + System.currentTimeMillis() + '@test.com',
            ContactId = con.Id
        );
        insert testUser;

        // Create a Customer Insurance record assigned to this contact
        Customer_Insurance_Details__c record = new Customer_Insurance_Details__c(
            First_Name__c = 'Jane',
            Last_Name__c = 'Doe'
            // Add any required custom fields here if your org requires them
        );
        insert record;

        // Run method as the created Community/Portal user
        System.runAs(testUser) {
            Test.startTest();
            List<CustomerInsuranceReviewController.CustomerWrapper> results = 
                CustomerInsuranceReviewController.getMyApplicants();
            Test.stopTest();
            
            // Assert to ensure method executed properly
            System.assertNotEquals(null, results);
        }
    }

    // 2. Cover Branch where currentUser.ContactId == null
    @isTest
    static void testGetMyApplicants_NoContactId() {
        // Run as a standard admin/internal user without a ContactId
        Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        User adminUser = new User(
            Alias = 'adminu',
            Email = 'adminuser@example.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'Admin',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = p.Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            UserName = 'adminuser_' + System.currentTimeMillis() + '@test.com'
        );
        insert adminUser;

        System.runAs(adminUser) {
            Test.startTest();
            List<CustomerInsuranceReviewController.CustomerWrapper> results = 
                CustomerInsuranceReviewController.getMyApplicants();
            Test.stopTest();
            
            System.assertEquals(0, results.size());
        }
    }
}