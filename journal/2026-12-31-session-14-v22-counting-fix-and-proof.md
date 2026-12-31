# Session 14 - 2026-12-31 - V22: The Counting Fix — Proven, Active, and the Build Closes

## Where this session started

This morning's live deactivate run (Session 13) did everything it was supposed to do: DC-0008 closed as Deactivated, the seed user was deactivated, and all eight of his records moved to me. But when I opened the case afterward, the "Records still assigned" fields read Cases 2 and 0 for Accounts, Opportunities, Contacts, and Tasks. The transfer was perfect — I verified ownership by query, all eight records were mine. The counters were lying.

That matters more than it sounds. My reasoning, and I stand by it: an admin who opens that case and sees "2" with no way to know whether it's true will distrust the number and go run queries to check. The whole point of this product is to save the admin that work. A counter that has to be verified by hand is worse than no counter. So I chose the full fix, not a patch: true counts before the move, and a recount after it.

## Diagnosis

Kit's first theory was filter divergence between the counting Gets and the transfer Gets. Wrong in mechanism — the panel screenshots killed it. The real cause was two compounding defects in each of the four broken chains (Accounts, Opportunities, Contacts, Tasks; Cases was built right and served as the reference):

1. The counting Get Records was set to store **"Only the first record"** instead of "All records," so it produced no loopable collection.
2. Its Loop was therefore bound to a lookalike collection — the "Owned" collection from the earlier stage's chain — which is empty on the deactivate path, so the counter Assignment never fired.

The log line and the report emails read the same broken counters, which is why they agreed with the case fields: 2 cases, 0 of everything else. One source, three surfaces, all wrong together.

## The fix — V22 (Batch 8)

Built from Kit's consolidated spec; I worked from my Word copy ("Batch 8" V22 counting fix and recount build — five chunks), paste-back verified against the spec before I started. Thirty items:

- **Chunk A1/A2 — repair the four chains.** Each counting Get changed to store All records; each Loop rebound to its own Get's collection. The Loop Deact Accounts panel was screenshot-verified: "Accounts from Get Deact Accounts."
- **Chunk B — recount variables.** Five new Number variables (Remaining_Open_Cases, Remaining_Accounts, Remaining_Open_Opportunities, Remaining_Contacts, Remaining_Open_Tasks), plus five zeroing rows added to Set Deactivate Rule Values alongside the existing counter zeroing.
- **Chunk C — the recount chain.** Fifteen new elements on the path after Update Deact Tasks Owner and before Deactivate Dormant User: for each of the five types, a Get (same filters as the counting Gets) → Loop → Count One assignment. It re-queries what the dormant user still owns after the owner updates, inside the same transaction.
- **Chunk D — rewire the stamp.** Update Case Deactivated's five count fields now read the Remaining_* variables instead of Count_*. The log line and the report emails keep the Count_* variables — now truthful after Chunk A. The case fields answer "what's left," which is what their section title always promised.

Save ledger, each chunk banked before the next began: A1 10:11 AM, A2 10:16 AM, B 10:27 AM, C 11:03 AM, D 11:08 AM.

## Mistakes made in this session

**The collection that wasn't a variable.** In Count One Remaining Opportunity, I picked "Opportunities from Get Remaining Open Opps" — the Get's record collection — in the Variable slot instead of the Remaining_Open_Opportunities variable. The Value field lit up with "Enter a valid value," because you can't Add 1 to a collection. Why I did it: the picker puts the collection and the variable side by side with near-identical names; it's the same lookalike trap that caused the original defect. Fix: cleared the pill and picked the variable (the one with the # icon, under Variables). No harm — the error caught it before save.

**The operator that reset itself.** Re-picking that variable silently flipped the Operator from Add back to Equals. Kit caught it from my screenshot before I closed the panel. Had it saved, every pass through the loop would have set the counter to 1 instead of counting up — the recount would have read 1 no matter how many records were left. Lesson, written down so I don't pay for it twice: after any re-pick inside an Assignment, re-check the Operator before closing.

## Proof

Fixture re-staged from the terminal: seed Dormant reactivated (left frozen — the honest pre-deactivation state), the same eight records re-owned to him, and a fresh case DC-0009 created at Stage Frozen with Freeze Date 2026-11-30, thirty-one days back, past the thirty-day threshold. Actor left blank so the backstop path ran, same as DC-0008.

I activated V22 before running the proof — my call. Tonight's 2:00 AM scheduled run should carry the fixed counters, not V21's broken ones, and Debug runs the same against the active version.

Rollback Debug of V22 against DC-0009, Update Case Deactivated details panel:

- Reassignment Log line: "2026-12-31 17:16:21Z — BACKSTOP at deactivation: **2 cases to Daniel Cadwell; 1 accounts, 2 opportunities, 1 contacts, 2 tasks to Daniel Cadwell. User deactivated.**" True counts — the staged numbers exactly.
- All five count fields stamped from the recount: **0, 0, 0, 0, 0.** After the transfer, nothing was left behind.
- Backstop Applied true; Stage Deactivated; Status Closed - Deactivated.

Then I opened DC-0009's record page — the same surface where I caught the defect this morning. The "before" picture is clean: Frozen, Open, Freeze Date 11/30/2026, all five count fields blank (the rollback run wrote nothing), Backstop Applied unchecked, log empty.

## Decision: leave it armed

DC-0009 stays exactly as staged. Tonight's 2:00 AM scheduled run will process it for real: the seed deactivated by the Apex action under V22, the eight records transferred, and DC-0009 closed with the recount zeros stamped on the case and the true counts in its log — unattended, on the schedule, committed. The debug proved the values; tonight proves them on the record itself, which is the witness an admin would actually look at. Tomorrow morning I check that page first.

## Close of the build

The build is done. The full ladder — warn at 45, escalate at 60, freeze at 67, deactivate at 97 — has run for real, end to end, and as of V22 its audit trail tells the truth: true counts in the log and the emails, and a closed case that shows what was actually left behind. What remains is packaging, and it gets its own journals: the deck, the walkthrough, and the hook videos this afternoon.
