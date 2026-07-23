@isTest
private class AdvisorEligibilityWrapperTest {

    @isTest
    static void testWrapperCreation() {

        AdvisorEligibilityWrapper wrapper = new AdvisorEligibilityWrapper();

        wrapper.id = '1';
        wrapper.licenseNumber = 'LIC123';
        wrapper.licenseType = 'Life';
        wrapper.issueDate = '2025-01-01';
        wrapper.expirationDate = '2026-01-01';
        wrapper.issuingAuthority = 'State Authority';
        wrapper.advisorName = 'John Smith';
        wrapper.advisorEmail = 'john@example.com';
        wrapper.status = 'Active';
        wrapper.allowedInsuranceTypes = new List<String>{'Life', 'Health'};

        System.assertEquals('LIC123', wrapper.licenseNumber);
        System.assertEquals('John Smith', wrapper.advisorName);
        System.assertEquals(2, wrapper.allowedInsuranceTypes.size());
    }
}