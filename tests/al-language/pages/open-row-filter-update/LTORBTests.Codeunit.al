// A header control's filter with CurrPage.Update(false): the shown row and every row trigger of the open, the filter step
// and a following action, on long views. Each compared text is `shown value after the open and after every step=trace`.
// Trace: O = OnOpenPage, |F |G |A = step (filter, GoToKey, action), V/v = header OnValidate before/after, A = action,
// R/N/C = OnAfterGetRecord / OnNewRecord / OnAfterGetCurrRecord with the row (R3-9 = consecutive rows).
// F1: the filter leaves the last row, 25 to 60 rows, view opened filtered (V) or not (U). F2: a second filter on a sheet.
// F3: after GoToKey. F4: InsertAllowed = false with CurrPage.Editable := true. F5: Editable := false, to no row and back.
// F6: views of 19 to 41 rows on a sheet. F7: how many rows and loads end at the last row of the view (18 to 63 rows).
// Not measured: more than 66 rows; view opened filtered for NR, RC, All, Worksheet at the bound of F7.

codeunit 79861 "LT ORB Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT ORB Log";
        Todo: List of [Text];
        Out: Text;

    local procedure Arg(S: Text): Integer
    var
        I: Integer;
    begin
        Evaluate(I, CopyStr(S, 2));
        exit(I);
    end;

    // Steps, separated by ";": G<n> = GoToKey(n), F<filter> = set the header control, A = the action.
    local procedure RunR()
    var
        P: TestPage "LT ORB R";
        S: Text;
    begin
        P.OpenEdit();
        Out := P.NoCtl.Value();
        foreach S in Todo do begin
            Log.Add('|' + CopyStr(S, 1, 1));
            case CopyStr(S, 1, 1) of
                'G': P.GoToKey(Arg(S));
                'F': begin Log.SetExpr(CopyStr(S, 2)); P.SelCtl.SetValue(1); end;
                'A': P.Look.Invoke();
            end;
            Out += '>' + P.NoCtl.Value();
        end;
        P.Close();
    end;

    local procedure RunNR()
    var
        P: TestPage "LT ORB NR";
        S: Text;
    begin
        P.OpenEdit();
        Out := P.NoCtl.Value();
        foreach S in Todo do begin
            Log.Add('|' + CopyStr(S, 1, 1));
            case CopyStr(S, 1, 1) of
                'G': P.GoToKey(Arg(S));
                'F': begin Log.SetExpr(CopyStr(S, 2)); P.SelCtl.SetValue(1); end;
                'A': P.Look.Invoke();
            end;
            Out += '>' + P.NoCtl.Value();
        end;
        P.Close();
    end;

    local procedure RunRC()
    var
        P: TestPage "LT ORB RC";
        S: Text;
    begin
        P.OpenEdit();
        Out := P.NoCtl.Value();
        foreach S in Todo do begin
            Log.Add('|' + CopyStr(S, 1, 1));
            case CopyStr(S, 1, 1) of
                'G': P.GoToKey(Arg(S));
                'F': begin Log.SetExpr(CopyStr(S, 2)); P.SelCtl.SetValue(1); end;
                'A': P.Look.Invoke();
            end;
            Out += '>' + P.NoCtl.Value();
        end;
        P.Close();
    end;

    local procedure RunAll()
    var
        P: TestPage "LT ORB All";
        S: Text;
    begin
        P.OpenEdit();
        Out := P.NoCtl.Value();
        foreach S in Todo do begin
            Log.Add('|' + CopyStr(S, 1, 1));
            case CopyStr(S, 1, 1) of
                'G': P.GoToKey(Arg(S));
                'F': begin Log.SetExpr(CopyStr(S, 2)); P.SelCtl.SetValue(1); end;
                'A': P.Look.Invoke();
            end;
            Out += '>' + P.NoCtl.Value();
        end;
        P.Close();
    end;

    local procedure RunLRCI()
    var
        P: TestPage "LT ORB LRCI";
        S: Text;
    begin
        P.OpenEdit();
        Out := P.NoCtl.Value();
        foreach S in Todo do begin
            Log.Add('|' + CopyStr(S, 1, 1));
            case CopyStr(S, 1, 1) of
                'F': begin Log.SetExpr(CopyStr(S, 2)); P.SelCtl.SetValue(1); end;
                'A': P.Look.Invoke();
            end;
            Out += '>' + P.NoCtl.Value();
        end;
        P.Close();
    end;

    local procedure RunLAI()
    var
        P: TestPage "LT ORB LAI";
        S: Text;
    begin
        P.OpenEdit();
        Out := P.NoCtl.Value();
        foreach S in Todo do begin
            Log.Add('|' + CopyStr(S, 1, 1));
            case CopyStr(S, 1, 1) of
                'F': begin Log.SetExpr(CopyStr(S, 2)); P.SelCtl.SetValue(1); end;
                'A': P.Look.Invoke();
            end;
            Out += '>' + P.NoCtl.Value();
        end;
        P.Close();
    end;

    [ModalPageHandler]
    procedure HW(var P: TestPage "LT ORB W")
    var
        S: Text;
    begin
        Out := P.NoCtl.Value();
        foreach S in Todo do begin
            Log.Add('|' + CopyStr(S, 1, 1));
            case CopyStr(S, 1, 1) of
                'G': P.GoToKey(Arg(S));
                'F': begin Log.SetExpr(CopyStr(S, 2)); P.SelCtl.SetValue(1); end;
                'A': P.Look.Invoke();
            end;
            Out += '>' + P.NoCtl.Value();
        end;
    end;

    [ModalPageHandler]
    procedure HWI(var P: TestPage "LT ORB WI")
    var
        S: Text;
    begin
        Out := P.NoCtl.Value();
        foreach S in Todo do begin
            Log.Add('|' + CopyStr(S, 1, 1));
            case CopyStr(S, 1, 1) of
                'G': P.GoToKey(Arg(S));
                'F': begin Log.SetExpr(CopyStr(S, 2)); P.SelCtl.SetValue(1); end;
                'A': P.Look.Invoke();
            end;
            Out += '>' + P.NoCtl.Value();
        end;
    end;

    [ModalPageHandler]
    procedure HSRCI(var P: TestPage "LT ORB SRCI")
    var
        S: Text;
    begin
        Out := P.NoCtl.Value();
        foreach S in Todo do begin
            Log.Add('|' + CopyStr(S, 1, 1));
            case CopyStr(S, 1, 1) of
                'F': begin Log.SetExpr(CopyStr(S, 2)); P.SelCtl.SetValue(1); end;
                'A': P.Look.Invoke();
            end;
            Out += '>' + P.NoCtl.Value();
        end;
    end;

    [ModalPageHandler]
    procedure HSAI(var P: TestPage "LT ORB SAI")
    var
        S: Text;
    begin
        Out := P.NoCtl.Value();
        foreach S in Todo do begin
            Log.Add('|' + CopyStr(S, 1, 1));
            case CopyStr(S, 1, 1) of
                'F': begin Log.SetExpr(CopyStr(S, 2)); P.SelCtl.SetValue(1); end;
                'A': P.Look.Invoke();
            end;
            Out += '>' + P.NoCtl.Value();
        end;
    end;

    local procedure Rows(Count: Integer)
    var
        Row: Record "LT ORS Row";
        I: Integer;
    begin
        Row.DeleteAll();
        for I := 1 to Count do begin
            Row.Init();
            Row."No." := I;
            Row.Batch := I;
            Row.Insert();
        end;
        Commit();
    end;

    // One cell. Pos = row of the Rec.Get in OnOpenPage (0 = none), Edit 1/2 = CurrPage.Editable true/false, Initial = filter
    // set in OnOpenPage.
    local procedure Cell(Name: Text; Pg: Text; Pos: Integer; Edit: Integer; Initial: Text; Steps: Text; Expected: Text)
    begin
        Log.Reset(Pos, Edit, Initial);
        Todo := Steps.Split(';');
        Out := '';
        case Pg of
            'R': RunR();
            'NR': RunNR();
            'RC': RunRC();
            'All': RunAll();
            'LRCI': RunLRCI();
            'LAI': RunLAI();
            'W': Page.RunModal(Page::"LT ORB W");
            'WI': Page.RunModal(Page::"LT ORB WI");
            'SRCI': Page.RunModal(Page::"LT ORB SRCI");
            'SAI': Page.RunModal(Page::"LT ORB SAI");
        end;
        Assert.AreEqual(Expected, Out + '=' + Log.Get(), Name + ' on ' + Pg);
    end;

    // N rows, the filter leaves the last row of the view; Value = the view was opened filtered and only the value changes.
    local procedure F1(Pages: Text; N: Integer; Value: Boolean; Prev: Text; Next: Text; Skip: Text)
    var
        Pg: Text;
        Base: Text;
    begin
        Rows(N);
        foreach Pg in Pages.Split(',') do
            if Value then begin
                Base := 'F1.' + Format(N) + '.V.';
                Cell(Base + 'prev', Pg, 0, 0, Format(N) + '..', 'F..' + Format(N - 1) + ';A', Prev);
                Cell(Base + 'next', Pg, 0, 0, Format(N - 1) + '..', 'F<>' + Format(N - 1) + ';A', Next);
                Cell(Base + 'skip', Pg, 0, 0, Format(N - 3) + '..', 'F..' + Format(N - 4) + '|' + Format(N) + ';A', Skip);
            end else begin
                Base := 'F1.' + Format(N) + '.U.';
                Cell(Base + 'prev', Pg, N, 0, '', 'F..' + Format(N - 1) + ';A', Prev);
                Cell(Base + 'next', Pg, N - 1, 0, '', 'F<>' + Format(N - 1) + ';A', Next);
                Cell(Base + 'skip', Pg, N - 3, 0, '', 'F..' + Format(N - 4) + '|' + Format(N) + ';A', Skip);
            end;
    end;

    // The trace of a GoToKey that walks the rows From..To of a sheet.
    local procedure Walk(From: Integer; "To": Integer): Text
    var
        I: Integer;
        T: Text;
    begin
        for I := From to "To" do
            T += StrSubstNo('R%1;R%1;C%1;', I);
        exit(T);
    end;

    // A second filter on the sheet with InsertAllowed = false, after a first filter that moved the page; Act = with the
    // action between them. "one" = the first filter alone.
    local procedure F2(N: Integer; Act: Boolean; Next: Text; Kept: Text; Skip: Text; Prev: Text; OneNext: Text; OneSkip: Text)
    var
        Base: Text;
        Mid: Text;
    begin
        Rows(N);
        Base := 'F2.' + Format(N) + '.';
        Mid := ';F';
        if Act then begin
            Base += 'a.';
            Mid := ';A;F';
        end;
        Cell(Base + 'next', 'WI', N - 2, 0, '', 'F<>' + Format(N - 2) + Mid + '<>' + Format(N - 2) + '&<>' + Format(N - 1) + ';A', Next);
        Cell(Base + 'kept', 'WI', N - 1, 0, '', 'F<>' + Format(N - 1) + Mid + '<>1&<>' + Format(N - 1) + ';A', Kept);
        Cell(Base + 'skip', 'WI', N - 3, 0, '', 'F<>' + Format(N - 3) + Mid + '..' + Format(N - 4) + '|' + Format(N) + ';A', Skip);
        Cell(Base + 'prev', 'WI', N - 1, 0, '', 'F<>' + Format(N - 1) + Mid + '..' + Format(N - 2) + ';A', Prev);
        Cell(Base + 'one.next', 'WI', N - 1, 0, '', 'F<>' + Format(N - 1) + ';A', OneNext);
        Cell(Base + 'one.skip', 'WI', N - 3, 0, '', 'F..' + Format(N - 4) + '|' + Format(N) + ';A', OneSkip);
    end;

    // 30 rows, GoToKey first (G1, G15, G30 are the steps in Go), then a filter. K = row of the last GoToKey. Trace = the
    // trace of the open and the GoToKey steps; each cell is (shown values, the trace after them). Cells: K = the filter keeps
    // the row, N = drops it and rows follow, P = only rows before it stay, E = no row. '' = the cell does not exist.
    local procedure F3(Pg: Text; Name: Text; Go: Text; K: Integer; Trace: Text; KShown: Text; KTail: Text; NShown: Text; NTail: Text; PShown: Text; PTail: Text; EShown: Text; ETail: Text)
    var
        Base: Text;
    begin
        Rows(30);
        Base := 'F3.' + Name + '.';
        Cell(Base + 'K', Pg, 0, 0, '', Go + ';F<>7;A', KShown + '=' + Trace + KTail);
        if K < 30 then
            Cell(Base + 'N', Pg, 0, 0, '', Go + ';F<>' + Format(K) + ';A', NShown + '=' + Trace + NTail);
        if K > 1 then
            Cell(Base + 'P', Pg, 0, 0, '', Go + ';F..' + Format(K - 1) + ';A', PShown + '=' + Trace + PTail);
        Cell(Base + 'E', Pg, 0, 0, '', Go + ';F0;A', EShown + '=' + Trace + ETail);
    end;

    [Test]
    procedure F2_25()
    begin
        F2(25, false,
            '23>24>25>25=O;R23-25;R23-3;|F;R23;V23;v23;R24-25;R24;R22-3;|F;R24;V24;v24;R25;R22-3;|A;R25;R25;A25;R25;R25;R22-3;R25;',
            '24>25>25>25=O;R24-25;R24-4;|F;R24;V24;v24;R25;R23-4;|F;R25;V25;v25;R25;R23-4;|A;R25;R25;A25;R25;R25;R23-4;R25;',
            '22>23>25>25=O;R22-25;R22-2;|F;R22;V22;v22;R23-25;R23;R21-2;|F;R23;V23;v23;R25;R21-2;|A;R25;R25;A25;R25;R25;R21-2;R25;',
            '24>25>23>23=O;R24-25;R24-4;|F;R24;V24;v24;R25;R23-4;|F;R25;V25;v25;R23-3;|A;R23;R23;A23;R23;R23-3;R23;',
            '24>25>25=O;R24-25;R24-4;|F;R24;V24;v24;R25;R23-4;|A;R25;R25;A25;R25;R25;R23-4;R25;',
            '22>25>25=O;R22-25;R22-2;|F;R22;V22;v22;R25;R21-2;|A;R25;R25;A25;R25;R25;R21-2;R25;');
    end;

    [Test]
    procedure F2_60()
    begin
        F2(60, false,
            '58>59>60>60=O;R58-60;R58-38;|F;R58;V58;v58;R59-60;R59;R57-38;|F;R59;V59;v59;R60;R57-38;|A;R60;R60;A60;R60;R60;R57-38;R60;',
            '59>60>60>60=O;R59-60;R59-39;|F;R59;V59;v59;R60;R58-39;|F;R60;V60;v60;R60;R58-39;|A;R60;R60;A60;R60;R60;R58-39;R60;',
            '57>58>60>60=O;R57-60;R57-37;|F;R57;V57;v57;R58-60;R58;R56-37;|F;R58;V58;v58;R60;R56-37;|A;R60;R60;A60;R60;R60;R56-37;R60;',
            '59>60>58>58=O;R59-60;R59-39;|F;R59;V59;v59;R60;R58-39;|F;R60;V60;v60;R58-38;|A;R58;R58;A58;R58;R58-38;R58;',
            '59>60>60=O;R59-60;R59-39;|F;R59;V59;v59;R60;R58-39;|A;R60;R60;A60;R60;R60;R58-39;R60;',
            '57>60>60=O;R57-60;R57-37;|F;R57;V57;v57;R60;R56-37;|A;R60;R60;A60;R60;R60;R56-37;R60;');
    end;

    [Test]
    procedure F2_25_Action()
    begin
        F2(25, true,
            '23>24>24>25>25=O;R23-25;R23-3;|F;R23;V23;v23;R24-25;R24;R22-3;|A;R24;R24;A24;R24;R24-25;R24;R22-3;|F;R24;V24;v24;R25;R22-3;|A;R25;R25;A25;R25;R25;R22-3;R25;',
            '24>25>25>25>25=O;R24-25;R24-4;|F;R24;V24;v24;R25;R23-4;|A;R25;R25;A25;R25;R25;R23-4;|F;R25;V25;v25;R25;R23-4;|A;R25;R25;A25;R25;R25;R23-4;R25;',
            '22>23>23>25>25=O;R22-25;R22-2;|F;R22;V22;v22;R23-25;R23;R21-2;|A;R23;R23;A23;R23;R23-25;R23;R21-2;|F;R23;V23;v23;R25;R21-2;|A;R25;R25;A25;R25;R25;R21-2;R25;',
            '24>25>25>23>23=O;R24-25;R24-4;|F;R24;V24;v24;R25;R23-4;|A;R25;R25;A25;R25;R25;R23-4;|F;R25;V25;v25;R23-3;|A;R23;R23;A23;R23;R23-3;R23;',
            '24>25>25=O;R24-25;R24-4;|F;R24;V24;v24;R25;R23-4;|A;R25;R25;A25;R25;R25;R23-4;R25;',
            '22>25>25=O;R22-25;R22-2;|F;R22;V22;v22;R25;R21-2;|A;R25;R25;A25;R25;R25;R21-2;R25;');
    end;

    [Test]
    procedure F2_60_Action()
    begin
        F2(60, true,
            '58>59>59>60>60=O;R58-60;R58-38;|F;R58;V58;v58;R59-60;R59;R57-38;|A;R59;R59;A59;R59;R59-60;R59;R57-38;|F;R59;V59;v59;R60;R57-38;|A;R60;R60;A60;R60;R60;R57-38;R60;',
            '59>60>60>60>60=O;R59-60;R59-39;|F;R59;V59;v59;R60;R58-39;|A;R60;R60;A60;R60;R60;R58-39;|F;R60;V60;v60;R60;R58-39;|A;R60;R60;A60;R60;R60;R58-39;R60;',
            '57>58>58>60>60=O;R57-60;R57-37;|F;R57;V57;v57;R58-60;R58;R56-37;|A;R58;R58;A58;R58;R58-60;R58;R56-37;|F;R58;V58;v58;R60;R56-37;|A;R60;R60;A60;R60;R60;R56-37;R60;',
            '59>60>60>58>58=O;R59-60;R59-39;|F;R59;V59;v59;R60;R58-39;|A;R60;R60;A60;R60;R60;R58-39;|F;R60;V60;v60;R58-38;|A;R58;R58;A58;R58;R58-38;R58;',
            '59>60>60=O;R59-60;R59-39;|F;R59;V59;v59;R60;R58-39;|A;R60;R60;A60;R60;R60;R58-39;R60;',
            '57>60>60=O;R57-60;R57-37;|F;R57;V57;v57;R60;R56-37;|A;R60;R60;A60;R60;R60;R56-37;R60;');
    end;

    [Test]
    [HandlerFunctions('HW')]
    procedure F3_W_G1()
    begin
        F3('W', '1', 'G1', 1, 'O;R1-20;R1;R1;C1;|G;',
            '1>1>1>1', '|F;V1;v1;R1-6;R8-21;R1;R1;C1;|A;R1;A1;R1;R1-6;R8-21;R1;R1;C1;',
            '1>1>2>2', '|F;V1;v1;R2-21;R2;R2;C2;|A;R2;A2;R2;R2-21;R2;R2;C2;',
            '', '',
            '1>1>0>0', '|F;V1;v1;N0;C0;N0;C0;|A;A0;N0;C0;N0;C0;');
    end;

    [Test]
    [HandlerFunctions('HW')]
    procedure F3_W_G15()
    begin
        F3('W', '15', 'G15', 15, 'O;R1-20;R1;R1;C1;|G;' + Walk(2, 15),
            '1>15>15>15', '|F;V15;v15;R15-30;R15-8;R6-1;R15;R15;C15;|A;R15;A15;R15;R15-30;R15-8;R6-1;R15;R15;C15;',
            '1>15>16>16', '|F;V15;v15;R16-30;R16;R14-1;R16;R16;C16;|A;R16;A16;R16;R16-30;R16;R14-1;R16;R16;C16;',
            '1>15>14>14', '|F;V15;v15;R14-1;R14;R14;C14;|A;R14;A14;R14;R14-1;R14;R14;C14;',
            '1>15>0>0', '|F;V15;v15;N0;C0;N0;C0;|A;A0;N0;C0;N0;C0;');
    end;

    [Test]
    [HandlerFunctions('HW')]
    procedure F3_W_G30()
    begin
        F3('W', '30', 'G30', 30, 'O;R1-20;R1;R1;C1;|G;' + Walk(2, 19) + 'R20-30;' + Walk(20, 30),
            '1>30>30>30', '|F;V30;v30;R30-10;R30;R10-8;R6-1;R30;R30;C30;|A;R30;A30;R30;R30-10;R30;R10-8;R6-1;R30;R30;C30;',
            '', '',
            '1>30>29>29', '|F;V30;v30;R29-9;R29;R9-1;R29;R29;C29;|A;R29;A29;R29;R29-9;R29;R9-1;R29;R29;C29;',
            '1>30>0>0', '|F;V30;v30;N0;C0;N0;C0;|A;A0;N0;C0;N0;C0;');
    end;

    [Test]
    [HandlerFunctions('HW')]
    procedure F3_W_G1_G15()
    begin
        F3('W', '1x15', 'G1;G15', 15, 'O;R1-20;R1;R1;C1;|G;|G;' + Walk(2, 15),
            '1>1>15>15>15', '|F;V15;v15;R15-30;R15-8;R6-1;R15;R15;C15;|A;R15;A15;R15;R15-30;R15-8;R6-1;R15;R15;C15;',
            '1>1>15>16>16', '|F;V15;v15;R16-30;R16;R14-1;R16;R16;C16;|A;R16;A16;R16;R16-30;R16;R14-1;R16;R16;C16;',
            '1>1>15>14>14', '|F;V15;v15;R14-1;R14;R14;C14;|A;R14;A14;R14;R14-1;R14;R14;C14;',
            '1>1>15>0>0', '|F;V15;v15;N0;C0;N0;C0;|A;A0;N0;C0;N0;C0;');
    end;

    [Test]
    [HandlerFunctions('HW')]
    procedure F3_W_G15_G30()
    begin
        F3('W', '15x30', 'G15;G30', 30, 'O;R1-20;R1;R1;C1;|G;' + Walk(2, 15) + '|G;' + Walk(1, 19) + 'R20-30;' + Walk(20, 30),
            '1>15>30>30>30', '|F;V30;v30;R30-10;R30;R10-8;R6-1;R30;R30;C30;|A;R30;A30;R30;R30-10;R30;R10-8;R6-1;R30;R30;C30;',
            '', '',
            '1>15>30>29>29', '|F;V30;v30;R29-9;R29;R9-1;R29;R29;C29;|A;R29;A29;R29;R29-9;R29;R9-1;R29;R29;C29;',
            '1>15>30>0>0', '|F;V30;v30;N0;C0;N0;C0;|A;A0;N0;C0;N0;C0;');
    end;

    [Test]
    [HandlerFunctions('HW')]
    procedure F3_W_G30_G1()
    begin
        F3('W', '30x1', 'G30;G1', 1, 'O;R1-20;R1;R1;C1;|G;' + Walk(2, 19) + 'R20-30;' + Walk(20, 30) + '|G;R1;R1;C1;',
            '1>30>1>1>1', '|F;V1;v1;R1-6;R8-21;R1;R21-30;R1;R1;C1;|A;R1;A1;R1;R1-6;R8-21;R1;R21-30;R1;R1;C1;',
            '1>30>1>2>2', '|F;V1;v1;R2-21;R2;R21-30;R2;R2;C2;|A;R2;A2;R2;R2-21;R2;R21-30;R2;R2;C2;',
            '', '',
            '1>30>1>0>0', '|F;V1;v1;N0;C0;N0;C0;|A;A0;N0;C0;N0;C0;');
    end;

    [Test]
    [HandlerFunctions('HW')]
    procedure F3_W_G15_G15()
    begin
        F3('W', '15x15', 'G15;G15', 15, 'O;R1-20;R1;R1;C1;|G;' + Walk(2, 15) + '|G;' + Walk(1, 15),
            '1>15>15>15>15', '|F;V15;v15;R15-30;R15-8;R6-1;R15;R15;C15;|A;R15;A15;R15;R15-30;R15-8;R6-1;R15;R15;C15;',
            '1>15>15>16>16', '|F;V15;v15;R16-30;R16;R14-1;R16;R16;C16;|A;R16;A16;R16;R16-30;R16;R14-1;R16;R16;C16;',
            '1>15>15>14>14', '|F;V15;v15;R14-1;R14;R14;C14;|A;R14;A14;R14;R14-1;R14;R14;C14;',
            '1>15>15>0>0', '|F;V15;v15;N0;C0;N0;C0;|A;A0;N0;C0;N0;C0;');
    end;

    [Test]
    [HandlerFunctions('HWI')]
    procedure F3_WI_G1()
    begin
        F3('WI', '1', 'G1', 1, 'O;R1-20;R1;|G;',
            '1>1>1>1', '|F;V1;v1;R1-6;R8-21;R1;|A;R1;A1;R1;R1-6;R8-21;R1;',
            '1>1>2>2', '|F;V1;v1;R2-21;R2;|A;R2;A2;R2;R2-21;R2;',
            '', '',
            '1>1>>', '|F;V1;v1;|A;A0;');
    end;

    [Test]
    [HandlerFunctions('HWI')]
    procedure F3_WI_G15()
    begin
        F3('WI', '15', 'G15', 15, 'O;R1-20;R1;|G;',
            '1>15>15>15', '|F;R15;V15;v15;R15-30;R15-8;R6-1;|A;R15;R15;A15;R15;R15-30;R15-8;R6-1;R15;',
            '1>15>16>16', '|F;R15;V15;v15;R16-30;R16;R14-1;|A;R16;R16;A16;R16;R16-30;R16;R14-1;R16;',
            '1>15>14>14', '|F;R15;V15;v15;R14-1;|A;R14;R14;A14;R14;R14-1;R14;',
            '1>15>>', '|F;R15;V15;v15;|A;A0;');
    end;

    [Test]
    [HandlerFunctions('HWI')]
    procedure F3_WI_G30()
    begin
        F3('WI', '30', 'G30', 30, 'O;R1-20;R1;|G;R19-30;',
            '1>30>30>30', '|F;V30;v30;R30-10;|A;R30;R30;A30;R30;R30-10;R30;',
            '', '',
            '1>30>29>29', '|F;V30;v30;R29-9;|A;R29;R29;A29;R29;R29-9;R29;',
            '1>30>>', '|F;V30;v30;|A;A0;');
    end;

    [Test]
    [HandlerFunctions('HWI')]
    procedure F3_WI_G1_G15()
    begin
        F3('WI', '1x15', 'G1;G15', 15, 'O;R1-20;R1;|G;|G;',
            '1>1>15>15>15', '|F;R15;V15;v15;R15-30;R15-8;R6-1;|A;R15;R15;A15;R15;R15-30;R15-8;R6-1;R15;',
            '1>1>15>16>16', '|F;R15;V15;v15;R16-30;R16;R14-1;|A;R16;R16;A16;R16;R16-30;R16;R14-1;R16;',
            '1>1>15>14>14', '|F;R15;V15;v15;R14-1;|A;R14;R14;A14;R14;R14-1;R14;',
            '1>1>15>>', '|F;R15;V15;v15;|A;A0;');
    end;

    [Test]
    [HandlerFunctions('HWI')]
    procedure F3_WI_G15_G30()
    begin
        F3('WI', '15x30', 'G15;G30', 30, 'O;R1-20;R1;|G;|G;R19-30;',
            '1>15>30>30>30', '|F;V30;v30;R30-10;|A;R30;R30;A30;R30;R30-10;R30;',
            '', '',
            '1>15>30>29>29', '|F;V30;v30;R29-9;|A;R29;R29;A29;R29;R29-9;R29;',
            '1>15>30>>', '|F;V30;v30;|A;A0;');
    end;

    [Test]
    [HandlerFunctions('HWI')]
    procedure F3_WI_G30_G1()
    begin
        F3('WI', '30x1', 'G30;G1', 1, 'O;R1-20;R1;|G;R19-30;|G;',
            '1>30>1>1>1', '|F;R1;V1;v1;R1-6;R8-21;R1;|A;R1;A1;R1;R1-6;R8-21;R1;',
            '1>30>1>2>2', '|F;R1;V1;v1;R2-21;R2;|A;R2;A2;R2;R2-21;R2;',
            '', '',
            '1>30>1>>', '|F;R1;V1;v1;|A;A0;');
    end;

    [Test]
    [HandlerFunctions('HWI')]
    procedure F3_WI_G15_G15()
    begin
        F3('WI', '15x15', 'G15;G15', 15, 'O;R1-20;R1;|G;|G;',
            '1>15>15>15>15', '|F;R15;V15;v15;R15-30;R15-8;R6-1;|A;R15;R15;A15;R15;R15-30;R15-8;R6-1;R15;',
            '1>15>15>16>16', '|F;R15;V15;v15;R16-30;R16;R14-1;|A;R16;R16;A16;R16;R16-30;R16;R14-1;R16;',
            '1>15>15>14>14', '|F;R15;V15;v15;R14-1;|A;R14;R14;A14;R14;R14-1;R14;',
            '1>15>15>>', '|F;R15;V15;v15;|A;A0;');
    end;

    [Test]
    procedure F1_25_U_R_NR()
    begin
        F1('R,NR', 25, false,
            '25>24>24=O;R25-5;|F;R25;V25;v25;R24-4;R24;R4-1;|A;R24;R24;A24;R24;R24-4;R24;R4-1;R24;',
            '24>25>25=O;R24-25;R24-4;|F;R24;V24;v24;R25;R23-4;R25;R4-1;|A;R25;R25;A25;R25;R25;R23-4;R25;R4-1;R25;',
            '22>25>25=O;R22-25;R22-2;|F;R22;V22;v22;R25;R21-2;R25;R2-1;|A;R25;R25;A25;R25;R25;R21-2;R25;R2-1;R25;');
    end;

    [Test]
    procedure F1_25_U_RC_All()
    begin
        F1('RC,All', 25, false,
            '25>24>24=O;R25-5;R25;R25;C25;|F;V25;v25;R24-4;R24;R4-1;R24;R24;C24;|A;R24;A24;R24;R24-4;R24;R4-1;R24;R24;C24;',
            '24>25>25=O;R24-25;R24-4;R24;R24;C24;|F;V24;v24;R25;R23-4;R25;R4-1;R25;R25;C25;|A;R25;A25;R25;R25;R23-4;R25;R4-1;R25;R25;C25;',
            '22>25>25=O;R22-25;R22-2;R22;R22;C22;|F;V22;v22;R25;R21-2;R25;R2-1;R25;R25;C25;|A;R25;A25;R25;R25;R21-2;R25;R2-1;R25;R25;C25;');
    end;

    [Test]
    procedure F1_41_U_R_NR()
    begin
        F1('R,NR', 41, false,
            '41>40>40=O;R41-21;|F;R41;V41;v41;R40-20;R40;R20-1;|A;R40;R40;A40;R40;R40-20;R40;R20-1;R40;',
            '40>41>41=O;R40-41;R40-20;|F;R40;V40;v40;R41;R39-20;R41;R20-1;|A;R41;R41;A41;R41;R41;R39-20;R41;R20-1;R41;',
            '38>41>41=O;R38-41;R38-18;|F;R38;V38;v38;R41;R37-18;R41;R18-1;|A;R41;R41;A41;R41;R41;R37-18;R41;R18-1;R41;');
    end;

    [Test]
    procedure F1_41_U_RC_All()
    begin
        F1('RC,All', 41, false,
            '41>40>40=O;R41-21;R41;R41;C41;|F;V41;v41;R40-20;R40;R20-1;R40;R40;C40;|A;R40;A40;R40;R40-20;R40;R20-1;R40;R40;C40;',
            '40>41>41=O;R40-41;R40-20;R40;R40;C40;|F;V40;v40;R41;R39-20;R41;R20-1;R41;R41;C41;|A;R41;A41;R41;R41;R39-20;R41;R20-1;R41;R41;C41;',
            '38>41>41=O;R38-41;R38-18;R38;R38;C38;|F;V38;v38;R41;R37-18;R41;R18-1;R41;R41;C41;|A;R41;A41;R41;R41;R37-18;R41;R18-1;R41;R41;C41;');
    end;

    [Test]
    procedure F1_60_U_R_NR()
    begin
        F1('R,NR', 60, false,
            '60>59>59=O;R60-40;|F;R60;V60;v60;R59-39;R59;R39-19;R59;R19-1;|A;R59;R59;A59;R59;R59-39;R59;R39-19;R59;R19-1;R59;',
            '59>60>60=O;R59-60;R59-39;|F;R59;V59;v59;R60;R58-39;R60;R39-19;R60;R19-1;|A;R60;R60;A60;R60;R60;R58-39;R60;R39-19;R60;R19-1;R60;',
            '57>60>60=O;R57-60;R57-37;|F;R57;V57;v57;R60;R56-37;R60;R37-17;R60;R17-1;|A;R60;R60;A60;R60;R60;R56-37;R60;R37-17;R60;R17-1;R60;');
    end;

    [Test]
    procedure F1_60_U_RC_All()
    begin
        F1('RC,All', 60, false,
            '60>59>59=O;R60-40;R60;R60;C60;|F;V60;v60;R59-39;R59;R39-19;R59;R19-1;R59;R59;C59;|A;R59;A59;R59;R59-39;R59;R39-19;R59;R19-1;R59;R59;C59;',
            '59>60>60=O;R59-60;R59-39;R59;R59;C59;|F;V59;v59;R60;R58-39;R60;R39-19;R60;R19-1;R60;R60;C60;|A;R60;A60;R60;R60;R58-39;R60;R39-19;R60;R19-1;R60;R60;C60;',
            '57>60>60=O;R57-60;R57-37;R57;R57;C57;|F;V57;v57;R60;R56-37;R60;R37-17;R60;R17-1;R60;R60;C60;|A;R60;A60;R60;R60;R56-37;R60;R37-17;R60;R17-1;R60;R60;C60;');
    end;

    [Test]
    procedure F1_25_V_R_NR()
    begin
        F1('R,NR', 25, true,
            '25>24>24=O;R25;|F;V25;v25;R24-4;R24;R4-1;|A;R24;R24;A24;R24;R24-4;R24;R4-1;R24;',
            '24>25>25=O;R24-25;R24;|F;V24;v24;R25;R23-4;R25;R4-1;|A;R25;R25;A25;R25;R25;R23-4;R25;R4-1;R25;',
            '22>25>25=O;R22-25;R22;|F;V22;v22;R25;R21-2;R25;R2-1;|A;R25;R25;A25;R25;R25;R21-2;R25;R2-1;R25;');
    end;

    [Test]
    procedure F1_25_V_RC_All()
    begin
        F1('RC,All', 25, true,
            '25>24>24=O;R25;R25;C25;|F;V25;v25;R24-4;R24;R4-1;R24;R24;C24;|A;R24;A24;R24;R24-4;R24;R4-1;R24;R24;C24;',
            '24>25>25=O;R24-25;R24;R24;C24;|F;V24;v24;R25;R23-4;R25;R4-1;R25;R25;C25;|A;R25;A25;R25;R25;R23-4;R25;R4-1;R25;R25;C25;',
            '22>25>25=O;R22-25;R22;R22;C22;|F;V22;v22;R25;R21-2;R25;R2-1;R25;R25;C25;|A;R25;A25;R25;R25;R21-2;R25;R2-1;R25;R25;C25;');
    end;

    [Test]
    procedure F1_41_V_R_NR()
    begin
        F1('R,NR', 41, true,
            '41>40>40=O;R41;|F;V41;v41;R40-20;R40;R20-1;|A;R40;R40;A40;R40;R40-20;R40;R20-1;R40;',
            '40>41>41=O;R40-41;R40;|F;V40;v40;R41;R39-20;R41;R20-1;|A;R41;R41;A41;R41;R41;R39-20;R41;R20-1;R41;',
            '38>41>41=O;R38-41;R38;|F;V38;v38;R41;R37-18;R41;R18-1;|A;R41;R41;A41;R41;R41;R37-18;R41;R18-1;R41;');
    end;

    [Test]
    procedure F1_41_V_RC_All()
    begin
        F1('RC,All', 41, true,
            '41>40>40=O;R41;R41;C41;|F;V41;v41;R40-20;R40;R20-1;R40;R40;C40;|A;R40;A40;R40;R40-20;R40;R20-1;R40;R40;C40;',
            '40>41>41=O;R40-41;R40;R40;C40;|F;V40;v40;R41;R39-20;R41;R20-1;R41;R41;C41;|A;R41;A41;R41;R41;R39-20;R41;R20-1;R41;R41;C41;',
            '38>41>41=O;R38-41;R38;R38;C38;|F;V38;v38;R41;R37-18;R41;R18-1;R41;R41;C41;|A;R41;A41;R41;R41;R37-18;R41;R18-1;R41;R41;C41;');
    end;

    [Test]
    procedure F1_60_V_R_NR()
    begin
        F1('R,NR', 60, true,
            '60>59>59=O;R60;|F;V60;v60;R59-39;R59;R39-19;|A;R59;R59;A59;R59;R59-39;R59;R39-19;R59;R19-1;R59;',
            '59>60>60=O;R59-60;R59;|F;V59;v59;R60;R58-39;R60;R39-19;|A;R60;R60;A60;R60;R60;R58-39;R60;R39-19;R60;R19-1;R60;',
            '57>60>60=O;R57-60;R57;|F;V57;v57;R60;R56-37;R60;R37-17;|A;R60;R60;A60;R60;R60;R56-37;R60;R37-17;R60;R17-1;R60;');
    end;

    [Test]
    procedure F1_60_V_RC_All()
    begin
        F1('RC,All', 60, true,
            '60>59>59=O;R60;R60;C60;|F;V60;v60;R59-39;R59;R39-19;R59;R59;C59;|A;R59;A59;R59;R59-39;R59;R39-19;R59;R19-1;R59;R59;C59;',
            '59>60>60=O;R59-60;R59;R59;C59;|F;V59;v59;R60;R58-39;R60;R39-19;R60;R60;C60;|A;R60;A60;R60;R60;R58-39;R60;R39-19;R60;R19-1;R60;R60;C60;',
            '57>60>60=O;R57-60;R57;R57;C57;|F;V57;v57;R60;R56-37;R60;R37-17;R60;R60;C60;|A;R60;A60;R60;R60;R56-37;R60;R37-17;R60;R17-1;R60;R60;C60;');
    end;
}
