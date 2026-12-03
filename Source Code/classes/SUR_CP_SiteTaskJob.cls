
public with sharing class SUR_CP_SiteTaskJob implements Queueable {

    private Set<Id> opportunityIds;

    public SUR_CP_SiteTaskJob(Set<Id> opportunityIds) {
        this.opportunityIds = opportunityIds;
    }

    public void execute(QueueableContext context) {

        List<Task> tasksToInsert = new List<Task>();

        for (Opportunity opp : [
            SELECT Id, Name, OwnerId, StageName,
                   TotalOpportunityQuantity
            FROM Opportunity
            WHERE Id IN :opportunityIds
            AND StageName = 'Closed Won'
            AND Name LIKE 'SUR-CP-%'
        ]) {

            Decimal quantity = opp.TotalOpportunityQuantity;

            if (quantity == null || quantity <= 0) {
                continue;
            }

            Integer taskCount = (quantity / 10)
                .round(System.RoundingMode.CEILING)
                .intValue();

            for (Integer i = 1; i <= taskCount; i++) {

                tasksToInsert.add(new Task(
                    Subject = 'SUR-CP-Site Deployment ' + i,
                    WhatId = opp.Id,
                    OwnerId = opp.OwnerId,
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
