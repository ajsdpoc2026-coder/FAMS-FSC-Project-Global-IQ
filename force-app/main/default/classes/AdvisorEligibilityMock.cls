@isTest
global class AdvisorEligibilityMock implements HttpCalloutMock {

    global HTTPResponse respond(HTTPRequest req) {

        HttpResponse res = new HttpResponse();

        res.setStatusCode(200);
        res.setHeader('Content-Type', 'application/json');

        String jsonResponse =
        '[' +
        '{' +
        '"id":"1",' +
        '"licenseNumber":"LIC123",' +
        '"licenseType":"Life",' +
        '"issueDate":"2025-01-01",' +
        '"expirationDate":"2026-01-01",' +
        '"issuingAuthority":"State Authority",' +
        '"advisorName":"John Smith",' +
        '"advisorEmail":"john@example.com",' +
        '"status":"Active",' +
        '"allowedInsuranceTypes":["Life","Health"]' +
        '},' +
        '{' +
        '"id":"2",' +
        '"licenseNumber":"LIC456",' +
        '"licenseType":"Vehicle",' +
        '"issueDate":"2025-02-01",' +
        '"expirationDate":"2026-02-01",' +
        '"issuingAuthority":"State Authority",' +
        '"advisorName":"David",' +
        '"advisorEmail":"david@example.com",' +
        '"status":"Inactive",' +
        '"allowedInsuranceTypes":["Vehicle"]' +
        '}' +
        ']';

        res.setBody(jsonResponse);

        return res;
    }
}