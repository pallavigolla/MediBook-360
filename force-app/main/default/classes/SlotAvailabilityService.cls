
public with sharing class SlotAvailabilityService {

    public class Slot {
        @AuraEnabled public Datetime startTime { get; set; }
        @AuraEnabled public Datetime endTime { get; set; }

        public Slot(Datetime startTime, Datetime endTime) {
            this.startTime = startTime;
            this.endTime = endTime;
        }
    }

    @AuraEnabled(cacheable=true)
    public static List<Slot> getAvailableSlots(
        Id doctorId,
        Date appointmentDate
    ) {
        List<Slot> availableSlots = new List<Slot>();

        if (doctorId == null || appointmentDate == null) {
            return availableSlots;
        }

        Datetime noon = Datetime.newInstanceGMT(
            appointmentDate,
            Time.newInstance(12, 0, 0, 0)
        );

        String requestedDay = noon.format('EEEE');

        List<Doctor_Schedule__c> schedules = [
            SELECT Id, Start_Time__c, End_Time__c,
                   Slot_Duration__c
            FROM Doctor_Schedule__c
            WHERE Doctor__c = :doctorId
            AND Active__c = true
            AND Available_Day__c = :requestedDay
        ];

        List<Appointment__c> bookedAppointments = [
            SELECT Id, Start_Time__c, End_Time__c,
                   Appointment_Status__c
            FROM Appointment__c
            WHERE Doctor__c = :doctorId
            AND Appointment_Date__c = :appointmentDate
        ];

        for (Doctor_Schedule__c schedule : schedules) {

            if (schedule.Start_Time__c == null ||
                schedule.End_Time__c == null ||
                schedule.Slot_Duration__c == null ||
                schedule.Slot_Duration__c <= 0) {
                continue;
            }

            Datetime scheduleStart = Datetime.newInstance(
                appointmentDate,
                schedule.Start_Time__c.time()
            );

            Datetime scheduleEnd = Datetime.newInstance(
                appointmentDate,
                schedule.End_Time__c.time()
            );

            Integer duration =
                schedule.Slot_Duration__c.intValue();

            Datetime slotStart = scheduleStart;

            while (slotStart.addMinutes(duration) <= scheduleEnd) {

                Datetime slotEnd = slotStart.addMinutes(duration);
                Boolean isBooked = false;

                for (Appointment__c booking : bookedAppointments) {

                    if (booking.Start_Time__c == null ||
                        booking.End_Time__c == null) {
                        continue;
                    }

                    String status = booking.Appointment_Status__c;

                    if (status == 'Cancelled' ||
                        status == 'No-Show') {
                        continue;
                    }

                    // Convert appointment Time values to Datetime.
                    Datetime bookingStart = Datetime.newInstance(
                        appointmentDate,
                        booking.Start_Time__c
                    );

                    Datetime bookingEnd = Datetime.newInstance(
                        appointmentDate,
                        booking.End_Time__c
                    );

                    // Check for overlapping appointments.
                    if (bookingStart < slotEnd &&
                        bookingEnd > slotStart) {
                        isBooked = true;
                        break;
                    }
                }

                if (!isBooked) {
                    availableSlots.add(
                        new Slot(slotStart, slotEnd)
                    );
                }

                slotStart = slotEnd;
            }
        }

        return availableSlots;
    }
}
