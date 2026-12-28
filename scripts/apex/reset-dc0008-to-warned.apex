// ============================================================
// reset-dc0008-to-warned.apex
// Purpose: put Dormancy Case DC-0008 back to its pre-escalation
//          state so the Part 2 escalate path can be proof-run a
//          second time, now that Seed Dormant owns real records
//          (proof run #1 passed with all counts at 0).
// Run:     sf apex run --target-org useItOrLoseIt --file scripts/apex/reset-dc0008-to-warned.apex
// What it changes:  Stage back to Warned, Escalation Sent Date
//          cleared, all five stamped counts cleared.
// What it deliberately does NOT change: Warning Sent Date stays
//          at 2026-12-26, because the warning email really was
//          sent that day - the reset must not rewrite history.
// Note:    nulls are set here in Apex on purpose. The sf CLI
//          data update command sends the literal text null as a
//          string instead of clearing the field.
// ============================================================

// --- Find DC-0008 ---------------------------------------------
// Query by Name (the auto-number the team actually reads) rather
// than hard-coding the record Id.
List<Dormancy_Case__c> cases = [SELECT Id, Name, Stage__c FROM Dormancy_Case__c WHERE Name = 'DC-0008' LIMIT 1];
if (cases.isEmpty()) {
    System.debug('ABORT: no Dormancy Case named DC-0008 found. Nothing was changed.');
    return;
}
Dormancy_Case__c dc = cases[0];
System.debug('Resetting ' + dc.Name + ' (' + dc.Id + ') from Stage = ' + dc.Stage__c);

// --- Reset the escalation stamp --------------------------------
// Stage goes back to Warned so the flow's Escalate Due outcome
// (Stage = Warned AND Days Inactive >= Manager Notice Days) can
// match again on the re-run.
dc.Stage__c = 'Warned';
dc.Escalation_Sent_Date__c = null;

// --- Clear the five counts stamped by proof run #1 -------------
// They were all 0 in run #1; clearing them means run #2's stamps
// can only have come from run #2.
dc.Open_Cases_Count__c = null;
dc.Accounts_Count__c = null;
dc.Open_Opportunities_Count__c = null;
dc.Contacts_Count__c = null;
dc.Open_Tasks_Count__c = null;

update dc;

// --- Read-back witness ------------------------------------------
// Query the record fresh and print the fields the proof run
// will be judged on.
Dormancy_Case__c after = [SELECT Name, Stage__c, Escalation_Sent_Date__c, Open_Cases_Count__c, Accounts_Count__c, Open_Opportunities_Count__c, Contacts_Count__c, Open_Tasks_Count__c FROM Dormancy_Case__c WHERE Id = :dc.Id];
System.debug('AFTER RESET: Stage = ' + after.Stage__c
    + ', Escalation Sent Date = ' + after.Escalation_Sent_Date__c
    + ', Cases = ' + after.Open_Cases_Count__c
    + ', Accounts = ' + after.Accounts_Count__c
    + ', Opps = ' + after.Open_Opportunities_Count__c
    + ', Contacts = ' + after.Contacts_Count__c
    + ', Tasks = ' + after.Open_Tasks_Count__c);
