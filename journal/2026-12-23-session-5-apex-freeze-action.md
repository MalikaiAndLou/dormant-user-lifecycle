# Session 5 - 2026-12-23 - The Apex freeze action

## What I built

DormancyFreezeAction: an invocable Apex action that freezes a user by
setting UserLogin.IsFrozen = true. It exists because Flow cannot
update the UserLogin object - this one step of the ladder cannot be
declarative. It takes a list of user Ids (Flow batches calls), returns
one Result per request (success + a message for the case audit
trail), treats "already frozen" as success, and returns success=false
instead of throwing when a user has no UserLogin row.
DormancyFreezeActionTest covers all three behaviors. Deployed to the
org with RunSpecifiedTests: 3 of 3 passing.

## Mistakes and lessons

1. The action code first landed in the wrong file. I pasted block 1
   into DormancyFreezeActionTest.cls, so the filename and the class
   name inside it disagreed - Apex requires them to match. Caught
   from a screenshot before any deploy. Also settled here: every
   Apex class is a PAIR of files, Name.cls (the code) and
   Name.cls-meta.xml (a receipt: API version + status). Code never
   goes in the meta file. Fix: pasted the test code into the test
   file, created the action class properly, verified four files in
   the classes folder.

2. This version of the VS Code extension inserts a step the
   instructions did not name: after the class name it asks for a
   template type. DefaultApexClass is the right pick - the template
   only seeds a stub that gets replaced wholesale anyway.

3. THE BIG ONE - two failed deploys, one wrong hypothesis.
   Both freeze tests failed with: System.DmlException: "Operation
   failed due to fields being inaccessible on Sobject UserLogin" at
   the update line. First hypothesis: the class was 'with sharing'
   and sharing enforcement was blocking UserLogin. Changed to
   'without sharing' and redeployed - failed IDENTICALLY (the error
   moved from line 80 to line 85 because of the added comment,
   which proved the new code had actually run). Second hypothesis:
   the problem was updating the QUERIED UserLogin record, which
   carries UserId - a field that cannot be updated - and that
   poisoned the DML. Fix: update a fresh record carrying only the
   two fields that may change:
       toUpdate.add(new UserLogin(Id = ul.Id, IsFrozen = true));
   Result: 3 of 3 passing. Then the class was put BACK to
   'with sharing' and re-verified 3 of 3, because the first
   comment - now known to state a false cause - could not ship.
   Lessons: change one variable at a time and let the tests
   arbitrate; a comment that states a cause is a claim, and claims
   get verified before they ship; a moved line number in a stack
   trace is evidence the new code ran.

4. Indentation after a paste. The pasted block landed one level
   too shallow, closing brace included. The rule that settles
   every argument: a closing brace lines up under the first
   character of the statement that opened its block, and block
   content sits one level deeper than its braces. Mechanics:
   select the lines, Tab to shift; and typing a fresh } lets
   VS Code snap it to the matching level on its own.

## State at end of session

Step 5 complete. The spec's "freeze a throwaway user and watch
IsFrozen flip" check is covered by the test itself - it creates a
real user and asserts IsFrozen = true after the action runs. A
live freeze will happen again with the seed users in a later step.
Next: Step 6 - the Dormancy Daily Ladder scheduled Flow.