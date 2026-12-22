// Probe: the calls that load left-out fields late on a partial record, when the row they reach is not the row that was read
//   (AL Runner issue 11100, pull request 11102)
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/
//   dev-itpro/developer/methods-auto/record/record-setloadfields-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-changecompany-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); table 64406 "REC LateLoad Row" (LateLoadOtherCompany.al); own table 64407, test codeunit 64400 and helper
//   codeunit 64401
// Companion of LateLoadOtherCompany.al, which reads a field. The other company is the first row of Company that is not CompanyName(). Each
//   company holds row 1: Name 'own', Amount 10, Blob 'blob-own' in the session company; 'other', 200, 'blob-other' in the other.
// Every cell takes a partial record (SetLoadFields(Id), Get(1), unless said otherwise), commits, and makes one call inside asserterror, so a
//   call that succeeds is rolled back after its rows are read. "result" is Yes for a call that returns, No for one that raises, and the
//   value of Delete() itself; "own" and "other" are row 1 of the session and the other company after the call: Name/Amount/Blob has a value.
//   In a cell that raises they are read after the rollback of the asserterror block, so they show the committed state, not what the call
//   had done before it raised.
//   A (LoadFields, Modify, Validate, Rename, Delete): the company changes between the Get and the call, ToOther or ToOwn; row 1 of the
//     company that the call reaches has another SystemId (OtherId), the same SystemId and another creation time (SameId), or is gone (Gone).
//   B Delete() with no change of company after the Get, the row deleted meanwhile. C the row of the other company deleted and inserted again
//     after the Get, then Name read. D Rename with only the Blob left out (SetLoadFields(Name, Amount)), D5 with SetLoadFields(Id).
//   E the row deleted and inserted again (new SystemId) after the Get, no ChangeCompany after it. F LoadFields of a gone row. G Modify with
//     the reached row newer (G1) or older (G2) than the read one. H the read row without a Blob value, the reached one with. I1 the field
//     list of LoadFields(Amount, Name). J Delete() of a gone row with SetLoadFields(Name, Amount).
// MEASURED by earlier CI runs, the same on BC 27.5, 28.5 and 29.0: every A to D cell as written here. LoadFields, Validate and Rename that
//   reach another row raise InconsistentRead as a later read does, and the later load's error where the row is gone; Delete() does both too,
//   so it returns false in none of these cells. Modify raises DB:RecordChanged or DB:RecordNotFound instead, and after a change back to the
//   session company it succeeds on the row there. Rename of a gone row with only the Blob left out raises DB:RecordNotFound.
//   E to J are measured the same way, except that F1 and F2 raised where no error had been predicted. K the value of LoadFields(Name)
//   used, and the statement and value forms of Delete and Rename that A to J do not have.
//   The code and text of F1 and F2 are measured. K: where the row is gone, LoadFields with its value used returns false; where it reaches
//   another row (K4 to K6) it raises InconsistentRead all the same.
//   M a field assigned before the call (SetLoadFields(Id)). N LoadFields of the Blob, and Delete and Rename with only the Blob left out.
//   P a Blob that only one of the two rows holds; P5 and P6 with two Blob fields.
// MEASURED in the same runs: every M, N and P cell. An assigned field does not count as loaded for
//   Delete() and Rename: they name it too, and raise even with every field assigned, as LoadFields of it does; a read shows the assigned value,
//   also after a caught load error. LoadFields(Name, Data) names Name alone. LoadFields(Data) alone raises nothing, also for a gone row; the
//   Blob counts as loaded before the call already (AreFieldsLoaded), and the record holds no Blob text.
//   Delete(), Rename and Modify with only the Blob left out, on another row, raise DB:RecordChanged; Delete() of a gone one returns false.
// BC versions: 27, 28, 29 by CI

// local object: the two Blob fields of P5 and P6; a table of its own, so the other cells keep theirs.
table 64407 "REC LateLoad Two Blobs"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; "First Blob"; Blob) { }
        field(4; "Second Blob"; Blob) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// local object: the rows of the cells; a plain codeunit, so no state is shared between tests.
codeunit 64401 "REC LateLoad Calls Lib"
{
    // Rows 1 of both companies as every cell starts with them. Returns the other company's name.
    procedure Initialize(var Observer: Codeunit "Probe Observer"): Text
    var
        Company: Record Company;
        OtherName: Text;
    begin
        Company.SetFilter(Name, '<>%1', CompanyName());
        if Company.FindFirst() then
            OtherName := Company.Name;
        Observer.Observe('other company', Format(OtherName <> ''));
        CleanUp(OtherName);
        InsertRow('', 'own', 10, 'blob-own');
        InsertRow(OtherName, 'other', 200, 'blob-other');
        exit(OtherName);
    end;

    // Row 1 in the given company; '' is the session company, and Data '' leaves the Blob without a value.
    procedure InsertRow(Company: Text; Name: Text; Amount: Integer; Data: Text)
    var
        Row: Record "REC LateLoad Row";
    begin
        Fill(Row, Company, Name, Amount, Data);
        Row.Insert();
    end;

    // Deletes row 1 of the company and inserts it with the one SystemId that every call of this procedure gives.
    procedure ReinsertSameId(Company: Text; Name: Text; Amount: Integer; Data: Text)
    var
        Row: Record "REC LateLoad Row";
        SameId: Guid;
    begin
        DeleteRow(Company);
        Evaluate(SameId, '{5A0D3C71-2B4E-4F19-9C6A-7E1B8D2A1110}');
        Fill(Row, Company, Name, Amount, Data);
        Row.SystemId := SameId;
        Row.Insert(false, true);
    end;

    procedure DeleteRow(Company: Text)
    var
        Row: Record "REC LateLoad Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Get(1);
        Row.Delete();
    end;

    // Name/Amount/Blob has a value of the row, or 'gone'.
    procedure Describe(Company: Text; Id: Integer): Text
    var
        Row: Record "REC LateLoad Row";
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        if not Row.Get(Id) then
            exit('gone');
        Row.CalcFields(Data);
        exit(Row.Name + '/' + Format(Row.Amount) + '/' + Format(Row.Data.HasValue()));
    end;

    procedure CleanUp(OtherName: Text)
    var
        Row: Record "REC LateLoad Row";
        Two: Record "REC LateLoad Two Blobs";
    begin
        Row.DeleteAll();
        Two.DeleteAll();
        if OtherName <> '' then begin
            Row.ChangeCompany(OtherName);
            Row.DeleteAll();
            Two.ChangeCompany(OtherName);
            Two.DeleteAll();
        end;
    end;

    local procedure Fill(var Row: Record "REC LateLoad Row"; Company: Text; Name: Text; Amount: Integer; Data: Text)
    var
        OutStr: OutStream;
    begin
        if Company <> '' then
            Row.ChangeCompany(Company);
        Row.Id := 1;
        Row.Name := CopyStr(Name, 1, MaxStrLen(Row.Name));
        Row.Amount := Amount;
        if Data <> '' then begin
            Row.Data.CreateOutStream(OutStr);
            OutStr.WriteText(Data);
        end;
    end;
}

