public with sharing class ApplicantController {

    /**********************************************************************
     * Wrapper Class
     **********************************************************************/
    public class ApplicantWrapper {

        @AuraEnabled public Id applicantId;
        @AuraEnabled public Id applicationId;

        @AuraEnabled public String applicantName;
        @AuraEnabled public String email;
        @AuraEnabled public String phone;
        @AuraEnabled public Date birthDate;

        @AuraEnabled public String governmentIdType;
        @AuraEnabled public String governmentIdNumber;

        @AuraEnabled public String occupation;
        @AuraEnabled public Decimal annualIncome;
        @AuraEnabled public String smoker;

        @AuraEnabled public String insuranceType;
        @AuraEnabled public Decimal requestedCoverage;
        @AuraEnabled public String applicationStatus;

        @AuraEnabled public Id financialAdvisorId;
        @AuraEnabled public String advisorRemarks;

    }

    /**********************************************************************
     * My Applicants
     **********************************************************************/
    @AuraEnabled(cacheable=true)
    public static List<ApplicantWrapper> getMyApplicants(){

        // Logged-in Experience Cloud User
        Id userId = UserInfo.getUserId();

        User currentUser = [

            SELECT ContactId

            FROM User

            WHERE Id = :userId

            LIMIT 1

        ];

        if(currentUser.ContactId == null){

            throw new AuraHandledException(
                'No Financial Advisor Contact is linked to this user.'
            );

        }

        Id advisorId = currentUser.ContactId;

        List<ApplicantWrapper> wrapperList = new List<ApplicantWrapper>();

        List<Applicant> applicantList = [

            SELECT

                Id,
                FirstName,
                LastName,
                Email,
                Phone,
                BirthDate,

                Government_ID_Type__c,
                Government_ID_Number__c,
                Occupation__c,
                Annual_Income__c,
                Smoker__c,

                ApplicationFormId,

                ApplicationForm.Insurance_Type__c,
                ApplicationForm.Requested_Coverage_Amount__c,
                ApplicationForm.Application_Status__c,
                ApplicationForm.Financial_Advisor__c,
                ApplicationForm.FinancialAdvisorRemarks__c

            FROM Applicant

            WHERE ApplicationForm.Financial_Advisor__c = :advisorId

            ORDER BY CreatedDate DESC

        ];

        for(Applicant app : applicantList){

            ApplicantWrapper wrap = new ApplicantWrapper();

            wrap.applicantId = app.Id;

            wrap.applicationId = app.ApplicationFormId;

            wrap.applicantName = app.FirstName + ' ' + app.LastName;

            wrap.email = app.Email;

            wrap.phone = app.Phone;

            wrap.birthDate = app.BirthDate;

            wrap.governmentIdType = app.Government_ID_Type__c;

            wrap.governmentIdNumber = app.Government_ID_Number__c;

            wrap.occupation = app.Occupation__c;

            wrap.annualIncome = app.Annual_Income__c;

            wrap.smoker = app.Smoker__c;

            wrap.insuranceType = app.ApplicationForm.Insurance_Type__c;

            wrap.requestedCoverage = app.ApplicationForm.Requested_Coverage_Amount__c;

            wrap.applicationStatus = app.ApplicationForm.Application_Status__c;

            wrap.financialAdvisorId = app.ApplicationForm.Financial_Advisor__c;

            wrap.advisorRemarks = app.ApplicationForm.FinancialAdvisorRemarks__c;

            wrapperList.add(wrap);

        }

        return wrapperList;

    }

        /**********************************************************************
     * Applicant Details
     **********************************************************************/
    @AuraEnabled(cacheable=true)
    public static Applicant getApplicantDetails(Id applicantId){

        return [

            SELECT

                Id,

                FirstName,
                LastName,
                BirthDate,
                Email,
                Phone,

                Government_ID_Type__c,
                Government_ID_Number__c,

                Occupation__c,
                Annual_Income__c,

                Smoker__c,
                Existing_Insurance__c,

                ApplicationFormId

            FROM Applicant

            WHERE Id = :applicantId

            LIMIT 1

        ];

    }

    /**********************************************************************
     * Application Details
     **********************************************************************/
    @AuraEnabled(cacheable=true)
    public static ApplicationForm getApplicationDetails(Id applicationId){

        return [

            SELECT

                Id,

                Insurance_Type__c,

                Requested_Coverage_Amount__c,

                Policy_Term__c,

                Beneficiary_Name__c,

                Beneficiary_Relationship__c,

                Financial_Advisor__c,

                Application_Status__c,

                Approved_Coverage__c,

                Premium__c,

                Policy_Effective_Date__c,

                Policy_Expiry_Date__c,

                Advisor_Notes__c,

                Commission_Percentage__c,

                Commission_Amount__c

            FROM ApplicationForm

            WHERE Id = :applicationId

            LIMIT 1

        ];

    }

        /**********************************************************************
     * Update Application
     **********************************************************************/
    @AuraEnabled
    public static String updateApplication(

        Id applicationId,
        Decimal approvedCoverage,
        Decimal premium,
        Date effectiveDate,
        Date expiryDate,
        Decimal commissionPercentage,
        Decimal commissionAmount,
        String advisorNotes

    ){

        try{

            ApplicationForm application = [

                SELECT

                    Id,
                    Approved_Coverage__c,
                    Premium__c,
                    Policy_Effective_Date__c,
                    Policy_Expiry_Date__c,
                    Advisor_Notes__c,
                    Commission_Percentage__c,
                    Commission_Amount__c

                FROM ApplicationForm

                WHERE Id = :applicationId

                LIMIT 1

            ];

            application.Approved_Coverage__c = approvedCoverage;

            application.Premium__c = premium;

            application.Policy_Effective_Date__c = effectiveDate;

            application.Policy_Expiry_Date__c = expiryDate;

            application.Advisor_Notes__c = advisorNotes;

            application.Commission_Percentage__c = commissionPercentage;

            application.Commission_Amount__c = commissionAmount;

            update application;

            return 'SUCCESS';

        }
        catch(Exception ex){

            throw new AuraHandledException(ex.getMessage());

        }

    }

    /**********************************************************************
 * Approve Application
 **********************************************************************/
@AuraEnabled
public static String approveApplication(Id applicationId){

    try{

        // Get Application Details
        ApplicationForm application = [

            SELECT

                Id,
                Insurance_Type__c,
                Requested_Coverage_Amount__c,
                Policy_Term__c,
                Beneficiary_Name__c,
                Beneficiary_Relationship__c,

                Premium__c,
                Approved_Coverage__c,

                Policy_Effective_Date__c,
                Policy_Expiry_Date__c,

                Advisor_Notes__c,

                Financial_Advisor__c,

                Application_Status__c

            FROM ApplicationForm

            WHERE Id = :applicationId

            LIMIT 1

        ];

        // Get Applicant Details
        Applicant applicant = [

            SELECT

                Id,
                FirstName,
                LastName,
                Email,
                Phone,
                BirthDate,

                Government_ID_Type__c,
                Government_ID_Number__c,

                Occupation__c,
                Annual_Income__c,

                Smoker__c,
                Existing_Insurance__c

            FROM Applicant

            WHERE ApplicationFormId = :applicationId

            LIMIT 1

        ];

        // Create Person Account
        Id accountId = createPersonAccount(applicant);

        // Create Insurance Policy
        createInsurancePolicy(application, accountId);

        // Update Application Status
        application.Application_Status__c = 'Approved';

        update application;

        return 'SUCCESS';

    }
    catch(Exception ex){

        throw new AuraHandledException(ex.getMessage());

    }

}

/**********************************************************************
 * Reject Application
 **********************************************************************/
@AuraEnabled
public static String rejectApplication(

    Id applicationId,
    String remarks

){

    try{

        ApplicationForm application = [

            SELECT
                Id,
                Application_Status__c,
                Advisor_Notes__c

            FROM ApplicationForm

            WHERE Id = :applicationId

            LIMIT 1

        ];

        application.Application_Status__c = 'Rejected';

        application.Advisor_Notes__c = remarks;

        update application;

        return 'SUCCESS';

    }
    catch(Exception ex){

        throw new AuraHandledException(ex.getMessage());

    }

}

/**********************************************************************
 * Create Person Account
 **********************************************************************/
private static Id createPersonAccount(Applicant applicant){

    Account personAccount = new Account();

    personAccount.RecordTypeId = Schema.SObjectType.Account
        .getRecordTypeInfosByName()
        .get('Person Account')
        .getRecordTypeId();

    personAccount.FirstName = applicant.FirstName;

    personAccount.LastName = applicant.LastName;

    personAccount.PersonEmail = applicant.Email;

    personAccount.PersonMobilePhone = applicant.Phone;

    personAccount.PersonBirthdate = applicant.BirthDate;

    insert personAccount;

    return personAccount.Id;

}

/**********************************************************************
 * Create Insurance Policy
 **********************************************************************/
private static void createInsurancePolicy(

    ApplicationForm application,
    Id accountId

){

    InsurancePolicy policy = new InsurancePolicy();

    // Lookup to Application Form
    policy.ApplicationForm__c = application.Id;

    // Person Account
    policy.NameInsuredId = accountId;

    // Policy Details
    policy.PolicyTerm = application.Policy_Term__c;

    policy.PremiumAmount = application.Premium__c;

    policy.TotalSumInsured = application.Approved_Coverage__c;

    policy.Beneficiary_Name__c = application.Beneficiary_Name__c;

    policy.Beneficiary_Relationship__c =
        application.Beneficiary_Relationship__c;

    policy.Application_Status__c = 'Approved';

    policy.EffectiveFromDate =
        application.Policy_Effective_Date__c;

    policy.ExpirationDate =
        application.Policy_Expiry_Date__c;

    insert policy;

}

}