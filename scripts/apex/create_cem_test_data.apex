// Create Test Data for CEM Dashboard UI Testing
System.debug('=== Creating Test Data for CEM Dashboard ===');

try {
    // Create test accounts with Companies House numbers
    List<Account> testAccounts = new List<Account>();
    
    testAccounts.add(new Account(
        Name = 'ACME Corporation Ltd',
        Companies_House_Number__c = '12345678',
        CEM_Monitor_Status__c = 'Active',
        CEM_Risk_Score__c = 75,
        Type = 'Customer',
        Industry = 'Technology'
    ));
    
    testAccounts.add(new Account(
        Name = 'Global Industries PLC',
        Companies_House_Number__c = '87654321',
        CEM_Monitor_Status__c = 'Monitoring',
        CEM_Risk_Score__c = 45,
        Type = 'Partner',
        Industry = 'Manufacturing'
    ));
    
    testAccounts.add(new Account(
        Name = 'Finance Solutions UK Ltd',
        Companies_House_Number__c = '11223344',
        CEM_Monitor_Status__c = 'Inactive',
        CEM_Risk_Score__c = 90,
        Type = 'Prospect',
        Industry = 'Financial Services'
    ));
    
    insert testAccounts;
    System.debug('✅ Created ' + testAccounts.size() + ' test accounts');
    
    // Create test contacts with corporate roles
    List<Contact> testContacts = new List<Contact>();
    
    for (Account acc : testAccounts) {
        testContacts.add(new Contact(
            FirstName = 'John',
            LastName = 'Director',
            AccountId = acc.Id,
            Corporate_Role__c = 'Director',
            Role_Start_Date__c = Date.today().addDays(-365),
            Email = 'john.director@' + acc.Name.toLowerCase().replace(' ', '') + '.com'
        ));
        
        testContacts.add(new Contact(
            FirstName = 'Jane',
            LastName = 'Secretary',
            AccountId = acc.Id,
            Corporate_Role__c = 'Company Secretary',
            Role_Start_Date__c = Date.today().addDays(-200),
            Email = 'jane.secretary@' + acc.Name.toLowerCase().replace(' ', '') + '.com'
        ));
    }
    
    insert testContacts;
    System.debug('✅ Created ' + testContacts.size() + ' test contacts');
    
    // Create test monitor settings
    List<CEM_Monitor_Setting__c> monitorSettings = new List<CEM_Monitor_Setting__c>();
    
    for (Account acc : testAccounts) {
        monitorSettings.add(new CEM_Monitor_Setting__c(
            Account__c = acc.Id,
            Monitor_Active__c = true,
            Monitoring_Frequency__c = 'Daily',
            Alert_Threshold__c = 80,
            Last_Check_Date__c = Date.today()
        ));
    }
    
    insert monitorSettings;
    System.debug('✅ Created ' + monitorSettings.size() + ' monitor settings');
    
    // Create test corporate events
    List<CEM_Corporate_Event__c> corporateEvents = new List<CEM_Corporate_Event__c>();
    
    Integer eventCounter = 0;
    for (Account acc : testAccounts) {
        // Create 2-3 events per account
        corporateEvents.add(new CEM_Corporate_Event__c(
            Account__c = acc.Id,
            Event_Type__c = 'Director Change',
            Event_Date__c = Date.today().addDays(-30),
            Impact_Level__c = 'Medium',
            Description__c = 'New director appointed: John Smith'
        ));
        
        corporateEvents.add(new CEM_Corporate_Event__c(
            Account__c = acc.Id,
            Event_Type__c = 'Address Change',
            Event_Date__c = Date.today().addDays(-15),
            Impact_Level__c = 'Low',
            Description__c = 'Registered office address updated'
        ));
        
        if (eventCounter < 2) { // Add high impact event for first 2 accounts
            corporateEvents.add(new CEM_Corporate_Event__c(
                Account__c = acc.Id,
                Event_Type__c = 'Filing Overdue',
                Event_Date__c = Date.today().addDays(-7),
                Impact_Level__c = 'High',
                Description__c = 'Annual return filing is overdue'
            ));
        }
        eventCounter++;
    }
    
    insert corporateEvents;
    System.debug('✅ Created ' + corporateEvents.size() + ' corporate events');
    
    // Create test corporate relationships
    List<CEM_Corporate_Relationship__c> relationships = new List<CEM_Corporate_Relationship__c>();
    
    if (testAccounts.size() >= 2) {
        relationships.add(new CEM_Corporate_Relationship__c(
            Parent_Account__c = testAccounts[0].Id,
            Child_Account__c = testAccounts[1].Id,
            Relationship_Type__c = 'Subsidiary'
        ));
        
        relationships.add(new CEM_Corporate_Relationship__c(
            Parent_Account__c = testAccounts[1].Id,
            Child_Account__c = testAccounts[2].Id,
            Relationship_Type__c = 'Joint Venture'
        ));
    }
    
    if (!relationships.isEmpty()) {
        insert relationships;
        System.debug('✅ Created ' + relationships.size() + ' corporate relationships');
    }
    
    // Update accounts with last event date
    for (Account acc : testAccounts) {
        acc.CEM_Last_Event_Date__c = Date.today().addDays(-7);
    }
    update testAccounts;
    
    System.debug('=== Test Data Creation Complete ===');
    System.debug('📋 Summary:');
    System.debug('  • ' + testAccounts.size() + ' Accounts created');
    System.debug('  • ' + testContacts.size() + ' Contacts created');
    System.debug('  • ' + monitorSettings.size() + ' Monitor Settings created');
    System.debug('  • ' + corporateEvents.size() + ' Corporate Events created');
    System.debug('  • ' + relationships.size() + ' Corporate Relationships created');
    System.debug('');
    System.debug('🚀 You can now test the CEM Dashboard in the Corporate Event Monitor Lightning App!');
    
} catch (Exception e) {
    System.debug('❌ ERROR creating test data: ' + e.getMessage());
    System.debug('Stack trace: ' + e.getStackTraceString());
}