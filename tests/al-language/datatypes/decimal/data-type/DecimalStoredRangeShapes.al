// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/decimal/decimal-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160), ALTFixtureCleanup; own tables 85371 to 85376, table extension and query 85371,
//   codeunits 85371 (log), 85372 and 85373 (run by a cell), 85374 (subscribers), 85375 (cells), 85376 (tests)
// local object: the tables differ in the fields and the code that decide when the write is sent (none, a Blob field, an AutoIncrement
//   field, a trigger with subscribers, a unique key, the order of declaration), which is under test; the cells commit, and the log shows the order.
// Area: a value past the range of a Decimal field, -999,999,999,999,999.99 .. 999,999,999,999,999.99, that CalcSums put into the record
//   without an error, and what then writes the record: Insert, Modify, Rename and TransferFields in all forms, which statement after
//   a queued Insert raises, which of two errors comes first, and code that changes the value during the write. Also OutStream.Write.
//   A result is the steps that ran and then `raises <value>` for the range error, another error as it is, or `done`, for a positive value, a
//   negative one and one in range. Behind it in brackets: `past` or the amount the record holds afterwards, and `id` when it has a SystemId.
//   The end of a test without TransactionModel AutoRollback is in tests/al-language-isolation-probe/src/PendingRangeErrorAtTestEnd.al.
//   Skipped: page controls and XMLports (other writers than AL code), DataTransfer (runs only in install and upgrade code).
//   Measured on a local BC 28.5 (Linux, W1, en-US session).
// BC versions: 27, 28, 29 by CI
table 85371 "DEC StoredShape Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Amount; Decimal) { }
        field(3; Other; Decimal) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

tableextension 85371 "DEC StoredShape Ext" extends "DEC StoredShape Row"
{
    fields
    {
        field(85371; "DEC Ext Amount"; Decimal) { DataClassification = SystemMetadata; }
    }
}

table 85372 "DEC StoredShape Blob"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Amount; Decimal) { }
        field(4; Picture; Blob) { }
        field(5; Total; Decimal) { FieldClass = FlowField; CalcFormula = sum("DEC StoredShape Row".Amount); }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 85373 "DEC StoredShape Auto"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { AutoIncrement = true; }
        field(2; Amount; Decimal) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 85375 "DEC StoredShape Two"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Amount; Decimal) { }
        field(3; Other; Decimal) { }
        field(4; "Unique No."; Integer) { }
        field(5; "On Date"; Date) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(Uq; "Unique No.") { Unique = true; }
    }
}

table 85376 "DEC StoredShape Turned"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(3; Other; Decimal) { }
        field(2; Amount; Decimal) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 85374 "DEC StoredShape Code"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Amount; Decimal) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    var
        StepLog: Codeunit "DEC StoredShape Log";
    begin
        StepLog.Change('trigger', Rec.Amount);
        if StepLog.IsPast('trigger') then
            StepLog.Sum(Rec);
    end;

    trigger OnModify()
    var
        StepLog: Codeunit "DEC StoredShape Log";
    begin
        StepLog.Change('trigger', Rec.Amount);
        if StepLog.IsPast('trigger') then
            StepLog.Sum(Rec);
    end;
}

query 85371 "DEC StoredShape Query"
{
    elements
    {
        dataitem(Row; "DEC StoredShape Row")
        {
            column(Id; Id) { }
        }
    }
}

codeunit 85371 "DEC StoredShape Log"
{
    SingleInstance = true;

    var
        Steps: List of [Text];
        Mode: Text;

    procedure Start()
    begin
        Clear(Steps);
        Mode := '';
    end;

    procedure SetMode(NewMode: Text)
    begin
        Mode := NewMode;
    end;

    // The code at `Where` sets the amount to 7, or by CalcSums to the sum past the range, when the cell asks for it.
    procedure Change(Where: Text; var Amount: Decimal)
    begin
        Add(Where);
        if Mode = Where then
            Amount := 7;
    end;

    procedure IsPast(Where: Text): Boolean
    begin
        exit(Mode = Where + ' past');
    end;

    procedure Sum(var Row: Record "DEC StoredShape Code")
    begin
        Row.CalcSums(Amount);
    end;

    procedure Add(Step: Text)
    begin
        Steps.Add(Step);
    end;

    procedure AsText() T: Text
    var
        Step: Text;
    begin
        foreach Step in Steps do
            T += Step + ';';
    end;
}

codeunit 85372 "DEC StoredShape Empty"
{
    trigger OnRun()
    begin
    end;
}

codeunit 85373 "DEC StoredShape Insert"
{
    TableNo = "DEC StoredShape Row";

    trigger OnRun()
    begin
        Rec.Insert();
    end;
}

codeunit 85374 "DEC StoredShape Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"DEC StoredShape Code", 'OnBeforeInsertEvent', '', false, false)]
    local procedure BeforeInsert(var Rec: Record "DEC StoredShape Code")
    var
        StepLog: Codeunit "DEC StoredShape Log";
    begin
        StepLog.Change('before event', Rec.Amount);
        if StepLog.IsPast('before event') then
            StepLog.Sum(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"DEC StoredShape Code", 'OnAfterInsertEvent', '', false, false)]
    local procedure AfterInsert(var Rec: Record "DEC StoredShape Code")
    var
        StepLog: Codeunit "DEC StoredShape Log";
    begin
        StepLog.Change('after event', Rec.Amount);
        if StepLog.IsPast('after event') then
            StepLog.Sum(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"DEC StoredShape Code", 'OnBeforeModifyEvent', '', false, false)]
    local procedure BeforeModify(var Rec: Record "DEC StoredShape Code")
    var
        StepLog: Codeunit "DEC StoredShape Log";
    begin
        StepLog.Change('before event', Rec.Amount);
        if StepLog.IsPast('before event') then
            StepLog.Sum(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"DEC StoredShape Code", 'OnAfterModifyEvent', '', false, false)]
    local procedure AfterModify(var Rec: Record "DEC StoredShape Code")
    var
        StepLog: Codeunit "DEC StoredShape Log";
    begin
        StepLog.Change('after event', Rec.Amount);
        if StepLog.IsPast('after event') then
            StepLog.Sum(Rec);
    end;
}

