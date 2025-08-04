# ⏰ CEM Scheduled Jobs & Daily Operations Guide

## 📅 **Job Scheduling Overview**

### **Scheduling Strategy:**
The CEM system uses a multi-tiered monitoring approach with different frequencies based on risk levels and operational requirements.

```
Risk-Based Monitoring Schedule:
├── Critical Risk (Score >90): Every 30 minutes
├── High Risk (Score 80-90): Every 2 hours  
├── Medium Risk (Score 40-79): Every 6 hours
├── Low Risk (Score <40): Daily
└── Maintenance Tasks: Weekly/Monthly
```

---

## 🕐 **Daily Job Schedule (GMT)**

### **24-Hour Job Timeline**

#### **00:00 - Midnight Operations**
```
00:00 - Daily Low Risk Monitoring
├── Job: CEM_LowRiskMonitoring
├── Class: LowRiskCompanyMonitorJob.cls
├── Cron: 0 0 0 * * ?
├── Duration: ~45 minutes
├── Companies: ~5,000 low-risk accounts
└── Purpose: Routine compliance and health check

00:30 - System Health Check
├── Job: CEM_SystemHealthCheck
├── Class: SystemHealthCheckJob.cls  
├── Cron: 0 30 0 * * ?
├── Duration: ~5 minutes
├── Purpose: Overall system status verification
└── Alerts: Send summary to ops team
```

#### **01:00 - Night Maintenance Window**
```
01:00 - Data Cleanup Job
├── Job: CEM_DataCleanup
├── Class: DataCleanupJob.cls
├── Cron: 0 0 1 * * ?
├── Duration: ~30 minutes
├── Purpose: Archive old events, remove duplicates
└── Target: Events >2 years old

01:30 - Database Optimization
├── Job: CEM_DatabaseOptimization
├── Class: DatabaseOptimizationJob.cls
├── Cron: 0 30 1 * * ?
├── Duration: ~20 minutes
├── Purpose: Index maintenance, query optimization
└── Target: Performance improvement
```

#### **02:00 - Weekly Maintenance (Sundays)**
```
02:00 - Weekly Data Archive (Sundays only)
├── Job: CEM_WeeklyArchive
├── Class: WeeklyArchiveJob.cls
├── Cron: 0 0 2 ? * SUN
├── Duration: ~60 minutes
├── Purpose: Export and archive historical data
└── Target: Events 6-24 months old
```

#### **Every 2 Hours - High Risk Monitoring**
```
Times: 00:00, 02:00, 04:00, 06:00, 08:00, 10:00, 12:00, 14:00, 16:00, 18:00, 20:00, 22:00

02:00, 04:00, 06:00, etc. - High Risk Monitoring
├── Job: CEM_HighRiskMonitoring
├── Class: HighRiskCompanyMonitorJob.cls
├── Cron: 0 0 */2 * * ?
├── Duration: ~20 minutes
├── Companies: ~500 high-risk accounts
└── Purpose: Frequent monitoring of at-risk companies
```

#### **Every 6 Hours - Medium Risk Monitoring**
```
Times: 00:00, 06:00, 12:00, 18:00

06:00, 12:00, 18:00 - Medium Risk Monitoring
├── Job: CEM_MediumRiskMonitoring
├── Class: MediumRiskCompanyMonitorJob.cls
├── Cron: 0 0 */6 * * ?
├── Duration: ~35 minutes
├── Companies: ~2,000 medium-risk accounts
└── Purpose: Regular monitoring of moderate-risk companies
```

#### **Every 30 Minutes - Critical Risk Monitoring**
```
Times: Every 30 minutes, 24/7

xx:00, xx:30 - Critical Risk Monitoring  
├── Job: CEM_CriticalRiskMonitoring
├── Class: CriticalRiskCompanyMonitorJob.cls
├── Cron: 0 */30 * * * ?
├── Duration: ~10 minutes
├── Companies: ~50 critical-risk accounts
└── Purpose: Continuous monitoring of highest-risk companies
```

#### **Every 15 Minutes - API Health Check**
```
Times: Every 15 minutes, 24/7

xx:00, xx:15, xx:30, xx:45 - API Health Check
├── Job: CEM_APIHealthCheck
├── Class: APIHealthCheckJob.cls
├── Cron: 0 */15 * * * ?
├── Duration: ~2 minutes
├── Purpose: Monitor API connectivity and performance
└── Alerts: Immediate notification on failures
```

---

