// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-copycompany-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); objects of LtCsObjects.al
// Probe (al-runner issue 9687): what a subscriber of the Company insert events can do while Database.CopyCompany raises them: change Rec, raise an
//   error, read the new company and its rows, write a table, commit, insert a company itself. One copy per test codeunit (a second copy in one
//   session did not complete on BC 29.0, see Y22CopyCompany.al), with company names no other test uses.
//   Each test observes the subscriber's own log, the result of the copy, and the state of the new company afterwards.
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
    end;
}
