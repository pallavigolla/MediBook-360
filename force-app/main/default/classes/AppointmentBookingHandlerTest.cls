
@IsTest
private class AppointmentBookingHandlerTest {

    @IsTest
    static void testOverlappingAppointment() {

        Doctor__c doctor = new Doctor__c();
        insert doctor;

        Date appointmentDate = Date.today().addDays(5);

        Appointment__c firstAppointment = new Appointment__c(
            Doctor__c = doctor.Id,
            Appointment_Date__c = appointmentDate,
            Start_Time__c = Time.newInstance(9, 0, 0, 0),
            End_Time__c = Time.newInstance(10, 0, 0, 0)
        );
        insert firstAppointment;

        Appointment__c secondAppointment = new Appointment__c(
            Doctor__c = doctor.Id,
            Appointment_Date__c = appointmentDate,
            Start_Time__c = Time.newInstance(9, 30, 0, 0),
            End_Time__c = Time.newInstance(10, 30, 0, 0)
        );

        Test.startTest();

        try {
            insert secondAppointment;
            System.assert(false, 'Overlapping appointment should not be allowed.');
        } catch (DmlException e) {
            System.assert(
                e.getMessage().contains('already has an appointment'),
                'Expected double-booking error.'
            );
        }

        Test.stopTest();
    }

    @IsTest
    static void testNonOverlappingAppointment() {

        Doctor__c doctor = new Doctor__c();
        insert doctor;

        Date appointmentDate = Date.today().addDays(5);

        Appointment__c firstAppointment = new Appointment__c(
            Doctor__c = doctor.Id,
            Appointment_Date__c = appointmentDate,
            Start_Time__c = Time.newInstance(9, 0, 0, 0),
            End_Time__c = Time.newInstance(10, 0, 0, 0)
        );
        insert firstAppointment;

        Appointment__c secondAppointment = new Appointment__c(
            Doctor__c = doctor.Id,
            Appointment_Date__c = appointmentDate,
            Start_Time__c = Time.newInstance(10, 0, 0, 0),
            End_Time__c = Time.newInstance(11, 0, 0, 0)
        );

        Test.startTest();
        insert secondAppointment;
        Test.stopTest();

        System.assertNotEquals(null, secondAppointment.Id,
            'Non-overlapping appointment should be allowed.');
    }
}