codeunit 85375 "DEC StoredShape Probe"
{
    var
        Src: Record "DEC StoredShape Row";
        GRow: Record "DEC StoredShape Row";
        GBlob: Record "DEC StoredShape Blob";
        GAuto: Record "DEC StoredShape Auto";
        GCode: Record "DEC StoredShape Code";
        GTwo: Record "DEC StoredShape Two";
        GTurned: Record "DEC StoredShape Turned";
        TempRow: Record "DEC StoredShape Row" temporary;
        TempTwo: Record "DEC StoredShape Two" temporary;
        StepLog: Codeunit "DEC StoredShape Log";

    procedure Cell(var Observer: Codeunit "Probe Observer"; Name: Text)
    begin
        Observer.Observe(Name, Run(Name, 999999999999999.99, 999999999999999.99) + ' | ' + Run(Name, -999999999999999.99, -999999999999999.99) + ' | ' + Run(Name, 1, 1));
    end;

    procedure ValueCell(var Observer: Codeunit "Probe Observer"; Name: Text; V: Decimal; W: Decimal)
    begin
        Observer.Observe('value ' + Name, Run('insert used', V, W) + ' | ' + Run('insert', V, W) + ' | ' + Run('modify', V, W));
    end;

    // The error at the end rolls the rows back, but for a cell with a Commit: then they are deleted. Behind the error: `past` when the
    // record that was written still holds the value, else its amount, and `id` when it has a SystemId.
    local procedure Run(Name: Text; V: Decimal; W: Decimal) T: Text
    var
        NoId: Guid;
    begin
        StepLog.Start();
        DeleteRows();
        Commit();
        Clear(GRow);
        Clear(GBlob);
        Clear(GAuto);
        Clear(GCode);
        Clear(GTwo);
        Clear(GTurned);
        Clear(TempTwo);
        TempRow.Reset();
        TempRow.DeleteAll();
        Clear(TempRow);
        asserterror
        begin
            Seed(V, W);
            Write(Name);
            Error('done');
        end;
        T := StepLog.AsText() + ErrorText();
        case true of
            Name = 'transferfields two temporary':
                T += Fields(TempTwo.Id, TempTwo.Amount, TempTwo.Other);
            Name.StartsWith('transferfields into turned'):
                T += Fields(GTurned.Id, GTurned.Amount, GTurned.Other);
            Name.StartsWith('transferfields two') or Name.StartsWith('transferfields from turned'):
                T += Fields(GTwo.Id, GTwo.Amount, GTwo.Other);
            Name.Contains('two tables') or Name.Contains('unique key'):
                T += State(GTwo.Amount, NoId);
            Name.StartsWith('transferfields other'):
                T += ' target ' + Format(GBlob.Id, 0, 9) + State(GBlob.Amount, GBlob.SystemId);
            Name.StartsWith('blob'):
                T += State(GBlob.Amount, GBlob.SystemId);
            // The SystemId of a failed Insert of a taken key is not part of this area.
            Name.StartsWith('insert taken key'):
                T += State(GRow.Amount, NoId);
            Name.StartsWith('auto'):
                T += State(GAuto.Amount, GAuto.SystemId) + ',' + Format(GAuto.Id = 0, 0, 9);
            Name.Contains(' sets ') or Name.Contains(' code '):
                T += State(GCode.Amount, GCode.SystemId);
            else
                T += State(GRow.Amount, GRow.SystemId);
        end;
        DeleteRows();
        Commit();
    end;

    local procedure State(Amount: Decimal; Id: Guid): Text
    var
        T: Text;
    begin
        if Abs(Amount) > 999999999999999.99 then
            T := 'past'
        else
            T := Format(Amount, 0, 9);
        if not IsNullGuid(Id) then
            T += ',id';
        exit(' [' + T + ']');
    end;

    local procedure Fields(Id: Integer; Amount: Decimal; Other: Decimal): Text
    begin
        exit(' target ' + Format(Id, 0, 9) + State(Amount, ZeroId()) + State(Other, ZeroId()));
    end;

    local procedure ZeroId() Id: Guid
    begin
    end;

    [TryFunction]
    local procedure TryCount(var O: Record "DEC StoredShape Row")
    begin
        if O.Count() > 0 then;
    end;

    [TryFunction]
    local procedure TryCountTwo()
    begin
        if GTwo.Count() > 0 then;
    end;

    [TryFunction]
    local procedure TryInsert()
    begin
        GRow.Insert();
        StepLog.Add('inside');
    end;

    [TryFunction]
    local procedure TryUsedInsert()
    begin
        if GRow.Insert() then
            StepLog.Add('inside');
    end;

    [TryFunction]
    local procedure TryModify()
    begin
        GRow.Id := 1;
        GRow.SystemId := Src.SystemId;
        GRow.Modify();
        StepLog.Add('inside');
    end;

    local procedure DeleteRows()
    var
        T: Record "DEC StoredShape Two";
        U: Record "DEC StoredShape Turned";
        B: Record "DEC StoredShape Blob";
        A: Record "DEC StoredShape Auto";
        C: Record "DEC StoredShape Code";
        R: Record "DEC StoredShape Row";
    begin
        R.DeleteAll();
        T.DeleteAll();
        U.DeleteAll();
        B.DeleteAll();
        A.DeleteAll();
        C.DeleteAll();
    end;

    // The rows 1 and 2, whose sum is the value: the records of the tables hold it in Amount.
    local procedure Seed(V: Decimal; W: Decimal)
    var
        I: Integer;
    begin
        Clear(Src);
        Src.Id := 2;
        Src.Amount := W;
        Src.Other := W;
        Src."DEC Ext Amount" := W;
        Src.Insert();
        Clear(Src);
        Src.Id := 1;
        Src.Amount := V;
        Src.Other := V;
        Src."DEC Ext Amount" := V;
        Src.Insert();
        Src.Get(1);
        GRow := Src;
        GRow.CalcSums(Amount);
        GRow.Id := 3;
        Clear(GRow.SystemId);
        for I := 1 to 2 do begin
            Clear(GBlob);
            GBlob.Id := I;
            Clear(GAuto);
            Clear(GCode);
            GCode.Id := I;
            GBlob.Amount := Src.Amount;
            GAuto.Amount := Src.Amount;
            GCode.Amount := Src.Amount;
            if I = 2 then begin
                GBlob.Amount := W;
                GAuto.Amount := W;
                GCode.Amount := W;
            end;
            Clear(GTwo);
            GTwo.Id := I;
            GTwo.Amount := GBlob.Amount;
            GTwo."Unique No." := I;
            GTwo.Insert();
            Clear(GTurned);
            GTurned.Id := I;
            GTurned.Amount := GBlob.Amount;
            GTurned.Other := GBlob.Amount;
            GTurned.Insert();
            GBlob.Insert();
            GAuto.Insert();
            GCode.Insert();
        end;
        Clear(GBlob);
        Clear(GAuto);
        Clear(GCode);
        GBlob.Id := 3;
        PastBlob();
        PastAuto();
        PastCode();
        Clear(GTurned);
        GTwo.CalcSums(Amount);
        GTwo.Id := 3;
        GTwo."Unique No." := 3;
        Clear(GTwo.SystemId);
        StepLog.Start();
    end;

    local procedure PastBlob()
    begin
        GBlob.CalcSums(Amount);
    end;

    // A third row: the sum of this table differs from the one of the first table.
    local procedure MoreTwo()
    var
        Keep: Record "DEC StoredShape Two";
    begin
        Keep.Id := 9;
        Keep.Amount := Src.Amount;
        Keep."Unique No." := 9;
        Keep.Insert();
        GTwo.CalcSums(Amount);
    end;

    local procedure PastAuto()
    begin
        GAuto.CalcSums(Amount);
    end;

    local procedure ChangeCode()
    var
        Changed: Record "DEC StoredShape Code";
    begin
        Changed.Get(3);
        Changed.Amount := 2;
        Changed.Modify();
    end;

    local procedure PastCode()
    begin
        GCode.CalcSums(Amount);
    end;

    local procedure ErrorText() T: Text
    var
        Before: Text;
        Behind: Text;
    begin
        T := GetLastErrorText();
        Before := 'The value of Decimal parameter  is outside of the permitted range. The current value is: ';
        Behind := '. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.';
        if (GetLastErrorCode() = 'OutsidePermittedRange') and T.StartsWith(Before) and T.EndsWith(Behind) then
            exit('raises ' + CopyStr(T, StrLen(Before) + 1, StrLen(T) - StrLen(Before) - StrLen(Behind)));
        if T <> 'done' then
            T := GetLastErrorCode() + ' ' + T;
    end;

    local procedure Write(Name: Text)
    var
        O: Record "DEC StoredShape Row";
        RR: RecordRef;
        Qry: Query "DEC StoredShape Query";
        Rid: RecordId;
        Ok: Boolean;
    begin
        case Name of
            'next count':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    if O.Count() > 0 then;
                    StepLog.Add('next');
                end;
            'next isempty':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    if O.IsEmpty() then;
                    StepLog.Add('next');
                end;
            'next get missing':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    if O.Get(99) then;
                    StepLog.Add('next');
                end;
            'next modify same':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    GRow.Modify();
                    StepLog.Add('next');
                end;
            'next delete same':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    GRow.Delete();
                    StepLog.Add('next');
                end;
            'next get same':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    if O.Get(3) then;
                    StepLog.Add('next');
                end;
            'next findfirst':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    if O.FindFirst() then;
                    StepLog.Add('next');
                end;
            'next findset':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    if O.FindSet() then;
                    StepLog.Add('next');
                end;
            'next find':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    if O.Find('-') then;
                    StepLog.Add('next');
                end;
            'next calcsums':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    O.CalcSums(Other);
                    StepLog.Add('next');
                end;
            'next getbysystemid':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    if O.GetBySystemId(CreateGuid()) then;
                    StepLog.Add('next');
                end;
            'next countapprox':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    if O.CountApprox() > 0 then;
                    StepLog.Add('next');
                end;
            'next modifyall':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    O.ModifyAll(Other, 2);
                    StepLog.Add('next');
                end;
            'next modify':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    O := Src;
                    O.Other := 2;
                    if O.Modify() then;
                    StepLog.Add('next');
                end;
            'next delete':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    O := Src;
                    if O.Delete() then;
                    StepLog.Add('next');
                end;
            'next deleteall':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    O.DeleteAll();
                    StepLog.Add('next');
                end;
            'next rename':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    O := Src;
                    if O.Rename(9) then;
                    StepLog.Add('next');
                end;
            'next insert':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    O.Id := 4;
                    O.Insert();
                    StepLog.Add('next');
                end;
            'next insert used':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    O.Id := 4;
                    if O.Insert() then;
                    StepLog.Add('next');
                end;
            'next locktable':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    O.LockTable();
                    StepLog.Add('next');
                end;
            'next other table':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    if GAuto.Count() > 0 then;
                    StepLog.Add('next');
                end;
            'next recordref count':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    RR.Open(Database::"DEC StoredShape Row");
                    if RR.Count() > 0 then;
                    StepLog.Add('next');
                end;
            'next query':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    Qry.Open();
                    if Qry.Read() then;
                    StepLog.Add('next');
                end;
            'next flowfield':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    GBlob.CalcFields(Total);
                    StepLog.Add('next');
                end;
            'next codeunit run':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    Codeunit.Run(Codeunit::"DEC StoredShape Empty");
                    StepLog.Add('next');
                end;
            'next commit':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    Commit();
                    StepLog.Add('next');
                end;
            'next selectlatestversion':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    SelectLatestVersion();
                    StepLog.Add('next');
                end;
            'next get':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    if O.Get(1) then;
                    StepLog.Add('next');
                end;
            'next get unread':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    if O.Get(2) then;
                    StepLog.Add('next');
                end;
            'next count of a read row':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    O.SetRange(Id, 1);
                    if O.Count() > 0 then;
                    StepLog.Add('next');
                end;
            'next insert twice':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    O.Id := 4;
                    O.Insert();
                    StepLog.Add('second');
                    O.Get(4);
                    StepLog.Add('next');
                end;
            'next get recordid':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    Evaluate(Rid, Format(Src.RecordId));
                    if O.Get(Rid) then;
                    StepLog.Add('next');
                end;
            'next get recordid missing':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    O.Id := 99;
                    Rid := O.RecordId;
                    if O.Get(Rid) then;
                    StepLog.Add('next');
                end;
            'queue third':
                begin
                    Clear(O);
                    O.Id := 11;
                    O.Insert();
                    StepLog.Add('row');
                    Clear(O);
                    O.Id := 12;
                    O.Insert();
                    StepLog.Add('row');
                    GRow.Insert();
                    StepLog.Add('returned');
                end;
            'queue fourth':
                begin
                    Clear(O);
                    O.Id := 11;
                    O.Insert();
                    StepLog.Add('row');
                    Clear(O);
                    O.Id := 12;
                    O.Insert();
                    StepLog.Add('row');
                    Clear(O);
                    O.Id := 13;
                    O.Insert();
                    StepLog.Add('row');
                    GRow.Insert();
                    StepLog.Add('returned');
                end;
            'queue fifth':
                begin
                    Clear(O);
                    O.Id := 11;
                    O.Insert();
                    StepLog.Add('row');
                    Clear(O);
                    O.Id := 12;
                    O.Insert();
                    StepLog.Add('row');
                    Clear(O);
                    O.Id := 13;
                    O.Insert();
                    StepLog.Add('row');
                    Clear(O);
                    O.Id := 14;
                    O.Insert();
                    StepLog.Add('row');
                    GRow.Insert();
                    StepLog.Add('returned');
                end;
            'queue sixth':
                begin
                    Clear(O);
                    O.Id := 11;
                    O.Insert();
                    StepLog.Add('row');
                    Clear(O);
                    O.Id := 12;
                    O.Insert();
                    StepLog.Add('row');
                    Clear(O);
                    O.Id := 13;
                    O.Insert();
                    StepLog.Add('row');
                    Clear(O);
                    O.Id := 14;
                    O.Insert();
                    StepLog.Add('row');
                    Clear(O);
                    O.Id := 15;
                    O.Insert();
                    StepLog.Add('row');
                    GRow.Insert();
                    StepLog.Add('returned');
                end;
            'queue then four':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    Clear(O);
                    O.Id := 11;
                    O.Insert();
                    StepLog.Add('row');
                    Clear(O);
                    O.Id := 12;
                    O.Insert();
                    StepLog.Add('row');
                    Clear(O);
                    O.Id := 13;
                    O.Insert();
                    StepLog.Add('row');
                    Clear(O);
                    O.Id := 14;
                    O.Insert();
                    StepLog.Add('row');
                end;
            'queue then five':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    Clear(O);
                    O.Id := 11;
                    O.Insert();
                    StepLog.Add('row');
                    Clear(O);
                    O.Id := 12;
                    O.Insert();
                    StepLog.Add('row');
                    Clear(O);
                    O.Id := 13;
                    O.Insert();
                    StepLog.Add('row');
                    Clear(O);
                    O.Id := 14;
                    O.Insert();
                    StepLog.Add('row');
                    Clear(O);
                    O.Id := 15;
                    O.Insert();
                    StepLog.Add('row');
                end;
            'queue two past':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    GRow.Id := 4;
                    GRow.Insert();
                    StepLog.Add('second');
                    if O.Count() > 0 then;
                end;
            'end asserterror':
                begin
                    asserterror GRow.Insert();
                    StepLog.Add('caught ' + ErrorText());
                end;
            'end asserterror true':
                begin
                    asserterror GRow.Insert(true);
                    StepLog.Add('caught ' + ErrorText());
                end;
            'end asserterror block':
                begin
                    asserterror
                    begin
                        O := GRow;
                        O.Insert();
                    end;
                    StepLog.Add('caught ' + ErrorText());
                end;
            'end codeunit run':
                begin
                    Commit();
                    Codeunit.Run(Codeunit::"DEC StoredShape Insert", GRow);
                    StepLog.Add('returned');
                    if O.Count() > 0 then;
                end;
            'end codeunit run used':
                begin
                    Commit();
                    Ok := Codeunit.Run(Codeunit::"DEC StoredShape Insert", GRow);
                    StepLog.Add(Format(Ok, 0, 9) + ' ' + ErrorText());
                    if O.Get(3) then
                        StepLog.Add('stored');
                end;
            'insert':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    if O.Count() > 0 then;
                end;
            'insert used':
                begin
                    if GRow.Insert() then
                        StepLog.Add('true')
                    else
                        StepLog.Add('false');
                end;
            'recordref insert':
                begin
                    RR.GetTable(GRow);
                    RR.Insert();
                    StepLog.Add('returned');
                    if O.Count() > 0 then;
                end;
            'recordref insert used':
                begin
                    RR.GetTable(GRow);
                    if RR.Insert() then
                        StepLog.Add('true')
                    else
                        StepLog.Add('false');
                end;
            'insert true':
                begin
                    GRow.Insert(true);
                    StepLog.Add('returned');
                    if O.Count() > 0 then;
                end;
            'insert true used':
                begin
                    if GRow.Insert(true) then
                        StepLog.Add('true')
                    else
                        StepLog.Add('false');
                end;
            'recordref insert true':
                begin
                    RR.GetTable(GRow);
                    RR.Insert(true);
                    StepLog.Add('returned');
                    if O.Count() > 0 then;
                end;
            'recordref insert true used':
                begin
                    RR.GetTable(GRow);
                    if RR.Insert(true) then
                        StepLog.Add('true')
                    else
                        StepLog.Add('false');
                end;
            'insert false':
                begin
                    GRow.Insert(false);
                    StepLog.Add('returned');
                    if O.Count() > 0 then;
                end;
            'insert false used':
                begin
                    if GRow.Insert(false) then
                        StepLog.Add('true')
                    else
                        StepLog.Add('false');
                end;
            'insert true true':
                begin
                    GRow.SystemId := CreateGuid();
                    GRow.Insert(true, true);
                    StepLog.Add('returned');
                    if O.Count() > 0 then;
                end;
            'insert true true used':
                begin
                    GRow.SystemId := CreateGuid();
                    if GRow.Insert(true, true) then
                        StepLog.Add('true')
                    else
                        StepLog.Add('false');
                end;
            'insert false true':
                begin
                    GRow.SystemId := CreateGuid();
                    GRow.Insert(false, true);
                    StepLog.Add('returned');
                    if O.Count() > 0 then;
                end;
            'insert false true used':
                begin
                    GRow.SystemId := CreateGuid();
                    if GRow.Insert(false, true) then
                        StepLog.Add('true')
                    else
                        StepLog.Add('false');
                end;
            'blob insert':
                begin
                    GBlob.Insert();
                    StepLog.Add('returned');
                    if GBlob.Count() > 0 then;
                end;
            'blob insert used':
                begin
                    if GBlob.Insert() then
                        StepLog.Add('true')
                    else
                        StepLog.Add('false');
                end;
            'blob insert true':
                begin
                    GBlob.Insert(true);
                    StepLog.Add('returned');
                    if GBlob.Count() > 0 then;
                end;
            'blob insert true used':
                begin
                    if GBlob.Insert(true) then
                        StepLog.Add('true')
                    else
                        StepLog.Add('false');
                end;
            'auto insert':
                begin
                    GAuto.Insert();
                    StepLog.Add('returned');
                    if GAuto.Count() > 0 then;
                end;
            'auto insert used':
                begin
                    if GAuto.Insert() then
                        StepLog.Add('true')
                    else
                        StepLog.Add('false');
                end;
            'auto insert true':
                begin
                    GAuto.Insert(true);
                    StepLog.Add('returned');
                    if GAuto.Count() > 0 then;
                end;
            'auto insert true used':
                begin
                    if GAuto.Insert(true) then
                        StepLog.Add('true')
                    else
                        StepLog.Add('false');
                end;
            'extension field insert':
                begin
                    GRow.Amount := 1;
                    GRow.CalcSums("DEC Ext Amount");
                    GRow.Insert();
                    StepLog.Add('returned');
                    if O.Count() > 0 then;
                end;
            'extension field insert used':
                begin
                    GRow.Amount := 1;
                    GRow.CalcSums("DEC Ext Amount");
                    if GRow.Insert() then;
                end;
            'extension field modify':
                begin
                    GRow.Id := 1;
                    GRow.SystemId := Src.SystemId;
                    GRow.Amount := 1;
                    GRow.CalcSums("DEC Ext Amount");
                    GRow.Modify();
                end;
            'second field insert':
                begin
                    GRow.Amount := 1;
                    GRow.CalcSums(Other);
                    GRow.Insert();
                    StepLog.Add('returned');
                    if O.Count() > 0 then;
                end;
            'second field modify':
                begin
                    GRow.Id := 1;
                    GRow.SystemId := Src.SystemId;
                    GRow.Amount := 1;
                    GRow.CalcSums(Other);
                    GRow.Modify();
                end;
            'two fields first smaller insert used':
                begin
                    O := Src;
                    O.Id := 20;
                    O.Insert();
                    GRow.Amount := 1;
                    GRow.CalcSums(Other);
                    GRow.SetRange(Id, 1, 2);
                    GRow.CalcSums(Amount);
                    if GRow.Insert() then;
                end;
            'two fields first smaller modify':
                begin
                    GRow.Id := 1;
                    GRow.SystemId := Src.SystemId;
                    O := Src;
                    O.Id := 20;
                    O.Insert();
                    GRow.Amount := 1;
                    GRow.CalcSums(Other);
                    GRow.SetRange(Id, 1, 2);
                    GRow.CalcSums(Amount);
                    GRow.Modify();
                end;
            'two fields second smaller insert used':
                begin
                    O := Src;
                    O.Id := 20;
                    O.Insert();
                    GRow.Amount := 1;
                    GRow.CalcSums(Amount);
                    GRow.SetRange(Id, 1, 2);
                    GRow.CalcSums(Other);
                    if GRow.Insert() then;
                end;
            'two fields second smaller modify':
                begin
                    GRow.Id := 1;
                    GRow.SystemId := Src.SystemId;
                    O := Src;
                    O.Id := 20;
                    O.Insert();
                    GRow.Amount := 1;
                    GRow.CalcSums(Amount);
                    GRow.SetRange(Id, 1, 2);
                    GRow.CalcSums(Other);
                    GRow.Modify();
                end;
            'two fields extension smaller insert used':
                begin
                    O := Src;
                    O.Id := 20;
                    O.Insert();
                    GRow.Amount := 1;
                    GRow.CalcSums(Other);
                    GRow.SetRange(Id, 1, 2);
                    GRow.CalcSums("DEC Ext Amount");
                    if GRow.Insert() then;
                end;
            'two fields extension smaller modify':
                begin
                    GRow.Id := 1;
                    GRow.SystemId := Src.SystemId;
                    O := Src;
                    O.Id := 20;
                    O.Insert();
                    GRow.Amount := 1;
                    GRow.CalcSums(Other);
                    GRow.SetRange(Id, 1, 2);
                    GRow.CalcSums("DEC Ext Amount");
                    GRow.Modify();
                end;
            'two tables read second':
                begin
                    MoreTwo();
                    GRow.Insert();
                    StepLog.Add('returned');
                    GTwo.Insert();
                    StepLog.Add('second');
                    if GTwo.Count() > 0 then;
                    StepLog.Add('next');
                    if O.Count() > 0 then;
                end;
            'two tables read first':
                begin
                    MoreTwo();
                    GRow.Insert();
                    StepLog.Add('returned');
                    GTwo.Insert();
                    StepLog.Add('second');
                    if O.Count() > 0 then;
                end;
            'two tables commit':
                begin
                    MoreTwo();
                    GRow.Insert();
                    StepLog.Add('returned');
                    GTwo.Insert();
                    StepLog.Add('second');
                    Commit();
                end;
            'two tables first caught':
                begin
                    MoreTwo();
                    GRow.Insert();
                    StepLog.Add('returned');
                    GTwo.Insert();
                    StepLog.Add('second');
                    if not TryCount(O) then
                        StepLog.Add('caught ' + ErrorText());
                    if GTwo.Count() > 0 then;
                    StepLog.Add('next');
                end;
            'two tables second caught':
                begin
                    MoreTwo();
                    GRow.Insert();
                    StepLog.Add('returned');
                    GTwo.Insert();
                    StepLog.Add('second');
                    if not TryCountTwo() then
                        StepLog.Add('caught ' + ErrorText());
                    if O.Count() > 0 then;
                    StepLog.Add('next');
                end;
            'two tables second valid':
                begin
                    GTwo.Amount := 1;
                    GRow.Insert();
                    StepLog.Add('returned');
                    GTwo.Insert();
                    StepLog.Add('second');
                    if GTwo.Get(3) then
                        StepLog.Add('stored');
                    if O.Count() > 0 then;
                end;
            'two tables taken key first read second':
                begin
                    MoreTwo();
                    O := Src;
                    O.Insert();
                    StepLog.Add('returned');
                    GTwo.Insert();
                    StepLog.Add('second');
                    if GTwo.Count() > 0 then;
                    StepLog.Add('next');
                    if O.Count() > 0 then;
                end;
            'two tables taken key first read first':
                begin
                    MoreTwo();
                    O := Src;
                    O.Insert();
                    StepLog.Add('returned');
                    GTwo.Insert();
                    StepLog.Add('second');
                    if O.Count() > 0 then;
                end;
            'two tables taken key second read second':
                begin
                    MoreTwo();
                    GTwo.Id := 1;
                    GTwo.Amount := 1;
                    GRow.Insert();
                    StepLog.Add('returned');
                    GTwo.Insert();
                    StepLog.Add('second');
                    if GTwo.Count() > 0 then;
                    StepLog.Add('next');
                    if O.Count() > 0 then;
                end;
            'two tables taken key second read first':
                begin
                    MoreTwo();
                    GTwo.Id := 1;
                    GTwo.Amount := 1;
                    GRow.Insert();
                    StepLog.Add('returned');
                    GTwo.Insert();
                    StepLog.Add('second');
                    if O.Count() > 0 then;
                end;
            'one table past then taken key':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    O := Src;
                    O.Insert();
                    StepLog.Add('second');
                    if O.Count() > 0 then;
                end;
            'one table taken key then past':
                begin
                    O := Src;
                    O.Insert();
                    StepLog.Add('returned');
                    GRow.Insert();
                    StepLog.Add('second');
                    if O.Count() > 0 then;
                end;
            'one table past then taken key caught':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    O := Src;
                    O.Insert();
                    StepLog.Add('second');
                    if not TryCount(O) then
                        StepLog.Add('caught ' + ErrorText());
                    if O.Count() > 0 then;
                    StepLog.Add('next');
                end;
            'one table taken key then past caught':
                begin
                    O := Src;
                    O.Insert();
                    StepLog.Add('returned');
                    GRow.Insert();
                    StepLog.Add('second');
                    if not TryCount(O) then
                        StepLog.Add('caught ' + ErrorText());
                    if O.Count() > 0 then;
                    StepLog.Add('next');
                end;
            'one table two past caught':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    GRow.Id := 4;
                    GRow.Insert();
                    StepLog.Add('second');
                    if not TryCount(O) then
                        StepLog.Add('caught ' + ErrorText());
                    if O.Count() > 0 then;
                    StepLog.Add('next');
                end;
            'one table past then valid caught':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    O := Src;
                    O.Id := 4;
                    O.Insert();
                    StepLog.Add('second');
                    if not TryCount(O) then
                        StepLog.Add('caught ' + ErrorText());
                    if O.Count() > 0 then;
                    StepLog.Add('next');
                    if O.Get(4) then
                        StepLog.Add('stored 4');
                end;
            'one table taken key then valid caught':
                begin
                    O := Src;
                    O.Insert();
                    StepLog.Add('returned');
                    O := Src;
                    O.Id := 4;
                    O.Insert();
                    StepLog.Add('second');
                    if not TryCount(O) then
                        StepLog.Add('caught ' + ErrorText());
                    if O.Count() > 0 then;
                    StepLog.Add('next');
                    if O.Get(4) then
                        StepLog.Add('stored 4');
                end;
            'one table valid then past then valid caught':
                begin
                    O := Src;
                    O.Id := 4;
                    O.Insert();
                    StepLog.Add('returned');
                    GRow.Insert();
                    O := Src;
                    O.Id := 5;
                    O.Insert();
                    StepLog.Add('second');
                    if not TryCount(O) then
                        StepLog.Add('caught ' + ErrorText());
                    if O.Count() > 0 then;
                    StepLog.Add('next');
                    if O.Get(4) then
                        StepLog.Add('stored 4');
                    if O.Get(5) then
                        StepLog.Add('stored 5');
                end;
            'two tables past then valid in other caught':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    GTwo.Id := 4;
                    GTwo.Amount := 1;
                    GTwo."Unique No." := 4;
                    GTwo.Insert();
                    StepLog.Add('second');
                    if not TryCount(O) then
                        StepLog.Add('caught ' + ErrorText());
                    if O.Count() > 0 then;
                    StepLog.Add('next');
                    if GTwo.Get(4) then
                        StepLog.Add('stored 4');
                end;
            'one table valid then past caught':
                begin
                    O := Src;
                    O.Id := 4;
                    O.Insert();
                    StepLog.Add('returned');
                    GRow.Insert();
                    StepLog.Add('second');
                    if not TryCount(O) then
                        StepLog.Add('caught ' + ErrorText());
                    if O.Count() > 0 then;
                    StepLog.Add('next');
                    if O.Get(4) then
                        StepLog.Add('stored 4');
                end;
            'one table past then used taken key':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    O := Src;
                    if not O.Insert() then
                        StepLog.Add('false');
                    if O.Count() > 0 then;
                end;
            'two tables past then date read second':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    GTwo.Amount := 1;
                    GTwo."On Date" := DMY2Date(1, 1, 1700);
                    GTwo.Insert();
                    StepLog.Add('second');
                    if GTwo.Count() > 0 then;
                    StepLog.Add('next');
                end;
            'two tables past then date read first':
                begin
                    GRow.Insert();
                    StepLog.Add('returned');
                    GTwo.Amount := 1;
                    GTwo."On Date" := DMY2Date(1, 1, 1700);
                    GTwo.Insert();
                    StepLog.Add('second');
                    if O.Count() > 0 then;
                end;
            'two tables date then past read second':
                begin
                    GTwo.Amount := 1;
                    GTwo."On Date" := DMY2Date(1, 1, 1700);
                    GTwo.Insert();
                    StepLog.Add('returned');
                    GRow.Insert();
                    StepLog.Add('second');
                    if O.Count() > 0 then;
                end;
            'two tables date then past read first':
                begin
                    GTwo.Amount := 1;
                    GTwo."On Date" := DMY2Date(1, 1, 1700);
                    GTwo.Insert();
                    StepLog.Add('returned');
                    GRow.Insert();
                    StepLog.Add('second');
                    if GTwo.Count() > 0 then;
                    StepLog.Add('next');
                end;
            'two tables date then past commit':
                begin
                    GTwo.Amount := 1;
                    GTwo."On Date" := DMY2Date(1, 1, 1700);
                    GTwo.Insert();
                    StepLog.Add('returned');
                    GRow.Insert();
                    StepLog.Add('second');
                    Commit();
                end;
            'two tables date then taken key read first':
                begin
                    GTwo.Amount := 1;
                    GTwo."On Date" := DMY2Date(1, 1, 1700);
                    GTwo.Insert();
                    StepLog.Add('returned');
                    O := Src;
                    O.Insert();
                    StepLog.Add('second');
                    if GTwo.Count() > 0 then;
                end;
            'two tables date then taken key read second':
                begin
                    GTwo.Amount := 1;
                    GTwo."On Date" := DMY2Date(1, 1, 1700);
                    GTwo.Insert();
                    StepLog.Add('returned');
                    O := Src;
                    O.Insert();
                    StepLog.Add('second');
                    if O.Count() > 0 then;
                end;
            'two tables taken key then date read second':
                begin
                    O := Src;
                    O.Insert();
                    StepLog.Add('returned');
                    GTwo.Amount := 1;
                    GTwo."On Date" := DMY2Date(1, 1, 1700);
                    GTwo.Insert();
                    StepLog.Add('second');
                    if GTwo.Count() > 0 then;
                end;
            'two tables taken key then date read first':
                begin
                    O := Src;
                    O.Insert();
                    StepLog.Add('returned');
                    GTwo.Amount := 1;
                    GTwo."On Date" := DMY2Date(1, 1, 1700);
                    GTwo.Insert();
                    StepLog.Add('second');
                    if O.Count() > 0 then;
                end;
            'two tables valid then date then past commit':
                begin
                    O := Src;
                    O.Id := 4;
                    O.Insert();
                    StepLog.Add('returned');
                    GTwo.Amount := 1;
                    GTwo."On Date" := DMY2Date(1, 1, 1700);
                    GTwo.Insert();
                    StepLog.Add('second');
                    GRow.Insert();
                    Commit();
                end;
            'two tables sent then date then past commit':
                begin
                    O := Src;
                    O.Id := 4;
                    O.Insert();
                    if O.Count() > 0 then;
                    StepLog.Add('returned');
                    GTwo.Amount := 1;
                    GTwo."On Date" := DMY2Date(1, 1, 1700);
                    GTwo.Insert();
                    StepLog.Add('second');
                    GRow.Insert();
                    Commit();
                end;
            'two tables committed then date then past commit':
                begin
                    O := Src;
                    O.Id := 4;
                    O.Insert();
                    Commit();
                    StepLog.Add('returned');
                    GTwo.Amount := 1;
                    GTwo."On Date" := DMY2Date(1, 1, 1700);
                    GTwo.Insert();
                    StepLog.Add('second');
                    GRow.Insert();
                    Commit();
                end;
            'two tables used then date then past commit':
                begin
                    O := Src;
                    O.Id := 4;
                    if O.Insert() then;
                    StepLog.Add('returned');
                    GTwo.Amount := 1;
                    GTwo."On Date" := DMY2Date(1, 1, 1700);
                    GTwo.Insert();
                    StepLog.Add('second');
                    GRow.Insert();
                    Commit();
                end;
            'two fields past and date':
                begin
                    GTwo."On Date" := DMY2Date(1, 1, 1700);
                    GTwo.Insert();
                    StepLog.Add('returned');
                    if GTwo.Count() > 0 then;
                end;
            'two fields past and date used':
                begin
                    GTwo."On Date" := DMY2Date(1, 1, 1700);
                    if GTwo.Insert() then;
                    StepLog.Add('returned');
                end;
            'two fields past and date modify':
                begin
                    GTwo.Id := 2;
                    GTwo."Unique No." := 2;
                    GTwo."On Date" := DMY2Date(1, 1, 1700);
                    GTwo.Modify();
                    StepLog.Add('returned');
                end;
            'two tables both taken keys read second':
                begin
                    O := Src;
                    O.Insert();
                    StepLog.Add('returned');
                    GTwo.Id := 1;
                    GTwo.Amount := 1;
                    GTwo.Insert();
                    StepLog.Add('second');
                    if GTwo.Count() > 0 then;
                end;
            'two tables both taken keys read first':
                begin
                    O := Src;
                    O.Insert();
                    StepLog.Add('returned');
                    GTwo.Id := 1;
                    GTwo.Amount := 1;
                    GTwo.Insert();
                    StepLog.Add('second');
                    if O.Count() > 0 then;
                end;
            'two tables both taken keys commit':
                begin
                    O := Src;
                    O.Insert();
                    StepLog.Add('returned');
                    GTwo.Id := 1;
                    GTwo.Amount := 1;
                    GTwo.Insert();
                    StepLog.Add('second');
                    Commit();
                end;
            'two tables both taken keys first caught':
                begin
                    O := Src;
                    O.Insert();
                    StepLog.Add('returned');
                    GTwo.Id := 1;
                    GTwo.Amount := 1;
                    GTwo.Insert();
                    StepLog.Add('second');
                    if not TryCount(O) then
                        StepLog.Add('caught ' + ErrorText());
                    if GTwo.Count() > 0 then;
                    StepLog.Add('next');
                end;
            'try insert used':
                begin
                    Ok := TryInsert();
                    StepLog.Add(Format(Ok, 0, 9) + ' ' + ErrorText());
                    if O.Count() > 0 then;
                    StepLog.Add('next');
                end;
            'try insert':
                begin
                    TryInsert();
                    StepLog.Add('returned');
                    if O.Count() > 0 then;
                    StepLog.Add('next');
                end;
            'try used insert used':
                begin
                    Ok := TryUsedInsert();
                    StepLog.Add(Format(Ok, 0, 9) + ' ' + ErrorText());
                    if O.Count() > 0 then;
                    StepLog.Add('next');
                end;
            'try modify used':
                begin
                    Ok := TryModify();
                    StepLog.Add(Format(Ok, 0, 9) + ' ' + ErrorText());
                    if O.Count() > 0 then;
                    StepLog.Add('next');
                end;
            'try read used':
                begin
                    GRow.Insert();
                    Ok := TryCount(O);
                    StepLog.Add(Format(Ok, 0, 9) + ' ' + ErrorText());
                    if O.Count() > 0 then;
                    StepLog.Add('next');
                end;
            'modify':
                begin
                    GRow.Id := 1;
                    GRow.SystemId := Src.SystemId;
                    GRow.Modify();
                    StepLog.Add('returned');
                end;
            'modify used':
                begin
                    GRow.Id := 1;
                    GRow.SystemId := Src.SystemId;
                    if GRow.Modify() then
                        StepLog.Add('true')
                    else
                        StepLog.Add('false');
                end;
            'modify true':
                begin
                    GRow.Id := 1;
                    GRow.SystemId := Src.SystemId;
                    GRow.Modify(true);
                    StepLog.Add('returned');
                end;
            'modify true used':
                begin
                    GRow.Id := 1;
                    GRow.SystemId := Src.SystemId;
                    if GRow.Modify(true) then
                        StepLog.Add('true')
                    else
                        StepLog.Add('false');
                end;
            'modify false':
                begin
                    GRow.Id := 1;
                    GRow.SystemId := Src.SystemId;
                    GRow.Modify(false);
                    StepLog.Add('returned');
                end;
            'modify false used':
                begin
                    GRow.Id := 1;
                    GRow.SystemId := Src.SystemId;
                    if GRow.Modify(false) then
                        StepLog.Add('true')
                    else
                        StepLog.Add('false');
                end;
            'recordref modify':
                begin
                    GRow.Id := 1;
                    GRow.SystemId := Src.SystemId;
                    RR.GetTable(GRow);
                    RR.Modify();
                    StepLog.Add('returned');
                end;
            'recordref modify true':
                begin
                    GRow.Id := 1;
                    GRow.SystemId := Src.SystemId;
                    RR.GetTable(GRow);
                    RR.Modify(true);
                    StepLog.Add('returned');
                end;
            'recordref modify used':
                begin
                    GRow.Id := 1;
                    GRow.SystemId := Src.SystemId;
                    RR.GetTable(GRow);
                    if RR.Modify() then
                        StepLog.Add('true')
                    else
                        StepLog.Add('false');
                end;
            'blob modify':
                begin
                    GBlob.Amount := 1;
                    GBlob.Insert();
                    PastBlob();
                    GBlob.Modify();
                    StepLog.Add('returned');
                end;
            'auto modify':
                begin
                    GAuto.Amount := 1;
                    GAuto.Insert();
                    PastAuto();
                    GAuto.Modify();
                    StepLog.Add('returned');
                end;
            'modify no row':
                begin
                    GRow.Modify();
                    StepLog.Add('returned');
                end;
            'modify no row used':
                begin
                    if GRow.Modify() then
                        StepLog.Add('true')
                    else
                        StepLog.Add('false');
                end;
            'modify stale':
                begin
                    O.Get(1);
                    O.Other := 3;
                    GRow.Get(1);
                    O.Modify();
                    GRow.CalcSums(Amount);
                    GRow.Modify();
                    StepLog.Add('returned');
                end;
            'insert taken key':
                begin
                    GRow.Id := 1;
                    GRow.Insert();
                    StepLog.Add('returned');
                    if O.Count() > 0 then;
                end;
            'insert taken key used':
                begin
                    GRow.Id := 1;
                    if GRow.Insert() then
                        StepLog.Add('true')
                    else
                        StepLog.Add('false');
                end;
            'insert taken unique key used':
                begin
                    GTwo."Unique No." := 1;
                    if GTwo.Insert() then
                        StepLog.Add('true')
                    else
                        StepLog.Add('false');
                end;
            'modify taken unique key':
                begin
                    GTwo.Id := 2;
                    GTwo."Unique No." := 1;
                    GTwo.Modify();
                    StepLog.Add('returned');
                end;
            'stale committed modify':
                begin
                    Commit();
                    GRow.Get(1);
                    O.Get(1);
                    O.Other := 3;
                    O.Modify();
                    Commit();
                    GRow.CalcSums(Amount);
                    GRow.Modify();
                    StepLog.Add('returned');
                end;
            'stale committed modify used':
                begin
                    Commit();
                    GRow.Get(1);
                    O.Get(1);
                    O.Other := 3;
                    O.Modify();
                    Commit();
                    GRow.CalcSums(Amount);
                    if GRow.Modify() then
                        StepLog.Add('true')
                    else
                        StepLog.Add('false');
                end;
            'blob insert taken key':
                begin
                    O.Reset();
                    GBlob.Amount := 1;
                    GBlob.Insert();
                    PastBlob();
                    GBlob.Insert();
                    StepLog.Add('returned');
                end;
            'stale committed code modify':
                begin
                    GCode.Id := 3;
                    GCode.Amount := 1;
                    GCode.Insert();
                    Commit();
                    GCode.Get(3);
                    ChangeCode();
                    Commit();
                    PastCode();
                    StepLog.Start();
                    GCode.Modify(true);
                    StepLog.Add('returned');
                end;
            'stale committed code modify false':
                begin
                    GCode.Id := 3;
                    GCode.Amount := 1;
                    GCode.Insert();
                    Commit();
                    GCode.Get(3);
                    ChangeCode();
                    Commit();
                    PastCode();
                    StepLog.Start();
                    GCode.Modify();
                    StepLog.Add('returned');
                end;
            'stale committed code modify used':
                begin
                    GCode.Id := 3;
                    GCode.Amount := 1;
                    GCode.Insert();
                    Commit();
                    GCode.Get(3);
                    ChangeCode();
                    Commit();
                    PastCode();
                    StepLog.Start();
                    if GCode.Modify(true) then;
                    StepLog.Add('returned');
                end;
            'stale committed code modify trigger sets in range':
                begin
                    GCode.Id := 3;
                    GCode.Amount := 1;
                    GCode.Insert();
                    Commit();
                    GCode.Get(3);
                    ChangeCode();
                    Commit();
                    PastCode();
                    StepLog.Start();
                    StepLog.SetMode('trigger');
                    GCode.Modify(true);
                    StepLog.Add('returned');
                end;
            'stale committed code modify trigger sets past':
                begin
                    GCode.Id := 3;
                    GCode.Amount := 1;
                    GCode.Insert();
                    Commit();
                    GCode.Get(3);
                    ChangeCode();
                    Commit();
                    PastCode();
                    StepLog.Start();
                    GCode.Amount := 1;
                    StepLog.SetMode('trigger past');
                    GCode.Modify(true);
                    StepLog.Add('returned');
                end;
            'insert taken unique key':
                begin
                    GTwo."Unique No." := 1;
                    GTwo.Insert();
                    StepLog.Add('returned');
                    if GTwo.Count() > 0 then;
                end;
            'stale committed rename':
                begin
                    Commit();
                    GRow.Get(1);
                    O.Get(1);
                    O.Other := 3;
                    O.Modify();
                    Commit();
                    GRow.CalcSums(Amount);
                    GRow.Rename(5);
                    StepLog.Add('returned');
                end;
            'insert trigger sets in range':
                begin
                    GCode.Id := 3;
                    StepLog.SetMode('trigger');
                    GCode.Insert(true);
                    StepLog.Add('returned');
                    if GCode.Count() > 0 then;
                    GCode.Get(3);
                    StepLog.Add(Format(GCode.Amount, 0, 9));
                end;
            'insert trigger sets past':
                begin
                    GCode.Id := 3;
                    GCode.Amount := 1;
                    StepLog.SetMode('trigger past');
                    GCode.Insert(true);
                    StepLog.Add('returned');
                    if GCode.Count() > 0 then;
                    GCode.Get(3);
                    StepLog.Add(Format(GCode.Amount, 0, 9));
                end;
            'modify trigger sets in range':
                begin
                    GCode.Id := 3;
                    GCode.Amount := 1;
                    GCode.Insert();
                    PastCode();
                    StepLog.Start();
                    StepLog.SetMode('trigger');
                    GCode.Modify(true);
                    StepLog.Add('returned');
                    if GCode.Count() > 0 then;
                    GCode.Get(3);
                    StepLog.Add(Format(GCode.Amount, 0, 9));
                end;
            'modify trigger sets past':
                begin
                    GCode.Id := 3;
                    GCode.Amount := 1;
                    GCode.Insert();
                    PastCode();
                    StepLog.Start();
                    GCode.Amount := 1;
                    StepLog.SetMode('trigger past');
                    GCode.Modify(true);
                    StepLog.Add('returned');
                    if GCode.Count() > 0 then;
                    GCode.Get(3);
                    StepLog.Add(Format(GCode.Amount, 0, 9));
                end;
            'insert before event sets in range':
                begin
                    GCode.Id := 3;
                    StepLog.SetMode('before event');
                    GCode.Insert(true);
                    StepLog.Add('returned');
                    if GCode.Count() > 0 then;
                    GCode.Get(3);
                    StepLog.Add(Format(GCode.Amount, 0, 9));
                end;
            'insert before event sets past':
                begin
                    GCode.Id := 3;
                    GCode.Amount := 1;
                    StepLog.SetMode('before event past');
                    GCode.Insert(true);
                    StepLog.Add('returned');
                    if GCode.Count() > 0 then;
                    GCode.Get(3);
                    StepLog.Add(Format(GCode.Amount, 0, 9));
                end;
            'modify before event sets in range':
                begin
                    GCode.Id := 3;
                    GCode.Amount := 1;
                    GCode.Insert();
                    PastCode();
                    StepLog.Start();
                    StepLog.SetMode('before event');
                    GCode.Modify(true);
                    StepLog.Add('returned');
                    if GCode.Count() > 0 then;
                    GCode.Get(3);
                    StepLog.Add(Format(GCode.Amount, 0, 9));
                end;
            'modify before event sets past':
                begin
                    GCode.Id := 3;
                    GCode.Amount := 1;
                    GCode.Insert();
                    PastCode();
                    StepLog.Start();
                    GCode.Amount := 1;
                    StepLog.SetMode('before event past');
                    GCode.Modify(true);
                    StepLog.Add('returned');
                    if GCode.Count() > 0 then;
                    GCode.Get(3);
                    StepLog.Add(Format(GCode.Amount, 0, 9));
                end;
            'insert after event sets in range':
                begin
                    GCode.Id := 3;
                    StepLog.SetMode('after event');
                    GCode.Insert(true);
                    StepLog.Add('returned');
                    if GCode.Count() > 0 then;
                    GCode.Get(3);
                    StepLog.Add(Format(GCode.Amount, 0, 9));
                end;
            'insert after event sets past':
                begin
                    GCode.Id := 3;
                    GCode.Amount := 1;
                    StepLog.SetMode('after event past');
                    GCode.Insert(true);
                    StepLog.Add('returned');
                    if GCode.Count() > 0 then;
                    GCode.Get(3);
                    StepLog.Add(Format(GCode.Amount, 0, 9));
                end;
            'modify after event sets in range':
                begin
                    GCode.Id := 3;
                    GCode.Amount := 1;
                    GCode.Insert();
                    PastCode();
                    StepLog.Start();
                    StepLog.SetMode('after event');
                    GCode.Modify(true);
                    StepLog.Add('returned');
                    if GCode.Count() > 0 then;
                    GCode.Get(3);
                    StepLog.Add(Format(GCode.Amount, 0, 9));
                end;
            'modify after event sets past':
                begin
                    GCode.Id := 3;
                    GCode.Amount := 1;
                    GCode.Insert();
                    PastCode();
                    StepLog.Start();
                    GCode.Amount := 1;
                    StepLog.SetMode('after event past');
                    GCode.Modify(true);
                    StepLog.Add('returned');
                    if GCode.Count() > 0 then;
                    GCode.Get(3);
                    StepLog.Add(Format(GCode.Amount, 0, 9));
                end;
            'rename':
                begin
                    GRow.Id := 1;
                    GRow.Rename(5);
                    StepLog.Add('returned');
                    if O.Get(5) then
                        StepLog.Add(Format(O.Amount, 0, 9));
                end;
            'rename used':
                begin
                    GRow.Id := 1;
                    if GRow.Rename(5) then
                        StepLog.Add('true')
                    else
                        StepLog.Add('false');
                    if O.Get(5) then
                        StepLog.Add(Format(O.Amount, 0, 9));
                end;
            'recordref rename':
                begin
                    GRow.Id := 1;
                    RR.GetTable(GRow);
                    RR.Rename(5);
                    StepLog.Add('returned');
                end;
            'recordref rename used':
                begin
                    GRow.Id := 1;
                    RR.GetTable(GRow);
                    if RR.Rename(5) then
                        StepLog.Add('true')
                    else
                        StepLog.Add('false');
                end;
            'rename taken key':
                begin
                    GRow.Id := 1;
                    GRow.Rename(2);
                    StepLog.Add('returned');
                end;
            'rename no row':
                begin
                    GRow.Rename(5);
                    StepLog.Add('returned');
                end;
            'delete':
                begin
                    GRow.Id := 1;
                    GRow.Delete();
                    StepLog.Add('returned');
                end;
            'modify back in range':
                begin
                    GRow.Id := 1;
                    GRow.SystemId := Src.SystemId;
                    GRow.Amount := 2;
                    GRow.Modify();
                    O.Get(1);
                    StepLog.Add(Format(O.Amount, 0, 9));
                end;
            'temporary insert':
                begin
                    TempRow := GRow;
                    TempRow.Insert();
                    StepLog.Add('returned');
                    if TempRow.Count() > 0 then;
                end;
            'temporary recordref insert':
                begin
                    RR.GetTable(TempRow);
                    TempRow := GRow;
                    RR.GetTable(TempRow);
                    RR.Insert();
                    StepLog.Add('returned');
                end;
            'temporary modify':
                begin
                    TempRow.Id := 3;
                    TempRow.Insert();
                    TempRow := GRow;
                    TempRow.Modify();
                    StepLog.Add('returned');
                end;
            'transferfields same table':
                begin
                    GBlob.Amount := 1;
                    O.TransferFields(GRow);
                    StepLog.Add('carried ' + Format(O.Amount = GRow.Amount, 0, 9));
                end;
            'transferfields same table without key':
                begin
                    GBlob.Amount := 1;
                    O.TransferFields(GRow, false);
                    StepLog.Add('carried ' + Format(O.Amount = GRow.Amount, 0, 9));
                end;
            'transferfields other table':
                begin
                    GBlob.Amount := 1;
                    GBlob.TransferFields(GRow);
                    StepLog.Add('carried ' + Format(GBlob.Amount = GRow.Amount, 0, 9));
                end;
            'transferfields other table without key':
                begin
                    GBlob.Amount := 1;
                    GBlob.TransferFields(GRow, false);
                    StepLog.Add('carried ' + Format(GBlob.Amount = GRow.Amount, 0, 9));
                end;
            'transferfields two amount':
                begin
                    GTwo.Id := 50;
                    GTwo.Amount := 7;
                    GTwo.Other := 8;
                    GRow.Other := 9;
                    GTwo.TransferFields(GRow);
                    StepLog.Add('returned');
                end;
            'transferfields two other':
                begin
                    GTwo.Id := 50;
                    GTwo.Amount := 7;
                    GTwo.Other := 8;
                    GRow.Amount := 1;
                    GRow.CalcSums(Other);
                    GTwo.TransferFields(GRow);
                    StepLog.Add('returned');
                end;
            'transferfields two without key':
                begin
                    GTwo.Id := 50;
                    GTwo.Amount := 7;
                    GTwo.Other := 8;
                    GRow.Other := 9;
                    GTwo.TransferFields(GRow, false);
                    StepLog.Add('returned');
                end;
            'transferfields two temporary':
                begin
                    TempTwo.Id := 50;
                    TempTwo.Amount := 7;
                    TempTwo.Other := 8;
                    GRow.Other := 9;
                    TempTwo.TransferFields(GRow);
                    StepLog.Add('returned');
                end;
            'transferfields two from temporary':
                begin
                    GTwo.Id := 50;
                    GTwo.Amount := 7;
                    GTwo.Other := 8;
                    TempRow := GRow;
                    TempRow.Other := 9;
                    GTwo.TransferFields(TempRow);
                    StepLog.Add('returned');
                end;
            'assign record':
                begin
                    O := GRow;
                    StepLog.Add('carried ' + Format(O.Amount = GRow.Amount, 0, 9));
                end;
            'copy record':
                begin
                    O.Copy(GRow);
                    StepLog.Add('carried ' + Format(O.Amount = GRow.Amount, 0, 9));
                end;
            'transferfields insert':
                begin
                    O.TransferFields(GRow);
                    O.Insert();
                    StepLog.Add('returned');
                    if O.Count() > 0 then;
                end;
            'recordref settable insert':
                begin
                    RR.GetTable(GRow);
                    RR.SetTable(O);
                    O.Insert();
                    StepLog.Add('returned');
                    if O.Count() > 0 then;
                end;
            'transferfields into turned':
                begin
                    GTurned.Id := 50;
                    GTurned.Amount := 7;
                    GTurned.Other := 8;
                    GRow.Other := 9;
                    GTurned.TransferFields(GRow);
                    StepLog.Add('returned');
                end;
            'transferfields into turned other':
                begin
                    GTurned.Id := 50;
                    GTurned.Amount := 7;
                    GTurned.Other := 8;
                    GRow.Amount := 1;
                    GRow.CalcSums(Other);
                    GTurned.TransferFields(GRow);
                    StepLog.Add('returned');
                end;
            'transferfields from turned':
                begin
                    GTwo.Id := 50;
                    GTwo.Amount := 7;
                    GTwo.Other := 8;
                    GTurned.Id := 3;
                    GTurned.Amount := GTwo.Amount;
                    GTurned.Other := 9;
                    GTurned.CalcSums(Amount);
                    GTwo.TransferFields(GTurned);
                    StepLog.Add('returned');
                end;
            'transferfields from turned other':
                begin
                    GTwo.Id := 50;
                    GTwo.Amount := 7;
                    GTwo.Other := 8;
                    GTurned.Id := 3;
                    GTurned.Amount := 1;
                    GTurned.CalcSums(Other);
                    GTwo.TransferFields(GTurned);
                    StepLog.Add('returned');
                end;
        end;
    end;

    // OutStream.Write of a Decimal into a Blob: the length of the stream behind it.
    procedure OutCell(var Observer: Codeunit "Probe Observer"; Name: Text)
    begin
        Observer.Observe('outstream ' + Name, Out(Name, 999999999999999.99, 999999999999999.99) + ' | ' + Out(Name, -999999999999999.99, -999999999999999.99) + ' | ' +
            Out(Name, 999999999999999.99, 0.001) + ' | ' + Out(Name, -999999999999999.99, -0.005) + ' | ' + Out(Name, 999999999999999.98, 0.01));
    end;

    local procedure Out(Name: Text; V: Decimal; W: Decimal) T: Text
    var
        OutStr: OutStream;
        D: Decimal;
        D2: Decimal;
    begin
        Clear(GBlob);
        StepLog.Start();
        StepLog.Start();
        D := V + W;
        D2 := 5;
        asserterror
        begin
            DeleteRows();
            Seed(V, W);
            StepLog.Start();
            Src.CalcSums(Amount);
            GBlob.Picture.CreateOutStream(OutStr);
            case Name of
                'statement':
                    OutStr.Write(D);
                'used':
                    StepLog.Add(Format(OutStr.Write(D)));
                'field':
                    OutStr.Write(Src.Amount);
                'expression':
                    OutStr.Write(D + 0);
                'after another':
                    begin
                        OutStr.Write(D2);
                        OutStr.Write(D);
                    end;
                'utf8':
                    begin
                        GBlob.Picture.CreateOutStream(OutStr, TextEncoding::UTF8);
                        OutStr.Write(D);
                    end;
                'var parameter':
                    WriteIt(OutStr, D);
                'var decimal':
                    WriteVar(OutStr, D);
            end;
            Error('done');
        end;
        T := StepLog.AsText() + NumericErrorText() + ' [' + Format(GBlob.Picture.Length) + ']';
    end;

    local procedure WriteIt(var OutStr: OutStream; D: Decimal)
    begin
        OutStr.Write(D);
    end;

    local procedure WriteVar(OutStr: OutStream; var D: Decimal)
    begin
        OutStr.Write(D);
    end;

    local procedure NumericErrorText() T: Text
    begin
        T := ErrorText();
        T := T.Replace('OutsidePermittedRange The value of Numeric parameter  is outside of the permitted range. The current value is: ', 'numeric ');
        T := T.Replace('. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.', '');
    end;
}

