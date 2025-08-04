public with sharing class CompaniesHouseService {
    
    private static final String CLASS_NAME = 'CompaniesHouseService';
    private static final String BASE_URL = 'https://api.company-information.service.gov.uk';
    private static final Integer TIMEOUT = 30000;
    
    private String apiKey;
    private String baseUrl;
    private Boolean isActive;
    
    public CompaniesHouseService() {
        loadConfiguration();
    }
    
    public CompanyProfile getCompanyProfile(String companyNumber) {
        try {
            validateConfiguration();
            validateCompanyNumber(companyNumber);
            
            String endpoint = '/company/' + companyNumber.toLowerCase();
            HttpResponse response = makeAPICall(endpoint);
            
            if (response.getStatusCode() == 200) {
                Map<String, Object> responseData = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
                return parseCompanyProfile(responseData);
            } else {
                handleAPIError(response, 'getCompanyProfile');
                return null;
            }
            
        } catch (Exception e) {
            throw new CompaniesHouseException('Failed to retrieve company profile: ' + e.getMessage());
        }
    }
    
    public List<CEMController.CompanySearchResult> searchCompanies(String searchTerm, Integer itemsPerPage) {
        try {
            validateConfiguration();
            
            if (String.isBlank(searchTerm)) {
                throw new IllegalArgumentException('Search term cannot be empty');
            }
            
            itemsPerPage = itemsPerPage == null ? 10 : Math.min(itemsPerPage, 20);
            
            String endpoint = '/search/companies?q=' + EncodingUtil.urlEncode(searchTerm, 'UTF-8') +
                            '&items_per_page=' + itemsPerPage;
            
            HttpResponse response = makeAPICall(endpoint);
            
            if (response.getStatusCode() == 200) {
                Map<String, Object> responseData = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
                return parseSearchResults(responseData);
            } else {
                handleAPIError(response, 'searchCompanies');
                return new List<CEMController.CompanySearchResult>();
            }
            
        } catch (Exception e) {
            throw new CompaniesHouseException('Failed to search companies: ' + e.getMessage());
        }
    }
    
    public Boolean testConnection() {
        try {
            validateConfiguration();
            
            String endpoint = '/company/09876543';
            HttpResponse response = makeAPICall(endpoint);
            
            return response.getStatusCode() == 200 || response.getStatusCode() == 404;
            
        } catch (Exception e) {
            return false;
        }
    }
    
    private void loadConfiguration() {
        try {
            List<CEM_API_Config__c> configs = [
                SELECT API_Key__c, Base_URL__c, Is_Active__c 
                FROM CEM_API_Config__c 
                WHERE Name = 'CompaniesHouse' 
                LIMIT 1
            ];
            
            if (!configs.isEmpty()) {
                CEM_API_Config__c config = configs[0];
                this.apiKey = config.API_Key__c;
                this.baseUrl = String.isNotBlank(config.Base_URL__c) ? config.Base_URL__c : BASE_URL;
                this.isActive = config.Is_Active__c == true;
            } else {
                this.isActive = false;
            }
            
        } catch (Exception e) {
            this.isActive = false;
        }
    }
    
    private void validateConfiguration() {
        if (!this.isActive) {
            throw new CompaniesHouseException('Companies House API is not active');
        }
        
        if (String.isBlank(this.apiKey)) {
            throw new CompaniesHouseException('Companies House API key is not configured');
        }
    }
    
    private void validateCompanyNumber(String companyNumber) {
        if (String.isBlank(companyNumber)) {
            throw new IllegalArgumentException('Company number cannot be empty');
        }
        
        String cleanNumber = companyNumber.replaceAll('[^0-9]', '');
        if (cleanNumber.length() < 1 || cleanNumber.length() > 8) {
            throw new IllegalArgumentException('Invalid company number format: ' + companyNumber);
        }
    }
    
    private HttpResponse makeAPICall(String endpoint) {
        HttpRequest req = new HttpRequest();
        req.setEndpoint(this.baseUrl + endpoint);
        req.setMethod('GET');
        req.setTimeout(TIMEOUT);
        
        Blob headerValue = Blob.valueOf(this.apiKey + ':');
        String authorizationHeader = 'Basic ' + EncodingUtil.base64Encode(headerValue);
        req.setHeader('Authorization', authorizationHeader);
        req.setHeader('Accept', 'application/json');
        req.setHeader('User-Agent', 'CorporateEventMonitor/1.0');
        
        Http http = new Http();
        HttpResponse response = http.send(req);
        
        return response;
    }
    
    private void handleAPIError(HttpResponse response, String methodName) {
        String errorMessage = 'API Error - Status: ' + response.getStatus() + ' (' + response.getStatusCode() + ')';
        
        switch on response.getStatusCode() {
            when 401 {
                errorMessage = 'Authentication failed - check API key';
            }
            when 403 {
                errorMessage = 'Access forbidden - insufficient permissions';
            }
            when 404 {
                errorMessage = 'Company not found';
            }
            when 429 {
                errorMessage = 'Rate limit exceeded - too many requests';
            }
            when 500, 502, 503, 504 {
                errorMessage = 'Companies House service unavailable';
            }
        }
        
        throw new CompaniesHouseException(errorMessage);
    }
    
    private CompanyProfile parseCompanyProfile(Map<String, Object> responseData) {
        CompanyProfile profile = new CompanyProfile();
        
        profile.companyNumber = (String) responseData.get('company_number');
        profile.companyName = (String) responseData.get('company_name');
        profile.companyStatus = (String) responseData.get('company_status');
        profile.companyType = (String) responseData.get('company_type');
        
        String dateCreationStr = (String) responseData.get('date_of_creation');
        if (String.isNotBlank(dateCreationStr)) {
            profile.dateOfCreation = Date.valueOf(dateCreationStr);
        }
        
        return profile;
    }
    
    private List<CEMController.CompanySearchResult> parseSearchResults(Map<String, Object> responseData) {
        List<CEMController.CompanySearchResult> results = new List<CEMController.CompanySearchResult>();
        
        List<Object> items = (List<Object>) responseData.get('items');
        if (items != null) {
            for (Object item : items) {
                Map<String, Object> companyData = (Map<String, Object>) item;
                CEMController.CompanySearchResult result = new CEMController.CompanySearchResult();
                
                result.companyNumber = (String) companyData.get('company_number');
                result.companyName = (String) companyData.get('title');
                result.companyStatus = (String) companyData.get('company_status');
                result.companyType = (String) companyData.get('company_type');
                
                String dateCreationStr = (String) companyData.get('date_of_creation');
                if (String.isNotBlank(dateCreationStr)) {
                    result.incorporationDate = Date.valueOf(dateCreationStr);
                }
                
                results.add(result);
            }
        }
        
        return results;
    }
    
    public class CompanyProfile {
        @AuraEnabled public String companyNumber { get; set; }
        @AuraEnabled public String companyName { get; set; }
        @AuraEnabled public String companyStatus { get; set; }
        @AuraEnabled public String companyType { get; set; }
        @AuraEnabled public Date dateOfCreation { get; set; }
    }
    
    public class CompaniesHouseException extends Exception {}
}