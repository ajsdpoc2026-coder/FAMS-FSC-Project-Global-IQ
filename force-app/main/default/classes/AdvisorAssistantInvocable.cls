public with sharing class AdvisorAssistantInvocable {

    //====================================================
    // INPUT CLASS
    //====================================================

    public class Input {

        @InvocableVariable(
            label='Request Type'
            description='MY_CUSTOMERS, SEARCH_CITY, SEARCH_CUSTOMER, PENDING_APPLICATIONS'
            required=true
        )
        public String requestType;

        @InvocableVariable(
            label='City'
            description='Customer City'
        )
        public String city;

        @InvocableVariable(
            label='Customer Name'
            description='Customer Name'
        )
        public String customerName;

    }

    //====================================================
    // OUTPUT CLASS
    //====================================================

    public class Output {

        @InvocableVariable(
            label='Response'
            description='Agent Response'
        )
        public String response;

    }

    //====================================================
    // INVOCABLE METHOD
    //====================================================

    @InvocableMethod(
        label='Advisor Assistant'
        description='Returns customer details for Agentforce'
    )
    public static List<Output> execute(List<Input> requests) {

        List<Output> outputs = new List<Output>();

        if(requests == null || requests.isEmpty()){

            Output out = new Output();
            out.response = 'No request received.';
            outputs.add(out);

            return outputs;
        }

        for(Input req : requests){

            Output out = new Output();

            try{

                out.response =
                    AdvisorAssistantService.processRequest(
                        req.requestType,
                        req.city,
                        req.customerName
                    );

            }
            catch(Exception ex){

                out.response =
                    'Error : ' + ex.getMessage();

            }

            outputs.add(out);

        }

        return outputs;

    }

}