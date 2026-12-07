
import { LightningElement, track, api } from 'lwc';
import { FlowAttributeChangeEvent } from 'lightning/flowSupport';
import getAvailableSlots from '@salesforce/apex/SlotAvailabilityService.getAvailableSlots';

export default class SlotPicker extends LightningElement {
    @api selectedStartTime;
    @api selectedEndTime;

    doctorId = '';
    appointmentDate = '';

    @track slots = [];

    selectedSlot = '';
    errorMessage = '';

    handleDoctorChange(event) {
        this.doctorId = event.detail.recordId;
        this.clearSelection();
    }

    handleDateChange(event) {
        this.appointmentDate = event.target.value;
        this.clearSelection();
    }

    clearSelection() {
        this.slots = [];
        this.selectedSlot = '';
        this.errorMessage = '';

        this.selectedStartTime = null;
        this.selectedEndTime = null;

        this.dispatchEvent(
            new FlowAttributeChangeEvent('selectedStartTime', null)
        );

        this.dispatchEvent(
            new FlowAttributeChangeEvent('selectedEndTime', null)
        );
    }

    async loadSlots() {
        this.clearSelection();

        if (!this.doctorId || !this.appointmentDate) {
            this.errorMessage =
                'Please select a Doctor and Appointment Date.';
            return;
        }

        try {
            const result = await getAvailableSlots({
                doctorId: this.doctorId,
                appointmentDate: this.appointmentDate
            });

            this.slots = (result || []).map(slot => ({
                startTime: slot.startTime,
                endTime: slot.endTime,
                label:
                    this.formatTime(slot.startTime) +
                    ' - ' +
                    this.formatTime(slot.endTime)
            }));

            if (this.slots.length === 0) {
                this.errorMessage =
                    'No available slots found for this doctor and date.';
            }
        } catch (error) {
            this.errorMessage =
                error?.body?.message ||
                error?.message ||
                'Unable to load available slots.';
        }
    }

    handleSlotSelect(event) {
        const start = event.currentTarget.dataset.start;
        const end = event.currentTarget.dataset.end;

        if (!start || !end) {
            this.errorMessage = 'Invalid appointment slot selected.';
            return;
        }

        try {
            this.selectedStartTime = this.toTimeValue(start);
            this.selectedEndTime = this.toTimeValue(end);

            this.selectedSlot =
                this.formatTime(start) + ' - ' + this.formatTime(end);

            this.errorMessage = '';

            this.dispatchEvent(
                new FlowAttributeChangeEvent(
                    'selectedStartTime',
                    this.selectedStartTime
                )
            );

            this.dispatchEvent(
                new FlowAttributeChangeEvent(
                    'selectedEndTime',
                    this.selectedEndTime
                )
            );
        } catch (error) {
            this.errorMessage = error.message;
        }
    }

    toTimeValue(dateTimeValue) {
        const date = new Date(dateTimeValue);

        if (isNaN(date.getTime())) {
            throw new Error('Invalid slot time received.');
        }

        const parts = new Intl.DateTimeFormat('en-GB', {
            timeZone: 'Asia/Kolkata',
            hour: '2-digit',
            minute: '2-digit',
            second: '2-digit',
            hourCycle: 'h23'
        }).formatToParts(date);

        const get = type =>
            parts.find(part => part.type === type)?.value;

        return `${get('hour')}:${get('minute')}:${get('second')}.000`;
    }

    formatTime(dateTimeValue) {
        const date = new Date(dateTimeValue);

        if (isNaN(date.getTime())) {
            return 'Invalid time';
        }

        return new Intl.DateTimeFormat('en-IN', {
            timeZone: 'Asia/Kolkata',
            hour: '2-digit',
            minute: '2-digit',
            hour12: true
        }).format(date);
    }
}
