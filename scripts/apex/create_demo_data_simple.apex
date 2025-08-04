// Create Simplified Demo Data for CEM Stakeholder Demo
System.debug('=== Creating CEM Demo Data for Stakeholder Presentation ===');

try {
    // Create realistic demo accounts representing different company types
    List<Account> demoAccounts = new List<Account>();
    
    // 1. Large Tech Company (High Risk)
    demoAccounts.add(new Account(
        Name = 'TechCorp Industries Ltd',
        Companies_House_Number__c = '12345678',
        CEM_Monitor_Status__c = 'Active',
        CEM_Risk_Score__c = 85,
        CEM_Last_Event_Date__c = Date.today().addDays(-3),
        Type = 'Customer',
        Industry = 'Technology',
        AnnualRevenue = 50000000,
        NumberOfEmployees = 1200,
        BillingCity = 'London',
        BillingCountry = 'United Kingdom'
    ));
    
    // 2. Financial Services (Medium Risk)
    demoAccounts.add(new Account(
        Name = 'GlobalFinance Solutions PLC',
        Companies_House_Number__c = '87654321',
        CEM_Monitor_Status__c = 'Active',
        CEM_Risk_Score__c = 65,
        CEM_Last_Event_Date__c = Date.today().addDays(-7),
        Type = 'Partner',
        Industry = 'Financial Services',
        AnnualRevenue = 25000000,
        NumberOfEmployees = 800,
        BillingCity = 'Manchester',
        BillingCountry = 'United Kingdom'
    ));
    
    // 3. Manufacturing Company (Low Risk)
    demoAccounts.add(new Account(
        Name = 'British Manufacturing Co Ltd',
        Companies_House_Number__c = '11223344',
        CEM_Monitor_Status__c = 'Monitoring',
        CEM_Risk_Score__c = 25,
        CEM_Last_Event_Date__c = Date.today().addDays(-14),
        Type = 'Supplier',
        Industry = 'Manufacturing',
        AnnualRevenue = 15000000,
        NumberOfEmployees = 500,
        BillingCity = 'Birmingham',
        BillingCountry = 'United Kingdom'
    ));
    
    // 4. Healthcare Provider (Critical Risk)
    demoAccounts.add(new Account(
        Name = 'Healthcare Innovations Ltd',
        Companies_House_Number__c = '99887766',
        CEM_Monitor_Status__c = 'Active',
        CEM_Risk_Score__c = 95,
        CEM_Last_Event_Date__c = Date.today().addDays(-1),
        Type = 'Customer',
        Industry = 'Healthcare',
        AnnualRevenue = 8000000,
        NumberOfEmployees = 300,
        BillingCity = 'Edinburgh',
        BillingCountry = 'United Kingdom'
    ));
    
    // 5. Startup Company (Medium-High Risk)
    demoAccounts.add(new Account(
        Name = 'Innovation Startup Ltd',
        Companies_House_Number__c = '55443322',
        CEM_Monitor_Status__c = 'Active',
        CEM_Risk_Score__c = 75,
        CEM_Last_Event_Date__c = Date.today().addDays(-5),
        Type = 'Prospect',
        Industry = 'Technology',
        AnnualRevenue = 2000000,
        NumberOfEmployees = 50,
        BillingCity = 'Cambridge',
        BillingCountry = 'United Kingdom'
    ));
    
    // 6. Inactive/Dissolved Company (Critical Risk)
    demoAccounts.add(new Account(
        Name = 'Legacy Systems Ltd (Dissolved)',
        Companies_House_Number__c = '66554433',
        CEM_Monitor_Status__c = 'Inactive',
        CEM_Risk_Score__c = 100,
        CEM_Last_Event_Date__c = Date.today().addDays(-30),
        Type = 'Other',
        Industry = 'Technology',
        BillingCity = 'Bristol',
        BillingCountry = 'United Kingdom'
    ));
    
    insert demoAccounts;
    System.debug('✅ Created ' + demoAccounts.size() + ' demo accounts');
    
    // Create Monitor Settings for each account (only with fields that exist)
    List<CEM_Monitor_Setting__c> monitorSettings = new List<CEM_Monitor_Setting__c>();
    
    for (Account acc : demoAccounts) {
        monitorSettings.add(new CEM_Monitor_Setting__c(
            Account__c = acc.Id
        ));
    }
    
    insert monitorSettings;
    System.debug('✅ Created ' + monitorSettings.size() + ' monitor settings');
    
    // Create comprehensive Corporate Events showcasing all event types
    List<CEM_Corporate_Event__c> corporateEvents = new List<CEM_Corporate_Event__c>();
    
    // Events for TechCorp Industries (High Risk Account)
    Account techCorp = demoAccounts[0];
    
    corporateEvents.add(new CEM_Corporate_Event__c(
        Account__c = techCorp.Id,
        Event_Type__c = 'Director Change',
        Event_Date__c = Date.today().addDays(-1)
    ));
    
    corporateEvents.add(new CEM_Corporate_Event__c(
        Account__c = techCorp.Id,
        Event_Type__c = 'Filing Overdue',
        Event_Date__c = Date.today().addDays(-3)
    ));
    
    corporateEvents.add(new CEM_Corporate_Event__c(
        Account__c = techCorp.Id,
        Event_Type__c = 'Share Capital Change',
        Event_Date__c = Date.today().addDays(-7)
    ));
    
    // Events for GlobalFinance Solutions (Medium Risk)
    Account globalFinance = demoAccounts[1];
    
    corporateEvents.add(new CEM_Corporate_Event__c(
        Account__c = globalFinance.Id,
        Event_Type__c = 'Address Change',
        Event_Date__c = Date.today().addDays(-5)
    ));
    
    corporateEvents.add(new CEM_Corporate_Event__c(
        Account__c = globalFinance.Id,
        Event_Type__c = 'Director Appointment',
        Event_Date__c = Date.today().addDays(-12)
    ));
    
    corporateEvents.add(new CEM_Corporate_Event__c(
        Account__c = globalFinance.Id,
        Event_Type__c = 'Data Refresh',
        Event_Date__c = Date.today().addDays(-7)
    ));
    
    // Events for Manufacturing Company (Low Risk)
    Account manufacturing = demoAccounts[2];
    
    corporateEvents.add(new CEM_Corporate_Event__c(
        Account__c = manufacturing.Id,
        Event_Type__c = 'Annual Return Filed',
        Event_Date__c = Date.today().addDays(-14)
    ));
    
    corporateEvents.add(new CEM_Corporate_Event__c(
        Account__c = manufacturing.Id,
        Event_Type__c = 'Company Name Change',
        Event_Date__c = Date.today().addDays(-30)
    ));
    
    // Events for Healthcare Company (Critical Risk)
    Account healthcare = demoAccounts[3];
    
    corporateEvents.add(new CEM_Corporate_Event__c(
        Account__c = healthcare.Id,
        Event_Type__c = 'Liquidation Notice',
        Event_Date__c = Date.today().addDays(-1)
    ));
    
    corporateEvents.add(new CEM_Corporate_Event__c(
        Account__c = healthcare.Id,
        Event_Type__c = 'Director Change',
        Event_Date__c = Date.today().addDays(-2)
    ));
    
    corporateEvents.add(new CEM_Corporate_Event__c(
        Account__c = healthcare.Id,
        Event_Type__c = 'Filing Overdue',
        Event_Date__c = Date.today().addDays(-10)
    ));
    
    // Events for Startup (Medium-High Risk)
    Account startup = demoAccounts[4];
    
    corporateEvents.add(new CEM_Corporate_Event__c(
        Account__c = startup.Id,
        Event_Type__c = 'Share Capital Change',
        Event_Date__c = Date.today().addDays(-3)
    ));
    
    corporateEvents.add(new CEM_Corporate_Event__c(
        Account__c = startup.Id,
        Event_Type__c = 'Director Appointment',
        Event_Date__c = Date.today().addDays(-5)
    ));
    
    // Events for Dissolved Company (Critical Risk)
    Account dissolved = demoAccounts[5];
    
    corporateEvents.add(new CEM_Corporate_Event__c(
        Account__c = dissolved.Id,
        Event_Type__c = 'Company Dissolved',
        Event_Date__c = Date.today().addDays(-30)
    ));
    
    corporateEvents.add(new CEM_Corporate_Event__c(
        Account__c = dissolved.Id,
        Event_Type__c = 'Liquidation Notice',
        Event_Date__c = Date.today().addDays(-45)
    ));
    
    // Add some historical events for trend analysis
    corporateEvents.add(new CEM_Corporate_Event__c(
        Account__c = techCorp.Id,
        Event_Type__c = 'Data Refresh',
        Event_Date__c = Date.today().addDays(-30)
    ));
    
    corporateEvents.add(new CEM_Corporate_Event__c(
        Account__c = globalFinance.Id,
        Event_Type__c = 'Annual Return Filed',
        Event_Date__c = Date.today().addDays(-90)
    ));
    
    insert corporateEvents;
    System.debug('✅ Created ' + corporateEvents.size() + ' corporate events');
    
    // Create Corporate Relationships showing various business structures
    List<CEM_Corporate_Relationship__c> relationships = new List<CEM_Corporate_Relationship__c>();
    
    // TechCorp as parent of Innovation Startup (Acquisition scenario)
    relationships.add(new CEM_Corporate_Relationship__c(
        Parent_Account__c = techCorp.Id,
        Child_Account__c = startup.Id,
        Relationship_Type__c = 'Subsidiary'
    ));
    
    // GlobalFinance and Manufacturing in Joint Venture
    relationships.add(new CEM_Corporate_Relationship__c(
        Parent_Account__c = globalFinance.Id,
        Child_Account__c = manufacturing.Id,
        Relationship_Type__c = 'Joint Venture'
    ));
    
    // Healthcare and TechCorp partnership
    relationships.add(new CEM_Corporate_Relationship__c(
        Parent_Account__c = techCorp.Id,
        Child_Account__c = healthcare.Id,
        Relationship_Type__c = 'Partnership'
    ));
    
    // Dissolved company relationship (historical)
    relationships.add(new CEM_Corporate_Relationship__c(
        Parent_Account__c = dissolved.Id,
        Child_Account__c = techCorp.Id,
        Relationship_Type__c = 'Former Subsidiary'
    ));
    
    insert relationships;
    System.debug('✅ Created ' + relationships.size() + ' corporate relationships');
    
    System.debug('');
    System.debug('=== CEM Demo Data Creation Complete ===');
    System.debug('');
    System.debug('📊 Demo Data Summary:');
    System.debug('  • ' + demoAccounts.size() + ' Companies with varying risk profiles');
    System.debug('  • ' + monitorSettings.size() + ' Monitoring configurations');
    System.debug('  • ' + corporateEvents.size() + ' Corporate events (all types)');
    System.debug('  • ' + relationships.size() + ' Corporate relationships');
    System.debug('');
    System.debug('🎯 Demo Scenarios Created:');
    System.debug('  1. HIGH RISK: TechCorp - Recent CEO resignation, overdue filings');
    System.debug('  2. MEDIUM RISK: GlobalFinance - Office relocation, new director');
    System.debug('  3. LOW RISK: Manufacturing - Compliant, recent filings');
    System.debug('  4. CRITICAL RISK: Healthcare - Liquidation proceedings');
    System.debug('  5. GROWTH RISK: Startup - Funding rounds, investor activity');
    System.debug('  6. DISSOLVED: Legacy Systems - Company dissolution');
    System.debug('');
    System.debug('🚀 Stakeholder Demo Ready!');
    System.debug('');
    System.debug('📱 Demo Navigation:');
    System.debug('  • Corporate Event Monitor Lightning App');
    System.debug('  • Account Records: ' + demoAccounts[0].Id + ' (High Risk)');
    System.debug('  • Account Records: ' + demoAccounts[1].Id + ' (Medium Risk)');
    System.debug('  • Account Records: ' + demoAccounts[3].Id + ' (Critical Risk)');
    System.debug('');
    System.debug('🔗 Quick Links:');
    for (Integer i = 0; i < demoAccounts.size(); i++) {
        System.debug('  Account ' + (i + 1) + ': /lightning/r/Account/' + demoAccounts[i].Id + '/view');
    }
    
} catch (Exception e) {
    System.debug('❌ ERROR creating demo data: ' + e.getMessage());
    System.debug('Stack trace: ' + e.getStackTraceString());
}