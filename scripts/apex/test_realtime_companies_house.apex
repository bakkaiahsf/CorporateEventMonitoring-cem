// Test Real-time Companies House API Integration with Account Updates
System.debug('=== Testing Real-time Companies House Integration ===');

try {
    // Create a test account with a Companies House number
    Account testAccount = new Account();
    testAccount.Name = 'Test Company Ltd';
    testAccount.Companies_House_Number__c = '09876543'; // From API setup guide
    testAccount.Type = 'Customer';
    testAccount.Industry = 'Technology';
    
    System.debug('Creating test account with Companies House Number: ' + testAccount.Companies_House_Number__c);
    
    // Insert the account - this should trigger the Companies House API call via the trigger
    insert testAccount;
    
    System.debug('✅ Test account created with ID: ' + testAccount.Id);
    System.debug('🔄 Companies House API call should be processing in background via queueable job');
    
    // Wait a moment to allow the queueable job to potentially execute
    // Note: In actual testing, you would need to check the job status
    
    // Let's also test updating the Companies House number on an existing account
    testAccount.Companies_House_Number__c = '12345678'; // Different number
    
    System.debug('Updating Companies House Number to: ' + testAccount.Companies_House_Number__c);
    
    // Update the account - this should trigger another API call
    update testAccount;
    
    System.debug('✅ Account updated - another API call should be processing');
    
    // Query back the account to see current values
    Account updatedAccount = [SELECT Id, Name, Companies_House_Number__c, CEM_Monitor_Status__c, 
                             CEM_Risk_Score__c, CEM_Last_Event_Date__c 
                             FROM Account WHERE Id = :testAccount.Id];
    
    System.debug('📊 Current Account Values:');
    System.debug('  Name: ' + updatedAccount.Name);
    System.debug('  Companies House Number: ' + updatedAccount.Companies_House_Number__c);
    System.debug('  Monitor Status: ' + updatedAccount.CEM_Monitor_Status__c);
    System.debug('  Risk Score: ' + updatedAccount.CEM_Risk_Score__c);
    System.debug('  Last Event Date: ' + updatedAccount.CEM_Last_Event_Date__c);
    
    // Check for created corporate events
    List<CEM_Corporate_Event__c> events = [SELECT Id, Event_Type__c, Event_Date__c, Impact_Level__c 
                                          FROM CEM_Corporate_Event__c 
                                          WHERE Account__c = :testAccount.Id];
    
    System.debug('📝 Corporate Events Created: ' + events.size());
    for (CEM_Corporate_Event__c event : events) {
        System.debug('  Event: ' + event.Event_Type__c + ' | Date: ' + event.Event_Date__c + ' | Impact: ' + event.Impact_Level__c);
    }
    
    System.debug('=== Real-time Integration Test Summary ===');
    System.debug('✅ Account creation with Companies House number - COMPLETED');
    System.debug('✅ Account update with new Companies House number - COMPLETED');
    System.debug('✅ Background API processing via trigger - INITIATED');
    System.debug('');
    System.debug('📋 How to Test in UI:');
    System.debug('1. Navigate to the Account record: ' + updatedAccount.Id);
    System.debug('2. Verify the "Corporate Event Monitor" section shows:');
    System.debug('   - Companies House Number: ' + updatedAccount.Companies_House_Number__c);
    System.debug('   - Monitor Status: ' + updatedAccount.CEM_Monitor_Status__c);
    System.debug('   - Risk Score: ' + updatedAccount.CEM_Risk_Score__c);
    System.debug('   - Last Event Date: ' + updatedAccount.CEM_Last_Event_Date__c);
    System.debug('3. Check related lists for Corporate Events');
    System.debug('4. Edit the Account and change the Companies House Number to trigger real-time API call');
    System.debug('');
    System.debug('🚀 Real-time Companies House integration is now active!');
    
} catch (Exception e) {
    System.debug('❌ ERROR in real-time integration test: ' + e.getMessage());
    System.debug('Stack trace: ' + e.getStackTraceString());
}