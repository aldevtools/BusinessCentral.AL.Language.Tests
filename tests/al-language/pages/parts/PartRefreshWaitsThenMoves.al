// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); tests/al-language-xapp-a/PartRefreshWaitsXaObjects.al (tables 77490 and 77491, walker
//   codeunit 77490, lines parts pages 77490 and 77491, hosts pages 77492 to 77495, list page 77496, hidden part page 77497),
//   PartRefreshSubscriberXaObjects.al (pages 78710 to 78712) and PartRefreshSubscriber.al (the subscriber, codeunit 69892,
//   and extensions 69890 and 69891), PartRefreshReadsXaObjects.al (pages 78713 to 78716) and PartRefreshReads.al (the manual
//   subscriber, the switches and extensions 67583 to 67585)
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
// Facts (the same on BC 27.5 and 28.5):
//   - The asked update does not stay waiting. When the host control's OnValidate or the host action returns, the part has read
//     again: OnAfterGetRecord of the cursor row, OnFindRecord('=>'), 19 rows after it, the cursor row, 20 rows before it.
//     An action also reads the cursor row once or more before that (in a host, the host's OnAfterGetRecord runs again).
//     Previous() and Next() over those rows then read nothing. The same for an update from a host control with and without
//     a refill on the plain part; with a refill under another app's extension of the host; with and without a refill under
//     one of the lines or of both; and for a top-level list's own action.
//   - A walk past the top row then held reads 20 more rows with OnNextRecord(-1), and Previous() keeps answering true.
//   - A refill to fewer rows reads all of them in the update, and Previous() on the first row then answers false.
//   - The host's OnAfterGetRecord runs again in a host action, so a refill asked there is replaced by the host's own length
//     (0) before the part reads.
//   - Every host calls SetLength, which asks CurrPage.Update(false), in its OnAfterGetRecord. A test without a later update
//     still has that one from the open.
// Subscriber and read cells (the last seven tests; BC 27.5, 28.5 and 29.0 answer the same): another app's subscriber to an
//   integration event the lines raise from OnAfterGetRecord (E<day> in the log), reads before the host's SetValue, or both.
//   - The subscriber runs once for each OnAfterGetRecord, after the page's trigger and before the lines extension's, at the
//     open, in the update and at the close. The moves over the rows held run neither a trigger nor the subscriber. Where the
//     subscriber changes nothing, the open, the update and the two Previous() without the E<day> entries are those of the
//     cells without it.
//   - The held rows keep a value the subscriber wrote: with 1 added to Allocated, the moves answer it, with no event.
//   - A read step runs nothing, and the steps after it are those of the cells without it. It reads Value and Editable of the
//     host control that is not set next (Q: PeriodLen '0', editable, before Again; QA: Again 'No', editable, before the
//     refill from PeriodLen) and Visible of the columns (the added ones No, Capacity Yes) and of the hidden part (No). The
//     reads are one step, so a difference would not name the read that caused it; none differs.
//   - The older UpdateOnly cells end after the two Previous(). The Next() that follows here (day 99) and the row the close
//     reads (99, there 98) are not compared with a cell without these facts; the refill cell's control has the same moves.
//   Not measured with these facts: a refill with the subscriber alone or the reads alone, both facts with the lines
//   extension alone, the Allocated change with the lines extension alone or with reads, OpenEdit, the plain part, the host
//   extension alone, a top-level list, First, Last and Next() onto the last row held.
// Read cells (the 21 tests from Ctl_RunModal_Refill_ to SavedValues_; BC 27.5, 28.5 and 29.0 answer the same), on a refill (PeriodLen set) and an update-only step
//   (Again set), on pages of their own:
//   - In every cell the part has read again when SetValue returns, and Previous() twice and Next() over the rows held answer
//     without a trigger or an event.
//   - Reading Value and Editable of a host control (the one then set or another, editable or read-only) and Visible of the
//     added CardPart runs nothing and changes no later step. A read-only control answers Editable No, a shown CardPart
//     Visible Yes, a hidden one No. Visible of the added columns is read only together with other facts (ReportedRun_,
//     ReportedStandard_), where the read runs nothing either.
//   - A manual subscriber runs once for each row read only while bound, after the page's OnAfterGetRecord and before the
//     lines extension's; the moves over the rows held do not run it. Without its entries the cells equal the unbound ones.
//   - The added CardPart opens also while hidden (CO). With the extensions' triggers at work the host calls it at the open and
//     in the host control's OnAfterValidate; the reads and moves are the same.
//   - A second refill reads the same rows as a single one; the lines record the cursor row of the first one (40, after the
//     open 80) when it is asked.
//   - The actions the host extension adds declare no OnAction or RunObject, so they are not on the TestPage
//     (tests/al-language/datatypes/testfield/visible/TestPageLabelControlContracts.al:140): reading their Visible
//     raises TestActionNotFound, before the first move and after the walk, with the variable false or true; the walk is not
//     affected.
//   - SaveValues: the second opening restores PeriodLen 2, the host's OnAfterGetRecord refills with it and the part reads
//     from day 101; PeriodLen answers 2, typing 3 reads from day 103, and the moves answer days 100, 97, 100.
//   Not measured with these facts: OpenEdit, the plain part, a top-level list, First, Last, Next() onto the last row held, a
//   control add-in on the CardPart and Enum variable controls (observed below, not asserted yet), a subscriber that moves the
//   open's start row, SaveValues with the other facts, Visible of an action a page extension adds, Visible of an added column
//   on its own.
// Enum and add-in cells (the tests after SavedValues_): observe form, nothing asserted yet. Each flips one of two facts of a
//   read cell it names: Enum variable controls on the host, set with an Enum value, or a BusinessChart control add-in on the
//   added CardPart. EnumAddin_ has both.
//   Not measured by them either: Option variable controls, a host call that reaches the add-in (CurrPage.<usercontrol>).
// BC versions: 27-29

// The reported lines extension's shape: OnOpenPage sets Flag, modify() hides a column while Flag, two added columns show while
// Flag (one over a variable of the extension, one over a field of Rec), OnAfterGetRecord does nothing while Flag is false.
pageextension 77690 "PAG RFW Lines Ext" extends "XA RFW Lines X"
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
pageextension 77691 "PAG RFW Host E Ext" extends "XA RFW Host E"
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
pageextension 77692 "PAG RFW Host B Ext" extends "XA RFW Host B"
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