## 📊 **Job Performance Specifications**

### **Expected Performance Metrics**

#### **High Risk Monitoring Job**
```
Performance Targets:
├── Execution Time: 15-25 minutes
├── Success Rate: >98%
├── Companies Processed: 400-600
├── API Calls per Execution: 400-600
├── Governor Limit Usage: <80%
└── Memory Usage: <5MB

Monitoring Thresholds:
├── Warning: Execution time >30 minutes
├── Error: Success rate <95%
├── Critical: Job failure 2 consecutive times
└── Escalation: API errors >10%
```

#### **Medium Risk Monitoring Job**
```
Performance Targets:
├── Execution Time: 25-40 minutes
├── Success Rate: >97%
├── Companies Processed: 1,500-2,500
├── API Calls per Execution: 1,500-2,500
├── Governor Limit Usage: <85%
└── Memory Usage: <8MB

Batch Processing:
├── Batch Size: 100 companies per batch
├── Parallel Processing: Up to 5 concurrent batches
├── Error Handling: Continue on individual failures
└── Retry Logic: 3 attempts with exponential backoff
```

#### **Low Risk Monitoring Job**
```
Performance Targets:
├── Execution Time: 35-50 minutes
├── Success Rate: >96%
├── Companies Processed: 4,000-6,000
├── API Calls per Execution: 4,000-6,000
├── Governor Limit Usage: <90%
└── Memory Usage: <10MB

Optimization Features:
├── Smart Scheduling: Skip recently updated companies
├── Bulk Processing: 200 companies per batch
├── Cached Results: Store API responses for 24 hours
└── Graceful Degradation: Reduce batch size on limits
```

---

## 🔧 **Job Configuration Details**

### **Apex Class Implementations**

#### **HighRiskCompanyMonitorJob.cls**
```apex
global class HighRiskCompanyMonitorJob implements Schedulable {
    
    // Configuration constants
    private static final Integer BATCH_SIZE = 50;
    private static final Integer RISK_THRESHOLD = 80;
    private static final Integer MAX_COMPANIES = 600;
    
    global void execute(SchedulableContext SC) {
        try {
            // Query high-risk companies
            List<Account> highRiskAccounts = [
                SELECT Id, Companies_House_Number__c, CEM_Risk_Score__c, 
                       CEM_Last_Update__c, Name
                FROM Account 
                WHERE CEM_Risk_Score__c > :RISK_THRESHOLD
                AND Companies_House_Number__c != null
                AND CEM_Monitor_Status__c = 'Active'
                ORDER BY CEM_Risk_Score__c DESC, CEM_Last_Update__c ASC
                LIMIT :MAX_COMPANIES
            ];
            
            if (!highRiskAccounts.isEmpty()) {
                // Process in batches to manage governor limits
                Database.executeBatch(
                    new HighRiskMonitorBatch(highRiskAccounts), 
                    BATCH_SIZE
                );
                
                // Log execution
                logJobExecution('HighRiskMonitoring', highRiskAccounts.size());
            }
            
        } catch (Exception e) {
            // Handle errors and alert support team
            handleJobError('HighRiskMonitoring', e);
        }
    }
    
    private void logJobExecution(String jobName, Integer recordCount) {
        CEM_Job_Log__c log = new CEM_Job_Log__c(
            Job_Name__c = jobName,
            Execution_Time__c = DateTime.now(),
            Records_Processed__c = recordCount,
            Status__c = 'Success'
        );
        insert log;
    }
    
    private void handleJobError(String jobName, Exception e) {
        // Create error log
        CEM_Job_Log__c errorLog = new CEM_Job_Log__c(
            Job_Name__c = jobName,
            Execution_Time__c = DateTime.now(),
            Status__c = 'Failed',
            Error_Message__c = e.getMessage(),
            Stack_Trace__c = e.getStackTraceString()
        );
        insert errorLog;
        
        // Send alert to support team
        sendErrorAlert(jobName, e.getMessage());
    }
    
    private void sendErrorAlert(String jobName, String errorMessage) {
        // Implementation for sending alerts
        // Could use Platform Events, Custom Notifications, or Email
    }
}
```