codeunit 85376 "DEC StoredShape Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        FixtureCleanup: Codeunit ALTFixtureCleanup;

    local procedure Initialize()
    begin
        FixtureCleanup.Initialize();
    end;

    [Test]
    // CLAIM: after a statement-form Insert of a value past the range, the next statement that reads the table from the database or writes it, or a Commit, raises the range error. It stays pending at another queued Insert, LockTable, a read of another table, a Codeunit.Run that does nothing and SelectLatestVersion.
    procedure Insert_NextAccess_PastRange()
    var
        Probe: Codeunit "DEC StoredShape Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'next count');
        Probe.Cell(Observer, 'next isempty');
        Probe.Cell(Observer, 'next get missing');
        Probe.Cell(Observer, 'next modify same');
        Probe.Cell(Observer, 'next delete same');
        Probe.Cell(Observer, 'next get same');
        Probe.Cell(Observer, 'next findfirst');
        Probe.Cell(Observer, 'next findset');
        Probe.Cell(Observer, 'next find');
        Probe.Cell(Observer, 'next calcsums');
        Probe.Cell(Observer, 'next getbysystemid');
        Probe.Cell(Observer, 'next countapprox');
        Probe.Cell(Observer, 'next modifyall');
        Probe.Cell(Observer, 'next modify');
        Probe.Cell(Observer, 'next delete');
        Probe.Cell(Observer, 'next deleteall');
        Probe.Cell(Observer, 'next rename');
        Probe.Cell(Observer, 'next insert');
        Probe.Cell(Observer, 'next insert used');
        Probe.Cell(Observer, 'next locktable');
        Probe.Cell(Observer, 'next other table');
        Probe.Cell(Observer, 'next recordref count');
        Probe.Cell(Observer, 'next query');
        Probe.Cell(Observer, 'next flowfield');
        Probe.Cell(Observer, 'next codeunit run');
        Probe.Cell(Observer, 'next commit');
        Probe.Cell(Observer, 'next selectlatestversion');

        Observer.Expect('next count', 'returned;raises 1,999,999,999,999,999.98 [past,id] | returned;raises -1,999,999,999,999,999.98 [past,id] | returned;next;done [2,id]');
        Observer.Expect('next isempty', 'returned;raises 1,999,999,999,999,999.98 [past,id] | returned;raises -1,999,999,999,999,999.98 [past,id] | returned;next;done [2,id]');
        Observer.Expect('next get missing', 'returned;raises 1,999,999,999,999,999.98 [past,id] | returned;raises -1,999,999,999,999,999.98 [past,id] | returned;next;done [2,id]');
        Observer.Expect('next modify same', 'returned;raises 1,999,999,999,999,999.98 [past,id] | returned;raises -1,999,999,999,999,999.98 [past,id] | returned;next;done [2,id]');
        Observer.Expect('next delete same', 'returned;raises 1,999,999,999,999,999.98 [past,id] | returned;raises -1,999,999,999,999,999.98 [past,id] | returned;next;done [2,id]');
        Observer.Expect('next get same', 'returned;raises 1,999,999,999,999,999.98 [past,id] | returned;raises -1,999,999,999,999,999.98 [past,id] | returned;next;done [2,id]');
        Observer.Expect('next findfirst', 'returned;raises 1,999,999,999,999,999.98 [past,id] | returned;raises -1,999,999,999,999,999.98 [past,id] | returned;next;done [2,id]');
        Observer.Expect('next findset', 'returned;raises 1,999,999,999,999,999.98 [past,id] | returned;raises -1,999,999,999,999,999.98 [past,id] | returned;next;done [2,id]');
        Observer.Expect('next find', 'returned;raises 1,999,999,999,999,999.98 [past,id] | returned;raises -1,999,999,999,999,999.98 [past,id] | returned;next;done [2,id]');
        Observer.Expect('next calcsums', 'returned;raises 1,999,999,999,999,999.98 [past,id] | returned;raises -1,999,999,999,999,999.98 [past,id] | returned;next;done [2,id]');
        Observer.Expect('next getbysystemid', 'returned;raises 1,999,999,999,999,999.98 [past,id] | returned;raises -1,999,999,999,999,999.98 [past,id] | returned;next;done [2,id]');
        Observer.Expect('next countapprox', 'returned;raises 1,999,999,999,999,999.98 [past,id] | returned;raises -1,999,999,999,999,999.98 [past,id] | returned;next;done [2,id]');
        Observer.Expect('next modifyall', 'returned;raises 1,999,999,999,999,999.98 [past,id] | returned;raises -1,999,999,999,999,999.98 [past,id] | returned;next;done [2,id]');
        Observer.Expect('next modify', 'returned;raises 1,999,999,999,999,999.98 [past,id] | returned;raises -1,999,999,999,999,999.98 [past,id] | returned;next;done [2,id]');
        Observer.Expect('next delete', 'returned;raises 1,999,999,999,999,999.98 [past,id] | returned;raises -1,999,999,999,999,999.98 [past,id] | returned;next;done [2,id]');
        Observer.Expect('next deleteall', 'returned;raises 1,999,999,999,999,999.98 [past,id] | returned;raises -1,999,999,999,999,999.98 [past,id] | returned;next;done [2,id]');
        Observer.Expect('next rename', 'returned;raises 1,999,999,999,999,999.98 [past,id] | returned;raises -1,999,999,999,999,999.98 [past,id] | returned;next;done [2,id]');
        Observer.Expect('next insert', 'returned;next;done [past,id] | returned;next;done [past,id] | returned;next;done [2,id]');
        Observer.Expect('next insert used', 'returned;raises 1,999,999,999,999,999.98 [past,id] | returned;raises -1,999,999,999,999,999.98 [past,id] | returned;next;done [2,id]');
        Observer.Expect('next locktable', 'returned;next;done [past,id] | returned;next;done [past,id] | returned;next;done [2,id]');
        Observer.Expect('next other table', 'returned;next;done [past,id] | returned;next;done [past,id] | returned;next;done [2,id]');
        Observer.Expect('next recordref count', 'returned;raises 1,999,999,999,999,999.98 [past,id] | returned;raises -1,999,999,999,999,999.98 [past,id] | returned;next;done [2,id]');
        Observer.Expect('next query', 'returned;raises 1,999,999,999,999,999.98 [past,id] | returned;raises -1,999,999,999,999,999.98 [past,id] | returned;next;done [2,id]');
        Observer.Expect('next flowfield', 'returned;raises 1,999,999,999,999,999.98 [past,id] | returned;raises -1,999,999,999,999,999.98 [past,id] | returned;next;done [2,id]');
        Observer.Expect('next codeunit run', 'returned;next;done [past,id] | returned;next;done [past,id] | returned;next;done [2,id]');
        Observer.Expect('next commit', 'returned;raises 1,999,999,999,999,999.98 [past,id] | returned;raises -1,999,999,999,999,999.98 [past,id] | returned;next;done [2,id]');
        Observer.Expect('next selectlatestversion', 'returned;next;done [past,id] | returned;next;done [past,id] | returned;next;done [2,id]');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a Get, also by a RecordId, or a Count of one stored row leaves the range error pending when the session read that row before, and raises it when it did not read it or the row does not exist.
    procedure Insert_NextReadOfOneRow_PastRange()
    var
        Probe: Codeunit "DEC StoredShape Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'next get');
        Probe.Cell(Observer, 'next get unread');
        Probe.Cell(Observer, 'next count of a read row');
        Probe.Cell(Observer, 'next insert twice');
        Probe.Cell(Observer, 'next get recordid');
        Probe.Cell(Observer, 'next get recordid missing');

        Observer.Expect('next get', 'returned;next;done [past,id] | returned;next;done [past,id] | returned;next;done [2,id]');
        Observer.Expect('next get unread', 'returned;raises 1,999,999,999,999,999.98 [past,id] | returned;raises -1,999,999,999,999,999.98 [past,id] | returned;next;done [2,id]');
        Observer.Expect('next count of a read row', 'returned;next;done [past,id] | returned;next;done [past,id] | returned;next;done [2,id]');
        Observer.Expect('next insert twice', 'returned;second;raises 1,999,999,999,999,999.98 [past,id] | returned;second;raises -1,999,999,999,999,999.98 [past,id] | returned;second;next;done [2,id]');
        Observer.Expect('next get recordid', 'returned;next;done [past,id] | returned;next;done [past,id] | returned;next;done [2,id]');
        Observer.Expect('next get recordid missing', 'returned;raises 1,999,999,999,999,999.98 [past,id] | returned;raises -1,999,999,999,999,999.98 [past,id] | returned;next;done [2,id]');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: the fifth queued Insert raises the range error, whether its own row or one before it has the value; a row that is not the fifth stays pending.
    procedure Insert_Queue_PastRange()
    var
        Probe: Codeunit "DEC StoredShape Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'queue third');
        Probe.Cell(Observer, 'queue fourth');
        Probe.Cell(Observer, 'queue fifth');
        Probe.Cell(Observer, 'queue sixth');
        Probe.Cell(Observer, 'queue then four');
        Probe.Cell(Observer, 'queue then five');
        Probe.Cell(Observer, 'queue two past');

        Observer.Expect('queue third', 'row;row;returned;done [past,id] | row;row;returned;done [past,id] | row;row;returned;done [2,id]');
        Observer.Expect('queue fourth', 'row;row;row;returned;done [past,id] | row;row;row;returned;done [past,id] | row;row;row;returned;done [2,id]');
        Observer.Expect('queue fifth', 'row;row;row;row;raises 1,999,999,999,999,999.98 [past,id] | row;row;row;row;raises -1,999,999,999,999,999.98 [past,id] | row;row;row;row;returned;done [2,id]');
        Observer.Expect('queue sixth', 'row;row;row;row;row;returned;done [past,id] | row;row;row;row;row;returned;done [past,id] | row;row;row;row;row;returned;done [2,id]');
        Observer.Expect('queue then four', 'returned;row;row;row;raises 1,999,999,999,999,999.98 [past,id] | returned;row;row;row;raises -1,999,999,999,999,999.98 [past,id] | returned;row;row;row;row;done [2,id]');
        Observer.Expect('queue then five', 'returned;row;row;row;raises 1,999,999,999,999,999.98 [past,id] | returned;row;row;row;raises -1,999,999,999,999,999.98 [past,id] | returned;row;row;row;row;row;done [2,id]');
        Observer.Expect('queue two past', 'returned;second;raises 1,999,999,999,999,999.98 [past,id] | returned;second;raises -1,999,999,999,999,999.98 [past,id] | returned;second;done [2,id]');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: the end of an asserterror body leaves the range error of its last Insert pending, so the asserterror raises its own error; the Commit at the end of a Codeunit.Run with its result used raises it, so the call answers false and stores nothing.
    procedure Insert_EndOfBody_PastRange()
    var
        Probe: Codeunit "DEC StoredShape Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'end asserterror');
        Probe.Cell(Observer, 'end asserterror true');
        Probe.Cell(Observer, 'end asserterror block');
        Probe.Cell(Observer, 'end codeunit run');
        Probe.Cell(Observer, 'end codeunit run used');

        Observer.Expect('end asserterror', 'AssertError An error was expected inside an ASSERTERROR statement. [past,id] | AssertError An error was expected inside an ASSERTERROR statement. [past,id] | AssertError An error was expected inside an ASSERTERROR statement. [2,id]');
        Observer.Expect('end asserterror true', 'AssertError An error was expected inside an ASSERTERROR statement. [past,id] | AssertError An error was expected inside an ASSERTERROR statement. [past,id] | AssertError An error was expected inside an ASSERTERROR statement. [2,id]');
        Observer.Expect('end asserterror block', 'AssertError An error was expected inside an ASSERTERROR statement. [past] | AssertError An error was expected inside an ASSERTERROR statement. [past] | AssertError An error was expected inside an ASSERTERROR statement. [2]');
        Observer.Expect('end codeunit run', 'returned;raises 1,999,999,999,999,999.98 [past,id] | returned;raises -1,999,999,999,999,999.98 [past,id] | returned;done [2,id]');
        Observer.Expect('end codeunit run used', 'false raises 1,999,999,999,999,999.98;done [past] | false raises -1,999,999,999,999,999.98;done [past] | true done;stored;done [2,id]');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: every statement form of Insert, through a Record and a RecordRef, returns and the next read raises the range error; with its result used each form raises it at once and does not answer false. The record keeps the value.
    procedure Insert_Forms_PastRange()
    var
        Probe: Codeunit "DEC StoredShape Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'insert');
        Probe.Cell(Observer, 'insert used');
        Probe.Cell(Observer, 'recordref insert');
        Probe.Cell(Observer, 'recordref insert used');
        Probe.Cell(Observer, 'insert true');
        Probe.Cell(Observer, 'insert true used');
        Probe.Cell(Observer, 'recordref insert true');
        Probe.Cell(Observer, 'recordref insert true used');
        Probe.Cell(Observer, 'insert false');
        Probe.Cell(Observer, 'insert false used');
        Probe.Cell(Observer, 'insert true true');
        Probe.Cell(Observer, 'insert true true used');
        Probe.Cell(Observer, 'insert false true');
        Probe.Cell(Observer, 'insert false true used');

        Observer.Expect('insert', 'returned;raises 1,999,999,999,999,999.98 [past,id] | returned;raises -1,999,999,999,999,999.98 [past,id] | returned;done [2,id]');
        Observer.Expect('insert used', 'raises 1,999,999,999,999,999.98 [past,id] | raises -1,999,999,999,999,999.98 [past,id] | true;done [2,id]');
        Observer.Expect('recordref insert', 'returned;raises 1,999,999,999,999,999.98 [past] | returned;raises -1,999,999,999,999,999.98 [past] | returned;done [2]');
        Observer.Expect('recordref insert used', 'raises 1,999,999,999,999,999.98 [past] | raises -1,999,999,999,999,999.98 [past] | true;done [2]');
        Observer.Expect('insert true', 'returned;raises 1,999,999,999,999,999.98 [past,id] | returned;raises -1,999,999,999,999,999.98 [past,id] | returned;done [2,id]');
        Observer.Expect('insert true used', 'raises 1,999,999,999,999,999.98 [past,id] | raises -1,999,999,999,999,999.98 [past,id] | true;done [2,id]');
        Observer.Expect('recordref insert true', 'returned;raises 1,999,999,999,999,999.98 [past] | returned;raises -1,999,999,999,999,999.98 [past] | returned;done [2]');
        Observer.Expect('recordref insert true used', 'raises 1,999,999,999,999,999.98 [past] | raises -1,999,999,999,999,999.98 [past] | true;done [2]');
        Observer.Expect('insert false', 'returned;raises 1,999,999,999,999,999.98 [past,id] | returned;raises -1,999,999,999,999,999.98 [past,id] | returned;done [2,id]');
        Observer.Expect('insert false used', 'raises 1,999,999,999,999,999.98 [past,id] | raises -1,999,999,999,999,999.98 [past,id] | true;done [2,id]');
        Observer.Expect('insert true true', 'returned;raises 1,999,999,999,999,999.98 [past,id] | returned;raises -1,999,999,999,999,999.98 [past,id] | returned;done [2,id]');
        Observer.Expect('insert true true used', 'raises 1,999,999,999,999,999.98 [past,id] | raises -1,999,999,999,999,999.98 [past,id] | true;done [2,id]');
        Observer.Expect('insert false true', 'returned;raises 1,999,999,999,999,999.98 [past,id] | returned;raises -1,999,999,999,999,999.98 [past,id] | returned;done [2,id]');
        Observer.Expect('insert false true used', 'raises 1,999,999,999,999,999.98 [past,id] | raises -1,999,999,999,999,999.98 [past,id] | true;done [2,id]');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: an Insert into a table with a Blob or an AutoIncrement field raises the range error at once; the field of a table extension and a second field of the table are checked as well, and of two fields past the range the one declared first is named.
    procedure Insert_OtherTables_PastRange()
    var
        Probe: Codeunit "DEC StoredShape Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'blob insert');
        Probe.Cell(Observer, 'blob insert used');
        Probe.Cell(Observer, 'blob insert true');
        Probe.Cell(Observer, 'blob insert true used');
        Probe.Cell(Observer, 'auto insert');
        Probe.Cell(Observer, 'auto insert used');
        Probe.Cell(Observer, 'auto insert true');
        Probe.Cell(Observer, 'auto insert true used');
        Probe.Cell(Observer, 'extension field insert');
        Probe.Cell(Observer, 'extension field insert used');
        Probe.Cell(Observer, 'extension field modify');
        Probe.Cell(Observer, 'second field insert');
        Probe.Cell(Observer, 'second field modify');
        Probe.Cell(Observer, 'two fields first smaller insert used');
        Probe.Cell(Observer, 'two fields first smaller modify');
        Probe.Cell(Observer, 'two fields second smaller insert used');
        Probe.Cell(Observer, 'two fields second smaller modify');
        Probe.Cell(Observer, 'two fields extension smaller insert used');
        Probe.Cell(Observer, 'two fields extension smaller modify');

        Observer.Expect('blob insert', 'raises 1,999,999,999,999,999.98 [past,id] | raises -1,999,999,999,999,999.98 [past,id] | returned;done [2,id]');
        Observer.Expect('blob insert used', 'raises 1,999,999,999,999,999.98 [past,id] | raises -1,999,999,999,999,999.98 [past,id] | true;done [2,id]');
        Observer.Expect('blob insert true', 'raises 1,999,999,999,999,999.98 [past,id] | raises -1,999,999,999,999,999.98 [past,id] | returned;done [2,id]');
        Observer.Expect('blob insert true used', 'raises 1,999,999,999,999,999.98 [past,id] | raises -1,999,999,999,999,999.98 [past,id] | true;done [2,id]');
        Observer.Expect('auto insert', 'raises 1,999,999,999,999,999.98 [past,id],true | raises -1,999,999,999,999,999.98 [past,id],true | returned;done [2,id],false');
        Observer.Expect('auto insert used', 'raises 1,999,999,999,999,999.98 [past,id],true | raises -1,999,999,999,999,999.98 [past,id],true | true;done [2,id],false');
        Observer.Expect('auto insert true', 'raises 1,999,999,999,999,999.98 [past,id],true | raises -1,999,999,999,999,999.98 [past,id],true | returned;done [2,id],false');
        Observer.Expect('auto insert true used', 'raises 1,999,999,999,999,999.98 [past,id],true | raises -1,999,999,999,999,999.98 [past,id],true | true;done [2,id],false');
        Observer.Expect('extension field insert', 'returned;raises 1,999,999,999,999,999.98 [1,id] | returned;raises -1,999,999,999,999,999.98 [1,id] | returned;done [1,id]');
        Observer.Expect('extension field insert used', 'raises 1,999,999,999,999,999.98 [1,id] | raises -1,999,999,999,999,999.98 [1,id] | done [1,id]');
        Observer.Expect('extension field modify', 'raises 1,999,999,999,999,999.98 [1,id] | raises -1,999,999,999,999,999.98 [1,id] | done [1,id]');
        Observer.Expect('second field insert', 'returned;raises 1,999,999,999,999,999.98 [1,id] | returned;raises -1,999,999,999,999,999.98 [1,id] | returned;done [1,id]');
        Observer.Expect('second field modify', 'raises 1,999,999,999,999,999.98 [1,id] | raises -1,999,999,999,999,999.98 [1,id] | done [1,id]');
        Observer.Expect('two fields first smaller insert used', 'raises 1,999,999,999,999,999.98 [past,id] | raises -1,999,999,999,999,999.98 [past,id] | done [2,id]');
        Observer.Expect('two fields first smaller modify', 'raises 1,999,999,999,999,999.98 [past,id] | raises -1,999,999,999,999,999.98 [past,id] | done [2,id]');
        Observer.Expect('two fields second smaller insert used', 'raises 2,999,999,999,999,999.97 [past,id] | raises -2,999,999,999,999,999.97 [past,id] | done [3,id]');
        Observer.Expect('two fields second smaller modify', 'raises 2,999,999,999,999,999.97 [past,id] | raises -2,999,999,999,999,999.97 [past,id] | done [3,id]');
        Observer.Expect('two fields extension smaller insert used', 'raises 2,999,999,999,999,999.97 [1,id] | raises -2,999,999,999,999,999.97 [1,id] | done [1,id]');
        Observer.Expect('two fields extension smaller modify', 'raises 2,999,999,999,999,999.97 [1,id] | raises -2,999,999,999,999,999.97 [1,id] | done [1,id]');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: each table has its own pending error: the range errors of two tables come out at the next read of their own table, in any order, a Commit raises the one whose table has waited longer, and the error of a taken key in the other table stays beside them.
    procedure Insert_TwoTables_PastRange()
    var
        Probe: Codeunit "DEC StoredShape Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'two tables read second');
        Probe.Cell(Observer, 'two tables read first');
        Probe.Cell(Observer, 'two tables commit');
        Probe.Cell(Observer, 'two tables first caught');
        Probe.Cell(Observer, 'two tables second caught');
        Probe.Cell(Observer, 'two tables second valid');
        Probe.Cell(Observer, 'two tables taken key first read second');
        Probe.Cell(Observer, 'two tables taken key first read first');
        Probe.Cell(Observer, 'two tables taken key second read second');
        Probe.Cell(Observer, 'two tables taken key second read first');

        Observer.Expect('two tables read second', 'returned;second;raises 2,999,999,999,999,999.97 [past] | returned;second;raises -2,999,999,999,999,999.97 [past] | returned;second;next;done [3]');
        Observer.Expect('two tables read first', 'returned;second;raises 1,999,999,999,999,999.98 [past] | returned;second;raises -1,999,999,999,999,999.98 [past] | returned;second;done [3]');
        Observer.Expect('two tables commit', 'returned;second;raises 1,999,999,999,999,999.98 [past] | returned;second;raises -1,999,999,999,999,999.98 [past] | returned;second;done [3]');
        Observer.Expect('two tables first caught', 'returned;second;caught raises 1,999,999,999,999,999.98;raises 2,999,999,999,999,999.97 [past] | returned;second;caught raises -1,999,999,999,999,999.98;raises -2,999,999,999,999,999.97 [past] | returned;second;next;done [3]');
        Observer.Expect('two tables second caught', 'returned;second;caught raises 2,999,999,999,999,999.97;raises 1,999,999,999,999,999.98 [past] | returned;second;caught raises -2,999,999,999,999,999.97;raises -1,999,999,999,999,999.98 [past] | returned;second;next;done [3]');
        Observer.Expect('two tables second valid', 'returned;second;stored;raises 1,999,999,999,999,999.98 [1] | returned;second;stored;raises -1,999,999,999,999,999.98 [1] | returned;second;stored;done [1]');
        Observer.Expect('two tables taken key first read second', 'returned;second;raises 2,999,999,999,999,999.97 [past] | returned;second;raises -2,999,999,999,999,999.97 [past] | returned;second;next;DB:RecordExists The record in table DEC StoredShape Row already exists. Identification fields and values: Id=''1'' [3]');
        Observer.Expect('two tables taken key first read first', 'returned;second;DB:RecordExists The record in table DEC StoredShape Row already exists. Identification fields and values: Id=''1'' [past] | returned;second;DB:RecordExists The record in table DEC StoredShape Row already exists. Identification fields and values: Id=''1'' [past] | returned;second;DB:RecordExists The record in table DEC StoredShape Row already exists. Identification fields and values: Id=''1'' [3]');
        Observer.Expect('two tables taken key second read second', 'returned;second;DB:RecordExists The record in table DEC StoredShape Two already exists. Identification fields and values: Id=''1'' [1] | returned;second;DB:RecordExists The record in table DEC StoredShape Two already exists. Identification fields and values: Id=''1'' [1] | returned;second;DB:RecordExists The record in table DEC StoredShape Two already exists. Identification fields and values: Id=''1'' [1]');
        Observer.Expect('two tables taken key second read first', 'returned;second;raises 1,999,999,999,999,999.98 [1] | returned;second;raises -1,999,999,999,999,999.98 [1] | returned;second;done [1]');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a table has one pending error, the first: a range error and a taken key in the same table come out as the one whose Insert ran first, and after a TryFunction caught it the other does not come. The rows queued before the error are stored then, those after it are not; a row queued into another table is.
    procedure Insert_TwoInOneTable_PastRange()
    var
        Probe: Codeunit "DEC StoredShape Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'one table past then taken key');
        Probe.Cell(Observer, 'one table taken key then past');
        Probe.Cell(Observer, 'one table past then taken key caught');
        Probe.Cell(Observer, 'one table taken key then past caught');
        Probe.Cell(Observer, 'one table two past caught');
        Probe.Cell(Observer, 'one table past then valid caught');
        Probe.Cell(Observer, 'one table taken key then valid caught');
        Probe.Cell(Observer, 'one table valid then past then valid caught');
        Probe.Cell(Observer, 'two tables past then valid in other caught');
        Probe.Cell(Observer, 'one table valid then past caught');
        Probe.Cell(Observer, 'one table past then used taken key');

        Observer.Expect('one table past then taken key', 'returned;second;raises 1,999,999,999,999,999.98 [past,id] | returned;second;raises -1,999,999,999,999,999.98 [past,id] | returned;second;DB:RecordExists The record in table DEC StoredShape Row already exists. Identification fields and values: Id=''1'' [2,id]');
        Observer.Expect('one table taken key then past', 'returned;second;DB:RecordExists The record in table DEC StoredShape Row already exists. Identification fields and values: Id=''1'' [past,id] | returned;second;DB:RecordExists The record in table DEC StoredShape Row already exists. Identification fields and values: Id=''1'' [past,id] | returned;second;DB:RecordExists The record in table DEC StoredShape Row already exists. Identification fields and values: Id=''1'' [2,id]');
        Observer.Expect('one table past then taken key caught', 'returned;second;caught raises 1,999,999,999,999,999.98;next;done [past,id] | returned;second;caught raises -1,999,999,999,999,999.98;next;done [past,id] | returned;second;caught DB:RecordExists The record in table DEC StoredShape Row already exists. Identification fields and values: Id=''1'';next;done [2,id]');
        Observer.Expect('one table taken key then past caught', 'returned;second;caught DB:RecordExists The record in table DEC StoredShape Row already exists. Identification fields and values: Id=''1'';next;done [past,id] | returned;second;caught DB:RecordExists The record in table DEC StoredShape Row already exists. Identification fields and values: Id=''1'';next;done [past,id] | returned;second;caught DB:RecordExists The record in table DEC StoredShape Row already exists. Identification fields and values: Id=''1'';next;done [2,id]');
        Observer.Expect('one table two past caught', 'returned;second;caught raises 1,999,999,999,999,999.98;next;done [past,id] | returned;second;caught raises -1,999,999,999,999,999.98;next;done [past,id] | returned;second;next;done [2,id]');
        Observer.Expect('one table past then valid caught', 'returned;second;caught raises 1,999,999,999,999,999.98;next;done [past,id] | returned;second;caught raises -1,999,999,999,999,999.98;next;done [past,id] | returned;second;next;stored 4;done [2,id]');
        Observer.Expect('one table taken key then valid caught', 'returned;second;caught DB:RecordExists The record in table DEC StoredShape Row already exists. Identification fields and values: Id=''1'';next;done [past] | returned;second;caught DB:RecordExists The record in table DEC StoredShape Row already exists. Identification fields and values: Id=''1'';next;done [past] | returned;second;caught DB:RecordExists The record in table DEC StoredShape Row already exists. Identification fields and values: Id=''1'';next;done [2]');
        Observer.Expect('one table valid then past then valid caught', 'returned;second;caught raises 1,999,999,999,999,999.98;next;stored 4;done [past,id] | returned;second;caught raises -1,999,999,999,999,999.98;next;stored 4;done [past,id] | returned;second;next;stored 4;stored 5;done [2,id]');
        Observer.Expect('two tables past then valid in other caught', 'returned;second;caught raises 1,999,999,999,999,999.98;next;stored 4;done [1] | returned;second;caught raises -1,999,999,999,999,999.98;next;stored 4;done [1] | returned;second;next;stored 4;done [1]');
        Observer.Expect('one table valid then past caught', 'returned;second;caught raises 1,999,999,999,999,999.98;next;stored 4;done [past,id] | returned;second;caught raises -1,999,999,999,999,999.98;next;stored 4;done [past,id] | returned;second;next;stored 4;done [2,id]');
        Observer.Expect('one table past then used taken key', 'returned;raises 1,999,999,999,999,999.98 [past,id] | returned;raises -1,999,999,999,999,999.98 [past,id] | returned;false;done [2,id]');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: the range error and the error of a date SQL Server cannot hold, each in its own table, come out at the next read of their own table. A Commit raises the one of the table whose queue began to wait first since its rows were last sent, also when that queue began with a valid row. In one row with both faults the range error comes first.
    procedure Insert_TwoTablesDate_PastRange()
    var
        Probe: Codeunit "DEC StoredShape Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'two tables past then date read second');
        Probe.Cell(Observer, 'two tables past then date read first');
        Probe.Cell(Observer, 'two tables date then past read second');
        Probe.Cell(Observer, 'two tables date then past read first');
        Probe.Cell(Observer, 'two tables date then past commit');
        Probe.Cell(Observer, 'two tables date then taken key read first');
        Probe.Cell(Observer, 'two tables date then taken key read second');
        Probe.Cell(Observer, 'two tables taken key then date read second');
        Probe.Cell(Observer, 'two tables taken key then date read first');
        Probe.Cell(Observer, 'two tables valid then date then past commit');
        Probe.Cell(Observer, 'two tables sent then date then past commit');
        Probe.Cell(Observer, 'two tables committed then date then past commit');
        Probe.Cell(Observer, 'two tables used then date then past commit');
        Probe.Cell(Observer, 'two fields past and date');
        Probe.Cell(Observer, 'two fields past and date used');
        Probe.Cell(Observer, 'two fields past and date modify');

        Observer.Expect('two tables past then date read second', 'returned;second;NDBCS:BadCSideData Cannot write the value 01/01/1700 to the field On Date in the table DEC StoredShape Two because the value is either too long or the content is invalid. [1] | returned;second;NDBCS:BadCSideData Cannot write the value 01/01/1700 to the field On Date in the table DEC StoredShape Two because the value is either too long or the content is invalid. [1] | returned;second;NDBCS:BadCSideData Cannot write the value 01/01/1700 to the field On Date in the table DEC StoredShape Two because the value is either too long or the content is invalid. [1]');
        Observer.Expect('two tables past then date read first', 'returned;second;raises 1,999,999,999,999,999.98 [1] | returned;second;raises -1,999,999,999,999,999.98 [1] | returned;second;done [1]');
        Observer.Expect('two tables date then past read second', 'returned;second;raises 1,999,999,999,999,999.98 [1] | returned;second;raises -1,999,999,999,999,999.98 [1] | returned;second;done [1]');
        Observer.Expect('two tables date then past read first', 'returned;second;NDBCS:BadCSideData Cannot write the value 01/01/1700 to the field On Date in the table DEC StoredShape Two because the value is either too long or the content is invalid. [1] | returned;second;NDBCS:BadCSideData Cannot write the value 01/01/1700 to the field On Date in the table DEC StoredShape Two because the value is either too long or the content is invalid. [1] | returned;second;NDBCS:BadCSideData Cannot write the value 01/01/1700 to the field On Date in the table DEC StoredShape Two because the value is either too long or the content is invalid. [1]');
        Observer.Expect('two tables date then past commit', 'returned;second;NDBCS:BadCSideData Cannot write the value 01/01/1700 to the field On Date in the table DEC StoredShape Two because the value is either too long or the content is invalid. [1] | returned;second;NDBCS:BadCSideData Cannot write the value 01/01/1700 to the field On Date in the table DEC StoredShape Two because the value is either too long or the content is invalid. [1] | returned;second;NDBCS:BadCSideData Cannot write the value 01/01/1700 to the field On Date in the table DEC StoredShape Two because the value is either too long or the content is invalid. [1]');
        Observer.Expect('two tables date then taken key read first', 'returned;second;NDBCS:BadCSideData Cannot write the value 01/01/1700 to the field On Date in the table DEC StoredShape Two because the value is either too long or the content is invalid. [1] | returned;second;NDBCS:BadCSideData Cannot write the value 01/01/1700 to the field On Date in the table DEC StoredShape Two because the value is either too long or the content is invalid. [1] | returned;second;NDBCS:BadCSideData Cannot write the value 01/01/1700 to the field On Date in the table DEC StoredShape Two because the value is either too long or the content is invalid. [1]');
        Observer.Expect('two tables date then taken key read second', 'returned;second;DB:RecordExists The record in table DEC StoredShape Row already exists. Identification fields and values: Id=''1'' [1] | returned;second;DB:RecordExists The record in table DEC StoredShape Row already exists. Identification fields and values: Id=''1'' [1] | returned;second;DB:RecordExists The record in table DEC StoredShape Row already exists. Identification fields and values: Id=''1'' [1]');
        Observer.Expect('two tables taken key then date read second', 'returned;second;NDBCS:BadCSideData Cannot write the value 01/01/1700 to the field On Date in the table DEC StoredShape Two because the value is either too long or the content is invalid. [1] | returned;second;NDBCS:BadCSideData Cannot write the value 01/01/1700 to the field On Date in the table DEC StoredShape Two because the value is either too long or the content is invalid. [1] | returned;second;NDBCS:BadCSideData Cannot write the value 01/01/1700 to the field On Date in the table DEC StoredShape Two because the value is either too long or the content is invalid. [1]');
        Observer.Expect('two tables taken key then date read first', 'returned;second;DB:RecordExists The record in table DEC StoredShape Row already exists. Identification fields and values: Id=''1'' [1] | returned;second;DB:RecordExists The record in table DEC StoredShape Row already exists. Identification fields and values: Id=''1'' [1] | returned;second;DB:RecordExists The record in table DEC StoredShape Row already exists. Identification fields and values: Id=''1'' [1]');
        Observer.Expect('two tables valid then date then past commit', 'returned;second;raises 1,999,999,999,999,999.98 [1] | returned;second;raises -1,999,999,999,999,999.98 [1] | returned;second;NDBCS:BadCSideData Cannot write the value 01/01/1700 to the field On Date in the table DEC StoredShape Two because the value is either too long or the content is invalid. [1]');
        Observer.Expect('two tables sent then date then past commit', 'returned;second;NDBCS:BadCSideData Cannot write the value 01/01/1700 to the field On Date in the table DEC StoredShape Two because the value is either too long or the content is invalid. [1] | returned;second;NDBCS:BadCSideData Cannot write the value 01/01/1700 to the field On Date in the table DEC StoredShape Two because the value is either too long or the content is invalid. [1] | returned;second;NDBCS:BadCSideData Cannot write the value 01/01/1700 to the field On Date in the table DEC StoredShape Two because the value is either too long or the content is invalid. [1]');
        Observer.Expect('two tables committed then date then past commit', 'returned;second;NDBCS:BadCSideData Cannot write the value 01/01/1700 to the field On Date in the table DEC StoredShape Two because the value is either too long or the content is invalid. [1] | returned;second;NDBCS:BadCSideData Cannot write the value 01/01/1700 to the field On Date in the table DEC StoredShape Two because the value is either too long or the content is invalid. [1] | returned;second;NDBCS:BadCSideData Cannot write the value 01/01/1700 to the field On Date in the table DEC StoredShape Two because the value is either too long or the content is invalid. [1]');
        Observer.Expect('two tables used then date then past commit', 'returned;second;NDBCS:BadCSideData Cannot write the value 01/01/1700 to the field On Date in the table DEC StoredShape Two because the value is either too long or the content is invalid. [1] | returned;second;NDBCS:BadCSideData Cannot write the value 01/01/1700 to the field On Date in the table DEC StoredShape Two because the value is either too long or the content is invalid. [1] | returned;second;NDBCS:BadCSideData Cannot write the value 01/01/1700 to the field On Date in the table DEC StoredShape Two because the value is either too long or the content is invalid. [1]');
        Observer.Expect('two fields past and date', 'returned;raises 1,999,999,999,999,999.98 [past] | returned;raises -1,999,999,999,999,999.98 [past] | returned;NDBCS:BadCSideData Cannot write the value 01/01/1700 to the field On Date in the table DEC StoredShape Two because the value is either too long or the content is invalid. [2]');
        Observer.Expect('two fields past and date used', 'raises 1,999,999,999,999,999.98 [past] | raises -1,999,999,999,999,999.98 [past] | NDBCS:BadCSideData Cannot write the value 01/01/1700 to the field On Date in the table DEC StoredShape Two because the value is either too long or the content is invalid. [2]');
        Observer.Expect('two fields past and date modify', 'raises 1,999,999,999,999,999.98 [past] | raises -1,999,999,999,999,999.98 [past] | NDBCS:BadCSideData Cannot write the value 01/01/1700 to the field On Date in the table DEC StoredShape Two because the value is either too long or the content is invalid. [2]');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: the errors of a taken key in two tables both stay pending: each comes out at the next read of its own table, also after a TryFunction caught the other, and a Commit raises the first.
    procedure Insert_TwoTablesTakenKeys_PastRange()
    var
        Probe: Codeunit "DEC StoredShape Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'two tables both taken keys read second');
        Probe.Cell(Observer, 'two tables both taken keys read first');
        Probe.Cell(Observer, 'two tables both taken keys commit');
        Probe.Cell(Observer, 'two tables both taken keys first caught');

        Observer.Expect('two tables both taken keys read second', 'returned;second;DB:RecordExists The record in table DEC StoredShape Two already exists. Identification fields and values: Id=''1'' [1] | returned;second;DB:RecordExists The record in table DEC StoredShape Two already exists. Identification fields and values: Id=''1'' [1] | returned;second;DB:RecordExists The record in table DEC StoredShape Two already exists. Identification fields and values: Id=''1'' [1]');
        Observer.Expect('two tables both taken keys read first', 'returned;second;DB:RecordExists The record in table DEC StoredShape Row already exists. Identification fields and values: Id=''1'' [1] | returned;second;DB:RecordExists The record in table DEC StoredShape Row already exists. Identification fields and values: Id=''1'' [1] | returned;second;DB:RecordExists The record in table DEC StoredShape Row already exists. Identification fields and values: Id=''1'' [1]');
        Observer.Expect('two tables both taken keys commit', 'returned;second;DB:RecordExists The record in table DEC StoredShape Row already exists. Identification fields and values: Id=''1'' [1] | returned;second;DB:RecordExists The record in table DEC StoredShape Row already exists. Identification fields and values: Id=''1'' [1] | returned;second;DB:RecordExists The record in table DEC StoredShape Row already exists. Identification fields and values: Id=''1'' [1]');
        Observer.Expect('two tables both taken keys first caught', 'returned;second;caught DB:RecordExists The record in table DEC StoredShape Row already exists. Identification fields and values: Id=''1'';DB:RecordExists The record in table DEC StoredShape Two already exists. Identification fields and values: Id=''1'' [1] | returned;second;caught DB:RecordExists The record in table DEC StoredShape Row already exists. Identification fields and values: Id=''1'';DB:RecordExists The record in table DEC StoredShape Two already exists. Identification fields and values: Id=''1'' [1] | returned;second;caught DB:RecordExists The record in table DEC StoredShape Row already exists. Identification fields and values: Id=''1'';DB:RecordExists The record in table DEC StoredShape Two already exists. Identification fields and values: Id=''1'' [1]');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a range error that a TryFunction with its result used catches at the read does not come again; a TryFunction called as a statement leaves the error of its Insert pending; a write inside a TryFunction with its result used is not allowed.
    procedure Insert_TryFunction_PastRange()
    var
        Probe: Codeunit "DEC StoredShape Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'try insert used');
        Probe.Cell(Observer, 'try insert');
        Probe.Cell(Observer, 'try used insert used');
        Probe.Cell(Observer, 'try modify used');
        Probe.Cell(Observer, 'try read used');

        Observer.Expect('try insert used', 'TryFunctionWrite Call to the function ''INSERT'' is not allowed inside the call to ''Run'' when it is used as a TryFunction. [past] | TryFunctionWrite Call to the function ''INSERT'' is not allowed inside the call to ''Run'' when it is used as a TryFunction. [past] | TryFunctionWrite Call to the function ''INSERT'' is not allowed inside the call to ''Run'' when it is used as a TryFunction. [2]');
        Observer.Expect('try insert', 'inside;returned;raises 1,999,999,999,999,999.98 [past,id] | inside;returned;raises -1,999,999,999,999,999.98 [past,id] | inside;returned;next;done [2,id]');
        Observer.Expect('try used insert used', 'TryFunctionWrite Call to the function ''INSERT'' is not allowed inside the call to ''Run'' when it is used as a TryFunction. [past] | TryFunctionWrite Call to the function ''INSERT'' is not allowed inside the call to ''Run'' when it is used as a TryFunction. [past] | TryFunctionWrite Call to the function ''INSERT'' is not allowed inside the call to ''Run'' when it is used as a TryFunction. [2]');
        Observer.Expect('try modify used', 'TryFunctionWrite Call to the function ''MODIFY'' is not allowed inside the call to ''Run'' when it is used as a TryFunction. [past,id] | TryFunctionWrite Call to the function ''MODIFY'' is not allowed inside the call to ''Run'' when it is used as a TryFunction. [past,id] | TryFunctionWrite Call to the function ''MODIFY'' is not allowed inside the call to ''Run'' when it is used as a TryFunction. [2,id]');
        Observer.Expect('try read used', 'false raises 1,999,999,999,999,999.98;next;done [past,id] | false raises -1,999,999,999,999,999.98;next;done [past,id] | true done;next;done [2,id]');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: Modify of a value past the range raises the range error at once in every form, through a Record and a RecordRef, also with its result used; the record keeps the value.
    procedure Modify_Forms_PastRange()
    var
        Probe: Codeunit "DEC StoredShape Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'modify');
        Probe.Cell(Observer, 'modify used');
        Probe.Cell(Observer, 'modify true');
        Probe.Cell(Observer, 'modify true used');
        Probe.Cell(Observer, 'modify false');
        Probe.Cell(Observer, 'modify false used');
        Probe.Cell(Observer, 'recordref modify');
        Probe.Cell(Observer, 'recordref modify true');
        Probe.Cell(Observer, 'recordref modify used');
        Probe.Cell(Observer, 'blob modify');
        Probe.Cell(Observer, 'auto modify');

        Observer.Expect('modify', 'raises 1,999,999,999,999,999.98 [past,id] | raises -1,999,999,999,999,999.98 [past,id] | returned;done [2,id]');
        Observer.Expect('modify used', 'raises 1,999,999,999,999,999.98 [past,id] | raises -1,999,999,999,999,999.98 [past,id] | true;done [2,id]');
        Observer.Expect('modify true', 'raises 1,999,999,999,999,999.98 [past,id] | raises -1,999,999,999,999,999.98 [past,id] | returned;done [2,id]');
        Observer.Expect('modify true used', 'raises 1,999,999,999,999,999.98 [past,id] | raises -1,999,999,999,999,999.98 [past,id] | true;done [2,id]');
        Observer.Expect('modify false', 'raises 1,999,999,999,999,999.98 [past,id] | raises -1,999,999,999,999,999.98 [past,id] | returned;done [2,id]');
        Observer.Expect('modify false used', 'raises 1,999,999,999,999,999.98 [past,id] | raises -1,999,999,999,999,999.98 [past,id] | true;done [2,id]');
        Observer.Expect('recordref modify', 'raises 1,999,999,999,999,999.98 [past,id] | raises -1,999,999,999,999,999.98 [past,id] | returned;done [2,id]');
        Observer.Expect('recordref modify true', 'raises 1,999,999,999,999,999.98 [past,id] | raises -1,999,999,999,999,999.98 [past,id] | returned;done [2,id]');
        Observer.Expect('recordref modify used', 'raises 1,999,999,999,999,999.98 [past,id] | raises -1,999,999,999,999,999.98 [past,id] | true;done [2,id]');
        Observer.Expect('blob modify', 'raises 2,000,000,000,000,000.98 [past,id] | raises -1,999,999,999,999,998.98 [past,id] | returned;done [3,id]');
        Observer.Expect('auto modify', 'raises 2,000,000,000,000,000.98 [past,id],false | raises -1,999,999,999,999,998.98 [past,id],false | returned;done [3,id],false');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: the range error comes before the error of a missing row, a changed row, a taken key and a taken unique key, also with the result used.
    procedure Order_OtherErrors_PastRange()
    var
        Probe: Codeunit "DEC StoredShape Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'modify no row');
        Probe.Cell(Observer, 'modify no row used');
        Probe.Cell(Observer, 'modify stale');
        Probe.Cell(Observer, 'insert taken key');
        Probe.Cell(Observer, 'insert taken key used');
        Probe.Cell(Observer, 'insert taken unique key used');
        Probe.Cell(Observer, 'modify taken unique key');
        Probe.Cell(Observer, 'stale committed modify');
        Probe.Cell(Observer, 'stale committed modify used');
        Probe.Cell(Observer, 'blob insert taken key');

        Observer.Expect('modify no row', 'raises 1,999,999,999,999,999.98 [past] | raises -1,999,999,999,999,999.98 [past] | DB:RecordNotFound The DEC StoredShape Row does not exist. Identification fields and values: Id=''3'' [2]');
        Observer.Expect('modify no row used', 'raises 1,999,999,999,999,999.98 [past] | raises -1,999,999,999,999,999.98 [past] | false;done [2]');
        Observer.Expect('modify stale', 'raises 1,999,999,999,999,999.98 [past,id] | raises -1,999,999,999,999,999.98 [past,id] | returned;done [2,id]');
        Observer.Expect('insert taken key', 'returned;raises 1,999,999,999,999,999.98 [past] | returned;raises -1,999,999,999,999,999.98 [past] | returned;DB:RecordExists The record in table DEC StoredShape Row already exists. Identification fields and values: Id=''1'' [2]');
        Observer.Expect('insert taken key used', 'raises 1,999,999,999,999,999.98 [past] | raises -1,999,999,999,999,999.98 [past] | false;done [2]');
        Observer.Expect('insert taken unique key used', 'raises 1,999,999,999,999,999.98 [past] | raises -1,999,999,999,999,999.98 [past] | false;done [2]');
        Observer.Expect('modify taken unique key', 'raises 1,999,999,999,999,999.98 [past] | raises -1,999,999,999,999,999.98 [past] | DB:RecordExists There is already a record in table DEC StoredShape Two that has the same values in a unique index for the following fields: Unique No.=''1'' [2]');
        Observer.Expect('stale committed modify', 'raises 1,999,999,999,999,999.98 [past,id] | raises -1,999,999,999,999,999.98 [past,id] | DB:RecordChanged The changes to the DEC StoredShape Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1'' [2,id]');
        Observer.Expect('stale committed modify used', 'raises 1,999,999,999,999,999.98 [past,id] | raises -1,999,999,999,999,999.98 [past,id] | DB:RecordChanged The changes to the DEC StoredShape Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1'' [2,id]');
        Observer.Expect('blob insert taken key', 'raises 2,000,000,000,000,000.98 [past,id] | raises -1,999,999,999,999,998.98 [past,id] | DB:RecordExists The record in table DEC StoredShape Blob already exists. Identification fields and values: Id=''3'' [3,id]');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a Modify of a row another record changed and committed runs the before event and the trigger first. Then the value the field holds decides: past the range it is the range error, in range the error of the changed row.
    procedure Order_ChangedRowWithCode_PastRange()
    var
        Probe: Codeunit "DEC StoredShape Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'stale committed code modify');
        Probe.Cell(Observer, 'stale committed code modify false');
        Probe.Cell(Observer, 'stale committed code modify used');
        Probe.Cell(Observer, 'stale committed code modify trigger sets in range');
        Probe.Cell(Observer, 'stale committed code modify trigger sets past');

        Observer.Expect('stale committed code modify', 'before event;trigger;raises 2,000,000,000,000,001.98 [past,id] | before event;trigger;raises -1,999,999,999,999,997.98 [past,id] | before event;trigger;DB:RecordChanged The changes to the DEC StoredShape Code record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''3'' [4,id]');
        Observer.Expect('stale committed code modify false', 'before event;raises 2,000,000,000,000,001.98 [past,id] | before event;raises -1,999,999,999,999,997.98 [past,id] | before event;DB:RecordChanged The changes to the DEC StoredShape Code record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''3'' [4,id]');
        Observer.Expect('stale committed code modify used', 'before event;trigger;raises 2,000,000,000,000,001.98 [past,id] | before event;trigger;raises -1,999,999,999,999,997.98 [past,id] | before event;trigger;DB:RecordChanged The changes to the DEC StoredShape Code record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''3'' [4,id]');
        Observer.Expect('stale committed code modify trigger sets in range', 'before event;trigger;DB:RecordChanged The changes to the DEC StoredShape Code record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''3'' [7,id] | before event;trigger;DB:RecordChanged The changes to the DEC StoredShape Code record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''3'' [7,id] | before event;trigger;DB:RecordChanged The changes to the DEC StoredShape Code record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''3'' [7,id]');
        Observer.Expect('stale committed code modify trigger sets past', 'before event;trigger;raises 2,000,000,000,000,001.98 [past,id] | before event;trigger;raises -1,999,999,999,999,997.98 [past,id] | before event;trigger;DB:RecordChanged The changes to the DEC StoredShape Code record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''3'' [4,id]');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a statement-form Insert of a value past the range with a taken unique key returns, and the next read raises the range error; in range it raises the error of the unique key there.
    procedure Order_UniqueKeyOfAQueuedInsert_PastRange()
    var
        Probe: Codeunit "DEC StoredShape Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'insert taken unique key');

        Observer.Expect('insert taken unique key', 'returned;raises 1,999,999,999,999,999.98 [past] | returned;raises -1,999,999,999,999,999.98 [past] | returned;DB:RecordExists There is already a record in table DEC StoredShape Two that has the same values in a unique index for the following fields: Unique No.=''1'' [2]');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: Rename of a record that holds a value past the range raises the range error before the one of a row another record changed and committed.
    procedure Order_ChangedRowOfARename_PastRange()
    var
        Probe: Codeunit "DEC StoredShape Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'stale committed rename');

        Observer.Expect('stale committed rename', 'raises 1,999,999,999,999,999.98 [past,id] | raises -1,999,999,999,999,999.98 [past,id] | DB:RecordChanged The changes to the DEC StoredShape Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Id=''1'' [2,id]');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: what the field holds after the event before the write and the trigger counts: code that sets it in range there stops the error, code that sets a sum past the range there causes it; a change in the event after an Insert comes too late to stop it.
    procedure Code_ChangesTheValue_PastRange()
    var
        Probe: Codeunit "DEC StoredShape Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'insert trigger sets in range');
        Probe.Cell(Observer, 'insert trigger sets past');
        Probe.Cell(Observer, 'modify trigger sets in range');
        Probe.Cell(Observer, 'modify trigger sets past');
        Probe.Cell(Observer, 'insert before event sets in range');
        Probe.Cell(Observer, 'insert before event sets past');
        Probe.Cell(Observer, 'modify before event sets in range');
        Probe.Cell(Observer, 'modify before event sets past');
        Probe.Cell(Observer, 'insert after event sets in range');
        Probe.Cell(Observer, 'insert after event sets past');
        Probe.Cell(Observer, 'modify after event sets in range');
        Probe.Cell(Observer, 'modify after event sets past');

        Observer.Expect('insert trigger sets in range', 'before event;trigger;after event;returned;7;done [7,id] | before event;trigger;after event;returned;7;done [7,id] | before event;trigger;after event;returned;7;done [7,id]');
        Observer.Expect('insert trigger sets past', 'before event;trigger;after event;returned;raises 1,999,999,999,999,999.98 [past,id] | before event;trigger;after event;returned;raises -1,999,999,999,999,999.98 [past,id] | before event;trigger;after event;returned;2;done [2,id]');
        Observer.Expect('modify trigger sets in range', 'before event;trigger;after event;returned;7;done [7,id] | before event;trigger;after event;returned;7;done [7,id] | before event;trigger;after event;returned;7;done [7,id]');
        Observer.Expect('modify trigger sets past', 'before event;trigger;raises 2,000,000,000,000,000.98 [past,id] | before event;trigger;raises -1,999,999,999,999,998.98 [past,id] | before event;trigger;after event;returned;3;done [3,id]');
        Observer.Expect('insert before event sets in range', 'before event;trigger;after event;returned;7;done [7,id] | before event;trigger;after event;returned;7;done [7,id] | before event;trigger;after event;returned;7;done [7,id]');
        Observer.Expect('insert before event sets past', 'before event;trigger;after event;returned;raises 1,999,999,999,999,999.98 [past,id] | before event;trigger;after event;returned;raises -1,999,999,999,999,999.98 [past,id] | before event;trigger;after event;returned;2;done [2,id]');
        Observer.Expect('modify before event sets in range', 'before event;trigger;after event;returned;7;done [7,id] | before event;trigger;after event;returned;7;done [7,id] | before event;trigger;after event;returned;7;done [7,id]');
        Observer.Expect('modify before event sets past', 'before event;trigger;raises 2,000,000,000,000,000.98 [past,id] | before event;trigger;raises -1,999,999,999,999,998.98 [past,id] | before event;trigger;after event;returned;3;done [3,id]');
        Observer.Expect('insert after event sets in range', 'before event;trigger;after event;returned;raises 1,999,999,999,999,999.98 [7,id] | before event;trigger;after event;returned;raises -1,999,999,999,999,999.98 [7,id] | before event;trigger;after event;returned;2;done [2,id]');
        Observer.Expect('insert after event sets past', 'before event;trigger;after event;returned;1;done [1,id] | before event;trigger;after event;returned;1;done [1,id] | before event;trigger;after event;returned;1;done [1,id]');
        Observer.Expect('modify after event sets in range', 'before event;trigger;raises 2,000,000,000,000,000.98 [past,id] | before event;trigger;raises -1,999,999,999,999,998.98 [past,id] | before event;trigger;after event;returned;3;done [3,id]');
        Observer.Expect('modify after event sets past', 'before event;trigger;after event;returned;1;done [1,id] | before event;trigger;after event;returned;1;done [1,id] | before event;trigger;after event;returned;1;done [1,id]');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: Rename of a record that holds a value past the range raises the range error, through a Record and a RecordRef, also with its result used, and before the error of a missing row or a taken key; Delete does not, a temporary record takes the value, and a Modify with the field set back in range stores it. TransferFields to a record of the same table, a record assignment and Copy carry the value; TransferFields to another table, also to a temporary record, raises: the fields before the one past the range have moved, that field and the ones behind it keep their value.
    procedure Carried_OtherWrites_PastRange()
    var
        Probe: Codeunit "DEC StoredShape Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'rename');
        Probe.Cell(Observer, 'rename used');
        Probe.Cell(Observer, 'recordref rename');
        Probe.Cell(Observer, 'recordref rename used');
        Probe.Cell(Observer, 'rename taken key');
        Probe.Cell(Observer, 'rename no row');
        Probe.Cell(Observer, 'delete');
        Probe.Cell(Observer, 'modify back in range');
        Probe.Cell(Observer, 'temporary insert');
        Probe.Cell(Observer, 'temporary recordref insert');
        Probe.Cell(Observer, 'temporary modify');
        Probe.Cell(Observer, 'transferfields same table');
        Probe.Cell(Observer, 'transferfields same table without key');
        Probe.Cell(Observer, 'transferfields other table');
        Probe.Cell(Observer, 'transferfields other table without key');
        Probe.Cell(Observer, 'transferfields two amount');
        Probe.Cell(Observer, 'transferfields two other');
        Probe.Cell(Observer, 'transferfields two without key');
        Probe.Cell(Observer, 'transferfields two temporary');
        Probe.Cell(Observer, 'transferfields two from temporary');
        Probe.Cell(Observer, 'assign record');
        Probe.Cell(Observer, 'copy record');
        Probe.Cell(Observer, 'transferfields insert');
        Probe.Cell(Observer, 'recordref settable insert');

        Observer.Expect('rename', 'raises 1,999,999,999,999,999.98 [past] | raises -1,999,999,999,999,999.98 [past] | returned;2;done [2]');
        Observer.Expect('rename used', 'raises 1,999,999,999,999,999.98 [past] | raises -1,999,999,999,999,999.98 [past] | true;2;done [2]');
        Observer.Expect('recordref rename', 'raises 1,999,999,999,999,999.98 [past] | raises -1,999,999,999,999,999.98 [past] | returned;done [2]');
        Observer.Expect('recordref rename used', 'raises 1,999,999,999,999,999.98 [past] | raises -1,999,999,999,999,999.98 [past] | true;done [2]');
        Observer.Expect('rename taken key', 'raises 1,999,999,999,999,999.98 [past] | raises -1,999,999,999,999,999.98 [past] | DB:RecordExists The record in table DEC StoredShape Row already exists. Identification fields and values: Id=''2'' [2]');
        Observer.Expect('rename no row', 'raises 1,999,999,999,999,999.98 [past] | raises -1,999,999,999,999,999.98 [past] | DB:RecordNotFound The DEC StoredShape Row does not exist. Identification fields and values: Id=''3'' [2]');
        Observer.Expect('delete', 'returned;done [past] | returned;done [past] | returned;done [2]');
        Observer.Expect('modify back in range', '2;done [2,id] | 2;done [2,id] | 2;done [2,id]');
        Observer.Expect('temporary insert', 'returned;done [past] | returned;done [past] | returned;done [2]');
        Observer.Expect('temporary recordref insert', 'returned;done [past] | returned;done [past] | returned;done [2]');
        Observer.Expect('temporary modify', 'returned;done [past] | returned;done [past] | returned;done [2]');
        Observer.Expect('transferfields same table', 'carried true;done [past] | carried true;done [past] | carried true;done [2]');
        Observer.Expect('transferfields same table without key', 'carried true;done [past] | carried true;done [past] | carried true;done [2]');
        Observer.Expect('transferfields other table', 'raises 1,999,999,999,999,999.98 target 3 [1] | raises -1,999,999,999,999,999.98 target 3 [1] | carried true;done target 3 [2]');
        Observer.Expect('transferfields other table without key', 'raises 1,999,999,999,999,999.98 target 3 [1] | raises -1,999,999,999,999,999.98 target 3 [1] | carried true;done target 3 [2]');
        Observer.Expect('transferfields two amount', 'raises 1,999,999,999,999,999.98 target 3 [7] [8] | raises -1,999,999,999,999,999.98 target 3 [7] [8] | returned;done target 3 [2] [9]');
        Observer.Expect('transferfields two other', 'raises 1,999,999,999,999,999.98 target 3 [1] [8] | raises -1,999,999,999,999,999.98 target 3 [1] [8] | returned;done target 3 [1] [2]');
        Observer.Expect('transferfields two without key', 'raises 1,999,999,999,999,999.98 target 50 [7] [8] | raises -1,999,999,999,999,999.98 target 50 [7] [8] | returned;done target 50 [2] [9]');
        Observer.Expect('transferfields two temporary', 'raises 1,999,999,999,999,999.98 target 3 [7] [8] | raises -1,999,999,999,999,999.98 target 3 [7] [8] | returned;done target 3 [2] [9]');
        Observer.Expect('transferfields two from temporary', 'raises 1,999,999,999,999,999.98 target 3 [7] [8] | raises -1,999,999,999,999,999.98 target 3 [7] [8] | returned;done target 3 [2] [9]');
        Observer.Expect('assign record', 'carried true;done [past] | carried true;done [past] | carried true;done [2]');
        Observer.Expect('copy record', 'carried true;done [past] | carried true;done [past] | carried true;done [2]');
        Observer.Expect('transferfields insert', 'returned;raises 1,999,999,999,999,999.98 [past] | returned;raises -1,999,999,999,999,999.98 [past] | returned;done [2]');
        Observer.Expect('recordref settable insert', 'returned;raises 1,999,999,999,999,999.98 [past] | returned;raises -1,999,999,999,999,999.98 [past] | returned;done [2]');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: TransferFields copies the fields in the order the target declares them, not by field number: those declared before the Decimal past the range have been copied when it raises.
    procedure TransferFields_DeclarationOrder_PastRange()
    var
        Probe: Codeunit "DEC StoredShape Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'transferfields into turned');
        Probe.Cell(Observer, 'transferfields into turned other');
        Probe.Cell(Observer, 'transferfields from turned');
        Probe.Cell(Observer, 'transferfields from turned other');

        Observer.Expect('transferfields into turned', 'raises 1,999,999,999,999,999.98 target 3 [7] [9] | raises -1,999,999,999,999,999.98 target 3 [7] [9] | returned;done target 3 [2] [9]');
        Observer.Expect('transferfields into turned other', 'raises 1,999,999,999,999,999.98 target 3 [7] [8] | raises -1,999,999,999,999,999.98 target 3 [7] [8] | returned;done target 3 [1] [2]');
        Observer.Expect('transferfields from turned', 'raises 1,999,999,999,999,999.98 target 3 [7] [8] | raises -1,999,999,999,999,999.98 target 3 [7] [8] | returned;done target 3 [2] [9]');
        Observer.Expect('transferfields from turned other', 'raises 1,999,999,999,999,999.98 target 3 [1] [8] | raises -1,999,999,999,999,999.98 target 3 [1] [8] | returned;done target 3 [1] [2]');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: the range error of Insert and Modify shows the value as it is, for values just past the range and from 1,000,000,000,000,000 on, of either sign; the largest value in range is stored. CalcSums gives a sum of 999,999,999,999,999.99001 as 999,999,999,999,999.99.
    procedure Value_InsertAndModify_PastRange()
    var
        Probe: Codeunit "DEC StoredShape Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.ValueCell(Observer, '991', 999999999999999.99, 0.001);
        Probe.ValueCell(Observer, '995', 999999999999999.99, 0.005);
        Probe.ValueCell(Observer, '00001', 999999999999999.99, 0.00001);
        Probe.ValueCell(Observer, '1E15', 999999999999999.99, 0.01);
        Probe.ValueCell(Observer, 'neg 991', -999999999999999.99, -0.001);
        Probe.ValueCell(Observer, 'neg 995', -999999999999999.99, -0.005);
        Probe.ValueCell(Observer, 'neg 1E15', -999999999999999.99, -0.01);
        Probe.ValueCell(Observer, 'in range', 999999999999999.98, 0.01);
        Probe.ValueCell(Observer, 'neg in range', -999999999999999.98, -0.01);

        Observer.Expect('value 991', 'raises 999,999,999,999,999.991 [past,id] | returned;raises 999,999,999,999,999.991 [past,id] | raises 999,999,999,999,999.991 [past,id]');
        Observer.Expect('value 995', 'raises 999,999,999,999,999.995 [past,id] | returned;raises 999,999,999,999,999.995 [past,id] | raises 999,999,999,999,999.995 [past,id]');
        Observer.Expect('value 00001', 'true;done [999999999999999.99,id] | returned;done [999999999999999.99,id] | returned;done [999999999999999.99,id]');
        Observer.Expect('value 1E15', 'raises 1,000,000,000,000,000 [past,id] | returned;raises 1,000,000,000,000,000 [past,id] | raises 1,000,000,000,000,000 [past,id]');
        Observer.Expect('value neg 991', 'raises -999,999,999,999,999.991 [past,id] | returned;raises -999,999,999,999,999.991 [past,id] | raises -999,999,999,999,999.991 [past,id]');
        Observer.Expect('value neg 995', 'raises -999,999,999,999,999.995 [past,id] | returned;raises -999,999,999,999,999.995 [past,id] | raises -999,999,999,999,999.995 [past,id]');
        Observer.Expect('value neg 1E15', 'raises -1,000,000,000,000,000 [past,id] | returned;raises -1,000,000,000,000,000 [past,id] | raises -1,000,000,000,000,000 [past,id]');
        Observer.Expect('value in range', 'true;done [999999999999999.99,id] | returned;done [999999999999999.99,id] | returned;done [999999999999999.99,id]');
        Observer.Expect('value neg in range', 'true;done [-999999999999999.99,id] | returned;done [-999999999999999.99,id] | returned;done [-999999999999999.99,id]');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: OutStream.Write of a Decimal past the range raises the range error of a Numeric parameter and writes nothing, from a variable, a field, an expression and a parameter, as a statement and with the result used; what was written before stays in the stream.
    procedure OutStream_Write_PastRange()
    var
        Probe: Codeunit "DEC StoredShape Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.OutCell(Observer, 'statement');
        Probe.OutCell(Observer, 'used');
        Probe.OutCell(Observer, 'field');
        Probe.OutCell(Observer, 'expression');
        Probe.OutCell(Observer, 'after another');
        Probe.OutCell(Observer, 'utf8');
        Probe.OutCell(Observer, 'var parameter');
        Probe.OutCell(Observer, 'var decimal');

        Observer.Expect('outstream statement', 'numeric 1,999,999,999,999,999.98 [0] | numeric -1,999,999,999,999,999.98 [0] | numeric 999,999,999,999,999.991 [0] | numeric -999,999,999,999,999.995 [0] | done [12]');
        Observer.Expect('outstream used', 'numeric 1,999,999,999,999,999.98 [0] | numeric -1,999,999,999,999,999.98 [0] | numeric 999,999,999,999,999.991 [0] | numeric -999,999,999,999,999.995 [0] | 12;done [12]');
        Observer.Expect('outstream field', 'numeric 1,999,999,999,999,999.98 [0] | numeric -1,999,999,999,999,999.98 [0] | numeric 999,999,999,999,999.991 [0] | numeric -999,999,999,999,999.995 [0] | done [12]');
        Observer.Expect('outstream expression', 'numeric 1,999,999,999,999,999.98 [0] | numeric -1,999,999,999,999,999.98 [0] | numeric 999,999,999,999,999.991 [0] | numeric -999,999,999,999,999.995 [0] | done [12]');
        Observer.Expect('outstream after another', 'numeric 1,999,999,999,999,999.98 [12] | numeric -1,999,999,999,999,999.98 [12] | numeric 999,999,999,999,999.991 [12] | numeric -999,999,999,999,999.995 [12] | done [24]');
        Observer.Expect('outstream utf8', 'numeric 1,999,999,999,999,999.98 [0] | numeric -1,999,999,999,999,999.98 [0] | numeric 999,999,999,999,999.991 [0] | numeric -999,999,999,999,999.995 [0] | done [12]');
        Observer.Expect('outstream var parameter', 'numeric 1,999,999,999,999,999.98 [0] | numeric -1,999,999,999,999,999.98 [0] | numeric 999,999,999,999,999.991 [0] | numeric -999,999,999,999,999.995 [0] | done [12]');
        Observer.Expect('outstream var decimal', 'numeric 1,999,999,999,999,999.98 [0] | numeric -1,999,999,999,999,999.98 [0] | numeric 999,999,999,999,999.991 [0] | numeric -999,999,999,999,999.995 [0] | done [12]');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    // CLAIM: a test with TransactionModel AutoRollback whose last statement is an Insert of a value past the range passes: the rollback drops the pending error.
    procedure Insert_LastStatementOfAnAutoRollbackTest_PastRange()
    var
        Row: Record "DEC StoredShape Row";
        Assert: Codeunit Assert;
    begin
        Initialize();

        Row.Id := 1;
        Row.Amount := 999999999999999.99;
        Row.Insert();
        Row.Id := 2;
        Row.Insert();
        Row.CalcSums(Amount);
        Assert.IsTrue(Row.Amount > 999999999999999.99, 'the sum is past the range');
        Row.Id := 3;
        Row.Insert();
    end;
}
