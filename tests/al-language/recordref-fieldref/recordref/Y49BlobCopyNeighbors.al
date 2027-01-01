// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/blob/blob-data-type
// Probe: a copy of a record (by value, SetTable, Variant, Copy, TransferFields) holds its own Blob, also after a Commit, a
// filter, a RecordRef call or an event; with the cases of a shorter or a late write.

table 97660 "LT Y49 Nb Row"
{
    fields
    {
        field(1; Key1; Integer) { }
        field(2; Data; Blob) { }
        field(3; Other; Blob) { }
        field(4; Plain; Blob) { Compressed = false; }
        field(5; Packed; Blob) { Compressed = true; }
    }
    keys { key(PK; Key1) { Clustered = true; } }

    procedure Take(R: Record "LT Y49 Nb Row")
    var
        OS: OutStream;
    begin
        R.Data.CreateOutStream(OS);
        OS.WriteText('zz');
    end;
}

table 97661 "LT Y49 Nb Ev"
{
    fields
    {
        field(1; Key1; Integer) { }
        field(2; Data; Blob) { }
    }
    keys { key(PK; Key1) { Clustered = true; } }
}

table 97662 "LT Y49 Nb Key"
{
    fields
    {
        field(1; Key1; Integer) { }
        field(2; Data; Blob) { }
    }
    keys { key(PK; Key1) { Clustered = true; } }

    procedure WriteByValue(R: Record "LT Y49 Nb Key" temporary)
    var
        OS: OutStream;
    begin
        R.Data.CreateOutStream(OS, TextEncoding::UTF8);
        OS.WriteText('X');
        R.Insert();
    end;
}

tableextension 97663 "LT Y49 Nb Row Ext" extends "LT Y49 Nb Row"
{
    fields
    {
        field(97663; Added; Blob) { }
    }
}

page 97664 "LT Y49 Nb Page"
{
    SourceTable = "LT Y49 Nb Row";

    procedure Take(R: Record "LT Y49 Nb Row")
    var
        OS: OutStream;
    begin
        R.Data.CreateOutStream(OS);
        OS.WriteText('zz');
    end;
}

codeunit 97665 "LT Y49 Nb Sub"
{
    EventSubscriberInstance = StaticAutomatic;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT Y49 Nb Cases", 'OnTake', '', false, false)]
    local procedure OnTake(R: Record "LT Y49 Nb Row" temporary)
    var
        OS: OutStream;
    begin
        R.Data.CreateOutStream(OS);
        OS.WriteText('zz');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT Y49 Nb Cases", 'OnIsolated', '', false, false)]
    local procedure OnIsolated(R: Record "LT Y49 Nb Row")
    var
        OS: OutStream;
    begin
        R.Data.CreateOutStream(OS);
        OS.WriteText('zz');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT Y49 Nb Ev", 'OnBeforeInsertEvent', '', false, false)]
    local procedure OnBeforeInsert(Rec: Record "LT Y49 Nb Ev"; RunTrigger: Boolean)
    var
        OS: OutStream;
    begin
        Rec.Data.CreateOutStream(OS);
        OS.WriteText('zz');
    end;
}

