# Corporate Event Monitor - API Integration Guide

## Overview
This guide provides detailed instructions for configuring external API integrations required by the Corporate Event Monitor (CEM) package.

## Required API Integrations

### 1. Companies House API (Primary)
### 2. The Gazette API (Secondary)
### 3. Einstein Platform Services (AI Features)
### 4. External Notification Services (Optional)

---

## 1. Companies House API Setup

### Step 1: Create Companies House Developer Account
1. Visit: https://developer.company-information.service.gov.uk/
2. Click **"Register"** to create a new account
3. Fill in your details:
   - **Organization**: Your company name
   - **Email**: Professional email address
   - **Use Case**: "Corporate monitoring and due diligence for Salesforce CRM integration"

### Step 2: Create API Application
1. Log into Companies House Developer Portal
2. Click **"Create an Application"**
3. Application Details:
   - **Application Name**: "Corporate Event Monitor - [Your Org Name]"
   - **Description**: "Salesforce integration for monitoring UK corporate events and changes"
   - **Environment**: Production (or Sandbox for testing)

### Step 3: Generate API Key
1. After creating the application, navigate to **"API Keys"**
2. Click **"Create Key"**
3. **Important**: Copy the API key immediately - it won't be shown again
4. API Key format: `xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx`

### Step 4: Configure in Salesforce
1. Go to **Setup** → **Custom Settings** → **CEM API Config**
2. Click **Manage** → **New** (or Edit existing)
3. Set the following values:
   ```
   Name: CompaniesHouse
   API_Key__c: [Your API Key from Step 3]
   Base_URL__c: https://api.company-information.service.gov.uk
   Rate_Limit_Per_Minute__c: 600
   Is_Active__c: true
   ```

### Step 5: Test API Connection
Run this in Developer Console (Anonymous Apex):
```apex
CEMAPITestUtility.testCompaniesHouseConnection();
```

Expected response: `"Connection successful - API key validated"`

### Companies House API Endpoints Used
- `/company/{company_number}` - Company profile
- `/company/{company_number}/officers` - Director information
- `/company/{company_number}/persons-with-significant-control` - PSC data
- `/company/{company_number}/filing-history` - Filing history

### Rate Limits
- **600 requests per 5 minutes**
- **10,000 requests per day** (free tier)
- For higher limits, contact Companies House for commercial licensing

---

## 2. The Gazette API Setup

### Step 1: Register for The Gazette API
1. Visit: https://www.thegazette.co.uk/all-notices/data
2. Click **"Apply for API access"**
3. Complete the application form:
   - **Organization Type**: Commercial
   - **Use Case**: "Automated monitoring of insolvency and legal notices for corporate due diligence"

### Step 2: API Key Generation
1. After approval (usually 3-5 business days), you'll receive:
   - API Key
   - Documentation access
   - Usage guidelines

### Step 3: Configure in Salesforce
1. Go to **Setup** → **Custom Settings** → **CEM API Config**
2. Add new record:
   ```
   Name: TheGazette
   API_Key__c: [Your Gazette API Key]
   Base_URL__c: https://www.thegazette.co.uk/api
   Rate_Limit_Per_Minute__c: 60
   Is_Active__c: true
   ```

### The Gazette API Endpoints Used
- `/notices` - Search notices
- `/notice/{notice-id}` - Individual notice details
- `/categories` - Notice categories

### Rate Limits
- **60 requests per minute**
- **1,000 requests per day** (standard access)

---

## 3. Einstein Platform Services Setup

### Step 1: Enable Einstein Platform Services
1. Go to **Setup** → **Einstein Platform Services**
2. If not already enabled, click **"Enable Einstein Platform Services"**
3. Accept the terms and conditions

### Step 2: Generate Einstein API Key
1. In Setup, search for **"Einstein Platform Services"**
2. Click **"Generate API Key"**
3. Download the `einstein_platform.pem` file
4. Copy the key content (used for JWT token generation)

### Step 3: Upload Certificate
1. Go to **Setup** → **Certificate and Key Management**
2. Click **"Create Self-Signed Certificate"**
3. Certificate Details:
   - **Label**: Einstein Platform Services
   - **Unique Name**: Einstein_Platform_Services
   - **Key Size**: 2048

### Step 4: Configure in Salesforce
1. Create a custom setting record:
   ```
   Name: EinsteinPlatform
   API_Key__c: [Einstein Platform Key]
   Base_URL__c: https://api.einstein.ai/v2
   Certificate_Name__c: Einstein_Platform_Services
   Is_Active__c: true
   ```

### Step 5: Create Einstein Models
Run this setup script in Developer Console:
```apex
CEMEinsteinSetup.createEventClassificationModel();
```

This creates custom models for:
- Corporate event classification
- Risk scoring
- Impact assessment

---

## 4. External Notification Services (Optional)

### Slack Integration

#### Step 1: Create Slack App
1. Visit: https://api.slack.com/apps
2. Click **"Create New App"** → **"From scratch"**
3. App Name: "Corporate Event Monitor"
4. Workspace: Select your workspace

