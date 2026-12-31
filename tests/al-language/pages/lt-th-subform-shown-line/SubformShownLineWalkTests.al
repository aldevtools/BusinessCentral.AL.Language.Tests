// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpart/testpart-data-type
// Scope: in-scope
// Fixtures used: SubformShownLineWalkFixture.al (LT SL Wlk *, 81430-81437)
// Probe for al-runner pull request 12651: the line a linked ListPart shows, and the triggers that run, under a filter set
// on the part by the test, after an action without OnAction, after host moves, with many lines, and with a Provider part.
// Trace: R/C host OnAfterGetRecord/OnAfterGetCurrRecord (+ header), M host OnModifyRecord, r/c part, p/q Provider part
//   (+ line), A/E action start and end, |n| shown line between two moves. Consecutive rows of one trigger are one range.
//   "=>" is the shown line at the end of a step.
// Measured on BC 28.5 with objects of the same shape in a standalone app.
// Held constant: Document page; OpenEdit; line key "Line No."; ascending table key; link by field(); actions run from the
//   host page.
// Not measured: a filter with OnFindRecord, views or a temporary host; a descending table key; a filter removed on a part
//   with OnAfterGetRecord alone.

codeunit 81431 "LT SL Walk Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT SL Wlk Log";

    // A filter on the part, then an action that changes, deletes or moves the held line out of the filter.

    [Test]
    procedure kOne_pre_mod()
    begin
        Assert.AreEqual('held 30 RD1 A E RD1 RD1 CD1 r30 r30 c30 => 30 A M', Filtered('kOne', 'mod'), 'single key value, held line changed');
    end;

    [Test]
    procedure kOne_pre_del()
    begin
        Assert.AreEqual('held 30 RD1 A E RD1 c30 RD1 CD1 c30 c30 c30 => 30  ', Filtered('kOne', 'del'), 'single key value, held line deleted');
    end;

    [Test]
    procedure fOne_pre_out()
    begin
        Assert.AreEqual('held 30 RD1 A E RD1 RD1 CD1 r50 r10 r50 r50 c50 => 50 A ', Filtered('fOne', 'out'), 'other field value, held line moved out');
    end;

    [Test]
    procedure fSin_pre_out()
    begin
        Assert.AreEqual('held 30 RD1 A E RD1 RD1 CD1 c0 c0 c0 => 0  ', Filtered('fSin', 'out'), 'filter with one line, held line moved out');
    end;

    [Test]
    procedure kRng_pre_mod()
    begin
        Assert.AreEqual('held 30 RD1 A E RD1 RD1 CD1 r30..40 r30..20 r30 r30 c30 => 30 A M', Filtered('kRng', 'mod'), 'key range, held line changed');
    end;

    [Test]
    procedure kRng_pre_del()
    begin
        Assert.AreEqual('held 30 RD1 A E RD1 r20 r20 c20 RD1 CD1 r20 r40 r20 r20 c20 => 20 B ', Filtered('kRng', 'del'), 'key range, held line deleted');
    end;

    [Test]
    procedure fRng_pre_out()
    begin
        Assert.AreEqual('held 30 RD1 A E RD1 RD1 CD1 r40 r20 r40 r40 c40 => 40 B ', Filtered('fRng', 'out'), 'other field range, held line moved out');
    end;

    [Test]
    procedure kLst_pre_del()
    begin
        Assert.AreEqual('held 30 RD1 A E RD1 r10 r10 c10 RD1 CD1 r10 r50 r10 r10 c10 => 10 A ', Filtered('kLst', 'del'), 'key list, held line deleted');
    end;

    [Test]
    procedure fLst_pre_out()
    begin
        Assert.AreEqual('held 30 RD1 A E RD1 RD1 CD1 r50 r10 r50 r50 c50 => 50 A ', Filtered('fLst', 'out'), 'other field list, held line moved out');
    end;

    // An action without OnAction whose page extension calls CurrPage.Update, against an action with OnAction.

    [Test]
    procedure Rows_CtlF_del()
    begin
        Assert.AreEqual('r20 RD1 A E RD1 RD1 CD1 r10 r10 r30 r10 => 10 ', OnHostWithRowTriggers(false, false, 'del'), 'OnAction, host row triggers, delete');
    end;

    [Test]
    procedure Rows_NBF_del()
    begin
        Assert.AreEqual('r20 RD1 A E RD1 RD1 CD1 r10 r10 r30 r10 => 10 ', OnHostWithRowTriggers(true, false, 'del'), 'no OnAction, host row triggers, delete');
    end;

    [Test]
    procedure NoRows_CtlF_del()
    begin
        Assert.AreEqual('r20 A E r10 r10 r30 r10 => 10 ', OnHostWithoutRowTriggers(false, false, 'del'), 'OnAction, no host row triggers, delete');
    end;

    [Test]
    procedure NoRows_NBF_del()
    begin
        Assert.AreEqual('r20 A E r10 r10 r30 r10 => 10 ', OnHostWithoutRowTriggers(true, false, 'del'), 'no OnAction, no host row triggers, delete');
    end;

    // A dirty host before the action.

    [Test]
    procedure Rows_CtlF_dirty()
    begin
        Assert.AreEqual('MD1 r20 RD1 A E RD1 RD1 CD1 r20..30 r20..10 => 20 ', OnHostWithRowTriggers(false, true, 'none'), 'OnAction, host row triggers, dirty host');
    end;

    [Test]
    procedure Rows_NBF_dirty()
    begin
        Assert.AreEqual('MD1 r20 RD1 A E RD1 RD1 CD1 r20..30 r20..10 => 20 ', OnHostWithRowTriggers(true, true, 'none'), 'no OnAction, host row triggers, dirty host');
    end;

    [Test]
    procedure NoRows_NBF_dirty()
    begin
        Assert.AreEqual('r20 A E r20..30 r20..10 => 20 ', OnHostWithoutRowTriggers(true, true, 'none'), 'no OnAction, no host row triggers, dirty host');
    end;

    // Host GoToKey to D2 and back: it walks the records from the first one.

    [Test]
    procedure No_goto()
    begin
        Assert.AreEqual(
            'held 30 RD0 CD0 r31..11 r31 r31 c31 RD1 CD1 r40..60 r40..10 r40 r40 c40 RD2 CD2 r45..55 r45..15 r45 r45 c45 |45| ' +
            'RD0 CD0 r31..11 r31 r31 c31 RD1 CD1 r40..60 r40..10 r40 r40 c40 => 40',
            HostGoTo(true), 'D0 before D1');
    end;

    [Test]
    procedure No_goto_noD0()
    begin
        Assert.AreEqual('held 30 RD1 CD1 RD2 CD2 r35..55 r35..15 r35 r35 c35 |35| RD1 CD1 r40..60 r40..10 r40 r40 c40 => 40', HostGoTo(false), 'D1 is the first record');
    end;

    [Test]
    procedure Agr_Rng_goto_noD0()
    begin
        Assert.AreEqual('held 30 RD1 CD1 RD2 CD2 r45..25 |45| RD1 CD1 r30..40 r30..20 => 30', HostGoToAgrRange(), 'OnAfterGetRecord alone, range filter, D1 is the first record');
    end;

    // Many lines: NN lines above the held line, MM below. An action, D2, back, an action.

    [Test]
    procedure L_a45_b04()
    begin
        Assert.AreEqual(
            'ACT RD1 A E RD1 RD1 CD1 r460..500 r460..260 r460 r260..10 r460 r460 c460 => 460 | AWAY RD1 CD1 RD2 CD2 r465 r465 c465 => 465 | ' +
            'BACK RD1 CD1 r470..500 r470..270 r470 r270..70 r470 r470 c470 => 470 | ' +
            'ACT2 RD1 A E RD1 RD1 CD1 r470..500 r470..270 r470 r270..70 r470 r70..10 r470 r470 c470 => 470',
            ManyLines(45, 4), '45 lines above, 4 below');
    end;

    [Test]
    procedure L_a70_b04()
    begin
        Assert.AreEqual(
            'ACT RD1 A E RD1 RD1 CD1 r710..750 r710..510 r710 r510..110 r710 r710 c710 => 710 | AWAY RD1 CD1 RD2 CD2 r715 r715 c715 => 715 | ' +
            'BACK RD1 CD1 r720..750 r720..520 r720 r520..320 r720 r720 c720 => 720 | ' +
            'ACT2 RD1 A E RD1 RD1 CD1 r720..750 r720..520 r720 r520..320 r720 r320..120 r720 r720 c720 => 720',
            ManyLines(70, 4), '70 lines above, 4 below');
    end;

    [Test]
    procedure L_a70_b10()
    begin
        Assert.AreEqual(
            'ACT RD1 A E RD1 RD1 CD1 r710..810 r710..510 r710 r710 c710 => 710 | AWAY RD1 CD1 RD2 CD2 r715 r715 c715 => 715 | ' +
            'BACK RD1 CD1 r720..810 r720..520 r720 r720 c720 => 720 | ' +
            'ACT2 RD1 A E RD1 RD1 CD1 r720..810 r720..520 r720 r520..120 r720 r720 c720 => 720',
            ManyLines(70, 10), '70 lines above, 10 below');
    end;

    // A part linked by Provider to the subform.

    [Test]
    procedure P_asc_2()
    begin
        Assert.AreEqual(
            'MOVE r20 r20 c20 p21 p22 p21 p21 q21 => 20/21 | ACT RD1 A E RD1 RD1 CD1 r20..30 r20..10 r20 r20 c20 p21 p22 p21 p21 q21 => 20/21',
            ProviderAscending(false), 'ascending, test did not move in the Provider part');
    end;

    [Test]
    procedure P_asc_2_second()
    begin
        Assert.AreEqual(
            'MOVE r20 r20 c20 p21 p22 p21 p21 q21 => 20/21 | SUB p22 p22 q22 => 22 | ' +
            'ACT RD1 A E RD1 RD1 CD1 r20..30 r20..10 r20 r20 c20 p22 p21 p22 p22 q22 => 20/22',
            ProviderAscending(true), 'ascending, test stood on the second sub row');
    end;

    [Test]
    procedure P_desc_2_second()
    begin
        Assert.AreEqual(
            'MOVE r20 r20 c20 p21 p22 p21 p21 q21 => 20/21 | SUB p22 p22 q22 p21 p21 q21 => 21 | ' +
            'ACT RD1 A E RD1 RD1 CD1 r20..30 r20..10 r20 r20 c20 p21 p22 p21 p21 q21 => 20/21',
            ProviderDescending(), 'descending view, test stood on the second sub row');
    end;

    // Kind: the filtered field (k = line key, f = another field) and its shape.
    local procedure Filtered(Kind: Text; Op: Text): Text
    var
        Host: TestPage "LT SL Wlk H";
        Held: Integer;
        Out: Text;
    begin
        MakeData(6, 5);
        Host.OpenEdit();
        Host.GoToKey('D1');
        case Kind of
            'kOne':
                Host.Lines.Filter.SetFilter("Line No.", '30');
            'kRng':
                Host.Lines.Filter.SetFilter("Line No.", '20..45');
            'kLst':
                Host.Lines.Filter.SetFilter("Line No.", '10|30|50|15|35');
            'fOne':
                Host.Lines.Filter.SetFilter(Tag, 'A');
            'fSin':
                Host.Lines.Filter.SetFilter(Qty, '30');
            'fRng':
                Host.Lines.Filter.SetFilter(Qty, '20..45');
            'fLst':
                Host.Lines.Filter.SetFilter(Qty, '10|30|50|15|35');
        end;
        Host.Lines.GoToKey(30);
        Out := 'held ' + Host.Lines."Line No.".Value;
        if Evaluate(Held, Host.Lines."Line No.".Value) then;
        Log.Reset();
        if Op = 'out' then begin
            if Kind = 'fOne' then
                Log.SetEffect('outT', Held)
            else
                Log.SetEffect('outQ', Held);
        end else
            Log.SetEffect(Op, Held);
        Host.Act.Invoke();
        exit(Out + ' ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value + ' ' + Host.Lines.Tag.Value + ' ' + Host.Lines.Descr.Value);
    end;

    local procedure OnHostWithRowTriggers(NoOnAction: Boolean; Dirty: Boolean; Effect: Text): Text
    var
        Host: TestPage "LT SL Wlk HA";
    begin
        MakeData(3, 3);
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(20);
        if Dirty then
            Host.Descr.SetValue('x');
        Log.Reset();
        Log.SetEffect(Effect, 20);
        if NoOnAction then
            Host.NBF.Invoke()
        else
            Host.CtlF.Invoke();
        exit(Log.Get() + ' => ' + Host.Lines."Line No.".Value + ' ' + Host.Lines.Descr.Value);
    end;

    local procedure OnHostWithoutRowTriggers(NoOnAction: Boolean; Dirty: Boolean; Effect: Text): Text
    var
        Host: TestPage "LT SL Wlk H0";
    begin
        MakeData(3, 3);
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(20);
        if Dirty then
            Host.Descr.SetValue('x');
        Log.Reset();
        Log.SetEffect(Effect, 20);
        if NoOnAction then
            Host.NBF.Invoke()
        else
            Host.CtlF.Invoke();
        exit(Log.Get() + ' => ' + Host.Lines."Line No.".Value + ' ' + Host.Lines.Descr.Value);
    end;

    local procedure HostGoTo(WithD0: Boolean): Text
    var
        Host: TestPage "LT SL Wlk H";
        Out: Text;
    begin
        MakeData(6, 5);
        if not WithD0 then
            DeleteD0();
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(30);
        Out := 'held ' + Host.Lines."Line No.".Value;
        Log.Reset();
        Host.GoToKey('D2');
        Log.Add('|' + Host.Lines."Line No.".Value + '|');
        Host.GoToKey('D1');
        exit(Out + ' ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value);
    end;

    local procedure HostGoToAgrRange(): Text
    var
        Host: TestPage "LT SL Wlk HA";
        Out: Text;
    begin
        MakeData(6, 5);
        DeleteD0();
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.Filter.SetFilter(Qty, '20..45');
        Host.Lines.GoToKey(30);
        Out := 'held ' + Host.Lines."Line No.".Value;
        Log.Reset();
        Host.GoToKey('D2');
        Log.Add('|' + Host.Lines."Line No.".Value + '|');
        Host.GoToKey('D1');
        exit(Out + ' ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value);
    end;

    local procedure ManyLines(Above: Integer; Below: Integer): Text
    var
        Host: TestPage "LT SL Wlk H";
        Held: Integer;
        Out: Text;
    begin
        MakeDocs();
        Held := (Above + 1) * 10;
        MakeLines('D1', 10, Above + 1 + Below);
        // D2 line numbers end in 5.
        MakeLines('D2', Held + 5, 1);
        Host.OpenEdit();
        Host.GoToKey('D1');
        Host.Lines.GoToKey(Held);
        Log.Reset();
        Host.Act.Invoke();
        Out := 'ACT ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value;
        Log.Reset();
        Host.GoToKey('D2');
        Out += ' | AWAY ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value;
        Log.Reset();
        Host.GoToKey('D1');
        Out += ' | BACK ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value;
        Log.Reset();
        Host.Act.Invoke();
        Out += ' | ACT2 ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value;
        exit(Out);
    end;

    local procedure ProviderAscending(SubSecond: Boolean): Text
    var
        Host: TestPage "LT SL Wlk HP";
        Out: Text;
    begin
        MakeSubData();
        Host.OpenEdit();
        Host.GoToKey('D1');
        Log.Reset();
        Host.Lines.GoToKey(20);
        Out := 'MOVE ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value + '/' + Host.Subs."No.".Value;
        if SubSecond then begin
            Log.Reset();
            Host.Subs.GoToKey(20, 22);
            Out += ' | SUB ' + Log.Get() + ' => ' + Host.Subs."No.".Value;
        end;
        Log.Reset();
        Host.Act.Invoke();
        exit(Out + ' | ACT ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value + '/' + Host.Subs."No.".Value);
    end;

    local procedure ProviderDescending(): Text
    var
        Host: TestPage "LT SL Wlk HPD";
        Out: Text;
    begin
        MakeSubData();
        Host.OpenEdit();
        Host.GoToKey('D1');
        Log.Reset();
        Host.Lines.GoToKey(20);
        Out := 'MOVE ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value + '/' + Host.Subs."No.".Value;
        Log.Reset();
        Host.Subs.GoToKey(20, 21);
        Out += ' | SUB ' + Log.Get() + ' => ' + Host.Subs."No.".Value;
        Log.Reset();
        Host.Act.Invoke();
        exit(Out + ' | ACT ' + Log.Get() + ' => ' + Host.Lines."Line No.".Value + '/' + Host.Subs."No.".Value);
    end;

    // D0 has lines 11, 21, 31; D1 has 10..N1*10; D2 has 15, 25, .. Tag A is on the 1st, 3rd, 5th line.
    local procedure MakeData(N1: Integer; N2: Integer)
    begin
        ClearData();
        MakeDoc('D0');
        MakeDoc('D1');
        MakeDoc('D2');
        MakeLines('D0', 11, 3);
        MakeLines('D1', 10, N1);
        MakeLines('D2', 15, N2);
        Log.SetEffect('', 0);
        Log.Reset();
    end;

    local procedure MakeDocs()
    begin
        ClearData();
        MakeDoc('D1');
        MakeDoc('D2');
        Log.SetEffect('', 0);
        Log.Reset();
    end;

    local procedure MakeSubData()
    var
        Sub: Record "LT SL Wlk Sub";
        LineIndex: Integer;
        SubIndex: Integer;
    begin
        MakeDocs();
        MakeLines('D1', 10, 3);
        MakeLines('D2', 15, 3);
        for LineIndex := 1 to 3 do
            for SubIndex := 1 to 2 do begin
                Sub."Line No." := LineIndex * 10;
                Sub."No." := LineIndex * 10 + SubIndex;
                Sub.Insert();
            end;
    end;

    local procedure ClearData()
    var
        Doc: Record "LT SL Wlk Doc";
        Line: Record "LT SL Wlk Line";
        Sub: Record "LT SL Wlk Sub";
    begin
        Doc.DeleteAll();
        Line.DeleteAll();
        Sub.DeleteAll();
    end;

    local procedure MakeDoc(No: Code[10])
    var
        Doc: Record "LT SL Wlk Doc";
    begin
        Doc."No." := No;
        Doc.Insert();
    end;

    local procedure MakeLines(DocNo: Code[10]; First: Integer; N: Integer)
    var
        Line: Record "LT SL Wlk Line";
        i: Integer;
    begin
        for i := 0 to N - 1 do begin
            Line.Init();
            Line."Line No." := First + i * 10;
            Line."Doc No." := DocNo;
            Line.Qty := Line."Line No.";
            if i mod 2 = 0 then
                Line.Tag := 'A'
            else
                Line.Tag := 'B';
            Line.Insert();
        end;
    end;

    local procedure DeleteD0()
    var
        Doc: Record "LT SL Wlk Doc";
        Line: Record "LT SL Wlk Line";
    begin
        Line.SetRange("Doc No.", 'D0');
        Line.DeleteAll();
        Doc.Get('D0');
        Doc.Delete();
    end;
}
