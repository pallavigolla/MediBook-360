public with sharing class SlotTimeConverter {

    public class Request {
        @InvocableVariable(required=true)
        public String startTimeText;

        @InvocableVariable(required=true)
        public String endTimeText;
    }

    public class Result {
        @InvocableVariable
        public Time startTime;

        @InvocableVariable
        public Time endTime;
    }

    @InvocableMethod(label='Convert Selected Appointment Times')
    public static List<Result> convertTimes(List<Request> requests) {
        List<Result> results = new List<Result>();

        for (Request req : requests) {
            Result res = new Result();
            res.startTime = parseTime(req.startTimeText);
            res.endTime = parseTime(req.endTimeText);
            results.add(res);
        }

        return results;
    }

    private static Time parseTime(String value) {
        List<String> parts = value.split(':');

        Integer hour = Integer.valueOf(parts[0]);
        Integer minute = Integer.valueOf(parts[1]);
        Integer second = Integer.valueOf(parts[2].substring(0, 2));

        return Time.newInstance(hour, minute, second, 0);
    }
}