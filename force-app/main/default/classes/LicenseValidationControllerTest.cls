@IsTest
private class LicenseValidationControllerTest {

    @IsTest
    static void testValidLicense() {

        Test.setMock(HttpCalloutMock.class, new LicenseCalloutMock());

        Test.startTest();

        Boolean result =
            LicenseValidationController.validateLicense(

                'FINRA-100001',

                'FINRA'

            );

        Test.stopTest();

        System.assertEquals(true, result);

    }

    @IsTest
    static void testInvalidLicense() {

        Test.setMock(HttpCalloutMock.class, new LicenseCalloutMock());

        Test.startTest();

        Boolean result =
            LicenseValidationController.validateLicense(

                'INVALID123',

                'FINRA'

            );

        Test.stopTest();

        System.assertEquals(false, result);

    }

    @IsTest
    static void testWrongAuthority() {

        Test.setMock(HttpCalloutMock.class, new LicenseCalloutMock());

        Test.startTest();

        Boolean result =
            LicenseValidationController.validateLicense(

                'FINRA-100001',

                'SEC'

            );

        Test.stopTest();

        System.assertEquals(false, result);

    }
}