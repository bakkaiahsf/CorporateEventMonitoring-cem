# 🔍 CEM Monitoring Architecture: Automatic vs User-Triggered

## 🎯 **LWC Navigation Guide**

### **Accessing CEM Dashboard and Events List**

#### **Option 1: Lightning App Navigation**
1. **App Launcher** → Search "Corporate Event Monitor"
2. **Navigate to Account** → Select any account with Companies House Number
3. **Record Page Components:**
   - cemDashboard: Available as page component on Account record pages
   - cemEventsList: Available as page component on Account record pages

#### **Option 2: Page Component Placement**
```bash
Navigation Path:
└── Setup → Object Manager → Account → Lightning Record Pages
    └── Account Record Page → Edit Page
        └── Add cemDashboard and cemEventsList components to page layout
```

#### **Option 3: Lightning App Builder**
- Create custom app page with both LWCs
- Add to Corporate Event Monitor app navigation

---

## 🤖 **Automatic vs User-Triggered Monitoring**

### **IMPORTANT CLARIFICATION:**

The CEM system operates on **BOTH** automatic monitoring AND user-triggered updates:

### **🔄 Automatic Monitoring (Background Scheduled Jobs)**
```
Companies House API Changes → Automatic Detection → Salesforce Updates

Timeline:
├── Critical Risk Companies: Every 30 minutes
├── High Risk Companies: Every 2 hours  
├── Medium Risk Companies: Every 6 hours
└── Low Risk Companies: Daily
```

**How It Works:**
1. **Scheduled Apex Jobs** run automatically based on risk levels
2. **Companies House API** is polled for each monitored company
3. **Change Detection** compares current vs stored data
4. **Automatic Events Created** when changes are detected
5. **Risk Scores Updated** automatically
6. **Notifications Sent** to relevant stakeholders

### **⚡ User-Triggered Monitoring (Real-Time Updates)**
```
User Action in Salesforce → Immediate API Call → Real-Time Data Refresh

Triggers:
├── Account record updated with Companies House number
├── "Refresh Companies House Data" quick action clicked
├── Manual API refresh from CEM Dashboard
└── Bulk data refresh operations
```

**How It Works:**
1. **Account Trigger** detects Companies House number changes
2. **Queueable Job** makes immediate API call
3. **Real-Time Update** refreshes account data instantly
4. **Event Created** for the manual refresh
5. **Dashboard Updated** with latest information

---

## 📊 **Complete Monitoring Flow**

### **Scenario 1: Automatic Background Monitoring**
```mermaid
graph LR
    A[Scheduled Job Runs] --> B[Query Risk-Based Companies]
    B --> C[API Call to Companies House]
    C --> D[Compare Data Changes]
    D --> E[Create Events if Changes Found]
    E --> F[Update Risk Scores]
    F --> G[Send Notifications]
    G --> H[Update Dashboard Data]
```

**Example Events Detected Automatically:**
- Director appointments/resignations
- Filing status changes
- Company status updates (active/dissolved)
- Registered office address changes
- Share capital modifications

### **Scenario 2: User-Triggered Real-Time Updates**
```mermaid
graph LR
    A[User Updates Account] --> B[Trigger Fires]
    B --> C[Queueable Job Queued]
    C --> D[Immediate API Call]
    D --> E[Real-Time Data Refresh]
    E --> F[Update Account Fields]
    F --> G[Create Refresh Event]
    G --> H[Update LWC Dashboard]
```

**Example User Actions:**
- Adding Companies House number to account
- Clicking "Refresh Companies House Data" button
- Manual bulk data refresh
- Integration with external systems

---

## 🎛️ **LWC Navigation Implementation**

### **cemDashboard Component Usage:**
```javascript
// Component displays:
├── Company overview and status
├── Risk score and trend analysis  
├── Recent corporate events summary
├── Key metrics and KPIs
└── Real-time refresh capability
```

### **cemEventsList Component Usage:**
```javascript
// Component displays:
├── Paginated list of all corporate events
├── Event filtering and sorting
├── Event detail drill-down
├── Export functionality
└── Real-time event updates
```

### **Recommended Navigation Setup:**
1. **Add both LWCs to Account record page** in Lightning App Builder
2. **Create tabs** for each component in Corporate Event Monitor app
3. **Configure quick actions** for real-time data refresh
4. **Set up related lists** for easy access to events and relationships

---

## ⚙️ **Configuration for Dual Monitoring**

### **Automatic Monitoring Setup:**
```apex
// Schedule all monitoring jobs
System.schedule('CEM_CriticalRisk', '0 */30 * * * ?', new CriticalRiskCompanyMonitorJob());
System.schedule('CEM_HighRisk', '0 0 */2 * * ?', new HighRiskCompanyMonitorJob());
System.schedule('CEM_MediumRisk', '0 0 */6 * * ?', new MediumRiskCompanyMonitorJob());
System.schedule('CEM_LowRisk', '0 0 0 * * ?', new LowRiskCompanyMonitorJob());
```

### **User-Triggered Monitoring Setup:**
```apex
// Account trigger for real-time updates
trigger AccountCompaniesHouseTrigger on Account (after update) {
    AccountCompaniesHouseTriggerHandler.handleCompaniesHouseUpdates(
        Trigger.new, 
        Trigger.oldMap
    );
}
```

---

## 🔧 **Implementation Status**

### **✅ Currently Deployed:**
- Account trigger for user-triggered updates
- Queueable jobs for async API processing
- LWC components (cemDashboard, cemEventsList)
- Account page layout with CEM fields
- Comprehensive list views for all objects

### **⚠️ Pending Configuration:**
- Scheduled Apex jobs for automatic monitoring
- Quick actions integration (technical issues resolved)
- Real-time dashboard refresh capabilities
- Advanced notification workflows

---

## 🎯 **Business Benefits Summary**

### **Automatic Monitoring Benefits:**
- **Proactive Risk Management:** Early detection of changes
- **Operational Efficiency:** No manual monitoring required
- **Comprehensive Coverage:** All companies monitored continuously
- **Scalability:** Handles thousands of companies automatically

### **User-Triggered Benefits:**
- **Real-Time Intelligence:** Instant updates when needed
- **On-Demand Verification:** Manual refresh capability
- **Integration Flexibility:** Works with external triggers
- **User Control:** Stakeholders can force updates when required

---

## 📋 **Next Steps for Full Implementation**

1. **Deploy Scheduled Jobs:** Activate automatic background monitoring
2. **Configure LWC Navigation:** Add components to Account pages
3. **Test End-to-End Flow:** Verify both automatic and manual monitoring
4. **User Training:** Educate stakeholders on dual monitoring capabilities
5. **Performance Monitoring:** Track system performance and adjust schedules

The CEM system is designed as a **comprehensive monitoring solution** that provides both proactive automatic monitoring and reactive user-triggered updates, ensuring complete coverage of corporate events and changes.