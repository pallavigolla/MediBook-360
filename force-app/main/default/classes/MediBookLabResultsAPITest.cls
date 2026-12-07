
@IsTest
private class MediBookLabResultsAPITest {

    // Creates test data for the API
    private static Lab_Order__c createLabOrder() {
        Appointment__c appointment = new Appointment__c(
            Appointment_Name__c = 'API Unit Test Appointment',
            Appointment_Date__c = Date.today().addDays(2),
            Start_Time__c = Time.newInstance(9, 0, 0, 0),
            End_Time__c = Time.newInstance(9, 30, 0, 0),
            Consultation_Fee__c = 500
        );
        insert appointment;

        Lab_Order__c labOrder = new Lab_Order__c(
            Appointment__c = appointment.Id,
            Sample_Collection_Date__c = Date.today()
        );
        insert labOrder;

        return labOrder;
    }

    // Prepares a simulated REST request
    private static void prepareRequest(String body) {
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/MediBookLabResults/';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(body);

        RestContext.request = req;
        RestContext.response = new RestResponse();
    }

    // Test 1: Successful lab result update
    @IsTest
    static void testSuccessfulLabResultUpdate() {
        Lab_Order__c labOrder = createLabOrder();

        prepareRequest(
            '{"labOrderId":"' + labOrder.Id +
            '","testResult":"Normal - Unit Test",' +
            '"resultDate":"' + String.valueOf(Date.today()) + '"}'
        );

        Test.startTest();
        MediBookLabResultsAPI.LabResultResponse result =
            MediBookLabResultsAPI.receiveLabResult();
        Test.stopTest();

        System.assertEquals(true, result.success);
        System.assertEquals(200, RestContext.response.statusCode);

        Lab_Order__c updatedOrder = [
            SELECT Test_Result__c, Result_Date__c
            FROM Lab_Order__c
            WHERE Id = :labOrder.Id
        ];

        System.assertEquals(
            'Normal - Unit Test',
            updatedOrder.Test_Result__c
        );
        System.assertEquals(Date.today(), updatedOrder.Result_Date__c);
    }

    // Test 2: Missing Lab Order ID
    @IsTest
    static void testMissingLabOrderId() {
        prepareRequest(
            '{"labOrderId":"","testResult":"Normal"}'
        );

        Test.startTest();
        MediBookLabResultsAPI.LabResultResponse result =
            MediBookLabResultsAPI.receiveLabResult();
        Test.stopTest();

        System.assertEquals(false, result.success);
        System.assertEquals(400, RestContext.response.statusCode);
        System.assertEquals(
            'Lab Order ID is required.',
            result.message
        );
    }

    // Test 3: Missing test result
    @IsTest
    static void testMissingTestResult() {
        Lab_Order__c labOrder = createLabOrder();

        prepareRequest(
            '{"labOrderId":"' + labOrder.Id +
            '","testResult":""}'
        );

        Test.startTest();
        MediBookLabResultsAPI.LabResultResponse result =
            MediBookLabResultsAPI.receiveLabResult();
        Test.stopTest();

        System.assertEquals(false, result.success);
        System.assertEquals(400, RestContext.response.statusCode);
        System.assertEquals(
            'Test Result is required.',
            result.message
        );
    }

    // Test 4: Result date earlier than collection date
    @IsTest
    static void testResultDateBeforeCollectionDate() {
        Lab_Order__c labOrder = createLabOrder();

        prepareRequest(
            '{"labOrderId":"' + labOrder.Id +
            '","testResult":"Normal",' +
            '"resultDate":"' + String.valueOf(Date.today().addDays(-1)) + '"}'
        );

        Test.startTest();
        MediBookLabResultsAPI.LabResultResponse result =
            MediBookLabResultsAPI.receiveLabResult();
        Test.stopTest();

        System.assertEquals(false, result.success);
        System.assertEquals(400, RestContext.response.statusCode);
        System.assertEquals(
            'Result Date cannot be earlier than Sample Collection Date.',
            result.message
        );
    }

    // Test 5: Empty request body
    @IsTest
    static void testEmptyRequestBody() {
        prepareRequest('');

        Test.startTest();
        MediBookLabResultsAPI.LabResultResponse result =
            MediBookLabResultsAPI.receiveLabResult();
        Test.stopTest();

        System.assertEquals(false, result.success);
        System.assertEquals(400, RestContext.response.statusCode);
        System.assertEquals(
            'Request body is required.',
            result.message
        );
    }

    // Test 6: Lab Order not found
    @IsTest
    static void testLabOrderNotFound() {
        Lab_Order__c labOrder = createLabOrder();
        Id deletedLabOrderId = labOrder.Id;

        delete labOrder;

        prepareRequest(
            '{"labOrderId":"' + deletedLabOrderId +
            '","testResult":"Normal"}'
        );

        Test.startTest();
        MediBookLabResultsAPI.LabResultResponse result =
            MediBookLabResultsAPI.receiveLabResult();
        Test.stopTest();

        System.assertEquals(false, result.success);
        System.assertEquals(404, RestContext.response.statusCode);
        System.assertEquals(
            'Lab Order not found.',
            result.message
        );
    }

    // Test 7: Sample Status update
    @IsTest
    static void testSampleStatusUpdate() {
        Lab_Order__c labOrder = createLabOrder();

        prepareRequest(
            '{"labOrderId":"' + labOrder.Id +
            '","testResult":"Normal - Status Test",' +
            '"sampleStatus":"Sample Collected"}'
        );

        Test.startTest();
        MediBookLabResultsAPI.LabResultResponse result =
            MediBookLabResultsAPI.receiveLabResult();
        Test.stopTest();

        System.assertEquals(true, result.success);
        System.assertEquals(200, RestContext.response.statusCode);

        Lab_Order__c updatedOrder = [
            SELECT Test_Result__c, Sample_Status__c
            FROM Lab_Order__c
            WHERE Id = :labOrder.Id
        ];

        System.assertEquals(
            'Normal - Status Test',
            updatedOrder.Test_Result__c
        );
        System.assertEquals(
            'Sample Collected',
            updatedOrder.Sample_Status__c
        );
    }

    // Test 8: Update without optional fields
    @IsTest
    static void testUpdateWithoutOptionalFields() {
        Lab_Order__c labOrder = createLabOrder();

        prepareRequest(
            '{"labOrderId":"' + labOrder.Id +
            '","testResult":"Normal - Optional Fields Test"}'
        );

        Test.startTest();
        MediBookLabResultsAPI.LabResultResponse result =
            MediBookLabResultsAPI.receiveLabResult();
        Test.stopTest();

        System.assertEquals(true, result.success);
        System.assertEquals(200, RestContext.response.statusCode);

        Lab_Order__c updatedOrder = [
            SELECT Test_Result__c, Result_Date__c, Sample_Status__c
            FROM Lab_Order__c
            WHERE Id = :labOrder.Id
        ];

        System.assertEquals(
            'Normal - Optional Fields Test',
            updatedOrder.Test_Result__c
        );
        System.assertEquals(null, updatedOrder.Result_Date__c);

        // Automation sets the initial Sample Status to Pending
        System.assertEquals('Pending', updatedOrder.Sample_Status__c);
    }
}
