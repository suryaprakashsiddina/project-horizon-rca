
@isTest
private class SUR_CP_AccountTriggerTest {

    @isTest
    static void testEligibilityBoundary() {

        Account acc = new Account(
            Name = 'SUR-CP-Test Eligibility',
            AnnualRevenue = 999999
        );
        insert acc;

        Test.startTest();

        acc.AnnualRevenue = 1000000;
        update acc;

        acc.AnnualRevenue = 999999;
        update acc;

        Test.stopTest();

        List<Task> tasks = [
            SELECT Subject
            FROM Task
            WHERE WhatId = :acc.Id
        ];

        System.assertEquals(2, tasks.size());

        Set<String> subjects = new Set<String>();

        for (Task t : tasks) {
            subjects.add(t.Subject);
        }

        System.assert(subjects.contains(
            'Now eligible for SD-WAN'
        ));

        System.assert(subjects.contains(
            'No longer eligible'
        ));
    }

    @isTest
    static void testSameSideRevenueChanges() {

        Account acc = new Account(
            Name = 'SUR-CP-Test Same Side',
            AnnualRevenue = 500000
        );
        insert acc;

        Test.startTest();

        acc.AnnualRevenue = 800000;
        update acc;

        acc.AnnualRevenue = 2000000;
        update acc;

        acc.AnnualRevenue = 3000000;
        update acc;

        Test.stopTest();

        System.assertEquals(1, [
            SELECT COUNT()
            FROM Task
            WHERE WhatId = :acc.Id
        ]);
    }

    @isTest
    static void testNonPrefixAccount() {

        Account acc = new Account(
            Name = 'Test External Account',
            AnnualRevenue = 999999
        );
        insert acc;

        Test.startTest();

        acc.AnnualRevenue = 1000000;
        update acc;

        Test.stopTest();

        System.assertEquals(0, [
            SELECT COUNT()
            FROM Task
            WHERE WhatId = :acc.Id
            AND Subject = 'Now eligible for SD-WAN'
        ]);
    }

    @isTest
    static void testBulk200Accounts() {

        List<Account> accounts = new List<Account>();

        for (Integer i = 0; i < 200; i++) {
            accounts.add(new Account(
                Name = 'SUR-CP-Bulk Test ' + i,
                AnnualRevenue = 999999
            ));
        }

        insert accounts;

        Test.startTest();

        for (Account acc : accounts) {
            acc.AnnualRevenue = 1000000;
        }

        update accounts;

        Test.stopTest();

        Set<Id> accountIds =
            new Map<Id, Account>(accounts).keySet();

        System.assertEquals(200, [
            SELECT COUNT()
            FROM Task
            WHERE WhatId IN :accountIds
            AND Subject = 'Now eligible for SD-WAN'
        ]);
    }

    @isTest
    static void testNullRevenue() {

        Account acc = new Account(
            Name = 'SUR-CP-Test Null Revenue'
        );
        insert acc;

        Test.startTest();

        acc.AnnualRevenue = 1000000;
        update acc;

        acc.AnnualRevenue = null;
        update acc;

        Test.stopTest();

        System.assertEquals(2, [
            SELECT COUNT()
            FROM Task
            WHERE WhatId = :acc.Id
        ]);
    }
}
