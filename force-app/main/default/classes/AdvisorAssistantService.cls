public with sharing class AdvisorAssistantService {

    //====================================================
    // MAIN METHOD
    //====================================================

    public static String processRequest(
        String requestType,
        String city,
        String customerName
    ){

        Id advisorContactId = getAdvisorContactId();

        if(advisorContactId == null){
            return 'Unable to identify the logged in advisor.';
        }

        if(requestType == 'MY_CUSTOMERS'){
            return getMyCustomers(advisorContactId);
        }

        if(requestType == 'SEARCH_CITY'){
            return getCustomersByCity(advisorContactId, city);
        }

        if(requestType == 'SEARCH_CUSTOMER'){
            return getCustomerByName(advisorContactId, customerName);
        }

        if(requestType == 'PENDING_APPLICATIONS'){
            return getPendingApplications(advisorContactId);
        }

        return 'Unknown request.';
    }

    //====================================================
    // GET LOGGED IN ADVISOR
    //====================================================

    private static Id getAdvisorContactId(){

        User u = [

            SELECT ContactId

            FROM User

            WHERE Id=:UserInfo.getUserId()

            LIMIT 1

        ];

        return u.ContactId;

    }

    //====================================================
    // SHOW MY CUSTOMERS
    //====================================================

    private static String getMyCustomers(Id advisorId){

        List<Customer_Insurance_Details__c> customers=[

            SELECT

            First_Name__c,
            Last_Name__c,
            Email__c,
            Mobile_Phone__c,
            City__c,
            Insurance_Type__c,
            Status__c

            FROM Customer_Insurance_Details__c

            WHERE Financial_Advisor__c=:advisorId

            ORDER BY CreatedDate DESC

        ];

        if(customers.isEmpty()){

            return 'No customers are assigned to you.';

        }

        String response='';

        Integer i=1;

        for(Customer_Insurance_Details__c c:customers){

            response+=i+'. '+c.First_Name__c+' '+c.Last_Name__c+'\n';

            response+='Email : '+c.Email__c+'\n';

            response+='Phone : '+c.Mobile_Phone__c+'\n';

            response+='City : '+c.City__c+'\n';

            response+='Insurance : '+c.Insurance_Type__c+'\n';

            response+='Status : '+c.Status__c+'\n\n';

            i++;

        }

        return response;

    }

    //====================================================
    // SEARCH BY CITY
    //====================================================

    private static String getCustomersByCity(
        Id advisorId,
        String city
    ){

        List<Customer_Insurance_Details__c> customers=[

            SELECT

            First_Name__c,
            Last_Name__c,
            Email__c,
            Mobile_Phone__c,
            City__c,
            Insurance_Type__c,
            Status__c

            FROM Customer_Insurance_Details__c

            WHERE Financial_Advisor__c=:advisorId

            AND City__c=:city

            ORDER BY First_Name__c

        ];

        if(customers.isEmpty()){

            return 'No customers found in '+city+'.';

        }

        String response='';

        response='Customers in '+city+'\n\n';

        Integer i=1;

        for(Customer_Insurance_Details__c c:customers){

            response+=i+'. '+c.First_Name__c+' '+c.Last_Name__c+'\n';

            response+='Insurance : '+c.Insurance_Type__c+'\n';

            response+='Status : '+c.Status__c+'\n\n';

            i++;

        }

        return response;

    }

    //====================================================
    // SEARCH CUSTOMER
    //====================================================

    private static String getCustomerByName(
        Id advisorId,
        String customerName
    ){

        List<Customer_Insurance_Details__c> customers=[

            SELECT

            First_Name__c,
            Last_Name__c,
            Email__c,
            Mobile_Phone__c,
            City__c,
            Insurance_Type__c,
            Status__c

            FROM Customer_Insurance_Details__c

            WHERE Financial_Advisor__c=:advisorId

            AND
            (
                First_Name__c LIKE :('%'+customerName+'%')
                OR
                Last_Name__c LIKE :('%'+customerName+'%')
            )

        ];

        if(customers.isEmpty()){

            return 'No customer found with name '+customerName+'.';

        }

        String response='';

        for(Customer_Insurance_Details__c c:customers){

            response+='Customer Name : '+c.First_Name__c+' '+c.Last_Name__c+'\n';

            response+='Email : '+c.Email__c+'\n';

            response+='Phone : '+c.Mobile_Phone__c+'\n';

            response+='City : '+c.City__c+'\n';

            response+='Insurance : '+c.Insurance_Type__c+'\n';

            response+='Application Status : '+c.Status__c+'\n\n';

        }

        return response;

    }

    //====================================================
    // PENDING APPLICATIONS
    //====================================================

    private static String getPendingApplications(
        Id advisorId
    ){

        List<Customer_Insurance_Details__c> customers=[

            SELECT

            First_Name__c,
            Last_Name__c,
            Insurance_Type__c,
            Status__c

            FROM Customer_Insurance_Details__c

            WHERE Financial_Advisor__c=:advisorId

            AND

            Status__c IN
            (
                'Submitted',
                'Under Review'
            )

            ORDER BY CreatedDate DESC

        ];

        if(customers.isEmpty()){

            return 'There are no pending applications.';

        }

        String response='Pending Applications\n\n';

        Integer i=1;

        for(Customer_Insurance_Details__c c:customers){

            response+=i+'. '+c.First_Name__c+' '+c.Last_Name__c+'\n';

            response+='Insurance : '+c.Insurance_Type__c+'\n';

            response+='Status : '+c.Status__c+'\n\n';

            i++;

        }

        return response;

    }

}