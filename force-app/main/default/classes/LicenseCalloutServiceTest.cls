@IsTest
private class LicenseCalloutServiceTest {

    @IsTest
    static void testGetLicenses() {

        Test.setMock(HttpCalloutMock.class, new LicenseCalloutMock());

        Test.startTest();

        List<LicenseWrapper> licenses =
            LicenseCalloutService.getLicenses();

        Test.stopTest();

        System.assertNotEquals(null, licenses);

        System.assertEquals(1, licenses.size());

        System.assertEquals(
            'FINRA-100001',
            licenses[0].licenseNumber
        );

        System.assertEquals(
            'FINRA',
            licenses[0].issuingAuthority
        );
    }
}