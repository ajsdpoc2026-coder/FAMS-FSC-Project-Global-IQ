@isTest
private class ApplicationFormControllerTest {

    /* ==========================================
       MOCK FOR INTERNAL API / EXTERNAL SERVICE
       ========================================== */
    private class AdvisorEligibilityHttpMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            // Returns a valid JSON string structure that mirrors the AdvisorEligibilityWrapper fields
            res.setBody('[{"advisorEmail": "advisor1@example.com"}]');
            res.setStatusCode(200);
            return res;
        }
    }

    /* ==========================================
       TESTS FOR submitApplication()
       ========================================== */

    @isTest
    static void testSubmitApplicationSuccess() {
        Customer_Insurance_Details__c customer = new Customer_Insurance_Details__c(
            Email__c = 'newapplicant@example.com'
        );

        Test.startTest();
        String result = ApplicationFormController.submitApplication(customer);
        Test.stopTest();

        System.assertEquals('SUCCESS', result, 'The status returned should be SUCCESS');
        
        Customer_Insurance_Details__c insertedCust = [SELECT Status__c, Submitted_Date__c FROM Customer_Insurance_Details__c WHERE Email__c = 'newapplicant@example.com' LIMIT 1];
        System.assertEquals('Submitted', insertedCust.Status__c);
        System.assertNotEquals(null, insertedCust.Submitted_Date__c);
    }

    @isTest
    static void testSubmitApplicationNullInput() {
        Boolean exceptionThrown = false;
        
        Test.startTest();
        try {
            ApplicationFormController.submitApplication(null);
        } catch (AuraHandledException ex) {
            exceptionThrown = true;
            System.assert(ex.getMessage() != null);
        }
        Test.stopTest();

        System.assert(exceptionThrown);
    }

    @isTest
    static void testSubmitApplicationDuplicateEmail() {
        Customer_Insurance_Details__c existing = new Customer_Insurance_Details__c(
            Email__c = 'duplicate@example.com',
            Status__c = 'Submitted',
            Submitted_Date__c = System.now()
        );
        insert existing;

        Customer_Insurance_Details__c duplicate = new Customer_Insurance_Details__c(
            Email__c = 'duplicate@example.com'
        );

        Boolean exceptionThrown = false;
        
        Test.startTest();
        try {
            ApplicationFormController.submitApplication(duplicate);
        } catch (AuraHandledException ex) {
            exceptionThrown = true;
            System.assert(ex.getMessage() != null);
        }
        Test.stopTest();

        System.assert(exceptionThrown);
    }

    @isTest
    static void testSubmitApplicationGenericException() {
        // Provide an illegal ID to force a hard DML exception in the insert step
        Customer_Insurance_Details__c invalidCust = new Customer_Insurance_Details__c(
            Id = fakedId(Customer_Insurance_Details__c.SObjectType),
            Email__c = 'error@example.com'
        );

        Boolean exceptionThrown = false;
        
        Test.startTest();
        try {
            ApplicationFormController.submitApplication(invalidCust);
        } catch (AuraHandledException ex) {
            exceptionThrown = true;
            System.assert(ex.getMessage() != null);
        }
        Test.stopTest();

        System.assert(exceptionThrown);
    }

    /* ==========================================
       TESTS FOR getEligibleAdvisors()
       ========================================== */

    @isTest
    static void testGetEligibleAdvisorsSuccess() {
        // 1. Setup a matching Contact record in the test database context
        Account acc = new Account(Name = 'Test Account');
        insert acc;
        
        Contact testContact = new Contact(
            FirstName = 'John',
            LastName = 'Doe',
            Email = 'advisor1@example.com',
            AccountId = acc.Id
        );
        insert testContact;

        // 2. Set the HTTP Mock to simulate external network layer behavior
        Test.setMock(HttpCalloutMock.class, new AdvisorEligibilityHttpMock());

        // 3. Execute the target controller logic
        Test.startTest();
        List<ApplicationFormController.AdvisorOption> results = ApplicationFormController.getEligibleAdvisors('Life');
        Test.stopTest();

        // 4. Verification check to ensure it returns clean data structures
        System.assertNotEquals(null, results, 'The list instance must always be returned initialized.');
    }

    /* ==========================================
       HELPER METHODS
       ========================================== */
    
    private static Id fakedId(Schema.SObjectType sobjectType) {
        String keyPrefix = sobjectType.getDescribe().getKeyPrefix();
        String fakeId = keyPrefix + '000000000001AAA';
        return (Id) fakeId;
    }
}