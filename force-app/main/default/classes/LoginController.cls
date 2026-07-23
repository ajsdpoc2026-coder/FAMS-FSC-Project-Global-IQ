public without sharing class LoginController {

    public class LoginResponse {
        @AuraEnabled public Boolean success;
        @AuraEnabled public String message;
        @AuraEnabled public Id advisorId;
        @AuraEnabled public String advisorName;
    }

    @AuraEnabled
    public static LoginResponse loginAdvisor(String email, String password) {

        LoginResponse response = new LoginResponse();

        try {

            // Trim user inputs
            email = email == null ? null : email.trim();
            password = password == null ? null : password.trim();

            System.debug('================ LOGIN DEBUG START ================');
            System.debug('Email Received    : [' + email + ']');
            System.debug('Password Received : [' + password + ']');

            List<Financial_Advisor_Detail__c> advisors = [
    SELECT Id,
           Email__c,
           Password__c
    FROM Financial_Advisor_Detail__c
    LIMIT 10
];

System.debug('Total Records = ' + advisors.size());

for(Financial_Advisor_Detail__c a : advisors){
    System.debug('Email = ' + a.Email__c);
}

            System.debug('Records Found : ' + advisors.size());

            if (!advisors.isEmpty()) {

                System.debug('Database Email    : [' + advisors[0].Email__c + ']');
                System.debug('Database Password : [' + advisors[0].Password__c + ']');

            }

            // Email not found
            if (advisors.isEmpty()) {

                response.success = false;
                response.message = 'Email is not registered.';

                System.debug('RESULT : EMAIL NOT FOUND');
                System.debug('================ LOGIN DEBUG END ================');

                return response;
            }

            Financial_Advisor_Detail__c advisor = advisors[0];

            // Password Validation
            if (advisor.Password__c != password) {

                response.success = false;
                response.message = 'Invalid Password.';

                System.debug('RESULT : PASSWORD MISMATCH');
                System.debug('Entered Password : [' + password + ']');
                System.debug('Stored Password  : [' + advisor.Password__c + ']');
                System.debug('================ LOGIN DEBUG END ================');

                return response;
            }

            // Login Success
            response.success = true;
            response.message = 'Login Successful.';
            response.advisorId = advisor.Id;
            response.advisorName = advisor.First_Name__c + ' ' + advisor.Last_Name__c;

            System.debug('RESULT : LOGIN SUCCESS');
            System.debug('Advisor Id   : ' + advisor.Id);
            System.debug('Advisor Name : ' + response.advisorName);
            System.debug('================ LOGIN DEBUG END ================');

            return response;

        } catch (Exception e) {

            System.debug('================ LOGIN ERROR ================');
            System.debug('Exception Message : ' + e.getMessage());
            System.debug('Line Number       : ' + e.getLineNumber());
            System.debug('Stack Trace       : ' + e.getStackTraceString());
            System.debug('=============================================');

            response.success = false;
            response.message = e.getMessage();

            return response;
        }
    }
}