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
        Observer.Expect('log', '63010-before;63011-before;base-validate;63010-after;63011-after');
        Observer.Verify();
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
        Observer.Expect('log', '63010-beforeInsert;63011-beforeInsert;base-insert;63010-insert;63011-insert;63010-afterInsert;63011-afterInsert');
        Observer.Verify();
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
        Observer.Expect('log', '63010-beforeModify;63011-beforeModify;base-modify;63010-modify;63011-modify;63010-afterModify;63011-afterModify');
        Observer.Verify();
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
        Observer.Expect('log', '63010-beforeDelete;63011-beforeDelete;base-delete;63010-delete;63011-delete;63010-afterDelete;63011-afterDelete');
        Observer.Verify();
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
        Observer.Expect('log', '63010-beforeRename;63011-beforeRename;base-rename;63010-rename;63011-rename;63010-afterRename;63011-afterRename');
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
        Observer.Expect('log', '63012-before;63013-before;base-validate;63012-after;63013-after');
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
        Observer.Expect('log', '63014-before;63015-before;base-validate;63014-after;63015-after');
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
        Observer.Expect('log', '63016-before;63017-before;63018-before;base-validate;63016-after;63017-after;63018-after');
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
        Observer.Expect('log', '63016-before;63017-before;63018-before;base-validate;63016-after;63017-after;63018-after');
        Observer.Verify();
    end;
}
