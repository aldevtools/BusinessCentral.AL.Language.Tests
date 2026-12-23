// Probe: what a field assigned before a later call counts as on a partial record, and calls on rows that changed behind it
//   (AL Runner issue 11100)
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setloadfields-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 64605 to 64607, test codeunit 64605
// The other company is the first row of Company that is not CompanyName(). Each company holds row 1: Name 'own', Amount 10, Blob 'blob-own'
//   in the session company; 'other', 200, 'blob-other' in the other. Every cell loads only Id (SetLoadFields(Id)) unless it says otherwise,
//   then Get(1), the state, the write before the call, a Commit, and the call inside asserterror.
// Readings: "result" is Yes for a call that returns (Delete and the used LoadFields give their value), No for one that raises; "code" and
//   "text"; "name", "amount" and "loaded Name", "loaded Amount" are the record variable's after the call; "own", "other" and "row 9" are the
//   rows (Name/Amount/Blob has a value). In a cell that raises the rows are read after the rollback of the asserterror block, so they show the
//   committed state, not what the call had done before it raised.
// MEASURED by an earlier run of this pull request, the same on BC 27.5, 28.5 and 29.0: every cell as written here, except the loaded
//   readings of Record_LoadFields_AssignedAndOtherFieldUnchangedRow_LoadsBoth, which are predicted. An assigned field does not count as loaded
//   (A1), a Validate without an OnValidate trigger loads all fields (B1), one that runs a trigger loads nothing (G2, G3), and a read or
//   Validate of an assigned field raises nothing, also for a gone row or another company's; LoadFields of it raises or answers false there.
//   LoadFields(Name) with nothing assigned loads every field (G1). C, D, E, G4, G5 and G11 raise DB:RecordChanged. With an older row in the
//   other company, Delete, Rename and Modify go through and change that row, so the row version decides, not the SystemId (G6 to G8). After
//   FindSet the next row has the field asked for loaded, not the others (G9, G10).
// BC versions: 27, 28, 29 by CI

// local object: the row the cells read; a Blob so that "only the Blob left out" exists.
table 64605 "REC AssignLoad Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Amount; Integer) { }
        field(4; Data; Blob) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// local object: the same fields with an OnValidate trigger on Name and an OnDelete trigger, neither with an effect on the data.
table 64606 "REC AssignLoad Trigger"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30])
        {
            trigger OnValidate()
            var
                Counter: Integer;
            begin
                Counter += 1;
            end;
        }
        field(3; Amount; Integer) { }
        field(4; Data; Blob) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnDelete()
    var
        Counter: Integer;
    begin
        Counter += 1;
    end;
}

