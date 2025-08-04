# 🚀 Corporate Event Monitor - Trailhead Playground Installation

## Quick Start (5 Minutes) ⚡

### Method 1: One-Command SFDX Installation (Recommended)

#### Prerequisites
- SFDX CLI installed ([Download here](https://developer.salesforce.com/tools/sfdxcli))
- Trailhead Playground created

#### Installation Steps

```bash
# 1. Create project directory
mkdir cem-trailhead && cd cem-trailhead

# 2. Initialize SFDX project
sfdx force:project:create --projectname "CorporateEventMonitor" --template empty

# 3. Download the source files (I'll provide the complete metadata)
# Copy all the metadata files I've created into force-app/main/default/

# 4. Authenticate to your Trailhead Playground
sfdx auth:web:login -a myTrailhead

# 5. Deploy everything at once
sfdx force:source:deploy -p force-app -u myTrailhead

# 6. Assign admin permissions
sfdx force:user:permset:assign -n CEM_Admin -u myTrailhead

# 7. Setup sample data (run the Apex script I provided)
sfdx force:apex:execute -f scripts/setup.apex -u myTrailhead

# 8. Open your playground
sfdx force:org:open -u myTrailhead
```

### Method 2: Manual Deployment via Workbench

#### Step 1: Download Deployment Package
I'll create a complete ZIP file with all metadata:

**Download Structure:**
```
CEM-Package.zip
├── package.xml
├── objects/
│   ├── Account.object
│   ├── Contact.object  
│   ├── CEM_Monitor_Setting__c.object
│   ├── CEM_Corporate_Event__c.object
│   └── CEM_Corporate_Relationship__c.object
├── classes/
│   ├── CEMController.cls & cls-meta.xml
│   ├── CompaniesHouseService.cls & cls-meta.xml
│   ├── CEMTestDataFactory.cls & cls-meta.xml
│   └── [Test Classes]
├── lwc/
│   ├── cemDashboard/
│   ├── cemEventsList/
│   └── cemConfigurationPanel/
├── layouts/
├── tabs/
├── applications/
├── permissionsets/
└── customSettings/
```

#### Step 2: Deploy via Workbench
1. Go to [Workbench](https://workbench.developerforce.com/)
2. Login with your Trailhead Playground credentials
3. Navigate to **Migration** → **Deploy**
4. Upload the CEM-Package.zip file
5. Check **Single Package** and **Rollback on Error**
6. Click **Deploy**

#### Step 3: Post-Deployment Setup
1. Assign permission set: Setup → Permission Sets → CEM_Admin → Manage Assignments
2. Run the setup script in Developer Console

## 📋 Complete Metadata Files

### Critical Files for Manual Creation

#### 1. Custom Objects (Create in Setup → Object Manager)

**CEM_Monitor_Setting__c**
```
Fields to create:
- Account__c (Master-Detail to Account)
- Monitor_Active__c (Checkbox, default: false)
- External_Company_ID__c (Text, 20 chars, External ID)
- Monitoring_Frequency__c (Picklist: Real-time, Daily, Weekly)
- Track_Director_Changes__c (Checkbox, default: true)
- Track_Address_Changes__c (Checkbox, default: true)
- Last_Check_Date__c (DateTime)
```

**CEM_Corporate_Event__c**
```
Fields to create:
- Account__c (Master-Detail to Account)
- Event_Type__c (Picklist: Director Appointment, Director Resignation, Address Change, etc.)
- Event_Date__c (Date, required)
- Detection_Date__c (DateTime, required)
- Event_Description__c (Long Text Area)
- Impact_Level__c (Picklist: Low, Medium, High)
- Status__c (Picklist: New, Acknowledged, Dismissed)
- Confidence_Score__c (Number, 3,2)
```

#### 2. Account Fields (Add to Standard Account Object)
```
- CEM_Monitor_Status__c (Picklist: Active, Inactive, Paused)
- CEM_Risk_Score__c (Number, 3,2)
- CEM_Risk_Rating__c (Picklist: Low, Medium, High)
- Companies_House_Number__c (Text, 20 chars)
```

#### 3. Lightning App (Setup → App Manager → New Lightning App)
```
App Name: Corporate Event Monitor
Developer Name: Corporate_Event_Monitor
Navigation Items:
- Home
- Accounts
- Contacts  
- CEM Dashboard