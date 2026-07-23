@istest
public class TestNew {
    
    @testSetup
    static void setupData() {

        // Advisor Person Account
        Account advisor = new Account(
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName()
                .get('Person Account').getRecordTypeId(),
            FirstName = 'John',
            LastName = 'Advisor',
            PersonEmail = 'advisor@test.com'
        );
        insert advisor;

        Contact advisorContact = [
            SELECT Id
            FROM Contact
            WHERE AccountId = :advisor.Id
            LIMIT 1
        ];

        // Customer Person Account
        Account customer = new Account(
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName()
                .get('Person Account').getRecordTypeId(),
            FirstName = 'Peter',
            LastName = 'Customer',
            PersonEmail = 'customer@test.com'
        );
        insert customer;

        // Create Community User for Advisor
        Profile p = [
            SELECT Id
            FROM Profile
            WHERE Name = 'Customer Community Plus Login User'
            LIMIT 1
        ];

        User advisorUser = new User(
            Alias='advusr',
            Email='advisoruser@test.com',
            EmailEncodingKey='UTF-8',
            LastName='Advisor',
            LanguageLocaleKey='en_US',
            LocaleSidKey='en_US',
            ProfileId=p.Id,
            TimeZoneSidKey='America/Los_Angeles',
            UserName='advisoruser'+System.currentTimeMillis()+'@test.com',
            ContactId=advisorContact.Id
        );
        insert advisorUser;

        // Insurance Policy
        InsurancePolicy policy = new InsurancePolicy();

        policy.Name = 'POL-1001';
        policy.NameInsuredId = customer.Id;
        policy.Financial_Advisor__c = advisorContact.Id;

        policy.Status = 'Active';

        policy.Insurance_Type__c = 'Life';

        policy.Coverage__c = 500000;

        policy.PremiumAmount = 2500;

        policy.Commission_Amount__c = 500;

        policy.ExpirationDate = System.today().addYears(1);

        insert policy;
    }

    //==============================================================
    // getMyCustomers()
    //==============================================================

    @isTest
    static void testGetMyCustomers() {

        User u = [
            SELECT Id
            FROM User
            WHERE ContactId != null
            LIMIT 1
        ];

        System.runAs(u){

            Test.startTest();

            List<MyCustomersController.CustomerListItem> result =
                MyCustomersController.getMyCustomers();

            Test.stopTest();

            System.assertEquals(1,result.size());

            System.assertEquals('Peter Customer',
                result[0].customerName);

            System.assertNotEquals(null,result[0].accountId);
        }
    }

    //==============================================================
    // getCustomerDetail()
    //==============================================================

    @isTest
    static void testGetCustomerDetail() {

        User u = [
            SELECT Id
            FROM User
            WHERE ContactId != null
            LIMIT 1
        ];

        Account customer = [
            SELECT Id
            FROM Account
            WHERE PersonEmail='customer@test.com'
            LIMIT 1
        ];

        System.runAs(u){

            Test.startTest();

            MyCustomersController.CustomerDetail detail =
                MyCustomersController.getCustomerDetail(customer.Id);

            Test.stopTest();

            System.assertEquals('Peter Customer',detail.customerName);

            System.assertEquals('customer@test.com',detail.email);

            System.assertEquals('Life',detail.insuranceType);

            System.assertEquals(500000,detail.coverage);

            System.assertEquals(2500,detail.premium);

            System.assertEquals(500,detail.commission);

            System.assertEquals('POL-1001',detail.policyNumber);

            System.assertEquals('Active',detail.status);

            System.assertNotEquals(null,detail.expiryDate);

        }

    }

    //==============================================================
    // Empty Customer List
    //==============================================================

    @isTest
    static void testGetMyCustomers_NoPolicies() {

        Account advisor = new Account(
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName()
                .get('Person Account').getRecordTypeId(),
            FirstName='New',
            LastName='Advisor',
            PersonEmail='newadvisor@test.com'
        );
        insert advisor;

        Contact c = [
            SELECT Id
            FROM Contact
            WHERE AccountId=:advisor.Id
            LIMIT 1
        ];

        Profile p = [
            SELECT Id
            FROM Profile
            WHERE Name='Customer Community Plus Login User'
            LIMIT 1
        ];

        User u = new User(
            Alias='newusr',
            Email='newadvisor@test.com',
            EmailEncodingKey='UTF-8',
            LastName='Advisor',
            LanguageLocaleKey='en_US',
            LocaleSidKey='en_US',
            ProfileId=p.Id,
            TimeZoneSidKey='America/Los_Angeles',
            UserName='newadvisor'+System.currentTimeMillis()+'@test.com',
            ContactId=c.Id
        );

        insert u;

        System.runAs(u){

            Test.startTest();

            List<MyCustomersController.CustomerListItem> listResult =
                MyCustomersController.getMyCustomers();

            Test.stopTest();

            System.assertEquals(0,listResult.size());

        }

    }

    //==============================================================
    // Customer Not Found
    //==============================================================

    @isTest
    static void testCustomerNotFound() {

        User u = [
            SELECT Id
            FROM User
            WHERE ContactId != null
            LIMIT 1
        ];

        Account fakeCustomer = new Account(
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName()
                .get('Person Account').getRecordTypeId(),
            FirstName='Fake',
            LastName='Customer',
            PersonEmail='fake@test.com'
        );

        insert fakeCustomer;

        System.runAs(u){

            Test.startTest();

            try{

                MyCustomersController.getCustomerDetail(fakeCustomer.Id);

                System.assert(false);

            }catch(Exception e){

                System.assert(
                    e.getMessage().contains('Customer not found')
                );

            }

            Test.stopTest();

        }

    }


}