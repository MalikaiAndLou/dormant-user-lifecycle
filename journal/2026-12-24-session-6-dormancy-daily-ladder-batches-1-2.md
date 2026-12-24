# Session 6 — Step 6, Batches 1 and 2: The Dormancy Daily Ladder learns to close cases and open them
Date: 2026-12-24 (the small hours — started the evening of Dec 23)
Project: Use It or Lose It — The Dormant User Lifecycle
Org: useItOrLoseIt (00DgK00000kwjDaUAI)

## What I built tonight

**Batch 1 — the open-case loop.** The scheduled Flow Dormancy_Daily_Ladder (daily 02:00, no entry object) opens with Get Dormancy Rule (the Custom Metadata Default record — every threshold in this app reads from that record, nothing is hard-coded) and Get Open Cases. Loop Open Cases then, for each case: Get Case User, Get Exemption Assignment, and a Decision — if the user's LastLoginDate is after the case's CreatedDate they came back, so close the case Returned / Closed - Returned; if the user holds the Dormancy_Exemptions permission set, close it Exempt / Closed - Exempt.

CHECKPOINT PASSED: DC-0001 (my hand-made test case from Step 2) closed itself as Returned on a real run, verified by SOQL. It had to be Returned and not Exempt even though I hold the exemption myself — the Returned outcome is evaluated first, and my login was genuinely after the case was created. Order of outcomes is logic, not decoration.

**Batch 2 — candidate detection.** After the first loop finishes (on its After Last path — see Mistake 9, the expensive one), Get Candidate Users pulls active Users who are not System Administrators and who are either past the warning cutoff on LastLoginDate, or have never logged in and are past the cutoff on CreatedDate. Custom condition logic: 1 AND 5 AND (2 OR (3 AND 4)). Loop Candidate Users then runs three guards per candidate — Get Candidate Exemption (skip if they hold the permission set), Get Candidate Login (skip if already frozen), Get Existing Open Case (skip if a case is already open) — and on the Decision's Default path creates the case: Actor_Id formula (Dormancy Contact override if filled, else ManagerId), Days_Inactive formula (today minus LastLoginDate, or CreatedDate when null), Get Actor User so Audience can be set to the actor's ManagerId, Stage = Detected, Status = Open.

CHECKPOINT PASSED: with Warning_Days scratched to 0, one run opened seven cases — DC-0002 through DC-0008. DC-0008 is Seed Dormant, a user I created tonight who has never logged in: Detected / Open, Days Inactive 1 (never-logged-in users clock from CreatedDate, exactly as designed). The other six were org system users (see Mistake 10); I approved deleting DC-0002 through DC-0007 with a commented anonymous Apex script (scripts\apex\delete-system-cases.apex), so DC-0008 stands alone as the Batch 3 test subject. Deleted records sit in the Recycle Bin for 15 days.

## The mistakes — all of them, in full

### Mistake 1: I hunted for resources in the Field picker
What happened: Building the Get filters, I kept searching a long field list for things like "Developer Name" and "Loop" and finding nothing.
Why I thought my approach was right: The list in front of me was full of fields, so it looked like the place where everything lives.
Why it wasn't: There are two pickers. The Field picker lists the target object's fields. Flow resources — loop items, Get results, formulas — live in the Value picker. Related: the Custom Metadata filter couldn't use DeveloperName because the picker doesn't offer it; the record's Label ("Default") is what you filter on.
The fix: Pick the field from the Field list, the resource from the Value list, and when a field isn't offered, filter on the one that is (Label).

### Mistake 2: I bound a whole record where a field belonged
What happened: Save errors saying "Loop_Open_Cases can't be a SObject" on both Batch 1 Gets — and the same error again in Batch 2 on the Create, where Audience got bound to the Get Actor User record instead of its Manager ID field.
Why I thought my approach was right: The pill on screen read "...> Dormant User" / "...> Manager ID" — it displayed the field path, so it looked correct.
Why it wasn't: Clicking a lookup field's drill-in arrow binds the entire SObject record; the pill's label still shows the path you navigated. The display is not the stored reference.
The fix: Click the field row itself — the row with the Aₐ icon for the Id value — never the arrow that drills into the related record. This trap has now caught me three times; the tell is the "can't be a SObject" wording at save.

