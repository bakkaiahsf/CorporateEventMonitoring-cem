# Corporate Event Monitor - Deployment Guide

## Overview
This guide provides comprehensive instructions for deploying the Corporate Event Monitor (CEM) package from development to production environments.

## Prerequisites

### Development Environment
- SFDX CLI installed and configured
- Visual Studio Code with Salesforce extensions
- Git repository access
- Node.js 18+ for npm scripts

### Target Environments
- **Sandbox**: For testing and user acceptance
- **Production**: Live customer environment
- **Packaging Org**: For AppExchange package creation

## Deployment Methods

### Method 1: SFDX Source Deployment (Recommended for Development)

#### Step 1: Environment Setup
```bash
# Clone the repository
git clone https://github.com/your-org/corporate-event-monitor.git
cd corporate-event-monitor

# Install dependencies
npm install

# Authenticate to target org
sfdx auth:web:login -a myOrg -d
```

#### Step 2: Pre-Deployment Validation
```bash
# Run local tests
npm run test

# Validate deployment (checkonly)
sfdx force:source:deploy --checkonly --sourcepath force-app --targetusername myOrg

# Run specific test classes
sfdx force:apex:test:run --testlevel RunSpecifiedTests --classnames CEMControllerTest,CompaniesHouseServiceTest --targetusername myOrg
```

#### Step 3: Deploy Source
```bash
# Deploy all source
sfdx force:source:deploy --sourcepath force-app --targetusername myOrg

# Deploy specific components
sfdx force:source:deploy --sourcepath force-app/main/default/classes,force-app/main/default/objects --targetusername myOrg

# Deploy with test execution
sfdx force:source:deploy --sourcepath force-app --testlevel RunLocalTests --targetusername myOrg
```

#### Step 4: Post-Deployment Configuration
```bash
# Assign permission sets
sfdx force:user:permset:assign --permsetname CEM_Admin --targetusername myOrg

# Import sample data
sfdx force:data:tree:import --sobjecttreefiles config/admin-setup-data.json --targetusername myOrg

# Schedule Apex jobs
sfdx force:apex:execute --apexcodefile scripts/schedule-jobs.apex --targetusername myOrg
```

### Method 2: Metadata API Deployment

#### Step 1: Generate Deployment Package
```bash
# Convert source to metadata format
sfdx force:source:convert --rootdir force-app --outputdir deploy-pkg

# Create package.xml from source
sfdx force:source:manifest:create --sourcepath force-app --manifestname package.xml
```

#### Step 2: Deploy Using Metadata API
```bash
# Deploy with Metadata API
sfdx force:mdapi:deploy --deploydir deploy-pkg --targetusername myOrg --testlevel RunLocalTests

# Check deployment status
sfdx force:mdapi:deploy:report --jobid 0Af...

# Quick deploy (if validation successful)
sfdx force:mdapi:deploy:report --jobid 0Af... --coverageformatters clover
```

### Method 3: Managed Package Deployment (AppExchange)

#### Step 1: Package Creation in Packaging Org
```bash
# Create package (first time only)
sfdx force:package:create --name "CorporateEventMonitor" --packagetype Managed --path force-app --targetdevhubusername devhub

# Create package version
sfdx force:package:version:create --package CorporateEventMonitor --installationkeybypass --wait 10 --targetdevhubusername devhub

# Promote package version for release
sfdx force:package:version:promote --package CorporateEventMonitor@1.0.0-1 --targetdevhubusername devhub
```

#### Step 2: Install in Target Org
```bash
# Install package
sfdx force:package:install --package 04t... --targetusername myOrg --wait 10

# Check installation status
sfdx force:package:installed:list --targetusername myOrg
```

## Environment-Specific Configurations

### Sandbox Deployment

#### Configuration Steps:
1. **API Keys**: Use test API keys for Companies House
2. **Custom Settings**: Configure with sandbox-appropriate values
3. **Email Settings**: Set test email addresses for notifications
4. **Scheduled Jobs**: Reduced frequency for testing

```apex
// Sandbox-specific settings
CEM_Global_Settings__c settings = new CEM_Global_Settings__c();
settings.Companies_House_API_Key__c = 'test-api-key';
settings.Enable_Real_Time_Monitoring__c = false;
settings.Daily_API_Limit__c = 100; // Reduced for testing
settings.Default_Alert_Recipients__c = 'test@company.com';
upsert settings;
```

### Production Deployment

#### Pre-Production Checklist:
- [ ] All tests pass with >75% code coverage
- [ ] User acceptance testing completed
- [ ] Performance testing validated
- [ ] Security review completed
- [ ] Backup of current production state
- [ ] Rollback plan documented
- [ ] Production API keys configured
- [ ] Monitoring and alerting configured

#### Production Configuration:
```apex
// Production settings
CEM_Global_Settings__c settings = new CEM_Global_Settings__c();
settings.Companies_House_API_Key__c = 'prod-api-key';
settings.Enable_Real_Time_Monitoring__c = true;
settings.Daily_API_Limit__c = 10000;
settings.Default_Alert_Recipients__c = 'alerts@company.com';
settings.Enable_Debug_Logging__c = false;
upsert settings;
```

