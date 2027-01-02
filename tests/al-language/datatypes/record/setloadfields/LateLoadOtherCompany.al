// Probe: the company a field comes from that SetLoadFields left out and that is read later on a record of another company
//   (AL Runner issue 11100)
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/
//   dev-itpro/developer/methods-auto/record/record-setloadfields-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-changecompany-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own table 64406, test codeunit 64404
// The other company is the first row of Company that is not CompanyName(). Both companies hold rows 1 and 2 with other values: Name 'own'
//   and 'own2', Amount 10, Blob 'blob-own' in the session company; 'other', 'other2', 200, 'blob-other' in the other. Row 3 is only in the
//   other company. Each load cell loads only Id.
// Cells. "other" is the company the record or RecordRef reads.
//   L1 ChangeCompany, SetLoadFields(Id), Get(1), read Name. L2 SetLoadFields before ChangeCompany. L3 FindFirst. L4 FindSet over two rows.
//   L5 GetBySystemId. L6 LoadFields(Name) after Get. L7 AreFieldsLoaded(Name) before and after the read.
//   L8 Modify after setting Amount, Name never read.
//   L9 a row that is only in the other company.
//   L10 to L12 change the company after the fetch: L10 Get in the session company, then ChangeCompany(other); L11 the reverse, back to the
//   session company; L12 as L10 with the row deleted in the other company. The read is in a TryFunction: its result, Name,
//   error code and text, in one observation.
//   L13 as L10 with the same SystemId in both companies' row 1, the two rows created 100 ms apart.
//   L14 session company only: between the Get and the read, row 1 deleted and inserted again with the same SystemId, 100 ms later, without
//   a Blob. L15 the same with the same Blob text. L16 as L13 with no Blob in the other company's row 1. L17 as L10 with no Blob there.
//   G1 the row deleted in the other company after the Get, still in the own one: read Name. G2 deleted in the own company, still in the
//   other: read Name. G3 as G1 with Validate(Name). G4 as G1 with Rename.
//   G5 as G4 in the session company, without ChangeCompany.
//   B1 the Blob, not loaded: CalcFields and its text. RF1 RecordRef.Open in the other company, SetLoadFields, FindFirst, read Name. RF2
//   RecordRef.GetTable of a partial record of the other company. C1 SetLoadFields(Name), read Name. C2 L1 in the session company.
// datatypes/record/getbysystemid/GetBySystemIdOtherCompanyEffects.al (F2) loads Name itself with GetBySystemId; the late load after it is L5 here.
// MEASURED by earlier CI runs, the same on BC 27.5, 28.5 and 29.0: L1 to L9, L12, G1 to G5, B1, RF1, RF2, C1 and C2 as written
//   here (every later load reads the record's company; G1, G3, G4, G5 and L12 raise the error of a later load whose row is gone, as
//   LTPGJitLoadGone.Codeunit.al measured it, and the list of G4 does not name the Blob). L10, L11, L13 and L14 raise InconsistentRead on the
//   field named in the test: $systemId where the SystemIds differ, SystemCreatedAt where only that differs between two rows with a Blob,
//   and Data where the row inserted again has no Blob.
//   L15 raises it on SystemCreatedAt, L16 and L17 on Data.
// BC versions: 27, 28, 29 by CI

// local object: a per-company table that only these cells write.
table 64406 "REC LateLoad Row"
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

