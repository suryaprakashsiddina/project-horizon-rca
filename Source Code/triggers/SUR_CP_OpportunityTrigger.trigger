
trigger SUR_CP_OpportunityTrigger on Opportunity
    (after insert, after update) {

    Set<Id> opportunityIds = new Set<Id>();

    for (Opportunity opp : Trigger.new) {

        if (opp.Name == null ||
            !opp.Name.startsWith('SUR-CP-')) {
            continue;
        }

        if (opp.StageName == 'Closed Won' &&
            (Trigger.isInsert ||
             Trigger.oldMap.get(opp.Id).StageName
                 != 'Closed Won')) {

            opportunityIds.add(opp.Id);
        }
    }

    if (!opportunityIds.isEmpty()) {
        System.enqueueJob(
            new SUR_CP_SiteTaskJob(opportunityIds)
        );
    }
}
