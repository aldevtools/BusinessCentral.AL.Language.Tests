// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-rename-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), self-contained objects table 72053, codeunit 72054
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Settles docs/probes-needed.md row: Table globals (above the Page Insert and Modify row): Rename - OnRename runs on the variable's instance like the other write triggers; not probed
// Facts: the table global Trace after Insert, Rename and Modify on the same variable, on a copy of the variable, and after a failing Rename (key already taken); what Rec and xRec hold in OnRename
// BC versions: 29 (27 and 28 by CI)

table 72053 "LT PnD Rename Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    var
        Trace: Text;

    procedure GetTrace(): Text
    begin
        exit(Trace);
    end;

    procedure SetTrace(NewTrace: Text)
    begin
        Trace := NewTrace;
    end;

    trigger OnInsert()
    begin
        Trace += 'insert(' + Format(Id) + ');';
    end;

    trigger OnModify()
    begin
        Trace += 'modify(' + Format(Id) + ' x=' + Format(xRec.Id) + ');';
    end;

    trigger OnRename()
    begin
        Trace += 'rename(' + Format(Id) + ' x=' + Format(xRec.Id) + ');';
    end;
}

codeunit 72054 "LT PnD Rename Globals"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Rename_SameVariable_SeesGlobalsOfInsert()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT PnD Rename Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert(true);
        Observer.Observe('afterInsert', Row.GetTrace());
        Row.Rename(2);
        Observer.Observe('afterRename', Row.GetTrace());
        Observer.Observe('idAfterRename', Format(Row.Id));
        Row.Name := 'x';
        Row.Modify(true);
        Observer.Observe('afterModify', Row.GetTrace());
        Observer.Expect('afterInsert', 'insert(1);');
        Observer.Expect('afterRename', 'insert(1);rename(2 x=1);');
        Observer.Expect('idAfterRename', '2');
        Observer.Expect('afterModify', 'insert(1);rename(2 x=1);modify(2 x=2);');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_FreshVariable_SeesOnlyItsOwn()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT PnD Rename Row";
        Other: Record "LT PnD Rename Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert(true);
        Other.Get(1);
        Observer.Observe('otherBefore', Other.GetTrace());
        Other.Rename(5);
        Observer.Observe('otherAfter', Other.GetTrace());
        Observer.Observe('rowAfter', Row.GetTrace());
        Observer.Expect('otherBefore', '');
        Observer.Expect('otherAfter', 'rename(5 x=1);');
        Observer.Expect('rowAfter', 'insert(1);');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_CopyOfVariable()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT PnD Rename Row";
        CopyRow: Record "LT PnD Rename Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert(true);
        CopyRow := Row;
        Observer.Observe('copyTrace', CopyRow.GetTrace());
        CopyRow.Rename(7);
        Observer.Observe('copyAfterRename', CopyRow.GetTrace());
        Observer.Observe('rowTrace', Row.GetTrace());
        Observer.Expect('copyTrace', '');
        Observer.Expect('copyAfterRename', 'rename(7 x=1);');
        Observer.Expect('rowTrace', 'insert(1);');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_ClearAndReset_ResetTheGlobal()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT PnD Rename Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert(true);
        Row.Rename(2);
        Row.Reset();
        Observer.Observe('afterReset', Row.GetTrace());
        Row.Rename(3);
        Observer.Observe('renameAfterReset', Row.GetTrace());
        Clear(Row);
        Observer.Observe('afterClear', Row.GetTrace());
        Observer.Expect('afterReset', '');
        Observer.Expect('renameAfterReset', 'rename(3 x=2);');
        Observer.Expect('afterClear', '');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_AfterSetTraceEmpty()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT PnD Rename Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Row.SetTrace('');
        Row.Rename(2);
        Observer.Observe('renameAfterEmptyTrace', Row.GetTrace());
        Observer.Expect('renameAfterEmptyTrace', 'rename(2 x=1);');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_KeyTaken_Fails()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT PnD Rename Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Row.Id := 2;
        Row.Insert();
        Row.Get(1);
        Row.SetTrace('');
        asserterror Row.Rename(2);
        Observer.ObserveError('keyTaken');
        Observer.Observe('traceAfterFailure', Row.GetTrace());
        Observer.Expect('keyTaken|text', 'The record in table LT PnD Rename Row already exists. Identification fields and values: Id=''2''');
        Observer.Expect('keyTaken|code', 'DB:RecordExists');
        Observer.Expect('traceAfterFailure', 'rename(2 x=1);');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TriggerSeesIdAndXRec()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT PnD Rename Row";
    begin
        Row.DeleteAll();
        Row.Id := 10;
        Row.Insert();
        Row.SetTrace('');
        Row.Rename(11);
        Row.Rename(12);
        Observer.Observe('trace', Row.GetTrace());
        Observer.Expect('trace', 'rename(11 x=10);rename(12 x=11);');
        Observer.Verify();
    end;

    local procedure Prep()
    var
        Rec: Record "LT DbT Sys";
        Cp: Record "LT DbT Sys Copy";
    begin
        Rec.DeleteAll(false);
        Cp.DeleteAll(false);
    end;

    local procedure Add(Id: Integer; Name: Text)
    var
        Rec: Record "LT DbT Sys";
    begin
        Rec.Init();
        Rec.Id := Id;
        Rec.Name := CopyStr(Name, 1, 30);
        Rec.Insert(true);
    end;

    [Test]
    procedure Rename_KeepsSystemId()
    var
        A: Record "LT DbT Sys";
        B: Record "LT DbT Sys";
        Before: Guid;
        BeforeCreated: DateTime;
        Observer: Codeunit "Probe Observer";
    begin
        Prep();
        Add(1, 'a');
        A.Get(1);
        Before := A.SystemId;
        BeforeCreated := A.SystemCreatedAt;
        A.Rename(2);
        Observer.Observe('systemid on variable', Format(A.SystemId = Before));
        B.Get(2);
        Observer.Observe('systemid after rename', Format(B.SystemId = Before));
        Observer.Observe('created at after rename', Format(B.SystemCreatedAt = BeforeCreated));
        Observer.Observe('modified >= created', Format(B.SystemModifiedAt >= B.SystemCreatedAt));
        Observer.Observe('old key', Format(B.Get(1)));
        Observer.Expect('systemid on variable', 'Yes');
        Observer.Expect('systemid after rename', 'Yes');
        Observer.Expect('created at after rename', 'Yes');
        Observer.Expect('modified >= created', 'Yes');
        Observer.Expect('old key', 'No');
        Observer.Verify();
    end;


    [Test]
    procedure RenameOfAnotherTable_ReStampsPropagatedRows()
    var
        Observer: Codeunit "Probe Observer";
        P: Record "LT PnA SF P";
        C: Record "LT PnA SF C";
        PAt: DateTime;
        CAt: DateTime;
        CCreated: DateTime;
        PId: Guid;
    begin
        P.DeleteAll();
        C.DeleteAll();
        P.Code := 'A';
        P.Insert();
        C.Entry := 1;
        C.PRef := 'A';
        C.Insert();
        C.Entry := 2;
        C.PRef := 'Z';
        C.Insert();
        P.Get('A');
        PAt := P.SystemModifiedAt;
        PId := P.SystemId;
        C.Get(1);
        CAt := C.SystemModifiedAt;
        CCreated := C.SystemCreatedAt;
        Sleep(30);
        P.Rename('B');
        P.Get('B');
        Observer.Observe('renamed-row-systemid-same', Format(P.SystemId = PId));
        Observer.Observe('renamed-row-restamped', Format(P.SystemModifiedAt > PAt));
        C.Get(1);
        Observer.Observe('child-propagated', C.PRef);
        Observer.Observe('child-restamped', Format(C.SystemModifiedAt > CAt));
        Observer.Observe('child-createdat-same', Format(C.SystemCreatedAt = CCreated));
        C.Get(2);
        Observer.Observe('unrelated-child-untouched', C.PRef);
        Observer.Observe('unrelated-child-stamp-untouched', Format(C.SystemModifiedAt = C.SystemCreatedAt));
        P.DeleteAll();
        C.DeleteAll();
        Observer.Expect('renamed-row-systemid-same', 'Yes');
        Observer.Expect('renamed-row-restamped', 'Yes');
        Observer.Expect('child-propagated', 'B');
        Observer.Expect('child-restamped', 'Yes');
        Observer.Expect('child-createdat-same', 'Yes');
        Observer.Expect('unrelated-child-untouched', 'Z');
        Observer.Expect('unrelated-child-stamp-untouched', 'Yes');
        Observer.Verify();
    end;

    local procedure Initialize()
    begin
        if HasTableConnection(TableConnectionType::CRM, ConnectionNameTok) then
            UnregisterTableConnection(TableConnectionType::CRM, ConnectionNameTok);
        RegisterTableConnection(TableConnectionType::CRM, ConnectionNameTok, TestConnectionStringTok);
        SetDefaultTableConnection(TableConnectionType::CRM, ConnectionNameTok);
    end;

    local procedure UnregisterAndVerify()
    begin
        UnregisterTableConnection(TableConnectionType::CRM, ConnectionNameTok);
        Observer.Verify();
    end;

    local procedure StoredNote(Id: Guid): Text
    var
        T: Record "SES CRM Triggered";
    begin
        if not T.Get(Id) then
            exit('<not found>');
        exit(T.Note);
    end;

    [TryFunction]
    local procedure TryRename(var T: Record "SES CRM Triggered"; NewId: Guid)
    begin
        T.Rename(NewId);
    end;

    [Test]
    procedure Crm_Rename_OnRename()
    var
        T: Record "SES CRM Triggered";
        NewId: Guid;
    begin
        Initialize();
        T.ThingId := CreateGuid();
        T.Insert(false);
        NewId := CreateGuid();
        if TryRename(T, NewId) then
            Observer.Observe('rename', 'ok')
        else
            Observer.ObserveError('rename');
        Observer.Observe('note after rename', T.Note);
        Observer.Observe('stored note', StoredNote(NewId));
        Observer.Expect('rename', 'ok');
        Observer.Expect('note after rename', 'rename trigger');
        Observer.Expect('stored note', 'rename trigger');
        UnregisterAndVerify();
    end;

    var
        Observer: Codeunit "Probe Observer";
        ConnectionNameTok: Label 'SESTRIG', Locked = true;
        TestConnectionStringTok: Label '@@test@@', Locked = true;
        Log: Codeunit "LT PnA TX Log";

    [TryFunction]
    local procedure TryVerify(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Verify();
    end;

    local procedure RowVersion_RenameAfterInsert_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVS Steps";
        Row: Record "RVS Row";
        Ins: BigInteger;
    begin
        Steps.Start(0);
        Row.Id := 1;
        Row.Insert();
        Ins := Row.SystemRowVersion;
        Row.Rename(2);
        Observer.Observe('rename row/ins', Steps.Rel(Row.SystemRowVersion, Ins));
        Steps.Snap(Observer, 'rename', Row.SystemRowVersion);
        Steps.Next(Observer, 'after');
        Observer.Expect('rename row/ins', 'greater');
        Observer.Expect('rename last/prev', 'greater');
        Observer.Expect('rename last/row', 'same or greater');
        Observer.Expect('rename min/min0', 'same');
        Observer.Expect('rename min/last1', 'less');
        Observer.Expect('after next/last1', 'same');
    end;

    [Test]
    procedure RowVersion_RenameAfterInsert()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            RowVersion_RenameAfterInsert_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        RowVersion_RenameAfterInsert_Body(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Rename_AlwaysRunsTriggers()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT PnA TX";
    begin
        R.DeleteAll(false);
        R.Code := 'A';
        R.Insert(false);
        Log.Reset();
        R.Rename('B');
        Observer.Observe('rename', Log.Get());
        Observer.Expect('rename', 'base-rename:A>B;ext-rename:A>B');
        Observer.Verify();
    end;
}
