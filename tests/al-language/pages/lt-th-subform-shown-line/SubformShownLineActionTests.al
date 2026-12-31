// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpart/testpart-data-type
// Scope: in-scope
// Fixtures used: SubformShownLineActionFixture.al (LT SL AO *, 85485-85498)
// Probe for al-runner pull request 12651: what a linked ListPart reads and shows after a host action that succeeds, ends with
//   Error('') or fails, when the action saves a dirty header first.
// Trace: V end of the test's SetValue, M host OnModifyRecord, A/E action start and end, A2 a second action, Z the action
//   returned to the test, S end of the next step, r/c part OnAfterGetRecord/OnAfterGetCurrRecord, p/q the same of the
//   Provider part (+ line). e = the error text (NOERR: the action did not fail). cur = the part's line (line/Provider line)
//   after the action, then after the next step. K = "Link Code" on the page / in the database. all = the part's lines.
// Measured on BC 28.5 with objects of the same shape in a standalone app. Test names are the names of the measured cells:
//   <host>_<edit>_<outcome>_<before>_<lines>_<line>_<next step>; see LT SL AO Cfg for the values.
// Held constant: Document page; OpenEdit; header D1 with lines 10, 20, 30; three lines 15, 25, 35 under the new link;
//   ascending line key; actions run from the host page.
// Not measured: a link changed by a table subscriber; an error in OnBeforeAction or OnAfterAction; the step after a failing
//   action that committed; a long, grown, descending or filtered view; a raising trigger on the OnAfterGetRecord part or on the
//   Provider part; the part's lines after a failing action that committed, on the OnAfterGetRecord part.

