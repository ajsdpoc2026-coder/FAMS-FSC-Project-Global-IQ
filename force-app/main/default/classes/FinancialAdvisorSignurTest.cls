@isTest
private class FinancialAdvisorSignurTest {

    @testSetup
    static void setupData() {
        // No setup data required
    }

    @isTest
    static void testRegisterAdvisorSuccess() {

        Financial_Advisor_Detail__c advisor = new Financial_Advisor_Detail__c();

        advisor.First_Name__c = 'John';
        advisor.Last_Name__c = 'Doe';
        advisor.Email__c = 'john@test.com';
        advisor.Mobile_Phone__c = '9876543210';

        String sampleFile =
            EncodingUtil.base64Encode(Blob.valueOf('Sample File'));

        Test.startTest();

        Id advisorId = FinancialAdvisorSignupController.registerAdvisor(

            advisor,

            'License.pdf',
            sampleFile,

            'Identity.pdf',
            sampleFile

        );

        Test.stopTest();

        System.assertNotEquals(null, advisorId);

        Financial_Advisor_Detail__c insertedAdvisor = [

            SELECT
                Id,
                Application_Status__c,
                License_Verification_Status__c,
                Document_Verification_Status__c,
                Background_Verification_Status__c

            FROM Financial_Advisor_Detail__c

            WHERE Id = :advisorId

        ];

        System.assertEquals(
            'Submitted',
            insertedAdvisor.Application_Status__c
        );

        System.assertEquals(
            'Pending',
            insertedAdvisor.License_Verification_Status__c
        );

        System.assertEquals(
            'Pending',
            insertedAdvisor.Document_Verification_Status__c
        );

        System.assertEquals(
            'Pending',
            insertedAdvisor.Background_Verification_Status__c
        );

        List<ContentDocumentLink> links = [

            SELECT Id

            FROM ContentDocumentLink

            WHERE LinkedEntityId = :advisorId

        ];

        System.assertEquals(2, links.size());

    }


    @isTest
    static void testDuplicateEmail() {

        Financial_Advisor_Detail__c advisor1 =
            new Financial_Advisor_Detail__c(

                First_Name__c='Test',
                Last_Name__c='User',
                Email__c='duplicate@test.com',
                Mobile_Phone__c='9999999999'

            );

        insert advisor1;

        Financial_Advisor_Detail__c advisor2 =
            new Financial_Advisor_Detail__c(

                First_Name__c='Another',
                Last_Name__c='User',
                Email__c='duplicate@test.com',
                Mobile_Phone__c='8888888888'

            );

        Test.startTest();

        try{

            FinancialAdvisorSignupController.registerAdvisor(

                advisor2,

                null,
                null,

                null,
                null

            );

            System.assert(false);

        }

        catch(AuraHandledException e){

            System.assert(
                e.getMessage().contains('Email is already registered.')
            );

        }

        Test.stopTest();

    }


    @isTest
    static void testEmailRequired() {

        Financial_Advisor_Detail__c advisor =
            new Financial_Advisor_Detail__c();

        advisor.First_Name__c='No';
        advisor.Last_Name__c='Email';

        Test.startTest();

        try{

            FinancialAdvisorSignupController.registerAdvisor(

                advisor,

                null,
                null,

                null,
                null

            );

            System.assert(false);

        }

        catch(AuraHandledException e){

            System.assert(
                e.getMessage().contains('Email is required.')
            );

        }

        Test.stopTest();

    }


    @isTest
    static void testRegisterWithoutFiles() {

        Financial_Advisor_Detail__c advisor =
            new Financial_Advisor_Detail__c(

                First_Name__c='Jane',
                Last_Name__c='Smith',
                Email__c='jane@test.com',
                Mobile_Phone__c='7777777777'

            );

        Test.startTest();

        Id advisorId =
            FinancialAdvisorSignupController.registerAdvisor(

                advisor,

                null,
                null,

                null,
                null

            );

        Test.stopTest();

        System.assertNotEquals(null, advisorId);

        Integer countLinks = [

            SELECT Count()

            FROM ContentDocumentLink

            WHERE LinkedEntityId=:advisorId

        ];

        System.assertEquals(0, countLinks);

    }
}