@isTest
public class CustomerInsReviewController {
    @testSetup
    static void setupData() {

        // Create Account
        Account acc = new Account(
            Name = 'Test Account'
        );
        insert acc;

        // Create Advisor Contact
        Contact advisor = new Contact(
            FirstName = 'John',
            LastName = 'Advisor',
            Email = 'advisor@test.com',
            AccountId = acc.Id
        );
        insert advisor;

        // Get Standard User Profile
        Profile p = [
            SELECT Id
            FROM Profile
            WHERE Name='Standard User'
            LIMIT 1
        ];

        // Create User
        User u = new User(
            FirstName='Test',
            LastName='User',
            Alias='tuser',
            Email='testuser@test.com',
            Username='testuser' + System.currentTimeMillis() + '@test.com',
            ProfileId=p.Id,
            TimeZoneSidKey='Asia/Kolkata',
            LocaleSidKey='en_US',
            EmailEncodingKey='UTF-8',
            LanguageLocaleKey='en_US',
            ContactId=advisor.Id
        );
        insert u;

        // Customer Insurance Record
        Customer_Insurance_Details__c customer =
            new Customer_Insurance_Details__c(

                First_Name__c='David',
                Last_Name__c='Smith',
                Email__c='customer@test.com',
                Insurance_Type__c='Health',
                Requested_Coverage_Amount__c=500000,
                Status__c='Under Review',
                Financial_Advisor__c=advisor.Id
            );

        insert customer;
    }

    //==================================================
    // getMyApplicants()
    //==================================================
    @isTest
    static void testGetMyApplicants() {

        User u = [
            SELECT Id
            FROM User
            WHERE ContactId != null
            LIMIT 1
        ];

        System.runAs(u){

            Test.startTest();

            List<CustomerInsuranceReviewController.CustomerWrapper>
                result =
                CustomerInsuranceReviewController.getMyApplicants();

            Test.stopTest();

            System.assertEquals(1,result.size());
            System.assertEquals('Under Review',result[0].status);
        }
    }

    //==================================================
    // getCustomerDetails()
    //==================================================
    @isTest
    static void testGetCustomerDetails(){

        Customer_Insurance_Details__c customer=[
            SELECT Id
            FROM Customer_Insurance_Details__c
            LIMIT 1
        ];

        Test.startTest();

        Customer_Insurance_Details__c result=
        CustomerInsuranceReviewController.getCustomerDetails(customer.Id);

        Test.stopTest();

        System.assertEquals(customer.Id,result.Id);

    }

    //==================================================
    // updateAdvisorDecision()
    //==================================================
    @isTest
    static void testUpdateAdvisorDecision(){

        Customer_Insurance_Details__c customer=[
            SELECT Id
            FROM Customer_Insurance_Details__c
            LIMIT 1
        ];

        Test.startTest();

        String result=
        CustomerInsuranceReviewController.updateAdvisorDecision(

            customer.Id,

            450000,

            12000,

            Date.today(),

            Date.today().addYears(1),

            15,

            2000,

            'Reviewed Successfully'

        );

        Test.stopTest();

        System.assertEquals('SUCCESS',result);

        Customer_Insurance_Details__c updated=[
            SELECT
                Approved_Coverage__c,
                Premium_Amount__c,
                Commission__c,
                Commission_Amount__c,
                Underwriting_Notes__c
            FROM Customer_Insurance_Details__c
            WHERE Id=:customer.Id
        ];

        System.assertEquals(450000,updated.Approved_Coverage__c);
        System.assertEquals(12000,updated.Premium_Amount__c);
        System.assertEquals(15,updated.Commission__c);
        System.assertEquals(2000,updated.Commission_Amount__c);
        System.assertEquals('Reviewed Successfully',
                            updated.Underwriting_Notes__c);

    }

    //==================================================
    // approveCustomer()
    //==================================================
    @isTest
    static void testApproveCustomer(){

        Customer_Insurance_Details__c customer=[
            SELECT Id
            FROM Customer_Insurance_Details__c
            LIMIT 1
        ];

        Test.startTest();

        String result=
        CustomerInsuranceReviewController.approveCustomer(

            customer.Id,

            500000,

            15000,

            Date.today(),

            Date.today().addYears(1),

            'Approved'

        );

        Test.stopTest();

        System.assertEquals('SUCCESS',result);

        Customer_Insurance_Details__c updated=[
            SELECT Status__c
            FROM Customer_Insurance_Details__c
            WHERE Id=:customer.Id
        ];

        System.assertEquals('Approved',updated.Status__c);

    }

    //==================================================
    // rejectCustomer()
    //==================================================
    @isTest
    static void testRejectCustomer(){

        Customer_Insurance_Details__c customer=[
            SELECT Id
            FROM Customer_Insurance_Details__c
            LIMIT 1
        ];

        Test.startTest();

        String result=
        CustomerInsuranceReviewController.rejectCustomer(

            customer.Id,

            'Rejected due to invalid documents'

        );

        Test.stopTest();

        System.assertEquals('SUCCESS',result);

        Customer_Insurance_Details__c updated=[
            SELECT
                Status__c,
                Underwriting_Notes__c
            FROM Customer_Insurance_Details__c
            WHERE Id=:customer.Id
        ];

        System.assertEquals('Rejected',updated.Status__c);
        System.assertEquals(
            'Rejected due to invalid documents',
            updated.Underwriting_Notes__c
        );

    }

}