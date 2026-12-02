// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-copycompany-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); objects of LtCsObjects.al
// Probe (al-runner issue 9687): what a subscriber of the Company insert events can do while Database.CopyCompany raises them: change Rec, raise an
//   error, read the new company and its rows, write a table, commit, insert a company itself. One copy per test codeunit (a second copy in one
//   session did not complete on BC 29.0, see Y22CopyCompany.al), with company names no other test uses.
//   Each test observes the subscriber's own log, the result of the copy, and the state of the new company afterwards.
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers (standalone app, same values on all three); the corpus CI matrix checks them again.
// Facts, in plain words:
//   A change of Rec in the Before event is kept (Display Name, Business Profile Id, Evaluation Company); a changed Name makes the company appear
//   under the new name and the After event gets that Rec. An error in either event ends the copy with that error and leaves no new company. In the
//   Before event the new company does not exist yet (Company.Get is false, a read of its rows raises "The company ... does not exist" and ends the copy);
//   in the After event both are readable (the rows are already copied). A table written in either event stays; a Commit does not raise.
//   A Rec.Modify() in the After event is kept. A Company inserted in the After event raises both events itself, with RunTrigger false (a plain Insert()).
// BC versions: 27 - 29

codeunit 80265 "LT CS Mode 00"
{
    Subtype = Test;

    [Test]
    procedure Before_LogOnly()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "LT CS Mode Steps";
    begin
        Steps.CopyWith(Observer, 0, '', '');
        Observer.Expect('copy', 'no error');
        Observer.Expect('log', 'before LT CS M0 Dst;after LT CS M0 Dst;');
        Observer.Expect('destination exists', 'Yes');
        Observer.Expect('destination display name', '');
        Observer.Expect('destination business profile id', '');
        Observer.Expect('destination evaluation', 'Yes');
        Observer.Expect('destination rows', '1');
        Observer.Expect('renamed exists', 'No');
        Observer.Expect('nested exists', 'No');
        Observer.Expect('table log rows', '0');
        Observer.Verify();
    end;
}

codeunit 80266 "LT CS Mode 01"
{
    Subtype = Test;

    [Test]
    procedure Before_SetsDisplayName()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "LT CS Mode Steps";
    begin
        Steps.CopyWith(Observer, 1, 'set display name', '');
        Observer.Expect('copy', 'no error');
        Observer.Expect('log', 'before LT CS M1 Dst;after LT CS M1 Dst;');
        Observer.Expect('destination exists', 'Yes');
        Observer.Expect('destination display name', 'LT CS set in before');
        Observer.Expect('destination business profile id', '');
        Observer.Expect('destination evaluation', 'Yes');
        Observer.Expect('destination rows', '1');
        Observer.Expect('renamed exists', 'No');
        Observer.Expect('nested exists', 'No');
        Observer.Expect('table log rows', '0');
        Observer.Verify();
    end;
}

codeunit 80267 "LT CS Mode 02"
{
    Subtype = Test;

    [Test]
    procedure Before_RaisesError()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "LT CS Mode Steps";
    begin
        Steps.CopyWith(Observer, 2, 'error', '');
        Observer.Expect('copy|text', 'LT CS before error');
        Observer.Expect('copy|code', 'Dialog');
        Observer.Expect('log', 'before LT CS M2 Dst;');
        Observer.Expect('destination exists', 'No');
        Observer.Expect('destination rows', '-1');
        Observer.Expect('renamed exists', 'No');
        Observer.Expect('nested exists', 'No');
        Observer.Expect('table log rows', '0');
        Observer.Verify();
    end;
}

codeunit 80268 "LT CS Mode 03"
{
    Subtype = Test;

    [Test]
    procedure Before_ReadsRows()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "LT CS Mode Steps";
    begin
        Steps.CopyWith(Observer, 3, 'read rows', '');
        Observer.Expect('copy|text', 'The company "LT CS M3 Dst" does not exist.');
        Observer.Expect('copy|code', 'DB:RecordNotFound');
        Observer.Expect('log', 'before LT CS M3 Dst;');
        Observer.Expect('destination exists', 'No');
        Observer.Expect('destination rows', '-1');
        Observer.Expect('renamed exists', 'No');
        Observer.Expect('nested exists', 'No');
        Observer.Expect('table log rows', '0');
        Observer.Verify();
    end;
}

codeunit 80269 "LT CS Mode 04"
{
    Subtype = Test;

    [Test]
    procedure Before_ReadsCompany()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "LT CS Mode Steps";
    begin
        Steps.CopyWith(Observer, 4, 'read company', '');
        Observer.Expect('copy', 'no error');
        Observer.Expect('log', 'before LT CS M4 Dst;company get No;after LT CS M4 Dst;');
        Observer.Expect('destination exists', 'Yes');
        Observer.Expect('destination display name', '');
        Observer.Expect('destination business profile id', '');
        Observer.Expect('destination evaluation', 'Yes');
        Observer.Expect('destination rows', '1');
        Observer.Expect('renamed exists', 'No');
        Observer.Expect('nested exists', 'No');
        Observer.Expect('table log rows', '0');
        Observer.Verify();
    end;
}

