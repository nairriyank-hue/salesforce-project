public class ZoomAuthService {

    public static String getAccessToken() {

        // Fetch credentials from Custom Metadata
        Zoom_Config__mdt config = Zoom_Config__mdt.getInstance('Default');

        String clientId = config.Client_ID__c;
        String clientSecret = config.Client_Secret__c;
        String accountId = config.Account_ID__c;

        HttpRequest req = new HttpRequest();
        req.setEndpoint(
            'https://zoom.us/oauth/token?grant_type=account_credentials&account_id=' + accountId
        );
        req.setMethod('POST');

        String authHeader = 'Basic ' + EncodingUtil.base64Encode(
            Blob.valueOf(clientId + ':' + clientSecret)
        );

        req.setHeader('Authorization', authHeader);

        Http http = new Http();
        HttpResponse res = http.send(req);

        System.debug('Zoom Token Response: ' + res.getBody());

        Map<String, Object> response =
            (Map<String, Object>) JSON.deserializeUntyped(res.getBody());

        return (String) response.get('access_token');
    }
}