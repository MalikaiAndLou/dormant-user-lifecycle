/**
 * @description       : 
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             : 
 * @last modified on  : 12-31-2026
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/

/**
 * DormancyDeactivateActionTest
 * ----------------------------
 * Tests for DormancyDeactivateAction.
 *
 * The behaviour that matters: a user handed to the action ends up
 * IsActive = false once the @future job runs, and an empty call is a
 * quiet no-op. Because the deactivation happens in a future method,
 * each test wraps the call in Test.startTest()/Test.stopTest() -
 * stopTest() is what forces queued future jobs to execute inside a
 * test, so the assertions afterwards see the finished state.
 */
@IsTest
private class DormancyDeactivateActionTest {

    /**
     * Builds one active test user. User is a setup object, and this
     * test class performs no non-setup DML, so creating the user here
     * cannot trip the mixed-DML rule the action exists to avoid.
     */
    private static User makeActiveUser() {
        Profile standardProfile = [
            SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1
        ];

        // The username must be unique across ALL of Salesforce, so it
        // carries the org Id and a timestamp.
        String uniqueSuffix =
            UserInfo.getOrganizationId() + '-' + System.currentTimeMillis();

        User testUser = new User(
            FirstName = 'Dormancy',
            LastName = 'Deactivate Test',
            Alias = 'dtest',
            Email = 'dormancy.deactivate.test@example.com',
            Username = 'dormancy.deactivate.test.' + uniqueSuffix + '@example.com',
            ProfileId = standardProfile.Id,
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            TimeZoneSidKey = 'America/Chicago',
            IsActive = true
        );
        insert testUser;
        return testUser;
    }

    @IsTest
    static void deactivatesAnActiveUser() {
        User testUser = makeActiveUser();

        Test.startTest();
        DormancyDeactivateAction.deactivateUsers(new List<Id>{ testUser.Id });
        Test.stopTest(); // the @future job runs here

        User after = [SELECT IsActive FROM User WHERE Id = :testUser.Id];
        System.assertEquals(false, after.IsActive,
            'The action should have deactivated the user.');
    }

    @IsTest
    static void emptyCallIsAQuietNoOp() {
        Test.startTest();
        // Neither call may throw; there is simply nothing to enqueue.
        DormancyDeactivateAction.deactivateUsers(new List<Id>());
        DormancyDeactivateAction.deactivateUsers(null);
        Test.stopTest();

        // Reaching this line at all is the point - but state it
        // explicitly so the test documents its own intent.
        System.assert(true, 'Empty and null calls should complete without an exception.');
    }

    @IsTest
    static void alreadyInactiveUserIsLeftAlone() {
        User testUser = makeActiveUser();

        // Deactivate the user directly, BEFORE the action is involved,
        // so the action receives someone who is already inactive.
        // This setup rides as plain DML up here because Salesforce
        // allows only ONE Test.startTest() per test method - a first
        // start/stop pair for the setup would leave none for the call
        // under test (FinalException: "Testing already started").
        update new User(Id = testUser.Id, IsActive = false);

        Test.startTest();
        DormancyDeactivateAction.deactivateUsers(new List<Id>{ testUser.Id });
        Test.stopTest();

        User after = [SELECT IsActive FROM User WHERE Id = :testUser.Id];
        System.assertEquals(false, after.IsActive,
            'An already-inactive user should stay inactive, without an error.');
    }
}