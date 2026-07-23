public with sharing class ContactSearchController {

    @AuraEnabled(cacheable=true)
    public static List<Contact> searchContacts(String searchKey) {

        if(String.isBlank(searchKey)){
            return new List<Contact>();
        }

        String key = '%' + searchKey.trim() + '%';

        return [
            SELECT
                Id,
                Name,
                Email,
                Phone,
                MobilePhone,
                Reference_Number__c,
                SSN_Number__c,
                Date_of_Birth__c,
                Age__c,
                Years_of_Experience__c,
                Advisor_Status__c
            FROM Contact
            WHERE
                Name LIKE :key
                OR Reference_Number__c LIKE :key
            ORDER BY Name
        ];
    }
}