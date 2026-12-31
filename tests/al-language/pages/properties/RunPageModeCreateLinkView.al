// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-runpagemode-property
// Scope: in-scope (Cloud)
// Fixtures used: codeunit 69160 "Probe Observer"
// local object: the hosts and targets under test (their properties and triggers are what the cells measure), the tables they show,
//   the event subscribers and the log codeunit of this test codeunit. They are in RunPageModeCreateLinkViewBase.al and -Targets.al.
// Probe (al-runner 12785): an action with RunPageMode = Create, with RunPageLink plus a RunPageView on a field outside the key, or
//   with RunPageOnRec, onto a Card whose SourceTableView filters one field; then SetValue or Activate, then Close.
//   Host in the cell name: B opened with OpenEdit, V OpenView, F a FlowFilter set in OnOpenPage, R RefreshOnActivate, A all three.
//   Target: LV link and view, LVR the same onto a RefreshOnActivate page, OR RunPageOnRec, ORR the same onto a RefreshOnActivate page.
//   V1 to V7: which validate code the linked field has (own trigger, page extension, event subscribers).
// Log format: <LV> = current filter group 0, the link in group 0, the view of the page in group 2 and the view of the action in
//   group 3; <L> = the same without group 3; <K> = only the view of the page in group 2; FILTER = the error text of the last
//   Replace line of Compact.
// BC versions: 27-29

