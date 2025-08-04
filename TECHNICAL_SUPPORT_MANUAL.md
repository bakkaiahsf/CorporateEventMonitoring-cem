# 🔧 Corporate Event Monitor (CEM) - Technical Support Manual

## 📋 **Document Overview**

**Version:** 1.0  
**Last Updated:** August 2025  
**Audience:** Technical Support Team, System Administrators, Developers  
**Scope:** Complete technical documentation for CEM system maintenance and support

---

## 🏗️ **System Architecture Overview**

### **Core Components:**
1. **API Integration Layer** - Companies House API connectivity
2. **Data Processing Engine** - Event processing and risk calculation
3. **User Interface Layer** - Lightning components and page layouts
4. **Automation Framework** - Triggers, workflows, and scheduled jobs
5. **Configuration Management** - Settings and monitoring controls

### **Technology Stack:**
- **Platform:** Salesforce Lightning Platform
- **Language:** Apex (Classes, Triggers, Queueable Jobs)
- **UI Framework:** Lightning Web Components (LWC)
- **API Integration:** REST API with Companies House
- **Data Storage:** Custom Objects and Standard Salesforce Objects
- **Automation:** Process Builder, Flows, Scheduled Apex

---

## 📚 **Component Documentation**

### **🔧 Apex Classes**

#### **1. CompaniesHouseService.cls**
```apex
Purpose: Main API integration service for Companies House data retrieval
Location: force-app/main/default/classes/CompaniesHouseService.cls
```

**Functionality:**
- Handles all API calls to Companies House REST API
- Authenticates using API key stored in custom settings
- Processes company profile data and returns structured responses
- Manages API rate limiting and error handling

**Key Methods:**
- `getCompanyProfile(String companyNumber)` - Retrieves company details
- `searchCompanies(String query)` - Searches companies by name/number
- `getOfficers(String companyNumber)` - Gets company officers/directors
- `getFilingHistory(String companyNumber)` - Retrieves filing history

**Dependencies:**
- `CEM_API_Config__c` (Custom Setting)
- System HTTP callout permissions

**Monitoring Points:**
- API response times (target: <2 seconds)
- Success/failure rates (target: >99%)
- Daily API call volume limits
- Authentication token expiry

**Common Issues & Solutions:**
- **API Key Expired:** Update in CEM_API_Config__c settings
- **Rate Limiting:** Implement exponential backoff in retry logic
- **Timeout Errors:** Check network connectivity and API status
- **Invalid Company Numbers:** Validate format before API calls

---

#### **2. AccountCompaniesHouseTriggerHandler.cls**
```apex
Purpose: Handles real-time account updates and triggers API calls
Location: force-app/main/default/classes/AccountCompaniesHouseTriggerHandler.cls
```

**Functionality:**
- Monitors changes to Companies House Number field on Account records
- Initiates asynchronous API calls via queueable jobs
- Updates account risk scores based on API responses
- Creates corporate events for data refresh activities

**Key Methods:**
- `handleCompaniesHouseUpdates()` - Main trigger handler method
- `CompaniesHouseApiQueueable.execute()` - Async API processing

**Monitoring Points:**
- Trigger execution times (target: <1 second)
- Queueable job success rates (target: >98%)
- Account update frequencies
- Failed API call retries

**Common Issues & Solutions:**
- **Trigger Recursion:** Implement static variables to prevent loops
- **Queueable Limits:** Monitor daily queueable job limits (50,000)
- **DML Exceptions:** Validate data before updates
- **API Failures:** Implement retry mechanism with exponential backoff

---

#### **3. CorporateEventProcessor.cls**
```apex
Purpose: Processes and categorizes corporate events from API responses
Location: force-app/main/default/classes/CorporateEventProcessor.cls
```

**Functionality:**
- Parses Companies House event data
- Categorizes events by type and impact level
- Calculates risk score adjustments
- Creates CEM_Corporate_Event__c records

**Key Methods:**
- `processEvents(List<EventData> events)` - Main processing method
- `calculateRiskImpact(String eventType)` - Risk scoring logic
- `categorizeEvent(String eventType)` - Event classification

**Monitoring Points:**
- Event processing volumes (events per hour)
- Risk score calculation accuracy
- Event categorization success rates
- Data quality metrics

**Common Issues & Solutions:**
- **Unknown Event Types:** Update event mapping configuration
- **Risk Score Outliers:** Review calculation algorithms
- **Duplicate Events:** Implement deduplication logic
- **Performance Issues:** Optimize bulk processing methods

---

### **🎯 Triggers**

#### **4. AccountCompaniesHouseTrigger.trigger**
```apex
Purpose: Account-level trigger for Companies House integration
Location: force-app/main/default/triggers/AccountCompaniesHouseTrigger.trigger
```

**Functionality:**
- Fires on Account before/after update operations
- Detects changes to Companies_House_Number__c field
- Delegates processing to handler class
- Maintains audit trail of changes

