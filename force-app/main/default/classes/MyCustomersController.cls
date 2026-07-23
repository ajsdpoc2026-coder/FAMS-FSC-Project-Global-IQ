public with sharing class MyCustomersController {

    //==========================================================
    // WRAPPER CLASSES
    //==========================================================

    public class CustomerListItem {

        @AuraEnabled
        public Id accountId;

        @AuraEnabled
        public String customerName;

    }

    public class CustomerDetail {

        @AuraEnabled
        public String customerName;

        @AuraEnabled
        public String email;

        @AuraEnabled
        public String insuranceType;

        @AuraEnabled
        public Decimal coverage;

        @AuraEnabled
        public Decimal premium;

        @AuraEnabled
        public Decimal commission;

        @AuraEnabled
        public Date expiryDate;

        @AuraEnabled
        public String policyNumber;

        @AuraEnabled
        public String status;

    }

    //==========================================================
    // MY CUSTOMERS
    //==========================================================

    @AuraEnabled(cacheable=true)
    public static List<CustomerListItem> getMyCustomers() {

        Id currentContactId = getCurrentUserContactId();

        if(currentContactId == null){
            return new List<CustomerListItem>();
        }

        List<InsurancePolicy> policyList = [

            SELECT
                NameInsuredId,
                NameInsured.FirstName,
                NameInsured.LastName

            FROM InsurancePolicy

            WHERE Financial_Advisor__c = :currentContactId
            AND NameInsuredId != null

            ORDER BY NameInsured.LastName ASC

        ];

        List<CustomerListItem> results = new List<CustomerListItem>();

        Set<Id> accountIds = new Set<Id>();

        for(InsurancePolicy policy : policyList){

            if(accountIds.contains(policy.NameInsuredId)){
                continue;
            }

            accountIds.add(policy.NameInsuredId);

            CustomerListItem item = new CustomerListItem();

            item.accountId = policy.NameInsuredId;

            String firstName = policy.NameInsured.FirstName == null
                ? ''
                : policy.NameInsured.FirstName;

            String lastName = policy.NameInsured.LastName == null
                ? ''
                : policy.NameInsured.LastName;

            item.customerName = (firstName + ' ' + lastName).trim();

            results.add(item);

        }

        return results;

    }

    //==========================================================
    // CUSTOMER DETAIL
    //==========================================================

    @AuraEnabled(cacheable=true)
    public static CustomerDetail getCustomerDetail(Id accountId){

        Id currentContactId = getCurrentUserContactId();

        if(currentContactId == null){
            throw new AuraHandledException('Access Denied');
        }

        List<InsurancePolicy> policyList = [

            SELECT

                Name,
                Status,
                ExpirationDate,

                NameInsured.FirstName,
                NameInsured.LastName,
                NameInsured.PersonEmail,

                Insurance_Type__c,
                Coverage__c,
                PremiumAmount,
                Commission_Amount__c,

                Financial_Advisor__c

            FROM InsurancePolicy

            WHERE NameInsuredId = :accountId
            AND Financial_Advisor__c = :currentContactId

            ORDER BY CreatedDate DESC

            LIMIT 1

        ];

        if(policyList.isEmpty()){
            throw new AuraHandledException('Customer not found.');
        }

        InsurancePolicy policy = policyList[0];

        CustomerDetail detail = new CustomerDetail();

        String firstName = policy.NameInsured.FirstName == null
            ? ''
            : policy.NameInsured.FirstName;

        String lastName = policy.NameInsured.LastName == null
            ? ''
            : policy.NameInsured.LastName;

        detail.customerName = (firstName + ' ' + lastName).trim();

        detail.email = policy.NameInsured.PersonEmail;

        detail.insuranceType = policy.Insurance_Type__c;

        detail.coverage = policy.Coverage__c;

        detail.premium = policy.PremiumAmount;

        detail.commission = policy.Commission_Amount__c;

        detail.policyNumber = policy.Name;

        detail.status = policy.Status;

        if(policy.ExpirationDate != null){
            detail.expiryDate = policy.ExpirationDate.date();
        }

        return detail;

    }

    //==========================================================
    // CURRENT USER CONTACT
    //==========================================================
    private static Id getCurrentUserContactId(){

        User currentUser = [

            SELECT ContactId

            FROM User

            WHERE Id = :UserInfo.getUserId()

            LIMIT 1

        ];

        return currentUser.ContactId;

    }

}