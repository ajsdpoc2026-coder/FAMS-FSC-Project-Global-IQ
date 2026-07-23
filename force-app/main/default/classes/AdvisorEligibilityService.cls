public with sharing class AdvisorEligibilityService {

    /*
     * Get all License Details from Mock API
     */
    public static List<AdvisorEligibilityWrapper> getLicenseDetails() {

    HttpRequest req = new HttpRequest();

    req.setEndpoint('callout:License_Certification_Verification_API/licenseVerification');
    req.setMethod('GET');

    Http http = new Http();
    HttpResponse res = http.send(req);

    System.debug('STATUS CODE = ' + res.getStatusCode());
    System.debug('BODY = ' + res.getBody());

    if(res.getStatusCode()==200){

        return (List<AdvisorEligibilityWrapper>)
            JSON.deserialize(
                res.getBody(),
                List<AdvisorEligibilityWrapper>.class
            );

    }

    return new List<AdvisorEligibilityWrapper>();
}


    /*
     * Return advisors eligible for selected insurance
     */
    @AuraEnabled(cacheable=true)
    public static List<AdvisorEligibilityWrapper> getEligibleAdvisors(String insuranceType){

        List<AdvisorEligibilityWrapper> eligible =
            new List<AdvisorEligibilityWrapper>();

        List<AdvisorEligibilityWrapper> allLicenses =
            getLicenseDetails();

        for(AdvisorEligibilityWrapper advisor : allLicenses){

            if(
                advisor.status == 'Active'
                &&
                advisor.allowedInsuranceTypes != null
                &&
                advisor.allowedInsuranceTypes.contains(insuranceType)
            ){

                eligible.add(advisor);

            }

        }

        return eligible;

    }


    /*
     * Validate advisor before policy save
     */
    @AuraEnabled
    public static Boolean validateAdvisorLicense(
        String licenseNumber,
        String insuranceType
    ){

        List<AdvisorEligibilityWrapper> allLicenses =
            getLicenseDetails();

        for(AdvisorEligibilityWrapper advisor : allLicenses){

            if(advisor.licenseNumber == licenseNumber){

                if(
                    advisor.status == 'Active'
                    &&
                    advisor.allowedInsuranceTypes.contains(insuranceType)
                ){

                    return true;

                }

            }

        }

        return false;

    }

}