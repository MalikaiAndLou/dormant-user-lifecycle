/**
 * DormancyFreezeActionTest
 * Tests for the dormancy freeze invocable action:
 * a normal user gets frozen, and a user Id with no
 * UserLogin row comes back as a clean failure, not an error.
 */
@IsTest
private class DormancyFreezeActionTest {

    // Builds a standard user who can actually log in,
    // so Salesforce creates a UserLogin row for them.
    private static User makeUser(String suffix) {
        Profile p = [
            SELECT Id FROM Profile
            WHERE Name = 'Standard User'
            LIMIT 1
        ];
        User u = new User(
            FirstName = 'Dormant',
            LastName = 'Test ' + suffix,
            Alias = ('dt' + suffix).left(8),
            Email = 'dormant.test.' + suffix + '@example.com',
            Username = 'dormant.test.' + suffix + '@example.com.dormancydemo',
            ProfileId = p.Id,
            TimeZoneSidKey = 'America/Chicago',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US'
        );
        insert u;
        return u;
    }

    @IsTest
    static void freezeFreezesTheUser() {
        User u = makeUser('one');

        DormancyFreezeAction.Request req = new DormancyFreezeAction.Request();
        req.userId = u.Id;

        Test.startTest();
        List<DormancyFreezeAction.Result> results =
            DormancyFreezeAction.freezeUsers(
                new List<DormancyFreezeAction.Request>{ req });
        Test.stopTest();

        // The action reports success...
        System.assertEquals(1, results.size(), 'One result expected.');
        System.assertEquals(true, results[0].success,
            'Freeze should report success.');

        // ...and the UserLogin row really is frozen.
        UserLogin ul = [
            SELECT IsFrozen FROM UserLogin
            WHERE UserId = :u.Id
            LIMIT 1
        ];
        System.assertEquals(true, ul.IsFrozen,
            'UserLogin.IsFrozen should be true after the action runs.');
    }

    @IsTest
    static void freezeIsIdempotent() {
        User u = makeUser('two');

        DormancyFreezeAction.Request req = new DormancyFreezeAction.Request();
        req.userId = u.Id;

        Test.startTest();
        // Freeze twice: the second call must not error.
        DormancyFreezeAction.freezeUsers(
            new List<DormancyFreezeAction.Request>{ req });
        List<DormancyFreezeAction.Result> second =
            DormancyFreezeAction.freezeUsers(
                new List<DormancyFreezeAction.Request>{ req });
        Test.stopTest();

        System.assertEquals(true, second[0].success,
            'Freezing an already-frozen user should still succeed.');
    }

    @IsTest
    static void freezeHandlesUnknownUser() {
        // A valid-looking Id that belongs to no user:
        // the action must return success=false, not throw.
        DormancyFreezeAction.Request req = new DormancyFreezeAction.Request();
        req.userId = '005000000000000AAA';

        Test.startTest();
        List<DormancyFreezeAction.Result> results =
            DormancyFreezeAction.freezeUsers(
                new List<DormancyFreezeAction.Request>{ req });
        Test.stopTest();

        System.assertEquals(false, results[0].success,
            'Unknown user should come back as a clean failure.');
    }
}