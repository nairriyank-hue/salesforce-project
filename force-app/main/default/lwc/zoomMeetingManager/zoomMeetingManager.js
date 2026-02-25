import { LightningElement, track, api, wire } from 'lwc';
import scheduleMeeting from '@salesforce/apex/ZoomMeetingController.scheduleMeeting';
import getMeetings from '@salesforce/apex/ZoomMeetingController.getMeetings';
import rescheduleMeeting from '@salesforce/apex/ZoomMeetingController.rescheduleMeeting';
import cancelMeeting from '@salesforce/apex/ZoomMeetingController.cancelMeeting';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { getRecord } from 'lightning/uiRecordApi';

const FIELDS = [
    'Zoom_Meeting__c.Meeting_ID__c',
    'Zoom_Meeting__c.Join_URL__c',
    'Zoom_Meeting__c.Status__c'
];

export default class ZoomMeetingManager extends LightningElement {

    @api recordId;

    @track topic;
    @track startTime;
    @track duration;
    @track isLoading = false;
    @track meetingDetails;
    @track joinUrl;
    @track meetingOptions = [];
@track selectedMeetingId;
@track meetingDetails;

    // Fetch existing meeting
    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    wiredMeeting({ error, data }) {
        if (data) {
            this.meetingDetails = {
                Meeting_ID__c: data.fields.Meeting_ID__c.value,
                Join_URL__c: data.fields.Join_URL__c.value,
                Status__c: data.fields.Status__c.value
            };
                this.joinUrl = data.fields.Join_URL__c.value;
        }
    }

    handleTopic(e) { this.topic = e.target.value; }
    handleStartTime(e) { this.startTime = e.target.value; }
    handleDuration(e) { this.duration = e.target.value; }

    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({ title, message, variant })
        );
    }

    scheduleMeeting() {

    this.isLoading = true;

    scheduleMeeting({
        topic: this.topic,
        startTime: this.startTime,
        duration: parseInt(this.duration, 10)
    })
    .then(result => {

        this.joinUrl = result.Join_URL__c;  // ⭐ IMPORTANT

        this.showToast('Success', 'Meeting Scheduled!', 'success');
    })
    .catch(error => {
        this.showToast('Error', 'Failed to schedule meeting', 'error');
        console.error(error);
    })
    .finally(() => {
        this.isLoading = false;
    });
}

connectedCallback() {
    this.loadMeetings();
}

loadMeetings() {
    getMeetings()
        .then(data => {

            this.meetingOptions = data.map(meeting => ({
                label: meeting.Name,
                value: meeting.Id
            }));

            this.meetings = data;
        })
        .catch(error => {
            this.showToast('Error', 'Failed to load meetings', 'error');
            console.error(error);
        });
}

handleMeetingChange(event) {

    this.selectedMeetingId = event.detail.value;

    const selected = this.meetings.find(
        meeting => meeting.Id === this.selectedMeetingId
    );

    this.meetingDetails = selected;

    // Pre-fill inputs for reschedule
    this.topic = selected.Topic__c;
    this.startTime = selected.Start_Time__c;
    this.duration = selected.Duration__c;
}
    rescheduleMeeting() {

    if (!this.selectedMeetingId) {
        this.showToast('Warning', 'Please select a meeting', 'warning');
        return;
    }

    this.isLoading = true;

    rescheduleMeeting({
        recordId: this.selectedMeetingId,
        newStartTime: this.startTime,
        newDuration: parseInt(this.duration, 10)
    })
    .then(result => {

        this.joinUrl = result.Join_URL__c;
        this.showToast('Success', 'Meeting Rescheduled!', 'success');
        this.loadMeetings();
    })
    .catch(error => {
        this.showToast('Error', error.body.message, 'error');
        console.error(error);
    })
    .finally(() => {
        this.isLoading = false;
    });
}

    cancelMeeting() {

    if (!this.selectedMeetingId) {
        this.showToast('Warning', 'Please select a meeting', 'warning');
        return;
    }

    this.isLoading = true;

    cancelMeeting({ recordId: this.selectedMeetingId })
    .then(() => {
        this.showToast('Success', 'Meeting Cancelled', 'success');
        this.loadMeetings();
    })
    .catch(error => {
        this.showToast('Error', error.body.message, 'error');
        console.error(error);
    })
    .finally(() => {
        this.isLoading = false;
    });
}
}