codeunit 64404 "REC LateLoad Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure LateLoad_L1_Get_ReadsOtherCompany()
    // CLAIM: (L1) After ChangeCompany, a field left out by SetLoadFields and read after Get comes from the other company.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC LateLoad Row";
        OtherName: Text;
    begin
        OtherName := Initialize(Observer);
        Row.ChangeCompany(OtherName);
        Row.SetLoadFields(Id);
        Row.Get(1);
        Observer.Observe('name', Row.Name);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('name', 'other');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure LateLoad_L2_SetLoadFieldsFirst_ReadsOtherCompany()
    // CLAIM: (L2) The same with SetLoadFields before ChangeCompany.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC LateLoad Row";
        OtherName: Text;
    begin
        OtherName := Initialize(Observer);
        Row.SetLoadFields(Id);
        Row.ChangeCompany(OtherName);
        Row.Get(1);
        Observer.Observe('name', Row.Name);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('name', 'other');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure LateLoad_L3_FindFirst_ReadsOtherCompany()
    // CLAIM: (L3) The same after FindFirst.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC LateLoad Row";
        OtherName: Text;
    begin
        OtherName := Initialize(Observer);
        Row.ChangeCompany(OtherName);
        Row.SetLoadFields(Id);
        Row.FindFirst();
        Observer.Observe('name', Row.Name);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('name', 'other');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure LateLoad_L4_FindSet_ReadsOtherCompany()
    // CLAIM: (L4) The same in both rows of a FindSet.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC LateLoad Row";
        Names: Text;
        OtherName: Text;
    begin
        OtherName := Initialize(Observer);
        Row.ChangeCompany(OtherName);
        Row.SetLoadFields(Id);
        if Row.FindSet() then
            repeat
                Names += Row.Name + ';';
            until (Row.Next() = 0) or (Row.Id > 2);
        Observer.Observe('names', Names);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('names', 'other;other2;');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure LateLoad_L5_GetBySystemId_ReadsOtherCompany()
    // CLAIM: (L5) After GetBySystemId in the other company, a field left out by SetLoadFields and read later comes from the other company.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC LateLoad Row";
        Second: Record "REC LateLoad Row";
        OtherName: Text;
    begin
        OtherName := Initialize(Observer);
        Second.ChangeCompany(OtherName);
        Second.Get(1);
        Row.ChangeCompany(OtherName);
        Row.SetLoadFields(Id);
        Observer.Observe('found', Format(Row.GetBySystemId(Second.SystemId)));
        Observer.Observe('name', Row.Name);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('found', 'Yes');
        Observer.Expect('name', 'other');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure LateLoad_L6_LoadFields_ReadsOtherCompany()
    // CLAIM: (L6) LoadFields(Name) after Get returns true and loads the other company's Name.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC LateLoad Row";
        OtherName: Text;
    begin
        OtherName := Initialize(Observer);
        Row.ChangeCompany(OtherName);
        Row.SetLoadFields(Id);
        Row.Get(1);
        Observer.Observe('loadfields', Format(Row.LoadFields(Name)));
        Observer.Observe('name', Row.Name);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('loadfields', 'Yes');
        Observer.Expect('name', 'other');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure LateLoad_L7_AreFieldsLoaded_NoThenYes()
    // CLAIM: (L7) AreFieldsLoaded(Name) is false before the later read and true after it.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC LateLoad Row";
        OtherName: Text;
    begin
        OtherName := Initialize(Observer);
        Row.ChangeCompany(OtherName);
        Row.SetLoadFields(Id);
        Row.Get(1);
        Observer.Observe('loaded before', Format(Row.AreFieldsLoaded(Name)));
        Observer.Observe('name', Row.Name);
        Observer.Observe('loaded after', Format(Row.AreFieldsLoaded(Name)));
        Observer.Expect('other company', 'Yes');
        Observer.Expect('loaded before', 'No');
        Observer.Expect('name', 'other');
        Observer.Expect('loaded after', 'Yes');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure LateLoad_L8_Modify_KeepsOtherCompanyName()
    // CLAIM: (L8) Modify of a partial record after setting Amount, Name never read: only the other company's row changes, its Name kept.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC LateLoad Row";
        OtherName: Text;
    begin
        OtherName := Initialize(Observer);
        Row.ChangeCompany(OtherName);
        Row.SetLoadFields(Id);
        Row.Get(1);
        Row.Amount := 5;
        Row.Modify();
        Observer.Observe('own', Describe(''));
        Observer.Observe('other', Describe(OtherName));
        Observer.Expect('other company', 'Yes');
        Observer.Expect('own', '1=own/10');
        Observer.Expect('other', '1=other/5');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure LateLoad_L9_RowOnlyInOther_ReadsOtherCompany()
    // CLAIM: (L9) A later load on a row that is only in the other company reads it.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC LateLoad Row";
        OtherName: Text;
    begin
        OtherName := Initialize(Observer);
        Row.ChangeCompany(OtherName);
        Row.SetLoadFields(Id);
        Row.Get(3);
        Observer.Observe('name', Row.Name);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('name', 'only');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure LateLoad_L10_ChangeCompanyAfterGet_InconsistentSystemId()
    // CLAIM: (L10) With ChangeCompany after the Get of the session company's row, the later read of Name raises InconsistentRead on
    //   $systemId: the row read by then has another SystemId.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC LateLoad Row";
        Value: Text;
        Read: Boolean;
        OtherName: Text;
    begin
        OtherName := Initialize(Observer);
        Row.SetLoadFields(Id);
        Row.Get(1);
        Row.ChangeCompany(OtherName);
        ClearLastError();
        Read := TryReadName(Row, Value);
        Observer.Observe('result', Format(Read) + '|' + Value + '|' + GetLastErrorCode() + '|' + GetLastErrorText());
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No||InconsistentRead|The field ''$systemId'' on table ''REC LateLoad Row'' has changed in the database between initial and JIT load. The fields causing the JIT load are: ''Name''.\\The error may be transient if multiple users are editing the same record or permanent if the same user edits the record while keeping an old record.\\Identification values: ''Id=''1''''\    ');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure LateLoad_L11_ChangeCompanyBackAfterGet_InconsistentSystemId()
    // CLAIM: (L11) With ChangeCompany back to the session company after the Get in the other company, the later read raises
    //   InconsistentRead the same way.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC LateLoad Row";
        Value: Text;
        Read: Boolean;
        OtherName: Text;
    begin
        OtherName := Initialize(Observer);
        Row.ChangeCompany(OtherName);
        Row.SetLoadFields(Id);
        Row.Get(1);
        Row.ChangeCompany(CompanyName());
        ClearLastError();
        Read := TryReadName(Row, Value);
        Observer.Observe('result', Format(Read) + '|' + Value + '|' + GetLastErrorCode() + '|' + GetLastErrorText());
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No||InconsistentRead|The field ''$systemId'' on table ''REC LateLoad Row'' has changed in the database between initial and JIT load. The fields causing the JIT load are: ''Name''.\\The error may be transient if multiple users are editing the same record or permanent if the same user edits the record while keeping an old record.\\Identification values: ''Id=''1''''\    ');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure LateLoad_L12_ChangeCompanyToGoneRow_JitLoadError()
    // CLAIM: (L12) As L10 with row 1 deleted in the other company before the ChangeCompany: the later read raises.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC LateLoad Row";
        Second: Record "REC LateLoad Row";
        Value: Text;
        Read: Boolean;
        OtherName: Text;
    begin
        OtherName := Initialize(Observer);
        Row.SetLoadFields(Id);
        Row.Get(1);
        Second.ChangeCompany(OtherName);
        Second.Get(1);
        Second.Delete();
        Row.ChangeCompany(OtherName);
        ClearLastError();
        Read := TryReadName(Row, Value);
        Observer.Observe('result', Format(Read) + '|' + Value + '|' + GetLastErrorCode() + '|' + GetLastErrorText());
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No||JustInTimeFieldLoad|JIT loading of field(s): ''Name'' failed for table: ''REC LateLoad Row'' identification values: ''Id=''1''''');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure LateLoad_L13_ChangeCompanySameSystemId_InconsistentSystemCreatedAt()
    // CLAIM: (L13) As L10 with row 1 of both companies holding the same SystemId and created at different times: the later read of Name
    //   raises InconsistentRead on SystemCreatedAt.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC LateLoad Row";
        Own: Record "REC LateLoad Row";
        Other: Record "REC LateLoad Row";
        Value: Text;
        Result: Text;
        Read: Boolean;
        OtherName: Text;
    begin
        OtherName := Initialize(Observer);
        ReinsertRowOne('', 'own', 10, 'blob-own');
        Sleep(100);
        ReinsertRowOne(OtherName, 'other', 200, 'blob-other');
        Row.SetLoadFields(Id);
        Row.Get(1);
        Row.ChangeCompany(OtherName);
        ClearLastError();
        Read := TryReadName(Row, Value);
        Result := Format(Read) + '|' + Value + '|' + GetLastErrorCode() + '|' + GetLastErrorText();
        // Read only now, so that these two reads cannot change what the late load finds.
        Own.Get(1);
        Other.ChangeCompany(OtherName);
        Other.Get(1);
        Observer.Observe('same id and time', Format(Own.SystemId = Other.SystemId) + '|' + Format(Own.SystemCreatedAt = Other.SystemCreatedAt));
        Observer.Observe('result', Result);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('same id and time', 'Yes|No');
        Observer.Expect('result', 'No||InconsistentRead|The field ''SystemCreatedAt'' on table ''REC LateLoad Row'' has changed in the database between initial and JIT load. The fields causing the JIT load are: ''Name''.\\The error may be transient if multiple users are editing the same record or permanent if the same user edits the record while keeping an old record.\\Identification values: ''Id=''1''''\    ');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure LateLoad_L14_InsertedAgainWithSameSystemId_InconsistentData()
    // CLAIM: (L14) Session company only: the row deleted and inserted again with the same SystemId, 100 ms later and without its Blob,
    //   between the Get and the later read of Name: that read raises InconsistentRead on the Blob field Data.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC LateLoad Row";
        Second: Record "REC LateLoad Row";
        Value: Text;
        Result: Text;
        Read: Boolean;
        OtherName: Text;
        OldId: Guid;
        OldCreated: DateTime;
    begin
        OtherName := Initialize(Observer);
        Row.SetLoadFields(Id);
        Row.Get(1);
        Second.Get(1);
        OldId := Second.SystemId;
        OldCreated := Second.SystemCreatedAt;
        Second.Delete();
        Sleep(100);
        Clear(Second);
        Second.Id := 1;
        Second.Name := 'again';
        Second.Amount := 10;
        Second.SystemId := OldId;
        Second.Insert(false, true);
        ClearLastError();
        Read := TryReadName(Row, Value);
        Result := Format(Read) + '|' + Value + '|' + GetLastErrorCode() + '|' + GetLastErrorText();
        // Read only now, so that this read cannot change what the late load finds.
        Second.Get(1);
        Observer.Observe('same id and time', Format(Second.SystemId = OldId) + '|' + Format(Second.SystemCreatedAt = OldCreated));
        Observer.Observe('result', Result);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('same id and time', 'Yes|No');
        Observer.Expect('result', 'No||InconsistentRead|The field ''Data'' on table ''REC LateLoad Row'' has changed in the database between initial and JIT load. The fields causing the JIT load are: ''Name''.\\The error may be transient if multiple users are editing the same record or permanent if the same user edits the record while keeping an old record.\\Identification values: ''Id=''1''''\    ');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure LateLoad_L15_InsertedAgainWithSameBlob_InconsistentSystemCreatedAt()
    // CLAIM: (L15) As L14 with the row inserted again holding the same Blob text: the later read of Name raises InconsistentRead on
    //   SystemCreatedAt.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC LateLoad Row";
        Second: Record "REC LateLoad Row";
        Value: Text;
        Result: Text;
        Read: Boolean;
        OtherName: Text;
        OldId: Guid;
        OldCreated: DateTime;
        OldHasBlob: Boolean;
        OutStr: OutStream;
    begin
        OtherName := Initialize(Observer);
        Row.SetLoadFields(Id);
        Row.Get(1);
        Second.Get(1);
        Second.CalcFields(Data);
        OldHasBlob := Second.Data.HasValue();
        OldId := Second.SystemId;
        OldCreated := Second.SystemCreatedAt;
        Second.Delete();
        Sleep(100);
        Clear(Second);
        Second.Id := 1;
        Second.Name := 'again';
        Second.Amount := 10;
        Second.Data.CreateOutStream(OutStr);
        OutStr.WriteText('blob-own');
        Second.SystemId := OldId;
        Second.Insert(false, true);
        ClearLastError();
        Read := TryReadName(Row, Value);
        Result := Format(Read) + '|' + Value + '|' + GetLastErrorCode() + '|' + GetLastErrorText();
        // Read only now, so that this read cannot change what the late load finds.
        Second.Get(1);
        Second.CalcFields(Data);
        Observer.Observe('same id and time', Format(Second.SystemId = OldId) + '|' + Format(Second.SystemCreatedAt = OldCreated));
        Observer.Observe('has blob', Format(OldHasBlob) + '|' + Format(Second.Data.HasValue()));
        Observer.Observe('result', Result);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('same id and time', 'Yes|No');
        Observer.Expect('has blob', 'Yes|Yes');
        Observer.Expect('result', 'No||InconsistentRead|The field ''SystemCreatedAt'' on table ''REC LateLoad Row'' has changed in the database between initial and JIT load. The fields causing the JIT load are: ''Name''.\\The error may be transient if multiple users are editing the same record or permanent if the same user edits the record while keeping an old record.\\Identification values: ''Id=''1''''\    ');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure LateLoad_L16_SameSystemIdOtherWithoutBlob_InconsistentData()
    // CLAIM: (L16) As L13 with the other company's row 1 holding no Blob: the later read of Name raises InconsistentRead on the Blob field
    //   Data.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC LateLoad Row";
        Own: Record "REC LateLoad Row";
        Other: Record "REC LateLoad Row";
        Value: Text;
        Result: Text;
        Read: Boolean;
        OtherName: Text;
    begin
        OtherName := Initialize(Observer);
        ReinsertRowOne('', 'own', 10, 'blob-own');
        Sleep(100);
        ReinsertRowOne(OtherName, 'other', 200, '');
        Row.SetLoadFields(Id);
        Row.Get(1);
        Row.ChangeCompany(OtherName);
        ClearLastError();
        Read := TryReadName(Row, Value);
        Result := Format(Read) + '|' + Value + '|' + GetLastErrorCode() + '|' + GetLastErrorText();
        // Read only now, so that these reads cannot change what the late load finds.
        Own.Get(1);
        Own.CalcFields(Data);
        Other.ChangeCompany(OtherName);
        Other.Get(1);
        Other.CalcFields(Data);
        Observer.Observe('same id and time', Format(Own.SystemId = Other.SystemId) + '|' + Format(Own.SystemCreatedAt = Other.SystemCreatedAt));
        Observer.Observe('has blob', Format(Own.Data.HasValue()) + '|' + Format(Other.Data.HasValue()));
        Observer.Observe('result', Result);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('same id and time', 'Yes|No');
        Observer.Expect('has blob', 'Yes|No');
        Observer.Expect('result', 'No||InconsistentRead|The field ''Data'' on table ''REC LateLoad Row'' has changed in the database between initial and JIT load. The fields causing the JIT load are: ''Name''.\\The error may be transient if multiple users are editing the same record or permanent if the same user edits the record while keeping an old record.\\Identification values: ''Id=''1''''\    ');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure LateLoad_L17_OtherWithoutBlob_InconsistentData()
    // CLAIM: (L17) As L10 with the other company's row 1 holding no Blob, so the SystemIds and the Blob's presence both differ: the later
    //   read of Name raises InconsistentRead on the Blob field Data, which is named before $systemId.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC LateLoad Row";
        Own: Record "REC LateLoad Row";
        Other: Record "REC LateLoad Row";
        Value: Text;
        Result: Text;
        Read: Boolean;
        OtherName: Text;
    begin
        OtherName := Initialize(Observer);
        Other.ChangeCompany(OtherName);
        Other.Get(1);
        Other.Delete();
        InsertRow(OtherName, 1, 'other', 200, '');
        Clear(Other);
        Row.SetLoadFields(Id);
        Row.Get(1);
        Row.ChangeCompany(OtherName);
        ClearLastError();
        Read := TryReadName(Row, Value);
        Result := Format(Read) + '|' + Value + '|' + GetLastErrorCode() + '|' + GetLastErrorText();
        // Read only now, so that these reads cannot change what the late load finds.
        Own.Get(1);
        Own.CalcFields(Data);
        Other.ChangeCompany(OtherName);
        Other.Get(1);
        Other.CalcFields(Data);
        Observer.Observe('same id', Format(Own.SystemId = Other.SystemId));
        Observer.Observe('has blob', Format(Own.Data.HasValue()) + '|' + Format(Other.Data.HasValue()));
        Observer.Observe('result', Result);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('same id', 'No');
        Observer.Expect('has blob', 'Yes|No');
        Observer.Expect('result', 'No||InconsistentRead|The field ''Data'' on table ''REC LateLoad Row'' has changed in the database between initial and JIT load. The fields causing the JIT load are: ''Name''.\\The error may be transient if multiple users are editing the same record or permanent if the same user edits the record while keeping an old record.\\Identification values: ''Id=''1''''\    ');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure LateLoad_G1_DeletedInOther_JitLoadError()
    // CLAIM: (G1) With the row deleted in the other company after the Get, reading Name raises although the own company has the row.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC LateLoad Row";
        Second: Record "REC LateLoad Row";
        Value: Text;
        OtherName: Text;
    begin
        OtherName := Initialize(Observer);
        Row.ChangeCompany(OtherName);
        Row.SetLoadFields(Id);
        Row.Get(1);
        Second.ChangeCompany(OtherName);
        Second.Get(1);
        Second.Delete();
        asserterror Value := Row.Name;
        Observer.ObserveError('gone');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('gone|text', 'JIT loading of field(s): ''Name'' failed for table: ''REC LateLoad Row'' identification values: ''Id=''1''''');
        Observer.Expect('gone|code', 'JustInTimeFieldLoad');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure LateLoad_G2_DeletedInOwn_ReadsOtherCompany()
    // CLAIM: (G2) With the row deleted in the own company after the Get, reading Name gives the other company's value.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC LateLoad Row";
        Second: Record "REC LateLoad Row";
        OtherName: Text;
    begin
        OtherName := Initialize(Observer);
        Row.ChangeCompany(OtherName);
        Row.SetLoadFields(Id);
        Row.Get(1);
        Second.Get(1);
        Second.Delete();
        Observer.Observe('name', Row.Name);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('name', 'other');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure LateLoad_G3_ValidateAfterDelete_JitLoadError()
    // CLAIM: (G3) As G1 with Validate(Name): the same error.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC LateLoad Row";
        Second: Record "REC LateLoad Row";
        Value: Text;
        OtherName: Text;
    begin
        OtherName := Initialize(Observer);
        Row.ChangeCompany(OtherName);
        Row.SetLoadFields(Id);
        Row.Get(1);
        Second.ChangeCompany(OtherName);
        Second.Get(1);
        Second.Delete();
        asserterror Row.Validate(Name, 'changed');
        Observer.ObserveError('gone');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('gone|text', 'JIT loading of field(s): ''Name'' failed for table: ''REC LateLoad Row'' identification values: ''Id=''1''''');
        Observer.Expect('gone|code', 'JustInTimeFieldLoad');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure LateLoad_G4_RenameAfterDelete_JitLoadError()
    // CLAIM: (G4) As G1 with Rename: the error names the unloaded fields.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC LateLoad Row";
        Second: Record "REC LateLoad Row";
        Value: Text;
        OtherName: Text;
    begin
        OtherName := Initialize(Observer);
        Row.ChangeCompany(OtherName);
        Row.SetLoadFields(Id);
        Row.Get(1);
        Second.ChangeCompany(OtherName);
        Second.Get(1);
        Second.Delete();
        asserterror Row.Rename(5);
        Observer.ObserveError('gone');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('gone|text', 'JIT loading of field(s): ''Name, Amount'' failed for table: ''REC LateLoad Row'' identification values: ''Id=''1''''');
        Observer.Expect('gone|code', 'JustInTimeFieldLoad');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure LateLoad_G5_RenameAfterDeleteOwnCompany_JitLoadError()
    // CLAIM: (G5) As G4 in the session company, without ChangeCompany: the error names the unloaded fields, the Blob not among them.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC LateLoad Row";
        Second: Record "REC LateLoad Row";
        OtherName: Text;
    begin
        OtherName := Initialize(Observer);
        Row.SetLoadFields(Id);
        Row.Get(1);
        Second.Get(1);
        Second.Delete();
        asserterror Row.Rename(5);
        Observer.ObserveError('gone');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('gone|text', 'JIT loading of field(s): ''Name, Amount'' failed for table: ''REC LateLoad Row'' identification values: ''Id=''1''''');
        Observer.Expect('gone|code', 'JustInTimeFieldLoad');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure LateLoad_B1_Blob_ReadsOtherCompany()
    // CLAIM: (B1) CalcFields of the Blob, not loaded, reads the other company's Blob.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC LateLoad Row";
        InStr: InStream;
        Line: Text;
        OtherName: Text;
    begin
        OtherName := Initialize(Observer);
        Row.ChangeCompany(OtherName);
        Row.SetLoadFields(Id);
        Row.Get(1);
        Row.CalcFields(Data);
        Row.Data.CreateInStream(InStr);
        InStr.ReadText(Line);
        Observer.Observe('blob', Line);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('blob', 'blob-other');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure LateLoad_RF1_RecordRefOpened_ReadsOtherCompany()
    // CLAIM: (RF1) A RecordRef opened in the other company with SetLoadFields gives that company's Name.
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        OtherName: Text;
    begin
        OtherName := Initialize(Observer);
        RR.Open(Database::"REC LateLoad Row", false, OtherName);
        RR.SetLoadFields(1);
        RR.FindFirst();
        Observer.Observe('name', Format(RR.Field(2).Value));
        RR.Close();
        Observer.Expect('other company', 'Yes');
        Observer.Expect('name', 'other');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure LateLoad_RF2_GetTableOfPartial_ReadsOtherCompany()
    // CLAIM: (RF2) RecordRef.GetTable of a partial record of the other company reads that company's Name.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC LateLoad Row";
        RR: RecordRef;
        OtherName: Text;
    begin
        OtherName := Initialize(Observer);
        Row.ChangeCompany(OtherName);
        Row.SetLoadFields(Id);
        Row.Get(1);
        RR.GetTable(Row);
        Observer.Observe('name', Format(RR.Field(2).Value));
        RR.Close();
        Observer.Expect('other company', 'Yes');
        Observer.Expect('name', 'other');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure LateLoad_C1_NameLoaded_ReadsOtherCompany()
    // CLAIM: (C1) The control: with Name in SetLoadFields it is the other company's.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC LateLoad Row";
        OtherName: Text;
    begin
        OtherName := Initialize(Observer);
        Row.ChangeCompany(OtherName);
        Row.SetLoadFields(Name);
        Row.Get(1);
        Observer.Observe('name', Row.Name);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('name', 'other');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [Test]
    procedure LateLoad_C2_OwnCompany_ReadsOwnCompany()
    // CLAIM: (C2) The control: without ChangeCompany the later load reads the session company.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC LateLoad Row";
        OtherName: Text;
    begin
        OtherName := Initialize(Observer);
        Row.SetLoadFields(Id);
        Row.Get(1);
        Observer.Observe('name', Row.Name);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('name', 'own');
        Observer.Verify();
        CleanUp(OtherName);
    end;

    [TryFunction]
    local procedure TryReadName(var Row: Record "REC LateLoad Row"; var Value: Text)
    begin
        Value := Row.Name;
    end;

    local procedure Initialize(var Observer: Codeunit "Probe Observer"): Text
    var
        OtherName: Text;
    begin
        OtherName := OtherCompany();
        Observer.Observe('other company', Format(OtherName <> ''));
        CleanUp(OtherName);
        InsertRow('', 1, 'own', 10, 'blob-own');
        InsertRow('', 2, 'own2', 10, 'blob-own');
        InsertRow(OtherName, 1, 'other', 200, 'blob-other');
        InsertRow(OtherName, 2, 'other2', 200, 'blob-other');
        InsertRow(OtherName, 3, 'only', 200, 'blob-other');
        exit(OtherName);
    end;

    // One row in the given company; '' is the session company, and Data '' leaves the Blob without a value.
    local procedure InsertRow(Company: Text; Id: Integer; Name: Text; Amount: Integer; Data: Text)
    var
        Row: Record "REC LateLoad Row";
        OutStr: OutStream;
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Init();
        Row.Id := Id;
        Row.Name := CopyStr(Name, 1, MaxStrLen(Row.Name));
        Row.Amount := Amount;
        if Data <> '' then begin
            Row.Data.CreateOutStream(OutStr);
            OutStr.WriteText(Data);
        end;
        Row.Insert();
    end;

    // Row 1 of the company again, with the SystemId that both companies get.
    local procedure ReinsertRowOne(Company: Text; Name: Text; Amount: Integer; Data: Text)
    var
        Row: Record "REC LateLoad Row";
        OutStr: OutStream;
        SameId: Guid;
    begin
        Evaluate(SameId, '{5A0D3C71-2B4E-4F19-9C6A-7E1B8D2A1110}');
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Get(1);
        Row.Delete();
        Clear(Row);
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 1;
        Row.Name := CopyStr(Name, 1, MaxStrLen(Row.Name));
        Row.Amount := Amount;
        if Data <> '' then begin
            Row.Data.CreateOutStream(OutStr);
            OutStr.WriteText(Data);
        end;
        Row.SystemId := SameId;
        Row.Insert(false, true);
    end;

    // Id=Name/Amount of row 1 of the company; '' is the session company.
    local procedure Describe(Company: Text): Text
    var
        Row: Record "REC LateLoad Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        if not Row.Get(1) then
            exit('');
        exit(Format(Row.Id) + '=' + Row.Name + '/' + Format(Row.Amount));
    end;

    local procedure CleanUp(OtherName: Text)
    var
        Row: Record "REC LateLoad Row";
    begin
        Row.DeleteAll();
        if OtherName <> '' then begin
            Row.ChangeCompany(OtherName);
            Row.DeleteAll();
        end;
    end;

    local procedure OtherCompany(): Text
    var
        Company: Record Company;
    begin
        Company.SetFilter(Name, '<>%1', CompanyName());
        if Company.FindFirst() then
            exit(Company.Name);
        exit('');
    end;
}