### Mistake 3: My Decision sat outside the loop, and one Update landed on the wrong path
What happened: The "User Back Or Exempt" Decision was first placed after Loop Open Cases, where it runs once and cannot see the loop's current item. Separately, Close Case As Exempt first landed on the Default Outcome path — which would have closed every ordinary case as Exempt.
Why I thought my approach was right: On the canvas the Decision looked like the next step after the loop, and an element sitting under a Decision looks like it belongs to whichever outcome is nearest.
Why it wasn't: A Decision that needs per-record data must live inside the loop body. And an element's outcome is the label on its own path tab, not its visual neighbors.
The fix: Deleted and re-added the Decision inside the loop. For the stray Update, used Copy Element to place it on the Exempt path, then renamed the copy properly. Read the path labels, not the geometry.

### Mistake 4: "Was Set" with no value silently means the opposite of what you want
What happened: The Exempt outcome's condition (Permission Set ID Was Set) was saved with a null value. The platform warning said the value "was changed to Was set false" — the outcome would have fired for users who do NOT hold the assignment.
Why I thought my approach was right: "Was Set" reads like a complete test by itself — the field either was set or it wasn't.
Why it wasn't: In this builder the operator takes a boolean, and an empty boolean does not default to true — it defaults to the test being false.
The fix: Set the Was Set value to True explicitly. The warning cleared. (Remember this one — it comes back as Mistake 11.)

### Mistake 5: A perfect debug trace that changed nothing
What happened: The Batch 1 debug run traced flawlessly — Returned outcome executed — but DC-0001 stayed Open.
Why I thought my approach was right: The trace showed the Update running, so I read it as the case being updated.
Why it wasn't: The debug ran with "Run automation in rollback mode" on. Rollback mode rehearses the whole interview and then undoes it. A trace proves the logic; it does not prove a commit.
The fix: For a run whose effects you need to keep, uncheck rollback mode. Verify outcomes with SOQL afterward, not with the trace.

### Mistake 6: The value I meant to SET was sitting in the FILTER
What happened: Close Case As Returned originally had "Status Equals Closed - Returned" as a filter condition and only Stage under Set Field Values. An Open case never matches a filter demanding it already be Closed - Returned, so the Update found zero records.
Why I thought my approach was right: Both sections take field/operator/value rows and look nearly identical; the row was filled in, so the element looked complete.
Why it wasn't: Filter rows choose WHICH records; Set rows choose WHAT CHANGES. Same shape, opposite jobs.
The fix: Caught by reading the debug trace's find sentence word for word — "Find all Dormancy_Case__c records where Id Equals ... and Status Equals Closed - Returned" gave it away. Deleted the filter row, added Status to Set Field Values. Lesson that keeps paying: when a run does nothing, read the trace's find sentences before touching anything.

### Mistake 7: Both outcomes ANDed into one Decision outcome
What happened: Returned and Exempt conditions were first built as two conditions inside a single outcome, which ANDs them — a user would have had to be back AND exempt to close at all.
The fix: One outcome per condition. A Decision's outcomes are the OR; conditions inside an outcome are the AND.

### Mistake 8: Terminal text in the Flow Builder, formula text in the terminal
What happened: Twice tonight text went into the wrong window. A git/CLI prompt line double-pasted into PowerShell (my mouse double-fires — hardware, known) and PowerShell tried to run "PS" as Get-Process. Worse, the Warn_Cutoff formula — merge syntax meant for a formula box — got pasted into PowerShell, which tried to subtract one script block from another and failed with an op_Subtraction error.
Why it happened: Kit handed me the formula in an unlabeled code block, so it looked like every terminal command before it. Kit's miss, and it is why every block now gets a bold TERMINAL, FILE, or FLOW BUILDER label before it.
The fix: Labels on every block, one action per block. Both accidents were harmless — PowerShell errored, nothing executed — but a paste into the wrong window is only ever one lucky error away from not being harmless.

### Mistake 9: Batch 2 was built INSIDE the first loop (the expensive one)
What happened: Get Candidate Users and the whole candidate loop were placed on the + at the bottom of Loop Open Cases' INTERIOR (the end of its For Each path) instead of on the After Last path. The canvas drew it as one straight vertical spine — it looked exactly like "after the loop." But structurally Batch 2 would only run when an open case existed, once per case. With zero open cases, the interview ended right after Loop Open Cases and detection never ran.
Why we thought it was right: Kit's instruction said "the + below the Loop," and the + I clicked was below the loop element on screen. In Auto-Layout, the loop's interior bottom and its After Last exit sit almost on top of each other visually; the true After Last + is all the way down by the End element, because that path runs the full height of the loop before it can hold another element. I spotted it first, from the org: "if you want it on the After Last, it goes all the way on the bottom of the whole flow down by the End." I was right.
How we proved it: The debug Run Details ended at Loop Open Cases — no Get Candidate Users section at all. The trace is ground truth; the canvas is a drawing.
The fix: Cut/paste surgery. The builder's clipboard holds ONE element, so: cut Loop Candidate Users, paste it on the After Last + down by End; then cut Get Candidate Users, paste it on the + above the pasted loop. Both elements kept every setting. After the move, the canvas showed two sibling loops on one spine, and the next run behaved completely differently.

