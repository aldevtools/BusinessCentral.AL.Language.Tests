// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpart/testpart-data-type
// Scope: in-scope
// Fixtures used: SubformShownLineSavedFixture.al (LT SL R4 *, 81438-81453); line and sub tables of SubformShownLineWalkFixture.al
// Probe for al-runner pull request 12651: the line a linked ListPart shows, and the triggers that run, when an action saves a
//   dirty header, under a filter the part's OnOpenPage sets, with many lines, with a Provider part, and after an action
//   without OnAction.
// Trace: V end of the test's SetValue, M host OnModifyRecord, BM/AM/AMM table modify events, R/C host OnAfterGetRecord/
//   OnAfterGetCurrRecord (+ header), r/c part, p/q Provider part (+ line), A/E action start and end (+ link value), B/b and
//   F/f OnBeforeAction/OnAfterAction of a page extension, !n! shown line between two moves. Consecutive rows of one trigger
//   are one range. "=>" is the shown line at the end of a step, K the header's "Link Code".
// Measured on BC 28.5 with objects of the same shape in a standalone app. Test names are the names of the measured cells.
// Held constant: Document page; OpenEdit; line key "Line No."; ascending table key; actions run from the host page.
// Not measured: a page filter from OnFindRecord or a SubPageView; a dirty header with a long or grown view; a delete or a
//   move out of a page filter; a descending table key; a temporary host.

