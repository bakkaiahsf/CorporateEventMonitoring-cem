# 🎯 Corporate Event Monitor (CEM) - Demo Steps Guide

## 📋 **Pre-Demo Setup**

### ✅ **Demo Data Available:**
- **6 Demo Companies** with varying risk profiles
- **17 Corporate Events** covering all event types  
- **4 Corporate Relationships** showing business structures
- **6 Monitor Settings** configurations

### 🚀 **Demo Environment Ready:**
- Real-time Companies House API integration active
- Account page layouts with CEM fields
- Comprehensive list views deployed
- All demo data created and validated

---

## 🎬 **Demo Script: Corporate Event Monitor Walkthrough**

### **📱 Step 1: Navigate to Corporate Event Monitor App**

1. **App Launcher** → Search for "Corporate Event Monitor"
2. **Click** on the Corporate Event Monitor app
3. **Show** the main navigation tabs:
   - **Home** - Dashboard overview
   - **Accounts** - Company management
   - **Corporate Events** - Event tracking
   - **Corporate Relationships** - Business structure mapping
   - **Corporate Monitor Settings** - Configuration management

---

### **📊 Step 2: Explore Corporate Events Tab**

#### **Navigation:**
- Click on **"Corporate Events"** tab

#### **List Views to Demo:**
1. **"All Corporate Events"** - Complete event history
   - Shows: Event Name, Account, Event Type, Date, Impact Level
   - **Highlight**: 17 events across 6 companies

2. **"Recent High Risk Events"** - Last 30 days, High/Critical impact
   - **Demo Focus**: Healthcare liquidation, TechCorp director changes
   - **Filter**: Event Date ≥ Last 30 days AND Impact Level = High/Critical

3. **"Director Changes"** - Officer appointments and resignations  
   - **Demo Focus**: CEO resignations, new appointments
   - **Filter**: Event Type = Director Change OR Director Appointment

4. **"Filing Issues"** - Compliance problems and resolutions
   - **Demo Focus**: Overdue filings, annual returns
   - **Filter**: Event Type = Filing Overdue OR Annual Return Filed

#### **Key Demo Points:**
- **Event Diversity**: Show different event types across risk profiles
- **Real-time Tracking**: Events created automatically via API integration
- **Risk Indicators**: Impact levels and recent activity patterns

---

### **🔗 Step 3: Explore Corporate Relationships Tab**

#### **Navigation:**
- Click on **"Corporate Relationships"** tab

#### **List Views to Demo:**
1. **"All Corporate Relationships"** - Complete business structure view
   - Shows: Parent Company, Child Company, Relationship Type
   - **Highlight**: 4 different relationship scenarios

2. **"Active Subsidiaries"** - Current ownership structures
   - **Demo Focus**: TechCorp owns Innovation Startup
   - **Filter**: Relationship Type = Subsidiary

3. **"Partnerships and Joint Ventures"** - Strategic alliances
   - **Demo Focus**: GlobalFinance + Manufacturing partnership
   - **Filter**: Relationship Type = Partnership OR Joint Venture

4. **"Historical Relationships"** - Past business connections
   - **Demo Focus**: Legacy Systems (dissolved) former connections
   - **Filter**: Relationship Type = Former Subsidiary OR Former Partnership

#### **Key Demo Points:**
- **Business Intelligence**: Complex corporate structures visible
- **Risk Propagation**: How parent company issues affect subsidiaries
- **Historical Context**: Track dissolved company relationships

---

### **⚙️ Step 4: Explore Corporate Monitor Settings Tab**

#### **Navigation:**
- Click on **"Corporate Monitor Settings"** tab

#### **List Views to Demo:**
1. **"All Monitor Settings"** - Complete monitoring configuration
   - Shows: Setting Name, Associated Account, Creation Date
   - **Highlight**: 6 settings, one per demo company

2. **"Recently Created Settings"** - Last 7 days activity
   - **Demo Focus**: All settings created today for demo
   - **Filter**: Created Date ≥ Last 7 days

#### **Key Demo Points:**
- **Automated Setup**: Settings created automatically with demo data
- **Account Association**: Each company has monitoring configuration
- **Scalability**: Easy to manage hundreds of monitored companies

---

### **🏢 Step 5: Account Detail Views - High Risk Scenario**

#### **Navigation:**
- **Accounts** tab → Search for **"TechCorp Industries"**
- Click on **TechCorp Industries Ltd** record

#### **Demo Focus Areas:**

1. **Corporate Event Monitor Section:**
   - **Companies House Number**: 12345678
   - **Monitor Status**: Active  
   - **Risk Score**: 85 (High Risk)
   - **Last Event Date**: Recent activity

2. **Corporate Events Related List:**
   - **Recent Events**: Director Change, Filing Overdue, Share Capital Change
   - **Event Timeline**: Show chronological event history
   - **Impact Assessment**: Multiple high-impact events

3. **Corporate Relationships Related List:**
   - **Subsidiary**: Innovation Startup Ltd
   - **Partnership**: Healthcare Innovations Ltd
   - **Historical**: Connection to dissolved Legacy Systems

#### **Real-time Demo:**
- **Edit** Companies House Number field
- **Change** from current number to "03582191" (Apple UK)
- **Save** record
- **Show** that queueable job is triggered for real-time API call
- **Explain** background processing will update company data

---

### **🔥 Step 6: Critical Risk Scenario - Healthcare Company**

#### **Navigation:**
- **Accounts** tab → Search for **"Healthcare Innovations"**
- Click on **Healthcare Innovations Ltd** record

#### **Demo Focus:**
1. **Critical Risk Indicators:**
   - **Risk Score**: 95 (Critical)
   - **Monitor Status**: Active (high priority monitoring)
   - **Recent Events**: Liquidation Notice, Director Resignations

