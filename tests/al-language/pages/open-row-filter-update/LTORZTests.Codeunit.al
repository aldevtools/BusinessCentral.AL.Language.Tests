codeunit 79900 "LT ORZ Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT ORZ Log";
        HResult: Text;
        Pg: Integer;
        Rows: Integer;
        Stand: Integer;
        GoRow: Integer;
        Lo: Integer;
        Hi: Integer;
        Lo2: Integer;
        Hi2: Integer;
        Match: Code[20];
        Non: Code[20];
        View: Boolean;
        Tags: Text;

    // Page: 1 Sheet, 2 List, 3 SheetB, 4 ListB, 5 ListBN, 6 ListBC, 7 ListPlain, 8 ListN, 9 ListNG. At: the row the page stands on.
    // Outc: that row stays (1), the view holds only rows after it (2), before it (3), none (4).
    local procedure S(Page_: Integer; NoOfRows: Integer; At: Integer; Outc: Integer)
    begin
        Log.Reset();
        Pg := Page_;
        Rows := NoOfRows;
        Stand := At;
        GoRow := 0;
        if At > 1 then
            GoRow := At;
        case Outc of
            1:
                Win(At, NoOfRows);
            2:
                Win(At + 1, NoOfRows);
            3:
                Win(1, At - 1);
            4:
                Win(0, -1);
        end;
        Match := 'M';
        Non := 'X';
        View := false;
        Tags := '';
        Log.SetKind(1, 1);
        Log.SetExpr('M');
    end;

    local procedure Win(NewLo: Integer; NewHi: Integer)
    begin
        Lo := NewLo;
        Hi := NewHi;
        Lo2 := NewLo;
        Hi2 := NewHi;
    end;

    local procedure F(Expr: Text; NewMatch: Code[20]; NewNon: Code[20])
    begin
        Log.SetExpr(Expr);
        Match := NewMatch;
        Non := NewNon;
    end;

    // the page is opened on row 3 by OnOpenPage, then the test goes to row GoTo_ (0 = no GoToKey)
    local procedure Late(Outc: Integer; At: Integer; GoTo_: Integer)
    begin
        S(2, 5, At, Outc);
        GoRow := GoTo_;
        Log.SetOpenRow(DocOf(3), 3);
    end;

    // two filters from the first row of five: DocHi.. are the rows of each filter, First is the one set first
    local procedure Two(DocFirst: Boolean; DocLo: Integer; DocHi: Integer; TagLo: Integer; TagHi: Integer)
    begin
        S(1, 5, 1, 1);
        Lo := DocLo;
        Hi := DocHi;
        Lo2 := TagLo;
        Hi2 := TagHi;
        if DocFirst then begin
            Log.SetKind(1, 2);
            Log.SetKind(2, 1);
        end else begin
            Log.SetKind(1, 1);
            Log.SetKind(2, 2);
        end;
    end;

    local procedure DocOf(I: Integer): Code[20]
    begin
        if I < Lo then
            exit('D1');
        if I <= Hi then
            exit('D2');
        exit('D3');
    end;

    local procedure TagOf(I: Integer): Code[20]
    begin
        if Tags <> '' then
            exit(CopyStr(Tags, I, 1));
        if (I >= Lo2) and (I <= Hi2) then
            exit(Match);
        exit(Non);
    end;

    local procedure Go(Expected: Text; Filters: Text)
    begin
        HResult := '';
        case Pg of
            1:
                RunSheet();
            3:
                RunSheetB();
            else
                RunList();
        end;
        Assert.AreEqual(Expected + ' f=' + Filters, HResult, 'triggers, shown row and filters');
    end;

    local procedure RunSheet()
    var
        TempLine: Record "LT ORZ Line" temporary;
        Sheet: Page "LT ORZ Sheet";
        I: Integer;
    begin
        for I := 1 to Rows do begin
            TempLine.Init();
            TempLine."Doc Type" := 1;
            TempLine."Document No." := DocOf(I);
            TempLine."Line No." := I;
            TempLine.Tag := TagOf(I);
            TempLine.Insert();
        end;
        TempLine.Get(1, DocOf(Stand), Stand);
        Sheet.Share(TempLine);
        Sheet.RunModal();
    end;

    local procedure RunSheetB()
    var
        TempLine: Record "LT ORZ LineB" temporary;
        Sheet: Page "LT ORZ SheetB";
        Stream: OutStream;
        I: Integer;
    begin
        for I := 1 to Rows do begin
            TempLine.Init();
            TempLine."Doc Type" := 1;
            TempLine."Document No." := DocOf(I);
            TempLine."Line No." := I;
            TempLine.Tag := TagOf(I);
            Clear(TempLine.Data);
            TempLine.Data.CreateOutStream(Stream);
            Stream.WriteText('row ' + Format(I));
            TempLine.Insert();
        end;
        TempLine.Get(1, DocOf(Stand), Stand);
        Sheet.Share(TempLine);
        Sheet.RunModal();
    end;

    local procedure Fill()
    var
        Line: Record "LT ORZ Line";
        LineB: Record "LT ORZ LineB";
        Stream: OutStream;
        I: Integer;
    begin
        Line.DeleteAll();
        LineB.DeleteAll();
        for I := 1 to Rows do
            if Pg in [2, 7, 8, 9, 10] then begin
                Line.Init();
                Line."Doc Type" := 1;
                Line."Document No." := DocOf(I);
                Line."Line No." := I;
                Line.Tag := TagOf(I);
                Line.Insert();
            end else begin
                LineB.Init();
                LineB."Doc Type" := 1;
                LineB."Document No." := DocOf(I);
                LineB."Line No." := I;
                LineB.Tag := TagOf(I);
                Clear(LineB.Data);
                LineB.Data.CreateOutStream(Stream);
                Stream.WriteText('row ' + Format(I));
                LineB.Insert();
            end;
    end;

    local procedure RunList()
    var
        P2: TestPage "LT ORZ List";
        P4: TestPage "LT ORZ ListB";
        P5: TestPage "LT ORZ ListBN";
        P6: TestPage "LT ORZ ListBC";
        P7: TestPage "LT ORZ ListPlain";
        P8: TestPage "LT ORZ ListN";
        P9: TestPage "LT ORZ ListNG";
        I: Integer;
    begin
        Fill();
        case Pg of
            2:
                begin
                    if View then
                        P2.OpenView()
                    else
                        P2.OpenEdit();
                    if GoRow > 0 then
                        P2.GoToKey(1, DocOf(GoRow), GoRow);
                    HResult := 'o=' + Log.Take() + '|' + P2.LineCtl.Value() + '/' + P2.DocCtl.Value() + Log.Take();
                    for I := 1 to Steps() do begin
                        P2.SelCtl.SetValue(I);
                        HResult += ' s=' + Log.Take() + '|' + P2.LineCtl.Value() + '/' + P2.DocCtl.Value() + Log.Take();
                    end;
                    P2.Look.Invoke();
                    HResult += ' a=' + Log.Take() + '|' + P2.LineCtl.Value() + '/' + P2.DocCtl.Value() + Log.Take();
                    P2.Close();
                end;
            4:
                begin
                    if View then
                        P4.OpenView()
                    else
                        P4.OpenEdit();
                    if GoRow > 0 then
                        P4.GoToKey(1, DocOf(GoRow), GoRow);
                    HResult := 'o=' + Log.Take() + '|' + P4.LineCtl.Value() + '/' + P4.DocCtl.Value() + Log.Take();
                    P4.SelCtl.SetValue(1);
                    HResult += ' s=' + Log.Take() + '|' + P4.LineCtl.Value() + '/' + P4.DocCtl.Value() + Log.Take();
                    P4.Look.Invoke();
                    HResult += ' a=' + Log.Take() + '|' + P4.LineCtl.Value() + '/' + P4.DocCtl.Value() + Log.Take();
                    P4.Close();
                end;
            5:
                begin
                    P5.OpenEdit();
                    if GoRow > 0 then
                        P5.GoToKey(1, DocOf(GoRow), GoRow);
                    HResult := 'o=' + Log.Take() + '|' + P5.LineCtl.Value() + '/' + P5.DocCtl.Value() + Log.Take();
                    P5.SelCtl.SetValue(1);
                    HResult += ' s=' + Log.Take() + '|' + P5.LineCtl.Value() + '/' + P5.DocCtl.Value() + Log.Take();
                    P5.Look.Invoke();
                    HResult += ' a=' + Log.Take() + '|' + P5.LineCtl.Value() + '/' + P5.DocCtl.Value() + Log.Take();
                    P5.Close();
                end;
            6:
                begin
                    P6.OpenEdit();
                    if GoRow > 0 then
                        P6.GoToKey(1, DocOf(GoRow), GoRow);
                    HResult := 'o=' + Log.Take() + '|' + P6.LineCtl.Value() + '/' + P6.DocCtl.Value() + Log.Take();
                    P6.SelCtl.SetValue(1);
                    HResult += ' s=' + Log.Take() + '|' + P6.LineCtl.Value() + '/' + P6.DocCtl.Value() + Log.Take();
                    P6.Look.Invoke();
                    HResult += ' a=' + Log.Take() + '|' + P6.LineCtl.Value() + '/' + P6.DocCtl.Value() + Log.Take();
                    P6.Close();
                end;
            7:
                begin
                    P7.OpenEdit();
                    if GoRow > 0 then
                        P7.GoToKey(1, DocOf(GoRow), GoRow);
                    HResult := 'o=' + Log.Take() + '|' + P7.LineCtl.Value() + '/' + P7.DocCtl.Value() + Log.Take();
                    for I := 1 to Steps() do begin
                        P7.SelCtl.SetValue(I);
                        HResult += ' s=' + Log.Take() + '|' + P7.LineCtl.Value() + '/' + P7.DocCtl.Value() + Log.Take();
                    end;
                    P7.Look.Invoke();
                    HResult += ' a=' + Log.Take() + '|' + P7.LineCtl.Value() + '/' + P7.DocCtl.Value() + Log.Take();
                    P7.Close();
                end;
            8:
                begin
                    P8.OpenEdit();
                    if GoRow > 0 then
                        P8.GoToKey(1, DocOf(GoRow), GoRow);
                    HResult := 'o=' + Log.Take() + '|' + P8.LineCtl.Value() + '/' + P8.DocCtl.Value() + Log.Take();
                    for I := 1 to Steps() do begin
                        P8.SelCtl.SetValue(I);
                        HResult += ' s=' + Log.Take() + '|' + P8.LineCtl.Value() + '/' + P8.DocCtl.Value() + Log.Take();
                    end;
                    P8.Look.Invoke();
                    HResult += ' a=' + Log.Take() + '|' + P8.LineCtl.Value() + '/' + P8.DocCtl.Value() + Log.Take();
                    P8.Close();
                end;
            9:
                begin
                    P9.OpenEdit();
                    if GoRow > 0 then
                        P9.GoToKey(1, DocOf(GoRow), GoRow);
                    HResult := 'o=' + Log.Take() + '|' + P9.LineCtl.Value() + '/' + P9.DocCtl.Value() + Log.Take();
                    for I := 1 to Steps() do begin
                        P9.SelCtl.SetValue(I);
                        HResult += ' s=' + Log.Take() + '|' + P9.LineCtl.Value() + '/' + P9.DocCtl.Value() + Log.Take();
                    end;
                    P9.Look.Invoke();
                    HResult += ' a=' + Log.Take() + '|' + P9.LineCtl.Value() + '/' + P9.DocCtl.Value() + Log.Take();
                    P9.Close();
                end;
        end;
        HResult += ' f=' + Log.GetFiltersSeen();
    end;

    local procedure Steps(): Integer
    begin
        if Log.Kind(3) <> 0 then
            exit(3);
        if Log.Kind(2) <> 0 then
            exit(2);
        exit(1);
    end;

    // the same filter set twice, then a filter that no row passes
    local procedure SameNone()
    begin
        Log.SetKind(2, 1);
        Log.SetKind(3, 4);
        Log.SetExpr2('Q');
    end;

    // the filter on Tag goes from K|M to M|N; NewTags: the Tag of each row, one character each; row 3 of five
    local procedure Change(Page_: Integer; NewTags: Text)
    begin
        S(Page_, 5, 3, 1);
        Tags := NewTags;
        Log.SetExpr('K|M');
        Log.SetExpr2('M|N');
        Log.SetKind(2, 4);
    end;

    // the filter is set and then removed
    local procedure Remove(Page_: Integer; Outc: Integer)
    begin
        S(Page_, 5, 3, Outc);
        Log.SetKind(2, 5);
    end;

    // ListLic: opened once to save the value 1, then measured
    local procedure Lic(NoOfRows: Integer; SameFirst: Boolean; Expected: Text)
    var
        P: TestPage "LT ORZ ListLic";
    begin
        S(10, NoOfRows, 2, 1);
        Fill();
        P.OpenEdit();
        P.SelCtl.SetValue(1);
        P.Close();
        Log.Take();
        P.OpenEdit();
        HResult := 'o=' + Log.Take() + '|' + P.LineCtl.Value() + '/' + P.DocCtl.Value() + Log.Take();
        if SameFirst then begin
            P.SelCtl.SetValue(1);
            HResult += ' s=' + Log.Take() + '|' + P.LineCtl.Value() + '/' + P.DocCtl.Value() + Log.Take();
        end;
        P.SelCtl.SetValue(9);
        HResult += ' s=' + Log.Take() + '|' + P.LineCtl.Value() + '/' + P.DocCtl.Value() + Log.Take();
        HResult += ' v=' + Format(P.Look.Visible()) + Log.Take();
        P.Close();
        Assert.AreEqual(Expected, HResult, 'triggers, shown row and action');
    end;

    // ListRep. Batches: the batch of each entry, one digit each. The saved value is 1. The test stands on entry 3
    // (GoToKey) and sets First (0 = none) and then Second in the header control.
    local procedure Rep(Batches: Text; First: Integer; Second: Integer; Expected: Text)
    var
        Entry: Record "LT ORZ Entry";
        Style: Record "LT ORZ Style";
        P: TestPage "LT ORZ ListRep";
        I: Integer;
        Batch: Integer;
    begin
        Log.Reset();
        Entry.DeleteAll();
        Style.DeleteAll();
        for I := 1 to StrLen(Batches) do begin
            Evaluate(Batch, CopyStr(Batches, I, 1));
            Entry."Entry No." := I;
            Entry.Batch := Batch;
            Entry.Insert();
        end;
        Style.Batch := 1;
        Style.Style := 'Strong';
        Style.Insert();
        P.OpenEdit();
        P.SelCtl.SetValue(1);
        P.Close();
        Log.Take();
        P.OpenEdit();
        if StrLen(Batches) >= 3 then
            P.GoToKey(3);
        HResult := 'o=' + Log.Take() + '|' + P.NoCtl.Value() + Log.Take();
        if First <> 0 then begin
            P.SelCtl.SetValue(First);
            HResult += ' s=' + Log.Take() + '|' + P.NoCtl.Value() + Log.Take();
        end;
        P.SelCtl.SetValue(Second);
        HResult += ' s=' + Log.Take() + '|' + P.NoCtl.Value() + Log.Take();
        HResult += ' v=' + Format(P.Look.Visible()) + Log.Take();
        P.Close();
        Assert.AreEqual(Expected, HResult, 'triggers, shown row and action');
    end;

    [ModalPageHandler]
    procedure SheetHandler(var Sheet: TestPage "LT ORZ Sheet")
    var
        I: Integer;
    begin
        HResult := 'o=' + Log.Take() + '|' + Sheet.LineCtl.Value() + '/' + Sheet.DocCtl.Value() + Log.Take();
        for I := 1 to Steps() do begin
            Sheet.SelCtl.SetValue(I);
            HResult += ' s=' + Log.Take() + '|' + Sheet.LineCtl.Value() + '/' + Sheet.DocCtl.Value() + Log.Take();
        end;
        Sheet.Look.Invoke();
        HResult += ' a=' + Log.Take() + '|' + Sheet.LineCtl.Value() + '/' + Sheet.DocCtl.Value() + Log.Take();
        HResult += ' f=' + Log.GetFiltersSeen();
    end;

    [ModalPageHandler]
    procedure SheetBHandler(var Sheet: TestPage "LT ORZ SheetB")
    begin
        HResult := 'o=' + Log.Take() + '|' + Sheet.LineCtl.Value() + '/' + Sheet.DocCtl.Value() + Log.Take();
        Sheet.SelCtl.SetValue(1);
        HResult += ' s=' + Log.Take() + '|' + Sheet.LineCtl.Value() + '/' + Sheet.DocCtl.Value() + Log.Take();
        Sheet.Look.Invoke();
        HResult += ' a=' + Log.Take() + '|' + Sheet.LineCtl.Value() + '/' + Sheet.DocCtl.Value() + Log.Take();
        HResult += ' f=' + Log.GetFiltersSeen();
    end;

    // A: the OnValidate sets no filter at all
    [Test] procedure A_L_first() begin S(2, 3, 1, 1); Log.SetKind(1, 0); Go('o=O;R1-3;R1;|1/D2 s=V1x1;v1x1;R1-3;R1;|1/D2 a=R1;A1x1;see=1,2,3,;sel=1,;R1;R1-3;R1;|1/D2', ''); end;
    [Test] procedure A_L_later() begin S(2, 3, 2, 1); Log.SetKind(1, 0); Go('o=O;R1-3;R1;|2/D2 s=R2;V2x2;v2x2;R2-3;R2-1;|2/D2 a=R2;R2;A2x2;see=1,2,3,;sel=2,;R2;R2-3;R2-1;|2/D2', ''); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure A_W_first() begin S(1, 3, 1, 1); Log.SetKind(1, 0); Go('o=O;R1-3;R1;|1/D2 s=V1x1;v1x1;R1-3;R1;|1/D2 a=R1;A1x1;see=1,2,3,;sel=1,;R1;R1-3;R1;|1/D2', ''); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure A_W_later() begin S(1, 3, 2, 1); Log.SetKind(1, 0); Go('o=O;R2-3;R2-1;|2/D2 s=R2;V2x2;v2x2;R2-3;R2-1;|2/D2 a=R2;R2;A2x2;see=1,2,3,;sel=2,;R2;R2-3;R2-1;|2/D2', ''); end;

    // B: filter forms, List opened for edit on row 2 of 3
    [Test] procedure B_L_eq_kept() begin S(2, 3, 2, 1); Go('o=O;R1-3;R1;|2/D2 s=R2;V2x2;v2x2;R2-3;R2;|2/D2 a=R2;A2x2;see=2,3,;sel=2,;R2;R2-3;R2;|2/D2', 'Tag: M'); end;
    [Test] procedure B_L_eq_next() begin S(2, 3, 2, 2); Go('o=O;R1-3;R1;|2/D1 s=R2;V2x2;v2x2;R3;|3/D2 a=R3;A3x3;see=3,;sel=3,;R3;R3;|3/D2', 'Tag: M'); end;
    [Test] procedure B_L_eq_prev() begin S(2, 3, 2, 3); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;R1;|1/D2 a=R1;A1x1;see=1,;sel=1,;R1;R1;|1/D2', 'Tag: M'); end;
    [Test] procedure B_L_eq_none() begin S(2, 3, 2, 4); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;|0/ a=A0x0;see=;sel=;|0/', 'Tag: M'); end;
    [Test] procedure B_L_ge_kept() begin S(2, 3, 2, 1); F('>=M', 'M', 'A'); Go('o=O;R1-3;R1;|2/D2 s=R2;V2x2;v2x2;R2-3;R2;|2/D2 a=R2;A2x2;see=2,3,;sel=2,;R2;R2-3;R2;|2/D2', 'Tag: >=M'); end;
    [Test] procedure B_L_ge_next() begin S(2, 3, 2, 2); F('>=M', 'M', 'A'); Go('o=O;R1-3;R1;|2/D1 s=R2;V2x2;v2x2;R3;|3/D2 a=R3;A3x3;see=3,;sel=3,;R3;R3;|3/D2', 'Tag: >=M'); end;
    [Test] procedure B_L_ge_prev() begin S(2, 3, 2, 3); F('>=M', 'M', 'A'); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;R1;|1/D2 a=R1;A1x1;see=1,;sel=1,;R1;R1;|1/D2', 'Tag: >=M'); end;
    [Test] procedure B_L_ge_none() begin S(2, 3, 2, 4); F('>=M', 'M', 'A'); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;|0/ a=A0x0;see=;sel=;|0/', 'Tag: >=M'); end;
    [Test] procedure B_L_le_kept() begin S(2, 3, 2, 1); F('<=M', 'M', 'X'); Go('o=O;R1-3;R1;|2/D2 s=R2;V2x2;v2x2;R2-3;R2;|2/D2 a=R2;A2x2;see=2,3,;sel=2,;R2;R2-3;R2;|2/D2', 'Tag: <=M'); end;
    [Test] procedure B_L_le_next() begin S(2, 3, 2, 2); F('<=M', 'M', 'X'); Go('o=O;R1-3;R1;|2/D1 s=R2;V2x2;v2x2;R3;|3/D2 a=R3;A3x3;see=3,;sel=3,;R3;R3;|3/D2', 'Tag: <=M'); end;
    [Test] procedure B_L_le_prev() begin S(2, 3, 2, 3); F('<=M', 'M', 'X'); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;R1;|1/D2 a=R1;A1x1;see=1,;sel=1,;R1;R1;|1/D2', 'Tag: <=M'); end;
    [Test] procedure B_L_le_none() begin S(2, 3, 2, 4); F('<=M', 'M', 'X'); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;|0/ a=A0x0;see=;sel=;|0/', 'Tag: <=M'); end;
    [Test] procedure B_L_gt_kept() begin S(2, 3, 2, 1); F('>M', 'P', 'A'); Go('o=O;R1-3;R1;|2/D2 s=R2;V2x2;v2x2;R2-3;R2;|2/D2 a=R2;A2x2;see=2,3,;sel=2,;R2;R2-3;R2;|2/D2', 'Tag: >M'); end;
    [Test] procedure B_L_gt_next() begin S(2, 3, 2, 2); F('>M', 'P', 'A'); Go('o=O;R1-3;R1;|2/D1 s=R2;V2x2;v2x2;R3;|3/D2 a=R3;A3x3;see=3,;sel=3,;R3;R3;|3/D2', 'Tag: >M'); end;
    [Test] procedure B_L_gt_prev() begin S(2, 3, 2, 3); F('>M', 'P', 'A'); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;R1;|1/D2 a=R1;A1x1;see=1,;sel=1,;R1;R1;|1/D2', 'Tag: >M'); end;
    [Test] procedure B_L_gt_none() begin S(2, 3, 2, 4); F('>M', 'P', 'A'); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;|0/ a=A0x0;see=;sel=;|0/', 'Tag: >M'); end;
    [Test] procedure B_L_ne_kept() begin S(2, 3, 2, 1); F('<>X', 'M', 'X'); Go('o=O;R1-3;R1;|2/D2 s=R2;V2x2;v2x2;R2-3;R2;|2/D2 a=R2;A2x2;see=2,3,;sel=2,;R2;R2-3;R2;|2/D2', 'Tag: <>X'); end;
    [Test] procedure B_L_ne_next() begin S(2, 3, 2, 2); F('<>X', 'M', 'X'); Go('o=O;R1-3;R1;|2/D1 s=R2;V2x2;v2x2;R3;|3/D2 a=R3;A3x3;see=3,;sel=3,;R3;R3;|3/D2', 'Tag: <>X'); end;
    [Test] procedure B_L_ne_prev() begin S(2, 3, 2, 3); F('<>X', 'M', 'X'); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;R1;|1/D2 a=R1;A1x1;see=1,;sel=1,;R1;R1;|1/D2', 'Tag: <>X'); end;
    [Test] procedure B_L_ne_none() begin S(2, 3, 2, 4); F('<>X', 'M', 'X'); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;|0/ a=A0x0;see=;sel=;|0/', 'Tag: <>X'); end;
    [Test] procedure B_L_upto_kept() begin S(2, 3, 2, 1); F('..M', 'A', 'X'); Go('o=O;R1-3;R1;|2/D2 s=R2;V2x2;v2x2;R2-3;R2;|2/D2 a=R2;A2x2;see=2,3,;sel=2,;R2;R2-3;R2;|2/D2', 'Tag: ..M'); end;
    [Test] procedure B_L_upto_next() begin S(2, 3, 2, 2); F('..M', 'A', 'X'); Go('o=O;R1-3;R1;|2/D1 s=R2;V2x2;v2x2;R3;|3/D2 a=R3;A3x3;see=3,;sel=3,;R3;R3;|3/D2', 'Tag: ..M'); end;
    [Test] procedure B_L_upto_prev() begin S(2, 3, 2, 3); F('..M', 'A', 'X'); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;R1;|1/D2 a=R1;A1x1;see=1,;sel=1,;R1;R1;|1/D2', 'Tag: ..M'); end;
    [Test] procedure B_L_upto_none() begin S(2, 3, 2, 4); F('..M', 'A', 'X'); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;|0/ a=A0x0;see=;sel=;|0/', 'Tag: ..M'); end;
    [Test] procedure B_L_from_kept() begin S(2, 3, 2, 1); F('M..', 'P', 'A'); Go('o=O;R1-3;R1;|2/D2 s=R2;V2x2;v2x2;R2-3;R2;|2/D2 a=R2;A2x2;see=2,3,;sel=2,;R2;R2-3;R2;|2/D2', 'Tag: M..'); end;
    [Test] procedure B_L_from_next() begin S(2, 3, 2, 2); F('M..', 'P', 'A'); Go('o=O;R1-3;R1;|2/D1 s=R2;V2x2;v2x2;R3;|3/D2 a=R3;A3x3;see=3,;sel=3,;R3;R3;|3/D2', 'Tag: M..'); end;
    [Test] procedure B_L_from_prev() begin S(2, 3, 2, 3); F('M..', 'P', 'A'); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;R1;|1/D2 a=R1;A1x1;see=1,;sel=1,;R1;R1;|1/D2', 'Tag: M..'); end;
    [Test] procedure B_L_from_none() begin S(2, 3, 2, 4); F('M..', 'P', 'A'); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;|0/ a=A0x0;see=;sel=;|0/', 'Tag: M..'); end;
    [Test] procedure B_L_or_kept() begin S(2, 3, 2, 1); F('M|N', 'N', 'X'); Go('o=O;R1-3;R1;|2/D2 s=R2;V2x2;v2x2;R2-3;R2;|2/D2 a=R2;A2x2;see=2,3,;sel=2,;R2;R2-3;R2;|2/D2', 'Tag: M|N'); end;
    [Test] procedure B_L_or_next() begin S(2, 3, 2, 2); F('M|N', 'N', 'X'); Go('o=O;R1-3;R1;|2/D1 s=R2;V2x2;v2x2;R3;|3/D2 a=R3;A3x3;see=3,;sel=3,;R3;R3;|3/D2', 'Tag: M|N'); end;
    [Test] procedure B_L_or_prev() begin S(2, 3, 2, 3); F('M|N', 'N', 'X'); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;R1;|1/D2 a=R1;A1x1;see=1,;sel=1,;R1;R1;|1/D2', 'Tag: M|N'); end;
    [Test] procedure B_L_or_none() begin S(2, 3, 2, 4); F('M|N', 'N', 'X'); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;|0/ a=A0x0;see=;sel=;|0/', 'Tag: M|N'); end;
    [Test] procedure B_L_geor_kept() begin S(2, 3, 2, 1); F('>=P|A', 'P', 'B'); Go('o=O;R1-3;R1;|2/D2 s=R2;V2x2;v2x2;R2-3;R2;|2/D2 a=R2;A2x2;see=2,3,;sel=2,;R2;R2-3;R2;|2/D2', 'Tag: >=P|A'); end;
    [Test] procedure B_L_geor_next() begin S(2, 3, 2, 2); F('>=P|A', 'P', 'B'); Go('o=O;R1-3;R1;|2/D1 s=R2;V2x2;v2x2;R3;|3/D2 a=R3;A3x3;see=3,;sel=3,;R3;R3;|3/D2', 'Tag: >=P|A'); end;
    [Test] procedure B_L_geor_prev() begin S(2, 3, 2, 3); F('>=P|A', 'P', 'B'); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;R1;|1/D2 a=R1;A1x1;see=1,;sel=1,;R1;R1;|1/D2', 'Tag: >=P|A'); end;
    [Test] procedure B_L_geor_none() begin S(2, 3, 2, 4); F('>=P|A', 'P', 'B'); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;|0/ a=A0x0;see=;sel=;|0/', 'Tag: >=P|A'); end;
    [Test] procedure B_L_wild_kept() begin S(2, 3, 2, 1); F('M*', 'MA', 'A'); Go('o=O;R1-3;R1;|2/D2 s=R2;V2x2;v2x2;R2-3;R2;|2/D2 a=R2;A2x2;see=2,3,;sel=2,;R2;R2-3;R2;|2/D2', 'Tag: M*'); end;
    [Test] procedure B_L_wild_next() begin S(2, 3, 2, 2); F('M*', 'MA', 'A'); Go('o=O;R1-3;R1;|2/D1 s=R2;V2x2;v2x2;R3;|3/D2 a=R3;A3x3;see=3,;sel=3,;R3;R3;|3/D2', 'Tag: M*'); end;
    [Test] procedure B_L_wild_prev() begin S(2, 3, 2, 3); F('M*', 'MA', 'A'); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;R1;|1/D2 a=R1;A1x1;see=1,;sel=1,;R1;R1;|1/D2', 'Tag: M*'); end;
    [Test] procedure B_L_wild_none() begin S(2, 3, 2, 4); F('M*', 'MA', 'A'); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;|0/ a=A0x0;see=;sel=;|0/', 'Tag: M*'); end;
    [Test] procedure B_L_andne_kept() begin S(2, 3, 2, 1); F('A..P&<>M', 'B', 'M'); Go('o=O;R1-3;R1;|2/D2 s=R2;V2x2;v2x2;R2-3;R2;|2/D2 a=R2;A2x2;see=2,3,;sel=2,;R2;R2-3;R2;|2/D2', 'Tag: A..P&<>M'); end;
    [Test] procedure B_L_andne_next() begin S(2, 3, 2, 2); F('A..P&<>M', 'B', 'M'); Go('o=O;R1-3;R1;|2/D1 s=R2;V2x2;v2x2;R3;|3/D2 a=R3;A3x3;see=3,;sel=3,;R3;R3;|3/D2', 'Tag: A..P&<>M'); end;
    [Test] procedure B_L_andne_prev() begin S(2, 3, 2, 3); F('A..P&<>M', 'B', 'M'); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;R1;|1/D2 a=R1;A1x1;see=1,;sel=1,;R1;R1;|1/D2', 'Tag: A..P&<>M'); end;
    [Test] procedure B_L_andne_none() begin S(2, 3, 2, 4); F('A..P&<>M', 'B', 'M'); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;|0/ a=A0x0;see=;sel=;|0/', 'Tag: A..P&<>M'); end;

    // B on the modal Worksheet
    [Test] [HandlerFunctions('SheetHandler')] procedure B_W_eq_kept() begin S(1, 3, 2, 1); Go('o=O;R2-3;R2-1;|2/D2 s=R2;V2x2;v2x2;R2-3;R2;|2/D2 a=R2;A2x2;see=2,3,;sel=2,;R2;R2-3;R2;|2/D2', 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure B_W_eq_next() begin S(1, 3, 2, 2); Go('o=O;R2-3;R2-1;|2/D1 s=R2;V2x2;v2x2;R3;|3/D2 a=R3;A3x3;see=3,;sel=3,;R3;R3;|3/D2', 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure B_W_eq_prev() begin S(1, 3, 2, 3); Go('o=O;R2-3;R2-1;|2/D3 s=R2;V2x2;v2x2;R1;|1/D2 a=R1;A1x1;see=1,;sel=1,;R1;R1;|1/D2', 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure B_W_eq_none() begin S(1, 3, 2, 4); Go('o=O;R2-3;R2-1;|2/D3 s=R2;V2x2;v2x2;|/ a=A0x0;see=;sel=;|/', 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure B_W_ge_next() begin S(1, 3, 2, 2); F('>=M', 'M', 'A'); Go('o=O;R2-3;R2-1;|2/D1 s=R2;V2x2;v2x2;R3;|3/D2 a=R3;A3x3;see=3,;sel=3,;R3;R3;|3/D2', 'Tag: >=M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure B_W_le_prev() begin S(1, 3, 2, 3); F('<=M', 'M', 'X'); Go('o=O;R2-3;R2-1;|2/D3 s=R2;V2x2;v2x2;R1;|1/D2 a=R1;A1x1;see=1,;sel=1,;R1;R1;|1/D2', 'Tag: <=M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure B_W_gt_none() begin S(1, 3, 2, 4); F('>M', 'P', 'A'); Go('o=O;R2-3;R2-1;|2/D3 s=R2;V2x2;v2x2;|/ a=A0x0;see=;sel=;|/', 'Tag: >M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure B_W_ne_next() begin S(1, 3, 2, 2); F('<>X', 'M', 'X'); Go('o=O;R2-3;R2-1;|2/D1 s=R2;V2x2;v2x2;R3;|3/D2 a=R3;A3x3;see=3,;sel=3,;R3;R3;|3/D2', 'Tag: <>X'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure B_W_upto_prev() begin S(1, 3, 2, 3); F('..M', 'A', 'X'); Go('o=O;R2-3;R2-1;|2/D3 s=R2;V2x2;v2x2;R1;|1/D2 a=R1;A1x1;see=1,;sel=1,;R1;R1;|1/D2', 'Tag: ..M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure B_W_from_next() begin S(1, 3, 2, 2); F('M..', 'P', 'A'); Go('o=O;R2-3;R2-1;|2/D1 s=R2;V2x2;v2x2;R3;|3/D2 a=R3;A3x3;see=3,;sel=3,;R3;R3;|3/D2', 'Tag: M..'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure B_W_or_prev() begin S(1, 3, 2, 3); F('M|N', 'N', 'X'); Go('o=O;R2-3;R2-1;|2/D3 s=R2;V2x2;v2x2;R1;|1/D2 a=R1;A1x1;see=1,;sel=1,;R1;R1;|1/D2', 'Tag: M|N'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure B_W_geor_none() begin S(1, 3, 2, 4); F('>=P|A', 'P', 'B'); Go('o=O;R2-3;R2-1;|2/D3 s=R2;V2x2;v2x2;|/ a=A0x0;see=;sel=;|/', 'Tag: >=P|A'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure B_W_wild_next() begin S(1, 3, 2, 2); F('M*', 'MA', 'A'); Go('o=O;R2-3;R2-1;|2/D1 s=R2;V2x2;v2x2;R3;|3/D2 a=R3;A3x3;see=3,;sel=3,;R3;R3;|3/D2', 'Tag: M*'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure B_W_andne_prev() begin S(1, 3, 2, 3); F('A..P&<>M', 'B', 'M'); Go('o=O;R2-3;R2-1;|2/D3 s=R2;V2x2;v2x2;R1;|1/D2 a=R1;A1x1;see=1,;sel=1,;R1;R1;|1/D2', 'Tag: A..P&<>M'); end;

    // C: List that OnOpenPage leaves on row 3 of 5
    [Test] procedure C_nogo_kept() begin Late(1, 3, 0); Go('o=O;R3-5;R3-1;|3/D2 s=R3;V3x3;v3x3;R3-5;R3;|3/D2 a=R3;A3x3;see=3,4,5,;sel=3,;R3;R3-5;R3;|3/D2', 'Tag: M'); end;
    [Test] procedure C_nogo_next() begin Late(2, 3, 0); Go('o=O;R3-5;R3-1;|3/D1 s=R3;V3x3;v3x3;R4-5;R4;|4/D2 a=R4;A4x4;see=4,5,;sel=4,;R4;R4-5;R4;|4/D2', 'Tag: M'); end;
    [Test] procedure C_nogo_prev() begin Late(3, 3, 0); Go('o=O;R3-5;R3-1;|3/D3 s=R3;V3x3;v3x3;R2-1;|2/D2 a=R2;R2;A2x2;see=1,2,;sel=2,;R2;R2-1;|2/D2', 'Tag: M'); end;
    [Test] procedure C_nogo_none() begin Late(4, 3, 0); Go('o=O;R3-5;R3-1;|3/D3 s=R3;V3x3;v3x3;|0/ a=A0x0;see=;sel=;|0/', 'Tag: M'); end;
    [Test] procedure C_gofirst_kept() begin Late(1, 1, 1); Go('o=O;R3-5;R3-1;|1/D2 s=V1x1;v1x1;R1-5;R1;|1/D2 a=R1;A1x1;see=1,2,3,4,5,;sel=1,;R1;R1-5;R1;|1/D2', 'Tag: M'); end;
    [Test] procedure C_gofirst_next() begin Late(2, 1, 1); Go('o=O;R3-5;R3-1;|1/D1 s=V1x1;v1x1;R2-5;R2;|2/D2 a=R2;A2x2;see=2,3,4,5,;sel=2,;R2;R2-5;R2;|2/D2', 'Tag: M'); end;
    [Test] procedure C_gofirst_none() begin Late(4, 1, 1); Go('o=O;R3-5;R3-1;|1/D3 s=V1x1;v1x1;|0/ a=A0x0;see=;sel=;|0/', 'Tag: M'); end;
    [Test] procedure C_golater_kept() begin Late(1, 4, 4); Go('o=O;R3-5;R3-1;|4/D2 s=R4;V4x4;v4x4;R4-5;R4;|4/D2 a=R4;A4x4;see=4,5,;sel=4,;R4;R4-5;R4;|4/D2', 'Tag: M'); end;
    [Test] procedure C_golater_next() begin Late(2, 4, 4); Go('o=O;R3-5;R3-1;|4/D1 s=R4;V4x4;v4x4;R5;|5/D2 a=R5;A5x5;see=5,;sel=5,;R5;R5;|5/D2', 'Tag: M'); end;
    [Test] procedure C_golater_prev() begin Late(3, 4, 4); Go('o=O;R3-5;R3-1;|4/D3 s=R4;V4x4;v4x4;R3-1;|3/D2 a=R3;R3;A3x3;see=1,2,3,;sel=3,;R3;R3-1;|3/D2', 'Tag: M'); end;
    [Test] procedure C_golater_none() begin Late(4, 4, 4); Go('o=O;R3-5;R3-1;|4/D3 s=R4;V4x4;v4x4;|0/ a=A0x0;see=;sel=;|0/', 'Tag: M'); end;

    // D: List opened for view
    [Test] procedure D_first_kept() begin S(2, 3, 1, 1); View := true; Go('o=O;R1-3;R1;|1/D2 s=V1x1;v1x1;R1-3;R1;|1/D2 a=R1;A1x1;see=1,2,3,;sel=1,;R1;R1-3;R1;|1/D2', 'Tag: M'); end;
    [Test] procedure D_first_next() begin S(2, 3, 1, 2); View := true; Go('o=O;R1-3;R1;|1/D1 s=V1x1;v1x1;R2-3;R2;|2/D2 a=R2;A2x2;see=2,3,;sel=2,;R2;R2-3;R2;|2/D2', 'Tag: M'); end;
    [Test] procedure D_first_none() begin S(2, 3, 1, 4); View := true; Go('o=O;R1-3;R1;|1/D3 s=V1x1;v1x1;|/ a=A0x0;see=;sel=;|/', 'Tag: M'); end;
    [Test] procedure D_goto_kept() begin S(2, 3, 2, 1); View := true; Go('o=O;R1-3;R1;|2/D2 s=R2;V2x2;v2x2;R2-3;R2;|2/D2 a=R2;A2x2;see=2,3,;sel=2,;R2;R2-3;R2;|2/D2', 'Tag: M'); end;
    [Test] procedure D_goto_next() begin S(2, 3, 2, 2); View := true; Go('o=O;R1-3;R1;|2/D1 s=R2;V2x2;v2x2;R3;|3/D2 a=R3;A3x3;see=3,;sel=3,;R3;R3;|3/D2', 'Tag: M'); end;
    [Test] procedure D_goto_prev() begin S(2, 3, 2, 3); View := true; Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;R1;|1/D2 a=R1;A1x1;see=1,;sel=1,;R1;R1;|1/D2', 'Tag: M'); end;
    [Test] procedure D_goto_none() begin S(2, 3, 2, 4); View := true; Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;|/ a=A0x0;see=;sel=;|/', 'Tag: M'); end;
    [Test] procedure D_added_kept() begin S(2, 3, 2, 1); View := true; Log.Switch('PRE'); Go('o=O;R1-3;R1;|2/D2 s=R2;V2x2;v2x2;R2-3;R2;|2/D2 a=R2;A2x2;see=2,3,;sel=2,;R2;R2-3;R2;|2/D2', 'Line No.: 1..99, Tag: M'); end;
    [Test] procedure D_added_next() begin S(2, 3, 2, 2); View := true; Log.Switch('PRE'); Go('o=O;R1-3;R1;|2/D1 s=R2;V2x2;v2x2;R3;|3/D2 a=R3;A3x3;see=3,;sel=3,;R3;R3;|3/D2', 'Line No.: 1..99, Tag: M'); end;
    [Test] procedure D_added_prev() begin S(2, 3, 2, 3); View := true; Log.Switch('PRE'); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;R1;|1/D2 a=R1;A1x1;see=1,;sel=1,;R1;R1;|1/D2', 'Line No.: 1..99, Tag: M'); end;
    [Test] procedure D_added_none() begin S(2, 3, 2, 4); View := true; Log.Switch('PRE'); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;|/ a=A0x0;see=;sel=;|/', 'Line No.: 1..99, Tag: M'); end;
    [Test] procedure D_range_kept() begin S(2, 3, 2, 1); View := true; Log.SetKind(1, 3); Go('o=O;R1-3;R1;|2/D2 s=R2;V2x2;v2x2;R2-3;R2;|2/D2 a=R2;A2x2;see=2,3,;sel=2,;R2;R2-3;R2;|2/D2', 'Tag: B..O'); end;
    [Test] procedure D_range_next() begin S(2, 3, 2, 2); View := true; Log.SetKind(1, 3); Go('o=O;R1-3;R1;|2/D1 s=R2;V2x2;v2x2;R3;|3/D2 a=R3;A3x3;see=3,;sel=3,;R3;R3;|3/D2', 'Tag: B..O'); end;
    [Test] procedure D_range_prev() begin S(2, 3, 2, 3); View := true; Log.SetKind(1, 3); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;R1;|1/D2 a=R1;A1x1;see=1,;sel=1,;R1;R1;|1/D2', 'Tag: B..O'); end;
    [Test] procedure D_range_none() begin S(2, 3, 2, 4); View := true; Log.SetKind(1, 3); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;|/ a=A0x0;see=;sel=;|/', 'Tag: B..O'); end;
    [Test] procedure D_midkey_kept() begin S(2, 3, 2, 1); View := true; Log.SetKind(1, 2); Go('o=O;R1-3;R1;|2/D2 s=R2;V2x2;v2x2;R2-3;R2;|2/D2 a=R2;A2x2;see=2,3,;sel=2,;R2;R2-3;R2;|2/D2', 'Document No.: D2'); end;
    [Test] procedure D_midkey_next() begin S(2, 3, 2, 2); View := true; Log.SetKind(1, 2); Go('o=O;R1-3;R1;|2/D1 s=R2;V2x2;v2x2;R3;|3/D2 a=R3;A3x3;see=3,;sel=3,;R3;R3;|3/D2', 'Document No.: D2'); end;
    [Test] procedure D_midkey_prev() begin S(2, 3, 2, 3); View := true; Log.SetKind(1, 2); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;R1;|1/D2 a=R1;A1x1;see=1,;sel=1,;R1;R1;|1/D2', 'Document No.: D2'); end;
    [Test] procedure D_midkey_none() begin S(2, 3, 2, 4); View := true; Log.SetKind(1, 2); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;|/ a=A0x0;see=;sel=;|/', 'Document No.: D2'); end;

    // E: Blob in the source and CurrPage.Editable := true
    [Test] procedure E_base_kept() begin S(4, 3, 2, 1); Log.Switch('EDIT'); Go('o=O;R1-3;R1;|2/D2 s=R2;V2x2;v2x2;R2-3;R2;|2/D2 a=R2;A2x2;b=;R2;R2-3;R2;|2/D2', 'Tag: M'); end;
    [Test] procedure E_base_next() begin S(4, 3, 2, 2); Log.Switch('EDIT'); Go('o=O;R1-3;R1;|2/D1 s=R2;V2x2;v2x2;R3;|3/D2 a=R3;A3x3;b=;R3;R3;|3/D2', 'Tag: M'); end;
    [Test] procedure E_base_prev() begin S(4, 3, 2, 3); Log.Switch('EDIT'); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;R1;|1/D2 a=R1;A1x1;b=;R1;R1;|1/D2', 'Tag: M'); end;
    [Test] procedure E_base_none() begin S(4, 3, 2, 4); Log.Switch('EDIT'); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;|0/ a=A0x0;b=;|0/', 'Tag: M'); end;
    [Test] procedure E_onnew_kept() begin S(5, 3, 2, 1); Go('o=O;R1-3;R1;|2/D2 s=R2;V2x2;v2x2;R2-3;R2;|2/D2 a=R2;A2x2;R2;R2-3;R2;|2/D2', 'Tag: M'); end;
    [Test] procedure E_onnew_next() begin S(5, 3, 2, 2); Go('o=O;R1-3;R1;|2/D1 s=R2;V2x2;v2x2;R3;|3/D2 a=R3;A3x3;R3;R3;|3/D2', 'Tag: M'); end;
    [Test] procedure E_onnew_prev() begin S(5, 3, 2, 3); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;R1;|1/D2 a=R1;A1x1;R1;R1;|1/D2', 'Tag: M'); end;
    [Test] procedure E_onnew_none() begin S(5, 3, 2, 4); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;N;N;|0/ a=A0x0;N;N;|0/', 'Tag: M'); end;
    [Test] procedure E_curr_kept() begin S(6, 3, 2, 1); Go('o=O;R1-3;R1;R1;C1;R2;R2;C2;|2/D2 s=V2x2;v2x2;R2-3;R2;R2;C2;|2/D2 a=R2;A2x2;R2;R2-3;R2;R2;C2;|2/D2', 'Tag: M'); end;
    [Test] procedure E_curr_next() begin S(6, 3, 2, 2); Go('o=O;R1-3;R1;R1;C1;R2;R2;C2;|2/D1 s=V2x2;v2x2;R3;R3;C3;|3/D2 a=R3;A3x3;R3;R3;R3;C3;|3/D2', 'Tag: M'); end;
    [Test] procedure E_curr_prev() begin S(6, 3, 2, 3); Go('o=O;R1-3;R1;R1;C1;R2;R2;C2;|2/D3 s=V2x2;v2x2;R1;R1;C1;|1/D2 a=R1;A1x1;R1;R1;R1;C1;|1/D2', 'Tag: M'); end;
    [Test] procedure E_curr_none() begin S(6, 3, 2, 4); Go('o=O;R1-3;R1;R1;C1;R2;R2;C2;|2/D3 s=V2x2;v2x2;C0;C0;|0/ a=A0x0;C0;C0;|0/', 'Tag: M'); end;
    [Test] procedure E_update_kept() begin S(4, 3, 2, 1); Log.Switch('EDIT'); Log.Switch('UPDATE'); Go('o=O;R1-3;R1;|2/D2 s=R2;V2x2;v2x2;R2-3;R2;|2/D2 a=R2;A2x2;b=;R2;R2-3;R2;|2/D2', 'Tag: M'); end;
    [Test] procedure E_update_next() begin S(4, 3, 2, 2); Log.Switch('EDIT'); Log.Switch('UPDATE'); Go('o=O;R1-3;R1;|2/D1 s=R2;V2x2;v2x2;R3;|3/D2 a=R3;A3x3;b=;R3;R3;|3/D2', 'Tag: M'); end;
    [Test] procedure E_update_prev() begin S(4, 3, 2, 3); Log.Switch('EDIT'); Log.Switch('UPDATE'); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;R1;|1/D2 a=R1;A1x1;b=;R1;R1;|1/D2', 'Tag: M'); end;
    [Test] procedure E_update_none() begin S(4, 3, 2, 4); Log.Switch('EDIT'); Log.Switch('UPDATE'); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;|0/ a=A0x0;b=;|0/', 'Tag: M'); end;
    [Test] procedure E_save_kept() begin S(4, 3, 2, 1); Log.Switch('EDIT'); Log.Switch('SAVE'); Go('o=O;R1-3;R1;|2/D2 s=R2;V2x2;v2x2;R2-3;R2;|2/D2 a=R2;A2x2;b=;R2;R2-3;R2;|2/D2', 'Tag: M'); end;
    [Test] procedure E_save_next() begin S(4, 3, 2, 2); Log.Switch('EDIT'); Log.Switch('SAVE'); Go('o=O;R1-3;R1;|2/D1 s=R2;V2x2;v2x2;R3;|3/D2 a=R3;A3x3;b=;R3;R3;|3/D2', 'Tag: M'); end;
    [Test] procedure E_save_prev() begin S(4, 3, 2, 3); Log.Switch('EDIT'); Log.Switch('SAVE'); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;R1;|1/D2 a=R1;A1x1;b=;R1;R1;|1/D2', 'Tag: M'); end;
    [Test] procedure E_save_none() begin S(4, 3, 2, 4); Log.Switch('EDIT'); Log.Switch('SAVE'); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;|0/ a=A0x0;b=;|0/', 'Tag: M'); end;
    [Test] procedure E_view_kept() begin S(4, 3, 2, 1); Log.Switch('EDIT'); View := true; Go('o=O;R1-3;R1;|2/D2 s=R2;V2x2;v2x2;R2-3;R2;|2/D2 a=R2;A2x2;b=;R2;R2-3;R2;|2/D2', 'Tag: M'); end;
    [Test] procedure E_view_next() begin S(4, 3, 2, 2); Log.Switch('EDIT'); View := true; Go('o=O;R1-3;R1;|2/D1 s=R2;V2x2;v2x2;R3;|3/D2 a=R3;A3x3;b=;R3;R3;|3/D2', 'Tag: M'); end;
    [Test] procedure E_view_prev() begin S(4, 3, 2, 3); Log.Switch('EDIT'); View := true; Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;R1;|1/D2 a=R1;A1x1;b=;R1;R1;|1/D2', 'Tag: M'); end;
    [Test] procedure E_view_none() begin S(4, 3, 2, 4); Log.Switch('EDIT'); View := true; Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;|/ a=A0x0;b=;|/', 'Tag: M'); end;

    // F: the OnValidate writes the Blob of Rec and does not call Modify
    [Test] procedure F_L_kept() begin S(4, 3, 2, 1); Log.Switch('BLOB'); Go('o=O;R1-3;R1;|2/D2 s=R2;V2x2;v2x2;R2-3;R2;|2/D2 a=R2;A2x2;b=;R2;R2-3;R2;|2/D2', 'Tag: M'); end;
    [Test] procedure F_L_next() begin S(4, 3, 2, 2); Log.Switch('BLOB'); Go('o=O;R1-3;R1;|2/D1 s=R2;V2x2;v2x2;R3;|3/D2 a=R3;A3x3;b=;R3;R3;|3/D2', 'Tag: M'); end;
    [Test] procedure F_L_prev() begin S(4, 3, 2, 3); Log.Switch('BLOB'); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;R1;|1/D2 a=R1;A1x1;b=;R1;R1;|1/D2', 'Tag: M'); end;
    [Test] procedure F_L_none() begin S(4, 3, 2, 4); Log.Switch('BLOB'); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;|0/ a=A0x0;b=;|0/', 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetBHandler')] procedure F_W_kept() begin S(3, 3, 2, 1); Log.Switch('BLOB'); Go('o=O;R2-3;R2-1;|2/D2 s=R2;V2x2;v2x2;R2-3;R2;|2/D2 a=R2;A2x2;b=;R2;R2-3;R2;|2/D2', 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetBHandler')] procedure F_W_next() begin S(3, 3, 2, 2); Log.Switch('BLOB'); Go('o=O;R2-3;R2-1;|2/D1 s=R2;V2x2;v2x2;R3;|3/D2 a=R3;A3x3;b=;R3;R3;|3/D2', 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetBHandler')] procedure F_W_prev() begin S(3, 3, 2, 3); Log.Switch('BLOB'); Go('o=O;R2-3;R2-1;|2/D3 s=R2;V2x2;v2x2;R1;|1/D2 a=R1;A1x1;b=;R1;R1;|1/D2', 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetBHandler')] procedure F_W_none() begin S(3, 3, 2, 4); Log.Switch('BLOB'); Go('o=O;R2-3;R2-1;|2/D3 s=R2;V2x2;v2x2;|/ a=A0x0;b=;|/', 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetBHandler')] procedure F_Wplain_kept() begin S(3, 3, 2, 1); Go('o=O;R2-3;R2-1;|2/D2 s=R2;V2x2;v2x2;R2-3;R2;|2/D2 a=R2;A2x2;b=;R2;R2-3;R2;|2/D2', 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetBHandler')] procedure F_Wplain_next() begin S(3, 3, 2, 2); Go('o=O;R2-3;R2-1;|2/D1 s=R2;V2x2;v2x2;R3;|3/D2 a=R3;A3x3;b=;R3;R3;|3/D2', 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetBHandler')] procedure F_Wplain_prev() begin S(3, 3, 2, 3); Go('o=O;R2-3;R2-1;|2/D3 s=R2;V2x2;v2x2;R1;|1/D2 a=R1;A1x1;b=;R1;R1;|1/D2', 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetBHandler')] procedure F_Wplain_none() begin S(3, 3, 2, 4); Go('o=O;R2-3;R2-1;|2/D3 s=R2;V2x2;v2x2;|/ a=A0x0;b=;|/', 'Tag: M'); end;

    // G: 41 and 60 rows
    [Test] procedure G_L41_kept() begin S(2, 41, 20, 1); Go('o=O;R1-20;R1;R19-40;|20/D2 s=R20;V20x20;v20x20;R20-39;R20;|20/D2 a=R20;A20x20;see=20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,;sel=20,;R20;R20-39;R20;|20/D2', 'Tag: M'); end;
    [Test] procedure G_L41_next() begin S(2, 41, 20, 2); Go('o=O;R1-20;R1;R19-40;|20/D1 s=R20;V20x20;v20x20;R21-40;R21;|21/D2 a=R21;A21x21;see=21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,;sel=21,;R21;R21-40;R21;|21/D2', 'Tag: M'); end;
    [Test] procedure G_L41_prev() begin S(2, 41, 20, 3); Go('o=O;R1-20;R1;R19-40;|20/D3 s=R20;V20x20;v20x20;R19-1;|19/D2 a=R19;R19;A19x19;see=1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,;sel=19,;R19;R19-1;|19/D2', 'Tag: M'); end;
    [Test] procedure G_L41_none() begin S(2, 41, 20, 4); Go('o=O;R1-20;R1;R19-40;|20/D3 s=R20;V20x20;v20x20;|0/ a=A0x0;see=;sel=;|0/', 'Tag: M'); end;
    [Test] procedure G_L60_kept() begin S(2, 60, 30, 1); Go('o=O;R1-20;R1;R19-40;|30/D2 s=R30;V30x30;v30x30;R30-49;R30;|30/D2 a=R30;A30x30;see=30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,;sel=30,;R30;R30-49;R30;|30/D2', 'Tag: M'); end;
    [Test] procedure G_L60_next() begin S(2, 60, 30, 2); Go('o=O;R1-20;R1;R19-40;|30/D1 s=R30;V30x30;v30x30;R31-50;R31;|31/D2 a=R31;A31x31;see=31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,;sel=31,;R31;R31-50;R31;|31/D2', 'Tag: M'); end;
    [Test] procedure G_L60_prev() begin S(2, 60, 30, 3); Go('o=O;R1-20;R1;R19-40;|30/D3 s=R30;V30x30;v30x30;R29-9;|29/D2 a=R29;R29;A29x29;see=1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,;sel=29,;R29;R29-9;R29;R9-1;|29/D2', 'Tag: M'); end;
    [Test] procedure G_L60_none() begin S(2, 60, 30, 4); Go('o=O;R1-20;R1;R19-40;|30/D3 s=R30;V30x30;v30x30;|0/ a=A0x0;see=;sel=;|0/', 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure G_W41_kept() begin S(1, 41, 20, 1); Go('o=O;R20-39;R20-1;|20/D2 s=R20;V20x20;v20x20;R20-39;R20;|20/D2 a=R20;A20x20;see=20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,;sel=20,;R20;R20-39;R20;|20/D2', 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure G_W41_next() begin S(1, 41, 20, 2); Go('o=O;R20-39;R20-1;|20/D1 s=R20;V20x20;v20x20;R21-40;R21;|21/D2 a=R21;A21x21;see=21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,;sel=21,;R21;R21-40;R21;|21/D2', 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure G_W41_prev() begin S(1, 41, 20, 3); Go('o=O;R20-39;R20-1;|20/D3 s=R20;V20x20;v20x20;R19-1;|19/D2 a=R19;R19;A19x19;see=1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,;sel=19,;R19;R19-1;|19/D2', 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure G_W41_none() begin S(1, 41, 20, 4); Go('o=O;R20-39;R20-1;|20/D3 s=R20;V20x20;v20x20;|/ a=A0x0;see=;sel=;|/', 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure G_W60_kept() begin S(1, 60, 30, 1); Go('o=O;R30-49;R30-10;|30/D2 s=R30;V30x30;v30x30;R30-49;R30;|30/D2 a=R30;A30x30;see=30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,;sel=30,;R30;R30-49;R30;|30/D2', 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure G_W60_next() begin S(1, 60, 30, 2); Go('o=O;R30-49;R30-10;|30/D1 s=R30;V30x30;v30x30;R31-50;R31;|31/D2 a=R31;A31x31;see=31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,;sel=31,;R31;R31-50;R31;|31/D2', 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure G_W60_prev() begin S(1, 60, 30, 3); Go('o=O;R30-49;R30-10;|30/D3 s=R30;V30x30;v30x30;R29-9;|29/D2 a=R29;R29;A29x29;see=1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,;sel=29,;R29;R29-9;|29/D2', 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure G_W60_none() begin S(1, 60, 30, 4); Go('o=O;R30-49;R30-10;|30/D3 s=R30;V30x30;v30x30;|/ a=A0x0;see=;sel=;|/', 'Tag: M'); end;

    // H: two filters from the first row of five; dt = Document No. first, then Tag; td = the other order
    [Test] [HandlerFunctions('SheetHandler')] procedure H_dt_keep_keep() begin Two(true, 1, 4, 1, 2); Go('o=O;R1-5;R1;|1/D2 s=V1x1;v1x1;R1-4;R1;|1/D2 s=V1x1;v1x1;R1-2;R1;|1/D2 a=R1;A1x1;see=1,2,;sel=1,;R1;R1-2;R1;|1/D2', 'Document No.: D2, Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure H_dt_keep_next() begin Two(true, 1, 4, 2, 4); Go('o=O;R1-5;R1;|1/D2 s=V1x1;v1x1;R1-4;R1;|1/D2 s=V1x1;v1x1;R2-4;R2;|2/D2 a=R2;A2x2;see=2,3,4,;sel=2,;R2;R2-4;R2;|2/D2', 'Document No.: D2, Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure H_dt_keep_none() begin Two(true, 1, 4, 5, 5); Go('o=O;R1-5;R1;|1/D2 s=V1x1;v1x1;R1-4;R1;|1/D2 s=V1x1;v1x1;|/ a=A0x0;see=;sel=;|/', 'Document No.: D2, Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure H_dt_next_keep() begin Two(true, 3, 5, 3, 5); Go('o=O;R1-5;R1;|1/D1 s=V1x1;v1x1;R3-5;R3;|3/D2 s=V3x3;v3x3;R3-5;R3;|3/D2 a=R3;A3x3;see=3,4,5,;sel=3,;R3;R3-5;R3;|3/D2', 'Document No.: D2, Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure H_dt_next_next() begin Two(true, 3, 5, 4, 5); Go('o=O;R1-5;R1;|1/D1 s=V1x1;v1x1;R3-5;R3;|3/D2 s=V3x3;v3x3;R4-5;R4;|4/D2 a=R4;A4x4;see=4,5,;sel=4,;R4;R4-5;R4;|4/D2', 'Document No.: D2, Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure H_dt_next_none() begin Two(true, 3, 5, 1, 1); Go('o=O;R1-5;R1;|1/D1 s=V1x1;v1x1;R3-5;R3;|3/D2 s=V3x3;v3x3;|/ a=A0x0;see=;sel=;|/', 'Document No.: D2, Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure H_td_keep_keep() begin Two(false, 1, 2, 1, 4); Go('o=O;R1-5;R1;|1/D2 s=V1x1;v1x1;R1-4;R1;|1/D2 s=V1x1;v1x1;R1-2;R1;|1/D2 a=R1;A1x1;see=1,2,;sel=1,;R1;R1-2;R1;|1/D2', 'Document No.: D2, Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure H_td_keep_next() begin Two(false, 2, 4, 1, 4); Go('o=O;R1-5;R1;|1/D1 s=V1x1;v1x1;R1-4;R1;|1/D1 s=V1x1;v1x1;R2-4;R2;|2/D2 a=R2;A2x2;see=2,3,4,;sel=2,;R2;R2-4;R2;|2/D2', 'Document No.: D2, Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure H_td_keep_none() begin Two(false, 5, 5, 1, 4); Go('o=O;R1-5;R1;|1/D1 s=V1x1;v1x1;R1-4;R1;|1/D1 s=V1x1;v1x1;|/ a=A0x0;see=;sel=;|/', 'Document No.: D2, Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure H_td_next_keep() begin Two(false, 3, 5, 3, 5); Go('o=O;R1-5;R1;|1/D1 s=V1x1;v1x1;R3-5;R3;|3/D2 s=V3x3;v3x3;R3-5;R3;|3/D2 a=R3;A3x3;see=3,4,5,;sel=3,;R3;R3-5;R3;|3/D2', 'Document No.: D2, Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure H_td_next_next() begin Two(false, 4, 5, 3, 5); Go('o=O;R1-5;R1;|1/D1 s=V1x1;v1x1;R3-5;R3;|3/D1 s=V3x3;v3x3;R4-5;R4;|4/D2 a=R4;A4x4;see=4,5,;sel=4,;R4;R4-5;R4;|4/D2', 'Document No.: D2, Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure H_td_next_none() begin Two(false, 1, 1, 3, 5); Go('o=O;R1-5;R1;|1/D2 s=V1x1;v1x1;R3-5;R3;|3/D3 s=V3x3;v3x3;|/ a=A0x0;see=;sel=;|/', 'Document No.: D2, Tag: M'); end;

    // I: SetSelectionFilter's destination
    [Test] procedure I_L_kept() begin S(2, 3, 2, 1); Log.Switch('DEST'); Go('o=O;R1-3;R1;|2/D2 s=R2;V2x2;v2x2;R2-3;R2;|2/D2 a=R2;A2x2;d=Doc Type: 1, Document No.: D2, Line No.: 2/No/1;see=2,3,;sel=2,;R2;R2-3;R2;|2/D2', 'Tag: M'); end;
    [Test] procedure I_L_none() begin S(2, 3, 2, 4); Log.Switch('DEST'); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;|0/ a=A0x0;d=Doc Type: 0, Document No.: '''', Line No.: 0/No/0;see=;sel=;|0/', 'Tag: M'); end;
    [Test] procedure I_L_none_update() begin S(2, 3, 2, 4); Log.Switch('DEST'); Log.Switch('UPDATE'); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;|0/ a=A0x0;d=Doc Type: 0, Document No.: '''', Line No.: 0/No/0;see=;sel=;|0/', 'Tag: M'); end;
    [Test] procedure I_L_none_save() begin S(2, 3, 2, 4); Log.Switch('DEST'); Log.Switch('SAVE'); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;|0/ a=A0x0;d=Doc Type: 0, Document No.: '''', Line No.: 0/No/0;see=;sel=;|0/', 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure I_W_kept() begin S(1, 3, 2, 1); Log.Switch('DEST'); Go('o=O;R2-3;R2-1;|2/D2 s=R2;V2x2;v2x2;R2-3;R2;|2/D2 a=R2;A2x2;d=Doc Type: 1, Document No.: D2, Line No.: 2/No/1;see=2,3,;sel=2,;R2;R2-3;R2;|2/D2', 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure I_W_none() begin S(1, 3, 2, 4); Log.Switch('DEST'); Go('o=O;R2-3;R2-1;|2/D3 s=R2;V2x2;v2x2;|/ a=A0x0;d=Doc Type: 0, Document No.: '''', Line No.: 0/No/0;see=;sel=;|/', 'Tag: M'); end;

    // J: Lists without a Blob field. Plain = no record trigger, Edit = CurrPage.Editable := true, N = OnNewRecord,
    // G = OnAfterGetRecord (its four outcomes are B_L_eq_*)
    [Test] procedure J_Plain_kept() begin S(7, 3, 2, 1); Go('o=O;|2/D2 s=V2x2;v2x2;|2/D2 a=A2x2;|2/D2', 'Tag: M'); end;
    [Test] procedure J_Plain_next() begin S(7, 3, 2, 2); Go('o=O;|2/D1 s=V2x2;v2x2;|3/D2 a=A3x3;|3/D2', 'Tag: M'); end;
    [Test] procedure J_Plain_prev() begin S(7, 3, 2, 3); Go('o=O;|2/D3 s=V2x2;v2x2;|1/D2 a=A1x1;|1/D2', 'Tag: M'); end;
    [Test] procedure J_Plain_none() begin S(7, 3, 2, 4); Go('o=O;|2/D3 s=V2x2;v2x2;|0/ a=A0x0;|0/', 'Tag: M'); end;
    [Test] procedure J_Plain_empty() begin S(7, 0, 1, 4); Go('o=O;|0/ s=V0x0;v0x0;|0/ a=A0x0;|0/', 'Tag: M'); end;
    [Test] procedure J_Plain_same_none() begin S(7, 3, 2, 1); SameNone(); Go('o=O;|2/D2 s=V2x2;v2x2;|2/D2 s=V2x2;v2x2;|2/D2 s=V2x2;v2x2;|0/ a=A0x0;|0/', 'Tag: Q'); end;
    [Test] procedure J_Edit_kept() begin S(7, 3, 2, 1); Log.Switch('EDIT'); Go('o=O;|2/D2 s=V2x2;v2x2;|2/D2 a=A2x2;|2/D2', 'Tag: M'); end;
    [Test] procedure J_Edit_next() begin S(7, 3, 2, 2); Log.Switch('EDIT'); Go('o=O;|2/D1 s=V2x2;v2x2;|3/D2 a=A3x3;|3/D2', 'Tag: M'); end;
    [Test] procedure J_Edit_prev() begin S(7, 3, 2, 3); Log.Switch('EDIT'); Go('o=O;|2/D3 s=V2x2;v2x2;|1/D2 a=A1x1;|1/D2', 'Tag: M'); end;
    [Test] procedure J_Edit_none() begin S(7, 3, 2, 4); Log.Switch('EDIT'); Go('o=O;|2/D3 s=V2x2;v2x2;|0/ a=A0x0;|0/', 'Tag: M'); end;
    [Test] procedure J_Edit_empty() begin S(7, 0, 1, 4); Log.Switch('EDIT'); Go('o=O;|0/ s=V0x0;v0x0;|0/ a=A0x0;|0/', 'Tag: M'); end;
    [Test] procedure J_Edit_same_none() begin S(7, 3, 2, 1); SameNone(); Log.Switch('EDIT'); Go('o=O;|2/D2 s=V2x2;v2x2;|2/D2 s=V2x2;v2x2;|2/D2 s=V2x2;v2x2;|0/ a=A0x0;|0/', 'Tag: Q'); end;
    [Test] procedure J_N_kept() begin S(8, 3, 2, 1); Go('o=O;|2/D2 s=V2x2;v2x2;|2/D2 a=A2x2;|2/D2', 'Tag: M'); end;
    [Test] procedure J_N_next() begin S(8, 3, 2, 2); Go('o=O;|2/D1 s=V2x2;v2x2;|3/D2 a=A3x3;|3/D2', 'Tag: M'); end;
    [Test] procedure J_N_prev() begin S(8, 3, 2, 3); Go('o=O;|2/D3 s=V2x2;v2x2;|1/D2 a=A1x1;|1/D2', 'Tag: M'); end;
    [Test] procedure J_N_none() begin S(8, 3, 2, 4); Go('o=O;|2/D3 s=V2x2;v2x2;N;N;|0/ a=A0x0;N;N;|0/', 'Tag: M'); end;
    [Test] procedure J_N_empty() begin S(8, 0, 1, 4); Go('o=O;N;N;|0/ s=V0x0;v0x0;N;N;|0/ a=A0x0;N;N;|0/', 'Tag: M'); end;
    [Test] procedure J_N_same_none() begin S(8, 3, 2, 1); SameNone(); Go('o=O;|2/D2 s=V2x2;v2x2;|2/D2 s=V2x2;v2x2;|2/D2 s=V2x2;v2x2;N;N;|0/ a=A0x0;N;N;|0/', 'Tag: Q'); end;
    [Test] procedure J_NG_kept() begin S(9, 3, 2, 1); Go('o=O;R1-3;R1;|2/D2 s=R2;V2x2;v2x2;R2-3;R2;|2/D2 a=R2;A2x2;R2;R2-3;R2;|2/D2', 'Tag: M'); end;
    [Test] procedure J_NG_next() begin S(9, 3, 2, 2); Go('o=O;R1-3;R1;|2/D1 s=R2;V2x2;v2x2;R3;|3/D2 a=R3;A3x3;R3;R3;|3/D2', 'Tag: M'); end;
    [Test] procedure J_NG_prev() begin S(9, 3, 2, 3); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;R1;|1/D2 a=R1;A1x1;R1;R1;|1/D2', 'Tag: M'); end;
    [Test] procedure J_NG_none() begin S(9, 3, 2, 4); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;N;N;|0/ a=A0x0;N;N;|0/', 'Tag: M'); end;
    [Test] procedure J_NG_empty() begin S(9, 0, 1, 4); Go('o=O;N;N;|0/ s=V0x0;v0x0;N;N;|0/ a=A0x0;N;N;|0/', 'Tag: M'); end;
    [Test] procedure J_NG_same_none() begin S(9, 3, 2, 1); SameNone(); Go('o=O;R1-3;R1;|2/D2 s=R2;V2x2;v2x2;R2-3;R2;|2/D2 s=V2x2;v2x2;R2-3;R2;|2/D2 s=V2x2;v2x2;N;N;|0/ a=A0x0;N;N;|0/', 'Tag: Q'); end;
    [Test] procedure J_NGEdit_kept() begin S(9, 3, 2, 1); Log.Switch('EDIT'); Go('o=O;R1-3;R1;|2/D2 s=R2;V2x2;v2x2;R2-3;R2;|2/D2 a=R2;A2x2;R2;R2-3;R2;|2/D2', 'Tag: M'); end;
    [Test] procedure J_NGEdit_next() begin S(9, 3, 2, 2); Log.Switch('EDIT'); Go('o=O;R1-3;R1;|2/D1 s=R2;V2x2;v2x2;R3;|3/D2 a=R3;A3x3;R3;R3;|3/D2', 'Tag: M'); end;
    [Test] procedure J_NGEdit_prev() begin S(9, 3, 2, 3); Log.Switch('EDIT'); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;R1;|1/D2 a=R1;A1x1;R1;R1;|1/D2', 'Tag: M'); end;
    [Test] procedure J_NGEdit_none() begin S(9, 3, 2, 4); Log.Switch('EDIT'); Go('o=O;R1-3;R1;|2/D3 s=R2;V2x2;v2x2;N;N;|0/ a=A0x0;N;N;|0/', 'Tag: M'); end;
    [Test] procedure J_NGEdit_empty() begin S(9, 0, 1, 4); Log.Switch('EDIT'); Go('o=O;N;N;|0/ s=V0x0;v0x0;N;N;|0/ a=A0x0;N;N;|0/', 'Tag: M'); end;
    [Test] procedure J_NGEdit_same_none() begin S(9, 3, 2, 1); SameNone(); Log.Switch('EDIT'); Go('o=O;R1-3;R1;|2/D2 s=R2;V2x2;v2x2;R2-3;R2;|2/D2 s=V2x2;v2x2;R2-3;R2;|2/D2 s=V2x2;v2x2;N;N;|0/ a=A0x0;N;N;|0/', 'Tag: Q'); end;
    [Test] procedure J_G_empty() begin S(2, 0, 1, 4); Go('o=O;|0/ s=V0x0;v0x0;|0/ a=A0x0;see=;sel=0,;|0/', 'Tag: M'); end;
    [Test] procedure J_G_same_none() begin S(2, 3, 2, 1); SameNone(); Go('o=O;R1-3;R1;|2/D2 s=R2;V2x2;v2x2;R2-3;R2;|2/D2 s=V2x2;v2x2;R2-3;R2;|2/D2 s=V2x2;v2x2;|0/ a=A0x0;see=;sel=;|0/', 'Tag: Q'); end;
    [Test] procedure J_Lic_empty() begin Lic(0, false, 'o=O;N;N;|0/ s=V0x0;v0x0;N;N;|0/ v=No'); end;
    [Test] procedure J_Lic_none() begin Lic(3, false, 'o=O;R2-3;R2;|2/D2 s=V2x2;v2x2;N;N;|0/ v=No'); end;
    [Test] procedure J_Lic_same_none() begin Lic(3, true, 'o=O;R2-3;R2;|2/D2 s=V2x2;v2x2;R2-3;R2;|2/D2 s=V2x2;v2x2;N;N;|0/ v=No'); end;

    // K: the filter is changed from one value to another
    [Test] procedure K_L_kept() begin Change(2, 'MMMMM'); Go('o=O;R1-5;R1;|3/D2 s=R3;V3x3;v3x3;R3-5;R3-1;|3/D2 s=R3;V3x3;v3x3;R3-5;R3-1;|3/D2 a=R3;R3;A3x3;see=1,2,3,4,5,;sel=3,;R3;R3-5;R3-1;|3/D2', 'Tag: M|N'); end;
    [Test] procedure K_L_next() begin Change(2, 'KKKNN'); Go('o=O;R1-5;R1;|3/D2 s=R3;V3x3;v3x3;R3-1;|3/D2 s=R3;V3x3;v3x3;R4-5;R4;|4/D2 a=R4;A4x4;see=4,5,;sel=4,;R4;R4-5;R4;|4/D2', 'Tag: M|N'); end;
    [Test] procedure K_L_prev() begin Change(2, 'NNKKK'); Go('o=O;R1-5;R1;|3/D2 s=R3;V3x3;v3x3;R3-5;R3;|3/D2 s=V3x3;v3x3;R2-1;|2/D1 a=R2;R2;A2x2;see=1,2,;sel=2,;R2;R2-1;|2/D1', 'Tag: M|N'); end;
    [Test] procedure K_L_none() begin Change(2, 'KKKKK'); Go('o=O;R1-5;R1;|3/D2 s=R3;V3x3;v3x3;R3-5;R3-1;|3/D2 s=R3;V3x3;v3x3;|0/ a=A0x0;see=;sel=;|0/', 'Tag: M|N'); end;
    [Test] procedure K_L_from_empty() begin Change(2, 'NNNNN'); Go('o=O;R1-5;R1;|3/D2 s=R3;V3x3;v3x3;|0/ s=V0x0;v0x0;R3;R3-5;R3-1;|0/ a=R0;A0x0;see=1,2,3,4,5,;sel=;R3;R3-5;R3-1;|0/', 'Tag: M|N'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure K_W_kept() begin Change(1, 'MMMMM'); Go('o=O;R3-5;R3-1;|3/D2 s=R3;V3x3;v3x3;R3-5;R3-1;|3/D2 s=R3;V3x3;v3x3;R3-5;R3-1;|3/D2 a=R3;R3;A3x3;see=1,2,3,4,5,;sel=3,;R3;R3-5;R3-1;|3/D2', 'Tag: M|N'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure K_W_next() begin Change(1, 'KKKNN'); Go('o=O;R3-5;R3-1;|3/D2 s=R3;V3x3;v3x3;R3-1;|3/D2 s=R3;V3x3;v3x3;R4-5;R4;|4/D2 a=R4;A4x4;see=4,5,;sel=4,;R4;R4-5;R4;|4/D2', 'Tag: M|N'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure K_W_prev() begin Change(1, 'NNKKK'); Go('o=O;R3-5;R3-1;|3/D2 s=R3;V3x3;v3x3;R3-5;R3;|3/D2 s=V3x3;v3x3;R2-1;|2/D1 a=R2;R2;A2x2;see=1,2,;sel=2,;R2;R2-1;|2/D1', 'Tag: M|N'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure K_W_none() begin Change(1, 'KKKKK'); Go('o=O;R3-5;R3-1;|3/D2 s=R3;V3x3;v3x3;R3-5;R3-1;|3/D2 s=R3;V3x3;v3x3;|/ a=A0x0;see=;sel=;|/', 'Tag: M|N'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure K_W_from_empty() begin Change(1, 'NNNNN'); Go('o=O;R3-5;R3-1;|3/D2 s=R3;V3x3;v3x3;|/ s=V0x0;v0x0;R1-5;R1;|1/D1 a=R1;A1x1;see=1,2,3,4,5,;sel=1,;R1;R1-5;R1;|1/D1', 'Tag: M|N'); end;

    // M: the filter is removed again; the name says what the first filter did
    [Test] procedure M_L_kept() begin Remove(2, 1); Go('o=O;R1-5;R1;|3/D2 s=R3;V3x3;v3x3;R3-5;R3;|3/D2 s=V3x3;v3x3;R3-5;R3-1;|3/D2 a=R3;R3;A3x3;see=1,2,3,4,5,;sel=3,;R3;R3-5;R3-1;|3/D2', ''); end;
    [Test] procedure M_L_next() begin Remove(2, 2); Go('o=O;R1-5;R1;|3/D1 s=R3;V3x3;v3x3;R4-5;R4;|4/D2 s=V4x4;v4x4;R4-5;R4-1;|4/D2 a=R4;R4;A4x4;see=1,2,3,4,5,;sel=4,;R4;R4-5;R4-1;|4/D2', ''); end;
    [Test] procedure M_L_prev() begin Remove(2, 3); Go('o=O;R1-5;R1;|3/D3 s=R3;V3x3;v3x3;R2-1;|2/D2 s=R2;V2x2;v2x2;R2-5;R2-1;|2/D2 a=R2;R2;A2x2;see=1,2,3,4,5,;sel=2,;R2;R2-5;R2-1;|2/D2', ''); end;
    [Test] procedure M_L_none() begin Remove(2, 4); Go('o=O;R1-5;R1;|3/D3 s=R3;V3x3;v3x3;|0/ s=V0x0;v0x0;R3;R3-5;R3-1;|0/ a=R0;A0x0;see=1,2,3,4,5,;sel=;R3;R3-5;R3-1;|0/', ''); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure M_W_kept() begin Remove(1, 1); Go('o=O;R3-5;R3-1;|3/D2 s=R3;V3x3;v3x3;R3-5;R3;|3/D2 s=V3x3;v3x3;R3-5;R3-1;|3/D2 a=R3;R3;A3x3;see=1,2,3,4,5,;sel=3,;R3;R3-5;R3-1;|3/D2', ''); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure M_W_next() begin Remove(1, 2); Go('o=O;R3-5;R3-1;|3/D1 s=R3;V3x3;v3x3;R4-5;R4;|4/D2 s=V4x4;v4x4;R4-5;R4-1;|4/D2 a=R4;R4;A4x4;see=1,2,3,4,5,;sel=4,;R4;R4-5;R4-1;|4/D2', ''); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure M_W_prev() begin Remove(1, 3); Go('o=O;R3-5;R3-1;|3/D3 s=R3;V3x3;v3x3;R2-1;|2/D2 s=R2;V2x2;v2x2;R2-5;R2-1;|2/D2 a=R2;R2;A2x2;see=1,2,3,4,5,;sel=2,;R2;R2-5;R2-1;|2/D2', ''); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure M_W_none() begin Remove(1, 4); Go('o=O;R3-5;R3-1;|3/D3 s=R3;V3x3;v3x3;|/ s=V0x0;v0x0;R1-5;R1;|1/D3 a=R1;A1x1;see=1,2,3,4,5,;sel=1,;R1;R1-5;R1;|1/D3', ''); end;

    // N: tables of one and two rows; N_<page><rows>_<row the page stands on>_<outcome>
    [Test] procedure N_L1_1_kept() begin S(2, 1, 1, 1); Go('o=O;R1;|1/D2 s=V1x1;v1x1;R1;|1/D2 a=R1;A1x1;see=1,;sel=1,;R1;R1;|1/D2', 'Tag: M'); end;
    [Test] procedure N_L1_1_none() begin S(2, 1, 1, 4); Go('o=O;R1;|1/D3 s=V1x1;v1x1;|0/ a=A0x0;see=;sel=;|0/', 'Tag: M'); end;
    [Test] procedure N_L2_1_kept() begin S(2, 2, 1, 1); Go('o=O;R1-2;R1;|1/D2 s=V1x1;v1x1;R1-2;R1;|1/D2 a=R1;A1x1;see=1,2,;sel=1,;R1;R1-2;R1;|1/D2', 'Tag: M'); end;
    [Test] procedure N_L2_1_next() begin S(2, 2, 1, 2); Go('o=O;R1-2;R1;|1/D1 s=V1x1;v1x1;R2;|2/D2 a=R2;A2x2;see=2,;sel=2,;R2;R2;|2/D2', 'Tag: M'); end;
    [Test] procedure N_L2_1_none() begin S(2, 2, 1, 4); Go('o=O;R1-2;R1;|1/D3 s=V1x1;v1x1;|0/ a=A0x0;see=;sel=;|0/', 'Tag: M'); end;
    [Test] procedure N_L2_2_kept() begin S(2, 2, 2, 1); Go('o=O;R1-2;R1;|2/D2 s=R2;V2x2;v2x2;R2;|2/D2 a=R2;A2x2;see=2,;sel=2,;R2;R2;|2/D2', 'Tag: M'); end;
    [Test] procedure N_L2_2_prev() begin S(2, 2, 2, 3); Go('o=O;R1-2;R1;|2/D3 s=R2;V2x2;v2x2;R1;|1/D2 a=R1;A1x1;see=1,;sel=1,;R1;R1;|1/D2', 'Tag: M'); end;
    [Test] procedure N_L2_2_none() begin S(2, 2, 2, 4); Go('o=O;R1-2;R1;|2/D3 s=R2;V2x2;v2x2;|0/ a=A0x0;see=;sel=;|0/', 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure N_W1_1_kept() begin S(1, 1, 1, 1); Go('o=O;R1;|1/D2 s=V1x1;v1x1;R1;|1/D2 a=R1;A1x1;see=1,;sel=1,;R1;R1;|1/D2', 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure N_W1_1_none() begin S(1, 1, 1, 4); Go('o=O;R1;|1/D3 s=V1x1;v1x1;|/ a=A0x0;see=;sel=;|/', 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure N_W2_1_kept() begin S(1, 2, 1, 1); Go('o=O;R1-2;R1;|1/D2 s=V1x1;v1x1;R1-2;R1;|1/D2 a=R1;A1x1;see=1,2,;sel=1,;R1;R1-2;R1;|1/D2', 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure N_W2_1_next() begin S(1, 2, 1, 2); Go('o=O;R1-2;R1;|1/D1 s=V1x1;v1x1;R2;|2/D2 a=R2;A2x2;see=2,;sel=2,;R2;R2;|2/D2', 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure N_W2_1_none() begin S(1, 2, 1, 4); Go('o=O;R1-2;R1;|1/D3 s=V1x1;v1x1;|/ a=A0x0;see=;sel=;|/', 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure N_W2_2_kept() begin S(1, 2, 2, 1); Go('o=O;R2-1;|2/D2 s=R2;V2x2;v2x2;R2;|2/D2 a=R2;A2x2;see=2,;sel=2,;R2;R2;|2/D2', 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure N_W2_2_prev() begin S(1, 2, 2, 3); Go('o=O;R2-1;|2/D3 s=R2;V2x2;v2x2;R1;|1/D2 a=R1;A1x1;see=1,;sel=1,;R1;R1;|1/D2', 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure N_W2_2_none() begin S(1, 2, 2, 4); Go('o=O;R2-1;|2/D3 s=R2;V2x2;v2x2;|/ a=A0x0;see=;sel=;|/', 'Tag: M'); end;

    // O: ListRep; keep = the same value again, next/prev = the new batch has only later/earlier entries
    [Test] procedure O_Rep_kept() begin Rep('11111', 0, 1, 'o=O;R1-5;R1;|3 s=R3;V3x3;v3x3;R3-5;R3-1;|3 v=Yes'); end;
    [Test] procedure O_Rep_next() begin Rep('11122', 0, 2, 'o=O;R1-3;R1;|3 s=R3;V3x3;v3x3;R4-5;R4;|4 v=Yes'); end;
    [Test] procedure O_Rep_prev() begin Rep('22111', 0, 2, 'o=O;R3-5;R3;|3 s=V3x3;v3x3;R2-1;|2 v=Yes'); end;
    [Test] procedure O_Rep_none() begin Rep('11111', 0, 9, 'o=O;R1-5;R1;|3 s=R3;V3x3;v3x3;N;N;|0 v=No'); end;
    [Test] procedure O_Rep_empty() begin Rep('', 0, 2, 'o=O;N;N;|0 s=V0x0;v0x0;N;N;|0 v=Yes'); end;
    [Test] procedure O_Rep_same_none() begin Rep('11111', 1, 9, 'o=O;R1-5;R1;|3 s=R3;V3x3;v3x3;R3-5;R3-1;|3 s=R3;V3x3;v3x3;N;N;|0 v=No'); end;
}
