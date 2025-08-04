trigger AccountCompaniesHouseTrigger on Account (before update) {
    // Process Companies House API calls when the Companies House Number is updated
    AccountCompaniesHouseTriggerHandler.handleCompaniesHouseUpdates(Trigger.new, Trigger.oldMap);
}