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
        AL1: Label '', Locked = true;

    // Page: 1 Sheet, 2 List, 3 SheetB, 4 ListB, 5 ListBN, 6 ListBC. At: the row the page stands on.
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
            if Pg = 2 then begin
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
        end;
        HResult += ' f=' + Log.GetFiltersSeen();
    end;

    local procedure Steps(): Integer
    begin
        if Log.Kind(2) <> 0 then
            exit(2);
        exit(1);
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
    [Test] procedure A_L_first() begin S(2, 3, 1, 1); Log.SetKind(1, 0); Go(AL1, ''); end;
    [Test] procedure A_L_later() begin S(2, 3, 2, 1); Log.SetKind(1, 0); Go(AL1, ''); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure A_W_first() begin S(1, 3, 1, 1); Log.SetKind(1, 0); Go(AL1, ''); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure A_W_later() begin S(1, 3, 2, 1); Log.SetKind(1, 0); Go(AL1, ''); end;

    // B: filter forms, List opened for edit on row 2 of 3
    [Test] procedure B_L_eq_kept() begin S(2, 3, 2, 1); Go(AL1, 'Tag: M'); end;
    [Test] procedure B_L_eq_next() begin S(2, 3, 2, 2); Go(AL1, 'Tag: M'); end;
    [Test] procedure B_L_eq_prev() begin S(2, 3, 2, 3); Go(AL1, 'Tag: M'); end;
    [Test] procedure B_L_eq_none() begin S(2, 3, 2, 4); Go(AL1, 'Tag: M'); end;
    [Test] procedure B_L_ge_kept() begin S(2, 3, 2, 1); F('>=M', 'M', 'A'); Go(AL1, 'Tag: >=M'); end;
    [Test] procedure B_L_ge_next() begin S(2, 3, 2, 2); F('>=M', 'M', 'A'); Go(AL1, 'Tag: >=M'); end;
    [Test] procedure B_L_ge_prev() begin S(2, 3, 2, 3); F('>=M', 'M', 'A'); Go(AL1, 'Tag: >=M'); end;
    [Test] procedure B_L_ge_none() begin S(2, 3, 2, 4); F('>=M', 'M', 'A'); Go(AL1, 'Tag: >=M'); end;
    [Test] procedure B_L_le_kept() begin S(2, 3, 2, 1); F('<=M', 'M', 'X'); Go(AL1, 'Tag: <=M'); end;
    [Test] procedure B_L_le_next() begin S(2, 3, 2, 2); F('<=M', 'M', 'X'); Go(AL1, 'Tag: <=M'); end;
    [Test] procedure B_L_le_prev() begin S(2, 3, 2, 3); F('<=M', 'M', 'X'); Go(AL1, 'Tag: <=M'); end;
    [Test] procedure B_L_le_none() begin S(2, 3, 2, 4); F('<=M', 'M', 'X'); Go(AL1, 'Tag: <=M'); end;
    [Test] procedure B_L_gt_kept() begin S(2, 3, 2, 1); F('>M', 'P', 'A'); Go(AL1, 'Tag: >M'); end;
    [Test] procedure B_L_gt_next() begin S(2, 3, 2, 2); F('>M', 'P', 'A'); Go(AL1, 'Tag: >M'); end;
    [Test] procedure B_L_gt_prev() begin S(2, 3, 2, 3); F('>M', 'P', 'A'); Go(AL1, 'Tag: >M'); end;
    [Test] procedure B_L_gt_none() begin S(2, 3, 2, 4); F('>M', 'P', 'A'); Go(AL1, 'Tag: >M'); end;
    [Test] procedure B_L_ne_kept() begin S(2, 3, 2, 1); F('<>X', 'M', 'X'); Go(AL1, 'Tag: <>X'); end;
    [Test] procedure B_L_ne_next() begin S(2, 3, 2, 2); F('<>X', 'M', 'X'); Go(AL1, 'Tag: <>X'); end;
    [Test] procedure B_L_ne_prev() begin S(2, 3, 2, 3); F('<>X', 'M', 'X'); Go(AL1, 'Tag: <>X'); end;
    [Test] procedure B_L_ne_none() begin S(2, 3, 2, 4); F('<>X', 'M', 'X'); Go(AL1, 'Tag: <>X'); end;
    [Test] procedure B_L_upto_kept() begin S(2, 3, 2, 1); F('..M', 'A', 'X'); Go(AL1, 'Tag: ..M'); end;
    [Test] procedure B_L_upto_next() begin S(2, 3, 2, 2); F('..M', 'A', 'X'); Go(AL1, 'Tag: ..M'); end;
    [Test] procedure B_L_upto_prev() begin S(2, 3, 2, 3); F('..M', 'A', 'X'); Go(AL1, 'Tag: ..M'); end;
    [Test] procedure B_L_upto_none() begin S(2, 3, 2, 4); F('..M', 'A', 'X'); Go(AL1, 'Tag: ..M'); end;
    [Test] procedure B_L_from_kept() begin S(2, 3, 2, 1); F('M..', 'P', 'A'); Go(AL1, 'Tag: M..'); end;
    [Test] procedure B_L_from_next() begin S(2, 3, 2, 2); F('M..', 'P', 'A'); Go(AL1, 'Tag: M..'); end;
    [Test] procedure B_L_from_prev() begin S(2, 3, 2, 3); F('M..', 'P', 'A'); Go(AL1, 'Tag: M..'); end;
    [Test] procedure B_L_from_none() begin S(2, 3, 2, 4); F('M..', 'P', 'A'); Go(AL1, 'Tag: M..'); end;
    [Test] procedure B_L_or_kept() begin S(2, 3, 2, 1); F('M|N', 'N', 'X'); Go(AL1, 'Tag: M|N'); end;
    [Test] procedure B_L_or_next() begin S(2, 3, 2, 2); F('M|N', 'N', 'X'); Go(AL1, 'Tag: M|N'); end;
    [Test] procedure B_L_or_prev() begin S(2, 3, 2, 3); F('M|N', 'N', 'X'); Go(AL1, 'Tag: M|N'); end;
    [Test] procedure B_L_or_none() begin S(2, 3, 2, 4); F('M|N', 'N', 'X'); Go(AL1, 'Tag: M|N'); end;
    [Test] procedure B_L_geor_kept() begin S(2, 3, 2, 1); F('>=P|A', 'P', 'B'); Go(AL1, 'Tag: >=P|A'); end;
    [Test] procedure B_L_geor_next() begin S(2, 3, 2, 2); F('>=P|A', 'P', 'B'); Go(AL1, 'Tag: >=P|A'); end;
    [Test] procedure B_L_geor_prev() begin S(2, 3, 2, 3); F('>=P|A', 'P', 'B'); Go(AL1, 'Tag: >=P|A'); end;
    [Test] procedure B_L_geor_none() begin S(2, 3, 2, 4); F('>=P|A', 'P', 'B'); Go(AL1, 'Tag: >=P|A'); end;
    [Test] procedure B_L_wild_kept() begin S(2, 3, 2, 1); F('M*', 'MA', 'A'); Go(AL1, 'Tag: M*'); end;
    [Test] procedure B_L_wild_next() begin S(2, 3, 2, 2); F('M*', 'MA', 'A'); Go(AL1, 'Tag: M*'); end;
    [Test] procedure B_L_wild_prev() begin S(2, 3, 2, 3); F('M*', 'MA', 'A'); Go(AL1, 'Tag: M*'); end;
    [Test] procedure B_L_wild_none() begin S(2, 3, 2, 4); F('M*', 'MA', 'A'); Go(AL1, 'Tag: M*'); end;
    [Test] procedure B_L_andne_kept() begin S(2, 3, 2, 1); F('A..P&<>M', 'B', 'M'); Go(AL1, 'Tag: A..P&<>M'); end;
    [Test] procedure B_L_andne_next() begin S(2, 3, 2, 2); F('A..P&<>M', 'B', 'M'); Go(AL1, 'Tag: A..P&<>M'); end;
    [Test] procedure B_L_andne_prev() begin S(2, 3, 2, 3); F('A..P&<>M', 'B', 'M'); Go(AL1, 'Tag: A..P&<>M'); end;
    [Test] procedure B_L_andne_none() begin S(2, 3, 2, 4); F('A..P&<>M', 'B', 'M'); Go(AL1, 'Tag: A..P&<>M'); end;

    // B on the modal Worksheet
    [Test] [HandlerFunctions('SheetHandler')] procedure B_W_eq_kept() begin S(1, 3, 2, 1); Go(AL1, 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure B_W_eq_next() begin S(1, 3, 2, 2); Go(AL1, 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure B_W_eq_prev() begin S(1, 3, 2, 3); Go(AL1, 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure B_W_eq_none() begin S(1, 3, 2, 4); Go(AL1, 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure B_W_ge_next() begin S(1, 3, 2, 2); F('>=M', 'M', 'A'); Go(AL1, 'Tag: >=M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure B_W_le_prev() begin S(1, 3, 2, 3); F('<=M', 'M', 'X'); Go(AL1, 'Tag: <=M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure B_W_gt_none() begin S(1, 3, 2, 4); F('>M', 'P', 'A'); Go(AL1, 'Tag: >M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure B_W_ne_next() begin S(1, 3, 2, 2); F('<>X', 'M', 'X'); Go(AL1, 'Tag: <>X'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure B_W_upto_prev() begin S(1, 3, 2, 3); F('..M', 'A', 'X'); Go(AL1, 'Tag: ..M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure B_W_from_next() begin S(1, 3, 2, 2); F('M..', 'P', 'A'); Go(AL1, 'Tag: M..'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure B_W_or_prev() begin S(1, 3, 2, 3); F('M|N', 'N', 'X'); Go(AL1, 'Tag: M|N'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure B_W_geor_none() begin S(1, 3, 2, 4); F('>=P|A', 'P', 'B'); Go(AL1, 'Tag: >=P|A'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure B_W_wild_next() begin S(1, 3, 2, 2); F('M*', 'MA', 'A'); Go(AL1, 'Tag: M*'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure B_W_andne_prev() begin S(1, 3, 2, 3); F('A..P&<>M', 'B', 'M'); Go(AL1, 'Tag: A..P&<>M'); end;

    // C: List that OnOpenPage leaves on row 3 of 5
    [Test] procedure C_nogo_kept() begin Late(1, 3, 0); Go(AL1, 'Tag: M'); end;
    [Test] procedure C_nogo_next() begin Late(2, 3, 0); Go(AL1, 'Tag: M'); end;
    [Test] procedure C_nogo_prev() begin Late(3, 3, 0); Go(AL1, 'Tag: M'); end;
    [Test] procedure C_nogo_none() begin Late(4, 3, 0); Go(AL1, 'Tag: M'); end;
    [Test] procedure C_gofirst_kept() begin Late(1, 1, 1); Go(AL1, 'Tag: M'); end;
    [Test] procedure C_gofirst_next() begin Late(2, 1, 1); Go(AL1, 'Tag: M'); end;
    [Test] procedure C_gofirst_none() begin Late(4, 1, 1); Go(AL1, 'Tag: M'); end;
    [Test] procedure C_golater_kept() begin Late(1, 4, 4); Go(AL1, 'Tag: M'); end;
    [Test] procedure C_golater_next() begin Late(2, 4, 4); Go(AL1, 'Tag: M'); end;
    [Test] procedure C_golater_prev() begin Late(3, 4, 4); Go(AL1, 'Tag: M'); end;
    [Test] procedure C_golater_none() begin Late(4, 4, 4); Go(AL1, 'Tag: M'); end;

    // D: List opened for view
    [Test] procedure D_first_kept() begin S(2, 3, 1, 1); View := true; Go(AL1, 'Tag: M'); end;
    [Test] procedure D_first_next() begin S(2, 3, 1, 2); View := true; Go(AL1, 'Tag: M'); end;
    [Test] procedure D_first_none() begin S(2, 3, 1, 4); View := true; Go(AL1, 'Tag: M'); end;
    [Test] procedure D_goto_kept() begin S(2, 3, 2, 1); View := true; Go(AL1, 'Tag: M'); end;
    [Test] procedure D_goto_next() begin S(2, 3, 2, 2); View := true; Go(AL1, 'Tag: M'); end;
    [Test] procedure D_goto_prev() begin S(2, 3, 2, 3); View := true; Go(AL1, 'Tag: M'); end;
    [Test] procedure D_goto_none() begin S(2, 3, 2, 4); View := true; Go(AL1, 'Tag: M'); end;
    [Test] procedure D_added_kept() begin S(2, 3, 2, 1); View := true; Log.Switch('PRE'); Go(AL1, 'Line No.: 1..99, Tag: M'); end;
    [Test] procedure D_added_next() begin S(2, 3, 2, 2); View := true; Log.Switch('PRE'); Go(AL1, 'Line No.: 1..99, Tag: M'); end;
    [Test] procedure D_added_prev() begin S(2, 3, 2, 3); View := true; Log.Switch('PRE'); Go(AL1, 'Line No.: 1..99, Tag: M'); end;
    [Test] procedure D_added_none() begin S(2, 3, 2, 4); View := true; Log.Switch('PRE'); Go(AL1, 'Line No.: 1..99, Tag: M'); end;
    [Test] procedure D_range_kept() begin S(2, 3, 2, 1); View := true; Log.SetKind(1, 3); Go(AL1, 'Tag: B..O'); end;
    [Test] procedure D_range_next() begin S(2, 3, 2, 2); View := true; Log.SetKind(1, 3); Go(AL1, 'Tag: B..O'); end;
    [Test] procedure D_range_prev() begin S(2, 3, 2, 3); View := true; Log.SetKind(1, 3); Go(AL1, 'Tag: B..O'); end;
    [Test] procedure D_range_none() begin S(2, 3, 2, 4); View := true; Log.SetKind(1, 3); Go(AL1, 'Tag: B..O'); end;
    [Test] procedure D_midkey_kept() begin S(2, 3, 2, 1); View := true; Log.SetKind(1, 2); Go(AL1, 'Document No.: D2'); end;
    [Test] procedure D_midkey_next() begin S(2, 3, 2, 2); View := true; Log.SetKind(1, 2); Go(AL1, 'Document No.: D2'); end;
    [Test] procedure D_midkey_prev() begin S(2, 3, 2, 3); View := true; Log.SetKind(1, 2); Go(AL1, 'Document No.: D2'); end;
    [Test] procedure D_midkey_none() begin S(2, 3, 2, 4); View := true; Log.SetKind(1, 2); Go(AL1, 'Document No.: D2'); end;

    // E: Blob in the source and CurrPage.Editable := true
    [Test] procedure E_base_kept() begin S(4, 3, 2, 1); Log.Switch('EDIT'); Go(AL1, 'Tag: M'); end;
    [Test] procedure E_base_next() begin S(4, 3, 2, 2); Log.Switch('EDIT'); Go(AL1, 'Tag: M'); end;
    [Test] procedure E_base_prev() begin S(4, 3, 2, 3); Log.Switch('EDIT'); Go(AL1, 'Tag: M'); end;
    [Test] procedure E_base_none() begin S(4, 3, 2, 4); Log.Switch('EDIT'); Go(AL1, 'Tag: M'); end;
    [Test] procedure E_onnew_kept() begin S(5, 3, 2, 1); Go(AL1, 'Tag: M'); end;
    [Test] procedure E_onnew_next() begin S(5, 3, 2, 2); Go(AL1, 'Tag: M'); end;
    [Test] procedure E_onnew_prev() begin S(5, 3, 2, 3); Go(AL1, 'Tag: M'); end;
    [Test] procedure E_onnew_none() begin S(5, 3, 2, 4); Go(AL1, 'Tag: M'); end;
    [Test] procedure E_curr_kept() begin S(6, 3, 2, 1); Go(AL1, 'Tag: M'); end;
    [Test] procedure E_curr_next() begin S(6, 3, 2, 2); Go(AL1, 'Tag: M'); end;
    [Test] procedure E_curr_prev() begin S(6, 3, 2, 3); Go(AL1, 'Tag: M'); end;
    [Test] procedure E_curr_none() begin S(6, 3, 2, 4); Go(AL1, 'Tag: M'); end;
    [Test] procedure E_update_kept() begin S(4, 3, 2, 1); Log.Switch('EDIT'); Log.Switch('UPDATE'); Go(AL1, 'Tag: M'); end;
    [Test] procedure E_update_next() begin S(4, 3, 2, 2); Log.Switch('EDIT'); Log.Switch('UPDATE'); Go(AL1, 'Tag: M'); end;
    [Test] procedure E_update_prev() begin S(4, 3, 2, 3); Log.Switch('EDIT'); Log.Switch('UPDATE'); Go(AL1, 'Tag: M'); end;
    [Test] procedure E_update_none() begin S(4, 3, 2, 4); Log.Switch('EDIT'); Log.Switch('UPDATE'); Go(AL1, 'Tag: M'); end;
    [Test] procedure E_save_kept() begin S(4, 3, 2, 1); Log.Switch('EDIT'); Log.Switch('SAVE'); Go(AL1, 'Tag: M'); end;
    [Test] procedure E_save_next() begin S(4, 3, 2, 2); Log.Switch('EDIT'); Log.Switch('SAVE'); Go(AL1, 'Tag: M'); end;
    [Test] procedure E_save_prev() begin S(4, 3, 2, 3); Log.Switch('EDIT'); Log.Switch('SAVE'); Go(AL1, 'Tag: M'); end;
    [Test] procedure E_save_none() begin S(4, 3, 2, 4); Log.Switch('EDIT'); Log.Switch('SAVE'); Go(AL1, 'Tag: M'); end;
    [Test] procedure E_view_kept() begin S(4, 3, 2, 1); Log.Switch('EDIT'); View := true; Go(AL1, 'Tag: M'); end;
    [Test] procedure E_view_next() begin S(4, 3, 2, 2); Log.Switch('EDIT'); View := true; Go(AL1, 'Tag: M'); end;
    [Test] procedure E_view_prev() begin S(4, 3, 2, 3); Log.Switch('EDIT'); View := true; Go(AL1, 'Tag: M'); end;
    [Test] procedure E_view_none() begin S(4, 3, 2, 4); Log.Switch('EDIT'); View := true; Go(AL1, 'Tag: M'); end;

    // F: the OnValidate writes the Blob of Rec and does not call Modify
    [Test] procedure F_L_kept() begin S(4, 3, 2, 1); Log.Switch('BLOB'); Go(AL1, 'Tag: M'); end;
    [Test] procedure F_L_next() begin S(4, 3, 2, 2); Log.Switch('BLOB'); Go(AL1, 'Tag: M'); end;
    [Test] procedure F_L_prev() begin S(4, 3, 2, 3); Log.Switch('BLOB'); Go(AL1, 'Tag: M'); end;
    [Test] procedure F_L_none() begin S(4, 3, 2, 4); Log.Switch('BLOB'); Go(AL1, 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetBHandler')] procedure F_W_kept() begin S(3, 3, 2, 1); Log.Switch('BLOB'); Go(AL1, 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetBHandler')] procedure F_W_next() begin S(3, 3, 2, 2); Log.Switch('BLOB'); Go(AL1, 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetBHandler')] procedure F_W_prev() begin S(3, 3, 2, 3); Log.Switch('BLOB'); Go(AL1, 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetBHandler')] procedure F_W_none() begin S(3, 3, 2, 4); Log.Switch('BLOB'); Go(AL1, 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetBHandler')] procedure F_Wplain_kept() begin S(3, 3, 2, 1); Go(AL1, 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetBHandler')] procedure F_Wplain_next() begin S(3, 3, 2, 2); Go(AL1, 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetBHandler')] procedure F_Wplain_prev() begin S(3, 3, 2, 3); Go(AL1, 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetBHandler')] procedure F_Wplain_none() begin S(3, 3, 2, 4); Go(AL1, 'Tag: M'); end;

    // G: 41 and 60 rows
    [Test] procedure G_L41_kept() begin S(2, 41, 20, 1); Go(AL1, 'Tag: M'); end;
    [Test] procedure G_L41_next() begin S(2, 41, 20, 2); Go(AL1, 'Tag: M'); end;
    [Test] procedure G_L41_prev() begin S(2, 41, 20, 3); Go(AL1, 'Tag: M'); end;
    [Test] procedure G_L41_none() begin S(2, 41, 20, 4); Go(AL1, 'Tag: M'); end;
    [Test] procedure G_L60_kept() begin S(2, 60, 30, 1); Go(AL1, 'Tag: M'); end;
    [Test] procedure G_L60_next() begin S(2, 60, 30, 2); Go(AL1, 'Tag: M'); end;
    [Test] procedure G_L60_prev() begin S(2, 60, 30, 3); Go(AL1, 'Tag: M'); end;
    [Test] procedure G_L60_none() begin S(2, 60, 30, 4); Go(AL1, 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure G_W41_kept() begin S(1, 41, 20, 1); Go(AL1, 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure G_W41_next() begin S(1, 41, 20, 2); Go(AL1, 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure G_W41_prev() begin S(1, 41, 20, 3); Go(AL1, 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure G_W41_none() begin S(1, 41, 20, 4); Go(AL1, 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure G_W60_kept() begin S(1, 60, 30, 1); Go(AL1, 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure G_W60_next() begin S(1, 60, 30, 2); Go(AL1, 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure G_W60_prev() begin S(1, 60, 30, 3); Go(AL1, 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure G_W60_none() begin S(1, 60, 30, 4); Go(AL1, 'Tag: M'); end;

    // H: two filters from the first row of five; dt = Document No. first, then Tag; td = the other order
    [Test] [HandlerFunctions('SheetHandler')] procedure H_dt_keep_keep() begin Two(true, 1, 4, 1, 2); Go(AL1, 'Document No.: D2, Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure H_dt_keep_next() begin Two(true, 1, 4, 2, 4); Go(AL1, 'Document No.: D2, Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure H_dt_keep_none() begin Two(true, 1, 4, 5, 5); Go(AL1, 'Document No.: D2, Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure H_dt_next_keep() begin Two(true, 3, 5, 3, 5); Go(AL1, 'Document No.: D2, Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure H_dt_next_next() begin Two(true, 3, 5, 4, 5); Go(AL1, 'Document No.: D2, Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure H_dt_next_none() begin Two(true, 3, 5, 1, 1); Go(AL1, 'Document No.: D2, Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure H_td_keep_keep() begin Two(false, 1, 2, 1, 4); Go(AL1, 'Document No.: D2, Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure H_td_keep_next() begin Two(false, 2, 4, 1, 4); Go(AL1, 'Document No.: D2, Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure H_td_keep_none() begin Two(false, 5, 5, 1, 4); Go(AL1, 'Document No.: D2, Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure H_td_next_keep() begin Two(false, 3, 5, 3, 5); Go(AL1, 'Document No.: D2, Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure H_td_next_next() begin Two(false, 4, 5, 3, 5); Go(AL1, 'Document No.: D2, Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure H_td_next_none() begin Two(false, 1, 1, 3, 5); Go(AL1, 'Document No.: D2, Tag: M'); end;

    // I: SetSelectionFilter's destination
    [Test] procedure I_L_kept() begin S(2, 3, 2, 1); Log.Switch('DEST'); Go(AL1, 'Tag: M'); end;
    [Test] procedure I_L_none() begin S(2, 3, 2, 4); Log.Switch('DEST'); Go(AL1, 'Tag: M'); end;
    [Test] procedure I_L_none_update() begin S(2, 3, 2, 4); Log.Switch('DEST'); Log.Switch('UPDATE'); Go(AL1, 'Tag: M'); end;
    [Test] procedure I_L_none_save() begin S(2, 3, 2, 4); Log.Switch('DEST'); Log.Switch('SAVE'); Go(AL1, 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure I_W_kept() begin S(1, 3, 2, 1); Log.Switch('DEST'); Go(AL1, 'Tag: M'); end;
    [Test] [HandlerFunctions('SheetHandler')] procedure I_W_none() begin S(1, 3, 2, 4); Log.Switch('DEST'); Go(AL1, 'Tag: M'); end;
}
