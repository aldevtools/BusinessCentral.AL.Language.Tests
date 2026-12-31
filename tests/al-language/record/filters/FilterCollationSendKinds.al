// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-insert-method
// Scope: in-scope. Whether the rule of "Write Collation Sends" (only the last queued plain Insert can still keep the stored
//   spelling) depends on the kind of table, the form of Insert, or who inserts.
// Fixtures used: tables, pages, XmlPorts and subscribers in FilterCollationSendKindTables.al, and tables "FC SendRow",
//   "FC SendTrg", "FC SendStamp", "FC SendOther" of FilterCollationSendTables.al.
// Probe: for al-runner pull request 12606. Every literal asserted below is what BC 28.5 produced; the corpus CI matrix checks it
//   on all versions.
// Pairs, stored/assigned: 1 Straße/Strasse, 2 'AB'/'AB '. Second row of a cell: Maß/Mass, 'CD'/'CD '.
// A cell is two letters for the row and then the variable after Modify with the assigned spelling: k = stored, n = assigned.
// Not measured: Windows, table extension triggers, Blob tables, batches of 7 and 8, XmlPorts on other tables.
// BC versions: 27, 28, 29
codeunit 99816 "Write Collation Send Kinds"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        StoredKey: Text;
        AssignedKey: Text;
        SecondStored: Text;
        SecondAssigned: Text;

    local procedure Pair(P: Integer)
    begin
        if P = 1 then begin
            StoredKey := 'Straße';
            AssignedKey := 'Strasse';
            SecondStored := 'Maß';
            SecondAssigned := 'Mass';
        end else begin
            StoredKey := 'AB';
            AssignedKey := 'AB ';
            SecondStored := 'CD';
            SecondAssigned := 'CD ';
        end;
    end;

    local procedure Letter(Value: Text; Stored: Text; Assigned: Text): Text
    begin
        if Value = Stored then
            exit('k');
        if Value = Assigned then
            exit('n');
        exit('?' + Value);
    end;

    local procedure Check(Observed: Text; Expected: Text; Context: Text)
    begin
        if Observed <> Expected then
            Error('%1: expected <%2>, observed <%3>', Context, Expected, Observed);
    end;

    // N plain inserts through N variables; the variable at position Target holds the pair's row.
    local procedure Cell(TableNo: Integer; InsertForm: Text; N: Integer; Target: Integer; CountStep: Boolean): Text
    var
        Rows: array[9] of RecordRef;
        Probe: RecordRef;
        I: Integer;
        Dummy: Integer;
    begin
        Probe.Open(TableNo);
        Probe.DeleteAll();
        for I := 1 to N do begin
            Rows[I].Open(TableNo);
            if I = Target then begin
                Rows[I].Field(1).Value := CopyStr(StoredKey, 1, 20);
                Rows[I].Field(2).Value := 1;
            end else begin
                Rows[I].Field(1).Value := CopyStr('F' + Format(100 + I), 1, 20);
                Rows[I].Field(2).Value := 100 + I;
            end;
            case InsertForm of
                'plain':
                    Rows[I].Insert();
                'true':
                    Rows[I].Insert(true);
                'false':
                    Rows[I].Insert(false);
            end;
        end;
        if CountStep then
            Dummy := Probe.Count();
        Rows[Target].Field(1).Value := CopyStr(AssignedKey, 1, 20);
        Rows[Target].Modify();
        Probe.Field(2).SetRange(1);
        Probe.FindFirst();
        exit(Letter(Probe.Field(1).Value, StoredKey, AssignedKey) + Letter(Rows[Target].Field(1).Value, StoredKey, AssignedKey));
    end;

    local procedure Batch(TableNo: Integer; InsertForm: Text; N: Integer; CountStep: Boolean; Expected: Text)
    var
        Observed: Text;
        P: Integer;
        Target: Integer;
    begin
        for P := 1 to 2 do begin
            Pair(P);
            Observed := '';
            for Target := 1 to N do
                Observed += Cell(TableNo, InsertForm, N, Target, CountStep) + ' ';
            Check(Observed.TrimEnd(), Expected, StrSubstNo('pair %1, batch of %2, count %3', P, N, CountStep));
        end;
    end;

    local procedure AllBatches(TableNo: Integer)
    begin
        Batch(TableNo, 'plain', 1, false, 'nn');
        Batch(TableNo, 'plain', 2, false, 'nn nn');
        Batch(TableNo, 'plain', 4, false, 'nn nn nn nn');
        Batch(TableNo, 'plain', 5, false, 'nn nn nn nn kn');
        Batch(TableNo, 'plain', 6, false, 'nn nn nn nn kn nn');
        Batch(TableNo, 'plain', 9, false, 'nn nn nn nn kn nn nn nn nn');
        Batch(TableNo, 'plain', 1, true, 'kn');
        Batch(TableNo, 'plain', 2, true, 'nn kn');
        Batch(TableNo, 'plain', 3, true, 'nn nn kn');
        Batch(TableNo, 'plain', 4, true, 'nn nn nn kn');
        Batch(TableNo, 'plain', 6, true, 'nn nn nn nn kn kn');
        Batch(TableNo, 'plain', 9, true, 'nn nn nn nn kn nn nn nn kn');
    end;

    local procedure ShortBatches(TableNo: Integer; InsertForm: Text)
    begin
        Batch(TableNo, InsertForm, 3, false, 'nn nn nn');
        Batch(TableNo, InsertForm, 3, true, 'nn nn kn');
        Batch(TableNo, InsertForm, 6, false, 'nn nn nn nn kn nn');
        Batch(TableNo, InsertForm, 6, true, 'nn nn nn nn kn kn');
    end;

    [Test]
    procedure PlainTableBatches()
    begin
        AllBatches(Database::"FC SendRow");
    end;

    [Test]
    procedure OnInsertTableBatches()
    begin
        AllBatches(Database::"FC SendTrg");
    end;

    [Test]
    procedure SqlTimestampTableBatches()
    begin
        AllBatches(Database::"FC SendStamp");
    end;

    [Test]
    procedure MediaTableBatches()
    begin
        AllBatches(Database::"FC SendMedia");
    end;

    [Test]
    procedure InsertTrueAndFalseQueueTheSameWay()
    begin
        ShortBatches(Database::"FC SendRow", 'true');
        ShortBatches(Database::"FC SendRow", 'false');
        ShortBatches(Database::"FC SendTrg", 'true');
        ShortBatches(Database::"FC SendTrg", 'false');
    end;

    [Test]
    procedure TableEventSubscribersDoNotChangeTheQueue()
    begin
        ShortBatches(Database::"FC SendBefore", 'plain');
        ShortBatches(Database::"FC SendBefore", 'true');
        ShortBatches(Database::"FC SendAfter", 'plain');
        ShortBatches(Database::"FC SendAfter", 'true');
    end;

    [Test]
    procedure DatabaseInsertTriggerDoesNotChangeTheQueue()
    begin
        ShortBatches(Database::"FC SendDbInsert", 'plain');
        ShortBatches(Database::"FC SendDbInsert", 'true');
    end;

    [Test]
    procedure TheFifthQueuedInsertChangesTheRowVersion()
    var
        Row: Record "FC SendRow";
        Before: BigInteger;
        I: Integer;
        Observed: Text;
    begin
        Row.DeleteAll();
        Before := Database.LastUsedRowVersion();
        for I := 1 to 5 do begin
            Clear(Row);
            Row.K := CopyStr('F' + Format(I), 1, 20);
            Row.Insert();
            if Database.LastUsedRowVersion() <> Before then
                Observed += '1'
            else
                Observed += '0';
        end;
        Check(Observed, '00001', 'row version after each of five inserts');
    end;

    [Test]
    procedure AutoIncrementInsertIsSentAtOnce()
    var
        Row: Record "FC SendAuto";
        Before: BigInteger;
    begin
        Row.DeleteAll();
        Clear(Row);
        Row.K := 'A';
        Before := Database.LastUsedRowVersion();
        Row.Insert();
        if Row.A = 0 then
            Error('the variable has no number');
        if Database.LastUsedRowVersion() = Before then
            Error('the row version did not change');
        Row.F := 2;
        Row.Modify();
    end;

    [Test]
    procedure AutoIncrementTableRefusesARespelledKey()
    var
        Row: Record "FC SendAuto";
        Read: Record "FC SendAuto";
        P: Integer;
        UseGet: Integer;
    begin
        for P := 1 to 2 do
            for UseGet := 0 to 1 do begin
                Pair(P);
                Row.DeleteAll();
                Clear(Row);
                Row.K := CopyStr(StoredKey, 1, 20);
                Row.Insert();
                if UseGet = 1 then begin
                    Read.Get(StoredKey);
                    Row := Read;
                end;
                Row.K := CopyStr(AssignedKey, 1, 20);
                asserterror Row.Modify();
                if StrPos(GetLastErrorText(), 'You cannot change the value of an AutoIncrement field.') <> 1 then
                    Error('pair %1, get %2: observed error <%3>', P, UseGet, GetLastErrorText());
            end;
    end;

    // ---- another inserter beside the queued rows ----
    // Before rows are inserted first (the first is the pair's row), then Middle runs, then After rows (the last is
    // the second pair's row). The first row is modified before the second one.
    local procedure Mixed(Before: Integer; Middle: Text; After: Integer; CountStep: Boolean): Text
    var
        Probe: Record "FC SendRow";
        First: Record "FC SendRow";
        Last: Record "FC SendRow";
        Fills: array[10] of Record "FC SendRow";
        Other: Record "FC SendOther";
        Card: TestPage "FC SendPlainCard";
        OtherList: TestPage "FC SendOtherList";
        OwnList: TestPage "FC SendOwnList";
        Dummy: Integer;
        I: Integer;
        Result: Text;
    begin
        Probe.DeleteAll();
        Other.DeleteAll();
        if Middle = 'cardafter' then
            Card.OpenNew();
        if Before > 0 then begin
            Insert(First, StoredKey, 1);
            for I := 2 to Before do
                Insert(Fills[I], 'F' + Format(100 + I), 100 + I);
        end;
        case Middle of
            'card', 'cardafter':
                begin
                    if Middle = 'card' then
                        Card.OpenNew();
                    Card.K.SetValue('P1');
                    Card.F.SetValue(77);
                    Card.OK().Invoke();
                end;
            'openown':
                begin
                    OwnList.OpenEdit();
                    OwnList.Close();
                end;
            'openother':
                begin
                    OtherList.OpenEdit();
                    OtherList.Close();
                end;
            'runown':
                begin
                    OwnList.Trap();
                    Page.Run(Page::"FC SendOwnList");
                    OwnList.Close();
                end;
            'runother':
                begin
                    OtherList.Trap();
                    Page.Run(Page::"FC SendOtherList");
                    OtherList.Close();
                end;
            'auto1', 'auto4', 'trg1', 'trg4':
                Import(Middle);
        end;
        if After > 0 then begin
            for I := 2 to After do
                Insert(Fills[I + 4], 'G' + Format(100 + I), 300 + I);
            Insert(Last, SecondStored, 2);
        end;
        if CountStep then
            Dummy := Probe.Count();
        if Before > 0 then
            Result := Respell(First, 1, StoredKey, AssignedKey)
        else
            Result := '..';
        if After > 0 then
            Result += Respell(Last, 2, SecondStored, SecondAssigned)
        else
            Result += '..';
        exit(Result);
    end;

    local procedure Insert(var Row: Record "FC SendRow"; NewKey: Text; Number: Integer)
    begin
        Row.K := CopyStr(NewKey, 1, 20);
        Row.F := Number;
        Row.Insert();
    end;

    local procedure Respell(var Row: Record "FC SendRow"; Number: Integer; Stored: Text; Assigned: Text): Text
    var
        Probe: Record "FC SendRow";
    begin
        Row.K := CopyStr(Assigned, 1, 20);
        Row.Modify();
        Probe.SetRange(F, Number);
        Probe.FindFirst();
        exit(Letter(Probe.K, Stored, Assigned) + Letter(Row.K, Stored, Assigned));
    end;

    local procedure Import(Kind: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        Source: InStream;
        Target: OutStream;
        Count: Integer;
        I: Integer;
    begin
        Evaluate(Count, CopyStr(Kind, StrLen(Kind)));
        TempBlob.CreateOutStream(Target, TextEncoding::UTF8);
        Target.WriteText('<?xml version="1.0" encoding="UTF-8"?><root>');
        for I := 1 to Count do
            Target.WriteText('<Row><KVal>X' + Format(I) + '</KVal><FVal>' + Format(200 + I) + '</FVal></Row>');
        Target.WriteText('</root>');
        TempBlob.CreateInStream(Source, TextEncoding::UTF8);
        if Kind.StartsWith('auto') then
            Xmlport.Import(Xmlport::"FC SendImportAuto", Source)
        else
            Xmlport.Import(Xmlport::"FC SendImportTrg", Source);
    end;

    local procedure Both(Before: Integer; Middle: Text; After: Integer; WithoutStep: Text; WithCount: Text)
    var
        P: Integer;
    begin
        for P := 1 to 2 do begin
            Pair(P);
            Check(Mixed(Before, Middle, After, false), WithoutStep, StrSubstNo('pair %1, %2 %3 %4', P, Before, Middle, After));
            Check(Mixed(Before, Middle, After, true), WithCount, StrSubstNo('pair %1, %2 %3 %4, count', P, Before, Middle, After));
        end;
    end;

    [Test]
    procedure OpeningAPageOnTheSameTableSendsTheQueue()
    begin
        Both(1, 'openown', 0, 'kn..', 'kn..');
        Both(1, 'runown', 0, 'kn..', 'kn..');
        Both(3, 'openown', 0, 'nn..', 'nn..');
    end;

    [Test]
    procedure OpeningAPageOnAnotherTableDoesNotSendTheQueue()
    begin
        Both(1, 'openother', 0, 'nn..', 'kn..');
        Both(1, 'runother', 0, 'nn..', 'kn..');
    end;

    [Test]
    procedure APageInsertDoesNotStayInTheQueue()
    begin
        Both(1, 'cardafter', 0, 'kn..', 'kn..');
        Both(4, 'cardafter', 0, 'nn..', 'nn..');
        Both(1, 'cardafter', 1, 'knkn', 'knkn');
        Both(0, 'card', 4, '..nn', '..kn');
        Both(0, 'card', 5, '..kn', '..kn');
    end;

    [Test]
    procedure XmlPortAutoSaveRowsFillTheQueue()
    begin
        Both(1, 'auto1', 0, 'nn..', 'nn..');
        Both(1, 'auto4', 0, 'nn..', 'nn..');
        Both(0, 'auto1', 1, '..nn', '..kn');
        Both(0, 'auto4', 1, '..kn', '..kn');
        Both(1, 'auto1', 1, 'nnkn', 'nnkn');
    end;

    [Test]
    procedure XmlPortTriggerInsertsFillTheQueue()
    begin
        Both(1, 'trg1', 0, 'nn..', 'nn..');
        Both(1, 'trg4', 0, 'nn..', 'nn..');
        Both(0, 'trg1', 1, '..nn', '..kn');
        Both(0, 'trg4', 1, '..kn', '..kn');
        Both(1, 'trg1', 1, 'nnkn', 'nnkn');
    end;
}
