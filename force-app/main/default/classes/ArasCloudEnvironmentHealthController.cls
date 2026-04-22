/**
 * Supplies Case + Cloud_Environment__c data for the Aras Cloud Environment Health LWC.
 * Cloud environments are linked through Account (Case.AccountId → Cloud_Environment__c.Account__c).
 */
public with sharing class ArasCloudEnvironmentHealthController {
    public class EnvironmentHealthPayload {
        @AuraEnabled
        public Case caseRecord { get; set; }
        @AuraEnabled
        public Cloud_Environment__c cloudEnvironment { get; set; }
        @AuraEnabled
        public Boolean hasCloudEnvironment { get; set; }
    }

    @AuraEnabled(cacheable=true)
    public static EnvironmentHealthPayload getEnvironmentHealth(Id caseId) {
        EnvironmentHealthPayload payload = new EnvironmentHealthPayload();
        payload.hasCloudEnvironment = false;
        payload.caseRecord = null;
        payload.cloudEnvironment = null;

        if (caseId == null) {
            return payload;
        }

        List<Case> cases = [
            SELECT Id, CaseNumber, Subject, AccountId, Status, Priority
            FROM Case
            WHERE Id = :caseId
            LIMIT 1
        ];

        if (cases.isEmpty()) {
            return payload;
        }

        Case c = cases[0];
        payload.caseRecord = c;

        if (c.AccountId == null) {
            return payload;
        }

        List<Cloud_Environment__c> envs = [
            SELECT
                Id,
                Name,
                Environment_Name__c,
                Environment_Type__c,
                Region__c,
                Status__c,
                Last_Heartbeat_Date__c,
                Next_Maintenance_Window__c
            FROM Cloud_Environment__c
            WHERE Account__c = :c.AccountId
            ORDER BY LastModifiedDate DESC
            LIMIT 1
        ];

        if (!envs.isEmpty()) {
            payload.cloudEnvironment = envs[0];
            payload.hasCloudEnvironment = true;
        }

        return payload;
    }
}
