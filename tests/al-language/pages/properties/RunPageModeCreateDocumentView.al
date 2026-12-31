// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-runpagemode-property
// Scope: in-scope (Cloud)
// Fixtures used: codeunit 69160 "Probe Observer"
// local object: the hosts, targets and parts under test (their page type, parts, properties and triggers are what the cells measure), the
//   tables they show, and the log codeunit of this test codeunit. The objects are in RunPageModeCreateDocumentViewBase.al, -Hosts.al and
//   -Targets.al.
// Probe (al-runner 12785): an action with RunPageLink = field() and RunPageMode = Create on a host Card, onto a Card or Document whose
//   SourceTableView filters the first key field to one value. RunPageModeCreateSourceTableView.al measures the bare Card pair with OpenEdit.
//   This file flips one property each: host opened with OpenView, GoToRecord, FactBox part, RefreshOnActivate, FlowFilter set in
//   OnOpenPage; target Document, lines part, FactBox part, RefreshOnActivate, FlowFilter in OnOpenPage, RecordId in OnOpenPage, OnNewRecord
//   that takes the linked value from the filter, no triggers, a row that already matches; then Activate, reads and SetValue; then all of the
//   host and target properties together. Every test compares the whole trigger log with the record, the filter groups 0 to 4 and the rows.
// Log format: <H1> = filter group 0 is the link to H1 and group 2 the view on "Doc Type" (Order), current group 0; <H1,WD> = the same with
//   the FlowFilter "Date Filter" up to the work date in group 0; <> = only the view in group 2.
// Result: the new record opens with the values of the view only; the linked field is empty until OnNewRecord takes it from the filter.
//   Activate on a field of the new record inserts it, also without a change (a row outside the link raises the filter error). Without
//   Activate or SetValue nothing is inserted. The host properties change nothing on the target.
// BC versions: 27-29

