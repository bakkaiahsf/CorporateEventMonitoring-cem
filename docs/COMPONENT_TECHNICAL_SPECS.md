# 🔧 CEM Component Technical Specifications

## 📖 **Component Reference Guide**

### **Class Hierarchy & Dependencies**

```
CEM System Architecture:
├── API Layer
│   ├── CompaniesHouseService.cls (Main API Handler)
│   ├── CEM_API_Config__c (Configuration)
│   └── APIHealthCheckJob.cls (Monitoring)
├── Business Logic Layer
│   ├── AccountCompaniesHouseTriggerHandler.cls
│   ├── CorporateEventProcessor.cls
│   ├── RiskCalculationEngine.cls
│   └── RelationshipMapper.cls
├── Data Layer
│   ├── CEM_Corporate_Event__c
│   ├── CEM_Corporate_Relationship__c
│   ├── CEM_Monitor_Setting__c
│   └── Account (Standard Object Extensions)
├── Automation Layer
│   ├── AccountCompaniesHouseTrigger.trigger
│   ├── HighRiskCompanyMonitorJob.cls
│   ├── MediumRiskCompanyMonitorJob.cls
│   └── DataCleanupJob.cls
└── UI Layer
    ├── Corporate Event Monitor App
    ├── Account Page Layouts
    └── List Views
```

---

## 🏗️ **Detailed Component Specifications**

### **1. CompaniesHouseService.cls**

#### **Purpose & Responsibility:**
Central API integration service responsible for all external data retrieval from Companies House API.

#### **Technical Specifications:**
```apex
// Class Declaration
public class CompaniesHouseService {
    
    // Static variables for configuration caching
    private static CEM_API_Config__c apiConfig;
    private static final String API_VERSION = 'v1';
    private static final Integer TIMEOUT_SECONDS = 30;
    
    // Main methods
    public static CompanyProfile getCompanyProfile(String companyNumber)
    public static List<CompanySearchResult> searchCompanies(String query)
    public static List<Officer> getOfficers(String companyNumber)
    public static List<Filing> getFilingHistory(String companyNumber)
    
    // Utility methods
    private static String getAuthHeader()
    private static HttpResponse makeAPICall(String endpoint)
    private static void handleAPIError(HttpResponse response)
}
```

#### **Data Structures:**
```apex
// Inner classes for structured data
public class CompanyProfile {
    public String companyNumber;
    public String companyName;
    public String companyStatus;
    public String companyType;
    public Date dateOfCreation;
    public Address registeredOffice;
    public List<String> sicCodes;
}

public class Officer {
    public String name;
    public String role;
    public Date appointedOn;
    public Date resignedOn;
    public Address address;
}

public class Filing {
    public String type;
    public String description;
    public Date filedDate;
    public String category;
}
```

#### **Error Handling:**
```apex
// Custom exceptions
public class CompaniesHouseException extends Exception {}
public class APILimitExceededException extends Exception {}
public class InvalidCompanyNumberException extends Exception {}

// Error handling patterns
try {
    // API call logic
} catch (APILimitExceededException e) {
    // Implement exponential backoff
    System.debug('Rate limit exceeded: ' + e.getMessage());
    // Schedule retry after delay
} catch (CompaniesHouseException e) {
    // Log error and notify support
    System.debug('API error: ' + e.getMessage());
    // Create error log record
}
```

#### **Monitoring & Diagnostics:**
- **Performance Metrics:** Response time, success rate, error rate
- **Logging:** All API calls logged with request/response details
- **Alerts:** Failed calls trigger support notifications
- **Rate Limiting:** Automatic throttling based on API limits

#### **Configuration Dependencies:**
```sql
-- Required Custom Setting Record
CEM_API_Config__c config = new CEM_API_Config__c(
    Name = 'Default',
    API_Key__c = 'your_encrypted_api_key',
    API_Base_URL__c = 'https://api.companieshouse.gov.uk',
    Is_Active__c = true,
    Rate_Limit_Per_Minute__c = 600,
    Timeout_Seconds__c = 30
);
```

---

### **2. AccountCompaniesHouseTriggerHandler.cls**

#### **Purpose & Responsibility:**
Handles account record changes and orchestrates real-time Companies House data synchronization.

