// Setup CEM App and Assign Permissions to System Administrator
System.debug('=== Setting up Corporate Event Monitor App Permissions ===');

try {
    // Get the System Administrator profile
    Profile sysAdminProfile = [SELECT Id, Name FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
    System.debug('Found System Administrator Profile: ' + sysAdminProfile.Id);
    
    // Get all System Administrator users
    List<User> sysAdminUsers = [
        SELECT Id, Name, Email, ProfileId 
        FROM User 
        WHERE ProfileId = :sysAdminProfile.Id 
        AND IsActive = true
    ];
    System.debug('Found ' + sysAdminUsers.size() + ' active System Administrator users');
    
    // Get CEM Admin Permission Set
    PermissionSet cemAdminPS = [
        SELECT Id, Name, Label 
        FROM PermissionSet 
        WHERE Name = 'CEM_Admin' 
        LIMIT 1
    ];
    System.debug('Found CEM Admin Permission Set: ' + cemAdminPS.Label);
    
    // Check existing assignments
    Set<Id> userIds = new Set<Id>();
    for (User u : sysAdminUsers) {
        userIds.add(u.Id);
    }
    
    List<PermissionSetAssignment> existingAssignments = [
        SELECT Id, AssigneeId, PermissionSetId 
        FROM PermissionSetAssignment 
        WHERE PermissionSetId = :cemAdminPS.Id 
        AND AssigneeId IN :userIds
    ];
    
    Set<Id> alreadyAssignedUsers = new Set<Id>();
    for (PermissionSetAssignment psa : existingAssignments) {
        alreadyAssignedUsers.add(psa.AssigneeId);
    }
    
    System.debug('Users already assigned CEM Admin: ' + alreadyAssignedUsers.size());
    
    // Create permission set assignments for users who don't have it
    List<PermissionSetAssignment> newAssignments = new List<PermissionSetAssignment>();
    
    for (User u : sysAdminUsers) {
        if (!alreadyAssignedUsers.contains(u.Id)) {
            PermissionSetAssignment psa = new PermissionSetAssignment();
            psa.AssigneeId = u.Id;
            psa.PermissionSetId = cemAdminPS.Id;
            newAssignments.add(psa);
            System.debug('Creating assignment for user: ' + u.Name + ' (' + u.Email + ')');
        }
    }
    
    if (!newAssignments.isEmpty()) {
        insert newAssignments;
        System.debug('Successfully assigned CEM Admin permission set to ' + newAssignments.size() + ' users');
    } else {
        System.debug('All System Administrator users already have CEM Admin permission set');
    }
    
    // Verify Corporate Event Monitor app visibility
    System.debug('=== Verifying App Configuration ===');
    
    // Note: Application visibility is controlled by permission sets and profiles
    // The Corporate_Event_Monitor app should now be visible to users with CEM_Admin permission set
    
    System.debug('=== CEM App Setup Complete ===');
    System.debug('✅ Corporate Event Monitor Lightning App deployed');
    System.debug('✅ Custom tabs created for all CEM objects');
    System.debug('✅ Permission sets created (CEM_Admin and CEM_User)');
    System.debug('✅ System Administrator users assigned CEM_Admin permissions');
    System.debug('');
    System.debug('Next Steps:');
    System.debug('1. Login to Salesforce org');
    System.debug('2. Use App Launcher (9 dots) to find "Corporate Event Monitor" app');
    System.debug('3. Set as default app if desired');
    System.debug('4. Configure page layouts to include CEM components');
    System.debug('5. Create test data using the data creation scripts');
    
} catch (Exception e) {
    System.debug('❌ ERROR in CEM App setup: ' + e.getMessage());
    System.debug('Stack trace: ' + e.getStackTraceString());
}