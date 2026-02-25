public with sharing class ZoomMeetingController {
    
    @AuraEnabled
    public static Zoom_Meeting__c scheduleMeeting(String topic, Datetime startTime, Integer duration) {
        
        String response = ZoomMeetingService.createMeeting(topic, startTime, duration);
        
        Map<String, Object> data =
            (Map<String, Object>) JSON.deserializeUntyped(response);
        
        Zoom_Meeting__c meeting = new Zoom_Meeting__c();
        meeting.Name = topic;
        meeting.Meeting_ID__c = String.valueOf(data.get('id'));
        meeting.Topic__c = topic;
        meeting.Start_Time__c = startTime;
        meeting.Duration__c = duration;
        meeting.Join_URL__c = (String) data.get('join_url');
        meeting.Status__c = 'Scheduled';
        
        insert meeting;
        
        return meeting;
    }
    
    
    @AuraEnabled
    public static Zoom_Meeting__c rescheduleMeeting(Id recordId, Datetime newStartTime, Integer newDuration) {
        
        Zoom_Meeting__c meeting = [
            SELECT Id, Meeting_ID__c
            FROM Zoom_Meeting__c
            WHERE Id = :recordId
        ];
        
        ZoomMeetingService.rescheduleMeeting(
            meeting.Meeting_ID__c,
            newStartTime,
            newDuration
        );
        
        meeting.Start_Time__c = newStartTime;
        meeting.Duration__c = newDuration;
        meeting.Status__c = 'Rescheduled';
        
        update meeting;
        
        return meeting;
    }
    
    @AuraEnabled
    public static void cancelMeeting(Id recordId) {
        
        Zoom_Meeting__c meeting = [
            SELECT Id, Meeting_ID__c
            FROM Zoom_Meeting__c
            WHERE Id = :recordId
        ];
        
        ZoomMeetingService.cancelMeeting(meeting.Meeting_ID__c);
        
        meeting.Status__c = 'Cancelled';
        update meeting;
    }
    
    @AuraEnabled(cacheable=true)
    public static List<Zoom_Meeting__c> getMeetings() {
        return [
            SELECT Id, Name, Meeting_ID__c, Join_URL__c, Status__c, Start_Time__c, Duration__c
            FROM Zoom_Meeting__c
            ORDER BY CreatedDate DESC
        ];
    }
}