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
        Observer.Finish();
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
        Observer.Finish();
    end;

    [Test]
    procedure T1_FieldRefValidate_FieldWithOnValidate()
    var
        R: Record "SAO T1 Id Vs Name File";
        Observer: Codeunit "Probe Observer";
        Rr: RecordRef;
    begin
        R.DeleteAll();
        R.Init();
        R.Code := 'A';
        R.Insert(false);
        Log.Reset();
        Rr.GetTable(R);
        Rr.Field(2).Validate('new');
        Observer.Observe('log', Log.Get());
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
    end;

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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
    end;

    [Test]
    procedure T2_FieldRefValidate_FieldWithOnValidate()
    var
        R: Record "SAO T2 Id Name Vs File";
        Observer: Codeunit "Probe Observer";
        Rr: RecordRef;
    begin
        R.DeleteAll();
        R.Init();
        R.Code := 'A';
        R.Insert(false);
        Log.Reset();
        Rr.GetTable(R);
        Rr.Field(2).Validate('new');
        Observer.Observe('log', Log.Get());
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
    end;

    [Test]
    procedure T3_FieldRefValidate_FieldWithOnValidate()
    var
        R: Record "SAO T3 Id File Vs Name";
        Observer: Codeunit "Probe Observer";
        Rr: RecordRef;
    begin
        R.DeleteAll();
        R.Init();
        R.Code := 'A';
        R.Insert(false);
        Log.Reset();
        Rr.GetTable(R);
        Rr.Field(2).Validate('new');
        Observer.Observe('log', Log.Get());
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
    end;

    [Test]
    procedure T4_FieldRefValidate_FieldWithOnValidate()
    var
        R: Record "SAO T4 Three";
        Observer: Codeunit "Probe Observer";
        Rr: RecordRef;
    begin
        R.DeleteAll();
        R.Init();
        R.Code := 'A';
        R.Insert(false);
        Log.Reset();
        Rr.GetTable(R);
        Rr.Field(2).Validate('new');
        Observer.Observe('log', Log.Get());
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
    end;

    [Test]
    procedure T4_TestPageSetValue_FieldWithOnValidate()
    var
        R: Record "SAO T4 Three";
        Card: TestPage "SAO T4 Card";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll();
        R.Init();
        R.Code := 'A';
        R.Insert(false);
        Card.OpenEdit();
        Card.GoToRecord(R);
        Log.Reset();
        Card.Watched.SetValue('new');
        Observer.Observe('log', Log.Get());
        Card.Close();
        Observer.Finish();
    end;
}
