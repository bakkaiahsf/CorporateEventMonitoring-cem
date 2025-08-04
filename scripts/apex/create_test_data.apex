// Create Test Data for Corporate Event Monitor (CEM)
System.debug('Creating CEM Test Data...');

// Create parent companies (top of hierarchy)
List<Account> parentCompanies = new List<Account>{
    new Account(
        Name = 'Global Holdings Ltd',
        Companies_House_Number__c = '12345678',
        CEM_Monitor_Status__c = 'Active',
        Type = 'Customer',
        Industry = 'Financial Services',
        BillingStreet = '1 London Bridge',
        BillingCity = 'London',
        BillingPostalCode = 'SE1 9GF',
        BillingCountry = 'United Kingdom'
    ),
    new Account(
        Name = 'Tech Innovations Group',
        Companies_House_Number__c = '87654321',
        CEM_Monitor_Status__c = 'Active',
        Type = 'Customer',
        Industry = 'Technology',
        BillingStreet = 'Silicon Roundabout',
        BillingCity = 'London',
        BillingPostalCode = 'EC2A 4JE',
        BillingCountry = 'United Kingdom'
    )
};

insert parentCompanies;
System.debug('Created ' + parentCompanies.size() + ' parent companies');

// Create subsidiary companies
List<Account> subsidiaries = new List<Account>{
    new Account(
        Name = 'Global Financial Services Ltd',
        ParentId = parentCompanies[0].Id,
        Companies_House_Number__c = '11223344',
        CEM_Monitor_Status__c = 'Active',
        Type = 'Customer',
        Industry = 'Financial Services'
    ),
    new Account(
        Name = 'Global Investment Partners',
        ParentId = parentCompanies[0].Id,
        Companies_House_Number__c = '44332211',
        CEM_Monitor_Status__c = 'Active',
        Type = 'Customer',
        Industry = 'Financial Services'
    ),
    new Account(
        Name = 'TechStart Solutions',
        ParentId = parentCompanies[1].Id,
        Companies_House_Number__c = '55667788',
        CEM_Monitor_Status__c = 'Active',
        Type = 'Customer',
        Industry = 'Technology'
    ),
    new Account(
        Name = 'InnovateTech Consulting',
        ParentId = parentCompanies[1].Id,
        Companies_House_Number__c = '88776655',
        CEM_Monitor_Status__c = 'Inactive',
        Type = 'Prospect',
        Industry = 'Technology'
    )
};

insert subsidiaries;
System.debug('Created ' + subsidiaries.size() + ' subsidiary companies');

// Get all accounts for monitoring setup
List<Account> allAccounts = new List<Account>();
allAccounts.addAll(parentCompanies);
allAccounts.addAll(subsidiaries);

// Create monitoring settings for each account
List<CEM_Monitor_Setting__c> monitorSettings = new List<CEM_Monitor_Setting__c>();
for (Account acc : allAccounts) {
    monitorSettings.add(new CEM_Monitor_Setting__c(
        Account__c = acc.Id,
        Monitor_Active__c = acc.CEM_Monitor_Status__c == 'Active',
        Monitoring_Frequency__c = 'Daily',
        External_Company_ID__c = acc.Companies_House_Number__c
    ));
}

insert monitorSettings;
System.debug('Created ' + monitorSettings.size() + ' monitoring settings');

// Create corporate events for testing
List<CEM_Corporate_Event__c> events = new List<CEM_Corporate_Event__c>();

// Events for Global Holdings Ltd
events.addAll(new List<CEM_Corporate_Event__c>{
    new CEM_Corporate_Event__c(
        Account__c = parentCompanies[0].Id,
        Event_Type__c = 'Director Appointment',
        Event_Date__c = Date.today().addDays(-30),
        Impact_Level__c = 'Medium'
    ),
    new CEM_Corporate_Event__c(
        Account__c = parentCompanies[0].Id,
        Event_Type__c = 'Address Change',
        Event_Date__c = Date.today().addDays(-15),
        Impact_Level__c = 'Low'
    ),
    new CEM_Corporate_Event__c(
        Account__c = parentCompanies[0].Id,
        Event_Type__c = 'Director Resignation',
        Event_Date__c = Date.today().addDays(-5),
        Impact_Level__c = 'High'
    )
});

