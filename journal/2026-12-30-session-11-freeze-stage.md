# Session 11 - 2026-12-30 - Freeze Stage Build and Debug Proof

## What we built

Part 4 of the ladder, the freeze stage, built into Dormancy Daily Ladder V18
(saved in chunks at 02:07, 02:15, 02:28, 02:42, 03:12 and 03:19 PM; activated
03:27 PM, V16 retired). V18 is the live version for the nightly 2:00 AM run.

New Stage Branch outcome:
- Freeze Due (Freeze_Due): Custom Condition Logic 1 AND 2 - Stage Equals
  Escalated, and Days_Since_Escalation Greater Than or Equal Get Dormancy
  Rule -> Freeze Grace Days.

New resources:
- Days_Since_Escalation (Formula, Number): $Flow.CurrentDate -
  Loop_Stage_Cases.Escalation_Sent_Date__c
- Freeze_Message (Variable, Text): holds the Apex Message output
- Freeze_Notice_Body (Text Template, Plain Text): the freeze notice email
- Freeze_Failure_Body (Text Template, Plain Text): the failure email
- Freeze_Log_Append (Formula, Text): appends the dated FREEZE FAILED line
  to the case Reassignment Log
- fxFreezeSubject (Formula, Text): "Account frozen: " & Get_Stage_User.Name
- fxFreezeFailureSubject (Formula, Text): "Freeze failed: " &
  Get_Stage_User.Name

New elements on the Freeze Due path:
- Get Freeze Exemption Assignment (Permission Set Assignment; Assignee ID =
  Loop Stage Cases -> Dormant User; Permission Set ID =
  0PSgK00000R9R4fWAF; first record, all fields)
- Freeze Exempt Check (Decision): outcome Exempt (Freeze_Exempt) =
  Get Freeze Exemption Assignment -> Permission Set ID Was Set True
- Close Freeze Case As Exempt (Update): Stage = Exempt,
  Status = Closed - Exempt
- Freeze Dormant User (Action): Freeze User (Dormancy) Apex,
  User Id = Get Stage User -> User ID
- Set Freeze Message (Assignment): Freeze_Message = Freeze Dormant User ->
  Message
- Freeze Result (Decision): outcome Freeze Succeeded (Freeze_Succeeded) =
  Freeze Dormant User -> Success Equals True; Default = failure path
- Freeze Has Actor (Decision): outcome Has Actor (Freeze_Actor_Present) =
  Loop Stage Cases -> Actor Is Null False
- Get Freeze Actor User (User; User ID Equals Loop Stage Cases -> Actor;
  first record, all fields)
- Set Freeze Actor Info (Assignment): Actor_Email / Actor_Name from
  Get Freeze Actor User Email / Full Name
- Set Freeze Actor Fallback (Assignment): Actor_Email = Dormancy Rule ->
  Admin Fallback Email; Actor_Name = "your Salesforce admin"
- Send Freeze Notice Email (Send Email): Recipient = Actor_Email; Subject =
  fxFreezeSubject; Body = Freeze_Notice_Body; Use Line Breaks = True
- Update Case Frozen (Update): Stage = Frozen; Freeze Date =
  $Flow.CurrentDate; Status deliberately stays Open
- Update Case Freeze Failed (Update): Reassignment Log = Freeze_Log_Append;
  Stage deliberately stays Escalated so the next run retries
- Send Freeze Failure Email (Send Email): Recipient = Dormancy Rule ->
  Admin Fallback Email; Subject = fxFreezeFailureSubject; Body =
  Freeze_Failure_Body; Use Line Breaks = True

## Proof

Debug run 12/30/2026 3:30 PM, rollback mode ON, status Completed.
DC-0008 armed beforehand: Stage = Escalated, Escalation Sent Date backdated
to 12/22/2026 (8 days, Freeze Grace Days = 7), Actor blank.

Path taken, exactly as designed: Freeze Due fired -> exemption check took
Default (seed user holds no exemption) -> Freeze Dormant User executed ->
Freeze Result took Freeze Succeeded (Apex reported success) -> Freeze Has
Actor took Default (case has no actor) -> Set Freeze Actor Fallback ->
Send Freeze Notice Email -> Update Case Frozen. Exempt path, Has Actor
path and failure path all stayed dark for the right reasons.

