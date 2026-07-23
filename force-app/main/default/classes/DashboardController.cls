public with sharing class DashboardController {

    //=====================================================
    // Get Advisor Details
    //=====================================================

    @AuraEnabled(cacheable=true)
    public static Financial_Advisor_Detail__c getAdvisorDetails(Id advisorId){

        return [

            SELECT
                Id,
                First_Name__c,
                Last_Name__c,
                Email__c,
                Phone__c,
                Mobile_Phone__c,
                Date_of_Birth__c,
                Country__c,
                States__c,
                Years_of_Experience__c,
                License_Number__c,
                Issuing_Authority__c,
                ID_Proof_type__c,
                Application_Status__c,
                License_Verification_Status__c,
                Document_Verification_Status__c,
                Background_Verification_Status__c

            FROM Financial_Advisor_Detail__c

            WHERE Id = :advisorId

            LIMIT 1

        ];

    }

    //=====================================================
    // Get Uploaded Files
    //=====================================================

    @AuraEnabled(cacheable=true)
    public static List<ContentVersion> getAdvisorFiles(Id advisorId){

        List<ContentDocumentLink> links = [

            SELECT ContentDocumentId

            FROM ContentDocumentLink

            WHERE LinkedEntityId = :advisorId

            ORDER BY SystemModstamp DESC

        ];

        if(links.isEmpty()){

            return new List<ContentVersion>();

        }

        Set<Id> documentIds = new Set<Id>();

        for(ContentDocumentLink link : links){

            documentIds.add(link.ContentDocumentId);

        }

        return [

            SELECT
                Id,
                Title,
                FileExtension,
                ContentDocumentId,
                VersionNumber,
                CreatedDate

            FROM ContentVersion

            WHERE
                IsLatest = TRUE
                AND ContentDocumentId IN :documentIds

            ORDER BY CreatedDate DESC

        ];

    }

    //=====================================================
    // Re-upload Advisor Document
    //=====================================================

    @AuraEnabled
    public static String reUploadDocument(
        Id advisorId,
        String fileName,
        String base64Data
    ){

        try{

            if(advisorId == null){

                throw new AuraHandledException('Advisor Id is missing.');

            }

            if(String.isBlank(fileName)){

                throw new AuraHandledException('File Name is required.');

            }

            if(String.isBlank(base64Data)){

                throw new AuraHandledException('File data is required.');

            }

            deleteExistingFiles(advisorId);

            uploadFile(
                advisorId,
                fileName,
                base64Data
            );

            Financial_Advisor_Detail__c advisor = [

                SELECT Id,
                       Application_Status__c,
                       Document_Verification_Status__c

                FROM Financial_Advisor_Detail__c

                WHERE Id=:advisorId

                LIMIT 1

            ];

            advisor.Application_Status__c='Submitted';
            advisor.Document_Verification_Status__c='Pending';

            update advisor;

            return 'Success';

        }

        catch(Exception e){

            throw new AuraHandledException(e.getMessage());

        }

    }

    //=====================================================
    // Delete Existing Files
    //=====================================================

    private static void deleteExistingFiles(Id advisorId){

        List<ContentDocumentLink> links = [

            SELECT ContentDocumentId

            FROM ContentDocumentLink

            WHERE LinkedEntityId=:advisorId

        ];

        if(links.isEmpty()){

            return;

        }

        Set<Id> documentIds=new Set<Id>();

        for(ContentDocumentLink link:links){

            documentIds.add(link.ContentDocumentId);

        }

        List<ContentDocument> docs=[

            SELECT Id

            FROM ContentDocument

            WHERE Id IN :documentIds

        ];

        if(!docs.isEmpty()){

            delete docs;

        }

    }

    //=====================================================
    // Upload File
    //=====================================================

    private static void uploadFile(

        Id recordId,

        String fileName,

        String base64Data

    ){

        ContentVersion cv = new ContentVersion();

        cv.Title = fileName;

        cv.PathOnClient = fileName;

        cv.VersionData = EncodingUtil.base64Decode(base64Data);

        insert cv;

        cv = [

            SELECT ContentDocumentId

            FROM ContentVersion

            WHERE Id=:cv.Id

            LIMIT 1

        ];

        ContentDocumentLink link = new ContentDocumentLink();

        link.LinkedEntityId = recordId;

        link.ContentDocumentId = cv.ContentDocumentId;

        link.ShareType='V';

        link.Visibility='AllUsers';

        insert link;

    }

}