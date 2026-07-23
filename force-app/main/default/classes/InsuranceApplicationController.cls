public with sharing class InsuranceApplicationController {

    private static final String DUPLICATE_APPLICANT_ERROR =
        'The Applicant already Exist Please Contact Your Financial Advisor.';

    /**
     * Financial_Advisor__c on Customer_insurance_details__c is a Lookup(Contact),
     * so this returns Contact records for the advisor picklist.
     *
     * NOTE: This currently returns ALL contacts the running user (including
     * Guest User, in an LWR Experience Cloud context) can see. If advisors
     * should be a filtered subset — a specific Contact Record Type, a
     * checkbox field like Is_Financial_Advisor__c, or Contacts related to a
     * specific Account — add a WHERE clause here.
     */
    @AuraEnabled(cacheable=true)
    public static List<Contact> getAdvisors() {
        return [
            SELECT Id, Name
            FROM Contact
            WITH USER_MODE
            ORDER BY Name ASC
            LIMIT 200
        ];
    }

    /**
     * Creates a new Customer_insurance_details__c record after checking for
     * an existing applicant.
     *
     * Duplicate check: matches on Email__c only.
     */
    @AuraEnabled
    public static Id submitApplication(Customer_insurance_details__c application) {

        List<Customer_insurance_details__c> existingApplicants = [
            SELECT Id
            FROM Customer_insurance_details__c
            WHERE Email__c = :application.Email__c
            WITH USER_MODE
            LIMIT 1
        ];

        if (!existingApplicants.isEmpty()) {
            throwDuplicateError();
        }

        application.Status__c = 'Submitted';
        application.Submitted_Date__c = Datetime.now();

        insert as user application;

        return application.Id;
    }

    private static void throwDuplicateError() {
        AuraHandledException ex = new AuraHandledException(DUPLICATE_APPLICANT_ERROR);
        // Constructor message doesn't surface to the client without this —
        // known AuraHandledException quirk.
        ex.setMessage(DUPLICATE_APPLICANT_ERROR);
        throw ex;
    }
}