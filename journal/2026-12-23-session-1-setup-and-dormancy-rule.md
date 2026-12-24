# Use It or Lose It — Build Journal
## Session 1 — Wed Dec 23, 2026 — Project setup and the Dormancy Rule

### What we built today
1. A brand-new Salesforce Developer Edition org, just for this app.
2. A local project on this PC named dormant-user-lifecycle.
3. A connection ("authorization") between the project and the org, so code
   and configuration can move between them.
4. Started the app's configuration table, called Dormancy Rule.

### How, and why each step matters
- WHY A FRESH ORG: This app reads and changes real user records (it can
  freeze and deactivate users). Building it in a throwaway org means no
  real person can ever be hurt while we experiment.
- THE EMAIL TRICK: We signed up with daniel.cadwell+useitorloseit@proton.me.
  Anything after the "+" is a label — the mail still lands in the main
  Proton inbox, but Salesforce treats it as a different address. That is
  how you can own many free orgs with one inbox.
- THE PROJECT: "sf project generate" creates the standard folder layout
  Salesforce expects. Everything we build lives as files in this project
  first, then gets sent ("deployed") to the org. Files first means the
  work is backed up, reviewable, and rebuildable in a new org.
- THE AUTHORIZATION: "sf org login web" links this PC to the org. The
  alias "useItOrLoseIt" is just a nickname so we never type the long
  username. Our first attempt timed out — the command only waits a few
  minutes for you to finish in the browser. Lesson: run it, then complete
  the browser step immediately.
- THE DORMANCY RULE: Instead of hard-coding numbers like "warn at 45 days"
  inside the automation, we store every number in one settings record.
  An admin can later retune the whole app by editing that one record,
  without touching the automation. This pattern is called Custom Metadata,
  and it is the professional way to build adjustable automation.


ERROR: A wall of red "The term 'ERROR:' is not recognized as the name of
a cmdlet" messages in PowerShell.
WHAT WE RAN INTO: The journal entry text was pasted into the VS Code
terminal. PowerShell tried to execute every English sentence as a command.
WHY WE THOUGHT WE WERE RIGHT: The text was in a code block in chat, and
code blocks have always meant "paste into the terminal" in our sessions.
WHY IT FAILED ANYWAY: Journal entries are prose for a file, not commands.
A code block is just a copy container — WHERE you paste decides what
happens. Terminal = commands. Editor = files.
THE FIX: Open the file in the editor first, click into the text area,
then paste. From now on Kit labels every block: TERMINAL or FILE.

## Step 1 — The Dormancy Rule (Custom Metadata Type)

### What we built
A configuration table named Dormancy Rule (API name Dormancy_Rule__mdt)
with 15 fields, plus one record named "Default" holding the production
values: warn at 45 days, escalate at 60, freeze 7 days after that
(day 67), deactivate 30 days after the freeze (day 97).

### Why it is built this way
- WHY A TABLE INSTEAD OF NUMBERS IN THE AUTOMATION: If "45" were typed
  inside the Flow, changing it later means editing and re-testing the
  Flow. In this table, an admin changes one number on one record and the
  whole app follows. Configuration in data, behavior in automation.
- WHY THE TEMPLATE NAMES LIVE HERE TOO: The Flow reads which email
  template to send from this record instead of naming templates itself,
  so a client can point the app at their own branded templates without
  touching the automation.
- THE FIELDS GROUP INTO FOUR JOBS: the ladder numbers (4 day fields),
  the safety routing (Admin Fallback Email, Audience Notice Enabled),
  the backstops (Mode, Default Owner, Case Queue), and the six template
  name fields.
- THE ADMIN FALLBACK EMAIL uses the plus address
  daniel.cadwell+useitorloseit@proton.me. Mail to a plus address lands
  in the same inbox, but the address itself tags the mail as coming from
  this app, so a Proton filter can file it into its own folder later.
- THE TWO BLANK FIELDS ARE INTENTIONAL: Backstop Default Owner is only
  read when Backstop Mode = DefaultOwner (ours is Actor). Backstop Case
  Queue is an optional detour for Cases only. Blank is a real setting,
  not a missed step.

### Mistakes and fixes
ERROR: On the first field, the API name "Warning_Days__c" was typed into
the Field Label box.
WHAT WE RAN INTO: Label and Field Name are two different things. The
Label is the human name ("Warning Days"); the Field Name is the machine
name the code uses. Salesforce suggests the Field Name from the Label,
so a wrong Label poisons both.
WHY WE THOUGHT WE WERE RIGHT: The spec lists label and API name side by
side on one line; grabbing the wrong one is a one-glance mistake.
THE FIX: Label = "Warning Days", Field Name = Warning_Days__c. Rule
going forward: type the Label first, then CHECK the suggested Field
Name before saving.

ERROR: The Template Freeze Notice field was created with its own
description text as the label, producing a field named
API_name_of_the_email_template_sent_to_t__c.
WHAT WE RAN INTO: A paste landed in the Label box instead of the
Description box. It was caught by reading the field list in a screenshot
and noticing one name that matched no spec entry.
WHY IT COULD NOT JUST BE RENAMED: A field's API name cannot be edited
after creation — Salesforce locks it, because other components may
already reference it.
THE FIX: Delete the bad field and recreate it correctly as
Template_Freeze_Notice__c. Deleting was safe because no records or
automation referenced it yet. Lesson: review the field list after every
batch; a wrong name is cheap on day one and expensive later.

ERROR: The field count came up 14 instead of 15 — Backstop Case Queue
was never created.
WHAT WE RAN INTO: It was the first field of batch 2 and got skipped in
the rhythm of the batch.
THE FIX: Added it, then verified by counting the list against the spec:
15 of 15. Lesson: always close a batch with a count check.

ERROR (repeat): Journal text pasted into the PowerShell terminal a
second time, same wall of red "not recognized" errors.
WHY IT HAPPENED AGAIN: The chat code block looks identical whether it
holds commands or prose. The paste target was chosen by habit, not by
checking the label.
THE FIX THAT STICKS: Kit now labels every block TERMINAL or FILE in
bold above it. Read the label before pasting. Terminal = commands only.
Editor = everything else.





