trigger SUR_CP_AccountTrigger on Account (after update) {

    SUR_CP_AccountTriggerHandler.handleAfterUpdate(
        Trigger.new,
        Trigger.oldMap
    );
}
