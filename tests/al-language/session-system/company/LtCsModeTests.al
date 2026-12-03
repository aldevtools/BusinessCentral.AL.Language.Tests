// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-copycompany-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); objects of LtCsObjects.al
// Probe (al-runner issue 9687): what a subscriber of the Company insert events can do while Database.CopyCompany raises them: change Rec, raise an
//   error, read the new company and its rows, write a table, commit, modify Rec. One copy per test codeunit (a second copy in one session did not
//   complete on BC 29.0, see Y22CopyCompany.al), with company names no other test uses. A copy takes about two minutes in this app (every company
//   table of every app is copied), so each codeunit combines the effects that do not disturb each other; the log of the subscriber says which came when.
//   Not asserted: a Company inserted in the After event. On the full app it ended in "Transaction was rolled back by the server." (27.5, 28.5), in no
//   error (27.5 with asserterror), and in "database command was cancelled" (29.0): no stable result.
// Probe: written against local BC 27.5, 28.5 and 29.0 (the same values on all three); the corpus CI matrix checks them again.
// Facts, in plain words:
//   A change of Rec in the Before event is kept (Display Name, Business Profile Id, Evaluation Company); a changed Name makes the company appear
//   under the new name and the After event gets that Rec. An error in either event ends the copy with that error and leaves no new company. In the
//   Before event the new company does not exist yet (Company.Get is false, a read of its rows raises "The company ... does not exist" and ends the copy);
//   in the After event both are readable (the rows are already copied). A table written in either event stays; a Commit does not raise.
//   A Rec.Modify() in the After event is kept.
// BC versions: 27 - 29

codeunit 80265 "LT CS Mode 00"
{
    Subtype = Test;

    [Test]
    procedure Before_RaisesError()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "LT CS Mode Steps";
    begin
        Steps.CopyWith(Observer, 0, 'error', '');
        Observer.Expect('copy|text', 'LT CS before error');
        Observer.Expect('copy|code', 'Dialog');
        Observer.Expect('log', 'before LT CS M0 Dst;');
        Observer.Expect('destination exists', 'No');
        Observer.Expect('destination rows', '-1');
        Observer.Expect('renamed exists', 'No');
        Observer.Expect('nested exists', 'No');
        Observer.Expect('table log rows', '0');
        Observer.Expect('table log lines', '');
        Observer.Verify();
    end;
}

codeunit 80266 "LT CS Mode 01"
{
    Subtype = Test;

    [Test]
    procedure After_RaisesError()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "LT CS Mode Steps";
    begin
        Steps.CopyWith(Observer, 1, '', 'error');
        Observer.Expect('copy|text', 'LT CS after error');
        Observer.Expect('copy|code', 'Dialog');
        Observer.Expect('log', 'before LT CS M1 Dst;after LT CS M1 Dst;');
        Observer.Expect('destination exists', 'No');
        Observer.Expect('destination rows', '-1');
        Observer.Expect('renamed exists', 'No');
        Observer.Expect('nested exists', 'No');
        Observer.Expect('table log rows', '0');
        Observer.Expect('table log lines', '');
        Observer.Verify();
    end;
}

codeunit 80267 "LT CS Mode 02"
{
    Subtype = Test;

    [Test]
    procedure Before_ReadsRows()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "LT CS Mode Steps";
    begin
        Steps.CopyWith(Observer, 2, 'read rows', '');
        Observer.Expect('copy|text', 'The company "LT CS M2 Dst" does not exist.');
        Observer.Expect('copy|code', 'DB:RecordNotFound');
        Observer.Expect('log', 'before LT CS M2 Dst;');
        Observer.Expect('destination exists', 'No');
        Observer.Expect('destination rows', '-1');
        Observer.Expect('renamed exists', 'No');
        Observer.Expect('nested exists', 'No');
        Observer.Expect('table log rows', '0');
        Observer.Expect('table log lines', '');
        Observer.Verify();
    end;
}

codeunit 80268 "LT CS Mode 03"
{
    Subtype = Test;

    [Test]
    procedure Before_AllEffects()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "LT CS Mode Steps";
    begin
        Steps.CopyWith(Observer, 3, 'set display name;set profile;set evaluation;read company;write table;commit', 'read company;read rows;write table;commit');
        Observer.Expect('copy', 'no error');
        Observer.Expect('log', 'before LT CS M3 Dst;company get No;after LT CS M3 Dst;rows in LT CS M3 Dst 1;company get Yes LT CS set in before;');
        Observer.Expect('destination exists', 'Yes');
        Observer.Expect('destination display name', 'LT CS set in before');
        Observer.Expect('destination business profile id', 'LT CS profile');
        Observer.Expect('destination evaluation', 'No');
        Observer.Expect('destination rows', '1');
        Observer.Expect('renamed exists', 'No');
        Observer.Expect('nested exists', 'No');
        Observer.Expect('table log rows', '2');
        Observer.Expect('table log lines', 'before;after;');
        Observer.Verify();
    end;
}

codeunit 80269 "LT CS Mode 04"
{
    Subtype = Test;

    [Test]
    procedure Before_SetsName_After_Reads()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "LT CS Mode Steps";
    begin
        Steps.CopyWith(Observer, 4, 'set name', 'read company;read rows');
        Observer.Expect('copy', 'no error');
        Observer.Expect('log', 'before LT CS M4 Dst;after LT CS Renamed;rows in LT CS Renamed 1;company get Yes ;');
        Observer.Expect('destination exists', 'No');
        Observer.Expect('destination rows', '-1');
        Observer.Expect('renamed exists', 'Yes');
        Observer.Expect('nested exists', 'No');
        Observer.Expect('table log rows', '0');
        Observer.Expect('table log lines', '');
        Observer.Verify();
    end;
}

codeunit 80270 "LT CS Mode 05"
{
    Subtype = Test;

    [Test]
    procedure After_ModifiesRec()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "LT CS Mode Steps";
    begin
        Steps.CopyWith(Observer, 5, '', 'modify');
        Observer.Expect('copy', 'no error');
        Observer.Expect('log', 'before LT CS M5 Dst;after LT CS M5 Dst;modify Yes;');
        Observer.Expect('destination exists', 'Yes');
        Observer.Expect('destination display name', 'LT CS set in after');
        Observer.Expect('destination business profile id', '');
        Observer.Expect('destination evaluation', 'Yes');
        Observer.Expect('destination rows', '1');
        Observer.Expect('renamed exists', 'No');
        Observer.Expect('nested exists', 'No');
        Observer.Expect('table log rows', '0');
        Observer.Expect('table log lines', '');
        Observer.Verify();
    end;
}
