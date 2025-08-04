# Corporate Event Monitor - Admin Setup Guide

## Overview
This guide provides step-by-step instructions for Salesforce administrators to set up the Corporate Event Monitor (CEM) package.

## Prerequisites
- Salesforce Enterprise Edition or higher
- System Administrator profile
- API access enabled
- Einstein Platform Services (for AI features)

## Installation Steps

### Phase 1: Package Installation

#### Step 1: Install from AppExchange
1. Navigate to Salesforce AppExchange
2. Search for "Corporate Event Monitor"
3. Click "Get It Now"
4. Select installation option:
   - **Install for Admins Only** (recommended for initial setup)
   - Install for All Users
   - Install for Specific Profiles

#### Step 2: Post-Installation Setup
1. Go to **Setup** → **Installed Packages**
2. Click **Configure** next to Corporate Event Monitor
3. Click **Grant API Access** for external integrations

### Phase 2: Object and Field Configuration

#### Step 3: Custom Objects Verification
Verify the following custom objects were created:

**CEM_Monitor_Setting__c**
- Purpose: Configuration settings for monitored companies
- Key fields: Account__c, Monitor_Active__c, External_Company_ID__c

**CEM_Corporate_Event__c**
- Purpose: Store detected corporate events
- Key fields: Account__c, Event_Type__c, Event_Date__c, Impact_Level__c

**CEM_Corporate_Relationship__c**
- Purpose: Track corporate relationships and hierarchies
- Key fields: Parent_Account__c, Child_Account__c, Relationship_Type__c

**CEM_Data_Snapshot__c (Big Object)**
- Purpose: Historical data for change detection
- Key fields: Account__c, Snapshot_Date__c, Data_Type__c

#### Step 4: Account Object Enhancement
Navigate to **Setup** → **Object Manager** → **Account** → **Fields & Relationships**

Verify these fields were added:
- `CEM_Monitor_Status__c` (Picklist)
- `CEM_Risk_Score__c` (Number)
- `CEM_Last_Event_Date__c` (Date/Time)
- `Companies_House_Number__c` (Text)

#### Step 5: Contact Object Enhancement
Navigate to **Setup** → **Object Manager** → **Contact** → **Fields & Relationships**

Verify these fields were added:
- `Corporate_Role__c` (Picklist)
- `Role_Start_Date__c` (Date)
- `Role_End_Date__c` (Date)
- `Companies_House_ID__c` (Text)

### Phase 3: Permission Configuration

#### Step 6: Permission Sets Assignment
1. Go to **Setup** → **Permission Sets**
2. Assign users to appropriate permission sets:

**CEM_Admin** (for administrators):
- Full access to all CEM objects
- API configuration access
- Monitoring setup permissions

**CEM_User** (for end users):
- Read access to events and dashboards
- Basic monitoring configuration

#### Step 7: Profile Configuration
1. **Custom Object Permissions**:
   - Go to **Setup** → **Profiles**
   - Edit relevant profiles (System Administrator, Sales User, etc.)
   - Grant appropriate permissions to CEM objects

2. **Field-Level Security**:
   - Review field accessibility for each profile
   - Ensure sensitive fields (API keys) are admin-only

### Phase 4: Layout and UI Configuration

#### Step 8: Page Layout Updates
1. **Account Layout**:
   - Go to **Setup** → **Object Manager** → **Account** → **Page Layouts**
   - Edit "Account Layout"
   - Add CEM fields section with:
     - CEM Monitor Status
     - CEM Risk Score
     - CEM Last Event Date
     - Companies House Number

2. **Lightning Record Pages**:
   - Add CEM Dashboard component to Account record pages
   - Add CEM Events List component to Account record pages

#### Step 9: Tab Configuration
1. Go to **Setup** → **Tabs**
2. Verify these custom tabs were created:
   - CEM Dashboard
   - Corporate Events
   - Monitor Settings

3. Add tabs to relevant apps:
   - Sales App
   - Service App
   - Custom CEM App

### Phase 5: App Configuration

#### Step 10: Lightning App Setup
1. Go to **App Manager** in Setup
2. Edit the "Corporate Event Monitor" app
3. Configure navigation items:
   - Home
   - Accounts
   - Contacts
   - CEM Dashboard
   - Corporate Events
   - Monitor Settings

#### Step 11: User Access Configuration
1. Assign the CEM app to appropriate user profiles
2. Set as default app for relevant users (optional)

### Phase 6: Automation Setup

#### Step 12: Flow Configuration
Activate the following flows:
1. **CEM New Account Setup** - Automatically creates monitor settings for new accounts
2. **CEM Event Processing** - Processes detected events and creates notifications

