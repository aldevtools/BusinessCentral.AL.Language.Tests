// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/instream/instream-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); table 74826 "LT IB Rec" and codeunits 74827, 74828 of InStreamBeforeBlobWrite.al; own table 74079, xmlport 74080, codeunits 74081 to 74086; System Application codeunit "Temp Blob"
// Probe: second part of InStreamBeforeBlobWrite.al (runner issue 10529). That file measures what an InStream created before the blob content is
//        replaced reads afterwards. This file measures the neighbors of those cells:
//        1. a record held by two variables (by-value procedure parameter, record assignment, Copy, Copy with shared filters, temporary copy, var
//           parameter): the callee or the other variable assigns its Blob field; what the first variable's earlier reader, a new reader and the
//           Blob lengths show;
//        2. an OutStream created BEFORE the replacement (and the InStream), written AFTER it (assignment to a stored and a temporary record,
//           Temp Blob FromFieldRef, FromRecord, Clear): what the earlier reader, a new reader, the length and the stored row show;
//        3. the state of an earlier reader after the replacement (Length, Position, EOS, ReadText, Read, ResetPosition, Position := inside, at the
//           new end and past it) for readers that stand before, at and past the end of the new content (assignment, Temp Blob FromFieldRef,
//           CalcFields in place, Clear of the Temp Blob);
//        4. an earlier reader handed to a consumer after the replacement (XmlDocument.ReadFrom, Media.ImportStream, an XMLport import,
//           CopyStream, ReadText), with and without a call of EOS before the hand-over;
//        5. an InStream in a codeunit variable that survives between procedure calls and between tests.
//        Reading past the end of the new content returns bytes of freed memory: those cells are not asserted.
// Probe: written against a local BC service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 27, 28, 29

table 74079 "LT IB Media Rec"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Pic; Media) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

xmlport 74080 "LT IB Import"
{
    Direction = Import;
    Format = Xml;
    UseRequestPage = false;

    schema
    {
        textelement(r)
        {
            textelement(v) { }
        }
    }

    procedure GetV(): Text
    begin
        exit(v);
    end;
}

codeunit 74081 "LT IB Util"
{
    procedure Fill(var Rec: Record "LT IB Rec"; RowId: Integer; Txt: Text)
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
    procedure Clean(Value: Text): Text
    var
        I: Integer;
    begin
        for I := 1 to StrLen(Value) do
            if StrPos('abcdefghlo<>/rvnewXYZWQT', Value[I]) = 0 then
                exit('unspecified');
        exit(Value);
    end;

    procedure ObserveText(var Observer: Codeunit "Probe Observer"; Name: Text; Value: Text)
    begin
        if Clean(Value) <> 'unspecified' then
            Observer.Observe(Name, Value);
    end;

    [TryFunction]
    procedure SetPos(var S: InStream; P: Integer)
    begin
        S.Position := P;
    end;

    [TryFunction]
    procedure WriteTxt(var Out: OutStream; Txt: Text)
    begin
        Out.WriteText(Txt);
    end;

    procedure Err(var Observer: Codeunit "Probe Observer"; Name: Text; Ok: Boolean)
    begin
        Observer.Observe(Name + '.ok', Format(Ok));
        if not Ok then
            Observer.ObserveError(Name + '.err');
        ClearLastError();
    end;
}

codeunit 74082 "LT IB Holders"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure ByVal(R: Record "LT IB Rec"; Other: Record "LT IB Rec")
    begin
        R.Data := Other.Data;
    end;

    local procedure ByVar(var R: Record "LT IB Rec"; Other: Record "LT IB Rec")
    begin
        R.Data := Other.Data;
    end;

    // Route: 1 by-value parameter, 2 var parameter, 3 Copy := Rec (assignment), 4 Copy.Copy(Rec), 5 temporary pair: TSrc := Rec, TDup.Copy(TSrc, true) (the reader and the new reader are on TSrc),
    // 6 temporary copy assigned from Rec, 7 temporary copy made with Copy, 8 by-value parameter, caller's field loaded again with CalcFields afterwards.
    // K: characters the earlier reader reads before the call (0 = unread).
    local procedure Cell(var Observer: Codeunit "Probe Observer"; Name: Text; Route: Integer; K: Integer)
    var
        Util: Codeunit "LT IB Util";
        Rec: Record "LT IB Rec";
        Other: Record "LT IB Rec";
        Dup: Record "LT IB Rec";
        TDup: Record "LT IB Rec" temporary;
        TSrc: Record "LT IB Rec" temporary;
        InS: InStream;
        Fresh: InStream;
        DupS: InStream;
        P: Text;
        T: Text;
    begin
        Rec.DeleteAll();
        Util.Fill(Rec, 1, 'abcdef');
        Util.Fill(Other, 2, 'hello');
        Other.CalcFields(Data);
        Rec.CalcFields(Data);
        if Route = 5 then begin
            TSrc := Rec;
            TSrc.Data.CreateInStream(InS);
        end else
            Rec.Data.CreateInStream(InS);
        if K > 0 then begin
            InS.ReadText(P, K);
            Observer.Observe(Name + '.partial', P);
        end;
        case Route of
            1:
                ByVal(Rec, Other);
            2:
                ByVar(Rec, Other);
            3:
                begin
                    Dup := Rec;
                    Dup.Data := Other.Data;
                end;
            4:
                begin
                    Dup.Copy(Rec);
                    Dup.Data := Other.Data;
                end;
            5:
                begin
                    TDup.Copy(TSrc, true);
                    TDup.Data := Other.Data;
                end;
            6:
                begin
                    TDup := Rec;
                    TDup.Data := Other.Data;
                end;
            7:
                begin
                    TDup.Copy(Rec);
                    TDup.Data := Other.Data;
                end;
            8:
                begin
                    ByVal(Rec, Other);
                    Rec.CalcFields(Data);
                end;
        end;
        T := 'unset';
        InS.ReadText(T);
        Util.ObserveText(Observer, Name + '.old', T);
        Observer.Observe(Name + '.eos', Format(InS.EOS));
        if Route = 5 then begin
            TSrc.Data.CreateInStream(Fresh);
            T := 'unset';
            Fresh.ReadText(T);
            Observer.Observe(Name + '.fresh', T);
            Observer.Observe(Name + '.len', Format(TSrc.Data.Length()));
        end else begin
            Rec.Data.CreateInStream(Fresh);
            T := 'unset';
            Fresh.ReadText(T);
            Observer.Observe(Name + '.fresh', T);
            Observer.Observe(Name + '.len', Format(Rec.Data.Length()));
        end;
        if Route in [3, 4] then begin
            Dup.Data.CreateInStream(DupS);
            T := 'unset';
            DupS.ReadText(T);
            Observer.Observe(Name + '.dup', T);
            Observer.Observe(Name + '.duplen', Format(Dup.Data.Length()));
        end;
        if Route in [5, 6, 7] then begin
            TDup.Data.CreateInStream(DupS);
            T := 'unset';
            DupS.ReadText(T);
            Observer.Observe(Name + '.dup', T);
            Observer.Observe(Name + '.duplen', Format(TDup.Data.Length()));
        end;
    end;

    [Test]
    procedure Holder_ByValueParameter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'u', 1, 0);
        Cell(Observer, 'p', 1, 2);
        Observer.Expect('u.old', 'abcdef');
        Observer.Expect('u.eos', 'Yes');
        Observer.Expect('u.fresh', 'abcdef');
        Observer.Expect('u.len', '6');
        Observer.Expect('p.partial', 'ab');
        Observer.Expect('p.old', 'cdef');
        Observer.Expect('p.eos', 'Yes');
        Observer.Expect('p.fresh', 'abcdef');
        Observer.Expect('p.len', '6');
        Observer.Verify();
    end;

    [Test]
    procedure Holder_VarParameter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'u', 2, 0);
        Cell(Observer, 'p', 2, 2);
        Observer.Expect('u.old', 'hello');
        Observer.Expect('u.eos', 'Yes');
        Observer.Expect('u.fresh', 'hello');
        Observer.Expect('u.len', '5');
        Observer.Expect('p.partial', 'ab');
        Observer.Expect('p.old', 'llo');
        Observer.Expect('p.eos', 'Yes');
        Observer.Expect('p.fresh', 'hello');
        Observer.Expect('p.len', '5');
        Observer.Verify();
    end;

    [Test]
    procedure Holder_RecordAssignment()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'u', 3, 0);
        Cell(Observer, 'p', 3, 2);
        Observer.Expect('u.old', 'abcdef');
        Observer.Expect('u.eos', 'Yes');
        Observer.Expect('u.fresh', 'abcdef');
        Observer.Expect('u.len', '6');
        Observer.Expect('u.dup', 'hello');
        Observer.Expect('u.duplen', '5');
        Observer.Expect('p.partial', 'ab');
        Observer.Expect('p.old', 'cdef');
        Observer.Expect('p.eos', 'Yes');
        Observer.Expect('p.fresh', 'abcdef');
        Observer.Expect('p.len', '6');
        Observer.Expect('p.dup', 'hello');
        Observer.Expect('p.duplen', '5');
        Observer.Verify();
    end;

    [Test]
    procedure Holder_Copy()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'u', 4, 0);
        Cell(Observer, 'p', 4, 2);
        Observer.Expect('u.old', 'abcdef');
        Observer.Expect('u.eos', 'Yes');
        Observer.Expect('u.fresh', 'abcdef');
        Observer.Expect('u.len', '6');
        Observer.Expect('u.dup', 'hello');
        Observer.Expect('u.duplen', '5');
        Observer.Expect('p.partial', 'ab');
        Observer.Expect('p.old', 'cdef');
        Observer.Expect('p.eos', 'Yes');
        Observer.Expect('p.fresh', 'abcdef');
        Observer.Expect('p.len', '6');
        Observer.Expect('p.dup', 'hello');
        Observer.Expect('p.duplen', '5');
        Observer.Verify();
    end;

    [Test]
    procedure Holder_CopyShareFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'u', 5, 0);
        Cell(Observer, 'p', 5, 2);
        Observer.Expect('u.old', 'abcdef');
        Observer.Expect('u.eos', 'Yes');
        Observer.Expect('u.fresh', 'abcdef');
        Observer.Expect('u.len', '6');
        Observer.Expect('u.dup', 'hello');
        Observer.Expect('u.duplen', '5');
        Observer.Expect('p.partial', 'ab');
        Observer.Expect('p.old', 'cdef');
        Observer.Expect('p.eos', 'Yes');
        Observer.Expect('p.fresh', 'abcdef');
        Observer.Expect('p.len', '6');
        Observer.Expect('p.dup', 'hello');
        Observer.Expect('p.duplen', '5');
        Observer.Verify();
    end;

    [Test]
    procedure Holder_TemporaryAssignment()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'u', 6, 0);
        Cell(Observer, 'p', 6, 2);
        Observer.Expect('u.old', 'abcdef');
        Observer.Expect('u.eos', 'Yes');
        Observer.Expect('u.fresh', 'abcdef');
        Observer.Expect('u.len', '6');
        Observer.Expect('u.dup', 'hello');
        Observer.Expect('u.duplen', '5');
        Observer.Expect('p.partial', 'ab');
        Observer.Expect('p.old', 'cdef');
        Observer.Expect('p.eos', 'Yes');
        Observer.Expect('p.fresh', 'abcdef');
        Observer.Expect('p.len', '6');
        Observer.Expect('p.dup', 'hello');
        Observer.Expect('p.duplen', '5');
        Observer.Verify();
    end;

    [Test]
    procedure Holder_TemporaryCopy()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'u', 7, 0);
        Cell(Observer, 'p', 7, 2);
        Observer.Expect('u.old', 'abcdef');
        Observer.Expect('u.eos', 'Yes');
        Observer.Expect('u.fresh', 'abcdef');
        Observer.Expect('u.len', '6');
        Observer.Expect('u.dup', 'hello');
        Observer.Expect('u.duplen', '5');
        Observer.Expect('p.partial', 'ab');
        Observer.Expect('p.old', 'cdef');
        Observer.Expect('p.eos', 'Yes');
        Observer.Expect('p.fresh', 'abcdef');
        Observer.Expect('p.len', '6');
        Observer.Expect('p.dup', 'hello');
        Observer.Expect('p.duplen', '5');
        Observer.Verify();
    end;

    [Test]
    procedure Holder_ByValueThenCalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'u', 8, 0);
        Cell(Observer, 'p', 8, 2);
        Observer.Expect('u.old', 'abcdef');
        Observer.Expect('u.eos', 'Yes');
        Observer.Expect('u.fresh', 'abcdef');
        Observer.Expect('u.len', '6');
        Observer.Expect('p.partial', 'ab');
        Observer.Expect('p.old', 'cdef');
        Observer.Expect('p.eos', 'Yes');
        Observer.Expect('p.fresh', 'abcdef');
        Observer.Expect('p.len', '6');
        Observer.Verify();
    end;
}

