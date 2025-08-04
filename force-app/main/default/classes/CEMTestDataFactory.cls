@isTest
public class CEMTestDataFactory {
    
    public static Account createTestAccount(String name, String companiesHouseNumber) {
        Account acc = new Account(
            Name = name,
            Companies_House_Number__c = companiesHouseNumber,
            CEM_Monitor_Status__c = 'Active'
        );
        insert acc;
        return acc;
    }
    
    public static CEM_Monitor_Setting__c createMonitorSetting(Id accountId) {
        CEM_Monitor_Setting__c setting = new CEM_Monitor_Setting__c(
            Account__c = accountId,
            Monitor_Active__c = true,
            Monitoring_Frequency__c = 'Daily',
            External_Company_ID__c = '12345678'
        );
        insert setting;
        return setting;
    }
    
    public static List<CEM_Corporate_Event__c> createCorporateEvents(Id accountId, Integer count) {
        List<CEM_Corporate_Event__c> events = new List<CEM_Corporate_Event__c>();
        
        String[] eventTypes = new String[] {
            'Director Appointment', 'Director Resignation', 'Address Change', 
            'Name Change', 'Status Change', 'Insolvency'
        };
        
        String[] impactLevels = new String[] { 'High', 'Medium', 'Low' };
        
        for (Integer i = 0; i < count; i++) {
            CEM_Corporate_Event__c event = new CEM_Corporate_Event__c(
                Account__c = accountId,
                Event_Type__c = eventTypes[Math.mod(i, eventTypes.size())],
                Event_Date__c = Date.today().addDays(-i),
                Impact_Level__c = impactLevels[Math.mod(i, impactLevels.size())]
            );
            events.add(event);
        }
        
        insert events;
        return events;
    }
    
    public static CEM_API_Config__c createAPIConfig() {
        CEM_API_Config__c config = new CEM_API_Config__c(
            Name = 'CompaniesHouse',
            API_Key__c = 'test-api-key',
            Base_URL__c = 'https://api.company-information.service.gov.uk',
            Is_Active__c = true
        );
        insert config;
        return config;
    }
    
    public static List<Account> createMultipleAccounts(Integer count) {
        List<Account> accounts = new List<Account>();
        
        for (Integer i = 0; i < count; i++) {
            Account acc = new Account(
                Name = 'Test Account ' + i,
                Companies_House_Number__c = '1234567' + i,
                CEM_Monitor_Status__c = 'Active'
            );
            accounts.add(acc);
        }
        
        insert accounts;
        return accounts;
    }
    
    public static void setupTestData() {
        Account testAccount = createTestAccount('Test Company Ltd', '12345678');
        createMonitorSetting(testAccount.Id);
        createCorporateEvents(testAccount.Id, 5);
        createAPIConfig();
    }
}