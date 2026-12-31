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
    [HandlerFunctions('HWI')]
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
    [HandlerFunctions('HWI')]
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
    [HandlerFunctions('HWI')]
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
    [HandlerFunctions('HWI')]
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

    // InsertAllowed = false and CurrPage.Editable := true. Pos = row of the Rec.Get (0 = none). EPlain is the empty result
    // without OnNewRecord (LRCI, SRCI), ENew the one with it (LAI, SAI). PTail '' with Pos = 0: no such cell.
    local procedure F4(Pages: Text; N: Integer; Pos: Integer; KeepExp: Text; NextExp: Text; PrevExp: Text; EPlain: Text; ENew: Text)
    var
        Pg: Text;
        Base: Text;
        K: Integer;
    begin
        Rows(N);
        K := Pos;
        if K = 0 then
            K := 1;
        Base := 'F4.' + Format(N) + '.' + Format(Pos) + '.';
        foreach Pg in Pages.Split(',') do begin
            Cell(Base + 'K', Pg, Pos, 1, '', 'F<>7;A', KeepExp);
            Cell(Base + 'N', Pg, Pos, 1, '', 'F<>' + Format(K) + ';A', NextExp);
            if K > 1 then
                Cell(Base + 'P', Pg, Pos, 1, '', 'F..' + Format(K - 1) + ';A', PrevExp);
            if Pg in ['LRCI', 'SRCI'] then
                Cell(Base + 'E', Pg, Pos, 1, '', 'F0;A', EPlain)
            else
                Cell(Base + 'E', Pg, Pos, 1, '', 'F0;A', ENew);
        end;
    end;

    // CurrPage.Editable := false on a sheet: a filter to no row and back.
    local procedure F5(N: Integer; Pos: Integer; From3: Text; AllRows: Text; Twice: Text; TwiceAll: Text)
    var
        Base: Text;
    begin
        Rows(N);
        Base := 'F5.' + Format(N) + '.' + Format(Pos) + '.';
        Cell(Base + 'from3', 'W', Pos, 2, '', 'F0;F3..;A', From3);
        Cell(Base + 'all', 'W', Pos, 2, '', 'F0;F;A', AllRows);
        Cell(Base + 'twice', 'W', Pos, 2, '', 'F0;F3..;F0;F3..;A', Twice);
        Cell(Base + 'twiceall', 'W', Pos, 2, '', 'F0;F;F0;F;A', TwiceAll);
    end;

    // A view of V rows out of V + 1 on a sheet: the shown row is the first, a middle or the last one, kept or dropped.
    local procedure F6(V: Integer; Kept1: Text; KeptM: Text; KeptL: Text; Next1: Text; NextM: Text; NextL: Text; Prev: Text)
    var
        Base: Text;
        M: Integer;
    begin
        Rows(V + 1);
        M := V div 2;
        Base := 'F6.' + Format(V) + '.';
        Cell(Base + 'kept1', 'W', 1, 0, '', 'F<>7;A', Kept1);
        Cell(Base + 'keptm', 'W', M, 0, '', 'F<>7;A', KeptM);
        Cell(Base + 'keptl', 'W', V + 1, 0, '', 'F<>7;A', KeptL);
        Cell(Base + 'next1', 'W', 1, 0, '', 'F<>1;A', Next1);
        Cell(Base + 'nextm', 'W', M, 0, '', 'F<>' + Format(M) + ';A', NextM);
        Cell(Base + 'nextl', 'W', V, 0, '', 'F<>' + Format(V) + ';A', NextL);
        Cell(Base + 'prev', 'W', V + 1, 0, '', 'F..' + Format(V) + ';A', Prev);
    end;

    [Test]
    [HandlerFunctions('HSRCI,HSAI')]
    procedure F4_8_NoGet()
    begin
        F4('LRCI,LAI,SRCI,SAI', 8, 0,
            '1>1>1=O;R1-8;R1;R1;C1;|F;V1;v1;R1-6;R8;R1;R1;C1;|A;R1;A1;R1;R1-6;R8;R1;R1;C1;',
            '1>2>2=O;R1-8;R1;R1;C1;|F;V1;v1;R2-8;R2;R2;C2;|A;R2;A2;R2;R2-8;R2;R2;C2;',
            '',
            '1>>=O;R1-8;R1;R1;C1;|F;V1;v1;C0;|A;A0;C0;',
            '1>>=O;R1-8;R1;R1;C1;|F;V1;v1;N0;C0;|A;A0;N0;C0;');
    end;

    [Test]
    [HandlerFunctions('HSRCI,HSAI')]
    procedure F4_8_Get5()
    begin
        F4('LRCI,LAI,SRCI,SAI', 8, 5,
            '5>5>5=O;R5-8;R5-1;R5;R5;C5;|F;V5;v5;R5-6;R8;R5-1;R5;R5;C5;|A;R5;A5;R5;R5-6;R8;R5-1;R5;R5;C5;',
            '5>6>6=O;R5-8;R5-1;R5;R5;C5;|F;V5;v5;R6-8;R6;R4-1;R6;R6;C6;|A;R6;A6;R6;R6-8;R6;R4-1;R6;R6;C6;',
            '5>4>4=O;R5-8;R5-1;R5;R5;C5;|F;V5;v5;R4-1;R4;R4;C4;|A;R4;A4;R4;R4-1;R4;R4;C4;',
            '5>>=O;R5-8;R5-1;R5;R5;C5;|F;V5;v5;C0;|A;A0;C0;',
            '5>>=O;R5-8;R5-1;R5;R5;C5;|F;V5;v5;N0;C0;|A;A0;N0;C0;');
    end;

    [Test]
    [HandlerFunctions('HSRCI,HSAI')]
    procedure F4_30_Get5()
    begin
        F4('SRCI,SAI', 30, 5,
            '5>5>5=O;R5-24;R5-1;R5;R5;C5;|F;V5;v5;R5-6;R8-25;R5-1;R5;R5;C5;|A;R5;A5;R5;R5-6;R8-25;R5-1;R5;R5;C5;',
            '5>6>6=O;R5-24;R5-1;R5;R5;C5;|F;V5;v5;R6-25;R6;R4-1;R6;R6;C6;|A;R6;A6;R6;R6-25;R6;R4-1;R6;R6;C6;',
            '5>4>4=O;R5-24;R5-1;R5;R5;C5;|F;V5;v5;R4-1;R4;R4;C4;|A;R4;A4;R4;R4-1;R4;R4;C4;',
            '5>>=O;R5-24;R5-1;R5;R5;C5;|F;V5;v5;C0;|A;A0;C0;',
            '5>>=O;R5-24;R5-1;R5;R5;C5;|F;V5;v5;N0;C0;|A;A0;N0;C0;');
    end;

    [Test]
    [HandlerFunctions('HW')]
    procedure F5_8_NoGet()
    begin
        F5(8, 0,
            '1>>3>3=O;R1-8;R1;R1;C1;|F;V1;v1;|F;V0;v0;R3-8;R3;R3;C3;|A;R3;A3;R3;R3-8;R3;R3;C3;',
            '1>>1>1=O;R1-8;R1;R1;C1;|F;V1;v1;|F;V0;v0;R1-8;R1;R1;C1;|A;R1;A1;R1;R1-8;R1;R1;C1;',
            '1>>3>>3>3=O;R1-8;R1;R1;C1;|F;V1;v1;|F;V0;v0;R3-8;R3;R3;C3;|F;V3;v3;|F;V0;v0;R3-8;R3;R3;C3;|A;R3;A3;R3;R3-8;R3;R3;C3;',
            '1>>1>>1>1=O;R1-8;R1;R1;C1;|F;V1;v1;|F;V0;v0;R1-8;R1;R1;C1;|F;V1;v1;|F;V0;v0;R1-8;R1;R1;C1;|A;R1;A1;R1;R1-8;R1;R1;C1;');
    end;

    [Test]
    [HandlerFunctions('HW')]
    procedure F5_8_Get5()
    begin
        F5(8, 5,
            '5>>3>3=O;R5-8;R5-1;R5;R5;C5;|F;V5;v5;|F;V0;v0;R3-8;R3;R3;C3;|A;R3;A3;R3;R3-8;R3;R3;C3;',
            '5>>1>1=O;R5-8;R5-1;R5;R5;C5;|F;V5;v5;|F;V0;v0;R1-8;R1;R1;C1;|A;R1;A1;R1;R1-8;R1;R1;C1;',
            '5>>3>>3>3=O;R5-8;R5-1;R5;R5;C5;|F;V5;v5;|F;V0;v0;R3-8;R3;R3;C3;|F;V3;v3;|F;V0;v0;R3-8;R3;R3;C3;|A;R3;A3;R3;R3-8;R3;R3;C3;',
            '5>>1>>1>1=O;R5-8;R5-1;R5;R5;C5;|F;V5;v5;|F;V0;v0;R1-8;R1;R1;C1;|F;V1;v1;|F;V0;v0;R1-8;R1;R1;C1;|A;R1;A1;R1;R1-8;R1;R1;C1;');
    end;

    [Test]
    [HandlerFunctions('HW')]
    procedure F5_30_NoGet()
    begin
        F5(30, 0,
            '1>>3>3=O;R1-20;R1;R1;C1;|F;V1;v1;|F;V0;v0;R3-22;R3;R3;C3;|A;R3;A3;R3;R3-22;R3;R3;C3;',
            '1>>1>1=O;R1-20;R1;R1;C1;|F;V1;v1;|F;V0;v0;R1-20;R1;R1;C1;|A;R1;A1;R1;R1-20;R1;R1;C1;',
            '1>>3>>3>3=O;R1-20;R1;R1;C1;|F;V1;v1;|F;V0;v0;R3-22;R3;R3;C3;|F;V3;v3;|F;V0;v0;R3-22;R3;R3;C3;|A;R3;A3;R3;R3-22;R3;R3;C3;',
            '1>>1>>1>1=O;R1-20;R1;R1;C1;|F;V1;v1;|F;V0;v0;R1-20;R1;R1;C1;|F;V1;v1;|F;V0;v0;R1-20;R1;R1;C1;|A;R1;A1;R1;R1-20;R1;R1;C1;');
    end;

    [Test]
    [HandlerFunctions('HW')]
    procedure F6_19()
    begin
        F6(19,
            '1>1>1=O;R1-20;R1;R1;C1;|F;V1;v1;R1-6;R8-20;R1;R1;C1;|A;R1;A1;R1;R1-6;R8-20;R1;R1;C1;',
            '9>9>9=O;R9-20;R9-1;R9;R9;C9;|F;V9;v9;R9-20;R9-8;R6-1;R9;R9;C9;|A;R9;A9;R9;R9-20;R9-8;R6-1;R9;R9;C9;',
            '20>20>20=O;R20-1;R20;R20;C20;|F;V20;v20;R20-8;R6-1;R20;R20;C20;|A;R20;A20;R20;R20-8;R6-1;R20;R20;C20;',
            '1>2>2=O;R1-20;R1;R1;C1;|F;V1;v1;R2-20;R2;R2;C2;|A;R2;A2;R2;R2-20;R2;R2;C2;',
            '9>10>10=O;R9-20;R9-1;R9;R9;C9;|F;V9;v9;R10-20;R10;R8-1;R10;R10;C10;|A;R10;A10;R10;R10-20;R10;R8-1;R10;R10;C10;',
            '19>20>20=O;R19-20;R19-1;R19;R19;C19;|F;V19;v19;R20;R18-1;R20;R20;C20;|A;R20;A20;R20;R20;R18-1;R20;R20;C20;',
            '20>19>19=O;R20-1;R20;R20;C20;|F;V20;v20;R19-1;R19;R19;C19;|A;R19;A19;R19;R19-1;R19;R19;C19;');
    end;

    [Test]
    [HandlerFunctions('HW')]
    procedure F6_20()
    begin
        F6(20,
            '1>1>1=O;R1-20;R1;R1;C1;|F;V1;v1;R1-6;R8-21;R1;R1;C1;|A;R1;A1;R1;R1-6;R8-21;R1;R1;C1;',
            '10>10>10=O;R10-21;R10-1;R10;R10;C10;|F;V10;v10;R10-21;R10-8;R6-1;R10;R10;C10;|A;R10;A10;R10;R10-21;R10-8;R6-1;R10;R10;C10;',
            '21>21>21=O;R21-1;R21;R21;C21;|F;V21;v21;R21-8;R6-1;R21;R21;C21;|A;R21;A21;R21;R21-8;R6-1;R21;R21;C21;',
            '1>2>2=O;R1-20;R1;R1;C1;|F;V1;v1;R2-21;R2;R2;C2;|A;R2;A2;R2;R2-21;R2;R2;C2;',
            '10>11>11=O;R10-21;R10-1;R10;R10;C10;|F;V10;v10;R11-21;R11;R9-1;R11;R11;C11;|A;R11;A11;R11;R11-21;R11;R9-1;R11;R11;C11;',
            '20>21>21=O;R20-21;R20-1;R20;R20;C20;|F;V20;v20;R21;R19-1;R21;R21;C21;|A;R21;A21;R21;R21;R19-1;R21;R21;C21;',
            '21>20>20=O;R21-1;R21;R21;C21;|F;V21;v21;R20-1;R20;R20;C20;|A;R20;A20;R20;R20-1;R20;R20;C20;');
    end;

    [Test]
    [HandlerFunctions('HW')]
    procedure F6_21()
    begin
        F6(21,
            '1>1>1=O;R1-20;R1;R1;C1;|F;V1;v1;R1-6;R8-21;R1;R1;C1;|A;R1;A1;R1;R1-6;R8-21;R1;R1;C1;',
            '10>10>10=O;R10-22;R10-1;R10;R10;C10;|F;V10;v10;R10-22;R10-8;R6-1;R10;R10;C10;|A;R10;A10;R10;R10-22;R10-8;R6-1;R10;R10;C10;',
            '22>22>22=O;R22-2;R22;R22;C22;|F;V22;v22;R22-8;R6-1;R22;R22;C22;|A;R22;A22;R22;R22-8;R6-1;R22;R22;C22;',
            '1>2>2=O;R1-20;R1;R1;C1;|F;V1;v1;R2-21;R2;R2;C2;|A;R2;A2;R2;R2-21;R2;R2;C2;',
            '10>11>11=O;R10-22;R10-1;R10;R10;C10;|F;V10;v10;R11-22;R11;R9-1;R11;R11;C11;|A;R11;A11;R11;R11-22;R11;R9-1;R11;R11;C11;',
            '21>22>22=O;R21-22;R21-1;R21;R21;C21;|F;V21;v21;R22;R20-1;R22;R22;C22;|A;R22;A22;R22;R22;R20-1;R22;R22;C22;',
            '22>21>21=O;R22-2;R22;R22;C22;|F;V22;v22;R21-1;R21;R21;C21;|A;R21;A21;R21;R21-1;R21;R21;C21;');
    end;

    [Test]
    [HandlerFunctions('HW')]
    procedure F6_22()
    begin
        F6(22,
            '1>1>1=O;R1-20;R1;R1;C1;|F;V1;v1;R1-6;R8-21;R1;R1;C1;|A;R1;A1;R1;R1-6;R8-21;R1;R1;C1;',
            '11>11>11=O;R11-23;R11-1;R11;R11;C11;|F;V11;v11;R11-23;R11-8;R6-1;R11;R11;C11;|A;R11;A11;R11;R11-23;R11-8;R6-1;R11;R11;C11;',
            '23>23>23=O;R23-3;R23;R23;C23;|F;V23;v23;R23-8;R6-2;R23;R2-1;R23;R23;C23;|A;R23;A23;R23;R23-8;R6-2;R23;R2-1;R23;R23;C23;',
            '1>2>2=O;R1-20;R1;R1;C1;|F;V1;v1;R2-21;R2;R2;C2;|A;R2;A2;R2;R2-21;R2;R2;C2;',
            '11>12>12=O;R11-23;R11-1;R11;R11;C11;|F;V11;v11;R12-23;R12;R10-1;R12;R12;C12;|A;R12;A12;R12;R12-23;R12;R10-1;R12;R12;C12;',
            '22>23>23=O;R22-23;R22-2;R22;R22;C22;|F;V22;v22;R23;R21-2;R23;R2-1;R23;R23;C23;|A;R23;A23;R23;R23;R21-2;R23;R2-1;R23;R23;C23;',
            '23>22>22=O;R23-3;R23;R23;C23;|F;V23;v23;R22-2;R22;R2-1;R22;R22;C22;|A;R22;A22;R22;R22-2;R22;R2-1;R22;R22;C22;');
    end;

    [Test]
    [HandlerFunctions('HW')]
    procedure F6_40()
    begin
        F6(40,
            '1>1>1=O;R1-20;R1;R1;C1;|F;V1;v1;R1-6;R8-21;R1;R1;C1;|A;R1;A1;R1;R1-6;R8-21;R1;R1;C1;',
            '20>20>20=O;R20-39;R20-1;R20;R20;C20;|F;V20;v20;R20-39;R20-8;R6-1;R20;R20;C20;|A;R20;A20;R20;R20-39;R20-8;R6-1;R20;R20;C20;',
            '41>41>41=O;R41-21;R41;R41;C41;|F;V41;v41;R41-21;R41;R21-8;R6-1;R41;R41;C41;|A;R41;A41;R41;R41-21;R41;R21-8;R6-1;R41;R41;C41;',
            '1>2>2=O;R1-20;R1;R1;C1;|F;V1;v1;R2-21;R2;R2;C2;|A;R2;A2;R2;R2-21;R2;R2;C2;',
            '20>21>21=O;R20-39;R20-1;R20;R20;C20;|F;V20;v20;R21-40;R21;R19-1;R21;R21;C21;|A;R21;A21;R21;R21-40;R21;R19-1;R21;R21;C21;',
            '40>41>41=O;R40-41;R40-20;R40;R40;C40;|F;V40;v40;R41;R39-20;R41;R20-1;R41;R41;C41;|A;R41;A41;R41;R41;R39-20;R41;R20-1;R41;R41;C41;',
            '41>40>40=O;R41-21;R41;R41;C41;|F;V41;v41;R40-20;R40;R20-1;R40;R40;C40;|A;R40;A40;R40;R40-20;R40;R20-1;R40;R40;C40;');
    end;

    [Test]
    [HandlerFunctions('HW')]
    procedure F6_41()
    begin
        F6(41,
            '1>1>1=O;R1-20;R1;R1;C1;|F;V1;v1;R1-6;R8-21;R1;R1;C1;|A;R1;A1;R1;R1-6;R8-21;R1;R1;C1;',
            '20>20>20=O;R20-39;R20-1;R20;R20;C20;|F;V20;v20;R20-39;R20-8;R6-1;R20;R20;C20;|A;R20;A20;R20;R20-39;R20-8;R6-1;R20;R20;C20;',
            '42>42>42=O;R42-22;R42;R42;C42;|F;V42;v42;R42-22;R42;R22-8;R6-1;R42;R1;R42;C42;|A;R42;A42;R42;R42-22;R42;R22-8;R6-1;R42;R1;R42;C42;',
            '1>2>2=O;R1-20;R1;R1;C1;|F;V1;v1;R2-21;R2;R2;C2;|A;R2;A2;R2;R2-21;R2;R2;C2;',
            '20>21>21=O;R20-39;R20-1;R20;R20;C20;|F;V20;v20;R21-40;R21;R19-1;R21;R21;C21;|A;R21;A21;R21;R21-40;R21;R19-1;R21;R21;C21;',
            '41>42>42=O;R41-42;R41-21;R41;R41;C41;|F;V41;v41;R42;R40-21;R42;R21-1;R42;R1;R42;C42;|A;R42;A42;R42;R42;R40-21;R42;R21-1;R42;R1;R42;C42;',
            '42>41>41=O;R42-22;R42;R42;C42;|F;V42;v42;R41-21;R41;R21-1;R41;R1;R41;C41;|A;R41;A41;R41;R41-21;R41;R21-1;R41;R1;R41;C41;');
    end;

    // V rows in the view after the filter, the shown row last. EdgePrev <> '' also runs the first cell on NR (same trace as
    // R) and on RC, All and W (EdgePrev). vprev / vskip: the view was opened filtered and only the value changes.
    local procedure F7(V: Integer; EdgePrev: Text; Prev: Text; Next: Text; VPrev: Text; Skip: Text; VSkip: Text)
    var
        Pg: Text;
        Base: Text;
    begin
        Base := 'F7.' + Format(V) + '.';
        Rows(V + 1);
        Cell(Base + 'prev', 'R', V + 1, 0, '', 'F..' + Format(V) + ';A', Prev);
        if EdgePrev <> '' then begin
            Cell(Base + 'prev', 'NR', V + 1, 0, '', 'F..' + Format(V) + ';A', Prev);
            foreach Pg in 'RC,All,W'.Split(',') do
                Cell(Base + 'prev', Pg, V + 1, 0, '', 'F..' + Format(V) + ';A', EdgePrev);
        end;
        Cell(Base + 'next', 'R', V, 0, '', 'F<>' + Format(V) + ';A', Next);
        Cell(Base + 'vprev', 'R', 0, 0, Format(V + 1) + '..', 'F..' + Format(V) + ';A', VPrev);
        Rows(V + 3);
        Cell(Base + 'skip', 'R', V, 0, '', 'F..' + Format(V - 1) + '|' + Format(V + 3) + ';A', Skip);
        Cell(Base + 'vskip', 'R', 0, 0, Format(V) + '..', 'F..' + Format(V - 1) + '|' + Format(V + 3) + ';A', VSkip);
    end;

    [Test]
    procedure F7_18()
    begin
        F7(18, '',
            '19>18>18=O;R19-1;|F;R19;V19;v19;R18-1;|A;R18;R18;A18;R18;R18-1;R18;',
            '18>19>19=O;R18-19;R18-1;|F;R18;V18;v18;R19;R17-1;|A;R19;R19;A19;R19;R19;R17-1;R19;',
            '19>18>18=O;R19;|F;V19;v19;R18-1;|A;R18;R18;A18;R18;R18-1;R18;',
            '18>21>21=O;R18-21;R18-1;|F;R18;V18;v18;R21;R17-1;|A;R21;R21;A21;R21;R21;R17-1;R21;',
            '18>21>21=O;R18-21;R18;|F;V18;v18;R21;R17-1;|A;R21;R21;A21;R21;R21;R17-1;R21;');
    end;

    [Test]
    procedure F7_19()
    begin
        F7(19, '',
            '20>19>19=O;R20-1;|F;R20;V20;v20;R19-1;|A;R19;R19;A19;R19;R19-1;R19;',
            '19>20>20=O;R19-20;R19-1;|F;R19;V19;v19;R20;R18-1;|A;R20;R20;A20;R20;R20;R18-1;R20;',
            '20>19>19=O;R20;|F;V20;v20;R19-1;|A;R19;R19;A19;R19;R19-1;R19;',
            '19>22>22=O;R19-22;R19-1;|F;R19;V19;v19;R22;R18-1;|A;R22;R22;A22;R22;R22;R18-1;R22;',
            '19>22>22=O;R19-22;R19;|F;V19;v19;R22;R18-1;|A;R22;R22;A22;R22;R22;R18-1;R22;');
    end;

    [Test]
    [HandlerFunctions('HW')]
    procedure F7_20()
    begin
        F7(20, '21>20>20=O;R21-1;R21;R21;C21;|F;V21;v21;R20-1;R20;R20;C20;|A;R20;A20;R20;R20-1;R20;R20;C20;',
            '21>20>20=O;R21-1;|F;R21;V21;v21;R20-1;|A;R20;R20;A20;R20;R20-1;R20;',
            '20>21>21=O;R20-21;R20-1;|F;R20;V20;v20;R21;R19-1;|A;R21;R21;A21;R21;R21;R19-1;R21;',
            '21>20>20=O;R21;|F;V21;v21;R20-1;|A;R20;R20;A20;R20;R20-1;R20;',
            '20>23>23=O;R20-23;R20-1;|F;R20;V20;v20;R23;R19-1;|A;R23;R23;A23;R23;R23;R19-1;R23;',
            '20>23>23=O;R20-23;R20;|F;V20;v20;R23;R19-1;|A;R23;R23;A23;R23;R23;R19-1;R23;');
    end;

    [Test]
    [HandlerFunctions('HW')]
    procedure F7_21()
    begin
        F7(21, '22>21>21=O;R22-2;R22;R22;C22;|F;V22;v22;R21-1;R21;R21;C21;|A;R21;A21;R21;R21-1;R21;R21;C21;',
            '22>21>21=O;R22-2;|F;R22;V22;v22;R21-1;|A;R21;R21;A21;R21;R21-1;R21;',
            '21>22>22=O;R21-22;R21-1;|F;R21;V21;v21;R22;R20-1;|A;R22;R22;A22;R22;R22;R20-1;R22;',
            '22>21>21=O;R22;|F;V22;v22;R21-1;|A;R21;R21;A21;R21;R21-1;R21;',
            '21>24>24=O;R21-24;R21-1;|F;R21;V21;v21;R24;R20-1;|A;R24;R24;A24;R24;R24;R20-1;R24;',
            '21>24>24=O;R21-24;R21;|F;V21;v21;R24;R20-1;|A;R24;R24;A24;R24;R24;R20-1;R24;');
    end;

    [Test]
    [HandlerFunctions('HW')]
    procedure F7_22()
    begin
        F7(22, '23>22>22=O;R23-3;R23;R23;C23;|F;V23;v23;R22-2;R22;R2-1;R22;R22;C22;|A;R22;A22;R22;R22-2;R22;R2-1;R22;R22;C22;',
            '23>22>22=O;R23-3;|F;R23;V23;v23;R22-2;R22;R2-1;|A;R22;R22;A22;R22;R22-2;R22;R2-1;R22;',
            '22>23>23=O;R22-23;R22-2;|F;R22;V22;v22;R23;R21-2;R23;R2-1;|A;R23;R23;A23;R23;R23;R21-2;R23;R2-1;R23;',
            '23>22>22=O;R23;|F;V23;v23;R22-2;R22;R2-1;|A;R22;R22;A22;R22;R22-2;R22;R2-1;R22;',
            '22>25>25=O;R22-25;R22-2;|F;R22;V22;v22;R25;R21-2;R25;R2-1;|A;R25;R25;A25;R25;R25;R21-2;R25;R2-1;R25;',
            '22>25>25=O;R22-25;R22;|F;V22;v22;R25;R21-2;R25;R2-1;|A;R25;R25;A25;R25;R25;R21-2;R25;R2-1;R25;');
    end;

    [Test]
    procedure F7_23()
    begin
        F7(23, '',
            '24>23>23=O;R24-4;|F;R24;V24;v24;R23-3;R23;R3-1;|A;R23;R23;A23;R23;R23-3;R23;R3-1;R23;',
            '23>24>24=O;R23-24;R23-3;|F;R23;V23;v23;R24;R22-3;R24;R3-1;|A;R24;R24;A24;R24;R24;R22-3;R24;R3-1;R24;',
            '24>23>23=O;R24;|F;V24;v24;R23-3;R23;R3-1;|A;R23;R23;A23;R23;R23-3;R23;R3-1;R23;',
            '23>26>26=O;R23-26;R23-3;|F;R23;V23;v23;R26;R22-3;R26;R3-1;|A;R26;R26;A26;R26;R26;R22-3;R26;R3-1;R26;',
            '23>26>26=O;R23-26;R23;|F;V23;v23;R26;R22-3;R26;R3-1;|A;R26;R26;A26;R26;R26;R22-3;R26;R3-1;R26;');
    end;

    [Test]
    procedure F7_39()
    begin
        F7(39, '',
            '40>39>39=O;R40-20;|F;R40;V40;v40;R39-19;R39;R19-1;|A;R39;R39;A39;R39;R39-19;R39;R19-1;R39;',
            '39>40>40=O;R39-40;R39-19;|F;R39;V39;v39;R40;R38-19;R40;R19-1;|A;R40;R40;A40;R40;R40;R38-19;R40;R19-1;R40;',
            '40>39>39=O;R40;|F;V40;v40;R39-19;R39;R19-1;|A;R39;R39;A39;R39;R39-19;R39;R19-1;R39;',
            '39>42>42=O;R39-42;R39-19;|F;R39;V39;v39;R42;R38-19;R42;R19-1;|A;R42;R42;A42;R42;R42;R38-19;R42;R19-1;R42;',
            '39>42>42=O;R39-42;R39;|F;V39;v39;R42;R38-19;R42;R19-1;|A;R42;R42;A42;R42;R42;R38-19;R42;R19-1;R42;');
    end;

    [Test]
    [HandlerFunctions('HW')]
    procedure F7_40()
    begin
        F7(40, '41>40>40=O;R41-21;R41;R41;C41;|F;V41;v41;R40-20;R40;R20-1;R40;R40;C40;|A;R40;A40;R40;R40-20;R40;R20-1;R40;R40;C40;',
            '41>40>40=O;R41-21;|F;R41;V41;v41;R40-20;R40;R20-1;|A;R40;R40;A40;R40;R40-20;R40;R20-1;R40;',
            '40>41>41=O;R40-41;R40-20;|F;R40;V40;v40;R41;R39-20;R41;R20-1;|A;R41;R41;A41;R41;R41;R39-20;R41;R20-1;R41;',
            '41>40>40=O;R41;|F;V41;v41;R40-20;R40;R20-1;|A;R40;R40;A40;R40;R40-20;R40;R20-1;R40;',
            '40>43>43=O;R40-43;R40-20;|F;R40;V40;v40;R43;R39-20;R43;R20-1;|A;R43;R43;A43;R43;R43;R39-20;R43;R20-1;R43;',
            '40>43>43=O;R40-43;R40;|F;V40;v40;R43;R39-20;R43;R20-1;|A;R43;R43;A43;R43;R43;R39-20;R43;R20-1;R43;');
    end;

    [Test]
    [HandlerFunctions('HW')]
    procedure F7_41()
    begin
        F7(41, '42>41>41=O;R42-22;R42;R42;C42;|F;V42;v42;R41-21;R41;R21-1;R41;R1;R41;C41;|A;R41;A41;R41;R41-21;R41;R21-1;R41;R1;R41;C41;',
            '42>41>41=O;R42-22;|F;R42;V42;v42;R41-21;R41;R21-1;R41;R1;|A;R41;A41;R41;R41-21;R41;R21-1;R41;R1;',
            '41>42>42=O;R41-42;R41-21;|F;R41;V41;v41;R42;R40-21;R42;R21-1;R42;R1;|A;R42;A42;R42;R42;R40-21;R42;R21-1;R42;R1;',
            '42>41>41=O;R42;|F;V42;v42;R41-21;R41;R21-1;|A;R41;R41;A41;R41;R41-21;R41;R21-1;R41;R1;',
            '41>44>44=O;R41-44;R41-21;|F;R41;V41;v41;R44;R40-21;R44;R21-1;R44;R1;|A;R44;A44;R44;R44;R40-21;R44;R21-1;R44;R1;',
            '41>44>44=O;R41-44;R41;|F;V41;v41;R44;R40-21;R44;R21-1;|A;R44;R44;A44;R44;R44;R40-21;R44;R21-1;R44;R1;');
    end;

    [Test]
    [HandlerFunctions('HW')]
    procedure F7_42()
    begin
        F7(42, '43>42>42=O;R43-23;R43;R43;C43;|F;V43;v43;R42-22;R42;R22-2;R42;R2-1;R42;R42;C42;|A;R42;A42;R42;R42-22;R42;R22-2;R42;R2-1;R42;R42;C42;',
            '43>42>42=O;R43-23;|F;R43;V43;v43;R42-22;R42;R22-2;R42;R2-1;|A;R42;R42;A42;R42;R42-22;R42;R22-2;R42;R2-1;R42;',
            '42>43>43=O;R42-43;R42-22;|F;R42;V42;v42;R43;R41-22;R43;R22-2;R43;R2-1;|A;R43;R43;A43;R43;R43;R41-22;R43;R22-2;R43;R2-1;R43;',
            '43>42>42=O;R43;|F;V43;v43;R42-22;R42;R22-2;|A;R42;R42;A42;R42;R42-22;R42;R22-2;R42;R2-1;R42;',
            '42>45>45=O;R42-45;R42-22;|F;R42;V42;v42;R45;R41-22;R45;R22-2;R45;R2-1;|A;R45;R45;A45;R45;R45;R41-22;R45;R22-2;R45;R2-1;R45;',
            '42>45>45=O;R42-45;R42;|F;V42;v42;R45;R41-22;R45;R22-2;|A;R45;R45;A45;R45;R45;R41-22;R45;R22-2;R45;R2-1;R45;');
    end;

    [Test]
    procedure F7_43()
    begin
        F7(43, '',
            '44>43>43=O;R44-24;|F;R44;V44;v44;R43-23;R43;R23-3;R43;R3-1;|A;R43;R43;A43;R43;R43-23;R43;R23-3;R43;R3-1;R43;',
            '43>44>44=O;R43-44;R43-23;|F;R43;V43;v43;R44;R42-23;R44;R23-3;R44;R3-1;|A;R44;R44;A44;R44;R44;R42-23;R44;R23-3;R44;R3-1;R44;',
            '44>43>43=O;R44;|F;V44;v44;R43-23;R43;R23-3;|A;R43;R43;A43;R43;R43-23;R43;R23-3;R43;R3-1;R43;',
            '43>46>46=O;R43-46;R43-23;|F;R43;V43;v43;R46;R42-23;R46;R23-3;R46;R3-1;|A;R46;R46;A46;R46;R46;R42-23;R46;R23-3;R46;R3-1;R46;',
            '43>46>46=O;R43-46;R43;|F;V43;v43;R46;R42-23;R46;R23-3;|A;R46;R46;A46;R46;R46;R42-23;R46;R23-3;R46;R3-1;R46;');
    end;

    [Test]
    [HandlerFunctions('HW')]
    procedure F7_60()
    begin
        F7(60, '61>60>60=O;R61-41;R61;R61;C61;|F;V61;v61;R60-40;R60;R40-20;R60;R20-1;R60;R60;C60;|A;R60;A60;R60;R60-40;R60;R40-20;R60;R20-1;R60;R60;C60;',
            '61>60>60=O;R61-41;|F;R61;V61;v61;R60-40;R60;R40-20;R60;R20-1;|A;R60;R60;A60;R60;R60-40;R60;R40-20;R60;R20-1;R60;',
            '60>61>61=O;R60-61;R60-40;|F;R60;V60;v60;R61;R59-40;R61;R40-20;R61;R20-1;|A;R61;R61;A61;R61;R61;R59-40;R61;R40-20;R61;R20-1;R61;',
            '61>60>60=O;R61;|F;V61;v61;R60-40;R60;R40-20;|A;R60;R60;A60;R60;R60-40;R60;R40-20;R60;R20-1;R60;',
            '60>63>63=O;R60-63;R60-40;|F;R60;V60;v60;R63;R59-40;R63;R40-20;R63;R20-1;|A;R63;R63;A63;R63;R63;R59-40;R63;R40-20;R63;R20-1;R63;',
            '60>63>63=O;R60-63;R60;|F;V60;v60;R63;R59-40;R63;R40-20;|A;R63;R63;A63;R63;R63;R59-40;R63;R40-20;R63;R20-1;R63;');
    end;

    [Test]
    [HandlerFunctions('HW')]
    procedure F7_61()
    begin
        F7(61, '62>61>61=O;R62-42;R62;R62;C62;|F;V62;v62;R61-41;R61;R41-21;R61;R21-1;R61;R61;C61;|A;R61;A61;R61;R61-41;R61;R41-21;R61;R21-1;R61;R61;C61;',
            '62>61>61=O;R62-42;|F;R62;V62;v62;R61-41;R61;R41-21;R61;R21-1;|A;R61;R61;A61;R61;R61-41;R61;R41-21;R61;R21-1;R61;',
            '61>62>62=O;R61-62;R61-41;|F;R61;V61;v61;R62;R60-41;R62;R41-21;R62;R21-1;|A;R62;R62;A62;R62;R62;R60-41;R62;R41-21;R62;R21-1;R62;',
            '62>61>61=O;R62;|F;V62;v62;R61-41;R61;R41-21;|A;R61;R61;A61;R61;R61-41;R61;R41-21;R61;R21-1;R61;',
            '61>64>64=O;R61-64;R61-41;|F;R61;V61;v61;R64;R60-41;R64;R41-21;R64;R21-1;|A;R64;R64;A64;R64;R64;R60-41;R64;R41-21;R64;R21-1;R64;',
            '61>64>64=O;R61-64;R61;|F;V61;v61;R64;R60-41;R64;R41-21;|A;R64;R64;A64;R64;R64;R60-41;R64;R41-21;R64;R21-1;R64;');
    end;

    [Test]
    [HandlerFunctions('HW')]
    procedure F7_62()
    begin
        F7(62, '63>62>62=O;R63-43;R63;R63;C63;|F;V63;v63;R62-42;R62;R42-22;R62;R22-2;R62;R62;C62;|A;R62;A62;R62;R62-42;R62;R42-22;R62;R22-2;R62;R62;C62;',
            '63>62>62=O;R63-43;|F;R63;V63;v63;R62-42;R62;R42-22;R62;R22-2;|A;R62;R62;A62;R62;R62-42;R62;R42-22;R62;R22-2;R62;',
            '62>63>63=O;R62-63;R62-42;|F;R62;V62;v62;R63;R61-42;R63;R42-22;R63;R22-2;|A;R63;R63;A63;R63;R63;R61-42;R63;R42-22;R63;R22-2;R63;',
            '63>62>62=O;R63;|F;V63;v63;R62-42;R62;R42-22;|A;R62;R62;A62;R62;R62-42;R62;R42-22;R62;R22-2;R62;',
            '62>65>65=O;R62-65;R62-42;|F;R62;V62;v62;R65;R61-42;R65;R42-22;R65;R22-2;|A;R65;R65;A65;R65;R65;R61-42;R65;R42-22;R65;R22-2;R65;',
            '62>65>65=O;R62-65;R62;|F;V62;v62;R65;R61-42;R65;R42-22;|A;R65;R65;A65;R65;R65;R61-42;R65;R42-22;R65;R22-2;R65;');
    end;

    [Test]
    procedure F7_63()
    begin
        F7(63, '',
            '64>63>63=O;R64-44;|F;R64;V64;v64;R63-43;R63;R43-23;R63;R23-3;|A;R63;R63;A63;R63;R63-43;R63;R43-23;R63;R23-3;R63;',
            '63>64>64=O;R63-64;R63-43;|F;R63;V63;v63;R64;R62-43;R64;R43-23;R64;R23-3;|A;R64;R64;A64;R64;R64;R62-43;R64;R43-23;R64;R23-3;R64;',
            '64>63>63=O;R64;|F;V64;v64;R63-43;R63;R43-23;|A;R63;R63;A63;R63;R63-43;R63;R43-23;R63;R23-3;R63;',
            '63>66>66=O;R63-66;R63-43;|F;R63;V63;v63;R66;R62-43;R66;R43-23;R66;R23-3;|A;R66;R66;A66;R66;R66;R62-43;R66;R43-23;R66;R23-3;R66;',
            '63>66>66=O;R63-66;R63;|F;V63;v63;R66;R62-43;R66;R43-23;|A;R66;R66;A66;R66;R66;R62-43;R66;R43-23;R66;R23-3;R66;');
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
