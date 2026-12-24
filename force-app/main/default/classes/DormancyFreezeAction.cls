/**
 * DormancyFreezeAction
 * Invocable Apex action for the Dormant User Lifecycle ladder.
 * Freezes a user by setting UserLogin.IsFrozen = true.
 * Flow cannot update the UserLogin object, which is why this
 * one step of the ladder lives in Apex instead of the Flow.
 * Called by the Dormancy Daily Ladder scheduled Flow at stage 3.
 */
public with sharing class DormancyFreezeAction {

    // One request per user the Flow wants to freeze.
    public class Request {
        @InvocableVariable(required=true label='User Id'
            description='Id of the user to freeze.')
        public Id userId;
    }

    // One result per request, so the Flow can stamp the case.
    public class Result {
        @InvocableVariable(label='Success'
            description='True when the user is now frozen.')
        public Boolean success;

        @InvocableVariable(label='Message'
            description='What happened, for the case audit trail.')
        public String message;
    }

    @InvocableMethod(label='Freeze User (Dormancy)'
        description='Freezes the given user via UserLogin.IsFrozen. Returns success=false instead of throwing when the user has no UserLogin row or is already frozen.')
    public static List<Result> freezeUsers(List<Request> requests) {
        List<Result> results = new List<Result>();

        // Collect the user Ids from this batch of requests.
        Set<Id> userIds = new Set<Id>();
        for (Request req : requests) {
            if (req.userId != null) {
                userIds.add(req.userId);
            }
        }

        // UserLogin holds one row per user; IsFrozen lives there,
        // not on the User record itself.
        Map<Id, UserLogin> loginByUserId = new Map<Id, UserLogin>();
        for (UserLogin ul : [
            SELECT Id, UserId, IsFrozen
            FROM UserLogin
            WHERE UserId IN :userIds
        ]) {
            loginByUserId.put(ul.UserId, ul);
        }

        List<UserLogin> toUpdate = new List<UserLogin>();

        for (Request req : requests) {
            Result res = new Result();
            UserLogin ul = loginByUserId.get(req.userId);

            if (ul == null) {
                // No login row (should not happen for a real user) -
                // report it, do not blow up the whole batch.
                res.success = false;
                res.message = 'No UserLogin record found for this user.';
            } else if (ul.IsFrozen) {
                // Already frozen: treat as success, nothing to do.
                res.success = true;
                res.message = 'User was already frozen.';
            } else {
                // The actual freeze. Update a FRESH UserLogin
                // carrying only Id + IsFrozen. Updating the
                // queried record itself fails with "fields being
                // inaccessible on Sobject UserLogin" - the queried
                // record also carries UserId, which is not an
                // updateable field, and it poisons the update.
                toUpdate.add(new UserLogin(Id = ul.Id, IsFrozen = true));
                res.success = true;
                res.message = 'User frozen.';
            }
            results.add(res);
        }

        // One DML statement for the whole batch.
        if (!toUpdate.isEmpty()) {
            update toUpdate;
        }

        return results;
    }
}