codeunit 64400 "REC LateLoad Calls Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure LateLoad_LoadFields_ToOther_OtherId_InconsistentSystemId()
    // CLAIM: (A) LoadFields(Name), fetched in the session company, then ChangeCompany to the other; the reached row has another SystemId:
    //   raises InconsistentRead on $systemId.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'LoadFields', 'ToOther', 'OtherId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('$systemId', 'Name'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_LoadFields_ToOther_SameId_InconsistentSystemCreatedAt()
    // CLAIM: (A) LoadFields(Name), fetched in the session company, then ChangeCompany to the other; the reached row has the same SystemId
    //   and another creation time: raises InconsistentRead on SystemCreatedAt.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'LoadFields', 'ToOther', 'SameId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('SystemCreatedAt', 'Name'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_LoadFields_ToOther_Gone_JitLoadError()
    // CLAIM: (A) LoadFields(Name), fetched in the session company, then ChangeCompany to the other; the reached row is gone: raises the
    //   error of a later load whose row is gone.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'LoadFields', 'ToOther', 'Gone');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'JustInTimeFieldLoad');
        Observer.Expect('text', JitText('Name'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'gone');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_LoadFields_ToOwn_OtherId_InconsistentSystemId()
    // CLAIM: (A) LoadFields(Name), fetched in the other company, then ChangeCompany to the session one; the reached row has another
    //   SystemId: raises InconsistentRead on $systemId.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'LoadFields', 'ToOwn', 'OtherId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('$systemId', 'Name'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_LoadFields_ToOwn_SameId_InconsistentSystemCreatedAt()
    // CLAIM: (A) LoadFields(Name), fetched in the other company, then ChangeCompany to the session one; the reached row has the same
    //   SystemId and another creation time: raises InconsistentRead on SystemCreatedAt.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'LoadFields', 'ToOwn', 'SameId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('SystemCreatedAt', 'Name'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_LoadFields_ToOwn_Gone_JitLoadError()
    // CLAIM: (A) LoadFields(Name), fetched in the other company, then ChangeCompany to the session one; the reached row is gone: raises the
    //   error of a later load whose row is gone.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'LoadFields', 'ToOwn', 'Gone');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'JustInTimeFieldLoad');
        Observer.Expect('text', JitText('Name'));
        Observer.Expect('own', 'gone');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_Modify_ToOther_OtherId_RaisesRecordChanged()
    // CLAIM: (A) Modify after setting Amount, fetched in the session company, then ChangeCompany to the other one, where row 1 has another
    //   SystemId: raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'Modify', 'ToOther', 'OtherId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'DB:RecordChanged');
        Observer.Expect('text', NotCurrentText());
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_Modify_ToOther_SameId_RaisesRecordChanged()
    // CLAIM: (A) The same with the same SystemId and another creation time in the other company: raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'Modify', 'ToOther', 'SameId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'DB:RecordChanged');
        Observer.Expect('text', NotCurrentText());
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_Modify_ToOther_Gone_RaisesRecordNotFound()
    // CLAIM: (A) The same with row 1 gone in the other company: raises DB:RecordNotFound, not the error of a later load.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'Modify', 'ToOther', 'Gone');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'DB:RecordNotFound');
        Observer.Expect('text', GoneText());
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'gone');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_Modify_ToOwn_OtherId_ModifiesOwnRow()
    // CLAIM: (A) Modify after setting Amount, fetched in the other company, then ChangeCompany to the session one, where row 1 has another
    //   SystemId: succeeds and changes the session company's row, whose Name and Blob are kept.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'Modify', 'ToOwn', 'OtherId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'Yes');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Observer.Expect('own', 'own/77/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_Modify_ToOwn_SameId_ModifiesOwnRow()
    // CLAIM: (A) The same with the same SystemId and another creation time: succeeds and changes the session company's row.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'Modify', 'ToOwn', 'SameId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'Yes');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Observer.Expect('own', 'own/77/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_Modify_ToOwn_Gone_RaisesRecordNotFound()
    // CLAIM: (A) The same with row 1 gone in the session company: raises DB:RecordNotFound, not the error of a later load.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'Modify', 'ToOwn', 'Gone');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'DB:RecordNotFound');
        Observer.Expect('text', GoneText());
        Observer.Expect('own', 'gone');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_Validate_ToOther_OtherId_InconsistentSystemId()
    // CLAIM: (A) Validate(Name), fetched in the session company, then ChangeCompany to the other; the reached row has another SystemId:
    //   raises InconsistentRead on $systemId.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'Validate', 'ToOther', 'OtherId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('$systemId', 'Name'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_Validate_ToOther_SameId_InconsistentSystemCreatedAt()
    // CLAIM: (A) Validate(Name), fetched in the session company, then ChangeCompany to the other; the reached row has the same SystemId and
    //   another creation time: raises InconsistentRead on SystemCreatedAt.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'Validate', 'ToOther', 'SameId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('SystemCreatedAt', 'Name'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_Validate_ToOther_Gone_JitLoadError()
    // CLAIM: (A) Validate(Name), fetched in the session company, then ChangeCompany to the other; the reached row is gone: raises the error
    //   of a later load whose row is gone.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'Validate', 'ToOther', 'Gone');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'JustInTimeFieldLoad');
        Observer.Expect('text', JitText('Name'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'gone');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_Validate_ToOwn_OtherId_InconsistentSystemId()
    // CLAIM: (A) Validate(Name), fetched in the other company, then ChangeCompany to the session one; the reached row has another SystemId:
    //   raises InconsistentRead on $systemId.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'Validate', 'ToOwn', 'OtherId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('$systemId', 'Name'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_Validate_ToOwn_SameId_InconsistentSystemCreatedAt()
    // CLAIM: (A) Validate(Name), fetched in the other company, then ChangeCompany to the session one; the reached row has the same SystemId
    //   and another creation time: raises InconsistentRead on SystemCreatedAt.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'Validate', 'ToOwn', 'SameId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('SystemCreatedAt', 'Name'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_Validate_ToOwn_Gone_JitLoadError()
    // CLAIM: (A) Validate(Name), fetched in the other company, then ChangeCompany to the session one; the reached row is gone: raises the
    //   error of a later load whose row is gone.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'Validate', 'ToOwn', 'Gone');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'JustInTimeFieldLoad');
        Observer.Expect('text', JitText('Name'));
        Observer.Expect('own', 'gone');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_Rename_ToOther_OtherId_InconsistentSystemId()
    // CLAIM: (A) Rename(9), fetched in the session company, then ChangeCompany to the other; the reached row has another SystemId: raises
    //   InconsistentRead on $systemId.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'Rename', 'ToOther', 'OtherId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('$systemId', 'Name, Amount'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_Rename_ToOther_SameId_InconsistentSystemCreatedAt()
    // CLAIM: (A) Rename(9), fetched in the session company, then ChangeCompany to the other; the reached row has the same SystemId and
    //   another creation time: raises InconsistentRead on SystemCreatedAt.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'Rename', 'ToOther', 'SameId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('SystemCreatedAt', 'Name, Amount'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_Rename_ToOther_Gone_JitLoadError()
    // CLAIM: (A) Rename(9), fetched in the session company, then ChangeCompany to the other; the reached row is gone: raises the error of a
    //   later load whose row is gone.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'Rename', 'ToOther', 'Gone');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'JustInTimeFieldLoad');
        Observer.Expect('text', JitText('Name, Amount'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'gone');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_Rename_ToOwn_OtherId_InconsistentSystemId()
    // CLAIM: (A) Rename(9), fetched in the other company, then ChangeCompany to the session one; the reached row has another SystemId:
    //   raises InconsistentRead on $systemId.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'Rename', 'ToOwn', 'OtherId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('$systemId', 'Name, Amount'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_Rename_ToOwn_SameId_InconsistentSystemCreatedAt()
    // CLAIM: (A) Rename(9), fetched in the other company, then ChangeCompany to the session one; the reached row has the same SystemId and
    //   another creation time: raises InconsistentRead on SystemCreatedAt.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'Rename', 'ToOwn', 'SameId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('SystemCreatedAt', 'Name, Amount'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_Rename_ToOwn_Gone_JitLoadError()
    // CLAIM: (A) Rename(9), fetched in the other company, then ChangeCompany to the session one; the reached row is gone: raises the error
    //   of a later load whose row is gone.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'Rename', 'ToOwn', 'Gone');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'JustInTimeFieldLoad');
        Observer.Expect('text', JitText('Name, Amount'));
        Observer.Expect('own', 'gone');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_Delete_ToOther_OtherId_InconsistentSystemId()
    // CLAIM: (A) Delete() after ChangeCompany (ToOther), the reached row with another SystemId: raises InconsistentRead on $systemId.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'Delete', 'ToOther', 'OtherId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('$systemId', 'Name, Amount'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_Delete_ToOther_SameId_InconsistentSystemCreatedAt()
    // CLAIM: (A) Delete() after ChangeCompany (ToOther), the reached row with another creation time: raises InconsistentRead on
    //   SystemCreatedAt.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'Delete', 'ToOther', 'SameId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('SystemCreatedAt', 'Name, Amount'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_Delete_ToOther_Gone_JitLoadError()
    // CLAIM: (A) Delete() after ChangeCompany (ToOther), row 1 gone there: raises the error of a later load, it does not return false.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'Delete', 'ToOther', 'Gone');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'JustInTimeFieldLoad');
        Observer.Expect('text', JitText('Name, Amount'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'gone');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_Delete_ToOwn_OtherId_InconsistentSystemId()
    // CLAIM: (A) Delete() after ChangeCompany (ToOwn), the reached row with another SystemId: raises InconsistentRead on $systemId.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'Delete', 'ToOwn', 'OtherId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('$systemId', 'Name, Amount'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_Delete_ToOwn_SameId_InconsistentSystemCreatedAt()
    // CLAIM: (A) Delete() after ChangeCompany (ToOwn), the reached row with another creation time: raises InconsistentRead on
    //   SystemCreatedAt.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'Delete', 'ToOwn', 'SameId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('SystemCreatedAt', 'Name, Amount'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_Delete_ToOwn_Gone_JitLoadError()
    // CLAIM: (A) Delete() after ChangeCompany (ToOwn), row 1 gone there: raises the error of a later load, it does not return false.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'Delete', 'ToOwn', 'Gone');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'JustInTimeFieldLoad');
        Observer.Expect('text', JitText('Name, Amount'));
        Observer.Expect('own', 'gone');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_B1_DeleteGoneInOther_JitLoadError()
    // CLAIM: (B1) Delete() of a partial record whose row was deleted after the Get: raises the error of a later load, it does not return
    //   false.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunGone(Observer, 'Delete', 'Other', false, true);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'JustInTimeFieldLoad');
        Observer.Expect('text', JitText('Name, Amount'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'gone');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_B2_DeleteTriggerGoneInOther_JitLoadError()
    // CLAIM: (B2) Delete(true) of a partial record whose row was deleted after the Get: raises the error of a later load, it does not
    //   return false.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunGone(Observer, 'DeleteTrigger', 'Other', false, true);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'JustInTimeFieldLoad');
        Observer.Expect('text', JitText('Name, Amount'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'gone');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_B3_DeleteGoneInBoth_JitLoadError()
    // CLAIM: (B3) Delete(), the row gone in both companies, of a partial record whose row was deleted after the Get: raises the error of a
    //   later load, it does not return false.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunGone(Observer, 'Delete', 'Other', true, true);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'JustInTimeFieldLoad');
        Observer.Expect('text', JitText('Name, Amount'));
        Observer.Expect('own', 'gone');
        Observer.Expect('other', 'gone');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_B4_DeleteGoneInOwn_JitLoadError()
    // CLAIM: (B4) Delete(), the row gone in the session company only, of a partial record whose row was deleted after the Get: raises the
    //   error of a later load, it does not return false.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunGone(Observer, 'Delete', 'Own', false, true);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'JustInTimeFieldLoad');
        Observer.Expect('text', JitText('Name, Amount'));
        Observer.Expect('own', 'gone');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_C1_ReinsertedSameIdAndBlob_InconsistentSystemCreatedAt()
    // CLAIM: (C1) In the other company, the row deleted and inserted again 100 ms later with the same SystemId and the same Blob text, then
    //   Name read: InconsistentRead on SystemCreatedAt.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunReinserted(Observer, 'SameIdBlob');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('SystemCreatedAt', 'Name'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'again/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_C2_ReinsertedSameIdNoBlob_InconsistentData()
    // CLAIM: (C2) In the other company, the row deleted and inserted again 100 ms later with the same SystemId and no Blob, then Name read:
    //   InconsistentRead on Data.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunReinserted(Observer, 'SameIdNoBlob');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('Data', 'Name'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'again/200/No');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_C3_ReinsertedOtherId_InconsistentSystemId()
    // CLAIM: (C3) In the other company, the row deleted and inserted again 100 ms later with another SystemId and the same Blob text, then
    //   Name read: InconsistentRead on $systemId.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunReinserted(Observer, 'OtherId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('$systemId', 'Name'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'again/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_D1_RenameBlobOnly_OtherGone_RaisesRecordNotFound()
    // CLAIM: (D1) Rename with only the Blob left out, the row gone in the other company, not in the session one: raises DB:RecordNotFound,
    //   not the error of a later load.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunGone(Observer, 'Rename', 'Other', false, false);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'DB:RecordNotFound');
        Observer.Expect('text', GoneText());
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'gone');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_D2_RenameBlobOnly_GoneInBoth_RaisesRecordNotFound()
    // CLAIM: (D2) Rename with only the Blob left out, the row gone in both companies: raises DB:RecordNotFound, not the error of a later
    //   load.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunGone(Observer, 'Rename', 'Other', true, false);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'DB:RecordNotFound');
        Observer.Expect('text', GoneText());
        Observer.Expect('own', 'gone');
        Observer.Expect('other', 'gone');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_D3_RenameBlobOnly_OwnGone_RaisesRecordNotFound()
    // CLAIM: (D3) Rename with only the Blob left out, the row gone in the session company only: raises DB:RecordNotFound, not the error of
    //   a later load.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunGone(Observer, 'Rename', 'Own', false, false);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'DB:RecordNotFound');
        Observer.Expect('text', GoneText());
        Observer.Expect('own', 'gone');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_D5_Rename_IdOnly_GoneInBoth_JitLoadError()
    // CLAIM: (D5) Rename with SetLoadFields(Id) in the other company, the row gone in both: the error of a later load whose row is gone.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunGone(Observer, 'Rename', 'Other', true, true);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'JustInTimeFieldLoad');
        Observer.Expect('text', JitText('Name, Amount'));
        Observer.Expect('own', 'gone');
        Observer.Expect('other', 'gone');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_D4_RenameBlobOnly_RowPresent_Renames()
    // CLAIM: (D4) The control of D1 with the row there: the rename works and row 9 keeps the Blob.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunGone(Observer, 'Rename', 'Present', false, false);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'Yes');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'gone');
        Observer.Expect('row 9', 'other/200/Yes');
        Finish(Observer);
    end;

    // A: the company that the call reaches is set up, the row is read in the other one of the two, and the record changes company.
    [Test]
    procedure LateLoad_E1_LoadFields_OwnReinserted_InconsistentSystemId()
    // CLAIM: (E1) Row 1 of the session company deleted and inserted again after the Get, no ChangeCompany after it, then LoadFields: raises
    //   InconsistentRead on $systemId.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunNewRow(Observer, 'LoadFields', 'Own');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('$systemId', 'Name'));
        Observer.Expect('own', 'again/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_E2_LoadFields_OtherReinserted_InconsistentSystemId()
    // CLAIM: (E2) Row 1 of the other company (ChangeCompany before the Get) deleted and inserted again after the Get, no ChangeCompany
    //   after it, then LoadFields: raises InconsistentRead on $systemId.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunNewRow(Observer, 'LoadFields', 'Other');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('$systemId', 'Name'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'again/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_E3_Validate_OwnReinserted_InconsistentSystemId()
    // CLAIM: (E3) Row 1 of the session company deleted and inserted again after the Get, no ChangeCompany after it, then Validate: raises
    //   InconsistentRead on $systemId.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunNewRow(Observer, 'Validate', 'Own');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('$systemId', 'Name'));
        Observer.Expect('own', 'again/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_E4_Validate_OtherReinserted_InconsistentSystemId()
    // CLAIM: (E4) Row 1 of the other company (ChangeCompany before the Get) deleted and inserted again after the Get, no ChangeCompany
    //   after it, then Validate: raises InconsistentRead on $systemId.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunNewRow(Observer, 'Validate', 'Other');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('$systemId', 'Name'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'again/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_E5_Rename_OwnReinserted_InconsistentSystemId()
    // CLAIM: (E5) Row 1 of the session company deleted and inserted again after the Get, no ChangeCompany after it, then Rename: raises
    //   InconsistentRead on $systemId.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunNewRow(Observer, 'Rename', 'Own');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('$systemId', 'Name, Amount'));
        Observer.Expect('own', 'again/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_E6_Rename_OtherReinserted_InconsistentSystemId()
    // CLAIM: (E6) Row 1 of the other company (ChangeCompany before the Get) deleted and inserted again after the Get, no ChangeCompany
    //   after it, then Rename: raises InconsistentRead on $systemId.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunNewRow(Observer, 'Rename', 'Other');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('$systemId', 'Name, Amount'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'again/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_E7_Delete_OwnReinserted_InconsistentSystemId()
    // CLAIM: (E7) Row 1 of the session company deleted and inserted again after the Get, no ChangeCompany after it, then Delete: raises
    //   InconsistentRead on $systemId.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunNewRow(Observer, 'Delete', 'Own');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('$systemId', 'Name, Amount'));
        Observer.Expect('own', 'again/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_E8_Delete_OtherReinserted_InconsistentSystemId()
    // CLAIM: (E8) Row 1 of the other company (ChangeCompany before the Get) deleted and inserted again after the Get, no ChangeCompany
    //   after it, then Delete: raises InconsistentRead on $systemId.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunNewRow(Observer, 'Delete', 'Other');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('$systemId', 'Name, Amount'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'again/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_F1_LoadFields_OwnGone_JitLoadError()
    // CLAIM: (F1) The statement LoadFields(Name) of a row deleted after the Get, no ChangeCompany after it (Own): raises the error of a
    //   later load.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunGone(Observer, 'LoadFields', 'Own', false, true);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'JustInTimeFieldLoad');
        Observer.Expect('text', JitText('Name'));
        Observer.Expect('own', 'gone');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_F2_LoadFields_OtherGone_JitLoadError()
    // CLAIM: (F2) The statement LoadFields(Name) of a row deleted after the Get, no ChangeCompany after it (Other): raises the error of a
    //   later load.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunGone(Observer, 'LoadFields', 'Other', false, true);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'JustInTimeFieldLoad');
        Observer.Expect('text', JitText('Name'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'gone');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_F3_LoadFields_ToOtherGone_TryFunction_JitLoadError()
    // CLAIM: (F3) LoadFields(Name) after ChangeCompany to the other company, where row 1 is gone, in a TryFunction: raises the error of a
    //   later load.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunTryGone(Observer);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'JustInTimeFieldLoad');
        Observer.Expect('text', JitText('Name'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'gone');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_G1_Modify_ToOwn_NewerReachedRow_RaisesRecordChanged()
    // CLAIM: (G1) Modify ToOwn, another SystemId, the session row inserted 100 ms after the other company's row: raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        InsertOwnRowLater();
        RunCell(Observer, 'Modify', 'ToOwn', 'OtherId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'DB:RecordChanged');
        Observer.Expect('text', NotCurrentText());
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_G2_Modify_ToOther_OlderReachedRow_ModifiesOtherRow()
    // CLAIM: (G2) Modify ToOther, another SystemId, the other company's row inserted before the session row: succeeds and changes the other
    //   company's row.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        InsertOwnRowLater();
        RunCell(Observer, 'Modify', 'ToOther', 'OtherId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'Yes');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/77/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_H1_OtherId_BlobOnlyOnReachedRow_InconsistentData()
    // CLAIM: (H1) The read row holds no Blob and the reached row one, with another SystemId; Name read after ChangeCompany to the other
    //   company: InconsistentRead on Data.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunNoBlob(Observer, 'OtherId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('Data', 'Name'));
        Observer.Expect('own', 'own/10/No');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_H2_SameId_BlobOnlyOnReachedRow_InconsistentData()
    // CLAIM: (H2) The read row holds no Blob and the reached row one, with the same SystemId and another creation time; Name read after
    //   ChangeCompany to the other company: InconsistentRead on Data.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunNoBlob(Observer, 'SameId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('Data', 'Name'));
        Observer.Expect('own', 'own/10/No');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_I1_LoadFieldsAmountThenName_InconsistentSystemId()
    // CLAIM: (I1) LoadFields(Amount, Name), ToOther with another SystemId: InconsistentRead, the text listing the fields as Name, Amount.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'LoadFieldsAmountName', 'ToOther', 'OtherId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('$systemId', 'Name, Amount'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_J1_Delete_OwnGone_ReturnsFalse()
    // CLAIM: (J1) SetLoadFields(Name, Amount), Get, the row deleted by another variable (Own), Delete(): returns false without an error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunGone(Observer, 'Delete', 'Own', false, false);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Observer.Expect('own', 'gone');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_J2_Delete_OtherGone_ReturnsFalse()
    // CLAIM: (J2) SetLoadFields(Name, Amount), Get, the row deleted by another variable (Other), Delete(): returns false without an error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunGone(Observer, 'Delete', 'Other', false, false);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'gone');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_K1_LoadFieldsUsed_OwnGone_ReturnsFalse()
    // CLAIM: (K1) Ok := LoadFields(Name) of a row gone in the session company: false without an error, Name not loaded. "result" is Ok of
    //   Ok := LoadFields(Name), then AreFieldsLoaded(Name).
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunGone(Observer, 'LoadFieldsUsed', 'Own', false, true);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No|No');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Observer.Expect('own', 'gone');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_K2_LoadFieldsUsed_OtherGone_ReturnsFalse()
    // CLAIM: (K2) The same, the record and the gone row in the other company.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunGone(Observer, 'LoadFieldsUsed', 'Other', false, true);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No|No');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'gone');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_K3_LoadFieldsUsed_ToOtherGone_ReturnsFalse()
    // CLAIM: (K3) The same after ChangeCompany to the other company, where row 1 is gone.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'LoadFieldsUsed', 'ToOther', 'Gone');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No|No');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'gone');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_K4_LoadFieldsUsed_ToOtherOtherId_InconsistentSystemId()
    // CLAIM: (K4) Ok := LoadFields(Name), the reached row with another SystemId: raises InconsistentRead on $systemId, its value used or
    //   not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'LoadFieldsUsed', 'ToOther', 'OtherId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('$systemId', 'Name'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_K5_LoadFieldsUsed_ToOtherSameId_InconsistentSystemCreatedAt()
    // CLAIM: (K5) Ok := LoadFields(Name), the reached row with the same SystemId and another creation time: raises InconsistentRead on
    //   SystemCreatedAt, its value used or not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'LoadFieldsUsed', 'ToOther', 'SameId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('SystemCreatedAt', 'Name'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_K6_LoadFieldsUsed_OwnReinserted_InconsistentSystemId()
    // CLAIM: (K6) Ok := LoadFields(Name), row 1 deleted and inserted again with a new SystemId after the Get, no ChangeCompany: raises
    //   InconsistentRead on $systemId, its value used or not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunNewRow(Observer, 'LoadFieldsUsed', 'Own');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('$systemId', 'Name'));
        Observer.Expect('own', 'again/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_K7_LoadFieldsUsed_RowUnchanged_Loads()
    // CLAIM: (K7) The control: the row unchanged, true and Name loaded.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunUnchanged(Observer, 'LoadFieldsUsed');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'Yes|Yes');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_K8_IfNotLoadFields_OwnGone_ReturnsFalse()
    // CLAIM: (K8) if not LoadFields(Name) then, on a row gone in the session company: the branch is taken without an error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunGone(Observer, 'IfNotLoadFields', 'Own', false, true);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No|No');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Observer.Expect('own', 'gone');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_K9_DeleteStatement_OwnGone_JitLoadError()
    // CLAIM: (K9) The statement Delete() (the A cells use its value) of a partial row gone in the session company: raises the error of a
    //   later load.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunGone(Observer, 'DeleteStatement', 'Own', false, true);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'JustInTimeFieldLoad');
        Observer.Expect('text', JitText('Name, Amount'));
        Observer.Expect('own', 'gone');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_K10_DeleteStatement_ToOtherOtherId_InconsistentSystemId()
    // CLAIM: (K10) The statement Delete() after ChangeCompany to the other company, another SystemId: InconsistentRead on $systemId.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'DeleteStatement', 'ToOther', 'OtherId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('$systemId', 'Name, Amount'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_K11_RenameUsed_OwnGone_JitLoadError()
    // CLAIM: (K11) Ok := Rename(9) of a partial row gone in the session company: raises the error of a later load, as Delete() does with
    //   its value used.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunGone(Observer, 'RenameUsed', 'Own', false, true);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'JustInTimeFieldLoad');
        Observer.Expect('text', JitText('Name, Amount'));
        Observer.Expect('own', 'gone');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_M1_AssignNameValidateName_OtherId_NoError()
    // CLAIM: (M1) Name assigned, then Validate(Name): no late load, after ChangeCompany to the other company, whose row 1 has another
    //   SystemId.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'AssignNameValidateName', 'ToOther', 'OtherId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'Yes');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_M2_AssignNameValidateName_Gone_NoError()
    // CLAIM: (M2) Name assigned, then Validate(Name): no late load, of a row deleted after the Get.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunGone(Observer, 'AssignNameValidateName', 'Own', false, true);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'Yes');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Observer.Expect('own', 'gone');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_M3_AssignNameValidateAmount_OtherId_InconsistentSystemId()
    // CLAIM: (M3) Name assigned, then Validate(Amount): the load of Amount raises, after ChangeCompany to the other company, whose row 1
    //   has another SystemId.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'AssignNameValidateAmount', 'ToOther', 'OtherId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('$systemId', 'Amount'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_M4_AssignNameValidateAmount_Gone_JitLoadError()
    // CLAIM: (M4) Name assigned, then Validate(Amount): the load of Amount raises, of a row deleted after the Get.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunGone(Observer, 'AssignNameValidateAmount', 'Own', false, true);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'JustInTimeFieldLoad');
        Observer.Expect('text', JitText('Amount'));
        Observer.Expect('own', 'gone');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_M5_AssignNameDelete_OtherId_InconsistentSystemId()
    // CLAIM: (M5) Name assigned, then Delete(): the error lists Name and Amount, after ChangeCompany to the other company, whose row 1 has
    //   another SystemId.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'AssignNameDelete', 'ToOther', 'OtherId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('$systemId', 'Name, Amount'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_M6_AssignNameDelete_Gone_JitLoadError()
    // CLAIM: (M6) Name assigned, then Delete(): the error lists Name and Amount, of a row deleted after the Get.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunGone(Observer, 'AssignNameDelete', 'Own', false, true);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'JustInTimeFieldLoad');
        Observer.Expect('text', JitText('Name, Amount'));
        Observer.Expect('own', 'gone');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_M7_AssignBothDelete_OtherId_InconsistentSystemId()
    // CLAIM: (M7) Name and Amount assigned, then Delete(), after ChangeCompany to the other company, whose row 1 has another SystemId:
    //   raises InconsistentRead on $systemId, naming Name and Amount.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'AssignBothDelete', 'ToOther', 'OtherId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('$systemId', 'Name, Amount'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_M8_AssignBothDelete_Gone_JitLoadError()
    // CLAIM: (M8) Name and Amount assigned, then Delete(), of a row deleted after the Get: raises the later load's error, naming Name and
    //   Amount.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunGone(Observer, 'AssignBothDelete', 'Own', false, true);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'JustInTimeFieldLoad');
        Observer.Expect('text', JitText('Name, Amount'));
        Observer.Expect('own', 'gone');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_M9_AssignNameRename_OtherId_InconsistentSystemId()
    // CLAIM: (M9) Name assigned, then Rename(9): the error lists Name and Amount, after ChangeCompany to the other company, whose row 1 has
    //   another SystemId.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'AssignNameRename', 'ToOther', 'OtherId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('$systemId', 'Name, Amount'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_M10_AssignNameRename_Gone_JitLoadError()
    // CLAIM: (M10) Name assigned, then Rename(9): the error lists Name and Amount, of a row deleted after the Get.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunGone(Observer, 'AssignNameRename', 'Own', false, true);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'JustInTimeFieldLoad');
        Observer.Expect('text', JitText('Name, Amount'));
        Observer.Expect('own', 'gone');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_M11_AssignBothRename_OtherId_InconsistentSystemId()
    // CLAIM: (M11) Name and Amount assigned, then Rename(9), after ChangeCompany to the other company, whose row 1 has another SystemId:
    //   raises InconsistentRead on $systemId, naming Name and Amount.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'AssignBothRename', 'ToOther', 'OtherId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('$systemId', 'Name, Amount'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_M12_AssignBothRename_Gone_JitLoadError()
    // CLAIM: (M12) Name and Amount assigned, then Rename(9), of a row deleted after the Get: raises the later load's error, naming Name and
    //   Amount.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunGone(Observer, 'AssignBothRename', 'Own', false, true);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'JustInTimeFieldLoad');
        Observer.Expect('text', JitText('Name, Amount'));
        Observer.Expect('own', 'gone');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_M13_AssignBlankNameDelete_OtherId_InconsistentSystemId()
    // CLAIM: (M13) Name assigned the value it already shows, then Delete(): the error lists Name and Amount, after ChangeCompany to the
    //   other company, whose row 1 has another SystemId.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'AssignBlankDelete', 'ToOther', 'OtherId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('$systemId', 'Name, Amount'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_M14_AssignNameLoadFields_OtherId_InconsistentSystemId()
    // CLAIM: (M14) Name assigned, then LoadFields(Name), after ChangeCompany to the other company, whose row 1 has another SystemId: raises
    //   InconsistentRead on $systemId, naming Name.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'AssignNameLoadFields', 'ToOther', 'OtherId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('$systemId', 'Name'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_M15_AssignNameLoadFields_Gone_JitLoadError()
    // CLAIM: (M15) Name assigned, then LoadFields(Name), of a row deleted after the Get: raises the later load's error, naming Name.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunGone(Observer, 'AssignNameLoadFields', 'Own', false, true);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'JustInTimeFieldLoad');
        Observer.Expect('text', JitText('Name'));
        Observer.Expect('own', 'gone');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_M16_AssignNameRead_OtherId_KeepsAssigned()
    // CLAIM: (M16) Control: Name assigned, then read: the assigned value, no load, after ChangeCompany to the other company, whose row 1
    //   has another SystemId.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'AssignNameRead', 'ToOther', 'OtherId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'Yes|x');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_N1_LoadData_OtherId_AlreadyCountsAsLoaded()
    // CLAIM: (N1) The statement LoadFields(Data), OtherId: returns without an error; AreFieldsLoaded(Data) is already true before the call
    //   and stays true; the record holds no Blob text.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunBlob(Observer, 'LoadData', 'OtherId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('loaded before', 'Yes');
        Observer.Expect('result', 'Yes');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Observer.Expect('loaded', 'Yes');
        Observer.Expect('blob', '');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_N4_LoadDataUsed_OtherId_AlreadyCountsAsLoaded()
    // CLAIM: (N4) Ok := LoadFields(Data), OtherId: returns without an error; AreFieldsLoaded(Data) is already true before the call and
    //   stays true; the record holds no Blob text.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunBlob(Observer, 'LoadDataUsed', 'OtherId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('loaded before', 'Yes');
        Observer.Expect('result', 'Yes');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Observer.Expect('loaded', 'Yes');
        Observer.Expect('blob', '');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_N2_LoadData_SameId_AlreadyCountsAsLoaded()
    // CLAIM: (N2) The statement LoadFields(Data), SameId: returns without an error; AreFieldsLoaded(Data) is already true before the call
    //   and stays true; the record holds no Blob text.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunBlob(Observer, 'LoadData', 'SameId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('loaded before', 'Yes');
        Observer.Expect('result', 'Yes');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Observer.Expect('loaded', 'Yes');
        Observer.Expect('blob', '');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_N5_LoadDataUsed_SameId_AlreadyCountsAsLoaded()
    // CLAIM: (N5) Ok := LoadFields(Data), SameId: returns without an error; AreFieldsLoaded(Data) is already true before the call and stays
    //   true; the record holds no Blob text.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunBlob(Observer, 'LoadDataUsed', 'SameId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('loaded before', 'Yes');
        Observer.Expect('result', 'Yes');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Observer.Expect('loaded', 'Yes');
        Observer.Expect('blob', '');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_N3_LoadData_Gone_AlreadyCountsAsLoaded()
    // CLAIM: (N3) The statement LoadFields(Data), Gone: returns without an error; AreFieldsLoaded(Data) is already true before the call and
    //   stays true; the record holds no Blob text.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunBlob(Observer, 'LoadData', 'Gone');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('loaded before', 'Yes');
        Observer.Expect('result', 'Yes');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Observer.Expect('own', 'gone');
        Observer.Expect('other', 'other/200/Yes');
        Observer.Expect('loaded', 'Yes');
        Observer.Expect('blob', '');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_N6_LoadDataUsed_Gone_AlreadyCountsAsLoaded()
    // CLAIM: (N6) Ok := LoadFields(Data), Gone: returns without an error; AreFieldsLoaded(Data) is already true before the call and stays
    //   true; the record holds no Blob text.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunBlob(Observer, 'LoadDataUsed', 'Gone');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('loaded before', 'Yes');
        Observer.Expect('result', 'Yes');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Observer.Expect('own', 'gone');
        Observer.Expect('other', 'other/200/Yes');
        Observer.Expect('loaded', 'Yes');
        Observer.Expect('blob', '');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_N7_LoadNameData_OtherId_InconsistentSystemId()
    // CLAIM: (N7) LoadFields(Name, Data) after ChangeCompany to the other company, whose row 1 has another SystemId: the text names only
    //   Name.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'LoadNameData', 'ToOther', 'OtherId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('$systemId', 'Name'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_N8_LoadNameData_Gone_JitLoadError()
    // CLAIM: (N8) LoadFields(Name, Data) of a row deleted after the Get: the text names only Name.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunGone(Observer, 'LoadNameData', 'Own', false, true);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'JustInTimeFieldLoad');
        Observer.Expect('text', JitText('Name'));
        Observer.Expect('own', 'gone');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_N9_LoadNameDataUsed_OtherId_InconsistentSystemId()
    // CLAIM: (N9) Ok := LoadFields(Name, Data) after ChangeCompany to the other company, whose row 1 has another SystemId: raises. The text
    //   names only Name.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunCell(Observer, 'LoadNameDataUsed', 'ToOther', 'OtherId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('$systemId', 'Name'));
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_N10_LoadNameDataUsed_Gone_ReturnsFalse()
    // CLAIM: (N10) Ok := LoadFields(Name, Data) of a row deleted after the Get: false without an error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunGone(Observer, 'LoadNameDataUsed', 'Own', false, true);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', '');
        Observer.Expect('text', '');
        Observer.Expect('own', 'gone');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_N11_Delete_BlobLeftOut_OtherId_RaisesRecordChanged()
    // CLAIM: (N11) Only the Blob left out (SetLoadFields(Name, Amount)), Delete() after ChangeCompany, OtherId: raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunBlobLeftOut(Observer, 'Delete', 'OtherId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'DB:RecordChanged');
        Observer.Expect('text', NotCurrentText());
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_N12_Delete_BlobLeftOut_SameId_RaisesRecordChanged()
    // CLAIM: (N12) Only the Blob left out (SetLoadFields(Name, Amount)), Delete() after ChangeCompany, SameId: raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunBlobLeftOut(Observer, 'Delete', 'SameId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'DB:RecordChanged');
        Observer.Expect('text', NotCurrentText());
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_N13_Rename_BlobLeftOut_OtherId_RaisesRecordChanged()
    // CLAIM: (N13) Only the Blob left out (SetLoadFields(Name, Amount)), Rename(9) after ChangeCompany, OtherId: raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunBlobLeftOut(Observer, 'Rename', 'OtherId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'DB:RecordChanged');
        Observer.Expect('text', NotCurrentText());
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_N14_Rename_BlobLeftOut_SameId_RaisesRecordChanged()
    // CLAIM: (N14) Only the Blob left out (SetLoadFields(Name, Amount)), Rename(9) after ChangeCompany, SameId: raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunBlobLeftOut(Observer, 'Rename', 'SameId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'DB:RecordChanged');
        Observer.Expect('text', NotCurrentText());
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_P1_LoadFields_BlobOnOneRow_InconsistentData()
    // CLAIM: (P1) The read row holds no Blob and the reached one does, another SystemId, LoadFields: InconsistentRead names Data.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunNoBlobCall(Observer, 'LoadFields');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('Data', 'Name'));
        Observer.Expect('own', 'own/10/No');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_P2_Validate_BlobOnOneRow_InconsistentData()
    // CLAIM: (P2) The read row holds no Blob and the reached one does, another SystemId, Validate: InconsistentRead names Data.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunNoBlobCall(Observer, 'Validate');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('Data', 'Name'));
        Observer.Expect('own', 'own/10/No');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_P3_Rename_BlobOnOneRow_InconsistentData()
    // CLAIM: (P3) The read row holds no Blob and the reached one does, another SystemId, Rename: InconsistentRead names Data.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunNoBlobCall(Observer, 'Rename');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('Data', 'Name, Amount'));
        Observer.Expect('own', 'own/10/No');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_P4_Delete_BlobOnOneRow_InconsistentData()
    // CLAIM: (P4) The read row holds no Blob and the reached one does, another SystemId, Delete: InconsistentRead names Data.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunNoBlobCall(Observer, 'Delete');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('Data', 'Name, Amount'));
        Observer.Expect('own', 'own/10/No');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_P5_TwoBlobsDiffer_NamesFirst()
    // CLAIM: (P5) The reached row differs in both Blob fields from the read one, which holds none: the error names First Blob.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunTwoBlobs(Observer, true);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', TwoBlobText('First Blob'));
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_P6_SecondBlobDiffers_NamesSecond()
    // CLAIM: (P6) The reached row differs in only the second Blob field from the read one, which holds none: the error names Second Blob.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunTwoBlobs(Observer, false);
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', TwoBlobText('Second Blob'));
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_N15_DeleteStatement_BlobLeftOut_OtherId_RaisesRecordChanged()
    // CLAIM: (N15) The statement Delete() of N11 and N12 (they use the value of Delete()), OtherId: raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunBlobLeftOut(Observer, 'DeleteStatement', 'OtherId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'DB:RecordChanged');
        Observer.Expect('text', NotCurrentText());
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_N15_DeleteStatement_BlobLeftOut_SameId_RaisesRecordChanged()
    // CLAIM: (N15) The statement Delete() of N11 and N12 (they use the value of Delete()), SameId: raises DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunBlobLeftOut(Observer, 'DeleteStatement', 'SameId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'DB:RecordChanged');
        Observer.Expect('text', NotCurrentText());
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_N16_Modify_BlobLeftOut_OtherId_RaisesRecordChanged()
    // CLAIM: (N16) Only the Blob left out, Modify after ChangeCompany to the other company, whose row 1 has another SystemId: raises
    //   DB:RecordChanged.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunBlobLeftOut(Observer, 'Modify', 'OtherId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'DB:RecordChanged');
        Observer.Expect('text', NotCurrentText());
        Observer.Expect('own', 'own/10/Yes');
        Observer.Expect('other', 'other/200/Yes');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_M17_AssignNameCaughtLoad_OtherId_KeepsAssigned()
    // CLAIM: (M17) Name assigned, a LoadFields(Amount) that reaches another SystemId caught, then Name read: the load raises
    //   InconsistentRead; the record keeps the assigned Name, although AreFieldsLoaded(Name) is false.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunAssignedAfterError(Observer, 'OtherId');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'InconsistentRead');
        Observer.Expect('text', InconsistentText('$systemId', 'Amount'));
        Observer.Expect('loaded', 'No');
        Observer.Expect('name', 'x');
        Observer.Expect('name code', '');
        Observer.Expect('name text', '');
        Finish(Observer);
    end;

    [Test]
    procedure LateLoad_M18_AssignNameCaughtLoad_Gone_KeepsAssigned()
    // CLAIM: (M18) The same where the row was deleted after the Get: the load raises JustInTimeFieldLoad; the record keeps the assigned
    //   Name, although AreFieldsLoaded(Name) is false.
    var
        Observer: Codeunit "Probe Observer";
    begin
        OtherName := Lib.Initialize(Observer);
        RunAssignedAfterError(Observer, 'Gone');
        Observer.Expect('other company', 'Yes');
        Observer.Expect('result', 'No');
        Observer.Expect('code', 'JustInTimeFieldLoad');
        Observer.Expect('text', JitText('Amount'));
        Observer.Expect('loaded', 'No');
        Observer.Expect('name', 'x');
        Observer.Expect('name code', '');
        Observer.Expect('name text', '');
        Finish(Observer);
    end;

    local procedure RunCell(var Observer: Codeunit "Probe Observer"; CallName: Text; Direction: Text; State: Text)
    var
        Row: Record "REC LateLoad Row";
    begin
        case State of
            'SameId':
                begin
                    Lib.ReinsertSameId('', 'own', 10, 'blob-own');
                    Sleep(100);
                    Lib.ReinsertSameId(OtherName, 'other', 200, 'blob-other');
                end;
            'Gone':
                if Direction = 'ToOther' then
                    Lib.DeleteRow(OtherName)
                else
                    Lib.DeleteRow('');
        end;
        Row.SetLoadFields(Id);
        if Direction = 'ToOwn' then
            Row.ChangeCompany(OtherName);
        Row.Get(1);
        if Direction = 'ToOwn' then
            Row.ChangeCompany(CompanyName())
        else
            Row.ChangeCompany(OtherName);
        Guard(Observer, Row, CallName);
    end;

    // B and D: the row is read in its company ('Own', or the other one), then deleted by another variable, unless Where is 'Present'.
    local procedure RunGone(var Observer: Codeunit "Probe Observer"; CallName: Text; Where: Text; InBoth: Boolean; IdOnly: Boolean)
    var
        Row: Record "REC LateLoad Row";
    begin
        if IdOnly then
            Row.SetLoadFields(Id)
        else
            Row.SetLoadFields(Name, Amount);
        if Where <> 'Own' then
            Row.ChangeCompany(OtherName);
        Row.Get(1);
        case Where of
            'Own':
                Lib.DeleteRow('');
            'Other':
                Lib.DeleteRow(OtherName);
        end;
        if InBoth then
            Lib.DeleteRow('');
        Guard(Observer, Row, CallName);
    end;

    // C: the other company's row gets the one SystemId, is read, and is deleted and inserted again.
    local procedure RunReinserted(var Observer: Codeunit "Probe Observer"; Variant_: Text)
    var
        Row: Record "REC LateLoad Row";
    begin
        Lib.ReinsertSameId(OtherName, 'other', 200, 'blob-other');
        Row.ChangeCompany(OtherName);
        Row.SetLoadFields(Id);
        Row.Get(1);
        Sleep(100);
        case Variant_ of
            'SameIdBlob':
                Lib.ReinsertSameId(OtherName, 'again', 200, 'blob-other');
            'SameIdNoBlob':
                Lib.ReinsertSameId(OtherName, 'again', 200, '');
            'OtherId':
                begin
                    Lib.DeleteRow(OtherName);
                    Lib.InsertRow(OtherName, 'again', 200, 'blob-other');
                end;
        end;
        Guard(Observer, Row, 'ReadName');
    end;

    // The call inside asserterror, after a Commit: a call that returns is rolled back by the Error that ends the block, after its rows are read.
    local procedure Guard(var Observer: Codeunit "Probe Observer"; var Row: Record "REC LateLoad Row"; CallName: Text)
    var
        Result: Text;
        ErrorCode: Text;
        ErrorText: Text;
        Own: Text;
        Other: Text;
        Renamed: Text;
    begin
        Commit();
        ClearLastError();
        asserterror begin
            Result := Call(Row, CallName);
            ErrorCode := GetLastErrorCode();
            ErrorText := GetLastErrorText();
            Own := Lib.Describe('', 1);
            Other := Lib.Describe(OtherName, 1);
            Renamed := Lib.Describe(OtherName, 9);
            Error('cell done');
        end;
        if GetLastErrorText() <> 'cell done' then begin
            Result := 'No';
            ErrorCode := GetLastErrorCode();
            ErrorText := GetLastErrorText();
            Own := Lib.Describe('', 1);
            Other := Lib.Describe(OtherName, 1);
            Renamed := Lib.Describe(OtherName, 9);
        end;
        Observer.Observe('result', Result);
        Observer.Observe('code', ErrorCode);
        Observer.Observe('text', ErrorText);
        Observer.Observe('own', Own);
        Observer.Observe('other', Other);
        if Renamed <> 'gone' then
            Observer.Observe('row 9', Renamed);
    end;

    local procedure Call(var Row: Record "REC LateLoad Row"; CallName: Text): Text
    var
        Ok: Boolean;
    begin
        case CallName of
            'ReadName':
                exit('Yes|' + Row.Name);
            'LoadFields':
                Row.LoadFields(Name);
            'LoadFieldsUsed':
                begin
                    Ok := Row.LoadFields(Name);
                    exit(Format(Ok) + '|' + Format(Row.AreFieldsLoaded(Name)));
                end;
            'IfNotLoadFields':
                begin
                    if not Row.LoadFields(Name) then
                        exit('No|' + Format(Row.AreFieldsLoaded(Name)));
                    exit('Yes|' + Format(Row.AreFieldsLoaded(Name)));
                end;
            'DeleteStatement':
                Row.Delete();
            'RenameUsed':
                exit(Format(Row.Rename(9)));
            'AssignNameValidateName':
                begin
                    Row.Name := 'x';
                    Row.Validate(Name);
                end;
            'AssignNameValidateAmount':
                begin
                    Row.Name := 'x';
                    Row.Validate(Amount);
                end;
            'AssignNameDelete':
                begin
                    Row.Name := 'x';
                    exit(Format(Row.Delete()));
                end;
            'AssignBothDelete':
                begin
                    Row.Name := 'x';
                    Row.Amount := 5;
                    exit(Format(Row.Delete()));
                end;
            'AssignBlankDelete':
                begin
                    Row.Name := '';
                    exit(Format(Row.Delete()));
                end;
            'AssignNameRename':
                begin
                    Row.Name := 'x';
                    Row.Rename(9);
                end;
            'AssignBothRename':
                begin
                    Row.Name := 'x';
                    Row.Amount := 5;
                    Row.Rename(9);
                end;
            'AssignNameLoadFields':
                begin
                    Row.Name := 'x';
                    Row.LoadFields(Name);
                end;
            'AssignNameRead':
                begin
                    Row.Name := 'x';
                    exit('Yes|' + Row.Name);
                end;
            'LoadData':
                Row.LoadFields(Data);
            'LoadDataUsed':
                exit(Format(Row.LoadFields(Data)));
            'LoadNameData':
                Row.LoadFields(Name, Data);
            'LoadNameDataUsed':
                exit(Format(Row.LoadFields(Name, Data)));
            'LoadFieldsAmountName':
                Row.LoadFields(Amount, Name);
            'Modify':
                begin
                    Row.Amount := 77;
                    Row.Modify();
                end;
            'Validate':
                Row.Validate(Name, 'val');
            'Rename':
                Row.Rename(9);
            'Delete':
                exit(Format(Row.Delete()));
            'DeleteTrigger':
                exit(Format(Row.Delete(true)));
            else
                Error('unknown call %1', CallName);
        end;
        exit('Yes');
    end;

    // No rows stay behind, although the cell committed.
    // Row 1 of the company deleted and inserted again after the Get, with the Name 'again' and a new SystemId.
    local procedure RunNewRow(var Observer: Codeunit "Probe Observer"; CallName: Text; Where: Text)
    var
        Row: Record "REC LateLoad Row";
    begin
        Row.SetLoadFields(Id);
        if Where = 'Other' then
            Row.ChangeCompany(OtherName);
        Row.Get(1);
        if Where = 'Other' then begin
            Lib.DeleteRow(OtherName);
            Lib.InsertRow(OtherName, 'again', 200, 'blob-other');
        end else begin
            Lib.DeleteRow('');
            Lib.InsertRow('', 'again', 10, 'blob-own');
        end;
        Guard(Observer, Row, CallName);
    end;

    local procedure RunUnchanged(var Observer: Codeunit "Probe Observer"; CallName: Text)
    var
        Row: Record "REC LateLoad Row";
    begin
        Row.SetLoadFields(Id);
        Row.Get(1);
        Guard(Observer, Row, CallName);
    end;

    local procedure RunTryGone(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "REC LateLoad Row";
        Loaded: Boolean;
    begin
        Lib.DeleteRow(OtherName);
        Row.SetLoadFields(Id);
        Row.Get(1);
        Row.ChangeCompany(OtherName);
        ClearLastError();
        Loaded := TryLoadName(Row);
        Observer.Observe('result', Format(Loaded));
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('text', GetLastErrorText());
        Observer.Observe('own', Lib.Describe('', 1));
        Observer.Observe('other', Lib.Describe(OtherName, 1));
    end;

    [TryFunction]
    local procedure TryLoadName(var Row: Record "REC LateLoad Row")
    begin
        Row.LoadFields(Name);
    end;

    // The session row becomes the newer one: inserted again 100 ms after the other company's row.
    local procedure InsertOwnRowLater()
    begin
        Sleep(100);
        Lib.DeleteRow('');
        Lib.InsertRow('', 'own', 10, 'blob-own');
    end;

    // The session row without a Blob value, read there; the other company's row, with one, is reached.
    local procedure RunNoBlob(var Observer: Codeunit "Probe Observer"; State: Text)
    var
        Row: Record "REC LateLoad Row";
    begin
        if State = 'SameId' then begin
            Lib.ReinsertSameId('', 'own', 10, '');
            Sleep(100);
            Lib.ReinsertSameId(OtherName, 'other', 200, 'blob-other');
        end else begin
            Lib.DeleteRow('');
            Lib.InsertRow('', 'own', 10, '');
        end;
        Row.SetLoadFields(Id);
        Row.Get(1);
        Row.ChangeCompany(OtherName);
        Guard(Observer, Row, 'ReadName');
    end;

    // A partial Get (SetLoadFields(Id)) in the session company, then the reached row: another or the same SystemId in the other company, or
    // the own row deleted. After the call: whether the record says the Blob is loaded, and the Blob text the record holds.
    local procedure RunBlob(var Observer: Codeunit "Probe Observer"; CallName: Text; State: Text)
    var
        Row: Record "REC LateLoad Row";
        Content: Text;
    begin
        if State = 'SameId' then begin
            Lib.ReinsertSameId('', 'own', 10, 'blob-own');
            Sleep(100);
            Lib.ReinsertSameId(OtherName, 'other', 200, 'blob-other');
        end;
        Row.SetLoadFields(Id);
        Row.Get(1);
        if State = 'Gone' then
            Lib.DeleteRow('')
        else
            Row.ChangeCompany(OtherName);
        Observer.Observe('loaded before', Format(Row.AreFieldsLoaded(Data)));
        Guard(Observer, Row, CallName);
        Observer.Observe('loaded', Format(Row.AreFieldsLoaded(Data)));
        if not TryReadBlob(Row, Content) then
            Content := 'raised';
        Observer.Observe('blob', Content);
    end;

    [TryFunction]
    local procedure TryReadBlob(var Row: Record "REC LateLoad Row"; var Content: Text)
    var
        InStr: InStream;
    begin
        Content := '';
        Row.Data.CreateInStream(InStr);
        InStr.ReadText(Content);
    end;

    local procedure RunBlobLeftOut(var Observer: Codeunit "Probe Observer"; CallName: Text; State: Text)
    var
        Row: Record "REC LateLoad Row";
    begin
        if State = 'SameId' then begin
            Lib.ReinsertSameId('', 'own', 10, 'blob-own');
            Sleep(100);
            Lib.ReinsertSameId(OtherName, 'other', 200, 'blob-other');
        end;
        Row.SetLoadFields(Name, Amount);
        Row.Get(1);
        Row.ChangeCompany(OtherName);
        Guard(Observer, Row, CallName);
    end;

    // The session row without a Blob value, read there; the other company's row, with one and another SystemId, is reached.
    local procedure RunNoBlobCall(var Observer: Codeunit "Probe Observer"; CallName: Text)
    var
        Row: Record "REC LateLoad Row";
    begin
        Lib.DeleteRow('');
        Lib.InsertRow('', 'own', 10, '');
        Row.SetLoadFields(Id);
        Row.Get(1);
        Row.ChangeCompany(OtherName);
        Guard(Observer, Row, CallName);
    end;

    // A table with two Blob fields: the session row holds neither, the other company's row the second and, when asked, the first.
    local procedure RunTwoBlobs(var Observer: Codeunit "Probe Observer"; FirstToo: Boolean)
    var
        Row: Record "REC LateLoad Two Blobs";
        Other: Record "REC LateLoad Two Blobs";
        Value: Text;
        OutStr: OutStream;
        Read: Boolean;
    begin
        Row.Id := 1;
        Row.Name := 'own';
        Row.Insert();
        Other.ChangeCompany(OtherName);
        Other.Id := 1;
        Other.Name := 'other';
        if FirstToo then begin
            Other."First Blob".CreateOutStream(OutStr);
            OutStr.WriteText('first');
        end;
        Other."Second Blob".CreateOutStream(OutStr);
        OutStr.WriteText('second');
        Other.Insert();
        Clear(Row);
        Row.SetLoadFields(Id);
        Row.Get(1);
        Row.ChangeCompany(OtherName);
        ClearLastError();
        Read := TryReadTwoName(Row, Value);
        Observer.Observe('result', Format(Read));
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('text', GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryReadTwoName(var Row: Record "REC LateLoad Two Blobs"; var Value: Text)
    begin
        Value := Row.Name;
    end;

    local procedure TwoBlobText(FieldName: Text): Text
    begin
        exit('The field ''' + FieldName + ''' on table ''REC LateLoad Two Blobs'' has changed in the database between initial and JIT load. ' +
            'The fields causing the JIT load are: ''Name''.\\The error may be transient if multiple users are editing the same record ' +
            'or permanent if the same user edits the record while keeping an old record.\\Identification values: ''Id=''1''''\    ');
    end;

    local procedure Finish(var Observer: Codeunit "Probe Observer")
    begin
        Lib.CleanUp(OtherName);
        Commit();
        Observer.Verify();
    end;

    // Name assigned, a LoadFields(Amount) that is caught, then the record's Name, read in a second TryFunction.
    local procedure RunAssignedAfterError(var Observer: Codeunit "Probe Observer"; State: Text)
    var
        Row: Record "REC LateLoad Row";
        Value: Text;
        Loaded: Boolean;
    begin
        Row.SetLoadFields(Id);
        Row.Get(1);
        if State = 'Gone' then
            Lib.DeleteRow('')
        else
            Row.ChangeCompany(OtherName);
        Row.Name := 'x';
        ClearLastError();
        Loaded := TryLoadAmount(Row);
        Observer.Observe('result', Format(Loaded));
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('text', GetLastErrorText());
        Observer.Observe('loaded', Format(Row.AreFieldsLoaded(Name)));
        ClearLastError();
        if not TryReadRowName(Row, Value) then
            Value := 'raised';
        Observer.Observe('name', Value);
        Observer.Observe('name code', GetLastErrorCode());
        Observer.Observe('name text', GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryLoadAmount(var Row: Record "REC LateLoad Row")
    begin
        Row.LoadFields(Amount);
    end;

    [TryFunction]
    local procedure TryReadRowName(var Row: Record "REC LateLoad Row"; var Value: Text)
    begin
        Value := Row.Name;
    end;

    local procedure NotCurrentText(): Text
    begin
        exit('The changes to the REC LateLoad Row record cannot be saved because some information on the page is not up-to-date. ' +
            'Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1''');
    end;

    local procedure GoneText(): Text
    begin
        exit('The REC LateLoad Row does not exist. Identification fields and values: Id=''1''');
    end;

    local procedure JitText(Fields: Text): Text
    begin
        exit('JIT loading of field(s): ''' + Fields + ''' failed for table: ''REC LateLoad Row'' identification values: ''Id=''1''''');
    end;

    local procedure InconsistentText(FieldName: Text; Causing: Text): Text
    begin
        exit('The field ''' + FieldName + ''' on table ''REC LateLoad Row'' has changed in the database between initial and JIT load. ' +
            'The fields causing the JIT load are: ''' + Causing + '''.\\The error may be transient if multiple users are editing the same record ' +
            'or permanent if the same user edits the record while keeping an old record.\\Identification values: ''Id=''1''''\    ');
    end;

    var
        Lib: Codeunit "REC LateLoad Calls Lib";
        OtherName: Text;
}
