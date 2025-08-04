// Test Companies House API Integration
System.debug('=== Testing Companies House API Integration ===');

try {
    // Test with a real UK company number
    String testCompanyNumber = '09876543'; // From the API setup guide
    
    System.debug('Testing with company number: ' + testCompanyNumber);
    
    // Call the API service
    CompaniesHouseService service = new CompaniesHouseService();
    Map<String, Object> companyData = service.getCompanyInfo(testCompanyNumber);
    
    if (companyData != null && !companyData.isEmpty()) {
        System.debug('✅ API call successful!');
        System.debug('Company Data: ' + JSON.serializePretty(companyData));
        
        // Extract key information
        String companyName = (String) companyData.get('company_name');
        String companyStatus = (String) companyData.get('company_status');
        String companyType = (String) companyData.get('type');
        
        System.debug('Company Name: ' + companyName);
        System.debug('Status: ' + companyStatus);
        System.debug('Type: ' + companyType);
        
        // Test creating an Account with this data
        Account testAccount = new Account();
        testAccount.Name = companyName;
        testAccount.Companies_House_Number__c = testCompanyNumber;
        testAccount.CEM_Monitor_Status__c = 'Active';
        testAccount.Type = 'Customer';
        
        insert testAccount;
        System.debug('✅ Test Account created with ID: ' + testAccount.Id);
        
        // Test the controller
        CEMController controller = new CEMController();
        Map<String, Object> result = controller.searchCompaniesHouse(testCompanyNumber);
        
        if (result.containsKey('success') && (Boolean) result.get('success')) {
            System.debug('✅ Controller method works correctly');
            System.debug('Controller Result: ' + JSON.serializePretty(result));
        } else {
            System.debug('❌ Controller method failed: ' + result.get('error'));
        }
        
    } else {
        System.debug('❌ API call returned null or empty data');
    }
    
    System.debug('=== Companies House API Test Complete ===');
    
} catch (Exception e) {
    System.debug('❌ ERROR in Companies House API test: ' + e.getMessage());
    System.debug('Stack trace: ' + e.getStackTraceString());
}

// Additional test - check if API key is configured
try {
    CEM_API_Config__c config = CEM_API_Config__c.getOrgDefaults();
    if (config != null && String.isNotBlank(config.Companies_House_API_Key__c)) {
        System.debug('✅ API Key is configured');
    } else {
        System.debug('❌ API Key is not configured. Please set up CEM_API_Config__c custom setting');
    }
} catch (Exception e) {
    System.debug('❌ Error checking API configuration: ' + e.getMessage());
}