codeunit 86702 "LT CDD Cell"
{
    var
        Log: Codeunit "LT CDD Log";
        HB: TestPage "LT CDD HBase";
        HP: TestPage "LT CDD HParts";
        HR: TestPage "LT CDD HRefresh";
        HF: TestPage "LT CDD HFlow";
        HX: TestPage "LT CDD HFull";
        T0: TestPage "LT CDD T0";
        T1: TestPage "LT CDD T1";
        T2: TestPage "LT CDD T2";
        T3: TestPage "LT CDD T3";
        T4: TestPage "LT CDD T4";
        T5: TestPage "LT CDD T5";
        T6: TestPage "LT CDD T6";
        T7: TestPage "LT CDD T7";
        T8: TestPage "LT CDD T8";
        T9: TestPage "LT CDD T9";

    // Host: 0 base, 1 parts, 2 RefreshOnActivate, 3 FlowFilter, 4 all three, 9 no host (OpenNew on the target).
    // Target: the number of page "LT CDD T<n>". Op: 0 none, 1 Activate the linked field, 2 read an empty field, 3 read the linked field,
    // 4 SetValue on the linked field, 5 Activate and read, 6 Activate another field, 7 Activate both.
    procedure Run(Host: Integer; OpenView: Boolean; GoTo: Boolean; Target: Integer; Op: Integer; Sibling: Boolean): Text
    var
        Hst: Record "LT CDD Host";
        Doc: Record "LT CDD Doc";
        Info: Record "LT CDD Info";
        Line: Record "LT CDD Line";
    begin
        Hst.DeleteAll();
        Doc.DeleteAll();
        Info.DeleteAll();
        Line.DeleteAll();
        Hst."No." := 'H1';
        Hst.Insert();
        Hst."No." := 'H2';
        Hst.Insert();
        Info."No." := 'H1';
        Info.Info := 'info one';
        Info.Insert();
        Info."No." := 'H2';
        Info.Info := 'info two';
        Info.Insert();
        if Sibling then begin
            Doc."Doc Type" := Doc."Doc Type"::Order;
            Doc."No." := 'D1';
            Doc."Sell-to No." := 'H1';
            Doc."Ship Code" := 'S1';
            Doc.Insert();
        end;
        Commit();
        Log.Reset();

        if not OpenStep(Host, OpenView, GoTo, Target) then
            Log.Add('OPEN ERROR ' + GetLastErrorText());
        Log.Add('OPENED');
        if Op <> 0 then
            if not OpStep(Target, Op) then
                Log.Add('OP ERROR ' + GetLastErrorText());
        Log.Add('CLOSING');
        if not CloseStep(Target) then
            Log.Add('CLOSE ERROR ' + GetLastErrorText());
        Log.Add('CLOSED');
        Doc.Reset();
        if Doc.FindSet() then
            repeat
                Log.Add(StrSubstNo('row [%1,%2,%3,%4]', Doc."Doc Type", Doc."No.", Doc."Sell-to No.", Doc."Ship Code"));
            until Doc.Next() = 0;
        exit(Log.Get());
    end;

    [TryFunction]
    local procedure OpenStep(Host: Integer; OpenView: Boolean; GoTo: Boolean; Target: Integer)
    var
        Hst: Record "LT CDD Host";
    begin
        if Host = 9 then begin
            T7.OpenNew();
            exit;
        end;
        Hst.Get('H2');
        case Host of
            0:
                begin
                    if OpenView then HB.OpenView() else HB.OpenEdit();
                    if GoTo then HB.GoToRecord(Hst);
                end;
            1:
                begin
                    if OpenView then HP.OpenView() else HP.OpenEdit();
                    if GoTo then HP.GoToRecord(Hst);
                end;
            2:
                begin
                    if OpenView then HR.OpenView() else HR.OpenEdit();
                    if GoTo then HR.GoToRecord(Hst);
                end;
            3:
                begin
                    if OpenView then HF.OpenView() else HF.OpenEdit();
                    if GoTo then HF.GoToRecord(Hst);
                end;
            4:
                begin
                    if OpenView then HX.OpenView() else HX.OpenEdit();
                    if GoTo then HX.GoToRecord(Hst);
                end;
        end;
        Log.Add('HOSTOPEN');
        case Target of
            0:
                T0.Trap();
            1:
                T1.Trap();
            2:
                T2.Trap();
            3:
                T3.Trap();
            4:
                T4.Trap();
            5:
                T5.Trap();
            6:
                T6.Trap();
            7:
                T7.Trap();
            8:
                T8.Trap();
            9:
                T9.Trap();
        end;
        case Host of
            0:
                case Target of
                    0:
                        HB.N0.Invoke();
                    1:
                        HB.N1.Invoke();
                    2:
                        HB.N2.Invoke();
                    3:
                        HB.N3.Invoke();
                    4:
                        HB.N4.Invoke();
                    5:
                        HB.N5.Invoke();
                    6:
                        HB.N6.Invoke();
                    7:
                        HB.N7.Invoke();
                    8:
                        HB.N8.Invoke();
                    9:
                        HB.N9.Invoke();
                end;
            1:
                HP.N0.Invoke();
            2:
                HR.N0.Invoke();
            3:
                HF.N0.Invoke();
            4:
                if Target = 9 then HX.N9.Invoke() else HX.N0.Invoke();
        end;
    end;

    [TryFunction]
    local procedure OpStep(Target: Integer; Op: Integer)
    begin
        case Target of
            0:
                case Op of
                    1:
                        T0.Sell.Activate();
                    2:
                        Log.Add(StrSubstNo('ship visible=%1 value={%2} no={%3}', T0.Ship.Visible(), T0.Ship.Value(), T0."No.".Value()));
                    3:
                        Log.Add(StrSubstNo('sell value={%1}', T0.Sell.Value()));
                    4:
                        T0.Sell.SetValue('H1');
                    6:
                        T0.Ship.Activate();
                end;
            7:
                case Op of
                    1:
                        T7.Sell.Activate();
                    2:
                        Log.Add(StrSubstNo('ship visible=%1 value={%2} no={%3}', T7.Ship.Visible(), T7.Ship.Value(), T7."No.".Value()));
                    3:
                        Log.Add(StrSubstNo('sell value={%1}', T7.Sell.Value()));
                    4:
                        T7.Sell.SetValue('H1');
                    5:
                        begin
                            T7.Sell.Activate();
                            Log.Add('activated');
                            Log.Add(StrSubstNo('sell value={%1} ship={%2}', T7.Sell.Value(), T7.Ship.Value()));
                        end;
                    6:
                        T7.Ship.Activate();
                    7:
                        begin
                            T7.Sell.Activate();
                            Log.Add('activated');
                            T7.Ship.Activate();
                        end;
                end;
            9:
                case Op of
                    1:
                        T9.Sell.Activate();
                    2:
                        Log.Add(StrSubstNo('ship visible=%1 value={%2} no={%3}', T9.Ship.Visible(), T9.Ship.Value(), T9."No.".Value()));
                    3:
                        Log.Add(StrSubstNo('sell value={%1}', T9.Sell.Value()));
                    4:
                        T9.Sell.SetValue('H1');
                    5:
                        begin
                            T9.Sell.Activate();
                            Log.Add('activated');
                            Log.Add(StrSubstNo('sell value={%1} ship={%2}', T9.Sell.Value(), T9.Ship.Value()));
                        end;
                end;
        end;
    end;

    [TryFunction]
    local procedure CloseStep(Target: Integer)
    begin
        case Target of
            0:
                T0.Close();
            1:
                T1.Close();
            2:
                T2.Close();
            3:
                T3.Close();
            4:
                T4.Close();
            5:
                T5.Close();
            6:
                T6.Close();
            7:
                T7.Close();
            8:
                T8.Close();
            9:
                T9.Close();
        end;
    end;
}