#### Step 2: Configure Incoming Webhooks
1. In your Slack app settings, go to **"Incoming Webhooks"**
2. Toggle **"Activate Incoming Webhooks"** to On
3. Click **"Add New Webhook to Workspace"**
4. Select the channel for notifications
5. Copy the webhook URL

#### Step 3: Configure in Salesforce
```
Name: SlackWebhook
API_Key__c: [Webhook URL]
Base_URL__c: https://hooks.slack.com
Is_Active__c: true
```

### Microsoft Teams Integration

#### Step 1: Create Teams Webhook
1. In Microsoft Teams, go to your target channel
2. Click **"..."** → **"Connectors"**
3. Search for **"Incoming Webhook"** → **"Configure"**
4. Name: "Corporate Event Monitor"
5. Copy the webhook URL

#### Step 2: Configure in Salesforce
```
Name: TeamsWebhook
API_Key__c: [Webhook URL]  
Base_URL__c: https://outlook.office.com
Is_Active__c: true
```

---

## OAuth 2.0 Configurations

### For Advanced Integrations

#### Step 1: Named Credentials Setup
1. Go to **Setup** → **Named Credentials**
2. Create credentials for each external service:

**Companies House Named Credential**:
```
Label: Companies_House_API
Name: Companies_House_API
URL: https://api.company-information.service.gov.uk
Identity Type: Named Principal
Authentication Protocol: Password Authentication
Username: [Your API Key]
Password: [Leave blank - Companies House uses API key as username]
```

**The Gazette Named Credential**:
```
Label: The_Gazette_API
Name: The_Gazette_API  
URL: https://www.thegazette.co.uk/api
Identity Type: Named Principal
Authentication Protocol: Custom
Custom Headers:
  Authorization: Bearer [API Key]
```

#### Step 2: External Services (Optional)
For advanced schema management:
1. Go to **Setup** → **External Services**
2. Import OpenAPI specifications for each service
3. Generate Apex classes automatically

---

## Security Configuration

### Step 1: Certificate Management
1. Go to **Setup** → **Certificate and Key Management**
2. Verify certificates for:
   - Einstein Platform Services
   - External API SSL verification

### Step 2: Remote Site Settings Verification
Ensure these remote sites are configured:
```
Companies House: https://api.company-information.service.gov.uk
The Gazette: https://www.thegazette.co.uk
Einstein AI: https://api.einstein.ai
Slack (if used): https://hooks.slack.com
Teams (if used): https://outlook.office.com
```

### Step 3: CORS Settings (if needed)
For Lightning Web Components making direct API calls:
```
Origin URL Pattern: https://[your-domain].lightning.force.com
```

---

## Testing and Validation

### Step 1: API Connection Tests
Run these test methods:
```apex
// Test Companies House API
CEMAPITestUtility.testCompaniesHouseConnection();

// Test The Gazette API  
CEMAPITestUtility.testGazetteConnection();

// Test Einstein Platform
CEMAPITestUtility.testEinsteinConnection();

// Test Notifications
CEMAPITestUtility.testSlackNotification();
```

### Step 2: End-to-End Testing
1. Create a test Account with Companies House number: `09876543`
2. Enable monitoring for the account
3. Verify data retrieval and event detection
4. Test notification delivery

### Step 3: Rate Limit Testing
```apex
CEMAPITestUtility.testRateLimits();
```

This validates that rate limiting is working correctly.

---

## Monitoring and Maintenance

### API Usage Monitoring
1. Create custom reports for API usage:
   - Daily API call volume
   - Rate limit hits
   - API error rates

### Dashboard Setup
Create a Lightning dashboard with:
- API Health Status
- Daily Usage Metrics
- Error Rates by Service
- Response Time Trends

### Automated Monitoring
Set up scheduled jobs to:
- Check API connectivity
- Monitor rate limit usage
- Alert on service outages

---

## Troubleshooting

### Common Issues

**Companies House API Issues**:
- **401 Unauthorized**: Check API key configuration
- **429 Rate Limit**: Reduce polling frequency
- **503 Service Unavailable**: Companies House maintenance (check status page)

**The Gazette API Issues**:
- **403 Forbidden**: Verify API key and permissions
- **404 Not Found**: Check endpoint URLs
- **Rate limiting**: Implement exponential backoff

**Einstein Platform Issues**:
- **Certificate errors**: Verify certificate upload
- **Model not found**: Re-run model creation script
- **Token expired**: Check JWT token generation

### Debug Logs
Enable debug logs for these classes:
- `CompaniesHouseService`
- `GazetteService`
- `EinsteinPlatformService`
- `NotificationService`

### Support Contacts
- **Companies House**: companies house support
- **The Gazette**: gazette support
- **Einstein Platform**: Salesforce support
- **Package Support**: [your-support-email]

---

## Production Deployment

### Pre-Deployment Checklist
- [ ] All API keys configured and tested
- [ ] Rate limits configured appropriately
- [ ] Security certificates installed
- [ ] Named credentials created
- [ ] Remote site settings configured
- [ ] Error handling implemented