#### **Technical Specifications:**
```apex
public class AccountCompaniesHouseTriggerHandler {
    
    // Static variables to prevent recursion
    private static Boolean isProcessing = false;
    private static Set<Id> processedAccountIds = new Set<Id>();
    
    // Main handler method
    public static void handleCompaniesHouseUpdates(
        List<Account> newAccounts, 
        Map<Id, Account> oldAccountMap
    )
    
    // Utility methods
    private static Boolean shouldProcessAccount(Account newAcc, Account oldAcc)
    private static void enqueueAPICall(List<Account> accounts)
    private static void updateAccountRiskScore(Id accountId, Integer newScore)
}
```

#### **Queueable Implementation:**
```apex
public class CompaniesHouseApiQueueable implements Queueable, Database.AllowsCallouts {
    
    private List<Account> accountsToProcess;
    private Integer retryCount;
    
    public CompaniesHouseApiQueueable(List<Account> accounts) {
        this.accountsToProcess = accounts;
        this.retryCount = 0;
    }
    
    public void execute(QueueableContext context) {
        // Process accounts in batches
        for (Account acc : accountsToProcess) {
            try {
                processAccount(acc);
            } catch (Exception e) {
                handleError(acc, e);
            }
        }
    }
    
    private void processAccount(Account acc) {
        // API call and data processing logic
        CompaniesHouseService.CompanyProfile profile = 
            CompaniesHouseService.getCompanyProfile(acc.Companies_House_Number__c);
        
        // Update account with new data
        updateAccountFromProfile(acc, profile);
        
        // Create corporate event
        createDataRefreshEvent(acc);
    }
}
```

#### **Performance Considerations:**
- **Bulk Processing:** Handles up to 200 accounts per queueable job
- **Governor Limits:** Monitors SOQL/DML usage
- **Retry Logic:** Implements exponential backoff for failures
- **Asynchronous Processing:** Prevents UI blocking during API calls

---

### **3. CorporateEventProcessor.cls**

#### **Purpose & Responsibility:**
Processes, categorizes, and stores corporate events from various data sources.

#### **Technical Specifications:**
```apex
public class CorporateEventProcessor {
    
    // Event processing configuration
    private static final Map<String, Integer> EVENT_RISK_SCORES = new Map<String, Integer>{
        'Company Dissolved' => 100,
        'Liquidation Notice' => 95,
        'Administration Order' => 90,
        'Director Change' => 70,
        'Filing Overdue' => 65,
        'Share Capital Change' => 40,
        'Director Appointment' => 30,
        'Annual Return Filed' => -10,
        'Data Refresh' => 0
    };
    
    // Main processing methods
    public static void processEvents(List<EventData> eventDataList)
    public static Integer calculateRiskImpact(String eventType)
    public static String categorizeEvent(String eventType)
    public static void updateRelatedAccounts(List<CEM_Corporate_Event__c> events)
}
```

#### **Event Classification Logic:**
```apex
private static String categorizeEvent(String eventType) {
    if (CRITICAL_EVENTS.contains(eventType)) {
        return 'Critical';
    } else if (HIGH_RISK_EVENTS.contains(eventType)) {
        return 'High';
    } else if (MEDIUM_RISK_EVENTS.contains(eventType)) {
        return 'Medium';
    } else {
        return 'Low';
    }
}

private static void triggerNotifications(CEM_Corporate_Event__c event) {
    if (event.Impact_Level__c == 'Critical') {
        // Send immediate SMS + Email
        sendCriticalAlert(event);
    } else if (event.Impact_Level__c == 'High') {
        // Create case and email risk managers
        createHighRiskCase(event);
    }
}
```

---

### **4. Custom Objects - Technical Details**

#### **CEM_Corporate_Event__c**
```apex
// Object Definition
API Name: CEM_Corporate_Event__c
Label: Corporate Event
Plural Label: Corporate Events
Record Name: Event {AutoNumber}

// Key Fields
Account__c (Master-Detail to Account)
├── Required: true
├── Delete Constraint: Cascade
└── Reparentable: false

Event_Type__c (Picklist)
├── Values: Director Change, Filing Overdue, Share Capital Change, etc.
├── Restricted: true
└── Default Value: Data Refresh

Event_Date__c (Date)
├── Required: true
├── Default Value: TODAY()
└── Validation: Cannot be future date

Impact_Level__c (Picklist)
├── Values: Critical, High, Medium, Low
├── Required: true
└── Controlling Field for Event_Type__c

External_Reference__c (Text 255)
├── External ID: true
├── Unique: true
└── Case Sensitive: false
```

