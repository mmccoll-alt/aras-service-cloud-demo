/**
 * Aras Service Cloud demo sample data.
 *
 * Prerequisite: assign permission set `Aras_Demo_Data_Access` to the user running this script
 * (CRUD + FLS on custom objects; Case read/edit for parent access). Deploy from
 * `force-app/main/default/permissionsets/Aras_Demo_Data_Access.permissionset-meta.xml`.
 *
 * Run: sf apex run -f scripts/apex/aras_sample_data.apex -o my-demo-org
 *
 * Case Type (this org’s picklist): "Product Support" = Support cases; "Account Support" = Cloud Services cases.
 * Time entries use Status "Working" (this org has no "In Progress"; treat Working as in-flight).
 */
Id bhId = [SELECT Id FROM BusinessHours WHERE IsDefault = TRUE LIMIT 1].Id;
Id caseRtId = [
    SELECT Id FROM RecordType WHERE SObjectType = 'Case' AND DeveloperName = 'SDO_Service_Case' LIMIT 1
]
.Id;
Id agentId = UserInfo.getUserId();

List<Account> accs = new List<Account>{
    new Account(Name = 'Aras Solutions Inc.'),
    new Account(Name = 'Global Innovations Corp.'),
    new Account(Name = 'Tech Manufacturing LLC'),
    new Account(Name = 'Japan Digital Systems'),
    new Account(Name = 'European Advanced Labs')
};
insert accs;

List<Contact> contacts = new List<Contact>{
    new Contact(LastName = 'Morgan', FirstName = 'Alex', AccountId = accs[0].Id, Email = 'alex.morgan@aras.demo'),
    new Contact(LastName = 'Chen', FirstName = 'Jordan', AccountId = accs[1].Id, Email = 'jordan.chen@aras.demo'),
    new Contact(LastName = 'Okafor', FirstName = 'Sam', AccountId = accs[2].Id, Email = 'sam.okafor@aras.demo'),
    new Contact(LastName = 'Tanaka', FirstName = 'Yuki', AccountId = accs[3].Id, Email = 'yuki.tanaka@aras.demo'),
    new Contact(LastName = 'Kowalski', FirstName = 'Elena', AccountId = accs[4].Id, Email = 'elena.kowalski@aras.demo')
};
insert contacts;

List<Cloud_Environment__c> envs = new List<Cloud_Environment__c>{
    new Cloud_Environment__c(
        Name = 'US-Prod-01',
        Account__c = accs[0].Id,
        Environment_Name__c = 'Aras PLM US Production',
        Environment_Type__c = 'Production',
        Region__c = 'North_America',
        Status__c = 'Active',
        Last_Heartbeat_Date__c = System.now().addHours(-1),
        Next_Maintenance_Window__c = System.now().addDays(14)
    ),
    new Cloud_Environment__c(
        Name = 'Global-Staging-01',
        Account__c = accs[1].Id,
        Environment_Name__c = 'Innovator Staging (Global)',
        Environment_Type__c = 'Staging',
        Region__c = 'EMEA',
        Status__c = 'Active',
        Last_Heartbeat_Date__c = System.now().addHours(-2),
        Next_Maintenance_Window__c = System.now().addDays(7)
    ),
    new Cloud_Environment__c(
        Name = 'Mfg-Dev-01',
        Account__c = accs[2].Id,
        Environment_Name__c = 'Manufacturing Dev Cluster',
        Environment_Type__c = 'Development',
        Region__c = 'North_America',
        Status__c = 'Under_Maintenance',
        Last_Heartbeat_Date__c = System.now().addDays(-1),
        Next_Maintenance_Window__c = System.now().addDays(1)
    ),
    new Cloud_Environment__c(
        Name = 'JP-Sandbox-01',
        Account__c = accs[3].Id,
        Environment_Name__c = 'Tokyo QMS Sandbox',
        Environment_Type__c = 'Sandbox',
        Region__c = 'Japan',
        Status__c = 'Active',
        Last_Heartbeat_Date__c = System.now().addMinutes(-30),
        Next_Maintenance_Window__c = System.now().addDays(21)
    ),
    new Cloud_Environment__c(
        Name = 'EU-Prod-01',
        Account__c = accs[4].Id,
        Environment_Name__c = 'EAL Requirements EU Production',
        Environment_Type__c = 'Production',
        Region__c = 'EMEA',
        Status__c = 'Active',
        Last_Heartbeat_Date__c = System.now().addHours(-3),
        Next_Maintenance_Window__c = System.now().addDays(10)
    )
};
insert envs;

