public with sharing class LicenseVerificationQueueable implements Queueable, Database.AllowsCallouts {

    private List<Id> recordIds;

    public LicenseVerificationQueueable(List<Id> recordIds){
        this.recordIds = recordIds;
    }

    public void execute(QueueableContext qc){

        List<Financial_Advisor_Detail__c> advisorList = [

            SELECT Id,
                   License_Number__c,
                   License_Type__c,
                   Issue_Date__c,
                   Expiration_Date__c,
                   Issuing_Authority__c,
                   License_Verification_Status__c,
                   License_Verification_Date__c

            FROM Financial_Advisor_Detail__c

            WHERE Id IN :recordIds

        ];

        List<LicenseWrapper> apiLicenses = LicenseCalloutService.getLicenses();

        for(Financial_Advisor_Detail__c advisor : advisorList){

            Boolean isVerified = false;

            for(LicenseWrapper apiLicense : apiLicenses){

                if(advisor.License_Number__c == apiLicense.licenseNumber &&
                   advisor.Issuing_Authority__c == apiLicense.issuingAuthority){

                    advisor.License_Verification_Status__c = 'Verified';
                    advisor.License_Verification_Date__c = Date.today();

                    isVerified = true;
                    break;
                }

            }

            if(!isVerified){

                advisor.License_Verification_Status__c = 'Failed';
                advisor.License_Verification_Date__c = null;

            }

        }

        update advisorList;

    }

}