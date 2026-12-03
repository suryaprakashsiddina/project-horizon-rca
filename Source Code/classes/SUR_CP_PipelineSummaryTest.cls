
@isTest
private class SUR_CP_PipelineSummaryTest {

    @testSetup
    static void setupData() {

        Account acc = new Account(
            Name = 'SUR-CP-Test Pipeline Account'
        );

        Account emptyAcc = new Account(
            Name = 'SUR-CP-Test Empty Account'
        );

        Account externalAcc = new Account(
            Name = 'External Test Account',
            Description = 'Do not modify'
        );

        insert new List<Account>{
            acc, emptyAcc, externalAcc
        };

        insert new List<Opportunity>{

            new Opportunity(
                Name = 'SUR-CP-Open Opportunity 1',
                AccountId = acc.Id,
                StageName = 'Prospecting',
                CloseDate = Date.today().addDays(10),
                Amount = 10000,
                NextStep = 'Contact customer'
            ),

            new Opportunity(
                Name = 'SUR-CP-Open Opportunity 2',
                AccountId = acc.Id,
                StageName = 'Prospecting',
                CloseDate = Date.today().addDays(15),
                Amount = 20000,
                NextStep = 'Prepare proposal'
            ),

            new Opportunity(
                Name = 'SUR-CP-Closed Opportunity',
                AccountId = acc.Id,
                StageName = 'Closed Lost',
                CloseDate = Date.today(),
                Amount = 50000,
                NextStep = 'Review outcome'
            ),

            new Opportunity(
                Name = 'SUR-CP-Null Amount Opportunity',
                AccountId = emptyAcc.Id,
                StageName = 'Prospecting',
                CloseDate = Date.today().addDays(10)
            )
        };
    }

    @isTest
    static void testBatchExecution() {

        Test.startTest();

        Database.executeBatch(
            new SUR_CP_PipelineSummaryBatch(), 200
        );

        Test.stopTest();

        Account acc = [
            SELECT Description
            FROM Account
            WHERE Name = 'SUR-CP-Test Pipeline Account'
            LIMIT 1
        ];

        System.assertEquals(
            'Open pipeline: 2 opportunities, $30000.00',
            acc.Description
        );

        Account emptyAcc = [
            SELECT Description
            FROM Account
            WHERE Name = 'SUR-CP-Test Empty Account'
            LIMIT 1
        ];

        System.assertEquals(
            'Open pipeline: 1 opportunities, $0.00',
            emptyAcc.Description
        );

        Account externalAcc = [
            SELECT Description
            FROM Account
            WHERE Name = 'External Test Account'
            LIMIT 1
        ];

        System.assertEquals(
            'Do not modify',
            externalAcc.Description
        );
    }

    @isTest
    static void testNoOpenOpportunities() {

        Account acc = new Account(
            Name = 'SUR-CP-Test No Opportunities'
        );

        insert acc;

        Test.startTest();

        Database.executeBatch(
            new SUR_CP_PipelineSummaryBatch(), 200
        );

        Test.stopTest();

        acc = [
            SELECT Description
            FROM Account
            WHERE Id = :acc.Id
        ];

        System.assertEquals(
            'Open pipeline: 0 opportunities, $0.00',
            acc.Description
        );
    }

    @isTest
    static void testScheduler() {

        Test.startTest();

        String jobId = System.schedule(
            'SUR-CP-Test Pipeline Scheduler',
            '0 0 1 * * ?',
            new SUR_CP_PipelineSummaryScheduler()
        );

        CronTrigger ct = [
            SELECT CronExpression, TimesTriggered
            FROM CronTrigger
            WHERE Id = :jobId
        ];

        System.assertEquals(
            '0 0 1 * * ?',
            ct.CronExpression
        );

        Test.stopTest();
    }
}