codeunit 80270 "LT CS Mode 05"
{
    Subtype = Test;

    [Test]
    procedure Before_WritesTable()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "LT CS Mode Steps";
    begin
        Steps.CopyWith(Observer, 5, 'write table', '');
        Observer.Expect('copy', 'no error');
        Observer.Expect('log', 'before LT CS M5 Dst;after LT CS M5 Dst;');
        Observer.Expect('destination exists', 'Yes');
        Observer.Expect('destination display name', '');
        Observer.Expect('destination business profile id', '');
        Observer.Expect('destination evaluation', 'Yes');
        Observer.Expect('destination rows', '1');
        Observer.Expect('renamed exists', 'No');
        Observer.Expect('nested exists', 'No');
        Observer.Expect('table log rows', '1');
        Observer.Verify();
    end;
}

codeunit 80271 "LT CS Mode 06"
{
    Subtype = Test;

    [Test]
    procedure Before_Commits()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "LT CS Mode Steps";
    begin
        Steps.CopyWith(Observer, 6, 'commit', '');
        Observer.Expect('copy', 'no error');
        Observer.Expect('log', 'before LT CS M6 Dst;after LT CS M6 Dst;');
        Observer.Expect('destination exists', 'Yes');
        Observer.Expect('destination display name', '');
        Observer.Expect('destination business profile id', '');
        Observer.Expect('destination evaluation', 'Yes');
        Observer.Expect('destination rows', '1');
        Observer.Expect('renamed exists', 'No');
        Observer.Expect('nested exists', 'No');
        Observer.Expect('table log rows', '0');
        Observer.Verify();
    end;
}

codeunit 80272 "LT CS Mode 07"
{
    Subtype = Test;

    [Test]
    procedure Before_SetsBusinessProfileId()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "LT CS Mode Steps";
    begin
        Steps.CopyWith(Observer, 7, 'set profile', '');
        Observer.Expect('copy', 'no error');
        Observer.Expect('log', 'before LT CS M7 Dst;after LT CS M7 Dst;');
        Observer.Expect('destination exists', 'Yes');
        Observer.Expect('destination display name', '');
        Observer.Expect('destination business profile id', 'LT CS profile');
        Observer.Expect('destination evaluation', 'Yes');
        Observer.Expect('destination rows', '1');
        Observer.Expect('renamed exists', 'No');
        Observer.Expect('nested exists', 'No');
        Observer.Expect('table log rows', '0');
        Observer.Verify();
    end;
}

codeunit 80273 "LT CS Mode 08"
{
    Subtype = Test;

    [Test]
    procedure Before_SetsName()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "LT CS Mode Steps";
    begin
        Steps.CopyWith(Observer, 8, 'set name', '');
        Observer.Expect('copy', 'no error');
        Observer.Expect('log', 'before LT CS M8 Dst;after LT CS Renamed;');
        Observer.Expect('destination exists', 'No');
        Observer.Expect('destination rows', '-1');
        Observer.Expect('renamed exists', 'Yes');
        Observer.Expect('nested exists', 'No');
        Observer.Expect('table log rows', '0');
        Observer.Verify();
    end;
}

codeunit 80274 "LT CS Mode 09"
{
    Subtype = Test;

    [Test]
    procedure Before_SetsEvaluationCompany()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "LT CS Mode Steps";
    begin
        Steps.CopyWith(Observer, 9, 'set evaluation', '');
        Observer.Expect('copy', 'no error');
        Observer.Expect('log', 'before LT CS M9 Dst;after LT CS M9 Dst;');
        Observer.Expect('destination exists', 'Yes');
        Observer.Expect('destination display name', '');
        Observer.Expect('destination business profile id', '');
        Observer.Expect('destination evaluation', 'No');
        Observer.Expect('destination rows', '1');
        Observer.Expect('renamed exists', 'No');
        Observer.Expect('nested exists', 'No');
        Observer.Expect('table log rows', '0');
        Observer.Verify();
    end;
}

codeunit 80275 "LT CS Mode 10"
{
    Subtype = Test;

    [Test]
    procedure After_RaisesError()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "LT CS Mode Steps";
    begin
        Steps.CopyWith(Observer, 10, '', 'error');
        Observer.Expect('copy|text', 'LT CS after error');
        Observer.Expect('copy|code', 'Dialog');
        Observer.Expect('log', 'before LT CS M10 Dst;after LT CS M10 Dst;');
        Observer.Expect('destination exists', 'No');
        Observer.Expect('destination rows', '-1');
        Observer.Expect('renamed exists', 'No');
        Observer.Expect('nested exists', 'No');
        Observer.Expect('table log rows', '0');
        Observer.Verify();
    end;
}

