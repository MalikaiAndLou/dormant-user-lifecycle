# Session 8 - 2026-12-28 - Part 2 Closeout: Promotion to Production

## What this session did

Closed out Part 2 of the dormant-user lifecycle build and promoted the proven
escalate build into the production flow:

1. Verified the org inventory: Dormancy Daily Ladder (inactive, Part 1 only)
   and Dormancy Daily Ladder Test (active, the proven Part 1+2 build). No
   third twin. Eyeball-verified the 10:35 a.m. proof-run Actor email against
   the query witness, line for line.
2. Restored Dormancy Rule (Default) Manager Notice Days from 0 to 60 in the
   org. Before/after screenshots taken. All other rule values unchanged.
3. Copied the Test flow XML over the Ladder flow XML locally, renamed the
   three places that carried the Test name (flow label, flow description,
   interview label), and deployed: Deploy ID 0AfgK00000gJ8eQSAS, Succeeded.
4. In Flow Builder, replaced the inherited one-time schedule with Daily,
   2:00 AM Pacific, starting Dec 29, 2026. Saved as V16 and activated.
   Witnessed in Scheduled Jobs: Dormancy_Daily_Ladder-16, next run
   12/29/2026 2:00 AM.
5. Deactivated the Test flow (V3). Banner confirmed: "Your automation was
   deactivated."
6. Retrieved the Ladder and the Dormancy Rule back into the project,
   committed 80fc950 (Ladder flow plus the two proof-run scripts), and
   pushed to GitHub. The two Test flow files were deliberately left
   untracked - they are scratch proof clones, not product.
7. Confirmed the Warning_Email_Body text template view is Plain Text.

## Proofs #3 and #4 (Dec 27 and Dec 28)

Part 2 escalate passed twice on witnesses, not on the editor: DC-0008 reset
to Warned, Test armed Once, fired on schedule both days. Query witness both
times: DC-0008 = Escalated, counts Cases 2 / Accounts 1 / Opps 2 /
Contacts 1 / Tasks 2, and both escalate emails received. The Actor email's
day count advanced 4 to 5 between the two runs, matching the seed's
last-sign-in date.

## Mistakes, in full

### The wrong twin carried failed run #2 (Dec 26-27)
What happened: one of the early Part 2 proof attempts was scheduled on
Dormancy Daily Ladder Test_1 V2 - a stale clone - instead of the current
Test flow. The run failed and we initially read the failure as a defect in
the build.
Why we thought we were right: the clone's name differs by two characters
and the Flow Builder header was not in the screenshots we were judging
from, so the file in front of us looked like the right flow.
Why it wasn't: Test_1 was an older snapshot. Its failure said nothing about
the real build.
Fix: identity is established from the header in frame, never from a cropped
canvas. The Test_1 clone was deleted from the org on Dec 28. Its local file
still sits in the project, untracked, as a reminder.

### Kit attributed cropped screenshots to the wrong version (Dec 27)
What happened: Kit read three cropped screenshots of the Test_1 clone as
Test V1 and issued verdicts about missing elements (including a hunt for a
"Set Escalation Rule Values" element) that the next, fuller screenshot
overturned each time. Claude's independent read of the full file - that the
Test flow was the complete, correctly wired Part 1+2 build - was right, and
Kit's earlier "V13 Inactive" receipt was wrong too.
Why Kit thought it was right: pattern-matching from partial views felt like
reading the screen.
Why it wasn't: a cropped screenshot without its header is
identity-unverified. Verdicts issued from it were guesses wearing a uniform.
Fix: no verdict about a twin without the header in frame; each claim gets
its own witness (Active header, Scheduled Jobs row, query readback). Kit
owned both errors to Daniel the same evening.

### Rich Text template leaked raw HTML (Dec 26)
What happened: the warning email arrived showing raw <p> tags as text.
Why we thought we were right: the template looked correct in the editor.
Why it wasn't: the template's view was Rich Text while the send path treated
the body as text, so the markup printed instead of rendering.
Fix: text templates on this build are Plain Text view. The three escalate
bodies document this in their descriptions ("Plain Text view on purpose"),
and the closeout re-verified Warning_Email_Body reads "View as Plain Text."

### Set Counts could not pick the loop counts (Dec 26)
What happened: a single assignment element could not reliably pick up the
per-loop counts the escalate email needed.
Why we thought it was right: one assignment after the loops is the tidy
design, and the picker offered the fields.
Why it wasn't: the picker would not bind the loop-count values - the same
class of failure as typed names not binding elsewhere in this org.
Fix: counting moved into the loops themselves (loop-based counting), which
is what proofs #3 and #4 ran on.

