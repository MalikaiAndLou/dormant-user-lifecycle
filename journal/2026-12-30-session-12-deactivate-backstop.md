# Session 12 - 2026-12-30 - Deactivate and Backstop (Batch 7)

## What got built

The final stage of the Dormancy Daily Ladder: deactivation with a backstop.
Built as a new version, V19, copied from the active V18 so the live freeze
path stayed untouched while I worked. Nine chunks, each saved separately
with the header timestamp read back as the receipt (06:16 PM through
09:52 PM). V19 activated at 09:53 PM; V18 retired automatically.

The Deactivate Due branch, in path order:

- Resources: four backstop variables (target ID/name for records and for
  cases), Days_Since_Freeze, the fxBackstopApplied formula, the
  Backstop_Log_Append formula, two subject formulas, and two Plain Text
  templates (report body, exempt body).
- Stage Branch outcome Deactivate_Due: case Stage = Frozen and
  Days_Since_Freeze >= the rule's Deactivate After Freeze Days (30).
- Set_Deactivate_Rule_Values zeroes the five counters.
- Exemption check first, mirroring the freeze stage: Get the deactivation
  Permission Set assignment; if present, close the case Exempt and send
  the exempt email. Exempt users are never counted, transferred, or
  deactivated.
- Counting chain on the Default path: Get + Loop + count-assignment for
  open Cases, Accounts, open Opportunities, Contacts, open Tasks, all
  filtered to the dormant user, mirroring the Escalate chain's filters.
- Backstop Target Check: if the rule mode is Actor and the case has an
  Actor, the Actor is the transfer target; otherwise the rule's Backstop
  Default Owner, looked up by username. Set_Case_Target_Default then
  defaults the case target to the record target.
- Case Queue Check: if the rule names a Backstop Case Queue, open Cases
  go to the queue (a Group record) instead of the person.
- Five owner updates, one per record type.
- Update_Deactivate_User sets IsActive = False, then
  Update_Case_Deactivated closes the case: Stage Deactivated, Status
  Closed - Deactivated, Deactivation Date, the five counts, Backstop
  Applied, the reassignment log line, Last Transfer Date.
- Report emails: to the Actor (or the admin fallback when there is no
  Actor), always a copy to the admin fallback address, and a copy to the
  case's Audience user when audience notice is enabled on the rule and
  the case has one.

Same evening, a data fix the proof depends on: the Dormancy Rule Default
record's Backstop Default Owner was blank. Set it to my own username in
this org and verified it on the record detail page (whole record read
back: 45/60/7/30 thresholds, Mode = Actor, queue blank, fallback email
set, audience notice on).

## Proof status

Not proven yet, deliberately. Tonight's 2:00 AM scheduled run fires V19
and should freeze DC-0008 and the seed Dormant user for real; those are
the freeze stage's durable witnesses, collected on the morning of
Dec 31. The deactivate debug proof comes after: DC-0008 armed to Frozen
with Freeze Date backdated to 11/30/2026, Debug with rollback on.
Expected counts are 0/0/0/0/0 and Backstop Applied = false, because the
Session 10 reassign proof already moved DC-0008's eight records to me -
that run proves the path, not the transfers. A transfer-heavy proof
needs the records re-owned to the seed user first and a scheduled run
to execute it for real.

## Mistakes, in full

### 1. Four variables created with their underscores stripped

What happened: the Chunk 1 variables (Backstop_Target_Id and its three
siblings) were created by typing the spaced label and letting the API
Name box auto-derive. It derived BackstopTargetId - no underscores.
Nothing complained at creation. The error surfaced later, when the
Backstop_Log_Append formula reported that Backstop_Case_Target_Name
does not exist.

Why I thought the approach was right: in most of Flow Builder, typing a
clean label produces a serviceable API name, and the Variables list
count (20 = 16 old + 4 new) seemed to confirm the four existed.

Why it wasn't: the count proved existence, not identity. The formula
referenced the underscored name; the resource had a different one.

Fix: confirmed all four were unreferenced, deleted them, recreated them
typing the exact underscored API names, and verified each in frame.
Rule going forward: for API names that other resources will reference,
type the API Name explicitly and read it back - never trust the
auto-derive.

### 2. Exempt email body pasted in Rich Text mode

What happened: Deactivation_Exempt_Body was pasted while the template
editor was in Rich Text mode. Switching to Plain Text revealed literal
<p> tags sitting in the body - the email would have mailed raw markup.

