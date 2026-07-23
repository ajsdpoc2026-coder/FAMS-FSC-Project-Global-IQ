public with sharing class CreateCommunityUserQueueable implements Queueable {

    private Set<Id> contactIds;

    public CreateCommunityUserQueueable(Set<Id> contactIds) {
        this.contactIds = contactIds;
    }

    public void execute(QueueableContext qc) {

        // Get your cloned profile
        Profile communityProfile = [
            SELECT Id
            FROM Profile
            WHERE Name = 'Customer Community Plus Login Clone'
            LIMIT 1
        ];

        // Get all Contacts
        List<Contact> contacts = [
            SELECT Id,
                   FirstName,
                   LastName,
                   Email,
                   AccountId
            FROM Contact
            WHERE Id IN :contactIds
        ];

        List<User> usersToInsert = new List<User>();

        for(Contact con : contacts){

            // Skip if mandatory values are missing
            if(con.Email == null || con.AccountId == null){
                continue;
            }

            // Check whether user already exists
            List<User> existingUsers = [
                SELECT Id
                FROM User
                WHERE ContactId = :con.Id
                LIMIT 1
            ];

            if(!existingUsers.isEmpty()){
                continue;
            }

            User u = new User();

            u.FirstName = con.FirstName;
            u.LastName = String.isBlank(con.LastName) ? 'Customer' : con.LastName;
            u.Email = con.Email;

            // Username must be globally unique
            u.Username = con.Email + '.' + DateTime.now().getTime();

            // Alias (max 8 chars)
            String aliasValue = (con.FirstName == null ? 'Cust' : con.FirstName);

            if(aliasValue.length() > 8){
                aliasValue = aliasValue.substring(0,8);
            }

            u.Alias = aliasValue;

            // Community nickname must be unique
            u.CommunityNickname =
                aliasValue + String.valueOf(DateTime.now().getTime());

            u.ProfileId = communityProfile.Id;
            u.ContactId = con.Id;

            u.EmailEncodingKey = 'UTF-8';
            u.LanguageLocaleKey = 'en_US';
            u.LocaleSidKey = 'en_US';
            u.TimeZoneSidKey = 'Asia/Kolkata';

            u.IsActive = true;

            usersToInsert.add(u);
        }

        if(!usersToInsert.isEmpty()){

            insert usersToInsert;

            // Send password reset email
            for(User usr : usersToInsert){

                System.resetPassword(usr.Id, true);

            }
        }
    }
}