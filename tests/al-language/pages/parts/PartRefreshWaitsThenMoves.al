// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); tests/al-language-xapp-a/PartRefreshWaitsXaObjects.al (tables 83170, 83171, walker
//   83172, lines parts 83173 and 83174, hosts 83175 to 83178, list 83179, hidden part 83180)
// local object: the trigger shape of the lines (OnOpenPage, OnFindRecord, OnNextRecord, OnAfterGetRecord over a temporary table),
//   the procedures that ask CurrPage.Update(false) with and without refilling, and another app's extensions of the host and the
//   lines are what the tests measure.
// Probe (al-runner issue 10470): the moves on a list whose open read stepped back from a full first window over the rows above
//   it, after CurrPage.Update(false) asked from the host's code. Base Application's page 99000887 "Work Center Load" is such a
//   host: its period control calls SetLines of the lines part (page 99000888), which empties the temporary table and asks the
//   update; a test then walks the lines with Previous() and Next(). pages/parts/PartRefillFromHostVariable.al measures the
//   refill of a part without extension. Here: the update without a refill, from a host action, on a top-level list, a refill
//   to fewer rows, a walk past the top row read, and another app's extensions of the lines and of the host.
//   The list holds days 1 to 200 and opens on day 100: 20 rows from it, then 20 rows before it.
//   Observed per step: <result>|<Day No.>|<Capacity>|<Allocated>|<log>. Log: O the lines' OnOpenPage, F, N, R as
//   "XA RFW Walker" writes them, U(<who>/<length>):<day> the refill and A(<who>):<day> the update alone (who: G host
//   OnAfterGetRecord, V a host control's OnValidate, C a host action, L the list's own action); XRO and XR<day> the lines
//   extension's OnOpenPage and OnAfterGetRecord; XO, XG, XA, XC the host extension's triggers.
// BC versions: 27-29