codeunit 97666 "LT Y49 Nb Cases"
{
    var
        GVar: Variant;
        GRow: Record "LT Y49 Nb Row" temporary;

    local procedure W(var R: Record "LT Y49 Nb Row"; T: Text)
    var
        OS: OutStream;
    begin
        R.Data.CreateOutStream(OS);
        OS.WriteText(T);
    end;

    local procedure WAdded(var R: Record "LT Y49 Nb Row"; T: Text)
    var
        OS: OutStream;
    begin
        R.Added.CreateOutStream(OS);
        OS.WriteText(T);
    end;

    local procedure WPlain(var R: Record "LT Y49 Nb Row"; T: Text)
    var
        OS: OutStream;
    begin
        R.Plain.CreateOutStream(OS);
        OS.WriteText(T);
    end;

    local procedure HV(B: Boolean): Text
    begin
        if B then
            exit('hv:');
        exit('nohv:');
    end;

    local procedure Rd(var R: Record "LT Y49 Nb Row"): Text
    var
        IS: InStream;
        T: Text;
    begin
        R.Data.CreateInStream(IS);
        IS.ReadText(T);
        exit(HV(R.Data.HasValue()) + T);
    end;

    local procedure RdAdded(var R: Record "LT Y49 Nb Row"): Text
    var
        IS: InStream;
        T: Text;
    begin
        R.Added.CreateInStream(IS);
        IS.ReadText(T);
        exit(HV(R.Added.HasValue()) + T);
    end;

    local procedure RdPlain(var R: Record "LT Y49 Nb Row"): Text
    var
        IS: InStream;
        T: Text;
    begin
        R.Plain.CreateInStream(IS);
        IS.ReadText(T);
        exit(HV(R.Plain.HasValue()) + T);
    end;

    local procedure RdRR(var RR: RecordRef): Text
    var
        R: Record "LT Y49 Nb Row" temporary;
    begin
        RR.SetTable(R);
        exit(Rd(R));
    end;

    local procedure ByValue(R: Record "LT Y49 Nb Row")
    begin
        W(R, 'zz');
    end;

    local procedure ByValueWriteOthers(R: Record "LT Y49 Nb Row")
    begin
        WAdded(R, 'zz');
        WPlain(R, 'zz');
    end;

    [IntegrationEvent(false, false)]
    local procedure OnTake(R: Record "LT Y49 Nb Row" temporary)
    begin
    end;

    [IntegrationEvent(false, true)]
    local procedure OnIsolated(R: Record "LT Y49 Nb Row")
    begin
    end;

    procedure SetTableTwoArguments(): Text
    var
        Src: Record "LT Y49 Nb Row" temporary;
        Dst: Record "LT Y49 Nb Row" temporary;
        Dst2: Record "LT Y49 Nb Row" temporary;
        RR: RecordRef;
    begin
        W(Src, 'alpha');
        RR.GetTable(Src);
        RR.SetTable(Dst, false);
        W(Dst, 'zz');
        RR.SetTable(Dst2, false);
        exit(Rd(Dst2));
    end;

    procedure ByValueEvent(): Text
    var
        Src: Record "LT Y49 Nb Row" temporary;
    begin
        W(Src, 'alpha');
        OnTake(Src);
        exit(Rd(Src));
    end;

    procedure VariationFieldsByValueAndCopy(): Text
    var
        Src: Record "LT Y49 Nb Row";
        Dst: Record "LT Y49 Nb Row";
        A: Text;
    begin
        WAdded(Src, 'alpha');
        WPlain(Src, 'alpha');
        ByValueWriteOthers(Src);
        A := RdAdded(Src) + '|' + RdPlain(Src);
        Dst.Copy(Src);
        WAdded(Dst, 'yy');
        WPlain(Dst, 'yy');
        exit(A + '|' + RdAdded(Src) + '|' + RdPlain(Src));
    end;

    procedure OtherArguments(): Text
    var
        Src: Record "LT Y49 Nb Row" temporary;
        Dst: Record "LT Y49 Nb Row" temporary;
        Dst2: Record "LT Y49 Nb Row" temporary;
        RR: RecordRef;
    begin
        W(Src, 'alpha');
        Dst.TransferFields(Src, true, false);
        RR.GetTable(Src);
        RR.SetTable(Dst2, false);
        W(Dst2, 'zz');
        W(Src, 'beta');
        exit(Rd(Dst) + '|' + RdRR(RR));
    end;

    local procedure FromVarParameter(var Src: Record "LT Y49 Nb Row"): Text
    var
        Dst: Record "LT Y49 Nb Row" temporary;
    begin
        GVar := Src.Data;
        W(Src, 'beta');
        Dst.Data := GVar;
        exit(Rd(Dst));
    end;

    procedure OtherSourceRecordsToGlobalVariant(): Text
    var
        Arr: array[2] of Record "LT Y49 Nb Row" temporary;
        Src: Record "LT Y49 Nb Row" temporary;
        Stored: Record "LT Y49 Nb Row";
        Dst: Record "LT Y49 Nb Row" temporary;
        A2: array[2, 2] of Variant;
        Out: Text;
    begin
        Clear(GRow);
        W(GRow, 'alpha');
        GVar := GRow.Data;
        W(GRow, 'beta');
        Dst.Data := GVar;
        Out := Rd(Dst);
        W(Arr[1], 'alpha');
        GVar := Arr[1].Data;
        W(Arr[1], 'beta');
        Dst.Data := GVar;
        Out += '|' + Rd(Dst);
        W(Src, 'alpha');
        Out += '|' + FromVarParameter(Src);
        W(Stored, 'alpha');
        GVar := Stored.Data;
        W(Stored, 'beta');
        Dst.Data := GVar;
        Out += '|' + Rd(Dst);
        Clear(Src);
        W(Src, 'alpha');
        A2[1, 1] := Src.Data;
        W(Src, 'beta');
        Dst.Data := A2[1, 1];
        exit(Out + '|' + Rd(Dst));
    end;

    procedure CommitBeforeByValue(): Text
    var
        Src: Record "LT Y49 Nb Row";
    begin
        Src.Key1 := 601;
        W(Src, 'alpha');
        Src.Insert();
        Commit();
        ByValue(Src);
        exit(Rd(Src));
    end;

    procedure SetRangeBeforeByValue(): Text
    var
        Src: Record "LT Y49 Nb Row";
    begin
        Src.Key1 := 602;
        W(Src, 'alpha');
        Src.Insert();
        Src.SetRange(Key1, 602);
        ByValue(Src);
        exit(Rd(Src));
    end;

    procedure TemporaryToTableProcedure(): Text
    var
        Src: Record "LT Y49 Nb Row" temporary;
        T: Record "LT Y49 Nb Row";
    begin
        W(Src, 'alpha');
        T.Take(Src);
        exit(Rd(Src));
    end;

    procedure PageProcedure(): Text
    var
        Src: Record "LT Y49 Nb Row";
        P: Page "LT Y49 Nb Page";
    begin
        W(Src, 'alpha');
        P.Take(Src);
        exit(Rd(Src));
    end;

    procedure IsolatedPublisher(): Text
    var
        Src: Record "LT Y49 Nb Row";
    begin
        W(Src, 'alpha');
        OnIsolated(Src);
        exit(Rd(Src));
    end;

    procedure TemporaryInsertEvent(): Text
    var
        Src: Record "LT Y49 Nb Ev" temporary;
        OS: OutStream;
        IS: InStream;
        T: Text;
    begin
        Src.Key1 := 606;
        Src.Data.CreateOutStream(OS);
        OS.WriteText('alpha');
        Src.Insert();
        Src.Data.CreateInStream(IS);
        IS.ReadText(T);
        exit(HV(Src.Data.HasValue()) + T);
    end;

    procedure ValidateBeforeSetTableShared(): Text
    var
        Src: Record "LT Y49 Nb Row" temporary;
        Dst: Record "LT Y49 Nb Row" temporary;
        RR: RecordRef;
    begin
        Src.Key1 := 607;
        W(Src, 'alpha');
        Src.Insert();
        RR.GetTable(Src);
        RR.Field(1).Validate(607);
        RR.SetTable(Dst, true);
        W(Dst, 'zz');
        exit(RdRR(RR));
    end;

    procedure CommitWhileFreshThenInsert(): Text
    var
        Src: Record "LT Y49 Nb Row";
    begin
        Commit();
        Src.Key1 := 608;
        W(Src, 'alpha');
        Src.Insert();
        ByValue(Src);
        exit(Rd(Src));
    end;

    procedure CommitWhileFreshThenAssign(): Text
    var
        Src: Record "LT Y49 Nb Row";
        Other: Record "LT Y49 Nb Row";
    begin
        Commit();
        W(Other, 'alpha');
        Src := Other;
        ByValue(Src);
        exit(Rd(Src));
    end;

    // One RecordRef call on the GetTable copy of a temporary record, then SetTable(Rec, true): what the RecordRef reads
    // after a write to the target.
    procedure RrCallThenShare(Which: Integer): Text
    var
        Src: Record "LT Y49 Nb Row" temporary;
        Dst: Record "LT Y49 Nb Row" temporary;
        Mid: Record "LT Y49 Nb Row" temporary;
        RR: RecordRef;
        RR2: RecordRef;
        FR: FieldRef;
        T: Text;
        I: Integer;
        B: Boolean;
    begin
        Src.Key1 := 610;
        W(Src, 'alpha');
        Src.Insert();
        RR.GetTable(Src);
        case Which of
            1:
                B := RR.IsTemporary();
            2:
                RR.SetView('WHERE(Key1=CONST(610))');
            3:
                RR.SetRecFilter();
            4:
                RR.Ascending(false);
            5:
                T := RR.Name();
            6:
                begin
                    FR := RR.Field(1);
                    I := FR.Value;
                end;
            7:
                RR.Field(1).SetFilter('610');
            9:
                begin
                    RR2.Open(Database::"LT Y49 Nb Row", true);
                    RR2.Copy(RR);
                end;
            10:
                RR.SetTable(Mid, false);
            11:
                RR.SetTable(Mid, true);
        end;
        RR.SetTable(Dst, true);
        W(Dst, 'zz');
        exit(RdRR(RR));
    end;

    local procedure Content(var R: Record "LT Y49 Nb Key" temporary): Text
    var
        IS: InStream;
        T: Text;
    begin
        R.CalcFields(Data);
        if not R.Data.HasValue() then
            exit('nohv');
        R.Data.CreateInStream(IS, TextEncoding::UTF8);
        IS.ReadText(T);
        exit('hv:' + T);
    end;

    local procedure ReadGet(var R: Record "LT Y49 Nb Key" temporary; K: Integer): Text
    begin
        if not R.Get(K) then
            exit('none');
        exit(Content(R));
    end;

    procedure ByValueSharedSourceRowElsewhere(): Text
    var
        R: Record "LT Y49 Nb Key" temporary;
        X: Record "LT Y49 Nb Key";
    begin
        R.Key1 := 1;
        R.Insert();
        R.Key1 := 2;
        X.WriteByValue(R);
        exit(ReadGet(R, 1));
    end;

    procedure ByValueSharedSourceRowSameKey(): Text
    var
        R: Record "LT Y49 Nb Key" temporary;
        X: Record "LT Y49 Nb Key";
    begin
        R.Key1 := 1;
        R.Insert();
        X.WriteByValue(R);
        exit(ReadGet(R, 1));
    end;

    procedure ByValueSharedNoRow(): Text
    var
        R: Record "LT Y49 Nb Key" temporary;
        X: Record "LT Y49 Nb Key";
    begin
        R.Key1 := 1;
        X.WriteByValue(R);
        exit(Format(R.Data.HasValue()));
    end;

    procedure SetTableKeyMove(): Text
    var
        R: Record "LT Y49 Nb Key" temporary;
        RR: RecordRef;
        OS: OutStream;
    begin
        R.Key1 := 1;
        R.Insert();
        RR.GetTable(R);
        RR.Field(1).Value := 2;
        RR.SetTable(R);
        R.Data.CreateOutStream(OS, TextEncoding::UTF8);
        OS.WriteText('X');
        R.Insert();
        exit(ReadGet(R, 1));
    end;

    local procedure Store()
    var
        T: Record "LT Y49 Nb Key";
        OS: OutStream;
    begin
        T.Key1 := 1;
        T.Insert();
        T.Data.CreateOutStream(OS);
        OS.WriteText('AAAAAAAAAA');
        T.Modify();
    end;

    procedure CalcFieldsBetweenStreamAndWrite(): Text
    var
        T: Record "LT Y49 Nb Key";
        OS: OutStream;
        IS: InStream;
        S: Text;
    begin
        Store();
        T.Get(1);
        T.Data.CreateOutStream(OS);
        T.CalcFields(Data);
        OS.WriteText('BB');
        T.Modify();
        Clear(T);
        T.Get(1);
        T.CalcFields(Data);
        T.Data.CreateInStream(IS);
        IS.ReadText(S);
        exit(S);
    end;

    procedure TemporaryShorterWrite(): Integer
    var
        T: Record "LT Y49 Nb Key" temporary;
        OS: OutStream;
    begin
        T.Key1 := 1;
        T.Insert();
        T.Data.CreateOutStream(OS);
        OS.WriteText('AAAAAAAAAA');
        T.Modify();
        T.Get(1);
        T.Data.CreateOutStream(OS);
        OS.WriteText('BB');
        exit(T.Data.Length());
    end;
}

