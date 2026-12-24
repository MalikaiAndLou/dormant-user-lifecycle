# Session 3 - 2026-12-23 - User override field and the exemption

## What I built

1. Dormancy_Contact__c on the User object: an optional override for the
   ladder's actor. When it is set on a user (for example to a team lead),
   that person - not the user's manager - receives the stage-2 action
   email and the transfer link. Blank means use User.ManagerId.

2. Custom permission Exempt_from_Dormancy: a named flag. It does nothing
   by itself; the app gives it meaning by checking for it.

3. Permission set Dormancy_Exemptions: contains exactly one thing, the
   Exempt from Dormancy custom permission. Assigned to my own admin user.
   When the scheduled Flow runs later, it checks every user for this
   permission and skips holders completely - no case, no warning, no
   freeze, no deactivation. It exists to protect the people who keep the
   org running: if the ladder ever froze the only admin, nobody would be
   left who could unfreeze anyone. A permission set only ever ADDS to a
   profile, per user, which is why this is the right vehicle - assign it
   person by person, never edit a profile for it.

## The lesson: there is no Lookup field type on the User object

I went to add Dormancy Contact as a Lookup to User, the way the lookups
on Dormancy Case worked, and the data type list had no Lookup
Relationship on it. Why I expected it: every other object offers Lookup.
Why the User object is different: Salesforce reserves user-to-user
references for hierarchy semantics. The user-to-user field type is
Hierarchical Relationship - the type behind Manager and Delegated
Approver. It stores a User Id and reads like a lookup everywhere the
app uses it, so the design did not change; only the field type name did.
Fix: chose Hierarchical Relationship and carried on with the same label,
API name, and description.

## A second, smaller clarification\

On the Custom Permission page there is a section called "Required
Custom Permissions." That is NOT where a permission set gets built or
attached. It means: other permissions that must also be held before
this one counts. I left it empty. The permission set is its own object
(Setup -> Permission Sets), and the connection happens inside the set,
where Exempt from Dormancy is enabled under Custom Permissions.

## State at end of session

Step 3 complete and verified from screenshots: the field exists on User,
the custom permission exists, the permission set contains it, and the
set is assigned to my admin user. Next: retrieve and commit these
pieces, then Step 4 - the six Classic email templates in the Dormancy
folder.