// local object: the same fields without the Blob, so that SetLoadFields(Name, Amount) asks for every field.
table 64607 "REC AssignLoad Plain"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Amount; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 64605 "REC AssignLoad Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Record_AreFieldsLoaded_AssignedField_IsFalse()
    // CLAIM: (A1) Name assigned, then AreFieldsLoaded(Name) and AreFieldsLoaded(Amount): both false.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'Id', 'Unchanged', 'AssignName', 'None', 'Loaded');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('loaded Name', 'No');
        Observer.Expect('loaded Amount', 'No');
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Observer.Expect('row 9', 'gone | gone');
        Observer.Expect('result', 'Yes');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Finish(Observer);
    end;

    [Test]
    procedure Record_ReadField_AssignedField_DoesNotLoad()
    // CLAIM: (A2) Name assigned, then Name read: the assigned value, and neither Name nor Amount counts as loaded.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'Id', 'Unchanged', 'AssignName', 'None', 'Name,Loaded');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('name', 'x');
        Observer.Expect('loaded Name', 'No');
        Observer.Expect('loaded Amount', 'No');
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Observer.Expect('row 9', 'gone | gone');
        Observer.Expect('result', 'Yes');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Finish(Observer);
    end;

    [Test]
    procedure Record_LoadFields_AssignedField_KeepsValueAndLoadsBoth()
    // CLAIM: (A3) Name assigned, then the statement LoadFields(Name): Name keeps the assigned value; Name and Amount count as loaded.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'Id', 'Unchanged', 'AssignName', 'LoadName', 'Name,Loaded');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('name', 'x');
        Observer.Expect('loaded Name', 'Yes');
        Observer.Expect('loaded Amount', 'Yes');
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Observer.Expect('row 9', 'gone | gone');
        Observer.Expect('result', 'Yes');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Finish(Observer);
    end;

    [Test]
    procedure Record_LoadFields_UsedOnUnchangedRow_ReturnsTrue()
    // CLAIM: (A4) Name assigned, then Ok := LoadFields(Name), the row unchanged: true, Name keeps the assigned value.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'Id', 'Unchanged', 'AssignName', 'LoadNameUsed', 'Name');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('name', 'x');
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Observer.Expect('row 9', 'gone | gone');
        Observer.Expect('result', 'Yes');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Finish(Observer);
    end;

    [Test]
    procedure Record_LoadFields_AssignedAndOtherFieldUnchangedRow_LoadsBoth()
    // CLAIM: (A5) Name assigned, then LoadFields(Name, Amount), the row unchanged: Name keeps the assigned value, and Name and Amount count
    //   as loaded before anything reads Amount.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'Id', 'Unchanged', 'AssignName', 'LoadNameAmount', 'Name,Loaded');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('name', 'x');
        Observer.Expect('loaded Name', 'Yes');
        Observer.Expect('loaded Amount', 'Yes');
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Observer.Expect('row 9', 'gone | gone');
        Observer.Expect('result', 'Yes');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Finish(Observer);
    end;

    [Test]
    procedure Record_Validate_AssignedFieldUnchangedRow_Succeeds()
    // CLAIM: (A6) Name assigned, then Validate(Name, 'y'), the row unchanged: no error, Name is the validated value.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'Id', 'Unchanged', 'AssignName', 'ValidateName', 'Name');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('name', 'y');
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Observer.Expect('row 9', 'gone | gone');
        Observer.Expect('result', 'Yes');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Finish(Observer);
    end;

    [Test]
    procedure Record_LoadFields_UsedOnDeletedRow_ReturnsFalse()
    // CLAIM: (A4) Name assigned, then Ok := LoadFields(Name), the row deleted: false without an error, Name keeps the assigned value.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'Id', 'Gone', 'AssignName', 'LoadNameUsed', 'Name');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('name', 'x');
        Observer.Expect('own', 'gone');
        Observer.Expect('other', 'other/200/Yes');
        Observer.Expect('row 9', 'gone | gone');
        Observer.Expect('result', 'No');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Finish(Observer);
    end;

    [Test]
    procedure Record_LoadFields_AssignedAndOtherFieldDeletedRow_RaisesJustInTimeFieldLoad()
    // CLAIM: (A5) Name assigned, then LoadFields(Name, Amount), the row deleted: raises JustInTimeFieldLoad; a read of Amount raises too.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'Id', 'Gone', 'AssignName', 'LoadNameAmount', 'Name,Amount');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('name', 'x');
        Observer.Expect('amount', 'raised JustInTimeFieldLoad: JIT loading of field(s): ''Amount'' failed for table: ''REC AssignLoad Row'' identification values: ''Id=''1''''');
        Observer.Expect('own', 'gone');
        Observer.Expect('other', 'other/200/Yes');
        Observer.Expect('row 9', 'gone | gone');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'JustInTimeFieldLoad');
        Observer.Expect('text', 'JIT loading of field(s): ''Name, Amount'' failed for table: ''REC AssignLoad Row'' identification values: ''Id=''1''''');
        Finish(Observer);
    end;

    [Test]
    procedure Record_Validate_AssignedFieldDeletedRow_Succeeds()
    // CLAIM: (A6) Name assigned, then Validate(Name, 'y'), the row deleted: no error, Name is the validated value.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'Id', 'Gone', 'AssignName', 'ValidateName', 'Name');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('name', 'y');
        Observer.Expect('own', 'gone');
        Observer.Expect('other', 'other/200/Yes');
        Observer.Expect('row 9', 'gone | gone');
        Observer.Expect('result', 'Yes');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Finish(Observer);
    end;

    [Test]
    procedure Record_LoadFields_UsedOnOtherCompanyRow_RaisesInconsistentRead()
    // CLAIM: (A4) Name assigned, then Ok := LoadFields(Name) after ChangeCompany to a row with another SystemId: raises InconsistentRead
    //   although the value is used.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'Id', 'OtherCo', 'AssignName', 'LoadNameUsed', 'Name');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('name', 'x');
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Observer.Expect('row 9', 'gone | gone');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', 'The field ''$systemId'' on table ''REC AssignLoad Row'' has changed in the database between initial and JIT load. The fields causing the JIT load are: ''Name''.\\The error may be transient if multiple users are editing the same record or permanent if the same user edits the record while keeping an old record.\\Identification values: ''Id=''1''''\    ');
        Finish(Observer);
    end;

    [Test]
    procedure Record_LoadFields_AssignedAndOtherFieldOtherCompanyRow_RaisesInconsistentRead()
    // CLAIM: (A5) Name assigned, then LoadFields(Name, Amount) after ChangeCompany to a row with another SystemId: raises InconsistentRead
    //   naming both; a read of Amount raises it naming Amount.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'Id', 'OtherCo', 'AssignName', 'LoadNameAmount', 'Name,Amount');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('name', 'x');
        Observer.Expect('amount', 'raised InconsistentRead: The field ''$systemId'' on table ''REC AssignLoad Row'' has changed in the database between initial and JIT load. The fields causing the JIT load are: ''Amount''.\\The error may be transient if multiple users are editing the same record or permanent if the same user edits the record while keeping an old record.\\Identification values: ''Id=''1''''\    ');
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Observer.Expect('row 9', 'gone | gone');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', 'The field ''$systemId'' on table ''REC AssignLoad Row'' has changed in the database between initial and JIT load. The fields causing the JIT load are: ''Name, Amount''.\\The error may be transient if multiple users are editing the same record or permanent if the same user edits the record while keeping an old record.\\Identification values: ''Id=''1''''\    ');
        Finish(Observer);
    end;

    [Test]
    procedure Record_Validate_AssignedFieldOtherCompanyRow_Succeeds()
    // CLAIM: (A6) Name assigned, then Validate(Name, 'y') after ChangeCompany to a row with another SystemId: no error, Name is the
    //   validated value.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'Id', 'OtherCo', 'AssignName', 'ValidateName', 'Name');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('name', 'y');
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Observer.Expect('row 9', 'gone | gone');
        Observer.Expect('result', 'Yes');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Finish(Observer);
    end;

    [Test]
    procedure Record_Delete_AssignedField_DeletesRow()
    // CLAIM: (A7) Name assigned, then Delete(), the row unchanged: true, the row is gone.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'Id', 'Unchanged', 'AssignName', 'Delete', '');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('own', 'gone');
        Observer.Expect('other', 'other/200/Yes');
        Observer.Expect('row 9', 'gone | gone');
        Observer.Expect('result', 'Yes');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Finish(Observer);
    end;

    [Test]
    procedure Record_Rename_AssignedField_RenamesWithAssignedValue()
    // CLAIM: (A7) Name assigned, then Rename(9), the row unchanged: true, row 9 holds the assigned Name.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'Id', 'Unchanged', 'AssignName', 'Rename', '');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('own', 'gone');
        Observer.Expect('other', 'other/200/Yes');
        Observer.Expect('row 9', 'x/10/Yes | gone');
        Observer.Expect('result', 'Yes');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Finish(Observer);
    end;

    [Test]
    procedure Record_AreFieldsLoaded_ValidatedField_IsTrue()
    // CLAIM: (B1) Validate(Name, 'y') as the first write: Name and Amount count as loaded.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'Id', 'Unchanged', 'ValidateName', 'None', 'Loaded');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('loaded Name', 'Yes');
        Observer.Expect('loaded Amount', 'Yes');
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Observer.Expect('row 9', 'gone | gone');
        Observer.Expect('result', 'Yes');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Finish(Observer);
    end;

    [Test]
    procedure Record_LoadFields_ValidatedField_KeepsValue()
    // CLAIM: (B2) Validate(Name, 'y'), then LoadFields(Name): Name keeps the validated value.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'Id', 'Unchanged', 'ValidateName', 'LoadName', 'Name');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('name', 'y');
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Observer.Expect('row 9', 'gone | gone');
        Observer.Expect('result', 'Yes');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Finish(Observer);
    end;

    [Test]
    procedure Record_ReadField_ValidatedFieldDeletedRow_ReturnsValidatedValue()
    // CLAIM: (B3) Validate(Name, 'y'), the row deleted by another variable, Name read: the validated value, no error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'Id', 'Gone', 'ValidateName', 'None', 'Name');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('name', 'y');
        Observer.Expect('own', 'gone');
        Observer.Expect('other', 'other/200/Yes');
        Observer.Expect('row 9', 'gone | gone');
        Observer.Expect('result', 'Yes');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Finish(Observer);
    end;

    [Test]
    procedure Record_LoadFields_ValidatedFieldDeletedRow_Succeeds()
    // CLAIM: (B3) Validate(Name, 'y'), the row deleted by another variable, LoadFields(Name): no error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'Id', 'Gone', 'ValidateName', 'LoadName', '');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('own', 'gone');
        Observer.Expect('other', 'other/200/Yes');
        Observer.Expect('row 9', 'gone | gone');
        Observer.Expect('result', 'Yes');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Finish(Observer);
    end;

    [Test]
    procedure Record_Delete_BlobLeftOutReinsertedRow_RaisesRecordChanged()
    // CLAIM: (C) Only the Blob left out (SetLoadFields(Name, Amount)), Delete, the row deleted and inserted again after the Get: raises
    //   DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'NameAmount', 'OtherId', '', 'Delete', '');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Observer.Expect('row 9', 'gone | gone');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'DB:RecordChanged');
        Observer.Expect('text', 'The changes to the REC AssignLoad Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Finish(Observer);
    end;

    [Test]
    procedure Record_Rename_BlobLeftOutReinsertedRow_RaisesRecordChanged()
    // CLAIM: (C) Only the Blob left out (SetLoadFields(Name, Amount)), Rename, the row deleted and inserted again after the Get: raises
    //   DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'NameAmount', 'OtherId', '', 'Rename', '');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Observer.Expect('row 9', 'gone | gone');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'DB:RecordChanged');
        Observer.Expect('text', 'The changes to the REC AssignLoad Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Finish(Observer);
    end;

    [Test]
    procedure Record_Delete_WholeRowReinserted_RaisesRecordChanged()
    // CLAIM: (D) No SetLoadFields, Delete, the row deleted and inserted again after the Get: raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'All', 'OtherId', '', 'Delete', '');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Observer.Expect('row 9', 'gone | gone');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'DB:RecordChanged');
        Observer.Expect('text', 'The changes to the REC AssignLoad Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Finish(Observer);
    end;

    [Test]
    procedure Record_Delete_WholeRowOtherCompany_RaisesRecordChanged()
    // CLAIM: (D) No SetLoadFields, Delete, after ChangeCompany to a company whose row 1 has another SystemId: raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'All', 'OtherCo', '', 'Delete', '');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Observer.Expect('row 9', 'gone | gone');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'DB:RecordChanged');
        Observer.Expect('text', 'The changes to the REC AssignLoad Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Finish(Observer);
    end;

    [Test]
    procedure Record_Rename_WholeRowReinserted_RaisesRecordChanged()
    // CLAIM: (D) No SetLoadFields, Rename, the row deleted and inserted again after the Get: raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'All', 'OtherId', '', 'Rename', '');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Observer.Expect('row 9', 'gone | gone');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'DB:RecordChanged');
        Observer.Expect('text', 'The changes to the REC AssignLoad Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Finish(Observer);
    end;

    [Test]
    procedure Record_Rename_WholeRowOtherCompany_RaisesRecordChanged()
    // CLAIM: (D) No SetLoadFields, Rename, after ChangeCompany to a company whose row 1 has another SystemId: raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'All', 'OtherCo', '', 'Rename', '');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Observer.Expect('row 9', 'gone | gone');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'DB:RecordChanged');
        Observer.Expect('text', 'The changes to the REC AssignLoad Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Finish(Observer);
    end;

    [Test]
    procedure Record_Modify_WholeRowReinserted_RaisesRecordChanged()
    // CLAIM: (D) No SetLoadFields, Modify, the row deleted and inserted again after the Get: raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'All', 'OtherId', '', 'Modify', '');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Observer.Expect('row 9', 'gone | gone');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'DB:RecordChanged');
        Observer.Expect('text', 'The changes to the REC AssignLoad Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Finish(Observer);
    end;

    [Test]
    procedure Record_Modify_WholeRowOtherCompany_RaisesRecordChanged()
    // CLAIM: (D) No SetLoadFields, Modify, after ChangeCompany to a company whose row 1 has another SystemId: raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'All', 'OtherCo', '', 'Modify', '');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Observer.Expect('row 9', 'gone | gone');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'DB:RecordChanged');
        Observer.Expect('text', 'The changes to the REC AssignLoad Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Finish(Observer);
    end;

    [Test]
    procedure Record_Delete_BlobLeftOutModifiedRow_RaisesRecordChanged()
    // CLAIM: (E) Only the Blob left out, Delete after another variable only modified the row (Amount 77): raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'NameAmount', 'Modified', '', 'Delete', '');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('own', 'own/77/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Observer.Expect('row 9', 'gone | gone');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'DB:RecordChanged');
        Observer.Expect('text', 'The changes to the REC AssignLoad Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Finish(Observer);
    end;

    [Test]
    procedure Record_Rename_BlobLeftOutModifiedRow_RaisesRecordChanged()
    // CLAIM: (E) Only the Blob left out, Rename after another variable only modified the row (Amount 77): raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'NameAmount', 'Modified', '', 'Rename', '');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('own', 'own/77/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Observer.Expect('row 9', 'gone | gone');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'DB:RecordChanged');
        Observer.Expect('text', 'The changes to the REC AssignLoad Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Finish(Observer);
    end;

    [Test]
    procedure Record_Delete_WholeRowModified_RaisesRecordChanged()
    // CLAIM: (E) No SetLoadFields, Delete after another variable only modified the row (Amount 77): raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'All', 'Modified', '', 'Delete', '');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('own', 'own/77/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Observer.Expect('row 9', 'gone | gone');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'DB:RecordChanged');
        Observer.Expect('text', 'The changes to the REC AssignLoad Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Finish(Observer);
    end;

    [Test]
    procedure Record_Rename_WholeRowModified_RaisesRecordChanged()
    // CLAIM: (E) No SetLoadFields, Rename after another variable only modified the row (Amount 77): raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'All', 'Modified', '', 'Rename', '');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('own', 'own/77/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Observer.Expect('row 9', 'gone | gone');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'DB:RecordChanged');
        Observer.Expect('text', 'The changes to the REC AssignLoad Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Finish(Observer);
    end;

    [Test]
    procedure Record_Modify_WholeRowModified_RaisesRecordChanged()
    // CLAIM: (E) No SetLoadFields, Modify after another variable only modified the row (Amount 77): raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'All', 'Modified', '', 'Modify', '');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('own', 'own/77/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Observer.Expect('row 9', 'gone | gone');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'DB:RecordChanged');
        Observer.Expect('text', 'The changes to the REC AssignLoad Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Finish(Observer);
    end;

    [Test]
    procedure Record_LoadFields_NothingAssigned_LoadsEveryField()
    // CLAIM: (G1) The statement LoadFields(Name), nothing assigned, the row unchanged: Name and Amount count as loaded.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'Id', 'Unchanged', '', 'LoadName', 'Loaded');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('loaded Name', 'Yes');
        Observer.Expect('loaded Amount', 'Yes');
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Observer.Expect('row 9', 'gone | gone');
        Observer.Expect('result', 'Yes');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Finish(Observer);
    end;

    [Test]
    procedure Record_AreFieldsLoaded_ValidateWithTrigger_IsFalse()
    // CLAIM: (G2) A table with OnValidate and OnDelete triggers: after Validate(Name, 'y') as the first write, neither Name nor Amount
    //   counts as loaded.
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeTrigger(Observer);
        TriggerCell(Observer, 'Unchanged', 'Id', 'ValidateName', 'Loaded');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('loaded Name', 'No');
        Observer.Expect('loaded Amount', 'No');
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('result', 'Yes');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Finish(Observer);
    end;

    [Test]
    procedure Record_Validate_TriggerFieldDeletedRow_KeepsValidatedValue()
    // CLAIM: (G3) The same table, Validate(Name, 'y') on a row another variable deleted after the Get: no error, and Name holds the
    //   validated value.
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeTrigger(Observer);
        TriggerCell(Observer, 'Gone', 'Id', 'ValidateName', 'Name');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('name', 'y');
        Observer.Expect('own', 'gone');
        Observer.Expect('result', 'Yes');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Finish(Observer);
    end;

    [Test]
    procedure Record_Delete_RunTriggerBlobLeftOutReinsertedRow_RaisesRecordChanged()
    // CLAIM: (G4) The same table, only the Blob left out, the row deleted and inserted again after the Get, Delete(true): raises
    //   DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeTrigger(Observer);
        TriggerCell(Observer, 'OtherId', 'NameAmount', 'DeleteTrue', '');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'DB:RecordChanged');
        Observer.Expect('text', 'The changes to the REC AssignLoad Trigger record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Finish(Observer);
    end;

    [Test]
    procedure Record_Rename_StatementOnReinsertedRow_RaisesRecordChanged()
    // CLAIM: (G5) No SetLoadFields, the row deleted and inserted again after the Get, Rename(9) as a statement: raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'All', 'OtherId', '', 'RenameStatement', '');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Observer.Expect('row 9', 'gone | gone');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'DB:RecordChanged');
        Observer.Expect('text', 'The changes to the REC AssignLoad Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Finish(Observer);
    end;

    [Test]
    procedure Record_Delete_OlderRowInOtherCompany_DeletesOtherRow()
    // CLAIM: (G6) No SetLoadFields, Delete after ChangeCompany to a company whose row 1 was inserted before the own row: true, the other
    //   row is gone.
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeOtherRowFirst(Observer);
        Cell(Observer, 'All', 'OtherCo', '', 'Delete', '');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'gone');
        Observer.Expect('row 9', 'gone | gone');
        Observer.Expect('result', 'Yes');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Finish(Observer);
    end;

    [Test]
    procedure Record_Rename_OlderRowInOtherCompany_RenamesOtherRow()
    // CLAIM: (G7) The same with Rename(9): true, the other company's row 9 holds the record's values.
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeOtherRowFirst(Observer);
        Cell(Observer, 'All', 'OtherCo', '', 'Rename', '');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'gone');
        Observer.Expect('row 9', 'gone | own/10/Yes');
        Observer.Expect('result', 'Yes');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Finish(Observer);
    end;

    [Test]
    procedure Record_Modify_OlderRowInOtherCompany_ModifiesOtherRow()
    // CLAIM: (G8) The same with Modify(): true, the other company's row 1 holds the record's values.
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeOtherRowFirst(Observer);
        Cell(Observer, 'All', 'OtherCo', '', 'Modify', '');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'own/55/Yes');
        Observer.Expect('row 9', 'gone | gone');
        Observer.Expect('result', 'Yes');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Finish(Observer);
    end;

    [Test]
    procedure Record_Next_AfterValidateOnFirstRow_LoadsOnlyName()
    // CLAIM: (G9) Two rows, SetLoadFields(Id), FindSet, Validate(Name, 'y') on row 1, Next: on row 2 Name counts as loaded, Amount not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeTwoRows(Observer);
        NextCell(Observer, 'ValidateName');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('id', '2');
        Observer.Expect('loaded Name', 'Yes');
        Observer.Expect('loaded Amount', 'No');
        Observer.Expect('next', 'Yes');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Finish(Observer);
    end;

    [Test]
    procedure Record_Next_AfterLoadFieldsOnFirstRow_LoadsOnlyName()
    // CLAIM: (G10) The same with the statement LoadFields(Name) in place of the Validate: on row 2 Name counts as loaded, Amount not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializeTwoRows(Observer);
        NextCell(Observer, 'LoadName');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('id', '2');
        Observer.Expect('loaded Name', 'Yes');
        Observer.Expect('loaded Amount', 'No');
        Observer.Expect('next', 'Yes');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Finish(Observer);
    end;

    [Test]
    procedure Record_Delete_TableWithoutBlobReinsertedRow_RaisesRecordChanged()
    // CLAIM: (G11) A table without a Blob, every field requested, the row deleted and inserted again after the Get, Delete() with its
    //   result used: raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        InitializePlain(Observer);
        PlainDeleteCell(Observer);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('own', 'own/10');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'DB:RecordChanged');
        Observer.Expect('text', 'The changes to the REC AssignLoad Plain record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
        Finish(Observer);
    end;

    var
        OtherName: Text;

    // Every test starts here: row 1 of both companies.
    local procedure Initialize(var Observer: Codeunit "Probe Observer")
    var
        Company: Record Company;
    begin
        ClearLastError();
        OtherName := '';
        Company.SetFilter(Name, '<>%1', CompanyName());
        if Company.FindFirst() then
            OtherName := Company.Name;
        Observer.Observe('other company', Format(OtherName <> ''));
        CleanUp();
        InsertRow('', 'own', 10, 'blob-own');
        InsertRow(OtherName, 'other', 200, 'blob-other');
    end;

    local procedure Finish(var Observer: Codeunit "Probe Observer")
    begin
        CleanUp();
        Commit();
        Observer.Verify();
    end;

    // The same rows, the other company's inserted first, so that its row version is lower.
    local procedure InitializeOtherRowFirst(var Observer: Codeunit "Probe Observer")
    begin
        Initialize(Observer);
        CleanUp();
        InsertRow(OtherName, 'other', 200, 'blob-other');
        InsertRow('', 'own', 10, 'blob-own');
    end;

    // Row 1 'own' of the table with triggers, in the session company.
    local procedure InitializeTrigger(var Observer: Codeunit "Probe Observer")
    begin
        Initialize(Observer);
        InsertTriggerRow();
    end;

    local procedure InsertTriggerRow()
    var
        Row: Record "REC AssignLoad Trigger";
        OutStr: OutStream;
    begin
        Row.Id := 1;
        Row.Name := 'own';
        Row.Amount := 10;
        Row.Data.CreateOutStream(OutStr);
        OutStr.WriteText('blob-own');
        Row.Insert();
    end;

    local procedure CleanUp()
    var
        Row: Record "REC AssignLoad Row";
        OtherRow: Record "REC AssignLoad Row";
        TriggerRow: Record "REC AssignLoad Trigger";
        PlainRow: Record "REC AssignLoad Plain";
    begin
        TriggerRow.DeleteAll();
        PlainRow.DeleteAll();
        Row.DeleteAll();
        OtherRow.ChangeCompany(OtherName);
        OtherRow.DeleteAll();
    end;

    local procedure InsertRow(Company: Text; Name: Text; Amount: Integer; Content: Text)
    var
        Row: Record "REC AssignLoad Row";
        OutStr: OutStream;
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 1;
        Row.Name := CopyStr(Name, 1, MaxStrLen(Row.Name));
        Row.Amount := Amount;
        Row.Data.CreateOutStream(OutStr);
        OutStr.WriteText(Content);
        Row.Insert();
    end;

    // Load: what Get fetches. State: what happens to the row after it. Prep: the write to the record before the call. Reads: what is read
    // from the record after the call.
    local procedure Cell(var Observer: Codeunit "Probe Observer"; Load: Text; State: Text; Prep: Text; CallName: Text; Reads: Text)
    var
        Row: Record "REC AssignLoad Row";
    begin
        case Load of
            'Id':
                Row.SetLoadFields(Id);
            'NameAmount':
                Row.SetLoadFields(Name, Amount);
        end;
        Row.Get(1);
        // The write comes first, the state after it.
        case Prep of
            'AssignName':
                Row.Name := 'x';
            'ValidateName':
                Row.Validate(Name, 'y');
        end;
        ChangeState(Row, State);
        Guard(Observer, Row, CallName, Reads);
    end;

    local procedure ChangeState(var Row: Record "REC AssignLoad Row"; State: Text)
    var
        Changer: Record "REC AssignLoad Row";
    begin
        case State of
            'Gone':
                begin
                    Changer.Get(1);
                    Changer.Delete();
                end;
            'OtherId':
                begin
                    Changer.Get(1);
                    Changer.Delete();
                    InsertRow('', 'own', 10, 'blob-own');
                end;
            'Modified':
                begin
                    Changer.Get(1);
                    Changer.Amount := 77;
                    Changer.Modify();
                end;
            'OtherCo':
                Row.ChangeCompany(OtherName);
        end;
    end;

    // The call inside asserterror, after a Commit: a call that returns is rolled back by the Error that ends the block, after the record and
    // the rows are read.
    local procedure Guard(var Observer: Codeunit "Probe Observer"; var Row: Record "REC AssignLoad Row"; CallName: Text; Reads: Text)
    var
        Result: Text;
        ErrorCode: Text;
        ErrorText: Text;
    begin
        Commit();
        ClearLastError();
        asserterror begin
            Result := Call(Row, CallName);
            ReadAfter(Observer, Row, Reads);
            ReadRows(Observer);
            Error('cell done');
        end;
        if GetLastErrorText() <> 'cell done' then begin
            Result := 'No';
            ErrorCode := GetLastErrorCode();
            ErrorText := GetLastErrorText();
            ReadAfter(Observer, Row, Reads);
            ReadRows(Observer);
        end;
        Observer.Observe('result', Result);
        Observer.Observe('code', ErrorCode);
        Observer.Observe('text', ErrorText);
    end;

    local procedure Call(var Row: Record "REC AssignLoad Row"; CallName: Text): Text
    begin
        case CallName of
            'LoadName':
                Row.LoadFields(Name);
            'LoadNameUsed':
                exit(Format(Row.LoadFields(Name)));
            'LoadNameAmount':
                Row.LoadFields(Name, Amount);
            'ValidateName':
                Row.Validate(Name, 'y');
            'Delete':
                exit(Format(Row.Delete()));
            'Rename':
                exit(Format(Row.Rename(9)));
            'RenameStatement':
                Row.Rename(9);
            'Modify':
                begin
                    Row.Amount := 55;
                    exit(Format(Row.Modify()));
                end;
        end;
        exit('Yes');
    end;

    // The record's own state, in the order the cell names it. A read that raises says so with its code and text.
    local procedure ReadAfter(var Observer: Codeunit "Probe Observer"; var Row: Record "REC AssignLoad Row"; Reads: Text)
    var
        Value: Text;
        Number: Integer;
    begin
        if Reads.Contains('Name') then begin
            ClearLastError();
            if TryReadName(Row, Value) then
                Observer.Observe('name', Value)
            else
                Observer.Observe('name', 'raised ' + GetLastErrorCode() + ': ' + GetLastErrorText());
        end;
        if Reads.Contains('Amount') then begin
            ClearLastError();
            if TryReadAmount(Row, Number) then
                Observer.Observe('amount', Format(Number))
            else
                Observer.Observe('amount', 'raised ' + GetLastErrorCode() + ': ' + GetLastErrorText());
        end;
        if Reads.Contains('Loaded') then begin
            Observer.Observe('loaded Name', Format(Row.AreFieldsLoaded(Name)));
            Observer.Observe('loaded Amount', Format(Row.AreFieldsLoaded(Amount)));
        end;
        ClearLastError();
    end;

    [TryFunction]
    local procedure TryReadName(var Row: Record "REC AssignLoad Row"; var Value: Text)
    begin
        Value := Row.Name;
    end;

    [TryFunction]
    local procedure TryReadAmount(var Row: Record "REC AssignLoad Row"; var Number: Integer)
    begin
        Number := Row.Amount;
    end;

    local procedure ReadRows(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('own', Describe('', 1));
        Observer.Observe('other', Describe(OtherName, 1));
        Observer.Observe('row 9', Describe('', 9) + ' | ' + Describe(OtherName, 9));
    end;

    local procedure Describe(Company: Text; Id: Integer): Text
    var
        Row: Record "REC AssignLoad Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        if not Row.Get(Id) then
            exit('gone');
        Row.CalcFields(Data);
        exit(Row.Name + '/' + Format(Row.Amount) + '/' + Format(Row.Data.HasValue()));
    end;

    // The same steps as Cell and Guard on the table with triggers: the state after the Get, then the call inside asserterror.
    local procedure TriggerCell(var Observer: Codeunit "Probe Observer"; State: Text; Load: Text; CallName: Text; Reads: Text)
    var
        Row: Record "REC AssignLoad Trigger";
        Changer: Record "REC AssignLoad Trigger";
        Result: Text;
        ErrorCode: Text;
        ErrorText: Text;
    begin
        case Load of
            'Id':
                Row.SetLoadFields(Id);
            'NameAmount':
                Row.SetLoadFields(Name, Amount);
        end;
        Row.Get(1);
        if State in ['Gone', 'OtherId'] then begin
            Changer.Get(1);
            Changer.Delete();
        end;
        if State = 'OtherId' then
            InsertTriggerRow();
        Commit();
        ClearLastError();
        asserterror begin
            case CallName of
                'ValidateName':
                    Row.Validate(Name, 'y');
                'DeleteTrue':
                    Row.Delete(true);
            end;
            Result := 'Yes';
            ReadTrigger(Observer, Row, Reads);
            Observer.Observe('own', DescribeTrigger());
            Error('cell done');
        end;
        if GetLastErrorText() <> 'cell done' then begin
            Result := 'No';
            ErrorCode := GetLastErrorCode();
            ErrorText := GetLastErrorText();
            ReadTrigger(Observer, Row, Reads);
            Observer.Observe('own', DescribeTrigger());
        end;
        Observer.Observe('result', Result);
        Observer.Observe('code', ErrorCode);
        Observer.Observe('text', ErrorText);
    end;

    local procedure ReadTrigger(var Observer: Codeunit "Probe Observer"; var Row: Record "REC AssignLoad Trigger"; Reads: Text)
    var
        Value: Text;
    begin
        if Reads = 'Loaded' then begin
            Observer.Observe('loaded Name', Format(Row.AreFieldsLoaded(Name)));
            Observer.Observe('loaded Amount', Format(Row.AreFieldsLoaded(Amount)));
        end;
        if Reads = 'Name' then begin
            ClearLastError();
            if TryReadTriggerName(Row, Value) then
                Observer.Observe('name', Value)
            else
                Observer.Observe('name', 'raised ' + GetLastErrorCode() + ': ' + GetLastErrorText());
        end;
        ClearLastError();
    end;

    [TryFunction]
    local procedure TryReadTriggerName(var Row: Record "REC AssignLoad Trigger"; var Value: Text)
    begin
        Value := Row.Name;
    end;

    local procedure DescribeTrigger(): Text
    var
        Row: Record "REC AssignLoad Trigger";
    begin
        if not Row.Get(1) then
            exit('gone');
        Row.CalcFields(Data);
        exit(Row.Name + '/' + Format(Row.Amount) + '/' + Format(Row.Data.HasValue()));
    end;

    local procedure InitializeTwoRows(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "REC AssignLoad Row";
    begin
        Initialize(Observer);
        Row.Id := 2;
        Row.Name := 'second';
        Row.Amount := 20;
        Row.Insert();
    end;

    // FindSet on a partial record, the call on row 1, Next; the loaded state of row 2.
    local procedure NextCell(var Observer: Codeunit "Probe Observer"; CallName: Text)
    var
        Row: Record "REC AssignLoad Row";
        Result: Text;
        ErrorCode: Text;
        ErrorText: Text;
    begin
        Row.SetLoadFields(Id);
        Commit();
        ClearLastError();
        asserterror begin
            Row.FindSet();
            Call(Row, CallName);
            Result := Format(Row.Next() <> 0);
            Observer.Observe('id', Format(Row.Id));
            Observer.Observe('loaded Name', Format(Row.AreFieldsLoaded(Name)));
            Observer.Observe('loaded Amount', Format(Row.AreFieldsLoaded(Amount)));
            Error('cell done');
        end;
        if GetLastErrorText() <> 'cell done' then begin
            Result := 'No';
            ErrorCode := GetLastErrorCode();
            ErrorText := GetLastErrorText();
        end;
        Observer.Observe('next', Result);
        Observer.Observe('code', ErrorCode);
        Observer.Observe('text', ErrorText);
    end;

    local procedure InitializePlain(var Observer: Codeunit "Probe Observer")
    begin
        Initialize(Observer);
        InsertPlainRow();
    end;

    local procedure InsertPlainRow()
    var
        Row: Record "REC AssignLoad Plain";
    begin
        Row.Id := 1;
        Row.Name := 'own';
        Row.Amount := 10;
        Row.Insert();
    end;

    local procedure PlainDeleteCell(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "REC AssignLoad Plain";
        Changer: Record "REC AssignLoad Plain";
        Result: Text;
        ErrorCode: Text;
        ErrorText: Text;
    begin
        Row.SetLoadFields(Name, Amount);
        Row.Get(1);
        Changer.Get(1);
        Changer.Delete();
        InsertPlainRow();
        Commit();
        ClearLastError();
        asserterror begin
            Result := Format(Row.Delete());
            Observer.Observe('own', DescribePlain());
            Error('cell done');
        end;
        if GetLastErrorText() <> 'cell done' then begin
            Result := 'No';
            ErrorCode := GetLastErrorCode();
            ErrorText := GetLastErrorText();
            Observer.Observe('own', DescribePlain());
        end;
        Observer.Observe('result', Result);
        Observer.Observe('code', ErrorCode);
        Observer.Observe('text', ErrorText);
    end;

    local procedure DescribePlain(): Text
    var
        Row: Record "REC AssignLoad Plain";
    begin
        if not Row.Get(1) then
            exit('gone');
        exit(Row.Name + '/' + Format(Row.Amount));
    end;
}
