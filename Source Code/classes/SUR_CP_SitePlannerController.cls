
public with sharing class SUR_CP_SitePlannerController {

    @AuraEnabled(cacheable=true)
    public static List<Opportunity> getOpportunities() {

        return [
            SELECT Id, Name, Amount, StageName, CloseDate
            FROM Opportunity
            WHERE Name LIKE 'SUR-CP-%'
            WITH USER_MODE
            ORDER BY Name ASC
        ];
    }
}