## Deployment Scripts

### Automated Deployment Script
```bash
#!/bin/bash
# deploy.sh - Automated deployment script

set -e

ORG_ALIAS=$1
ENVIRONMENT=$2

if [ -z "$ORG_ALIAS" ] || [ -z "$ENVIRONMENT" ]; then
    echo "Usage: ./deploy.sh <org-alias> <environment>"
    exit 1
fi

echo "Starting deployment to $ORG_ALIAS ($ENVIRONMENT)..."

# Pre-deployment validation
echo "Running pre-deployment tests..."
npm run test
sfdx force:source:deploy --checkonly --sourcepath force-app --targetusername $ORG_ALIAS

# Deploy source
echo "Deploying source code..."
sfdx force:source:deploy --sourcepath force-app --targetusername $ORG_ALIAS

# Post-deployment configuration
echo "Configuring permissions..."
sfdx force:user:permset:assign --permsetname CEM_Admin --targetusername $ORG_ALIAS

# Environment-specific configuration
if [ "$ENVIRONMENT" = "production" ]; then
    echo "Applying production configuration..."
    sfdx force:apex:execute --apexcodefile scripts/prod-config.apex --targetusername $ORG_ALIAS
elif [ "$ENVIRONMENT" = "sandbox" ]; then
    echo "Applying sandbox configuration..."
    sfdx force:apex:execute --apexcodefile scripts/sandbox-config.apex --targetusername $ORG_ALIAS
fi

# Schedule jobs
echo "Scheduling Apex jobs..."
sfdx force:apex:execute --apexcodefile scripts/schedule-jobs.apex --targetusername $ORG_ALIAS

echo "Deployment completed successfully!"
```

### Data Migration Script
```javascript
// scripts/data-migration.js
const fs = require('fs');
const { execSync } = require('child_process');

async function migrateData(sourceOrg, targetOrg) {
    console.log('Starting data migration...');
    
    // Export data from source
    const queries = [
        'SELECT Id, Name, CEM_Monitor_Status__c FROM Account WHERE CEM_Monitor_Status__c != null',
        'SELECT Id, Account__c, Monitor_Active__c FROM CEM_Monitor_Setting__c',
        'SELECT Id, Account__c, Event_Type__c, Event_Date__c FROM CEM_Corporate_Event__c'
    ];
    
    for (const query of queries) {
        const objectName = query.match(/FROM (\w+)/)[1];
        console.log(`Exporting ${objectName}...`);
        
        execSync(`sfdx force:data:soql:query --query "${query}" --resultformat csv --targetusername ${sourceOrg} > data/${objectName}.csv`);
    }
    
    // Import data to target
    const importOrder = ['Account', 'CEM_Monitor_Setting__c', 'CEM_Corporate_Event__c'];
    
    for (const objectName of importOrder) {
        if (fs.existsSync(`data/${objectName}.csv`)) {
            console.log(`Importing ${objectName}...`);
            execSync(`sfdx force:data:bulk:upsert --sobjecttype ${objectName} --csvfile data/${objectName}.csv --externalid Id --targetusername ${targetOrg}`);
        }
    }
    
    console.log('Data migration completed!');
}

// Run migration
const [sourceOrg, targetOrg] = process.argv.slice(2);
migrateData(sourceOrg, targetOrg);
```

## Testing Strategy

### Test Execution Plan

#### Unit Tests
```bash
# Run all Apex tests
sfdx force:apex:test:run --testlevel RunLocalTests --resultformat human --codecoverage

# Run specific test classes
sfdx force:apex:test:run --tests CEMControllerTest,CompaniesHouseServiceTest --resultformat json
```

#### Integration Tests
```bash
# Test API integrations
sfdx force:apex:test:run --tests CEMIntegrationTest --resultformat human

# Test batch processes
sfdx force:apex:test:run --tests CEMBatchProcessorTest --resultformat human
```

#### UI Tests (Manual)
1. **Dashboard Functionality**
   - Load dashboard with sample data
   - Test refresh functionality
   - Verify metric calculations

2. **Configuration Panel**
   - Update monitoring settings
   - Test validation rules
   - Verify save functionality

3. **Events Management**
   - Create test events
   - Process event actions
   - Test filtering and sorting

### Performance Testing

#### Load Testing Script
```apex
// scripts/load-test.apex
// Create test data for performance testing

List<Account> testAccounts = new List<Account>();
for (Integer i = 0; i < 1000; i++) {
    testAccounts.add(new Account(
        Name = 'Test Company ' + i,
        Companies_House_Number__c = String.valueOf(10000000 + i)
    ));
}
insert testAccounts;

List<CEM_Monitor_Setting__c> settings = new List<CEM_Monitor_Setting__c>();
for (Account acc : testAccounts) {
    settings.add(new CEM_Monitor_Setting__c(
        Account__c = acc.Id,
        Monitor_Active__c = true,
        External_Company_ID__c = acc.Companies_House_Number__c
    ));
}
insert settings;

// Test batch processing
CEMBatchProcessor batch = new CEMBatchProcessor();
Database.executeBatch(batch, 200);
```

