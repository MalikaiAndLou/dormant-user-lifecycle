//
//  delete-system-cases.apex
//  One-off cleanup after the Step 6 Batch 2 scratch test (2026-12-24).
//
//  WHAT: Deletes the six Dormancy Cases the detection test opened for
//        org system users (DC-0002 through DC-0007).
//  WHY:  Those users (Integration User, Automated Process, etc.) are
//        plumbing, not people. Leaving their cases Open would let
//        Batch 3 stage advancement eventually try to FREEZE the
//        Automated Process user — the user that runs scheduled
//        flows — and break the org's automation.
//  KEPT: DC-0008 (Seed Dormant) stays as the Batch 3 test subject,
//        and DC-0001 is already closed.
//  NOTE: API deletes go to the Recycle Bin — recoverable for 15 days.
//
List<Dormancy_Case__c> casesToDelete = [
    SELECT Id, Name
    FROM Dormancy_Case__c
    WHERE Name IN ('DC-0002', 'DC-0003', 'DC-0004', 'DC-0005', 'DC-0006', 'DC-0007')
];
System.debug('Deleting ' + casesToDelete.size() + ' cases: ' + casesToDelete);
delete casesToDelete;