codeunit 81432 "LT SL Saved Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT SL R4 Log";

    // A dirty header at an action, part on its second line. The save runs first; the part loads by the saved link.

    [Test]
    procedure E_2_mrec()
    begin
        Assert.AreEqual('V MD1 r20 AD2 E r25..35 r25..15 => 25 KD2', DirtyBare('mrec'), 'link changed by OnModifyRecord');
    end;

    [Test]
    procedure E_2_tbl()
    begin
        Assert.AreEqual('V MD1 BM r20 AD2 E r25..35 r25..15 => 25 KD2', DirtyBare('tbl'), 'link changed by OnBeforeModify');
    end;

    [Test]
    procedure E_2_aft()
    begin
        Assert.AreEqual('V MD1 AM r20 AD2 E r20..30 r20..10 => 20 KD1', DirtyBare('aft'), 'link changed in memory by OnAfterModify');
    end;

    [Test]
    procedure E_2_aftmod()
    begin
        Assert.AreEqual('V MD1 AMM r20 AD2 E r25..35 r25..15 => 25 KD2', DirtyBare('aftmod'), 'link changed by a Modify in OnAfterModify');
    end;

    [Test]
    procedure B_2_unrel()
    begin
        Assert.AreEqual('V MD1 AD1 E r20..30 r20..10 r20 r20 c20 => 20 KD1', DirtyBothRowTriggers('unrel'), 'other field edited, part with both row triggers');
    end;

    [Test]
    procedure B_2_link()
    begin
        Assert.AreEqual('r25..35 r25..15 r25 r25 c25 V MD1 AD2 E r25..35 r25..15 r25 r25 c25 => 25 KD2', DirtyBothRowTriggers('link'), 'link field edited by the test');
    end;

    [Test]
    procedure T_2_mrec()
    var
        Host: TestPage "LT SL R4 LT";
    begin
        DirtyData();
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(20);
        Log.SetEdit('mrec');
        Log.Reset();
        Host.Descr.SetValue('x');
        Log.Add('V');
        Host.Act.Invoke();
        Assert.AreEqual(
            'V MD1 r20 RD1 AD2 E RD1 RD1 CD1 r25..35 r25..15 => 25 KD2',
            Log.Get() + ' => ' + Host.Lines."Line No.".Value + ' K' + Host."Link Code".Value, 'host with row triggers, link changed');
    end;

    // A filter the part's OnOpenPage sets, with and without a filter of the test, before an action or a host move.

    [Test]
    procedure B_2XK_n_A()
    var
        Host: TestPage "LT SL R4 FB";
    begin
        FilterData(2, 'X');
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(30);
        Log.Reset();
        Host.Act.Invoke();
        Assert.AreEqual('A E r30..60 r30 r10 r30 r30 c30 => 30', Log.Get() + ' => ' + Host.Lines."Line No.".Value, 'group 2 exclusion, action');
    end;

    [Test]
    procedure B_0RK_x_A()
    var
        Host: TestPage "LT SL R4 FB";
    begin
        FilterData(0, 'R');
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.Filter.SetFilter("Line No.", '<>50');
        Host.Lines.GoToKey(30);
        Log.Reset();
        Host.Act.Invoke();
        Assert.AreEqual('A E r30..40 r60 r30..10 r30 r30 c30 => 30', Log.Get() + ' => ' + Host.Lines."Line No.".Value, 'group 0 range and test filter, action');
    end;

    [Test]
    procedure B_0RK_n_M()
    var
        Host: TestPage "LT SL R4 FB";
        Out: Text;
    begin
        FilterData(0, 'R');
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(30);
        Log.Reset();
        Host.GoToKey('D2');
        Out := Log.Get() + ' !' + Host.Lines."Line No.".Value + '!';
        Log.Reset();
        Host.GoToKey('D1');
        Out += ' ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value;
        Assert.AreEqual('r35..45 r35..25 r35 r35 c35 !35! r40..50 r40..20 r40 r40 c40 => 40', Out, 'host move there and back, field link');
    end;

    [Test]
    procedure D_2RK_x_M()
    var
        Host: TestPage "LT SL R4 FCB";
        Out: Text;
    begin
        FilterData(2, 'R');
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.Filter.SetFilter("Line No.", '<>50');
        Host.Lines.GoToKey(30);
        Log.Reset();
        Host.GoToKey('D2');
        Out := Log.Get() + ' !' + Host.Lines."Line No.".Value + '!';
        Log.Reset();
        Host.GoToKey('D1');
        Out += ' ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value;
        Assert.AreEqual(' !30!  => 30', Out, 'host move there and back, const link');
    end;

    [Test]
    procedure F_0XK_n_M()
    var
        Host: TestPage "LT SL R4 F";
        Out: Text;
    begin
        FilterData(0, 'X');
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(30);
        Log.Reset();
        Host.GoToKey('D2');
        Out := Log.Get() + ' !' + Host.Lines."Line No.".Value + '!';
        Log.Reset();
        Host.GoToKey('D1');
        Out += ' ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value;
        Assert.AreEqual('r15..65 r15 !15! r30..60 r30 r10 => 30', Out, 'host move there and back, OnAfterGetRecord alone');
    end;

    // More lines than one load holds. The action runs twice.

    [Test]
    procedure A_a1_b21()
    var
        Host: TestPage "LT SL R4 L0";
        Out: Text;
    begin
        LongData(1, 21);
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(10000);
        Log.Reset();
        Host.Act.Invoke();
        Out := Log.Get() + ' => ' + Host.Lines."Line No.".Value;
        Log.Reset();
        Host.Act.Invoke();
        Out += ' | ACT2 ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value;
        Assert.AreEqual(
            'r10000 AD1 E r10000..10190 r10000..9990 => 10000 | ACT2 r10000 AD1 E r10000..10190 r10000..9990 => 10000',
            Out, '21 lines from the held line down');
    end;

    [Test]
    procedure A_a45_b2()
    var
        Host: TestPage "LT SL R4 L0";
        Out: Text;
    begin
        LongData(45, 2);
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(10000);
        Log.Reset();
        Host.Act.Invoke();
        Out := Log.Get() + ' => ' + Host.Lines."Line No.".Value;
        Log.Reset();
        Host.Act.Invoke();
        Out += ' | ACT2 ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value;
        Assert.AreEqual(
            'r10000 AD1 E r10000..10010 r10000..9800 r10000 r9800..9600 r10000 r9600..9550 => 10000 | ACT2 r10000 AD1 E r10000..10010 r10000..9800 r10000 r9800..9600 r10000 r9600..9550 => 10000',
            Out, '45 lines above the held line');
    end;

    [Test]
    procedure B_a1_b2_gb43()
    var
        Host: TestPage "LT SL R4 L0B";
        Out: Text;
    begin
        LongData(1, 2);
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(10000);
        Log.SetGrow('B', 43);
        Log.Reset();
        Host.Act.Invoke();
        Out := Log.Get() + ' => ' + Host.Lines."Line No.".Value;
        Log.Reset();
        Host.Act.Invoke();
        Out += ' | ACT2 ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value;
        Assert.AreEqual(
            'AD1 E r10000..10190 r10000..9990 r10000 r10190..10390 r10000 r10000 c10000 => 10000 | ACT2 AD1 E r10000..10190 r10000..9990 r10000 r10190..10390 r10000 r10000 c10000 => 10000',
            Out, 'the action adds 43 lines below the held line');
    end;

    // A second part linked by Provider, on its first line in view. "=>" is source line / sub line.

    [Test]
    procedure B_s2_d1_same()
    var
        Host: TestPage "LT SL R4 PB";
    begin
        ProviderData(0);
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(20);
        Log.Reset();
        Host.Act.Invoke();
        Assert.AreEqual(
            'A E r20..30 r20..10 r20 r20 c20 p21 p22 p23 p21 p21 q21 => 20/21',
            Log.Get() + ' => ' + Host.Lines."Line No.".Value + '/' + Host.Subs."No.".Value, 'same link, source with both row triggers');
    end;

    [Test]
    procedure C_s2_d1_same()
    var
        Host: TestPage "LT SL R4 PAD";
    begin
        ProviderData(0);
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(20);
        Log.Reset();
        Host.Act.Invoke();
        Assert.AreEqual(
            'r20 A E r20..30 r20..10 p21 p22 p23 p21 p21 q21 => 20/21',
            Log.Get() + ' => ' + Host.Lines."Line No.".Value + '/' + Host.Subs."No.".Value, 'same link, descending sub view');
    end;

    [Test]
    procedure A_s2_d1_chg()
    var
        Host: TestPage "LT SL R4 PA";
    begin
        ProviderData(20);
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(20);
        Log.Reset();
        Host.Act.Invoke();
        Assert.AreEqual(
            'r20 A E r20..30 r20..10 p31 p32 p33 p31 p31 q31 => 20/31',
            Log.Get() + ' => ' + Host.Lines."Line No.".Value + '/' + Host.Subs."No.".Value, 'changed link, ascending sub view');
    end;

    [Test]
    procedure C_s1_d1_chg()
    var
        Host: TestPage "LT SL R4 PAD";
    begin
        ProviderData(10);
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(10);
        Log.Reset();
        Host.Act.Invoke();
        Assert.AreEqual(
            'A E r10..30 r10 p31 p32 p33 p31 p31 q31 => 10/31',
            Log.Get() + ' => ' + Host.Lines."Line No.".Value + '/' + Host.Subs."No.".Value, 'changed link, descending sub view');
    end;

    // An action without OnAction whose page extension has OnBeforeAction and/or OnAfterAction and no CurrPage.Update runs.

    [Test]
    procedure A_Ao_n_2()
    var
        Host: TestPage "LT SL R4 L0";
    begin
        ActionData();
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(20);
        Log.Reset();
        Host.Ao.Invoke();
        Assert.AreEqual('r20 F f r20..30 r20..10 => 20', Log.Get() + ' => ' + Host.Lines."Line No.".Value, 'OnAfterAction alone');
    end;

    [Test]
    procedure B_BA_nn_2()
    var
        Host: TestPage "LT SL R4 L0B";
    begin
        ActionData();
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(20);
        Log.Reset();
        Host.BA.Invoke();
        Assert.AreEqual('B b F f r20..30 r20..10 r20 r20 c20 => 20', Log.Get() + ' => ' + Host.Lines."Line No.".Value, 'both extension triggers');
    end;

    [Test]
    procedure T_Bo_n_2()
    var
        Host: TestPage "LT SL R4 LT";
    begin
        ActionData();
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(20);
        Log.Reset();
        Host.Bo.Invoke();
        Assert.AreEqual('r20 RD1 B b RD1 RD1 CD1 r20..30 r20..10 => 20', Log.Get() + ' => ' + Host.Lines."Line No.".Value, 'host with row triggers');
    end;

    [Test]
    procedure A_Bo_n_1()
    var
        Host: TestPage "LT SL R4 L0";
    begin
        ActionData();
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(10);
        Log.Reset();
        Host.Bo.Invoke();
        Assert.AreEqual('B b r10..30 r10 => 10', Log.Get() + ' => ' + Host.Lines."Line No.".Value, 'part on its first line');
    end;

    local procedure ClearData()
    var
        Doc: Record "LT SL R4 Doc";
        Line: Record "LT SL Wlk Line";
        Sub: Record "LT SL Wlk Sub";
    begin
        Log.ResetSettings();
        Doc.DeleteAll();
        Line.DeleteAll();
        Sub.DeleteAll();
    end;

    local procedure AddDoc(No: Code[10]; LinkCode: Code[10])
    var
        Doc: Record "LT SL R4 Doc";
    begin
        Doc."No." := No;
        Doc."Link Code" := LinkCode;
        Doc.Insert();
    end;

    local procedure AddLine(DocNo: Code[10]; LineNo: Integer; Qty: Integer)
    var
        Line: Record "LT SL Wlk Line";
    begin
        Line.Init();
        Line."Doc No." := DocNo;
        Line."Line No." := LineNo;
        Line.Qty := Qty;
        Line.Insert();
    end;

    // D1 has lines 10, 20, 30; D2 has 15, 25, 35.
    local procedure DirtyData()
    var
        i: Integer;
    begin
        ClearData();
        AddDoc('D1', 'D1');
        AddDoc('D2', 'D2');
        for i := 1 to 3 do begin
            AddLine('D1', i * 10, i * 10);
            AddLine('D2', i * 10 + 5, i * 10 + 5);
        end;
        Log.Reset();
    end;

    // D1 has lines 10..60; D2 has 15..65.
    local procedure FilterData(FilterGroup: Integer; Shape: Text)
    var
        i: Integer;
    begin
        ClearData();
        AddDoc('D1', '');
        AddDoc('D2', '');
        for i := 1 to 6 do begin
            AddLine('D1', i * 10, i * 10);
            AddLine('D2', i * 10 + 5, i * 10 + 5);
        end;
        Log.SetFilterSpec(FilterGroup, Shape);
        Log.Reset();
    end;

    // D1 has Above lines before line 10000 and Below lines from it on.
    local procedure LongData(Above: Integer; Below: Integer)
    var
        i: Integer;
    begin
        ClearData();
        AddDoc('D1', 'D1');
        for i := -Above to Below - 1 do
            AddLine('D1', 10000 + i * 10, 0);
        Log.Reset();
    end;

    // D1 has lines 10, 20, 30 with Qty = line; each has sub lines line+1..line+3. The action sets the Qty of ChangedLine to 30.
    local procedure ProviderData(ChangedLine: Integer)
    var
        Sub: Record "LT SL Wlk Sub";
        i: Integer;
        j: Integer;
    begin
        ClearData();
        AddDoc('D1', '');
        for i := 1 to 3 do begin
            AddLine('D1', i * 10, i * 10);
            for j := 1 to 3 do begin
                Sub."Line No." := i * 10;
                Sub."No." := i * 10 + j;
                Sub.Insert();
            end;
        end;
        if ChangedLine <> 0 then
            Log.SetSrc(ChangedLine, 30);
        Log.Reset();
    end;

    local procedure ActionData()
    var
        i: Integer;
    begin
        ClearData();
        AddDoc('D1', 'D1');
        for i := 1 to 3 do
            AddLine('D1', i * 10, 0);
        Log.SetUpd('n', 'n');
        Log.Reset();
    end;

    local procedure DirtyBare(Edit: Text): Text
    var
        Host: TestPage "LT SL R4 L0";
    begin
        DirtyData();
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(20);
        Log.SetEdit(Edit);
        Log.Reset();
        Host.Descr.SetValue('x');
        Log.Add('V');
        Host.Act.Invoke();
        exit(Log.Get() + ' => ' + Host.Lines."Line No.".Value + ' K' + Host."Link Code".Value);
    end;

    local procedure DirtyBothRowTriggers(Edit: Text): Text
    var
        Host: TestPage "LT SL R4 L0B";
    begin
        DirtyData();
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(20);
        Log.SetEdit(Edit);
        Log.Reset();
        if Edit = 'link' then
            Host."Link Code".SetValue('D2')
        else
            Host.Descr.SetValue('x');
        Log.Add('V');
        Host.Act.Invoke();
        exit(Log.Get() + ' => ' + Host.Lines."Line No.".Value + ' K' + Host."Link Code".Value);
    end;
}
