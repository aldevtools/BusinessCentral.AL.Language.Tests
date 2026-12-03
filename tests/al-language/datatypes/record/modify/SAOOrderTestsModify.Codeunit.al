// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); SAO Log (63000, SingleInstance, used by SAO Order Tests only)
// Probe (al-runner issue 9772): several table extensions of ONE app on one table. Each declares OnBeforeValidate and
//   OnAfterValidate in modify() of two base fields (one with, one without an OnValidate of the table) and all twelve table
//   triggers (OnBeforeInsert, OnInsert, OnAfterInsert and the same for Modify, Delete, Rename). Per table the object id
//   order, the object name order and the file order of the extensions disagree in a different way, so the logged order
//   tells which one BC follows. Written against local BC 27.5, 28.5 and 29.0 containers; the corpus CI matrix checks it.
// BC versions: 27, 28, 29

codeunit 56833 "SAO Order Tests Modify"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "SAO Log";

    [Test]
    procedure T1_Modify_RunTrigger()
    var
        R: Record "SAO T1 Id Vs Name File";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll();
        R.Init();
        R.Code := 'A';
        R.Insert(false);
        Log.Reset();
        R.Plain := 'x';
        R.Modify(true);
        Observer.Observe('log', Log.Get());
        Observer.Expect('log', '63010-beforeModify;63011-beforeModify;base-modify;63010-modify;63011-modify;63010-afterModify;63011-afterModify');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Modify_RunTrigger()
    var
        R: Record "SAO T2 Id Name Vs File";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll();
        R.Init();
        R.Code := 'A';
        R.Insert(false);
        Log.Reset();
        R.Plain := 'x';
        R.Modify(true);
        Observer.Observe('log', Log.Get());
        Observer.Expect('log', '63012-beforeModify;63013-beforeModify;base-modify;63012-modify;63013-modify;63012-afterModify;63013-afterModify');
        Observer.Verify();
    end;

    [Test]
    procedure T3_Modify_RunTrigger()
    var
        R: Record "SAO T3 Id File Vs Name";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll();
        R.Init();
        R.Code := 'A';
        R.Insert(false);
        Log.Reset();
        R.Plain := 'x';
        R.Modify(true);
        Observer.Observe('log', Log.Get());
        Observer.Expect('log', '63014-beforeModify;63015-beforeModify;base-modify;63014-modify;63015-modify;63014-afterModify;63015-afterModify');
        Observer.Verify();
    end;

    [Test]
    procedure T4_Modify_RunTrigger()
    var
        R: Record "SAO T4 Three";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll();
        R.Init();
        R.Code := 'A';
        R.Insert(false);
        Log.Reset();
        R.Plain := 'x';
        R.Modify(true);
        Observer.Observe('log', Log.Get());
        Observer.Expect('log', '63016-beforeModify;63017-beforeModify;63018-beforeModify;base-modify;63016-modify;63017-modify;63018-modify;63016-afterModify;63017-afterModify;63018-afterModify');
        Observer.Verify();
    end;
}
