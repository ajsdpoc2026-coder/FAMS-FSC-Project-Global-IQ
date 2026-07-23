public with sharing class CreateCommunityUserInvocable {

    public class ContactRequest {

        @InvocableVariable(required=true)
        public Id contactId;

    }

    @InvocableMethod(label='Create Experience Cloud User'
                     description='Creates a Customer Community Plus Login User')
    public static void createCommunityUser(List<ContactRequest> requests) {

        Set<Id> contactIds = new Set<Id>();

        for(ContactRequest req : requests){

            if(req.contactId != null){

                contactIds.add(req.contactId);

            }

        }

        if(contactIds.isEmpty()){

            return;

        }

        System.enqueueJob(new CreateCommunityUserQueueable(contactIds));

    }

}