List<Case> supportCases = new List<Case>();
for (Integer i = 0; i < 5; i++) {
    supportCases.add(
        new Case(
            RecordTypeId = caseRtId,
            BusinessHoursId = bhId,
            AccountId = accs[i].Id,
            ContactId = contacts[i].Id,
            Subject = 'Support: PLM issue — ' + accs[i].Name,
            Type = 'Product Support',
            Status = 'Working',
            Origin = 'Website'
        )
    );
}
insert supportCases;
supportCases = [SELECT Id, CaseNumber FROM Case WHERE Id IN :supportCases];

List<Case> cloudCases = new List<Case>();
for (Integer i = 0; i < 5; i++) {
    cloudCases.add(
        new Case(
            RecordTypeId = caseRtId,
            BusinessHoursId = bhId,
            AccountId = accs[i].Id,
            ContactId = contacts[i].Id,
            Subject = 'Cloud Services: environment review — ' + accs[i].Name,
            Type = 'Account Support',
            Status = 'New',
            Origin = 'Email'
        )
    );
}
insert cloudCases;
cloudCases = [SELECT Id, CaseNumber, Subject FROM Case WHERE Id IN :cloudCases];

List<Time_Entry__c> timeEntries = new List<Time_Entry__c>();
for (Integer i = 0; i < 5; i++) {
    Case c = supportCases[i];
    timeEntries.add(
        new Time_Entry__c(
            Name = 'Time — ' + c.CaseNumber,
            Case__c = c.Id,
            Agent__c = agentId,
            Start_Time__c = System.now().addDays(-1).addHours(i),
            End_Time__c = System.now().addDays(-1).addHours(i).addHours(1),
            Description__c = 'Triage, investigation, and customer follow-up for support case ' + c.CaseNumber + '.'
        )
    );
}
insert timeEntries;

List<Product_Request__c> productReqs = new List<Product_Request__c>{
    new Product_Request__c(
        Name = 'REQ — BOM sync gap',
        Case__c = supportCases[0].Id,
        Product__c = 'Aras_Innovator',
        Request_Type__c = 'Bug',
        Severity__c = 'High',
        Status__c = 'Under_Review',
        Jira_ID__c = 'ARAS-DEMO-2001',
        Description__c = 'BOM revision not visible in viewer for one sub-assembly.'
    ),
    new Product_Request__c(
        Name = 'REQ — ECO workflow shortcut',
        Case__c = supportCases[1].Id,
        Product__c = 'Aras_Requirements',
        Request_Type__c = 'Enhancement',
        Severity__c = 'Medium',
        Status__c = 'New',
        Jira_ID__c = 'ARAS-DEMO-2002',
        Description__c = 'Allow optional parallel approval in fast-track ECOs.'
    ),
    new Product_Request__c(
        Name = 'REQ — SPC export limit',
        Case__c = supportCases[2].Id,
        Product__c = 'Aras_Quality',
        Request_Type__c = 'Bug',
        Severity__c = 'Low',
        Status__c = 'Planned',
        Jira_ID__c = 'ARAS-DEMO-2003',
        Description__c = 'CSV export caps rows at 10k for large SPC data sets.'
    )
};
insert productReqs;

List<String> milestoneNames = new List<String>{
    'Initial health check',
    'Handover to cloud team',
    'UAT sign-off',
    'Cutover window',
    '30-day post-go-live review'
};

List<Service_Milestone__c> milestones = new List<Service_Milestone__c>();
for (Integer i = 0; i < 5; i++) {
    Case c = cloudCases[i];
    milestones.add(
        new Service_Milestone__c(
            Name = 'Milestone — ' + c.CaseNumber,
            Case__c = c.Id,
            Milestone_Name__c = milestoneNames[i],
            Due_Date__c = Date.today().addDays(7 * (i + 1)),
            Status__c = (i < 2) ? 'In_Progress' : 'Not_Started',
            Assigned_To__c = agentId,
            Description__c = 'Cloud services milestone for ' + c.Subject
        )
    );
}
insert milestones;

System.debug(
    'Aras sample data: ' +
        accs.size() + ' accounts, ' +
        contacts.size() + ' contacts, ' +
        envs.size() + ' cloud envs, ' +
        (supportCases.size() + cloudCases.size()) + ' cases, ' +
        timeEntries.size() + ' time entries, ' +
        productReqs.size() + ' product requests, ' +
        milestones.size() + ' milestones.'
);
