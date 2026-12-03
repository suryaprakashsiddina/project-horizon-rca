
public class SUR_CP_PipelineSummaryBatch
    implements Database.Batchable<SObject> {

    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([
            SELECT Id, Name, Description
            FROM Account
            WHERE Name LIKE 'SUR-CP-%'
        ]);
    }

    public void execute(
        Database.BatchableContext bc,
        List<Account> scope
    ) {
        Set<Id> accountIds = new Set<Id>();

        for (Account acc : scope) {
            accountIds.add(acc.Id);
        }

        Map<Id, AggregateResult> summaries =
            new Map<Id, AggregateResult>();

        for (AggregateResult ar : [
            SELECT AccountId,
                   COUNT(Id) oppCount,
                   SUM(Amount) totalAmount
            FROM Opportunity
            WHERE AccountId IN :accountIds
            AND IsClosed = false
            AND Name LIKE 'SUR-CP-%'
            GROUP BY AccountId
        ]) {
            summaries.put((Id) ar.get('AccountId'), ar);
        }

        for (Account acc : scope) {
            Integer countOpp = 0;
            Decimal total = 0;

            if (summaries.containsKey(acc.Id)) {
                AggregateResult ar = summaries.get(acc.Id);

                countOpp = (Integer) ar.get('oppCount');

                Decimal amount =
                    (Decimal) ar.get('totalAmount');

                total = amount == null ? 0 : amount;
            }

            acc.Description =
                'Open pipeline: ' + countOpp +
                ' opportunities, $' + total.setScale(2);
        }

        update scope;
    }

    public void finish(Database.BatchableContext bc) {
        System.debug('SUR-CP Pipeline Summary Batch completed.');
    }
}