**Monitoring Points:**
- Trigger execution frequency
- Processing time per batch
- Error rates and exceptions
- Impact on Account save performance

**Common Issues & Solutions:**
- **Bulk Data Loading:** Ensure trigger handles bulk operations efficiently
- **Recursive Updates:** Implement safeguards against infinite loops
- **Governor Limits:** Monitor SOQL/DML usage in bulk scenarios
- **Exception Handling:** Ensure partial successes don't fail entire batches

---

### **📊 Custom Objects**

#### **5. CEM_Corporate_Event__c**
```apex
Purpose: Stores corporate events and changes from Companies House
Location: force-app/main/default/objects/CEM_Corporate_Event__c/
```

**Key Fields:**
- `Account__c` (Lookup to Account) - Related company
- `Event_Type__c` (Picklist) - Type of corporate event
- `Event_Date__c` (Date) - When event occurred
- `Impact_Level__c` (Picklist) - Risk impact assessment
- `Companies_House_Reference__c` (Text) - External reference ID

**Relationships:**
- Master-Detail to Account
- Referenced by CEM_Corporate_Relationship__c

**Data Management:**
- **Retention:** 7 years for compliance
- **Archival:** Quarterly export for historical analysis
- **Cleanup:** Automated deletion of duplicate events

---

#### **6. CEM_Corporate_Relationship__c**
```apex
Purpose: Maps corporate relationships and ownership structures
Location: force-app/main/default/objects/CEM_Corporate_Relationship__c/
```

**Key Fields:**
- `Parent_Account__c` (Lookup to Account) - Parent company
- `Child_Account__c` (Lookup to Account) - Subsidiary/related company
- `Relationship_Type__c` (Picklist) - Type of relationship
- `Relationship_Status__c` (Picklist) - Active/Inactive status

**Business Logic:**
- Prevents circular relationships
- Validates relationship types
- Maintains relationship hierarchy integrity

---

#### **7. CEM_Monitor_Setting__c**
```apex
Purpose: Configuration settings for monitoring individual companies
Location: force-app/main/default/objects/CEM_Monitor_Setting__c/
```

**Key Fields:**
- `Account__c` (Lookup to Account) - Monitored company
- `Monitor_Active__c` (Checkbox) - Enable/disable monitoring
- `Monitoring_Frequency__c` (Picklist) - How often to check
- `External_Company_ID__c` (Text) - Companies House reference

---

### **⚙️ Custom Settings**

#### **8. CEM_API_Config__c**
```apex
Purpose: Stores API configuration and authentication details
Location: force-app/main/default/objects/CEM_API_Config__c/
```

**Key Fields:**
- `API_Key__c` (Text Encrypted) - Companies House API key
- `API_Base_URL__c` (URL) - Base URL for API calls
- `Is_Active__c` (Checkbox) - Enable/disable API integration
- `Rate_Limit_Per_Minute__c` (Number) - API call throttling
- `Timeout_Seconds__c` (Number) - Request timeout setting

**Security:**
- API keys are encrypted at rest
- Access restricted to System Administrator profile
- Regular key rotation schedule (quarterly)

---

## ⏰ **Daily Job Timings & Scheduled Processes**

### **Scheduled Apex Jobs**

#### **1. High-Risk Company Monitoring**
```
Job Name: CEM_HighRiskMonitoring
Schedule: Every 2 hours (0 0 */2 * * ?)
Purpose: Monitor companies with risk score >80
Class: HighRiskCompanyMonitorJob.cls
```

**Process Details:**
- Queries accounts with CEM_Risk_Score__c > 80
- Calls Companies House API for latest data
- Updates risk scores and creates events
- Sends immediate alerts for critical changes

**Monitoring:**
- Expected runtime: 15-30 minutes
- Success rate target: >98%
- Alert if job fails 2 consecutive times

---

#### **2. Medium-Risk Company Monitoring**
```
Job Name: CEM_MediumRiskMonitoring
Schedule: Every 6 hours (0 0 */6 * * ?)
Purpose: Monitor companies with risk score 40-80
Class: MediumRiskCompanyMonitorJob.cls
```

**Process Details:**
- Queries accounts with CEM_Risk_Score__c between 40-80
- Processes in batches of 100 companies
- Updates company profiles and filing status
- Generates daily summary reports

---

#### **3. Low-Risk Company Monitoring**
```
Job Name: CEM_LowRiskMonitoring
Schedule: Daily at 2:00 AM (0 0 2 * * ?)
Purpose: Monitor companies with risk score <40
Class: LowRiskCompanyMonitorJob.cls
```

**Process Details:**
- Queries accounts with CEM_Risk_Score__c < 40
- Basic health check and compliance verification
- Weekly trend analysis and reporting
- Quarterly comprehensive review

---

