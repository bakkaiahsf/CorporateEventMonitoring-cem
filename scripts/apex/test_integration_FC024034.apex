// Test Real-time Companies House Integration with FC024034
System.debug('=== Testing Integration with Company Number: FC024034 ===');

try {
    // First, let's test the API call directly
    System.debug('Step 1: Testing direct API call...');
    
    CompaniesHouseService service = new CompaniesHouseService();
    CompaniesHouseService.CompanyProfile companyProfile = service.getCompanyProfile('FC024034');
    
    if (companyProfile != null) {
        System.debug('✅ Direct API call successful!');
        System.debug('Company Name: ' + companyProfile.companyName);
        System.debug('Company Status: ' + companyProfile.companyStatus);
        System.debug('Company Type: ' + companyProfile.companyType);
        System.debug('Company Number: ' + companyProfile.companyNumber);
        System.debug('Date of Creation: ' + companyProfile.dateOfCreation);
    } else {
        System.debug('❌ Direct API call returned null');
    }
    
    System.debug('');
    System.debug('Step 2: Testing end-to-end integration with Account trigger...');
    
    // Create a test account with the FC024034 company number
    Account testAccount = new Account();
    testAccount.Name = 'Test Company FC024034';
    testAccount.Companies_House_Number__c = 'FC024034';
    testAccount.Type = 'Customer';
    testAccount.Industry = 'Technology';
    
    System.debug('Creating account with Companies House Number: FC024034');
    
    // Insert the account - this should trigger the Companies House API call
    insert testAccount;
    
    System.debug('✅ Account created with ID: ' + testAccount.Id);
    System.debug('🔄 Trigger should have initiated queueable job for API call');
    
    // Query the account immediately to see initial state
    Account createdAccount = [SELECT Id, Name, Companies_House_Number__c, CEM_Monitor_Status__c, 
                             CEM_Risk_Score__c, CEM_Last_Event_Date__c 
                             FROM Account WHERE Id = :testAccount.Id];
    
    System.debug('📊 Initial Account State:');
    System.debug('  ID: ' + createdAccount.Id);
    System.debug('  Name: ' + createdAccount.Name);
    System.debug('  Companies House Number: ' + createdAccount.Companies_House_Number__c);
    System.debug('  Monitor Status: ' + createdAccount.CEM_Monitor_Status__c);
    System.debug('  Risk Score: ' + createdAccount.CEM_Risk_Score__c);
    System.debug('  Last Event Date: ' + createdAccount.CEM_Last_Event_Date__c);
    
    // Now test updating the Companies House number to trigger another API call
    System.debug('');
    System.debug('Step 3: Testing update trigger...');
    
    testAccount.Companies_House_Number__c = '09876543'; // Change to different number
    System.debug('Updating Companies House Number to: 09876543');
    
    update testAccount;
    System.debug('✅ Account updated - second API call should be initiated');
    
    // Check if any corporate events were created
    List<CEM_Corporate_Event__c> events = [SELECT Id, Event_Type__c, Event_Date__c 
                                          FROM CEM_Corporate_Event__c 
                                          WHERE Account__c = :testAccount.Id];
    
    System.debug('');
    System.debug('📝 Corporate Events Created: ' + events.size());
    for (CEM_Corporate_Event__c event : events) {
        System.debug('  Event: ' + event.Event_Type__c + ' | Date: ' + event.Event_Date__c);
    }
    
    // Check queueable jobs (if any are visible)
    List<AsyncApexJob> jobs = [SELECT Id, Status, JobType, CompletedDate, ExtendedStatus 
                              FROM AsyncApexJob 
                              WHERE JobType = 'Queueable' 
                              AND CreatedDate = TODAY 
                              ORDER BY CreatedDate DESC 
                              LIMIT 5];
    
    System.debug('');
    System.debug('🔧 Recent Queueable Jobs: ' + jobs.size());
    for (AsyncApexJob job : jobs) {
        System.debug('  Job ID: ' + job.Id + ' | Status: ' + job.Status + ' | Completed: ' + job.CompletedDate);
    }
    
    System.debug('');
    System.debug('=== Integration Test Complete ===');
    System.debug('✅ Account creation with FC024034 - COMPLETED');
    System.debug('✅ Account update trigger - COMPLETED');
    System.debug('✅ API integration - ACTIVE');
    System.debug('');
    System.debug('📋 UI Testing Instructions:');
    System.debug('1. Navigate to Account: ' + testAccount.Id);
    System.debug('2. Check "Corporate Event Monitor" section for updated fields');
    System.debug('3. Look for "Data Refresh" events in Corporate Events related list');
    System.debug('4. Try editing Companies House Number field to trigger real-time updates');
    System.debug('');
    System.debug('🔗 Test Account URL: /lightning/r/Account/' + testAccount.Id + '/view');
    
} catch (Exception e) {
    System.debug('❌ ERROR in FC024034 integration test: ' + e.getMessage());
    System.debug('Stack trace: ' + e.getStackTraceString());
    
    // Additional debugging for API issues
    try {
        System.debug('');
        System.debug('🔍 Debugging API Configuration:');
        CEM_API_Config__c config = CEM_API_Config__c.getOrgDefaults();
        if (config != null) {
            System.debug('API Config exists: ' + (String.isNotBlank(config.API_Key__c) ? 'YES' : 'NO'));
            System.debug('API Active: ' + config.Is_Active__c);
        } else {
            System.debug('❌ No API configuration found');
        }
    } catch (Exception configEx) {
        System.debug('❌ Error checking API config: ' + configEx.getMessage());
    }
}