codeunit 91912 "LT CLV Cell"
{
    var
        Log: Codeunit "LT CLV Log";
        HB: TestPage "LT CLV HBase";
        HR: TestPage "LT CLV HRefresh";
        T0: TestPage "LT CLV T0";
        T0R: TestPage "LT CLV T0R";
        R0: TestPage "LT CLV R0";
        R0R: TestPage "LT CLV R0R";
        V1: TestPage "LT CLV V1";
        V2: TestPage "LT CLV V2";
        V3: TestPage "LT CLV V3";
        V4: TestPage "LT CLV V4";
        V5: TestPage "LT CLV V5";
        V6: TestPage "LT CLV V6";
        V7: TestPage "LT CLV V7";

    // Op: '' none, 'S' SetValue and read, 'A' Activate.
    procedure Run(Host: Text; Target: Text; Op: Text): Text
    var
        Hst: Record "LT CLV Host";
        Doc: Record "LT CLV Doc";
    begin
        Hst.DeleteAll();
        Doc.DeleteAll();
        Hst."No." := 'H1';
        Hst.Name := 'host one';
        Hst.Insert();
        Hst."No." := 'H2';
        Hst.Name := 'host two';
        Hst.Insert();
        Commit();
        Log.Reset(Host in ['F', 'A']);

        if not OpenStep(Host, Target) then
            Log.Add('OPEN ERROR ' + GetLastErrorCode() + ': ' + GetLastErrorText());
        Log.Add('OPENED');
        case Op of
            'A':
                if not ActivateStep(Target) then
                    Log.Add('ACT ERROR ' + GetLastErrorCode() + ': ' + GetLastErrorText());
            'S':
                begin
                    if not SetStep(Target) then
                        Log.Add('SET ERROR ' + GetLastErrorCode() + ': ' + GetLastErrorText());
                    if not ReadStep(Target) then
                        Log.Add('READ ERROR ' + GetLastErrorCode() + ': ' + GetLastErrorText());
                end;
        end;
        Log.Add('CLOSING');
        if not CloseStep(Target) then
            Log.Add('CLOSE ERROR ' + GetLastErrorCode() + ': ' + GetLastErrorText());
        Log.Add('CLOSED');
        if Doc.FindSet() then
            repeat
                Log.Add(StrSubstNo('row [%1,%2,%3,%4,%5]', Doc."Doc Type", Doc."No.", Doc."Sell-to No.", Doc."Ship Code", Doc.Name));
            until Doc.Next() = 0;
        if Hst.FindSet() then
            repeat
                Log.Add(StrSubstNo('host [%1,%2,%3]', Hst.Kind, Hst."No.", Hst.Name));
            until Hst.Next() = 0;
        exit(Log.Get());
    end;

    [TryFunction]
    local procedure OpenStep(Host: Text; Target: Text)
    begin
        case Host of
            'B', 'F':
                HB.OpenEdit();
            'V':
                HB.OpenView();
            'R':
                HR.OpenEdit();
            'A':
                HR.OpenView();
        end;
        Log.Add('HOSTOPEN');
        case Target of
            'LV':
                begin
                    T0.Trap();
                    if Host in ['R', 'A'] then HR.LV.Invoke() else HB.LV.Invoke();
                end;
            'LVR':
                begin
                    T0R.Trap();
                    if Host in ['R', 'A'] then HR.LVR.Invoke() else HB.LVR.Invoke();
                end;
            'OR':
                begin
                    R0.Trap();
                    if Host in ['R', 'A'] then HR.OnR.Invoke() else HB.OnR.Invoke();
                end;
            'ORR':
                begin
                    R0R.Trap();
                    if Host in ['R', 'A'] then HR.OnRR.Invoke() else HB.OnRR.Invoke();
                end;
            'V1':
                begin
                    V1.Trap();
                    HB.V1.Invoke();
                end;
            'V2':
                begin
                    V2.Trap();
                    HB.V2.Invoke();
                end;
            'V3':
                begin
                    V3.Trap();
                    HB.V3.Invoke();
                end;
            'V4':
                begin
                    V4.Trap();
                    HB.V4.Invoke();
                end;
            'V5':
                begin
                    V5.Trap();
                    HB.V5.Invoke();
                end;
            'V6':
                begin
                    V6.Trap();
                    HB.V6.Invoke();
                end;
            'V7':
                begin
                    V7.Trap();
                    HB.V7.Invoke();
                end;
        end;
    end;

    [TryFunction]
    local procedure SetStep(Target: Text)
    begin
        case Target of
            'LV':
                T0.Sell.SetValue('H1');
            'LVR':
                T0R.Sell.SetValue('H1');
            'OR':
                R0.Name.SetValue('typed');
            'ORR':
                R0R.Name.SetValue('typed');
            'V1':
                V1.Sell.SetValue('H1');
            'V2':
                V2.Sell.SetValue('H1');
            'V3':
                V3.Sell.SetValue('H1');
            'V4':
                V4.Sell.SetValue('H1');
            'V5':
                V5.Sell.SetValue('H1');
            'V6':
                V6.Sell.SetValue('H1');
            'V7':
                V7.Sell.SetValue('H1');
        end;
    end;

    [TryFunction]
    local procedure ActivateStep(Target: Text)
    begin
        case Target of
            'LV':
                T0.Sell.Activate();
            'LVR':
                T0R.Sell.Activate();
            'OR':
                R0.Name.Activate();
            'ORR':
                R0R.Name.Activate();
        end;
    end;

    [TryFunction]
    local procedure ReadStep(Target: Text)
    begin
        case Target of
            'LV':
                Shown(T0.Sell.Value(), T0.Sell.Editable());
            'LVR':
                Shown(T0R.Sell.Value(), T0R.Sell.Editable());
            'OR':
                Shown(R0.Name.Value(), R0.Name.Editable());
            'ORR':
                Shown(R0R.Name.Value(), R0R.Name.Editable());
            'V1':
                Shown(V1.Sell.Value(), V1.Sell.Editable());
            'V2':
                Shown(V2.Sell.Value(), V2.Sell.Editable());
            'V3':
                Shown(V3.Sell.Value(), V3.Sell.Editable());
            'V4':
                Shown(V4.Sell.Value(), V4.Sell.Editable());
            'V5':
                Shown(V5.Sell.Value(), V5.Sell.Editable());
            'V6':
                Shown(V6.Sell.Value(), V6.Sell.Editable());
            'V7':
                Shown(V7.Sell.Value(), V7.Sell.Editable());
        end;
    end;

    local procedure Shown(Value: Text; IsEditable: Boolean)
    begin
        Log.Add(StrSubstNo('shown {%1} editable=%2', Value, IsEditable));
    end;

    [TryFunction]
    local procedure CloseStep(Target: Text)
    begin
        case Target of
            'LV':
                T0.Close();
            'LVR':
                T0R.Close();
            'OR':
                R0.Close();
            'ORR':
                R0R.Close();
            'V1':
                V1.Close();
            'V2':
                V2.Close();
            'V3':
                V3.Close();
            'V4':
                V4.Close();
            'V5':
                V5.Close();
            'V6':
                V6.Close();
            'V7':
                V7.Close();
        end;
    end;
}

