public with sharing class PortalHeaderController {

    @AuraEnabled(cacheable=true)
    public static String getLoggedInUser() {

        User u = [
            SELECT Id, Name
            FROM User
            WHERE Id = :UserInfo.getUserId()
        ];

        return u.Name;
    }
}