# 📋 CEM Operational Runbooks

## 🎯 **Support Team Quick Reference**

### **Emergency Contacts & Escalation**
```
Level 1 Support: Help Desk (8am-6pm GMT)
├── Phone: +44-xxx-xxx-xxxx
├── Email: cem-support@company.com
└── Ticket System: ServiceNow Portal

Level 2 Support: Technical Team (24/7)
├── Phone: +44-xxx-xxx-xxxx
├── Email: cem-technical@company.com
└── Slack: #cem-support

Level 3 Support: Development Team (Business Hours)
├── Phone: +44-xxx-xxx-xxxx
├── Email: cem-dev@company.com
└── Slack: #cem-development

Emergency Escalation: (Critical Issues Only)
├── On-Call Manager: +44-xxx-xxx-xxxx
├── Business Owner: jane.smith@company.com
└── Salesforce Support: https://help.salesforce.com
```

---

## 🚨 **Issue Classification & Response Times**

### **Priority Levels:**

#### **P1 - Critical (Response: 15 minutes)**
- Complete system outage
- API completely down
- Data corruption affecting >100 accounts
- Security breach

#### **P2 - High (Response: 2 hours)**
- Partial system functionality lost
- API performance degraded >50%
- Scheduled jobs failing consistently
- Data sync issues affecting >10 accounts

#### **P3 - Medium (Response: 24 hours)**
- Single user unable to access system
- Minor data discrepancies
- Individual job failures
- Performance issues <25% degradation

#### **P4 - Low (Response: 72 hours)**
- Feature requests
- Documentation updates
- Training requests
- Cosmetic UI issues

---

## 📖 **Troubleshooting Runbooks**

### **Runbook 1: API Connection Issues**

#### **Symptoms:**
- "API connection failed" errors in logs
- Companies House data not updating
- Timeouts in API Health Check job

#### **Diagnosis Steps:**
```bash
1. Check API Health Dashboard
   - Navigate to: App Launcher → CEM Admin → API Health
   - Look for: Connection status, response times, error rates

2. Test API Connectivity
   - Developer Console → Anonymous Apex:
   ```apex
   CompaniesHouseService service = new CompaniesHouseService();
   CompaniesHouseService.CompanyProfile result = service.getCompanyProfile('09876543');
   System.debug('API Test Result: ' + result);
   ```

3. Verify API Configuration
   - Setup → Custom Settings → CEM API Config
   - Check: API_Key__c, API_Base_URL__c, Is_Active__c

4. Check Companies House Status
   - Visit: https://status.companieshouse.gov.uk/
   - Verify: No ongoing incidents or maintenance
```

#### **Resolution Steps:**
```bash
Priority 1: Authentication Issues
├── Navigate to Setup → Custom Settings → CEM API Config
├── Click "Manage" → "Edit" on Default record
├── Update API_Key__c with fresh key from Companies House
├── Set Is_Active__c = true
├── Save and test API connection

Priority 2: Network/Firewall Issues  
├── Check Salesforce IP ranges in firewall
├── Verify outbound port 443 is open
├── Test from Setup → Remote Site Settings
├── Contact network team if blocked

Priority 3: API Rate Limiting
├── Review Rate_Limit_Per_Minute__c setting
├── Check recent API call volume
├── Implement exponential backoff if needed
├── Contact Companies House for limit increase
```

#### **Validation:**
- Run API health check
- Verify recent successful API calls in debug logs
- Test with known company number

---

### **Runbook 2: Scheduled Job Failures**

#### **Symptoms:**
- Jobs showing "Failed" status in Apex Jobs
- No recent corporate events created
- Risk scores not updating

#### **Diagnosis Steps:**
```bash
1. Check Job Status
   - Setup → Apex Jobs
   - Filter by: Job Type = "Scheduled Apex"
   - Look for: Failed jobs, error messages

2. Review Job History
   - Setup → Scheduled Jobs
   - Check: Last run time, next run time
   - Note: Any patterns in failures

3. Check Job Logs
   - Developer Console → Logs
   - Filter by: User = "Automated Process"
   - Look for: Exception details, governor limit issues

4. Verify Job Configuration
   - Setup → Scheduled Jobs
   - Check: Cron expression, job class name
   - Ensure: Jobs are active and properly scheduled
```

#### **Resolution Steps:**
```bash
Priority 1: Governor Limit Exceeded
├── Identify limit type from error message
├── Review job batch size settings
├── Reduce batch size in job configuration
├── Reschedule job to spread load

Priority 2: Data Lock Errors
├── Check for long-running operations
├── Review concurrent job schedules
├── Stagger job execution times
├── Implement retry logic with delays

Priority 3: Class/Method Not Found
├── Verify all classes are deployed
├── Check class API versions
├── Redeploy missing components
├── Update job definition if needed
```

