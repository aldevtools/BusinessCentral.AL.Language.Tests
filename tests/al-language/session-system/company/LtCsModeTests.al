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
    procedure Before_RaisesError()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "LT CS Mode Steps";
    begin
        Steps.CopyWith(Observer, 0, 'error', '');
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
        Observer.Verify();
    end;
}

codeunit 80271 "LT CS Mode 06"
{
    Subtype = Test;

    // A Company inserted in the After event: the copy ends with the server's rolled-back transaction error.
    [Test]
    procedure After_InsertsAnotherCompany()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT CS Helper";
        Subs: Codeunit "LT CS Mode Subs";
        Company: Record Company;
        Copied: Boolean;
    begin
        Helper.DropCompany('LT CS M6 Src');
        Helper.DropCompany('LT CS M6 Dst');
        Helper.DropCompany('LT CS Nested');
        Helper.MakeSource('LT CS M6 Src');
        Commit();
        Subs.SetModes('', 'nested');
        BindSubscription(Subs);
        asserterror Copied := Helper.CopyIt('LT CS M6 Src', 'LT CS M6 Dst');
        UnbindSubscription(Subs);
        Observer.ObserveError('copy');
        Observer.Observe('log', Subs.GetLog());
        Observer.Observe('destination exists', Format(Company.Get('LT CS M6 Dst')));
        Observer.Observe('nested exists', Format(Company.Get('LT CS Nested')));
        Helper.DropCompany('LT CS M6 Src');
        Helper.DropCompany('LT CS M6 Dst');
        Helper.DropCompany('LT CS Nested');
        Commit();
        Observer.Verify();
    end;
}
