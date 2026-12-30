# Session 10 - 2026-12-30 - Reassign Records: Batch 4, the lost Batch 5, rebuild, and proof

## What got built

- Batch 4 (built Dec 29, saved 6:23 PM): the five transfer groups of the
  Reassign Records flow. Each group is Decision (any records to move?) ->
  Loop -> Set Owner Assignment -> Update Records. Groups wire in at the
  merge plus where the previous group's Update exit and its No Records
  line converge.
- Batch 5 (closeout): fxLogEntry and fxUpdatedReassignmentLog formulas,
  the Reassignment_Email_Body text template, Update Dormancy Case Log,
  the Email Actor Confirmation send-email action, and the Reassignment
  Complete screen.
- Wire-up: the Reassign_Records flow action on Dormancy Case, placed on
  the layout; the Reassign Records button renders on the record.

## Mistake 1: Batch 5 lost to a hung save (Dec 29, ~9:13 PM)

What happened: Batch 5 was built in one long unsaved stretch, about an
hour of work. When I finally saved, the save hung and the work was gone.
Reopening the flow showed it still at the Batch 4 state.
Why we thought the approach was right: earlier batches had been saved at
batch granularity without incident, so building a whole batch before
saving felt normal.
Why it wasn't: an unsaved tab is not banked work. One hang costs
everything since the last save, and the bigger the batch, the bigger
the loss.
The fix: split every batch into small save chunks, each ending with its
own save plus a header-timestamp readback as the receipt. Applied on the
Dec 30 rebuild: resources saved 07:57, Update Log saved 08:05,
email + done screen saved 08:27. Three witnessed saves, nothing lost.

## Mistake 2: email template pasted into Rich Text (Dec 29)

What happened: the Reassignment_Email_Body text was pasted while the
template was still in Rich Text mode, which baked <p> tags into the
stored body.
Why we thought it was right: the paste looked clean in the editor.
Why it wasn't: the stored value carries the markup even when the editor
doesn't show it; the tags would have gone out in the email.
The fix: set the template to Plain Text BEFORE pasting. Rebuilt that
way on Dec 30; the proof-run email arrived clean.

## Mistake 3: Send Email subject mixing typed text and a resource

What happened: the subject was specced as typed text ("Records
reassigned for ") plus the Stage User name resource. Daniel caught it:
the Subject input takes one or the other, not a mix - the same rule the
Batch 3b assignments already taught us.
The fix: a new Text formula resource, fxEmailSubject, that builds the
whole subject string; the Subject field holds the fxEmailSubject pill
only.

## Mistake 4: Lookup components configured with a pill instead of API names

What happened: all five Screen 1 Lookup components were built with
Object API Name "User" and the Field API Name set to a resource pill
(Get Dormancy Case > Dormant User). Proof run #1 (Dec 30, 08:38) faulted
on Screen 1: every Lookup showed "you don't have access to this object,
or the object API name is not valid."
Why we thought it was right: the picker offered the Dormant User
reference and it looked like exactly what the component wanted.
Why it wasn't: the Lookup component reads an object plus a lookup field
ON that object, and searches the field's target. It needs the object
that owns the field and the field's bare API name, both as typed text.
The fix (per build spec section 2): Object API Name Dormancy_Case__c,
Field API Name Dormant_User__c, typed as plain text on all five. Saved
as V2 (10:10 AM) and activated; the pickers then searched Users
correctly.

## Mistake 5: Get Contacts Owner wired to the wrong resource

What happened: in the Batch 3a build (Dec 29), Get Contacts Owner's
condition was set to varContactsCount instead of fxContactsOwnerId.
Proof run #2 ran it as User Id = "1" and faulted: "invalid ID field: 1."
Why we thought it was right: the ten owner Gets were built in one
repetitive pass and the panels looked uniform.
Why it wasn't: one condition row was never re-read after building, and
the tenth similar panel is exactly where a slip lives. The flow error
email named the element and printed the whole interview trace, which is
what caught it - not our own checks.
The fix: condition value changed to fxContactsOwnerId, panel-verified by
screenshot. Lesson banked: after any repetitive build, read back every
condition row.

## Mistake 6: Get Main Owner Login filter left empty

What happened: Get Main Owner Login had no value in its User ID
condition, so it ran as UserId = null and found no record. Found only
because the same error email printed the trace.
Why it's worse than Mistake 5: a Get that finds nothing is NOT a fault.
The flow would have run "successfully" forever with the Is Frozen check
on the main owner reading an empty record and always passing - a silent
hole in the guardrail.
The fix: condition value set to New_Owner > Record ID (the screen
component labeled "Transfer everything to"), panel-verified. Lesson
banked: in guardrail logic, an empty Get is a silent pass; verify every
guardrail input is actually populated.

## Proof run #3 - PASSED (Dec 30, 10:54 AM CST, flow V3)

Run on DC-0008 with New Owner = Daniel Cadwell, overrides left blank.
Witnesses:
- Done screen: "Records reassigned for seed Dormant. Cases: 2 ->
  Daniel Cadwell, Accounts: 1 -> Daniel Cadwell, Opportunities: 2 ->
  Daniel Cadwell, Contacts: 1 -> Daniel Cadwell, Tasks: 2 ->
  Daniel Cadwell."
- DC-0008 Transfer section: Last Transfer By = Daniel Cadwell,
  Last Transfer Date = 12/30/2026.
- Reassignment Log line: "2026-12-30 16:54:17Z - Reassigned by Daniel
  Cadwell: Cases 2 to Daniel Cadwell, Accounts 1 to Daniel Cadwell,
  Opportunities 2 to Daniel Cadwell, Contacts 1 to Daniel Cadwell,
  Tasks 2 to Daniel Cadwell."
- Confirmation email received, clean plain text, subject "Records
  reassigned for seed Dormant."
Also proven by the run: both earlier fault runs rolled back completely -
DC-0008's counts and Transfer section were untouched until the passing
run. The seed user now owns nothing. scripts\apex\
reset-dc0008-to-warned.apex re-arms the case if another run is needed.

## Next

Freeze stage wired into the Ladder; deactivate stage plus backstop; one
proof run each.