#### **Object-Level Security:**
```apex
// Permission Set: CEM_Event_Manager
Object Permissions:
├── Create: true
├── Read: true
├── Edit: true
├── Delete: false (Archive only)
└── View All: true

Field-Level Security:
├── Account__c: Read/Edit (Required)
├── Event_Type__c: Read/Edit (Required)
├── Event_Date__c: Read/Edit (Required)
├── Impact_Level__c: Read only (Auto-calculated)
└── External_Reference__c: Read only (System)
```

---

### **5. Scheduled Apex Jobs - Technical Specs**

#### **HighRiskCompanyMonitorJob.cls**
```apex
global class HighRiskCompanyMonitorJob implements Schedulable {
    
    global void execute(SchedulableContext SC) {
        // Query high-risk accounts
        List<Account> highRiskAccounts = [
            SELECT Id, Companies_House_Number__c, CEM_Risk_Score__c 
            FROM Account 
            WHERE CEM_Risk_Score__c > 80 
            AND Companies_House_Number__c != null
            LIMIT 100
        ];
        
        // Process in batches to avoid governor limits
        if (!highRiskAccounts.isEmpty()) {
            Database.executeBatch(new HighRiskMonitorBatch(highRiskAccounts), 10);
        }
        
        // Schedule next execution
        scheduleNextRun();
    }
    
    private void scheduleNextRun() {
        // Schedule next run in 2 hours
        String cronExp = '0 0 */2 * * ?';
        System.schedule('CEM_HighRiskMonitoring_' + DateTime.now().getTime(), 
                       cronExp, new HighRiskCompanyMonitorJob());
    }
}
```

#### **Batch Processing Implementation:**
```apex
global class HighRiskMonitorBatch implements Database.Batchable<sObject>, Database.AllowsCallouts {
    
    private List<Account> accountsToProcess;
    
    global HighRiskMonitorBatch(List<Account> accounts) {
        this.accountsToProcess = accounts;
    }
    
    global Iterable<sObject> start(Database.BatchableContext BC) {
        return accountsToProcess;
    }
    
    global void execute(Database.BatchableContext BC, List<Account> scope) {
        for (Account acc : scope) {
            try {
                // Process each account
                processHighRiskAccount(acc);
            } catch (Exception e) {
                // Log error and continue with next account
                System.debug('Error processing account ' + acc.Id + ': ' + e.getMessage());
                createErrorLog(acc.Id, e.getMessage());
            }
        }
    }
    
    global void finish(Database.BatchableContext BC) {
        // Send completion notification
        sendBatchCompletionNotification(BC);
    }
}
```

---

## ⚡ **Performance Optimization Guidelines**

### **Query Optimization:**
```apex
// GOOD: Use selective queries with proper indexing
List<Account> accounts = [
    SELECT Id, Companies_House_Number__c, CEM_Risk_Score__c
    FROM Account 
    WHERE Companies_House_Number__c != null 
    AND CEM_Risk_Score__c > :riskThreshold
    LIMIT 1000
];

// BAD: Non-selective queries without limits
List<Account> accounts = [SELECT Id, Name FROM Account];
```

### **Bulk Processing Patterns:**
```apex
// Process records in batches
public static void processBulkEvents(List<CEM_Corporate_Event__c> events) {
    List<Account> accountsToUpdate = new List<Account>();
    Map<Id, Integer> accountRiskAdjustments = new Map<Id, Integer>();
    
    // Bulk collect updates
    for (CEM_Corporate_Event__c event : events) {
        Integer riskImpact = calculateRiskImpact(event.Event_Type__c);
        accountRiskAdjustments.put(event.Account__c, riskImpact);
    }
    
    // Single DML operation
    for (Id accountId : accountRiskAdjustments.keySet()) {
        accountsToUpdate.add(new Account(
            Id = accountId,
            CEM_Risk_Score__c = getCurrentRiskScore(accountId) + 
                               accountRiskAdjustments.get(accountId)
        ));
    }
    
    if (!accountsToUpdate.isEmpty()) {
        update accountsToUpdate;
    }
}
```