// The reported lines extension's shape: OnOpenPage sets Flag, modify() hides a column while Flag, two added columns show while
// Flag (one over a variable of the extension, one over a field of Rec), OnAfterGetRecord does nothing while Flag is false.
pageextension 83190 "PAG RFW Lines Ext" extends "XA RFW Lines X"
{
    layout
    {
        modify(Capacity)
        {
            Visible = not Flag;
        }
        addafter(Allocated)
        {
            field(ExtQty; ExtQty)
            {
                ApplicationArea = All;
                Visible = Flag;
            }
            field(ExtDay; Rec."Day No.")
            {
                ApplicationArea = All;
                Visible = Flag;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Walker.Add('XRO');
        Flag := false;
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('XR' + Format(Rec."Day No."));
        if not Flag then
            exit;
        ExtQty := Rec.Capacity;
    end;

    var
        Walker: Codeunit "XA RFW Walker";
        Flag: Boolean;
        ExtQty: Decimal;
}

// The reported host extension's shape: modify() of the variable control with OnAfterValidate, a hidden ListPart, two hidden
// actions, and OnOpenPage, OnAfterGetRecord and OnClosePage that do nothing while Flag is false (Log: XO, XG, XA, XC).
pageextension 83191 "PAG RFW Host E Ext" extends "XA RFW Host E"
{
    layout
    {
        modify(PeriodLen)
        {
            trigger OnAfterValidate()
            begin
                Walker.Add('XA');
            end;
        }
        modify(Again)
        {
            Editable = not Flag;
        }
        addlast(Content)
        {
            part(Side; "XA RFW Side")
            {
                ApplicationArea = All;
                Visible = Flag;
            }
        }
    }

    actions
    {
        addlast(Processing)
        {
            action(PreviousSet)
            {
                ApplicationArea = All;
                Visible = Flag;
                Enabled = Flag;
            }
            action(NextSet)
            {
                ApplicationArea = All;
                Visible = Flag;
                Enabled = Flag;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Walker.Add('XO');
        Flag := false;
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('XG');
        if not Flag then
            exit;
    end;

    trigger OnClosePage()
    begin
        Walker.Add('XC');
        if not Flag then
            exit;
    end;

    var
        Walker: Codeunit "XA RFW Walker";
        Flag: Boolean;
}

// The reported host extension's shape: modify() of the variable control with OnAfterValidate, a hidden ListPart, two hidden
// actions, and OnOpenPage, OnAfterGetRecord and OnClosePage that do nothing while Flag is false (Log: XO, XG, XA, XC).
pageextension 83192 "PAG RFW Host B Ext" extends "XA RFW Host B"
{
    layout
    {
        modify(PeriodLen)
        {
            trigger OnAfterValidate()
            begin
                Walker.Add('XA');
            end;
        }
        modify(Again)
        {
            Editable = not Flag;
        }
        addlast(Content)
        {
            part(Side; "XA RFW Side")
            {
                ApplicationArea = All;
                Visible = Flag;
            }
        }
    }

    actions
    {
        addlast(Processing)
        {
            action(PreviousSet)
            {
                ApplicationArea = All;
                Visible = Flag;
                Enabled = Flag;
            }
            action(NextSet)
            {
                ApplicationArea = All;
                Visible = Flag;
                Enabled = Flag;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Walker.Add('XO');
        Flag := false;
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('XG');
        if not Flag then
            exit;
    end;

    trigger OnClosePage()
    begin
        Walker.Add('XC');
        if not Flag then
            exit;
    end;

    var
        Walker: Codeunit "XA RFW Walker";
        Flag: Boolean;
}

codeunit 83193 "PAG RFW Moves Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Walker: Codeunit "XA RFW Walker";
        Script: Text;
        StepNo: Integer;

    local procedure Initialize(NewScript: Text)
    var
        HostRow: Record "XA RFW Host Row";
    begin
        HostRow.DeleteAll();
        HostRow.Code := 'A';
        HostRow.Insert();
        Walker.SetDays(200, 100);
        Script := NewScript;
        StepNo := 0;
    end;

    local procedure Step(Op: Text; Value: Text)
    var
        Name: Text;
    begin
        StepNo += 1;
        Name := Format(StepNo);
        if StepNo < 10 then
            Name := '0' + Name;
        Observer.Observe(Name + '_' + Op, Value + '|' + Walker.Take());
    end;

    local procedure RunModalHost(PageId: Integer)
    var
        HostRow: Record "XA RFW Host Row";
    begin
        HostRow.Get('A');
        HostRow.SetRange(Code, 'A');
        Page.RunModal(PageId, HostRow);
        Step('closed', '');
    end;

    local procedure CurrentPlain(var P: TestPage "XA RFW Host"): Text
    begin
        exit(P.Lines."Day No.".Value() + '|' + P.Lines.Capacity.Value() + '|' + P.Lines.Allocated.Value());
    end;

    local procedure DrivePlain(var P: TestPage "XA RFW Host")
    var
        Ops: List of [Text];
        Op: Text;
        Trail: Text;
        Target: Integer;
        Count: Integer;
        Result: Boolean;
    begin
        Step('open', CurrentPlain(P));
        Ops := Script.Split(',');
        foreach Op in Ops do
            case true of
                Op.StartsWith('L'):
                    begin
                        P.PeriodLen.SetValue(CopyStr(Op, 2));
                        Step(Op, CurrentPlain(P));
                    end;
                Op = 'A':
                    begin
                        P.Again.SetValue(true);
                        Step(Op, CurrentPlain(P));
                    end;
                Op = 'CA':
                    begin
                        P.AskUpdateAction.Invoke();
                        Step(Op, CurrentPlain(P));
                    end;
                Op = 'CR':
                    begin
                        P.RefillAction.Invoke();
                        Step(Op, CurrentPlain(P));
                    end;
                Op = 'N':
                    begin
                        Result := P.Lines.Next();
                        Step(Op, Format(Result) + '|' + CurrentPlain(P));
                    end;
                Op = 'P':
                    begin
                        Result := P.Lines.Previous();
                        Step(Op, Format(Result) + '|' + CurrentPlain(P));
                    end;
                Op = 'V':
                    Step(Op, Format(P.Lines."Day No.".Visible()) + ',' + Format(P.Lines.Capacity.Visible()));
                Op.StartsWith('W'):
                    begin
                        Evaluate(Target, CopyStr(Op, 2));
                        Trail := '';
                        Count := 0;
                        Result := true;
                        while Result and (Count < 45) and (P.Lines."Day No.".AsInteger() > Target) do begin
                            Result := P.Lines.Previous();
                            Count += 1;
                            Trail += 'P' + Format(Result, 0, 2) + ':' + P.Lines."Day No.".Value() + ' ';
                        end;
                        Result := true;
                        while Result and (Count < 90) and (P.Lines."Day No.".AsInteger() < Target) do begin
                            Result := P.Lines.Next();
                            Count += 1;
                            Trail += 'N' + Format(Result, 0, 2) + ':' + P.Lines."Day No.".Value() + ' ';
                        end;
                        Step(Op, Trail + '|' + CurrentPlain(P));
                    end;
            end;
    end;

    [ModalPageHandler]
    procedure HandlerPlain(var P: TestPage "XA RFW Host")
    begin
        DrivePlain(P);
        P.OK().Invoke();
    end;

    local procedure CurrentHostExt(var P: TestPage "XA RFW Host E"): Text
    begin
        exit(P.Lines."Day No.".Value() + '|' + P.Lines.Capacity.Value() + '|' + P.Lines.Allocated.Value());
    end;

    local procedure DriveHostExt(var P: TestPage "XA RFW Host E")
    var
        Ops: List of [Text];
        Op: Text;
        Trail: Text;
        Target: Integer;
        Count: Integer;
        Result: Boolean;
    begin
        Step('open', CurrentHostExt(P));
        Ops := Script.Split(',');
        foreach Op in Ops do
            case true of
                Op.StartsWith('L'):
                    begin
                        P.PeriodLen.SetValue(CopyStr(Op, 2));
                        Step(Op, CurrentHostExt(P));
                    end;
                Op = 'A':
                    begin
                        P.Again.SetValue(true);
                        Step(Op, CurrentHostExt(P));
                    end;
                Op = 'CA':
                    begin
                        P.AskUpdateAction.Invoke();
                        Step(Op, CurrentHostExt(P));
                    end;
                Op = 'CR':
                    begin
                        P.RefillAction.Invoke();
                        Step(Op, CurrentHostExt(P));
                    end;
                Op = 'N':
                    begin
                        Result := P.Lines.Next();
                        Step(Op, Format(Result) + '|' + CurrentHostExt(P));
                    end;
                Op = 'P':
                    begin
                        Result := P.Lines.Previous();
                        Step(Op, Format(Result) + '|' + CurrentHostExt(P));
                    end;
                Op = 'V':
                    Step(Op, Format(P.Lines."Day No.".Visible()) + ',' + Format(P.Lines.Capacity.Visible()) + ',' + Format(P.Side.Visible()));
                Op.StartsWith('W'):
                    begin
                        Evaluate(Target, CopyStr(Op, 2));
                        Trail := '';
                        Count := 0;
                        Result := true;
                        while Result and (Count < 45) and (P.Lines."Day No.".AsInteger() > Target) do begin
                            Result := P.Lines.Previous();
                            Count += 1;
                            Trail += 'P' + Format(Result, 0, 2) + ':' + P.Lines."Day No.".Value() + ' ';
                        end;
                        Result := true;
                        while Result and (Count < 90) and (P.Lines."Day No.".AsInteger() < Target) do begin
                            Result := P.Lines.Next();
                            Count += 1;
                            Trail += 'N' + Format(Result, 0, 2) + ':' + P.Lines."Day No.".Value() + ' ';
                        end;
                        Step(Op, Trail + '|' + CurrentHostExt(P));
                    end;
            end;
    end;

    [ModalPageHandler]
    procedure HandlerHostExt(var P: TestPage "XA RFW Host E")
    begin
        DriveHostExt(P);
        P.OK().Invoke();
    end;

    local procedure CurrentLinesExt(var P: TestPage "XA RFW Host L"): Text
    begin
        exit(P.Lines."Day No.".Value() + '|' + P.Lines.Capacity.Value() + '|' + P.Lines.Allocated.Value());
    end;

    local procedure DriveLinesExt(var P: TestPage "XA RFW Host L")
    var
        Ops: List of [Text];
        Op: Text;
        Trail: Text;
        Target: Integer;
        Count: Integer;
        Result: Boolean;
    begin
        Step('open', CurrentLinesExt(P));
        Ops := Script.Split(',');
        foreach Op in Ops do
            case true of
                Op.StartsWith('L'):
                    begin
                        P.PeriodLen.SetValue(CopyStr(Op, 2));
                        Step(Op, CurrentLinesExt(P));
                    end;
                Op = 'A':
                    begin
                        P.Again.SetValue(true);
                        Step(Op, CurrentLinesExt(P));
                    end;
                Op = 'CA':
                    begin
                        P.AskUpdateAction.Invoke();
                        Step(Op, CurrentLinesExt(P));
                    end;
                Op = 'CR':
                    begin
                        P.RefillAction.Invoke();
                        Step(Op, CurrentLinesExt(P));
                    end;
                Op = 'N':
                    begin
                        Result := P.Lines.Next();
                        Step(Op, Format(Result) + '|' + CurrentLinesExt(P));
                    end;
                Op = 'P':
                    begin
                        Result := P.Lines.Previous();
                        Step(Op, Format(Result) + '|' + CurrentLinesExt(P));
                    end;
                Op = 'V':
                    Step(Op, Format(P.Lines."Day No.".Visible()) + ',' + Format(P.Lines.Capacity.Visible()) + ',' + Format(P.Lines.ExtQty.Visible()) + ',' + Format(P.Lines.ExtDay.Visible()));
                Op.StartsWith('W'):
                    begin
                        Evaluate(Target, CopyStr(Op, 2));
                        Trail := '';
                        Count := 0;
                        Result := true;
                        while Result and (Count < 45) and (P.Lines."Day No.".AsInteger() > Target) do begin
                            Result := P.Lines.Previous();
                            Count += 1;
                            Trail += 'P' + Format(Result, 0, 2) + ':' + P.Lines."Day No.".Value() + ' ';
                        end;
                        Result := true;
                        while Result and (Count < 90) and (P.Lines."Day No.".AsInteger() < Target) do begin
                            Result := P.Lines.Next();
                            Count += 1;
                            Trail += 'N' + Format(Result, 0, 2) + ':' + P.Lines."Day No.".Value() + ' ';
                        end;
                        Step(Op, Trail + '|' + CurrentLinesExt(P));
                    end;
            end;
    end;

    [ModalPageHandler]
    procedure HandlerLinesExt(var P: TestPage "XA RFW Host L")
    begin
        DriveLinesExt(P);
        P.OK().Invoke();
    end;

    local procedure CurrentBoth(var P: TestPage "XA RFW Host B"): Text
    begin
        exit(P.Lines."Day No.".Value() + '|' + P.Lines.Capacity.Value() + '|' + P.Lines.Allocated.Value());
    end;

    local procedure DriveBoth(var P: TestPage "XA RFW Host B")
    var
        Ops: List of [Text];
        Op: Text;
        Trail: Text;
        Target: Integer;
        Count: Integer;
        Result: Boolean;
    begin
        Step('open', CurrentBoth(P));
        Ops := Script.Split(',');
        foreach Op in Ops do
            case true of
                Op.StartsWith('L'):
                    begin
                        P.PeriodLen.SetValue(CopyStr(Op, 2));
                        Step(Op, CurrentBoth(P));
                    end;
                Op = 'A':
                    begin
                        P.Again.SetValue(true);
                        Step(Op, CurrentBoth(P));
                    end;
                Op = 'CA':
                    begin
                        P.AskUpdateAction.Invoke();
                        Step(Op, CurrentBoth(P));
                    end;
                Op = 'CR':
                    begin
                        P.RefillAction.Invoke();
                        Step(Op, CurrentBoth(P));
                    end;
                Op = 'N':
                    begin
                        Result := P.Lines.Next();
                        Step(Op, Format(Result) + '|' + CurrentBoth(P));
                    end;
                Op = 'P':
                    begin
                        Result := P.Lines.Previous();
                        Step(Op, Format(Result) + '|' + CurrentBoth(P));
                    end;
                Op = 'V':
                    Step(Op, Format(P.Lines."Day No.".Visible()) + ',' + Format(P.Lines.Capacity.Visible()) + ',' + Format(P.Lines.ExtQty.Visible()) + ',' + Format(P.Lines.ExtDay.Visible()) + ',' + Format(P.Side.Visible()));
                Op.StartsWith('W'):
                    begin
                        Evaluate(Target, CopyStr(Op, 2));
                        Trail := '';
                        Count := 0;
                        Result := true;
                        while Result and (Count < 45) and (P.Lines."Day No.".AsInteger() > Target) do begin
                            Result := P.Lines.Previous();
                            Count += 1;
                            Trail += 'P' + Format(Result, 0, 2) + ':' + P.Lines."Day No.".Value() + ' ';
                        end;
                        Result := true;
                        while Result and (Count < 90) and (P.Lines."Day No.".AsInteger() < Target) do begin
                            Result := P.Lines.Next();
                            Count += 1;
                            Trail += 'N' + Format(Result, 0, 2) + ':' + P.Lines."Day No.".Value() + ' ';
                        end;
                        Step(Op, Trail + '|' + CurrentBoth(P));
                    end;
            end;
    end;

    [ModalPageHandler]
    procedure HandlerBoth(var P: TestPage "XA RFW Host B")
    begin
        DriveBoth(P);
        P.OK().Invoke();
    end;

    local procedure CurrentList(var P: TestPage "XA RFW List"): Text
    begin
        exit(P."Day No.".Value() + '|' + P.Capacity.Value() + '|' + P.Allocated.Value());
    end;

    local procedure DriveList(var P: TestPage "XA RFW List")
    var
        Ops: List of [Text];
        Op: Text;
        Trail: Text;
        Target: Integer;
        Count: Integer;
        Result: Boolean;
    begin
        Step('open', CurrentList(P));
        Ops := Script.Split(',');
        foreach Op in Ops do
            case true of
                Op = 'CA':
                    begin
                        P.AskUpdateAction.Invoke();
                        Step(Op, CurrentList(P));
                    end;
                Op = 'CR':
                    begin
                        P.RefillAction.Invoke();
                        Step(Op, CurrentList(P));
                    end;
                Op = 'N':
                    begin
                        Result := P.Next();
                        Step(Op, Format(Result) + '|' + CurrentList(P));
                    end;
                Op = 'P':
                    begin
                        Result := P.Previous();
                        Step(Op, Format(Result) + '|' + CurrentList(P));
                    end;
                Op = 'V':
                    Step(Op, Format(P."Day No.".Visible()) + ',' + Format(P.Capacity.Visible()));
                Op.StartsWith('W'):
                    begin
                        Evaluate(Target, CopyStr(Op, 2));
                        Trail := '';
                        Count := 0;
                        Result := true;
                        while Result and (Count < 45) and (P."Day No.".AsInteger() > Target) do begin
                            Result := P.Previous();
                            Count += 1;
                            Trail += 'P' + Format(Result, 0, 2) + ':' + P."Day No.".Value() + ' ';
                        end;
                        Result := true;
                        while Result and (Count < 90) and (P."Day No.".AsInteger() < Target) do begin
                            Result := P.Next();
                            Count += 1;
                            Trail += 'N' + Format(Result, 0, 2) + ':' + P."Day No.".Value() + ' ';
                        end;
                        Step(Op, Trail + '|' + CurrentList(P));
                    end;
            end;
    end;

    [ModalPageHandler]
    procedure HandlerList(var P: TestPage "XA RFW List")
    begin
        DriveList(P);
    end;

    [Test]
    [HandlerFunctions('HandlerPlain')]
    procedure Plain_RunModal_NoUpdate_ThenPrevious()
    begin
        Initialize('P,P');
        RunModalHost(Page::"XA RFW Host");
        Observer.Finish();
    end;

    [Test]
    procedure Plain_RunModal_NoUpdate_ThenPrevious_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Plain_RunModal_NoUpdate_ThenPrevious_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Plain_RunModal_NoUpdate_ThenPrevious_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Plain_RunModal_NoUpdate_ThenPrevious_More4()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('HandlerPlain')]
    procedure Plain_RunModal_UpdateOnly_ThenPrevious()
    begin
        Initialize('A,P,P');
        RunModalHost(Page::"XA RFW Host");
        Observer.Finish();
    end;

    [Test]
    procedure Plain_RunModal_UpdateOnly_ThenPrevious_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Plain_RunModal_UpdateOnly_ThenPrevious_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Plain_RunModal_UpdateOnly_ThenPrevious_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Plain_RunModal_UpdateOnly_ThenPrevious_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure Plain_OpenEdit_UpdateOnly_ThenPrevious()
    var
        P: TestPage "XA RFW Host";
    begin
        Initialize('A,P,P');
        P.OpenEdit();
        DrivePlain(P);
        P.Close();
        Step('closed', '');
        Observer.Finish();
    end;

    [Test]
    procedure Plain_OpenEdit_UpdateOnly_ThenPrevious_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Plain_OpenEdit_UpdateOnly_ThenPrevious_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Plain_OpenEdit_UpdateOnly_ThenPrevious_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Plain_OpenEdit_UpdateOnly_ThenPrevious_More4()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('HandlerPlain')]
    procedure Plain_RunModal_UpdateOnly_ThenNext()
    begin
        Initialize('A,N,N');
        RunModalHost(Page::"XA RFW Host");
        Observer.Finish();
    end;

    [Test]
    procedure Plain_RunModal_UpdateOnly_ThenNext_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Plain_RunModal_UpdateOnly_ThenNext_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Plain_RunModal_UpdateOnly_ThenNext_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Plain_RunModal_UpdateOnly_ThenNext_More4()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('HandlerPlain')]
    procedure Plain_RunModal_ActionUpdateOnly_ThenPrevious()
    begin
        Initialize('CA,P,P');
        RunModalHost(Page::"XA RFW Host");
        Observer.Finish();
    end;

    [Test]
    procedure Plain_RunModal_ActionUpdateOnly_ThenPrevious_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Plain_RunModal_ActionUpdateOnly_ThenPrevious_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Plain_RunModal_ActionUpdateOnly_ThenPrevious_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Plain_RunModal_ActionUpdateOnly_ThenPrevious_More4()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('HandlerPlain')]
    procedure Plain_RunModal_ActionRefill_ThenPrevious()
    begin
        Initialize('CR,P,P,N');
        RunModalHost(Page::"XA RFW Host");
        Observer.Finish();
    end;

    [Test]
    procedure Plain_RunModal_ActionRefill_ThenPrevious_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Plain_RunModal_ActionRefill_ThenPrevious_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Plain_RunModal_ActionRefill_ThenPrevious_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Plain_RunModal_ActionRefill_ThenPrevious_More4()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('HandlerPlain')]
    procedure Plain_RunModal_RefillFewerRows_ThenPrevious()
    begin
        Initialize('L50,P,P,P,N');
        RunModalHost(Page::"XA RFW Host");
        Observer.Finish();
    end;

    [Test]
    procedure Plain_RunModal_RefillFewerRows_ThenPrevious_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Plain_RunModal_RefillFewerRows_ThenPrevious_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Plain_RunModal_RefillFewerRows_ThenPrevious_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Plain_RunModal_RefillFewerRows_ThenPrevious_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure Plain_OpenEdit_RefillFewerRows_ThenPrevious()
    var
        P: TestPage "XA RFW Host";
    begin
        Initialize('L50,P,P,P,N');
        P.OpenEdit();
        DrivePlain(P);
        P.Close();
        Step('closed', '');
        Observer.Finish();
    end;

    [Test]
    procedure Plain_OpenEdit_RefillFewerRows_ThenPrevious_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Plain_OpenEdit_RefillFewerRows_ThenPrevious_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Plain_OpenEdit_RefillFewerRows_ThenPrevious_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Plain_OpenEdit_RefillFewerRows_ThenPrevious_More4()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('HandlerPlain')]
    procedure Plain_RunModal_UpdateOnly_WalkPastTopRow()
    begin
        Initialize('A,W61,N');
        RunModalHost(Page::"XA RFW Host");
        Observer.Finish();
    end;

    [Test]
    procedure Plain_RunModal_UpdateOnly_WalkPastTopRow_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Plain_RunModal_UpdateOnly_WalkPastTopRow_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Plain_RunModal_UpdateOnly_WalkPastTopRow_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Plain_RunModal_UpdateOnly_WalkPastTopRow_More4()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('HandlerPlain')]
    procedure Plain_RunModal_Refill_WalkPastTopRow()
    begin
        Initialize('L2,W41,N');
        RunModalHost(Page::"XA RFW Host");
        Observer.Finish();
    end;

    [Test]
    procedure Plain_RunModal_Refill_WalkPastTopRow_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Plain_RunModal_Refill_WalkPastTopRow_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Plain_RunModal_Refill_WalkPastTopRow_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Plain_RunModal_Refill_WalkPastTopRow_More4()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('HandlerPlain')]
    procedure Plain_RunModal_NextThenUpdateOnly_ThenPrevious()
    begin
        Initialize('N,N,A,P');
        RunModalHost(Page::"XA RFW Host");
        Observer.Finish();
    end;

    [Test]
    procedure Plain_RunModal_NextThenUpdateOnly_ThenPrevious_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Plain_RunModal_NextThenUpdateOnly_ThenPrevious_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Plain_RunModal_NextThenUpdateOnly_ThenPrevious_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Plain_RunModal_NextThenUpdateOnly_ThenPrevious_More4()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('HandlerHostExt')]
    procedure HostExt_RunModal_Refill_ThenWalk()
    begin
        Initialize('V,L50,W51,W151');
        RunModalHost(Page::"XA RFW Host E");
        Observer.Finish();
    end;

    [Test]
    procedure HostExt_RunModal_Refill_ThenWalk_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure HostExt_RunModal_Refill_ThenWalk_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure HostExt_RunModal_Refill_ThenWalk_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure HostExt_RunModal_Refill_ThenWalk_More4()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('HandlerLinesExt')]
    procedure LinesExt_RunModal_Refill_ThenWalk()
    begin
        Initialize('V,L50,W51,W151');
        RunModalHost(Page::"XA RFW Host L");
        Observer.Finish();
    end;

    [Test]
    procedure LinesExt_RunModal_Refill_ThenWalk_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure LinesExt_RunModal_Refill_ThenWalk_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure LinesExt_RunModal_Refill_ThenWalk_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure LinesExt_RunModal_Refill_ThenWalk_More4()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('HandlerLinesExt')]
    procedure LinesExt_RunModal_UpdateOnly_ThenPrevious()
    begin
        Initialize('A,P,P');
        RunModalHost(Page::"XA RFW Host L");
        Observer.Finish();
    end;

    [Test]
    procedure LinesExt_RunModal_UpdateOnly_ThenPrevious_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure LinesExt_RunModal_UpdateOnly_ThenPrevious_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure LinesExt_RunModal_UpdateOnly_ThenPrevious_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure LinesExt_RunModal_UpdateOnly_ThenPrevious_More4()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('HandlerBoth')]
    procedure Both_RunModal_Refill_ThenWalk()
    begin
        Initialize('V,L50,W51,W151');
        RunModalHost(Page::"XA RFW Host B");
        Observer.Finish();
    end;

    [Test]
    procedure Both_RunModal_Refill_ThenWalk_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_RunModal_Refill_ThenWalk_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_RunModal_Refill_ThenWalk_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_RunModal_Refill_ThenWalk_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_OpenEdit_Refill_ThenWalk()
    var
        P: TestPage "XA RFW Host B";
    begin
        Initialize('V,L50,W51,W151');
        P.OpenEdit();
        DriveBoth(P);
        P.Close();
        Step('closed', '');
        Observer.Finish();
    end;

    [Test]
    procedure Both_OpenEdit_Refill_ThenWalk_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_OpenEdit_Refill_ThenWalk_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_OpenEdit_Refill_ThenWalk_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_OpenEdit_Refill_ThenWalk_More4()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('HandlerBoth')]
    procedure Both_RunModal_Refill_ThenPrevious()
    begin
        Initialize('L2,P,P,N');
        RunModalHost(Page::"XA RFW Host B");
        Observer.Finish();
    end;

    [Test]
    procedure Both_RunModal_Refill_ThenPrevious_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_RunModal_Refill_ThenPrevious_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_RunModal_Refill_ThenPrevious_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_RunModal_Refill_ThenPrevious_More4()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('HandlerBoth')]
    procedure Both_RunModal_UpdateOnly_ThenPrevious()
    begin
        Initialize('A,P,P');
        RunModalHost(Page::"XA RFW Host B");
        Observer.Finish();
    end;

    [Test]
    procedure Both_RunModal_UpdateOnly_ThenPrevious_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_RunModal_UpdateOnly_ThenPrevious_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_RunModal_UpdateOnly_ThenPrevious_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_RunModal_UpdateOnly_ThenPrevious_More4()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('HandlerList')]
    procedure List_RunModal_ActionUpdateOnly_ThenPrevious()
    begin
        Initialize('CA,P,P');
        Page.RunModal(Page::"XA RFW List");
        Step('closed', '');
        Observer.Finish();
    end;

    [Test]
    procedure List_RunModal_ActionUpdateOnly_ThenPrevious_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure List_RunModal_ActionUpdateOnly_ThenPrevious_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure List_RunModal_ActionUpdateOnly_ThenPrevious_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure List_RunModal_ActionUpdateOnly_ThenPrevious_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure List_OpenEdit_ActionUpdateOnly_ThenPrevious()
    var
        P: TestPage "XA RFW List";
    begin
        Initialize('CA,P,P');
        P.OpenEdit();
        DriveList(P);
        P.Close();
        Step('closed', '');
        Observer.Finish();
    end;

    [Test]
    procedure List_OpenEdit_ActionUpdateOnly_ThenPrevious_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure List_OpenEdit_ActionUpdateOnly_ThenPrevious_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure List_OpenEdit_ActionUpdateOnly_ThenPrevious_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure List_OpenEdit_ActionUpdateOnly_ThenPrevious_More4()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('HandlerList')]
    procedure List_RunModal_ActionRefill_ThenPrevious()
    begin
        Initialize('CR,P,P,N');
        Page.RunModal(Page::"XA RFW List");
        Step('closed', '');
        Observer.Finish();
    end;

    [Test]
    procedure List_RunModal_ActionRefill_ThenPrevious_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure List_RunModal_ActionRefill_ThenPrevious_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure List_RunModal_ActionRefill_ThenPrevious_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure List_RunModal_ActionRefill_ThenPrevious_More4()
    begin
        Observer.More();
    end;

}
