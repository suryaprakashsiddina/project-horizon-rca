
public with sharing class SUR_CP_AccountTriggerHandler {

    private static final Decimal THRESHOLD = 1000000;

    public static void handleAfterUpdate(
        List<Account> newAccounts,
        Map<Id, Account> oldAccountMap
    ) {
        List<Task> tasksToInsert = new List<Task>();

        for (Account acc : newAccounts) {

            if (acc.Name == null ||
                !acc.Name.startsWith('SUR-CP-')) {
                continue;
            }

            Account oldAcc = oldAccountMap.get(acc.Id);

            Decimal oldRevenue = oldAcc.AnnualRevenue == null
                ? 0 : oldAcc.AnnualRevenue;

            Decimal newRevenue = acc.AnnualRevenue == null
                ? 0 : acc.AnnualRevenue;

            String taskSubject;

            if (oldRevenue < THRESHOLD &&
                newRevenue >= THRESHOLD) {

                taskSubject = 'Now eligible for SD-WAN';

            } else if (oldRevenue >= THRESHOLD &&
                       newRevenue < THRESHOLD) {

                taskSubject = 'No longer eligible';
            }

            if (taskSubject != null) {
                tasksToInsert.add(new Task(
                    Subject = taskSubject,
                    WhatId = acc.Id,
                    OwnerId = acc.OwnerId,
                    Status = 'Not Started',
                    Priority = 'Normal',
                    ActivityDate = Date.today()
                ));
            }
        }

        if (!tasksToInsert.isEmpty()) {
            insert tasksToInsert;
        }
    }
}