codeunit 86701 "LT CDD Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Check(Host: Integer; OpenView: Boolean; GoTo: Boolean; Target: Integer; Op: Integer; Sibling: Boolean; Expected: Text)
    var
        Cell: Codeunit "LT CDD Cell";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Compact(Cell.Run(Host, OpenView, GoTo, Target, Op, Sibling)));
        Observer.Expect('log', Expected);
        Observer.Verify();
    end;

    local procedure Compact(Log: Text): Text
    begin
        Log := Log.Replace(Format(WorkDate()), 'WD');
        Log := Log.Replace(' fg=0 g0{Sell-to No.: H1, Date Filter: ''''..WD} g2{Doc Type: Order}', ' <H1,WD>');
        Log := Log.Replace(' fg=0 g0{Sell-to No.: H2, Date Filter: ''''..WD} g2{Doc Type: Order}', ' <H2,WD>');
        Log := Log.Replace(' fg=0 g0{Sell-to No.: H1} g2{Doc Type: Order}', ' <H1>');
        Log := Log.Replace(' fg=0 g0{Sell-to No.: H2} g2{Doc Type: Order}', ' <H2>');
        exit(Log.Replace(' fg=0 g2{Doc Type: Order}', ' <>'));
    end;

    [Test]
    procedure RunPageModeCreate_Document_HostBase()
    // CLAIM: bare Card host opened with OpenEdit, bare Card target: the new record has the view value only and nothing is inserted on close.
    begin
        Check(0, false, false, 0, 0, false,
            'HOSTOPEN | OnInit | OnOpenPage [Quote,,H1,] <H1> | OnNewRecord [Order,,,] <H1> | OnAfterGetCurrRecord [Order,,,] <H1> | OPENED | CLOSING | OnQueryClosePage(OK) [Order,,,] <H1> | CLOSED | ');
    end;

    [Test]
    procedure RunPageModeCreate_Document_HostOpenView()
    // CLAIM: a host opened with OpenView opens the same new record as with OpenEdit.
    begin
        Check(0, true, false, 0, 0, false,
            'HOSTOPEN | OnInit | OnOpenPage [Quote,,H1,] <H1> | OnNewRecord [Order,,,] <H1> | OnAfterGetCurrRecord [Order,,,] <H1> | OPENED | CLOSING | OnQueryClosePage(OK) [Order,,,] <H1> | CLOSED | ');
    end;

    [Test]
    procedure RunPageModeCreate_Document_HostGoToRecord()
    // CLAIM: after GoToRecord on the host the link takes the value of that row.
    begin
        Check(0, false, true, 0, 0, false,
            'HOSTOPEN | OnInit | OnOpenPage [Quote,,H2,] <H2> | OnNewRecord [Order,,,] <H2> | OnAfterGetCurrRecord [Order,,,] <H2> | OPENED | CLOSING | OnQueryClosePage(OK) [Order,,,] <H2> | CLOSED | ');
    end;

    [Test]
    procedure RunPageModeCreate_Document_HostFactBoxPart()
    // CLAIM: a FactBox part on the host changes nothing on the target.
    begin
        Check(1, false, false, 0, 0, false,
            'info:OnOpenPage | info:OnAfterGetCurrRecord [H1]  | HOSTOPEN | OnInit | OnOpenPage [Quote,,H1,] <H1> | OnNewRecord [Order,,,] <H1> | OnAfterGetCurrRecord [Order,,,] <H1> | OPENED | CLOSING | OnQueryClosePage(OK) [Order,,,] <H1> | CLOSED | ');
    end;

    [Test]
    procedure RunPageModeCreate_Document_HostRefreshOnActivate()
    // CLAIM: RefreshOnActivate on the host changes nothing on the target.
    begin
        Check(2, false, false, 0, 0, false,
            'HOSTOPEN | OnInit | OnOpenPage [Quote,,H1,] <H1> | OnNewRecord [Order,,,] <H1> | OnAfterGetCurrRecord [Order,,,] <H1> | OPENED | CLOSING | OnQueryClosePage(OK) [Order,,,] <H1> | CLOSED | ');
    end;

    [Test]
    procedure RunPageModeCreate_Document_HostFlowFilter()
    // CLAIM: a FlowFilter that the host sets in OnOpenPage does not reach the target.
    begin
        Check(3, false, false, 0, 0, false,
            'HOSTOPEN | OnInit | OnOpenPage [Quote,,H1,] <H1> | OnNewRecord [Order,,,] <H1> | OnAfterGetCurrRecord [Order,,,] <H1> | OPENED | CLOSING | OnQueryClosePage(OK) [Order,,,] <H1> | CLOSED | ');
    end;

    [Test]
    procedure RunPageModeCreate_Document_HostAllProperties()
    // CLAIM: all host properties together, OpenView and GoToRecord, open the same target.
    begin
        Check(4, true, true, 0, 0, false,
            'info:OnOpenPage | info:OnAfterGetCurrRecord [H1]  | info:OnAfterGetCurrRecord [H2]  | HOSTOPEN | OnInit | OnOpenPage [Quote,,H2,] <H2> | OnNewRecord [Order,,,] <H2> | OnAfterGetCurrRecord [Order,,,] <H2> | OPENED | CLOSING | OnQueryClosePage(OK) [Order,,,] <H2> | CLOSED | ');
    end;

    [Test]
    procedure RunPageModeCreate_Document_TargetDocument()
    // CLAIM: a Document target opens the same new record as a Card.
    begin
        Check(0, false, false, 1, 0, false,
            'HOSTOPEN | OnInit | OnOpenPage [Quote,,H1,] <H1> | OnNewRecord [Order,,,] <H1> | OnAfterGetCurrRecord [Order,,,] <H1> | OPENED | CLOSING | OnQueryClosePage(OK) [Order,,,] <H1> | CLOSED | ');
    end;

    [Test]
    procedure RunPageModeCreate_Document_TargetLinesPart()
    // CLAIM: the lines part opens between OnOpenPage and OnNewRecord and its empty Rec has the "Doc Type" of the new record.
    begin
        Check(0, false, false, 2, 0, false,
            'HOSTOPEN | OnInit | OnOpenPage [Quote,,H1,] <H1> | lines:OnOpenPage | OnNewRecord [Order,,,] <H1> | OnAfterGetCurrRecord [Order,,,] <H1> | lines:OnAfterGetCurrRecord [Order,]  | lines:OnAfterGetCurrRecord [Order,]  | lines:OnAfterGetCurrRecord [Order,]  | OPENED | CLOSING | OnQueryClosePage(OK) [Order,,,] <H1> | CLOSED | ');
    end;

    [Test]
    procedure RunPageModeCreate_Document_TargetFactBoxPart()
    // CLAIM: a FactBox part linked to the empty field shows no row.
    begin
        Check(0, false, false, 3, 0, false,
            'HOSTOPEN | OnInit | OnOpenPage [Quote,,H1,] <H1> | info:OnOpenPage | OnNewRecord [Order,,,] <H1> | OnAfterGetCurrRecord [Order,,,] <H1> | info:OnAfterGetCurrRecord []  | OPENED | CLOSING | OnQueryClosePage(OK) [Order,,,] <H1> | CLOSED | ');
    end;

    [Test]
    procedure RunPageModeCreate_Document_TargetRefreshOnActivate()
    // CLAIM: RefreshOnActivate on the target changes nothing.
    begin
        Check(0, false, false, 4, 0, false,
            'HOSTOPEN | OnInit | OnOpenPage [Quote,,H1,] <H1> | OnNewRecord [Order,,,] <H1> | OnAfterGetCurrRecord [Order,,,] <H1> | OPENED | CLOSING | OnQueryClosePage(OK) [Order,,,] <H1> | CLOSED | ');
    end;

    [Test]
    procedure RunPageModeCreate_Document_TargetFlowFilter()
    // CLAIM: a FlowFilter that the target sets in OnOpenPage stays in filter group 0 of the new record.
    begin
        Check(0, false, false, 5, 0, false,
            'HOSTOPEN | OnInit | OnOpenPage [Quote,,H1,] <H1,WD> | OnNewRecord [Order,,,] <H1,WD> | OnAfterGetCurrRecord [Order,,,] <H1,WD> | OPENED | CLOSING | OnQueryClosePage(OK) [Order,,,] <H1,WD> | CLOSED | ');
    end;

    [Test]
    procedure RunPageModeCreate_Document_TargetRecordIdOnOpen()
    // CLAIM: Rec.RecordId() in OnOpenPage is the empty key of the first option value, not of the view value.
    begin
        Check(0, false, false, 6, 0, false,
            'HOSTOPEN | OnInit | RecordId=LT CDD Doc: Quote,"" | OnOpenPage [Quote,,H1,] <H1> | OnNewRecord [Order,,,] <H1> | OnAfterGetCurrRecord [Order,,,] <H1> | OPENED | CLOSING | OnQueryClosePage(OK) [Order,,,] <H1> | CLOSED | ');
    end;

    [Test]
    procedure RunPageModeCreate_Document_TargetTakesLinkOnNewRecord()
    // CLAIM: OnNewRecord finds the link in filter group 0; validating it does not insert the row on close.
    begin
        Check(0, false, false, 7, 0, false,
            'HOSTOPEN | OnInit | OnOpenPage [Quote,,H1,] <H1> | OnNewRecord [Order,,,] <H1> | fill group=0 value=H1 | OnAfterGetCurrRecord [Order,,H1,] <H1> | OPENED | CLOSING | OnQueryClosePage(OK) [Order,,H1,] <H1> | CLOSED | ');
    end;

    [Test]
    procedure RunPageModeCreate_Document_TargetNoTriggers()
    // CLAIM: a target without page triggers opens and closes without a row.
    begin
        Check(0, false, false, 8, 0, false,
            'HOSTOPEN | OPENED | CLOSING | CLOSED | ');
    end;

    [Test]
    procedure RunPageModeCreate_Document_MatchingRowExists()
    // CLAIM: a row that matches the link and the view is not shown; the page opens a new record.
    begin
        Check(0, false, false, 0, 0, true,
            'HOSTOPEN | OnInit | OnOpenPage [Quote,,H1,] <H1> | OnNewRecord [Order,,,] <H1> | OnAfterGetCurrRecord [Order,,,] <H1> | OPENED | CLOSING | OnQueryClosePage(OK) [Order,,,] <H1> | CLOSED | row [Order,D1,H1,S1] | ');
    end;

    [Test]
    procedure RunPageModeCreate_Document_ActivateLinkedField()
    // CLAIM: Activate on a field of the new record inserts it; with the linked field empty the insert raises the filter error.
    begin
        Check(0, false, false, 0, 1, false,
            'HOSTOPEN | OnInit | OnOpenPage [Quote,,H1,] <H1> | OnNewRecord [Order,,,] <H1> | OnAfterGetCurrRecord [Order,,,] <H1> | OPENED | OnInsertRecord [Order,,,] <H1> | OP ERROR Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | CLOSING | OnQueryClosePage(OK) [Order,,,] <H1> | CLOSED | row [Order,,,] | ');
    end;

    [Test]
    procedure RunPageModeCreate_Document_ReadEmptyField()
    // CLAIM: reading an empty field of the new record inserts nothing.
    begin
        Check(0, false, false, 0, 2, false,
            'HOSTOPEN | OnInit | OnOpenPage [Quote,,H1,] <H1> | OnNewRecord [Order,,,] <H1> | OnAfterGetCurrRecord [Order,,,] <H1> | OPENED | ship visible=Yes value={} no={} | CLOSING | OnQueryClosePage(OK) [Order,,,] <H1> | CLOSED | ');
    end;

    [Test]
    procedure RunPageModeCreate_Document_ReadLinkedField()
    // CLAIM: the linked field of the new record reads empty.
    begin
        Check(0, false, false, 0, 3, false,
            'HOSTOPEN | OnInit | OnOpenPage [Quote,,H1,] <H1> | OnNewRecord [Order,,,] <H1> | OnAfterGetCurrRecord [Order,,,] <H1> | OPENED | sell value={} | CLOSING | OnQueryClosePage(OK) [Order,,,] <H1> | CLOSED | ');
    end;

    [Test]
    procedure RunPageModeCreate_Document_SetValueLinkedField()
    // CLAIM: SetValue on the linked field inserts the row before the field's OnValidate, while the field is still empty, and raises the
    //   filter error.
    begin
        Check(0, false, false, 0, 4, false,
            'HOSTOPEN | OnInit | OnOpenPage [Quote,,H1,] <H1> | OnNewRecord [Order,,,] <H1> | OnAfterGetCurrRecord [Order,,,] <H1> | OPENED | OnInsertRecord [Order,,,] <H1> | page:OnValidate [Order,,H1,] <H1> | OP ERROR Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | CLOSING | OnQueryClosePage(OK) [Order,,H1,] <H1> | CLOSED | row [Order,,H1,] | ');
    end;

    [Test]
    procedure RunPageModeCreate_Document_FilledActivateLinkedField()
    // CLAIM: Activate inserts the unchanged new record when OnNewRecord took the link.
    begin
        Check(0, false, false, 7, 1, false,
            'HOSTOPEN | OnInit | OnOpenPage [Quote,,H1,] <H1> | OnNewRecord [Order,,,] <H1> | fill group=0 value=H1 | OnAfterGetCurrRecord [Order,,H1,] <H1> | OPENED | OnInsertRecord [Order,,H1,] <H1> | CLOSING | OnQueryClosePage(OK) [Order,,H1,] <H1> | CLOSED | row [Order,,H1,] | ');
    end;

    [Test]
    procedure RunPageModeCreate_Document_FilledReadEmptyField()
    // CLAIM: with the link taken, reading an empty field inserts nothing.
    begin
        Check(0, false, false, 7, 2, false,
            'HOSTOPEN | OnInit | OnOpenPage [Quote,,H1,] <H1> | OnNewRecord [Order,,,] <H1> | fill group=0 value=H1 | OnAfterGetCurrRecord [Order,,H1,] <H1> | OPENED | ship visible=Yes value={} no={} | CLOSING | OnQueryClosePage(OK) [Order,,H1,] <H1> | CLOSED | ');
    end;

    [Test]
    procedure RunPageModeCreate_Document_FilledSetValueLinkedField()
    // CLAIM: with the link taken, SetValue inserts the row before OnValidate and raises nothing.
    begin
        Check(0, false, false, 7, 4, false,
            'HOSTOPEN | OnInit | OnOpenPage [Quote,,H1,] <H1> | OnNewRecord [Order,,,] <H1> | fill group=0 value=H1 | OnAfterGetCurrRecord [Order,,H1,] <H1> | OPENED | OnInsertRecord [Order,,H1,] <H1> | page:OnValidate [Order,,H1,] <H1> | CLOSING | OnQueryClosePage(OK) [Order,,H1,] <H1> | CLOSED | row [Order,,H1,] | ');
    end;

    [Test]
    procedure RunPageModeCreate_Document_ActivateOtherField()
    // CLAIM: Activate on a field without OnValidate inserts the new record as well.
    begin
        Check(0, false, false, 0, 6, false,
            'HOSTOPEN | OnInit | OnOpenPage [Quote,,H1,] <H1> | OnNewRecord [Order,,,] <H1> | OnAfterGetCurrRecord [Order,,,] <H1> | OPENED | OnInsertRecord [Order,,,] <H1> | OP ERROR Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | CLOSING | OnQueryClosePage(OK) [Order,,,] <H1> | CLOSED | row [Order,,,] | ');
    end;

    [Test]
    procedure RunPageModeCreate_Document_FilledActivateOtherField()
    // CLAIM: with the link taken, Activate on another field inserts the new record.
    begin
        Check(0, false, false, 7, 6, false,
            'HOSTOPEN | OnInit | OnOpenPage [Quote,,H1,] <H1> | OnNewRecord [Order,,,] <H1> | fill group=0 value=H1 | OnAfterGetCurrRecord [Order,,H1,] <H1> | OPENED | OnInsertRecord [Order,,H1,] <H1> | CLOSING | OnQueryClosePage(OK) [Order,,H1,] <H1> | CLOSED | row [Order,,H1,] | ');
    end;

    [Test]
    procedure RunPageModeCreate_Document_FilledActivateTwice()
    // CLAIM: a second Activate does not insert again.
    begin
        Check(0, false, false, 7, 7, false,
            'HOSTOPEN | OnInit | OnOpenPage [Quote,,H1,] <H1> | OnNewRecord [Order,,,] <H1> | fill group=0 value=H1 | OnAfterGetCurrRecord [Order,,H1,] <H1> | OPENED | OnInsertRecord [Order,,H1,] <H1> | activated | CLOSING | OnQueryClosePage(OK) [Order,,H1,] <H1> | CLOSED | row [Order,,H1,] | ');
    end;

    [Test]
    procedure RunPageModeCreate_Document_FilledActivateThenRead()
    // CLAIM: after Activate the page shows the inserted record.
    begin
        Check(0, false, false, 7, 5, false,
            'HOSTOPEN | OnInit | OnOpenPage [Quote,,H1,] <H1> | OnNewRecord [Order,,,] <H1> | fill group=0 value=H1 | OnAfterGetCurrRecord [Order,,H1,] <H1> | OPENED | OnInsertRecord [Order,,H1,] <H1> | activated | sell value={H1} ship={} | CLOSING | OnQueryClosePage(OK) [Order,,H1,] <H1> | CLOSED | row [Order,,H1,] | ');
    end;

    [Test]
    procedure RunPageModeCreate_Document_OpenNewActivate()
    // CLAIM: Activate inserts the new record also on a page the test opened with OpenNew, without an action or a link.
    begin
        Check(9, false, false, 7, 1, false,
            'OnInit | OnOpenPage [Quote,,,] <> | OnNewRecord [Order,,,] <> | fill group=-1 value= | OnAfterGetCurrRecord [Order,,,] <> | OPENED | OnInsertRecord [Order,,,] <> | CLOSING | OnQueryClosePage(OK) [Order,,,] <> | CLOSED | row [Order,,,] | ');
    end;

    [Test]
    procedure RunPageModeCreate_Document_OpenNewActivateOtherField()
    // CLAIM: the same for Activate on a field without OnValidate.
    begin
        Check(9, false, false, 7, 6, false,
            'OnInit | OnOpenPage [Quote,,,] <> | OnNewRecord [Order,,,] <> | fill group=-1 value= | OnAfterGetCurrRecord [Order,,,] <> | OPENED | OnInsertRecord [Order,,,] <> | CLOSING | OnQueryClosePage(OK) [Order,,,] <> | CLOSED | row [Order,,,] | ');
    end;

    [Test]
    procedure RunPageModeCreate_Document_AllTogether()
    // CLAIM: all host and target properties together: the parts open before OnNewRecord and nothing is inserted on close.
    begin
        Check(4, true, true, 9, 0, false,
            'info:OnOpenPage | info:OnAfterGetCurrRecord [H1]  | info:OnAfterGetCurrRecord [H2]  | HOSTOPEN | OnInit | RecordId=LT CDD Doc: Quote,"" | OnOpenPage [Quote,,H2,] <H2,WD> | lines:OnOpenPage | info:OnOpenPage | OnNewRecord [Order,,,] <H2,WD> | fill group=0 value=H2 | OnAfterGetCurrRecord [Order,,H2,] <H2,WD> | lines:OnAfterGetCurrRecord [Order,]  | lines:OnAfterGetCurrRecord [Order,]  | lines:OnAfterGetCurrRecord [Order,]  | info:OnAfterGetCurrRecord [H2]  | OPENED | CLOSING | OnQueryClosePage(OK) [Order,,H2,] <H2,WD> | CLOSED | ');
    end;

    [Test]
    procedure RunPageModeCreate_Document_AllTogetherActivate()
    // CLAIM: all together, Activate inserts the record and refreshes the lines part, not the FactBox.
    begin
        Check(4, true, true, 9, 1, false,
            'info:OnOpenPage | info:OnAfterGetCurrRecord [H1]  | info:OnAfterGetCurrRecord [H2]  | HOSTOPEN | OnInit | RecordId=LT CDD Doc: Quote,"" | OnOpenPage [Quote,,H2,] <H2,WD> | lines:OnOpenPage | info:OnOpenPage | OnNewRecord [Order,,,] <H2,WD> | fill group=0 value=H2 | OnAfterGetCurrRecord [Order,,H2,] <H2,WD> | lines:OnAfterGetCurrRecord [Order,]  | lines:OnAfterGetCurrRecord [Order,]  | lines:OnAfterGetCurrRecord [Order,]  | info:OnAfterGetCurrRecord [H2]  | OPENED | OnInsertRecord [Order,,H2,] <H2,WD> | lines:OnAfterGetCurrRecord [Order,]  | lines:OnAfterGetCurrRecord [Order,]  | lines:OnAfterGetCurrRecord [Order,]  | CLOSING | OnQueryClosePage(OK) [Order,,H2,] <H2,WD> | CLOSED | row [Order,,H2,] | ');
    end;

    [Test]
    procedure RunPageModeCreate_Document_AllTogetherReadEmpty()
    // CLAIM: all together, reading an empty field inserts nothing.
    begin
        Check(4, true, true, 9, 2, false,
            'info:OnOpenPage | info:OnAfterGetCurrRecord [H1]  | info:OnAfterGetCurrRecord [H2]  | HOSTOPEN | OnInit | RecordId=LT CDD Doc: Quote,"" | OnOpenPage [Quote,,H2,] <H2,WD> | lines:OnOpenPage | info:OnOpenPage | OnNewRecord [Order,,,] <H2,WD> | fill group=0 value=H2 | OnAfterGetCurrRecord [Order,,H2,] <H2,WD> | lines:OnAfterGetCurrRecord [Order,]  | lines:OnAfterGetCurrRecord [Order,]  | lines:OnAfterGetCurrRecord [Order,]  | info:OnAfterGetCurrRecord [H2]  | OPENED | ship visible=Yes value={} no={} | CLOSING | OnQueryClosePage(OK) [Order,,H2,] <H2,WD> | CLOSED | ');
    end;

    [Test]
    procedure RunPageModeCreate_Document_AllTogetherReadLinked()
    // CLAIM: all together, the linked field reads the value that OnNewRecord took.
    begin
        Check(4, true, true, 9, 3, false,
            'info:OnOpenPage | info:OnAfterGetCurrRecord [H1]  | info:OnAfterGetCurrRecord [H2]  | HOSTOPEN | OnInit | RecordId=LT CDD Doc: Quote,"" | OnOpenPage [Quote,,H2,] <H2,WD> | lines:OnOpenPage | info:OnOpenPage | OnNewRecord [Order,,,] <H2,WD> | fill group=0 value=H2 | OnAfterGetCurrRecord [Order,,H2,] <H2,WD> | lines:OnAfterGetCurrRecord [Order,]  | lines:OnAfterGetCurrRecord [Order,]  | lines:OnAfterGetCurrRecord [Order,]  | info:OnAfterGetCurrRecord [H2]  | OPENED | sell value={H2} | CLOSING | OnQueryClosePage(OK) [Order,,H2,] <H2,WD> | CLOSED | ');
    end;

    [Test]
    procedure RunPageModeCreate_Document_AllTogetherSetValue()
    // CLAIM: all together, SetValue to the other host row inserts first, then validates; no error, and the FactBox follows the new value.
    begin
        Check(4, true, true, 9, 4, false,
            'info:OnOpenPage | info:OnAfterGetCurrRecord [H1]  | info:OnAfterGetCurrRecord [H2]  | HOSTOPEN | OnInit | RecordId=LT CDD Doc: Quote,"" | OnOpenPage [Quote,,H2,] <H2,WD> | lines:OnOpenPage | info:OnOpenPage | OnNewRecord [Order,,,] <H2,WD> | fill group=0 value=H2 | OnAfterGetCurrRecord [Order,,H2,] <H2,WD> | lines:OnAfterGetCurrRecord [Order,]  | lines:OnAfterGetCurrRecord [Order,]  | lines:OnAfterGetCurrRecord [Order,]  | info:OnAfterGetCurrRecord [H2]  | OPENED | OnInsertRecord [Order,,H2,] <H2,WD> | lines:OnAfterGetCurrRecord [Order,]  | lines:OnAfterGetCurrRecord [Order,]  | lines:OnAfterGetCurrRecord [Order,]  | page:OnValidate [Order,,H1,] <H2,WD> | lines:OnAfterGetCurrRecord [Order,]  | lines:OnAfterGetCurrRecord [Order,]  | lines:OnAfterGetCurrRecord [Order,]  | info:OnAfterGetCurrRecord [H1]  | CLOSING | OnQueryClosePage(OK) [Order,,H1,] <H2,WD> | CLOSED | row [Order,,H1,] | ');
    end;

    [Test]
    procedure RunPageModeCreate_Document_AllTogetherActivateThenRead()
    // CLAIM: all together, after Activate the page shows the inserted record.
    begin
        Check(4, true, true, 9, 5, false,
            'info:OnOpenPage | info:OnAfterGetCurrRecord [H1]  | info:OnAfterGetCurrRecord [H2]  | HOSTOPEN | OnInit | RecordId=LT CDD Doc: Quote,"" | OnOpenPage [Quote,,H2,] <H2,WD> | lines:OnOpenPage | info:OnOpenPage | OnNewRecord [Order,,,] <H2,WD> | fill group=0 value=H2 | OnAfterGetCurrRecord [Order,,H2,] <H2,WD> | lines:OnAfterGetCurrRecord [Order,]  | lines:OnAfterGetCurrRecord [Order,]  | lines:OnAfterGetCurrRecord [Order,]  | info:OnAfterGetCurrRecord [H2]  | OPENED | OnInsertRecord [Order,,H2,] <H2,WD> | lines:OnAfterGetCurrRecord [Order,]  | lines:OnAfterGetCurrRecord [Order,]  | lines:OnAfterGetCurrRecord [Order,]  | activated | sell value={H2} ship={} | CLOSING | OnQueryClosePage(OK) [Order,,H2,] <H2,WD> | CLOSED | row [Order,,H2,] | ');
    end;
}
