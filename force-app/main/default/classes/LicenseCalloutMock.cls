@IsTest
global class LicenseCalloutMock implements HttpCalloutMock {

    global HTTPResponse respond(HTTPRequest req) {

        HttpResponse response = new HttpResponse();

        response.setStatusCode(200);

        response.setHeader('Content-Type', 'application/json');

        response.setBody(
        '[' +
        '{"id":"1",' +
        '"licenseNumber":"FINRA-100001",' +
        '"licenseType":"Series 7",' +
        '"issueDate":"2023-01-15",' +
        '"expirationDate":"2028-01-15",' +
        '"issuingAuthority":"FINRA"}' +
        ']'
        );

        return response;
    }
}