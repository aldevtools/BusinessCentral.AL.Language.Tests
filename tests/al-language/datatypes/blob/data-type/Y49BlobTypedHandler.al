// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/blob/blob-data-type
// Probe: the Rec of a page that a Page-typed PageHandler answers takes over a Blob (Page.Run(Id, Rec) with a stored and a
// temporary record, Page.SetRecord inside the handler): does its save or CalcFields change the "saved" state of the Blob of the
// caller's variable, and the reverse (Y49BlobCompareSaves.al measures the state, Y49BlobSecondRecord.al the other routes)? And
// does a stream opened before a second variable took the Blob over (GetTable, SetTable, ':=', Copy, Page.SetRecord,
// RecordRef.Duplicate) still write into the record after its Insert, whether the second variable went away or lives on?
// Object ids: codeunit 92950, page 92950. Fixtures used: table "LT Y49 Blob Move Row" (92947, Y49BlobSaveMoves.al),
// page "LT Y49 Blob Move Card" (92948, Y49BlobSecondRecord.al), Probe Observer (codeunit 69160).
//
// S is the caller's variable, T the page's Rec, read in the handler after its step. Each group of three letters is one
// variable's Blob through FieldRef.Value compared with '=' against row 2 ('wxyz') unread, row 3 ('abc') unread and row 3
// loaded: S/T. ti, tm, tc are Insert, Modify and CalcFields on T; si, sm, sc on S, after the page ran. 'false:' and 'true:'
// say whether the source was saved by Modify before the hand-over.

// Answered by a Page-typed PageHandler: the handler steps the page's Rec and reads it through a RecordRef.
page 92950 "LT Y49 Blob Typed Card"
{
    SourceTable = "LT Y49 Blob Move Row";
    PageType = Card;
    layout { area(Content) { field(Id; Rec.Id) { } } }

    procedure Step(Op: Text; Id: Integer)
    begin
        case Op of
            'i':
                begin
                    Rec.Id := Id;
                    Rec.Insert();
                end;
            'm':
                Rec.Modify();
            'c':
                Rec.CalcFields(Bin);
        end;
    end;

    procedure RefOfRec(var R: RecordRef)
    begin
        R.GetTable(Rec);
    end;
}

