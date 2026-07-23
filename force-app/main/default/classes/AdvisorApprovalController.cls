public with sharing class AdvisorApprovalController {

    // Get Pending Advisor Records
    @AuraEnabled(cacheable=true)
    public static List<Financial_Advisor_Detail__c> getPendingRecords() {

        try {

         return [
    SELECT Id,
           First_Name__c,
           Last_Name__c,
           Email__c,
           Mobile_Phone__c,
           Start_Date__c,
           Application_Status__c,
           Years_of_Experience__c,
           Date_of_Birth__c,
           SSN_Number__c,
           Rejection_Reason__c,
           Remarks__c,
           Document_Verification_Status__c,
           Background_Verification_Status__c
    FROM Financial_Advisor_Detail__c
    WHERE Application_Status__c = 'Pending'
    ORDER BY CreatedDate DESC
];

        } catch (Exception e) {

            throw new AuraHandledException(
                'Unable to load advisors. ' + e.getMessage()
            );

        }
    }

    // Approve Advisor
@AuraEnabled
public static Id approveRecord(Id recordId) {

    try {

        if (recordId == null) {
            throw new AuraHandledException('Record Id is required.');
        }

        Financial_Advisor_Detail__c advisor = [

            SELECT Id,
                   First_Name__c,
                   Last_Name__c,
                   Email__c,
                   Mobile_Phone__c,
                   Years_of_Experience__c,
                   Date_of_Birth__c,
                   SSN_Number__c,
                   Application_Status__c,
                   Background_Verification_Status__c,
                   Document_Verification_Status__c
            FROM Financial_Advisor_Detail__c
            WHERE Id = :recordId
            LIMIT 1
        ];

        Contact con = new Contact();

        con.FirstName = advisor.First_Name__c;
        con.LastName = advisor.Last_Name__c;
        con.Email = advisor.Email__c;
        con.MobilePhone = advisor.Mobile_Phone__c;

        con.Date_of_Birth__c = advisor.Date_of_Birth__c;
        con.SSN_Number__c = advisor.SSN_Number__c;
        con.Years_of_Experience__c = advisor.Years_of_Experience__c;

        insert con;

        // Update Advisor Status
        advisor.Application_Status__c = 'Approved';
        advisor.Background_Verification_Status__c = 'Approved';
        advisor.Document_Verification_Status__c = 'Verified';

        update advisor;

        return con.Id;

    }
    catch (DmlException e) {

        throw new AuraHandledException(e.getDmlMessage(0));

    }
    catch (Exception e) {

        throw new AuraHandledException(e.getMessage());

    }
}

// Reject Advisor
@AuraEnabled
public static void rejectRecord(Id recordId, String rejectionReason) {

    try {

        if (recordId == null) {
            throw new AuraHandledException('Record Id is required.');
        }

        if (String.isBlank(rejectionReason)) {
            throw new AuraHandledException('Please enter rejection reason.');
        }

        Financial_Advisor_Detail__c advisor = [

            SELECT Id,
                   Application_Status__c,
                   Remarks__c
            FROM Financial_Advisor_Detail__c
            WHERE Id = :recordId
            LIMIT 1

        ];

        advisor.Application_Status__c = 'Rejected';

        // Save Remarks
        advisor.Remarks__c = rejectionReason;

        update advisor;

    }

    catch (DmlException e) {

        throw new AuraHandledException(e.getDmlMessage(0));

    }

    catch (Exception e) {

        throw new AuraHandledException(e.getMessage());

    }

}

    // Get Advisor Details for View Popup
    @AuraEnabled(cacheable=true)
    public static Financial_Advisor_Detail__c getAdvisor(Id advisorId) {

        try {

            return [

                SELECT
                    Id,
                    Application_Number__c,
                    First_Name__c,
                    Last_Name__c,
                    Email__c,
                    Mobile_Phone__c,
                    Date_of_Birth__c,

                    License_Number__c,
                    License_Type__c,
                    Issuing_Authority__c,
                    Issue_Date__c,
                    Expiration_Date__c,

                    Years_of_Experience__c,
                    Application_Status__c,
                    Document_Verification_Status__c,
                    Background_Verification_Status__c

                FROM Financial_Advisor_Detail__c

                WHERE Id = :advisorId

                LIMIT 1

            ];

        } catch (Exception e) {

            throw new AuraHandledException(e.getMessage());

        }

    }

    // View Uploaded Document
    @AuraEnabled(cacheable=true)
    public static String getDocumentId(Id advisorId) {

        try {

            List<ContentDocumentLink> links = [

                SELECT ContentDocumentId
                FROM ContentDocumentLink
                WHERE LinkedEntityId = :advisorId
                LIMIT 1

            ];

            if (!links.isEmpty()) {
                return links[0].ContentDocumentId;
            }

            return null;

        } catch (Exception e) {

            throw new AuraHandledException(e.getMessage());

        }

    }
// Re-Upload Advisor
@AuraEnabled
public static String reuploadRecord(Id recordId, String remarks) {

    try {

        if(recordId == null){
            throw new AuraHandledException('Record Id is required.');
        }

        if(String.isBlank(remarks)){
            throw new AuraHandledException('Please enter remarks.');
        }

        Financial_Advisor_Detail__c advisor = [

            SELECT Id,
                   Application_Status__c,
                   Document_Verification_Status__c,
                   Remarks__c
            FROM Financial_Advisor_Detail__c
            WHERE Id = :recordId
            LIMIT 1
        ];

        advisor.Remarks__c = remarks;

        if(advisor.Document_Verification_Status__c != 'Reupload Required'){

            advisor.Document_Verification_Status__c = 'Reupload Required';
            advisor.Application_Status__c = 'Re-Upload';

            update advisor;

            return 'Applicant marked for Re-Upload Successfully.';
        }

        advisor.Document_Verification_Status__c = 'Rejected';
        advisor.Application_Status__c = 'Rejected';

        update advisor;

        return 'Applicant Rejected Successfully.';

    }
    catch(Exception e){
        throw new AuraHandledException(e.getMessage());
    }
}
}