#### **Emergency Recovery:**
```apex
// Manual job execution (Developer Console)
HighRiskCompanyMonitorJob job = new HighRiskCompanyMonitorJob();
String cronExp = '0 0 */2 * * ?'; // Every 2 hours
System.schedule('CEM_Emergency_HighRisk', cronExp, job);

// Immediate execution for critical accounts
List<Account> criticalAccounts = [
    SELECT Id, Companies_House_Number__c 
    FROM Account 
    WHERE CEM_Risk_Score__c > 90 
    LIMIT 10
];
System.enqueueJob(new CompaniesHouseApiQueueable(criticalAccounts));
```

---

### **Runbook 3: Data Quality Issues**

#### **Symptoms:**
- Duplicate corporate events
- Incorrect risk scores
- Missing company data

#### **Diagnosis Steps:**
```bash
1. Identify Data Issues
   - Run data quality reports
   - Query for duplicates:
   ```sql
   SELECT Account__c, Event_Type__c, Event_Date__c, COUNT(Id)
   FROM CEM_Corporate_Event__c
   GROUP BY Account__c, Event_Type__c, Event_Date__c
   HAVING COUNT(Id) > 1
   ```

2. Check Data Sources
   - Verify API responses are complete
   - Review data mapping logic
   - Check for transformation errors

3. Validate Business Rules
   - Ensure risk calculation formulas are correct
   - Verify event categorization logic
   - Check relationship validation rules
```

#### **Resolution Steps:**
```bash
Priority 1: Remove Duplicates
├── Identify duplicate records using SOQL
├── Determine which records to keep (newest/most complete)
├── Delete duplicate records
├── Update deduplication logic to prevent recurrence

Priority 2: Fix Risk Scores
├── Run risk recalculation batch job
├── Verify calculation formulas
├── Update accounts with corrected scores
├── Monitor for continued accuracy

Priority 3: Restore Missing Data
├── Identify accounts with missing data
├── Trigger manual API refresh
├── Verify data completeness
├── Update monitoring to catch future gaps
```

#### **Data Recovery Scripts:**
```apex
// Remove duplicate events
List<CEM_Corporate_Event__c> duplicates = [
    SELECT Id FROM CEM_Corporate_Event__c
    WHERE External_Reference__c IN (
        SELECT External_Reference__c
        FROM CEM_Corporate_Event__c
        WHERE External_Reference__c != null
        GROUP BY External_Reference__c
        HAVING COUNT(Id) > 1
    )
    ORDER BY CreatedDate DESC
];
// Keep first, delete rest
delete duplicates;

// Recalculate risk scores
List<Account> accounts = [SELECT Id, CEM_Risk_Score__c FROM Account WHERE Companies_House_Number__c != null];
for (Account acc : accounts) {
    acc.CEM_Risk_Score__c = CorporateEventProcessor.calculateAccountRisk(acc.Id);
}
update accounts;
```

---

### **Runbook 4: Performance Issues**

#### **Symptoms:**
- Slow page load times
- API timeouts
- Job execution timeouts

#### **Diagnosis Steps:**
```bash
1. Monitor System Performance
   - Check Salesforce System Status
   - Review org performance metrics
   - Identify peak usage times

2. Analyze Slow Queries
   - Use Query Plan tool
   - Review SOQL query patterns
   - Check for missing indexes

3. Review Job Performance
   - Check average execution times
   - Monitor governor limit usage
   - Review batch sizes and timing
```

#### **Resolution Steps:**
```bash
Priority 1: Optimize Queries
├── Add selective WHERE clauses
├── Use proper indexing on custom fields
├── Limit result sets with LIMIT clause
├── Use for update sparingly

Priority 2: Improve Job Performance
├── Reduce batch sizes for long-running jobs
├── Implement parallel processing where possible
├── Cache frequently accessed data
├── Use asynchronous processing for non-critical operations

Priority 3: Database Optimization
├── Archive old data regularly
├── Clean up unused records
├── Optimize object relationships
├── Review and update custom indexes
```

---

## ⏰ **Daily Operations Schedule**

### **Daily Checklist (Business Hours)**

#### **Morning Checks (9:00 AM GMT)**
```bash
□ Review overnight job execution results
□ Check API health dashboard for issues
□ Review error logs from past 24 hours
□ Verify critical account monitoring status
□ Check system performance metrics
□ Review P1/P2 tickets from overnight
```

