public without sharing class FinancialAdvisorSignupController {

    @AuraEnabled
    public static Id registerAdvisor(
        Financial_Advisor_Detail__c advisor,
        String licenseFileName,
        String licenseBase64,
        String identityFileName,
        String identityBase64
    ) {
        try {
            if (advisor == null) {
                throw new AuraHandledException('Advisor data is missing.');
            }

            if (String.isBlank(advisor.Email__c)) {
                throw new AuraHandledException('Email is required.');
            }

            List<Financial_Advisor_Detail__c> existing = [
                SELECT Id
                FROM Financial_Advisor_Detail__c
                WHERE Email__c = :advisor.Email__c
                LIMIT 1
            ];

            if (!existing.isEmpty()) {
                throw new AuraHandledException('Email is already registered.');
            }

            advisor.Application_Status__c = String.isBlank(advisor.Application_Status__c)
                ? 'Submitted'
                : advisor.Application_Status__c;

            advisor.License_Verification_Status__c = String.isBlank(advisor.License_Verification_Status__c)
                ? 'Pending'
                : advisor.License_Verification_Status__c;

            advisor.Document_Verification_Status__c = String.isBlank(advisor.Document_Verification_Status__c)
                ? 'Pending'
                : advisor.Document_Verification_Status__c;

            advisor.Background_Verification_Status__c = String.isBlank(advisor.Background_Verification_Status__c)
                ? 'Pending'
                : advisor.Background_Verification_Status__c;

            insert advisor;

            if (!String.isBlank(licenseBase64) && !String.isBlank(licenseFileName)) {
                uploadFile(advisor.Id, licenseFileName, licenseBase64);
            }

            if (!String.isBlank(identityBase64) && !String.isBlank(identityFileName)) {
                uploadFile(advisor.Id, identityFileName, identityBase64);
            }

            return advisor.Id;
        }
        catch (AuraHandledException e) {
            throw e;
        }
        catch (DmlException e) {
            throw new AuraHandledException('DML Error: ' + e.getDmlMessage(0));
        }
        catch (Exception e) {
            throw new AuraHandledException('Error: ' + e.getMessage());
        }
    }

    private static void uploadFile(Id recordId, String fileName, String base64Data) {
        try {
            ContentVersion cv = new ContentVersion();
            cv.Title = fileName;
            cv.PathOnClient = fileName;
            cv.VersionData = EncodingUtil.base64Decode(base64Data);

            insert cv;

            ContentVersion insertedVersion = [
                SELECT Id, ContentDocumentId
                FROM ContentVersion
                WHERE Id = :cv.Id
                LIMIT 1
            ];

            ContentDocumentLink link = new ContentDocumentLink();
            link.LinkedEntityId = recordId;
            link.ContentDocumentId = insertedVersion.ContentDocumentId;
            link.ShareType = 'V';
            link.Visibility = 'AllUsers';

            insert link;
        }
        catch (AuraHandledException e) {
            throw e;
        }
        catch (DmlException e) {
            throw new AuraHandledException('File Upload DML Error: ' + e.getDmlMessage(0));
        }
        catch (Exception e) {
            throw new AuraHandledException('File Upload Error: ' + e.getMessage());
        }
    }
}