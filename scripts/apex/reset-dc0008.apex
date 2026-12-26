// Reset DC-0008 to its pre-warning state so the real scheduled run can fire
// the Warn Due path again and prove a live email send. (Debug runs do not
// send email, so the first pass proved the logic but not the delivery.)
// We fetch the one case by name, put its Stage back to Detected, and clear
// the Warning Sent Date so the before/after evidence is unambiguous.
Dormancy_Case__c c = [SELECT Id, Stage__c, Warning_Sent_Date__c FROM Dormancy_Case__c WHERE Name = 'DC-0008'];
c.Stage__c = 'Detected';
c.Warning_Sent_Date__c = null;
update c;
System.debug('DC-0008 reset complete.');
