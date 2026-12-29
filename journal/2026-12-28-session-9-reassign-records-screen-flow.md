# Session 9 - 2026-12-28 - Reassign Records Screen Flow: Data Layer, Pick Screen, Guardrails

Part 3 of the dormant-user lifecycle build. Tonight I built most of the Reassign Records screen flow — the tool a manager runs from a Dormancy Case to move a dormant user's records to live owners before freeze and deactivation. The flow is saved, inactive, and stops clean at the end of the guardrails. The transfer itself (Batch 4) is next session.

## What got built

**Shell.** Screen Flow, Label "Reassign Records", API Reassign_Records, with its description. One input variable, recordId (Text, available for input) — the action button on the Dormancy Case will hand the flow the case's Id.

**Batch 1 — data layer.** Start → Get Dormancy Case (Record ID Equals recordId, first record, all fields) → Get Stage User (User ID Equals the case's Dormant User). Then five count sections in order — Cases, Accounts, Opportunities, Contacts, Tasks. Each is a Get (All records, store all fields) filtered on the dormant user — Cases, Opps and Tasks open-only (Closed = False), Tasks matched on Assigned To ID because that is Task's owner field label — then a Loop over the collection with an Assignment adding 1 to that group's count variable. Five Number variables (varOpenCasesCount, varAccountsCount, varOpenOppsCount, varContactsCount, varOpenTasksCount), all default 0. Loops chain After Last Item into the next Get.

**Screen 1 — Review and Pick Owners.** Summary display text: stage user's name, last sign-in, current stage, and the five live counts. A required Lookup "Transfer everything to" (New_Owner), four optional override Lookups (Cases_Go_To, Accounts_Go_To, Opportunities_Go_To, Contacts_Go_To), and a closing note (Tasks_Note) explaining that overrides are optional and Tasks always follow the main owner.

**Batch 3a — resolve and fetch the five owners.** Four formulas (fxCasesOwnerId, fxAccountsOwnerId, fxOppsOwnerId, fxContactsOwnerId), each IF(ISBLANK(override.recordId), main.recordId, override.recordId). Variable varGuardrailError (Text). Then ten Gets chained after Screen 1, each first-record, all fields: for each of the five resolved owners, the User record and its UserLogin row (frozen state lives on UserLogin, not User).

**Batch 3b — the guardrails.** Five Decisions chained down the Passes path: Check Main Owner, Check Cases Owner, Check Accounts Owner, Check Opps Owner, Check Contacts Owner. Each checks its owner three ways — is the dormant user, IsActive = False, UserLogin.IsFrozen = True. Each failure outcome runs a Set Error assignment that puts a plain-language, name-merged message into varGuardrailError. Fifteen messages, each built as an fxError* Text formula (fxErrorMainDormant through fxErrorContactsFrozen) and assigned whole. All fifteen error paths converge on the Owner Problem screen, which displays varGuardrailError plus "Nothing has been moved. Go back and change your pick." The screen's outgoing path connects back to Review and Pick Owners — the canvas shows "+1 connections" on Screen 1, which is the receipt the loop-back landed. No records move when any guardrail trips, because every check runs before any update exists in the flow.

## State at save

Saved 2026-12-28, evening. Batches 1, 2 (Screen 1), 3a and 3b complete. Remaining: Batch 4 (transfer loops and one Update per object, counting what actually moved), Batch 5 (Reassignment Log line + Last Transfer fields on the case, confirmation email to the actor, done screen), the Reassign Records action on the Dormancy Case layout, and the checkpoint proof run as the seed manager. Then the freeze and deactivate stages get wired into the Ladder.

## Mistakes and what they taught

1. **"Use the Get's Record Count."** Kit's spec told me to read a Record Count output off each count Get. This org's resource picker exposes no Record Count anywhere — I proved it with screenshots of the full picker. Counts are Loop + Add-1, the same pattern the Ladder used. Why Kit thought it: Record Count exists in other Flow contexts and versions. Why it failed: this org's picker simply doesn't offer it. Fix: loop-count, and believe the picker in front of me over the remembered one.

2. **"The Lookup component has a Help Text property."** It doesn't in this UI — I photographed the full property list. The guidance wording went into the Tasks_Note display text instead. Fix: help text lives in a Display Text component here.

3. **Get Main Owner pointed at fxAccountsOwnerId.** Kit's first pass gave the main owner's Get the Accounts formula. The main owner needs no formula at all — its value is the "Transfer everything to" component's Record ID directly. Caught and corrected before it cost a run.

4. **"User Login ID" vs "User ID" on the Login Gets.** Get Main Owner Login was first set to the field "User Login ID" — the login row's own Id. The filter needs "User ID", the field that says which user the login row belongs to. Same trap waits on all five Login Gets. Lesson: on UserLogin, the row's Id and the user's Id are different fields with near-identical names.

5. **A condition on the Default Outcome.** Kit's guidance had me looking at the dormant-user condition while the Default Outcome was in front of me. The Default takes no conditions — it is the fallback, labeled Passes. Conditions live on the named outcomes only.

6. **"Click Done to close the editor."** There is no Done on the element editor panel — it closes with the X at its top-right. Kit has made this slip before; the screen *dialog* has a Done, the element *panel* has an X.

7. **Picker labels are shorter than API names.** "Is Active" is listed as **Active**; the user's display name is **Full Name**, not Name (User offers Username, First Name, Last Name, Full Name); and **Frozen** is not in the User's field list at all because it lives on the UserLogin record. Three separate hunts, one lesson: drill the right record, and search the label the picker actually shows.

8. **An Assignment value cannot mix a resource and typed text.** I typed the error sentence with the owner's name merged in and got "Enter a valid value." An Assignment value is one resource or plain text, never both. Fix: each message became an fxError* formula that concatenates the name and the sentence, and the Assignment assigns the formula whole. This should have been the design from the start.

9. **Outcome API names must be unique across the whole flow.** Check Cases Owner's first outcome collided with Check Main Owner's Is_the_Dormant_User. Labels may repeat; API names may not. Fix: suffix per Decision — _Cases, _Accounts, _Opps, _Contacts.

10. **Which plus is which.** A Decision's next element goes on that path's own plus, under its label — not on the shared merge plus above End, which would put the element on every path. And the Owner Problem screen belongs on the error paths' merge plus, above the main End, once the final Passes path has its own next step and no longer dangles into the merge.