Why I thought it was right: the paste looked clean in the editor. Rich
Text renders the markup instead of showing it.

Why it wasn't: the freeze stage had already taught this exact lesson -
the formatting toolbar visible in the editor is the tell that the mode
is Rich Text.

Fix: set Plain Text first, then select-all, delete, and re-paste. Rule:
mode first, paste second, every time.

### 3. Element label typed with underscores

What happened: Close_Deactivation_Case_As_Exempt was first typed with
underscores in the Label field.

Why it matters little: the API Name was correct, so nothing functional
depended on it - but labels are what humans scan on the canvas, and the
convention is spaced labels.

Fix: renamed the label to Close Deactivation Case As Exempt; API Name
unchanged.

### 4. The Cases loop wore the assignment's name

What happened: the loop after Get Deact Open Cases was created with the
label and API name Count One Deact Case - item 20's identity on item 19.
The loop's configuration was correct (collection = Cases from Get Deact
Open Cases, first item to last item), which is exactly why it was easy
to miss.

Why I thought it was right: I was working down the numbered spec and
typed the name my eyes were on.

Why it wasn't: a loop named as a counter would have confused every
future reader and every debug trace.

Fix: caught on the screenshot review before anything referenced the
loop. Renamed it to Loop_Deact_Open_Cases, then built the real
Count_One_Deact_Case assignment inside its For Each path.

### 5. Accounts owner update built on the wrong object, with the wrong filter value

What happened: Update_Deact_Accounts_Owner opened with Object = Case -
the panel headers literally read "Filter Case Records" - and its single
filter row held Backstop_Target_Id as the value. Two errors stacked:
the object was inherited from the Cases update built just before, and
the backstop ID (a Set-row value) had been placed in the filter row,
where the dormant user's ID belongs.

Why I thought it was right: the element name and chain placement were
correct, and the panel "looked filled in."

Why it wasn't: an update on Case filtered by Owner = backstop would
have matched nothing useful, and Accounts would never have moved.

Fix: changed the Object to Account (which cleared the rows, as
expected), rebuilt the filter as Owner ID = Get Stage User -> User ID,
and put Backstop_Target_Id in Set Field Values where it belongs.
Self-check adopted for the remaining updates: the "Filter ___ Records"
header names the object; the filter value is the dormant user; the set
value is the backstop.

Related spec correction: my Batch 7 spec described these updates as
"select the record collection and set the Owner field." Flow Builder
offers no such mode - the collection mode applies the collection's own
field values. The updates were built in conditions mode with filters
mirroring each Get, which selects the same record set the counters
counted. The spec file needs that correction noted.

### 6. Set_Deact_Actor_Info rows crossed

What happened: in the assignment, the Variable column held the Get's
fields (Get Deact Actor User -> Email, -> Full Name), the first Value
sat empty, and the second Value held the typed text "your Salesforce
admin" - which belongs to the fallback assignment, the next element.

Why I thought it was right: the variable picker and the field picker
look nearly identical, and both halves of the decision's outcomes were
on the spec page in front of me at once.

Why it wasn't: an assignment writes TO a variable FROM a value. The
rows as built would have failed validation or written nowhere.

Fix: rebuilt both rows - Actor_Email and Actor_Name as the variables,
the Get's Email and Full Name as the values - and put the typed text in
Set_Deact_Actor_Fallback, its proper home.

### 7. Near-miss: counting chain almost added below the merge

What happened: the first + I reached for, to start the counting chain,
sat below the point where the exemption decision's Exempt and Default
paths merge. Elements added there would have run for exempt cases too
- the exact outcome the exemption exists to prevent - or, one node
earlier, only for exempt cases and never for real candidates.

Why it almost happened: in auto-layout the exempt path's elements are
the ones in front of you, and its + nodes are the closest.

Why it was caught: the canvas screenshot review before adding anything.
The chain belongs on the Default branch, above the merge.

Fix: none needed - nothing was added in the wrong place. Rule: on any
decision, find the merge point first, then choose the +.

## Next steps

1. Dec 31 morning: collect the freeze durable witnesses (DC-0008 Stage
   Frozen with Freeze Date 12/31/2026; freeze notice email in the
   fallback inbox; seed user frozen via UserLogin).
2. Deactivate debug proof (rollback on), as described above.
3. Retrieve the V19 flow metadata into the project and commit, together
   with the Session 11 journal.
4. Decide the keep/delete call on the two untracked
   Dormancy_Daily_Ladder_Test flow files.
   