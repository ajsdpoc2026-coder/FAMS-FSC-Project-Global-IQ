trigger FinancialAdvisorTrigger on Financial_Advisor_Detail__c (after update) 
{
    FinancialAdvisorTriggerHandler.sendNotification(Trigger.new, Trigger.oldMap);
}