codeunit 92950 "LT Y49 Blob Typed Handler"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Given: Record "LT Y49 Blob Move Row";
        HandlerOp: Text;
        HandlerGot: Text;
        HandlerSets: Boolean;

    local procedure Check(Expected: Text; Actual: Text; Name: Text)
    begin
        Observer.Observe(Name, Actual);
        Observer.Expect(Name, Expected);
        Observer.Verify();
    end;

    local procedure Letter(Equal: Boolean): Text
    begin
        if Equal then
            exit('T');
        exit('F');
    end;

    local procedure NewRow(Id: Integer; Content: Text)
    var
        Row: Record "LT Y49 Blob Move Row";
        O: OutStream;
    begin
        Row.Id := Id;
        Row.Bin.CreateOutStream(O);
        O.WriteText(Content);
        Row.Insert();
    end;

    local procedure Seed()
    var
        Row: Record "LT Y49 Blob Move Row";
    begin
        Row.DeleteAll();
        NewRow(1, 'abc');
        NewRow(2, 'wxyz');
        NewRow(3, 'abc');
        Commit();
    end;

    local procedure GotRef(var R: RecordRef): Text
    var
        U: Record "LT Y49 Blob Move Row";
        S: Record "LT Y49 Blob Move Row";
        L: Record "LT Y49 Blob Move Row";
        RU: RecordRef;
        RS: RecordRef;
        RL: RecordRef;
    begin
        U.Get(2);
        S.Get(3);
        L.Get(3);
        L.CalcFields(Bin);
        RU.GetTable(U);
        RS.GetTable(S);
        RL.GetTable(L);
        exit(Letter(R.Field(2).Value = RU.Field(2).Value) + Letter(R.Field(2).Value = RS.Field(2).Value) +
            Letter(R.Field(2).Value = RL.Field(2).Value));
    end;

    local procedure Got(var Row: Record "LT Y49 Blob Move Row"): Text
    var
        R: RecordRef;
    begin
        R.GetTable(Row);
        exit(GotRef(R));
    end;

    local procedure StepRec(var Row: Record "LT Y49 Blob Move Row"; Op: Text; Id: Integer)
    begin
        case Op of
            'i':
                begin
                    Row.Id := Id;
                    Row.Insert();
                end;
            'm':
                Row.Modify();
            'c':
                Row.CalcFields(Bin);
        end;
    end;

    // Page.Run(Id, S) answered by a Page-typed handler: T is the page's Rec, read in the handler after its step.
    local procedure TypedRun(Temp: Boolean; Saved: Boolean; Side: Text; Op: Text): Text
    var
        S: Record "LT Y49 Blob Move Row";
        T: Record "LT Y49 Blob Move Row" temporary;
        O: OutStream;
    begin
        Seed();
        HandlerSets := false;
        HandlerOp := '';
        if Side = 't' then
            HandlerOp := Op;
        if Temp then begin
            T.Id := 1;
            T.Bin.CreateOutStream(O);
            O.WriteText('abc');
            T.Insert();
            T.CalcFields(Bin);
            if Saved then
                T.Modify();
            Page.Run(Page::"LT Y49 Blob Typed Card", T);
            if Side = 's' then
                StepRec(T, Op, 41);
            exit(Got(T) + '/' + HandlerGot);
        end;
        S.Get(1);
        S.CalcFields(Bin);
        if Saved then
            S.Modify();
        Page.Run(Page::"LT Y49 Blob Typed Card", S);
        if Side = 's' then
            StepRec(S, Op, 41);
        exit(Got(S) + '/' + HandlerGot);
    end;

    // SetRecord inside the Page-typed handler hands the page the record Given.
    local procedure TypedSet(Saved: Boolean; Side: Text; Op: Text): Text
    begin
        Seed();
        HandlerSets := true;
        HandlerOp := '';
        if Side = 't' then
            HandlerOp := Op;
        Clear(Given);
        Given.Get(1);
        Given.CalcFields(Bin);
        if Saved then
            Given.Modify();
        Page.Run(Page::"LT Y49 Blob Typed Card");
        if Side = 's' then
            StepRec(Given, Op, 41);
        exit(Got(Given) + '/' + HandlerGot);
    end;

    [PageHandler]
    procedure TypedCard(var P: Page "LT Y49 Blob Typed Card")
    var
        R: RecordRef;
    begin
        if HandlerSets then
            P.SetRecord(Given);
        if HandlerOp <> '' then
            P.Step(HandlerOp, 40);
        P.RefOfRec(R);
        HandlerGot := GotRef(R);
    end;

    // A stream opened before a second variable took the Blob over still writes into the record after its Insert, whether
    // the second variable went away (Gone) or lives on.
    local procedure StreamAfter(How: Text; Gone: Boolean): Text
    var
        A: Record "LT Y49 Blob Move Row";
        C: Record "LT Y49 Blob Move Row";
        P: Page "LT Y49 Blob Move Card";
        S: RecordRef;
        D: RecordRef;
        O: OutStream;
        I: InStream;
        T: Text;
    begin
        Seed();
        A.Id := 50;
        A.Bin.CreateOutStream(O);
        O.WriteText('ab');
        case How of
            'gettable':
                S.GetTable(A);
            'settable':
                begin
                    S.GetTable(A);
                    S.SetTable(C, false);
                end;
            'record':
                C := A;
            'copy':
                C.Copy(A);
            'setrecord':
                P.SetRecord(A);
            'duplicate':
                begin
                    S.GetTable(A);
                    D := S.Duplicate();
                end;
        end;
        if Gone then begin
            Clear(C);
            Clear(P);
            Clear(D);
            S.Close();
        end;
        A.Insert();
        O.WriteText('cd');
        A.Modify();
        A.Get(50);
        A.CalcFields(Bin);
        A.Bin.CreateInStream(I);
        I.ReadText(T);
        exit(T);
    end;

    // CLAIM: a stream opened before the hand-over writes into the record after its Insert, second variable gone/alive.
    [Test]
    procedure Blob_Typed_StreamAfterHandOver()
    var
        Res: Text;
        How: Text;
        No: Integer;
    begin
        for No := 1 to 6 do begin
            How := SelectStr(No, 'gettable,settable,record,copy,setrecord,duplicate');
            Res += How + ' ' + StreamAfter(How, true) + '/' + StreamAfter(How, false) + ' ';
        end;
        Check('gettable abcd/abcd settable abcd/abcd record abcd/abcd copy abcd/abcd setrecord abcd/abcd duplicate abcd/abcd ', Res, 'stream');
    end;

    local procedure Cell(Route: Text; Saved: Boolean; Side: Text; Op: Text): Text
    begin
        case Route of
            'typedrun':
                exit(TypedRun(false, Saved, Side, Op));
            'typedtemp':
                exit(TypedRun(true, Saved, Side, Op));
            'typedset':
                exit(TypedSet(Saved, Side, Op));
        end;
    end;

    local procedure Matrix(Route: Text; Expected: Text)
    var
        Res: Text;
        Saved: Boolean;
        Side: Text;
        Op: Text;
        SideNo: Integer;
        OpNo: Integer;
    begin
        for Saved := false to true do begin
            Res += Format(Saved, 0, 9) + ': ' + Cell(Route, Saved, '', '');
            for SideNo := 1 to 2 do
                for OpNo := 1 to 3 do begin
                    Side := CopyStr('ts', SideNo, 1);
                    Op := CopyStr('imc', OpNo, 1);
                    Res += ' ' + Side + Op + ' ' + Cell(Route, Saved, Side, Op);
                end;
            Res += '; ';
        end;
        Check(Expected, Res, Route);
    end;

    // CLAIM: after SetTable(Rec, false), each variable's save or CalcFields changes only its own saved state.

    // CLAIM: Page.Run(Id, Rec) answered by a Page-typed handler: the page's save or CalcFields changes only its own state.
    [Test]
    [HandlerFunctions('TypedCard')]
    procedure Blob_Typed_PageRun()
    begin
        Matrix('typedrun',
            'false: FFT/FFT ti FFT/TTT tm FFT/TTT tc FFT/FFT si TTT/FFT sm TTT/FFT sc FFT/FFT; ' +
            'true: TTT/TTT ti TTT/TTT tm TTT/TTT tc TTT/FFT si TTT/TTT sm TTT/TTT sc FFT/TTT; ');
    end;

    // CLAIM: the same with a temporary record.
    [Test]
    [HandlerFunctions('TypedCard')]
    procedure Blob_Typed_PageRunTemporary()
    begin
        Matrix('typedtemp',
            'false: FFT/FFT ti FFT/TTT tm FFT/TTT tc FFT/FFT si TTT/FFT sm TTT/FFT sc FFT/FFT; ' +
            'true: TTT/TTT ti TTT/TTT tm TTT/TTT tc TTT/FFT si TTT/TTT sm TTT/TTT sc FFT/TTT; ');
    end;

    // CLAIM: the same for a record that SetRecord hands the page inside the handler.
    [Test]
    [HandlerFunctions('TypedCard')]
    procedure Blob_Typed_SetRecordInHandler()
    begin
        Matrix('typedset',
            'false: FFT/FFT ti FFT/TTT tm FFT/TTT tc FFT/FFT si TTT/FFT sm TTT/FFT sc FFT/FFT; ' +
            'true: TTT/TTT ti TTT/TTT tm TTT/TTT tc TTT/FFT si TTT/TTT sm TTT/TTT sc FFT/TTT; ');
    end;
}