#### **Batch Processing Implementation**
```apex
global class HighRiskMonitorBatch implements Database.Batchable<sObject>, Database.AllowsCallouts {
    
    private List<Account> accountsToProcess;
    private Integer successCount = 0;
    private Integer errorCount = 0;
    
    global HighRiskMonitorBatch(List<Account> accounts) {
        this.accountsToProcess = accounts;
    }
    
    global Iterable<sObject> start(Database.BatchableContext BC) {
        return accountsToProcess;
    }
    
    global void execute(Database.BatchableContext BC, List<Account> scope) {
        
        // Monitor governor limits
        Integer initialQueries = Limits.getQueries();
        Integer initialDML = Limits.getDMLStatements();
        
        for (Account acc : scope) {
            try {
                // Check governor limits before processing
                if (Limits.getQueries() > (Limits.getLimitQueries() * 0.9)) {
                    System.debug('Approaching SOQL limit, stopping batch');
                    break;
                }
                
                processHighRiskAccount(acc);
                successCount++;
                
            } catch (Exception e) {
                errorCount++;
                System.debug('Error processing account ' + acc.Id + ': ' + e.getMessage());
                
                // Log individual errors but continue processing
                createErrorRecord(acc.Id, e.getMessage());
            }
        }
        
        // Log batch performance
        logBatchPerformance(scope.size(), successCount, errorCount);
    }
    
    global void finish(Database.BatchableContext BC) {
        // Send completion notification
        AsyncApexJob job = [
            SELECT Id, Status, NumberOfErrors, JobItemsProcessed, TotalJobItems
            FROM AsyncApexJob 
            WHERE Id = :BC.getJobId()
        ];
        
        sendBatchCompletionNotification(job);
    }
    
    private void processHighRiskAccount(Account acc) {
        // Get latest company data from Companies House
        CompaniesHouseService.CompanyProfile profile = 
            CompaniesHouseService.getCompanyProfile(acc.Companies_House_Number__c);
        
        if (profile != null) {
            // Update account with latest data
            updateAccountFromProfile(acc, profile);
            
            // Create data refresh event
            createDataRefreshEvent(acc, profile);
            
            // Check for significant changes and alert if needed
            checkForSignificantChanges(acc, profile);
        }
    }
}
```

---

## 📈 **Monitoring & Alerting Configuration**

### **Job Monitoring Dashboard**
```
Dashboard: CEM Job Monitoring
Location: App Launcher → CEM Admin → Job Monitor
Refresh Rate: 5 minutes

Components:
├── Job Status Grid (Success/Failed/Running)
├── Performance Metrics Chart (Execution times)
├── Error Rate Trend (Last 24 hours)  
├── Governor Limit Usage (Current/Historical)
├── API Call Volume (Per job/Per hour)
└── Alert Summary (Active/Resolved)
```

### **Automated Alerts**

#### **Job Failure Alerts**
```apex
// Platform Event for Job Failures
CEM_Job_Alert__e alert = new CEM_Job_Alert__e(
    Job_Name__c = 'HighRiskMonitoring',
    Alert_Type__c = 'Job Failure',
    Severity__c = 'High',
    Message__c = 'Job failed: ' + errorMessage,
    Timestamp__c = DateTime.now()
);
EventBus.publish(alert);
```

#### **Performance Degradation Alerts**
```apex
// Monitor execution time thresholds
if (executionTime > expectedMaxTime) {
    CEM_Job_Alert__e alert = new CEM_Job_Alert__e(
        Job_Name__c = jobName,
        Alert_Type__c = 'Performance Degradation',
        Severity__c = executionTime > (expectedMaxTime * 1.5) ? 'High' : 'Medium',
        Message__c = 'Execution time exceeded threshold: ' + executionTime + 'ms',
        Timestamp__c = DateTime.now()
    );
    EventBus.publish(alert);
}
```

### **Alert Routing Configuration**
```
Critical Alerts (Job Failures, API Down):
├── SMS: +44-xxx-xxx-xxxx (On-call engineer)
├── Email: critical-alerts@company.com
├── Slack: #cem-critical-alerts
└── ServiceNow: Auto-create P1 ticket

High Priority Alerts (Performance, Data Issues):
├── Email: cem-support@company.com
├── Slack: #cem-support
└── ServiceNow: Auto-create P2 ticket

Medium Priority Alerts (Warnings, Trends):
├── Email: Daily digest to cem-ops@company.com
├── Slack: #cem-monitoring
└── Dashboard: Update monitoring dashboard

Low Priority Alerts (Info, Statistics):
├── Email: Weekly summary
└── Dashboard: Update metrics only
```

---

## 🔧 **Job Maintenance Procedures**

