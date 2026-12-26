# Session 7 - 2026-12-26 - Batch 3A Part 1: Stage Loop, Warn Branch, and the Three-Day Send-Proof Saga

Covers 2026-12-24 afternoon through 2026-12-26 late morning: the system-user
exclusion fix, the Batch 3A Part 1 build (stage loop + warn), and the long
hunt for why a flow that flipped its test case perfectly would not produce
an email. Ends with Part 1 proven end to end on a real scheduled run.

## What got built and verified

- Exclusion fix A (2026-12-24 evening, my pick from the Batch 3 start
  sheet): Exempt_Profiles__c (Long Text) on Dormancy_Rule__mdt, Default =
  "Analytics Cloud Integration User, Analytics Cloud Security User"; Get
  Candidate Users gained User Type Equals Standard (logic became
  1 AND 5 AND 6 AND (2 OR (3 AND 4))); Get Candidate Profile +
  Is_Exempt_Profile formula (delimiter CONTAINS, spaces stripped) +
  Skip Exempt Profile outcome. Both prongs are needed: Integration User
  and Security User ARE UserType Standard, while Automated Process,
  Platform Integration User, and Data.com Clean have blank profiles.
  Retest at Warning Days 0 opened no new cases. Restored 45, retrieved,
  committed f991c13, pushed.
- Batch 3A Part 1 (built 2026-12-25, on Loop Candidate Users' After Last
  path): Get Stage Cases (Status = Open, ALL records) -> Loop Stage Cases
  -> Get Stage User -> Days_Inactive_Live formula -> Decision "Stage
  Branch", outcome Warn Due (Stage = Detected AND Days_Inactive_Live >=
  Warning Days, condition logic 1 AND 2) -> Send Warning Email ->
  Update Case Warned (Stage = Warned, Warning Sent Date = CurrentDate).
- Part 1 PROVEN 2026-12-26 10:45 a.m. CST: the Ladder-10 run (8:45 a.m.
  Pacific, job row verified in advance) flipped DC-0008 to
  Warned | 2026-12-26 AND delivered the warning email to
  daniel.cadwell+seeddormant@proton.me with correct live merges (last
  activity December 23, 2026; 3 days inactive; 15 days to escalation).
  Sender renders through the substitute domain with the org-wide
  address's display name.
- Restore (2026-12-26): Warning_Days back to 45, read back by query and
  verified; V11 carries the production schedule, daily 2:00 a.m. Pacific
  from Dec 27. Job-row verification and retrieve/commit/push close the
  session.

## Mistakes and deviations - full entries

