// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); SAO Log (63000, SingleInstance, used by SAO Order Tests only)
// Probe (al-runner issue 9772): several table extensions of ONE app on one table. Each declares OnBeforeValidate and
//   OnAfterValidate in modify() of two base fields (one with, one without an OnValidate of the table) and all twelve table
//   triggers (OnBeforeInsert, OnInsert, OnAfterInsert and the same for Modify, Delete, Rename). Per table the object id
//   order, the object name order and the file order of the extensions disagree in a different way, so the logged order
//   tells which one BC follows. Written against local BC 27.5, 28.5 and 29.0 containers; the corpus CI matrix checks it.
// BC versions: 27, 28, 29

codeunit 63030 "SAO Order Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "SAO Log";

    [Test]
    procedure T1_Validate_FieldWithOnValidate()
    var
        R: Record "SAO T1 Id Vs Name File";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll();
        R.Init();
        R.Code := 'A';
        R.Insert(false);
        Log.Reset();
        R.Validate(Watched, 'new');
        Observer.Observe('log', Log.Get());
        Observer.Expect('log', '63010-before;63011-before;base-validate;63010-after;63011-after');
        Observer.Verify();
    end;

    [Test]
    procedure T1_Validate_FieldWithoutOnValidate()
    var
        R: Record "SAO T1 Id Vs Name File";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll();
        R.Init();
        R.Code := 'A';
        R.Insert(false);
        Log.Reset();
        R.Validate(Plain, 'new');
        Observer.Observe('log', Log.Get());
        Observer.Expect('log', '63010-before;63011-before;63010-after;63011-after');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Validate_FieldWithOnValidate()
    var
        R: Record "SAO T2 Id Name Vs File";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll();
        R.Init();
        R.Code := 'A';
        R.Insert(false);
        Log.Reset();
        R.Validate(Watched, 'new');
        Observer.Observe('log', Log.Get());
        Observer.Expect('log', '63012-before;63013-before;base-validate;63012-after;63013-after');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Validate_FieldWithoutOnValidate()
    var
        R: Record "SAO T2 Id Name Vs File";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll();
        R.Init();
        R.Code := 'A';
        R.Insert(false);
        Log.Reset();
        R.Validate(Plain, 'new');
        Observer.Observe('log', Log.Get());
        Observer.Expect('log', '63012-before;63013-before;63012-after;63013-after');
        Observer.Verify();
    end;

    [Test]
    procedure T3_Validate_FieldWithOnValidate()
    var
        R: Record "SAO T3 Id File Vs Name";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll();
        R.Init();
        R.Code := 'A';
        R.Insert(false);
        Log.Reset();
        R.Validate(Watched, 'new');
        Observer.Observe('log', Log.Get());
        Observer.Expect('log', '63014-before;63015-before;base-validate;63014-after;63015-after');
        Observer.Verify();
    end;

    [Test]
    procedure T3_Validate_FieldWithoutOnValidate()
    var
        R: Record "SAO T3 Id File Vs Name";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll();
        R.Init();
        R.Code := 'A';
        R.Insert(false);
        Log.Reset();
        R.Validate(Plain, 'new');
        Observer.Observe('log', Log.Get());
        Observer.Expect('log', '63014-before;63015-before;63014-after;63015-after');
        Observer.Verify();
    end;

    [Test]
    procedure T4_Validate_FieldWithOnValidate()
    var
        R: Record "SAO T4 Three";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll();
        R.Init();
        R.Code := 'A';
        R.Insert(false);
        Log.Reset();
        R.Validate(Watched, 'new');
        Observer.Observe('log', Log.Get());
        Observer.Expect('log', '63016-before;63017-before;63018-before;base-validate;63016-after;63017-after;63018-after');
        Observer.Verify();
    end;

    [Test]
    procedure T4_Validate_FieldWithoutOnValidate()
    var
        R: Record "SAO T4 Three";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll();
        R.Init();
        R.Code := 'A';
        R.Insert(false);
        Log.Reset();
        R.Validate(Plain, 'new');
        Observer.Observe('log', Log.Get());
        Observer.Expect('log', '63016-before;63017-before;63018-before;63016-after;63017-after;63018-after');
        Observer.Verify();
    end;
}
