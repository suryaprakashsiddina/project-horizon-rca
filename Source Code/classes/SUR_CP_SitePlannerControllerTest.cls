
@IsTest
private class SUR_CP_SitePlannerControllerTest {

    @TestSetup
    static void setupData() {

        Account acc = new Account(
            Name = 'SUR-CP-LWC Test Account'
        );
        insert acc;

        List<Opportunity> opps = new List<Opportunity>{
            new Opportunity(
                Name = 'SUR-CP-LWC Test Opportunity',
                AccountId = acc.Id,
                StageName = 'Prospecting',
                CloseDate = Date.today().addDays(30),
                Amount = 10000
            ),
            new Opportunity(
                Name = 'OTHER-LWC Test Opportunity',
                AccountId = acc.Id,
                StageName = 'Prospecting',
                CloseDate = Date.today().addDays(30),
                Amount = 5000
            )
        };

        insert opps;
    }

    @IsTest
    static void testGetOpportunities() {

        Test.startTest();

        List<Opportunity> results =
            SUR_CP_SitePlannerController.getOpportunities();

        Test.stopTest();

        System.assertEquals(1, results.size());

        System.assertEquals(
            'SUR-CP-LWC Test Opportunity',
            results[0].Name
        );

        System.assertEquals(10000, results[0].Amount);
    }

    @IsTest
    static void testEmptyResults() {

        delete [
            SELECT Id
            FROM Opportunity
            WHERE Name LIKE 'SUR-CP-%'
        ];

        Test.startTest();

        List<Opportunity> results =
            SUR_CP_SitePlannerController.getOpportunities();

        Test.stopTest();

        System.assertEquals(0, results.size());
    }
}
