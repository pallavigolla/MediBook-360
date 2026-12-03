
public class AppointmentBookingHandler {

    public static void preventDoubleBooking(
        List<Appointment__c> appointments
    ) {
        Set<Id> doctorIds = new Set<Id>();
        Set<Date> appointmentDates = new Set<Date>();

        for (Appointment__c appt : appointments) {
            if (appt.Doctor__c != null &&
                appt.Appointment_Date__c != null &&
                appt.Start_Time__c != null &&
                appt.End_Time__c != null) {

                doctorIds.add(appt.Doctor__c);
                appointmentDates.add(appt.Appointment_Date__c);
            }
        }

        if (doctorIds.isEmpty() || appointmentDates.isEmpty()) {
            return;
        }

        List<Appointment__c> existingAppointments = [
            SELECT Id, Doctor__c, Appointment_Date__c,
                   Start_Time__c, End_Time__c
            FROM Appointment__c
            WHERE Doctor__c IN :doctorIds
            AND Appointment_Date__c IN :appointmentDates
        ];

        for (Appointment__c newAppt : appointments) {
            if (newAppt.Doctor__c == null ||
                newAppt.Appointment_Date__c == null ||
                newAppt.Start_Time__c == null ||
                newAppt.End_Time__c == null) {
                continue;
            }

            for (Appointment__c existing : existingAppointments) {
                if (existing.Id == newAppt.Id) {
                    continue;
                }

                if (existing.Doctor__c == newAppt.Doctor__c &&
                    existing.Appointment_Date__c == newAppt.Appointment_Date__c) {

                    Boolean overlaps =
                        newAppt.Start_Time__c < existing.End_Time__c &&
                        newAppt.End_Time__c > existing.Start_Time__c;

                    if (overlaps) {
                        newAppt.addError(
                            'This doctor already has an appointment during the selected time. Please choose another time.'
                        );
                        break;
                    }
                }
            }
        }
    }
}
