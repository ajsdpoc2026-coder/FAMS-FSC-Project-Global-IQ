@isTest
public class AdvisorEligibilityServiceTest {

    @isTest
    static void testAdvisorEligibilityService() {

        // Set Mock Response
        Test.setMock(HttpCalloutMock.class, new AdvisorEligibilityMock());

        Test.startTest();

        // Test getLicenseDetails()
        List<AdvisorEligibilityWrapper> licenseList =
            AdvisorEligibilityService.getLicenseDetails();

        System.assertNotEquals(null, licenseList);

        // Test getEligibleAdvisors()
        List<AdvisorEligibilityWrapper> eligibleList =
            AdvisorEligibilityService.getEligibleAdvisors('Life');

        System.assertNotEquals(null, eligibleList);

        // Test validateAdvisorLicense()
        Boolean isValid =
            AdvisorEligibilityService.validateAdvisorLicense(
                'LIC123',
                'Life'
            );

        System.assertEquals(true, isValid);

        Test.stopTest();
    }
}