1. THE UNSAVED CANVAS (2026-12-24 night). Part 1 was first built up to the
   Stage Branch Decision and left unsaved; when the session ended, the
   work was gone (the flow's last save was Dec 24, 4:42 p.m.). Why we
   thought it was fine: Flow Builder feels like a document editor and we
   assumed the canvas persisted. Why it wasn't: unsaved Flow Builder work
   dies with the session. Fix: house rule - save the skeleton first, then
   save after every element batch.

2. TEMPLATE SEND DESIGN (2026-12-25 afternoon). The Send Email action was
   first bound to the Dormancy User Warning Classic template with
   Recipient Addresses + Recipient ID + Related Record ID. Debug faulted
   "Recipient ID is required when using templates"; the composed variant
   faulted "WhatId is not available for sending emails to UserIds." Why
   we thought it was right: template + recipient is the standard email
   pattern. Why it wasn't: in this org's Send Email action, template mode
   forces a Recipient ID, and a User Recipient ID forbids WhatId - a dead
   end for mail addressed to a User. Fix (my call): compose the email in
   the Flow - Last_Activity_Date formula (LastLoginDate, falling back to
   the user's CreatedDate) + Warning_Email_Body text template; Recipient
   ID and Related Record ID left empty. The Classic templates remain the
   wording reference for every ladder send.

3. DEBUG IS NOT A SEND TEST (2026-12-25). A green debug run flipped
   DC-0008 and was initially read as progress on delivery; the Email Log
   for the window showed 0 lines. Flow Debug never sends email. Fix:
   sends are proven only by real scheduled runs, witnessed by the Email
   Log or the mailbox - never by debug.

4. CLI NULL (2026-12-25). `sf data update record -v
   "Warning_Sent_Date__c=null"` sent the literal string "null" and failed
   on the date field. Fix: anonymous Apex reset script
   (scripts\apex\reset-dc0008.apex) that fetches DC-0008 by Name, sets
   Stage = Detected and Warning_Sent_Date__c = null, and updates.

5. VERSION DRIFT, TWICE (2026-12-25). The compose conversion was first
   made in a different version lineage than the one later activated, and
   resources live per version - V6 had no Text Templates section at all,
   so both resources were rebuilt in the active lineage. Separately, a
   schedule edit shown in the editor panel (3:30 p.m.) never made it into
   the activated version (registered 2:30 p.m.). Lesson: verify the
   version you activate is the version you inspected, and reopen elements
   after saving, in the same lineage.

6. ACTIVATION WITHOUT A JOB ROW (2026-12-25). One Activate click never
   landed at all: no Scheduled Jobs row, nothing fired. Lesson, now the
   standing rule: activation is proven by the Scheduled Jobs row
   (Submitted / Started / Next Scheduled Run), never by the editor.

7. THE PARKED WARNING (the root-cause miss, 2026-12-25). Flow Builder's
   save warning - "the Automated Process User has no email address; this
   flow can't send emails for actions or errors" - was read as covering
   only fault notifications and set aside. It governed the Send Email
   action too. Two real runs flipped DC-0008 to Warned and generated no
   email at all (Email Log 0 lines both times): a schedule-triggered flow
   runs as the Automated Process User, and with no sender identity the
   Send Email action completes silently and produces nothing. Lesson:
   never park a validator warning that names the exact capability under
   test.

8. RESET AFTER THE SLOT (2026-12-25 evening). The V8 run at 6:30 p.m.
   Pacific completed cleanly but skipped DC-0008 - my reset landed after
   the slot, while the case was still Warned from the earlier run, so
   Warn Due correctly ignored it. Lesson: arm the test record BEFORE the
   slot; a late reset silently invalidates the test.

9. THE DEFAULT WORKFLOW USER THAT NEVER BOUND (2026-12-25, discovered
   2026-12-26). On Dec 25 we set Process Automation Settings -> Default
   Workflow User by typing "Daniel Cadwell" into the lookup field and
   took the edit screen as proof. The typed text never became a lookup
   selection; the field actually held OrgFarm EPIC (the Automated Process
   User) the whole time, so the Dec 26 6:30 a.m. run executed exactly
   like the runs before it - case flipped, Email Log 0 lines. Why we
   thought it was right: the name was visibly in the box. Why it wasn't:
   edit-mode text is not org state. Fix: pick the user from the lookup
   results, Save, then REOPEN the page - the reopened page is the
   receipt. (Kit also owns accepting the first screenshot as proof; the
   receipts discipline below exists because of this entry.)

10. TOOLING API CMDT QUIRK (2026-12-26). The Warning_Days read-back with
    --use-tooling-api failed ("No such column 'Warning_Days__c' on entity
    'Dormancy_Rule__mdt'"). The plain API query reads CMDT values fine.
    Minor, recorded so nobody burns ten minutes on it again.

## The control experiment (2026-12-26, Daniel's design)

Before changing anything else, we sent a control email from Outlook to
daniel.cadwell+seeddormant@proton.me. It arrived in Proton within
minutes, clearing the recipient address and Proton completely and
isolating the fault to Salesforce-side sending. One well-aimed test cut
the suspect list in half.

## The cure (2026-12-26)

Two settings, both verified on reopened pages before the passing run:
(1) Default Workflow User = Daniel Cadwell, picked from the lookup;
(2) a new Organization-Wide Address - daniel.cadwell+useitorloseit@
proton.me, status Verified, All Profiles, Purpose "User Selection and
Default No-Reply" - set as the Automated Process User Email Address in
Process Automation Settings. Which of the two was strictly necessary is
untested; the product install checklist will require both.

## Known wart

The delivered warning body showed raw <p> and <br> tags as literal text:
Warning_Email_Body is a Plain Text-view text template, so its markup does
not render. Fix before Part 2's sends reuse the pattern: switch the body
resource to Rich Text view and verify on Part 2's first test send.
("Hello seed" in the greeting is Seed Dormant's FirstName as created -
cosmetic.)

## Receipts discipline (standing rules from this session)

Before waiting on any scheduled proof run, collect, in order: the version
number; the Active header on that version, saved after the last edit; the
Scheduled Jobs row showing the intended next run; a query showing the
seed record armed. Every claim gets its own witness - a flipped record
proves the branch and the update, nothing about delivery. Debugging fixes
are labeled hypotheses, and one variable changes at a time where the
situation allows it.

## Next

Batch 3A Part 2 (escalate): Escalate Due outcome on Stage Branch, record
counts and lists, Actor Action / Final Notice / Audience Awareness sends
(all composed), case stamped Escalated. Test with Manager_Notice_Days
scratched to 0 against DC-0008 from Warned.
