public with sharing class PincodeLookupService {

    public class PostOfficeInfo {
        @AuraEnabled public String name;
        @AuraEnabled public String branchType;
        @AuraEnabled public String deliveryStatus;
        @AuraEnabled public String district;
        @AuraEnabled public String state;
        @AuraEnabled public String country;
    }

    @AuraEnabled
    public static List<PostOfficeInfo> lookup(String pincode) {
        if (String.isBlank(pincode) || !Pattern.matches('^[0-9]{6}$', pincode)) {
            throw new AuraHandledException('Enter a valid 6-digit Indian PIN code.');
        }

        HttpRequest req = new HttpRequest();
        req.setEndpoint('https://api.postalpincode.in/pincode/' + pincode);
        req.setMethod('GET');
        req.setTimeout(20000);

        HttpResponse res = new Http().send(req);

        if (res.getStatusCode() != 200) {
            throw new AuraHandledException('PIN code API request failed.');
        }

        List<Object> responseData =
            (List<Object>) JSON.deserializeUntyped(res.getBody());

        if (responseData.isEmpty()) {
            throw new AuraHandledException('No response from PIN code service.');
        }

        Map<String, Object> data =
            (Map<String, Object>) responseData[0];

        if ((String)data.get('Status') != 'Success') {
            throw new AuraHandledException('PIN code not found.');
        }

        List<PostOfficeInfo> results = new List<PostOfficeInfo>();
        List<Object> offices = (List<Object>)data.get('PostOffice');

        if (offices != null) {
            for (Object item : offices) {
                Map<String, Object> office = (Map<String, Object>)item;

                PostOfficeInfo info = new PostOfficeInfo();
                info.name = (String)office.get('Name');
                info.branchType = (String)office.get('BranchType');
                info.deliveryStatus = (String)office.get('DeliveryStatus');
                info.district = (String)office.get('District');
                info.state = (String)office.get('State');
                info.country = (String)office.get('Country');

                results.add(info);
            }
        }

        return results;
    }
}
