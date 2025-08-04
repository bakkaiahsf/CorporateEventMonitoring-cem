@isTest
private class CompaniesHouseServiceTest {
    
    @TestSetup
    static void setupTestData() {
        CEMTestDataFactory.createAPIConfig();
    }
    
    @isTest
    static void testGetCompanyProfile() {
        Test.setMock(HttpCalloutMock.class, new CompaniesHouseSuccessMock());
        
        CompaniesHouseService service = new CompaniesHouseService();
        
        Test.startTest();
        CompaniesHouseService.CompanyProfile profile = service.getCompanyProfile('12345678');
        Test.stopTest();
        
        System.assertNotEquals(null, profile, 'Profile should not be null');
        System.assertEquals('12345678', profile.companyNumber);
        System.assertEquals('Test Company Limited', profile.companyName);
        System.assertEquals('active', profile.companyStatus);
    }
    
    @isTest
    static void testGetCompanyProfileNotFound() {
        Test.setMock(HttpCalloutMock.class, new CompaniesHouseNotFoundMock());
        
        CompaniesHouseService service = new CompaniesHouseService();
        
        Test.startTest();
        try {
            service.getCompanyProfile('99999999');
            System.assert(false, 'Should have thrown exception');
        } catch (CompaniesHouseService.CompaniesHouseException e) {
            System.assert(e.getMessage().contains('not found'), 'Should be not found error');
        }
        Test.stopTest();
    }
    
    @isTest
    static void testSearchCompanies() {
        Test.setMock(HttpCalloutMock.class, new CompaniesHouseSearchMock());
        
        CompaniesHouseService service = new CompaniesHouseService();
        
        Test.startTest();
        List<CEMController.CompanySearchResult> results = service.searchCompanies('Test', 10);
        Test.stopTest();
        
        System.assertNotEquals(null, results, 'Results should not be null');
        System.assertEquals(2, results.size(), 'Should return 2 results');
        System.assertEquals('Test Company One Ltd', results[0].companyName);
        System.assertEquals('Test Company Two Ltd', results[1].companyName);
    }
    
    @isTest
    static void testSearchCompaniesEmptyTerm() {
        CompaniesHouseService service = new CompaniesHouseService();
        
        Test.startTest();
        try {
            service.searchCompanies('', 10);
            System.assert(false, 'Should have thrown exception');
        } catch (IllegalArgumentException e) {
            System.assert(e.getMessage().contains('empty'), 'Should be empty term error');
        }
        Test.stopTest();
    }
    
    @isTest
    static void testTestConnection() {
        Test.setMock(HttpCalloutMock.class, new CompaniesHouseSuccessMock());
        
        CompaniesHouseService service = new CompaniesHouseService();
        
        Test.startTest();
        Boolean isConnected = service.testConnection();
        Test.stopTest();
        
        System.assertEquals(true, isConnected, 'Connection test should pass');
    }
    
    @isTest
    static void testTestConnectionFailed() {
        Test.setMock(HttpCalloutMock.class, new CompaniesHouseErrorMock());
        
        CompaniesHouseService service = new CompaniesHouseService();
        
        Test.startTest();
        Boolean isConnected = service.testConnection();
        Test.stopTest();
        
        System.assertEquals(false, isConnected, 'Connection test should fail');
    }
    
    @isTest
    static void testValidateCompanyNumber() {
        CompaniesHouseService service = new CompaniesHouseService();
        
        Test.startTest();
        try {
            service.getCompanyProfile('');
            System.assert(false, 'Should have thrown exception for empty company number');
        } catch (IllegalArgumentException e) {
            System.assert(e.getMessage().contains('empty'), 'Should be empty error');
        }
        
        try {
            service.getCompanyProfile('123456789'); // Too long
            System.assert(false, 'Should have thrown exception for invalid format');
        } catch (IllegalArgumentException e) {
            System.assert(e.getMessage().contains('Invalid'), 'Should be format error');
        }
        Test.stopTest();
    }
    
    @isTest
    static void testNoConfiguration() {
        // Delete the API config
        delete [SELECT Id FROM CEM_API_Config__c WHERE Name = 'CompaniesHouse'];
        
        CompaniesHouseService service = new CompaniesHouseService();
        
        Test.startTest();
        try {
            service.getCompanyProfile('12345678');
            System.assert(false, 'Should have thrown exception for no config');
        } catch (CompaniesHouseService.CompaniesHouseException e) {
            System.assert(e.getMessage().contains('not active'), 'Should be config error');
        }
        Test.stopTest();
    }
    
    @isTest
    static void testRateLimitError() {
        Test.setMock(HttpCalloutMock.class, new CompaniesHouseRateLimitMock());
        
        CompaniesHouseService service = new CompaniesHouseService();
        
        Test.startTest();
        try {
            service.getCompanyProfile('12345678');
            System.assert(false, 'Should have thrown exception for rate limit');
        } catch (CompaniesHouseService.CompaniesHouseException e) {
            System.assert(e.getMessage().contains('Rate limit'), 'Should be rate limit error');
        }
        Test.stopTest();
    }
    
    // Mock classes for HTTP callouts
    public class CompaniesHouseSuccessMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            
            String mockResponse = '{' +
                '"company_number": "12345678",' +
                '"company_name": "Test Company Limited",' +
                '"company_status": "active",' +
                '"company_type": "ltd",' +
                '"date_of_creation": "2020-01-01"' +
            '}';
            
            res.setBody(mockResponse);
            return res;
        }
    }
    
    public class CompaniesHouseNotFoundMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(404);
            res.setStatus('Not Found');
            return res;
        }
    }
    
    public class CompaniesHouseSearchMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            
            String mockResponse = '{' +
                '"items": [' +
                    '{' +
                        '"company_number": "11111111",' +
                        '"title": "Test Company One Ltd",' +
                        '"company_status": "active",' +
                        '"company_type": "ltd",' +
                        '"date_of_creation": "2020-01-01"' +
                    '},' +
                    '{' +
                        '"company_number": "22222222",' +
                        '"title": "Test Company Two Ltd",' +
                        '"company_status": "active",' +
                        '"company_type": "ltd",' +
                        '"date_of_creation": "2021-01-01"' +
                    '}' +
                ']' +
            '}';
            
            res.setBody(mockResponse);
            return res;
        }
    }
    
    public class CompaniesHouseErrorMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(500);
            res.setStatus('Internal Server Error');
            return res;
        }
    }
    
    public class CompaniesHouseRateLimitMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(429);
            res.setStatus('Too Many Requests');
            return res;
        }
    }
}