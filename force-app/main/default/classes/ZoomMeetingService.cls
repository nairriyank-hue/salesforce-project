public class ZoomMeetingService {
    
    public static String createMeeting(String topic, Datetime startTime, Integer duration) {
        
        String token = ZoomAuthService.getAccessToken();
        
        HttpRequest req = new HttpRequest();
        req.setEndpoint('callout:Zoom_API/v2/users/me/meetings');
        req.setMethod('POST');
        
        req.setHeader('Authorization', 'Bearer ' + token);
        req.setHeader('Content-Type', 'application/json');
        
        Map<String, Object> body = new Map<String, Object>();
        body.put('topic', topic);
        body.put('type', 2);
        body.put('start_time',
                 StartTime.formatGMT('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'')
                );
        body.put('duration', duration);
        body.put('timezone', 'UTC');
        
        req.setBody(JSON.serialize(body));
        
        Http http = new Http();
        HttpResponse res = http.send(req);
        
        System.debug('Zoom Meeting Response: ' + res.getBody());
        
        return res.getBody();
    }
    
    
    public static void rescheduleMeeting(String meetingId, Datetime newStartTime, Integer newDuration) {
        
        String token = ZoomAuthService.getAccessToken();
        
        HttpRequest req = new HttpRequest();
        req.setEndpoint('callout:Zoom_API/v2/meetings/' + meetingId);
        req.setMethod('PATCH');
        
        req.setHeader('Authorization', 'Bearer ' + token);
        req.setHeader('Content-Type', 'application/json');
        
        Map<String, Object> body = new Map<String, Object>();
        
        String formattedTime = newStartTime.formatGMT(
            'yyyy-MM-dd\'T\'HH:mm:ss\'Z\''
        );
        
        body.put('start_time', formattedTime);
        body.put('duration', newDuration);
        body.put('timezone', 'UTC');
        
        req.setBody(JSON.serialize(body));
        
        Http http = new Http();
        HttpResponse res = http.send(req);
        
        System.debug('Zoom Reschedule Status Code: ' + res.getStatusCode());
        System.debug('Zoom Reschedule Response: ' + res.getBody());
        
        if(res.getStatusCode() != 204){
            throw new AuraHandledException(
                'Zoom Reschedule Failed → ' + res.getBody()
            );
        }
    }
    
    public static void cancelMeeting(String meetingId) {
        
        String token = ZoomAuthService.getAccessToken();
        
        HttpRequest req = new HttpRequest();
        req.setEndpoint('callout:Zoom_API/v2/meetings/' + meetingId);
        req.setMethod('DELETE');
        
        req.setHeader('Authorization', 'Bearer ' + token);
        
        Http http = new Http();
        http.send(req);
    }
}