/**
 * DormancyDeactivateAction
 * ------------------------
 * Flow action: "Deactivate User (Dormancy)".
 *
 * WHY THIS CLASS EXISTS
 * The Dormancy Daily Ladder's deactivation path first moves the dormant
 * user's records (Cases, Accounts, Opportunities, Contacts, Tasks) to a
 * backstop owner, and only then switches the user off. A plain Flow
 * "Update Records" element on the User object cannot do that job: User
 * is a SETUP object, and Salesforce forbids updating a setup object and
 * a non-setup object in the same transaction (MIXED_DML_OPERATION).
 * The Batch 7 debug proof on 2026-12-31 faulted on exactly that.
 *
 * HOW IT WORKS
 * The @InvocableMethod below does no DML itself. It hands the user Ids
 * to a @future method. A future method always runs in its OWN
 * transaction, after the flow's transaction commits, so the User update
 * never shares a transaction with the record transfers. The flow
 * continues immediately (case close, report emails); the user flips to
 * inactive a few seconds later.
 *
 * WHAT THE FLOW CANNOT SEE
 * Because the update is asynchronous, the flow gets no success/failure
 * result back. If the future update ever failed (for example, trying to
 * deactivate the org's last active admin), the case would still close
 * as Deactivated. The guard inside the future method (only touch users
 * who are still active) keeps repeat calls harmless.
 */
public with sharing class DormancyDeactivateAction {

    /**
     * The entry point Flow Builder calls.
     * Flow sets ONE user Id per interview (the dormant user on the case
     * currently in the stage loop); the List shape is what invocable
     * methods require, and it also lets the action bulkify if a future
     * version of the flow ever passes several Ids at once.
     */
    @InvocableMethod(
        label = 'Deactivate User (Dormancy)'
        description = 'Deactivates the given user (IsActive = false) in a separate @future transaction, so the calling flow does not hit MIXED_DML_OPERATION after updating Cases, Accounts and other non-setup objects.'
        category = 'Dormancy'
    )
    public static void deactivateUsers(List<Id> userIds) {
        // Nothing to do for an empty call - return quietly rather than
        // enqueueing a future job with no work in it.
        if (userIds == null || userIds.isEmpty()) {
            return;
        }

        // De-duplicate: deactivating the same user twice in one call
        // would be wasted work. A Set also protects the future method
        // from duplicate Ids in its update list.
        Set<Id> uniqueIds = new Set<Id>(userIds);
        uniqueIds.remove(null); // a blank Id has no user to deactivate

        if (!uniqueIds.isEmpty()) {
            deactivateAsync(new List<Id>(uniqueIds));
        }
    }

    /**
     * The actual deactivation, in its own transaction.
     * @future methods accept only primitive types and lists of
     * primitives, which is why this takes List<Id> and not SObjects.
     */
    @future
    public static void deactivateAsync(List<Id> userIds) {
        // Re-query instead of trusting the caller: we only want users
        // who are STILL active. Anyone already inactive is skipped, so
        // a repeated call is a harmless no-op instead of an error.
        List<User> usersToDeactivate = new List<User>();
        for (User u : [SELECT Id, IsActive FROM User WHERE Id IN :userIds]) {
            if (u.IsActive) {
                u.IsActive = false;
                usersToDeactivate.add(u);
            }
        }

        // One DML statement for the whole list (bulkified), and only
        // when there is something to update.
        if (!usersToDeactivate.isEmpty()) {
            update usersToDeactivate;
        }
    }
}