// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/instream/instream-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own table 74826, codeunits 74827 and 74828; System Application codeunit "Temp Blob"
// Probe: does an InStream that was created BEFORE the blob was written see the content written afterwards? Two layers: the System Application
//        codeunit "Temp Blob" (routes FromFieldRef with a stored and a temporary source row, FromRecord, FromRecordRef, a FromFieldRef of an empty
//        source, CreateOutStream written after the InStream, an OutStream created before the InStream and written after it, Clear of the codeunit
//        followed by a new OutStream) and the BLOB field of a record that Temp Blob wraps (assignment Rec.Data := Other.Data, a new OutStream,
//        an OutStream created first, Modify, another record variable that modifies the row followed by Get or CalcFields, TransferFields, Init).
//        Each route runs against four states of the earlier reader: blob empty, blob filled and reader unread, reader partly read (2 characters),
//        reader read to the end. Per cell: what the earlier reader returns, its EOS, what a reader created afterwards returns, the blob length.
//        When the earlier reader is read past the end of the new content, BC returns bytes of freed memory or raises a CLR exception
//        (ArgumentOutOfRangeException), depending on what ran before in the session; the Temp Blob cells do not read that far and
//        assert the reader's EOS instead. Reported by an outside user as runner issue 10529 (existing reader read empty after Temp Blob.FromFieldRef).
// Probe: written against a local BC service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 27, 28, 29