codeunit 80276 "LT CS Mode 11"
{
    Subtype = Test;

    [Test]
    procedure After_ReadsRows()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "LT CS Mode Steps";
    begin
        Steps.CopyWith(Observer, 11, '', 'read rows');
        Observer.Expect('copy', 'no error');
        Observer.Expect('log', 'before LT CS M11 Dst;after LT CS M11 Dst;rows in LT CS M11 Dst 1;');
        Observer.Expect('destination exists', 'Yes');
        Observer.Expect('destination display name', '');
        Observer.Expect('destination business profile id', '');
        Observer.Expect('destination evaluation', 'Yes');
        Observer.Expect('destination rows', '1');
        Observer.Expect('renamed exists', 'No');
        Observer.Expect('nested exists', 'No');
        Observer.Expect('table log rows', '0');
        Observer.Verify();
    end;
}

codeunit 80277 "LT CS Mode 12"
{
    Subtype = Test;

    [Test]
    procedure After_ReadsCompany()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "LT CS Mode Steps";
    begin
        Steps.CopyWith(Observer, 12, '', 'read company');
        Observer.Expect('copy', 'no error');
        Observer.Expect('log', 'before LT CS M12 Dst;after LT CS M12 Dst;company get Yes ;');
        Observer.Expect('destination exists', 'Yes');
        Observer.Expect('destination display name', '');
        Observer.Expect('destination business profile id', '');
        Observer.Expect('destination evaluation', 'Yes');
        Observer.Expect('destination rows', '1');
        Observer.Expect('renamed exists', 'No');
        Observer.Expect('nested exists', 'No');
        Observer.Expect('table log rows', '0');
        Observer.Verify();
    end;
}

codeunit 80278 "LT CS Mode 13"
{
    Subtype = Test;

    [Test]
    procedure After_WritesTable()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "LT CS Mode Steps";
    begin
        Steps.CopyWith(Observer, 13, '', 'write table');
        Observer.Expect('copy', 'no error');
        Observer.Expect('log', 'before LT CS M13 Dst;after LT CS M13 Dst;');
        Observer.Expect('destination exists', 'Yes');
        Observer.Expect('destination display name', '');
        Observer.Expect('destination business profile id', '');
        Observer.Expect('destination evaluation', 'Yes');
        Observer.Expect('destination rows', '1');
        Observer.Expect('renamed exists', 'No');
        Observer.Expect('nested exists', 'No');
        Observer.Expect('table log rows', '1');
        Observer.Verify();
    end;
}

codeunit 80279 "LT CS Mode 14"
{
    Subtype = Test;

    [Test]
    procedure After_Commits()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "LT CS Mode Steps";
    begin
        Steps.CopyWith(Observer, 14, '', 'commit');
        Observer.Expect('copy', 'no error');
        Observer.Expect('log', 'before LT CS M14 Dst;after LT CS M14 Dst;');
        Observer.Expect('destination exists', 'Yes');
        Observer.Expect('destination display name', '');
        Observer.Expect('destination business profile id', '');
        Observer.Expect('destination evaluation', 'Yes');
        Observer.Expect('destination rows', '1');
        Observer.Expect('renamed exists', 'No');
        Observer.Expect('nested exists', 'No');
        Observer.Expect('table log rows', '0');
        Observer.Verify();
    end;
}

codeunit 80280 "LT CS Mode 15"
{
    Subtype = Test;

    [Test]
    procedure After_ModifiesRec()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "LT CS Mode Steps";
    begin
        Steps.CopyWith(Observer, 15, '', 'modify');
        Observer.Expect('copy', 'no error');
        Observer.Expect('log', 'before LT CS M15 Dst;after LT CS M15 Dst;modify Yes;');
        Observer.Expect('destination exists', 'Yes');
        Observer.Expect('destination display name', 'LT CS set in after');
        Observer.Expect('destination business profile id', '');
        Observer.Expect('destination evaluation', 'Yes');
        Observer.Expect('destination rows', '1');
        Observer.Expect('renamed exists', 'No');
        Observer.Expect('nested exists', 'No');
        Observer.Expect('table log rows', '0');
        Observer.Verify();
    end;
}

codeunit 80281 "LT CS Mode 16"
{
    Subtype = Test;

    [Test]
    procedure After_InsertsAnotherCompany()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "LT CS Mode Steps";
    begin
        Steps.CopyWith(Observer, 16, '', 'nested');
        Observer.Expect('copy', 'no error');
        Observer.Expect('log', 'before LT CS M16 Dst;after LT CS M16 Dst;before LT CS Nested;after LT CS Nested;nested No;');
        Observer.Expect('destination exists', 'Yes');
        Observer.Expect('destination display name', '');
        Observer.Expect('destination business profile id', '');
        Observer.Expect('destination evaluation', 'Yes');
        Observer.Expect('destination rows', '1');
        Observer.Expect('renamed exists', 'No');
        Observer.Expect('nested exists', 'Yes');
        Observer.Expect('table log rows', '0');
        Observer.Verify();
    end;
}
