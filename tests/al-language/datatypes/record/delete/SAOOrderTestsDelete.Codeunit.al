// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); SAO Log (63000, SingleInstance, used by SAO Order Tests only)
// Probe (al-runner issue 9772): several table extensions of ONE app on one table. Each declares OnBeforeValidate and
//   OnAfterValidate in modify() of two base fields (one with, one without an OnValidate of the table) and all twelve table
//   triggers (OnBeforeInsert, OnInsert, OnAfterInsert and the same for Modify, Delete, Rename). Per table the object id
//   order, the object name order and the file order of the extensions disagree in a different way, so the logged order
//   tells which one BC follows. Written against local BC 27.5, 28.5 and 29.0 containers; the corpus CI matrix checks it.
// BC versions: 27, 28, 29

codeunit 56834 "SAO Order Tests Delete"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "SAO Log";

    [Test]
    procedure T1_Delete_RunTrigger()
    var
        R: Record "SAO T1 Id Vs Name File";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll();
        R.Init();
        R.Code := 'A';
        R.Insert(false);
        Log.Reset();
        R.Delete(true);
        Observer.Observe('log', Log.Get());
        Observer.Expect('log', '63010-beforeDelete;63011-beforeDelete;base-delete;63010-delete;63011-delete;63010-afterDelete;63011-afterDelete');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Delete_RunTrigger()
    var
        R: Record "SAO T2 Id Name Vs File";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll();
        R.Init();
        R.Code := 'A';
        R.Insert(false);
        Log.Reset();
        R.Delete(true);
        Observer.Observe('log', Log.Get());
        Observer.Expect('log', '63012-beforeDelete;63013-beforeDelete;base-delete;63012-delete;63013-delete;63012-afterDelete;63013-afterDelete');
        Observer.Verify();
    end;

    [Test]
    procedure T3_Delete_RunTrigger()
    var
        R: Record "SAO T3 Id File Vs Name";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll();
        R.Init();
        R.Code := 'A';
        R.Insert(false);
        Log.Reset();
        R.Delete(true);
        Observer.Observe('log', Log.Get());
        Observer.Expect('log', '63014-beforeDelete;63015-beforeDelete;base-delete;63014-delete;63015-delete;63014-afterDelete;63015-afterDelete');
        Observer.Verify();
    end;

    [Test]
    procedure T4_Delete_RunTrigger()
    var
        R: Record "SAO T4 Three";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll();
        R.Init();
        R.Code := 'A';
        R.Insert(false);
        Log.Reset();
        R.Delete(true);
        Observer.Observe('log', Log.Get());
        Observer.Expect('log', '63016-beforeDelete;63017-beforeDelete;63018-beforeDelete;base-delete;63016-delete;63017-delete;63018-delete;63016-afterDelete;63017-afterDelete;63018-afterDelete');
        Observer.Verify();
    end;
}