codeunit 77693 "PAG RFW Moves Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Walker: Codeunit "XA RFW Walker";
        Script: Text;
        StepNo: Integer;
        Subscriber: Codeunit "PAG RFS Line Subscriber";
        Switches: Codeunit "PAG RFR Switches";

    local procedure Initialize(NewScript: Text)
    var
        HostRow: Record "XA RFW Host Row";
    begin
        HostRow.DeleteAll();
        HostRow.Code := 'A';
        HostRow.Insert();
        Walker.SetDays(200, 100);
        Subscriber.SetAddToAllocated(false);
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

    // CLAIM: with no update after the open (the host's OnAfterGetRecord still calls SetLength, so CurrPage.Update(false) is
    //  asked at the open), the part reads 20 rows from day 100 and 20 rows before it; Previous() twice answers true (days 99,
    //  98) and runs no trigger; the close reads the cursor row (R98).
    [Test]
    [HandlerFunctions('HandlerPlain')]
    procedure Plain_RunModal_NoUpdate_ThenPrevious()
    begin
        Initialize('P,P');
        RunModalHost(Page::"XA RFW Host");
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;N(1)=1:101;R101;N(1)=1:102;R102;N(1)=1:103;R103;N(1)=1:104;R104;N(1)=1:105;R105;N(1)=1:106;R106;N(1)=1:107;R107;N(1)=1:108;R108;N(1)=1:109;R109;N(1)=1:110;R110;N(1)=1:111;R111;N(1)=1:112;R112;N(1)=1:113;R113;N(1)=1:114;R114;N(1)=1:115;R115;N(1)=1:116;R116;N(1)=1:117;R117;N(1)=1:118;R118;N(1)=1:119;R119;R100;N(-1)=-1:99;R99;N(-1)=-1:98;R98;N(-1)=-1:97;R97;N(-1)=-1:96;R96;N(-1)=-1:95;R95;N(-1)=-1:94;R94;N(-1)=-1:93;R93;N(-1)=-1:92;R92;N(-1)=-1:91;R91;N(-1)=-1:90;R90;N(-1)=-1:89;R89;N(-1)=-1:88;R88;N(-1)=-1:87;R87;N(-1)=-1:86;R86;N(-1)=-1:85;R85;N(-1)=-1:84;R84;N(-1)=-1:83;R83;N(-1)=-1:82;R82;N(-1)=-1:81;R81;N(-1)=-1:80;R80;');
        Observer.Expect('02_P', 'Yes|99|990|297|');
        Observer.Expect('03_P', 'Yes|98|980|294|');
        Observer.Expect('04_closed', '|R98;');
        Observer.Verify();
    end;





    // CLAIM: CurrPage.Update(false) asked without a refill from a host control's OnValidate has read the part again when
    //  SetValue returns (R100, F(=>), 19 rows after, R100, 20 rows before); Previous() twice then answers true (days 99, 98)
    //  and runs no trigger.
    [Test]
    [HandlerFunctions('HandlerPlain')]
    procedure Plain_RunModal_UpdateOnly_ThenPrevious()
    begin
        Initialize('A,P,P');
        RunModalHost(Page::"XA RFW Host");
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;N(1)=1:101;R101;N(1)=1:102;R102;N(1)=1:103;R103;N(1)=1:104;R104;N(1)=1:105;R105;N(1)=1:106;R106;N(1)=1:107;R107;N(1)=1:108;R108;N(1)=1:109;R109;N(1)=1:110;R110;N(1)=1:111;R111;N(1)=1:112;R112;N(1)=1:113;R113;N(1)=1:114;R114;N(1)=1:115;R115;N(1)=1:116;R116;N(1)=1:117;R117;N(1)=1:118;R118;N(1)=1:119;R119;R100;N(-1)=-1:99;R99;N(-1)=-1:98;R98;N(-1)=-1:97;R97;N(-1)=-1:96;R96;N(-1)=-1:95;R95;N(-1)=-1:94;R94;N(-1)=-1:93;R93;N(-1)=-1:92;R92;N(-1)=-1:91;R91;N(-1)=-1:90;R90;N(-1)=-1:89;R89;N(-1)=-1:88;R88;N(-1)=-1:87;R87;N(-1)=-1:86;R86;N(-1)=-1:85;R85;N(-1)=-1:84;R84;N(-1)=-1:83;R83;N(-1)=-1:82;R82;N(-1)=-1:81;R81;N(-1)=-1:80;R80;');
        Observer.Expect('02_A', '100|1000|300|A(V):80;R100;F(=>)=Y:100;R100;N(1)=1:101;R101;N(1)=1:102;R102;N(1)=1:103;R103;N(1)=1:104;R104;N(1)=1:105;R105;N(1)=1:106;R106;N(1)=1:107;R107;N(1)=1:108;R108;N(1)=1:109;R109;N(1)=1:110;R110;N(1)=1:111;R111;N(1)=1:112;R112;N(1)=1:113;R113;N(1)=1:114;R114;N(1)=1:115;R115;N(1)=1:116;R116;N(1)=1:117;R117;N(1)=1:118;R118;N(1)=1:119;R119;R100;N(-1)=-1:99;R99;N(-1)=-1:98;R98;N(-1)=-1:97;R97;N(-1)=-1:96;R96;N(-1)=-1:95;R95;N(-1)=-1:94;R94;N(-1)=-1:93;R93;N(-1)=-1:92;R92;N(-1)=-1:91;R91;N(-1)=-1:90;R90;N(-1)=-1:89;R89;N(-1)=-1:88;R88;N(-1)=-1:87;R87;N(-1)=-1:86;R86;N(-1)=-1:85;R85;N(-1)=-1:84;R84;N(-1)=-1:83;R83;N(-1)=-1:82;R82;N(-1)=-1:81;R81;N(-1)=-1:80;R80;');
        Observer.Expect('03_P', 'Yes|99|990|297|');
        Observer.Expect('04_P', 'Yes|98|980|294|');
        Observer.Expect('05_closed', '|R98;');
        Observer.Verify();
    end;





    // CLAIM: after OpenEdit, which reads the part's rows twice, the same update from a host control reads the part again
    //  before SetValue returns, and Previous() twice answers true and runs no trigger.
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
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;N(1)=1:101;R101;N(1)=1:102;R102;N(1)=1:103;R103;N(1)=1:104;R104;N(1)=1:105;R105;N(1)=1:106;R106;N(1)=1:107;R107;N(1)=1:108;R108;N(1)=1:109;R109;N(1)=1:110;R110;N(1)=1:111;R111;N(1)=1:112;R112;N(1)=1:113;R113;N(1)=1:114;R114;N(1)=1:115;R115;N(1)=1:116;R116;N(1)=1:117;R117;N(1)=1:118;R118;N(1)=1:119;R119;R100;N(-1)=-1:99;R99;N(-1)=-1:98;R98;N(-1)=-1:97;R97;N(-1)=-1:96;R96;N(-1)=-1:95;R95;N(-1)=-1:94;R94;N(-1)=-1:93;R93;N(-1)=-1:92;R92;N(-1)=-1:91;R91;N(-1)=-1:90;R90;N(-1)=-1:89;R89;N(-1)=-1:88;R88;N(-1)=-1:87;R87;N(-1)=-1:86;R86;N(-1)=-1:85;R85;N(-1)=-1:84;R84;N(-1)=-1:83;R83;N(-1)=-1:82;R82;N(-1)=-1:81;R81;N(-1)=-1:80;R80;R100;F(=>)=Y:100;R100;N(1)=1:101;R101;N(1)=1:102;R102;N(1)=1:103;R103;N(1)=1:104;R104;N(1)=1:105;R105;N(1)=1:106;R106;N(1)=1:107;R107;N(1)=1:108;R108;N(1)=1:109;R109;N(1)=1:110;R110;N(1)=1:111;R111;N(1)=1:112;R112;N(1)=1:113;R113;N(1)=1:114;R114;N(1)=1:115;R115;N(1)=1:116;R116;N(1)=1:117;R117;N(1)=1:118;R118;N(1)=1:119;R119;R100;N(-1)=-1:99;R99;N(-1)=-1:98;R98;N(-1)=-1:97;R97;N(-1)=-1:96;R96;N(-1)=-1:95;R95;N(-1)=-1:94;R94;N(-1)=-1:93;R93;N(-1)=-1:92;R92;N(-1)=-1:91;R91;N(-1)=-1:90;R90;N(-1)=-1:89;R89;N(-1)=-1:88;R88;N(-1)=-1:87;R87;N(-1)=-1:86;R86;N(-1)=-1:85;R85;N(-1)=-1:84;R84;N(-1)=-1:83;R83;N(-1)=-1:82;R82;N(-1)=-1:81;R81;N(-1)=-1:80;R80;');
        Observer.Expect('02_A', '100|1000|300|A(V):80;R100;F(=>)=Y:100;R100;N(1)=1:101;R101;N(1)=1:102;R102;N(1)=1:103;R103;N(1)=1:104;R104;N(1)=1:105;R105;N(1)=1:106;R106;N(1)=1:107;R107;N(1)=1:108;R108;N(1)=1:109;R109;N(1)=1:110;R110;N(1)=1:111;R111;N(1)=1:112;R112;N(1)=1:113;R113;N(1)=1:114;R114;N(1)=1:115;R115;N(1)=1:116;R116;N(1)=1:117;R117;N(1)=1:118;R118;N(1)=1:119;R119;R100;N(-1)=-1:99;R99;N(-1)=-1:98;R98;N(-1)=-1:97;R97;N(-1)=-1:96;R96;N(-1)=-1:95;R95;N(-1)=-1:94;R94;N(-1)=-1:93;R93;N(-1)=-1:92;R92;N(-1)=-1:91;R91;N(-1)=-1:90;R90;N(-1)=-1:89;R89;N(-1)=-1:88;R88;N(-1)=-1:87;R87;N(-1)=-1:86;R86;N(-1)=-1:85;R85;N(-1)=-1:84;R84;N(-1)=-1:83;R83;N(-1)=-1:82;R82;N(-1)=-1:81;R81;N(-1)=-1:80;R80;');
        Observer.Expect('03_P', 'Yes|99|990|297|');
        Observer.Expect('04_P', 'Yes|98|980|294|');
        Observer.Expect('05_closed', '|R98;');
        Observer.Verify();
    end;





    // CLAIM: after the same update Next() twice answers true (days 101, 102) and runs no trigger; the close reads R102.
    [Test]
    [HandlerFunctions('HandlerPlain')]
    procedure Plain_RunModal_UpdateOnly_ThenNext()
    begin
        Initialize('A,N,N');
        RunModalHost(Page::"XA RFW Host");
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;N(1)=1:101;R101;N(1)=1:102;R102;N(1)=1:103;R103;N(1)=1:104;R104;N(1)=1:105;R105;N(1)=1:106;R106;N(1)=1:107;R107;N(1)=1:108;R108;N(1)=1:109;R109;N(1)=1:110;R110;N(1)=1:111;R111;N(1)=1:112;R112;N(1)=1:113;R113;N(1)=1:114;R114;N(1)=1:115;R115;N(1)=1:116;R116;N(1)=1:117;R117;N(1)=1:118;R118;N(1)=1:119;R119;R100;N(-1)=-1:99;R99;N(-1)=-1:98;R98;N(-1)=-1:97;R97;N(-1)=-1:96;R96;N(-1)=-1:95;R95;N(-1)=-1:94;R94;N(-1)=-1:93;R93;N(-1)=-1:92;R92;N(-1)=-1:91;R91;N(-1)=-1:90;R90;N(-1)=-1:89;R89;N(-1)=-1:88;R88;N(-1)=-1:87;R87;N(-1)=-1:86;R86;N(-1)=-1:85;R85;N(-1)=-1:84;R84;N(-1)=-1:83;R83;N(-1)=-1:82;R82;N(-1)=-1:81;R81;N(-1)=-1:80;R80;');
        Observer.Expect('02_A', '100|1000|300|A(V):80;R100;F(=>)=Y:100;R100;N(1)=1:101;R101;N(1)=1:102;R102;N(1)=1:103;R103;N(1)=1:104;R104;N(1)=1:105;R105;N(1)=1:106;R106;N(1)=1:107;R107;N(1)=1:108;R108;N(1)=1:109;R109;N(1)=1:110;R110;N(1)=1:111;R111;N(1)=1:112;R112;N(1)=1:113;R113;N(1)=1:114;R114;N(1)=1:115;R115;N(1)=1:116;R116;N(1)=1:117;R117;N(1)=1:118;R118;N(1)=1:119;R119;R100;N(-1)=-1:99;R99;N(-1)=-1:98;R98;N(-1)=-1:97;R97;N(-1)=-1:96;R96;N(-1)=-1:95;R95;N(-1)=-1:94;R94;N(-1)=-1:93;R93;N(-1)=-1:92;R92;N(-1)=-1:91;R91;N(-1)=-1:90;R90;N(-1)=-1:89;R89;N(-1)=-1:88;R88;N(-1)=-1:87;R87;N(-1)=-1:86;R86;N(-1)=-1:85;R85;N(-1)=-1:84;R84;N(-1)=-1:83;R83;N(-1)=-1:82;R82;N(-1)=-1:81;R81;N(-1)=-1:80;R80;');
        Observer.Expect('03_N', 'Yes|101|1010|303|');
        Observer.Expect('04_N', 'Yes|102|1020|306|');
        Observer.Expect('05_closed', '|R102;');
        Observer.Verify();
    end;





    // CLAIM: the update asked by a host action has read the part again when the action returns; the host's OnAfterGetRecord
    //  runs again around the action (U(G/0)), and Previous() twice answers true and runs no trigger.
    [Test]
    [HandlerFunctions('HandlerPlain')]
    procedure Plain_RunModal_ActionUpdateOnly_ThenPrevious()
    begin
        Initialize('CA,P,P');
        RunModalHost(Page::"XA RFW Host");
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;N(1)=1:101;R101;N(1)=1:102;R102;N(1)=1:103;R103;N(1)=1:104;R104;N(1)=1:105;R105;N(1)=1:106;R106;N(1)=1:107;R107;N(1)=1:108;R108;N(1)=1:109;R109;N(1)=1:110;R110;N(1)=1:111;R111;N(1)=1:112;R112;N(1)=1:113;R113;N(1)=1:114;R114;N(1)=1:115;R115;N(1)=1:116;R116;N(1)=1:117;R117;N(1)=1:118;R118;N(1)=1:119;R119;R100;N(-1)=-1:99;R99;N(-1)=-1:98;R98;N(-1)=-1:97;R97;N(-1)=-1:96;R96;N(-1)=-1:95;R95;N(-1)=-1:94;R94;N(-1)=-1:93;R93;N(-1)=-1:92;R92;N(-1)=-1:91;R91;N(-1)=-1:90;R90;N(-1)=-1:89;R89;N(-1)=-1:88;R88;N(-1)=-1:87;R87;N(-1)=-1:86;R86;N(-1)=-1:85;R85;N(-1)=-1:84;R84;N(-1)=-1:83;R83;N(-1)=-1:82;R82;N(-1)=-1:81;R81;N(-1)=-1:80;R80;');
        Observer.Expect('02_CA', '100|1000|300|R100;U(G/0):100;A(C):100;U(G/0):100;F(=)=Y:100;R100;U(G/0):100;F(=>)=Y:100;R100;N(1)=1:101;R101;N(1)=1:102;R102;N(1)=1:103;R103;N(1)=1:104;R104;N(1)=1:105;R105;N(1)=1:106;R106;N(1)=1:107;R107;N(1)=1:108;R108;N(1)=1:109;R109;N(1)=1:110;R110;N(1)=1:111;R111;N(1)=1:112;R112;N(1)=1:113;R113;N(1)=1:114;R114;N(1)=1:115;R115;N(1)=1:116;R116;N(1)=1:117;R117;N(1)=1:118;R118;N(1)=1:119;R119;R100;N(-1)=-1:99;R99;N(-1)=-1:98;R98;N(-1)=-1:97;R97;N(-1)=-1:96;R96;N(-1)=-1:95;R95;N(-1)=-1:94;R94;N(-1)=-1:93;R93;N(-1)=-1:92;R92;N(-1)=-1:91;R91;N(-1)=-1:90;R90;N(-1)=-1:89;R89;N(-1)=-1:88;R88;N(-1)=-1:87;R87;N(-1)=-1:86;R86;N(-1)=-1:85;R85;N(-1)=-1:84;R84;N(-1)=-1:83;R83;N(-1)=-1:82;R82;N(-1)=-1:81;R81;N(-1)=-1:80;R80;');
        Observer.Expect('03_P', 'Yes|99|990|297|');
        Observer.Expect('04_P', 'Yes|98|980|294|');
        Observer.Expect('05_closed', '|R98;');
        Observer.Verify();
    end;





    // CLAIM: a refill to length 2 asked by a host action is replaced by the host's own length 0 before the part reads, so the
    //  part reads one row per day; Previous() twice answers days 99 and 98 and Next() day 99, with no trigger.
    [Test]
    [HandlerFunctions('HandlerPlain')]
    procedure Plain_RunModal_ActionRefill_ThenPrevious()
    begin
        Initialize('CR,P,P,N');
        RunModalHost(Page::"XA RFW Host");
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;N(1)=1:101;R101;N(1)=1:102;R102;N(1)=1:103;R103;N(1)=1:104;R104;N(1)=1:105;R105;N(1)=1:106;R106;N(1)=1:107;R107;N(1)=1:108;R108;N(1)=1:109;R109;N(1)=1:110;R110;N(1)=1:111;R111;N(1)=1:112;R112;N(1)=1:113;R113;N(1)=1:114;R114;N(1)=1:115;R115;N(1)=1:116;R116;N(1)=1:117;R117;N(1)=1:118;R118;N(1)=1:119;R119;R100;N(-1)=-1:99;R99;N(-1)=-1:98;R98;N(-1)=-1:97;R97;N(-1)=-1:96;R96;N(-1)=-1:95;R95;N(-1)=-1:94;R94;N(-1)=-1:93;R93;N(-1)=-1:92;R92;N(-1)=-1:91;R91;N(-1)=-1:90;R90;N(-1)=-1:89;R89;N(-1)=-1:88;R88;N(-1)=-1:87;R87;N(-1)=-1:86;R86;N(-1)=-1:85;R85;N(-1)=-1:84;R84;N(-1)=-1:83;R83;N(-1)=-1:82;R82;N(-1)=-1:81;R81;N(-1)=-1:80;R80;');
        Observer.Expect('02_CR', '100|1000|300|R100;U(G/0):100;U(C/2):100;U(G/0):100;F(=)=Y:100;R100;U(G/0):100;F(=>)=Y:100;R100;N(1)=1:101;R101;N(1)=1:102;R102;N(1)=1:103;R103;N(1)=1:104;R104;N(1)=1:105;R105;N(1)=1:106;R106;N(1)=1:107;R107;N(1)=1:108;R108;N(1)=1:109;R109;N(1)=1:110;R110;N(1)=1:111;R111;N(1)=1:112;R112;N(1)=1:113;R113;N(1)=1:114;R114;N(1)=1:115;R115;N(1)=1:116;R116;N(1)=1:117;R117;N(1)=1:118;R118;N(1)=1:119;R119;R100;N(-1)=-1:99;R99;N(-1)=-1:98;R98;N(-1)=-1:97;R97;N(-1)=-1:96;R96;N(-1)=-1:95;R95;N(-1)=-1:94;R94;N(-1)=-1:93;R93;N(-1)=-1:92;R92;N(-1)=-1:91;R91;N(-1)=-1:90;R90;N(-1)=-1:89;R89;N(-1)=-1:88;R88;N(-1)=-1:87;R87;N(-1)=-1:86;R86;N(-1)=-1:85;R85;N(-1)=-1:84;R84;N(-1)=-1:83;R83;N(-1)=-1:82;R82;N(-1)=-1:81;R81;N(-1)=-1:80;R80;');
        Observer.Expect('03_P', 'Yes|99|990|297|');
        Observer.Expect('04_P', 'Yes|98|980|294|');
        Observer.Expect('05_N', 'Yes|99|990|297|');
        Observer.Expect('06_closed', '|R99;');
        Observer.Verify();
    end;





    // CLAIM: a refill to length 50 (rows 1, 51, 101, 151) reads all four rows in the update and stands on day 101; Previous()
    //  answers days 51 and 1, then false on day 1, Next() answers 51, and no move runs a trigger.
    [Test]
    [HandlerFunctions('HandlerPlain')]
    procedure Plain_RunModal_RefillFewerRows_ThenPrevious()
    begin
        Initialize('L50,P,P,P,N');
        RunModalHost(Page::"XA RFW Host");
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;N(1)=1:101;R101;N(1)=1:102;R102;N(1)=1:103;R103;N(1)=1:104;R104;N(1)=1:105;R105;N(1)=1:106;R106;N(1)=1:107;R107;N(1)=1:108;R108;N(1)=1:109;R109;N(1)=1:110;R110;N(1)=1:111;R111;N(1)=1:112;R112;N(1)=1:113;R113;N(1)=1:114;R114;N(1)=1:115;R115;N(1)=1:116;R116;N(1)=1:117;R117;N(1)=1:118;R118;N(1)=1:119;R119;R100;N(-1)=-1:99;R99;N(-1)=-1:98;R98;N(-1)=-1:97;R97;N(-1)=-1:96;R96;N(-1)=-1:95;R95;N(-1)=-1:94;R94;N(-1)=-1:93;R93;N(-1)=-1:92;R92;N(-1)=-1:91;R91;N(-1)=-1:90;R90;N(-1)=-1:89;R89;N(-1)=-1:88;R88;N(-1)=-1:87;R87;N(-1)=-1:86;R86;N(-1)=-1:85;R85;N(-1)=-1:84;R84;N(-1)=-1:83;R83;N(-1)=-1:82;R82;N(-1)=-1:81;R81;N(-1)=-1:80;R80;');
        Observer.Expect('02_L50', '101|1010|303|U(V/50):80;R100;F(=>)=Y:101;R101;N(1)=1:151;R151;N(1)=0:151;R101;N(-1)=-1:51;R51;N(-1)=-1:1;R1;N(-1)=0:1;');
        Observer.Expect('03_P', 'Yes|51|510|153|');
        Observer.Expect('04_P', 'Yes|1|10|3|');
        Observer.Expect('05_P', 'No|1|10|3|');
        Observer.Expect('06_N', 'Yes|51|510|153|');
        Observer.Expect('07_closed', '|R51;');
        Observer.Verify();
    end;





    // CLAIM: the same refill to fewer rows after OpenEdit reads all four rows in the update, and the moves answer the same
    //  with no trigger.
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
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;N(1)=1:101;R101;N(1)=1:102;R102;N(1)=1:103;R103;N(1)=1:104;R104;N(1)=1:105;R105;N(1)=1:106;R106;N(1)=1:107;R107;N(1)=1:108;R108;N(1)=1:109;R109;N(1)=1:110;R110;N(1)=1:111;R111;N(1)=1:112;R112;N(1)=1:113;R113;N(1)=1:114;R114;N(1)=1:115;R115;N(1)=1:116;R116;N(1)=1:117;R117;N(1)=1:118;R118;N(1)=1:119;R119;R100;N(-1)=-1:99;R99;N(-1)=-1:98;R98;N(-1)=-1:97;R97;N(-1)=-1:96;R96;N(-1)=-1:95;R95;N(-1)=-1:94;R94;N(-1)=-1:93;R93;N(-1)=-1:92;R92;N(-1)=-1:91;R91;N(-1)=-1:90;R90;N(-1)=-1:89;R89;N(-1)=-1:88;R88;N(-1)=-1:87;R87;N(-1)=-1:86;R86;N(-1)=-1:85;R85;N(-1)=-1:84;R84;N(-1)=-1:83;R83;N(-1)=-1:82;R82;N(-1)=-1:81;R81;N(-1)=-1:80;R80;R100;F(=>)=Y:100;R100;N(1)=1:101;R101;N(1)=1:102;R102;N(1)=1:103;R103;N(1)=1:104;R104;N(1)=1:105;R105;N(1)=1:106;R106;N(1)=1:107;R107;N(1)=1:108;R108;N(1)=1:109;R109;N(1)=1:110;R110;N(1)=1:111;R111;N(1)=1:112;R112;N(1)=1:113;R113;N(1)=1:114;R114;N(1)=1:115;R115;N(1)=1:116;R116;N(1)=1:117;R117;N(1)=1:118;R118;N(1)=1:119;R119;R100;N(-1)=-1:99;R99;N(-1)=-1:98;R98;N(-1)=-1:97;R97;N(-1)=-1:96;R96;N(-1)=-1:95;R95;N(-1)=-1:94;R94;N(-1)=-1:93;R93;N(-1)=-1:92;R92;N(-1)=-1:91;R91;N(-1)=-1:90;R90;N(-1)=-1:89;R89;N(-1)=-1:88;R88;N(-1)=-1:87;R87;N(-1)=-1:86;R86;N(-1)=-1:85;R85;N(-1)=-1:84;R84;N(-1)=-1:83;R83;N(-1)=-1:82;R82;N(-1)=-1:81;R81;N(-1)=-1:80;R80;');
        Observer.Expect('02_L50', '101|1010|303|U(V/50):80;R100;F(=>)=Y:101;R101;N(1)=1:151;R151;N(1)=0:151;R101;N(-1)=-1:51;R51;N(-1)=-1:1;R1;N(-1)=0:1;');
        Observer.Expect('03_P', 'Yes|51|510|153|');
        Observer.Expect('04_P', 'Yes|1|10|3|');
        Observer.Expect('05_P', 'No|1|10|3|');
        Observer.Expect('06_N', 'Yes|51|510|153|');
        Observer.Expect('07_closed', '|R51;');
        Observer.Verify();
    end;





    // CLAIM: after the update without a refill, Previous() keeps answering true past the top row held: from day 100 down to
    //  day 61, reading days 79 to 60 with OnNextRecord(-1); Next() then answers day 62 and runs no trigger.
    [Test]
    [HandlerFunctions('HandlerPlain')]
    procedure Plain_RunModal_UpdateOnly_WalkPastTopRow()
    begin
        Initialize('A,W61,N');
        RunModalHost(Page::"XA RFW Host");
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;N(1)=1:101;R101;N(1)=1:102;R102;N(1)=1:103;R103;N(1)=1:104;R104;N(1)=1:105;R105;N(1)=1:106;R106;N(1)=1:107;R107;N(1)=1:108;R108;N(1)=1:109;R109;N(1)=1:110;R110;N(1)=1:111;R111;N(1)=1:112;R112;N(1)=1:113;R113;N(1)=1:114;R114;N(1)=1:115;R115;N(1)=1:116;R116;N(1)=1:117;R117;N(1)=1:118;R118;N(1)=1:119;R119;R100;N(-1)=-1:99;R99;N(-1)=-1:98;R98;N(-1)=-1:97;R97;N(-1)=-1:96;R96;N(-1)=-1:95;R95;N(-1)=-1:94;R94;N(-1)=-1:93;R93;N(-1)=-1:92;R92;N(-1)=-1:91;R91;N(-1)=-1:90;R90;N(-1)=-1:89;R89;N(-1)=-1:88;R88;N(-1)=-1:87;R87;N(-1)=-1:86;R86;N(-1)=-1:85;R85;N(-1)=-1:84;R84;N(-1)=-1:83;R83;N(-1)=-1:82;R82;N(-1)=-1:81;R81;N(-1)=-1:80;R80;');
        Observer.Expect('02_A', '100|1000|300|A(V):80;R100;F(=>)=Y:100;R100;N(1)=1:101;R101;N(1)=1:102;R102;N(1)=1:103;R103;N(1)=1:104;R104;N(1)=1:105;R105;N(1)=1:106;R106;N(1)=1:107;R107;N(1)=1:108;R108;N(1)=1:109;R109;N(1)=1:110;R110;N(1)=1:111;R111;N(1)=1:112;R112;N(1)=1:113;R113;N(1)=1:114;R114;N(1)=1:115;R115;N(1)=1:116;R116;N(1)=1:117;R117;N(1)=1:118;R118;N(1)=1:119;R119;R100;N(-1)=-1:99;R99;N(-1)=-1:98;R98;N(-1)=-1:97;R97;N(-1)=-1:96;R96;N(-1)=-1:95;R95;N(-1)=-1:94;R94;N(-1)=-1:93;R93;N(-1)=-1:92;R92;N(-1)=-1:91;R91;N(-1)=-1:90;R90;N(-1)=-1:89;R89;N(-1)=-1:88;R88;N(-1)=-1:87;R87;N(-1)=-1:86;R86;N(-1)=-1:85;R85;N(-1)=-1:84;R84;N(-1)=-1:83;R83;N(-1)=-1:82;R82;N(-1)=-1:81;R81;N(-1)=-1:80;R80;');
        Observer.Expect('03_W61', 'P1:99 P1:98 P1:97 P1:96 P1:95 P1:94 P1:93 P1:92 P1:91 P1:90 P1:89 P1:88 P1:87 P1:86 P1:85 P1:84 P1:83 P1:82 P1:81 P1:80 P1:79 P1:78 P1:77 P1:76 P1:75 P1:74 P1:73 P1:72 P1:71 P1:70 P1:69 P1:68 P1:67 P1:66 P1:65 P1:64 P1:63 P1:62 P1:61 |61|610|183|N(-1)=-1:79;R79;N(-1)=-1:78;R78;N(-1)=-1:77;R77;N(-1)=-1:76;R76;N(-1)=-1:75;R75;N(-1)=-1:74;R74;N(-1)=-1:73;R73;N(-1)=-1:72;R72;N(-1)=-1:71;R71;N(-1)=-1:70;R70;N(-1)=-1:69;R69;N(-1)=-1:68;R68;N(-1)=-1:67;R67;N(-1)=-1:66;R66;N(-1)=-1:65;R65;N(-1)=-1:64;R64;N(-1)=-1:63;R63;N(-1)=-1:62;R62;N(-1)=-1:61;R61;N(-1)=-1:60;R60;');
        Observer.Expect('04_N', 'Yes|62|620|186|');
        Observer.Expect('05_closed', '|R62;');
        Observer.Verify();
    end;





    // CLAIM: after a refill to length 2, Previous() keeps answering true past the top row held: from day 101 down to day 41,
    //  reading days 59 to 21 with OnNextRecord(-1); Next() then answers day 43 and runs no trigger.
    [Test]
    [HandlerFunctions('HandlerPlain')]
    procedure Plain_RunModal_Refill_WalkPastTopRow()
    begin
        Initialize('L2,W41,N');
        RunModalHost(Page::"XA RFW Host");
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;N(1)=1:101;R101;N(1)=1:102;R102;N(1)=1:103;R103;N(1)=1:104;R104;N(1)=1:105;R105;N(1)=1:106;R106;N(1)=1:107;R107;N(1)=1:108;R108;N(1)=1:109;R109;N(1)=1:110;R110;N(1)=1:111;R111;N(1)=1:112;R112;N(1)=1:113;R113;N(1)=1:114;R114;N(1)=1:115;R115;N(1)=1:116;R116;N(1)=1:117;R117;N(1)=1:118;R118;N(1)=1:119;R119;R100;N(-1)=-1:99;R99;N(-1)=-1:98;R98;N(-1)=-1:97;R97;N(-1)=-1:96;R96;N(-1)=-1:95;R95;N(-1)=-1:94;R94;N(-1)=-1:93;R93;N(-1)=-1:92;R92;N(-1)=-1:91;R91;N(-1)=-1:90;R90;N(-1)=-1:89;R89;N(-1)=-1:88;R88;N(-1)=-1:87;R87;N(-1)=-1:86;R86;N(-1)=-1:85;R85;N(-1)=-1:84;R84;N(-1)=-1:83;R83;N(-1)=-1:82;R82;N(-1)=-1:81;R81;N(-1)=-1:80;R80;');
        Observer.Expect('02_L2', '101|1010|303|U(V/2):80;R100;F(=>)=Y:101;R101;N(1)=1:103;R103;N(1)=1:105;R105;N(1)=1:107;R107;N(1)=1:109;R109;N(1)=1:111;R111;N(1)=1:113;R113;N(1)=1:115;R115;N(1)=1:117;R117;N(1)=1:119;R119;N(1)=1:121;R121;N(1)=1:123;R123;N(1)=1:125;R125;N(1)=1:127;R127;N(1)=1:129;R129;N(1)=1:131;R131;N(1)=1:133;R133;N(1)=1:135;R135;N(1)=1:137;R137;N(1)=1:139;R139;R101;N(-1)=-1:99;R99;N(-1)=-1:97;R97;N(-1)=-1:95;R95;N(-1)=-1:93;R93;N(-1)=-1:91;R91;N(-1)=-1:89;R89;N(-1)=-1:87;R87;N(-1)=-1:85;R85;N(-1)=-1:83;R83;N(-1)=-1:81;R81;N(-1)=-1:79;R79;N(-1)=-1:77;R77;N(-1)=-1:75;R75;N(-1)=-1:73;R73;N(-1)=-1:71;R71;N(-1)=-1:69;R69;N(-1)=-1:67;R67;N(-1)=-1:65;R65;N(-1)=-1:63;R63;N(-1)=-1:61;R61;');
        Observer.Expect('03_W41', 'P1:99 P1:97 P1:95 P1:93 P1:91 P1:89 P1:87 P1:85 P1:83 P1:81 P1:79 P1:77 P1:75 P1:73 P1:71 P1:69 P1:67 P1:65 P1:63 P1:61 P1:59 P1:57 P1:55 P1:53 P1:51 P1:49 P1:47 P1:45 P1:43 P1:41 |41|410|123|N(-1)=-1:59;R59;N(-1)=-1:57;R57;N(-1)=-1:55;R55;N(-1)=-1:53;R53;N(-1)=-1:51;R51;N(-1)=-1:49;R49;N(-1)=-1:47;R47;N(-1)=-1:45;R45;N(-1)=-1:43;R43;N(-1)=-1:41;R41;N(-1)=-1:39;R39;N(-1)=-1:37;R37;N(-1)=-1:35;R35;N(-1)=-1:33;R33;N(-1)=-1:31;R31;N(-1)=-1:29;R29;N(-1)=-1:27;R27;N(-1)=-1:25;R25;N(-1)=-1:23;R23;N(-1)=-1:21;R21;');
        Observer.Expect('04_N', 'Yes|43|430|129|');
        Observer.Expect('05_closed', '|R43;');
        Observer.Verify();
    end;





    // CLAIM: after Next() twice the update reads the part again from the cursor row (day 102: 19 rows after it, 20 before it);
    //  Previous() answers day 101 and runs no trigger.
    [Test]
    [HandlerFunctions('HandlerPlain')]
    procedure Plain_RunModal_NextThenUpdateOnly_ThenPrevious()
    begin
        Initialize('N,N,A,P');
        RunModalHost(Page::"XA RFW Host");
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;N(1)=1:101;R101;N(1)=1:102;R102;N(1)=1:103;R103;N(1)=1:104;R104;N(1)=1:105;R105;N(1)=1:106;R106;N(1)=1:107;R107;N(1)=1:108;R108;N(1)=1:109;R109;N(1)=1:110;R110;N(1)=1:111;R111;N(1)=1:112;R112;N(1)=1:113;R113;N(1)=1:114;R114;N(1)=1:115;R115;N(1)=1:116;R116;N(1)=1:117;R117;N(1)=1:118;R118;N(1)=1:119;R119;R100;N(-1)=-1:99;R99;N(-1)=-1:98;R98;N(-1)=-1:97;R97;N(-1)=-1:96;R96;N(-1)=-1:95;R95;N(-1)=-1:94;R94;N(-1)=-1:93;R93;N(-1)=-1:92;R92;N(-1)=-1:91;R91;N(-1)=-1:90;R90;N(-1)=-1:89;R89;N(-1)=-1:88;R88;N(-1)=-1:87;R87;N(-1)=-1:86;R86;N(-1)=-1:85;R85;N(-1)=-1:84;R84;N(-1)=-1:83;R83;N(-1)=-1:82;R82;N(-1)=-1:81;R81;N(-1)=-1:80;R80;');
        Observer.Expect('02_N', 'Yes|101|1010|303|');
        Observer.Expect('03_N', 'Yes|102|1020|306|');
        Observer.Expect('04_A', '102|1020|306|A(V):80;R102;F(=>)=Y:102;R102;N(1)=1:103;R103;N(1)=1:104;R104;N(1)=1:105;R105;N(1)=1:106;R106;N(1)=1:107;R107;N(1)=1:108;R108;N(1)=1:109;R109;N(1)=1:110;R110;N(1)=1:111;R111;N(1)=1:112;R112;N(1)=1:113;R113;N(1)=1:114;R114;N(1)=1:115;R115;N(1)=1:116;R116;N(1)=1:117;R117;N(1)=1:118;R118;N(1)=1:119;R119;N(1)=1:120;R120;N(1)=1:121;R121;R102;N(-1)=-1:101;R101;N(-1)=-1:100;R100;N(-1)=-1:99;R99;N(-1)=-1:98;R98;N(-1)=-1:97;R97;N(-1)=-1:96;R96;N(-1)=-1:95;R95;N(-1)=-1:94;R94;N(-1)=-1:93;R93;N(-1)=-1:92;R92;N(-1)=-1:91;R91;N(-1)=-1:90;R90;N(-1)=-1:89;R89;N(-1)=-1:88;R88;N(-1)=-1:87;R87;N(-1)=-1:86;R86;N(-1)=-1:85;R85;N(-1)=-1:84;R84;N(-1)=-1:83;R83;N(-1)=-1:82;R82;');
        Observer.Expect('05_P', 'Yes|101|1010|303|');
        Observer.Expect('06_closed', '|R101;');
        Observer.Verify();
    end;





    // CLAIM: with another app's extension of the host (OnAfterValidate runs before the part reads), a refill to length 50
    //  reads all four rows in the update and the walk to day 51 and on to day 151 runs no trigger; the hidden part stays
    //  invisible.
    [Test]
    [HandlerFunctions('HandlerHostExt')]
    procedure HostExt_RunModal_Refill_ThenWalk()
    begin
        Initialize('V,L50,W51,W151');
        RunModalHost(Page::"XA RFW Host E");
        Observer.Expect('01_open', '100|1000|300|XO;O;U(G/0):0;XG;F(=><)=Y:100;R100;N(1)=1:101;R101;N(1)=1:102;R102;N(1)=1:103;R103;N(1)=1:104;R104;N(1)=1:105;R105;N(1)=1:106;R106;N(1)=1:107;R107;N(1)=1:108;R108;N(1)=1:109;R109;N(1)=1:110;R110;N(1)=1:111;R111;N(1)=1:112;R112;N(1)=1:113;R113;N(1)=1:114;R114;N(1)=1:115;R115;N(1)=1:116;R116;N(1)=1:117;R117;N(1)=1:118;R118;N(1)=1:119;R119;R100;N(-1)=-1:99;R99;N(-1)=-1:98;R98;N(-1)=-1:97;R97;N(-1)=-1:96;R96;N(-1)=-1:95;R95;N(-1)=-1:94;R94;N(-1)=-1:93;R93;N(-1)=-1:92;R92;N(-1)=-1:91;R91;N(-1)=-1:90;R90;N(-1)=-1:89;R89;N(-1)=-1:88;R88;N(-1)=-1:87;R87;N(-1)=-1:86;R86;N(-1)=-1:85;R85;N(-1)=-1:84;R84;N(-1)=-1:83;R83;N(-1)=-1:82;R82;N(-1)=-1:81;R81;N(-1)=-1:80;R80;');
        Observer.Expect('02_V', 'Yes,Yes,No|');
        Observer.Expect('03_L50', '101|1010|303|U(V/50):80;XA;R100;F(=>)=Y:101;R101;N(1)=1:151;R151;N(1)=0:151;R101;N(-1)=-1:51;R51;N(-1)=-1:1;R1;N(-1)=0:1;');
        Observer.Expect('04_W51', 'P1:51 |51|510|153|');
        Observer.Expect('05_W151', 'N1:101 N1:151 |151|1510|453|');
        Observer.Expect('06_closed', '|R151;XC;');
        Observer.Verify();
    end;





    // CLAIM: with another app's extension of the lines (its OnAfterGetRecord follows each row read), a refill to length 50
    //  reads all four rows in the update and the walk runs no trigger; the added columns stay invisible.
    [Test]
    [HandlerFunctions('HandlerLinesExt')]
    procedure LinesExt_RunModal_Refill_ThenWalk()
    begin
        Initialize('V,L50,W51,W151');
        RunModalHost(Page::"XA RFW Host L");
        Observer.Expect('01_open', '100|1000|300|O;XRO;U(G/0):0;F(=><)=Y:100;R100;XR100;N(1)=1:101;R101;XR101;N(1)=1:102;R102;XR102;N(1)=1:103;R103;XR103;N(1)=1:104;R104;XR104;N(1)=1:105;R105;XR105;N(1)=1:106;R106;XR106;N(1)=1:107;R107;XR107;N(1)=1:108;R108;XR108;N(1)=1:109;R109;XR109;N(1)=1:110;R110;XR110;N(1)=1:111;R111;XR111;N(1)=1:112;R112;XR112;N(1)=1:113;R113;XR113;N(1)=1:114;R114;XR114;N(1)=1:115;R115;XR115;N(1)=1:116;R116;XR116;N(1)=1:117;R117;XR117;N(1)=1:118;R118;XR118;N(1)=1:119;R119;XR119;R100;XR100;N(-1)=-1:99;R99;XR99;N(-1)=-1:98;R98;XR98;N(-1)=-1:97;R97;XR97;N(-1)=-1:96;R96;XR96;N(-1)=-1:95;R95;XR95;N(-1)=-1:94;R94;XR94;N(-1)=-1:93;R93;XR93;N(-1)=-1:92;R92;XR92;N(-1)=-1:91;R91;XR91;N(-1)=-1:90;R90;XR90;N(-1)=-1:89;R89;XR89;N(-1)=-1:88;R88;XR88;N(-1)=-1:87;R87;XR87;N(-1)=-1:86;R86;XR86;N(-1)=-1:85;R85;XR85;N(-1)=-1:84;R84;XR84;N(-1)=-1:83;R83;XR83;N(-1)=-1:82;R82;XR82;N(-1)=-1:81;R81;XR81;N(-1)=-1:80;R80;XR80;');
        Observer.Expect('02_V', 'Yes,Yes,No,No|');
        Observer.Expect('03_L50', '101|1010|303|U(V/50):80;R100;XR100;F(=>)=Y:101;R101;XR101;N(1)=1:151;R151;XR151;N(1)=0:151;R101;XR101;N(-1)=-1:51;R51;XR51;N(-1)=-1:1;R1;XR1;N(-1)=0:1;');
        Observer.Expect('04_W51', 'P1:51 |51|510|153|');
        Observer.Expect('05_W151', 'N1:101 N1:151 |151|1510|453|');
        Observer.Expect('06_closed', '|R151;XR151;');
        Observer.Verify();
    end;





    // CLAIM: with the lines extension, the update without a refill reads the part again before SetValue returns, and
    //  Previous() twice answers days 99 and 98 and runs no trigger.
    [Test]
    [HandlerFunctions('HandlerLinesExt')]
    procedure LinesExt_RunModal_UpdateOnly_ThenPrevious()
    begin
        Initialize('A,P,P');
        RunModalHost(Page::"XA RFW Host L");
        Observer.Expect('01_open', '100|1000|300|O;XRO;U(G/0):0;F(=><)=Y:100;R100;XR100;N(1)=1:101;R101;XR101;N(1)=1:102;R102;XR102;N(1)=1:103;R103;XR103;N(1)=1:104;R104;XR104;N(1)=1:105;R105;XR105;N(1)=1:106;R106;XR106;N(1)=1:107;R107;XR107;N(1)=1:108;R108;XR108;N(1)=1:109;R109;XR109;N(1)=1:110;R110;XR110;N(1)=1:111;R111;XR111;N(1)=1:112;R112;XR112;N(1)=1:113;R113;XR113;N(1)=1:114;R114;XR114;N(1)=1:115;R115;XR115;N(1)=1:116;R116;XR116;N(1)=1:117;R117;XR117;N(1)=1:118;R118;XR118;N(1)=1:119;R119;XR119;R100;XR100;N(-1)=-1:99;R99;XR99;N(-1)=-1:98;R98;XR98;N(-1)=-1:97;R97;XR97;N(-1)=-1:96;R96;XR96;N(-1)=-1:95;R95;XR95;N(-1)=-1:94;R94;XR94;N(-1)=-1:93;R93;XR93;N(-1)=-1:92;R92;XR92;N(-1)=-1:91;R91;XR91;N(-1)=-1:90;R90;XR90;N(-1)=-1:89;R89;XR89;N(-1)=-1:88;R88;XR88;N(-1)=-1:87;R87;XR87;N(-1)=-1:86;R86;XR86;N(-1)=-1:85;R85;XR85;N(-1)=-1:84;R84;XR84;N(-1)=-1:83;R83;XR83;N(-1)=-1:82;R82;XR82;N(-1)=-1:81;R81;XR81;N(-1)=-1:80;R80;XR80;');
        Observer.Expect('02_A', '100|1000|300|A(V):80;R100;XR100;F(=>)=Y:100;R100;XR100;N(1)=1:101;R101;XR101;N(1)=1:102;R102;XR102;N(1)=1:103;R103;XR103;N(1)=1:104;R104;XR104;N(1)=1:105;R105;XR105;N(1)=1:106;R106;XR106;N(1)=1:107;R107;XR107;N(1)=1:108;R108;XR108;N(1)=1:109;R109;XR109;N(1)=1:110;R110;XR110;N(1)=1:111;R111;XR111;N(1)=1:112;R112;XR112;N(1)=1:113;R113;XR113;N(1)=1:114;R114;XR114;N(1)=1:115;R115;XR115;N(1)=1:116;R116;XR116;N(1)=1:117;R117;XR117;N(1)=1:118;R118;XR118;N(1)=1:119;R119;XR119;R100;XR100;N(-1)=-1:99;R99;XR99;N(-1)=-1:98;R98;XR98;N(-1)=-1:97;R97;XR97;N(-1)=-1:96;R96;XR96;N(-1)=-1:95;R95;XR95;N(-1)=-1:94;R94;XR94;N(-1)=-1:93;R93;XR93;N(-1)=-1:92;R92;XR92;N(-1)=-1:91;R91;XR91;N(-1)=-1:90;R90;XR90;N(-1)=-1:89;R89;XR89;N(-1)=-1:88;R88;XR88;N(-1)=-1:87;R87;XR87;N(-1)=-1:86;R86;XR86;N(-1)=-1:85;R85;XR85;N(-1)=-1:84;R84;XR84;N(-1)=-1:83;R83;XR83;N(-1)=-1:82;R82;XR82;N(-1)=-1:81;R81;XR81;N(-1)=-1:80;R80;XR80;');
        Observer.Expect('03_P', 'Yes|99|990|297|');
        Observer.Expect('04_P', 'Yes|98|980|294|');
        Observer.Expect('05_closed', '|R98;XR98;');
        Observer.Verify();
    end;





    // CLAIM: with the extensions of the host and of the lines, a refill to length 50 reads all four rows in the update and the
    //  walk runs no trigger.
    [Test]
    [HandlerFunctions('HandlerBoth')]
    procedure Both_RunModal_Refill_ThenWalk()
    begin
        Initialize('V,L50,W51,W151');
        RunModalHost(Page::"XA RFW Host B");
        Observer.Expect('01_open', '100|1000|300|XO;O;XRO;U(G/0):0;XG;F(=><)=Y:100;R100;XR100;N(1)=1:101;R101;XR101;N(1)=1:102;R102;XR102;N(1)=1:103;R103;XR103;N(1)=1:104;R104;XR104;N(1)=1:105;R105;XR105;N(1)=1:106;R106;XR106;N(1)=1:107;R107;XR107;N(1)=1:108;R108;XR108;N(1)=1:109;R109;XR109;N(1)=1:110;R110;XR110;N(1)=1:111;R111;XR111;N(1)=1:112;R112;XR112;N(1)=1:113;R113;XR113;N(1)=1:114;R114;XR114;N(1)=1:115;R115;XR115;N(1)=1:116;R116;XR116;N(1)=1:117;R117;XR117;N(1)=1:118;R118;XR118;N(1)=1:119;R119;XR119;R100;XR100;N(-1)=-1:99;R99;XR99;N(-1)=-1:98;R98;XR98;N(-1)=-1:97;R97;XR97;N(-1)=-1:96;R96;XR96;N(-1)=-1:95;R95;XR95;N(-1)=-1:94;R94;XR94;N(-1)=-1:93;R93;XR93;N(-1)=-1:92;R92;XR92;N(-1)=-1:91;R91;XR91;N(-1)=-1:90;R90;XR90;N(-1)=-1:89;R89;XR89;N(-1)=-1:88;R88;XR88;N(-1)=-1:87;R87;XR87;N(-1)=-1:86;R86;XR86;N(-1)=-1:85;R85;XR85;N(-1)=-1:84;R84;XR84;N(-1)=-1:83;R83;XR83;N(-1)=-1:82;R82;XR82;N(-1)=-1:81;R81;XR81;N(-1)=-1:80;R80;XR80;');
        Observer.Expect('02_V', 'Yes,Yes,No,No,No|');
        Observer.Expect('03_L50', '101|1010|303|U(V/50):80;XA;R100;XR100;F(=>)=Y:101;R101;XR101;N(1)=1:151;R151;XR151;N(1)=0:151;R101;XR101;N(-1)=-1:51;R51;XR51;N(-1)=-1:1;R1;XR1;N(-1)=0:1;');
        Observer.Expect('04_W51', 'P1:51 |51|510|153|');
        Observer.Expect('05_W151', 'N1:101 N1:151 |151|1510|453|');
        Observer.Expect('06_closed', '|R151;XR151;XC;');
        Observer.Verify();
    end;





    // CLAIM: with both extensions after OpenEdit, which reads the part's rows twice, the same refill reads all four rows in
    //  the update and the walk runs no trigger.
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
        Observer.Expect('01_open', '100|1000|300|XO;O;XRO;U(G/0):0;XG;F(=><)=Y:100;R100;XR100;N(1)=1:101;R101;XR101;N(1)=1:102;R102;XR102;N(1)=1:103;R103;XR103;N(1)=1:104;R104;XR104;N(1)=1:105;R105;XR105;N(1)=1:106;R106;XR106;N(1)=1:107;R107;XR107;N(1)=1:108;R108;XR108;N(1)=1:109;R109;XR109;N(1)=1:110;R110;XR110;N(1)=1:111;R111;XR111;N(1)=1:112;R112;XR112;N(1)=1:113;R113;XR113;N(1)=1:114;R114;XR114;N(1)=1:115;R115;XR115;N(1)=1:116;R116;XR116;N(1)=1:117;R117;XR117;N(1)=1:118;R118;XR118;N(1)=1:119;R119;XR119;R100;XR100;N(-1)=-1:99;R99;XR99;N(-1)=-1:98;R98;XR98;N(-1)=-1:97;R97;XR97;N(-1)=-1:96;R96;XR96;N(-1)=-1:95;R95;XR95;N(-1)=-1:94;R94;XR94;N(-1)=-1:93;R93;XR93;N(-1)=-1:92;R92;XR92;N(-1)=-1:91;R91;XR91;N(-1)=-1:90;R90;XR90;N(-1)=-1:89;R89;XR89;N(-1)=-1:88;R88;XR88;N(-1)=-1:87;R87;XR87;N(-1)=-1:86;R86;XR86;N(-1)=-1:85;R85;XR85;N(-1)=-1:84;R84;XR84;N(-1)=-1:83;R83;XR83;N(-1)=-1:82;R82;XR82;N(-1)=-1:81;R81;XR81;N(-1)=-1:80;R80;XR80;R100;XR100;F(=>)=Y:100;R100;XR100;N(1)=1:101;R101;XR101;N(1)=1:102;R102;XR102;N(1)=1:103;R103;XR103;N(1)=1:104;R104;XR104;N(1)=1:105;R105;XR105;N(1)=1:106;R106;XR106;N(1)=1:107;R107;XR107;N(1)=1:108;R108;XR108;N(1)=1:109;R109;XR109;N(1)=1:110;R110;XR110;N(1)=1:111;R111;XR111;N(1)=1:112;R112;XR112;N(1)=1:113;R113;XR113;N(1)=1:114;R114;XR114;N(1)=1:115;R115;XR115;N(1)=1:116;R116;XR116;N(1)=1:117;R117;XR117;N(1)=1:118;R118;XR118;N(1)=1:119;R119;XR119;R100;XR100;N(-1)=-1:99;R99;XR99;N(-1)=-1:98;R98;XR98;N(-1)=-1:97;R97;XR97;N(-1)=-1:96;R96;XR96;N(-1)=-1:95;R95;XR95;N(-1)=-1:94;R94;XR94;N(-1)=-1:93;R93;XR93;N(-1)=-1:92;R92;XR92;N(-1)=-1:91;R91;XR91;N(-1)=-1:90;R90;XR90;N(-1)=-1:89;R89;XR89;N(-1)=-1:88;R88;XR88;N(-1)=-1:87;R87;XR87;N(-1)=-1:86;R86;XR86;N(-1)=-1:85;R85;XR85;N(-1)=-1:84;R84;XR84;N(-1)=-1:83;R83;XR83;N(-1)=-1:82;R82;XR82;N(-1)=-1:81;R81;XR81;N(-1)=-1:80;R80;XR80;');
        Observer.Expect('02_V', 'Yes,Yes,No,No,No|');
        Observer.Expect('03_L50', '101|1010|303|U(V/50):80;XA;R100;XR100;F(=>)=Y:101;R101;XR101;N(1)=1:151;R151;XR151;N(1)=0:151;R101;XR101;N(-1)=-1:51;R51;XR51;N(-1)=-1:1;R1;XR1;N(-1)=0:1;');
        Observer.Expect('04_W51', 'P1:51 |51|510|153|');
        Observer.Expect('05_W151', 'N1:101 N1:151 |151|1510|453|');
        Observer.Expect('06_closed', '|R151;XR151;XC;');
        Observer.Verify();
    end;





    // CLAIM: with both extensions, a refill to length 2 reads 20 rows from day 101 and 20 before it in the update; Previous()
    //  answers days 99 and 97 and Next() day 99, with no trigger.
    [Test]
    [HandlerFunctions('HandlerBoth')]
    procedure Both_RunModal_Refill_ThenPrevious()
    begin
        Initialize('L2,P,P,N');
        RunModalHost(Page::"XA RFW Host B");
        Observer.Expect('01_open', '100|1000|300|XO;O;XRO;U(G/0):0;XG;F(=><)=Y:100;R100;XR100;N(1)=1:101;R101;XR101;N(1)=1:102;R102;XR102;N(1)=1:103;R103;XR103;N(1)=1:104;R104;XR104;N(1)=1:105;R105;XR105;N(1)=1:106;R106;XR106;N(1)=1:107;R107;XR107;N(1)=1:108;R108;XR108;N(1)=1:109;R109;XR109;N(1)=1:110;R110;XR110;N(1)=1:111;R111;XR111;N(1)=1:112;R112;XR112;N(1)=1:113;R113;XR113;N(1)=1:114;R114;XR114;N(1)=1:115;R115;XR115;N(1)=1:116;R116;XR116;N(1)=1:117;R117;XR117;N(1)=1:118;R118;XR118;N(1)=1:119;R119;XR119;R100;XR100;N(-1)=-1:99;R99;XR99;N(-1)=-1:98;R98;XR98;N(-1)=-1:97;R97;XR97;N(-1)=-1:96;R96;XR96;N(-1)=-1:95;R95;XR95;N(-1)=-1:94;R94;XR94;N(-1)=-1:93;R93;XR93;N(-1)=-1:92;R92;XR92;N(-1)=-1:91;R91;XR91;N(-1)=-1:90;R90;XR90;N(-1)=-1:89;R89;XR89;N(-1)=-1:88;R88;XR88;N(-1)=-1:87;R87;XR87;N(-1)=-1:86;R86;XR86;N(-1)=-1:85;R85;XR85;N(-1)=-1:84;R84;XR84;N(-1)=-1:83;R83;XR83;N(-1)=-1:82;R82;XR82;N(-1)=-1:81;R81;XR81;N(-1)=-1:80;R80;XR80;');
        Observer.Expect('02_L2', '101|1010|303|U(V/2):80;XA;R100;XR100;F(=>)=Y:101;R101;XR101;N(1)=1:103;R103;XR103;N(1)=1:105;R105;XR105;N(1)=1:107;R107;XR107;N(1)=1:109;R109;XR109;N(1)=1:111;R111;XR111;N(1)=1:113;R113;XR113;N(1)=1:115;R115;XR115;N(1)=1:117;R117;XR117;N(1)=1:119;R119;XR119;N(1)=1:121;R121;XR121;N(1)=1:123;R123;XR123;N(1)=1:125;R125;XR125;N(1)=1:127;R127;XR127;N(1)=1:129;R129;XR129;N(1)=1:131;R131;XR131;N(1)=1:133;R133;XR133;N(1)=1:135;R135;XR135;N(1)=1:137;R137;XR137;N(1)=1:139;R139;XR139;R101;XR101;N(-1)=-1:99;R99;XR99;N(-1)=-1:97;R97;XR97;N(-1)=-1:95;R95;XR95;N(-1)=-1:93;R93;XR93;N(-1)=-1:91;R91;XR91;N(-1)=-1:89;R89;XR89;N(-1)=-1:87;R87;XR87;N(-1)=-1:85;R85;XR85;N(-1)=-1:83;R83;XR83;N(-1)=-1:81;R81;XR81;N(-1)=-1:79;R79;XR79;N(-1)=-1:77;R77;XR77;N(-1)=-1:75;R75;XR75;N(-1)=-1:73;R73;XR73;N(-1)=-1:71;R71;XR71;N(-1)=-1:69;R69;XR69;N(-1)=-1:67;R67;XR67;N(-1)=-1:65;R65;XR65;N(-1)=-1:63;R63;XR63;N(-1)=-1:61;R61;XR61;');
        Observer.Expect('03_P', 'Yes|99|990|297|');
        Observer.Expect('04_P', 'Yes|97|970|291|');
        Observer.Expect('05_N', 'Yes|99|990|297|');
        Observer.Expect('06_closed', '|R99;XR99;XC;');
        Observer.Verify();
    end;





    // CLAIM: with both extensions, the update without a refill reads the part again before SetValue returns, and Previous()
    //  twice answers days 99 and 98 and runs no trigger.
    [Test]
    [HandlerFunctions('HandlerBoth')]
    procedure Both_RunModal_UpdateOnly_ThenPrevious()
    begin
        Initialize('A,P,P');
        RunModalHost(Page::"XA RFW Host B");
        Observer.Expect('01_open', '100|1000|300|XO;O;XRO;U(G/0):0;XG;F(=><)=Y:100;R100;XR100;N(1)=1:101;R101;XR101;N(1)=1:102;R102;XR102;N(1)=1:103;R103;XR103;N(1)=1:104;R104;XR104;N(1)=1:105;R105;XR105;N(1)=1:106;R106;XR106;N(1)=1:107;R107;XR107;N(1)=1:108;R108;XR108;N(1)=1:109;R109;XR109;N(1)=1:110;R110;XR110;N(1)=1:111;R111;XR111;N(1)=1:112;R112;XR112;N(1)=1:113;R113;XR113;N(1)=1:114;R114;XR114;N(1)=1:115;R115;XR115;N(1)=1:116;R116;XR116;N(1)=1:117;R117;XR117;N(1)=1:118;R118;XR118;N(1)=1:119;R119;XR119;R100;XR100;N(-1)=-1:99;R99;XR99;N(-1)=-1:98;R98;XR98;N(-1)=-1:97;R97;XR97;N(-1)=-1:96;R96;XR96;N(-1)=-1:95;R95;XR95;N(-1)=-1:94;R94;XR94;N(-1)=-1:93;R93;XR93;N(-1)=-1:92;R92;XR92;N(-1)=-1:91;R91;XR91;N(-1)=-1:90;R90;XR90;N(-1)=-1:89;R89;XR89;N(-1)=-1:88;R88;XR88;N(-1)=-1:87;R87;XR87;N(-1)=-1:86;R86;XR86;N(-1)=-1:85;R85;XR85;N(-1)=-1:84;R84;XR84;N(-1)=-1:83;R83;XR83;N(-1)=-1:82;R82;XR82;N(-1)=-1:81;R81;XR81;N(-1)=-1:80;R80;XR80;');
        Observer.Expect('02_A', '100|1000|300|A(V):80;R100;XR100;F(=>)=Y:100;R100;XR100;N(1)=1:101;R101;XR101;N(1)=1:102;R102;XR102;N(1)=1:103;R103;XR103;N(1)=1:104;R104;XR104;N(1)=1:105;R105;XR105;N(1)=1:106;R106;XR106;N(1)=1:107;R107;XR107;N(1)=1:108;R108;XR108;N(1)=1:109;R109;XR109;N(1)=1:110;R110;XR110;N(1)=1:111;R111;XR111;N(1)=1:112;R112;XR112;N(1)=1:113;R113;XR113;N(1)=1:114;R114;XR114;N(1)=1:115;R115;XR115;N(1)=1:116;R116;XR116;N(1)=1:117;R117;XR117;N(1)=1:118;R118;XR118;N(1)=1:119;R119;XR119;R100;XR100;N(-1)=-1:99;R99;XR99;N(-1)=-1:98;R98;XR98;N(-1)=-1:97;R97;XR97;N(-1)=-1:96;R96;XR96;N(-1)=-1:95;R95;XR95;N(-1)=-1:94;R94;XR94;N(-1)=-1:93;R93;XR93;N(-1)=-1:92;R92;XR92;N(-1)=-1:91;R91;XR91;N(-1)=-1:90;R90;XR90;N(-1)=-1:89;R89;XR89;N(-1)=-1:88;R88;XR88;N(-1)=-1:87;R87;XR87;N(-1)=-1:86;R86;XR86;N(-1)=-1:85;R85;XR85;N(-1)=-1:84;R84;XR84;N(-1)=-1:83;R83;XR83;N(-1)=-1:82;R82;XR82;N(-1)=-1:81;R81;XR81;N(-1)=-1:80;R80;XR80;');
        Observer.Expect('03_P', 'Yes|99|990|297|');
        Observer.Expect('04_P', 'Yes|98|980|294|');
        Observer.Expect('05_closed', '|R98;XR98;XC;');
        Observer.Verify();
    end;





    // CLAIM: CurrPage.Update(false) asked by a top-level list's own action has read the list again when the action returns (20
    //  rows from the cursor row, 20 before it), and Previous() twice answers days 99 and 98 with no trigger.
    [Test]
    [HandlerFunctions('HandlerList')]
    procedure List_RunModal_ActionUpdateOnly_ThenPrevious()
    begin
        Initialize('CA,P,P');
        Page.RunModal(Page::"XA RFW List");
        Step('closed', '');
        Observer.Expect('01_open', '100|1000|300|O;F(=>)=Y:100;R100;N(1)=1:101;R101;N(1)=1:102;R102;N(1)=1:103;R103;N(1)=1:104;R104;N(1)=1:105;R105;N(1)=1:106;R106;N(1)=1:107;R107;N(1)=1:108;R108;N(1)=1:109;R109;N(1)=1:110;R110;N(1)=1:111;R111;N(1)=1:112;R112;N(1)=1:113;R113;N(1)=1:114;R114;N(1)=1:115;R115;N(1)=1:116;R116;N(1)=1:117;R117;N(1)=1:118;R118;N(1)=1:119;R119;R100;N(-1)=-1:99;R99;N(-1)=-1:98;R98;N(-1)=-1:97;R97;N(-1)=-1:96;R96;N(-1)=-1:95;R95;N(-1)=-1:94;R94;N(-1)=-1:93;R93;N(-1)=-1:92;R92;N(-1)=-1:91;R91;N(-1)=-1:90;R90;N(-1)=-1:89;R89;N(-1)=-1:88;R88;N(-1)=-1:87;R87;N(-1)=-1:86;R86;N(-1)=-1:85;R85;N(-1)=-1:84;R84;N(-1)=-1:83;R83;N(-1)=-1:82;R82;N(-1)=-1:81;R81;N(-1)=-1:80;R80;');
        Observer.Expect('02_CA', '100|1000|300|R100;R100;A(L):100;R100;F(=>)=Y:100;R100;N(1)=1:101;R101;N(1)=1:102;R102;N(1)=1:103;R103;N(1)=1:104;R104;N(1)=1:105;R105;N(1)=1:106;R106;N(1)=1:107;R107;N(1)=1:108;R108;N(1)=1:109;R109;N(1)=1:110;R110;N(1)=1:111;R111;N(1)=1:112;R112;N(1)=1:113;R113;N(1)=1:114;R114;N(1)=1:115;R115;N(1)=1:116;R116;N(1)=1:117;R117;N(1)=1:118;R118;N(1)=1:119;R119;R100;N(-1)=-1:99;R99;N(-1)=-1:98;R98;N(-1)=-1:97;R97;N(-1)=-1:96;R96;N(-1)=-1:95;R95;N(-1)=-1:94;R94;N(-1)=-1:93;R93;N(-1)=-1:92;R92;N(-1)=-1:91;R91;N(-1)=-1:90;R90;N(-1)=-1:89;R89;N(-1)=-1:88;R88;N(-1)=-1:87;R87;N(-1)=-1:86;R86;N(-1)=-1:85;R85;N(-1)=-1:84;R84;N(-1)=-1:83;R83;N(-1)=-1:82;R82;N(-1)=-1:81;R81;N(-1)=-1:80;R80;');
        Observer.Expect('03_P', 'Yes|99|990|297|');
        Observer.Expect('04_P', 'Yes|98|980|294|');
        Observer.Expect('05_closed', '|R98;');
        Observer.Verify();
    end;





    // CLAIM: on a list opened by OpenEdit, the update asked by the list's own action has read the list again when the action
    //  returns, and Previous() twice answers days 99 and 98 with no trigger.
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
        Observer.Expect('01_open', '100|1000|300|O;F(=><)=Y:100;R100;N(1)=1:101;R101;N(1)=1:102;R102;N(1)=1:103;R103;N(1)=1:104;R104;N(1)=1:105;R105;N(1)=1:106;R106;N(1)=1:107;R107;N(1)=1:108;R108;N(1)=1:109;R109;N(1)=1:110;R110;N(1)=1:111;R111;N(1)=1:112;R112;N(1)=1:113;R113;N(1)=1:114;R114;N(1)=1:115;R115;N(1)=1:116;R116;N(1)=1:117;R117;N(1)=1:118;R118;N(1)=1:119;R119;R100;N(-1)=-1:99;R99;N(-1)=-1:98;R98;N(-1)=-1:97;R97;N(-1)=-1:96;R96;N(-1)=-1:95;R95;N(-1)=-1:94;R94;N(-1)=-1:93;R93;N(-1)=-1:92;R92;N(-1)=-1:91;R91;N(-1)=-1:90;R90;N(-1)=-1:89;R89;N(-1)=-1:88;R88;N(-1)=-1:87;R87;N(-1)=-1:86;R86;N(-1)=-1:85;R85;N(-1)=-1:84;R84;N(-1)=-1:83;R83;N(-1)=-1:82;R82;N(-1)=-1:81;R81;N(-1)=-1:80;R80;');
        Observer.Expect('02_CA', '100|1000|300|R100;R100;A(L):100;R100;F(=>)=Y:100;R100;N(1)=1:101;R101;N(1)=1:102;R102;N(1)=1:103;R103;N(1)=1:104;R104;N(1)=1:105;R105;N(1)=1:106;R106;N(1)=1:107;R107;N(1)=1:108;R108;N(1)=1:109;R109;N(1)=1:110;R110;N(1)=1:111;R111;N(1)=1:112;R112;N(1)=1:113;R113;N(1)=1:114;R114;N(1)=1:115;R115;N(1)=1:116;R116;N(1)=1:117;R117;N(1)=1:118;R118;N(1)=1:119;R119;R100;N(-1)=-1:99;R99;N(-1)=-1:98;R98;N(-1)=-1:97;R97;N(-1)=-1:96;R96;N(-1)=-1:95;R95;N(-1)=-1:94;R94;N(-1)=-1:93;R93;N(-1)=-1:92;R92;N(-1)=-1:91;R91;N(-1)=-1:90;R90;N(-1)=-1:89;R89;N(-1)=-1:88;R88;N(-1)=-1:87;R87;N(-1)=-1:86;R86;N(-1)=-1:85;R85;N(-1)=-1:84;R84;N(-1)=-1:83;R83;N(-1)=-1:82;R82;N(-1)=-1:81;R81;N(-1)=-1:80;R80;');
        Observer.Expect('03_P', 'Yes|99|990|297|');
        Observer.Expect('04_P', 'Yes|98|980|294|');
        Observer.Expect('05_closed', '|R98;');
        Observer.Verify();
    end;





    // CLAIM: a refill to length 2 asked by a top-level list's own action stays: the list reads rows of length 2 from day 101,
    //  Previous() answers days 99 and 97 and Next() day 99, with no trigger.
    [Test]
    [HandlerFunctions('HandlerList')]
    procedure List_RunModal_ActionRefill_ThenPrevious()
    begin
        Initialize('CR,P,P,N');
        Page.RunModal(Page::"XA RFW List");
        Step('closed', '');
        Observer.Expect('01_open', '100|1000|300|O;F(=>)=Y:100;R100;N(1)=1:101;R101;N(1)=1:102;R102;N(1)=1:103;R103;N(1)=1:104;R104;N(1)=1:105;R105;N(1)=1:106;R106;N(1)=1:107;R107;N(1)=1:108;R108;N(1)=1:109;R109;N(1)=1:110;R110;N(1)=1:111;R111;N(1)=1:112;R112;N(1)=1:113;R113;N(1)=1:114;R114;N(1)=1:115;R115;N(1)=1:116;R116;N(1)=1:117;R117;N(1)=1:118;R118;N(1)=1:119;R119;R100;N(-1)=-1:99;R99;N(-1)=-1:98;R98;N(-1)=-1:97;R97;N(-1)=-1:96;R96;N(-1)=-1:95;R95;N(-1)=-1:94;R94;N(-1)=-1:93;R93;N(-1)=-1:92;R92;N(-1)=-1:91;R91;N(-1)=-1:90;R90;N(-1)=-1:89;R89;N(-1)=-1:88;R88;N(-1)=-1:87;R87;N(-1)=-1:86;R86;N(-1)=-1:85;R85;N(-1)=-1:84;R84;N(-1)=-1:83;R83;N(-1)=-1:82;R82;N(-1)=-1:81;R81;N(-1)=-1:80;R80;');
        Observer.Expect('02_CR', '101|1010|303|R100;R100;U(L/2):100;F(=>)=Y:101;R101;N(1)=1:103;R103;N(1)=1:105;R105;N(1)=1:107;R107;N(1)=1:109;R109;N(1)=1:111;R111;N(1)=1:113;R113;N(1)=1:115;R115;N(1)=1:117;R117;N(1)=1:119;R119;N(1)=1:121;R121;N(1)=1:123;R123;N(1)=1:125;R125;N(1)=1:127;R127;N(1)=1:129;R129;N(1)=1:131;R131;N(1)=1:133;R133;N(1)=1:135;R135;N(1)=1:137;R137;N(1)=1:139;R139;R101;N(-1)=-1:99;R99;N(-1)=-1:97;R97;N(-1)=-1:95;R95;N(-1)=-1:93;R93;N(-1)=-1:91;R91;N(-1)=-1:89;R89;N(-1)=-1:87;R87;N(-1)=-1:85;R85;N(-1)=-1:83;R83;N(-1)=-1:81;R81;N(-1)=-1:79;R79;N(-1)=-1:77;R77;N(-1)=-1:75;R75;N(-1)=-1:73;R73;N(-1)=-1:71;R71;N(-1)=-1:69;R69;N(-1)=-1:67;R67;N(-1)=-1:65;R65;N(-1)=-1:63;R63;N(-1)=-1:61;R61;');
        Observer.Expect('03_P', 'Yes|99|990|297|');
        Observer.Expect('04_P', 'Yes|97|970|291|');
        Observer.Expect('05_N', 'Yes|99|990|297|');
        Observer.Expect('06_closed', '|R99;');
        Observer.Verify();
    end;

    // The cells below differ from the cells with the lines extension and with both extensions above in another app's subscriber
    // to the lines' integration event (pages 78710 to 78712), in reads before the host's SetValue, or in both. A read step reads
    // Value and Editable of the host control that is not set next (Q: PeriodLen, before Again; QA: Again, before the refill from
    // PeriodLen), then Visible of the columns and, with the host extension, of the hidden part.

    local procedure CurrentSubL(var P: TestPage "XA RFS Host L"): Text
    begin
        exit(P.Lines."Day No.".Value() + '|' + P.Lines.Capacity.Value() + '|' + P.Lines.Allocated.Value());
    end;

    [TryFunction]
    local procedure TrySubL(var P: TestPage "XA RFS Host L"; Op: Text; var Value: Text)
    var
        Result: Boolean;
    begin
        case Op of
            'Q':
                Value := P.PeriodLen.Value() + '|' + Format(P.PeriodLen.Editable()) + '|' + Format(P.Lines.ExtQty.Visible()) + ',' + Format(P.Lines.ExtDay.Visible()) + ',' +
                    Format(P.Lines.Capacity.Visible());
            'A':
                Value := CurrentSubL(P);
            'P':
                begin
                    Result := P.Lines.Previous();
                    Value := Format(Result) + '|' + CurrentSubL(P);
                end;
            'N':
                begin
                    Result := P.Lines.Next();
                    Value := Format(Result) + '|' + CurrentSubL(P);
                end;
        end;
    end;

    [ModalPageHandler]
    procedure HandlerSubL(var P: TestPage "XA RFS Host L")
    var
        Op: Text;
        Value: Text;
    begin
        Step('open', CurrentSubL(P));
        foreach Op in Script.Split(',') do begin
            if Op = 'A' then
                P.Again.SetValue(true);
            if TrySubL(P, Op, Value) then
                Step(Op, Value)
            else
                Observer.ObserveError(Op);
        end;
        P.OK().Invoke();
    end;

    local procedure CurrentSubB(var P: TestPage "XA RFS Host B"): Text
    begin
        exit(P.Lines."Day No.".Value() + '|' + P.Lines.Capacity.Value() + '|' + P.Lines.Allocated.Value());
    end;

    [TryFunction]
    local procedure TrySubB(var P: TestPage "XA RFS Host B"; Op: Text; var Value: Text)
    var
        Result: Boolean;
    begin
        case Op of
            'Q':
                Value := P.PeriodLen.Value() + '|' + Format(P.PeriodLen.Editable()) + '|' + Format(P.Lines.ExtQty.Visible()) + ',' + Format(P.Lines.ExtDay.Visible()) + ',' +
                    Format(P.Lines.Capacity.Visible()) + ',' + Format(P.Side.Visible());
            'QA':
                Value := P.Again.Value() + '|' + Format(P.Again.Editable()) + '|' + Format(P.Lines.ExtQty.Visible()) + ',' + Format(P.Lines.ExtDay.Visible()) + ',' +
                    Format(P.Lines.Capacity.Visible()) + ',' + Format(P.Side.Visible());
            'A', 'L2':
                Value := CurrentSubB(P);
            'P':
                begin
                    Result := P.Lines.Previous();
                    Value := Format(Result) + '|' + CurrentSubB(P);
                end;
            'N':
                begin
                    Result := P.Lines.Next();
                    Value := Format(Result) + '|' + CurrentSubB(P);
                end;
        end;
    end;

    [ModalPageHandler]
    procedure HandlerSubB(var P: TestPage "XA RFS Host B")
    var
        Op: Text;
        Value: Text;
    begin
        Step('open', CurrentSubB(P));
        foreach Op in Script.Split(',') do begin
            if Op = 'A' then
                P.Again.SetValue(true);
            if Op = 'L2' then
                P.PeriodLen.SetValue('2');
            if TrySubB(P, Op, Value) then
                Step(Op, Value)
            else
                Observer.ObserveError(Op);
        end;
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryReadsL(var P: TestPage "XA RFW Host L"; Op: Text; var Value: Text)
    var
        Result: Boolean;
    begin
        case Op of
            'Q':
                Value := P.PeriodLen.Value() + '|' + Format(P.PeriodLen.Editable()) + '|' + Format(P.Lines.ExtQty.Visible()) + ',' + Format(P.Lines.ExtDay.Visible()) + ',' +
                    Format(P.Lines.Capacity.Visible());
            'A':
                Value := CurrentLinesExt(P);
            'P':
                begin
                    Result := P.Lines.Previous();
                    Value := Format(Result) + '|' + CurrentLinesExt(P);
                end;
            'N':
                begin
                    Result := P.Lines.Next();
                    Value := Format(Result) + '|' + CurrentLinesExt(P);
                end;
        end;
    end;

    [ModalPageHandler]
    procedure HandlerReadsL(var P: TestPage "XA RFW Host L")
    var
        Op: Text;
        Value: Text;
    begin
        Step('open', CurrentLinesExt(P));
        foreach Op in Script.Split(',') do begin
            if Op = 'A' then
                P.Again.SetValue(true);
            if TryReadsL(P, Op, Value) then
                Step(Op, Value)
            else
                Observer.ObserveError(Op);
        end;
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryReadsB(var P: TestPage "XA RFW Host B"; Op: Text; var Value: Text)
    var
        Result: Boolean;
    begin
        case Op of
            'Q':
                Value := P.PeriodLen.Value() + '|' + Format(P.PeriodLen.Editable()) + '|' + Format(P.Lines.ExtQty.Visible()) + ',' + Format(P.Lines.ExtDay.Visible()) + ',' +
                    Format(P.Lines.Capacity.Visible()) + ',' + Format(P.Side.Visible());
            'A':
                Value := CurrentBoth(P);
            'P':
                begin
                    Result := P.Lines.Previous();
                    Value := Format(Result) + '|' + CurrentBoth(P);
                end;
            'N':
                begin
                    Result := P.Lines.Next();
                    Value := Format(Result) + '|' + CurrentBoth(P);
                end;
        end;
    end;

    [ModalPageHandler]
    procedure HandlerReadsB(var P: TestPage "XA RFW Host B")
    var
        Op: Text;
        Value: Text;
    begin
        Step('open', CurrentBoth(P));
        foreach Op in Script.Split(',') do begin
            if Op = 'A' then
                P.Again.SetValue(true);
            if TryReadsB(P, Op, Value) then
                Step(Op, Value)
            else
                Observer.ObserveError(Op);
        end;
        P.OK().Invoke();
    end;

    // CLAIM: with the lines extension and the subscriber, the subscriber runs once per row read, after the page's OnAfterGetRecord and
    //  before the extension's, at the open and in the update; Previous() twice and Next() answer days 99, 98, 99 with no trigger.
    [Test]
    [HandlerFunctions('HandlerSubL')]
    procedure LinesExtSub_RunModal_UpdateOnly_SubscriberRunsPerRowRead_NoTriggerOnMoves()
    begin
        Initialize('A,P,P,N');
        RunModalHost(Page::"XA RFS Host L");
        Observer.Expect('01_open', '100|1000|300|O;XRO;U(G/0):0;F(=><)=Y:100;R100;E100;XR100;N(1)=1:101;R101;E101;XR101;N(1)=1:102;R102;E102;XR102;N(1)=1:103;R103;E103;XR103;N(1)=1:104;R104;E104;XR104;N(1)=1:105;R105;E105;XR105;N(1)=1:106;R106;E106;XR106;N(1)=1:107;R107;E107;XR107;N(1)=1:108;R108;E108;XR108;N(1)=1:109;R109;E109;XR109;N(1)=1:110;R110;E110;XR110;N(1)=1:111;R111;E111;XR111;N(1)=1:112;R112;E112;XR112;N(1)=1:113;R113;E113;XR113;N(1)=1:114;R114;E114;XR114;N(1)=1:115;R115;E115;XR115;N(1)=1:116;R116;E116;XR116;N(1)=1:117;R117;E117;XR117;N(1)=1:118;R118;E118;XR118;N(1)=1:119;R119;E119;XR119;R100;E100;XR100;N(-1)=-1:99;R99;E99;XR99;N(-1)=-1:98;R98;E98;XR98;N(-1)=-1:97;R97;E97;XR97;N(-1)=-1:96;R96;E96;XR96;N(-1)=-1:95;R95;E95;XR95;N(-1)=-1:94;R94;E94;XR94;N(-1)=-1:93;R93;E93;XR93;N(-1)=-1:92;R92;E92;XR92;N(-1)=-1:91;R91;E91;XR91;N(-1)=-1:90;R90;E90;XR90;N(-1)=-1:89;R89;E89;XR89;N(-1)=-1:88;R88;E88;XR88;N(-1)=-1:87;R87;E87;XR87;N(-1)=-1:86;R86;E86;XR86;N(-1)=-1:85;R85;E85;XR85;N(-1)=-1:84;R84;E84;XR84;N(-1)=-1:83;R83;E83;XR83;N(-1)=-1:82;R82;E82;XR82;N(-1)=-1:81;R81;E81;XR81;N(-1)=-1:80;R80;E80;XR80;');
        Observer.Expect('02_A', '100|1000|300|A(V):80;R100;E100;XR100;F(=>)=Y:100;R100;E100;XR100;N(1)=1:101;R101;E101;XR101;N(1)=1:102;R102;E102;XR102;N(1)=1:103;R103;E103;XR103;N(1)=1:104;R104;E104;XR104;N(1)=1:105;R105;E105;XR105;N(1)=1:106;R106;E106;XR106;N(1)=1:107;R107;E107;XR107;N(1)=1:108;R108;E108;XR108;N(1)=1:109;R109;E109;XR109;N(1)=1:110;R110;E110;XR110;N(1)=1:111;R111;E111;XR111;N(1)=1:112;R112;E112;XR112;N(1)=1:113;R113;E113;XR113;N(1)=1:114;R114;E114;XR114;N(1)=1:115;R115;E115;XR115;N(1)=1:116;R116;E116;XR116;N(1)=1:117;R117;E117;XR117;N(1)=1:118;R118;E118;XR118;N(1)=1:119;R119;E119;XR119;R100;E100;XR100;N(-1)=-1:99;R99;E99;XR99;N(-1)=-1:98;R98;E98;XR98;N(-1)=-1:97;R97;E97;XR97;N(-1)=-1:96;R96;E96;XR96;N(-1)=-1:95;R95;E95;XR95;N(-1)=-1:94;R94;E94;XR94;N(-1)=-1:93;R93;E93;XR93;N(-1)=-1:92;R92;E92;XR92;N(-1)=-1:91;R91;E91;XR91;N(-1)=-1:90;R90;E90;XR90;N(-1)=-1:89;R89;E89;XR89;N(-1)=-1:88;R88;E88;XR88;N(-1)=-1:87;R87;E87;XR87;N(-1)=-1:86;R86;E86;XR86;N(-1)=-1:85;R85;E85;XR85;N(-1)=-1:84;R84;E84;XR84;N(-1)=-1:83;R83;E83;XR83;N(-1)=-1:82;R82;E82;XR82;N(-1)=-1:81;R81;E81;XR81;N(-1)=-1:80;R80;E80;XR80;');
        Observer.Expect('03_P', 'Yes|99|990|297|');
        Observer.Expect('04_P', 'Yes|98|980|294|');
        Observer.Expect('05_N', 'Yes|99|990|297|');
        Observer.Expect('06_closed', '|R99;E99;XR99;');
        Observer.Verify();
    end;

    // CLAIM: with both extensions and the subscriber, the subscriber runs once per row read, at the open and in the update; Previous()
    //  twice and Next() answer days 99, 98, 99 with no trigger and no event.
    [Test]
    [HandlerFunctions('HandlerSubB')]
    procedure BothSub_RunModal_UpdateOnly_SubscriberRunsPerRowRead_NoTriggerOnMoves()
    begin
        Initialize('A,P,P,N');
        RunModalHost(Page::"XA RFS Host B");
        Observer.Expect('01_open', '100|1000|300|XO;O;XRO;U(G/0):0;XG;F(=><)=Y:100;R100;E100;XR100;N(1)=1:101;R101;E101;XR101;N(1)=1:102;R102;E102;XR102;N(1)=1:103;R103;E103;XR103;N(1)=1:104;R104;E104;XR104;N(1)=1:105;R105;E105;XR105;N(1)=1:106;R106;E106;XR106;N(1)=1:107;R107;E107;XR107;N(1)=1:108;R108;E108;XR108;N(1)=1:109;R109;E109;XR109;N(1)=1:110;R110;E110;XR110;N(1)=1:111;R111;E111;XR111;N(1)=1:112;R112;E112;XR112;N(1)=1:113;R113;E113;XR113;N(1)=1:114;R114;E114;XR114;N(1)=1:115;R115;E115;XR115;N(1)=1:116;R116;E116;XR116;N(1)=1:117;R117;E117;XR117;N(1)=1:118;R118;E118;XR118;N(1)=1:119;R119;E119;XR119;R100;E100;XR100;N(-1)=-1:99;R99;E99;XR99;N(-1)=-1:98;R98;E98;XR98;N(-1)=-1:97;R97;E97;XR97;N(-1)=-1:96;R96;E96;XR96;N(-1)=-1:95;R95;E95;XR95;N(-1)=-1:94;R94;E94;XR94;N(-1)=-1:93;R93;E93;XR93;N(-1)=-1:92;R92;E92;XR92;N(-1)=-1:91;R91;E91;XR91;N(-1)=-1:90;R90;E90;XR90;N(-1)=-1:89;R89;E89;XR89;N(-1)=-1:88;R88;E88;XR88;N(-1)=-1:87;R87;E87;XR87;N(-1)=-1:86;R86;E86;XR86;N(-1)=-1:85;R85;E85;XR85;N(-1)=-1:84;R84;E84;XR84;N(-1)=-1:83;R83;E83;XR83;N(-1)=-1:82;R82;E82;XR82;N(-1)=-1:81;R81;E81;XR81;N(-1)=-1:80;R80;E80;XR80;');
        Observer.Expect('02_A', '100|1000|300|A(V):80;R100;E100;XR100;F(=>)=Y:100;R100;E100;XR100;N(1)=1:101;R101;E101;XR101;N(1)=1:102;R102;E102;XR102;N(1)=1:103;R103;E103;XR103;N(1)=1:104;R104;E104;XR104;N(1)=1:105;R105;E105;XR105;N(1)=1:106;R106;E106;XR106;N(1)=1:107;R107;E107;XR107;N(1)=1:108;R108;E108;XR108;N(1)=1:109;R109;E109;XR109;N(1)=1:110;R110;E110;XR110;N(1)=1:111;R111;E111;XR111;N(1)=1:112;R112;E112;XR112;N(1)=1:113;R113;E113;XR113;N(1)=1:114;R114;E114;XR114;N(1)=1:115;R115;E115;XR115;N(1)=1:116;R116;E116;XR116;N(1)=1:117;R117;E117;XR117;N(1)=1:118;R118;E118;XR118;N(1)=1:119;R119;E119;XR119;R100;E100;XR100;N(-1)=-1:99;R99;E99;XR99;N(-1)=-1:98;R98;E98;XR98;N(-1)=-1:97;R97;E97;XR97;N(-1)=-1:96;R96;E96;XR96;N(-1)=-1:95;R95;E95;XR95;N(-1)=-1:94;R94;E94;XR94;N(-1)=-1:93;R93;E93;XR93;N(-1)=-1:92;R92;E92;XR92;N(-1)=-1:91;R91;E91;XR91;N(-1)=-1:90;R90;E90;XR90;N(-1)=-1:89;R89;E89;XR89;N(-1)=-1:88;R88;E88;XR88;N(-1)=-1:87;R87;E87;XR87;N(-1)=-1:86;R86;E86;XR86;N(-1)=-1:85;R85;E85;XR85;N(-1)=-1:84;R84;E84;XR84;N(-1)=-1:83;R83;E83;XR83;N(-1)=-1:82;R82;E82;XR82;N(-1)=-1:81;R81;E81;XR81;N(-1)=-1:80;R80;E80;XR80;');
        Observer.Expect('03_P', 'Yes|99|990|297|');
        Observer.Expect('04_P', 'Yes|98|980|294|');
        Observer.Expect('05_N', 'Yes|99|990|297|');
        Observer.Expect('06_closed', '|R99;E99;XR99;XC;');
        Observer.Verify();
    end;

    // CLAIM: with the lines extension, reading PeriodLen's Value and Editable and the columns' Visible before the update runs nothing;
    //  the update reads the part again, and Previous() twice and Next() answer days 99, 98, 99 with no trigger.
    [Test]
    [HandlerFunctions('HandlerReadsL')]
    procedure LinesExtReads_RunModal_UpdateOnly_ReadsRunNothing_NoTriggerOnMoves()
    begin
        Initialize('Q,A,P,P,N');
        RunModalHost(Page::"XA RFW Host L");
        Observer.Expect('01_open', '100|1000|300|O;XRO;U(G/0):0;F(=><)=Y:100;R100;XR100;N(1)=1:101;R101;XR101;N(1)=1:102;R102;XR102;N(1)=1:103;R103;XR103;N(1)=1:104;R104;XR104;N(1)=1:105;R105;XR105;N(1)=1:106;R106;XR106;N(1)=1:107;R107;XR107;N(1)=1:108;R108;XR108;N(1)=1:109;R109;XR109;N(1)=1:110;R110;XR110;N(1)=1:111;R111;XR111;N(1)=1:112;R112;XR112;N(1)=1:113;R113;XR113;N(1)=1:114;R114;XR114;N(1)=1:115;R115;XR115;N(1)=1:116;R116;XR116;N(1)=1:117;R117;XR117;N(1)=1:118;R118;XR118;N(1)=1:119;R119;XR119;R100;XR100;N(-1)=-1:99;R99;XR99;N(-1)=-1:98;R98;XR98;N(-1)=-1:97;R97;XR97;N(-1)=-1:96;R96;XR96;N(-1)=-1:95;R95;XR95;N(-1)=-1:94;R94;XR94;N(-1)=-1:93;R93;XR93;N(-1)=-1:92;R92;XR92;N(-1)=-1:91;R91;XR91;N(-1)=-1:90;R90;XR90;N(-1)=-1:89;R89;XR89;N(-1)=-1:88;R88;XR88;N(-1)=-1:87;R87;XR87;N(-1)=-1:86;R86;XR86;N(-1)=-1:85;R85;XR85;N(-1)=-1:84;R84;XR84;N(-1)=-1:83;R83;XR83;N(-1)=-1:82;R82;XR82;N(-1)=-1:81;R81;XR81;N(-1)=-1:80;R80;XR80;');
        Observer.Expect('02_Q', '0|Yes|No,No,Yes|');
        Observer.Expect('03_A', '100|1000|300|A(V):80;R100;XR100;F(=>)=Y:100;R100;XR100;N(1)=1:101;R101;XR101;N(1)=1:102;R102;XR102;N(1)=1:103;R103;XR103;N(1)=1:104;R104;XR104;N(1)=1:105;R105;XR105;N(1)=1:106;R106;XR106;N(1)=1:107;R107;XR107;N(1)=1:108;R108;XR108;N(1)=1:109;R109;XR109;N(1)=1:110;R110;XR110;N(1)=1:111;R111;XR111;N(1)=1:112;R112;XR112;N(1)=1:113;R113;XR113;N(1)=1:114;R114;XR114;N(1)=1:115;R115;XR115;N(1)=1:116;R116;XR116;N(1)=1:117;R117;XR117;N(1)=1:118;R118;XR118;N(1)=1:119;R119;XR119;R100;XR100;N(-1)=-1:99;R99;XR99;N(-1)=-1:98;R98;XR98;N(-1)=-1:97;R97;XR97;N(-1)=-1:96;R96;XR96;N(-1)=-1:95;R95;XR95;N(-1)=-1:94;R94;XR94;N(-1)=-1:93;R93;XR93;N(-1)=-1:92;R92;XR92;N(-1)=-1:91;R91;XR91;N(-1)=-1:90;R90;XR90;N(-1)=-1:89;R89;XR89;N(-1)=-1:88;R88;XR88;N(-1)=-1:87;R87;XR87;N(-1)=-1:86;R86;XR86;N(-1)=-1:85;R85;XR85;N(-1)=-1:84;R84;XR84;N(-1)=-1:83;R83;XR83;N(-1)=-1:82;R82;XR82;N(-1)=-1:81;R81;XR81;N(-1)=-1:80;R80;XR80;');
        Observer.Expect('04_P', 'Yes|99|990|297|');
        Observer.Expect('05_P', 'Yes|98|980|294|');
        Observer.Expect('06_N', 'Yes|99|990|297|');
        Observer.Expect('07_closed', '|R99;XR99;');
        Observer.Verify();
    end;

    // CLAIM: with both extensions, reading PeriodLen's Value and Editable and the Visible of the columns and the hidden part before the
    //  update runs nothing; Previous() twice and Next() then answer days 99, 98, 99 with no trigger.
    [Test]
    [HandlerFunctions('HandlerReadsB')]
    procedure BothReads_RunModal_UpdateOnly_ReadsRunNothing_NoTriggerOnMoves()
    begin
        Initialize('Q,A,P,P,N');
        RunModalHost(Page::"XA RFW Host B");
        Observer.Expect('01_open', '100|1000|300|XO;O;XRO;U(G/0):0;XG;F(=><)=Y:100;R100;XR100;N(1)=1:101;R101;XR101;N(1)=1:102;R102;XR102;N(1)=1:103;R103;XR103;N(1)=1:104;R104;XR104;N(1)=1:105;R105;XR105;N(1)=1:106;R106;XR106;N(1)=1:107;R107;XR107;N(1)=1:108;R108;XR108;N(1)=1:109;R109;XR109;N(1)=1:110;R110;XR110;N(1)=1:111;R111;XR111;N(1)=1:112;R112;XR112;N(1)=1:113;R113;XR113;N(1)=1:114;R114;XR114;N(1)=1:115;R115;XR115;N(1)=1:116;R116;XR116;N(1)=1:117;R117;XR117;N(1)=1:118;R118;XR118;N(1)=1:119;R119;XR119;R100;XR100;N(-1)=-1:99;R99;XR99;N(-1)=-1:98;R98;XR98;N(-1)=-1:97;R97;XR97;N(-1)=-1:96;R96;XR96;N(-1)=-1:95;R95;XR95;N(-1)=-1:94;R94;XR94;N(-1)=-1:93;R93;XR93;N(-1)=-1:92;R92;XR92;N(-1)=-1:91;R91;XR91;N(-1)=-1:90;R90;XR90;N(-1)=-1:89;R89;XR89;N(-1)=-1:88;R88;XR88;N(-1)=-1:87;R87;XR87;N(-1)=-1:86;R86;XR86;N(-1)=-1:85;R85;XR85;N(-1)=-1:84;R84;XR84;N(-1)=-1:83;R83;XR83;N(-1)=-1:82;R82;XR82;N(-1)=-1:81;R81;XR81;N(-1)=-1:80;R80;XR80;');
        Observer.Expect('02_Q', '0|Yes|No,No,Yes,No|');
        Observer.Expect('03_A', '100|1000|300|A(V):80;R100;XR100;F(=>)=Y:100;R100;XR100;N(1)=1:101;R101;XR101;N(1)=1:102;R102;XR102;N(1)=1:103;R103;XR103;N(1)=1:104;R104;XR104;N(1)=1:105;R105;XR105;N(1)=1:106;R106;XR106;N(1)=1:107;R107;XR107;N(1)=1:108;R108;XR108;N(1)=1:109;R109;XR109;N(1)=1:110;R110;XR110;N(1)=1:111;R111;XR111;N(1)=1:112;R112;XR112;N(1)=1:113;R113;XR113;N(1)=1:114;R114;XR114;N(1)=1:115;R115;XR115;N(1)=1:116;R116;XR116;N(1)=1:117;R117;XR117;N(1)=1:118;R118;XR118;N(1)=1:119;R119;XR119;R100;XR100;N(-1)=-1:99;R99;XR99;N(-1)=-1:98;R98;XR98;N(-1)=-1:97;R97;XR97;N(-1)=-1:96;R96;XR96;N(-1)=-1:95;R95;XR95;N(-1)=-1:94;R94;XR94;N(-1)=-1:93;R93;XR93;N(-1)=-1:92;R92;XR92;N(-1)=-1:91;R91;XR91;N(-1)=-1:90;R90;XR90;N(-1)=-1:89;R89;XR89;N(-1)=-1:88;R88;XR88;N(-1)=-1:87;R87;XR87;N(-1)=-1:86;R86;XR86;N(-1)=-1:85;R85;XR85;N(-1)=-1:84;R84;XR84;N(-1)=-1:83;R83;XR83;N(-1)=-1:82;R82;XR82;N(-1)=-1:81;R81;XR81;N(-1)=-1:80;R80;XR80;');
        Observer.Expect('04_P', 'Yes|99|990|297|');
        Observer.Expect('05_P', 'Yes|98|980|294|');
        Observer.Expect('06_N', 'Yes|99|990|297|');
        Observer.Expect('07_closed', '|R99;XR99;XC;');
        Observer.Verify();
    end;

    // CLAIM: a value the subscriber wrote to the row (Allocated plus 1) is shown after the open and after the update, and the held rows
    //  keep it: Previous() twice and Next() answer 298, 295 and 298 with no trigger and no event.
    [Test]
    [HandlerFunctions('HandlerSubB')]
    procedure BothSubSets_RunModal_UpdateOnly_HeldRowsKeepSubscriberValue()
    begin
        Initialize('A,P,P,N');
        Subscriber.SetAddToAllocated(true);
        RunModalHost(Page::"XA RFS Host B");
        Observer.Expect('01_open', '100|1000|301|XO;O;XRO;U(G/0):0;XG;F(=><)=Y:100;R100;E100;XR100;N(1)=1:101;R101;E101;XR101;N(1)=1:102;R102;E102;XR102;N(1)=1:103;R103;E103;XR103;N(1)=1:104;R104;E104;XR104;N(1)=1:105;R105;E105;XR105;N(1)=1:106;R106;E106;XR106;N(1)=1:107;R107;E107;XR107;N(1)=1:108;R108;E108;XR108;N(1)=1:109;R109;E109;XR109;N(1)=1:110;R110;E110;XR110;N(1)=1:111;R111;E111;XR111;N(1)=1:112;R112;E112;XR112;N(1)=1:113;R113;E113;XR113;N(1)=1:114;R114;E114;XR114;N(1)=1:115;R115;E115;XR115;N(1)=1:116;R116;E116;XR116;N(1)=1:117;R117;E117;XR117;N(1)=1:118;R118;E118;XR118;N(1)=1:119;R119;E119;XR119;R100;E100;XR100;N(-1)=-1:99;R99;E99;XR99;N(-1)=-1:98;R98;E98;XR98;N(-1)=-1:97;R97;E97;XR97;N(-1)=-1:96;R96;E96;XR96;N(-1)=-1:95;R95;E95;XR95;N(-1)=-1:94;R94;E94;XR94;N(-1)=-1:93;R93;E93;XR93;N(-1)=-1:92;R92;E92;XR92;N(-1)=-1:91;R91;E91;XR91;N(-1)=-1:90;R90;E90;XR90;N(-1)=-1:89;R89;E89;XR89;N(-1)=-1:88;R88;E88;XR88;N(-1)=-1:87;R87;E87;XR87;N(-1)=-1:86;R86;E86;XR86;N(-1)=-1:85;R85;E85;XR85;N(-1)=-1:84;R84;E84;XR84;N(-1)=-1:83;R83;E83;XR83;N(-1)=-1:82;R82;E82;XR82;N(-1)=-1:81;R81;E81;XR81;N(-1)=-1:80;R80;E80;XR80;');
        Observer.Expect('02_A', '100|1000|301|A(V):80;R100;E100;XR100;F(=>)=Y:100;R100;E100;XR100;N(1)=1:101;R101;E101;XR101;N(1)=1:102;R102;E102;XR102;N(1)=1:103;R103;E103;XR103;N(1)=1:104;R104;E104;XR104;N(1)=1:105;R105;E105;XR105;N(1)=1:106;R106;E106;XR106;N(1)=1:107;R107;E107;XR107;N(1)=1:108;R108;E108;XR108;N(1)=1:109;R109;E109;XR109;N(1)=1:110;R110;E110;XR110;N(1)=1:111;R111;E111;XR111;N(1)=1:112;R112;E112;XR112;N(1)=1:113;R113;E113;XR113;N(1)=1:114;R114;E114;XR114;N(1)=1:115;R115;E115;XR115;N(1)=1:116;R116;E116;XR116;N(1)=1:117;R117;E117;XR117;N(1)=1:118;R118;E118;XR118;N(1)=1:119;R119;E119;XR119;R100;E100;XR100;N(-1)=-1:99;R99;E99;XR99;N(-1)=-1:98;R98;E98;XR98;N(-1)=-1:97;R97;E97;XR97;N(-1)=-1:96;R96;E96;XR96;N(-1)=-1:95;R95;E95;XR95;N(-1)=-1:94;R94;E94;XR94;N(-1)=-1:93;R93;E93;XR93;N(-1)=-1:92;R92;E92;XR92;N(-1)=-1:91;R91;E91;XR91;N(-1)=-1:90;R90;E90;XR90;N(-1)=-1:89;R89;E89;XR89;N(-1)=-1:88;R88;E88;XR88;N(-1)=-1:87;R87;E87;XR87;N(-1)=-1:86;R86;E86;XR86;N(-1)=-1:85;R85;E85;XR85;N(-1)=-1:84;R84;E84;XR84;N(-1)=-1:83;R83;E83;XR83;N(-1)=-1:82;R82;E82;XR82;N(-1)=-1:81;R81;E81;XR81;N(-1)=-1:80;R80;E80;XR80;');
        Observer.Expect('03_P', 'Yes|99|990|298|');
        Observer.Expect('04_P', 'Yes|98|980|295|');
        Observer.Expect('05_N', 'Yes|99|990|298|');
        Observer.Expect('06_closed', '|R99;E99;XR99;XC;');
        Observer.Verify();
    end;

    // CLAIM: with both extensions, the subscriber and the reads before the update, the reads run nothing, the subscriber runs once per
    //  row read, and Previous() twice and Next() answer days 99, 98, 99 with no trigger and no event.
    [Test]
    [HandlerFunctions('HandlerSubB')]
    procedure BothSubReads_RunModal_UpdateOnly_ReadsRunNothing_NoTriggerOnMoves()
    begin
        Initialize('Q,A,P,P,N');
        RunModalHost(Page::"XA RFS Host B");
        Observer.Expect('01_open', '100|1000|300|XO;O;XRO;U(G/0):0;XG;F(=><)=Y:100;R100;E100;XR100;N(1)=1:101;R101;E101;XR101;N(1)=1:102;R102;E102;XR102;N(1)=1:103;R103;E103;XR103;N(1)=1:104;R104;E104;XR104;N(1)=1:105;R105;E105;XR105;N(1)=1:106;R106;E106;XR106;N(1)=1:107;R107;E107;XR107;N(1)=1:108;R108;E108;XR108;N(1)=1:109;R109;E109;XR109;N(1)=1:110;R110;E110;XR110;N(1)=1:111;R111;E111;XR111;N(1)=1:112;R112;E112;XR112;N(1)=1:113;R113;E113;XR113;N(1)=1:114;R114;E114;XR114;N(1)=1:115;R115;E115;XR115;N(1)=1:116;R116;E116;XR116;N(1)=1:117;R117;E117;XR117;N(1)=1:118;R118;E118;XR118;N(1)=1:119;R119;E119;XR119;R100;E100;XR100;N(-1)=-1:99;R99;E99;XR99;N(-1)=-1:98;R98;E98;XR98;N(-1)=-1:97;R97;E97;XR97;N(-1)=-1:96;R96;E96;XR96;N(-1)=-1:95;R95;E95;XR95;N(-1)=-1:94;R94;E94;XR94;N(-1)=-1:93;R93;E93;XR93;N(-1)=-1:92;R92;E92;XR92;N(-1)=-1:91;R91;E91;XR91;N(-1)=-1:90;R90;E90;XR90;N(-1)=-1:89;R89;E89;XR89;N(-1)=-1:88;R88;E88;XR88;N(-1)=-1:87;R87;E87;XR87;N(-1)=-1:86;R86;E86;XR86;N(-1)=-1:85;R85;E85;XR85;N(-1)=-1:84;R84;E84;XR84;N(-1)=-1:83;R83;E83;XR83;N(-1)=-1:82;R82;E82;XR82;N(-1)=-1:81;R81;E81;XR81;N(-1)=-1:80;R80;E80;XR80;');
        Observer.Expect('02_Q', '0|Yes|No,No,Yes,No|');
        Observer.Expect('03_A', '100|1000|300|A(V):80;R100;E100;XR100;F(=>)=Y:100;R100;E100;XR100;N(1)=1:101;R101;E101;XR101;N(1)=1:102;R102;E102;XR102;N(1)=1:103;R103;E103;XR103;N(1)=1:104;R104;E104;XR104;N(1)=1:105;R105;E105;XR105;N(1)=1:106;R106;E106;XR106;N(1)=1:107;R107;E107;XR107;N(1)=1:108;R108;E108;XR108;N(1)=1:109;R109;E109;XR109;N(1)=1:110;R110;E110;XR110;N(1)=1:111;R111;E111;XR111;N(1)=1:112;R112;E112;XR112;N(1)=1:113;R113;E113;XR113;N(1)=1:114;R114;E114;XR114;N(1)=1:115;R115;E115;XR115;N(1)=1:116;R116;E116;XR116;N(1)=1:117;R117;E117;XR117;N(1)=1:118;R118;E118;XR118;N(1)=1:119;R119;E119;XR119;R100;E100;XR100;N(-1)=-1:99;R99;E99;XR99;N(-1)=-1:98;R98;E98;XR98;N(-1)=-1:97;R97;E97;XR97;N(-1)=-1:96;R96;E96;XR96;N(-1)=-1:95;R95;E95;XR95;N(-1)=-1:94;R94;E94;XR94;N(-1)=-1:93;R93;E93;XR93;N(-1)=-1:92;R92;E92;XR92;N(-1)=-1:91;R91;E91;XR91;N(-1)=-1:90;R90;E90;XR90;N(-1)=-1:89;R89;E89;XR89;N(-1)=-1:88;R88;E88;XR88;N(-1)=-1:87;R87;E87;XR87;N(-1)=-1:86;R86;E86;XR86;N(-1)=-1:85;R85;E85;XR85;N(-1)=-1:84;R84;E84;XR84;N(-1)=-1:83;R83;E83;XR83;N(-1)=-1:82;R82;E82;XR82;N(-1)=-1:81;R81;E81;XR81;N(-1)=-1:80;R80;E80;XR80;');
        Observer.Expect('04_P', 'Yes|99|990|297|');
        Observer.Expect('05_P', 'Yes|98|980|294|');
        Observer.Expect('06_N', 'Yes|99|990|297|');
        Observer.Expect('07_closed', '|R99;E99;XR99;XC;');
        Observer.Verify();
    end;

    // CLAIM: with both extensions, the subscriber and the reads of Again first, a refill to length 2 from PeriodLen reads 20 rows from
    //  day 101 and 20 before it; Previous() twice and Next() answer days 99, 97, 99 with no trigger and no event.
    [Test]
    [HandlerFunctions('HandlerSubB')]
    procedure BothSubReads_RunModal_Refill_ReadsRunNothing_NoTriggerOnMoves()
    begin
        Initialize('QA,L2,P,P,N');
        RunModalHost(Page::"XA RFS Host B");
        Observer.Expect('01_open', '100|1000|300|XO;O;XRO;U(G/0):0;XG;F(=><)=Y:100;R100;E100;XR100;N(1)=1:101;R101;E101;XR101;N(1)=1:102;R102;E102;XR102;N(1)=1:103;R103;E103;XR103;N(1)=1:104;R104;E104;XR104;N(1)=1:105;R105;E105;XR105;N(1)=1:106;R106;E106;XR106;N(1)=1:107;R107;E107;XR107;N(1)=1:108;R108;E108;XR108;N(1)=1:109;R109;E109;XR109;N(1)=1:110;R110;E110;XR110;N(1)=1:111;R111;E111;XR111;N(1)=1:112;R112;E112;XR112;N(1)=1:113;R113;E113;XR113;N(1)=1:114;R114;E114;XR114;N(1)=1:115;R115;E115;XR115;N(1)=1:116;R116;E116;XR116;N(1)=1:117;R117;E117;XR117;N(1)=1:118;R118;E118;XR118;N(1)=1:119;R119;E119;XR119;R100;E100;XR100;N(-1)=-1:99;R99;E99;XR99;N(-1)=-1:98;R98;E98;XR98;N(-1)=-1:97;R97;E97;XR97;N(-1)=-1:96;R96;E96;XR96;N(-1)=-1:95;R95;E95;XR95;N(-1)=-1:94;R94;E94;XR94;N(-1)=-1:93;R93;E93;XR93;N(-1)=-1:92;R92;E92;XR92;N(-1)=-1:91;R91;E91;XR91;N(-1)=-1:90;R90;E90;XR90;N(-1)=-1:89;R89;E89;XR89;N(-1)=-1:88;R88;E88;XR88;N(-1)=-1:87;R87;E87;XR87;N(-1)=-1:86;R86;E86;XR86;N(-1)=-1:85;R85;E85;XR85;N(-1)=-1:84;R84;E84;XR84;N(-1)=-1:83;R83;E83;XR83;N(-1)=-1:82;R82;E82;XR82;N(-1)=-1:81;R81;E81;XR81;N(-1)=-1:80;R80;E80;XR80;');
        Observer.Expect('02_QA', 'No|Yes|No,No,Yes,No|');
        Observer.Expect('03_L2', '101|1010|303|U(V/2):80;XA;R100;E100;XR100;F(=>)=Y:101;R101;E101;XR101;N(1)=1:103;R103;E103;XR103;N(1)=1:105;R105;E105;XR105;N(1)=1:107;R107;E107;XR107;N(1)=1:109;R109;E109;XR109;N(1)=1:111;R111;E111;XR111;N(1)=1:113;R113;E113;XR113;N(1)=1:115;R115;E115;XR115;N(1)=1:117;R117;E117;XR117;N(1)=1:119;R119;E119;XR119;N(1)=1:121;R121;E121;XR121;N(1)=1:123;R123;E123;XR123;N(1)=1:125;R125;E125;XR125;N(1)=1:127;R127;E127;XR127;N(1)=1:129;R129;E129;XR129;N(1)=1:131;R131;E131;XR131;N(1)=1:133;R133;E133;XR133;N(1)=1:135;R135;E135;XR135;N(1)=1:137;R137;E137;XR137;N(1)=1:139;R139;E139;XR139;R101;E101;XR101;N(-1)=-1:99;R99;E99;XR99;N(-1)=-1:97;R97;E97;XR97;N(-1)=-1:95;R95;E95;XR95;N(-1)=-1:93;R93;E93;XR93;N(-1)=-1:91;R91;E91;XR91;N(-1)=-1:89;R89;E89;XR89;N(-1)=-1:87;R87;E87;XR87;N(-1)=-1:85;R85;E85;XR85;N(-1)=-1:83;R83;E83;XR83;N(-1)=-1:81;R81;E81;XR81;N(-1)=-1:79;R79;E79;XR79;N(-1)=-1:77;R77;E77;XR77;N(-1)=-1:75;R75;E75;XR75;N(-1)=-1:73;R73;E73;XR73;N(-1)=-1:71;R71;E71;XR71;N(-1)=-1:69;R69;E69;XR69;N(-1)=-1:67;R67;E67;XR67;N(-1)=-1:65;R65;E65;XR65;N(-1)=-1:63;R63;E63;XR63;N(-1)=-1:61;R61;E61;XR61;');
        Observer.Expect('04_P', 'Yes|99|990|297|');
        Observer.Expect('05_P', 'Yes|97|970|291|');
        Observer.Expect('06_N', 'Yes|99|990|297|');
        Observer.Expect('07_closed', '|R99;E99;XR99;XC;');
        Observer.Verify();
    end;

    // The read cells below run on pages 78713 to 78715, copies of the host and lines above (PartRefreshReads.al): the refill
    // step is L<n> (SetValue of PeriodLen), the update-only step A (SetValue of Again). QP and QA read Value and Editable of
    // PeriodLen and of Again, QS Visible of the added CardPart, QV Visible of the added columns and Spare, Z Visible of the
    // added actions, which declare no OnAction or RunObject (recorded as the error it raises). A cell that names a control differs from it by one fact. Four_,
    // ReportedRun_ and ReportedStandard_ hold several facts at once; SavedValues_ has a second opening.

    local procedure InitializeReads(NewScript: Text)
    begin
        Initialize(NewScript);
        Switches.Set(false, false, false, false);
    end;

    local procedure CurrentReads(var P: TestPage "XA RFR Host"): Text
    begin
        exit(P.Lines."Day No.".Value() + '|' + P.Lines.Capacity.Value() + '|' + P.Lines.Allocated.Value());
    end;

    [TryFunction]
    local procedure TryReads(var P: TestPage "XA RFR Host"; Op: Text; var Value: Text)
    var
        Result: Boolean;
    begin
        case Op of
            'QP':
                Value := P.PeriodLen.Value() + '|' + Format(P.PeriodLen.Editable());
            'QA':
                Value := P.Again.Value() + '|' + Format(P.Again.Editable());
            'QS':
                Value := Format(P.Chart.Visible());
            'QV':
                Value := Format(P.Lines.ExtQty.Visible()) + ',' + Format(P.Lines.ExtDay.Visible()) + ',' + Format(P.Lines.Spare.Visible());
            'Z':
                Value := Format(P.PreviousSet.Visible()) + ',' + Format(P.NextSet.Visible());
            'P':
                begin
                    Result := P.Lines.Previous();
                    Value := Format(Result) + '|' + CurrentReads(P);
                end;
            'N':
                begin
                    Result := P.Lines.Next();
                    Value := Format(Result) + '|' + CurrentReads(P);
                end;
            'A':
                begin
                    P.Again.SetValue(true);
                    Value := CurrentReads(P);
                end;
            'L2', 'L3':
                begin
                    P.PeriodLen.SetValue(CopyStr(Op, 2));
                    Value := CurrentReads(P);
                end;
        end;
    end;

    [ModalPageHandler]
    procedure HandlerReads(var P: TestPage "XA RFR Host")
    var
        Op: Text;
        Value: Text;
    begin
        Step('open', CurrentReads(P));
        foreach Op in Script.Split(',') do begin
            if TryReads(P, Op, Value) then
                Step(Op, Value)
            else
                Observer.ObserveError(Op);
        end;
        P.OK().Invoke();
    end;

    local procedure CurrentSaved(var P: TestPage "XA RFR Host S"): Text
    begin
        exit(P.Lines."Day No.".Value() + '|' + P.Lines.Capacity.Value() + '|' + P.Lines.Allocated.Value());
    end;

    [TryFunction]
    local procedure TrySaved(var P: TestPage "XA RFR Host S"; Op: Text; var Value: Text)
    var
        Result: Boolean;
    begin
        case Op of
            'QP':
                Value := P.PeriodLen.Value() + '|' + Format(P.PeriodLen.Editable());
            'P':
                begin
                    Result := P.Lines.Previous();
                    Value := Format(Result) + '|' + CurrentSaved(P);
                end;
            'N':
                begin
                    Result := P.Lines.Next();
                    Value := Format(Result) + '|' + CurrentSaved(P);
                end;
            'L2', 'L3':
                begin
                    P.PeriodLen.SetValue(CopyStr(Op, 2));
                    Value := CurrentSaved(P);
                end;
        end;
    end;

    [ModalPageHandler]
    procedure HandlerSaved(var P: TestPage "XA RFR Host S")
    var
        Op: Text;
        Value: Text;
    begin
        Step('open', CurrentSaved(P));
        foreach Op in Script.Split(',') do begin
            if TrySaved(P, Op, Value) then
                Step(Op, Value)
            else
                Observer.ObserveError(Op);
        end;
        P.OK().Invoke();
    end;

    // CLAIM: with nothing read and no subscriber bound, the refill has read the part again when SetValue returns, and Previous()
    //  twice and Next() answer days 99, 97, 99 with no trigger. The values equal Both_RunModal_Refill_ThenPrevious apart from
    //  the CardPart open (CO), on pages that differ: a hidden CardPart, a Spare column, another event and switches for the
    //  flags.
    [Test]
    [HandlerFunctions('HandlerReads')]
    procedure Ctl_RunModal_Refill_MovesRunNoTrigger()
    begin
        InitializeReads('L2,P,P,N');
        RunModalHost(Page::"XA RFR Host");
        Observer.Expect('01_open', '100|1000|300|XO;O;XRO;CO;U(G/0):0;XG;F(=><)=Y:100;R100;XR100;N(1)=1:101;R101;XR101;N(1)=1:102;R102;XR102;N(1)=1:103;R103;XR103;N(1)=1:104;R104;XR104;N(1)=1:105;R105;XR105;N(1)=1:106;R106;XR106;N(1)=1:107;R107;XR107;N(1)=1:108;R108;XR108;N(1)=1:109;R109;XR109;N(1)=1:110;R110;XR110;N(1)=1:111;R111;XR111;N(1)=1:112;R112;XR112;N(1)=1:113;R113;XR113;N(1)=1:114;R114;XR114;N(1)=1:115;R115;XR115;N(1)=1:116;R116;XR116;N(1)=1:117;R117;XR117;N(1)=1:118;R118;XR118;N(1)=1:119;R119;XR119;R100;XR100;N(-1)=-1:99;R99;XR99;N(-1)=-1:98;R98;XR98;N(-1)=-1:97;R97;XR97;N(-1)=-1:96;R96;XR96;N(-1)=-1:95;R95;XR95;N(-1)=-1:94;R94;XR94;N(-1)=-1:93;R93;XR93;N(-1)=-1:92;R92;XR92;N(-1)=-1:91;R91;XR91;N(-1)=-1:90;R90;XR90;N(-1)=-1:89;R89;XR89;N(-1)=-1:88;R88;XR88;N(-1)=-1:87;R87;XR87;N(-1)=-1:86;R86;XR86;N(-1)=-1:85;R85;XR85;N(-1)=-1:84;R84;XR84;N(-1)=-1:83;R83;XR83;N(-1)=-1:82;R82;XR82;N(-1)=-1:81;R81;XR81;N(-1)=-1:80;R80;XR80;');
        Observer.Expect('02_L2', '101|1010|303|U(V/2):80;XA;R100;XR100;F(=>)=Y:101;R101;XR101;N(1)=1:103;R103;XR103;N(1)=1:105;R105;XR105;N(1)=1:107;R107;XR107;N(1)=1:109;R109;XR109;N(1)=1:111;R111;XR111;N(1)=1:113;R113;XR113;N(1)=1:115;R115;XR115;N(1)=1:117;R117;XR117;N(1)=1:119;R119;XR119;N(1)=1:121;R121;XR121;N(1)=1:123;R123;XR123;N(1)=1:125;R125;XR125;N(1)=1:127;R127;XR127;N(1)=1:129;R129;XR129;N(1)=1:131;R131;XR131;N(1)=1:133;R133;XR133;N(1)=1:135;R135;XR135;N(1)=1:137;R137;XR137;N(1)=1:139;R139;XR139;R101;XR101;N(-1)=-1:99;R99;XR99;N(-1)=-1:97;R97;XR97;N(-1)=-1:95;R95;XR95;N(-1)=-1:93;R93;XR93;N(-1)=-1:91;R91;XR91;N(-1)=-1:89;R89;XR89;N(-1)=-1:87;R87;XR87;N(-1)=-1:85;R85;XR85;N(-1)=-1:83;R83;XR83;N(-1)=-1:81;R81;XR81;N(-1)=-1:79;R79;XR79;N(-1)=-1:77;R77;XR77;N(-1)=-1:75;R75;XR75;N(-1)=-1:73;R73;XR73;N(-1)=-1:71;R71;XR71;N(-1)=-1:69;R69;XR69;N(-1)=-1:67;R67;XR67;N(-1)=-1:65;R65;XR65;N(-1)=-1:63;R63;XR63;N(-1)=-1:61;R61;XR61;');
        Observer.Expect('03_P', 'Yes|99|990|297|');
        Observer.Expect('04_P', 'Yes|97|970|291|');
        Observer.Expect('05_N', 'Yes|99|990|297|');
        Observer.Expect('06_closed', '|R99;XR99;XC;');
        Observer.Verify();
    end;

    // CLAIM: with nothing read and no subscriber bound, the update alone has read the part again when SetValue returns, and
    //  Previous() twice and Next() answer days 99, 98, 99 with no trigger.
    [Test]
    [HandlerFunctions('HandlerReads')]
    procedure Ctl_RunModal_UpdateOnly_MovesRunNoTrigger()
    begin
        InitializeReads('A,P,P,N');
        RunModalHost(Page::"XA RFR Host");
        Observer.Expect('01_open', '100|1000|300|XO;O;XRO;CO;U(G/0):0;XG;F(=><)=Y:100;R100;XR100;N(1)=1:101;R101;XR101;N(1)=1:102;R102;XR102;N(1)=1:103;R103;XR103;N(1)=1:104;R104;XR104;N(1)=1:105;R105;XR105;N(1)=1:106;R106;XR106;N(1)=1:107;R107;XR107;N(1)=1:108;R108;XR108;N(1)=1:109;R109;XR109;N(1)=1:110;R110;XR110;N(1)=1:111;R111;XR111;N(1)=1:112;R112;XR112;N(1)=1:113;R113;XR113;N(1)=1:114;R114;XR114;N(1)=1:115;R115;XR115;N(1)=1:116;R116;XR116;N(1)=1:117;R117;XR117;N(1)=1:118;R118;XR118;N(1)=1:119;R119;XR119;R100;XR100;N(-1)=-1:99;R99;XR99;N(-1)=-1:98;R98;XR98;N(-1)=-1:97;R97;XR97;N(-1)=-1:96;R96;XR96;N(-1)=-1:95;R95;XR95;N(-1)=-1:94;R94;XR94;N(-1)=-1:93;R93;XR93;N(-1)=-1:92;R92;XR92;N(-1)=-1:91;R91;XR91;N(-1)=-1:90;R90;XR90;N(-1)=-1:89;R89;XR89;N(-1)=-1:88;R88;XR88;N(-1)=-1:87;R87;XR87;N(-1)=-1:86;R86;XR86;N(-1)=-1:85;R85;XR85;N(-1)=-1:84;R84;XR84;N(-1)=-1:83;R83;XR83;N(-1)=-1:82;R82;XR82;N(-1)=-1:81;R81;XR81;N(-1)=-1:80;R80;XR80;');
        Observer.Expect('02_A', '100|1000|300|A(V):80;R100;XR100;F(=>)=Y:100;R100;XR100;N(1)=1:101;R101;XR101;N(1)=1:102;R102;XR102;N(1)=1:103;R103;XR103;N(1)=1:104;R104;XR104;N(1)=1:105;R105;XR105;N(1)=1:106;R106;XR106;N(1)=1:107;R107;XR107;N(1)=1:108;R108;XR108;N(1)=1:109;R109;XR109;N(1)=1:110;R110;XR110;N(1)=1:111;R111;XR111;N(1)=1:112;R112;XR112;N(1)=1:113;R113;XR113;N(1)=1:114;R114;XR114;N(1)=1:115;R115;XR115;N(1)=1:116;R116;XR116;N(1)=1:117;R117;XR117;N(1)=1:118;R118;XR118;N(1)=1:119;R119;XR119;R100;XR100;N(-1)=-1:99;R99;XR99;N(-1)=-1:98;R98;XR98;N(-1)=-1:97;R97;XR97;N(-1)=-1:96;R96;XR96;N(-1)=-1:95;R95;XR95;N(-1)=-1:94;R94;XR94;N(-1)=-1:93;R93;XR93;N(-1)=-1:92;R92;XR92;N(-1)=-1:91;R91;XR91;N(-1)=-1:90;R90;XR90;N(-1)=-1:89;R89;XR89;N(-1)=-1:88;R88;XR88;N(-1)=-1:87;R87;XR87;N(-1)=-1:86;R86;XR86;N(-1)=-1:85;R85;XR85;N(-1)=-1:84;R84;XR84;N(-1)=-1:83;R83;XR83;N(-1)=-1:82;R82;XR82;N(-1)=-1:81;R81;XR81;N(-1)=-1:80;R80;XR80;');
        Observer.Expect('03_P', 'Yes|99|990|297|');
        Observer.Expect('04_P', 'Yes|98|980|294|');
        Observer.Expect('05_N', 'Yes|99|990|297|');
        Observer.Expect('06_closed', '|R99;XR99;XC;');
        Observer.Verify();
    end;

    // CLAIM: reading Value and Editable of PeriodLen, which is then set, runs nothing; every other step equals
    //  Ctl_RunModal_Refill_MovesRunNoTrigger.
    [Test]
    [HandlerFunctions('HandlerReads')]
    procedure ReadSetControl_RunModal_Refill_ReadRunsNothing()
    begin
        InitializeReads('QP,L2,P,P,N');
        RunModalHost(Page::"XA RFR Host");
        Observer.Expect('01_open', '100|1000|300|XO;O;XRO;CO;U(G/0):0;XG;F(=><)=Y:100;R100;XR100;N(1)=1:101;R101;XR101;N(1)=1:102;R102;XR102;N(1)=1:103;R103;XR103;N(1)=1:104;R104;XR104;N(1)=1:105;R105;XR105;N(1)=1:106;R106;XR106;N(1)=1:107;R107;XR107;N(1)=1:108;R108;XR108;N(1)=1:109;R109;XR109;N(1)=1:110;R110;XR110;N(1)=1:111;R111;XR111;N(1)=1:112;R112;XR112;N(1)=1:113;R113;XR113;N(1)=1:114;R114;XR114;N(1)=1:115;R115;XR115;N(1)=1:116;R116;XR116;N(1)=1:117;R117;XR117;N(1)=1:118;R118;XR118;N(1)=1:119;R119;XR119;R100;XR100;N(-1)=-1:99;R99;XR99;N(-1)=-1:98;R98;XR98;N(-1)=-1:97;R97;XR97;N(-1)=-1:96;R96;XR96;N(-1)=-1:95;R95;XR95;N(-1)=-1:94;R94;XR94;N(-1)=-1:93;R93;XR93;N(-1)=-1:92;R92;XR92;N(-1)=-1:91;R91;XR91;N(-1)=-1:90;R90;XR90;N(-1)=-1:89;R89;XR89;N(-1)=-1:88;R88;XR88;N(-1)=-1:87;R87;XR87;N(-1)=-1:86;R86;XR86;N(-1)=-1:85;R85;XR85;N(-1)=-1:84;R84;XR84;N(-1)=-1:83;R83;XR83;N(-1)=-1:82;R82;XR82;N(-1)=-1:81;R81;XR81;N(-1)=-1:80;R80;XR80;');
        Observer.Expect('02_QP', '0|Yes|');
        Observer.Expect('03_L2', '101|1010|303|U(V/2):80;XA;R100;XR100;F(=>)=Y:101;R101;XR101;N(1)=1:103;R103;XR103;N(1)=1:105;R105;XR105;N(1)=1:107;R107;XR107;N(1)=1:109;R109;XR109;N(1)=1:111;R111;XR111;N(1)=1:113;R113;XR113;N(1)=1:115;R115;XR115;N(1)=1:117;R117;XR117;N(1)=1:119;R119;XR119;N(1)=1:121;R121;XR121;N(1)=1:123;R123;XR123;N(1)=1:125;R125;XR125;N(1)=1:127;R127;XR127;N(1)=1:129;R129;XR129;N(1)=1:131;R131;XR131;N(1)=1:133;R133;XR133;N(1)=1:135;R135;XR135;N(1)=1:137;R137;XR137;N(1)=1:139;R139;XR139;R101;XR101;N(-1)=-1:99;R99;XR99;N(-1)=-1:97;R97;XR97;N(-1)=-1:95;R95;XR95;N(-1)=-1:93;R93;XR93;N(-1)=-1:91;R91;XR91;N(-1)=-1:89;R89;XR89;N(-1)=-1:87;R87;XR87;N(-1)=-1:85;R85;XR85;N(-1)=-1:83;R83;XR83;N(-1)=-1:81;R81;XR81;N(-1)=-1:79;R79;XR79;N(-1)=-1:77;R77;XR77;N(-1)=-1:75;R75;XR75;N(-1)=-1:73;R73;XR73;N(-1)=-1:71;R71;XR71;N(-1)=-1:69;R69;XR69;N(-1)=-1:67;R67;XR67;N(-1)=-1:65;R65;XR65;N(-1)=-1:63;R63;XR63;N(-1)=-1:61;R61;XR61;');
        Observer.Expect('04_P', 'Yes|99|990|297|');
        Observer.Expect('05_P', 'Yes|97|970|291|');
        Observer.Expect('06_N', 'Yes|99|990|297|');
        Observer.Expect('07_closed', '|R99;XR99;XC;');
        Observer.Verify();
    end;

    // CLAIM: reading Value and Editable of Again, which is then set, runs nothing; every other step equals
    //  Ctl_RunModal_UpdateOnly_MovesRunNoTrigger.
    [Test]
    [HandlerFunctions('HandlerReads')]
    procedure ReadSetControl_RunModal_UpdateOnly_ReadRunsNothing()
    begin
        InitializeReads('QA,A,P,P,N');
        RunModalHost(Page::"XA RFR Host");
        Observer.Expect('01_open', '100|1000|300|XO;O;XRO;CO;U(G/0):0;XG;F(=><)=Y:100;R100;XR100;N(1)=1:101;R101;XR101;N(1)=1:102;R102;XR102;N(1)=1:103;R103;XR103;N(1)=1:104;R104;XR104;N(1)=1:105;R105;XR105;N(1)=1:106;R106;XR106;N(1)=1:107;R107;XR107;N(1)=1:108;R108;XR108;N(1)=1:109;R109;XR109;N(1)=1:110;R110;XR110;N(1)=1:111;R111;XR111;N(1)=1:112;R112;XR112;N(1)=1:113;R113;XR113;N(1)=1:114;R114;XR114;N(1)=1:115;R115;XR115;N(1)=1:116;R116;XR116;N(1)=1:117;R117;XR117;N(1)=1:118;R118;XR118;N(1)=1:119;R119;XR119;R100;XR100;N(-1)=-1:99;R99;XR99;N(-1)=-1:98;R98;XR98;N(-1)=-1:97;R97;XR97;N(-1)=-1:96;R96;XR96;N(-1)=-1:95;R95;XR95;N(-1)=-1:94;R94;XR94;N(-1)=-1:93;R93;XR93;N(-1)=-1:92;R92;XR92;N(-1)=-1:91;R91;XR91;N(-1)=-1:90;R90;XR90;N(-1)=-1:89;R89;XR89;N(-1)=-1:88;R88;XR88;N(-1)=-1:87;R87;XR87;N(-1)=-1:86;R86;XR86;N(-1)=-1:85;R85;XR85;N(-1)=-1:84;R84;XR84;N(-1)=-1:83;R83;XR83;N(-1)=-1:82;R82;XR82;N(-1)=-1:81;R81;XR81;N(-1)=-1:80;R80;XR80;');
        Observer.Expect('02_QA', 'No|Yes|');
        Observer.Expect('03_A', '100|1000|300|A(V):80;R100;XR100;F(=>)=Y:100;R100;XR100;N(1)=1:101;R101;XR101;N(1)=1:102;R102;XR102;N(1)=1:103;R103;XR103;N(1)=1:104;R104;XR104;N(1)=1:105;R105;XR105;N(1)=1:106;R106;XR106;N(1)=1:107;R107;XR107;N(1)=1:108;R108;XR108;N(1)=1:109;R109;XR109;N(1)=1:110;R110;XR110;N(1)=1:111;R111;XR111;N(1)=1:112;R112;XR112;N(1)=1:113;R113;XR113;N(1)=1:114;R114;XR114;N(1)=1:115;R115;XR115;N(1)=1:116;R116;XR116;N(1)=1:117;R117;XR117;N(1)=1:118;R118;XR118;N(1)=1:119;R119;XR119;R100;XR100;N(-1)=-1:99;R99;XR99;N(-1)=-1:98;R98;XR98;N(-1)=-1:97;R97;XR97;N(-1)=-1:96;R96;XR96;N(-1)=-1:95;R95;XR95;N(-1)=-1:94;R94;XR94;N(-1)=-1:93;R93;XR93;N(-1)=-1:92;R92;XR92;N(-1)=-1:91;R91;XR91;N(-1)=-1:90;R90;XR90;N(-1)=-1:89;R89;XR89;N(-1)=-1:88;R88;XR88;N(-1)=-1:87;R87;XR87;N(-1)=-1:86;R86;XR86;N(-1)=-1:85;R85;XR85;N(-1)=-1:84;R84;XR84;N(-1)=-1:83;R83;XR83;N(-1)=-1:82;R82;XR82;N(-1)=-1:81;R81;XR81;N(-1)=-1:80;R80;XR80;');
        Observer.Expect('04_P', 'Yes|99|990|297|');
        Observer.Expect('05_P', 'Yes|98|980|294|');
        Observer.Expect('06_N', 'Yes|99|990|297|');
        Observer.Expect('07_closed', '|R99;XR99;XC;');
        Observer.Verify();
    end;

    // CLAIM: reading Value and Editable of Again, another control than the one set, runs nothing; every other step equals
    //  Ctl_RunModal_Refill_MovesRunNoTrigger.
    [Test]
    [HandlerFunctions('HandlerReads')]
    procedure ReadOther_RunModal_Refill_ReadRunsNothing()
    begin
        InitializeReads('QA,L2,P,P,N');
        RunModalHost(Page::"XA RFR Host");
        Observer.Expect('01_open', '100|1000|300|XO;O;XRO;CO;U(G/0):0;XG;F(=><)=Y:100;R100;XR100;N(1)=1:101;R101;XR101;N(1)=1:102;R102;XR102;N(1)=1:103;R103;XR103;N(1)=1:104;R104;XR104;N(1)=1:105;R105;XR105;N(1)=1:106;R106;XR106;N(1)=1:107;R107;XR107;N(1)=1:108;R108;XR108;N(1)=1:109;R109;XR109;N(1)=1:110;R110;XR110;N(1)=1:111;R111;XR111;N(1)=1:112;R112;XR112;N(1)=1:113;R113;XR113;N(1)=1:114;R114;XR114;N(1)=1:115;R115;XR115;N(1)=1:116;R116;XR116;N(1)=1:117;R117;XR117;N(1)=1:118;R118;XR118;N(1)=1:119;R119;XR119;R100;XR100;N(-1)=-1:99;R99;XR99;N(-1)=-1:98;R98;XR98;N(-1)=-1:97;R97;XR97;N(-1)=-1:96;R96;XR96;N(-1)=-1:95;R95;XR95;N(-1)=-1:94;R94;XR94;N(-1)=-1:93;R93;XR93;N(-1)=-1:92;R92;XR92;N(-1)=-1:91;R91;XR91;N(-1)=-1:90;R90;XR90;N(-1)=-1:89;R89;XR89;N(-1)=-1:88;R88;XR88;N(-1)=-1:87;R87;XR87;N(-1)=-1:86;R86;XR86;N(-1)=-1:85;R85;XR85;N(-1)=-1:84;R84;XR84;N(-1)=-1:83;R83;XR83;N(-1)=-1:82;R82;XR82;N(-1)=-1:81;R81;XR81;N(-1)=-1:80;R80;XR80;');
        Observer.Expect('02_QA', 'No|Yes|');
        Observer.Expect('03_L2', '101|1010|303|U(V/2):80;XA;R100;XR100;F(=>)=Y:101;R101;XR101;N(1)=1:103;R103;XR103;N(1)=1:105;R105;XR105;N(1)=1:107;R107;XR107;N(1)=1:109;R109;XR109;N(1)=1:111;R111;XR111;N(1)=1:113;R113;XR113;N(1)=1:115;R115;XR115;N(1)=1:117;R117;XR117;N(1)=1:119;R119;XR119;N(1)=1:121;R121;XR121;N(1)=1:123;R123;XR123;N(1)=1:125;R125;XR125;N(1)=1:127;R127;XR127;N(1)=1:129;R129;XR129;N(1)=1:131;R131;XR131;N(1)=1:133;R133;XR133;N(1)=1:135;R135;XR135;N(1)=1:137;R137;XR137;N(1)=1:139;R139;XR139;R101;XR101;N(-1)=-1:99;R99;XR99;N(-1)=-1:97;R97;XR97;N(-1)=-1:95;R95;XR95;N(-1)=-1:93;R93;XR93;N(-1)=-1:91;R91;XR91;N(-1)=-1:89;R89;XR89;N(-1)=-1:87;R87;XR87;N(-1)=-1:85;R85;XR85;N(-1)=-1:83;R83;XR83;N(-1)=-1:81;R81;XR81;N(-1)=-1:79;R79;XR79;N(-1)=-1:77;R77;XR77;N(-1)=-1:75;R75;XR75;N(-1)=-1:73;R73;XR73;N(-1)=-1:71;R71;XR71;N(-1)=-1:69;R69;XR69;N(-1)=-1:67;R67;XR67;N(-1)=-1:65;R65;XR65;N(-1)=-1:63;R63;XR63;N(-1)=-1:61;R61;XR61;');
        Observer.Expect('04_P', 'Yes|99|990|297|');
        Observer.Expect('05_P', 'Yes|97|970|291|');
        Observer.Expect('06_N', 'Yes|99|990|297|');
        Observer.Expect('07_closed', '|R99;XR99;XC;');
        Observer.Verify();
    end;

    // CLAIM: reading Value and Editable of PeriodLen, another control than the one set, runs nothing; every other step equals
    //  Ctl_RunModal_UpdateOnly_MovesRunNoTrigger.
    [Test]
    [HandlerFunctions('HandlerReads')]
    procedure ReadOther_RunModal_UpdateOnly_ReadRunsNothing()
    begin
        InitializeReads('QP,A,P,P,N');
        RunModalHost(Page::"XA RFR Host");
        Observer.Expect('01_open', '100|1000|300|XO;O;XRO;CO;U(G/0):0;XG;F(=><)=Y:100;R100;XR100;N(1)=1:101;R101;XR101;N(1)=1:102;R102;XR102;N(1)=1:103;R103;XR103;N(1)=1:104;R104;XR104;N(1)=1:105;R105;XR105;N(1)=1:106;R106;XR106;N(1)=1:107;R107;XR107;N(1)=1:108;R108;XR108;N(1)=1:109;R109;XR109;N(1)=1:110;R110;XR110;N(1)=1:111;R111;XR111;N(1)=1:112;R112;XR112;N(1)=1:113;R113;XR113;N(1)=1:114;R114;XR114;N(1)=1:115;R115;XR115;N(1)=1:116;R116;XR116;N(1)=1:117;R117;XR117;N(1)=1:118;R118;XR118;N(1)=1:119;R119;XR119;R100;XR100;N(-1)=-1:99;R99;XR99;N(-1)=-1:98;R98;XR98;N(-1)=-1:97;R97;XR97;N(-1)=-1:96;R96;XR96;N(-1)=-1:95;R95;XR95;N(-1)=-1:94;R94;XR94;N(-1)=-1:93;R93;XR93;N(-1)=-1:92;R92;XR92;N(-1)=-1:91;R91;XR91;N(-1)=-1:90;R90;XR90;N(-1)=-1:89;R89;XR89;N(-1)=-1:88;R88;XR88;N(-1)=-1:87;R87;XR87;N(-1)=-1:86;R86;XR86;N(-1)=-1:85;R85;XR85;N(-1)=-1:84;R84;XR84;N(-1)=-1:83;R83;XR83;N(-1)=-1:82;R82;XR82;N(-1)=-1:81;R81;XR81;N(-1)=-1:80;R80;XR80;');
        Observer.Expect('02_QP', '0|Yes|');
        Observer.Expect('03_A', '100|1000|300|A(V):80;R100;XR100;F(=>)=Y:100;R100;XR100;N(1)=1:101;R101;XR101;N(1)=1:102;R102;XR102;N(1)=1:103;R103;XR103;N(1)=1:104;R104;XR104;N(1)=1:105;R105;XR105;N(1)=1:106;R106;XR106;N(1)=1:107;R107;XR107;N(1)=1:108;R108;XR108;N(1)=1:109;R109;XR109;N(1)=1:110;R110;XR110;N(1)=1:111;R111;XR111;N(1)=1:112;R112;XR112;N(1)=1:113;R113;XR113;N(1)=1:114;R114;XR114;N(1)=1:115;R115;XR115;N(1)=1:116;R116;XR116;N(1)=1:117;R117;XR117;N(1)=1:118;R118;XR118;N(1)=1:119;R119;XR119;R100;XR100;N(-1)=-1:99;R99;XR99;N(-1)=-1:98;R98;XR98;N(-1)=-1:97;R97;XR97;N(-1)=-1:96;R96;XR96;N(-1)=-1:95;R95;XR95;N(-1)=-1:94;R94;XR94;N(-1)=-1:93;R93;XR93;N(-1)=-1:92;R92;XR92;N(-1)=-1:91;R91;XR91;N(-1)=-1:90;R90;XR90;N(-1)=-1:89;R89;XR89;N(-1)=-1:88;R88;XR88;N(-1)=-1:87;R87;XR87;N(-1)=-1:86;R86;XR86;N(-1)=-1:85;R85;XR85;N(-1)=-1:84;R84;XR84;N(-1)=-1:83;R83;XR83;N(-1)=-1:82;R82;XR82;N(-1)=-1:81;R81;XR81;N(-1)=-1:80;R80;XR80;');
        Observer.Expect('04_P', 'Yes|99|990|297|');
        Observer.Expect('05_P', 'Yes|98|980|294|');
        Observer.Expect('06_N', 'Yes|99|990|297|');
        Observer.Expect('07_closed', '|R99;XR99;XC;');
        Observer.Verify();
    end;

    // CLAIM: a read-only Again answers Editable No, and every other step equals ReadOther_RunModal_Refill_ReadRunsNothing.
    [Test]
    [HandlerFunctions('HandlerReads')]
    procedure Locked_RunModal_Refill_EditableAnswersNo()
    begin
        InitializeReads('QA,L2,P,P,N');
        Switches.Set(true, false, false, false);
        RunModalHost(Page::"XA RFR Host");
        Observer.Expect('01_open', '100|1000|300|XO;O;XRO;CO;U(G/0):0;XG;F(=><)=Y:100;R100;XR100;N(1)=1:101;R101;XR101;N(1)=1:102;R102;XR102;N(1)=1:103;R103;XR103;N(1)=1:104;R104;XR104;N(1)=1:105;R105;XR105;N(1)=1:106;R106;XR106;N(1)=1:107;R107;XR107;N(1)=1:108;R108;XR108;N(1)=1:109;R109;XR109;N(1)=1:110;R110;XR110;N(1)=1:111;R111;XR111;N(1)=1:112;R112;XR112;N(1)=1:113;R113;XR113;N(1)=1:114;R114;XR114;N(1)=1:115;R115;XR115;N(1)=1:116;R116;XR116;N(1)=1:117;R117;XR117;N(1)=1:118;R118;XR118;N(1)=1:119;R119;XR119;R100;XR100;N(-1)=-1:99;R99;XR99;N(-1)=-1:98;R98;XR98;N(-1)=-1:97;R97;XR97;N(-1)=-1:96;R96;XR96;N(-1)=-1:95;R95;XR95;N(-1)=-1:94;R94;XR94;N(-1)=-1:93;R93;XR93;N(-1)=-1:92;R92;XR92;N(-1)=-1:91;R91;XR91;N(-1)=-1:90;R90;XR90;N(-1)=-1:89;R89;XR89;N(-1)=-1:88;R88;XR88;N(-1)=-1:87;R87;XR87;N(-1)=-1:86;R86;XR86;N(-1)=-1:85;R85;XR85;N(-1)=-1:84;R84;XR84;N(-1)=-1:83;R83;XR83;N(-1)=-1:82;R82;XR82;N(-1)=-1:81;R81;XR81;N(-1)=-1:80;R80;XR80;');
        Observer.Expect('02_QA', 'No|No|');
        Observer.Expect('03_L2', '101|1010|303|U(V/2):80;XA;R100;XR100;F(=>)=Y:101;R101;XR101;N(1)=1:103;R103;XR103;N(1)=1:105;R105;XR105;N(1)=1:107;R107;XR107;N(1)=1:109;R109;XR109;N(1)=1:111;R111;XR111;N(1)=1:113;R113;XR113;N(1)=1:115;R115;XR115;N(1)=1:117;R117;XR117;N(1)=1:119;R119;XR119;N(1)=1:121;R121;XR121;N(1)=1:123;R123;XR123;N(1)=1:125;R125;XR125;N(1)=1:127;R127;XR127;N(1)=1:129;R129;XR129;N(1)=1:131;R131;XR131;N(1)=1:133;R133;XR133;N(1)=1:135;R135;XR135;N(1)=1:137;R137;XR137;N(1)=1:139;R139;XR139;R101;XR101;N(-1)=-1:99;R99;XR99;N(-1)=-1:97;R97;XR97;N(-1)=-1:95;R95;XR95;N(-1)=-1:93;R93;XR93;N(-1)=-1:91;R91;XR91;N(-1)=-1:89;R89;XR89;N(-1)=-1:87;R87;XR87;N(-1)=-1:85;R85;XR85;N(-1)=-1:83;R83;XR83;N(-1)=-1:81;R81;XR81;N(-1)=-1:79;R79;XR79;N(-1)=-1:77;R77;XR77;N(-1)=-1:75;R75;XR75;N(-1)=-1:73;R73;XR73;N(-1)=-1:71;R71;XR71;N(-1)=-1:69;R69;XR69;N(-1)=-1:67;R67;XR67;N(-1)=-1:65;R65;XR65;N(-1)=-1:63;R63;XR63;N(-1)=-1:61;R61;XR61;');
        Observer.Expect('04_P', 'Yes|99|990|297|');
        Observer.Expect('05_P', 'Yes|97|970|291|');
        Observer.Expect('06_N', 'Yes|99|990|297|');
        Observer.Expect('07_closed', '|R99;XR99;XC;');
        Observer.Verify();
    end;

    // CLAIM: a read-only PeriodLen answers Editable No, and every other step equals ReadOther_RunModal_UpdateOnly_ReadRunsNothing.
    [Test]
    [HandlerFunctions('HandlerReads')]
    procedure Locked_RunModal_UpdateOnly_EditableAnswersNo()
    begin
        InitializeReads('QP,A,P,P,N');
        Switches.Set(false, true, false, false);
        RunModalHost(Page::"XA RFR Host");
        Observer.Expect('01_open', '100|1000|300|XO;O;XRO;CO;U(G/0):0;XG;F(=><)=Y:100;R100;XR100;N(1)=1:101;R101;XR101;N(1)=1:102;R102;XR102;N(1)=1:103;R103;XR103;N(1)=1:104;R104;XR104;N(1)=1:105;R105;XR105;N(1)=1:106;R106;XR106;N(1)=1:107;R107;XR107;N(1)=1:108;R108;XR108;N(1)=1:109;R109;XR109;N(1)=1:110;R110;XR110;N(1)=1:111;R111;XR111;N(1)=1:112;R112;XR112;N(1)=1:113;R113;XR113;N(1)=1:114;R114;XR114;N(1)=1:115;R115;XR115;N(1)=1:116;R116;XR116;N(1)=1:117;R117;XR117;N(1)=1:118;R118;XR118;N(1)=1:119;R119;XR119;R100;XR100;N(-1)=-1:99;R99;XR99;N(-1)=-1:98;R98;XR98;N(-1)=-1:97;R97;XR97;N(-1)=-1:96;R96;XR96;N(-1)=-1:95;R95;XR95;N(-1)=-1:94;R94;XR94;N(-1)=-1:93;R93;XR93;N(-1)=-1:92;R92;XR92;N(-1)=-1:91;R91;XR91;N(-1)=-1:90;R90;XR90;N(-1)=-1:89;R89;XR89;N(-1)=-1:88;R88;XR88;N(-1)=-1:87;R87;XR87;N(-1)=-1:86;R86;XR86;N(-1)=-1:85;R85;XR85;N(-1)=-1:84;R84;XR84;N(-1)=-1:83;R83;XR83;N(-1)=-1:82;R82;XR82;N(-1)=-1:81;R81;XR81;N(-1)=-1:80;R80;XR80;');
        Observer.Expect('02_QP', '0|No|');
        Observer.Expect('03_A', '100|1000|300|A(V):80;R100;XR100;F(=>)=Y:100;R100;XR100;N(1)=1:101;R101;XR101;N(1)=1:102;R102;XR102;N(1)=1:103;R103;XR103;N(1)=1:104;R104;XR104;N(1)=1:105;R105;XR105;N(1)=1:106;R106;XR106;N(1)=1:107;R107;XR107;N(1)=1:108;R108;XR108;N(1)=1:109;R109;XR109;N(1)=1:110;R110;XR110;N(1)=1:111;R111;XR111;N(1)=1:112;R112;XR112;N(1)=1:113;R113;XR113;N(1)=1:114;R114;XR114;N(1)=1:115;R115;XR115;N(1)=1:116;R116;XR116;N(1)=1:117;R117;XR117;N(1)=1:118;R118;XR118;N(1)=1:119;R119;XR119;R100;XR100;N(-1)=-1:99;R99;XR99;N(-1)=-1:98;R98;XR98;N(-1)=-1:97;R97;XR97;N(-1)=-1:96;R96;XR96;N(-1)=-1:95;R95;XR95;N(-1)=-1:94;R94;XR94;N(-1)=-1:93;R93;XR93;N(-1)=-1:92;R92;XR92;N(-1)=-1:91;R91;XR91;N(-1)=-1:90;R90;XR90;N(-1)=-1:89;R89;XR89;N(-1)=-1:88;R88;XR88;N(-1)=-1:87;R87;XR87;N(-1)=-1:86;R86;XR86;N(-1)=-1:85;R85;XR85;N(-1)=-1:84;R84;XR84;N(-1)=-1:83;R83;XR83;N(-1)=-1:82;R82;XR82;N(-1)=-1:81;R81;XR81;N(-1)=-1:80;R80;XR80;');
        Observer.Expect('04_P', 'Yes|99|990|297|');
        Observer.Expect('05_P', 'Yes|98|980|294|');
        Observer.Expect('06_N', 'Yes|99|990|297|');
        Observer.Expect('07_closed', '|R99;XR99;XC;');
        Observer.Verify();
    end;

    // CLAIM: Visible of the hidden added CardPart answers No and runs nothing; every other step equals
    //  Ctl_RunModal_Refill_MovesRunNoTrigger.
    [Test]
    [HandlerFunctions('HandlerReads')]
    procedure PartHidden_RunModal_Refill_VisibleAnswersNo()
    begin
        InitializeReads('QS,L2,P,P,N');
        RunModalHost(Page::"XA RFR Host");
        Observer.Expect('01_open', '100|1000|300|XO;O;XRO;CO;U(G/0):0;XG;F(=><)=Y:100;R100;XR100;N(1)=1:101;R101;XR101;N(1)=1:102;R102;XR102;N(1)=1:103;R103;XR103;N(1)=1:104;R104;XR104;N(1)=1:105;R105;XR105;N(1)=1:106;R106;XR106;N(1)=1:107;R107;XR107;N(1)=1:108;R108;XR108;N(1)=1:109;R109;XR109;N(1)=1:110;R110;XR110;N(1)=1:111;R111;XR111;N(1)=1:112;R112;XR112;N(1)=1:113;R113;XR113;N(1)=1:114;R114;XR114;N(1)=1:115;R115;XR115;N(1)=1:116;R116;XR116;N(1)=1:117;R117;XR117;N(1)=1:118;R118;XR118;N(1)=1:119;R119;XR119;R100;XR100;N(-1)=-1:99;R99;XR99;N(-1)=-1:98;R98;XR98;N(-1)=-1:97;R97;XR97;N(-1)=-1:96;R96;XR96;N(-1)=-1:95;R95;XR95;N(-1)=-1:94;R94;XR94;N(-1)=-1:93;R93;XR93;N(-1)=-1:92;R92;XR92;N(-1)=-1:91;R91;XR91;N(-1)=-1:90;R90;XR90;N(-1)=-1:89;R89;XR89;N(-1)=-1:88;R88;XR88;N(-1)=-1:87;R87;XR87;N(-1)=-1:86;R86;XR86;N(-1)=-1:85;R85;XR85;N(-1)=-1:84;R84;XR84;N(-1)=-1:83;R83;XR83;N(-1)=-1:82;R82;XR82;N(-1)=-1:81;R81;XR81;N(-1)=-1:80;R80;XR80;');
        Observer.Expect('02_QS', 'No|');
        Observer.Expect('03_L2', '101|1010|303|U(V/2):80;XA;R100;XR100;F(=>)=Y:101;R101;XR101;N(1)=1:103;R103;XR103;N(1)=1:105;R105;XR105;N(1)=1:107;R107;XR107;N(1)=1:109;R109;XR109;N(1)=1:111;R111;XR111;N(1)=1:113;R113;XR113;N(1)=1:115;R115;XR115;N(1)=1:117;R117;XR117;N(1)=1:119;R119;XR119;N(1)=1:121;R121;XR121;N(1)=1:123;R123;XR123;N(1)=1:125;R125;XR125;N(1)=1:127;R127;XR127;N(1)=1:129;R129;XR129;N(1)=1:131;R131;XR131;N(1)=1:133;R133;XR133;N(1)=1:135;R135;XR135;N(1)=1:137;R137;XR137;N(1)=1:139;R139;XR139;R101;XR101;N(-1)=-1:99;R99;XR99;N(-1)=-1:97;R97;XR97;N(-1)=-1:95;R95;XR95;N(-1)=-1:93;R93;XR93;N(-1)=-1:91;R91;XR91;N(-1)=-1:89;R89;XR89;N(-1)=-1:87;R87;XR87;N(-1)=-1:85;R85;XR85;N(-1)=-1:83;R83;XR83;N(-1)=-1:81;R81;XR81;N(-1)=-1:79;R79;XR79;N(-1)=-1:77;R77;XR77;N(-1)=-1:75;R75;XR75;N(-1)=-1:73;R73;XR73;N(-1)=-1:71;R71;XR71;N(-1)=-1:69;R69;XR69;N(-1)=-1:67;R67;XR67;N(-1)=-1:65;R65;XR65;N(-1)=-1:63;R63;XR63;N(-1)=-1:61;R61;XR61;');
        Observer.Expect('04_P', 'Yes|99|990|297|');
        Observer.Expect('05_P', 'Yes|97|970|291|');
        Observer.Expect('06_N', 'Yes|99|990|297|');
        Observer.Expect('07_closed', '|R99;XR99;XC;');
        Observer.Verify();
    end;

    // CLAIM: Visible of the hidden added CardPart answers No and runs nothing; every other step equals
    //  Ctl_RunModal_UpdateOnly_MovesRunNoTrigger.
    [Test]
    [HandlerFunctions('HandlerReads')]
    procedure PartHidden_RunModal_UpdateOnly_VisibleAnswersNo()
    begin
        InitializeReads('QS,A,P,P,N');
        RunModalHost(Page::"XA RFR Host");
        Observer.Expect('01_open', '100|1000|300|XO;O;XRO;CO;U(G/0):0;XG;F(=><)=Y:100;R100;XR100;N(1)=1:101;R101;XR101;N(1)=1:102;R102;XR102;N(1)=1:103;R103;XR103;N(1)=1:104;R104;XR104;N(1)=1:105;R105;XR105;N(1)=1:106;R106;XR106;N(1)=1:107;R107;XR107;N(1)=1:108;R108;XR108;N(1)=1:109;R109;XR109;N(1)=1:110;R110;XR110;N(1)=1:111;R111;XR111;N(1)=1:112;R112;XR112;N(1)=1:113;R113;XR113;N(1)=1:114;R114;XR114;N(1)=1:115;R115;XR115;N(1)=1:116;R116;XR116;N(1)=1:117;R117;XR117;N(1)=1:118;R118;XR118;N(1)=1:119;R119;XR119;R100;XR100;N(-1)=-1:99;R99;XR99;N(-1)=-1:98;R98;XR98;N(-1)=-1:97;R97;XR97;N(-1)=-1:96;R96;XR96;N(-1)=-1:95;R95;XR95;N(-1)=-1:94;R94;XR94;N(-1)=-1:93;R93;XR93;N(-1)=-1:92;R92;XR92;N(-1)=-1:91;R91;XR91;N(-1)=-1:90;R90;XR90;N(-1)=-1:89;R89;XR89;N(-1)=-1:88;R88;XR88;N(-1)=-1:87;R87;XR87;N(-1)=-1:86;R86;XR86;N(-1)=-1:85;R85;XR85;N(-1)=-1:84;R84;XR84;N(-1)=-1:83;R83;XR83;N(-1)=-1:82;R82;XR82;N(-1)=-1:81;R81;XR81;N(-1)=-1:80;R80;XR80;');
        Observer.Expect('02_QS', 'No|');
        Observer.Expect('03_A', '100|1000|300|A(V):80;R100;XR100;F(=>)=Y:100;R100;XR100;N(1)=1:101;R101;XR101;N(1)=1:102;R102;XR102;N(1)=1:103;R103;XR103;N(1)=1:104;R104;XR104;N(1)=1:105;R105;XR105;N(1)=1:106;R106;XR106;N(1)=1:107;R107;XR107;N(1)=1:108;R108;XR108;N(1)=1:109;R109;XR109;N(1)=1:110;R110;XR110;N(1)=1:111;R111;XR111;N(1)=1:112;R112;XR112;N(1)=1:113;R113;XR113;N(1)=1:114;R114;XR114;N(1)=1:115;R115;XR115;N(1)=1:116;R116;XR116;N(1)=1:117;R117;XR117;N(1)=1:118;R118;XR118;N(1)=1:119;R119;XR119;R100;XR100;N(-1)=-1:99;R99;XR99;N(-1)=-1:98;R98;XR98;N(-1)=-1:97;R97;XR97;N(-1)=-1:96;R96;XR96;N(-1)=-1:95;R95;XR95;N(-1)=-1:94;R94;XR94;N(-1)=-1:93;R93;XR93;N(-1)=-1:92;R92;XR92;N(-1)=-1:91;R91;XR91;N(-1)=-1:90;R90;XR90;N(-1)=-1:89;R89;XR89;N(-1)=-1:88;R88;XR88;N(-1)=-1:87;R87;XR87;N(-1)=-1:86;R86;XR86;N(-1)=-1:85;R85;XR85;N(-1)=-1:84;R84;XR84;N(-1)=-1:83;R83;XR83;N(-1)=-1:82;R82;XR82;N(-1)=-1:81;R81;XR81;N(-1)=-1:80;R80;XR80;');
        Observer.Expect('04_P', 'Yes|99|990|297|');
        Observer.Expect('05_P', 'Yes|98|980|294|');
        Observer.Expect('06_N', 'Yes|99|990|297|');
        Observer.Expect('07_closed', '|R99;XR99;XC;');
        Observer.Verify();
    end;

    // CLAIM: Visible of the shown added CardPart answers Yes, and every other step equals
    //  PartHidden_RunModal_Refill_VisibleAnswersNo.
    [Test]
    [HandlerFunctions('HandlerReads')]
    procedure PartShown_RunModal_Refill_VisibleAnswersYes()
    begin
        InitializeReads('QS,L2,P,P,N');
        Switches.Set(false, false, true, false);
        RunModalHost(Page::"XA RFR Host");
        Observer.Expect('01_open', '100|1000|300|XO;O;XRO;CO;U(G/0):0;XG;F(=><)=Y:100;R100;XR100;N(1)=1:101;R101;XR101;N(1)=1:102;R102;XR102;N(1)=1:103;R103;XR103;N(1)=1:104;R104;XR104;N(1)=1:105;R105;XR105;N(1)=1:106;R106;XR106;N(1)=1:107;R107;XR107;N(1)=1:108;R108;XR108;N(1)=1:109;R109;XR109;N(1)=1:110;R110;XR110;N(1)=1:111;R111;XR111;N(1)=1:112;R112;XR112;N(1)=1:113;R113;XR113;N(1)=1:114;R114;XR114;N(1)=1:115;R115;XR115;N(1)=1:116;R116;XR116;N(1)=1:117;R117;XR117;N(1)=1:118;R118;XR118;N(1)=1:119;R119;XR119;R100;XR100;N(-1)=-1:99;R99;XR99;N(-1)=-1:98;R98;XR98;N(-1)=-1:97;R97;XR97;N(-1)=-1:96;R96;XR96;N(-1)=-1:95;R95;XR95;N(-1)=-1:94;R94;XR94;N(-1)=-1:93;R93;XR93;N(-1)=-1:92;R92;XR92;N(-1)=-1:91;R91;XR91;N(-1)=-1:90;R90;XR90;N(-1)=-1:89;R89;XR89;N(-1)=-1:88;R88;XR88;N(-1)=-1:87;R87;XR87;N(-1)=-1:86;R86;XR86;N(-1)=-1:85;R85;XR85;N(-1)=-1:84;R84;XR84;N(-1)=-1:83;R83;XR83;N(-1)=-1:82;R82;XR82;N(-1)=-1:81;R81;XR81;N(-1)=-1:80;R80;XR80;');
        Observer.Expect('02_QS', 'Yes|');
        Observer.Expect('03_L2', '101|1010|303|U(V/2):80;XA;R100;XR100;F(=>)=Y:101;R101;XR101;N(1)=1:103;R103;XR103;N(1)=1:105;R105;XR105;N(1)=1:107;R107;XR107;N(1)=1:109;R109;XR109;N(1)=1:111;R111;XR111;N(1)=1:113;R113;XR113;N(1)=1:115;R115;XR115;N(1)=1:117;R117;XR117;N(1)=1:119;R119;XR119;N(1)=1:121;R121;XR121;N(1)=1:123;R123;XR123;N(1)=1:125;R125;XR125;N(1)=1:127;R127;XR127;N(1)=1:129;R129;XR129;N(1)=1:131;R131;XR131;N(1)=1:133;R133;XR133;N(1)=1:135;R135;XR135;N(1)=1:137;R137;XR137;N(1)=1:139;R139;XR139;R101;XR101;N(-1)=-1:99;R99;XR99;N(-1)=-1:97;R97;XR97;N(-1)=-1:95;R95;XR95;N(-1)=-1:93;R93;XR93;N(-1)=-1:91;R91;XR91;N(-1)=-1:89;R89;XR89;N(-1)=-1:87;R87;XR87;N(-1)=-1:85;R85;XR85;N(-1)=-1:83;R83;XR83;N(-1)=-1:81;R81;XR81;N(-1)=-1:79;R79;XR79;N(-1)=-1:77;R77;XR77;N(-1)=-1:75;R75;XR75;N(-1)=-1:73;R73;XR73;N(-1)=-1:71;R71;XR71;N(-1)=-1:69;R69;XR69;N(-1)=-1:67;R67;XR67;N(-1)=-1:65;R65;XR65;N(-1)=-1:63;R63;XR63;N(-1)=-1:61;R61;XR61;');
        Observer.Expect('04_P', 'Yes|99|990|297|');
        Observer.Expect('05_P', 'Yes|97|970|291|');
        Observer.Expect('06_N', 'Yes|99|990|297|');
        Observer.Expect('07_closed', '|R99;XR99;XC;');
        Observer.Verify();
    end;

    // CLAIM: Visible of the shown added CardPart answers Yes, and every other step equals
    //  PartHidden_RunModal_UpdateOnly_VisibleAnswersNo.
    [Test]
    [HandlerFunctions('HandlerReads')]
    procedure PartShown_RunModal_UpdateOnly_VisibleAnswersYes()
    begin
        InitializeReads('QS,A,P,P,N');
        Switches.Set(false, false, true, false);
        RunModalHost(Page::"XA RFR Host");
        Observer.Expect('01_open', '100|1000|300|XO;O;XRO;CO;U(G/0):0;XG;F(=><)=Y:100;R100;XR100;N(1)=1:101;R101;XR101;N(1)=1:102;R102;XR102;N(1)=1:103;R103;XR103;N(1)=1:104;R104;XR104;N(1)=1:105;R105;XR105;N(1)=1:106;R106;XR106;N(1)=1:107;R107;XR107;N(1)=1:108;R108;XR108;N(1)=1:109;R109;XR109;N(1)=1:110;R110;XR110;N(1)=1:111;R111;XR111;N(1)=1:112;R112;XR112;N(1)=1:113;R113;XR113;N(1)=1:114;R114;XR114;N(1)=1:115;R115;XR115;N(1)=1:116;R116;XR116;N(1)=1:117;R117;XR117;N(1)=1:118;R118;XR118;N(1)=1:119;R119;XR119;R100;XR100;N(-1)=-1:99;R99;XR99;N(-1)=-1:98;R98;XR98;N(-1)=-1:97;R97;XR97;N(-1)=-1:96;R96;XR96;N(-1)=-1:95;R95;XR95;N(-1)=-1:94;R94;XR94;N(-1)=-1:93;R93;XR93;N(-1)=-1:92;R92;XR92;N(-1)=-1:91;R91;XR91;N(-1)=-1:90;R90;XR90;N(-1)=-1:89;R89;XR89;N(-1)=-1:88;R88;XR88;N(-1)=-1:87;R87;XR87;N(-1)=-1:86;R86;XR86;N(-1)=-1:85;R85;XR85;N(-1)=-1:84;R84;XR84;N(-1)=-1:83;R83;XR83;N(-1)=-1:82;R82;XR82;N(-1)=-1:81;R81;XR81;N(-1)=-1:80;R80;XR80;');
        Observer.Expect('02_QS', 'Yes|');
        Observer.Expect('03_A', '100|1000|300|A(V):80;R100;XR100;F(=>)=Y:100;R100;XR100;N(1)=1:101;R101;XR101;N(1)=1:102;R102;XR102;N(1)=1:103;R103;XR103;N(1)=1:104;R104;XR104;N(1)=1:105;R105;XR105;N(1)=1:106;R106;XR106;N(1)=1:107;R107;XR107;N(1)=1:108;R108;XR108;N(1)=1:109;R109;XR109;N(1)=1:110;R110;XR110;N(1)=1:111;R111;XR111;N(1)=1:112;R112;XR112;N(1)=1:113;R113;XR113;N(1)=1:114;R114;XR114;N(1)=1:115;R115;XR115;N(1)=1:116;R116;XR116;N(1)=1:117;R117;XR117;N(1)=1:118;R118;XR118;N(1)=1:119;R119;XR119;R100;XR100;N(-1)=-1:99;R99;XR99;N(-1)=-1:98;R98;XR98;N(-1)=-1:97;R97;XR97;N(-1)=-1:96;R96;XR96;N(-1)=-1:95;R95;XR95;N(-1)=-1:94;R94;XR94;N(-1)=-1:93;R93;XR93;N(-1)=-1:92;R92;XR92;N(-1)=-1:91;R91;XR91;N(-1)=-1:90;R90;XR90;N(-1)=-1:89;R89;XR89;N(-1)=-1:88;R88;XR88;N(-1)=-1:87;R87;XR87;N(-1)=-1:86;R86;XR86;N(-1)=-1:85;R85;XR85;N(-1)=-1:84;R84;XR84;N(-1)=-1:83;R83;XR83;N(-1)=-1:82;R82;XR82;N(-1)=-1:81;R81;XR81;N(-1)=-1:80;R80;XR80;');
        Observer.Expect('04_P', 'Yes|99|990|297|');
        Observer.Expect('05_P', 'Yes|98|980|294|');
        Observer.Expect('06_N', 'Yes|99|990|297|');
        Observer.Expect('07_closed', '|R99;XR99;XC;');
        Observer.Verify();
    end;

    // CLAIM: a bound manual subscriber runs once for each row read, after the page trigger and before the extension's, and not on
    //  the moves; without its entries every step equals Ctl_RunModal_Refill_MovesRunNoTrigger.
    [Test]
    [HandlerFunctions('HandlerReads')]
    procedure Bound_RunModal_Refill_SubscriberRunsPerRowRead()
    var
        ManualSub: Codeunit "PAG RFR Manual Sub";
    begin
        InitializeReads('L2,P,P,N');
        BindSubscription(ManualSub);
        RunModalHost(Page::"XA RFR Host");
        Observer.Expect('01_open', '100|1000|300|XO;O;XRO;CO;U(G/0):0;XG;F(=><)=Y:100;R100;M100;XR100;N(1)=1:101;R101;M101;XR101;N(1)=1:102;R102;M102;XR102;N(1)=1:103;R103;M103;XR103;N(1)=1:104;R104;M104;XR104;N(1)=1:105;R105;M105;XR105;N(1)=1:106;R106;M106;XR106;N(1)=1:107;R107;M107;XR107;N(1)=1:108;R108;M108;XR108;N(1)=1:109;R109;M109;XR109;N(1)=1:110;R110;M110;XR110;N(1)=1:111;R111;M111;XR111;N(1)=1:112;R112;M112;XR112;N(1)=1:113;R113;M113;XR113;N(1)=1:114;R114;M114;XR114;N(1)=1:115;R115;M115;XR115;N(1)=1:116;R116;M116;XR116;N(1)=1:117;R117;M117;XR117;N(1)=1:118;R118;M118;XR118;N(1)=1:119;R119;M119;XR119;R100;M100;XR100;N(-1)=-1:99;R99;M99;XR99;N(-1)=-1:98;R98;M98;XR98;N(-1)=-1:97;R97;M97;XR97;N(-1)=-1:96;R96;M96;XR96;N(-1)=-1:95;R95;M95;XR95;N(-1)=-1:94;R94;M94;XR94;N(-1)=-1:93;R93;M93;XR93;N(-1)=-1:92;R92;M92;XR92;N(-1)=-1:91;R91;M91;XR91;N(-1)=-1:90;R90;M90;XR90;N(-1)=-1:89;R89;M89;XR89;N(-1)=-1:88;R88;M88;XR88;N(-1)=-1:87;R87;M87;XR87;N(-1)=-1:86;R86;M86;XR86;N(-1)=-1:85;R85;M85;XR85;N(-1)=-1:84;R84;M84;XR84;N(-1)=-1:83;R83;M83;XR83;N(-1)=-1:82;R82;M82;XR82;N(-1)=-1:81;R81;M81;XR81;N(-1)=-1:80;R80;M80;XR80;');
        Observer.Expect('02_L2', '101|1010|303|U(V/2):80;XA;R100;M100;XR100;F(=>)=Y:101;R101;M101;XR101;N(1)=1:103;R103;M103;XR103;N(1)=1:105;R105;M105;XR105;N(1)=1:107;R107;M107;XR107;N(1)=1:109;R109;M109;XR109;N(1)=1:111;R111;M111;XR111;N(1)=1:113;R113;M113;XR113;N(1)=1:115;R115;M115;XR115;N(1)=1:117;R117;M117;XR117;N(1)=1:119;R119;M119;XR119;N(1)=1:121;R121;M121;XR121;N(1)=1:123;R123;M123;XR123;N(1)=1:125;R125;M125;XR125;N(1)=1:127;R127;M127;XR127;N(1)=1:129;R129;M129;XR129;N(1)=1:131;R131;M131;XR131;N(1)=1:133;R133;M133;XR133;N(1)=1:135;R135;M135;XR135;N(1)=1:137;R137;M137;XR137;N(1)=1:139;R139;M139;XR139;R101;M101;XR101;N(-1)=-1:99;R99;M99;XR99;N(-1)=-1:97;R97;M97;XR97;N(-1)=-1:95;R95;M95;XR95;N(-1)=-1:93;R93;M93;XR93;N(-1)=-1:91;R91;M91;XR91;N(-1)=-1:89;R89;M89;XR89;N(-1)=-1:87;R87;M87;XR87;N(-1)=-1:85;R85;M85;XR85;N(-1)=-1:83;R83;M83;XR83;N(-1)=-1:81;R81;M81;XR81;N(-1)=-1:79;R79;M79;XR79;N(-1)=-1:77;R77;M77;XR77;N(-1)=-1:75;R75;M75;XR75;N(-1)=-1:73;R73;M73;XR73;N(-1)=-1:71;R71;M71;XR71;N(-1)=-1:69;R69;M69;XR69;N(-1)=-1:67;R67;M67;XR67;N(-1)=-1:65;R65;M65;XR65;N(-1)=-1:63;R63;M63;XR63;N(-1)=-1:61;R61;M61;XR61;');
        Observer.Expect('03_P', 'Yes|99|990|297|');
        Observer.Expect('04_P', 'Yes|97|970|291|');
        Observer.Expect('05_N', 'Yes|99|990|297|');
        Observer.Expect('06_closed', '|R99;M99;XR99;XC;');
        Observer.Verify();
    end;

    // CLAIM: a bound manual subscriber runs once for each row read, after the page trigger and before the extension's, and not on
    //  the moves; without its entries every step equals Ctl_RunModal_UpdateOnly_MovesRunNoTrigger.
    [Test]
    [HandlerFunctions('HandlerReads')]
    procedure Bound_RunModal_UpdateOnly_SubscriberRunsPerRowRead()
    var
        ManualSub: Codeunit "PAG RFR Manual Sub";
    begin
        InitializeReads('A,P,P,N');
        BindSubscription(ManualSub);
        RunModalHost(Page::"XA RFR Host");
        Observer.Expect('01_open', '100|1000|300|XO;O;XRO;CO;U(G/0):0;XG;F(=><)=Y:100;R100;M100;XR100;N(1)=1:101;R101;M101;XR101;N(1)=1:102;R102;M102;XR102;N(1)=1:103;R103;M103;XR103;N(1)=1:104;R104;M104;XR104;N(1)=1:105;R105;M105;XR105;N(1)=1:106;R106;M106;XR106;N(1)=1:107;R107;M107;XR107;N(1)=1:108;R108;M108;XR108;N(1)=1:109;R109;M109;XR109;N(1)=1:110;R110;M110;XR110;N(1)=1:111;R111;M111;XR111;N(1)=1:112;R112;M112;XR112;N(1)=1:113;R113;M113;XR113;N(1)=1:114;R114;M114;XR114;N(1)=1:115;R115;M115;XR115;N(1)=1:116;R116;M116;XR116;N(1)=1:117;R117;M117;XR117;N(1)=1:118;R118;M118;XR118;N(1)=1:119;R119;M119;XR119;R100;M100;XR100;N(-1)=-1:99;R99;M99;XR99;N(-1)=-1:98;R98;M98;XR98;N(-1)=-1:97;R97;M97;XR97;N(-1)=-1:96;R96;M96;XR96;N(-1)=-1:95;R95;M95;XR95;N(-1)=-1:94;R94;M94;XR94;N(-1)=-1:93;R93;M93;XR93;N(-1)=-1:92;R92;M92;XR92;N(-1)=-1:91;R91;M91;XR91;N(-1)=-1:90;R90;M90;XR90;N(-1)=-1:89;R89;M89;XR89;N(-1)=-1:88;R88;M88;XR88;N(-1)=-1:87;R87;M87;XR87;N(-1)=-1:86;R86;M86;XR86;N(-1)=-1:85;R85;M85;XR85;N(-1)=-1:84;R84;M84;XR84;N(-1)=-1:83;R83;M83;XR83;N(-1)=-1:82;R82;M82;XR82;N(-1)=-1:81;R81;M81;XR81;N(-1)=-1:80;R80;M80;XR80;');
        Observer.Expect('02_A', '100|1000|300|A(V):80;R100;M100;XR100;F(=>)=Y:100;R100;M100;XR100;N(1)=1:101;R101;M101;XR101;N(1)=1:102;R102;M102;XR102;N(1)=1:103;R103;M103;XR103;N(1)=1:104;R104;M104;XR104;N(1)=1:105;R105;M105;XR105;N(1)=1:106;R106;M106;XR106;N(1)=1:107;R107;M107;XR107;N(1)=1:108;R108;M108;XR108;N(1)=1:109;R109;M109;XR109;N(1)=1:110;R110;M110;XR110;N(1)=1:111;R111;M111;XR111;N(1)=1:112;R112;M112;XR112;N(1)=1:113;R113;M113;XR113;N(1)=1:114;R114;M114;XR114;N(1)=1:115;R115;M115;XR115;N(1)=1:116;R116;M116;XR116;N(1)=1:117;R117;M117;XR117;N(1)=1:118;R118;M118;XR118;N(1)=1:119;R119;M119;XR119;R100;M100;XR100;N(-1)=-1:99;R99;M99;XR99;N(-1)=-1:98;R98;M98;XR98;N(-1)=-1:97;R97;M97;XR97;N(-1)=-1:96;R96;M96;XR96;N(-1)=-1:95;R95;M95;XR95;N(-1)=-1:94;R94;M94;XR94;N(-1)=-1:93;R93;M93;XR93;N(-1)=-1:92;R92;M92;XR92;N(-1)=-1:91;R91;M91;XR91;N(-1)=-1:90;R90;M90;XR90;N(-1)=-1:89;R89;M89;XR89;N(-1)=-1:88;R88;M88;XR88;N(-1)=-1:87;R87;M87;XR87;N(-1)=-1:86;R86;M86;XR86;N(-1)=-1:85;R85;M85;XR85;N(-1)=-1:84;R84;M84;XR84;N(-1)=-1:83;R83;M83;XR83;N(-1)=-1:82;R82;M82;XR82;N(-1)=-1:81;R81;M81;XR81;N(-1)=-1:80;R80;M80;XR80;');
        Observer.Expect('03_P', 'Yes|99|990|297|');
        Observer.Expect('04_P', 'Yes|98|980|294|');
        Observer.Expect('05_N', 'Yes|99|990|297|');
        Observer.Expect('06_closed', '|R99;M99;XR99;XC;');
        Observer.Verify();
    end;

    // CLAIM: a refill to length 3 and then one to length 2 read the part again each time; the second reads and moves as
    //  Ctl_RunModal_Refill_MovesRunNoTrigger, and only the cursor row the lines record when it is asked differs (40, there
    //  80).
    [Test]
    [HandlerFunctions('HandlerReads')]
    procedure TwoRefills_RunModal_Refill_SecondReadsAsOne()
    begin
        InitializeReads('L3,L2,P,P,N');
        RunModalHost(Page::"XA RFR Host");
        Observer.Expect('01_open', '100|1000|300|XO;O;XRO;CO;U(G/0):0;XG;F(=><)=Y:100;R100;XR100;N(1)=1:101;R101;XR101;N(1)=1:102;R102;XR102;N(1)=1:103;R103;XR103;N(1)=1:104;R104;XR104;N(1)=1:105;R105;XR105;N(1)=1:106;R106;XR106;N(1)=1:107;R107;XR107;N(1)=1:108;R108;XR108;N(1)=1:109;R109;XR109;N(1)=1:110;R110;XR110;N(1)=1:111;R111;XR111;N(1)=1:112;R112;XR112;N(1)=1:113;R113;XR113;N(1)=1:114;R114;XR114;N(1)=1:115;R115;XR115;N(1)=1:116;R116;XR116;N(1)=1:117;R117;XR117;N(1)=1:118;R118;XR118;N(1)=1:119;R119;XR119;R100;XR100;N(-1)=-1:99;R99;XR99;N(-1)=-1:98;R98;XR98;N(-1)=-1:97;R97;XR97;N(-1)=-1:96;R96;XR96;N(-1)=-1:95;R95;XR95;N(-1)=-1:94;R94;XR94;N(-1)=-1:93;R93;XR93;N(-1)=-1:92;R92;XR92;N(-1)=-1:91;R91;XR91;N(-1)=-1:90;R90;XR90;N(-1)=-1:89;R89;XR89;N(-1)=-1:88;R88;XR88;N(-1)=-1:87;R87;XR87;N(-1)=-1:86;R86;XR86;N(-1)=-1:85;R85;XR85;N(-1)=-1:84;R84;XR84;N(-1)=-1:83;R83;XR83;N(-1)=-1:82;R82;XR82;N(-1)=-1:81;R81;XR81;N(-1)=-1:80;R80;XR80;');
        Observer.Expect('02_L3', '100|1000|300|U(V/3):80;XA;R100;XR100;F(=>)=Y:100;R100;XR100;N(1)=1:103;R103;XR103;N(1)=1:106;R106;XR106;N(1)=1:109;R109;XR109;N(1)=1:112;R112;XR112;N(1)=1:115;R115;XR115;N(1)=1:118;R118;XR118;N(1)=1:121;R121;XR121;N(1)=1:124;R124;XR124;N(1)=1:127;R127;XR127;N(1)=1:130;R130;XR130;N(1)=1:133;R133;XR133;N(1)=1:136;R136;XR136;N(1)=1:139;R139;XR139;N(1)=1:142;R142;XR142;N(1)=1:145;R145;XR145;N(1)=1:148;R148;XR148;N(1)=1:151;R151;XR151;N(1)=1:154;R154;XR154;N(1)=1:157;R157;XR157;R100;XR100;N(-1)=-1:97;R97;XR97;N(-1)=-1:94;R94;XR94;N(-1)=-1:91;R91;XR91;N(-1)=-1:88;R88;XR88;N(-1)=-1:85;R85;XR85;N(-1)=-1:82;R82;XR82;N(-1)=-1:79;R79;XR79;N(-1)=-1:76;R76;XR76;N(-1)=-1:73;R73;XR73;N(-1)=-1:70;R70;XR70;N(-1)=-1:67;R67;XR67;N(-1)=-1:64;R64;XR64;N(-1)=-1:61;R61;XR61;N(-1)=-1:58;R58;XR58;N(-1)=-1:55;R55;XR55;N(-1)=-1:52;R52;XR52;N(-1)=-1:49;R49;XR49;N(-1)=-1:46;R46;XR46;N(-1)=-1:43;R43;XR43;N(-1)=-1:40;R40;XR40;');
        Observer.Expect('03_L2', '101|1010|303|U(V/2):40;XA;R100;XR100;F(=>)=Y:101;R101;XR101;N(1)=1:103;R103;XR103;N(1)=1:105;R105;XR105;N(1)=1:107;R107;XR107;N(1)=1:109;R109;XR109;N(1)=1:111;R111;XR111;N(1)=1:113;R113;XR113;N(1)=1:115;R115;XR115;N(1)=1:117;R117;XR117;N(1)=1:119;R119;XR119;N(1)=1:121;R121;XR121;N(1)=1:123;R123;XR123;N(1)=1:125;R125;XR125;N(1)=1:127;R127;XR127;N(1)=1:129;R129;XR129;N(1)=1:131;R131;XR131;N(1)=1:133;R133;XR133;N(1)=1:135;R135;XR135;N(1)=1:137;R137;XR137;N(1)=1:139;R139;XR139;R101;XR101;N(-1)=-1:99;R99;XR99;N(-1)=-1:97;R97;XR97;N(-1)=-1:95;R95;XR95;N(-1)=-1:93;R93;XR93;N(-1)=-1:91;R91;XR91;N(-1)=-1:89;R89;XR89;N(-1)=-1:87;R87;XR87;N(-1)=-1:85;R85;XR85;N(-1)=-1:83;R83;XR83;N(-1)=-1:81;R81;XR81;N(-1)=-1:79;R79;XR79;N(-1)=-1:77;R77;XR77;N(-1)=-1:75;R75;XR75;N(-1)=-1:73;R73;XR73;N(-1)=-1:71;R71;XR71;N(-1)=-1:69;R69;XR69;N(-1)=-1:67;R67;XR67;N(-1)=-1:65;R65;XR65;N(-1)=-1:63;R63;XR63;N(-1)=-1:61;R61;XR61;');
        Observer.Expect('04_P', 'Yes|99|990|297|');
        Observer.Expect('05_P', 'Yes|97|970|291|');
        Observer.Expect('06_N', 'Yes|99|990|297|');
        Observer.Expect('07_closed', '|R99;XR99;XC;');
        Observer.Verify();
    end;

    // CLAIM: the actions the host extension adds declare no OnAction or RunObject, so reading their Visible raises
    //  TestActionNotFound before the first move and after the walk
    //  (tests/al-language/datatypes/testfield/visible/TestPageLabelControlContracts.al:140); every other step equals
    //  Ctl_RunModal_Refill_MovesRunNoTrigger.
    [Test]
    [HandlerFunctions('HandlerReads')]
    procedure ActionsRead_RunModal_Refill_ActionWithNoOnActionOrRunObjectNotOnPage()
    begin
        InitializeReads('L2,Z,P,P,N,Z');
        RunModalHost(Page::"XA RFR Host");
        Observer.Expect('01_open', '100|1000|300|XO;O;XRO;CO;U(G/0):0;XG;F(=><)=Y:100;R100;XR100;N(1)=1:101;R101;XR101;N(1)=1:102;R102;XR102;N(1)=1:103;R103;XR103;N(1)=1:104;R104;XR104;N(1)=1:105;R105;XR105;N(1)=1:106;R106;XR106;N(1)=1:107;R107;XR107;N(1)=1:108;R108;XR108;N(1)=1:109;R109;XR109;N(1)=1:110;R110;XR110;N(1)=1:111;R111;XR111;N(1)=1:112;R112;XR112;N(1)=1:113;R113;XR113;N(1)=1:114;R114;XR114;N(1)=1:115;R115;XR115;N(1)=1:116;R116;XR116;N(1)=1:117;R117;XR117;N(1)=1:118;R118;XR118;N(1)=1:119;R119;XR119;R100;XR100;N(-1)=-1:99;R99;XR99;N(-1)=-1:98;R98;XR98;N(-1)=-1:97;R97;XR97;N(-1)=-1:96;R96;XR96;N(-1)=-1:95;R95;XR95;N(-1)=-1:94;R94;XR94;N(-1)=-1:93;R93;XR93;N(-1)=-1:92;R92;XR92;N(-1)=-1:91;R91;XR91;N(-1)=-1:90;R90;XR90;N(-1)=-1:89;R89;XR89;N(-1)=-1:88;R88;XR88;N(-1)=-1:87;R87;XR87;N(-1)=-1:86;R86;XR86;N(-1)=-1:85;R85;XR85;N(-1)=-1:84;R84;XR84;N(-1)=-1:83;R83;XR83;N(-1)=-1:82;R82;XR82;N(-1)=-1:81;R81;XR81;N(-1)=-1:80;R80;XR80;');
        Observer.Expect('02_L2', '101|1010|303|U(V/2):80;XA;R100;XR100;F(=>)=Y:101;R101;XR101;N(1)=1:103;R103;XR103;N(1)=1:105;R105;XR105;N(1)=1:107;R107;XR107;N(1)=1:109;R109;XR109;N(1)=1:111;R111;XR111;N(1)=1:113;R113;XR113;N(1)=1:115;R115;XR115;N(1)=1:117;R117;XR117;N(1)=1:119;R119;XR119;N(1)=1:121;R121;XR121;N(1)=1:123;R123;XR123;N(1)=1:125;R125;XR125;N(1)=1:127;R127;XR127;N(1)=1:129;R129;XR129;N(1)=1:131;R131;XR131;N(1)=1:133;R133;XR133;N(1)=1:135;R135;XR135;N(1)=1:137;R137;XR137;N(1)=1:139;R139;XR139;R101;XR101;N(-1)=-1:99;R99;XR99;N(-1)=-1:97;R97;XR97;N(-1)=-1:95;R95;XR95;N(-1)=-1:93;R93;XR93;N(-1)=-1:91;R91;XR91;N(-1)=-1:89;R89;XR89;N(-1)=-1:87;R87;XR87;N(-1)=-1:85;R85;XR85;N(-1)=-1:83;R83;XR83;N(-1)=-1:81;R81;XR81;N(-1)=-1:79;R79;XR79;N(-1)=-1:77;R77;XR77;N(-1)=-1:75;R75;XR75;N(-1)=-1:73;R73;XR73;N(-1)=-1:71;R71;XR71;N(-1)=-1:69;R69;XR69;N(-1)=-1:67;R67;XR67;N(-1)=-1:65;R65;XR65;N(-1)=-1:63;R63;XR63;N(-1)=-1:61;R61;XR61;');
        Observer.Expect('Z|text', 'The action with ID = n is not found on the page.');
        Observer.Expect('Z|code', 'TestActionNotFound');
        Observer.Expect('03_P', 'Yes|99|990|297|');
        Observer.Expect('04_P', 'Yes|97|970|291|');
        Observer.Expect('05_N', 'Yes|99|990|297|');
        Observer.Expect('Z|text', 'The action with ID = n is not found on the page.');
        Observer.Expect('Z|code', 'TestActionNotFound');
        Observer.Expect('06_closed', '|R99;XR99;XC;');
        Observer.Verify();
    end;

    // CLAIM: with the extensions' triggers at work the host calls the CardPart at the open (CH(G)) and in PeriodLen's
    //  OnAfterValidate (CH(A)); every other step equals PartShown_RunModal_Refill_VisibleAnswersYes.
    [Test]
    [HandlerFunctions('HandlerReads')]
    procedure RunState_RunModal_Refill_CardPartCalledAtOpenAndValidate()
    begin
        InitializeReads('QS,L2,P,P,N');
        Switches.Set(false, false, true, true);
        RunModalHost(Page::"XA RFR Host");
        Observer.Expect('01_open', '100|1000|300|XO;O;XRO;CO;U(G/0):0;XG;CH(G);F(=><)=Y:100;R100;XR100;N(1)=1:101;R101;XR101;N(1)=1:102;R102;XR102;N(1)=1:103;R103;XR103;N(1)=1:104;R104;XR104;N(1)=1:105;R105;XR105;N(1)=1:106;R106;XR106;N(1)=1:107;R107;XR107;N(1)=1:108;R108;XR108;N(1)=1:109;R109;XR109;N(1)=1:110;R110;XR110;N(1)=1:111;R111;XR111;N(1)=1:112;R112;XR112;N(1)=1:113;R113;XR113;N(1)=1:114;R114;XR114;N(1)=1:115;R115;XR115;N(1)=1:116;R116;XR116;N(1)=1:117;R117;XR117;N(1)=1:118;R118;XR118;N(1)=1:119;R119;XR119;R100;XR100;N(-1)=-1:99;R99;XR99;N(-1)=-1:98;R98;XR98;N(-1)=-1:97;R97;XR97;N(-1)=-1:96;R96;XR96;N(-1)=-1:95;R95;XR95;N(-1)=-1:94;R94;XR94;N(-1)=-1:93;R93;XR93;N(-1)=-1:92;R92;XR92;N(-1)=-1:91;R91;XR91;N(-1)=-1:90;R90;XR90;N(-1)=-1:89;R89;XR89;N(-1)=-1:88;R88;XR88;N(-1)=-1:87;R87;XR87;N(-1)=-1:86;R86;XR86;N(-1)=-1:85;R85;XR85;N(-1)=-1:84;R84;XR84;N(-1)=-1:83;R83;XR83;N(-1)=-1:82;R82;XR82;N(-1)=-1:81;R81;XR81;N(-1)=-1:80;R80;XR80;');
        Observer.Expect('02_QS', 'Yes|');
        Observer.Expect('03_L2', '101|1010|303|U(V/2):80;XA;CH(A);R100;XR100;F(=>)=Y:101;R101;XR101;N(1)=1:103;R103;XR103;N(1)=1:105;R105;XR105;N(1)=1:107;R107;XR107;N(1)=1:109;R109;XR109;N(1)=1:111;R111;XR111;N(1)=1:113;R113;XR113;N(1)=1:115;R115;XR115;N(1)=1:117;R117;XR117;N(1)=1:119;R119;XR119;N(1)=1:121;R121;XR121;N(1)=1:123;R123;XR123;N(1)=1:125;R125;XR125;N(1)=1:127;R127;XR127;N(1)=1:129;R129;XR129;N(1)=1:131;R131;XR131;N(1)=1:133;R133;XR133;N(1)=1:135;R135;XR135;N(1)=1:137;R137;XR137;N(1)=1:139;R139;XR139;R101;XR101;N(-1)=-1:99;R99;XR99;N(-1)=-1:97;R97;XR97;N(-1)=-1:95;R95;XR95;N(-1)=-1:93;R93;XR93;N(-1)=-1:91;R91;XR91;N(-1)=-1:89;R89;XR89;N(-1)=-1:87;R87;XR87;N(-1)=-1:85;R85;XR85;N(-1)=-1:83;R83;XR83;N(-1)=-1:81;R81;XR81;N(-1)=-1:79;R79;XR79;N(-1)=-1:77;R77;XR77;N(-1)=-1:75;R75;XR75;N(-1)=-1:73;R73;XR73;N(-1)=-1:71;R71;XR71;N(-1)=-1:69;R69;XR69;N(-1)=-1:67;R67;XR67;N(-1)=-1:65;R65;XR65;N(-1)=-1:63;R63;XR63;N(-1)=-1:61;R61;XR61;');
        Observer.Expect('04_P', 'Yes|99|990|297|');
        Observer.Expect('05_P', 'Yes|97|970|291|');
        Observer.Expect('06_N', 'Yes|99|990|297|');
        Observer.Expect('07_closed', '|R99;XR99;XC;');
        Observer.Verify();
    end;

    // CLAIM: the set control read, a read-only control read, the shown CardPart read and the subscriber bound together: the reads
    //  run nothing, the subscriber runs once per row read, and the moves answer days 99, 97, 99 with no trigger.
    [Test]
    [HandlerFunctions('HandlerReads')]
    procedure Four_RunModal_Refill_ReadsRunNothing_MovesRunNoTrigger()
    var
        ManualSub: Codeunit "PAG RFR Manual Sub";
    begin
        InitializeReads('QP,QA,QS,L2,P,P,N');
        Switches.Set(true, false, true, false);
        BindSubscription(ManualSub);
        RunModalHost(Page::"XA RFR Host");
        Observer.Expect('01_open', '100|1000|300|XO;O;XRO;CO;U(G/0):0;XG;F(=><)=Y:100;R100;M100;XR100;N(1)=1:101;R101;M101;XR101;N(1)=1:102;R102;M102;XR102;N(1)=1:103;R103;M103;XR103;N(1)=1:104;R104;M104;XR104;N(1)=1:105;R105;M105;XR105;N(1)=1:106;R106;M106;XR106;N(1)=1:107;R107;M107;XR107;N(1)=1:108;R108;M108;XR108;N(1)=1:109;R109;M109;XR109;N(1)=1:110;R110;M110;XR110;N(1)=1:111;R111;M111;XR111;N(1)=1:112;R112;M112;XR112;N(1)=1:113;R113;M113;XR113;N(1)=1:114;R114;M114;XR114;N(1)=1:115;R115;M115;XR115;N(1)=1:116;R116;M116;XR116;N(1)=1:117;R117;M117;XR117;N(1)=1:118;R118;M118;XR118;N(1)=1:119;R119;M119;XR119;R100;M100;XR100;N(-1)=-1:99;R99;M99;XR99;N(-1)=-1:98;R98;M98;XR98;N(-1)=-1:97;R97;M97;XR97;N(-1)=-1:96;R96;M96;XR96;N(-1)=-1:95;R95;M95;XR95;N(-1)=-1:94;R94;M94;XR94;N(-1)=-1:93;R93;M93;XR93;N(-1)=-1:92;R92;M92;XR92;N(-1)=-1:91;R91;M91;XR91;N(-1)=-1:90;R90;M90;XR90;N(-1)=-1:89;R89;M89;XR89;N(-1)=-1:88;R88;M88;XR88;N(-1)=-1:87;R87;M87;XR87;N(-1)=-1:86;R86;M86;XR86;N(-1)=-1:85;R85;M85;XR85;N(-1)=-1:84;R84;M84;XR84;N(-1)=-1:83;R83;M83;XR83;N(-1)=-1:82;R82;M82;XR82;N(-1)=-1:81;R81;M81;XR81;N(-1)=-1:80;R80;M80;XR80;');
        Observer.Expect('02_QP', '0|Yes|');
        Observer.Expect('03_QA', 'No|No|');
        Observer.Expect('04_QS', 'Yes|');
        Observer.Expect('05_L2', '101|1010|303|U(V/2):80;XA;R100;M100;XR100;F(=>)=Y:101;R101;M101;XR101;N(1)=1:103;R103;M103;XR103;N(1)=1:105;R105;M105;XR105;N(1)=1:107;R107;M107;XR107;N(1)=1:109;R109;M109;XR109;N(1)=1:111;R111;M111;XR111;N(1)=1:113;R113;M113;XR113;N(1)=1:115;R115;M115;XR115;N(1)=1:117;R117;M117;XR117;N(1)=1:119;R119;M119;XR119;N(1)=1:121;R121;M121;XR121;N(1)=1:123;R123;M123;XR123;N(1)=1:125;R125;M125;XR125;N(1)=1:127;R127;M127;XR127;N(1)=1:129;R129;M129;XR129;N(1)=1:131;R131;M131;XR131;N(1)=1:133;R133;M133;XR133;N(1)=1:135;R135;M135;XR135;N(1)=1:137;R137;M137;XR137;N(1)=1:139;R139;M139;XR139;R101;M101;XR101;N(-1)=-1:99;R99;M99;XR99;N(-1)=-1:97;R97;M97;XR97;N(-1)=-1:95;R95;M95;XR95;N(-1)=-1:93;R93;M93;XR93;N(-1)=-1:91;R91;M91;XR91;N(-1)=-1:89;R89;M89;XR89;N(-1)=-1:87;R87;M87;XR87;N(-1)=-1:85;R85;M85;XR85;N(-1)=-1:83;R83;M83;XR83;N(-1)=-1:81;R81;M81;XR81;N(-1)=-1:79;R79;M79;XR79;N(-1)=-1:77;R77;M77;XR77;N(-1)=-1:75;R75;M75;XR75;N(-1)=-1:73;R73;M73;XR73;N(-1)=-1:71;R71;M71;XR71;N(-1)=-1:69;R69;M69;XR69;N(-1)=-1:67;R67;M67;XR67;N(-1)=-1:65;R65;M65;XR65;N(-1)=-1:63;R63;M63;XR63;N(-1)=-1:61;R61;M61;XR61;');
        Observer.Expect('06_P', 'Yes|99|990|297|');
        Observer.Expect('07_P', 'Yes|97|970|291|');
        Observer.Expect('08_N', 'Yes|99|990|297|');
        Observer.Expect('09_closed', '|R99;M99;XR99;XC;');
        Observer.Verify();
    end;

    // CLAIM: a read-only Again read, the added columns and the CardPart read, the extensions at work and the subscriber bound: the
    //  reads run nothing, the moves answer days 99, 97, 99 with no trigger, and an added action, which declares no OnAction or
    //  RunObject, is not on the TestPage although its variable is true
    //  (tests/al-language/datatypes/testfield/visible/TestPageLabelControlContracts.al:140).
    [Test]
    [HandlerFunctions('HandlerReads')]
    procedure ReportedRun_RunModal_Refill_MovesRunNoTrigger_NoOnActionOrRunObjectActionNotOnPage()
    var
        ManualSub: Codeunit "PAG RFR Manual Sub";
    begin
        InitializeReads('QA,QV,QS,L2,P,P,N,Z');
        Switches.Set(true, false, true, true);
        BindSubscription(ManualSub);
        RunModalHost(Page::"XA RFR Host");
        Observer.Expect('01_open', '100|1000|300|XO;O;XRO;CO;U(G/0):0;XG;CH(G);F(=><)=Y:100;R100;M100;XR100;N(1)=1:101;R101;M101;XR101;N(1)=1:102;R102;M102;XR102;N(1)=1:103;R103;M103;XR103;N(1)=1:104;R104;M104;XR104;N(1)=1:105;R105;M105;XR105;N(1)=1:106;R106;M106;XR106;N(1)=1:107;R107;M107;XR107;N(1)=1:108;R108;M108;XR108;N(1)=1:109;R109;M109;XR109;N(1)=1:110;R110;M110;XR110;N(1)=1:111;R111;M111;XR111;N(1)=1:112;R112;M112;XR112;N(1)=1:113;R113;M113;XR113;N(1)=1:114;R114;M114;XR114;N(1)=1:115;R115;M115;XR115;N(1)=1:116;R116;M116;XR116;N(1)=1:117;R117;M117;XR117;N(1)=1:118;R118;M118;XR118;N(1)=1:119;R119;M119;XR119;R100;M100;XR100;N(-1)=-1:99;R99;M99;XR99;N(-1)=-1:98;R98;M98;XR98;N(-1)=-1:97;R97;M97;XR97;N(-1)=-1:96;R96;M96;XR96;N(-1)=-1:95;R95;M95;XR95;N(-1)=-1:94;R94;M94;XR94;N(-1)=-1:93;R93;M93;XR93;N(-1)=-1:92;R92;M92;XR92;N(-1)=-1:91;R91;M91;XR91;N(-1)=-1:90;R90;M90;XR90;N(-1)=-1:89;R89;M89;XR89;N(-1)=-1:88;R88;M88;XR88;N(-1)=-1:87;R87;M87;XR87;N(-1)=-1:86;R86;M86;XR86;N(-1)=-1:85;R85;M85;XR85;N(-1)=-1:84;R84;M84;XR84;N(-1)=-1:83;R83;M83;XR83;N(-1)=-1:82;R82;M82;XR82;N(-1)=-1:81;R81;M81;XR81;N(-1)=-1:80;R80;M80;XR80;');
        Observer.Expect('02_QA', 'No|No|');
        Observer.Expect('03_QV', 'Yes,Yes,No|');
        Observer.Expect('04_QS', 'Yes|');
        Observer.Expect('05_L2', '101|1010|303|U(V/2):80;XA;CH(A);R100;M100;XR100;F(=>)=Y:101;R101;M101;XR101;N(1)=1:103;R103;M103;XR103;N(1)=1:105;R105;M105;XR105;N(1)=1:107;R107;M107;XR107;N(1)=1:109;R109;M109;XR109;N(1)=1:111;R111;M111;XR111;N(1)=1:113;R113;M113;XR113;N(1)=1:115;R115;M115;XR115;N(1)=1:117;R117;M117;XR117;N(1)=1:119;R119;M119;XR119;N(1)=1:121;R121;M121;XR121;N(1)=1:123;R123;M123;XR123;N(1)=1:125;R125;M125;XR125;N(1)=1:127;R127;M127;XR127;N(1)=1:129;R129;M129;XR129;N(1)=1:131;R131;M131;XR131;N(1)=1:133;R133;M133;XR133;N(1)=1:135;R135;M135;XR135;N(1)=1:137;R137;M137;XR137;N(1)=1:139;R139;M139;XR139;R101;M101;XR101;N(-1)=-1:99;R99;M99;XR99;N(-1)=-1:97;R97;M97;XR97;N(-1)=-1:95;R95;M95;XR95;N(-1)=-1:93;R93;M93;XR93;N(-1)=-1:91;R91;M91;XR91;N(-1)=-1:89;R89;M89;XR89;N(-1)=-1:87;R87;M87;XR87;N(-1)=-1:85;R85;M85;XR85;N(-1)=-1:83;R83;M83;XR83;N(-1)=-1:81;R81;M81;XR81;N(-1)=-1:79;R79;M79;XR79;N(-1)=-1:77;R77;M77;XR77;N(-1)=-1:75;R75;M75;XR75;N(-1)=-1:73;R73;M73;XR73;N(-1)=-1:71;R71;M71;XR71;N(-1)=-1:69;R69;M69;XR69;N(-1)=-1:67;R67;M67;XR67;N(-1)=-1:65;R65;M65;XR65;N(-1)=-1:63;R63;M63;XR63;N(-1)=-1:61;R61;M61;XR61;');
        Observer.Expect('06_P', 'Yes|99|990|297|');
        Observer.Expect('07_P', 'Yes|97|970|291|');
        Observer.Expect('08_N', 'Yes|99|990|297|');
        Observer.Expect('Z|text', 'The action with ID = n is not found on the page.');
        Observer.Expect('Z|code', 'TestActionNotFound');
        Observer.Expect('09_closed', '|R99;M99;XR99;XC;');
        Observer.Verify();
    end;

    // CLAIM: a control read and then set, the columns and the CardPart read, a second refill and the walk: the moves answer days
    //  99, 97, 99 with no trigger, and an added action, which declares no OnAction or RunObject, is not on the TestPage
    //  (tests/al-language/datatypes/testfield/visible/TestPageLabelControlContracts.al:140).
    [Test]
    [HandlerFunctions('HandlerReads')]
    procedure ReportedStandard_RunModal_Refill_MovesRunNoTrigger_NoOnActionOrRunObjectActionNotOnPage()
    begin
        InitializeReads('QP,L3,QV,QS,L2,P,P,N,Z');
        RunModalHost(Page::"XA RFR Host");
        Observer.Expect('01_open', '100|1000|300|XO;O;XRO;CO;U(G/0):0;XG;F(=><)=Y:100;R100;XR100;N(1)=1:101;R101;XR101;N(1)=1:102;R102;XR102;N(1)=1:103;R103;XR103;N(1)=1:104;R104;XR104;N(1)=1:105;R105;XR105;N(1)=1:106;R106;XR106;N(1)=1:107;R107;XR107;N(1)=1:108;R108;XR108;N(1)=1:109;R109;XR109;N(1)=1:110;R110;XR110;N(1)=1:111;R111;XR111;N(1)=1:112;R112;XR112;N(1)=1:113;R113;XR113;N(1)=1:114;R114;XR114;N(1)=1:115;R115;XR115;N(1)=1:116;R116;XR116;N(1)=1:117;R117;XR117;N(1)=1:118;R118;XR118;N(1)=1:119;R119;XR119;R100;XR100;N(-1)=-1:99;R99;XR99;N(-1)=-1:98;R98;XR98;N(-1)=-1:97;R97;XR97;N(-1)=-1:96;R96;XR96;N(-1)=-1:95;R95;XR95;N(-1)=-1:94;R94;XR94;N(-1)=-1:93;R93;XR93;N(-1)=-1:92;R92;XR92;N(-1)=-1:91;R91;XR91;N(-1)=-1:90;R90;XR90;N(-1)=-1:89;R89;XR89;N(-1)=-1:88;R88;XR88;N(-1)=-1:87;R87;XR87;N(-1)=-1:86;R86;XR86;N(-1)=-1:85;R85;XR85;N(-1)=-1:84;R84;XR84;N(-1)=-1:83;R83;XR83;N(-1)=-1:82;R82;XR82;N(-1)=-1:81;R81;XR81;N(-1)=-1:80;R80;XR80;');
        Observer.Expect('02_QP', '0|Yes|');
        Observer.Expect('03_L3', '100|1000|300|U(V/3):80;XA;R100;XR100;F(=>)=Y:100;R100;XR100;N(1)=1:103;R103;XR103;N(1)=1:106;R106;XR106;N(1)=1:109;R109;XR109;N(1)=1:112;R112;XR112;N(1)=1:115;R115;XR115;N(1)=1:118;R118;XR118;N(1)=1:121;R121;XR121;N(1)=1:124;R124;XR124;N(1)=1:127;R127;XR127;N(1)=1:130;R130;XR130;N(1)=1:133;R133;XR133;N(1)=1:136;R136;XR136;N(1)=1:139;R139;XR139;N(1)=1:142;R142;XR142;N(1)=1:145;R145;XR145;N(1)=1:148;R148;XR148;N(1)=1:151;R151;XR151;N(1)=1:154;R154;XR154;N(1)=1:157;R157;XR157;R100;XR100;N(-1)=-1:97;R97;XR97;N(-1)=-1:94;R94;XR94;N(-1)=-1:91;R91;XR91;N(-1)=-1:88;R88;XR88;N(-1)=-1:85;R85;XR85;N(-1)=-1:82;R82;XR82;N(-1)=-1:79;R79;XR79;N(-1)=-1:76;R76;XR76;N(-1)=-1:73;R73;XR73;N(-1)=-1:70;R70;XR70;N(-1)=-1:67;R67;XR67;N(-1)=-1:64;R64;XR64;N(-1)=-1:61;R61;XR61;N(-1)=-1:58;R58;XR58;N(-1)=-1:55;R55;XR55;N(-1)=-1:52;R52;XR52;N(-1)=-1:49;R49;XR49;N(-1)=-1:46;R46;XR46;N(-1)=-1:43;R43;XR43;N(-1)=-1:40;R40;XR40;');
        Observer.Expect('04_QV', 'No,No,Yes|');
        Observer.Expect('05_QS', 'No|');
        Observer.Expect('06_L2', '101|1010|303|U(V/2):40;XA;R100;XR100;F(=>)=Y:101;R101;XR101;N(1)=1:103;R103;XR103;N(1)=1:105;R105;XR105;N(1)=1:107;R107;XR107;N(1)=1:109;R109;XR109;N(1)=1:111;R111;XR111;N(1)=1:113;R113;XR113;N(1)=1:115;R115;XR115;N(1)=1:117;R117;XR117;N(1)=1:119;R119;XR119;N(1)=1:121;R121;XR121;N(1)=1:123;R123;XR123;N(1)=1:125;R125;XR125;N(1)=1:127;R127;XR127;N(1)=1:129;R129;XR129;N(1)=1:131;R131;XR131;N(1)=1:133;R133;XR133;N(1)=1:135;R135;XR135;N(1)=1:137;R137;XR137;N(1)=1:139;R139;XR139;R101;XR101;N(-1)=-1:99;R99;XR99;N(-1)=-1:97;R97;XR97;N(-1)=-1:95;R95;XR95;N(-1)=-1:93;R93;XR93;N(-1)=-1:91;R91;XR91;N(-1)=-1:89;R89;XR89;N(-1)=-1:87;R87;XR87;N(-1)=-1:85;R85;XR85;N(-1)=-1:83;R83;XR83;N(-1)=-1:81;R81;XR81;N(-1)=-1:79;R79;XR79;N(-1)=-1:77;R77;XR77;N(-1)=-1:75;R75;XR75;N(-1)=-1:73;R73;XR73;N(-1)=-1:71;R71;XR71;N(-1)=-1:69;R69;XR69;N(-1)=-1:67;R67;XR67;N(-1)=-1:65;R65;XR65;N(-1)=-1:63;R63;XR63;N(-1)=-1:61;R61;XR61;');
        Observer.Expect('07_P', 'Yes|99|990|297|');
        Observer.Expect('08_P', 'Yes|97|970|291|');
        Observer.Expect('09_N', 'Yes|99|990|297|');
        Observer.Expect('Z|text', 'The action with ID = n is not found on the page.');
        Observer.Expect('Z|code', 'TestActionNotFound');
        Observer.Expect('10_closed', '|R99;XR99;XC;');
        Observer.Verify();
    end;

    // CLAIM: on a host with SaveValues the second opening restores PeriodLen 2, which the host's OnAfterGetRecord refills with at
    //  the open; typing 3 then reads from day 103, and the moves answer days 100, 97, 100 with no trigger. The first opening
    //  equals Ctl_RunModal_Refill_MovesRunNoTrigger.
    [Test]
    [HandlerFunctions('HandlerSaved')]
    procedure SavedValues_RunModal_Refill_Reopened_RestoredLengthAppliesAtOpen()
    begin
        InitializeReads('L2,P,P,N');
        RunModalHost(Page::"XA RFR Host S");
        Script := 'QP,L3,P,P,N';
        RunModalHost(Page::"XA RFR Host S");
        Observer.Expect('01_open', '100|1000|300|XO;O;XRO;CO;U(G/0):0;XG;F(=><)=Y:100;R100;XR100;N(1)=1:101;R101;XR101;N(1)=1:102;R102;XR102;N(1)=1:103;R103;XR103;N(1)=1:104;R104;XR104;N(1)=1:105;R105;XR105;N(1)=1:106;R106;XR106;N(1)=1:107;R107;XR107;N(1)=1:108;R108;XR108;N(1)=1:109;R109;XR109;N(1)=1:110;R110;XR110;N(1)=1:111;R111;XR111;N(1)=1:112;R112;XR112;N(1)=1:113;R113;XR113;N(1)=1:114;R114;XR114;N(1)=1:115;R115;XR115;N(1)=1:116;R116;XR116;N(1)=1:117;R117;XR117;N(1)=1:118;R118;XR118;N(1)=1:119;R119;XR119;R100;XR100;N(-1)=-1:99;R99;XR99;N(-1)=-1:98;R98;XR98;N(-1)=-1:97;R97;XR97;N(-1)=-1:96;R96;XR96;N(-1)=-1:95;R95;XR95;N(-1)=-1:94;R94;XR94;N(-1)=-1:93;R93;XR93;N(-1)=-1:92;R92;XR92;N(-1)=-1:91;R91;XR91;N(-1)=-1:90;R90;XR90;N(-1)=-1:89;R89;XR89;N(-1)=-1:88;R88;XR88;N(-1)=-1:87;R87;XR87;N(-1)=-1:86;R86;XR86;N(-1)=-1:85;R85;XR85;N(-1)=-1:84;R84;XR84;N(-1)=-1:83;R83;XR83;N(-1)=-1:82;R82;XR82;N(-1)=-1:81;R81;XR81;N(-1)=-1:80;R80;XR80;');
        Observer.Expect('02_L2', '101|1010|303|U(V/2):80;XA;R100;XR100;F(=>)=Y:101;R101;XR101;N(1)=1:103;R103;XR103;N(1)=1:105;R105;XR105;N(1)=1:107;R107;XR107;N(1)=1:109;R109;XR109;N(1)=1:111;R111;XR111;N(1)=1:113;R113;XR113;N(1)=1:115;R115;XR115;N(1)=1:117;R117;XR117;N(1)=1:119;R119;XR119;N(1)=1:121;R121;XR121;N(1)=1:123;R123;XR123;N(1)=1:125;R125;XR125;N(1)=1:127;R127;XR127;N(1)=1:129;R129;XR129;N(1)=1:131;R131;XR131;N(1)=1:133;R133;XR133;N(1)=1:135;R135;XR135;N(1)=1:137;R137;XR137;N(1)=1:139;R139;XR139;R101;XR101;N(-1)=-1:99;R99;XR99;N(-1)=-1:97;R97;XR97;N(-1)=-1:95;R95;XR95;N(-1)=-1:93;R93;XR93;N(-1)=-1:91;R91;XR91;N(-1)=-1:89;R89;XR89;N(-1)=-1:87;R87;XR87;N(-1)=-1:85;R85;XR85;N(-1)=-1:83;R83;XR83;N(-1)=-1:81;R81;XR81;N(-1)=-1:79;R79;XR79;N(-1)=-1:77;R77;XR77;N(-1)=-1:75;R75;XR75;N(-1)=-1:73;R73;XR73;N(-1)=-1:71;R71;XR71;N(-1)=-1:69;R69;XR69;N(-1)=-1:67;R67;XR67;N(-1)=-1:65;R65;XR65;N(-1)=-1:63;R63;XR63;N(-1)=-1:61;R61;XR61;');
        Observer.Expect('03_P', 'Yes|99|990|297|');
        Observer.Expect('04_P', 'Yes|97|970|291|');
        Observer.Expect('05_N', 'Yes|99|990|297|');
        Observer.Expect('06_closed', '|R99;XR99;XC;');
        Observer.Expect('07_open', '101|1010|303|XO;O;XRO;CO;U(G/2):0;XG;F(=><)=Y:101;R101;XR101;N(1)=1:103;R103;XR103;N(1)=1:105;R105;XR105;N(1)=1:107;R107;XR107;N(1)=1:109;R109;XR109;N(1)=1:111;R111;XR111;N(1)=1:113;R113;XR113;N(1)=1:115;R115;XR115;N(1)=1:117;R117;XR117;N(1)=1:119;R119;XR119;N(1)=1:121;R121;XR121;N(1)=1:123;R123;XR123;N(1)=1:125;R125;XR125;N(1)=1:127;R127;XR127;N(1)=1:129;R129;XR129;N(1)=1:131;R131;XR131;N(1)=1:133;R133;XR133;N(1)=1:135;R135;XR135;N(1)=1:137;R137;XR137;N(1)=1:139;R139;XR139;R101;XR101;N(-1)=-1:99;R99;XR99;N(-1)=-1:97;R97;XR97;N(-1)=-1:95;R95;XR95;N(-1)=-1:93;R93;XR93;N(-1)=-1:91;R91;XR91;N(-1)=-1:89;R89;XR89;N(-1)=-1:87;R87;XR87;N(-1)=-1:85;R85;XR85;N(-1)=-1:83;R83;XR83;N(-1)=-1:81;R81;XR81;N(-1)=-1:79;R79;XR79;N(-1)=-1:77;R77;XR77;N(-1)=-1:75;R75;XR75;N(-1)=-1:73;R73;XR73;N(-1)=-1:71;R71;XR71;N(-1)=-1:69;R69;XR69;N(-1)=-1:67;R67;XR67;N(-1)=-1:65;R65;XR65;N(-1)=-1:63;R63;XR63;N(-1)=-1:61;R61;XR61;');
        Observer.Expect('08_QP', '2|Yes|');
        Observer.Expect('09_L3', '103|1030|309|U(V/3):61;XA;R101;XR101;F(=>)=Y:103;R103;XR103;N(1)=1:106;R106;XR106;N(1)=1:109;R109;XR109;N(1)=1:112;R112;XR112;N(1)=1:115;R115;XR115;N(1)=1:118;R118;XR118;N(1)=1:121;R121;XR121;N(1)=1:124;R124;XR124;N(1)=1:127;R127;XR127;N(1)=1:130;R130;XR130;N(1)=1:133;R133;XR133;N(1)=1:136;R136;XR136;N(1)=1:139;R139;XR139;N(1)=1:142;R142;XR142;N(1)=1:145;R145;XR145;N(1)=1:148;R148;XR148;N(1)=1:151;R151;XR151;N(1)=1:154;R154;XR154;N(1)=1:157;R157;XR157;N(1)=1:160;R160;XR160;R103;XR103;N(-1)=-1:100;R100;XR100;N(-1)=-1:97;R97;XR97;N(-1)=-1:94;R94;XR94;N(-1)=-1:91;R91;XR91;N(-1)=-1:88;R88;XR88;N(-1)=-1:85;R85;XR85;N(-1)=-1:82;R82;XR82;N(-1)=-1:79;R79;XR79;N(-1)=-1:76;R76;XR76;N(-1)=-1:73;R73;XR73;N(-1)=-1:70;R70;XR70;N(-1)=-1:67;R67;XR67;N(-1)=-1:64;R64;XR64;N(-1)=-1:61;R61;XR61;N(-1)=-1:58;R58;XR58;N(-1)=-1:55;R55;XR55;N(-1)=-1:52;R52;XR52;N(-1)=-1:49;R49;XR49;N(-1)=-1:46;R46;XR46;N(-1)=-1:43;R43;XR43;');
        Observer.Expect('10_P', 'Yes|100|1000|300|');
        Observer.Expect('11_P', 'Yes|97|970|291|');
        Observer.Expect('12_N', 'Yes|100|1000|300|');
        Observer.Expect('13_closed', '|R100;XR100;XC;');
        Observer.Verify();
    end;

    // The cells below flip two facts of the read cells, on pages 78717 to 78720 (PartRefreshEnumAddin.al). On the Enum host,
    // PeriodLen and Again are both Enum variables, set with an Enum value. On the add-in hosts, the added CardPart has a
    // BusinessChart control add-in (its AddInReady would log AR). Each cell names the read cell it differs from.

    local procedure CurrentEnum(var P: TestPage "XA RFR Host E"): Text
    begin
        exit(P.Lines."Day No.".Value() + '|' + P.Lines.Capacity.Value() + '|' + P.Lines.Allocated.Value());
    end;

    [TryFunction]
    local procedure TryEnum(var P: TestPage "XA RFR Host E"; Op: Text; var Value: Text)
    var
        Result: Boolean;
    begin
        case Op of
            'QP':
                Value := P.PeriodLen.Value() + '|' + Format(P.PeriodLen.Editable());
            'QA':
                Value := P.Again.Value() + '|' + Format(P.Again.Editable());
            'P':
                begin
                    Result := P.Lines.Previous();
                    Value := Format(Result) + '|' + CurrentEnum(P);
                end;
            'N':
                begin
                    Result := P.Lines.Next();
                    Value := Format(Result) + '|' + CurrentEnum(P);
                end;
            'A':
                begin
                    P.Again.SetValue("XA RFR Flag"::Asked);
                    Value := CurrentEnum(P);
                end;
            'L2':
                begin
                    P.PeriodLen.SetValue("XA RFR Len"::Two);
                    Value := CurrentEnum(P);
                end;
        end;
    end;

    [ModalPageHandler]
    procedure HandlerEnum(var P: TestPage "XA RFR Host E")
    var
        Op: Text;
        Value: Text;
    begin
        Step('open', CurrentEnum(P));
        foreach Op in Script.Split(',') do begin
            if TryEnum(P, Op, Value) then
                Step(Op, Value)
            else
                Observer.ObserveError(Op);
        end;
        P.OK().Invoke();
    end;

    local procedure CurrentAddin(var P: TestPage "XA RFR Host A"): Text
    begin
        exit(P.Lines."Day No.".Value() + '|' + P.Lines.Capacity.Value() + '|' + P.Lines.Allocated.Value());
    end;

    [TryFunction]
    local procedure TryAddin(var P: TestPage "XA RFR Host A"; Op: Text; var Value: Text)
    var
        Result: Boolean;
    begin
        case Op of
            'QS':
                Value := Format(P.Chart.Visible());
            'P':
                begin
                    Result := P.Lines.Previous();
                    Value := Format(Result) + '|' + CurrentAddin(P);
                end;
            'N':
                begin
                    Result := P.Lines.Next();
                    Value := Format(Result) + '|' + CurrentAddin(P);
                end;
            'A':
                begin
                    P.Again.SetValue(true);
                    Value := CurrentAddin(P);
                end;
            'L2':
                begin
                    P.PeriodLen.SetValue(CopyStr(Op, 2));
                    Value := CurrentAddin(P);
                end;
        end;
    end;

    [ModalPageHandler]
    procedure HandlerAddin(var P: TestPage "XA RFR Host A")
    var
        Op: Text;
        Value: Text;
    begin
        Step('open', CurrentAddin(P));
        foreach Op in Script.Split(',') do begin
            if TryAddin(P, Op, Value) then
                Step(Op, Value)
            else
                Observer.ObserveError(Op);
        end;
        P.OK().Invoke();
    end;

    local procedure CurrentEnumAddin(var P: TestPage "XA RFR Host EA"): Text
    begin
        exit(P.Lines."Day No.".Value() + '|' + P.Lines.Capacity.Value() + '|' + P.Lines.Allocated.Value());
    end;

    [TryFunction]
    local procedure TryEnumAddin(var P: TestPage "XA RFR Host EA"; Op: Text; var Value: Text)
    var
        Result: Boolean;
    begin
        case Op of
            'QA':
                Value := P.Again.Value() + '|' + Format(P.Again.Editable());
            'QV':
                Value := Format(P.Lines.ExtQty.Visible()) + ',' + Format(P.Lines.ExtDay.Visible()) + ',' + Format(P.Lines.Spare.Visible());
            'QS':
                Value := Format(P.Chart.Visible());
            'Z':
                Value := Format(P.PreviousSet.Visible()) + ',' + Format(P.NextSet.Visible());
            'P':
                begin
                    Result := P.Lines.Previous();
                    Value := Format(Result) + '|' + CurrentEnumAddin(P);
                end;
            'N':
                begin
                    Result := P.Lines.Next();
                    Value := Format(Result) + '|' + CurrentEnumAddin(P);
                end;
            'A':
                begin
                    P.Again.SetValue("XA RFR Flag"::Asked);
                    Value := CurrentEnumAddin(P);
                end;
            'L2':
                begin
                    P.PeriodLen.SetValue("XA RFR Len"::Two);
                    Value := CurrentEnumAddin(P);
                end;
        end;
    end;

    [ModalPageHandler]
    procedure HandlerEnumAddin(var P: TestPage "XA RFR Host EA")
    var
        Op: Text;
        Value: Text;
    begin
        Step('open', CurrentEnumAddin(P));
        foreach Op in Script.Split(',') do begin
            if TryEnumAddin(P, Op, Value) then
                Step(Op, Value)
            else
                Observer.ObserveError(Op);
        end;
        P.OK().Invoke();
    end;

    // CLAIM: (observe round) PeriodLen is an Enum variable set with an Enum value, which refills. Control:
    //  Ctl_RunModal_Refill_MovesRunNoTrigger.
    [Test]
    [HandlerFunctions('HandlerEnum')]
    procedure EnumHost_RunModal_Refill_SetByEnumValue()
    begin
        InitializeReads('L2,P,P,N');
        RunModalHost(Page::"XA RFR Host E");
        Observer.Finish();
    end;

    [Test]
    procedure EnumHost_RunModal_Refill_SetByEnumValue_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure EnumHost_RunModal_Refill_SetByEnumValue_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure EnumHost_RunModal_Refill_SetByEnumValue_More3()
    begin
        Observer.More();
    end;

    // CLAIM: (observe round) Again is an Enum variable set with an Enum value, which only updates. Control:
    //  Ctl_RunModal_UpdateOnly_MovesRunNoTrigger.
    [Test]
    [HandlerFunctions('HandlerEnum')]
    procedure EnumHost_RunModal_UpdateOnly_SetByEnumValue()
    begin
        InitializeReads('A,P,P,N');
        RunModalHost(Page::"XA RFR Host E");
        Observer.Finish();
    end;

    [Test]
    procedure EnumHost_RunModal_UpdateOnly_SetByEnumValue_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure EnumHost_RunModal_UpdateOnly_SetByEnumValue_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure EnumHost_RunModal_UpdateOnly_SetByEnumValue_More3()
    begin
        Observer.More();
    end;

    // CLAIM: (observe round) Value and Editable of the Enum control that is then set are read. Control:
    //  ReadSetControl_RunModal_Refill_ReadRunsNothing.
    [Test]
    [HandlerFunctions('HandlerEnum')]
    procedure EnumSetRead_RunModal_Refill()
    begin
        InitializeReads('QP,L2,P,P,N');
        RunModalHost(Page::"XA RFR Host E");
        Observer.Finish();
    end;

    [Test]
    procedure EnumSetRead_RunModal_Refill_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure EnumSetRead_RunModal_Refill_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure EnumSetRead_RunModal_Refill_More3()
    begin
        Observer.More();
    end;

    // CLAIM: (observe round) Value and Editable of the Enum control that is then set are read. Control:
    //  ReadSetControl_RunModal_UpdateOnly_ReadRunsNothing.
    [Test]
    [HandlerFunctions('HandlerEnum')]
    procedure EnumSetRead_RunModal_UpdateOnly()
    begin
        InitializeReads('QA,A,P,P,N');
        RunModalHost(Page::"XA RFR Host E");
        Observer.Finish();
    end;

    [Test]
    procedure EnumSetRead_RunModal_UpdateOnly_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure EnumSetRead_RunModal_UpdateOnly_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure EnumSetRead_RunModal_UpdateOnly_More3()
    begin
        Observer.More();
    end;

    // CLAIM: (observe round) Value and Editable of the other Enum control are read. Control:
    //  ReadOther_RunModal_Refill_ReadRunsNothing.
    [Test]
    [HandlerFunctions('HandlerEnum')]
    procedure EnumOtherRead_RunModal_Refill()
    begin
        InitializeReads('QA,L2,P,P,N');
        RunModalHost(Page::"XA RFR Host E");
        Observer.Finish();
    end;

    [Test]
    procedure EnumOtherRead_RunModal_Refill_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure EnumOtherRead_RunModal_Refill_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure EnumOtherRead_RunModal_Refill_More3()
    begin
        Observer.More();
    end;

    // CLAIM: (observe round) Value and Editable of the other Enum control are read. Control:
    //  ReadOther_RunModal_UpdateOnly_ReadRunsNothing.
    [Test]
    [HandlerFunctions('HandlerEnum')]
    procedure EnumOtherRead_RunModal_UpdateOnly()
    begin
        InitializeReads('QP,A,P,P,N');
        RunModalHost(Page::"XA RFR Host E");
        Observer.Finish();
    end;

    [Test]
    procedure EnumOtherRead_RunModal_UpdateOnly_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure EnumOtherRead_RunModal_UpdateOnly_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure EnumOtherRead_RunModal_UpdateOnly_More3()
    begin
        Observer.More();
    end;

    // CLAIM: (observe round) Visible of the hidden added CardPart with a control add-in is read. Control:
    //  PartHidden_RunModal_Refill_VisibleAnswersNo.
    [Test]
    [HandlerFunctions('HandlerAddin')]
    procedure AddinHidden_RunModal_Refill_VisibleRead()
    begin
        InitializeReads('QS,L2,P,P,N');
        RunModalHost(Page::"XA RFR Host A");
        Observer.Finish();
    end;

    [Test]
    procedure AddinHidden_RunModal_Refill_VisibleRead_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure AddinHidden_RunModal_Refill_VisibleRead_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure AddinHidden_RunModal_Refill_VisibleRead_More3()
    begin
        Observer.More();
    end;

    // CLAIM: (observe round) Visible of the hidden added CardPart with a control add-in is read. Control:
    //  PartHidden_RunModal_UpdateOnly_VisibleAnswersNo.
    [Test]
    [HandlerFunctions('HandlerAddin')]
    procedure AddinHidden_RunModal_UpdateOnly_VisibleRead()
    begin
        InitializeReads('QS,A,P,P,N');
        RunModalHost(Page::"XA RFR Host A");
        Observer.Finish();
    end;

    [Test]
    procedure AddinHidden_RunModal_UpdateOnly_VisibleRead_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure AddinHidden_RunModal_UpdateOnly_VisibleRead_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure AddinHidden_RunModal_UpdateOnly_VisibleRead_More3()
    begin
        Observer.More();
    end;

    // CLAIM: (observe round) Visible of the shown added CardPart with a control add-in is read. Control:
    //  PartShown_RunModal_Refill_VisibleAnswersYes.
    [Test]
    [HandlerFunctions('HandlerAddin')]
    procedure AddinShown_RunModal_Refill_VisibleRead()
    begin
        InitializeReads('QS,L2,P,P,N');
        Switches.Set(false, false, true, false);
        RunModalHost(Page::"XA RFR Host A");
        Observer.Finish();
    end;

    [Test]
    procedure AddinShown_RunModal_Refill_VisibleRead_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure AddinShown_RunModal_Refill_VisibleRead_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure AddinShown_RunModal_Refill_VisibleRead_More3()
    begin
        Observer.More();
    end;

    // CLAIM: (observe round) Visible of the shown added CardPart with a control add-in is read. Control:
    //  PartShown_RunModal_UpdateOnly_VisibleAnswersYes.
    [Test]
    [HandlerFunctions('HandlerAddin')]
    procedure AddinShown_RunModal_UpdateOnly_VisibleRead()
    begin
        InitializeReads('QS,A,P,P,N');
        Switches.Set(false, false, true, false);
        RunModalHost(Page::"XA RFR Host A");
        Observer.Finish();
    end;

    [Test]
    procedure AddinShown_RunModal_UpdateOnly_VisibleRead_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure AddinShown_RunModal_UpdateOnly_VisibleRead_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure AddinShown_RunModal_UpdateOnly_VisibleRead_More3()
    begin
        Observer.More();
    end;

    // CLAIM: (observe round) both facts on the script and switches of
    //  ReportedRun_RunModal_Refill_MovesRunNoTrigger_NoOnActionOrRunObjectActionNotOnPage.
    [Test]
    [HandlerFunctions('HandlerEnumAddin')]
    procedure EnumAddin_RunModal_Refill_ReportedScript()
    var
        ManualSub: Codeunit "PAG RFR Manual Sub";
    begin
        InitializeReads('QA,QV,QS,L2,P,P,N,Z');
        Switches.Set(true, false, true, true);
        BindSubscription(ManualSub);
        RunModalHost(Page::"XA RFR Host EA");
        Observer.Finish();
    end;

    [Test]
    procedure EnumAddin_RunModal_Refill_ReportedScript_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure EnumAddin_RunModal_Refill_ReportedScript_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure EnumAddin_RunModal_Refill_ReportedScript_More3()
    begin
        Observer.More();
    end;
}
