trigger AppointmentBookingTrigger on Appointment__c (before insert, before update) {
    AppointmentBookingHandler.preventDoubleBooking(Trigger.new);
}