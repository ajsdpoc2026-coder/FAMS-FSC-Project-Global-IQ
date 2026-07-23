/**
 * CustomerInsuranceReviewController
 * Controller for handling customer insurance review actions.
 */
public without sharing class CustomerInsuranceReviewController {

    /*
    ============================================================
    Wrapper Class
    ============================================================
    */

    /**
     * CustomerWrapper
     *
     * Wrapper class used to transport customer insurance review data between
     * Apex and Lightning (Aura) components. Fields are annotated with
     * @AuraEnabled to allow serialization to the client.
     */
    public class CustomerWrapper{

        @AuraEnabled public Id recordId;

        @AuraEnabled public String applicationNumber;

        @AuraEnabled public String customerName;

        @AuraEnabled public String insuranceType;

        @AuraEnabled public Decimal requestedCoverage;

        @AuraEnabled public String status;

        @AuraEnabled public Id advisorId;

    }

        /*
    ============================================================
    Get My Applicants
    ============================================================
    */

    /**
     * Retrieves a list of applicants (CustomerWrapper) associated with the current
     * logged-in user's contact. Ensures appropriate object access before querying.
     *
     * @return List<CustomerWrapper> list of customer wrapper records for the current user's applicants
     */
    @AuraEnabled(cacheable=false)
    public static List<CustomerWrapper> getMyApplicants() {

    List<CustomerWrapper> wrapperList = new List<CustomerWrapper>();
system.debug('User ID: ' + UserInfo.getUserId());
    // Ensure running user has access to User and Customer_Insurance_Details__c objects
    system.debug(!Schema.sObjectType.User.isAccessible());
    system.debug(!Schema.sObjectType.Customer_Insurance_Details__c.isAccessible());

    if (!Schema.sObjectType.User.isAccessible() || !Schema.sObjectType.Customer_Insurance_Details__c.isAccessible()) {
        return wrapperList;
    }

    // Get logged-in user's Contact Id
    User currentUser = [
        SELECT ContactId
        FROM User
        WHERE Id = :UserInfo.getUserId()
        LIMIT 1
    ];

    if (currentUser.ContactId == null) {
        return wrapperList;
    }

    List<Customer_Insurance_Details__c> customerList = [

        SELECT
            Id,
            Name,
            First_Name__c,
            Last_Name__c,
            Insurance_Type__c,
            Requested_Coverage_Amount__c,
            Status__c,
            Financial_Advisor__c

        FROM Customer_Insurance_Details__c

        WHERE Financial_Advisor__c = :currentUser.ContactId

        AND Status__c = 'Under Review'

        ORDER BY CreatedDate DESC
    ];

    for (Customer_Insurance_Details__c customer : customerList) {

        CustomerWrapper wrap = new CustomerWrapper();

        wrap.recordId = customer.Id;
        wrap.applicationNumber = customer.Name;
        wrap.customerName = customer.First_Name__c + ' ' + customer.Last_Name__c;
        wrap.insuranceType = customer.Insurance_Type__c;
        wrap.requestedCoverage = customer.Requested_Coverage_Amount__c;
        wrap.status = customer.Status__c;
        wrap.advisorId = customer.Financial_Advisor__c;

        wrapperList.add(wrap);
    }

    return wrapperList;
}

        /*
    ============================================================
    Get Customer Insurance Details
    ============================================================
    */

    @AuraEnabled(cacheable=true)
public static Customer_Insurance_Details__c getCustomerDetails(Id recordId){

    System.debug('Current User: ' + UserInfo.getUserId());
    System.debug('Record Id: ' + recordId);

    List<Customer_Insurance_Details__c> records = [
        SELECT
            First_Name__c,
    Last_Name__c,
    Email__c,
    Mobile_Phone__c,
    Date_of_Birth__c,
    Gender__c,
    SSN_Number__c,
    Occupation__c,
    Insurance_Type__c,
    Requested_Coverage_Amount__c,
    Policy_Term__c,
    Preferred_Start_Date__c,
    Beneficiary_Name__c,
    Beneficiary_Relationship__c


        FROM Customer_Insurance_Details__c
        WHERE Id = :recordId
    ];

    System.debug('Records Found: ' + records.size());

    if(records.isEmpty()){
        throw new AuraHandledException(
            'No record found. User: ' + UserInfo.getUserId() +
            ' RecordId: ' + recordId
        );
    }

    return records[0];
}

        /*
    ============================================================
    Update Advisor Decision
    ============================================================
    */

    @AuraEnabled
    public static String updateAdvisorDecision(

        Id recordId,

        Decimal approvedCoverage,

        Decimal premiumAmount,

        Date policyEffectiveDate,

        Date policyExpirationDate,

        Decimal commissionPercentage,

        Decimal commissionAmount,

        String underwritingNotes

    ){

        try{

            Customer_Insurance_Details__c customer = [

                SELECT

                    Id,

                    Approved_Coverage__c,

                    Premium_Amount__c,

                    Policy_Effective_Date__c,

                    Policy_Expiration_Date__c,

                    Commission__c,

                    Commission_Amount__c,

                    Underwriting_Notes__c

                FROM Customer_Insurance_Details__c

                WHERE Id = :recordId

                LIMIT 1

            ];

            customer.Approved_Coverage__c = approvedCoverage;

            customer.Premium_Amount__c = premiumAmount;

            customer.Policy_Effective_Date__c = policyEffectiveDate;

            customer.Policy_Expiration_Date__c = policyExpirationDate;

            customer.Commission__c = commissionPercentage;

            customer.Commission_Amount__c = commissionAmount;

            customer.Underwriting_Notes__c = underwritingNotes;

            update customer;

            return 'SUCCESS';

        }
        catch(Exception ex){

            throw new AuraHandledException(ex.getMessage());

        }

    }

    /*
============================================================
Approve Customer
============================================================
*/

@AuraEnabled
public static String approveCustomer(

    Id recordId,

    Decimal approvedCoverage,

    Decimal premiumAmount,

    Date policyEffectiveDate,

    Date policyExpirationDate,

    String underwritingNotes

){

    try{

        Customer_Insurance_Details__c customer = [

            SELECT
                Id,
                Status__c
            FROM Customer_Insurance_Details__c
            WHERE Id = :recordId
            LIMIT 1

        ];

        customer.Approved_Coverage__c = approvedCoverage;
        customer.Premium_Amount__c = premiumAmount;
        customer.Policy_Effective_Date__c = policyEffectiveDate;
        customer.Policy_Expiration_Date__c = policyExpirationDate;
        customer.Underwriting_Notes__c = underwritingNotes;

        customer.Status__c = 'Approved';

        update customer;

        return 'SUCCESS';

    }

    catch(Exception ex){

        throw new AuraHandledException(ex.getMessage());

    }

}
/*
============================================================
Reject Customer
============================================================
*/

@AuraEnabled
public static String rejectCustomer(

    Id recordId,

    String remarks

){

    try{

        Customer_Insurance_Details__c customer = [

            SELECT

                Id,

                Status__c,

                Underwriting_Notes__c

            FROM Customer_Insurance_Details__c

            WHERE Id = :recordId

            LIMIT 1

        ];

        customer.Status__c = 'Rejected';

        customer.Underwriting_Notes__c = remarks;

        update customer;

        return 'SUCCESS';

    }
    catch(Exception ex){

        throw new AuraHandledException(ex.getMessage());

    }

}

/*
============================================================
Create Person Account
============================================================
*/



/*
============================================================
Create Insurance Policy
============================================================
*/


}