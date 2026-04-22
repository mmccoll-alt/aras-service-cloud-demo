@IsTest
private class ArasCloudEnvironmentHealthControllerTest {
    @IsTest
    static void returnsEnvironmentWhenLinkedViaAccount() {
        Id bhId = [SELECT Id FROM BusinessHours WHERE IsDefault = TRUE LIMIT 1].Id;

        Account acc = new Account(Name = 'Aras Cloud Test Account');
        insert acc;

        Cloud_Environment__c env = new Cloud_Environment__c(
            Name = 'TEST-ENV',
            Account__c = acc.Id,
            Environment_Name__c = 'Integration Test Env',
            Environment_Type__c = 'Production',
            Region__c = 'North_America',
            Status__c = 'Active',
            Last_Heartbeat_Date__c = System.now(),
            Next_Maintenance_Window__c = System.now().addDays(30)
        );
        insert env;

        Case c = new Case(
            Subject = 'Test cloud case',
            AccountId = acc.Id,
            BusinessHoursId = bhId,
            Status = 'New',
            Origin = 'Email'
        );
        insert c;

        Test.startTest();
        ArasCloudEnvironmentHealthController.EnvironmentHealthPayload payload = ArasCloudEnvironmentHealthController.getEnvironmentHealth(
            c.Id
        );
        Test.stopTest();

        System.assertNotEquals(null, payload.caseRecord, 'Case should be returned');
        System.assertEquals(true, payload.hasCloudEnvironment, 'Should find cloud env via Account');
        System.assertEquals(env.Id, payload.cloudEnvironment.Id);
        System.assertEquals('Integration Test Env', payload.cloudEnvironment.Environment_Name__c);
    }

    @IsTest
    static void emptyWhenNoAccountOnCase() {
        Id bhId = [SELECT Id FROM BusinessHours WHERE IsDefault = TRUE LIMIT 1].Id;

        Case c = new Case(
            Subject = 'No account',
            BusinessHoursId = bhId,
            Status = 'New',
            Origin = 'Email'
        );
        insert c;

        ArasCloudEnvironmentHealthController.EnvironmentHealthPayload payload = ArasCloudEnvironmentHealthController.getEnvironmentHealth(
            c.Id
        );

        System.assertEquals(false, payload.hasCloudEnvironment);
        System.assertEquals(null, payload.cloudEnvironment);
    }

    @IsTest
    static void emptyWhenCaseIdNull() {
        ArasCloudEnvironmentHealthController.EnvironmentHealthPayload payload = ArasCloudEnvironmentHealthController.getEnvironmentHealth(null);
        System.assertEquals(false, payload.hasCloudEnvironment);
    }
}
