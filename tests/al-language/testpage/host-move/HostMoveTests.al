// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-new-method
// Scope: in-scope
// Fixtures used: HostMoveFixtures.al
//
// A test calls New() on a host page with a part, then moves the host, or uses a part that has no link, or the host's
// insert fails, or the part has only OnFindRecord.
//
// Each test is one cell: its whole trigger trace, the record counts after each step (h = hosts, l = lines) and the values
// read. The expected text writes a repeated group short: nR(H/X) is n rounds of the part's OnNewRecord (Rec host H, xRec
// host X) and OnAfterGetCurrRecord (host H); nN(H/X) is n times that OnNewRecord alone; nc(H/L) is n times that
// OnAfterGetCurrRecord alone (host H, line L). N:/C: are the host page's triggers, p.R the part's OnAfterGetRecord,
// p.F its OnFindRecord, I: the host table's OnInsert.
//
// Result: the values on BC 28.5; this file's CI also runs it on 27.5 and 29.0, with no version guard.
//
// Not measured: host moves on a view or OpenNew host; moves over hosts with stored lines on page types other than
// Document; a part without a link on a List host other than an edit row with lines; a failing insert on a view or OpenNew
// host, after OnInsert subscribers, with a second part or with a page error collected; OnFindRecord on a part without a
// link; why a failing insert shows the test no error.
codeunit 83165 "HM Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "HM Log";
        Assert: Codeunit Assert;

    local procedure Clean()
    var
        Host: Record "HM Host";
        Line: Record "HM Line";
    begin
        Host.DeleteAll();
        Line.DeleteAll();
    end;

    local procedure AddHost(No: Code[20]; WithLine: Boolean)
    var
        Host: Record "HM Host";
        Line: Record "HM Line";
    begin
        Host."No." := No;
        Host.Name := 'n' + No;
        Host.Insert();
        if WithLine then begin
            Line."Host No." := No;
            Line."Line No." := 10000;
            Line.Descr := 'L' + No;
            Line.Insert();
        end;
    end;

    // Hosts H1, H2, H3; each with one line or none.
    local procedure Init3(WithLines: Boolean)
    begin
        Clean();
        AddHost('H1', WithLines);
        AddHost('H2', WithLines);
        AddHost('H3', WithLines);
        Log.Reset();
    end;

    // One finished step: its triggers and the record counts.
    local procedure S(Step: Text)
    var
        Host: Record "HM Host";
        Line: Record "HM Line";
    begin
        Log.Keep(Step + '[' + Log.Take() + ']h' + Format(Host.Count()) + 'l' + Format(Line.Count()) + ' ');
    end;

    // The finished steps, then the triggers of an unfinished step and the error that ended the cell.
    local procedure Check(Cell: Text; Expected: Text)
    var
        Got: Text;
    begin
        Got := Log.KeptText() + 'REST[' + Log.Take() + '] ' + GetLastErrorText();
        Assert.AreEqual(Expand(Expected) + ' REST[] END', Got, Cell);
    end;

    // Writes the short forms nR(H/X), nN(H/X) and nc(H/L) out (see the file header).
    local procedure Expand(Short: Text) Res: Text
    var
        Unit: Text;
        Kind: Text;
        Inner: Text;
        A: Text;
        B: Text;
        i: Integer;
        j: Integer;
        Close: Integer;
        Slash: Integer;
        Times: Integer;
        k: Integer;
    begin
        i := 1;
        while i <= StrLen(Short) do begin
            j := i;
            while IsDigit(CopyStr(Short, j, 1)) do
                j += 1;
            if (j > i) and (CopyStr(Short, j, 2) in ['R(', 'N(', 'c(']) then begin
                Evaluate(Times, CopyStr(Short, i, j - i));
                Kind := CopyStr(Short, j, 1);
                Close := StrPos(CopyStr(Short, j), ')');
                Inner := CopyStr(Short, j + 2, Close - 3);
                Slash := StrPos(Inner, '/');
                A := CopyStr(Inner, 1, Slash - 1);
                B := CopyStr(Inner, Slash + 1);
                case Kind of
                    'R':
                        Unit := 'p.N:' + A + '/x=' + B + ';p.C:' + A + '/0;';
                    'N':
                        Unit := 'p.N:' + A + '/x=' + B + ';';
                    'c':
                        Unit := 'p.C:' + A + '/' + B + ';';
                end;
                for k := 1 to Times do
                    Res += Unit;
                i := j + Close + 1;
            end else begin
                Res += CopyStr(Short, i, 1);
                i += 1;
            end;
        end;
    end;

    local procedure IsDigit(C: Text): Boolean
    begin
        exit(C in ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9']);
    end;

    // The test moves the host after New(). Cells: <host>_<move>_<T key typed|U untyped|M name typed>_<first call after
    // the move: PA part action, PR part read, HR host read, CL Close>[_L hosts have lines|_H1 start on H1].
    // Start: host H2 ('1': H1), OpenEdit.
    local procedure Doc(M: Code[2]; T: Code[1]; O: Code[2]; V: Code[1])
    var
        P: TestPage "HM Doc";
        B: Boolean;
    begin
        Init3(V = 'L');
        P.OpenEdit();
        if V <> '1' then
            B := P.GoToKey('H2');
        S('open');
        P.New();
        S('new');
        if T = 'T' then
            P.NoCtl.SetValue('H25');
        if T = 'M' then
            P.NameCtl.SetValue('nm');
        S('typed');
        case M of
            'NX':
                B := P.Next();
            'PV':
                B := P.Previous();
            'FI':
                B := P.First();
            'LA':
                B := P.Last();
            'GK':
                B := P.GoToKey('H3');
            'FL':
                P.Filter.SetFilter("No.", 'H3');
        end;
        S('move=' + Format(B));
        if O = 'PA' then begin
            P.Lines.DumpAct.Invoke();
            S('PA');
        end;
        if (O = 'PA') or (O = 'PR') then
            S('d=' + P.Lines.DescrCtl.Value());
        if O <> 'CL' then
            S('hno=' + P.NoCtl.Value());
        P.Close();
        S('close');
        Error('END');
    end;

    local procedure LP(M: Code[2]; T: Code[1])
    var
        P: TestPage "HM LP";
        B: Boolean;
    begin
        Init3(false);
        P.OpenEdit();
        B := P.GoToKey('H2');
        S('open');
        P.New();
        S('new');
        if T = 'T' then
            P.NoCtl.SetValue('H25');
        S('typed');
        case M of
            'NX':
                B := P.Next();
            'PV':
                B := P.Previous();
            'FI':
                B := P.First();
            'LA':
                B := P.Last();
            'GK':
                B := P.GoToKey('H3');
            'FL':
                P.Filter.SetFilter("No.", 'H3');
        end;
        S('move=' + Format(B));
        P.Lines.DumpAct.Invoke();
        S('PA');
        S('d=' + P.Lines.DescrCtl.Value());
        S('hno=' + P.NoCtl.Value());
        P.Close();
        S('close');
        Error('END');
    end;

    local procedure LI(M: Code[2]; T: Code[1])
    var
        P: TestPage "HM LI";
        B: Boolean;
    begin
        Init3(false);
        P.OpenEdit();
        B := P.GoToKey('H2');
        S('open');
        P.New();
        S('new');
        if T = 'T' then
            P.NoCtl.SetValue('H25');
        S('typed');
        case M of
            'NX':
                B := P.Next();
            'PV':
                B := P.Previous();
            'FI':
                B := P.First();
            'LA':
                B := P.Last();
            'GK':
                B := P.GoToKey('H3');
            'FL':
                P.Filter.SetFilter("No.", 'H3');
        end;
        S('move=' + Format(B));
        P.Lines.DumpAct.Invoke();
        S('PA');
        S('d=' + P.Lines.DescrCtl.Value());
        S('hno=' + P.NoCtl.Value());
        P.Close();
        S('close');
        Error('END');
    end;

    local procedure WS(M: Code[2]; T: Code[1])
    var
        P: TestPage "HM WS";
        B: Boolean;
    begin
        Init3(false);
        P.OpenEdit();
        B := P.GoToKey('H2');
        S('open');
        P.New();
        S('new');
        if T = 'T' then
            P.NoCtl.SetValue('H25');
        S('typed');
        case M of
            'NX':
                B := P.Next();
            'PV':
                B := P.Previous();
            'FI':
                B := P.First();
            'LA':
                B := P.Last();
            'GK':
                B := P.GoToKey('H3');
            'FL':
                P.Filter.SetFilter("No.", 'H3');
        end;
        S('move=' + Format(B));
        P.Lines.DumpAct.Invoke();
        S('PA');
        S('d=' + P.Lines.DescrCtl.Value());
        S('hno=' + P.NoCtl.Value());
        P.Close();
        S('close');
        Error('END');
    end;

    local procedure DocN(M: Code[2]; T: Code[1])
    var
        P: TestPage "HM DocN";
        B: Boolean;
    begin
        Init3(false);
        P.OpenEdit();
        B := P.GoToKey('H2');
        S('open');
        P.New();
        S('new');
        if T = 'T' then
            P.NoCtl.SetValue('H25');
        S('typed');
        case M of
            'NX':
                B := P.Next();
            'PV':
                B := P.Previous();
            'FI':
                B := P.First();
            'LA':
                B := P.Last();
            'GK':
                B := P.GoToKey('H3');
            'FL':
                P.Filter.SetFilter("No.", 'H3');
        end;
        S('move=' + Format(B));
        P.Lines.DumpAct.Invoke();
        S('PA');
        S('d=' + P.Lines.DescrCtl.Value());
        S('hno=' + P.NoCtl.Value());
        P.Close();
        S('close');
        Error('END');
    end;

    local procedure DocC(M: Code[2]; T: Code[1])
    var
        P: TestPage "HM DocC";
        B: Boolean;
    begin
        Init3(false);
        P.OpenEdit();
        B := P.GoToKey('H2');
        S('open');
        P.New();
        S('new');
        if T = 'T' then
            P.NoCtl.SetValue('H25');
        S('typed');
        case M of
            'NX':
                B := P.Next();
            'PV':
                B := P.Previous();
            'FI':
                B := P.First();
            'LA':
                B := P.Last();
            'GK':
                B := P.GoToKey('H3');
            'FL':
                P.Filter.SetFilter("No.", 'H3');
        end;
        S('move=' + Format(B));
        P.Lines.DumpAct.Invoke();
        S('PA');
        S('d=' + P.Lines.DescrCtl.Value());
        S('hno=' + P.NoCtl.Value());
        P.Close();
        S('close');
        Error('END');
    end;

    local procedure DocF(M: Code[2]; T: Code[1])
    var
        P: TestPage "HM DocF";
        B: Boolean;
    begin
        Init3(false);
        P.OpenEdit();
        B := P.GoToKey('H2');
        S('open');
        P.New();
        S('new');
        if T = 'T' then
            P.NoCtl.SetValue('H25');
        S('typed');
        case M of
            'NX':
                B := P.Next();
            'PV':
                B := P.Previous();
            'FI':
                B := P.First();
            'LA':
                B := P.Last();
            'GK':
                B := P.GoToKey('H3');
            'FL':
                P.Filter.SetFilter("No.", 'H3');
        end;
        S('move=' + Format(B));
        P.Lines.DumpAct.Invoke();
        S('PA');
        S('d=' + P.Lines.DescrCtl.Value());
        S('hno=' + P.NoCtl.Value());
        P.Close();
        S('close');
        Error('END');
    end;

    [Test]
    procedure Doc_NO_T_PA()
    begin
        asserterror Doc('NO', 'T', 'PA', '');
        Check('Doc_NO_T_PA', 'open[C:H1;3R(H1/);C:H1;C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[6R(/);]h3l0 move=Yes[]h3l0 PA[I:H25;3R(H25/);act:h=H25,l=0,d=;3R(H25/);]h4l0 d=[]h4l0 hno=H25[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure Doc_NX_T_PA()
    begin
        asserterror Doc('NX', 'T', 'PA', '');
        Check('Doc_NX_T_PA', 'open[C:H1;3R(H1/);C:H1;C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[6R(/);]h3l0 move=Yes[I:H25;C:H3;3R(H3/);]h4l0 PA[act:h=H3,l=0,d=;3R(H3/);]h4l0 d=[]h4l0 hno=H3[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure Doc_PV_T_PA()
    begin
        asserterror Doc('PV', 'T', 'PA', '');
        Check('Doc_PV_T_PA', 'open[C:H1;3R(H1/);C:H1;C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[6R(/);]h3l0 move=Yes[I:H25;C:H2;3R(H2/);]h4l0 PA[act:h=H2,l=0,d=;3R(H2/);]h4l0 d=[]h4l0 hno=H2[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure Doc_FI_T_PA()
    begin
        asserterror Doc('FI', 'T', 'PA', '');
        Check('Doc_FI_T_PA', 'open[C:H1;3R(H1/);C:H1;C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[6R(/);]h3l0 move=Yes[I:H25;C:H1;3R(H1/);]h4l0 PA[act:h=H1,l=0,d=;3R(H1/);]h4l0 d=[]h4l0 hno=H1[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure Doc_LA_T_PA()
    begin
        asserterror Doc('LA', 'T', 'PA', '');
        Check('Doc_LA_T_PA', 'open[C:H1;3R(H1/);C:H1;C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[6R(/);]h3l0 move=Yes[I:H25;C:H3;3R(H3/);]h4l0 PA[act:h=H3,l=0,d=;3R(H3/);]h4l0 d=[]h4l0 hno=H3[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure Doc_GK_T_PA()
    begin
        asserterror Doc('GK', 'T', 'PA', '');
        Check('Doc_GK_T_PA', 'open[C:H1;3R(H1/);C:H1;C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[6R(/);]h3l0 move=Yes[I:H25;C:H1;3R(H1/);C:H2;3R(H2/);C:H25;3R(H25/);C:H3;3R(H3/);]h4l0 PA[act:h=H3,l=0,d=;3R(H3/);]h4l0 d=[]h4l0 hno=H3[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure Doc_FL_T_PA()
    begin
        asserterror Doc('FL', 'T', 'PA', '');
        Check('Doc_FL_T_PA', 'open[C:H1;3R(H1/);C:H1;C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[6R(/);]h3l0 move=Yes[I:H25;C:H3;3R(H3/);]h4l0 PA[act:h=H3,l=0,d=;3R(H3/);]h4l0 d=[]h4l0 hno=H3[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure Doc_NO_U_PA()
    begin
        asserterror Doc('NO', 'U', 'PA', '');
        Check('Doc_NO_U_PA', 'open[C:H1;3R(H1/);C:H1;C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[]h3l0 move=Yes[]h3l0 PA[I:;3R(/);act:h=,l=0,d=;3R(/);]h4l0 d=[]h4l0 hno=[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure Doc_NX_U_PA()
    begin
        asserterror Doc('NX', 'U', 'PA', '');
        Check('Doc_NX_U_PA', 'open[C:H1;3R(H1/);C:H1;C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[]h3l0 move=Yes[C:H1;3R(H1/);]h3l0 PA[act:h=H1,l=0,d=;3R(H1/);]h3l0 d=[]h3l0 hno=H1[]h3l0 close[]h3l0');
    end;

    [Test]
    procedure Doc_PV_U_PA()
    begin
        asserterror Doc('PV', 'U', 'PA', '');
        Check('Doc_PV_U_PA', 'open[C:H1;3R(H1/);C:H1;C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[]h3l0 move=No[3R(/);]h3l0 PA[I:;3R(/);act:h=,l=0,d=;3R(/);]h4l0 d=[]h4l0 hno=[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure Doc_FI_U_PA()
    begin
        asserterror Doc('FI', 'U', 'PA', '');
        Check('Doc_FI_U_PA', 'open[C:H1;3R(H1/);C:H1;C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[]h3l0 move=Yes[C:H1;3R(H1/);]h3l0 PA[act:h=H1,l=0,d=;3R(H1/);]h3l0 d=[]h3l0 hno=H1[]h3l0 close[]h3l0');
    end;

    [Test]
    procedure Doc_LA_U_PA()
    begin
        asserterror Doc('LA', 'U', 'PA', '');
        Check('Doc_LA_U_PA', 'open[C:H1;3R(H1/);C:H1;C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[]h3l0 move=Yes[C:H3;3R(H3/);]h3l0 PA[act:h=H3,l=0,d=;3R(H3/);]h3l0 d=[]h3l0 hno=H3[]h3l0 close[]h3l0');
    end;

    [Test]
    procedure Doc_GK_U_PA()
    begin
        asserterror Doc('GK', 'U', 'PA', '');
        Check('Doc_GK_U_PA', 'open[C:H1;3R(H1/);C:H1;C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[]h3l0 move=Yes[C:H1;3R(H1/);C:H2;3R(H2/);C:H3;3R(H3/);]h3l0 PA[act:h=H3,l=0,d=;3R(H3/);]h3l0 d=[]h3l0 hno=H3[]h3l0 close[]h3l0');
    end;

    [Test]
    procedure Doc_FL_U_PA()
    begin
        asserterror Doc('FL', 'U', 'PA', '');
        Check('Doc_FL_U_PA', 'open[C:H1;3R(H1/);C:H1;C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[]h3l0 move=Yes[C:H3;3R(H3/);]h3l0 PA[act:h=H3,l=0,d=;3R(H3/);]h3l0 d=[]h3l0 hno=H3[]h3l0 close[]h3l0');
    end;

    [Test]
    procedure Doc_NX_T_PR()
    begin
        asserterror Doc('NX', 'T', 'PR', '');
        Check('Doc_NX_T_PR', 'open[C:H1;3R(H1/);C:H1;C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[6R(/);]h3l0 move=Yes[I:H25;C:H3;3R(H3/);]h4l0 d=[]h4l0 hno=H3[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure Doc_NX_T_HR()
    begin
        asserterror Doc('NX', 'T', 'HR', '');
        Check('Doc_NX_T_HR', 'open[C:H1;3R(H1/);C:H1;C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[6R(/);]h3l0 move=Yes[I:H25;C:H3;3R(H3/);]h4l0 hno=H3[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure Doc_NX_T_CL()
    begin
        asserterror Doc('NX', 'T', 'CL', '');
        Check('Doc_NX_T_CL', 'open[C:H1;3R(H1/);C:H1;C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[6R(/);]h3l0 move=Yes[I:H25;C:H3;3R(H3/);]h4l0 close[]h4l0');
    end;

    [Test]
    procedure Doc_GK_T_PR()
    begin
        asserterror Doc('GK', 'T', 'PR', '');
        Check('Doc_GK_T_PR', 'open[C:H1;3R(H1/);C:H1;C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[6R(/);]h3l0 move=Yes[I:H25;C:H1;3R(H1/);C:H2;3R(H2/);C:H25;3R(H25/);C:H3;3R(H3/);]h4l0 d=[]h4l0 hno=H3[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure Doc_GK_T_HR()
    begin
        asserterror Doc('GK', 'T', 'HR', '');
        Check('Doc_GK_T_HR', 'open[C:H1;3R(H1/);C:H1;C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[6R(/);]h3l0 move=Yes[I:H25;C:H1;3R(H1/);C:H2;3R(H2/);C:H25;3R(H25/);C:H3;3R(H3/);]h4l0 hno=H3[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure Doc_GK_T_CL()
    begin
        asserterror Doc('GK', 'T', 'CL', '');
        Check('Doc_GK_T_CL', 'open[C:H1;3R(H1/);C:H1;C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[6R(/);]h3l0 move=Yes[I:H25;C:H1;3R(H1/);C:H2;3R(H2/);C:H25;3R(H25/);C:H3;3R(H3/);]h4l0 close[]h4l0');
    end;

    [Test]
    procedure Doc_NX_U_PR()
    begin
        asserterror Doc('NX', 'U', 'PR', '');
        Check('Doc_NX_U_PR', 'open[C:H1;3R(H1/);C:H1;C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[]h3l0 move=Yes[C:H1;3R(H1/);]h3l0 d=[]h3l0 hno=H1[]h3l0 close[]h3l0');
    end;

    [Test]
    procedure Doc_NX_U_HR()
    begin
        asserterror Doc('NX', 'U', 'HR', '');
        Check('Doc_NX_U_HR', 'open[C:H1;3R(H1/);C:H1;C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[]h3l0 move=Yes[C:H1;3R(H1/);]h3l0 hno=H1[]h3l0 close[]h3l0');
    end;

    [Test]
    procedure Doc_NX_U_CL()
    begin
        asserterror Doc('NX', 'U', 'CL', '');
        Check('Doc_NX_U_CL', 'open[C:H1;3R(H1/);C:H1;C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[]h3l0 move=Yes[C:H1;3R(H1/);]h3l0 close[]h3l0');
    end;

    [Test]
    procedure Doc_NX_T_PA_L()
    begin
        asserterror Doc('NX', 'T', 'PA', 'L');
        Check('Doc_NX_T_PA_L', 'open[C:H1;p.R:H1/10000;p.R:H1/10000;1c(H1/10000);C:H1;C:H2;p.R:H2/10000;p.R:H2/10000;1c(H2/10000);]h3l3 new[N:;C:;]h3l3 typed[1R(/H2);1R(/);2R(/H2);1R(/);1R(/H2);]h3l3 move=Yes[I:H25;C:H3;p.R:H3/10000;p.R:H3/10000;1c(H3/10000);]h4l3 PA[p.R:H3/10000;act:h=H3,l=10000,d=LH3;p.R:H3/10000;p.R:H3/10000;p.R:H3/10000;1c(H3/10000);]h4l3 d=LH3[]h4l3 hno=H3[]h4l3 close[]h4l3');
    end;

    [Test]
    procedure Doc_FI_T_PA_L()
    begin
        asserterror Doc('FI', 'T', 'PA', 'L');
        Check('Doc_FI_T_PA_L', 'open[C:H1;p.R:H1/10000;p.R:H1/10000;1c(H1/10000);C:H1;C:H2;p.R:H2/10000;p.R:H2/10000;1c(H2/10000);]h3l3 new[N:;C:;]h3l3 typed[1R(/H2);1R(/);2R(/H2);1R(/);1R(/H2);]h3l3 move=Yes[I:H25;C:H1;p.R:H1/10000;p.R:H1/10000;1c(H1/10000);]h4l3 PA[p.R:H1/10000;act:h=H1,l=10000,d=LH1;p.R:H1/10000;p.R:H1/10000;p.R:H1/10000;1c(H1/10000);]h4l3 d=LH1[]h4l3 hno=H1[]h4l3 close[]h4l3');
    end;

    [Test]
    procedure Doc_GK_T_PA_L()
    begin
        asserterror Doc('GK', 'T', 'PA', 'L');
        Check('Doc_GK_T_PA_L', 'open[C:H1;p.R:H1/10000;p.R:H1/10000;1c(H1/10000);C:H1;C:H2;p.R:H2/10000;p.R:H2/10000;1c(H2/10000);]h3l3 new[N:;C:;]h3l3 typed[1R(/H2);1R(/);2R(/H2);1R(/);1R(/H2);]h3l3 move=Yes[I:H25;C:H1;p.R:H1/10000;p.R:H1/10000;1c(H1/10000);C:H2;p.R:H2/10000;p.R:H2/10000;1c(H2/10000);C:H25;1R(H25/H2);1R(H25/);1R(H25/H2);C:H3;p.R:H3/10000;p.R:H3/10000;1c(H3/10000);]h4l3 PA[p.R:H3/10000;act:h=H3,l=10000,d=LH3;p.R:H3/10000;p.R:H3/10000;p.R:H3/10000;1c(H3/10000);]h4l3 d=LH3[]h4l3 hno=H3[]h4l3 close[]h4l3');
    end;

    [Test]
    procedure Doc_NX_U_PA_L()
    begin
        asserterror Doc('NX', 'U', 'PA', 'L');
        Check('Doc_NX_U_PA_L', 'open[C:H1;p.R:H1/10000;p.R:H1/10000;1c(H1/10000);C:H1;C:H2;p.R:H2/10000;p.R:H2/10000;1c(H2/10000);]h3l3 new[N:;C:;]h3l3 typed[]h3l3 move=Yes[C:H1;p.R:H1/10000;p.R:H1/10000;1c(H1/10000);]h3l3 PA[p.R:H1/10000;act:h=H1,l=10000,d=LH1;p.R:H1/10000;p.R:H1/10000;p.R:H1/10000;1c(H1/10000);]h3l3 d=LH1[]h3l3 hno=H1[]h3l3 close[]h3l3');
    end;

    [Test]
    procedure Doc_NX_M_PA()
    begin
        asserterror Doc('NX', 'M', 'PA', '');
        Check('Doc_NX_M_PA', 'open[C:H1;3R(H1/);C:H1;C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[I:;6R(/);]h4l0 move=Yes[C:H1;3R(H1/);]h4l0 PA[act:h=H1,l=0,d=;3R(H1/);]h4l0 d=[]h4l0 hno=H1[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure Doc_GK_M_PA()
    begin
        asserterror Doc('GK', 'M', 'PA', '');
        Check('Doc_GK_M_PA', 'open[C:H1;3R(H1/);C:H1;C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[I:;6R(/);]h4l0 move=Yes[C:;3R(/);C:H1;3R(H1/);C:H2;3R(H2/);C:H3;3R(H3/);]h4l0 PA[act:h=H3,l=0,d=;3R(H3/);]h4l0 d=[]h4l0 hno=H3[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure Doc_NX_T_PA_H1()
    begin
        asserterror Doc('NX', 'T', 'PA', '1');
        Check('Doc_NX_T_PA_H1', 'open[C:H1;3R(H1/);]h3l0 new[N:;C:;]h3l0 typed[6R(/);]h3l0 move=Yes[I:H25;C:H3;3R(H3/);]h4l0 PA[act:h=H3,l=0,d=;3R(H3/);]h4l0 d=[]h4l0 hno=H3[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure Doc_FI_T_PA_H1()
    begin
        asserterror Doc('FI', 'T', 'PA', '1');
        Check('Doc_FI_T_PA_H1', 'open[C:H1;3R(H1/);]h3l0 new[N:;C:;]h3l0 typed[6R(/);]h3l0 move=Yes[I:H25;C:H1;3R(H1/);]h4l0 PA[act:h=H1,l=0,d=;3R(H1/);]h4l0 d=[]h4l0 hno=H1[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure LP_NO_T()
    begin
        asserterror LP('NO', 'T');
        Check('LP_NO_T', 'open[C:H1;3R(H1/);C:H1;C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[6R(/);]h3l0 move=Yes[]h3l0 PA[I:H25;3R(H25/);act:h=H25,l=0,d=;3R(H25/);]h4l0 d=[]h4l0 hno=H25[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure LP_NX_T()
    begin
        asserterror LP('NX', 'T');
        Check('LP_NX_T', 'open[C:H1;3R(H1/);C:H1;C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[6R(/);]h3l0 move=Yes[I:H25;C:H3;3R(H3/);]h4l0 PA[act:h=H3,l=0,d=;3R(H3/);]h4l0 d=[]h4l0 hno=H3[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure LP_PV_T()
    begin
        asserterror LP('PV', 'T');
        Check('LP_PV_T', 'open[C:H1;3R(H1/);C:H1;C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[6R(/);]h3l0 move=Yes[I:H25;C:H2;3R(H2/);]h4l0 PA[act:h=H2,l=0,d=;3R(H2/);]h4l0 d=[]h4l0 hno=H2[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure LP_FI_T()
    begin
        asserterror LP('FI', 'T');
        Check('LP_FI_T', 'open[C:H1;3R(H1/);C:H1;C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[6R(/);]h3l0 move=Yes[I:H25;C:H1;3R(H1/);]h4l0 PA[act:h=H1,l=0,d=;3R(H1/);]h4l0 d=[]h4l0 hno=H1[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure LP_LA_T()
    begin
        asserterror LP('LA', 'T');
        Check('LP_LA_T', 'open[C:H1;3R(H1/);C:H1;C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[6R(/);]h3l0 move=Yes[I:H25;C:H3;3R(H3/);]h4l0 PA[act:h=H3,l=0,d=;3R(H3/);]h4l0 d=[]h4l0 hno=H3[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure LP_GK_T()
    begin
        asserterror LP('GK', 'T');
        Check('LP_GK_T', 'open[C:H1;3R(H1/);C:H1;C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[6R(/);]h3l0 move=Yes[I:H25;C:H1;3R(H1/);C:H2;3R(H2/);C:H25;3R(H25/);C:H3;3R(H3/);]h4l0 PA[act:h=H3,l=0,d=;3R(H3/);]h4l0 d=[]h4l0 hno=H3[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure LP_FL_T()
    begin
        asserterror LP('FL', 'T');
        Check('LP_FL_T', 'open[C:H1;3R(H1/);C:H1;C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[6R(/);]h3l0 move=Yes[I:H25;C:H3;3R(H3/);]h4l0 PA[act:h=H3,l=0,d=;3R(H3/);]h4l0 d=[]h4l0 hno=H3[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure LP_NX_U()
    begin
        asserterror LP('NX', 'U');
        Check('LP_NX_U', 'open[C:H1;3R(H1/);C:H1;C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[]h3l0 move=Yes[C:H1;3R(H1/);]h3l0 PA[act:h=H1,l=0,d=;3R(H1/);]h3l0 d=[]h3l0 hno=H1[]h3l0 close[]h3l0');
    end;

    [Test]
    procedure LP_GK_U()
    begin
        asserterror LP('GK', 'U');
        Check('LP_GK_U', 'open[C:H1;3R(H1/);C:H1;C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[]h3l0 move=Yes[C:H1;3R(H1/);C:H2;3R(H2/);C:H3;3R(H3/);]h3l0 PA[act:h=H3,l=0,d=;3R(H3/);]h3l0 d=[]h3l0 hno=H3[]h3l0 close[]h3l0');
    end;

    [Test]
    procedure LP_FL_U()
    begin
        asserterror LP('FL', 'U');
        Check('LP_FL_U', 'open[C:H1;3R(H1/);C:H1;C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[]h3l0 move=Yes[C:H3;3R(H3/);]h3l0 PA[act:h=H3,l=0,d=;3R(H3/);]h3l0 d=[]h3l0 hno=H3[]h3l0 close[]h3l0');
    end;

    [Test]
    procedure LI_NO_T()
    begin
        asserterror LI('NO', 'T');
        Check('LI_NO_T', 'open[C:H1;3R(H1/);C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[6R(/);]h3l0 move=Yes[]h3l0 PA[I:H25;3R(H25/);act:h=H25,l=0,d=;3R(H25/);]h4l0 d=[]h4l0 hno=H25[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure LI_NX_T()
    begin
        asserterror LI('NX', 'T');
        Check('LI_NX_T', 'open[C:H1;3R(H1/);C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[6R(/);]h3l0 move=Yes[I:H25;C:H3;3R(H3/);]h4l0 PA[act:h=H3,l=0,d=;3R(H3/);]h4l0 d=[]h4l0 hno=H3[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure LI_PV_T()
    begin
        asserterror LI('PV', 'T');
        Check('LI_PV_T', 'open[C:H1;3R(H1/);C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[6R(/);]h3l0 move=Yes[I:H25;C:H2;3R(H2/);]h4l0 PA[act:h=H2,l=0,d=;3R(H2/);]h4l0 d=[]h4l0 hno=H2[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure LI_FI_T()
    begin
        asserterror LI('FI', 'T');
        Check('LI_FI_T', 'open[C:H1;3R(H1/);C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[6R(/);]h3l0 move=Yes[I:H25;C:H1;3R(H1/);]h4l0 PA[act:h=H1,l=0,d=;3R(H1/);]h4l0 d=[]h4l0 hno=H1[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure LI_LA_T()
    begin
        asserterror LI('LA', 'T');
        Check('LI_LA_T', 'open[C:H1;3R(H1/);C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[6R(/);]h3l0 move=Yes[I:H25;N:;C:;C:H3;3R(H3/);]h4l0 PA[act:h=H3,l=0,d=;3R(H3/);]h4l0 d=[]h4l0 hno=H3[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure LI_GK_T()
    begin
        asserterror LI('GK', 'T');
        Check('LI_GK_T', 'open[C:H1;3R(H1/);C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[6R(/);]h3l0 move=Yes[I:H25;C:H1;3R(H1/);C:H2;3R(H2/);C:H25;3R(H25/);C:H3;3R(H3/);]h4l0 PA[act:h=H3,l=0,d=;3R(H3/);]h4l0 d=[]h4l0 hno=H3[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure LI_FL_T()
    begin
        asserterror LI('FL', 'T');
        Check('LI_FL_T', 'open[C:H1;3R(H1/);C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[6R(/);]h3l0 move=Yes[I:H25;C:H3;3R(H3/);]h4l0 PA[act:h=H3,l=0,d=;3R(H3/);]h4l0 d=[]h4l0 hno=H3[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure LI_NX_U()
    begin
        asserterror LI('NX', 'U');
        Check('LI_NX_U', 'open[C:H1;3R(H1/);C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[]h3l0 move=No[3R(/);]h3l0 PA[I:;3R(/);act:h=,l=0,d=;3R(/);]h4l0 d=[]h4l0 hno=[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure LI_GK_U()
    begin
        asserterror LI('GK', 'U');
        Check('LI_GK_U', 'open[C:H1;3R(H1/);C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[]h3l0 move=No[C:H1;3R(H1/);C:H2;3R(H2/);N:;C:;3R(/);]h3l0 PA[I:;3R(/);act:h=,l=0,d=;3R(/);]h4l0 d=[]h4l0 hno=[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure LI_FL_U()
    begin
        asserterror LI('FL', 'U');
        Check('LI_FL_U', 'open[C:H1;3R(H1/);C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[]h3l0 move=Yes[C:H3;3R(H3/);]h3l0 PA[act:h=H3,l=0,d=;3R(H3/);]h3l0 d=[]h3l0 hno=H3[]h3l0 close[]h3l0');
    end;

    [Test]
    procedure WS_NO_T()
    begin
        asserterror WS('NO', 'T');
        Check('WS_NO_T', 'open[C:H1;3R(H1/);C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[6R(/);]h3l0 move=Yes[]h3l0 PA[I:H25;3R(H25/);act:h=H25,l=0,d=;3R(H25/);]h4l0 d=[]h4l0 hno=H25[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure WS_NX_T()
    begin
        asserterror WS('NX', 'T');
        Check('WS_NX_T', 'open[C:H1;3R(H1/);C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[6R(/);]h3l0 move=Yes[I:H25;C:H3;3R(H3/);]h4l0 PA[act:h=H3,l=0,d=;3R(H3/);]h4l0 d=[]h4l0 hno=H3[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure WS_PV_T()
    begin
        asserterror WS('PV', 'T');
        Check('WS_PV_T', 'open[C:H1;3R(H1/);C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[6R(/);]h3l0 move=Yes[I:H25;C:H2;3R(H2/);]h4l0 PA[act:h=H2,l=0,d=;3R(H2/);]h4l0 d=[]h4l0 hno=H2[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure WS_FI_T()
    begin
        asserterror WS('FI', 'T');
        Check('WS_FI_T', 'open[C:H1;3R(H1/);C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[6R(/);]h3l0 move=Yes[I:H25;C:H1;3R(H1/);]h4l0 PA[act:h=H1,l=0,d=;3R(H1/);]h4l0 d=[]h4l0 hno=H1[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure WS_LA_T()
    begin
        asserterror WS('LA', 'T');
        Check('WS_LA_T', 'open[C:H1;3R(H1/);C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[6R(/);]h3l0 move=Yes[I:H25;N:;C:;C:H3;3R(H3/);]h4l0 PA[act:h=H3,l=0,d=;3R(H3/);]h4l0 d=[]h4l0 hno=H3[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure WS_GK_T()
    begin
        asserterror WS('GK', 'T');
        Check('WS_GK_T', 'open[C:H1;3R(H1/);C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[6R(/);]h3l0 move=Yes[I:H25;C:H1;3R(H1/);C:H2;3R(H2/);C:H25;3R(H25/);C:H3;3R(H3/);]h4l0 PA[act:h=H3,l=0,d=;3R(H3/);]h4l0 d=[]h4l0 hno=H3[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure WS_FL_T()
    begin
        asserterror WS('FL', 'T');
        Check('WS_FL_T', 'open[C:H1;3R(H1/);C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[6R(/);]h3l0 move=Yes[I:H25;C:H3;3R(H3/);]h4l0 PA[act:h=H3,l=0,d=;3R(H3/);]h4l0 d=[]h4l0 hno=H3[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure WS_NX_U()
    begin
        asserterror WS('NX', 'U');
        Check('WS_NX_U', 'open[C:H1;3R(H1/);C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[]h3l0 move=No[3R(/);]h3l0 PA[I:;3R(/);act:h=,l=0,d=;3R(/);]h4l0 d=[]h4l0 hno=[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure WS_GK_U()
    begin
        asserterror WS('GK', 'U');
        Check('WS_GK_U', 'open[C:H1;3R(H1/);C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[]h3l0 move=No[C:H1;3R(H1/);C:H2;3R(H2/);N:;C:;3R(/);]h3l0 PA[I:;3R(/);act:h=,l=0,d=;3R(/);]h4l0 d=[]h4l0 hno=[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure WS_FL_U()
    begin
        asserterror WS('FL', 'U');
        Check('WS_FL_U', 'open[C:H1;3R(H1/);C:H2;3R(H2/);]h3l0 new[N:;C:;]h3l0 typed[]h3l0 move=Yes[C:H3;3R(H3/);]h3l0 PA[act:h=H3,l=0,d=;3R(H3/);]h3l0 d=[]h3l0 hno=H3[]h3l0 close[]h3l0');
    end;

    [Test]
    procedure DocN_NX_T()
    begin
        asserterror DocN('NX', 'T');
        Check('DocN_NX_T', 'open[C:H1;3N(H1/);C:H1;C:H2;3N(H2/);]h3l0 new[N:;C:;]h3l0 typed[6N(/);]h3l0 move=Yes[I:H25;C:H3;3N(H3/);]h4l0 PA[act:h=H3,l=0,d=;3N(H3/);]h4l0 d=[]h4l0 hno=H3[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure DocN_PV_T()
    begin
        asserterror DocN('PV', 'T');
        Check('DocN_PV_T', 'open[C:H1;3N(H1/);C:H1;C:H2;3N(H2/);]h3l0 new[N:;C:;]h3l0 typed[6N(/);]h3l0 move=Yes[I:H25;C:H2;3N(H2/);]h4l0 PA[act:h=H2,l=0,d=;3N(H2/);]h4l0 d=[]h4l0 hno=H2[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure DocN_FI_T()
    begin
        asserterror DocN('FI', 'T');
        Check('DocN_FI_T', 'open[C:H1;3N(H1/);C:H1;C:H2;3N(H2/);]h3l0 new[N:;C:;]h3l0 typed[6N(/);]h3l0 move=Yes[I:H25;C:H1;3N(H1/);]h4l0 PA[act:h=H1,l=0,d=;3N(H1/);]h4l0 d=[]h4l0 hno=H1[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure DocN_LA_T()
    begin
        asserterror DocN('LA', 'T');
        Check('DocN_LA_T', 'open[C:H1;3N(H1/);C:H1;C:H2;3N(H2/);]h3l0 new[N:;C:;]h3l0 typed[6N(/);]h3l0 move=Yes[I:H25;C:H3;3N(H3/);]h4l0 PA[act:h=H3,l=0,d=;3N(H3/);]h4l0 d=[]h4l0 hno=H3[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure DocN_GK_T()
    begin
        asserterror DocN('GK', 'T');
        Check('DocN_GK_T', 'open[C:H1;3N(H1/);C:H1;C:H2;3N(H2/);]h3l0 new[N:;C:;]h3l0 typed[6N(/);]h3l0 move=Yes[I:H25;C:H1;3N(H1/);C:H2;3N(H2/);C:H25;3N(H25/);C:H3;3N(H3/);]h4l0 PA[act:h=H3,l=0,d=;3N(H3/);]h4l0 d=[]h4l0 hno=H3[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure DocN_FL_T()
    begin
        asserterror DocN('FL', 'T');
        Check('DocN_FL_T', 'open[C:H1;3N(H1/);C:H1;C:H2;3N(H2/);]h3l0 new[N:;C:;]h3l0 typed[6N(/);]h3l0 move=Yes[I:H25;C:H3;3N(H3/);]h4l0 PA[act:h=H3,l=0,d=;3N(H3/);]h4l0 d=[]h4l0 hno=H3[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure DocN_NX_U()
    begin
        asserterror DocN('NX', 'U');
        Check('DocN_NX_U', 'open[C:H1;3N(H1/);C:H1;C:H2;3N(H2/);]h3l0 new[N:;C:;]h3l0 typed[]h3l0 move=Yes[C:H1;3N(H1/);]h3l0 PA[act:h=H1,l=0,d=;3N(H1/);]h3l0 d=[]h3l0 hno=H1[]h3l0 close[]h3l0');
    end;

    [Test]
    procedure DocN_GK_U()
    begin
        asserterror DocN('GK', 'U');
        Check('DocN_GK_U', 'open[C:H1;3N(H1/);C:H1;C:H2;3N(H2/);]h3l0 new[N:;C:;]h3l0 typed[]h3l0 move=Yes[C:H1;3N(H1/);C:H2;3N(H2/);C:H3;3N(H3/);]h3l0 PA[act:h=H3,l=0,d=;3N(H3/);]h3l0 d=[]h3l0 hno=H3[]h3l0 close[]h3l0');
    end;

    [Test]
    procedure DocC_NX_T()
    begin
        asserterror DocC('NX', 'T');
        Check('DocC_NX_T', 'open[C:H1;3c(H1/0);C:H1;C:H2;3c(H2/0);]h3l0 new[N:;C:;]h3l0 typed[6c(/0);]h3l0 move=Yes[I:H25;C:H3;3c(H3/0);]h4l0 PA[act:h=H3,l=0,d=;3c(H3/0);]h4l0 d=[]h4l0 hno=H3[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure DocC_PV_T()
    begin
        asserterror DocC('PV', 'T');
        Check('DocC_PV_T', 'open[C:H1;3c(H1/0);C:H1;C:H2;3c(H2/0);]h3l0 new[N:;C:;]h3l0 typed[6c(/0);]h3l0 move=Yes[I:H25;C:H2;3c(H2/0);]h4l0 PA[act:h=H2,l=0,d=;3c(H2/0);]h4l0 d=[]h4l0 hno=H2[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure DocC_FI_T()
    begin
        asserterror DocC('FI', 'T');
        Check('DocC_FI_T', 'open[C:H1;3c(H1/0);C:H1;C:H2;3c(H2/0);]h3l0 new[N:;C:;]h3l0 typed[6c(/0);]h3l0 move=Yes[I:H25;C:H1;3c(H1/0);]h4l0 PA[act:h=H1,l=0,d=;3c(H1/0);]h4l0 d=[]h4l0 hno=H1[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure DocC_LA_T()
    begin
        asserterror DocC('LA', 'T');
        Check('DocC_LA_T', 'open[C:H1;3c(H1/0);C:H1;C:H2;3c(H2/0);]h3l0 new[N:;C:;]h3l0 typed[6c(/0);]h3l0 move=Yes[I:H25;C:H3;3c(H3/0);]h4l0 PA[act:h=H3,l=0,d=;3c(H3/0);]h4l0 d=[]h4l0 hno=H3[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure DocC_GK_T()
    begin
        asserterror DocC('GK', 'T');
        Check('DocC_GK_T', 'open[C:H1;3c(H1/0);C:H1;C:H2;3c(H2/0);]h3l0 new[N:;C:;]h3l0 typed[6c(/0);]h3l0 move=Yes[I:H25;C:H1;3c(H1/0);C:H2;3c(H2/0);C:H25;3c(H25/0);C:H3;3c(H3/0);]h4l0 PA[act:h=H3,l=0,d=;3c(H3/0);]h4l0 d=[]h4l0 hno=H3[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure DocC_FL_T()
    begin
        asserterror DocC('FL', 'T');
        Check('DocC_FL_T', 'open[C:H1;3c(H1/0);C:H1;C:H2;3c(H2/0);]h3l0 new[N:;C:;]h3l0 typed[6c(/0);]h3l0 move=Yes[I:H25;C:H3;3c(H3/0);]h4l0 PA[act:h=H3,l=0,d=;3c(H3/0);]h4l0 d=[]h4l0 hno=H3[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure DocC_NX_U()
    begin
        asserterror DocC('NX', 'U');
        Check('DocC_NX_U', 'open[C:H1;3c(H1/0);C:H1;C:H2;3c(H2/0);]h3l0 new[N:;C:;]h3l0 typed[]h3l0 move=Yes[C:H1;3c(H1/0);]h3l0 PA[act:h=H1,l=0,d=;3c(H1/0);]h3l0 d=[]h3l0 hno=H1[]h3l0 close[]h3l0');
    end;

    [Test]
    procedure DocC_GK_U()
    begin
        asserterror DocC('GK', 'U');
        Check('DocC_GK_U', 'open[C:H1;3c(H1/0);C:H1;C:H2;3c(H2/0);]h3l0 new[N:;C:;]h3l0 typed[]h3l0 move=Yes[C:H1;3c(H1/0);C:H2;3c(H2/0);C:H3;3c(H3/0);]h3l0 PA[act:h=H3,l=0,d=;3c(H3/0);]h3l0 d=[]h3l0 hno=H3[]h3l0 close[]h3l0');
    end;

    [Test]
    procedure DocF_NX_T()
    begin
        asserterror DocF('NX', 'T');
        Check('DocF_NX_T', 'open[C:H1;p.F:=><//No;C:H1;C:H2;p.F:=></H1/No;]h3l0 new[N:;C:;]h3l0 typed[p.F:=></H2/No;p.F:=><//No;]h3l0 move=Yes[I:H25;C:H3;p.F:=><//No;]h4l0 PA[act:h=H3,l=0,d=;p.F:=></H3/No;]h4l0 d=[]h4l0 hno=H3[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure DocF_PV_T()
    begin
        asserterror DocF('PV', 'T');
        Check('DocF_PV_T', 'open[C:H1;p.F:=><//No;C:H1;C:H2;p.F:=></H1/No;]h3l0 new[N:;C:;]h3l0 typed[p.F:=></H2/No;p.F:=><//No;]h3l0 move=Yes[I:H25;C:H2;p.F:=><//No;]h4l0 PA[act:h=H2,l=0,d=;p.F:=></H2/No;]h4l0 d=[]h4l0 hno=H2[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure DocF_FI_T()
    begin
        asserterror DocF('FI', 'T');
        Check('DocF_FI_T', 'open[C:H1;p.F:=><//No;C:H1;C:H2;p.F:=></H1/No;]h3l0 new[N:;C:;]h3l0 typed[p.F:=></H2/No;p.F:=><//No;]h3l0 move=Yes[I:H25;C:H1;p.F:=><//No;]h4l0 PA[act:h=H1,l=0,d=;p.F:=></H1/No;]h4l0 d=[]h4l0 hno=H1[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure DocF_LA_T()
    begin
        asserterror DocF('LA', 'T');
        Check('DocF_LA_T', 'open[C:H1;p.F:=><//No;C:H1;C:H2;p.F:=></H1/No;]h3l0 new[N:;C:;]h3l0 typed[p.F:=></H2/No;p.F:=><//No;]h3l0 move=Yes[I:H25;C:H3;p.F:=><//No;]h4l0 PA[act:h=H3,l=0,d=;p.F:=></H3/No;]h4l0 d=[]h4l0 hno=H3[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure DocF_GK_T()
    begin
        asserterror DocF('GK', 'T');
        Check('DocF_GK_T', 'open[C:H1;p.F:=><//No;C:H1;C:H2;p.F:=></H1/No;]h3l0 new[N:;C:;]h3l0 typed[p.F:=></H2/No;p.F:=><//No;]h3l0 move=Yes[I:H25;C:H1;p.F:=><//No;C:H2;p.F:=></H1/No;C:H25;p.F:=></H2/No;C:H3;p.F:=></H25/No;]h4l0 PA[act:h=H3,l=0,d=;p.F:=></H3/No;]h4l0 d=[]h4l0 hno=H3[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure DocF_FL_T()
    begin
        asserterror DocF('FL', 'T');
        Check('DocF_FL_T', 'open[C:H1;p.F:=><//No;C:H1;C:H2;p.F:=></H1/No;]h3l0 new[N:;C:;]h3l0 typed[p.F:=></H2/No;p.F:=><//No;]h3l0 move=Yes[I:H25;C:H3;p.F:=><//No;]h4l0 PA[act:h=H3,l=0,d=;p.F:=></H3/No;]h4l0 d=[]h4l0 hno=H3[]h4l0 close[]h4l0');
    end;

    [Test]
    procedure DocF_NX_U()
    begin
        asserterror DocF('NX', 'U');
        Check('DocF_NX_U', 'open[C:H1;p.F:=><//No;C:H1;C:H2;p.F:=></H1/No;]h3l0 new[N:;C:;]h3l0 typed[]h3l0 move=Yes[C:H1;p.F:=></H2/No;]h3l0 PA[act:h=H1,l=0,d=;p.F:=></H1/No;]h3l0 d=[]h3l0 hno=H1[]h3l0 close[]h3l0');
    end;

    [Test]
    procedure DocF_GK_U()
    begin
        asserterror DocF('GK', 'U');
        Check('DocF_GK_U', 'open[C:H1;p.F:=><//No;C:H1;C:H2;p.F:=></H1/No;]h3l0 new[N:;C:;]h3l0 typed[]h3l0 move=Yes[C:H1;p.F:=></H2/No;C:H2;p.F:=></H1/No;C:H3;p.F:=></H2/No;]h3l0 PA[act:h=H3,l=0,d=;p.F:=></H3/No;]h3l0 d=[]h3l0 hno=H3[]h3l0 close[]h3l0');
    end;
}
