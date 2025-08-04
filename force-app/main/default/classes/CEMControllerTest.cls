@isTest
private class CEMControllerTest {
    
    @TestSetup
    static void setupTestData() {
        CEMTestDataFactory.setupTestData();
    }
    
    @isTest
    static void testGetMonitoringOverview() {
        Account testAccount = [SELECT Id FROM Account WHERE Name = 'Test Company Ltd' LIMIT 1];
        
        Test.startTest();
        CEMController.MonitoringOverviewWrapper result = CEMController.getMonitoringOverview(testAccount.Id);
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Overview result should not be null');
        System.assertEquals(testAccount.Id, result.account.Id, 'Account ID should match');
        System.assertNotEquals(null, result.monitoringSetting, 'Monitor setting should exist');
        System.assertEquals(true, result.totalEvents > 0, 'Should have events');
    }
    
    @isTest
    static void testGetMonitoringOverviewNoAccess() {
        Account testAccount = [SELECT Id FROM Account WHERE Name = 'Test Company Ltd' LIMIT 1];
        
        // Create user with no access
        User limitedUser = new User(
            FirstName = 'Test',
            LastName = 'User',
            Email = 'testuser@test.com',
            Username = 'testuser@test.com.cemtest',
            Alias = 'tuser',
            TimeZoneSidKey = 'America/New_York',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1].Id
        );
        
        System.runAs(limitedUser) {
            Test.startTest();
            try {
                CEMController.getMonitoringOverview(testAccount.Id);
                System.assert(false, 'Should have thrown security exception');
            } catch (AuraHandledException e) {
                System.assert(e.getMessage().contains('permissions'), 'Should be permission error');
            }
            Test.stopTest();
        }
    }
    
    @isTest
    static void testGetCorporateEvents() {
        Account testAccount = [SELECT Id FROM Account WHERE Name = 'Test Company Ltd' LIMIT 1];
        
        Test.startTest();
        CEMController.EventsResultWrapper result = CEMController.getCorporateEvents(
            testAccount.Id, 
            'Director Appointment', 
            'High', 
            10, 
            0
        );
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Events result should not be null');
        System.assertNotEquals(null, result.events, 'Events list should not be null');
        System.assertEquals(true, result.totalCount >= 0, 'Total count should be valid');
    }
    
    @isTest
    static void testGetCorporateEventsWithPagination() {
        Account testAccount = [SELECT Id FROM Account WHERE Name = 'Test Company Ltd' LIMIT 1];
        
        // Create more events for pagination testing
        CEMTestDataFactory.createCorporateEvents(testAccount.Id, 15);
        
        Test.startTest();
        CEMController.EventsResultWrapper result = CEMController.getCorporateEvents(
            testAccount.Id, 
            null, 
            null, 
            5, 
            0
        );
        Test.stopTest();
        
        System.assertEquals(5, result.events.size(), 'Should return 5 events');
        System.assertEquals(true, result.hasMore, 'Should have more records');
    }
    
    @isTest
    static void testUpdateMonitoringSettings() {
        Account testAccount = [SELECT Id FROM Account WHERE Name = 'Test Company Ltd' LIMIT 1];
        
        Map<String, Object> settings = new Map<String, Object>{
            'monitorActive' => false,
            'monitoringFrequency' => 'Weekly',
            'companyNumber' => '87654321'
        };
        
        Test.startTest();
        String result = CEMController.updateMonitoringSettings(
            testAccount.Id, 
            JSON.serialize(settings)
        );
        Test.stopTest();
        
        System.assertEquals('Monitoring settings updated successfully', result);
        
        CEM_Monitor_Setting__c updatedSetting = [
            SELECT Monitor_Active__c, Monitoring_Frequency__c, External_Company_ID__c
            FROM CEM_Monitor_Setting__c 
            WHERE Account__c = :testAccount.Id 
            LIMIT 1
        ];
        
        System.assertEquals(false, updatedSetting.Monitor_Active__c);
        System.assertEquals('Weekly', updatedSetting.Monitoring_Frequency__c);
        System.assertEquals('87654321', updatedSetting.External_Company_ID__c);
    }
    
    @isTest
    static void testUpdateMonitoringSettingsNewRecord() {
        Account newAccount = CEMTestDataFactory.createTestAccount('New Test Account', '99999999');
        
        Map<String, Object> settings = new Map<String, Object>{
            'monitorActive' => true,
            'monitoringFrequency' => 'Hourly',
            'companyNumber' => '99999999'
        };
        
        Test.startTest();
        String result = CEMController.updateMonitoringSettings(
            newAccount.Id, 
            JSON.serialize(settings)
        );
        Test.stopTest();
        
        System.assertEquals('Monitoring settings updated successfully', result);
        
        List<CEM_Monitor_Setting__c> newSettings = [
            SELECT Id, Monitor_Active__c, Monitoring_Frequency__c, External_Company_ID__c
            FROM CEM_Monitor_Setting__c 
            WHERE Account__c = :newAccount.Id
        ];
        
        System.assertEquals(1, newSettings.size(), 'Should create new setting');
        System.assertEquals(true, newSettings[0].Monitor_Active__c);
        System.assertEquals('Hourly', newSettings[0].Monitoring_Frequency__c);
    }
    
    @isTest
    static void testSearchCompanies() {
        CEMTestDataFactory.createAPIConfig();
        
        // Mock HTTP response
        Test.setMock(HttpCalloutMock.class, new CompaniesHouseMockResponse());
        
        Test.startTest();
        List<CEMController.CompanySearchResult> results = CEMController.searchCompanies('Test Company', 5);
        Test.stopTest();
        
        System.assertNotEquals(null, results, 'Search results should not be null');
    }
    
    @isTest
    static void testSearchCompaniesEmptyTerm() {
        Test.startTest();
        try {
            CEMController.searchCompanies('', 5);
            System.assert(false, 'Should have thrown exception for empty search term');
        } catch (AuraHandledException e) {
            System.assert(e.getMessage().contains('empty'), 'Should be empty term error');
        }
        Test.stopTest();
    }
    
    @isTest
    static void testWrapperClasses() {
        // Test MonitoringOverviewWrapper
        CEMController.MonitoringOverviewWrapper overview = new CEMController.MonitoringOverviewWrapper();
        System.assertNotEquals(null, overview.recentEvents);
        System.assertEquals(0, overview.totalEvents);
        System.assertEquals(0, overview.highPriorityEvents);
        
        // Test EventsResultWrapper
        CEMController.EventsResultWrapper eventsWrapper = new CEMController.EventsResultWrapper();
        System.assertNotEquals(null, eventsWrapper.events);
        System.assertEquals(0, eventsWrapper.totalCount);
        System.assertEquals(false, eventsWrapper.hasMore);
        
        // Test CompanySearchResult
        CEMController.CompanySearchResult searchResult = new CEMController.CompanySearchResult();
        System.assertEquals(null, searchResult.companyNumber);
    }
    
    // Mock class for HTTP callouts
    public class CompaniesHouseMockResponse implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            
            String mockResponse = '{' +
                '"items": [' +
                    '{' +
                        '"company_number": "12345678",' +
                        '"title": "Test Company Limited",' +
                        '"company_status": "active",' +
                        '"company_type": "ltd",' +
                        '"date_of_creation": "2020-01-01"' +
                    '}' +
                ']' +
            '}';
            
            res.setBody(mockResponse);
            return res;
        }
    }
}