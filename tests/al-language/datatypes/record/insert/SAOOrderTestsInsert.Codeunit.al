// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); SAO Log (63000, SingleInstance, used by SAO Order Tests only)
// Probe (al-runner issue 9772): several table extensions of ONE app on one table. Each declares OnBeforeValidate and
//   OnAfterValidate in modify() of two base fields (one with, one without an OnValidate of the table) and all twelve table
//   triggers (OnBeforeInsert, OnInsert, OnAfterInsert and the same for Modify, Delete, Rename). Per table the object id
//   order, the object name order and the file order of the extensions disagree in a different way, so the logged order
//   tells which one BC follows. Written against local BC 27.5, 28.5 and 29.0 containers; the corpus CI matrix checks it.
// BC versions: 27, 28, 29

codeunit 56832 "SAO Order Tests Insert"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "SAO Log";

    [Test]
    procedure T1_Insert_RunTrigger()
    var
        R: Record "SAO T1 Id Vs Name File";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll();
        R.Init();
        R.Code := 'A';
        R.Insert(false);
        Log.Reset();
        R.Code := 'B';
        R.Insert(true);
        Observer.Observe('log', Log.Get());
        Observer.Expect('log', '63010-beforeInsert;63011-beforeInsert;base-insert;63010-insert;63011-insert;63010-afterInsert;63011-afterInsert');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Insert_RunTrigger()
    var
        R: Record "SAO T2 Id Name Vs File";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll();
        R.Init();
        R.Code := 'A';
        R.Insert(false);
        Log.Reset();
        R.Code := 'B';
        R.Insert(true);
        Observer.Observe('log', Log.Get());
        Observer.Expect('log', '63012-beforeInsert;63013-beforeInsert;base-insert;63012-insert;63013-insert;63012-afterInsert;63013-afterInsert');
        Observer.Verify();
    end;

    [Test]
    procedure T3_Insert_RunTrigger()
    var
        R: Record "SAO T3 Id File Vs Name";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll();
        R.Init();
        R.Code := 'A';
        R.Insert(false);
        Log.Reset();
        R.Code := 'B';
        R.Insert(true);
        Observer.Observe('log', Log.Get());
        Observer.Expect('log', '63014-beforeInsert;63015-beforeInsert;base-insert;63014-insert;63015-insert;63014-afterInsert;63015-afterInsert');
        Observer.Verify();
    end;

    [Test]
    procedure T4_Insert_RunTrigger()
    var
        R: Record "SAO T4 Three";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll();
        R.Init();
        R.Code := 'A';
        R.Insert(false);
        Log.Reset();
        R.Code := 'B';
        R.Insert(true);
        Observer.Observe('log', Log.Get());
        Observer.Expect('log', '63016-beforeInsert;63017-beforeInsert;63018-beforeInsert;base-insert;63016-insert;63017-insert;63018-insert;63016-afterInsert;63017-afterInsert;63018-afterInsert');
        Observer.Verify();
    end;
}
