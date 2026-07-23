public class FinancialAdvisorTriggerHandler {
 
    public static void sendNotification(
        List<Financial_Advisor_Detail__c> newList,
        Map<Id, Financial_Advisor_Detail__c> oldMap
    ){
 
        for(Financial_Advisor_Detail__c advisor : newList){
 
            Financial_Advisor_Detail__c oldAdvisor = oldMap.get(advisor.Id);
 
            if(advisor.Application_Status__c != oldAdvisor.Application_Status__c){
 
                String templateName;
 
                if(advisor.Application_Status__c == 'Pending'){
                    templateName = 'Pending';
                }
                else if(advisor.Application_Status__c == 'Approved'){
                    templateName = 'Approved';
                }
                else if(advisor.Application_Status__c == 'Rejected'){
                    templateName = 'Rejected';
                }
                else{
                    continue;
                }
 
                String message =
                    TwilioWhatsAppService.getTemplateMessage(
                        templateName,
                        advisor.Name
                    );
 
                TwilioWhatsAppService.sendSMS(
                    advisor.Mobile_Phone__c,
                    message
                );
            }
        }
    }
}