 # Session 2 - 2026-12-23 - The Dormancy Case object

## What I built

The Dormancy Case custom object (Dormancy_Case__c): the case file the ladder
keeps on one dormant user, from detection to deactivation. Auto Number name,
format DC-{0000} starting at 1, so the first case is DC-0001. Allow Reports
and Allow Search on, status Deployed.

20 custom fields:
- Four lookups to User: Dormant User, Actor, Audience, Last Transfer By.
  Each lookup to the same parent object needs its OWN Child Relationship
  Name, because that name labels the related list on the User record:
  Dormancy_Cases, Dormancy_Cases_As_Actor, Dormancy_Cases_As_Audience,
  Dormancy_Cases_Last_Transfer.
- Two picklists: Stage (Detected, Warned, Escalated, Frozen, Deactivated,
  Returned, Exempt) and Status (Open, Closed - Returned, Closed -
  Deactivated, Closed - Exempt).
- Ladder dates: Last Login Date (Date/Time), Warning Sent Date, Escalation
  Sent Date, Freeze Date, Deactivation Date (all Date).
- Days Inactive At Detection (Number 18,0).
- Five counters (Number 18,0): Open Cases Count, Accounts Count, Open
  Opportunities Count, Contacts Count, Open Tasks Count. Tasks are a count
  only - the actor email never lists individual Tasks.
- Reassignment Log (Long Text Area, 4000): the audit trail. The transfer
  Flow appends a line; it never overwrites earlier lines.
- Last Transfer Date (Date/Time) and Backstop Applied (Checkbox).

Page layout: Information section on top (Dormant User | Actor, Audience |
Stage, Status | Days Inactive, Last Login Date), then Records Still
Assigned (the five counters), Ladder History (the four ladder dates in
time order), Transfer section (Last Transfer By | Last Transfer Date,
Backstop Applied), and the Reassignment Log full-width in its own
1-column Log section at the bottom. Every 2-column section uses
Left-to-Right tab order so tabbing follows the reading order - in Ladder
History that keeps the dates in chronological sequence.

A custom tab so the object is reachable from the App Launcher.

Test record DC-0001 created by hand (Dormant User = me, Stage = Detected,
Status = Open) - the layout renders exactly as designed.

## Required on a lookup - the two-layer fix

A Lookup field has no Required checkbox in the wizard. I enforced
"Dormant User is required" two ways:
1. On the page layout (wrench on the field -> Required) - covers the
   screens.
2. Validation rule Dormant_User_Required, formula
   ISBLANK(Dormant_User__c), message "A Dormancy Case must name the
   dormant user." - covers Flow and API too.
Lesson: layout-required is a UI promise; a validation rule is the actual
enforcement. Use both when the field truly matters.

## Mistakes and quirks, in full

1. Starting Number got the display format pasted into it. The Auto Number
   Display Format and Starting Number fields sit next to each other, and
   I pasted DC-{0000} into both. Kit caught it from my screenshot before
   I saved. Why it happened: same clipboard content, two adjacent fields,
   moving fast. Fix: it should be 1. Lesson: on any save dialog, re-read
   every field before clicking Save - the cheap check is before the
   click, not after.

2. The Stage picklist never got created in batch 1. I built Status but
   skipped Stage. Kit's count check (9 of 10) caught it from the field
   list screenshot. Why we thought we were fine: the fields all looked
   right one by one. Why that was wrong: one-by-one checks cannot see an
   absence - only a count can. Fix: created Stage after the fact, same
   spec. Lesson (same as Session 1's 14-of-15): close every batch with a
   count check.

3. My scratch Word doc got the field spec pasted into it twice. The
   second copy started over at Dormant User and looked like extra
   fields. Fix: deleted the duplicate copy. Lesson: a doubled spec
   causes doubled work - Salesforce would have rejected the duplicates
   as already existing and wasted the clicks.

4. App Launcher said "No results" for Dormancy Cases after I had
   already created the tab all the way through. Why I thought something
   was broken: the tab existed, so search should find it. Why that was
   wrong: App Launcher search indexing lags behind brand-new tabs; the
   tab was fine. Fix: refresh, and use View All - the item was there.
   Lesson: "no results" right after creating something usually means
   indexing, not failure. Check the Tabs list in Setup before assuming
   the work did not save.

## State at end of session

Step 2 complete: object, 20 fields, layout, tab, validation rule, and
test record DC-0001 all verified from screenshots. Next: retrieve
everything into the VS Code project and push the first commit, then
Step 3 - the Dormancy Contact override field on User and the
Exempt from Dormancy permission.
