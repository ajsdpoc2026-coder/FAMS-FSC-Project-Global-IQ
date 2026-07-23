public with sharing class LicenseValidationController {

    @AuraEnabled(cacheable=false)
    public static Boolean validateLicense(String licenseNumber, String issuingAuthority) {

        // Get all licenses from MockAPI
        List<LicenseWrapper> apiLicenses = LicenseCalloutService.getLicenses();

        // Compare with user input
        for (LicenseWrapper apiLicense : apiLicenses) {

            if (apiLicense.licenseNumber == licenseNumber &&
                apiLicense.issuingAuthority == issuingAuthority) {

                return true;

            }

        }

        return false;
    }
}