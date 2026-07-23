public with sharing class AdvisorDashboardController {

    @AuraEnabled(cacheable=true)
    public static Financial_Advisor_Detail__c getAdvisorApplication(String email) {

        if(String.isBlank(email)){
            return null;
        }

        List<Financial_Advisor_Detail__c> advisorList = [
            SELECT
                Id,
                Name,
                First_Name__c,
                Last_Name__c,
                Email__c,
                Application_Number__c,
                Submission_Date__c,
                Application_Status__c,
                Document_Verification_Status__c,
                License_Verification_Status__c,
                Background_Verification_Status__c,
                Remarks__c,
                Rejection_Reason__c
            FROM Financial_Advisor_Detail__c
            WHERE Email__c = :email
            LIMIT 1
        ];

        if(advisorList.isEmpty()){
            return null;
        }

        return advisorList[0];
    }
}