# Aras Service Cloud Demo

Salesforce **Service Cloud** reference implementation for **Aras** (PLM software) scenarios: time tracking, product requests, cloud environment health, and case milestone tracking. The project is an **SFDX** app (`sourceApiVersion` 66) under `force-app/main/default/`.

## Contents

| Area | Description |
|------|-------------|
| **Custom objects** | `Time_Entry__c`, `Product_Request__c`, `Cloud_Environment__c`, `Service_Milestone__c` |
| **Case extension** | `Case.Cloud_Environment__c` (lookup to `Cloud_Environment__c`) for automation and UI |
| **Automation** | Record-triggered **Flow** links production cloud environments to cases and sets **Priority** |
| **UI** | **LWC** dashboard on **Case** for cloud environment health |
| **Apex** | Read-only controller + tests for the LWC |
| **Access** | Permission set for object/field access used in the demo |
| **Sample data** | Optional **anonymous Apex** script to seed records |

## Custom objects

### Time_Entry__c
- **Case__c** — Master-Detail to **Case**
- **Agent__c** — Lookup to **User**
- **Start_Time__c**, **End_Time__c** — Date/Time
- **Duration_Minutes__c** — Formula: `(End_Time__c - Start_Time__c) * 1440` (minutes)
- **Description__c** — Long text

### Product_Request__c
- **Case__c** — Lookup to **Case**
- **Product__c** — Aras product line (Innovator, Requirements, Manufacturing, Quality)
- **Request_Type__c**, **Severity__c**, **Status__c** — Picklists
- **Jira_ID__c** — Text, external ID, unique
- **Description__c** — Long text

### Cloud_Environment__c
- **Account__c** — Lookup to **Account**
- **Environment_Name__c** — Text
- **Environment_Type__c**, **Region__c**, **Status__c** — Picklists
- **Last_Heartbeat_Date__c**, **Next_Maintenance_Window__c** — Date/Time

### Service_Milestone__c
- **Case__c** — Master-Detail to **Case**
- **Milestone_Name__c**, **Due_Date__c**, **Status__c** — Text / Date / picklist
- **Assigned_To__c** — Lookup to **User**
- **Description__c** — Long text

## Flow: `Aras_Case_Cloud_Services_Automation`

**Record-Triggered Flow** (after save, on Case create and update).

1. If **`Case.Cloud_Environment__c`** is **blank**:
   - If the case has an **Account**, the flow queries **`Cloud_Environment__c`** where `Account__c` matches and **`Environment_Type__c`** = `Production`, ordered by **`Last_Heartbeat_Date__c`** descending, first row only.
   - **Found** — sets **`Cloud_Environment__c`** to that record and **`Priority`** to **High**.
   - **Not found** (including no Account) — sets **`Priority`** to **Medium** only.
2. If **`Cloud_Environment__c`** is **not blank** — sets **`Priority`** to **High**.

## LWC: `arasCloudEnvironmentHealth`

Placed on the **Case** record page. **Card** titled “Cloud Environment Health” shows environment fields, **badges** for status, **formatted** heartbeat and maintenance times, static “Recent Cloud Activity” and “Maintenance Log” content, and a **View Full Environment Details** button (navigates to a `Cloud_Environment__c` record).

**Apex** (`ArasCloudEnvironmentHealthController`) is `@AuraEnabled(cacheable=true)` and returns the Case plus the most recently modified **`Cloud_Environment__c`** for **`Case.AccountId`** (the **`Case.Cloud_Environment__c`** field is set by the Flow and can be used in future to drive the same UI directly).

## Permission set: `Aras_Demo_Data_Access`

Grants object and field access for the Aras custom objects, **Case** (including **Cloud_Environment** lookup), and related custom fields, so demo users can run the LWC, Flow-driven updates, and data scripts. Adjust or clone for production-style least privilege.

## Sample data

`scripts/apex/aras_sample_data.apex` inserts sample Accounts, Contacts, `Cloud_Environment__c` rows, Cases, `Time_Entry__c`, `Product_Request__c`, and `Service_Milestone__c` records. Assign **`Aras_Demo_Data_Access`** to the user running the script. See comments in the script for org picklist value mappings (e.g. **Case** **Type** and **Status** may differ from generic labels in your org).

## Project setup

```bash
# Authenticate (example)
sf org login web --alias my-demo-org --set-default

# Deploy metadata
sf project deploy start --source-dir force-app --target-org my-demo-org
```

**Package directory:** `force-app` (see `sfdx-project.json`).

## Git / GitHub

The intended GitHub repository name is **`aras-service-cloud-demo`**. The project is initialized on **`main`** with a single initial commit of all tracked sources (SFDX metadata under `force-app`, `README`, scripts, and tooling config).

**Create the remote and push (replace `OWNER` with your org or user):**

```bash
gh repo create aras-service-cloud-demo --private --source=. --remote=origin --push
# Or create an empty repository in the GitHub UI, then:
git remote add origin https://github.com/OWNER/aras-service-cloud-demo.git
git push -u origin main
```

## License

Demo / educational use unless otherwise specified by your organization.
