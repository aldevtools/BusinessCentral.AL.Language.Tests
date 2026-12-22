// Probe: what a field assigned before a later call counts as on a partial record, and calls on rows that changed behind it
//   (AL Runner issue 11100)
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setloadfields-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own table 64605, test codeunit 64605
// The other company is the first row of Company that is not CompanyName(). Each company holds row 1: Name 'own', Amount 10, Blob 'blob-own'
//   in the session company; 'other', 200, 'blob-other' in the other. Every cell loads only Id (SetLoadFields(Id)) unless it says otherwise,
//   then Get(1), the state, the write before the call, a Commit, and the call inside asserterror.
// Readings: "result" is Yes for a call that returns (Delete and the used LoadFields give their value), No for one that raises; "code" and
//   "text"; "name", "amount" and "loaded Name", "loaded Amount" are the record variable's after the call; "own", "other" and "row 9" are the
//   rows (Name/Amount/Blob has a value). In a cell that raises the rows are read after the rollback of the asserterror block, so they show the
//   committed state, not what the call had done before it raised.
// Every cell only observes (Observer.Finish()); nothing is expected.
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

codeunit 64605 "REC AssignLoad Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure A1_AreFieldsLoaded_Observed()
    // CLAIM: (A1) Name assigned, then AreFieldsLoaded(Name) and AreFieldsLoaded(Amount) with no other call.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'Id', 'Unchanged', 'AssignName', 'None', 'Loaded');
        Finish(Observer);
    end;

    [Test]
    procedure A2_ReadName_Observed()
    // CLAIM: (A2) Name assigned, then Name read, then AreFieldsLoaded of Name and Amount.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'Id', 'Unchanged', 'AssignName', 'None', 'Name,Loaded');
        Finish(Observer);
    end;

    [Test]
    procedure A3_LoadFieldsName_Observed()
    // CLAIM: (A3) Name assigned, then the statement LoadFields(Name), then Name and AreFieldsLoaded of Name and Amount.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'Id', 'Unchanged', 'AssignName', 'LoadName', 'Name,Loaded');
        Finish(Observer);
    end;

    [Test]
    procedure A4_LoadFieldsNameUsed_Unchanged_Observed()
    // CLAIM: (A4) Name assigned, then Ok := LoadFields(Name), the row unchanged: Ok and Name.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'Id', 'Unchanged', 'AssignName', 'LoadNameUsed', 'Name');
        Finish(Observer);
    end;

    [Test]
    procedure A5_LoadFieldsNameAmount_Unchanged_Observed()
    // CLAIM: (A5) Name assigned, then LoadFields(Name, Amount), the row unchanged: what it raises, Name and Amount.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'Id', 'Unchanged', 'AssignName', 'LoadNameAmount', 'Name,Amount');
        Finish(Observer);
    end;

    [Test]
    procedure A6_ValidateName_Unchanged_Observed()
    // CLAIM: (A6) Name assigned, then Validate(Name, 'y'), the row unchanged: what it raises, and Name.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'Id', 'Unchanged', 'AssignName', 'ValidateName', 'Name');
        Finish(Observer);
    end;

    [Test]
    procedure A4_LoadFieldsNameUsed_Gone_Observed()
    // CLAIM: (A4) Name assigned, then Ok := LoadFields(Name), the row deleted by another variable after the Get: Ok and Name.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'Id', 'Gone', 'AssignName', 'LoadNameUsed', 'Name');
        Finish(Observer);
    end;

    [Test]
    procedure A5_LoadFieldsNameAmount_Gone_Observed()
    // CLAIM: (A5) Name assigned, then LoadFields(Name, Amount), the row deleted by another variable after the Get: what it raises, Name and
    //   Amount.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'Id', 'Gone', 'AssignName', 'LoadNameAmount', 'Name,Amount');
        Finish(Observer);
    end;

    [Test]
    procedure A6_ValidateName_Gone_Observed()
    // CLAIM: (A6) Name assigned, then Validate(Name, 'y'), the row deleted by another variable after the Get: what it raises, and Name.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'Id', 'Gone', 'AssignName', 'ValidateName', 'Name');
        Finish(Observer);
    end;

    [Test]
    procedure A4_LoadFieldsNameUsed_OtherCo_Observed()
    // CLAIM: (A4) Name assigned, then Ok := LoadFields(Name), after ChangeCompany to a company whose row 1 has another SystemId: Ok and
    //   Name.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'Id', 'OtherCo', 'AssignName', 'LoadNameUsed', 'Name');
        Finish(Observer);
    end;

    [Test]
    procedure A5_LoadFieldsNameAmount_OtherCo_Observed()
    // CLAIM: (A5) Name assigned, then LoadFields(Name, Amount), after ChangeCompany to a company whose row 1 has another SystemId: what it
    //   raises, Name and Amount.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'Id', 'OtherCo', 'AssignName', 'LoadNameAmount', 'Name,Amount');
        Finish(Observer);
    end;

    [Test]
    procedure A6_ValidateName_OtherCo_Observed()
    // CLAIM: (A6) Name assigned, then Validate(Name, 'y'), after ChangeCompany to a company whose row 1 has another SystemId: what it
    //   raises, and Name.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'Id', 'OtherCo', 'AssignName', 'ValidateName', 'Name');
        Finish(Observer);
    end;

    [Test]
    procedure A7_Delete_Observed()
    // CLAIM: (A7) Name assigned, then Delete(), the row unchanged: what it returns and leaves.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'Id', 'Unchanged', 'AssignName', 'Delete', '');
        Finish(Observer);
    end;

    [Test]
    procedure A7_Rename_Observed()
    // CLAIM: (A7) Name assigned, then Rename(9), the row unchanged: what it returns and the row 9 it leaves.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'Id', 'Unchanged', 'AssignName', 'Rename', '');
        Finish(Observer);
    end;

    [Test]
    procedure B1_AreFieldsLoaded_Observed()
    // CLAIM: (B1) Validate(Name, 'y') as the first write, then AreFieldsLoaded(Name) and AreFieldsLoaded(Amount).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'Id', 'Unchanged', 'ValidateName', 'None', 'Loaded');
        Finish(Observer);
    end;

    [Test]
    procedure B2_LoadFieldsName_Observed()
    // CLAIM: (B2) Validate(Name, 'y') as the first write, then LoadFields(Name), then Name.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'Id', 'Unchanged', 'ValidateName', 'LoadName', 'Name');
        Finish(Observer);
    end;

    [Test]
    procedure B3_ReadName_Gone_Observed()
    // CLAIM: (B3) Validate(Name, 'y') as the first write, then another variable deletes the row and Name is read.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'Id', 'Gone', 'ValidateName', 'None', 'Name');
        Finish(Observer);
    end;

    [Test]
    procedure B3_LoadFieldsName_Gone_Observed()
    // CLAIM: (B3) Validate(Name, 'y') as the first write, then another variable deletes the row, then LoadFields(Name).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'Id', 'Gone', 'ValidateName', 'LoadName', '');
        Finish(Observer);
    end;

    [Test]
    procedure C_Delete_OtherId_Observed()
    // CLAIM: (C) Only the Blob left out (SetLoadFields(Name, Amount)), Delete, the row deleted and inserted again after the Get.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'NameAmount', 'OtherId', '', 'Delete', '');
        Finish(Observer);
    end;

    [Test]
    procedure C_Rename_OtherId_Observed()
    // CLAIM: (C) Only the Blob left out (SetLoadFields(Name, Amount)), Rename, the row deleted and inserted again after the Get.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'NameAmount', 'OtherId', '', 'Rename', '');
        Finish(Observer);
    end;

    [Test]
    procedure D_Delete_OtherId_Observed()
    // CLAIM: (D) No SetLoadFields, Delete, the row deleted and inserted again after the Get.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'All', 'OtherId', '', 'Delete', '');
        Finish(Observer);
    end;

    [Test]
    procedure D_Delete_OtherCo_Observed()
    // CLAIM: (D) No SetLoadFields, Delete, after ChangeCompany to a company whose row 1 has another SystemId.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'All', 'OtherCo', '', 'Delete', '');
        Finish(Observer);
    end;

    [Test]
    procedure D_Rename_OtherId_Observed()
    // CLAIM: (D) No SetLoadFields, Rename, the row deleted and inserted again after the Get.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'All', 'OtherId', '', 'Rename', '');
        Finish(Observer);
    end;

    [Test]
    procedure D_Rename_OtherCo_Observed()
    // CLAIM: (D) No SetLoadFields, Rename, after ChangeCompany to a company whose row 1 has another SystemId.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'All', 'OtherCo', '', 'Rename', '');
        Finish(Observer);
    end;

    [Test]
    procedure D_Modify_OtherId_Observed()
    // CLAIM: (D) No SetLoadFields, Modify, the row deleted and inserted again after the Get.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'All', 'OtherId', '', 'Modify', '');
        Finish(Observer);
    end;

    [Test]
    procedure D_Modify_OtherCo_Observed()
    // CLAIM: (D) No SetLoadFields, Modify, after ChangeCompany to a company whose row 1 has another SystemId.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'All', 'OtherCo', '', 'Modify', '');
        Finish(Observer);
    end;

    [Test]
    procedure E_BlobLeftOut_Delete_Modified_Observed()
    // CLAIM: (E) Only the Blob left out, Delete after another variable only modified the row (Amount 77).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'NameAmount', 'Modified', '', 'Delete', '');
        Finish(Observer);
    end;

    [Test]
    procedure E_BlobLeftOut_Rename_Modified_Observed()
    // CLAIM: (E) Only the Blob left out, Rename after another variable only modified the row (Amount 77).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'NameAmount', 'Modified', '', 'Rename', '');
        Finish(Observer);
    end;

    [Test]
    procedure E_WholeRow_Delete_Modified_Observed()
    // CLAIM: (E) No SetLoadFields, Delete after another variable only modified the row (Amount 77).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'All', 'Modified', '', 'Delete', '');
        Finish(Observer);
    end;

    [Test]
    procedure E_WholeRow_Rename_Modified_Observed()
    // CLAIM: (E) No SetLoadFields, Rename after another variable only modified the row (Amount 77).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'All', 'Modified', '', 'Rename', '');
        Finish(Observer);
    end;

    [Test]
    procedure E_WholeRow_Modify_Modified_Observed()
    // CLAIM: (E) No SetLoadFields, Modify after another variable only modified the row (Amount 77).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Observer);
        Cell(Observer, 'All', 'Modified', '', 'Modify', '');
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
        Observer.Finish();
    end;

    local procedure CleanUp()
    var
        Row: Record "REC AssignLoad Row";
        OtherRow: Record "REC AssignLoad Row";
    begin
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
}
