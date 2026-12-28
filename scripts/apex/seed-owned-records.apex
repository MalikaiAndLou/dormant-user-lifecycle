// ============================================================
// seed-owned-records.apex
// Purpose: give the Seed Dormant user real owned records so the
//          Dormancy Daily Ladder escalate path has something to
//          count and list. Proof run #1 (2026-12-26) passed with
//          all counts at 0 because Seed Dormant owned nothing -
//          that proved the plumbing, not the payload.
// Run:     sf apex run --target-org useItOrLoseIt --file scripts/apex/seed-owned-records.apex
// Safety:  a guard below stops the script if Seed Dormant
//          already owns open Cases, so re-running it cannot
//          silently double the seed data. 
// ============================================================

// --- Find the Seed Dormant user -----------------------------
// We query by Name instead of hard-coding the Id so the script
// still works if the seed user is ever deleted and recreated.
List<User> seedUsers = [SELECT Id, Name FROM User WHERE Name = 'Seed Dormant' LIMIT 1];
if (seedUsers.isEmpty()) {
    System.debug('ABORT: no user named Seed Dormant found. Nothing was inserted.');
    return;
}
User seed = seedUsers[0];
System.debug('Seeding records for: ' + seed.Name + ' (' + seed.Id + ')');

// --- Guard against double-seeding ---------------------------
// Open Cases are the canary: if Seed Dormant already owns any,
// a previous run of this script already did the seeding.
Integer existingCases = [SELECT COUNT() FROM Case WHERE OwnerId = :seed.Id AND IsClosed = false];
if (existingCases > 0) {
    System.debug('ABORT: Seed Dormant already owns ' + existingCases + ' open Case(s). Already seeded - nothing inserted.');
    return;
}

// --- Account (inserted first: Opps and the Contact point at it)
Account acct = new Account(
    Name     = 'Seed Demo Account',
    OwnerId  = seed.Id
);
insert acct;

// --- Cases (the Salesforce Case object - not Dormancy Cases) -
// Status 'New' is a standard value and is NOT closed, which is
// what the flow's Get Owned Open Cases filter asks for.
List<Case> casesToInsert = new List<Case>{
    new Case(Subject = 'Demo case one - login help',     Status = 'New', Priority = 'Medium', OwnerId = seed.Id),
    new Case(Subject = 'Demo case two - report access',  Status = 'New', Priority = 'High',   OwnerId = seed.Id)
};
insert casesToInsert;

// --- Opportunities -------------------------------------------
// StageName 'Prospecting' is a standard open stage, so
// IsClosed = false. CloseDate is required on every Opportunity.
// The flow's Opportunity_Line formula prints Name, StageName and
// CloseDate, so both records carry all three.
List<Opportunity> oppsToInsert = new List<Opportunity>{
    new Opportunity(Name = 'Seed Demo Opp One', StageName = 'Prospecting', CloseDate = Date.today().addDays(30), Amount = 25000, AccountId = acct.Id, OwnerId = seed.Id),
    new Opportunity(Name = 'Seed Demo Opp Two', StageName = 'Prospecting', CloseDate = Date.today().addDays(45), Amount = 40000, AccountId = acct.Id, OwnerId = seed.Id)
};
insert oppsToInsert;

// --- Contact ---------------------------------------------------
Contact con = new Contact(
    FirstName = 'Demo',
    LastName  = 'Contact One',
    AccountId = acct.Id,
    OwnerId   = seed.Id
);
insert con;

// --- Tasks ------------------------------------------------------
// On Task, OwnerId IS the "Assigned To" the flow filters on.
// 'Not Started' and 'In Progress' are standard open statuses.
List<Task> tasksToInsert = new List<Task>{
    new Task(Subject = 'Demo task - follow up',  Status = 'Not Started', Priority = 'Normal', ActivityDate = Date.today().addDays(7),  OwnerId = seed.Id),
    new Task(Subject = 'Demo task - send quote', Status = 'In Progress', Priority = 'Normal', ActivityDate = Date.today().addDays(14), OwnerId = seed.Id)
};
insert tasksToInsert;

// --- Read-back witness ------------------------------------------
// Query the org for what is actually there now and print it, so
// the run log itself proves the seed landed.
System.debug('SEEDED COUNTS for Seed Dormant:');
System.debug('Open Cases:        ' + [SELECT COUNT() FROM Case WHERE OwnerId = :seed.Id AND IsClosed = false]);
System.debug('Accounts:          ' + [SELECT COUNT() FROM Account WHERE OwnerId = :seed.Id]);
System.debug('Open Opportunities:' + [SELECT COUNT() FROM Opportunity WHERE OwnerId = :seed.Id AND IsClosed = false]);
System.debug('Contacts:          ' + [SELECT COUNT() FROM Contact WHERE OwnerId = :seed.Id]);
System.debug('Open Tasks:        ' + [SELECT COUNT() FROM Task WHERE OwnerId = :seed.Id AND IsClosed = false]);