codeunit 85489 "LT SL Action Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT SL AO Log";

    // The save runs first. A part with OnAfterGetRecord alone reads its shown row by the old link before OnAction, not when
    // that row is the first line. A part with both row triggers does not.

    [Test]
    procedure BA_m_er_x_3_2_w()
    begin
        Assert.AreEqual('V MD1 r20 A E Z S | e=boom cur=20,20 K=D1/D1 all=10;20;30;0;', BA('m', 'er', 'x', 2), 'failing action, part on line 2');
    end;

    [Test]
    procedure BA_m_er_x_3_1_w()
    begin
        Assert.AreEqual('V MD1 A E Z S | e=boom cur=10,10 K=D1/D1 all=10;20;30;0;', BA('m', 'er', 'x', 1), 'failing action, part on line 1');
    end;

    [Test]
    procedure BB_m_ok_x_3_2_w()
    begin
        Assert.AreEqual('V MD1 A E r25 r35 r25 r15 r25 r25 c25 Z S | e= cur=25,25 K=D2/D2 all=15;25;35;0;', BB('m', 'ok', 'x', 'w'), 'action succeeds');
    end;

    // Success and Error(''): the part loads once by the saved link, after OnAction and inside the action.

    [Test]
    procedure BB_m_ee_x_3_2_w()
    begin
        Assert.AreEqual('V MD1 A E r25 r35 r25 r15 r25 r25 c25 Z S | e= cur=25,25 K=D2/D2 all=15;25;35;0;', BB('m', 'ee', 'x', 'w'), 'action ends with Error('''')');
    end;

    [Test]
    procedure BB_m_uk_x_3_2_w()
    begin
        Assert.AreEqual('V MD1 A E r25 r35 r25 r15 r25 r25 c25 Z S | e= cur=25,25 K=D2/D2 all=15;25;35;0;', BB('m', 'uk', 'x', 'w'), 'CurrPage.Update(true), then success');
    end;

    [Test]
    procedure PA_m_ok_x_3_2_w()
    begin
        Assert.AreEqual('V MD1 r20 A E r25 r35 r25 r15 p25.1 p25.1 q25.1 Z S | e= cur=25/25,25/25 K=D2/D2 all=15;25;35;0;', PA('ok'), 'the Provider part loads after its source');
    end;

    // An error: no part trigger runs, the part keeps its row, and the save rolls back unless the action committed.

    [Test]
    procedure BB_m_rt_x_3_2_w()
    begin
        Assert.AreEqual('V MD1 A E Z S | e=The LT SL AO Line does not exist. Identification fields and values: Line No.=''999999'' cur=20,20 K=D1/D1 all=10;20;30;0;', BB('m', 'rt', 'x', 'w'), 'runtime error');
    end;

    [Test]
    procedure BA_m_er_cx_3_2_w()
    var
        Lines: Text;
    begin
        // The part's lines are read but not asserted: see "Not measured".
        Assert.AreEqual('V MD1 r20 A E Z S | e=boom cur=20,20 K=D2/D2', RunBA('m', 'er', 'cx', 2, Lines), 'Commit, then an error');
    end;

    // The part loads at the next step.

    [Test]
    procedure BB_m_er_x_3_2_a()
    begin
        Assert.AreEqual('V MD1 A E Z r20 r30 r20 r10 r20 r20 c20 A2 r20 r30 r20 r10 r20 r20 c20 S | e=boom cur=20,20 K=D1/D1 all=10;20;30;0;', BB('m', 'er', 'x', 'a'), 'a second action');
    end;

    [Test]
    procedure BB_m_er_x_3_2_n()
    begin
        Assert.AreEqual('V MD1 A E Z r27 r17 r27 r27 c27 S | e=boom cur=20,27 K=D3/D1 all=17;27;0;', BB('m', 'er', 'x', 'n'), 'Next on the host loads the lines of the next header only');
    end;

    [Test]
    procedure PA_m_er_x_3_2_w()
    begin
        Assert.AreEqual('V MD1 r20 A E Z r20 r30 r20 r10 p20.1 p20.1 q20.1 S | e=boom cur=20/20,20/20 K=D1/D1 all=10;20;30;0;', PA('er'), 'reading the Provider part');
    end;

    // `if Codeunit.Run` in the action after the save, without a Commit.

    [Test]
    procedure BB_m_run_x_3_2_w()
    var
        Host: TestPage "LT SL AO BB";
    begin
        Start(Host, 'm', 'run', 'x');
        asserterror Host.Act.Invoke();
        Assert.ExpectedError('An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
    end;

    // A part trigger that raises in the load after the action: the page closes. A failing action has no such load.

    [Test]
    procedure BB_m_ok_r_3_2_w()
    var
        Host: TestPage "LT SL AO BB";
    begin
        Start(Host, 'm', 'ok', 'r');
        asserterror begin
            Host.Act.Invoke();
            Error('NOERR');
        end;
        asserterror Log.Add(Host.Lines."Line No.".Value);
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    procedure BB_m_ee_r_3_2_w()
    var
        Host: TestPage "LT SL AO BB";
    begin
        Start(Host, 'm', 'ee', 'r');
        asserterror begin
            Host.Act.Invoke();
            Error('NOERR');
        end;
        asserterror Log.Add(Host.Lines."Line No.".Value);
        Assert.ExpectedError('The TestPage is not open.');
    end;

    // The test edits the link field itself: the part relinks at SetValue, and the action rules apply to that row.

    [Test]
    procedure BA_l_ok_x_3_2_w()
    begin
        Assert.AreEqual('r15 r25 r35 r15 V MD1 A E r15 r25 r35 r15 Z S | e= cur=15,15 K=D2/D2 all=15;25;35;0;', BA('l', 'ok', 'x', 2), 'OnAfterGetRecord part');
    end;

    [Test]
    procedure BB_l_ok_x_3_2_w()
    begin
        Assert.AreEqual('r25 r35 r25 r15 r25 r25 c25 V MD1 A E r25 r35 r25 r15 r25 r25 c25 Z S | e= cur=25,25 K=D2/D2 all=15;25;35;0;', BB('l', 'ok', 'x', 'w'), 'part with both row triggers');
    end;

    local procedure Start(var Host: TestPage "LT SL AO BB"; Edit: Text; Outcome: Text; Before: Text)
    var
        Data: Codeunit "LT SL AO Data";
        Cfg: Codeunit "LT SL AO Cfg";
    begin
        Data.Make();
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(20);
        Cfg.Set(Edit, Outcome, Before);
        Log.Reset();
        case Edit of
            'm':
                Host.Descr.SetValue('x');
            'l':
                Host."Link Code".SetValue('D2');
        end;
        Log.Add('V');
    end;

    local procedure BA(Edit: Text; Outcome: Text; Before: Text; Pos: Integer): Text
    var
        Lines: Text;
        Result: Text;
    begin
        Result := RunBA(Edit, Outcome, Before, Pos, Lines);
        exit(Result + ' all=' + Lines);
    end;

    local procedure RunBA(Edit: Text; Outcome: Text; Before: Text; Pos: Integer; var All: Text): Text
    var
        Data: Codeunit "LT SL AO Data";
        Cfg: Codeunit "LT SL AO Cfg";
        Doc: Record "LT SL AO Doc";
        Host: TestPage "LT SL AO BA";
        Trace: Text;
        Err: Text;
        Cur: Text;
    begin
        Data.Make();
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(Pos * 10);
        Cfg.Set(Edit, Outcome, Before);
        Log.Reset();
        case Edit of
            'm':
                Host.Descr.SetValue('x');
            'l':
                Host."Link Code".SetValue('D2');
        end;
        Log.Add('V');
        if Outcome = 'ok' then
            Host.Act.Invoke()
        else begin
            asserterror begin
                Host.Act.Invoke();
                Error('NOERR');
            end;
            Err := GetLastErrorText();
        end;
        Log.Add('Z');
        Cur := Host.Lines."Line No.".Value;
        Log.Add('S');
        Trace := Log.Get();
        Cur += ',' + Host.Lines."Line No.".Value;
        if Host.Lines.First() then
            repeat
                All += Host.Lines."Line No.".Value + Host.Lines.Descr.Value + ';';
            until (not Host.Lines.Next()) or (StrLen(All) > 60);
        Doc.Get('D1');
        exit(StrSubstNo('%1| e=%2 cur=%3 K=%4/%5', Trace, Err, Cur, Host."Link Code".Value, Doc."Link Code"));
    end;

    local procedure BB(Edit: Text; Outcome: Text; Before: Text; Step: Text): Text
    var
        Doc: Record "LT SL AO Doc";
        Host: TestPage "LT SL AO BB";
        Trace: Text;
        Err: Text;
        Cur: Text;
        All: Text;
    begin
        Start(Host, Edit, Outcome, Before);
        if Outcome in ['ok', 'uk', 'ee'] then
            Host.Act.Invoke()
        else begin
            asserterror begin
                Host.Act.Invoke();
                Error('NOERR');
            end;
            Err := GetLastErrorText();
        end;
        Log.Add('Z');
        Cur := Host.Lines."Line No.".Value;
        case Step of
            'a':
                Host.Act2.Invoke();
            'n':
                Host.Next();
        end;
        Log.Add('S');
        Trace := Log.Get();
        Cur += ',' + Host.Lines."Line No.".Value;
        if Host.Lines.First() then
            repeat
                All += Host.Lines."Line No.".Value + Host.Lines.Descr.Value + ';';
            until (not Host.Lines.Next()) or (StrLen(All) > 60);
        Doc.Get('D1');
        exit(StrSubstNo('%1| e=%2 cur=%3 K=%4/%5 all=%6', Trace, Err, Cur, Host."Link Code".Value, Doc."Link Code", All));
    end;

    local procedure PA(Outcome: Text): Text
    var
        Data: Codeunit "LT SL AO Data";
        Cfg: Codeunit "LT SL AO Cfg";
        Doc: Record "LT SL AO Doc";
        Host: TestPage "LT SL AO PA";
        Trace: Text;
        Err: Text;
        Cur: Text;
        All: Text;
    begin
        Data.Make();
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(20);
        Cfg.Set('m', Outcome, 'x');
        Log.Reset();
        Host.Descr.SetValue('x');
        Log.Add('V');
        if Outcome = 'ok' then
            Host.Act.Invoke()
        else begin
            asserterror begin
                Host.Act.Invoke();
                Error('NOERR');
            end;
            Err := GetLastErrorText();
        end;
        Log.Add('Z');
        Cur := Host.Lines."Line No.".Value + '/' + Host.Subs."Line No.".Value;
        Log.Add('S');
        Trace := Log.Get();
        Cur += ',' + Host.Lines."Line No.".Value + '/' + Host.Subs."Line No.".Value;
        if Host.Lines.First() then
            repeat
                All += Host.Lines."Line No.".Value + Host.Lines.Descr.Value + ';';
            until (not Host.Lines.Next()) or (StrLen(All) > 60);
        Doc.Get('D1');
        exit(StrSubstNo('%1| e=%2 cur=%3 K=%4/%5 all=%6', Trace, Err, Cur, Host."Link Code".Value, Doc."Link Code", All));
    end;
}
