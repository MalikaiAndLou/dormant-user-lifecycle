# Session 4 - 2026-12-23 - The six email templates

## What I built

Created the Dormancy folder for Classic email templates (accessible by
all users, Read Only - everyone can use the templates, nobody can edit
them) and six Custom (HTML, no letterhead) templates in it, all marked
Available For Use, with names matching the six Template fields on the
Dormancy Rule Default record exactly:

1. Dormancy_User_Warning - stage 1, day 45, to the dormant user.
2. Dormancy_User_Final_Notice - stage 2, day 60, to the dormant user.
3. Dormancy_Actor_Action - stage 2, day 60, to the actor. The money
   email: records counts and the link to the Dormancy Case.
4. Dormancy_Audience_Awareness - stage 2, day 60, to the skip-level
   audience. Awareness only.
5. Dormancy_Freeze_Notice - stage 3, day 67, to the actor.
6. Dormancy_Deactivation_Report - stage 4, day 97, to the actor and
   the Admin Fallback Email. The final report.

Merge fields in the bodies read off the Dormancy Case
({!Dormancy_Case__c.<field>}) with {!Receiving_User.FirstName} for the
recipient's greeting. A lookup field merge ({!...Dormant_User__c})
renders the related record's name, which is how the subjects carry the
user's name.

## Mistakes and lessons

1. Template folders have no Description field. The spec asked for a
   folder description carrying the rename warning; the New Folder page
   has no such field. The warning lives in the spec and this journal
   instead. Spec assumption, not a build error.

2. The "Copy text from HTML version" button is on Step 4 of the
   template wizard, not Step 3. I looked for it below the HTML body on
   Step 3 because that is where it was first suggested to me, and it is
   not there. The wizard's flow is: Step 3 = HTML version, Step 4 =
   text version, and the button sits at the top of Step 4. Clicking it
   produces a clean text twin: tags stripped, merge fields intact.

3. The HTML Preview pane can show a Firefox error ("will not allow"
   the page to be framed) while the template is perfectly fine. That
   is the browser refusing to frame a page from another Salesforce
   host - a preview-pane problem, not a template problem. The Plain
   Text Preview underneath renders correctly and proves the content.
   The honest render test is a real sent email, not the preview pane.

4. Available For Use was left unchecked on the Final Notice template
   at first. Unchecked means draft: the Flow cannot use it. I caught
   it on the template detail page, fixed it with Edit Properties, and
   verified the rest in the folder list view, which shows Available
   For Use as a checkmark column - that list is the reliable count
   check for this step: six rows, six checkmarks.

## State at end of session

Step 4 complete: folder + six templates, names matching the metadata.
Next: retrieve and commit, then Step 5 - the Apex freeze action.

