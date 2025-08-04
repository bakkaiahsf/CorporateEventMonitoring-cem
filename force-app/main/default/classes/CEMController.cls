public with sharing class CEMController {
    
    private static final String CLASS_NAME = 'CEMController';
    private static final Integer DEFAULT_LIMIT = 50;
    private static final Integer MAX_LIMIT = 200;
    
    @AuraEnabled(cacheable=true)
    public static MonitoringOverviewWrapper getMonitoringOverview(Id accountId) {
        try {
            if (!Schema.sObjectType.Account.isAccessible() ||
                !Schema.sObjectType.CEM_Monitor_Setting__c.isAccessible() ||
                !Schema.sObjectType.CEM_Corporate_Event__c.isAccessible()) {
                throw new SecurityException('Insufficient permissions to access monitoring data');
            }
            
            MonitoringOverviewWrapper overview = new MonitoringOverviewWrapper();
            
            Account acc = [
                SELECT Id, Name, CEM_Monitor_Status__c, Companies_House_Number__c
                FROM Account 
                WHERE Id = :accountId 
                LIMIT 1
            ];
            
            overview.account = acc;
            
            List<CEM_Monitor_Setting__c> settings = [
                SELECT Id, Monitor_Active__c, Monitoring_Frequency__c, External_Company_ID__c
                FROM CEM_Monitor_Setting__c 
                WHERE Account__c = :accountId 
                LIMIT 1
            ];
            
            overview.monitoringSetting = settings.isEmpty() ? null : settings[0];
            
            overview.recentEvents = [
                SELECT Id, Event_Type__c, Event_Date__c, Impact_Level__c
                FROM CEM_Corporate_Event__c 
                WHERE Account__c = :accountId 
                AND CreatedDate = LAST_N_DAYS:30
                ORDER BY Event_Date__c DESC 
                LIMIT 10
            ];
            
            overview.totalEvents = [
                SELECT COUNT() 
                FROM CEM_Corporate_Event__c 
                WHERE Account__c = :accountId
            ];
            
            overview.highPriorityEvents = [
                SELECT COUNT() 
                FROM CEM_Corporate_Event__c 
                WHERE Account__c = :accountId 
                AND Impact_Level__c = 'High'
            ];
            
            return overview;
            
        } catch (Exception e) {
            throw new AuraHandledException('Error retrieving monitoring overview: ' + e.getMessage());
        }
    }
    
    @AuraEnabled(cacheable=true)
    public static EventsResultWrapper getCorporateEvents(
        Id accountId, 
        String eventType, 
        String impactLevel, 
        Integer limitSize, 
        Integer offset
    ) {
        try {
            limitSize = limitSize == null ? DEFAULT_LIMIT : Math.min(limitSize, MAX_LIMIT);
            offset = offset == null ? 0 : offset;
            
            String query = 'SELECT Id, Event_Type__c, Event_Date__c, Impact_Level__c, CreatedDate ' +
                          'FROM CEM_Corporate_Event__c ' +
                          'WHERE Account__c = :accountId';
            
            if (String.isNotBlank(eventType)) {
                query += ' AND Event_Type__c = :eventType';
            }
            
            if (String.isNotBlank(impactLevel)) {
                query += ' AND Impact_Level__c = :impactLevel';
            }
            
            query += ' ORDER BY Event_Date__c DESC LIMIT :limitSize OFFSET :offset';
            
            List<CEM_Corporate_Event__c> events = Database.query(query);
            
            Integer totalCount = [
                SELECT COUNT() 
                FROM CEM_Corporate_Event__c 
                WHERE Account__c = :accountId
            ];
            
            EventsResultWrapper result = new EventsResultWrapper();
            result.events = events;
            result.totalCount = totalCount;
            result.hasMore = (offset + limitSize) < totalCount;
            
            return result;
            
        } catch (Exception e) {
            throw new AuraHandledException('Error retrieving corporate events: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static String updateMonitoringSettings(Id accountId, String settingsData) {
        try {
            if (!Schema.sObjectType.CEM_Monitor_Setting__c.isUpdateable()) {
                throw new SecurityException('Insufficient permissions to update monitoring settings');
            }
            
            Map<String, Object> settings = (Map<String, Object>) JSON.deserializeUntyped(settingsData);
            
            List<CEM_Monitor_Setting__c> existingSettings = [
                SELECT Id FROM CEM_Monitor_Setting__c WHERE Account__c = :accountId LIMIT 1
            ];
            
            CEM_Monitor_Setting__c monitorSetting;
            if (existingSettings.isEmpty()) {
                monitorSetting = new CEM_Monitor_Setting__c();
                monitorSetting.Account__c = accountId;
            } else {
                monitorSetting = existingSettings[0];
            }
            
            if (settings.containsKey('monitorActive')) {
                monitorSetting.Monitor_Active__c = (Boolean) settings.get('monitorActive');
            }
            
            if (settings.containsKey('monitoringFrequency')) {
                monitorSetting.Monitoring_Frequency__c = (String) settings.get('monitoringFrequency');
            }
            
            if (settings.containsKey('companyNumber')) {
                monitorSetting.External_Company_ID__c = (String) settings.get('companyNumber');
            }
            
            upsert monitorSetting;
            
            return 'Monitoring settings updated successfully';
            
        } catch (Exception e) {
            throw new AuraHandledException('Error updating monitoring settings: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static List<CompanySearchResult> searchCompanies(String searchTerm, Integer limitSize) {
        try {
            if (String.isBlank(searchTerm)) {
                throw new IllegalArgumentException('Search term cannot be empty');
            }
            
            limitSize = limitSize == null ? 10 : Math.min(limitSize, 20);
            
            CompaniesHouseService service = new CompaniesHouseService();
            return service.searchCompanies(searchTerm, limitSize);
            
        } catch (Exception e) {
            throw new AuraHandledException('Error searching companies: ' + e.getMessage());
        }
    }
    
    public class MonitoringOverviewWrapper {
        @AuraEnabled public Account account { get; set; }
        @AuraEnabled public CEM_Monitor_Setting__c monitoringSetting { get; set; }
        @AuraEnabled public List<CEM_Corporate_Event__c> recentEvents { get; set; }
        @AuraEnabled public Integer totalEvents { get; set; }
        @AuraEnabled public Integer highPriorityEvents { get; set; }
        
        public MonitoringOverviewWrapper() {
            this.recentEvents = new List<CEM_Corporate_Event__c>();
            this.totalEvents = 0;
            this.highPriorityEvents = 0;
        }
    }
    
    public class EventsResultWrapper {
        @AuraEnabled public List<CEM_Corporate_Event__c> events { get; set; }
        @AuraEnabled public Integer totalCount { get; set; }
        @AuraEnabled public Boolean hasMore { get; set; }
        
        public EventsResultWrapper() {
            this.events = new List<CEM_Corporate_Event__c>();
            this.totalCount = 0;
            this.hasMore = false;
        }
    }
    
    public class CompanySearchResult {
        @AuraEnabled public String companyNumber { get; set; }
        @AuraEnabled public String companyName { get; set; }
        @AuraEnabled public String companyStatus { get; set; }
        @AuraEnabled public String companyType { get; set; }
        @AuraEnabled public String registeredOffice { get; set; }
        @AuraEnabled public Date incorporationDate { get; set; }
    }
    
    public class SecurityException extends Exception {}
}