codeunit 74083 "LT IB OutBefore"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Route: 1 Rec.Data := Other.Data (Rec as passed), 2 Temp Blob.FromFieldRef (stored source), 3 Temp Blob.FromRecord, 4 Clear(Temp Blob) then a
    // new OutStream and write, 5 Temp Blob.FromRecordRef.
    // K: characters the earlier reader reads before the replacement. Wr: the text written through the OutStream created before the replacement.
    local procedure Cell(var Rec: Record "LT IB Rec"; var Observer: Codeunit "Probe Observer"; Name: Text; Route: Integer; K: Integer; Wr: Text)
    var
        Util: Codeunit "LT IB Util";
        TB: Codeunit "Temp Blob";
        Other: Record "LT IB Rec";
        RecRef: RecordRef;
        FldRef: FieldRef;
        Out: OutStream;
        Out2: OutStream;
        InS: InStream;
        Fresh: InStream;
        Stored: InStream;
        P: Text;
        T: Text;
        Ok: Boolean;
    begin
        Rec.DeleteAll();
        Other.DeleteAll();
        Util.Fill(Other, 2, 'hello');
        Other.CalcFields(Data);
        if Route = 1 then begin
            Util.Fill(Rec, 1, 'abcdef');
            Rec.CalcFields(Data);
            Rec.Data.CreateOutStream(Out);
            Rec.Data.CreateInStream(InS);
        end else begin
            TB.CreateOutStream(Out);
            Out.WriteText('abcdef');
            TB.CreateInStream(InS);
        end;
        if K > 0 then begin
            InS.ReadText(P, K);
            Observer.Observe(Name + '.partial', P);
        end;
        case Route of
            1:
                Rec.Data := Other.Data;
            2:
                begin
                    RecRef.GetTable(Other);
                    FldRef := RecRef.Field(2);
                    TB.FromFieldRef(FldRef);
                end;
            3:
                TB.FromRecord(Other, Other.FieldNo(Data));
            4:
                begin
                    Clear(TB);
                    TB.CreateOutStream(Out2);
                    Out2.WriteText('hello');
                end;
            5:
                begin
                    RecRef.GetTable(Other);
                    TB.FromRecordRef(RecRef, Other.FieldNo(Data));
                end;
        end;
        Ok := Util.WriteTxt(Out, Wr);
        Util.Err(Observer, Name + '.write', Ok);
        if Route <> 4 then begin
            T := 'unset';
            InS.ReadText(T);
            Util.ObserveText(Observer, Name + '.old', T);
            Observer.Observe(Name + '.eos', Format(InS.EOS));
        end;
        if Route = 1 then begin
            Rec.Data.CreateInStream(Fresh);
            T := 'unset';
            Fresh.ReadText(T);
            Util.ObserveText(Observer, Name + '.fresh', T);
            Observer.Observe(Name + '.len', Format(Rec.Data.Length()));
            Rec.Modify();
            Rec.Get(1);
            Rec.CalcFields(Data);
            Rec.Data.CreateInStream(Stored);
            T := 'unset';
            Stored.ReadText(T);
            Util.ObserveText(Observer, Name + '.stored', T);
        end else begin
            TB.CreateInStream(Fresh);
            T := 'unset';
            Fresh.ReadText(T);
            Util.ObserveText(Observer, Name + '.fresh', T);
            Observer.Observe(Name + '.len', Format(TB.Length()));
        end;
    end;

    [Test]
    procedure OutBefore_AssignStored()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT IB Rec";
    begin
        Cell(Rec, Observer, 'u-short', 1, 0, 'XY');
        Cell(Rec, Observer, 'u-long', 1, 0, 'XYZWQTXYZ');
        Cell(Rec, Observer, 'p-short', 1, 2, 'XY');
        Cell(Rec, Observer, 'p-long', 1, 2, 'XYZWQTXYZ');
        Observer.Expect('u-short.write.ok', 'Yes');
        Observer.Expect('u-short.old', 'XYllo');
        Observer.Expect('u-short.eos', 'Yes');
        Observer.Expect('u-short.fresh', 'XYllo');
        Observer.Expect('u-short.len', '5');
        Observer.Expect('u-short.stored', 'XYllo');
        Observer.Expect('u-long.write.ok', 'Yes');
        Observer.Expect('u-long.old', 'XYZWQTXYZ');
        Observer.Expect('u-long.eos', 'Yes');
        Observer.Expect('u-long.fresh', 'XYZWQTXYZ');
        Observer.Expect('u-long.len', '9');
        Observer.Expect('u-long.stored', 'XYZWQTXYZ');
        Observer.Expect('p-short.partial', 'ab');
        Observer.Expect('p-short.write.ok', 'Yes');
        Observer.Expect('p-short.old', 'llo');
        Observer.Expect('p-short.eos', 'Yes');
        Observer.Expect('p-short.fresh', 'XYllo');
        Observer.Expect('p-short.len', '5');
        Observer.Expect('p-short.stored', 'XYllo');
        Observer.Expect('p-long.partial', 'ab');
        Observer.Expect('p-long.write.ok', 'Yes');
        Observer.Expect('p-long.old', 'ZWQTXYZ');
        Observer.Expect('p-long.eos', 'Yes');
        Observer.Expect('p-long.fresh', 'XYZWQTXYZ');
        Observer.Expect('p-long.len', '9');
        Observer.Expect('p-long.stored', 'XYZWQTXYZ');
        Observer.Verify();
    end;

    [Test]
    procedure OutBefore_FromFieldRef()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT IB Rec";
    begin
        Cell(Rec, Observer, 'u-short', 2, 0, 'XY');
        Cell(Rec, Observer, 'u-long', 2, 0, 'XYZWQTXYZ');
        Cell(Rec, Observer, 'p-short', 2, 2, 'XY');
        Cell(Rec, Observer, 'p-long', 2, 2, 'XYZWQTXYZ');
        Observer.Expect('u-short.write.ok', 'Yes');
        Observer.Expect('u-short.old', 'hellofXY');
        Observer.Expect('u-short.eos', 'Yes');
        Observer.Expect('u-short.fresh', 'hellofXY');
        Observer.Expect('u-short.len', '8');
        Observer.Expect('u-long.write.ok', 'Yes');
        Observer.Expect('u-long.old', 'hellofXYZWQTXYZ');
        Observer.Expect('u-long.eos', 'Yes');
        Observer.Expect('u-long.fresh', 'hellofXYZWQTXYZ');
        Observer.Expect('u-long.len', '15');
        Observer.Expect('p-short.partial', 'ab');
        Observer.Expect('p-short.write.ok', 'Yes');
        Observer.Expect('p-short.old', 'llofXY');
        Observer.Expect('p-short.eos', 'Yes');
        Observer.Expect('p-short.fresh', 'hellofXY');
        Observer.Expect('p-short.len', '8');
        Observer.Expect('p-long.partial', 'ab');
        Observer.Expect('p-long.write.ok', 'Yes');
        Observer.Expect('p-long.old', 'llofXYZWQTXYZ');
        Observer.Expect('p-long.eos', 'Yes');
        Observer.Expect('p-long.fresh', 'hellofXYZWQTXYZ');
        Observer.Expect('p-long.len', '15');
        Observer.Verify();
    end;

    [Test]
    procedure OutBefore_FromRecord()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT IB Rec";
    begin
        Cell(Rec, Observer, 'u-short', 3, 0, 'XY');
        Cell(Rec, Observer, 'u-long', 3, 0, 'XYZWQTXYZ');
        Cell(Rec, Observer, 'p-short', 3, 2, 'XY');
        Cell(Rec, Observer, 'p-long', 3, 2, 'XYZWQTXYZ');
        Observer.Expect('u-short.write.ok', 'Yes');
        Observer.Expect('u-short.old', 'hellofXY');
        Observer.Expect('u-short.eos', 'Yes');
        Observer.Expect('u-short.fresh', 'hellofXY');
        Observer.Expect('u-short.len', '8');
        Observer.Expect('u-long.write.ok', 'Yes');
        Observer.Expect('u-long.old', 'hellofXYZWQTXYZ');
        Observer.Expect('u-long.eos', 'Yes');
        Observer.Expect('u-long.fresh', 'hellofXYZWQTXYZ');
        Observer.Expect('u-long.len', '15');
        Observer.Expect('p-short.partial', 'ab');
        Observer.Expect('p-short.write.ok', 'Yes');
        Observer.Expect('p-short.old', 'llofXY');
        Observer.Expect('p-short.eos', 'Yes');
        Observer.Expect('p-short.fresh', 'hellofXY');
        Observer.Expect('p-short.len', '8');
        Observer.Expect('p-long.partial', 'ab');
        Observer.Expect('p-long.write.ok', 'Yes');
        Observer.Expect('p-long.old', 'llofXYZWQTXYZ');
        Observer.Expect('p-long.eos', 'Yes');
        Observer.Expect('p-long.fresh', 'hellofXYZWQTXYZ');
        Observer.Expect('p-long.len', '15');
        Observer.Verify();
    end;

    [Test]
    procedure OutBefore_ClearThenNewOutStream()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT IB Rec";
    begin
        Cell(Rec, Observer, 'u-short', 4, 0, 'XY');
        Cell(Rec, Observer, 'u-long', 4, 0, 'XYZWQTXYZ');
        Cell(Rec, Observer, 'p-short', 4, 2, 'XY');
        Cell(Rec, Observer, 'p-long', 4, 2, 'XYZWQTXYZ');
        Observer.Expect('u-short.write.ok', 'Yes');
        Observer.Expect('u-short.fresh', 'hello');
        Observer.Expect('u-short.len', '5');
        Observer.Expect('u-long.write.ok', 'Yes');
        Observer.Expect('u-long.fresh', 'hello');
        Observer.Expect('u-long.len', '5');
        Observer.Expect('p-short.partial', 'ab');
        Observer.Expect('p-short.write.ok', 'Yes');
        Observer.Expect('p-short.fresh', 'hello');
        Observer.Expect('p-short.len', '5');
        Observer.Expect('p-long.partial', 'ab');
        Observer.Expect('p-long.write.ok', 'Yes');
        Observer.Expect('p-long.fresh', 'hello');
        Observer.Expect('p-long.len', '5');
        Observer.Verify();
    end;

    [Test]
    procedure OutBefore_FromRecordRef()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT IB Rec";
    begin
        Cell(Rec, Observer, 'u-short', 5, 0, 'XY');
        Cell(Rec, Observer, 'u-long', 5, 0, 'XYZWQTXYZ');
        Cell(Rec, Observer, 'p-short', 5, 2, 'XY');
        Cell(Rec, Observer, 'p-long', 5, 2, 'XYZWQTXYZ');
        Observer.Expect('u-short.write.ok', 'Yes');
        Observer.Expect('u-short.old', 'hellofXY');
        Observer.Expect('u-short.eos', 'Yes');
        Observer.Expect('u-short.fresh', 'hellofXY');
        Observer.Expect('u-short.len', '8');
        Observer.Expect('u-long.write.ok', 'Yes');
        Observer.Expect('u-long.old', 'hellofXYZWQTXYZ');
        Observer.Expect('u-long.eos', 'Yes');
        Observer.Expect('u-long.fresh', 'hellofXYZWQTXYZ');
        Observer.Expect('u-long.len', '15');
        Observer.Expect('p-short.partial', 'ab');
        Observer.Expect('p-short.write.ok', 'Yes');
        Observer.Expect('p-short.old', 'llofXY');
        Observer.Expect('p-short.eos', 'Yes');
        Observer.Expect('p-short.fresh', 'hellofXY');
        Observer.Expect('p-short.len', '8');
        Observer.Expect('p-long.partial', 'ab');
        Observer.Expect('p-long.write.ok', 'Yes');
        Observer.Expect('p-long.old', 'llofXYZWQTXYZ');
        Observer.Expect('p-long.eos', 'Yes');
        Observer.Expect('p-long.fresh', 'hellofXYZWQTXYZ');
        Observer.Expect('p-long.len', '15');
        Observer.Verify();
    end;

    [Test]
    procedure OutBefore_AssignTemporary()
    var
        Observer: Codeunit "Probe Observer";
        TRec: Record "LT IB Rec" temporary;
    begin
        Cell(TRec, Observer, 'u-short', 1, 0, 'XY');
        Cell(TRec, Observer, 'u-long', 1, 0, 'XYZWQTXYZ');
        Cell(TRec, Observer, 'p-short', 1, 2, 'XY');
        Cell(TRec, Observer, 'p-long', 1, 2, 'XYZWQTXYZ');
        Observer.Expect('u-short.write.ok', 'Yes');
        Observer.Expect('u-short.old', 'XYllo');
        Observer.Expect('u-short.eos', 'Yes');
        Observer.Expect('u-short.fresh', 'XYllo');
        Observer.Expect('u-short.len', '5');
        Observer.Expect('u-short.stored', 'XYllo');
        Observer.Expect('u-long.write.ok', 'Yes');
        Observer.Expect('u-long.old', 'XYZWQTXYZ');
        Observer.Expect('u-long.eos', 'Yes');
        Observer.Expect('u-long.fresh', 'XYZWQTXYZ');
        Observer.Expect('u-long.len', '9');
        Observer.Expect('u-long.stored', 'XYZWQTXYZ');
        Observer.Expect('p-short.partial', 'ab');
        Observer.Expect('p-short.write.ok', 'Yes');
        Observer.Expect('p-short.old', 'llo');
        Observer.Expect('p-short.eos', 'Yes');
        Observer.Expect('p-short.fresh', 'XYllo');
        Observer.Expect('p-short.len', '5');
        Observer.Expect('p-short.stored', 'XYllo');
        Observer.Expect('p-long.partial', 'ab');
        Observer.Expect('p-long.write.ok', 'Yes');
        Observer.Expect('p-long.old', 'ZWQTXYZ');
        Observer.Expect('p-long.eos', 'Yes');
        Observer.Expect('p-long.fresh', 'XYZWQTXYZ');
        Observer.Expect('p-long.len', '9');
        Observer.Expect('p-long.stored', 'XYZWQTXYZ');
        Observer.Verify();
    end;
}

