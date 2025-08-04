# Companies House API Configuration Guide

## 🎯 **Overview**
This guide provides step-by-step instructions to configure the Companies House API integration for the Corporate Event Monitor (CEM) application.

---

## 📋 **Prerequisites**
- ✅ CEM application deployed to Salesforce org
- ✅ System Administrator access
- ✅ Access to register for Companies House API

---

## 🔐 **Step 1: Obtain Companies House API Key**

### **1.1 Register for API Access**
1. Go to: https://developer.company-information.service.gov.uk
2. Click **"Register"** or **"Sign In"** if you have an account
3. Complete the registration form:
   - **Email address:** Your organization email
   - **Organization name:** Your company name
   - **Purpose:** Corporate monitoring and due diligence
   - **Application type:** Commercial application

### **1.2 Create Application**
1. After registration, log into the developer portal
2. Click **"Create Application"**
3. Fill in application details:
   - **Application name:** `Corporate Event Monitor`
   - **Description:** `Automated corporate event monitoring for due diligence`
   - **Environment:** `Production` (or `Sandbox` for testing)
   - **Expected usage:** Estimate your daily API calls

### **1.3 Get API Key**
1. Once approved, navigate to your application dashboard
2. Copy the **API Key** (it will look like: `abc123def456ghi789`)
3. **⚠️ IMPORTANT:** Store this key securely - treat it like a password

---

## ⚙️ **Step 2: Configure API in Salesforce**

### **2.1 Access Custom Settings**
1. In Salesforce, go to **Setup** (⚙️ gear icon)
2. In the Quick Find box, type: `Custom Settings`
3. Click **Custom Settings**
4. Find **"CEM API Configuration"** and click **Manage**

### **2.2 Create/Update Configuration**
1. If no records exist, click **New**
2. If a record exists, click **Edit** next to "CompaniesHouse"
3. Fill in the following values:

| Field | Value | Description |
|-------|-------|-------------|
| **Name** | `CompaniesHouse` | ⚠️ Must be exactly this value |
| **API Key** | `[YOUR_API_KEY]` | The key from Step 1.3 |
| **Base URL** | `https://api.company-information.service.gov.uk` | Official API endpoint |
| **Is Active** | `☑️ true` | Enables the API integration |

4. Click **Save**

### **2.3 Verify Remote Site Settings**
1. In Setup, search for: `Remote Site Settings`
2. Verify **"Companies_House_API"** exists with URL: `https://api.company-information.service.gov.uk`
3. Ensure **Active** is checked ✅

---

## 🧪 **Step 3: Test API Configuration**

### **3.1 Quick Test via Developer Console**
1. Go to **Developer Console** (⚙️ → Developer Console)
2. Click **Debug** → **Open Execute Anonymous Window**
3. Paste this test code:

```apex
// Test Companies House API Configuration
CompaniesHouseService service = new CompaniesHouseService();
Boolean isConnected = service.testConnection();
System.debug('API Connection Test: ' + (isConnected ? 'SUCCESS' : 'FAILED'));

// Test company search
try {
    List<CEMController.CompanySearchResult> results = service.searchCompanies('test', 1);
    System.debug('Search Test: SUCCESS - Found ' + results.size() + ' results');
} catch (Exception e) {
    System.debug('Search Test: FAILED - ' + e.getMessage());
}
```

4. Click **Execute**
5. Check the logs for success/failure messages

### **3.2 Test Through UI (After Page Layout Setup)**
1. Navigate to any Account record
2. Look for the CEM Dashboard component
3. Try configuring monitoring for a test company
4. Use a real Companies House number (e.g., `09876543` for testing)

---

## 📊 **Step 4: Monitor API Usage**

### **4.1 Set Up Monitoring**
1. **Setup** → **Apex Jobs** - Monitor scheduled API calls
2. **Setup** → **API Usage** - Track daily limits
3. **Setup** → **Debug Logs** - Monitor for API errors

### **4.2 API Rate Limits**
- **Free Tier:** 600 requests per 5-minute window
- **Commercial:** Higher limits available on request
- **Best Practice:** Cache results and avoid unnecessary calls

---

## ⚠️ **Common Issues & Solutions**

### **Issue: "Authentication failed - check API key"**
**Solutions:**
1. Verify API key is correct in Custom Settings
2. Ensure no extra spaces in the API key
3. Check if API key has expired or been revoked
4. Verify your Companies House developer account is active

### **Issue: "Companies House service unavailable"**
**Solutions:**
1. Check Companies House API status: https://status.company-information.service.gov.uk
2. Verify Remote Site Settings are configured correctly
3. Try again later - may be temporary downtime

### **Issue: "Rate limit exceeded"**
**Solutions:**
1. Reduce frequency of monitoring in CEM settings
2. Implement caching for frequently accessed companies
3. Contact Companies House for increased rate limits

### **Issue: "Company not found"**
**Solutions:**
1. Verify the Companies House number is correct (8 digits, UK companies only)
2. Check if company exists: https://find-and-update.company-information.service.gov.uk
3. Ensure the company is not dissolved or struck off

---

## 🔒 **Security Best Practices**

### **Protect Your API Key**
- ✅ Store only in Salesforce Custom Settings
- ✅ Never commit API keys to version control
- ✅ Use different keys for sandbox vs production
- ✅ Regularly rotate API keys (recommended annually)

### **Access Control**
- ✅ Limit Custom Settings access to administrators only
- ✅ Use Permission Sets to control CEM feature access
- ✅ Monitor API usage for unusual patterns

---

## 📈 **Usage Examples**

### **Valid Companies House Numbers for Testing:**
- `09876543` - Test Company Ltd
- `12345678` - Various test companies
- `00445790` - Tesco PLC (real company)
- `01234567` - Standard test format

### **Expected API Response Time:**
- **Company Search:** 1-3 seconds
- **Company Profile:** 1-2 seconds
- **Error Response:** < 1 second

---

## 📞 **Support & Resources**

### **Companies House API**
- **Documentation:** https://developer.company-information.service.gov.uk/api/docs/
- **Status Page:** https://status.company-information.service.gov.uk
- **Support:** developer@companieshouse.gov.uk

### **CEM Application**
- **User Guide:** `docs/USER_GUIDE.md`
- **Troubleshooting:** `docs/admin_setup_guide.md`
- **Issue Reporting:** Contact your Salesforce administrator

---

## ✅ **Configuration Checklist**

- [ ] Companies House developer account created
- [ ] API key obtained and stored securely
- [ ] Custom Settings configured in Salesforce
- [ ] Remote Site Settings verified
- [ ] API connection tested successfully
- [ ] Test company search performed
- [ ] Error handling tested
- [ ] Usage monitoring set up
- [ ] Team trained on usage limits

**🎉 Once all items are checked, your Companies House API integration is ready for production use!**