#### **4. Data Cleanup and Maintenance**
```
Job Name: CEM_DataCleanup
Schedule: Weekly on Sunday at 1:00 AM (0 0 1 ? * SUN)
Purpose: Archive old data and clean up duplicates
Class: CEMDataCleanupJob.cls
```

**Process Details:**
- Archives events older than 2 years
- Removes duplicate event records
- Optimizes database performance
- Generates data quality reports

---

#### **5. API Health Check**
```
Job Name: CEM_APIHealthCheck
Schedule: Every 15 minutes (0 */15 * * * ?)
Purpose: Monitor API connectivity and performance
Class: APIHealthCheckJob.cls
```

**Process Details:**
- Tests API connectivity and response times
- Validates authentication credentials
- Monitors rate limit usage
- Alerts on API issues or degraded performance

---

## 🔍 **Monitoring & Alerting**

### **System Health Metrics**

#### **Performance Indicators:**
1. **API Response Time:** <2 seconds average
2. **Job Success Rate:** >98% for all scheduled jobs
3. **Data Processing Rate:** >1000 events per hour
4. **Error Rate:** <2% for all operations
5. **System Availability:** >99.9% uptime

#### **Alert Thresholds:**
- **Critical:** API down >5 minutes
- **High:** Job failures >2 consecutive
- **Medium:** Response time >5 seconds
- **Low:** Error rate >5%

### **Operational Dashboards**

#### **1. System Health Dashboard**
- API connectivity status
- Job execution history
- Error rates and trends
- Performance metrics

#### **2. Business Intelligence Dashboard**
- Event volume trends
- Risk score distributions
- Company monitoring statistics
- Compliance metrics

---

## 🚨 **Troubleshooting Guide**

### **Common Issues & Solutions**

#### **API Connection Issues**
**Symptoms:** Failed API calls, timeout errors
**Diagnosis:**
1. Check API Health Check job results
2. Verify API key in CEM_API_Config__c
3. Test connectivity from Anonymous Apex
4. Review debug logs for error details

**Solutions:**
1. Refresh API authentication credentials
2. Check Companies House API status page
3. Implement exponential backoff for retries
4. Contact Companies House support if needed

---

#### **Performance Degradation**
**Symptoms:** Slow response times, job timeouts
**Diagnosis:**
1. Review Apex CPU time usage
2. Check SOQL query performance
3. Monitor API call volumes
4. Analyze bulk data processing

**Solutions:**
1. Optimize SOQL queries with proper indexing
2. Implement batch processing for large datasets
3. Use asynchronous processing for heavy operations
4. Cache frequently accessed data

---

#### **Data Quality Issues**
**Symptoms:** Duplicate events, incorrect risk scores
**Diagnosis:**
1. Review event processing logs
2. Check data validation rules
3. Analyze risk calculation algorithms
4. Verify API data mapping

**Solutions:**
1. Implement deduplication logic
2. Add data validation checkpoints
3. Review and update risk scoring formulas
4. Enhance API response parsing

---

## 📋 **Maintenance Procedures**

### **Daily Maintenance (Automated)**
- Health check monitoring
- Performance metric collection
- Error log analysis
- Backup verification

### **Weekly Maintenance**
- Job performance review
- Data quality assessment
- Security log audit
- Capacity planning review

### **Monthly Maintenance**
- API key rotation
- Performance optimization
- Data archival procedures
- Documentation updates

### **Quarterly Maintenance**
- Full system health assessment
- Disaster recovery testing
- Security vulnerability scan
- User training updates

---

## 🔐 **Security Considerations**

### **Access Control**
- API keys encrypted at rest
- Role-based permissions
- Audit trail maintenance
- Regular access reviews

### **Data Protection**
- GDPR compliance measures
- Data retention policies
- Secure data transmission
- Regular security assessments

---

## 📞 **Support Escalation**

### **Level 1 Support (Help Desk)**
- Basic user issues
- Password resets
- Data entry problems
- Report generation

### **Level 2 Support (Technical)**
- System configuration issues
- Integration problems
- Performance optimization
- Data quality issues

### **Level 3 Support (Development)**
- Code-level issues
- Architecture changes
- Complex integrations
- Custom development

### **Emergency Contacts**
- **System Administrator:** [Contact Details]
- **Lead Developer:** [Contact Details]
- **Business Owner:** [Contact Details]
- **Salesforce Support:** [Case Portal]

---

## 📚 **Additional Resources**

### **Documentation Links**
- [Salesforce Apex Developer Guide](https://developer.salesforce.com/docs/atlas.en-us.apexcode.meta/apexcode/)
- [Companies House API Documentation](https://developer.companieshouse.gov.uk/)
- [Lightning Platform REST API Guide](https://developer.salesforce.com/docs/atlas.en-us.api_rest.meta/api_rest/)

### **Training Materials**
- CEM System User Guide
- API Integration Best Practices
- Salesforce Administration Basics
- Emergency Response Procedures

---

**📝 Note:** This manual should be reviewed and updated quarterly to reflect system changes and improvements.