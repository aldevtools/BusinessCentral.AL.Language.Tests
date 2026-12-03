// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); SAO Log (63000, SingleInstance, used by SAO Order Tests only)
// Probe (al-runner issue 9772): several table extensions of ONE app on one table. Each declares OnBeforeValidate and
//   OnAfterValidate in modify() of two base fields (one with, one without an OnValidate of the table) and all twelve table
//   triggers (OnBeforeInsert, OnInsert, OnAfterInsert and the same for Modify, Delete, Rename). Per table the object id
//   order, the object name order and the file order of the extensions disagree in a different way, so the logged order
//   tells which one BC follows. Written against local BC 27.5, 28.5 and 29.0 containers; the corpus CI matrix checks it.
// BC versions: 27, 28, 29

codeunit 56835 "SAO Order Tests Rename"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "SAO Log";

    [Test]
    procedure T1_Rename()
    var
        R: Record "SAO T1 Id Vs Name File";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll();
        R.Init();
        R.Code := 'A';
        R.Insert(false);
        Log.Reset();
        R.Rename('B');
        Observer.Observe('log', Log.Get());
        Observer.Expect('log', '63010-beforeRename;63011-beforeRename;base-rename;63010-rename;63011-rename;63010-afterRename;63011-afterRename');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Rename()
    var
        R: Record "SAO T2 Id Name Vs File";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll();
        R.Init();
        R.Code := 'A';
        R.Insert(false);
        Log.Reset();
        R.Rename('B');
        Observer.Observe('log', Log.Get());
        Observer.Expect('log', '63012-beforeRename;63013-beforeRename;base-rename;63012-rename;63013-rename;63012-afterRename;63013-afterRename');
        Observer.Verify();
    end;

    [Test]
    procedure T3_Rename()
    var
        R: Record "SAO T3 Id File Vs Name";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll();
        R.Init();
        R.Code := 'A';
        R.Insert(false);
        Log.Reset();
        R.Rename('B');
        Observer.Observe('log', Log.Get());
        Observer.Expect('log', '63014-beforeRename;63015-beforeRename;base-rename;63014-rename;63015-rename;63014-afterRename;63015-afterRename');
        Observer.Verify();
    end;

    [Test]
    procedure T4_Rename()
    var
        R: Record "SAO T4 Three";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll();
        R.Init();
        R.Code := 'A';
        R.Insert(false);
        Log.Reset();
        R.Rename('B');
        Observer.Observe('log', Log.Get());
        Observer.Expect('log', '63016-beforeRename;63017-beforeRename;63018-beforeRename;base-rename;63016-rename;63017-rename;63018-rename;63016-afterRename;63017-afterRename;63018-afterRename');
        Observer.Verify();
    end;
}