Durable witnesses still pending tonight's scheduled run (rollback undid
the debug run by design). Check on the morning of 12/31:
- DC-0008 Stage = Frozen, Freeze Date = 12/31/2026
- Freeze notice email received at the admin fallback address
- seed Dormant actually frozen (UserLogin.IsFrozen = true)

## Mistakes and lessons

1. Chunk 1 resources were built in a lookalike flow session.
   The five Chunk 1 resources (Days_Since_Escalation, Freeze_Message,
   Freeze_Notice_Body, Freeze_Failure_Body, Freeze_Log_Append) were created
   while a lookalike copy of the ladder was open, so the Save As New Version
   that produced V18 did not contain them. We found out in Chunk 2 when the
   resource picker had no Days_Since_Escalation. Why we thought we were
   right: the canvas and dialogs looked identical to the real ladder. Why
   we were not: lookalike flows share the canvas; only the header names the
   flow and version you are actually editing. Fix: rebuilt all five inside
   V18 and verified each by name in the Toolbox before building on them.
   Rule reinforced: read the header, and confirm a resource exists in THIS
   flow before referencing it.

2. DATEVALUE wrapped around a plain Date field.
   The first Days_Since_Escalation body used
   DATEVALUE(Escalation_Sent_Date__c); Check Syntax rejected it because
   Escalation_Sent_Date__c is a Date, not a DateTime. Date fields need no
   conversion: CurrentDate - field. The fallback body shipped.

3. Whole-spec paste into the formula box.
   The first paste put the entire spec item (instructions included) into
   the Formula box and failed syntax with extra text. Cleared and pasted
   the formula body only. Same hazard as the Freeze_Notice_Body paste
   earlier in the day, where an instruction line landed in the email body.

4. Outcome API names are unique across the whole flow.
   "Exempt" was rejected because User Back Or Exempt already owns it, and
   the auto-filled "Has_Actor" collided with the existing Has Actor
   element. Elements, outcomes and resources share one namespace. Fixed
   with Freeze_Exempt and Freeze_Actor_Present.

5. The User object's Id field is labeled "User ID", not "Record ID".
   Bit twice: the Freeze Dormant User input and the Get Freeze Actor User
   filter. The Dormancy Case calls its Id "Record ID"; the User object
   calls it "User ID". Search "Record" in the User field list only finds
   Chatter fields with Record in their API names.

6. Set Freeze Actor Info wired to the wrong ends.
   First build read (Get Actor User -> Email) = (Get Freeze Actor User ->
   Full Name): the old element instead of the variable, and the name value
   on the email row. The panel screenshot caught it. Rewired to
   Actor_Email = Get Freeze Actor User -> Email and Actor_Name = Get
   Freeze Actor User -> Full Name.

7. Send Email Subject cannot mix typed text with a resource.
   Same wall as fxEmailSubject in the Reassign Records flow. Kit's spec
   followed the Escalate twin's subject display and walked into it; Daniel
   caught it before it cost a save. Fix: fxFreezeSubject and
   fxFreezeFailureSubject formula resources carry the whole subject line.

8. Doubled description paste.
   Set Freeze Actor Fallback's Description contained the text twice,
   back to back. Cosmetic only. Cleared and re-pasted once.

9. Run cannot launch a schedule-triggered flow.
   Kit told Daniel to click Run for the proof; Flow Builder refused -
   schedule-triggered flows launch from Debug or the schedule only. Proof
   route used: Debug with rollback ON for the path, tonight's scheduled
   run for the durable witnesses.

## What went right

Small save chunks with a header readback after each one, all afternoon.
When the Chunk 1 resources turned out to be missing, the work lost was
minutes, not the hour that the Batch 5 hung save cost on 12/29.

## Next

- Morning of 12/31: collect the three durable witnesses listed above.
- Batch 7: deactivate stage plus backstop (spec section 6 step 9) -
  exemption re-check, record count re-check with backstop transfer,
  IsActive = false, deactivation report, close as Closed - Deactivated.
- Retrieve V18 flow metadata into the project and commit/push with this
  journal.
  