## Monitoring and Maintenance

### Post-Deployment Monitoring

#### Health Checks
```bash
# Check scheduled jobs
sfdx force:data:soql:query --query "SELECT Id, ApexClass.Name, State, NextFireTime FROM CronTrigger WHERE ApexClass.Name LIKE 'CEM%'" --targetusername myOrg

# Check API usage
sfdx force:data:soql:query --query "SELECT COUNT() FROM CEM_Usage_Metric__c WHERE CreatedDate = TODAY" --targetusername myOrg

# Check error logs
sfdx force:data:soql:query --query "SELECT Id, CreatedDate, Message__c FROM CEM_Error_Log__c WHERE CreatedDate = TODAY ORDER BY CreatedDate DESC LIMIT 10" --targetusername myOrg
```

#### Performance Metrics
- API response times
- Batch job execution times
- Database query performance
- User interface load times

### Maintenance Tasks

#### Weekly Tasks
- Review error logs
- Check API usage against limits
- Verify scheduled job execution
- Monitor data storage usage

#### Monthly Tasks
- Review performance metrics
- Update API keys if needed
- Clean up old data snapshots
- Review and update test data

#### Quarterly Tasks
- Security review
- Performance optimization
- Dependency updates
- User training updates

## Rollback Procedures

### Immediate Rollback (Emergency)
```bash
# For metadata deployments
sfdx force:mdapi:deploy --deploydir previous-version --targetusername myOrg

# For source deployments
git checkout previous-release-tag
sfdx force:source:deploy --sourcepath force-app --targetusername myOrg
```

### Gradual Rollback
1. **Disable monitoring**: Set all Monitor_Active__c to false
2. **Stop scheduled jobs**: Delete or deactivate cron triggers
3. **Preserve data**: Export critical data before component removal
4. **Remove components**: Reverse deployment order

### Data Recovery
```bash
# Export critical data before rollback
sfdx force:data:tree:export --query "SELECT Id, Name, (SELECT Id, Event_Type__c FROM Corporate_Events__r) FROM Account WHERE Id IN (SELECT Account__c FROM CEM_Monitor_Setting__c)" --prefix backup --outputdir data/backup
```

## Troubleshooting

### Common Deployment Issues

#### Issue: Code Coverage Failure
**Solution**:
```bash
# Run tests individually to identify issues
sfdx force:apex:test:run --tests CEMControllerTest --resultformat json

# Check test method coverage
sfdx force:apex:test:report --testrunid 707... --codecoverage
```

#### Issue: Custom Setting Access
**Solution**:
```apex
// Ensure custom settings are accessible
CEM_Global_Settings__c.getOrgDefaults();
CEM_API_Config__c.getInstance('CompaniesHouse');
```

#### Issue: Permission Errors
**Solution**:
```bash
# Verify permission set assignment
sfdx force:user:permset:assign --permsetname CEM_Admin --onbehalfof user@company.com --targetusername myOrg
```

### Support Contacts

#### Technical Support
- **Primary Contact**: support@yourcompany.com
- **Emergency Hotline**: +44 xxx xxx xxxx
- **Documentation**: https://docs.yourcompany.com/cem

#### Escalation Path
1. **Level 1**: Implementation Team
2. **Level 2**: Technical Lead
3. **Level 3**: Product Owner
4. **Level 4**: Salesforce Partner Support

## Appendices

### Appendix A: Package Dependencies
```json
{
  "dependencies": [
    {
      "package": "Salesforce Lightning Platform",
      "version": "59.0"
    },
    {
      "package": "Einstein Platform Services",
      "version": "Latest"
    }
  ]
}
```

### Appendix B: API Rate Limits
| Service | Free Tier | Paid Tier | Rate Limit |
|---------|-----------|-----------|------------|
| Companies House | 600/5min | 600/5min | 10,000/day |
| The Gazette | 60/min | 300/min | 1,000/day |
| Einstein Platform | 1,000/month | Custom | Varies |

### Appendix C: Storage Estimates
| Component | Records/Month | Storage/Record | Total |
|-----------|---------------|----------------|-------|
| Corporate Events | 1,000 | 2KB | 2MB |
| Data Snapshots | 10,000 | 5KB | 50MB |
| Audit Logs | 5,000 | 1KB | 5MB |
| **Total** | | | **57MB/month** |

### Appendix D: Required Salesforce Features
- Lightning Experience
- Apex and Visualforce
- Custom Objects and Fields
- Lightning Web Components
- Platform Events
- Big Objects (for data snapshots)
- Einstein Platform Services
- Named Credentials
- Remote Site Settings

---

**Document Version**: 1.0  
**Last Updated**: January 2025  
**Review Date**: April 2025