#### **Midday Checks (1:00 PM GMT)**
```bash
□ Monitor real-time job performance
□ Review API call volume and success rates
□ Check for any governor limit warnings
□ Verify data quality metrics
□ Review and respond to new support tickets
```

#### **End of Day Checks (5:00 PM GMT)**
```bash
□ Review daily job completion status
□ Check scheduled job queue for next 24 hours
□ Review and close resolved tickets
□ Document any system changes or issues
□ Prepare handover notes for overnight support
```

### **Weekly Maintenance (Sunday 2:00 AM GMT)**
```bash
□ Run data cleanup and archival processes
□ Review system performance trends
□ Check and rotate API keys if needed
□ Update documentation with any changes
□ Review and test disaster recovery procedures
```

### **Monthly Operations (First Sunday of Month)**
```bash
□ Full system health assessment
□ Review and update monitoring thresholds
□ Test emergency escalation procedures
□ Update system documentation
□ Review user access and permissions
```

---

## 📊 **Monitoring Dashboards**

### **Dashboard 1: System Health**
```
URL: /lightning/n/CEM_System_Health
Refresh: Every 5 minutes

Key Metrics:
├── API Connection Status (Green/Red)
├── Job Success Rate (Target: >98%)
├── Response Time (Target: <2 seconds)
├── Error Rate (Target: <2%)
└── Active User Count
```

### **Dashboard 2: Business Operations**
```
URL: /lightning/n/CEM_Business_Ops
Refresh: Every 15 minutes

Key Metrics:
├── Companies Monitored (Total count)
├── Events Processed Today
├── High Risk Accounts (Score >80)
├── Critical Alerts Generated
└── Data Quality Score
```

### **Dashboard 3: Technical Performance**
```
URL: /lightning/n/CEM_Tech_Performance
Refresh: Every 30 minutes

Key Metrics:
├── Governor Limit Usage (%)
├── Storage Usage (Data/File)
├── API Call Volume by Hour
├── Job Execution Times
└── System Resource Utilization
```

---

## 🔧 **Common Maintenance Tasks**

### **Weekly Tasks**

#### **API Key Rotation (Monthly)**
```bash
1. Generate new API key from Companies House
2. Update CEM_API_Config__c custom setting
3. Test API connectivity with new key
4. Monitor for 24 hours to ensure stability
5. Deactivate old key
```

#### **Data Archival (Weekly)**
```apex
// Archive events older than 2 years
List<CEM_Corporate_Event__c> oldEvents = [
    SELECT Id FROM CEM_Corporate_Event__c 
    WHERE Event_Date__c < :Date.today().addYears(-2)
];

// Export to CSV before deletion
// [Export process here]

// Delete after successful export
delete oldEvents;
```

#### **Performance Optimization (Monthly)**
```bash
1. Review slow-running queries
2. Update custom field indexes as needed
3. Optimize batch job sizes
4. Clean up debug logs older than 7 days
5. Review and update governor limit monitoring
```

---

## 📞 **Escalation Procedures**

### **When to Escalate:**

#### **To Level 2 Support:**
- Unable to resolve within SLA timeframe
- Issue requires system configuration changes
- Multiple users affected
- Data integrity concerns

#### **To Level 3 Support:**
- Code changes required
- Architecture modifications needed
- Integration issues with external systems
- Performance issues requiring optimization

#### **To Emergency On-Call:**
- Complete system outage
- Security incident
- Data corruption affecting business operations
- Any P1 issue outside business hours

### **Escalation Information to Provide:**
```
□ Ticket number and priority level
□ Detailed issue description
□ Steps already taken to resolve
□ Business impact assessment
□ Timeline of events
□ Error messages and logs
□ Number of users/accounts affected
□ Workaround availability
```

---

## 📚 **Reference Links**

### **Internal Documentation:**
- Technical Support Manual: `/docs/TECHNICAL_SUPPORT_MANUAL.md`
- Component Specifications: `/docs/COMPONENT_TECHNICAL_SPECS.md`
- API Documentation: `/docs/api-reference/`
- User Guides: `/docs/user-guides/`

### **External Resources:**
- Salesforce Status: https://status.salesforce.com
- Companies House API: https://developer.companieshouse.gov.uk
- Salesforce Help: https://help.salesforce.com
- Developer Console Help: https://developer.salesforce.com/docs

### **Emergency Procedures:**
- Disaster Recovery Plan: `/docs/disaster-recovery.md`
- Security Incident Response: `/docs/security-incident-response.md`
- Business Continuity Plan: `/docs/business-continuity.md`

---

**⚠️ Remember:** Always follow change management procedures for any system modifications, and document all actions taken during incident resolution.