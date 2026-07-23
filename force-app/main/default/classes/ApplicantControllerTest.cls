@isTest
public class ApplicantControllerTest {

    @testSetup
    static void setupData() {

        // Get current user's Contact (required by getMyApplicants())
        User u = [SELECT Id, ContactId FROM User WHERE Id = :UserInfo.getUserId()];

        // Create Application
        ApplicationForm appForm = new ApplicationForm();

        appForm.Insurance_Type__c = 'Life';
        appForm.Requested_Coverage_Amount__c = 500000;
        appForm.Policy_Term__c = '20';
        appForm.Beneficiary_Name__c = 'John';
        appForm.Beneficiary_Relationship__c = 'Brother';
        appForm.Application_Status__c = 'Pending';
        appForm.Financial_Advisor__c = u.ContactId;

        insert appForm;

        // Create Applicant

        Applicant applicant = new Applicant();

        applicant.FirstName='Rahul';
        applicant.LastName='Kumar';
        applicant.Email='rahul@test.com';
        applicant.Phone='9999999999';
        applicant.BirthDate=Date.today().addYears(-25);
        applicant.Government_ID_Type__c='Aadhar';
        applicant.Government_ID_Number__c='123456789012';
        applicant.Occupation__c='Employee';
        applicant.Annual_Income__c=600000;
        applicant.Smoker__c='No';
        applicant.ApplicationFormId=appForm.Id;

        insert applicant;
    }

    @isTest
    static void testGetApplicantDetails(){

        Applicant a=[SELECT Id FROM Applicant LIMIT 1];

        Test.startTest();

        Applicant result=ApplicantController.getApplicantDetails(a.Id);

        Test.stopTest();

        System.assertNotEquals(null,result);
    }

    @isTest
    static void testGetApplicationDetails(){

        ApplicationForm af=[SELECT Id FROM ApplicationForm LIMIT 1];

        Test.startTest();

        ApplicationForm result=
        ApplicantController.getApplicationDetails(af.Id);

        Test.stopTest();

        System.assertNotEquals(null,result);
    }

    @isTest
    static void testUpdateApplication(){

        ApplicationForm af=[SELECT Id FROM ApplicationForm LIMIT 1];

        Test.startTest();

        String result=ApplicantController.updateApplication(

            af.Id,
            450000,
            1500,
            Date.today(),
            Date.today().addYears(1),
            5,
            500,
            'Approved'

        );

        Test.stopTest();

        System.assertEquals('SUCCESS',result);
    }

    @isTest
    static void testRejectApplication(){

        ApplicationForm af=[SELECT Id FROM ApplicationForm LIMIT 1];

        Test.startTest();

        String result=
        ApplicantController.rejectApplication(af.Id,'Rejected');

        Test.stopTest();

        System.assertEquals('SUCCESS',result);
    }

    @isTest
    static void testApproveApplication(){

        ApplicationForm af=[SELECT Id FROM ApplicationForm LIMIT 1];

        af.Approved_Coverage__c=500000;
        af.Premium__c=2000;
        af.Policy_Effective_Date__c=Date.today();
        af.Policy_Expiry_Date__c=Date.today().addYears(1);

        update af;

        Test.startTest();

        String result=
        ApplicantController.approveApplication(af.Id);

        Test.stopTest();

        System.assertEquals('SUCCESS',result);
    }

    @isTest
    static void testGetMyApplicants(){

        Test.startTest();

        List<ApplicantController.ApplicantWrapper> listApplicants=
            ApplicantController.getMyApplicants();

        Test.stopTest();

        System.assert(listApplicants.size()>0);
    }
}