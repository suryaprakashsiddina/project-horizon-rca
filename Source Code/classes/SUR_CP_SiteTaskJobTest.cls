
@isTest
private class SUR_CP_SiteTaskJobTest {

    private static Opportunity createOpportunity(
        String oppName, Decimal quantity
    ) {
        Opportunity opp = new Opportunity(
            Name = oppName,
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(10),
            TotalOpportunityQuantity = quantity,
            NextStep = 'Schedule site deployment'
        );

        insert opp;
        return opp;
    }

    @isTest
    static void testBoundary30And31() {

        Opportunity opp30 = createOpportunity(
            'SUR-CP-Test 30 Sites', 30
        );

        Opportunity opp31 = createOpportunity(
            'SUR-CP-Test 31 Sites', 31
        );

        Test.startTest();

        opp30.StageName = 'Closed Won';
        opp31.StageName = 'Closed Won';

        update new List<Opportunity>{opp30, opp31};

        Test.stopTest();

        System.assertEquals(3, [
            SELECT COUNT() FROM Task
            WHERE WhatId = :opp30.Id
            AND Subject LIKE 'SUR-CP-Site Deployment%'
        ]);

        System.assertEquals(4, [
            SELECT COUNT() FROM Task
            WHERE WhatId = :opp31.Id
            AND Subject LIKE 'SUR-CP-Site Deployment%'
        ]);
    }

    @isTest
    static void testNonPrefixOpportunity() {

        Opportunity opp = createOpportunity(
            'External Test Opportunity', 30
        );

        Test.startTest();

        opp.StageName = 'Closed Won';
        update opp;

        Test.stopTest();

        System.assertEquals(0, [
            SELECT COUNT() FROM Task
            WHERE WhatId = :opp.Id
            AND Subject LIKE 'SUR-CP-Site Deployment%'
        ]);
    }

    @isTest
    static void testZeroAndNullQuantity() {

        Opportunity oppZero = createOpportunity(
            'SUR-CP-Test Zero Quantity', 0
        );

        Opportunity oppNull = createOpportunity(
            'SUR-CP-Test Null Quantity', null
        );

        Test.startTest();

        oppZero.StageName = 'Closed Won';
        oppNull.StageName = 'Closed Won';

        update new List<Opportunity>{
            oppZero, oppNull
        };

        Test.stopTest();

        Set<Id> oppIds = new Set<Id>{
            oppZero.Id, oppNull.Id
        };

        System.assertEquals(0, [
            SELECT COUNT() FROM Task
            WHERE WhatId IN :oppIds
            AND Subject LIKE 'SUR-CP-Site Deployment%'
        ]);
    }

    @isTest
    static void testNoDuplicateTasks() {

        Opportunity opp = createOpportunity(
            'SUR-CP-Test Duplicate Prevention', 30
        );

        Test.startTest();

        opp.StageName = 'Closed Won';
        update opp;

        opp.Description = 'Updated after Closed Won';
        update opp;

        Test.stopTest();

        System.assertEquals(3, [
            SELECT COUNT() FROM Task
            WHERE WhatId = :opp.Id
            AND Subject LIKE 'SUR-CP-Site Deployment%'
        ]);
    }

    @isTest
    static void testClosedWonInsert() {

        Test.startTest();

        Opportunity opp = new Opportunity(
            Name = 'SUR-CP-Test Direct Closed Won',
            StageName = 'Closed Won',
            CloseDate = Date.today(),
            TotalOpportunityQuantity = 10,
            NextStep = 'Schedule deployment'
        );

        insert opp;

        Test.stopTest();

        System.assertEquals(1, [
            SELECT COUNT() FROM Task
            WHERE WhatId = :opp.Id
            AND Subject LIKE 'SUR-CP-Site Deployment%'
        ]);
    }
}
