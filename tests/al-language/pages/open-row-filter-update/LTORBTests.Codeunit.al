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
