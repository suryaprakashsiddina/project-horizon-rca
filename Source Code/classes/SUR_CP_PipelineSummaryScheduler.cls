
public class SUR_CP_PipelineSummaryScheduler
    implements Schedulable {

    public void execute(SchedulableContext sc) {
        Database.executeBatch(
            new SUR_CP_PipelineSummaryBatch(), 200
        );
    }
}
