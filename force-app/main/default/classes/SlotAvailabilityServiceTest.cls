
@IsTest
private class SlotAvailabilityServiceTest {

    private static Date getNextMonday() {
        Date testDate = Date.today().addDays(1);

        while (
            Datetime.newInstance(
                testDate,
                Time.newInstance(12, 0, 0, 0)
            ).format('EEEE') != 'Monday'
        ) {
            testDate = testDate.addDays(1);
        }

        return testDate;
    }

    private static Doctor__c createDoctor() {
        Doctor__c doctor = new Doctor__c(
            Name = 'Test Doctor',
            Active__c = true
        );
        insert doctor;
        return doctor;
    }

    private static void createSchedule(
        Id doctorId,
        Date testDate,
        Boolean isActive
    ) {
        Doctor_Schedule__c schedule = new Doctor_Schedule__c(
            Name = 'Test Schedule',
            Doctor__c = doctorId,
            Available_Day__c = 'Monday',
            Start_Time__c = Datetime.newInstance(
                testDate, Time.newInstance(9, 0, 0, 0)
            ),
            End_Time__c = Datetime.newInstance(
                testDate, Time.newInstance(13, 0, 0, 0)
            ),
            Slot_Duration__c = 30,
            Active__c = isActive
        );
        insert schedule;
    }

    @IsTest
    static void testAvailableSlotsWithoutBookings() {
        Date testDate = getNextMonday();
        Doctor__c doctor = createDoctor();
        createSchedule(doctor.Id, testDate, true);

        Test.startTest();
        List<SlotAvailabilityService.Slot> slots =
            SlotAvailabilityService.getAvailableSlots(
                doctor.Id, testDate
            );
        Test.stopTest();

        System.assertEquals(
            8, slots.size(),
            'Expected eight 30-minute slots.'
        );
    }

    @IsTest
    static void testBookedSlotIsExcluded() {
        Date testDate = getNextMonday();
        Doctor__c doctor = createDoctor();
        createSchedule(doctor.Id, testDate, true);

        Appointment__c booking = new Appointment__c(
            Doctor__c = doctor.Id,
            Appointment_Date__c = testDate,
            Start_Time__c = Time.newInstance(10, 0, 0, 0),
            End_Time__c = Time.newInstance(10, 30, 0, 0),
            Appointment_Status__c = 'Scheduled'
        );
        insert booking;

        Test.startTest();
        List<SlotAvailabilityService.Slot> slots =
            SlotAvailabilityService.getAvailableSlots(
                doctor.Id, testDate
            );
        Test.stopTest();

        System.assertEquals(
            7, slots.size(),
            'The booked slot should not be available.'
        );

        for (SlotAvailabilityService.Slot slot : slots) {
            System.assertNotEquals(
                Time.newInstance(10, 0, 0, 0),
                slot.startTime.time(),
                'The 10:00 AM slot should be excluded.'
            );
        }
    }

    @IsTest
    static void testInactiveScheduleReturnsNoSlots() {
        Date testDate = getNextMonday();
        Doctor__c doctor = createDoctor();
        createSchedule(doctor.Id, testDate, false);

        Test.startTest();
        List<SlotAvailabilityService.Slot> slots =
            SlotAvailabilityService.getAvailableSlots(
                doctor.Id, testDate
            );
        Test.stopTest();

        System.assertEquals(
            0, slots.size(),
            'An inactive schedule should return no slots.'
        );
    }

    @IsTest
    static void testNoScheduleReturnsNoSlots() {
        Doctor__c doctor = createDoctor();
        Date testDate = getNextMonday();

        Test.startTest();
        List<SlotAvailabilityService.Slot> slots =
            SlotAvailabilityService.getAvailableSlots(
                doctor.Id, testDate
            );
        Test.stopTest();

        System.assertEquals(
            0, slots.size(),
            'A doctor without a schedule should return no slots.'
        );
    }
}