### **Weekly Job Health Check**
```bash
Weekly Checklist (Sundays 9:00 AM GMT):

□ Review job execution history (7 days)
□ Check for patterns in failures or delays
□ Verify all scheduled jobs are active
□ Review performance metrics and trends
□ Check governor limit usage patterns
□ Verify API rate limit compliance
□ Update job schedules if needed
□ Test emergency job restart procedures
```

### **Monthly Job Optimization**
```bash
Monthly Tasks (First Sunday of month):

□ Analyze job performance trends (30 days)
□ Optimize batch sizes based on performance data
□ Review and update risk thresholds
□ Check for opportunities to consolidate jobs
□ Update job scheduling based on usage patterns
□ Review error patterns and improve error handling
□ Test disaster recovery job restart procedures
□ Update job documentation with any changes
```

### **Job Restart Procedures**

#### **Emergency Job Restart**
```apex
// Emergency restart of all monitoring jobs
// Execute in Developer Console - Anonymous Apex

// Stop all existing scheduled jobs
List<CronTrigger> existingJobs = [
    SELECT Id, CronJobDetail.Name 
    FROM CronTrigger 
    WHERE CronJobDetail.Name LIKE 'CEM_%'
];

for (CronTrigger job : existingJobs) {
    System.abortJob(job.Id);
}

// Restart jobs with current schedule
String highRiskCron = '0 0 */2 * * ?';  // Every 2 hours
String mediumRiskCron = '0 0 */6 * * ?'; // Every 6 hours  
String lowRiskCron = '0 0 0 * * ?';      // Daily at midnight
String apiHealthCron = '0 */15 * * * ?'; // Every 15 minutes

System.schedule('CEM_HighRiskMonitoring', highRiskCron, new HighRiskCompanyMonitorJob());
System.schedule('CEM_MediumRiskMonitoring', mediumRiskCron, new MediumRiskCompanyMonitorJob());
System.schedule('CEM_LowRiskMonitoring', lowRiskCron, new LowRiskCompanyMonitorJob());
System.schedule('CEM_APIHealthCheck', apiHealthCron, new APIHealthCheckJob());

System.debug('All CEM monitoring jobs restarted successfully');
```

#### **Individual Job Restart**
```apex
// Restart specific job (example: High Risk Monitoring)
// Find and abort existing job
List<CronTrigger> existingJob = [
    SELECT Id FROM CronTrigger 
    WHERE CronJobDetail.Name = 'CEM_HighRiskMonitoring'
];

if (!existingJob.isEmpty()) {
    System.abortJob(existingJob[0].Id);
}

// Restart with fresh schedule
String cronExp = '0 0 */2 * * ?';
System.schedule('CEM_HighRiskMonitoring', cronExp, new HighRiskCompanyMonitorJob());
```

---

## 📊 **Performance Monitoring Queries**

### **Job Performance Analysis**
```sql
-- Query to check job execution history
SELECT Job_Name__c, AVG(Execution_Duration__c) avgDuration, 
       COUNT(Id) totalRuns, 
       SUM(CASE WHEN Status__c = 'Failed' THEN 1 ELSE 0 END) failures
FROM CEM_Job_Log__c
WHERE Execution_Time__c >= LAST_N_DAYS:7
GROUP BY Job_Name__c
ORDER BY avgDuration DESC
```

### **Governor Limit Monitoring**
```sql
-- Query to monitor governor limit usage
SELECT Job_Name__c, MAX(SOQL_Queries_Used__c) maxSOQL,
       MAX(DML_Statements_Used__c) maxDML,
       MAX(CPU_Time_Used__c) maxCPU
FROM CEM_Job_Log__c
WHERE Execution_Time__c >= LAST_N_DAYS:1
GROUP BY Job_Name__c
HAVING MAX(SOQL_Queries_Used__c) > 80
   OR MAX(DML_Statements_Used__c) > 120
   OR MAX(CPU_Time_Used__c) > 8000
```

### **API Performance Tracking**
```sql
-- Query to track API performance by job
SELECT Job_Name__c, AVG(API_Response_Time__c) avgResponseTime,
       SUM(API_Calls_Made__c) totalAPICalls,
       AVG(API_Success_Rate__c) avgSuccessRate
FROM CEM_Job_Log__c
WHERE Execution_Time__c >= LAST_N_DAYS:1
GROUP BY Job_Name__c
ORDER BY avgResponseTime DESC
```

---

This comprehensive job scheduling guide provides all the information needed for monitoring, maintaining, and troubleshooting the CEM system's scheduled operations.