codeunit 91913 "LT CLV Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Check(Name: Text; Host: Text; Target: Text; Op: Text; Expected: Text)
    var
        Cell: Codeunit "LT CLV Cell";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe(Name, Compact(Cell.Run(Host, Target, Op)));
        Observer.Expect(Name, Expected);
        Observer.Verify();
    end;

    local procedure Compact(Log: Text): Text
    begin
        Log := Log.Replace('OnAfterGetCurrRecord', 'cur');
        Log := Log.Replace('OnNewRecord', 'new');
        Log := Log.Replace('OnInsertRecord', 'ins');
        Log := Log.Replace('OnQueryClosePage(OK)', 'query');
        Log := Log.Replace('OnOpenPage', 'open');
        Log := Log.Replace(' fg=0 g0{Sell-to No.: H1} g2{Doc Type: Order} g3{Name: view}', ' <LV>');
        Log := Log.Replace(' fg=0 g0{Sell-to No.: H1} g2{Doc Type: Order}', ' <L>');
        Log := Log.Replace(' fg=0 g2{Kind: Order}', ' <K>');
        Log := Log.Replace('TestValidation: Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''', 'FILTER');
        exit(Log);
    end;

    local procedure LinkNone(): Text
    begin
        exit('HOSTOPEN | open [Quote,,H1,,view] <LV> | new [Order,,,,] <LV> | cur [Order,,,,] <LV> | OPENED | CLOSING | query [Order,,,,] <LV> | CLOSED | host [Quote,H1,host one] | host [Quote,H2,host two] | ');
    end;

    local procedure LinkSet(): Text
    begin
        exit('HOSTOPEN | open [Quote,,H1,,view] <LV> | new [Order,,,,] <LV> | cur [Order,,,,] <LV> | OPENED | ins [Order,,,,] <LV> | SET ERROR FILTER | shown {H1} editable=Yes | CLOSING | query [Order,,H1,,] <LV> | CLOSED | row [Order,,H1,,] | host [Quote,H1,host one] | host [Quote,H2,host two] | ');
    end;

    local procedure LinkAct(): Text
    begin
        exit('HOSTOPEN | open [Quote,,H1,,view] <LV> | new [Order,,,,] <LV> | cur [Order,,,,] <LV> | OPENED | ins [Order,,,,] <LV> | ACT ERROR FILTER | CLOSING | query [Order,,,,] <LV> | CLOSED | row [Order,,,,] | host [Quote,H1,host one] | host [Quote,H2,host two] | ');
    end;

    local procedure OnRecNone(): Text
    begin
        exit('HOSTOPEN | open [Quote,H1,host one] <K> | new [Quote,,] <K> | cur [Quote,,] <K> | OPENED | CLOSING | query [Quote,,] <K> | CLOSED | host [Quote,H1,host one] | host [Quote,H2,host two] | ');
    end;

    local procedure OnRecSet(): Text
    begin
        exit('HOSTOPEN | open [Quote,H1,host one] <K> | new [Quote,,] <K> | cur [Quote,,] <K> | OPENED | ins [Quote,,] <K> | SET ERROR FILTER | shown {typed} editable=Yes | CLOSING | query [Quote,,typed] <K> | CLOSED | host [Quote,,typed] | host [Quote,H1,host one] | host [Quote,H2,host two] | ');
    end;

    local procedure OnRecAct(): Text
    begin
        exit('HOSTOPEN | open [Quote,H1,host one] <K> | new [Quote,,] <K> | cur [Quote,,] <K> | OPENED | ins [Quote,,] <K> | ACT ERROR FILTER | CLOSING | query [Quote,,] <K> | CLOSED | host [Quote,,] | host [Quote,H1,host one] | host [Quote,H2,host two] | ');
    end;

    local procedure Validated(Steps: Text): Text
    begin
        exit('HOSTOPEN | cur [Order,,,,] <L> | OPENED | ins [Order,,,,] <L> | ' + Steps + 'SET ERROR FILTER | shown {H1} editable=Yes | CLOSING | query [Order,,H1,,] <L> | CLOSED | row [Order,,H1,,] | host [Quote,H1,host one] | host [Quote,H2,host two] | ');
    end;

    local procedure Step(Trigger_: Text): Text
    begin
        exit(Trigger_ + ' [Order,,H1,,] <L> | ');
    end;

    [Test]
    procedure RunPageModeCreate_LinkView_LV_B_none() begin Check('LV_B_none', 'B', 'LV', '', LinkNone()); end;
    [Test]
    procedure RunPageModeCreate_LinkView_LV_B_set() begin Check('LV_B_set', 'B', 'LV', 'S', LinkSet()); end;
    [Test]
    procedure RunPageModeCreate_LinkView_LV_B_act() begin Check('LV_B_act', 'B', 'LV', 'A', LinkAct()); end;
    [Test]
    procedure RunPageModeCreate_LinkView_LV_V_none() begin Check('LV_V_none', 'V', 'LV', '', LinkNone()); end;
    [Test]
    procedure RunPageModeCreate_LinkView_LV_V_set() begin Check('LV_V_set', 'V', 'LV', 'S', LinkSet()); end;
    [Test]
    procedure RunPageModeCreate_LinkView_LV_V_act() begin Check('LV_V_act', 'V', 'LV', 'A', LinkAct()); end;
    [Test]
    procedure RunPageModeCreate_LinkView_LV_F_none() begin Check('LV_F_none', 'F', 'LV', '', LinkNone()); end;
    [Test]
    procedure RunPageModeCreate_LinkView_LV_F_set() begin Check('LV_F_set', 'F', 'LV', 'S', LinkSet()); end;
    [Test]
    procedure RunPageModeCreate_LinkView_LV_F_act() begin Check('LV_F_act', 'F', 'LV', 'A', LinkAct()); end;
    [Test]
    procedure RunPageModeCreate_LinkView_LV_R_none() begin Check('LV_R_none', 'R', 'LV', '', LinkNone()); end;
    [Test]
    procedure RunPageModeCreate_LinkView_LV_R_set() begin Check('LV_R_set', 'R', 'LV', 'S', LinkSet()); end;
    [Test]
    procedure RunPageModeCreate_LinkView_LV_R_act() begin Check('LV_R_act', 'R', 'LV', 'A', LinkAct()); end;
    [Test]
    procedure RunPageModeCreate_LinkView_LV_A_none() begin Check('LV_A_none', 'A', 'LV', '', LinkNone()); end;
    [Test]
    procedure RunPageModeCreate_LinkView_LV_A_set() begin Check('LV_A_set', 'A', 'LV', 'S', LinkSet()); end;
    [Test]
    procedure RunPageModeCreate_LinkView_LV_A_act() begin Check('LV_A_act', 'A', 'LV', 'A', LinkAct()); end;
    [Test]
    procedure RunPageModeCreate_LinkView_LVR_B_none() begin Check('LVR_B_none', 'B', 'LVR', '', LinkNone()); end;
    [Test]
    procedure RunPageModeCreate_LinkView_LVR_B_set() begin Check('LVR_B_set', 'B', 'LVR', 'S', LinkSet()); end;
    [Test]
    procedure RunPageModeCreate_LinkView_LVR_B_act() begin Check('LVR_B_act', 'B', 'LVR', 'A', LinkAct()); end;
    [Test]
    procedure RunPageModeCreate_LinkView_LVR_A_set() begin Check('LVR_A_set', 'A', 'LVR', 'S', LinkSet()); end;
    [Test]
    procedure RunPageModeCreate_OnRec_OR_B_none() begin Check('OR_B_none', 'B', 'OR', '', OnRecNone()); end;
    [Test]
    procedure RunPageModeCreate_OnRec_OR_B_set() begin Check('OR_B_set', 'B', 'OR', 'S', OnRecSet()); end;
    [Test]
    procedure RunPageModeCreate_OnRec_OR_B_act() begin Check('OR_B_act', 'B', 'OR', 'A', OnRecAct()); end;
    [Test]
    procedure RunPageModeCreate_OnRec_OR_V_none() begin Check('OR_V_none', 'V', 'OR', '', OnRecNone()); end;
    [Test]
    procedure RunPageModeCreate_OnRec_OR_V_set() begin Check('OR_V_set', 'V', 'OR', 'S', OnRecSet()); end;
    [Test]
    procedure RunPageModeCreate_OnRec_OR_V_act() begin Check('OR_V_act', 'V', 'OR', 'A', OnRecAct()); end;
    [Test]
    procedure RunPageModeCreate_OnRec_OR_F_none() begin Check('OR_F_none', 'F', 'OR', '', OnRecNone()); end;
    [Test]
    procedure RunPageModeCreate_OnRec_OR_F_set() begin Check('OR_F_set', 'F', 'OR', 'S', OnRecSet()); end;
    [Test]
    procedure RunPageModeCreate_OnRec_OR_F_act() begin Check('OR_F_act', 'F', 'OR', 'A', OnRecAct()); end;
    [Test]
    procedure RunPageModeCreate_OnRec_OR_R_none() begin Check('OR_R_none', 'R', 'OR', '', OnRecNone()); end;
    [Test]
    procedure RunPageModeCreate_OnRec_OR_R_set() begin Check('OR_R_set', 'R', 'OR', 'S', OnRecSet()); end;
    [Test]
    procedure RunPageModeCreate_OnRec_OR_R_act() begin Check('OR_R_act', 'R', 'OR', 'A', OnRecAct()); end;
    [Test]
    procedure RunPageModeCreate_OnRec_OR_A_none() begin Check('OR_A_none', 'A', 'OR', '', OnRecNone()); end;
    [Test]
    procedure RunPageModeCreate_OnRec_OR_A_set() begin Check('OR_A_set', 'A', 'OR', 'S', OnRecSet()); end;
    [Test]
    procedure RunPageModeCreate_OnRec_OR_A_act() begin Check('OR_A_act', 'A', 'OR', 'A', OnRecAct()); end;
    [Test]
    procedure RunPageModeCreate_OnRec_ORR_B_none() begin Check('ORR_B_none', 'B', 'ORR', '', OnRecNone()); end;
    [Test]
    procedure RunPageModeCreate_OnRec_ORR_B_set() begin Check('ORR_B_set', 'B', 'ORR', 'S', OnRecSet()); end;
    [Test]
    procedure RunPageModeCreate_OnRec_ORR_B_act() begin Check('ORR_B_act', 'B', 'ORR', 'A', OnRecAct()); end;
    [Test]
    procedure RunPageModeCreate_OnRec_ORR_A_set() begin Check('ORR_A_set', 'A', 'ORR', 'S', OnRecSet()); end;

    [Test]
    procedure RunPageModeCreate_Validate_V1_OwnExt()
    begin
        Check('V1_OwnExt', 'B', 'V1', 'S',
            Validated(Step('ext:OnBeforeValidate') + Step('page:OnValidate') + Step('ext:OnAfterValidate')));
    end;

    [Test]
    procedure RunPageModeCreate_Validate_V2_Ext()
    begin
        Check('V2_Ext', 'B', 'V2', 'S',
            Validated(Step('ext:OnBeforeValidate') + Step('ext:OnAfterValidate')));
    end;

    [Test]
    procedure RunPageModeCreate_Validate_V3_OwnSub()
    begin
        Check('V3_OwnSub', 'B', 'V3', 'S',
            Validated(Step('sub:OnBeforeValidate') + Step('page:OnValidate') + Step('sub:OnAfterValidate')));
    end;

    [Test]
    procedure RunPageModeCreate_Validate_V4_Sub()
    begin
        Check('V4_Sub', 'B', 'V4', 'S',
            Validated(Step('sub:OnBeforeValidate') + Step('sub:OnAfterValidate')));
    end;

    [Test]
    procedure RunPageModeCreate_Validate_V5_OwnExtSub()
    begin
        Check('V5_OwnExtSub', 'B', 'V5', 'S',
            Validated(Step('sub:OnBeforeValidate') + Step('ext:OnBeforeValidate') + Step('page:OnValidate') +
                Step('ext:OnAfterValidate') + Step('sub:OnAfterValidate')));
    end;

    [Test]
    procedure RunPageModeCreate_Validate_V6_OwnCloses()
    // CLAIM: CurrPage.Close() in the OnValidate of the new record ends the SetValue with an error that no TryFunction catches.
    var
        Cell: Codeunit "LT CLV Cell";
        Observer: Codeunit "Probe Observer";
        Message_: Text;
    begin
        asserterror Cell.Run('B', 'V6', 'S');
        Message_ := GetLastErrorText();
        if StrPos(Message_, 'has to close.') > 0 then
            Message_ := CopyStr(Message_, 1, StrPos(Message_, 'has to close.') + StrLen('has to close.') - 1);
        Observer.Observe('V6_OwnCloses', Message_);
        Observer.Expect('V6_OwnCloses', 'Unexpected CLR exception thrown.: Microsoft.Dynamics.Framework.UI.FormAbortException: Page New - LT CLV V6 - Order has to close.');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_Validate_V7_Own()
    begin
        Check('V7_Own', 'B', 'V7', 'S', Validated(Step('page:OnValidate')));
    end;
}
