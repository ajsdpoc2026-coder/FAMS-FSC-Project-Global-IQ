@isTest
public class CustomerInsuranceReviewControllerTest {


    //============================================================
    // Test Data Creation
    //============================================================

    @testSetup
    static void createTestData(){


        // Create Contact for Advisor
        Contact con = new Contact(
            FirstName = 'Test',
            LastName = 'Advisor',
            Email = 'advisor@test.com'
        );

        insert con;



        // Create Customer Insurance Record

        Customer_Insurance_Details__c customer = new Customer_Insurance_Details__c(

                First_Name__c = 'John',
                Last_Name__c = 'Smith',

                Email__c = 'john@test.com',

                Mobile_Phone__c = '9999999999',

                Insurance_Type__c = 'Life',

                Requested_Coverage_Amount__c = 500000,

                Status__c = 'Under Review',

                Financial_Advisor__c = con.Id,

                Date_of_Birth__c = Date.newInstance(1995,1,1),

                Gender__c = 'Male',

                SSN_Number__c = '123456789',

                Occupation__c = 'Engineer',

                Policy_Term__c = '10',

                Preferred_Start_Date__c = Date.today(),

                Beneficiary_Name__c = 'Mary',

                Beneficiary_Relationship__c = 'Spouse'

            );


        insert customer;

    }



    //============================================================
    // Test getMyApplicants()
    //============================================================

    @isTest
    static void testGetMyApplicants(){


        Contact con = [
            SELECT Id
            FROM Contact
            LIMIT 1
        ];



Profile p = [
    SELECT Id
    FROM Profile
    WHERE UserType = 'CustomerCommunityPlus'
    LIMIT 1
];



        User u = new User(

            FirstName='Test',

            LastName='User',

            Email='testuser@test.com',

            Username='testuser'+System.currentTimeMillis()+'@test.com',

            Alias='tuser',

            TimeZoneSidKey='Asia/Kolkata',

            LocaleSidKey='en_US',

            EmailEncodingKey='UTF-8',

            LanguageLocaleKey='en_US',

            ProfileId=p.Id,

            ContactId=con.Id

        );


        insert u;



        System.runAs(u){


            Test.startTest();


            List<CustomerInsuranceReviewController.CustomerWrapper> result =
                CustomerInsuranceReviewController.getMyApplicants();


            Test.stopTest();



            System.assertEquals(1,result.size());

            System.assertEquals('John Smith',
                result[0].customerName);

        }


    }





    //============================================================
    // Test getCustomerDetails()
    //============================================================


    @isTest
    static void testGetCustomerDetails(){


        Customer_Insurance_Details__c customer =
        [
            SELECT Id
            FROM Customer_Insurance_Details__c
            LIMIT 1
        ];



        Test.startTest();


        Customer_Insurance_Details__c result =
        CustomerInsuranceReviewController.getCustomerDetails(customer.Id);


        Test.stopTest();



        System.assertEquals(
            customer.Id,
            result.Id
        );

    }





    //============================================================
    // Test updateAdvisorDecision()
    //============================================================


    @isTest
    static void testUpdateAdvisorDecision(){


        Customer_Insurance_Details__c customer =
        [
            SELECT Id
            FROM Customer_Insurance_Details__c
            LIMIT 1
        ];



        Test.startTest();


        String result =
        CustomerInsuranceReviewController.updateAdvisorDecision(

            customer.Id,

            400000,

            5000,

            Date.today(),

            Date.today().addYears(1),

            10,

            500,

            'Approved after review'

        );


        Test.stopTest();



        System.assertEquals(
            'SUCCESS',
            result
        );



        Customer_Insurance_Details__c updated =
        [
            SELECT Approved_Coverage__c,
                   Premium_Amount__c
            FROM Customer_Insurance_Details__c
            WHERE Id=:customer.Id
        ];



        System.assertEquals(
            400000,
            updated.Approved_Coverage__c
        );


    }






    //============================================================
    // Test approveCustomer()
    //============================================================


    @isTest
    static void testApproveCustomer(){


        Customer_Insurance_Details__c customer =
        [
            SELECT Id
            FROM Customer_Insurance_Details__c
            LIMIT 1
        ];



        Test.startTest();


        String result =
        CustomerInsuranceReviewController.approveCustomer(

            customer.Id,

            500000,

            8000,

            Date.today(),

            Date.today().addYears(1),

            'Approved'

        );


        Test.stopTest();



        System.assertEquals(
            'SUCCESS',
            result
        );



        Customer_Insurance_Details__c updated =
        [
            SELECT Status__c
            FROM Customer_Insurance_Details__c
            WHERE Id=:customer.Id
        ];



        System.assertEquals(
            'Approved',
            updated.Status__c
        );


    }






    //============================================================
    // Test rejectCustomer()
    //============================================================


    @isTest
    static void testRejectCustomer(){


        Customer_Insurance_Details__c customer =
        [
            SELECT Id
            FROM Customer_Insurance_Details__c
            LIMIT 1
        ];



        Test.startTest();



        String result =
        CustomerInsuranceReviewController.rejectCustomer(

            customer.Id,

            'Documents not valid'

        );



        Test.stopTest();



        System.assertEquals(
            'SUCCESS',
            result
        );



        Customer_Insurance_Details__c updated =
        [
            SELECT Status__c,
                   Underwriting_Notes__c
            FROM Customer_Insurance_Details__c
            WHERE Id=:customer.Id
        ];



        System.assertEquals(
            'Rejected',
            updated.Status__c
        );


    }


}