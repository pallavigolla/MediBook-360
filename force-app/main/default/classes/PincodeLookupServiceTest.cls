@IsTest
private class PincodeLookupServiceTest {

    private class SuccessMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('[{"Status":"Success","PostOffice":[{"Name":"Baroda House","BranchType":"Sub Post Office","DeliveryStatus":"Non-Delivery","District":"Central Delhi","State":"Delhi","Country":"India"}]}]');
            return res;
        }
    }

    private class NotFoundMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('[{"Status":"Error","Message":"No records found","PostOffice":null}]');
            return res;
        }
    }

    @IsTest
    static void testLookupSuccess() {
        Test.setMock(HttpCalloutMock.class, new SuccessMock());

        Test.startTest();
        List<PincodeLookupService.PostOfficeInfo> result =
            PincodeLookupService.lookup('110001');
        Test.stopTest();

        System.assertEquals(1, result.size());
        System.assertEquals('Baroda House', result[0].name);
        System.assertEquals('Central Delhi', result[0].district);
        System.assertEquals('Delhi', result[0].state);
    }

    @IsTest
    static void testInvalidPincode() {
        Boolean exceptionThrown = false;

        Test.startTest();
        try {
            PincodeLookupService.lookup('123');
        } catch (AuraHandledException e) {
            exceptionThrown = true;
        }
        Test.stopTest();

        System.assertEquals(true, exceptionThrown);
    }

    @IsTest
    static void testPincodeNotFound() {
        Test.setMock(HttpCalloutMock.class, new NotFoundMock());

        Boolean exceptionThrown = false;

        Test.startTest();
        try {
            PincodeLookupService.lookup('999999');
        } catch (AuraHandledException e) {
            exceptionThrown = true;
        }
        Test.stopTest();

        System.assertEquals(true, exceptionThrown);
    }
}