### Kit placed the tail outside the loop (Dec 26)
What happened: Kit's spec put a step after the loop that needed to run
inside it, so counts came out wrong on the first escalate attempt.
Why Kit thought it was right: the element order read correctly as a list.
Why it wasn't: position relative to the loop boundary is behavior, not
cosmetics.
Fix: corrected placement, re-proven by the count witness (2/1/2/1/2) in
proofs #3 and #4.

### "Log Email on Send" does not exist here (Dec 26)
What happened: Kit's spec included logging the email on send.
Why Kit thought it was right: the field exists in other email actions.
Why it wasn't: emailSimple v3.0.1 (the Send Email action this org's Flow
runtime uses) has no "Log Email on Send" field. Daniel's screen was the
authority.
Fix: spec corrected; no logging field is promised anywhere in this build.

### Proof #1 late-fire false alarm (Dec 26)
What happened: the first Once-scheduled proof run had not fired when we
checked, and it looked like a failure.
Why we thought it was a failure: the scheduled time had passed.
Why it wasn't: a Once job in this org can fire 19+ minutes late. It fired,
late, and the run was good. (On Dec 28 the Once job fired on the minute -
lateness is a possibility, not a schedule.)
Fix: never declare a schedule failure from the clock alone; wait out the
window and judge on the case record and the inbox.

### Seed paste failures and the guard catch (Dec 26)
What happened: the first seed-data paste attempts failed, and one attempt
nearly ran against the wrong target before the guard caught it.
Why we thought we were right: the paste content was correct.
Why it wasn't: correct content into the wrong twin or the wrong prompt is
still wrong; destination is part of the instruction.
Fix: every paste block is labeled TERMINAL, FILE, or FLOW BUILDER with its
destination named, and receipts are checked before the next step.

### Kit's COUNT() alias error (Dec 26)
What happened: a verification query Kit wrote used a COUNT() alias the
query engine rejected, costing a round trip.
Fix: queries are kept in the plain grouped form that this org accepts; the
working count query is the one recorded in the witness sheet.

### The Mitsubishi Step 3 false alarm (Dec 27, applications work)
What happened: during the Mitsubishi Power application, Kit flagged a
Step 3 employer entry as wrong when it was Daniel's correct history.
Why it happened: Kit pattern-matched against an assumption instead of the
resume record.
Fix: application facts are checked against the resume of record before any
alarm is raised. Recorded here because the same failure mode - unverified
confidence - is the one this build kept punishing.

### Today's closeout fumbles (Dec 28)
- Kit's find-string for the flow label was pasted into the PowerShell
  terminal instead of the editor's Find box. PowerShell rejected it;
  nothing changed. Destination labels only work if the paste lands where
  the label says.
- The deploy command pasted twice on one line (mouse double-fire) and the
  CLI refused it: "Flag --target-org can only be specified once." Nothing
  deployed. Re-pasted once, after a visual check of the line, and the
  deploy succeeded.
- Kit told Daniel to click "Done" at the bottom of the Start panel. There
  is no Done button on that panel - it closes with the X in its upper-right
  corner. Daniel's correction stands in this journal so the wrong
  instruction is not repeated. (The Edit Text Template dialog, by contrast,
  does have Done - which is exactly why the two are easy to confuse, and
  why the screen in front of us outranks the spec.)
- Kit's first editing instructions assumed the Ladder file was already open
  in the editor. It wasn't - the editor was on a seed script. Fixed by
  opening the exact file from the terminal with code, avoiding the
  lookalike picker entirely.
- The verification grep earned its keep: after the label and description
  were fixed, it caught a third carrier of the Test name - the flow's
  interview label - that no one had predicted. Fixed, re-grepped to
  silence, then deployed.

## State at the end of this session

- Dormancy Daily Ladder V16: ACTIVE, Daily 2:00 AM Pacific, first run
  Dec 29, 2026. Part 1 warn + Part 2 escalate, proven twice.
- Dormancy Daily Ladder Test V3: deactivated, kept for history.
- Dormancy Rule (Default): Warning 45, Manager Notice 60, Freeze Grace 7,
  Deactivate After Freeze 30 - production values in org and repo alike.
- Repo: commit 80fc950 on main, pushed. Test flow files untracked locally.

## Next: Part 3

Reassign Records screen flow and case-layout button; freeze stage (day 67,
needs the DormancyFreezeAction Apex); deactivate stage (day 97, backstop
transfer); one proof run per stage. Then the deck and the walkthrough.
