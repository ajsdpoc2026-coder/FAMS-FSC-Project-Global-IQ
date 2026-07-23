public with sharing  class LicenseCalloutService {
    public static List<LicenseWrapper> getLicenses() {

        Http http = new Http();
        HttpRequest request = new HttpRequest();

        // Named Credential
        request.setEndpoint('callout:License_Verification_API/licenses');
        request.setMethod('GET');
        request.setHeader('Content-Type', 'application/json');

        HttpResponse response = http.send(request);

        if (response.getStatusCode() == 200) {

            return (List<LicenseWrapper>) JSON.deserialize(
                response.getBody(),
                List<LicenseWrapper>.class
            );

        } else {

            System.debug('Error : ' + response.getStatus());
            return new List<LicenseWrapper>();

        }
    }

}