### **Governor Limit Management:**
```apex
// Monitor and manage governor limits
public class GovernorLimitMonitor {
    
    public static void checkLimits() {
        Integer queriesUsed = Limits.getQueries();
        Integer queryLimit = Limits.getLimitQueries();
        
        if (queriesUsed > (queryLimit * 0.8)) {
            // Approaching SOQL limit
            System.debug('Warning: Approaching SOQL query limit');
            // Implement graceful degradation
        }
        
        Integer dmlUsed = Limits.getDMLStatements();
        Integer dmlLimit = Limits.getLimitDMLStatements();
        
        if (dmlUsed > (dmlLimit * 0.8)) {
            // Approaching DML limit
            System.debug('Warning: Approaching DML statement limit');
            // Batch remaining operations
        }
    }
}
```

---

## 🔧 **Error Handling & Recovery**

### **Exception Handling Patterns:**
```apex
public class CEM_ExceptionHandler {
    
    public static void handleAPIException(Exception e, String context) {
        // Log the error
        CEM_Error_Log__c errorLog = new CEM_Error_Log__c(
            Error_Message__c = e.getMessage(),
            Stack_Trace__c = e.getStackTraceString(),
            Context__c = context,
            Timestamp__c = DateTime.now()
        );
        
        try {
            insert errorLog;
        } catch (DMLException dmlE) {
            // Fallback to debug logs if DML fails
            System.debug('Failed to create error log: ' + dmlE.getMessage());
        }
        
        // Determine if retry is appropriate
        if (e instanceof CalloutException) {
            // Schedule retry for callout failures
            scheduleRetry(context);
        } else if (e instanceof DMLException) {
            // Handle data-related errors
            handleDataError((DMLException)e);
        }
    }
    
    private static void scheduleRetry(String context) {
        // Implement exponential backoff
        Integer retryDelay = calculateRetryDelay();
        System.schedule('CEM_Retry_' + DateTime.now().getTime(), 
                       getCronExpression(retryDelay), 
                       new RetryJob(context));
    }
}
```

### **Circuit Breaker Pattern:**
```apex
public class APICircuitBreaker {
    
    private static Integer failureCount = 0;
    private static DateTime lastFailureTime;
    private static final Integer FAILURE_THRESHOLD = 5;
    private static final Integer TIMEOUT_MINUTES = 15;
    
    public static Boolean canMakeAPICall() {
        if (failureCount >= FAILURE_THRESHOLD) {
            if (lastFailureTime.addMinutes(TIMEOUT_MINUTES) > DateTime.now()) {
                // Circuit is open, prevent API calls
                return false;
            } else {
                // Reset circuit breaker
                reset();
            }
        }
        return true;
    }
    
    public static void recordFailure() {
        failureCount++;
        lastFailureTime = DateTime.now();
    }
    
    public static void recordSuccess() {
        if (failureCount > 0) {
            failureCount--;
        }
    }
    
    private static void reset() {
        failureCount = 0;
        lastFailureTime = null;
    }
}
```

---

## 📊 **Monitoring & Metrics**

### **Custom Metrics Collection:**
```apex
public class CEM_MetricsCollector {
    
    public static void recordAPICall(String endpoint, Long responseTime, Boolean success) {
        CEM_API_Metric__c metric = new CEM_API_Metric__c(
            Endpoint__c = endpoint,
            Response_Time_MS__c = responseTime,
            Success__c = success,
            Timestamp__c = DateTime.now()
        );
        
        // Async insert to avoid impacting performance
        Database.insert(metric, false);
    }
    
    public static void recordEventProcessing(Integer eventCount, Long processingTime) {
        CEM_Processing_Metric__c metric = new CEM_Processing_Metric__c(
            Event_Count__c = eventCount,
            Processing_Time_MS__c = processingTime,
            Timestamp__c = DateTime.now()
        );
        
        Database.insert(metric, false);
    }
}
```

---

This technical specification provides comprehensive details for development, maintenance, and support of the CEM system components.