2. **Event Analysis:**
   - **Liquidation proceedings** started
   - **Mass director resignations** 
   - **Multiple filing issues**
   - **Partnership** with TechCorp (risk contagion concern)

3. **Business Impact:**
   - **Explain**: How this affects TechCorp partnership
   - **Show**: Related events and risk propagation

---

### **📈 Step 7: Growth Scenario - Startup Company**

#### **Navigation:**
- **Accounts** tab → Search for **"Innovation Startup"**
- Click on **Innovation Startup Ltd** record

#### **Demo Focus:**
1. **Growth Indicators:**
   - **Risk Score**: 75 (Medium-High - growth activity)
   - **Recent Events**: Series A funding, investor appointments
   - **Relationship**: Subsidiary of TechCorp

2. **Positive Event Types:**
   - **Share Capital Changes**: Funding rounds
   - **Director Appointments**: Investor board members
   - **Active monitoring**: Track growth milestones

---

### **✅ Step 8: Low Risk Scenario - Manufacturing Company**

#### **Navigation:**
- **Accounts** tab → Search for **"British Manufacturing"**
- Click on **British Manufacturing Co Ltd** record

#### **Demo Focus:**
1. **Stable Company Profile:**
   - **Risk Score**: 25 (Low Risk)
   - **Monitor Status**: Monitoring (routine)
   - **Compliant**: Regular filings, stable structure

2. **Routine Activities:**
   - **Annual Returns**: Filed on time
   - **Company Rebranding**: Legitimate name change
   - **Joint Venture**: Strategic partnership with GlobalFinance

---

## 🚀 **Interactive Demo Elements**

### **Real-time API Integration Test:**
1. **Navigate** to any demo account
2. **Edit** the Companies House Number field
3. **Use test number**: "03582191" (Apple UK - valid)
4. **Save** the record
5. **Show**: Background job triggered in Setup → Apex Jobs
6. **Explain**: Real-time data retrieval and automatic updates

### **Search and Filter Demonstrations:**
1. **Corporate Events**: Filter by date ranges, event types, impact levels
2. **Relationships**: Show subsidiary networks and partnership webs
3. **Accounts**: Search by risk score, monitor status, industry

### **Dashboard Navigation:**
1. **Show** Corporate Event Monitor Lightning App structure
2. **Demonstrate** tab-based navigation
3. **Highlight** consistent list view experience across all objects

---

## 🎯 **Key Demo Messages**

### **Business Value:**
- **Proactive Risk Management**: Identify issues before they impact business
- **Automated Monitoring**: Real-time updates without manual intervention  
- **Relationship Intelligence**: Understand complex corporate structures
- **Compliance Tracking**: Never miss critical filing deadlines

### **Technical Excellence:**
- **Real-time API Integration**: Live Companies House data
- **Scalable Architecture**: Handle thousands of monitored companies
- **Flexible Configuration**: Customizable monitoring and alerts
- **Complete Audit Trail**: Full event history and relationship tracking

### **Demo Scenarios Cover:**
- **High Risk**: Compliance issues, officer changes, financial stress
- **Critical Risk**: Liquidations, dissolutions, mass resignations  
- **Growth Monitoring**: Funding rounds, expansions, new partnerships
- **Routine Compliance**: Regular filings, stable operations
- **Historical Analysis**: Dissolved companies and past relationships

---

## 📋 **Demo Checklist**

### **Before Demo:**
- [ ] Verify Corporate Event Monitor app access
- [ ] Confirm all demo data is loaded (6 companies, 17 events, 4 relationships)
- [ ] Test list views are working in all tabs
- [ ] Validate account page layouts show CEM fields
- [ ] Check Companies House API is responding

### **During Demo:**
- [ ] Show app navigation and tab structure
- [ ] Demonstrate each list view with data explanations
- [ ] Navigate to high-risk account scenarios
- [ ] Perform real-time API integration test
- [ ] Highlight relationship mappings and risk propagation
- [ ] Show event history and timeline analysis

### **Demo Flow:**
1. **Overview** (5 min): App navigation, tab structure, data summary
2. **Events** (8 min): List views, filtering, event types and impact
3. **Relationships** (5 min): Corporate structures, risk propagation
4. **Settings** (3 min): Configuration management, scalability
5. **Accounts** (10 min): Detailed scenarios - high risk, critical risk, growth
6. **Real-time** (4 min): Live API integration demonstration
7. **Q&A** (5 min): Questions and additional scenarios

**Total Demo Time: ~40 minutes**

---

## 🔗 **Quick Access Links**

### **Demo Account URLs:**
- **TechCorp (High Risk)**: `/lightning/r/Account/001gL00000GAolVQAT/view`
- **GlobalFinance (Medium Risk)**: `/lightning/r/Account/001gL00000GAolWQAT/view`  
- **Manufacturing (Low Risk)**: `/lightning/r/Account/001gL00000GAolXQAT/view`
- **Healthcare (Critical Risk)**: `/lightning/r/Account/001gL00000GAolYQAT/view`
- **Startup (Growth)**: `/lightning/r/Account/001gL00000GAolZQAT/view`
- **Legacy (Dissolved)**: `/lightning/r/Account/001gL00000GAolaQAD/view`

### **Application Components:**
- **Corporate Event Monitor App**: Lightning App with all CEM functionality
- **Account Layouts**: Enhanced with Corporate Event Monitor section
- **List Views**: 10 total across Corporate Events, Relationships, and Settings
- **API Integration**: Real-time Companies House data retrieval

---

**🎉 Demo Environment Ready - Showcase the Complete Corporate Event Monitoring Solution!**