table 74826 "LT IB Rec"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Data; Blob) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 74827 "LT IB TempBlob"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Fill(var Rec: Record "LT IB Rec"; RowId: Integer; Txt: Text)
    var
        Out: OutStream;
    begin
        Rec.Init();
        Rec.Id := RowId;
        Rec.Insert();
        if Txt <> '' then begin
            Rec.Data.CreateOutStream(Out);
            Out.WriteText(Txt);
            Rec.Modify();
        end;
    end;

    // Mode: 0 blob empty, 1 filled and reader unread, 2 reader partly read, 3 reader read to the end.
    local procedure Cell(var Observer: Codeunit "Probe Observer"; Name: Text; Route: Integer; Mode: Integer)
    var
        TB: Codeunit "Temp Blob";
        Src: Record "LT IB Rec";
        TmpSrc: Record "LT IB Rec" temporary;
        RecRef: RecordRef;
        FldRef: FieldRef;
        Out: OutStream;
        Out2: OutStream;
        InS: InStream;
        Fresh: InStream;
        T: Text;
        P: Text;
        Pos: Integer;
        Left: Integer;
    begin
        Src.DeleteAll();
        if Route = 6 then
            TB.CreateOutStream(Out);
        if Mode > 0 then begin
            if Route <> 6 then
                TB.CreateOutStream(Out);
            Out.WriteText('abcdef');
        end;
        TB.CreateInStream(InS);
        if Mode = 2 then begin
            InS.ReadText(P, 2);
            Observer.Observe(Name + '.partial', P);
            Pos := StrLen(P);
        end;
        if Mode = 3 then begin
            InS.ReadText(P);
            Observer.Observe(Name + '.full', P);
            Pos := StrLen(P);
        end;
        case Route of
            1:
                begin
                    Fill(Src, 1, 'hello');
                    RecRef.GetTable(Src);
                    FldRef := RecRef.Field(2);
                    TB.FromFieldRef(FldRef);
                end;
            2:
                begin
                    Fill(TmpSrc, 1, 'hello');
                    RecRef.GetTable(TmpSrc);
                    FldRef := RecRef.Field(2);
                    TB.FromFieldRef(FldRef);
                end;
            3:
                begin
                    Fill(Src, 1, 'hello');
                    TB.FromRecord(Src, Src.FieldNo(Data));
                end;
            4:
                begin
                    Fill(Src, 1, 'hello');
                    RecRef.GetTable(Src);
                    TB.FromRecordRef(RecRef, Src.FieldNo(Data));
                end;
            5:
                begin
                    TB.CreateOutStream(Out2);
                    Out2.WriteText('hello');
                end;
            6:
                Out.WriteText('hello');
            7:
                begin
                    Clear(TB);
                    TB.CreateOutStream(Out2);
                    Out2.WriteText('hello');
                end;
            8:
                begin
                    Fill(Src, 1, '');
                    RecRef.GetTable(Src);
                    FldRef := RecRef.Field(2);
                    TB.FromFieldRef(FldRef);
                end;
        end;
        // The old reader is read only up to the end of the new content. A read past it returns bytes of freed memory or raises a CLR
        // exception (ArgumentOutOfRangeException in the blob stream), depending on what ran before in the session: not asserted.
        Left := TB.Length() - Pos;
        if Left >= 0 then begin
            T := 'unset';
            if Left = 0 then
                InS.ReadText(T)
            else
                InS.ReadText(T, Left);
            Observer.Observe(Name + '.old', T);
        end;
        Observer.Observe(Name + '.eos', Format(InS.EOS));
        TB.CreateInStream(Fresh);
        T := 'unset';
        Fresh.ReadText(T);
        Observer.Observe(Name + '.fresh', T);
        Observer.Observe(Name + '.len', Format(TB.Length()));
    end;

    [Test]
    procedure ReaderBeforeWrite_FromFieldRef_StoredSource()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'r1-empty', 1, 0);
        Cell(Observer, 'r1-unread', 1, 1);
        Cell(Observer, 'r1-partial', 1, 2);
        Cell(Observer, 'r1-full', 1, 3);
        Observer.Expect('r1-empty.old', 'hello');
        Observer.Expect('r1-empty.eos', 'Yes');
        Observer.Expect('r1-empty.fresh', 'hello');
        Observer.Expect('r1-empty.len', '5');
        Observer.Expect('r1-unread.old', 'hello');
        Observer.Expect('r1-unread.eos', 'Yes');
        Observer.Expect('r1-unread.fresh', 'hello');
        Observer.Expect('r1-unread.len', '5');
        Observer.Expect('r1-partial.partial', 'ab');
        Observer.Expect('r1-partial.old', 'llo');
        Observer.Expect('r1-partial.eos', 'Yes');
        Observer.Expect('r1-partial.fresh', 'hello');
        Observer.Expect('r1-partial.len', '5');
        Observer.Expect('r1-full.full', 'abcdef');
        Observer.Expect('r1-full.eos', 'Yes');
        Observer.Expect('r1-full.fresh', 'hello');
        Observer.Expect('r1-full.len', '5');
        Observer.Verify();
    end;

    [Test]
    procedure ReaderBeforeWrite_FromFieldRef_TemporarySource()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'r2-empty', 2, 0);
        Cell(Observer, 'r2-unread', 2, 1);
        Cell(Observer, 'r2-partial', 2, 2);
        Cell(Observer, 'r2-full', 2, 3);
        Observer.Expect('r2-empty.old', 'hello');
        Observer.Expect('r2-empty.eos', 'Yes');
        Observer.Expect('r2-empty.fresh', 'hello');
        Observer.Expect('r2-empty.len', '5');
        Observer.Expect('r2-unread.old', 'hello');
        Observer.Expect('r2-unread.eos', 'Yes');
        Observer.Expect('r2-unread.fresh', 'hello');
        Observer.Expect('r2-unread.len', '5');
        Observer.Expect('r2-partial.partial', 'ab');
        Observer.Expect('r2-partial.old', 'llo');
        Observer.Expect('r2-partial.eos', 'Yes');
        Observer.Expect('r2-partial.fresh', 'hello');
        Observer.Expect('r2-partial.len', '5');
        Observer.Expect('r2-full.full', 'abcdef');
        Observer.Expect('r2-full.eos', 'Yes');
        Observer.Expect('r2-full.fresh', 'hello');
        Observer.Expect('r2-full.len', '5');
        Observer.Verify();
    end;

    [Test]
    procedure ReaderBeforeWrite_FromRecord()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'r3-empty', 3, 0);
        Cell(Observer, 'r3-unread', 3, 1);
        Cell(Observer, 'r3-partial', 3, 2);
        Cell(Observer, 'r3-full', 3, 3);
        Observer.Expect('r3-empty.old', 'hello');
        Observer.Expect('r3-empty.eos', 'Yes');
        Observer.Expect('r3-empty.fresh', 'hello');
        Observer.Expect('r3-empty.len', '5');
        Observer.Expect('r3-unread.old', 'hello');
        Observer.Expect('r3-unread.eos', 'Yes');
        Observer.Expect('r3-unread.fresh', 'hello');
        Observer.Expect('r3-unread.len', '5');
        Observer.Expect('r3-partial.partial', 'ab');
        Observer.Expect('r3-partial.old', 'llo');
        Observer.Expect('r3-partial.eos', 'Yes');
        Observer.Expect('r3-partial.fresh', 'hello');
        Observer.Expect('r3-partial.len', '5');
        Observer.Expect('r3-full.full', 'abcdef');
        Observer.Expect('r3-full.eos', 'Yes');
        Observer.Expect('r3-full.fresh', 'hello');
        Observer.Expect('r3-full.len', '5');
        Observer.Verify();
    end;

    [Test]
    procedure ReaderBeforeWrite_FromRecordRef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'r4-empty', 4, 0);
        Cell(Observer, 'r4-unread', 4, 1);
        Cell(Observer, 'r4-partial', 4, 2);
        Cell(Observer, 'r4-full', 4, 3);
        Observer.Expect('r4-empty.old', 'hello');
        Observer.Expect('r4-empty.eos', 'Yes');
        Observer.Expect('r4-empty.fresh', 'hello');
        Observer.Expect('r4-empty.len', '5');
        Observer.Expect('r4-unread.old', 'hello');
        Observer.Expect('r4-unread.eos', 'Yes');
        Observer.Expect('r4-unread.fresh', 'hello');
        Observer.Expect('r4-unread.len', '5');
        Observer.Expect('r4-partial.partial', 'ab');
        Observer.Expect('r4-partial.old', 'llo');
        Observer.Expect('r4-partial.eos', 'Yes');
        Observer.Expect('r4-partial.fresh', 'hello');
        Observer.Expect('r4-partial.len', '5');
        Observer.Expect('r4-full.full', 'abcdef');
        Observer.Expect('r4-full.eos', 'Yes');
        Observer.Expect('r4-full.fresh', 'hello');
        Observer.Expect('r4-full.len', '5');
        Observer.Verify();
    end;

    [Test]
    procedure ReaderBeforeWrite_CreateOutStreamAfterReader()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'r5-empty', 5, 0);
        Cell(Observer, 'r5-unread', 5, 1);
        Cell(Observer, 'r5-partial', 5, 2);
        Cell(Observer, 'r5-full', 5, 3);
        Observer.Expect('r5-empty.old', 'hello');
        Observer.Expect('r5-empty.eos', 'Yes');
        Observer.Expect('r5-empty.fresh', 'hello');
        Observer.Expect('r5-empty.len', '5');
        Observer.Expect('r5-unread.old', 'hellof');
        Observer.Expect('r5-unread.eos', 'Yes');
        Observer.Expect('r5-unread.fresh', 'hellof');
        Observer.Expect('r5-unread.len', '6');
        Observer.Expect('r5-partial.partial', 'ab');
        Observer.Expect('r5-partial.old', 'llof');
        Observer.Expect('r5-partial.eos', 'Yes');
        Observer.Expect('r5-partial.fresh', 'hellof');
        Observer.Expect('r5-partial.len', '6');
        Observer.Expect('r5-full.full', 'abcdef');
        Observer.Expect('r5-full.old', '');
        Observer.Expect('r5-full.eos', 'Yes');
        Observer.Expect('r5-full.fresh', 'hellof');
        Observer.Expect('r5-full.len', '6');
        Observer.Verify();
    end;

    [Test]
    procedure ReaderBeforeWrite_OutStreamCreatedBeforeReader()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'r6-empty', 6, 0);
        Cell(Observer, 'r6-unread', 6, 1);
        Cell(Observer, 'r6-partial', 6, 2);
        Cell(Observer, 'r6-full', 6, 3);
        Observer.Expect('r6-empty.old', 'hello');
        Observer.Expect('r6-empty.eos', 'Yes');
        Observer.Expect('r6-empty.fresh', 'hello');
        Observer.Expect('r6-empty.len', '5');
        Observer.Expect('r6-unread.old', 'abcdefhello');
        Observer.Expect('r6-unread.eos', 'Yes');
        Observer.Expect('r6-unread.fresh', 'abcdefhello');
        Observer.Expect('r6-unread.len', '11');
        Observer.Expect('r6-partial.partial', 'ab');
        Observer.Expect('r6-partial.old', 'cdefhello');
        Observer.Expect('r6-partial.eos', 'Yes');
        Observer.Expect('r6-partial.fresh', 'abcdefhello');
        Observer.Expect('r6-partial.len', '11');
        Observer.Expect('r6-full.full', 'abcdef');
        Observer.Expect('r6-full.old', 'hello');
        Observer.Expect('r6-full.eos', 'Yes');
        Observer.Expect('r6-full.fresh', 'abcdefhello');
        Observer.Expect('r6-full.len', '11');
        Observer.Verify();
    end;

    [Test]
    procedure ReaderBeforeWrite_ClearThenNewOutStream()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'r7-empty', 7, 0);
        Cell(Observer, 'r7-unread', 7, 1);
        Cell(Observer, 'r7-partial', 7, 2);
        Cell(Observer, 'r7-full', 7, 3);
        Observer.Expect('r7-empty.old', '');
        Observer.Expect('r7-empty.eos', 'Yes');
        Observer.Expect('r7-empty.fresh', 'hello');
        Observer.Expect('r7-empty.len', '5');
        Observer.Expect('r7-unread.old', '');
        Observer.Expect('r7-unread.eos', 'Yes');
        Observer.Expect('r7-unread.fresh', 'hello');
        Observer.Expect('r7-unread.len', '5');
        Observer.Expect('r7-partial.partial', 'ab');
        Observer.Expect('r7-partial.old', '');
        Observer.Expect('r7-partial.eos', 'Yes');
        Observer.Expect('r7-partial.fresh', 'hello');
        Observer.Expect('r7-partial.len', '5');
        Observer.Expect('r7-full.full', 'abcdef');
        Observer.Expect('r7-full.eos', 'Yes');
        Observer.Expect('r7-full.fresh', 'hello');
        Observer.Expect('r7-full.len', '5');
        Observer.Verify();
    end;

    [Test]
    procedure ReaderBeforeWrite_FromFieldRef_EmptySource()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'r8-empty', 8, 0);
        Cell(Observer, 'r8-unread', 8, 1);
        Cell(Observer, 'r8-partial', 8, 2);
        Cell(Observer, 'r8-full', 8, 3);
        Observer.Expect('r8-empty.old', '');
        Observer.Expect('r8-empty.eos', 'Yes');
        Observer.Expect('r8-empty.fresh', '');
        Observer.Expect('r8-empty.len', '0');
        Observer.Expect('r8-unread.old', '');
        Observer.Expect('r8-unread.eos', 'Yes');
        Observer.Expect('r8-unread.fresh', '');
        Observer.Expect('r8-unread.len', '0');
        Observer.Expect('r8-partial.partial', 'ab');
        Observer.Expect('r8-partial.eos', 'Yes');
        Observer.Expect('r8-partial.fresh', '');
        Observer.Expect('r8-partial.len', '0');
        Observer.Expect('r8-full.full', 'abcdef');
        Observer.Expect('r8-full.eos', 'Yes');
        Observer.Expect('r8-full.fresh', '');
        Observer.Expect('r8-full.len', '0');
        Observer.Verify();
    end;
}

