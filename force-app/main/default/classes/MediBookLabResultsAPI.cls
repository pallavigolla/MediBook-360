
@RestResource(urlMapping='/MediBookLabResults/*')
global with sharing class MediBookLabResultsAPI {

    global class LabResultRequest {
        public String labOrderId;
        public String testResult;
        public String sampleStatus;
        public Date resultDate;
    }

    global class LabResultResponse {
        public Boolean success;
        public String message;
        public String labOrderId;
    }

    @HttpPost
    global static LabResultResponse receiveLabResult() {

        RestRequest request = RestContext.request;
        RestResponse response = RestContext.response;

        LabResultResponse output = new LabResultResponse();

        try {
            // 1. Validate request body
            if (request == null ||
                request.requestBody == null ||
                request.requestBody.size() == 0) {

                response.statusCode = 400;
                output.success = false;
                output.message = 'Request body is required.';
                return output;
            }

            // 2. Check object permissions
            if (!Schema.sObjectType.Lab_Order__c.isAccessible() ||
                !Schema.sObjectType.Lab_Order__c.isUpdateable()) {

                response.statusCode = 403;
                output.success = false;
                output.message = 'Insufficient permission to access Lab Orders.';
                return output;
            }

            // 3. Check field permissions
            if (!Schema.sObjectType.Lab_Order__c.fields
                    .Sample_Collection_Date__c.isAccessible() ||
                !Schema.sObjectType.Lab_Order__c.fields
                    .Test_Result__c.isUpdateable()) {

                response.statusCode = 403;
                output.success = false;
                output.message = 'Insufficient field permissions.';
                return output;
            }

            LabResultRequest input = (LabResultRequest)
                JSON.deserialize(
                    request.requestBody.toString(),
                    LabResultRequest.class
                );

            // 4. Validate required input
            if (input == null || String.isBlank(input.labOrderId)) {
                throw new IllegalArgumentException(
                    'Lab Order ID is required.'
                );
            }

            if (String.isBlank(input.testResult)) {
                throw new IllegalArgumentException(
                    'Test Result is required.'
                );
            }

            if (input.resultDate != null &&
                !Schema.sObjectType.Lab_Order__c.fields
                    .Result_Date__c.isUpdateable()) {

                response.statusCode = 403;
                output.success = false;
                output.message = 'No permission to update Result Date.';
                return output;
            }

            if (!String.isBlank(input.sampleStatus) &&
                !Schema.sObjectType.Lab_Order__c.fields
                    .Sample_Status__c.isUpdateable()) {

                response.statusCode = 403;
                output.success = false;
                output.message = 'No permission to update Sample Status.';
                return output;
            }

            // 5. Find Lab Order
            List<Lab_Order__c> orders = [
                SELECT Id, Sample_Collection_Date__c
                FROM Lab_Order__c
                WHERE Id = :input.labOrderId
                LIMIT 1
            ];

            if (orders.isEmpty()) {
                response.statusCode = 404;
                output.success = false;
                output.message = 'Lab Order not found.';
                return output;
            }

            Lab_Order__c labOrder = orders[0];

            // 6. Validate result date
            if (input.resultDate != null &&
                labOrder.Sample_Collection_Date__c != null &&
                input.resultDate < labOrder.Sample_Collection_Date__c) {

                throw new IllegalArgumentException(
                    'Result Date cannot be earlier than Sample Collection Date.'
                );
            }

            // 7. Update Lab Order
            labOrder.Test_Result__c = input.testResult;

            if (input.resultDate != null) {
                labOrder.Result_Date__c = input.resultDate;
            }

            if (!String.isBlank(input.sampleStatus)) {
                labOrder.Sample_Status__c = input.sampleStatus;
            }

            Database.update(labOrder, AccessLevel.USER_MODE);

            output.success = true;
            output.message = 'Lab result updated successfully.';
            output.labOrderId = labOrder.Id;

            response.statusCode = 200;

        } catch (Exception e) {
            output.success = false;
            output.message = e.getMessage();

            if (response.statusCode == null ||
                response.statusCode < 400) {
                response.statusCode = 400;
            }
        }

        return output;
    }
}