codeunit 74084 "LT IB States"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Route: 1 Rec.Data := Other.Data, 2 Temp Blob.FromFieldRef (stored source), 3 other variable modifies the row, Rec.CalcFields in place,
    // 4 Clear(Temp Blob) then a new OutStream and write. The new content is 'hello' (5 characters).
    // Old: the content before the replacement. K: characters the earlier reader reads before it.
    // Op: 1 Length, Position, EOS without a read; 2 ReadText, then EOS and Position; 3 Read(Text) result and text; 4 ResetPosition then ReadText;
    // 5 Position := 2 then ReadText; 6 Position := 5 (the new length) then EOS and ReadText; 7 Position := 6 (past the new end);
    // 8 Position := 8; 9 Position := 0 then ReadText.
    local procedure Cell(var Observer: Codeunit "Probe Observer"; Name: Text; Route: Integer; Op: Integer; Old: Text; K: Integer)
    var
        Util: Codeunit "LT IB Util";
        TB: Codeunit "Temp Blob";
        Rec: Record "LT IB Rec";
        Rec2: Record "LT IB Rec";
        Other: Record "LT IB Rec";
        RecRef: RecordRef;
        FldRef: FieldRef;
        Out: OutStream;
        S: InStream;
        P: Text;
        T: Text;
        N: Integer;
        Ok: Boolean;
        Past: Boolean;
    begin
        Rec.DeleteAll();
        Util.Fill(Other, 2, 'hello');
        Other.CalcFields(Data);
        if Route in [1, 3] then begin
            Util.Fill(Rec, 1, Old);
            Rec.CalcFields(Data);
            Rec.Data.CreateInStream(S);
        end else begin
            TB.CreateOutStream(Out);
            Out.WriteText(Old);
            TB.CreateInStream(S);
        end;
        if K > 0 then
            S.ReadText(P, K);
        case Route of
            1:
                Rec.Data := Other.Data;
            2:
                begin
                    RecRef.GetTable(Other);
                    FldRef := RecRef.Field(2);
                    TB.FromFieldRef(FldRef);
                end;
            3:
                begin
                    Rec2.Get(1);
                    Rec2.Data.CreateOutStream(Out);
                    Out.WriteText('hello');
                    Rec2.Modify();
                    Rec.CalcFields(Data);
                end;
            4:
                begin
                    Clear(TB);
                    TB.CreateOutStream(Out);
                    Out.WriteText('hello');
                end;
        end;
        Past := S.Position() > 6;
        case Op of
            1:
                begin
                    Observer.Observe(Name + '.length', Format(S.Length()));
                    Observer.Observe(Name + '.position', Format(S.Position()));
                    Observer.Observe(Name + '.eos', Format(S.EOS));
                end;
            2:
                if not Past then begin
                    T := 'unset';
                    S.ReadText(T);
                    Observer.Observe(Name + '.text', T);
                    Observer.Observe(Name + '.eos', Format(S.EOS));
                    Observer.Observe(Name + '.position', Format(S.Position()));
                end;
            3:
                if not Past then begin
                    T := 'unset';
                    N := S.Read(T);
                    Observer.Observe(Name + '.text', T);
                    Observer.Observe(Name + '.count', Format(N));
                end;
            4:
                begin
                    S.ResetPosition();
                    Observer.Observe(Name + '.position', Format(S.Position()));
                    T := 'unset';
                    S.ReadText(T);
                    Observer.Observe(Name + '.text', T);
                    Observer.Observe(Name + '.eos', Format(S.EOS));
                end;
            5:
                begin
                    Ok := Util.SetPos(S, 2);
                    Util.Err(Observer, Name + '.set', Ok);
                    Observer.Observe(Name + '.position', Format(S.Position()));
                    T := 'unset';
                    S.ReadText(T);
                    Observer.Observe(Name + '.text', T);
                end;
            6:
                begin
                    Ok := Util.SetPos(S, 5);
                    Util.Err(Observer, Name + '.set', Ok);
                    Observer.Observe(Name + '.position', Format(S.Position()));
                    Observer.Observe(Name + '.eos', Format(S.EOS));
                    T := 'unset';
                    S.ReadText(T);
                    Observer.Observe(Name + '.text', T);
                end;
            7:
                begin
                    Ok := Util.SetPos(S, 6);
                    Util.Err(Observer, Name + '.set', Ok);
                    Observer.Observe(Name + '.position', Format(S.Position()));
                    Observer.Observe(Name + '.eos', Format(S.EOS));
                end;
            8:
                begin
                    Ok := Util.SetPos(S, 8);
                    Util.Err(Observer, Name + '.set', Ok);
                    Observer.Observe(Name + '.position', Format(S.Position()));
                    Observer.Observe(Name + '.eos', Format(S.EOS));
                end;
            9:
                begin
                    Ok := Util.SetPos(S, 0);
                    Util.Err(Observer, Name + '.set', Ok);
                    Observer.Observe(Name + '.position', Format(S.Position()));
                    if not Past then begin
                        T := 'unset';
                        S.ReadText(T);
                        Observer.Observe(Name + '.text', T);
                    end;
                end;
        end;
    end;

    local procedure Shorter(var Observer: Codeunit "Probe Observer"; Route: Integer; Op: Integer)
    begin
        Cell(Observer, 'abcdef-0', Route, Op, 'abcdef', 0);
        Cell(Observer, 'abcdef-2', Route, Op, 'abcdef', 2);
        Cell(Observer, 'abcdef-6', Route, Op, 'abcdef', 6);
    end;

    local procedure Others(var Observer: Codeunit "Probe Observer"; Route: Integer; Op: Integer)
    begin
        Cell(Observer, 'ab-2', Route, Op, 'ab', 2);
        Cell(Observer, 'abcdefgh-5', Route, Op, 'abcdefgh', 5);
        Cell(Observer, 'abcdefgh-8', Route, Op, 'abcdefgh', 8);
    end;

    [Test]
    procedure State_Assign_LengthPositionEos_Abcdef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Shorter(Observer, 1, 1);
        Observer.Expect('abcdef-0.length', '5');
        Observer.Expect('abcdef-0.position', '1');
        Observer.Expect('abcdef-0.eos', 'No');
        Observer.Expect('abcdef-2.length', '5');
        Observer.Expect('abcdef-2.position', '3');
        Observer.Expect('abcdef-2.eos', 'No');
        Observer.Expect('abcdef-6.length', '5');
        Observer.Expect('abcdef-6.position', '7');
        Observer.Expect('abcdef-6.eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure State_Assign_LengthPositionEos_Others()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Others(Observer, 1, 1);
        Observer.Expect('ab-2.length', '5');
        Observer.Expect('ab-2.position', '3');
        Observer.Expect('ab-2.eos', 'No');
        Observer.Expect('abcdefgh-5.length', '5');
        Observer.Expect('abcdefgh-5.position', '6');
        Observer.Expect('abcdefgh-5.eos', 'Yes');
        Observer.Expect('abcdefgh-8.length', '5');
        Observer.Expect('abcdefgh-8.position', '9');
        Observer.Expect('abcdefgh-8.eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure State_Assign_ReadText_Abcdef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Shorter(Observer, 1, 2);
        Observer.Expect('abcdef-0.text', 'hello');
        Observer.Expect('abcdef-0.eos', 'Yes');
        Observer.Expect('abcdef-0.position', '6');
        Observer.Expect('abcdef-2.text', 'llo');
        Observer.Expect('abcdef-2.eos', 'Yes');
        Observer.Expect('abcdef-2.position', '6');
        Observer.Verify();
    end;

    [Test]
    procedure State_Assign_ReadText_Others()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Others(Observer, 1, 2);
        Observer.Expect('ab-2.text', 'llo');
        Observer.Expect('ab-2.eos', 'Yes');
        Observer.Expect('ab-2.position', '6');
        Observer.Expect('abcdefgh-5.text', '');
        Observer.Expect('abcdefgh-5.eos', 'Yes');
        Observer.Expect('abcdefgh-5.position', '6');
        Observer.Verify();
    end;

    [Test]
    procedure State_Assign_ReadFunction_Abcdef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Shorter(Observer, 1, 3);
        Observer.Expect('abcdef-0.text', 'hello');
        Observer.Expect('abcdef-0.count', '5');
        Observer.Expect('abcdef-2.text', 'llo');
        Observer.Expect('abcdef-2.count', '3');
        Observer.Verify();
    end;

    [Test]
    procedure State_Assign_ReadFunction_Others()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Others(Observer, 1, 3);
        Observer.Expect('ab-2.text', 'llo');
        Observer.Expect('ab-2.count', '3');
        Observer.Expect('abcdefgh-5.text', '');
        Observer.Expect('abcdefgh-5.count', '0');
        Observer.Verify();
    end;

    [Test]
    procedure State_Assign_ResetPosition_Abcdef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Shorter(Observer, 1, 4);
        Observer.Expect('abcdef-0.position', '1');
        Observer.Expect('abcdef-0.text', 'hello');
        Observer.Expect('abcdef-0.eos', 'Yes');
        Observer.Expect('abcdef-2.position', '1');
        Observer.Expect('abcdef-2.text', 'hello');
        Observer.Expect('abcdef-2.eos', 'Yes');
        Observer.Expect('abcdef-6.position', '1');
        Observer.Expect('abcdef-6.text', 'hello');
        Observer.Expect('abcdef-6.eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure State_Assign_ResetPosition_Others()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Others(Observer, 1, 4);
        Observer.Expect('ab-2.position', '1');
        Observer.Expect('ab-2.text', 'hello');
        Observer.Expect('ab-2.eos', 'Yes');
        Observer.Expect('abcdefgh-5.position', '1');
        Observer.Expect('abcdefgh-5.text', 'hello');
        Observer.Expect('abcdefgh-5.eos', 'Yes');
        Observer.Expect('abcdefgh-8.position', '1');
        Observer.Expect('abcdefgh-8.text', 'hello');
        Observer.Expect('abcdefgh-8.eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure State_Assign_PositionInside_Abcdef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Shorter(Observer, 1, 5);
        Observer.Expect('abcdef-0.set.ok', 'Yes');
        Observer.Expect('abcdef-0.position', '2');
        Observer.Expect('abcdef-0.text', 'ello');
        Observer.Expect('abcdef-2.set.ok', 'Yes');
        Observer.Expect('abcdef-2.position', '2');
        Observer.Expect('abcdef-2.text', 'ello');
        Observer.Expect('abcdef-6.set.ok', 'Yes');
        Observer.Expect('abcdef-6.position', '2');
        Observer.Expect('abcdef-6.text', 'ello');
        Observer.Verify();
    end;

    [Test]
    procedure State_Assign_PositionInside_Others()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Others(Observer, 1, 5);
        Observer.Expect('ab-2.set.ok', 'Yes');
        Observer.Expect('ab-2.position', '2');
        Observer.Expect('ab-2.text', 'ello');
        Observer.Expect('abcdefgh-5.set.ok', 'Yes');
        Observer.Expect('abcdefgh-5.position', '2');
        Observer.Expect('abcdefgh-5.text', 'ello');
        Observer.Expect('abcdefgh-8.set.ok', 'Yes');
        Observer.Expect('abcdefgh-8.position', '2');
        Observer.Expect('abcdefgh-8.text', 'ello');
        Observer.Verify();
    end;

    [Test]
    procedure State_Assign_PositionAtNewLength_Abcdef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Shorter(Observer, 1, 6);
        Observer.Expect('abcdef-0.set.ok', 'Yes');
        Observer.Expect('abcdef-0.position', '5');
        Observer.Expect('abcdef-0.eos', 'No');
        Observer.Expect('abcdef-0.text', 'o');
        Observer.Expect('abcdef-2.set.ok', 'Yes');
        Observer.Expect('abcdef-2.position', '5');
        Observer.Expect('abcdef-2.eos', 'No');
        Observer.Expect('abcdef-2.text', 'o');
        Observer.Expect('abcdef-6.set.ok', 'Yes');
        Observer.Expect('abcdef-6.position', '5');
        Observer.Expect('abcdef-6.eos', 'No');
        Observer.Expect('abcdef-6.text', 'o');
        Observer.Verify();
    end;

    [Test]
    procedure State_Assign_PositionAtNewLength_Others()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Others(Observer, 1, 6);
        Observer.Expect('ab-2.set.ok', 'Yes');
        Observer.Expect('ab-2.position', '5');
        Observer.Expect('ab-2.eos', 'No');
        Observer.Expect('ab-2.text', 'o');
        Observer.Expect('abcdefgh-5.set.ok', 'Yes');
        Observer.Expect('abcdefgh-5.position', '5');
        Observer.Expect('abcdefgh-5.eos', 'No');
        Observer.Expect('abcdefgh-5.text', 'o');
        Observer.Expect('abcdefgh-8.set.ok', 'Yes');
        Observer.Expect('abcdefgh-8.position', '5');
        Observer.Expect('abcdefgh-8.eos', 'No');
        Observer.Expect('abcdefgh-8.text', 'o');
        Observer.Verify();
    end;

    [Test]
    procedure State_Assign_PositionPastEnd6_Abcdef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Shorter(Observer, 1, 7);
        Observer.Expect('abcdef-0.set.ok', 'No');
        Observer.Expect('abcdef-0.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 6. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdef-0.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdef-0.position', '1');
        Observer.Expect('abcdef-0.eos', 'No');
        Observer.Expect('abcdef-2.set.ok', 'No');
        Observer.Expect('abcdef-2.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 6. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdef-2.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdef-2.position', '3');
        Observer.Expect('abcdef-2.eos', 'No');
        Observer.Expect('abcdef-6.set.ok', 'No');
        Observer.Expect('abcdef-6.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 6. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdef-6.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdef-6.position', '7');
        Observer.Expect('abcdef-6.eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure State_Assign_PositionPastEnd6_Others()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Others(Observer, 1, 7);
        Observer.Expect('ab-2.set.ok', 'No');
        Observer.Expect('ab-2.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 6. The permitted range is: from 1 to 5.');
        Observer.Expect('ab-2.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('ab-2.position', '3');
        Observer.Expect('ab-2.eos', 'No');
        Observer.Expect('abcdefgh-5.set.ok', 'No');
        Observer.Expect('abcdefgh-5.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 6. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdefgh-5.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdefgh-5.position', '6');
        Observer.Expect('abcdefgh-5.eos', 'Yes');
        Observer.Expect('abcdefgh-8.set.ok', 'No');
        Observer.Expect('abcdefgh-8.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 6. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdefgh-8.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdefgh-8.position', '9');
        Observer.Expect('abcdefgh-8.eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure State_Assign_PositionPastEnd8_Abcdef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Shorter(Observer, 1, 8);
        Observer.Expect('abcdef-0.set.ok', 'No');
        Observer.Expect('abcdef-0.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 8. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdef-0.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdef-0.position', '1');
        Observer.Expect('abcdef-0.eos', 'No');
        Observer.Expect('abcdef-2.set.ok', 'No');
        Observer.Expect('abcdef-2.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 8. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdef-2.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdef-2.position', '3');
        Observer.Expect('abcdef-2.eos', 'No');
        Observer.Expect('abcdef-6.set.ok', 'No');
        Observer.Expect('abcdef-6.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 8. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdef-6.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdef-6.position', '7');
        Observer.Expect('abcdef-6.eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure State_Assign_PositionPastEnd8_Others()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Others(Observer, 1, 8);
        Observer.Expect('ab-2.set.ok', 'No');
        Observer.Expect('ab-2.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 8. The permitted range is: from 1 to 5.');
        Observer.Expect('ab-2.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('ab-2.position', '3');
        Observer.Expect('ab-2.eos', 'No');
        Observer.Expect('abcdefgh-5.set.ok', 'No');
        Observer.Expect('abcdefgh-5.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 8. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdefgh-5.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdefgh-5.position', '6');
        Observer.Expect('abcdefgh-5.eos', 'Yes');
        Observer.Expect('abcdefgh-8.set.ok', 'No');
        Observer.Expect('abcdefgh-8.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 8. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdefgh-8.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdefgh-8.position', '9');
        Observer.Expect('abcdefgh-8.eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure State_Assign_PositionZero_Abcdef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Shorter(Observer, 1, 9);
        Observer.Expect('abcdef-0.set.ok', 'No');
        Observer.Expect('abcdef-0.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdef-0.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdef-0.position', '1');
        Observer.Expect('abcdef-0.text', 'hello');
        Observer.Expect('abcdef-2.set.ok', 'No');
        Observer.Expect('abcdef-2.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdef-2.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdef-2.position', '3');
        Observer.Expect('abcdef-2.text', 'llo');
        Observer.Expect('abcdef-6.set.ok', 'No');
        Observer.Expect('abcdef-6.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdef-6.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdef-6.position', '7');
        Observer.Verify();
    end;

    [Test]
    procedure State_Assign_PositionZero_Others()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Others(Observer, 1, 9);
        Observer.Expect('ab-2.set.ok', 'No');
        Observer.Expect('ab-2.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 5.');
        Observer.Expect('ab-2.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('ab-2.position', '3');
        Observer.Expect('ab-2.text', 'llo');
        Observer.Expect('abcdefgh-5.set.ok', 'No');
        Observer.Expect('abcdefgh-5.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdefgh-5.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdefgh-5.position', '6');
        Observer.Expect('abcdefgh-5.text', '');
        Observer.Expect('abcdefgh-8.set.ok', 'No');
        Observer.Expect('abcdefgh-8.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdefgh-8.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdefgh-8.position', '9');
        Observer.Verify();
    end;

    [Test]
    procedure State_FromFieldRef_LengthPositionEos_Abcdef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Shorter(Observer, 2, 1);
        Observer.Expect('abcdef-0.length', '5');
        Observer.Expect('abcdef-0.position', '1');
        Observer.Expect('abcdef-0.eos', 'No');
        Observer.Expect('abcdef-2.length', '5');
        Observer.Expect('abcdef-2.position', '3');
        Observer.Expect('abcdef-2.eos', 'No');
        Observer.Expect('abcdef-6.length', '5');
        Observer.Expect('abcdef-6.position', '7');
        Observer.Expect('abcdef-6.eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure State_FromFieldRef_LengthPositionEos_Others()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Others(Observer, 2, 1);
        Observer.Expect('ab-2.length', '5');
        Observer.Expect('ab-2.position', '3');
        Observer.Expect('ab-2.eos', 'No');
        Observer.Expect('abcdefgh-5.length', '5');
        Observer.Expect('abcdefgh-5.position', '6');
        Observer.Expect('abcdefgh-5.eos', 'Yes');
        Observer.Expect('abcdefgh-8.length', '5');
        Observer.Expect('abcdefgh-8.position', '9');
        Observer.Expect('abcdefgh-8.eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure State_FromFieldRef_ReadText_Abcdef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Shorter(Observer, 2, 2);
        Observer.Expect('abcdef-0.text', 'hello');
        Observer.Expect('abcdef-0.eos', 'Yes');
        Observer.Expect('abcdef-0.position', '6');
        Observer.Expect('abcdef-2.text', 'llo');
        Observer.Expect('abcdef-2.eos', 'Yes');
        Observer.Expect('abcdef-2.position', '6');
        Observer.Verify();
    end;

    [Test]
    procedure State_FromFieldRef_ReadText_Others()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Others(Observer, 2, 2);
        Observer.Expect('ab-2.text', 'llo');
        Observer.Expect('ab-2.eos', 'Yes');
        Observer.Expect('ab-2.position', '6');
        Observer.Expect('abcdefgh-5.text', '');
        Observer.Expect('abcdefgh-5.eos', 'Yes');
        Observer.Expect('abcdefgh-5.position', '6');
        Observer.Verify();
    end;

    [Test]
    procedure State_FromFieldRef_ReadFunction_Abcdef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Shorter(Observer, 2, 3);
        Observer.Expect('abcdef-0.text', 'hello');
        Observer.Expect('abcdef-0.count', '5');
        Observer.Expect('abcdef-2.text', 'llo');
        Observer.Expect('abcdef-2.count', '3');
        Observer.Verify();
    end;

    [Test]
    procedure State_FromFieldRef_ReadFunction_Others()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Others(Observer, 2, 3);
        Observer.Expect('ab-2.text', 'llo');
        Observer.Expect('ab-2.count', '3');
        Observer.Expect('abcdefgh-5.text', '');
        Observer.Expect('abcdefgh-5.count', '0');
        Observer.Verify();
    end;

    [Test]
    procedure State_FromFieldRef_ResetPosition_Abcdef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Shorter(Observer, 2, 4);
        Observer.Expect('abcdef-0.position', '1');
        Observer.Expect('abcdef-0.text', 'hello');
        Observer.Expect('abcdef-0.eos', 'Yes');
        Observer.Expect('abcdef-2.position', '1');
        Observer.Expect('abcdef-2.text', 'hello');
        Observer.Expect('abcdef-2.eos', 'Yes');
        Observer.Expect('abcdef-6.position', '1');
        Observer.Expect('abcdef-6.text', 'hello');
        Observer.Expect('abcdef-6.eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure State_FromFieldRef_ResetPosition_Others()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Others(Observer, 2, 4);
        Observer.Expect('ab-2.position', '1');
        Observer.Expect('ab-2.text', 'hello');
        Observer.Expect('ab-2.eos', 'Yes');
        Observer.Expect('abcdefgh-5.position', '1');
        Observer.Expect('abcdefgh-5.text', 'hello');
        Observer.Expect('abcdefgh-5.eos', 'Yes');
        Observer.Expect('abcdefgh-8.position', '1');
        Observer.Expect('abcdefgh-8.text', 'hello');
        Observer.Expect('abcdefgh-8.eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure State_FromFieldRef_PositionInside_Abcdef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Shorter(Observer, 2, 5);
        Observer.Expect('abcdef-0.set.ok', 'Yes');
        Observer.Expect('abcdef-0.position', '2');
        Observer.Expect('abcdef-0.text', 'ello');
        Observer.Expect('abcdef-2.set.ok', 'Yes');
        Observer.Expect('abcdef-2.position', '2');
        Observer.Expect('abcdef-2.text', 'ello');
        Observer.Expect('abcdef-6.set.ok', 'Yes');
        Observer.Expect('abcdef-6.position', '2');
        Observer.Expect('abcdef-6.text', 'ello');
        Observer.Verify();
    end;

    [Test]
    procedure State_FromFieldRef_PositionInside_Others()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Others(Observer, 2, 5);
        Observer.Expect('ab-2.set.ok', 'Yes');
        Observer.Expect('ab-2.position', '2');
        Observer.Expect('ab-2.text', 'ello');
        Observer.Expect('abcdefgh-5.set.ok', 'Yes');
        Observer.Expect('abcdefgh-5.position', '2');
        Observer.Expect('abcdefgh-5.text', 'ello');
        Observer.Expect('abcdefgh-8.set.ok', 'Yes');
        Observer.Expect('abcdefgh-8.position', '2');
        Observer.Expect('abcdefgh-8.text', 'ello');
        Observer.Verify();
    end;

    [Test]
    procedure State_FromFieldRef_PositionAtNewLength_Abcdef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Shorter(Observer, 2, 6);
        Observer.Expect('abcdef-0.set.ok', 'Yes');
        Observer.Expect('abcdef-0.position', '5');
        Observer.Expect('abcdef-0.eos', 'No');
        Observer.Expect('abcdef-0.text', 'o');
        Observer.Expect('abcdef-2.set.ok', 'Yes');
        Observer.Expect('abcdef-2.position', '5');
        Observer.Expect('abcdef-2.eos', 'No');
        Observer.Expect('abcdef-2.text', 'o');
        Observer.Expect('abcdef-6.set.ok', 'Yes');
        Observer.Expect('abcdef-6.position', '5');
        Observer.Expect('abcdef-6.eos', 'No');
        Observer.Expect('abcdef-6.text', 'o');
        Observer.Verify();
    end;

    [Test]
    procedure State_FromFieldRef_PositionAtNewLength_Others()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Others(Observer, 2, 6);
        Observer.Expect('ab-2.set.ok', 'Yes');
        Observer.Expect('ab-2.position', '5');
        Observer.Expect('ab-2.eos', 'No');
        Observer.Expect('ab-2.text', 'o');
        Observer.Expect('abcdefgh-5.set.ok', 'Yes');
        Observer.Expect('abcdefgh-5.position', '5');
        Observer.Expect('abcdefgh-5.eos', 'No');
        Observer.Expect('abcdefgh-5.text', 'o');
        Observer.Expect('abcdefgh-8.set.ok', 'Yes');
        Observer.Expect('abcdefgh-8.position', '5');
        Observer.Expect('abcdefgh-8.eos', 'No');
        Observer.Expect('abcdefgh-8.text', 'o');
        Observer.Verify();
    end;

    [Test]
    procedure State_FromFieldRef_PositionPastEnd6_Abcdef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Shorter(Observer, 2, 7);
        Observer.Expect('abcdef-0.set.ok', 'No');
        Observer.Expect('abcdef-0.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 6. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdef-0.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdef-0.position', '1');
        Observer.Expect('abcdef-0.eos', 'No');
        Observer.Expect('abcdef-2.set.ok', 'No');
        Observer.Expect('abcdef-2.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 6. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdef-2.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdef-2.position', '3');
        Observer.Expect('abcdef-2.eos', 'No');
        Observer.Expect('abcdef-6.set.ok', 'No');
        Observer.Expect('abcdef-6.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 6. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdef-6.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdef-6.position', '7');
        Observer.Expect('abcdef-6.eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure State_FromFieldRef_PositionPastEnd6_Others()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Others(Observer, 2, 7);
        Observer.Expect('ab-2.set.ok', 'No');
        Observer.Expect('ab-2.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 6. The permitted range is: from 1 to 5.');
        Observer.Expect('ab-2.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('ab-2.position', '3');
        Observer.Expect('ab-2.eos', 'No');
        Observer.Expect('abcdefgh-5.set.ok', 'No');
        Observer.Expect('abcdefgh-5.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 6. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdefgh-5.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdefgh-5.position', '6');
        Observer.Expect('abcdefgh-5.eos', 'Yes');
        Observer.Expect('abcdefgh-8.set.ok', 'No');
        Observer.Expect('abcdefgh-8.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 6. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdefgh-8.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdefgh-8.position', '9');
        Observer.Expect('abcdefgh-8.eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure State_FromFieldRef_PositionPastEnd8_Abcdef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Shorter(Observer, 2, 8);
        Observer.Expect('abcdef-0.set.ok', 'No');
        Observer.Expect('abcdef-0.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 8. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdef-0.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdef-0.position', '1');
        Observer.Expect('abcdef-0.eos', 'No');
        Observer.Expect('abcdef-2.set.ok', 'No');
        Observer.Expect('abcdef-2.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 8. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdef-2.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdef-2.position', '3');
        Observer.Expect('abcdef-2.eos', 'No');
        Observer.Expect('abcdef-6.set.ok', 'No');
        Observer.Expect('abcdef-6.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 8. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdef-6.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdef-6.position', '7');
        Observer.Expect('abcdef-6.eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure State_FromFieldRef_PositionPastEnd8_Others()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Others(Observer, 2, 8);
        Observer.Expect('ab-2.set.ok', 'No');
        Observer.Expect('ab-2.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 8. The permitted range is: from 1 to 5.');
        Observer.Expect('ab-2.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('ab-2.position', '3');
        Observer.Expect('ab-2.eos', 'No');
        Observer.Expect('abcdefgh-5.set.ok', 'No');
        Observer.Expect('abcdefgh-5.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 8. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdefgh-5.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdefgh-5.position', '6');
        Observer.Expect('abcdefgh-5.eos', 'Yes');
        Observer.Expect('abcdefgh-8.set.ok', 'No');
        Observer.Expect('abcdefgh-8.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 8. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdefgh-8.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdefgh-8.position', '9');
        Observer.Expect('abcdefgh-8.eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure State_FromFieldRef_PositionZero_Abcdef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Shorter(Observer, 2, 9);
        Observer.Expect('abcdef-0.set.ok', 'No');
        Observer.Expect('abcdef-0.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdef-0.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdef-0.position', '1');
        Observer.Expect('abcdef-0.text', 'hello');
        Observer.Expect('abcdef-2.set.ok', 'No');
        Observer.Expect('abcdef-2.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdef-2.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdef-2.position', '3');
        Observer.Expect('abcdef-2.text', 'llo');
        Observer.Expect('abcdef-6.set.ok', 'No');
        Observer.Expect('abcdef-6.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdef-6.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdef-6.position', '7');
        Observer.Verify();
    end;

    [Test]
    procedure State_FromFieldRef_PositionZero_Others()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Others(Observer, 2, 9);
        Observer.Expect('ab-2.set.ok', 'No');
        Observer.Expect('ab-2.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 5.');
        Observer.Expect('ab-2.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('ab-2.position', '3');
        Observer.Expect('ab-2.text', 'llo');
        Observer.Expect('abcdefgh-5.set.ok', 'No');
        Observer.Expect('abcdefgh-5.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdefgh-5.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdefgh-5.position', '6');
        Observer.Expect('abcdefgh-5.text', '');
        Observer.Expect('abcdefgh-8.set.ok', 'No');
        Observer.Expect('abcdefgh-8.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdefgh-8.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdefgh-8.position', '9');
        Observer.Verify();
    end;

    [Test]
    procedure State_CalcFields_LengthPositionEos_Abcdef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Shorter(Observer, 3, 1);
        Observer.Expect('abcdef-0.length', '5');
        Observer.Expect('abcdef-0.position', '1');
        Observer.Expect('abcdef-0.eos', 'No');
        Observer.Expect('abcdef-2.length', '5');
        Observer.Expect('abcdef-2.position', '3');
        Observer.Expect('abcdef-2.eos', 'No');
        Observer.Expect('abcdef-6.length', '5');
        Observer.Expect('abcdef-6.position', '7');
        Observer.Expect('abcdef-6.eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure State_CalcFields_LengthPositionEos_Others()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Others(Observer, 3, 1);
        Observer.Expect('ab-2.length', '5');
        Observer.Expect('ab-2.position', '3');
        Observer.Expect('ab-2.eos', 'No');
        Observer.Expect('abcdefgh-5.length', '5');
        Observer.Expect('abcdefgh-5.position', '6');
        Observer.Expect('abcdefgh-5.eos', 'Yes');
        Observer.Expect('abcdefgh-8.length', '5');
        Observer.Expect('abcdefgh-8.position', '9');
        Observer.Expect('abcdefgh-8.eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure State_CalcFields_ReadText_Abcdef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Shorter(Observer, 3, 2);
        Observer.Expect('abcdef-0.text', 'hello');
        Observer.Expect('abcdef-0.eos', 'Yes');
        Observer.Expect('abcdef-0.position', '6');
        Observer.Expect('abcdef-2.text', 'llo');
        Observer.Expect('abcdef-2.eos', 'Yes');
        Observer.Expect('abcdef-2.position', '6');
        Observer.Verify();
    end;

    [Test]
    procedure State_CalcFields_ReadText_Others()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Others(Observer, 3, 2);
        Observer.Expect('ab-2.text', 'llo');
        Observer.Expect('ab-2.eos', 'Yes');
        Observer.Expect('ab-2.position', '6');
        Observer.Expect('abcdefgh-5.text', '');
        Observer.Expect('abcdefgh-5.eos', 'Yes');
        Observer.Expect('abcdefgh-5.position', '6');
        Observer.Verify();
    end;

    [Test]
    procedure State_CalcFields_ReadFunction_Abcdef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Shorter(Observer, 3, 3);
        Observer.Expect('abcdef-0.text', 'hello');
        Observer.Expect('abcdef-0.count', '5');
        Observer.Expect('abcdef-2.text', 'llo');
        Observer.Expect('abcdef-2.count', '3');
        Observer.Verify();
    end;

    [Test]
    procedure State_CalcFields_ReadFunction_Others()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Others(Observer, 3, 3);
        Observer.Expect('ab-2.text', 'llo');
        Observer.Expect('ab-2.count', '3');
        Observer.Expect('abcdefgh-5.text', '');
        Observer.Expect('abcdefgh-5.count', '0');
        Observer.Verify();
    end;

    [Test]
    procedure State_CalcFields_ResetPosition_Abcdef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Shorter(Observer, 3, 4);
        Observer.Expect('abcdef-0.position', '1');
        Observer.Expect('abcdef-0.text', 'hello');
        Observer.Expect('abcdef-0.eos', 'Yes');
        Observer.Expect('abcdef-2.position', '1');
        Observer.Expect('abcdef-2.text', 'hello');
        Observer.Expect('abcdef-2.eos', 'Yes');
        Observer.Expect('abcdef-6.position', '1');
        Observer.Expect('abcdef-6.text', 'hello');
        Observer.Expect('abcdef-6.eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure State_CalcFields_ResetPosition_Others()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Others(Observer, 3, 4);
        Observer.Expect('ab-2.position', '1');
        Observer.Expect('ab-2.text', 'hello');
        Observer.Expect('ab-2.eos', 'Yes');
        Observer.Expect('abcdefgh-5.position', '1');
        Observer.Expect('abcdefgh-5.text', 'hello');
        Observer.Expect('abcdefgh-5.eos', 'Yes');
        Observer.Expect('abcdefgh-8.position', '1');
        Observer.Expect('abcdefgh-8.text', 'hello');
        Observer.Expect('abcdefgh-8.eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure State_CalcFields_PositionInside_Abcdef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Shorter(Observer, 3, 5);
        Observer.Expect('abcdef-0.set.ok', 'Yes');
        Observer.Expect('abcdef-0.position', '2');
        Observer.Expect('abcdef-0.text', 'ello');
        Observer.Expect('abcdef-2.set.ok', 'Yes');
        Observer.Expect('abcdef-2.position', '2');
        Observer.Expect('abcdef-2.text', 'ello');
        Observer.Expect('abcdef-6.set.ok', 'Yes');
        Observer.Expect('abcdef-6.position', '2');
        Observer.Expect('abcdef-6.text', 'ello');
        Observer.Verify();
    end;

    [Test]
    procedure State_CalcFields_PositionInside_Others()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Others(Observer, 3, 5);
        Observer.Expect('ab-2.set.ok', 'Yes');
        Observer.Expect('ab-2.position', '2');
        Observer.Expect('ab-2.text', 'ello');
        Observer.Expect('abcdefgh-5.set.ok', 'Yes');
        Observer.Expect('abcdefgh-5.position', '2');
        Observer.Expect('abcdefgh-5.text', 'ello');
        Observer.Expect('abcdefgh-8.set.ok', 'Yes');
        Observer.Expect('abcdefgh-8.position', '2');
        Observer.Expect('abcdefgh-8.text', 'ello');
        Observer.Verify();
    end;

    [Test]
    procedure State_CalcFields_PositionAtNewLength_Abcdef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Shorter(Observer, 3, 6);
        Observer.Expect('abcdef-0.set.ok', 'Yes');
        Observer.Expect('abcdef-0.position', '5');
        Observer.Expect('abcdef-0.eos', 'No');
        Observer.Expect('abcdef-0.text', 'o');
        Observer.Expect('abcdef-2.set.ok', 'Yes');
        Observer.Expect('abcdef-2.position', '5');
        Observer.Expect('abcdef-2.eos', 'No');
        Observer.Expect('abcdef-2.text', 'o');
        Observer.Expect('abcdef-6.set.ok', 'Yes');
        Observer.Expect('abcdef-6.position', '5');
        Observer.Expect('abcdef-6.eos', 'No');
        Observer.Expect('abcdef-6.text', 'o');
        Observer.Verify();
    end;

    [Test]
    procedure State_CalcFields_PositionAtNewLength_Others()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Others(Observer, 3, 6);
        Observer.Expect('ab-2.set.ok', 'Yes');
        Observer.Expect('ab-2.position', '5');
        Observer.Expect('ab-2.eos', 'No');
        Observer.Expect('ab-2.text', 'o');
        Observer.Expect('abcdefgh-5.set.ok', 'Yes');
        Observer.Expect('abcdefgh-5.position', '5');
        Observer.Expect('abcdefgh-5.eos', 'No');
        Observer.Expect('abcdefgh-5.text', 'o');
        Observer.Expect('abcdefgh-8.set.ok', 'Yes');
        Observer.Expect('abcdefgh-8.position', '5');
        Observer.Expect('abcdefgh-8.eos', 'No');
        Observer.Expect('abcdefgh-8.text', 'o');
        Observer.Verify();
    end;

    [Test]
    procedure State_CalcFields_PositionPastEnd6_Abcdef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Shorter(Observer, 3, 7);
        Observer.Expect('abcdef-0.set.ok', 'No');
        Observer.Expect('abcdef-0.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 6. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdef-0.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdef-0.position', '1');
        Observer.Expect('abcdef-0.eos', 'No');
        Observer.Expect('abcdef-2.set.ok', 'No');
        Observer.Expect('abcdef-2.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 6. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdef-2.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdef-2.position', '3');
        Observer.Expect('abcdef-2.eos', 'No');
        Observer.Expect('abcdef-6.set.ok', 'No');
        Observer.Expect('abcdef-6.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 6. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdef-6.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdef-6.position', '7');
        Observer.Expect('abcdef-6.eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure State_CalcFields_PositionPastEnd6_Others()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Others(Observer, 3, 7);
        Observer.Expect('ab-2.set.ok', 'No');
        Observer.Expect('ab-2.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 6. The permitted range is: from 1 to 5.');
        Observer.Expect('ab-2.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('ab-2.position', '3');
        Observer.Expect('ab-2.eos', 'No');
        Observer.Expect('abcdefgh-5.set.ok', 'No');
        Observer.Expect('abcdefgh-5.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 6. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdefgh-5.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdefgh-5.position', '6');
        Observer.Expect('abcdefgh-5.eos', 'Yes');
        Observer.Expect('abcdefgh-8.set.ok', 'No');
        Observer.Expect('abcdefgh-8.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 6. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdefgh-8.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdefgh-8.position', '9');
        Observer.Expect('abcdefgh-8.eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure State_CalcFields_PositionPastEnd8_Abcdef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Shorter(Observer, 3, 8);
        Observer.Expect('abcdef-0.set.ok', 'No');
        Observer.Expect('abcdef-0.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 8. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdef-0.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdef-0.position', '1');
        Observer.Expect('abcdef-0.eos', 'No');
        Observer.Expect('abcdef-2.set.ok', 'No');
        Observer.Expect('abcdef-2.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 8. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdef-2.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdef-2.position', '3');
        Observer.Expect('abcdef-2.eos', 'No');
        Observer.Expect('abcdef-6.set.ok', 'No');
        Observer.Expect('abcdef-6.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 8. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdef-6.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdef-6.position', '7');
        Observer.Expect('abcdef-6.eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure State_CalcFields_PositionPastEnd8_Others()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Others(Observer, 3, 8);
        Observer.Expect('ab-2.set.ok', 'No');
        Observer.Expect('ab-2.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 8. The permitted range is: from 1 to 5.');
        Observer.Expect('ab-2.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('ab-2.position', '3');
        Observer.Expect('ab-2.eos', 'No');
        Observer.Expect('abcdefgh-5.set.ok', 'No');
        Observer.Expect('abcdefgh-5.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 8. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdefgh-5.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdefgh-5.position', '6');
        Observer.Expect('abcdefgh-5.eos', 'Yes');
        Observer.Expect('abcdefgh-8.set.ok', 'No');
        Observer.Expect('abcdefgh-8.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 8. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdefgh-8.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdefgh-8.position', '9');
        Observer.Expect('abcdefgh-8.eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure State_CalcFields_PositionZero_Abcdef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Shorter(Observer, 3, 9);
        Observer.Expect('abcdef-0.set.ok', 'No');
        Observer.Expect('abcdef-0.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdef-0.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdef-0.position', '1');
        Observer.Expect('abcdef-0.text', 'hello');
        Observer.Expect('abcdef-2.set.ok', 'No');
        Observer.Expect('abcdef-2.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdef-2.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdef-2.position', '3');
        Observer.Expect('abcdef-2.text', 'llo');
        Observer.Expect('abcdef-6.set.ok', 'No');
        Observer.Expect('abcdef-6.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdef-6.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdef-6.position', '7');
        Observer.Verify();
    end;

    [Test]
    procedure State_CalcFields_PositionZero_Others()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Others(Observer, 3, 9);
        Observer.Expect('ab-2.set.ok', 'No');
        Observer.Expect('ab-2.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 5.');
        Observer.Expect('ab-2.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('ab-2.position', '3');
        Observer.Expect('ab-2.text', 'llo');
        Observer.Expect('abcdefgh-5.set.ok', 'No');
        Observer.Expect('abcdefgh-5.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdefgh-5.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdefgh-5.position', '6');
        Observer.Expect('abcdefgh-5.text', '');
        Observer.Expect('abcdefgh-8.set.ok', 'No');
        Observer.Expect('abcdefgh-8.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 5.');
        Observer.Expect('abcdefgh-8.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdefgh-8.position', '9');
        Observer.Verify();
    end;

    [Test]
    procedure State_Clear_LengthPositionEos_Abcdef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Shorter(Observer, 4, 1);
        Observer.Expect('abcdef-0.length', '0');
        Observer.Expect('abcdef-0.position', '1');
        Observer.Expect('abcdef-0.eos', 'Yes');
        Observer.Expect('abcdef-2.length', '0');
        Observer.Expect('abcdef-2.position', '3');
        Observer.Expect('abcdef-2.eos', 'Yes');
        Observer.Expect('abcdef-6.length', '0');
        Observer.Expect('abcdef-6.position', '7');
        Observer.Expect('abcdef-6.eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure State_Clear_LengthPositionEos_Others()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Others(Observer, 4, 1);
        Observer.Expect('ab-2.length', '0');
        Observer.Expect('ab-2.position', '3');
        Observer.Expect('ab-2.eos', 'Yes');
        Observer.Expect('abcdefgh-5.length', '0');
        Observer.Expect('abcdefgh-5.position', '6');
        Observer.Expect('abcdefgh-5.eos', 'Yes');
        Observer.Expect('abcdefgh-8.length', '0');
        Observer.Expect('abcdefgh-8.position', '9');
        Observer.Expect('abcdefgh-8.eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure State_Clear_ReadText_Abcdef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Shorter(Observer, 4, 2);
        Observer.Expect('abcdef-0.text', '');
        Observer.Expect('abcdef-0.eos', 'Yes');
        Observer.Expect('abcdef-0.position', '1');
        Observer.Expect('abcdef-2.text', '');
        Observer.Expect('abcdef-2.eos', 'Yes');
        Observer.Expect('abcdef-2.position', '3');
        Observer.Verify();
    end;

    [Test]
    procedure State_Clear_ReadText_Others()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Others(Observer, 4, 2);
        Observer.Expect('ab-2.text', '');
        Observer.Expect('ab-2.eos', 'Yes');
        Observer.Expect('ab-2.position', '3');
        Observer.Expect('abcdefgh-5.text', '');
        Observer.Expect('abcdefgh-5.eos', 'Yes');
        Observer.Expect('abcdefgh-5.position', '6');
        Observer.Verify();
    end;

    [Test]
    procedure State_Clear_ReadFunction_Abcdef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Shorter(Observer, 4, 3);
        Observer.Expect('abcdef-0.text', '');
        Observer.Expect('abcdef-0.count', '0');
        Observer.Expect('abcdef-2.text', '');
        Observer.Expect('abcdef-2.count', '0');
        Observer.Verify();
    end;

    [Test]
    procedure State_Clear_ReadFunction_Others()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Others(Observer, 4, 3);
        Observer.Expect('ab-2.text', '');
        Observer.Expect('ab-2.count', '0');
        Observer.Expect('abcdefgh-5.text', '');
        Observer.Expect('abcdefgh-5.count', '0');
        Observer.Verify();
    end;

    [Test]
    procedure State_Clear_ResetPosition_Abcdef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Shorter(Observer, 4, 4);
        Observer.Expect('abcdef-0.position', '1');
        Observer.Expect('abcdef-0.text', '');
        Observer.Expect('abcdef-0.eos', 'Yes');
        Observer.Expect('abcdef-2.position', '1');
        Observer.Expect('abcdef-2.text', '');
        Observer.Expect('abcdef-2.eos', 'Yes');
        Observer.Expect('abcdef-6.position', '1');
        Observer.Expect('abcdef-6.text', '');
        Observer.Expect('abcdef-6.eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure State_Clear_ResetPosition_Others()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Others(Observer, 4, 4);
        Observer.Expect('ab-2.position', '1');
        Observer.Expect('ab-2.text', '');
        Observer.Expect('ab-2.eos', 'Yes');
        Observer.Expect('abcdefgh-5.position', '1');
        Observer.Expect('abcdefgh-5.text', '');
        Observer.Expect('abcdefgh-5.eos', 'Yes');
        Observer.Expect('abcdefgh-8.position', '1');
        Observer.Expect('abcdefgh-8.text', '');
        Observer.Expect('abcdefgh-8.eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure State_Clear_PositionInside_Abcdef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Shorter(Observer, 4, 5);
        Observer.Expect('abcdef-0.set.ok', 'No');
        Observer.Expect('abcdef-0.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 2. The permitted range is: from 1 to 0.');
        Observer.Expect('abcdef-0.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdef-0.position', '1');
        Observer.Expect('abcdef-0.text', '');
        Observer.Expect('abcdef-2.set.ok', 'No');
        Observer.Expect('abcdef-2.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 2. The permitted range is: from 1 to 0.');
        Observer.Expect('abcdef-2.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdef-2.position', '3');
        Observer.Expect('abcdef-2.text', '');
        Observer.Expect('abcdef-6.set.ok', 'No');
        Observer.Expect('abcdef-6.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 2. The permitted range is: from 1 to 0.');
        Observer.Expect('abcdef-6.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdef-6.position', '7');
        Observer.Expect('abcdef-6.text', '');
        Observer.Verify();
    end;

    [Test]
    procedure State_Clear_PositionInside_Others()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Others(Observer, 4, 5);
        Observer.Expect('ab-2.set.ok', 'No');
        Observer.Expect('ab-2.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 2. The permitted range is: from 1 to 0.');
        Observer.Expect('ab-2.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('ab-2.position', '3');
        Observer.Expect('ab-2.text', '');
        Observer.Expect('abcdefgh-5.set.ok', 'No');
        Observer.Expect('abcdefgh-5.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 2. The permitted range is: from 1 to 0.');
        Observer.Expect('abcdefgh-5.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdefgh-5.position', '6');
        Observer.Expect('abcdefgh-5.text', '');
        Observer.Expect('abcdefgh-8.set.ok', 'No');
        Observer.Expect('abcdefgh-8.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 2. The permitted range is: from 1 to 0.');
        Observer.Expect('abcdefgh-8.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdefgh-8.position', '9');
        Observer.Expect('abcdefgh-8.text', '');
        Observer.Verify();
    end;

    [Test]
    procedure State_Clear_PositionAtNewLength_Abcdef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Shorter(Observer, 4, 6);
        Observer.Expect('abcdef-0.set.ok', 'No');
        Observer.Expect('abcdef-0.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 5. The permitted range is: from 1 to 0.');
        Observer.Expect('abcdef-0.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdef-0.position', '1');
        Observer.Expect('abcdef-0.eos', 'Yes');
        Observer.Expect('abcdef-0.text', '');
        Observer.Expect('abcdef-2.set.ok', 'No');
        Observer.Expect('abcdef-2.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 5. The permitted range is: from 1 to 0.');
        Observer.Expect('abcdef-2.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdef-2.position', '3');
        Observer.Expect('abcdef-2.eos', 'Yes');
        Observer.Expect('abcdef-2.text', '');
        Observer.Expect('abcdef-6.set.ok', 'No');
        Observer.Expect('abcdef-6.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 5. The permitted range is: from 1 to 0.');
        Observer.Expect('abcdef-6.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdef-6.position', '7');
        Observer.Expect('abcdef-6.eos', 'Yes');
        Observer.Expect('abcdef-6.text', '');
        Observer.Verify();
    end;

    [Test]
    procedure State_Clear_PositionAtNewLength_Others()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Others(Observer, 4, 6);
        Observer.Expect('ab-2.set.ok', 'No');
        Observer.Expect('ab-2.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 5. The permitted range is: from 1 to 0.');
        Observer.Expect('ab-2.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('ab-2.position', '3');
        Observer.Expect('ab-2.eos', 'Yes');
        Observer.Expect('ab-2.text', '');
        Observer.Expect('abcdefgh-5.set.ok', 'No');
        Observer.Expect('abcdefgh-5.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 5. The permitted range is: from 1 to 0.');
        Observer.Expect('abcdefgh-5.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdefgh-5.position', '6');
        Observer.Expect('abcdefgh-5.eos', 'Yes');
        Observer.Expect('abcdefgh-5.text', '');
        Observer.Expect('abcdefgh-8.set.ok', 'No');
        Observer.Expect('abcdefgh-8.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 5. The permitted range is: from 1 to 0.');
        Observer.Expect('abcdefgh-8.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdefgh-8.position', '9');
        Observer.Expect('abcdefgh-8.eos', 'Yes');
        Observer.Expect('abcdefgh-8.text', '');
        Observer.Verify();
    end;

    [Test]
    procedure State_Clear_PositionPastEnd6_Abcdef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Shorter(Observer, 4, 7);
        Observer.Expect('abcdef-0.set.ok', 'No');
        Observer.Expect('abcdef-0.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 6. The permitted range is: from 1 to 0.');
        Observer.Expect('abcdef-0.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdef-0.position', '1');
        Observer.Expect('abcdef-0.eos', 'Yes');
        Observer.Expect('abcdef-2.set.ok', 'No');
        Observer.Expect('abcdef-2.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 6. The permitted range is: from 1 to 0.');
        Observer.Expect('abcdef-2.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdef-2.position', '3');
        Observer.Expect('abcdef-2.eos', 'Yes');
        Observer.Expect('abcdef-6.set.ok', 'No');
        Observer.Expect('abcdef-6.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 6. The permitted range is: from 1 to 0.');
        Observer.Expect('abcdef-6.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdef-6.position', '7');
        Observer.Expect('abcdef-6.eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure State_Clear_PositionPastEnd6_Others()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Others(Observer, 4, 7);
        Observer.Expect('ab-2.set.ok', 'No');
        Observer.Expect('ab-2.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 6. The permitted range is: from 1 to 0.');
        Observer.Expect('ab-2.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('ab-2.position', '3');
        Observer.Expect('ab-2.eos', 'Yes');
        Observer.Expect('abcdefgh-5.set.ok', 'No');
        Observer.Expect('abcdefgh-5.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 6. The permitted range is: from 1 to 0.');
        Observer.Expect('abcdefgh-5.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdefgh-5.position', '6');
        Observer.Expect('abcdefgh-5.eos', 'Yes');
        Observer.Expect('abcdefgh-8.set.ok', 'No');
        Observer.Expect('abcdefgh-8.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 6. The permitted range is: from 1 to 0.');
        Observer.Expect('abcdefgh-8.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdefgh-8.position', '9');
        Observer.Expect('abcdefgh-8.eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure State_Clear_PositionPastEnd8_Abcdef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Shorter(Observer, 4, 8);
        Observer.Expect('abcdef-0.set.ok', 'No');
        Observer.Expect('abcdef-0.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 8. The permitted range is: from 1 to 0.');
        Observer.Expect('abcdef-0.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdef-0.position', '1');
        Observer.Expect('abcdef-0.eos', 'Yes');
        Observer.Expect('abcdef-2.set.ok', 'No');
        Observer.Expect('abcdef-2.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 8. The permitted range is: from 1 to 0.');
        Observer.Expect('abcdef-2.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdef-2.position', '3');
        Observer.Expect('abcdef-2.eos', 'Yes');
        Observer.Expect('abcdef-6.set.ok', 'No');
        Observer.Expect('abcdef-6.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 8. The permitted range is: from 1 to 0.');
        Observer.Expect('abcdef-6.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdef-6.position', '7');
        Observer.Expect('abcdef-6.eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure State_Clear_PositionPastEnd8_Others()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Others(Observer, 4, 8);
        Observer.Expect('ab-2.set.ok', 'No');
        Observer.Expect('ab-2.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 8. The permitted range is: from 1 to 0.');
        Observer.Expect('ab-2.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('ab-2.position', '3');
        Observer.Expect('ab-2.eos', 'Yes');
        Observer.Expect('abcdefgh-5.set.ok', 'No');
        Observer.Expect('abcdefgh-5.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 8. The permitted range is: from 1 to 0.');
        Observer.Expect('abcdefgh-5.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdefgh-5.position', '6');
        Observer.Expect('abcdefgh-5.eos', 'Yes');
        Observer.Expect('abcdefgh-8.set.ok', 'No');
        Observer.Expect('abcdefgh-8.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 8. The permitted range is: from 1 to 0.');
        Observer.Expect('abcdefgh-8.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdefgh-8.position', '9');
        Observer.Expect('abcdefgh-8.eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure State_Clear_PositionZero_Abcdef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Shorter(Observer, 4, 9);
        Observer.Expect('abcdef-0.set.ok', 'No');
        Observer.Expect('abcdef-0.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 0.');
        Observer.Expect('abcdef-0.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdef-0.position', '1');
        Observer.Expect('abcdef-0.text', '');
        Observer.Expect('abcdef-2.set.ok', 'No');
        Observer.Expect('abcdef-2.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 0.');
        Observer.Expect('abcdef-2.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdef-2.position', '3');
        Observer.Expect('abcdef-2.text', '');
        Observer.Expect('abcdef-6.set.ok', 'No');
        Observer.Expect('abcdef-6.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 0.');
        Observer.Expect('abcdef-6.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdef-6.position', '7');
        Observer.Verify();
    end;

    [Test]
    procedure State_Clear_PositionZero_Others()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Others(Observer, 4, 9);
        Observer.Expect('ab-2.set.ok', 'No');
        Observer.Expect('ab-2.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 0.');
        Observer.Expect('ab-2.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('ab-2.position', '3');
        Observer.Expect('ab-2.text', '');
        Observer.Expect('abcdefgh-5.set.ok', 'No');
        Observer.Expect('abcdefgh-5.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 0.');
        Observer.Expect('abcdefgh-5.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdefgh-5.position', '6');
        Observer.Expect('abcdefgh-5.text', '');
        Observer.Expect('abcdefgh-8.set.ok', 'No');
        Observer.Expect('abcdefgh-8.set.err|text', 'The value of Position parameter 1 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 0.');
        Observer.Expect('abcdefgh-8.set.err|code', 'OutsidePermittedRange');
        Observer.Expect('abcdefgh-8.position', '9');
        Observer.Verify();
    end;
}

codeunit 74085 "LT IB Consumers"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure ReadXml(var S: InStream; var Root: Text)
    var
        Doc: XmlDocument;
        El: XmlElement;
    begin
        XmlDocument.ReadFrom(S, Doc);
        Doc.GetRoot(El);
        Root := El.Name();
    end;

    local procedure ImportMedia(var S: InStream; var Back: Text)
    var
        TB: Codeunit "Temp Blob";
        MRec: Record "LT IB Media Rec" temporary;
        Out: OutStream;
        In2: InStream;
    begin
        MRec.Init();
        MRec.Id := 1;
        MRec.Pic.ImportStream(S, 'x');
        Back := 'hasvalue=' + Format(MRec.Pic.HasValue());
        if MRec.Pic.HasValue() then begin
            TB.CreateOutStream(Out);
            MRec.Pic.ExportStream(Out);
            TB.CreateInStream(In2);
            Back += ' text=' + ReadAll(In2);
        end;
    end;

    local procedure ReadAll(var S: InStream): Text
    var
        T: Text;
    begin
        S.ReadText(T);
        exit(T);
    end;

    [TryFunction]
    local procedure ImportXmlPort(var S: InStream; var V: Text)
    var
        Xp: XmlPort "LT IB Import";
    begin
        Xp.SetSource(S);
        Xp.Import();
        V := Xp.GetV();
    end;

    [TryFunction]
    local procedure Copy(var S: InStream; var Back: Text)
    var
        TB: Codeunit "Temp Blob";
        Out: OutStream;
        In2: InStream;
    begin
        TB.CreateOutStream(Out);
        CopyStream(Out, S);
        TB.CreateInStream(In2);
        Back := ReadAll(In2) + ' len=' + Format(TB.Length());
    end;

    // Consumer: 1 XmlDocument.ReadFrom, 2 Media.ImportStream, 3 XMLport import, 4 CopyStream, 5 ReadText.
    // Route: 1 Rec.Data := Other.Data, 2 Temp Blob.FromFieldRef. Eos: S.EOS is called before the consumer.
    local procedure Cell(var Observer: Codeunit "Probe Observer"; Name: Text; Consumer: Integer; Route: Integer; Eos: Boolean)
    var
        Util: Codeunit "LT IB Util";
        TB: Codeunit "Temp Blob";
        Rec: Record "LT IB Rec";
        Other: Record "LT IB Rec";
        RecRef: RecordRef;
        FldRef: FieldRef;
        Out: OutStream;
        S: InStream;
        OldTxt: Text;
        NewTxt: Text;
        Res: Text;
        Ok: Boolean;
        B: Boolean;
    begin
        case Consumer of
            1:
                begin
                    OldTxt := '<a/>';
                    NewTxt := '<b/>';
                end;
            3:
                begin
                    OldTxt := '<r><v>old</v></r>';
                    NewTxt := '<r><v>new</v></r>';
                end;
            else begin
                    OldTxt := 'abcdef';
                    NewTxt := 'hello';
                end;
        end;
        Rec.DeleteAll();
        Util.Fill(Other, 2, NewTxt);
        Other.CalcFields(Data);
        if Route = 1 then begin
            Util.Fill(Rec, 1, OldTxt);
            Rec.CalcFields(Data);
            Rec.Data.CreateInStream(S);
            Rec.Data := Other.Data;
        end else begin
            TB.CreateOutStream(Out);
            Out.WriteText(OldTxt);
            TB.CreateInStream(S);
            RecRef.GetTable(Other);
            FldRef := RecRef.Field(2);
            TB.FromFieldRef(FldRef);
        end;
        if Eos then begin
            B := S.EOS;
            Observer.Observe(Name + '.eosbefore', Format(B));
        end;
        Res := 'unset';
        case Consumer of
            1:
                Ok := ReadXml(S, Res);
            2:
                begin
                    ImportMedia(S, Res);
                    Ok := true;
                end;
            3:
                Ok := ImportXmlPort(S, Res);
            4:
                Ok := Copy(S, Res);
            5:
                begin
                    Res := ReadAll(S);
                    Ok := true;
                end;
        end;
        Util.Err(Observer, Name + '.consume', Ok);
        Observer.Observe(Name + '.result', Res);
        Observer.Observe(Name + '.eos', Format(S.EOS));
    end;

    [Test]
    procedure Consumer_XmlDocumentReadFrom()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'assign-plain', 1, 1, false);
        Cell(Observer, 'assign-eos', 1, 1, true);
        Cell(Observer, 'fromfield-plain', 1, 2, false);
        Cell(Observer, 'fromfield-eos', 1, 2, true);
        Observer.Expect('assign-plain.consume.ok', 'Yes');
        Observer.Expect('assign-plain.result', 'b');
        Observer.Expect('assign-plain.eos', 'No');
        Observer.Expect('assign-eos.eosbefore', 'No');
        Observer.Expect('assign-eos.consume.ok', 'Yes');
        Observer.Expect('assign-eos.result', 'b');
        Observer.Expect('assign-eos.eos', 'No');
        Observer.Expect('fromfield-plain.consume.ok', 'Yes');
        Observer.Expect('fromfield-plain.result', 'b');
        Observer.Expect('fromfield-plain.eos', 'No');
        Observer.Expect('fromfield-eos.eosbefore', 'No');
        Observer.Expect('fromfield-eos.consume.ok', 'Yes');
        Observer.Expect('fromfield-eos.result', 'b');
        Observer.Expect('fromfield-eos.eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Consumer_MediaImportStream()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'assign-plain', 2, 1, false);
        Cell(Observer, 'assign-eos', 2, 1, true);
        Cell(Observer, 'fromfield-plain', 2, 2, false);
        Cell(Observer, 'fromfield-eos', 2, 2, true);
        Observer.Expect('assign-plain.consume.ok', 'Yes');
        Observer.Expect('assign-plain.result', 'hasvalue=Yes text=hello');
        Observer.Expect('assign-plain.eos', 'No');
        Observer.Expect('assign-eos.eosbefore', 'No');
        Observer.Expect('assign-eos.consume.ok', 'Yes');
        Observer.Expect('assign-eos.result', 'hasvalue=Yes text=hello');
        Observer.Expect('assign-eos.eos', 'No');
        Observer.Expect('fromfield-plain.consume.ok', 'Yes');
        Observer.Expect('fromfield-plain.result', 'hasvalue=Yes text=hello');
        Observer.Expect('fromfield-plain.eos', 'No');
        Observer.Expect('fromfield-eos.eosbefore', 'No');
        Observer.Expect('fromfield-eos.consume.ok', 'Yes');
        Observer.Expect('fromfield-eos.result', 'hasvalue=Yes text=hello');
        Observer.Expect('fromfield-eos.eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Consumer_XmlPortImport()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'assign-plain', 3, 1, false);
        Cell(Observer, 'assign-eos', 3, 1, true);
        Cell(Observer, 'fromfield-plain', 3, 2, false);
        Cell(Observer, 'fromfield-eos', 3, 2, true);
        Observer.Expect('assign-plain.consume.ok', 'Yes');
        Observer.Expect('assign-plain.result', 'new');
        Observer.Expect('assign-plain.eos', 'No');
        Observer.Expect('assign-eos.eosbefore', 'No');
        Observer.Expect('assign-eos.consume.ok', 'Yes');
        Observer.Expect('assign-eos.result', 'new');
        Observer.Expect('assign-eos.eos', 'No');
        Observer.Expect('fromfield-plain.consume.ok', 'Yes');
        Observer.Expect('fromfield-plain.result', 'new');
        Observer.Expect('fromfield-plain.eos', 'No');
        Observer.Expect('fromfield-eos.eosbefore', 'No');
        Observer.Expect('fromfield-eos.consume.ok', 'Yes');
        Observer.Expect('fromfield-eos.result', 'new');
        Observer.Expect('fromfield-eos.eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Consumer_CopyStream()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'assign-plain', 4, 1, false);
        Cell(Observer, 'assign-eos', 4, 1, true);
        Cell(Observer, 'fromfield-plain', 4, 2, false);
        Cell(Observer, 'fromfield-eos', 4, 2, true);
        Observer.Expect('assign-plain.consume.ok', 'Yes');
        Observer.Expect('assign-plain.result', 'hello len=5');
        Observer.Expect('assign-plain.eos', 'Yes');
        Observer.Expect('assign-eos.eosbefore', 'No');
        Observer.Expect('assign-eos.consume.ok', 'Yes');
        Observer.Expect('assign-eos.result', 'hello len=5');
        Observer.Expect('assign-eos.eos', 'Yes');
        Observer.Expect('fromfield-plain.consume.ok', 'Yes');
        Observer.Expect('fromfield-plain.result', 'hello len=5');
        Observer.Expect('fromfield-plain.eos', 'Yes');
        Observer.Expect('fromfield-eos.eosbefore', 'No');
        Observer.Expect('fromfield-eos.consume.ok', 'Yes');
        Observer.Expect('fromfield-eos.result', 'hello len=5');
        Observer.Expect('fromfield-eos.eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Consumer_ReadText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'assign-plain', 5, 1, false);
        Cell(Observer, 'assign-eos', 5, 1, true);
        Cell(Observer, 'fromfield-plain', 5, 2, false);
        Cell(Observer, 'fromfield-eos', 5, 2, true);
        Observer.Expect('assign-plain.consume.ok', 'Yes');
        Observer.Expect('assign-plain.result', 'hello');
        Observer.Expect('assign-plain.eos', 'Yes');
        Observer.Expect('assign-eos.eosbefore', 'No');
        Observer.Expect('assign-eos.consume.ok', 'Yes');
        Observer.Expect('assign-eos.result', 'hello');
        Observer.Expect('assign-eos.eos', 'Yes');
        Observer.Expect('fromfield-plain.consume.ok', 'Yes');
        Observer.Expect('fromfield-plain.result', 'hello');
        Observer.Expect('fromfield-plain.eos', 'Yes');
        Observer.Expect('fromfield-eos.eosbefore', 'No');
        Observer.Expect('fromfield-eos.consume.ok', 'Yes');
        Observer.Expect('fromfield-eos.result', 'hello');
        Observer.Expect('fromfield-eos.eos', 'Yes');
        Observer.Verify();
    end;
}

codeunit 74086 "LT IB Global"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        GS: InStream;
        GRec: Record "LT IB Rec";
        GOther: Record "LT IB Rec";

    local procedure Make(K: Integer)
    var
        Util: Codeunit "LT IB Util";
        P: Text;
    begin
        GRec.DeleteAll();
        Util.Fill(GRec, 1, 'abcdef');
        Util.Fill(GOther, 2, 'hello');
        GOther.CalcFields(Data);
        GRec.CalcFields(Data);
        GRec.Data.CreateInStream(GS);
        if K > 0 then
            GS.ReadText(P, K);
    end;

    local procedure Replace()
    begin
        GRec.Data := GOther.Data;
    end;

    local procedure ReadIt(): Text
    var
        T: Text;
    begin
        T := 'unset';
        GS.ReadText(T);
        exit(T);
    end;

    [Test]
    procedure Global_SeparateProcedures_Unread()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Make(0);
        Replace();
        Observer.Observe('eos-before', Format(GS.EOS));
        Observer.Observe('text', ReadIt());
        Observer.Observe('eos-after', Format(GS.EOS));
        Observer.Expect('eos-before', 'No');
        Observer.Expect('text', 'hello');
        Observer.Expect('eos-after', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Global_SeparateProcedures_Partial()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Make(2);
        Replace();
        Observer.Observe('text', ReadIt());
        Observer.Observe('eos-after', Format(GS.EOS));
        Observer.Expect('text', 'llo');
        Observer.Expect('eos-after', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Global_ReadTwiceAcrossCalls()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Make(2);
        Replace();
        Observer.Observe('first', ReadIt());
        Observer.Observe('second', ReadIt());
        Observer.Expect('first', 'llo');
        Observer.Expect('second', '');
        Observer.Verify();
    end;

    [Test]
    procedure Global_AcrossTests_Make()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Make(2);
        Replace();
        Observer.Observe('eos', Format(GS.EOS));
        Observer.Expect('eos', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Global_AcrossTests_Read()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('text', ReadIt());
        Observer.Expect('text', 'llo');
        Observer.Verify();
    end;
}