// Events for Tech Innovations Group
events.addAll(new List<CEM_Corporate_Event__c>{
    new CEM_Corporate_Event__c(
        Account__c = parentCompanies[1].Id,
        Event_Type__c = 'Name Change',
        Event_Date__c = Date.today().addDays(-45),
        Impact_Level__c = 'Medium'
    ),
    new CEM_Corporate_Event__c(
        Account__c = parentCompanies[1].Id,
        Event_Type__c = 'Secretary Change',
        Event_Date__c = Date.today().addDays(-20),
        Impact_Level__c = 'Low'
    )
});

// Events for subsidiaries
events.addAll(new List<CEM_Corporate_Event__c>{
    new CEM_Corporate_Event__c(
        Account__c = subsidiaries[0].Id,
        Event_Type__c = 'Ownership Change',
        Event_Date__c = Date.today().addDays(-10),
        Impact_Level__c = 'High'
    ),
    new CEM_Corporate_Event__c(
        Account__c = subsidiaries[1].Id,
        Event_Type__c = 'Director Appointment',
        Event_Date__c = Date.today().addDays(-7),
        Impact_Level__c = 'Medium'
    ),
    new CEM_Corporate_Event__c(
        Account__c = subsidiaries[2].Id,
        Event_Type__c = 'Status Change',
        Event_Date__c = Date.today().addDays(-2),
        Impact_Level__c = 'High'
    )
});

insert events;
System.debug('Created ' + events.size() + ' corporate events');

// Create key contacts for the companies
List<Contact> contacts = new List<Contact>{
    new Contact(
        FirstName = 'John',
        LastName = 'Smith',
        AccountId = parentCompanies[0].Id,
        Title = 'Chief Executive Officer',
        Email = 'john.smith@globalholdings.com',
        Corporate_Role__c = 'Director',
        Role_Start_Date__c = Date.today().addDays(-365)
    ),
    new Contact(
        FirstName = 'Sarah',
        LastName = 'Johnson',
        AccountId = parentCompanies[0].Id,
        Title = 'Chief Financial Officer',
        Email = 'sarah.johnson@globalholdings.com',
        Corporate_Role__c = 'Director',
        Role_Start_Date__c = Date.today().addDays(-200)
    ),
    new Contact(
        FirstName = 'Michael',
        LastName = 'Chen',
        AccountId = parentCompanies[1].Id,
        Title = 'Founder & CEO',
        Email = 'michael.chen@techinnovations.com',
        Corporate_Role__c = 'Director',
        Role_Start_Date__c = Date.today().addDays(-500)
    ),
    new Contact(
        FirstName = 'Emma',
        LastName = 'Williams',
        AccountId = subsidiaries[0].Id,
        Title = 'Managing Director',
        Email = 'emma.williams@globalfinancial.com',
        Corporate_Role__c = 'Director',
        Role_Start_Date__c = Date.today().addDays(-150)
    ),
    new Contact(
        FirstName = 'David',
        LastName = 'Brown',
        AccountId = subsidiaries[2].Id,
        Title = 'Technical Director',
        Email = 'david.brown@techstart.com',
        Corporate_Role__c = 'Director',
        Role_Start_Date__c = Date.today().addDays(-90)
    )
};

insert contacts;
System.debug('Created ' + contacts.size() + ' contacts');

// Create API Configuration for Companies House
CEM_API_Config__c apiConfig = new CEM_API_Config__c(
    Name = 'CompaniesHouse',
    API_Key__c = 'YOUR_API_KEY_HERE',
    Base_URL__c = 'https://api.company-information.service.gov.uk',
    Is_Active__c = false // Will be activated after API key is configured
);

insert apiConfig;
System.debug('Created API configuration');

System.debug('=== CEM Test Data Creation Complete ===');
System.debug('Created:');
System.debug('- ' + parentCompanies.size() + ' parent companies');
System.debug('- ' + subsidiaries.size() + ' subsidiary companies');
System.debug('- ' + monitorSettings.size() + ' monitoring settings');
System.debug('- ' + events.size() + ' corporate events');
System.debug('- ' + contacts.size() + ' contacts');
System.debug('- 1 API configuration');
System.debug('');
System.debug('Next Steps:');
System.debug('1. Configure Companies House API key in Custom Settings');
System.debug('2. Add CEM Dashboard to Account page layouts');
System.debug('3. Test the monitoring functionality');