codeunit 97667 "LT Y49 Blob Copy Neighbors"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cases: Codeunit "LT Y49 Nb Cases";

    local procedure Reset()
    var
        Row: Record "LT Y49 Nb Row";
        Keyed: Record "LT Y49 Nb Key";
    begin
        Clear(Cases);
        Row.DeleteAll();
        Keyed.DeleteAll();
        Commit();
    end;

    local procedure Check(Want: Text; Got: Text)
    begin
        if Got <> Want then
            Error('got %1, want %2', Got, Want);
    end;

    [Test]
    procedure SetTableTwoArguments()
    begin
        Reset();
        Check('hv:alpha', Cases.SetTableTwoArguments());
    end;

    [Test]
    procedure ByValueEvent()
    begin
        Reset();
        Check('hv:alpha', Cases.ByValueEvent());
    end;

    [Test]
    procedure VariationFieldsByValueAndCopy()
    begin
        Reset();
        Check('hv:alpha|hv:alpha|hv:alpha|hv:alpha', Cases.VariationFieldsByValueAndCopy());
    end;

    [Test]
    procedure OtherArguments()
    begin
        Reset();
        Check('hv:alpha|hv:alpha', Cases.OtherArguments());
    end;

    [Test]
    procedure OtherSourceRecordsToGlobalVariant()
    begin
        Reset();
        Check('hv:alpha|hv:alpha|hv:alpha|hv:alpha|hv:alpha', Cases.OtherSourceRecordsToGlobalVariant());
    end;

    [Test]
    procedure CommitBeforeByValue()
    begin
        Reset();
        Check('hv:alpha', Cases.CommitBeforeByValue());
    end;

    [Test]
    procedure SetRangeBeforeByValue()
    begin
        Reset();
        Check('hv:alpha', Cases.SetRangeBeforeByValue());
    end;

    [Test]
    procedure TemporaryToTableProcedure()
    begin
        Reset();
        Check('hv:alpha', Cases.TemporaryToTableProcedure());
    end;

    [Test]
    procedure PageProcedure()
    begin
        Reset();
        Check('hv:alpha', Cases.PageProcedure());
    end;

    [Test]
    procedure IsolatedPublisher()
    begin
        Reset();
        Check('hv:alpha', Cases.IsolatedPublisher());
    end;

    [Test]
    procedure TemporaryInsertEvent()
    begin
        Reset();
        Check('hv:alpha', Cases.TemporaryInsertEvent());
    end;

    [Test]
    procedure ValidateBeforeSetTableShared()
    begin
        Reset();
        Check('hv:alpha', Cases.ValidateBeforeSetTableShared());
    end;

    [Test]
    procedure CommitWhileFreshThenInsert()
    begin
        Reset();
        Check('hv:alpha', Cases.CommitWhileFreshThenInsert());
    end;

    [Test]
    procedure CommitWhileFreshThenAssign()
    begin
        Reset();
        Check('hv:alpha', Cases.CommitWhileFreshThenAssign());
    end;

    [Test]
    procedure RecordRefIsTemporaryThenShare()
    begin
        Reset();
        Check('hv:alpha', Cases.RrCallThenShare(1));
    end;

    [Test]
    procedure RecordRefSetViewThenShare()
    begin
        Reset();
        Check('hv:alpha', Cases.RrCallThenShare(2));
    end;

    [Test]
    procedure RecordRefSetRecFilterThenShare()
    begin
        Reset();
        Check('hv:alpha', Cases.RrCallThenShare(3));
    end;

    [Test]
    procedure RecordRefAscendingThenShare()
    begin
        Reset();
        Check('hv:alpha', Cases.RrCallThenShare(4));
    end;

    [Test]
    procedure RecordRefNameThenShare()
    begin
        Reset();
        Check('hv:alpha', Cases.RrCallThenShare(5));
    end;

    [Test]
    procedure RecordRefFieldReadThenShare()
    begin
        Reset();
        Check('hv:alpha', Cases.RrCallThenShare(6));
    end;

    [Test]
    procedure RecordRefSetFilterThenShare()
    begin
        Reset();
        Check('hv:alpha', Cases.RrCallThenShare(7));
    end;

    [Test]
    procedure RecordRefCopiedThenShare()
    begin
        Reset();
        Check('hv:alpha', Cases.RrCallThenShare(9));
    end;

    [Test]
    procedure RecordRefSetTableFalseThenShare()
    begin
        Reset();
        Check('hv:alpha', Cases.RrCallThenShare(10));
    end;

    [Test]
    procedure RecordRefSetTableTrueThenShare()
    begin
        Reset();
        Check('hv:alpha', Cases.RrCallThenShare(11));
    end;

    [Test]
    procedure ByValueWriteSourceRowElsewhere()
    begin
        Reset();
        Check('nohv', Cases.ByValueSharedSourceRowElsewhere());
    end;

    [Test]
    procedure ByValueWriteSourceRowSameKey()
    begin
        Reset();
        Check('nohv', Cases.ByValueSharedSourceRowSameKey());
    end;

    [Test]
    procedure ByValueWriteNoRow()
    begin
        Reset();
        Check('No', Cases.ByValueSharedNoRow());
    end;

    [Test]
    procedure SetTableMovesKeyThenWrite()
    begin
        Reset();
        Check('nohv', Cases.SetTableKeyMove());
    end;

    [Test]
    procedure CalcFieldsBetweenStreamAndWrite()
    begin
        Reset();
        Check('BBAAAAAAAA', Cases.CalcFieldsBetweenStreamAndWrite());
    end;

    [Test]
    procedure TemporaryShorterWrite()
    begin
        Reset();
        Check('2', Format(Cases.TemporaryShorterWrite()));
    end;
}
