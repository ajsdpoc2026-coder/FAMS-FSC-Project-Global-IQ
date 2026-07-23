public with sharing class ApplicationFormController {

    /*
    ============================================================
    Submit Customer Insurance Application
    ============================================================
    */

    @AuraEnabled
    public static String submitApplication(Customer_Insurance_Details__c customer) {

        try {

            // Validate input
            if (customer == null) {
                throw new AuraHandledException('Application details are missing.');
            }

            // Duplicate Email Check
            if (!String.isBlank(customer.Email__c)) {

                List<Customer_Insurance_Details__c> existing = [
                    SELECT Id
                    FROM Customer_Insurance_Details__c
                    WHERE Email__c = :customer.Email__c
                    LIMIT 1
                ];

                if (!existing.isEmpty()) {
                    throw new AuraHandledException(
                        'Applicant already exists.'
                    );
                }
            }

            // Default Values
            customer.Status__c = 'Under Review';
            customer.Submitted_Date__c = System.now();

            // Insert Record
            insert customer;

            return 'SUCCESS';

        } catch (AuraHandledException ex) {

            throw ex;

        } catch (Exception ex) {

            throw new AuraHandledException(
                'Unable to submit the application. ' + ex.getMessage()
            );
        }
    }

    /*
    ============================================================
    Get Eligible Financial Advisors
    ============================================================
    */

    public class AdvisorOption {
        @AuraEnabled public Id contactId;
        @AuraEnabled public String contactName;
    }

    @AuraEnabled(cacheable=true)
    public static List<AdvisorOption> getEligibleAdvisors(String insuranceType) {

        List<AdvisorOption> options = new List<AdvisorOption>();

        List<AdvisorEligibilityWrapper> advisors =
            AdvisorEligibilityService.getEligibleAdvisors(insuranceType);

        Set<String> emails = new Set<String>();

        for (AdvisorEligibilityWrapper advisor : advisors) {

            if (!String.isBlank(advisor.advisorEmail)) {
                emails.add(advisor.advisorEmail);
            }
        }

        for (Contact c : [
            SELECT Id, Name, Email
            FROM Contact
            WHERE Email IN :emails
        ]) {

            AdvisorOption op = new AdvisorOption();

            op.contactId = c.Id;
            op.contactName = c.Name;

            options.add(op);

        }

        return options;

    }
}