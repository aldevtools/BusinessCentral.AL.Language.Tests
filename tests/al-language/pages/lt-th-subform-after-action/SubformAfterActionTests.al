// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-data-type
// Scope: in-scope
// Fixtures used: own objects only (SubformAfterActionFixture.al: tables 89040-89043, codeunits 89040-89042, pages 89040-89053)
// Probe: al-runner pull request 12651. A linked ListPart around an action on the host page: which line and which link it has.
//   One observation per test: the trigger log, the error, the host's link on the page / stored, stored changes and the part's rows.
//   HR/HC = host OnAfterGetRecord/OnAfterGetCurrRecord, HM = host OnModifyRecord, r/c = part OnAfterGetRecord/OnAfterGetCurrRecord,
//   br/bc, cr/cc = the same on the second and third part of a Provider chain. V = before the action, Z = after it, A = OnAction,
//   F/G = a page extension's OnBeforeAction/OnAfterAction.
//   Test names: H<host>_a_ = first call after a failed action, k_ = the same when the action committed first
//   (<call>_<lines above the held line>; F First, N Next, P Previous, L Last, G GoToRecord, X FindFirstField, R read);
//   t_<action>_<q Error('') | x Error('x') | n no error>; c_<line 1|2>_<m save changes the link | o edit | n no edit>_<call from
//   OnAction into the part>; p_<Lines triggers 0 none | 3 both>_<er | cm commit then error | ok>_<first call on C, B or Lines>.
//   Hosts H0/H1/H2 have no part trigger / OnAfterGetCurrRecord / OnAfterGetRecord; B0/B1/B2 the same without host row triggers.
// Measured on BC 28.5; 27.5 and 29.0 see the pull request. Expected strings are shortened with the #-tokens of Expand.
codeunit 89043 "SKR Subform After Action"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "SKR Log";
        Data: Codeunit "SKR Data";
        Cfg: Codeunit "SKR Switch";
        Kind: Integer;
        Above: Integer;
        Pos: Integer;
        Edit: Text;
        Ending: Text;
        Act: Text;
        Call: Text;
        Step: Text;

    local procedure A(HostNo: Integer; NewStep: Text; NewAbove: Integer; Expected: Text)
    begin
        Go(HostNo, 5, NewAbove, 2, 'm', 'b', 'Fail', '', NewStep, Expected);
    end;

    // The action commits before it fails.
    local procedure K(HostNo: Integer; NewStep: Text; NewAbove: Integer; Expected: Text)
    begin
        Go(HostNo, 1, NewAbove, 2, 'm', 'b', 'Fail', 'C', NewStep, Expected);
    end;

    local procedure T(HostNo: Integer; NewAct: Text; NewEnding: Text; Expected: Text)
    begin
        Go(HostNo, 4, 0, 2, 'm', NewEnding, NewAct, '', 'W', Expected);
    end;

    local procedure C(HostNo: Integer; NewPos: Integer; NewEdit: Text; NewCall: Text; Expected: Text)
    begin
        Go(HostNo, 4, 0, NewPos, NewEdit, '', 'Call', NewCall, 'W', Expected);
    end;

    local procedure Go(HostNo: Integer; NewKind: Integer; NewAbove: Integer; NewPos: Integer; NewEdit: Text; NewEnding: Text; NewAct: Text; NewCall: Text; NewStep: Text; Expected: Text)
    var
        Actual: Text;
    begin
        Kind := NewKind;
        Above := NewAbove;
        Pos := NewPos;
        Edit := NewEdit;
        Ending := NewEnding;
        Act := NewAct;
        Call := NewCall;
        Step := NewStep;
        Data.Make(Kind, Above);
        case HostNo of
            0:
                Actual := Run0();
            1:
                Actual := Run1();
            2:
                Actual := Run2();
            3:
                Actual := RunB0();
            4:
                Actual := RunB1();
            5:
                Actual := RunB2();
        end;
        Assert.AreEqual(Expand(Expected), Actual, 'observation');
    end;

    local procedure Expand(Value: Text): Text
    begin
        Value := Value.Replace('#1', '|e=boom|K=D2/D2|db=|all=');
        Value := Value.Replace('#2', '|e=boom|K=D1/D1|db=|all=');
        Value := Value.Replace('#3', '101;102;103;104;105;106;107;108;109;');
        Value := Value.Replace('#4', '10;20;30;40;50;60;70;80;90;210;220;230;0;');
        Value := Value.Replace('#5', 'c10 c20 c30 c40 c50 c60 c70 c80 c90 ');
        Value := Value.Replace('#6', 'r10 r20 r30 r40 r50 r60 r70 r80 r90 ');
        Value := Value.Replace('#7', ' ret=Yes =350 |e=|K=D2/D2|db=|all=150;250;350;0;');
        Value := Value.Replace('#8', 'HRD1/D2 HCD1/D2 ');
        Value := Value.Replace('#9', 'V HMD1 HRD1/D2 ');
        Value := Value.Replace('#A', 'br200.1 br200.2 br200.1 br200.1 bc200.1 cr200.1.1 cr200.1.2 cr200.1.1 cr200.1.1 cc200.1.1 ');
        Value := Value.Replace('#B', 'br210.1 br210.2 br210.1 br210.1 bc210.1 cr210.1.1 cr210.1.2 cr210.1.1 cr210.1.1 cc210.1.1 ');
        Value := Value.Replace('#C', 'S C=200.1.1 B=200.1 L=200 |e=boom|K=D1/D1');
        Value := Value.Replace('#D', 'S C=210.1.1 B=210.1 L=210 |e=boom|K=D2/D2');
        Value := Value.Replace('#F', 'HMD1 A Z ');
        Value := Value.Replace('#G', 'V HMD1 HRD1/D1 A ');
        Value := Value.Replace('#H', ' E HRD1/D1 HRD1/D1 HCD1/D1 ');
        Value := Value.Replace('#I', ' |e=|K=D1/D1|db=|all=100;200;300;0;');
        Value := Value.Replace('#J', 'V HRD1/D1 A ');
        Value := Value.Replace('#K', ' E HRD1/D2 ');
        exit(Value);
    end;

    local procedure Run0(): Text
    var
        L: Record "SKR Line";
        Host: TestPage "SKR H0";
        Trace: Text;
        Err: Text;
        All: Text;
        n: Integer;
    begin
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(Pos * 100);
        Cfg.Set(Edit, Ending, Call);
        Log.Reset();
        if Edit <> 'n' then
            Host.Descr.SetValue('x');
        Log.Add('V');
        if Ending in ['b', 'x'] then begin
            asserterror begin
                case Act of
                    'Fail':
                        Host.Fail.Invoke();
                    'NoB':
                        Host.NoB.Invoke();
                    'NoA':
                        Host.NoA.Invoke();
                end;
                Error('NOERR');
            end;
            Err := GetLastErrorText();
        end else
            case Act of
                'NoB':
                    Host.NoB.Invoke();
                'NoA':
                    Host.NoA.Invoke();
                'ActQ':
                    Host.ActQ.Invoke();
                'Call':
                    Host.Call.Invoke();
            end;
        Log.Add('Z');
        case Step of
            'F':
                Log.Add('ret=' + Format(Host.Lines.First()));
            'N':
                Log.Add('ret=' + Format(Host.Lines.Next()));
            'P':
                Log.Add('ret=' + Format(Host.Lines.Previous()));
            'L':
                Log.Add('ret=' + Format(Host.Lines.Last()));
            'G':
                begin
                    if Kind = 5 then
                        L.Get(101)
                    else
                        L.Get(30);
                    Log.Add('ret=' + Format(Host.Lines.GoToRecord(L)));
                end;
            'X':
                if Kind = 5 then
                    Log.Add('ret=' + Format(Host.Lines.FindFirstField(Host.Lines."Line No.", 101)))
                else
                    Log.Add('ret=' + Format(Host.Lines.FindFirstField(Host.Lines."Line No.", 30)));
        end;
        Log.Add('=' + Host.Lines."Line No.".Value());
        if Step = 'W' then begin
            Log.Add('ret=' + Format(Host.Lines.Next()));
            Log.Add('=' + Host.Lines."Line No.".Value());
        end;
        Trace := Log.Get();
        if Host.Lines.First() then
            repeat
                All += Host.Lines."Line No.".Value() + ';';
                n += 1;
            until (n > 14) or (not Host.Lines.Next());
        exit(StrSubstNo('%1|e=%2|K=%3/%4|db=%5|all=%6', Trace, Err, Host."Link Code".Value(), Data.Link(), Data.Changed(), All));
    end;

    local procedure Run1(): Text
    var
        L: Record "SKR Line";
        Host: TestPage "SKR H1";
        Trace: Text;
        Err: Text;
        All: Text;
        n: Integer;
    begin
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(Pos * 100);
        Cfg.Set(Edit, Ending, Call);
        Log.Reset();
        if Edit <> 'n' then
            Host.Descr.SetValue('x');
        Log.Add('V');
        if Ending in ['b', 'x'] then begin
            asserterror begin
                case Act of
                    'Fail':
                        Host.Fail.Invoke();
                    'NoB':
                        Host.NoB.Invoke();
                    'NoA':
                        Host.NoA.Invoke();
                end;
                Error('NOERR');
            end;
            Err := GetLastErrorText();
        end else
            case Act of
                'NoB':
                    Host.NoB.Invoke();
                'NoA':
                    Host.NoA.Invoke();
                'ActQ':
                    Host.ActQ.Invoke();
                'Call':
                    Host.Call.Invoke();
            end;
        Log.Add('Z');
        case Step of
            'F':
                Log.Add('ret=' + Format(Host.Lines.First()));
            'N':
                Log.Add('ret=' + Format(Host.Lines.Next()));
            'P':
                Log.Add('ret=' + Format(Host.Lines.Previous()));
            'L':
                Log.Add('ret=' + Format(Host.Lines.Last()));
            'G':
                begin
                    if Kind = 5 then
                        L.Get(101)
                    else
                        L.Get(30);
                    Log.Add('ret=' + Format(Host.Lines.GoToRecord(L)));
                end;
            'X':
                if Kind = 5 then
                    Log.Add('ret=' + Format(Host.Lines.FindFirstField(Host.Lines."Line No.", 101)))
                else
                    Log.Add('ret=' + Format(Host.Lines.FindFirstField(Host.Lines."Line No.", 30)));
        end;
        Log.Add('=' + Host.Lines."Line No.".Value());
        if Step = 'W' then begin
            Log.Add('ret=' + Format(Host.Lines.Next()));
            Log.Add('=' + Host.Lines."Line No.".Value());
        end;
        Trace := Log.Get();
        if Host.Lines.First() then
            repeat
                All += Host.Lines."Line No.".Value() + ';';
                n += 1;
            until (n > 14) or (not Host.Lines.Next());
        exit(StrSubstNo('%1|e=%2|K=%3/%4|db=%5|all=%6', Trace, Err, Host."Link Code".Value(), Data.Link(), Data.Changed(), All));
    end;

    local procedure Run2(): Text
    var
        L: Record "SKR Line";
        Host: TestPage "SKR H2";
        Trace: Text;
        Err: Text;
        All: Text;
        n: Integer;
    begin
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(Pos * 100);
        Cfg.Set(Edit, Ending, Call);
        Log.Reset();
        if Edit <> 'n' then
            Host.Descr.SetValue('x');
        Log.Add('V');
        if Ending in ['b', 'x'] then begin
            asserterror begin
                case Act of
                    'Fail':
                        Host.Fail.Invoke();
                    'NoB':
                        Host.NoB.Invoke();
                    'NoA':
                        Host.NoA.Invoke();
                end;
                Error('NOERR');
            end;
            Err := GetLastErrorText();
        end else
            case Act of
                'NoB':
                    Host.NoB.Invoke();
                'NoA':
                    Host.NoA.Invoke();
                'ActQ':
                    Host.ActQ.Invoke();
                'Call':
                    Host.Call.Invoke();
            end;
        Log.Add('Z');
        case Step of
            'F':
                Log.Add('ret=' + Format(Host.Lines.First()));
            'N':
                Log.Add('ret=' + Format(Host.Lines.Next()));
            'P':
                Log.Add('ret=' + Format(Host.Lines.Previous()));
            'L':
                Log.Add('ret=' + Format(Host.Lines.Last()));
            'G':
                begin
                    if Kind = 5 then
                        L.Get(101)
                    else
                        L.Get(30);
                    Log.Add('ret=' + Format(Host.Lines.GoToRecord(L)));
                end;
            'X':
                if Kind = 5 then
                    Log.Add('ret=' + Format(Host.Lines.FindFirstField(Host.Lines."Line No.", 101)))
                else
                    Log.Add('ret=' + Format(Host.Lines.FindFirstField(Host.Lines."Line No.", 30)));
        end;
        Log.Add('=' + Host.Lines."Line No.".Value());
        if Step = 'W' then begin
            Log.Add('ret=' + Format(Host.Lines.Next()));
            Log.Add('=' + Host.Lines."Line No.".Value());
        end;
        Trace := Log.Get();
        if Host.Lines.First() then
            repeat
                All += Host.Lines."Line No.".Value() + ';';
                n += 1;
            until (n > 14) or (not Host.Lines.Next());
        exit(StrSubstNo('%1|e=%2|K=%3/%4|db=%5|all=%6', Trace, Err, Host."Link Code".Value(), Data.Link(), Data.Changed(), All));
    end;

    local procedure RunB0(): Text
    var
        Host: TestPage "SKR B0";
        Trace: Text;
        Err: Text;
        All: Text;
        n: Integer;
    begin
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(Pos * 100);
        Cfg.Set(Edit, Ending, Call);
        Log.Reset();
        Host.Descr.SetValue('x');
        Log.Add('V');
        if Ending = 'x' then begin
            asserterror begin
                case Act of
                    'NoB':
                        Host.NoB.Invoke();
                    'NoA':
                        Host.NoA.Invoke();
                end;
                Error('NOERR');
            end;
            Err := GetLastErrorText();
        end else
            case Act of
                'NoB':
                    Host.NoB.Invoke();
                'NoA':
                    Host.NoA.Invoke();
                'ActQ':
                    Host.ActQ.Invoke();
            end;
        Log.Add('Z');
        Log.Add('=' + Host.Lines."Line No.".Value());
        Log.Add('ret=' + Format(Host.Lines.Next()));
        Log.Add('=' + Host.Lines."Line No.".Value());
        Trace := Log.Get();
        if Host.Lines.First() then
            repeat
                All += Host.Lines."Line No.".Value() + ';';
                n += 1;
            until (n > 14) or (not Host.Lines.Next());
        exit(StrSubstNo('%1|e=%2|K=%3/%4|db=%5|all=%6', Trace, Err, Host."Link Code".Value(), Data.Link(), Data.Changed(), All));
    end;

    local procedure RunB1(): Text
    var
        Host: TestPage "SKR B1";
        Trace: Text;
        Err: Text;
        All: Text;
        n: Integer;
    begin
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(Pos * 100);
        Cfg.Set(Edit, Ending, Call);
        Log.Reset();
        Host.Descr.SetValue('x');
        Log.Add('V');
        if Ending = 'x' then begin
            asserterror begin
                case Act of
                    'NoB':
                        Host.NoB.Invoke();
                    'NoA':
                        Host.NoA.Invoke();
                end;
                Error('NOERR');
            end;
            Err := GetLastErrorText();
        end else
            case Act of
                'NoB':
                    Host.NoB.Invoke();
                'NoA':
                    Host.NoA.Invoke();
                'ActQ':
                    Host.ActQ.Invoke();
            end;
        Log.Add('Z');
        Log.Add('=' + Host.Lines."Line No.".Value());
        Log.Add('ret=' + Format(Host.Lines.Next()));
        Log.Add('=' + Host.Lines."Line No.".Value());
        Trace := Log.Get();
        if Host.Lines.First() then
            repeat
                All += Host.Lines."Line No.".Value() + ';';
                n += 1;
            until (n > 14) or (not Host.Lines.Next());
        exit(StrSubstNo('%1|e=%2|K=%3/%4|db=%5|all=%6', Trace, Err, Host."Link Code".Value(), Data.Link(), Data.Changed(), All));
    end;

    local procedure RunB2(): Text
    var
        Host: TestPage "SKR B2";
        Trace: Text;
        Err: Text;
        All: Text;
        n: Integer;
    begin
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(Pos * 100);
        Cfg.Set(Edit, Ending, Call);
        Log.Reset();
        Host.Descr.SetValue('x');
        Log.Add('V');
        if Ending = 'x' then begin
            asserterror begin
                case Act of
                    'NoB':
                        Host.NoB.Invoke();
                    'NoA':
                        Host.NoA.Invoke();
                end;
                Error('NOERR');
            end;
            Err := GetLastErrorText();
        end else
            case Act of
                'NoB':
                    Host.NoB.Invoke();
                'NoA':
                    Host.NoA.Invoke();
                'ActQ':
                    Host.ActQ.Invoke();
            end;
        Log.Add('Z');
        Log.Add('=' + Host.Lines."Line No.".Value());
        Log.Add('ret=' + Format(Host.Lines.Next()));
        Log.Add('=' + Host.Lines."Line No.".Value());
        Trace := Log.Get();
        if Host.Lines.First() then
            repeat
                All += Host.Lines."Line No.".Value() + ';';
                n += 1;
            until (n > 14) or (not Host.Lines.Next());
        exit(StrSubstNo('%1|e=%2|K=%3/%4|db=%5|all=%6', Trace, Err, Host."Link Code".Value(), Data.Link(), Data.Changed(), All));
    end;

    local procedure P(Lines: Integer; Mode: Text; First: Text; Expected: Text)
    var
        Actual: Text;
    begin
        Data.Make(2, 0);
        if Mode = 'cm' then
            Cfg.Set('m', '', 'C')
        else
            Cfg.Set('m', '', '');
        if Lines = 0 then
            Actual := Chain0(Mode <> 'ok', First)
        else
            Actual := Chain3(Mode <> 'ok', First);
        Assert.AreEqual(Expand(Expected), Actual, 'observation');
    end;

    local procedure Chain0(Fail: Boolean; First: Text): Text
    var
        Host: TestPage "SKR K0";
        Err: Text;
    begin
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(200);
        Log.Reset();
        Host.Descr.SetValue('x');
        Log.Add('V');
        if Fail then begin
            asserterror begin
                Host.Fail.Invoke();
                Error('NOERR');
            end;
            Err := GetLastErrorText();
        end else
            Host.Ok.Invoke();
        Log.Add('Z');
        case First of
            'CR':
                Log.Add('C=' + Host.PC."Line No.".Value() + '.' + Host.PC."No.".Value() + '.' + Host.PC.No2.Value());
            'CF':
                begin
                    Log.Add('ret=' + Format(Host.PC.First()));
                    Log.Add('C=' + Host.PC."Line No.".Value() + '.' + Host.PC."No.".Value() + '.' + Host.PC.No2.Value());
                end;
            'BR':
                Log.Add('B=' + Host.PB."Line No.".Value() + '.' + Host.PB."No.".Value());
            'BF':
                begin
                    Log.Add('ret=' + Format(Host.PB.First()));
                    Log.Add('B=' + Host.PB."Line No.".Value() + '.' + Host.PB."No.".Value());
                end;
            'LR':
                Log.Add('L=' + Host.Lines."Line No.".Value());
            'LF':
                begin
                    Log.Add('ret=' + Format(Host.Lines.First()));
                    Log.Add('L=' + Host.Lines."Line No.".Value());
                end;
        end;
        Log.Add('S');
        Log.Add('C=' + Host.PC."Line No.".Value() + '.' + Host.PC."No.".Value() + '.' + Host.PC.No2.Value());
        Log.Add('B=' + Host.PB."Line No.".Value() + '.' + Host.PB."No.".Value());
        Log.Add('L=' + Host.Lines."Line No.".Value());
        exit(StrSubstNo('%1|e=%2|K=%3/%4', Log.Get(), Err, Host."Link Code".Value(), Data.Link()));
    end;

    local procedure Chain3(Fail: Boolean; First: Text): Text
    var
        Host: TestPage "SKR K3";
        Err: Text;
    begin
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(200);
        Log.Reset();
        Host.Descr.SetValue('x');
        Log.Add('V');
        if Fail then begin
            asserterror begin
                Host.Fail.Invoke();
                Error('NOERR');
            end;
            Err := GetLastErrorText();
        end else
            Host.Ok.Invoke();
        Log.Add('Z');
        case First of
            'CR':
                Log.Add('C=' + Host.PC."Line No.".Value() + '.' + Host.PC."No.".Value() + '.' + Host.PC.No2.Value());
            'CF':
                begin
                    Log.Add('ret=' + Format(Host.PC.First()));
                    Log.Add('C=' + Host.PC."Line No.".Value() + '.' + Host.PC."No.".Value() + '.' + Host.PC.No2.Value());
                end;
            'BR':
                Log.Add('B=' + Host.PB."Line No.".Value() + '.' + Host.PB."No.".Value());
            'BF':
                begin
                    Log.Add('ret=' + Format(Host.PB.First()));
                    Log.Add('B=' + Host.PB."Line No.".Value() + '.' + Host.PB."No.".Value());
                end;
            'LR':
                Log.Add('L=' + Host.Lines."Line No.".Value());
            'LF':
                begin
                    Log.Add('ret=' + Format(Host.Lines.First()));
                    Log.Add('L=' + Host.Lines."Line No.".Value());
                end;
        end;
        Log.Add('S');
        Log.Add('C=' + Host.PC."Line No.".Value() + '.' + Host.PC."No.".Value() + '.' + Host.PC.No2.Value());
        Log.Add('B=' + Host.PB."Line No.".Value() + '.' + Host.PB."No.".Value());
        Log.Add('L=' + Host.Lines."Line No.".Value());
        exit(StrSubstNo('%1|e=%2|K=%3/%4', Log.Get(), Err, Host."Link Code".Value(), Data.Link()));
    end;

    [Test] procedure H0_k_F_0() begin K(0,'F',0,'#9A Z #8ret=Yes =210 #1210;220;230;0;'); end;
    [Test] procedure H0_k_F_1() begin K(0,'F',1,'#9A Z #8ret=Yes =210 #110;210;220;230;0;'); end;
    [Test] procedure H0_k_F_2() begin K(0,'F',2,'#9A Z #8ret=Yes =210 #110;20;210;220;230;0;'); end;
    [Test] procedure H0_k_F_9() begin K(0,'F',9,'#9A Z #8ret=Yes =210 #1#4'); end;
    [Test] procedure H0_k_N_9() begin K(0,'N',9,'#9A Z #8ret=Yes =210 #1#4'); end;
    [Test] procedure H0_k_P_9() begin K(0,'P',9,'#9A Z #8ret=Yes =210 #1#4'); end;
    [Test] procedure H0_k_L_9() begin K(0,'L',9,'#9A Z #8ret=Yes =10 #1#4'); end;
    [Test] procedure H0_k_G_9() begin K(0,'G',9,'#9A Z #8ret=No =0 #1#4'); end;
    [Test] procedure H0_k_X_9() begin K(0,'X',9,'#9A Z #8ret=No =0 #1#4'); end;
    [Test] procedure H0_k_R_9() begin K(0,'R',9,'#9A Z =200 #1210;220;230;0;'); end;
    [Test] procedure H0_a_F_0() begin A(0,'F',0,'#9A Z HRD1/D1 HCD1/D1 ret=Yes =200 #2200;300;0;'); end;
    [Test] procedure H0_a_F_1() begin A(0,'F',1,'#9A Z HRD1/D1 HCD1/D1 ret=Yes =101 #2101;200;300;0;'); end;
    [Test] procedure H0_a_F_2() begin A(0,'F',2,'#9A Z HRD1/D1 HCD1/D1 ret=Yes =101 #2101;102;200;300;0;'); end;
    [Test] procedure H0_a_F_9() begin A(0,'F',9,'#9A Z HRD1/D1 HCD1/D1 ret=Yes =101 #2#3200;300;0;'); end;
    [Test] procedure H0_a_N_9() begin A(0,'N',9,'#9A Z HRD1/D1 HCD1/D1 ret=Yes =300 #2#3200;300;0;'); end;
    [Test] procedure H0_a_P_9() begin A(0,'P',9,'#9A Z HRD1/D1 HCD1/D1 ret=Yes =109 #2#3200;300;0;'); end;
    [Test] procedure H0_a_L_9() begin A(0,'L',9,'#9A Z HRD1/D1 HCD1/D1 ret=Yes =300 #2#3200;300;0;'); end;
    [Test] procedure H0_a_G_9() begin A(0,'G',9,'#9A Z HRD1/D1 HCD1/D1 ret=Yes =101 #2#3200;300;0;'); end;
    [Test] procedure H0_a_X_9() begin A(0,'X',9,'#9A Z HRD1/D1 HCD1/D1 ret=Yes =101 #2#3200;300;0;'); end;
    [Test] procedure H0_a_R_9() begin A(0,'R',9,'#9A Z =200 #2#3200;300;0;'); end;
    [Test] procedure H0_t_NoB_q() begin T(0,'NoB','q','#9F #8Z =250#7'); end;
    [Test] procedure H0_t_NoB_x() begin T(0,'NoB','x','#9F Z =200 HRD1/D1 HCD1/D1 ret=Yes =300 |e=x|K=D1/D1|db=|all=100;200;300;0;'); end;
    [Test] procedure H0_t_NoB_n() begin T(0,'NoB','','#9F HRD1/D2 #8Z =250#7'); end;
    [Test] procedure H0_t_NoA_q() begin T(0,'NoA','q','#9G #8Z =250#7'); end;
    [Test] procedure H0_t_NoA_x() begin T(0,'NoA','x','#9G Z =200 HRD1/D1 HCD1/D1 ret=Yes =300 |e=x|K=D1/D1|db=|all=100;200;300;0;'); end;
    [Test] procedure H0_t_NoA_n() begin T(0,'NoA','','#9G HRD1/D2 #8Z =250#7'); end;
    [Test] procedure H0_t_ActQ_q() begin T(0,'ActQ','q','#9A #8Z =250#7'); end;
    [Test] procedure H1_k_F_0() begin K(1,'F',0,'#9A Z c100 #8c210 ret=Yes =210 #1210;220;230;0;'); end;
    [Test] procedure H1_k_F_1() begin K(1,'F',1,'#9A Z c100 #8c210 ret=Yes =210 #110;210;220;230;0;'); end;
    [Test] procedure H1_k_F_2() begin K(1,'F',2,'#9A Z c100 #8c210 ret=Yes =210 #110;20;210;220;230;0;'); end;
    [Test] procedure H1_k_F_9() begin K(1,'F',9,'#9A Z c100 #8c210 ret=Yes =210 #1#4'); end;
    [Test] procedure H1_k_N_9() begin K(1,'N',9,'#9A Z c300 #8c230 ret=Yes =230 #1#4'); end;
    [Test] procedure H1_k_P_9() begin K(1,'P',9,'#9A Z c100 #8c210 ret=Yes =210 #1#4'); end;
    [Test] procedure H1_k_L_9() begin K(1,'L',9,'#9A Z c0 c300 #8c230 ret=Yes =230 #1#4'); end;
    [Test] procedure H1_k_G_9() begin K(1,'G',9,'#9A Z c100 #8c210 c220 c230 c0 #5c210 c220 c230 c0 ret=No =0 #1#4'); end;
    [Test] procedure H1_k_X_9() begin K(1,'X',9,'#9A Z c100 #8c210 c220 c230 c0 #5c210 c220 c230 c0 ret=No =0 #1#4'); end;
    [Test] procedure H1_k_R_9() begin K(1,'R',9,'#9A Z =200 #1210;220;230;0;'); end;
    [Test] procedure H1_a_F_0() begin A(1,'F',0,'#9A Z HRD1/D1 HCD1/D1 c200 ret=Yes =200 #2200;300;0;'); end;
    [Test] procedure H1_a_F_1() begin A(1,'F',1,'#9A Z c101 HRD1/D1 HCD1/D1 c101 ret=Yes =101 #2101;200;300;0;'); end;
    [Test] procedure H1_a_F_2() begin A(1,'F',2,'#9A Z c101 HRD1/D1 HCD1/D1 c101 ret=Yes =101 #2101;102;200;300;0;'); end;
    [Test] procedure H1_a_F_9() begin A(1,'F',9,'#9A Z c101 HRD1/D1 HCD1/D1 c101 ret=Yes =101 #2#3200;300;0;'); end;
    [Test] procedure H1_a_N_9() begin A(1,'N',9,'#9A Z c300 HRD1/D1 HCD1/D1 c300 ret=Yes =300 #2#3200;300;0;'); end;
    [Test] procedure H1_a_P_9() begin A(1,'P',9,'#9A Z c109 HRD1/D1 HCD1/D1 c109 ret=Yes =109 #2#3200;300;0;'); end;
    [Test] procedure H1_a_L_9() begin A(1,'L',9,'#9A Z c0 c300 HRD1/D1 HCD1/D1 c300 ret=Yes =300 #2#3200;300;0;'); end;
    [Test] procedure H1_a_G_9() begin A(1,'G',9,'#9A Z c101 HRD1/D1 HCD1/D1 c101 ret=Yes =101 #2#3200;300;0;'); end;
    [Test] procedure H1_a_X_9() begin A(1,'X',9,'#9A Z c101 HRD1/D1 HCD1/D1 c101 ret=Yes =101 #2#3200;300;0;'); end;
    [Test] procedure H1_a_R_9() begin A(1,'R',9,'#9A Z =200 #2#3200;300;0;'); end;
    [Test] procedure H1_t_NoB_q() begin T(1,'NoB','q','#9F #8c250 Z =250 c350#7'); end;
    [Test] procedure H1_t_NoB_x() begin T(1,'NoB','x','#9F Z =200 c300 HRD1/D1 HCD1/D1 c300 ret=Yes =300 |e=x|K=D1/D1|db=|all=100;200;300;0;'); end;
    [Test] procedure H1_t_NoB_n() begin T(1,'NoB','','#9F HRD1/D2 #8c250 Z =250 c350#7'); end;
    [Test] procedure H1_t_NoA_q() begin T(1,'NoA','q','#9G #8c250 Z =250 c350#7'); end;
    [Test] procedure H1_t_NoA_x() begin T(1,'NoA','x','#9G Z =200 c300 HRD1/D1 HCD1/D1 c300 ret=Yes =300 |e=x|K=D1/D1|db=|all=100;200;300;0;'); end;
    [Test] procedure H1_t_NoA_n() begin T(1,'NoA','','#9G HRD1/D2 #8c250 Z =250 c350#7'); end;
    [Test] procedure H1_t_ActQ_q() begin T(1,'ActQ','q','#9A #8c250 Z =250 c350#7'); end;
    [Test] procedure H1_c_1_m_K() begin C(1,1,'m','K','#9A K=D1/100#K#8c150 Z =150 c250 ret=Yes =250 |e=|K=D2/D2|db=|all=150;250;350;0;'); end;
    [Test] procedure H1_c_1_m_R() begin C(1,1,'m','R','#9A R=D1/100#K#8c150 Z =150 c250 ret=Yes =250 |e=|K=D2/D2|db=|all=150;250;350;0;'); end;
    [Test] procedure H1_c_1_m_S() begin C(1,1,'m','S','#9A S=Line No.: 100 n=1 first=100#K#8c150 Z =150 c250 ret=Yes =250 |e=|K=D2/D2|db=|all=150;250;350;0;'); end;
    [Test] procedure H1_c_1_m_M() begin C(1,1,'m','M','#9A#K#8c150 Z =150 c250 ret=Yes =250 |e=|K=D2/D2|db=100:Z;|all=150;250;350;0;'); end;
    [Test] procedure H1_c_1_m_U() begin C(1,1,'m','U','#9A#K#8c150 Z =150 c250 ret=Yes =250 |e=|K=D2/D2|db=|all=150;250;350;0;'); end;
    [Test] procedure H1_c_1_m_H() begin C(1,1,'m','H','#9A K=D1/100#K#8c150 Z =150 c250 ret=Yes =250 |e=|K=D2/D2|db=|all=150;250;350;0;'); end;
    [Test] procedure H1_c_1_m_T() begin C(1,1,'m','T','#9A K=D1/100#K#8c150 Z =150 c250 ret=Yes =250 |e=|K=D2/D2|db=|all=150;250;350;0;'); end;
    [Test] procedure H1_c_2_m_K() begin C(1,2,'m','K','#9A K=D1/200#K#8c250 Z =250 c350#7'); end;
    [Test] procedure H1_c_2_m_R() begin C(1,2,'m','R','#9A R=D1/200#K#8c250 Z =250 c350#7'); end;
    [Test] procedure H1_c_2_m_S() begin C(1,2,'m','S','#9A S=Line No.: 200 n=1 first=200#K#8c250 Z =250 c350#7'); end;
    [Test] procedure H1_c_2_m_M() begin C(1,2,'m','M','#9A#K#8c250 Z =250 c350 ret=Yes =350 |e=|K=D2/D2|db=200:Z;|all=150;250;350;0;'); end;
    [Test] procedure H1_c_2_m_U() begin C(1,2,'m','U','#9A#K#8c250 Z =250 c350#7'); end;
    [Test] procedure H1_c_2_m_H() begin C(1,2,'m','H','#9A K=D1/200#K#8c250 Z =250 c350#7'); end;
    [Test] procedure H1_c_2_m_T() begin C(1,2,'m','T','#9A K=D1/200#K#8c250 Z =250 c350#7'); end;
    [Test] procedure H1_c_1_o_K() begin C(1,1,'o','K','#GK=D1/100#Hc100 Z =100 c200 ret=Yes =200#I'); end;
    [Test] procedure H1_c_1_o_R() begin C(1,1,'o','R','#GR=D1/100#Hc100 Z =100 c200 ret=Yes =200#I'); end;
    [Test] procedure H1_c_1_o_S() begin C(1,1,'o','S','#GS=Line No.: 100 n=1 first=100#Hc100 Z =100 c200 ret=Yes =200#I'); end;
    [Test] procedure H1_c_1_o_M() begin C(1,1,'o','M','#GE HRD1/D1 HRD1/D1 HCD1/D1 c100Z Z =100 c200 ret=Yes =200 |e=|K=D1/D1|db=100:Z;|all=100;200;300;0;'); end;
    [Test] procedure H1_c_1_o_U() begin C(1,1,'o','U','#GE HRD1/D1 HRD1/D1 HCD1/D1 c100 Z =100 c200 ret=Yes =200#I'); end;
    [Test] procedure H1_c_1_o_H() begin C(1,1,'o','H','#GK=D1/100#Hc100 Z =100 c200 ret=Yes =200#I'); end;
    [Test] procedure H1_c_1_o_T() begin C(1,1,'o','T','#GK=D1/100#Hc100 Z =100 c200 ret=Yes =200#I'); end;
    [Test] procedure H1_c_2_o_K() begin C(1,2,'o','K','#GK=D1/200#Hc200 Z =200 c300 ret=Yes =300#I'); end;
    [Test] procedure H1_c_2_o_R() begin C(1,2,'o','R','#GR=D1/200#Hc200 Z =200 c300 ret=Yes =300#I'); end;
    [Test] procedure H1_c_2_o_S() begin C(1,2,'o','S','#GS=Line No.: 200 n=1 first=200#Hc200 Z =200 c300 ret=Yes =300#I'); end;
    [Test] procedure H1_c_2_o_M() begin C(1,2,'o','M','#GE HRD1/D1 HRD1/D1 HCD1/D1 c200Z Z =200 c300 ret=Yes =300 |e=|K=D1/D1|db=200:Z;|all=100;200;300;0;'); end;
    [Test] procedure H1_c_2_o_U() begin C(1,2,'o','U','#GE HRD1/D1 HRD1/D1 HCD1/D1 c200 Z =200 c300 ret=Yes =300#I'); end;
    [Test] procedure H1_c_2_o_H() begin C(1,2,'o','H','#GK=D1/200#Hc200 Z =200 c300 ret=Yes =300#I'); end;
    [Test] procedure H1_c_2_o_T() begin C(1,2,'o','T','#GK=D1/200#Hc200 Z =200 c300 ret=Yes =300#I'); end;
    [Test] procedure H1_c_1_n_K() begin C(1,1,'n','K','#JK=D1/100#Hc100 Z =100 c200 ret=Yes =200#I'); end;
    [Test] procedure H1_c_1_n_R() begin C(1,1,'n','R','#JR=D1/100#Hc100 Z =100 c200 ret=Yes =200#I'); end;
    [Test] procedure H1_c_1_n_S() begin C(1,1,'n','S','#JS=Line No.: 100 n=1 first=100#Hc100 Z =100 c200 ret=Yes =200#I'); end;
    [Test] procedure H1_c_1_n_M() begin C(1,1,'n','M','V HRD1/D1 A#Hc100Z Z =100 c200 ret=Yes =200 |e=|K=D1/D1|db=100:Z;|all=100;200;300;0;'); end;
    [Test] procedure H1_c_1_n_U() begin C(1,1,'n','U','V HRD1/D1 A#Hc100 Z =100 c200 ret=Yes =200#I'); end;
    [Test] procedure H1_c_1_n_H() begin C(1,1,'n','H','#JK=D1/100#Hc100 Z =100 c200 ret=Yes =200#I'); end;
    [Test] procedure H1_c_1_n_T() begin C(1,1,'n','T','#JK=D1/100#Hc100 Z =100 c200 ret=Yes =200#I'); end;
    [Test] procedure H1_c_2_n_K() begin C(1,2,'n','K','#JK=D1/200#Hc200 Z =200 c300 ret=Yes =300#I'); end;
    [Test] procedure H1_c_2_n_R() begin C(1,2,'n','R','#JR=D1/200#Hc200 Z =200 c300 ret=Yes =300#I'); end;
    [Test] procedure H1_c_2_n_S() begin C(1,2,'n','S','#JS=Line No.: 200 n=1 first=200#Hc200 Z =200 c300 ret=Yes =300#I'); end;
    [Test] procedure H1_c_2_n_M() begin C(1,2,'n','M','V HRD1/D1 A#Hc200Z Z =200 c300 ret=Yes =300 |e=|K=D1/D1|db=200:Z;|all=100;200;300;0;'); end;
    [Test] procedure H1_c_2_n_U() begin C(1,2,'n','U','V HRD1/D1 A#Hc200 Z =200 c300 ret=Yes =300#I'); end;
    [Test] procedure H1_c_2_n_H() begin C(1,2,'n','H','#JK=D1/200#Hc200 Z =200 c300 ret=Yes =300#I'); end;
    [Test] procedure H1_c_2_n_T() begin C(1,2,'n','T','#JK=D1/200#Hc200 Z =200 c300 ret=Yes =300#I'); end;
    [Test] procedure H0_c_1_m_K() begin C(0,1,'m','K','#9A K=D1/100#K#8Z =150 ret=Yes =250 |e=|K=D2/D2|db=|all=150;250;350;0;'); end;
    [Test] procedure H0_c_1_m_R() begin C(0,1,'m','R','#9A R=D1/100#K#8Z =150 ret=Yes =250 |e=|K=D2/D2|db=|all=150;250;350;0;'); end;
    [Test] procedure H0_c_1_m_S() begin C(0,1,'m','S','#9A S=Line No.: 100 n=1 first=100#K#8Z =150 ret=Yes =250 |e=|K=D2/D2|db=|all=150;250;350;0;'); end;
    [Test] procedure H0_c_1_m_M() begin C(0,1,'m','M','#9A#K#8Z =150 ret=Yes =250 |e=|K=D2/D2|db=100:Z;|all=150;250;350;0;'); end;
    [Test] procedure H0_c_1_m_U() begin C(0,1,'m','U','#9A#K#8Z =150 ret=Yes =250 |e=|K=D2/D2|db=|all=150;250;350;0;'); end;
    [Test] procedure H0_c_1_m_H() begin C(0,1,'m','H','#9A K=D1/100#K#8Z =150 ret=Yes =250 |e=|K=D2/D2|db=|all=150;250;350;0;'); end;
    [Test] procedure H0_c_1_m_T() begin C(0,1,'m','T','#9A K=D1/100#K#8Z =150 ret=Yes =250 |e=|K=D2/D2|db=|all=150;250;350;0;'); end;
    [Test] procedure H0_c_2_m_K() begin C(0,2,'m','K','#9A K=D1/200#K#8Z =250#7'); end;
    [Test] procedure H0_c_2_m_R() begin C(0,2,'m','R','#9A R=D1/200#K#8Z =250#7'); end;
    [Test] procedure H0_c_2_m_S() begin C(0,2,'m','S','#9A S=Line No.: 200 n=1 first=200#K#8Z =250#7'); end;
    [Test] procedure H0_c_2_m_M() begin C(0,2,'m','M','#9A#K#8Z =250 ret=Yes =350 |e=|K=D2/D2|db=200:Z;|all=150;250;350;0;'); end;
    [Test] procedure H0_c_2_m_U() begin C(0,2,'m','U','#9A#K#8Z =250#7'); end;
    [Test] procedure H0_c_2_m_H() begin C(0,2,'m','H','#9A K=D1/200#K#8Z =250#7'); end;
    [Test] procedure H0_c_2_m_T() begin C(0,2,'m','T','#9A K=D1/200#K#8Z =250#7'); end;
    [Test] procedure H0_c_1_o_K() begin C(0,1,'o','K','#GK=D1/100#HZ =100 ret=Yes =200#I'); end;
    [Test] procedure H0_c_1_o_R() begin C(0,1,'o','R','#GR=D1/100#HZ =100 ret=Yes =200#I'); end;
    [Test] procedure H0_c_1_o_S() begin C(0,1,'o','S','#GS=Line No.: 100 n=1 first=100#HZ =100 ret=Yes =200#I'); end;
    [Test] procedure H0_c_1_o_M() begin C(0,1,'o','M','#GE HRD1/D1 HRD1/D1 HCD1/D1 Z =100 ret=Yes =200 |e=|K=D1/D1|db=100:Z;|all=100;200;300;0;'); end;
    [Test] procedure H0_c_1_o_U() begin C(0,1,'o','U','#GE HRD1/D1 HRD1/D1 HCD1/D1 Z =100 ret=Yes =200#I'); end;
    [Test] procedure H0_c_1_o_H() begin C(0,1,'o','H','#GK=D1/100#HZ =100 ret=Yes =200#I'); end;
    [Test] procedure H0_c_1_o_T() begin C(0,1,'o','T','#GK=D1/100#HZ =100 ret=Yes =200#I'); end;
    [Test] procedure H0_c_2_o_K() begin C(0,2,'o','K','#GK=D1/200#HZ =200 ret=Yes =300#I'); end;
    [Test] procedure H0_c_2_o_R() begin C(0,2,'o','R','#GR=D1/200#HZ =200 ret=Yes =300#I'); end;
    [Test] procedure H0_c_2_o_S() begin C(0,2,'o','S','#GS=Line No.: 200 n=1 first=200#HZ =200 ret=Yes =300#I'); end;
    [Test] procedure H0_c_2_o_M() begin C(0,2,'o','M','#GE HRD1/D1 HRD1/D1 HCD1/D1 Z =200 ret=Yes =300 |e=|K=D1/D1|db=200:Z;|all=100;200;300;0;'); end;
    [Test] procedure H0_c_2_o_U() begin C(0,2,'o','U','#GE HRD1/D1 HRD1/D1 HCD1/D1 Z =200 ret=Yes =300#I'); end;
    [Test] procedure H0_c_2_o_H() begin C(0,2,'o','H','#GK=D1/200#HZ =200 ret=Yes =300#I'); end;
    [Test] procedure H0_c_2_o_T() begin C(0,2,'o','T','#GK=D1/200#HZ =200 ret=Yes =300#I'); end;
    [Test] procedure H0_c_1_n_K() begin C(0,1,'n','K','#JK=D1/100#HZ =100 ret=Yes =200#I'); end;
    [Test] procedure H0_c_1_n_R() begin C(0,1,'n','R','#JR=D1/100#HZ =100 ret=Yes =200#I'); end;
    [Test] procedure H0_c_1_n_S() begin C(0,1,'n','S','#JS=Line No.: 100 n=1 first=100#HZ =100 ret=Yes =200#I'); end;
    [Test] procedure H0_c_1_n_M() begin C(0,1,'n','M','V HRD1/D1 A#HZ =100 ret=Yes =200 |e=|K=D1/D1|db=100:Z;|all=100;200;300;0;'); end;
    [Test] procedure H0_c_1_n_U() begin C(0,1,'n','U','V HRD1/D1 A#HZ =100 ret=Yes =200#I'); end;
    [Test] procedure H0_c_1_n_H() begin C(0,1,'n','H','#JK=D1/100#HZ =100 ret=Yes =200#I'); end;
    [Test] procedure H0_c_1_n_T() begin C(0,1,'n','T','#JK=D1/100#HZ =100 ret=Yes =200#I'); end;
    [Test] procedure H0_c_2_n_K() begin C(0,2,'n','K','#JK=D1/200#HZ =200 ret=Yes =300#I'); end;
    [Test] procedure H0_c_2_n_R() begin C(0,2,'n','R','#JR=D1/200#HZ =200 ret=Yes =300#I'); end;
    [Test] procedure H0_c_2_n_S() begin C(0,2,'n','S','#JS=Line No.: 200 n=1 first=200#HZ =200 ret=Yes =300#I'); end;
    [Test] procedure H0_c_2_n_M() begin C(0,2,'n','M','V HRD1/D1 A#HZ =200 ret=Yes =300 |e=|K=D1/D1|db=200:Z;|all=100;200;300;0;'); end;
    [Test] procedure H0_c_2_n_U() begin C(0,2,'n','U','V HRD1/D1 A#HZ =200 ret=Yes =300#I'); end;
    [Test] procedure H0_c_2_n_H() begin C(0,2,'n','H','#JK=D1/200#HZ =200 ret=Yes =300#I'); end;
    [Test] procedure H0_c_2_n_T() begin C(0,2,'n','T','#JK=D1/200#HZ =200 ret=Yes =300#I'); end;
    [Test] procedure H2_k_F_0() begin K(2,'F',0,'V HMD1 r200 HRD1/D2 A Z #8r210 r220 r230 r210 ret=Yes =210 #1210;220;230;0;'); end;
    [Test] procedure H2_k_F_1() begin K(2,'F',1,'V HMD1 r200 HRD1/D2 A Z #8r210 r220 r230 r210 r10 ret=Yes =210 #110;210;220;230;0;'); end;
    [Test] procedure H2_k_F_2() begin K(2,'F',2,'V HMD1 r200 HRD1/D2 A Z #8r210 r220 r230 r210 r20 r10 ret=Yes =210 #110;20;210;220;230;0;'); end;
    [Test] procedure H2_k_F_9() begin K(2,'F',9,'V HMD1 r200 HRD1/D2 A Z #8r210 r220 r230 r210 r90 r80 r70 r60 r50 r40 r30 r20 r10 ret=Yes =210 #1#4'); end;
    [Test] procedure H2_k_N_9() begin K(2,'N',9,'V HMD1 r200 HRD1/D2 A Z #8r210 r220 r230 r210 r90 r80 r70 r60 r50 r40 r30 r20 r10 ret=Yes =210 #1#4'); end;
    [Test] procedure H2_k_P_9() begin K(2,'P',9,'V HMD1 r200 HRD1/D2 A Z #8r210 r220 r230 r210 r90 r80 r70 r60 r50 r40 r30 r20 r10 ret=Yes =210 #1#4'); end;
    [Test] procedure H2_k_L_9() begin K(2,'L',9,'V HMD1 r200 HRD1/D2 A Z #8#6r210 r220 r230 r10 ret=Yes =10 #1#4'); end;
    [Test] procedure H2_k_G_9() begin K(2,'G',9,'V HMD1 r200 HRD1/D2 A Z #8r210 r220 r230 r210 r90 r80 r70 r60 r50 r40 r30 r20 r10 ret=No =0 #1#4'); end;
    [Test] procedure H2_k_X_9() begin K(2,'X',9,'V HMD1 r200 HRD1/D2 A Z #8r210 r220 r230 r210 r90 r80 r70 r60 r50 r40 r30 r20 r10 ret=No =0 #1#4'); end;
    [Test] procedure H2_k_R_9() begin K(2,'R',9,'V HMD1 r200 HRD1/D2 A Z =200 #1210;220;230;0;'); end;
    [Test] procedure H2_a_F_0() begin A(2,'F',0,'#9A Z HRD1/D1 HCD1/D1 r200 r300 r200 ret=Yes =200 #2200;300;0;'); end;
    [Test] procedure H2_a_F_1() begin A(2,'F',1,'V HMD1 r200 HRD1/D2 A Z HRD1/D1 HCD1/D1 r101 r101 r200 r300 r101 ret=Yes =101 #2101;200;300;0;'); end;
    [Test] procedure H2_a_F_2() begin A(2,'F',2,'V HMD1 r200 HRD1/D2 A Z HRD1/D1 HCD1/D1 r101 r101 r102 r200 r300 r101 ret=Yes =101 #2101;102;200;300;0;'); end;
    [Test] procedure H2_a_F_9() begin A(2,'F',9,'V HMD1 r200 HRD1/D2 A Z HRD1/D1 HCD1/D1 r101 r101 r102 r103 r104 r105 r106 r107 r108 r109 r200 r300 r101 ret=Yes =101 #2#3200;300;0;'); end;
    [Test] procedure H2_a_N_9() begin A(2,'N',9,'V HMD1 r200 HRD1/D2 A Z HRD1/D1 HCD1/D1 r300 r300 r200 r109 r108 r107 r106 r105 r104 r103 r102 r101 ret=Yes =300 #2#3200;300;0;'); end;
    [Test] procedure H2_a_P_9() begin A(2,'P',9,'V HMD1 r200 HRD1/D2 A Z HRD1/D1 HCD1/D1 r109 r109 r200 r300 r109 r108 r107 r106 r105 r104 r103 r102 r101 ret=Yes =109 #2#3200;300;0;'); end;
    [Test] procedure H2_a_L_9() begin A(2,'L',9,'V HMD1 r200 HRD1/D2 A Z HRD1/D1 HCD1/D1 r300 r300 r200 r109 r108 r107 r106 r105 r104 r103 r102 r101 ret=Yes =300 #2#3200;300;0;'); end;
    [Test] procedure H2_a_G_9() begin A(2,'G',9,'V HMD1 r200 HRD1/D2 A Z HRD1/D1 HCD1/D1 r101 r101 r102 r103 r104 r105 r106 r107 r108 r109 r200 r300 r101 ret=Yes =101 #2#3200;300;0;'); end;
    [Test] procedure H2_a_X_9() begin A(2,'X',9,'V HMD1 r200 HRD1/D2 A Z HRD1/D1 HCD1/D1 r101 r101 r102 r103 r104 r105 r106 r107 r108 r109 r200 r300 r101 ret=Yes =101 #2#3200;300;0;'); end;
    [Test] procedure H2_a_R_9() begin A(2,'R',9,'V HMD1 r200 HRD1/D2 A Z =200 #2#3200;300;0;'); end;
    [Test] procedure H2_t_NoB_q() begin T(2,'NoB','q','V HMD1 r200 HRD1/D2 F #8r250 r350 r250 r150 Z =250#7'); end;
    [Test] procedure H2_t_NoB_x() begin T(2,'NoB','x','V HMD1 r200 HRD1/D2 F Z =200 HRD1/D1 HCD1/D1 r300 r300 r200 r100 ret=Yes =300 |e=x|K=D1/D1|db=|all=100;200;300;0;'); end;
    [Test] procedure H2_t_NoB_n() begin T(2,'NoB','','V HMD1 r200 HRD1/D2 F HRD1/D2 #8r250 r350 r250 r150 Z =250#7'); end;
    [Test] procedure H2_t_NoA_q() begin T(2,'NoA','q','V HMD1 r200 HRD1/D2 G #8r250 r350 r250 r150 Z =250#7'); end;
    [Test] procedure H2_t_NoA_x() begin T(2,'NoA','x','V HMD1 r200 HRD1/D2 G Z =200 HRD1/D1 HCD1/D1 r300 r300 r200 r100 ret=Yes =300 |e=x|K=D1/D1|db=|all=100;200;300;0;'); end;
    [Test] procedure H2_t_NoA_n() begin T(2,'NoA','','V HMD1 r200 HRD1/D2 G HRD1/D2 #8r250 r350 r250 r150 Z =250#7'); end;
    [Test] procedure H2_t_ActQ_q() begin T(2,'ActQ','q','V HMD1 r200 HRD1/D2 A #8r250 r350 r250 r150 Z =250#7'); end;
    [Test] procedure H2_c_1_m_K() begin C(2,1,'m','K','#9A K=D1/100#K#8r150 r250 r350 r150 Z =150 ret=Yes =250 |e=|K=D2/D2|db=|all=150;250;350;0;'); end;
    [Test] procedure H2_c_1_m_R() begin C(2,1,'m','R','#9A R=D1/100#K#8r150 r250 r350 r150 Z =150 ret=Yes =250 |e=|K=D2/D2|db=|all=150;250;350;0;'); end;
    [Test] procedure H2_c_1_m_S() begin C(2,1,'m','S','#9A S=Line No.: 100 n=1 first=100#K#8r150 r250 r350 r150 Z =150 ret=Yes =250 |e=|K=D2/D2|db=|all=150;250;350;0;'); end;
    [Test] procedure H2_c_1_m_M() begin C(2,1,'m','M','#9A#K#8r150 r250 r350 r150 Z =150 ret=Yes =250 |e=|K=D2/D2|db=100:Z;|all=150;250;350;0;'); end;
    [Test] procedure H2_c_1_m_U() begin C(2,1,'m','U','#9A#Kr100 #8r150 r250 r350 r150 Z =150 ret=Yes =250 |e=|K=D2/D2|db=|all=150;250;350;0;'); end;
    [Test] procedure H2_c_1_m_H() begin C(2,1,'m','H','#9A K=D1/100#K#8r150 r250 r350 r150 Z =150 ret=Yes =250 |e=|K=D2/D2|db=|all=150;250;350;0;'); end;
    [Test] procedure H2_c_1_m_T() begin C(2,1,'m','T','#9A K=D1/100#K#8r150 r250 r350 r150 Z =150 ret=Yes =250 |e=|K=D2/D2|db=|all=150;250;350;0;'); end;
    [Test] procedure H2_c_2_m_K() begin C(2,2,'m','K','V HMD1 r200 HRD1/D2 A K=D1/200#K#8r250 r350 r250 r150 Z =250#7'); end;
    [Test] procedure H2_c_2_m_R() begin C(2,2,'m','R','V HMD1 r200 HRD1/D2 A R=D1/200#K#8r250 r350 r250 r150 Z =250#7'); end;
    [Test] procedure H2_c_2_m_S() begin C(2,2,'m','S','V HMD1 r200 HRD1/D2 A S=Line No.: 200 n=1 first=200#K#8r250 r350 r250 r150 Z =250#7'); end;
    [Test] procedure H2_c_2_m_M() begin C(2,2,'m','M','V HMD1 r200 HRD1/D2 A#K#8r250 r350 r250 r150 Z =250 ret=Yes =350 |e=|K=D2/D2|db=200:Z;|all=150;250;350;0;'); end;
    [Test] procedure H2_c_2_m_U() begin C(2,2,'m','U','V HMD1 r200 HRD1/D2 A#Kr200 #8r250 r350 r250 r150 Z =250#7'); end;
    [Test] procedure H2_c_2_m_H() begin C(2,2,'m','H','V HMD1 r200 HRD1/D2 A K=D1/200#K#8r250 r350 r250 r150 Z =250#7'); end;
    [Test] procedure H2_c_2_m_T() begin C(2,2,'m','T','V HMD1 r200 HRD1/D2 A K=D1/200#K#8r250 r350 r250 r150 Z =250#7'); end;
    [Test] procedure H2_c_1_o_K() begin C(2,1,'o','K','#GK=D1/100#Hr100 r200 r300 r100 Z =100 ret=Yes =200#I'); end;
    [Test] procedure H2_c_1_o_R() begin C(2,1,'o','R','#GR=D1/100#Hr100 r200 r300 r100 Z =100 ret=Yes =200#I'); end;
    [Test] procedure H2_c_1_o_S() begin C(2,1,'o','S','#GS=Line No.: 100 n=1 first=100#Hr100 r200 r300 r100 Z =100 ret=Yes =200#I'); end;
    [Test] procedure H2_c_1_o_M() begin C(2,1,'o','M','#GE HRD1/D1 HRD1/D1 HCD1/D1 r100Z r200 r300 r100Z Z =100 ret=Yes =200 |e=|K=D1/D1|db=100:Z;|all=100;200;300;0;'); end;
    [Test] procedure H2_c_1_o_U() begin C(2,1,'o','U','#GE HRD1/D1 r100 HRD1/D1 HCD1/D1 r100 r200 r300 r100 Z =100 ret=Yes =200#I'); end;
    [Test] procedure H2_c_1_o_H() begin C(2,1,'o','H','#GK=D1/100#Hr100 r200 r300 r100 Z =100 ret=Yes =200#I'); end;
    [Test] procedure H2_c_1_o_T() begin C(2,1,'o','T','#GK=D1/100#Hr100 r200 r300 r100 Z =100 ret=Yes =200#I'); end;
    [Test] procedure H2_c_2_o_K() begin C(2,2,'o','K','V HMD1 r200 HRD1/D1 A K=D1/200#Hr200 r300 r200 r100 Z =200 ret=Yes =300#I'); end;
    [Test] procedure H2_c_2_o_R() begin C(2,2,'o','R','V HMD1 r200 HRD1/D1 A R=D1/200#Hr200 r300 r200 r100 Z =200 ret=Yes =300#I'); end;
    [Test] procedure H2_c_2_o_S() begin C(2,2,'o','S','V HMD1 r200 HRD1/D1 A S=Line No.: 200 n=1 first=200#Hr200 r300 r200 r100 Z =200 ret=Yes =300#I'); end;
    [Test] procedure H2_c_2_o_M() begin C(2,2,'o','M','V HMD1 r200 HRD1/D1 A#Hr200Z r300 r200Z r100 Z =200 ret=Yes =300 |e=|K=D1/D1|db=200:Z;|all=100;200;300;0;'); end;
    [Test] procedure H2_c_2_o_U() begin C(2,2,'o','U','V HMD1 r200 HRD1/D1 A E HRD1/D1 r200 HRD1/D1 HCD1/D1 r200 r300 r200 r100 Z =200 ret=Yes =300#I'); end;
    [Test] procedure H2_c_2_o_H() begin C(2,2,'o','H','V HMD1 r200 HRD1/D1 A K=D1/200#Hr200 r300 r200 r100 Z =200 ret=Yes =300#I'); end;
    [Test] procedure H2_c_2_o_T() begin C(2,2,'o','T','V HMD1 r200 HRD1/D1 A K=D1/200#Hr200 r300 r200 r100 Z =200 ret=Yes =300#I'); end;
    [Test] procedure H2_c_1_n_K() begin C(2,1,'n','K','#JK=D1/100#Hr100 r200 r300 r100 Z =100 ret=Yes =200#I'); end;
    [Test] procedure H2_c_1_n_R() begin C(2,1,'n','R','#JR=D1/100#Hr100 r200 r300 r100 Z =100 ret=Yes =200#I'); end;
    [Test] procedure H2_c_1_n_S() begin C(2,1,'n','S','#JS=Line No.: 100 n=1 first=100#Hr100 r200 r300 r100 Z =100 ret=Yes =200#I'); end;
    [Test] procedure H2_c_1_n_M() begin C(2,1,'n','M','V HRD1/D1 A#Hr100Z r200 r300 r100Z Z =100 ret=Yes =200 |e=|K=D1/D1|db=100:Z;|all=100;200;300;0;'); end;
    [Test] procedure H2_c_1_n_U() begin C(2,1,'n','U','#JE HRD1/D1 r100 HRD1/D1 HCD1/D1 r100 r200 r300 r100 Z =100 ret=Yes =200#I'); end;
    [Test] procedure H2_c_1_n_H() begin C(2,1,'n','H','#JK=D1/100#Hr100 r200 r300 r100 Z =100 ret=Yes =200#I'); end;
    [Test] procedure H2_c_1_n_T() begin C(2,1,'n','T','#JK=D1/100#Hr100 r200 r300 r100 Z =100 ret=Yes =200#I'); end;
    [Test] procedure H2_c_2_n_K() begin C(2,2,'n','K','V r200 HRD1/D1 A K=D1/200#Hr200 r300 r200 r100 Z =200 ret=Yes =300#I'); end;
    [Test] procedure H2_c_2_n_R() begin C(2,2,'n','R','V r200 HRD1/D1 A R=D1/200#Hr200 r300 r200 r100 Z =200 ret=Yes =300#I'); end;
    [Test] procedure H2_c_2_n_S() begin C(2,2,'n','S','V r200 HRD1/D1 A S=Line No.: 200 n=1 first=200#Hr200 r300 r200 r100 Z =200 ret=Yes =300#I'); end;
    [Test] procedure H2_c_2_n_M() begin C(2,2,'n','M','V r200 HRD1/D1 A#Hr200Z r300 r200Z r100 Z =200 ret=Yes =300 |e=|K=D1/D1|db=200:Z;|all=100;200;300;0;'); end;
    [Test] procedure H2_c_2_n_U() begin C(2,2,'n','U','V r200 HRD1/D1 A E HRD1/D1 r200 HRD1/D1 HCD1/D1 r200 r300 r200 r100 Z =200 ret=Yes =300#I'); end;
    [Test] procedure H2_c_2_n_H() begin C(2,2,'n','H','V r200 HRD1/D1 A K=D1/200#Hr200 r300 r200 r100 Z =200 ret=Yes =300#I'); end;
    [Test] procedure H2_c_2_n_T() begin C(2,2,'n','T','V r200 HRD1/D1 A K=D1/200#Hr200 r300 r200 r100 Z =200 ret=Yes =300#I'); end;
    [Test] procedure p_0_er_CR() begin P(0,'er','CR','V #FHCD1/D1 #AC=200.1.1 #C'); end;
    [Test] procedure p_0_er_CF() begin P(0,'er','CF','V #FHCD1/D1 #Aret=Yes C=200.1.1 #C'); end;
    [Test] procedure p_0_er_BR() begin P(0,'er','BR','V #FHCD1/D1 #AB=200.1 #C'); end;
    [Test] procedure p_0_er_BF() begin P(0,'er','BF','V #FHCD1/D1 #Aret=Yes B=200.1 #C'); end;
    [Test] procedure p_0_er_LR() begin P(0,'er','LR','V #FL=200 S HCD1/D1 #AC=200.1.1 B=200.1 L=200 |e=boom|K=D1/D1'); end;
    [Test] procedure p_0_er_LF() begin P(0,'er','LF','V #FHCD1/D1 br100.2 br100.1 br100.2 br100.2 bc100.2 cr100.2.2 cr100.2.1 cr100.2.2 cr100.2.2 cc100.2.2 ret=Yes L=100 S C=100.2.2 B=100.2 L=100 |e=boom|K=D1/D1'); end;
    [Test] procedure p_0_ok_CR() begin P(0,'ok','CR','V HMD1 A HCD1/D2 #BZ C=210.1.1 S C=210.1.1 B=210.1 L=210 |e=|K=D2/D2'); end;
    [Test] procedure p_0_ok_CF() begin P(0,'ok','CF','V HMD1 A HCD1/D2 #BZ ret=Yes C=210.1.1 S C=210.1.1 B=210.1 L=210 |e=|K=D2/D2'); end;
    [Test] procedure p_0_ok_BR() begin P(0,'ok','BR','V HMD1 A HCD1/D2 #BZ B=210.1 S C=210.1.1 B=210.1 L=210 |e=|K=D2/D2'); end;
    [Test] procedure p_0_ok_BF() begin P(0,'ok','BF','V HMD1 A HCD1/D2 #BZ ret=Yes B=210.1 S C=210.1.1 B=210.1 L=210 |e=|K=D2/D2'); end;
    [Test] procedure p_0_ok_LR() begin P(0,'ok','LR','V HMD1 A HCD1/D2 #BZ L=210 S C=210.1.1 B=210.1 L=210 |e=|K=D2/D2'); end;
    [Test] procedure p_0_ok_LF() begin P(0,'ok','LF','V HMD1 A HCD1/D2 #BZ ret=Yes L=210 S C=210.1.1 B=210.1 L=210 |e=|K=D2/D2'); end;
    [Test] procedure p_3_er_CR() begin P(3,'er','CR','V #FHCD1/D1 r200 r300 r200 r100 r200 r200 c200 #AC=200.1.1 #C'); end;
    [Test] procedure p_3_er_CF() begin P(3,'er','CF','V #FHCD1/D1 r200 r300 r200 r100 r200 r200 c200 #Aret=Yes C=200.1.1 #C'); end;
    [Test] procedure p_3_er_BR() begin P(3,'er','BR','V #FHCD1/D1 r200 r300 r200 r100 r200 r200 c200 #AB=200.1 #C'); end;
    [Test] procedure p_3_er_BF() begin P(3,'er','BF','V #FHCD1/D1 r200 r300 r200 r100 r200 r200 c200 #Aret=Yes B=200.1 #C'); end;
    [Test] procedure p_3_er_LR() begin P(3,'er','LR','V #FL=200 S HCD1/D1 r200 r300 r200 r100 r200 r200 c200 #AC=200.1.1 B=200.1 L=200 |e=boom|K=D1/D1'); end;
    [Test] procedure p_3_er_LF() begin P(3,'er','LF','V #Fr100 r100 c100 HCD1/D1 r100 r200 r300 r100 r100 c100 br100.2 br100.1 br100.2 br100.2 bc100.2 cr100.2.2 cr100.2.1 cr100.2.2 cr100.2.2 cc100.2.2 ret=Yes L=100 S C=100.2.2 B=100.2 L=100 |e=boom|K=D1/D1'); end;
    [Test] procedure p_3_ok_CR() begin P(3,'ok','CR','V HMD1 A HCD1/D2 r210 r220 r230 r210 r210 c210 #BZ C=210.1.1 S C=210.1.1 B=210.1 L=210 |e=|K=D2/D2'); end;
    [Test] procedure p_3_ok_CF() begin P(3,'ok','CF','V HMD1 A HCD1/D2 r210 r220 r230 r210 r210 c210 #BZ ret=Yes C=210.1.1 S C=210.1.1 B=210.1 L=210 |e=|K=D2/D2'); end;
    [Test] procedure p_3_ok_BR() begin P(3,'ok','BR','V HMD1 A HCD1/D2 r210 r220 r230 r210 r210 c210 #BZ B=210.1 S C=210.1.1 B=210.1 L=210 |e=|K=D2/D2'); end;
    [Test] procedure p_3_ok_BF() begin P(3,'ok','BF','V HMD1 A HCD1/D2 r210 r220 r230 r210 r210 c210 #BZ ret=Yes B=210.1 S C=210.1.1 B=210.1 L=210 |e=|K=D2/D2'); end;
    [Test] procedure p_3_ok_LR() begin P(3,'ok','LR','V HMD1 A HCD1/D2 r210 r220 r230 r210 r210 c210 #BZ L=210 S C=210.1.1 B=210.1 L=210 |e=|K=D2/D2'); end;
    [Test] procedure p_3_ok_LF() begin P(3,'ok','LF','V HMD1 A HCD1/D2 r210 r220 r230 r210 r210 c210 #BZ ret=Yes L=210 S C=210.1.1 B=210.1 L=210 |e=|K=D2/D2'); end;
    [Test] procedure p_0_cm_CR() begin P(0,'cm','CR','V #FHCD1/D2 #BC=210.1.1 #D'); end;
    [Test] procedure p_0_cm_CF() begin P(0,'cm','CF','V #FHCD1/D2 #Bret=Yes C=210.1.1 #D'); end;
    [Test] procedure p_0_cm_BR() begin P(0,'cm','BR','V #FHCD1/D2 #BB=210.1 #D'); end;
    [Test] procedure p_0_cm_BF() begin P(0,'cm','BF','V #FHCD1/D2 #Bret=Yes B=210.1 #D'); end;
    [Test] procedure p_0_cm_LR() begin P(0,'cm','LR','V #FL=200 S HCD1/D2 #BC=210.1.1 B=210.1 L=210 |e=boom|K=D2/D2'); end;
    [Test] procedure p_0_cm_LF() begin P(0,'cm','LF','V #FHCD1/D2 #Bret=Yes L=210 #D'); end;
    [Test] procedure p_3_cm_CR() begin P(3,'cm','CR','V #FHCD1/D2 r210 r220 r230 r210 r210 c210 #BC=210.1.1 #D'); end;
    [Test] procedure p_3_cm_CF() begin P(3,'cm','CF','V #FHCD1/D2 r210 r220 r230 r210 r210 c210 #Bret=Yes C=210.1.1 #D'); end;
    [Test] procedure p_3_cm_BR() begin P(3,'cm','BR','V #FHCD1/D2 r210 r220 r230 r210 r210 c210 #BB=210.1 #D'); end;
    [Test] procedure p_3_cm_BF() begin P(3,'cm','BF','V #FHCD1/D2 r210 r220 r230 r210 r210 c210 #Bret=Yes B=210.1 #D'); end;
    [Test] procedure p_3_cm_LR() begin P(3,'cm','LR','V #FL=200 S HCD1/D2 r210 r220 r230 r210 r210 c210 #BC=210.1.1 B=210.1 L=210 |e=boom|K=D2/D2'); end;
    [Test] procedure p_3_cm_LF() begin P(3,'cm','LF','V #Fr100 r100 c100 HCD1/D2 r210 r220 r230 r210 r210 c210 #Bret=Yes L=210 #D'); end;
    [Test] procedure B0_t_NoB_q() begin T(3,'NoB','q','V HMD1 F Z =250#7'); end;
    [Test] procedure B0_t_NoB_x() begin T(3,'NoB','x','V HMD1 F Z =200 ret=Yes =300 |e=x|K=D1/D1|db=|all=100;200;300;0;'); end;
    [Test] procedure B0_t_NoB_n() begin T(3,'NoB','','V HMD1 F Z =250#7'); end;
    [Test] procedure B0_t_NoA_q() begin T(3,'NoA','q','V HMD1 G Z =250#7'); end;
    [Test] procedure B0_t_NoA_x() begin T(3,'NoA','x','V HMD1 G Z =200 ret=Yes =300 |e=x|K=D1/D1|db=|all=100;200;300;0;'); end;
    [Test] procedure B0_t_NoA_n() begin T(3,'NoA','','V HMD1 G Z =250#7'); end;
    [Test] procedure B0_t_ActQ_q() begin T(3,'ActQ','q','V #F=250#7'); end;
    [Test] procedure B1_t_NoB_q() begin T(4,'NoB','q','V HMD1 F c250 Z =250 c350#7'); end;
    [Test] procedure B1_t_NoB_x() begin T(4,'NoB','x','V HMD1 F Z =200 c300 c300 ret=Yes =300 |e=x|K=D1/D1|db=|all=100;200;300;0;'); end;
    [Test] procedure B1_t_NoB_n() begin T(4,'NoB','','V HMD1 F c250 Z =250 c350#7'); end;
    [Test] procedure B1_t_NoA_q() begin T(4,'NoA','q','V HMD1 G c250 Z =250 c350#7'); end;
    [Test] procedure B1_t_NoA_x() begin T(4,'NoA','x','V HMD1 G Z =200 c300 c300 ret=Yes =300 |e=x|K=D1/D1|db=|all=100;200;300;0;'); end;
    [Test] procedure B1_t_NoA_n() begin T(4,'NoA','','V HMD1 G c250 Z =250 c350#7'); end;
    [Test] procedure B1_t_ActQ_q() begin T(4,'ActQ','q','V HMD1 A c250 Z =250 c350#7'); end;
    [Test] procedure B2_t_NoB_q() begin T(5,'NoB','q','V HMD1 r200 F r250 r350 r250 r150 Z =250#7'); end;
    [Test] procedure B2_t_NoB_x() begin T(5,'NoB','x','V HMD1 r200 F Z =200 r300 r300 r200 r100 ret=Yes =300 |e=x|K=D1/D1|db=|all=100;200;300;0;'); end;
    [Test] procedure B2_t_NoB_n() begin T(5,'NoB','','V HMD1 r200 F r250 r350 r250 r150 Z =250#7'); end;
    [Test] procedure B2_t_NoA_q() begin T(5,'NoA','q','V HMD1 r200 G r250 r350 r250 r150 Z =250#7'); end;
    [Test] procedure B2_t_NoA_x() begin T(5,'NoA','x','V HMD1 r200 G Z =200 r300 r300 r200 r100 ret=Yes =300 |e=x|K=D1/D1|db=|all=100;200;300;0;'); end;
    [Test] procedure B2_t_NoA_n() begin T(5,'NoA','','V HMD1 r200 G r250 r350 r250 r150 Z =250#7'); end;
    [Test] procedure B2_t_ActQ_q() begin T(5,'ActQ','q','V HMD1 r200 A r250 r350 r250 r150 Z =250#7'); end;
}