codeunit 74828 "LT IB Field"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Fill(var Rec: Record "LT IB Rec"; RowId: Integer; Txt: Text)
    var
        Out: OutStream;
    begin
        Rec.Init();
        Rec.Id := RowId;
        Rec.Insert();
        if Txt <> '' then begin
            Rec.Data.CreateOutStream(Out);
            Out.WriteText(Txt);
            Rec.Modify();
        end;
    end;

    // Reading past the end of the new content returns bytes of freed memory: report those as 'unspecified'.
    local procedure Clean(Value: Text): Text
    var
        I: Integer;
    begin
        for I := 1 to StrLen(Value) do
            if StrPos('abcdefhlo', Value[I]) = 0 then
                exit('unspecified');
        exit(Value);
    end;

    // Route: 1 Rec.Data := Other.Data, 2 new OutStream after the reader, 3 OutStream created before the reader,
    // 4 as 2 followed by Modify, 5 other variable modifies the row then Rec.Get, 6 as 5 with CalcFields,
    // 7 TransferFields from Other, 8 Init then new OutStream.
    // Mode: 0 blob empty, 1 filled and reader unread, 2 reader partly read, 3 reader read to the end.
    local procedure Cell(var Rec: Record "LT IB Rec"; var Observer: Codeunit "Probe Observer"; Name: Text; Route: Integer; Mode: Integer)
    var
        Rec2: Record "LT IB Rec";
        Other: Record "LT IB Rec";
        Out: OutStream;
        Out2: OutStream;
        InS: InStream;
        Fresh: InStream;
        T: Text;
        P: Text;
    begin
        Rec.DeleteAll();
        Other.DeleteAll();
        Fill(Rec, 1, '');
        Fill(Other, 2, 'hello');
        Other.CalcFields(Data);
        if Route = 3 then
            Rec.Data.CreateOutStream(Out);
        if Mode > 0 then begin
            if Route <> 3 then
                Rec.Data.CreateOutStream(Out);
            Out.WriteText('abcdef');
            if Route <> 3 then
                Rec.Modify();
        end;
        Rec.CalcFields(Data);
        Rec.Data.CreateInStream(InS);
        if Mode = 2 then begin
            InS.ReadText(P, 2);
            Observer.Observe(Name + '.partial', P);
        end;
        if Mode = 3 then begin
            InS.ReadText(P);
            Observer.Observe(Name + '.full', P);
        end;
        case Route of
            1:
                Rec.Data := Other.Data;
            2:
                begin
                    Rec.Data.CreateOutStream(Out2);
                    Out2.WriteText('hello');
                end;
            3:
                Out.WriteText('hello');
            4:
                begin
                    Rec.Data.CreateOutStream(Out2);
                    Out2.WriteText('hello');
                    Rec.Modify();
                end;
            5:
                begin
                    Rec2.Get(1);
                    Rec2.Data.CreateOutStream(Out2);
                    Out2.WriteText('hello');
                    Rec2.Modify();
                    Rec.Get(1);
                    Rec.CalcFields(Data);
                end;
            6:
                begin
                    Rec2.Get(1);
                    Rec2.Data.CreateOutStream(Out2);
                    Out2.WriteText('hello');
                    Rec2.Modify();
                    Rec.CalcFields(Data);
                end;
            7:
                Rec.TransferFields(Other, false);
            8:
                begin
                    Rec.Init();
                    Rec.Data.CreateOutStream(Out2);
                    Out2.WriteText('hello');
                end;
        end;
        T := 'unset';
        InS.ReadText(T);
        if Clean(T) <> 'unspecified' then
            Observer.Observe(Name + '.old', T);
        Observer.Observe(Name + '.eos', Format(InS.EOS));
        Rec.Data.CreateInStream(Fresh);
        T := 'unset';
        Fresh.ReadText(T);
        Observer.Observe(Name + '.fresh', T);
        Observer.Observe(Name + '.len', Format(Rec.Data.Length()));
    end;
    [Test]
    procedure ReaderBeforeWrite_AssignBlob()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT IB Rec";
        TRec: Record "LT IB Rec" temporary;
    begin
        Cell(Rec, Observer, 'r1-empty', 1, 0);
        Cell(Rec, Observer, 'r1-unread', 1, 1);
        Cell(Rec, Observer, 'r1-partial', 1, 2);
        Cell(Rec, Observer, 'r1-full', 1, 3);
        Observer.Expect('r1-empty.old', 'hello');
        Observer.Expect('r1-empty.eos', 'Yes');
        Observer.Expect('r1-empty.fresh', 'hello');
        Observer.Expect('r1-empty.len', '5');
        Observer.Expect('r1-unread.old', 'hello');
        Observer.Expect('r1-unread.eos', 'Yes');
        Observer.Expect('r1-unread.fresh', 'hello');
        Observer.Expect('r1-unread.len', '5');
        Observer.Expect('r1-partial.partial', 'ab');
        Observer.Expect('r1-partial.old', 'llo');
        Observer.Expect('r1-partial.eos', 'Yes');
        Observer.Expect('r1-partial.fresh', 'hello');
        Observer.Expect('r1-partial.len', '5');
        Observer.Expect('r1-full.full', 'abcdef');
        Observer.Expect('r1-full.eos', 'Yes');
        Observer.Expect('r1-full.fresh', 'hello');
        Observer.Expect('r1-full.len', '5');
        Observer.Verify();
    end;

    [Test]
    procedure ReaderBeforeWrite_NewOutStreamAfterReader()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT IB Rec";
        TRec: Record "LT IB Rec" temporary;
    begin
        Cell(Rec, Observer, 'r2-empty', 2, 0);
        Cell(Rec, Observer, 'r2-unread', 2, 1);
        Cell(Rec, Observer, 'r2-partial', 2, 2);
        Cell(Rec, Observer, 'r2-full', 2, 3);
        Observer.Expect('r2-empty.old', 'hello');
        Observer.Expect('r2-empty.eos', 'Yes');
        Observer.Expect('r2-empty.fresh', 'hello');
        Observer.Expect('r2-empty.len', '5');
        Observer.Expect('r2-unread.old', 'hellof');
        Observer.Expect('r2-unread.eos', 'Yes');
        Observer.Expect('r2-unread.fresh', 'hellof');
        Observer.Expect('r2-unread.len', '6');
        Observer.Expect('r2-partial.partial', 'ab');
        Observer.Expect('r2-partial.old', 'llof');
        Observer.Expect('r2-partial.eos', 'Yes');
        Observer.Expect('r2-partial.fresh', 'hellof');
        Observer.Expect('r2-partial.len', '6');
        Observer.Expect('r2-full.full', 'abcdef');
        Observer.Expect('r2-full.old', '');
        Observer.Expect('r2-full.eos', 'Yes');
        Observer.Expect('r2-full.fresh', 'hellof');
        Observer.Expect('r2-full.len', '6');
        Observer.Verify();
    end;

    [Test]
    procedure ReaderBeforeWrite_OutStreamCreatedBeforeReader()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT IB Rec";
        TRec: Record "LT IB Rec" temporary;
    begin
        Cell(Rec, Observer, 'r3-empty', 3, 0);
        Cell(Rec, Observer, 'r3-unread', 3, 1);
        Cell(Rec, Observer, 'r3-partial', 3, 2);
        Cell(Rec, Observer, 'r3-full', 3, 3);
        Observer.Expect('r3-empty.old', 'hello');
        Observer.Expect('r3-empty.eos', 'Yes');
        Observer.Expect('r3-empty.fresh', 'hello');
        Observer.Expect('r3-empty.len', '5');
        Observer.Expect('r3-unread.old', 'abcdefhello');
        Observer.Expect('r3-unread.eos', 'Yes');
        Observer.Expect('r3-unread.fresh', 'abcdefhello');
        Observer.Expect('r3-unread.len', '11');
        Observer.Expect('r3-partial.partial', 'ab');
        Observer.Expect('r3-partial.old', 'cdefhello');
        Observer.Expect('r3-partial.eos', 'Yes');
        Observer.Expect('r3-partial.fresh', 'abcdefhello');
        Observer.Expect('r3-partial.len', '11');
        Observer.Expect('r3-full.full', 'abcdef');
        Observer.Expect('r3-full.old', 'hello');
        Observer.Expect('r3-full.eos', 'Yes');
        Observer.Expect('r3-full.fresh', 'abcdefhello');
        Observer.Expect('r3-full.len', '11');
        Observer.Verify();
    end;

    [Test]
    procedure ReaderBeforeWrite_NewOutStreamThenModify()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT IB Rec";
        TRec: Record "LT IB Rec" temporary;
    begin
        Cell(Rec, Observer, 'r4-empty', 4, 0);
        Cell(Rec, Observer, 'r4-unread', 4, 1);
        Cell(Rec, Observer, 'r4-partial', 4, 2);
        Cell(Rec, Observer, 'r4-full', 4, 3);
        Observer.Expect('r4-empty.old', 'hello');
        Observer.Expect('r4-empty.eos', 'Yes');
        Observer.Expect('r4-empty.fresh', 'hello');
        Observer.Expect('r4-empty.len', '5');
        Observer.Expect('r4-unread.old', 'hellof');
        Observer.Expect('r4-unread.eos', 'Yes');
        Observer.Expect('r4-unread.fresh', 'hellof');
        Observer.Expect('r4-unread.len', '6');
        Observer.Expect('r4-partial.partial', 'ab');
        Observer.Expect('r4-partial.old', 'llof');
        Observer.Expect('r4-partial.eos', 'Yes');
        Observer.Expect('r4-partial.fresh', 'hellof');
        Observer.Expect('r4-partial.len', '6');
        Observer.Expect('r4-full.full', 'abcdef');
        Observer.Expect('r4-full.old', '');
        Observer.Expect('r4-full.eos', 'Yes');
        Observer.Expect('r4-full.fresh', 'hellof');
        Observer.Expect('r4-full.len', '6');
        Observer.Verify();
    end;

    [Test]
    procedure ReaderBeforeWrite_OtherVariableModifyThenGet()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT IB Rec";
        TRec: Record "LT IB Rec" temporary;
    begin
        Cell(Rec, Observer, 'r5-empty', 5, 0);
        Cell(Rec, Observer, 'r5-unread', 5, 1);
        Cell(Rec, Observer, 'r5-partial', 5, 2);
        Cell(Rec, Observer, 'r5-full', 5, 3);
        Observer.Expect('r5-empty.old', '');
        Observer.Expect('r5-empty.eos', 'Yes');
        Observer.Expect('r5-empty.fresh', 'hello');
        Observer.Expect('r5-empty.len', '5');
        Observer.Expect('r5-unread.old', 'abcdef');
        Observer.Expect('r5-unread.eos', 'Yes');
        Observer.Expect('r5-unread.fresh', 'hello');
        Observer.Expect('r5-unread.len', '5');
        Observer.Expect('r5-partial.partial', 'ab');
        Observer.Expect('r5-partial.old', 'cdef');
        Observer.Expect('r5-partial.eos', 'Yes');
        Observer.Expect('r5-partial.fresh', 'hello');
        Observer.Expect('r5-partial.len', '5');
        Observer.Expect('r5-full.full', 'abcdef');
        Observer.Expect('r5-full.old', '');
        Observer.Expect('r5-full.eos', 'Yes');
        Observer.Expect('r5-full.fresh', 'hello');
        Observer.Expect('r5-full.len', '5');
        Observer.Verify();
    end;

    [Test]
    procedure ReaderBeforeWrite_OtherVariableModifyThenCalcFields()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT IB Rec";
        TRec: Record "LT IB Rec" temporary;
    begin
        Cell(Rec, Observer, 'r6-empty', 6, 0);
        Cell(Rec, Observer, 'r6-unread', 6, 1);
        Cell(Rec, Observer, 'r6-partial', 6, 2);
        Cell(Rec, Observer, 'r6-full', 6, 3);
        Observer.Expect('r6-empty.old', 'hello');
        Observer.Expect('r6-empty.eos', 'Yes');
        Observer.Expect('r6-empty.fresh', 'hello');
        Observer.Expect('r6-empty.len', '5');
        Observer.Expect('r6-unread.old', 'hello');
        Observer.Expect('r6-unread.eos', 'Yes');
        Observer.Expect('r6-unread.fresh', 'hello');
        Observer.Expect('r6-unread.len', '5');
        Observer.Expect('r6-partial.partial', 'ab');
        Observer.Expect('r6-partial.old', 'llo');
        Observer.Expect('r6-partial.eos', 'Yes');
        Observer.Expect('r6-partial.fresh', 'hello');
        Observer.Expect('r6-partial.len', '5');
        Observer.Expect('r6-full.full', 'abcdef');
        Observer.Expect('r6-full.eos', 'Yes');
        Observer.Expect('r6-full.fresh', 'hello');
        Observer.Expect('r6-full.len', '5');
        Observer.Verify();
    end;

    [Test]
    procedure ReaderBeforeWrite_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT IB Rec";
        TRec: Record "LT IB Rec" temporary;
    begin
        Cell(Rec, Observer, 'r7-empty', 7, 0);
        Cell(Rec, Observer, 'r7-unread', 7, 1);
        Cell(Rec, Observer, 'r7-partial', 7, 2);
        Cell(Rec, Observer, 'r7-full', 7, 3);
        Observer.Expect('r7-empty.old', '');
        Observer.Expect('r7-empty.eos', 'Yes');
        Observer.Expect('r7-empty.fresh', 'hello');
        Observer.Expect('r7-empty.len', '5');
        Observer.Expect('r7-unread.old', 'abcdef');
        Observer.Expect('r7-unread.eos', 'Yes');
        Observer.Expect('r7-unread.fresh', 'hello');
        Observer.Expect('r7-unread.len', '5');
        Observer.Expect('r7-partial.partial', 'ab');
        Observer.Expect('r7-partial.old', 'cdef');
        Observer.Expect('r7-partial.eos', 'Yes');
        Observer.Expect('r7-partial.fresh', 'hello');
        Observer.Expect('r7-partial.len', '5');
        Observer.Expect('r7-full.full', 'abcdef');
        Observer.Expect('r7-full.old', '');
        Observer.Expect('r7-full.eos', 'Yes');
        Observer.Expect('r7-full.fresh', 'hello');
        Observer.Expect('r7-full.len', '5');
        Observer.Verify();
    end;

    [Test]
    procedure ReaderBeforeWrite_InitThenNewOutStream()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT IB Rec";
        TRec: Record "LT IB Rec" temporary;
    begin
        Cell(Rec, Observer, 'r8-empty', 8, 0);
        Cell(Rec, Observer, 'r8-unread', 8, 1);
        Cell(Rec, Observer, 'r8-partial', 8, 2);
        Cell(Rec, Observer, 'r8-full', 8, 3);
        Observer.Expect('r8-empty.old', '');
        Observer.Expect('r8-empty.eos', 'Yes');
        Observer.Expect('r8-empty.fresh', 'hello');
        Observer.Expect('r8-empty.len', '5');
        Observer.Expect('r8-unread.old', 'abcdef');
        Observer.Expect('r8-unread.eos', 'Yes');
        Observer.Expect('r8-unread.fresh', 'hello');
        Observer.Expect('r8-unread.len', '5');
        Observer.Expect('r8-partial.partial', 'ab');
        Observer.Expect('r8-partial.old', 'cdef');
        Observer.Expect('r8-partial.eos', 'Yes');
        Observer.Expect('r8-partial.fresh', 'hello');
        Observer.Expect('r8-partial.len', '5');
        Observer.Expect('r8-full.full', 'abcdef');
        Observer.Expect('r8-full.old', '');
        Observer.Expect('r8-full.eos', 'Yes');
        Observer.Expect('r8-full.fresh', 'hello');
        Observer.Expect('r8-full.len', '5');
        Observer.Verify();
    end;

    [Test]
    procedure ReaderBeforeWrite_TemporaryRecord_AssignBlob()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT IB Rec";
        TRec: Record "LT IB Rec" temporary;
    begin
        Cell(TRec, Observer, 'r1-empty', 1, 0);
        Cell(TRec, Observer, 'r1-unread', 1, 1);
        Cell(TRec, Observer, 'r1-partial', 1, 2);
        Cell(TRec, Observer, 'r1-full', 1, 3);
        Observer.Expect('r1-empty.old', 'hello');
        Observer.Expect('r1-empty.eos', 'Yes');
        Observer.Expect('r1-empty.fresh', 'hello');
        Observer.Expect('r1-empty.len', '5');
        Observer.Expect('r1-unread.old', 'hello');
        Observer.Expect('r1-unread.eos', 'Yes');
        Observer.Expect('r1-unread.fresh', 'hello');
        Observer.Expect('r1-unread.len', '5');
        Observer.Expect('r1-partial.partial', 'ab');
        Observer.Expect('r1-partial.old', 'llo');
        Observer.Expect('r1-partial.eos', 'Yes');
        Observer.Expect('r1-partial.fresh', 'hello');
        Observer.Expect('r1-partial.len', '5');
        Observer.Expect('r1-full.full', 'abcdef');
        Observer.Expect('r1-full.eos', 'Yes');
        Observer.Expect('r1-full.fresh', 'hello');
        Observer.Expect('r1-full.len', '5');
        Observer.Verify();
    end;

    [Test]
    procedure ReaderBeforeWrite_TemporaryRecord_NewOutStream()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT IB Rec";
        TRec: Record "LT IB Rec" temporary;
    begin
        Cell(TRec, Observer, 'r2-empty', 2, 0);
        Cell(TRec, Observer, 'r2-unread', 2, 1);
        Cell(TRec, Observer, 'r2-partial', 2, 2);
        Cell(TRec, Observer, 'r2-full', 2, 3);
        Observer.Expect('r2-empty.old', 'hello');
        Observer.Expect('r2-empty.eos', 'Yes');
        Observer.Expect('r2-empty.fresh', 'hello');
        Observer.Expect('r2-empty.len', '5');
        Observer.Expect('r2-unread.old', 'hellof');
        Observer.Expect('r2-unread.eos', 'Yes');
        Observer.Expect('r2-unread.fresh', 'hellof');
        Observer.Expect('r2-unread.len', '6');
        Observer.Expect('r2-partial.partial', 'ab');
        Observer.Expect('r2-partial.old', 'llof');
        Observer.Expect('r2-partial.eos', 'Yes');
        Observer.Expect('r2-partial.fresh', 'hellof');
        Observer.Expect('r2-partial.len', '6');
        Observer.Expect('r2-full.full', 'abcdef');
        Observer.Expect('r2-full.old', '');
        Observer.Expect('r2-full.eos', 'Yes');
        Observer.Expect('r2-full.fresh', 'hellof');
        Observer.Expect('r2-full.len', '6');
        Observer.Verify();
    end;

    [Test]
    procedure ReaderBeforeWrite_TemporaryRecord_OutStreamBeforeReader()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT IB Rec";
        TRec: Record "LT IB Rec" temporary;
    begin
        Cell(TRec, Observer, 'r3-empty', 3, 0);
        Cell(TRec, Observer, 'r3-unread', 3, 1);
        Cell(TRec, Observer, 'r3-partial', 3, 2);
        Cell(TRec, Observer, 'r3-full', 3, 3);
        Observer.Expect('r3-empty.old', '');
        Observer.Expect('r3-empty.eos', 'Yes');
        Observer.Expect('r3-empty.fresh', '');
        Observer.Expect('r3-empty.len', '0');
        Observer.Expect('r3-unread.old', 'abcdef');
        Observer.Expect('r3-unread.eos', 'Yes');
        Observer.Expect('r3-unread.fresh', 'abcdef');
        Observer.Expect('r3-unread.len', '6');
        Observer.Expect('r3-partial.partial', 'ab');
        Observer.Expect('r3-partial.old', 'cdef');
        Observer.Expect('r3-partial.eos', 'Yes');
        Observer.Expect('r3-partial.fresh', 'abcdef');
        Observer.Expect('r3-partial.len', '6');
        Observer.Expect('r3-full.full', 'abcdef');
        Observer.Expect('r3-full.old', '');
        Observer.Expect('r3-full.eos', 'Yes');
        Observer.Expect('r3-full.fresh', 'abcdef');
        Observer.Expect('r3-full.len', '6');
        Observer.Verify();
    end;
}