Steps:
1. Go to **Setup** → **Flows**
2. Find each flow and click **Activate**

#### Step 13: Scheduled Jobs Configuration
1. Go to **Setup** → **Apex Classes** → **Schedule Apex**
2. Set up the following scheduled jobs:

**Daily Corporate Monitoring**:
```apex
CEMScheduledJob dailyJob = new CEMScheduledJob();
String cronExp = '0 0 6 * * ?'; // Daily at 6 AM
System.schedule('CEM Daily Monitoring', cronExp, dailyJob);
```

**Weekly Summary Report**:
```apex
CEMWeeklySummary weeklyJob = new CEMWeeklySummary();
String cronExp = '0 0 8 ? * MON'; // Monday at 8 AM
System.schedule('CEM Weekly Summary', cronExp, weeklyJob);
```

### Phase 7: Data Configuration

#### Step 14: Custom Settings Setup
1. Go to **Setup** → **Custom Settings**
2. Configure **CEM Global Settings**:
   - Click **Manage** → **New**
   - Set organization-level defaults:
     - `Enable_Real_Time_Monitoring__c`: false (initially)
     - `Daily_API_Limit__c`: 1000
     - `Default_Alert_Recipients__c`: admin@yourcompany.com
     - `Enable_AI_Classification__c`: true
     - `Confidence_Threshold__c`: 0.7

3. Configure **CEM API Config**:
   - `Companies_House_API_URL__c`: https://api.company-information.service.gov.uk
   - `The_Gazette_API_URL__c`: https://www.thegazette.co.uk/api
   - `Rate_Limit_Delay__c`: 1000 (milliseconds)

#### Step 15: Email Templates Setup
1. Go to **Setup** → **Email Templates**
2. Verify these templates exist:
   - CEM Corporate Event Alert
   - CEM Daily Summary
   - CEM Weekly Report

3. Update template content as needed for your organization

### Phase 8: Remote Site Settings

#### Step 16: External API Access
1. Go to **Setup** → **Remote Site Settings**
2. Verify these remote sites were created:

**Companies House API**:
- Remote Site Name: `Companies_House_API`
- Remote Site URL: `https://api.company-information.service.gov.uk`
- Active: ✓

**The Gazette API**:
- Remote Site Name: `The_Gazette_API`
- Remote Site URL: `https://www.thegazette.co.uk`
- Active: ✓

#### Step 17: CORS Configuration (if needed)
If using Lightning Web Components with external APIs:
1. Go to **Setup** → **CORS**
2. Add allowed origins for external services

### Phase 9: Testing Configuration

#### Step 18: Data Validation
1. Create a test Account with a valid Companies House number
2. Set up monitoring for the test account
3. Verify data retrieval from Companies House API
4. Test event detection and alerting

#### Step 19: User Acceptance Testing
1. Create test scenarios for different user profiles
2. Test Lightning Web Component functionality
3. Verify permission enforcement
4. Test notification delivery

### Phase 10: Go-Live Preparation

#### Step 20: Production Checklist
- [ ] All custom objects and fields configured
- [ ] Permission sets assigned to users
- [ ] Page layouts updated with CEM components
- [ ] Scheduled jobs activated
- [ ] API configurations completed (see API Integration Guide)
- [ ] Email templates customized
- [ ] User training completed
- [ ] Test scenarios validated

#### Step 21: Monitoring Setup
1. Configure Salesforce Event Monitoring (if available)
2. Set up custom dashboards for admin monitoring
3. Create reports for usage analytics

## Troubleshooting

### Common Issues

**Issue: Cannot see CEM fields on Account layout**
- Solution: Check field-level security and page layout configuration

**Issue: API callouts failing**
- Solution: Verify Remote Site Settings and API key configuration

**Issue: Scheduled jobs not running**
- Solution: Check Apex job status in Setup → Apex Jobs

**Issue: Lightning components not loading**
- Solution: Verify user has access to Lightning Experience and appropriate permissions

### Support Resources
- Package documentation: `/docs/`
- Community support: Salesforce Trailblazer Community
- Technical support: contact@yourcompany.com

## Next Steps
After completing the admin setup:
1. Follow the [API Integration Guide](API_INTEGRATION_GUIDE.md) to configure external APIs
2. Review the [User Guide](USER_GUIDE.md) for end-user instructions
3. Consider the [Deployment Guide](DEPLOYMENT_GUIDE.md) for production deployment

---
**Note**: This setup guide assumes a standard Salesforce configuration. Additional customization may be required based on your organization's specific needs and existing configuration.