### Mistake 10: The org's own plumbing qualified as "dormant users"
What happened: The Warning_Days = 0 test opened cases for Integration User, Automated Process, Platform Integration User, Data.com Clean, Chatter Expert, and Security User — all created Dec 16, never logged in, none of them System Administrators.
Why it happened: The spec's detection excludes exactly one profile: System Administrator. That was my design decision in the spec, and the Flow implemented it faithfully. Real orgs are full of non-human users who never log in by design.
Why it matters beyond tonight: In a production org the ladder would open cases on integration users — and at the freeze stage it would try to freeze the Automated Process user, which is the user that runs scheduled flows, including this one. The ladder would saw off its own legs.
The fix (tonight): Deleted DC-0002 through DC-0007 (approved first, script commented, Recycle Bin for 15 days). The design note for the product: detection must exclude system/integration users too, not just SysAdmins. That is a spec change to make deliberately, not a silent patch.

### Mistake 11: "Is Null" with no value — Mistake 4's family, second appearance
What happened: After the cut/paste fix, the run still created nothing. The Run Details find sentence read: "LastLoginDate Is null null." Condition 3 (Last Login Is Null) had an empty value box, which I had waved through as "no value needed."
Why it wasn't: Like Was Set, Is Null takes an explicit boolean in this builder. Empty evaluated to false, so the (3 AND 4) branch was false for every never-logged-in user — and condition 2 (LastLoginDate Less Than cutoff) is ALSO false for them, because null is never less than anything. (2 OR (3 AND 4)) collapsed to false for exactly the population the branch exists to catch. Zero candidates, silently.
The fix: Set condition 3's value to True explicitly. Next run: seven cases, DC-0002 through DC-0008, counts and days-inactive all correct. Read the trace's find sentence; it prints the evaluated values, including the cutoff timestamp — that is where this bug was visible all along.

### Mistake 12: Smaller traps, logged so they stay small
- Typed merge syntax in a Value box ("{!Loop_Candidate_Users.Id}") is rejected — the box turns red, "Enter a valid value," and the element will not save. These boxes take clicks through the picker; the builder inserts the reference as a pill. Typing is for the Condition Logic box and formula boxes only.
- The two loops' current items sit side by side in Quick Resources. Get Existing Open Case briefly held "Loop Open Cases > Record ID" — the wrong loop's item, and semantically nonsense (it would hunt for a case whose Dormant User equals a case Id, and never find one). The clue: the field list I was browsing had a Record ID but no User ID, because I was looking at a Case's fields, not a User's. Read every pill's full text before saving.
- The Audience fix first landed one row high: Actor briefly held Get Actor User > Manager ID as well. Adjacent rows, identical-looking pills — after editing a row, re-read its neighbors.
- The Condition Logic box contained only "1" while all five conditions were built — "defined but not referenced in your filter logic." The logic string is its own deliverable; verify it character for character.
- A schedule-triggered Flow cannot be launched with the Run button — the platform says so in plain words. Debug, then Run inside Debug, is the test path.
- The debug canvas's blue path cannot tell zero loop iterations from seven — a finished loop draws its exit path either way. Data (SOQL) is the verdict, never the drawing.
- Days Inactive is timezone-sensitive at the edges: DATEVALUE evaluates in the org's timezone, which is why Seed showed 1 day and the Dec 16 system users showed 9. Internally consistent, worth knowing before narrating numbers on camera.

## Where things stand
- Steps 1–5: complete, committed, pushed.
- Step 6: Batch 1 and Batch 2 built, checkpoint-verified live, cleanup done. DC-0008 (Seed Dormant) is the standing test case.
- Still to confirm in the morning: Warning_Days restored to 45 (scratched to 0 for the test) and the Batch 2 retrieve/commit/push — both were issued; neither result was read back before I called it a night.
- Tomorrow: Batch 3 — stage advancement (warn, escalate with the five counts and the actor's lists, freeze via the Apex action, deactivate with the backstop), in three chunks: 3A warn/escalate, 3B freeze, 3C deactivate. Then Step 7 (Reassign Records screen flow), Step 8 (list views + Dormancy app), seed data, run-of-show.
