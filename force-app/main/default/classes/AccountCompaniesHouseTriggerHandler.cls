public class AccountCompaniesHouseTriggerHandler {
    
    public static void handleCompaniesHouseUpdates(List<Account> newAccounts, Map<Id, Account> oldAccountMap) {
        // List to store accounts that need Companies House API calls
        List<Account> accountsToUpdate = new List<Account>();
        
        for (Account acc : newAccounts) {
            Account oldAccount = oldAccountMap.get(acc.Id);
            
            // Check if Companies House Number was updated or if it's a new value
            if (String.isNotBlank(acc.Companies_House_Number__c) && 
                (oldAccount == null || acc.Companies_House_Number__c != oldAccount.Companies_House_Number__c)) {
                accountsToUpdate.add(acc);
            }
        }
        
        if (!accountsToUpdate.isEmpty()) {
            // Make callout in separate context to avoid mixed DML operations
            System.enqueueJob(new CompaniesHouseApiQueueable(accountsToUpdate));
        }
    }
    
    // Queueable class to handle async API calls
    public class CompaniesHouseApiQueueable implements Queueable, Database.AllowsCallouts {
        private List<Account> accountsToProcess;
        
        public CompaniesHouseApiQueueable(List<Account> accounts) {
            this.accountsToProcess = accounts;
        }
        
        public void execute(QueueableContext context) {
            CompaniesHouseService service = new CompaniesHouseService();
            List<Account> accountsToUpdate = new List<Account>();
            
            for (Account acc : accountsToProcess) {
                try {
                    CompaniesHouseService.CompanyProfile companyProfile = service.getCompanyProfile(acc.Companies_House_Number__c);
                    Map<String, Object> companyData = new Map<String, Object>();
                    if (companyProfile != null) {
                        companyData.put('company_name', companyProfile.companyName);
                        companyData.put('company_status', companyProfile.companyStatus);
                    }
                    
                    if (companyData != null && !companyData.isEmpty()) {
                        // Update account with Companies House data
                        Account updateAccount = new Account(Id = acc.Id);
                        
                        // Update company name if available
                        if (companyData.containsKey('company_name')) {
                            String companyName = (String) companyData.get('company_name');
                            if (String.isNotBlank(companyName)) {
                                updateAccount.Name = companyName;
                            }
                        }
                        
                        // Update CEM fields
                        updateAccount.CEM_Monitor_Status__c = 'Active';
                        updateAccount.CEM_Last_Event_Date__c = Date.today();
                        
                        // Calculate risk score based on company status
                        if (companyData.containsKey('company_status')) {
                            String status = (String) companyData.get('company_status');
                            if (status == 'active') {
                                updateAccount.CEM_Risk_Score__c = 25;
                            } else if (status == 'dissolved') {
                                updateAccount.CEM_Risk_Score__c = 95;
                            } else {
                                updateAccount.CEM_Risk_Score__c = 50;
                            }
                        }
                        
                        accountsToUpdate.add(updateAccount);
                        
                        // Create a corporate event for the data refresh
                        CEM_Corporate_Event__c event = new CEM_Corporate_Event__c();
                        event.Account__c = acc.Id;
                        event.Event_Type__c = 'Data Refresh';
                        event.Event_Date__c = Date.today();
                        
                        insert event;
                        
                    } else {
                        System.debug('No data returned from Companies House API for: ' + acc.Companies_House_Number__c);
                    }
                } catch (Exception e) {
                    System.debug('Error processing Companies House data for account ' + acc.Id + ': ' + e.getMessage());
                }
            }
            
            if (!accountsToUpdate.isEmpty()) {
                update accountsToUpdate;
            }
        }
    }
}