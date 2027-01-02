// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); tests/al-language-xapp-a/PartRefreshWaitsXaObjects.al (tables 77490 and 77491, walker
//   codeunit 77490, lines parts pages 77490 and 77491, hosts pages 77492 to 77495, list page 77496, hidden part page 77497),
//   PartRefreshSubscriberXaObjects.al (pages 78710 to 78712) and PartRefreshSubscriber.al (the subscriber, codeunit 69892,
//   and extensions 69890 and 69891)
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
// Facts (al-runner issue 12767; the same on BC 27.5, 28.5 and 29.0). The Close_, ShortRefill_, Walk_, HostTriggers_ and
//   PartTrigger_ tests cross the route (Page.RunModal(Id, Rec) and OK; OpenEdit and Close). Result: the day the close reads
//   ("-": it reads no row). It is the same on both routes. P is the part's Previous(), N, F, L its Next(), First(), Last().
//     Close_, opens on day 100 of 200 (Long): no call 100, 1xP 99, 2xP 98, 3xP 97, 19xP 81, 20xP -, 21xP 79, 39xP 61, N 101, F
//     -, L -, N 2xP 99, F 2xP -, L 2xP 198, L 21xP 179.
//     Long with two host rows: no call 100, 2xP 98, host Next 100, 2xP host Next 98, host Next 2xP 98, host Next host First
//     100.
//     Long, RunModal with a record without a filter: no call 100, 2xP 98.
//     Opens on day 3 of 4 (Few): no call 3, 1xP 2, 2xP -, 3xP -, 39xP -, N 4, F -, L 4, host Next 3.
//     Opens on day 195 of 200 (NearEnd): no call 195, 2xP 193, 21xP 174, 39xP 156, 65xP 132, N 196, F -, L 200.
//     Opens on day 5 of 200 (NearStart): no call 5, 2xP 3, 5xP -, N 6, F -, L -.
//     ShortRefill_ to 1 rows, then P to day 1 and once more, then N: on day 100 -, on day 1 -, on day 200 -.
//     ShortRefill_ to 2 rows, then P to day 1 and once more, then N: on day 100 101, on day 1 101, on day 200 101.
//     ShortRefill_ to 19 rows, then P to day 1 and once more, then N: on day 100 12, on day 1 12, on day 200 12.
//     ShortRefill_ to 20 rows, then P to day 1 and once more, then N: on day 100 11, on day 1 11, on day 200 11.
//     Walk_ after the update from the host control, days 1 to 400, opens on 250: P to 229 228, P to 209 209, P to 100 209, P
//     to 1 210, then F 2, then L 399, then N to 268 266, N to 269 267, N to 270 268.
//     Walk_ with 0, 20 and 21 rows above the rows held (opens on day 21, 41, 42 of 200): 0 2, 20 2, 21 2.
//     Walk_Refill2_ (every second day): P to 1 21, P to 59 then F 3, then L 197, then N past the last row held 137.
//     HostTriggers_ (days 200, opens on 100): no walk 100, P to 79 79, P to 1 59, short refill then P to 1 -.
//     PartTrigger_ (days 200, opens on 100): no walk 100, P to 79 79, P to 1 59, short refill then P to 1 -.
//     Close_Long, the part's Next() 2, 3, 19, 20, 21, 39 times: 102, 103, 119, 120, 121, 139. Next, host Next, Next: 102.
//     Two Previous(), then AssertEquals(98) on the part: 98; P.OK() read but not invoked (RunModal): 98; P.OK().Invoke() on
//     OpenEdit: 98.
//     Walk_ going on after Previous() answered No, to day 1 and past it: LaterShortLoad 2, ThirdShortLoad 2, LaterExactLoad 2.
//     ShortRefill_ from day 1: to 21 rows 11, to 40 rows 6.
//   Rows above those held are read 20 at a time when Previous() leaves the top row held. The first such call answers Yes. A
//   second one in the same walk answers No although it reads the next rows, and the call after it answers Yes (named
//   PreviousNoOnALaterRead_); so does the third (Close_NearEnd_*_Previous65).
//   The Next() that moves onto the last row held already reads further rows; the Next() before it does not.
//   The close triggers of the host or of the part run after the close has read its row.
//   The second read of rows above (full, short or ending on the first row) and the third (full or short) answer No. On the first
//   row Previous() answers No and runs no trigger, except that after a read that ended exactly on that row the first such call
//   runs OnNextRecord(-1) once (Walk_*_LaterExactLoad). The part's Next() keeps answering Yes over its later reads.
//   P.Close() in a Page.RunModal handler: the run fails with "The RunModal procedure could not close the page 77492 as it has
//   already been closed." (Close_Long_RunModal_Previous2_PageClose, which still only observes what ran).
//   The tests from Next2 on in this list were observed on BC 28.5 and 29.0; 27.5 is checked by the run of these assertions.
//   Not measured: a descending view, Cancel, a second host row filtered out, Page.Run, OpenView, the other hosts of this file,
//   a fourth read of rows above, a second refill or update after a walk, and the part's own CurrPage.Update from a host action
//   on these views.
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
        Filtered: Boolean;
        Trail: Text;
        RunFrom: Integer;
        RunTo: Integer;
        RunStep: Integer;
        RunCount: Integer;
        RefillLength: Integer;
        WalkTarget: Integer;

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

    // The cells below (al-runner issue 12767): which rows the close reads after the part's calls, with no CurrPage.Update asked
    // by the test. A script is a list of calls: P<k> is k part Previous(), N, F and L the part's Next(), First() and Last(),
    // HN and HF the host's Next() and First().
    local procedure InitializeCalls(NewScript: Text; LastDayNo: Integer; StartDayNo: Integer; HostRows: Integer; NewFiltered: Boolean)
    var
        HostRow: Record "XA RFW Host Row";
    begin
        Observer.Discard();
        Initialize(NewScript);
        Walker.SetDays(LastDayNo, StartDayNo);
        if HostRows = 2 then begin
            HostRow.Code := 'B';
            HostRow.Insert();
        end;
        Filtered := NewFiltered;
    end;

    // The log with each run of "N(1)=1:d;Rd;" for rising d written "+first..last;", and of "N(-1)=-1:d;Rd;" for falling d
    // written "-first..last;". Nothing else changes.
    local procedure Compact(Log: Text) Result: Text
    var
        Entries: List of [Text];
        Index: Integer;
        FirstNo: Integer;
        LastNo: Integer;
        Direction: Integer;
        NextDirection: Integer;
        NextNo: Integer;
    begin
        Entries := Log.Split(';');
        Index := 1;
        while Index <= Entries.Count() do
            if IsMove(Entries, Index, Direction, FirstNo) then begin
                LastNo := FirstNo;
                Index += 2;
                while IsMove(Entries, Index, NextDirection, NextNo) and (NextDirection = Direction) and (NextNo = LastNo + Direction) do begin
                    LastNo := NextNo;
                    Index += 2;
                end;
                if Direction = 1 then
                    Result += '+'
                else
                    Result += '-';
                Result += Format(FirstNo) + '..' + Format(LastNo) + ';';
            end else begin
                if Entries.Get(Index) <> '' then
                    Result += Entries.Get(Index) + ';';
                Index += 1;
            end;
    end;

    local procedure IsMove(var Entries: List of [Text]; Index: Integer; var Direction: Integer; var No: Integer): Boolean
    var
        Entry: Text;
    begin
        if Index >= Entries.Count() then
            exit(false);
        Entry := Entries.Get(Index);
        case true of
            Entry.StartsWith('N(1)=1:'):
                begin
                    Direction := 1;
                    Evaluate(No, CopyStr(Entry, 8));
                end;
            Entry.StartsWith('N(-1)=-1:'):
                begin
                    Direction := -1;
                    Evaluate(No, CopyStr(Entry, 10));
                end;
            else
                exit(false);
        end;
        exit(Entries.Get(Index + 1) = 'R' + Format(No));
    end;

    local procedure CallStep(Op: Text; Value: Text)
    var
        Name: Text;
    begin
        StepNo += 1;
        Name := Format(StepNo);
        if StepNo < 10 then
            Name := '0' + Name;
        Observer.Observe(Name + '_' + Op, Value + '|' + Compact(Walker.Take()));
    end;

    // For P<k> the value is the day after each Previous() ('!' before it when Previous() answered false), each followed by
    // {log} when that call ran a trigger, then the row after the last call.
    local procedure DriveCalls(var P: TestPage "XA RFW Host")
    var
        Ops: List of [Text];
        Op: Text;
        Trail: Text;
        Log: Text;
        Count: Integer;
        Index: Integer;
        Result: Boolean;
    begin
        CallStep('open', CurrentPlain(P));
        if Script = '' then
            exit;
        Ops := Script.Split(',');
        foreach Op in Ops do
            case true of
                Op.StartsWith('P'):
                    begin
                        Evaluate(Count, CopyStr(Op, 2));
                        Trail := '';
                        for Index := 1 to Count do begin
                            Result := P.Lines.Previous();
                            if not Result then
                                Trail += '!';
                            Trail += P.Lines."Day No.".Value();
                            Log := Compact(Walker.Take());
                            if Log <> '' then
                                Trail += '{' + Log + '}';
                            Trail += ' ';
                        end;
                        CallStep(Op, Trail + '|' + CurrentPlain(P));
                    end;
                Op = 'N':
                    begin
                        Result := P.Lines.Next();
                        CallStep(Op, Format(Result) + '|' + CurrentPlain(P));
                    end;
                Op.StartsWith('M'):
                    begin
                        Evaluate(Count, CopyStr(Op, 2));
                        Trail := '';
                        for Index := 1 to Count do begin
                            Result := P.Lines.Next();
                            if not Result then
                                Trail += '!';
                            Trail += P.Lines."Day No.".Value();
                            Log := Compact(Walker.Take());
                            if Log <> '' then
                                Trail += '{' + Log + '}';
                            Trail += ' ';
                        end;
                        CallStep(Op, Trail + '|' + CurrentPlain(P));
                    end;
                Op = 'F':
                    begin
                        Result := P.Lines.First();
                        CallStep(Op, Format(Result) + '|' + CurrentPlain(P));
                    end;
                Op = 'L':
                    begin
                        Result := P.Lines.Last();
                        CallStep(Op, Format(Result) + '|' + CurrentPlain(P));
                    end;
                Op = 'HN':
                    begin
                        Result := P.Next();
                        CallStep(Op, Format(Result) + '|' + CurrentPlain(P));
                    end;
                Op.StartsWith('Q'):
                    begin
                        P.Lines."Day No.".AssertEquals(CopyStr(Op, 2));
                        CallStep(Op, '');
                    end;
                Op = 'HF':
                    begin
                        Result := P.First();
                        CallStep(Op, Format(Result) + '|' + CurrentPlain(P));
                    end;
                Op.StartsWith('R'):
                    begin
                        P.PeriodLen.SetValue(CopyStr(Op, 2));
                        CallStep(Op, CurrentPlain(P));
                    end;
                Op = 'A':
                    begin
                        P.Again.SetValue(true);
                        CallStep(Op, CurrentPlain(P));
                    end;
                Op.StartsWith('T'), Op.StartsWith('E'), Op = 'B':
                    Walk(P, Op);
            end;
    end;

    local procedure CallsRunModal()
    var
        HostRow: Record "XA RFW Host Row";
    begin
        HostRow.Get('A');
        if Filtered then
            HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"XA RFW Host", HostRow);
        CallStep('closed', '');
    end;

    local procedure CallsOpenEdit()
    var
        P: TestPage "XA RFW Host";
    begin
        P.OpenEdit();
        DriveCalls(P);
        P.Close();
        CallStep('closed', '');
    end;

    [ModalPageHandler]
    procedure HandlerCalls(var P: TestPage "XA RFW Host")
    begin
        DriveCalls(P);
        P.OK().Invoke();
    end;

    // CLAIM: the part opens on day 100; the close reads day 100.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_Long_RunModal_NoCall_CloseReadsDay100()
    begin
        InitializeCalls('', 200, 100, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_closed', '|R100;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; the close reads day 100.
    [Test]
    procedure Close_Long_OpenEdit_NoCall_CloseReadsDay100()
    begin
        InitializeCalls('', 200, 100, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_closed', '|R100;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; Previous() is called once, answers Yes once, and ends on day 99; the close
    //  reads day 99.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_Long_RunModal_Previous1_CloseReadsDay99()
    begin
        InitializeCalls('P1', 200, 100, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_P1', '99 |99|990|297|');
        Observer.Expect('03_closed', '|R99;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; Previous() is called once, answers Yes once, and
    //  ends on day 99; the close reads day 99.
    [Test]
    procedure Close_Long_OpenEdit_Previous1_CloseReadsDay99()
    begin
        InitializeCalls('P1', 200, 100, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_P1', '99 |99|990|297|');
        Observer.Expect('03_closed', '|R99;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; Previous() is called 2 times, answers Yes 2 times, and ends on day 98; the
    //  close reads day 98.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_Long_RunModal_Previous2_CloseReadsDay98()
    begin
        InitializeCalls('P2', 200, 100, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_P2', '99 98 |98|980|294|');
        Observer.Expect('03_closed', '|R98;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; Previous() is called 2 times, answers Yes 2
    //  times, and ends on day 98; the close reads day 98.
    [Test]
    procedure Close_Long_OpenEdit_Previous2_CloseReadsDay98()
    begin
        InitializeCalls('P2', 200, 100, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_P2', '99 98 |98|980|294|');
        Observer.Expect('03_closed', '|R98;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; Previous() is called 3 times, answers Yes 3 times, and ends on day 97; the
    //  close reads day 97.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_Long_RunModal_Previous3_CloseReadsDay97()
    begin
        InitializeCalls('P3', 200, 100, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_P3', '99 98 97 |97|970|291|');
        Observer.Expect('03_closed', '|R97;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; Previous() is called 3 times, answers Yes 3
    //  times, and ends on day 97; the close reads day 97.
    [Test]
    procedure Close_Long_OpenEdit_Previous3_CloseReadsDay97()
    begin
        InitializeCalls('P3', 200, 100, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_P3', '99 98 97 |97|970|291|');
        Observer.Expect('03_closed', '|R97;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; Previous() is called 19 times, answers Yes 19 times, and ends on day 81; the
    //  close reads day 81.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_Long_RunModal_Previous19_CloseReadsDay81()
    begin
        InitializeCalls('P19', 200, 100, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_P19', '99 98 97 96 95 94 93 92 91 90 89 88 87 86 85 84 83 82 81 |81|810|243|');
        Observer.Expect('03_closed', '|R81;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; Previous() is called 19 times, answers Yes 19
    //  times, and ends on day 81; the close reads day 81.
    [Test]
    procedure Close_Long_OpenEdit_Previous19_CloseReadsDay81()
    begin
        InitializeCalls('P19', 200, 100, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_P19', '99 98 97 96 95 94 93 92 91 90 89 88 87 86 85 84 83 82 81 |81|810|243|');
        Observer.Expect('03_closed', '|R81;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; Previous() is called 20 times, answers Yes 20 times, and ends on day 80; the
    //  close reads no row.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_Long_RunModal_Previous20_CloseReadsNoRow()
    begin
        InitializeCalls('P20', 200, 100, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_P20', '99 98 97 96 95 94 93 92 91 90 89 88 87 86 85 84 83 82 81 80 |80|800|240|');
        Observer.Expect('03_closed', '|');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; Previous() is called 20 times, answers Yes 20
    //  times, and ends on day 80; the close reads no row.
    [Test]
    procedure Close_Long_OpenEdit_Previous20_CloseReadsNoRow()
    begin
        InitializeCalls('P20', 200, 100, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_P20', '99 98 97 96 95 94 93 92 91 90 89 88 87 86 85 84 83 82 81 80 |80|800|240|');
        Observer.Expect('03_closed', '|');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; Previous() is called 21 times, answers Yes 21 times, and ends on day 79 (at
    //  day 79 it answers Yes and reads further rows); the close reads day 79.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_Long_RunModal_Previous21_CloseReadsDay79()
    begin
        InitializeCalls('P21', 200, 100, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_P21', '99 98 97 96 95 94 93 92 91 90 89 88 87 86 85 84 83 82 81 80 79{-79..60;} |79|790|237|');
        Observer.Expect('03_closed', '|R79;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; Previous() is called 21 times, answers Yes 21
    //  times, and ends on day 79 (at day 79 it answers Yes and reads further rows); the close reads day 79.
    [Test]
    procedure Close_Long_OpenEdit_Previous21_CloseReadsDay79()
    begin
        InitializeCalls('P21', 200, 100, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_P21', '99 98 97 96 95 94 93 92 91 90 89 88 87 86 85 84 83 82 81 80 79{-79..60;} |79|790|237|');
        Observer.Expect('03_closed', '|R79;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; Previous() is called 39 times, answers Yes 39 times, and ends on day 61 (at
    //  day 79 it answers Yes and reads further rows); the close reads day 61.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_Long_RunModal_Previous39_CloseReadsDay61()
    begin
        InitializeCalls('P39', 200, 100, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_P39', '99 98 97 96 95 94 93 92 91 90 89 88 87 86 85 84 83 82 81 80 79{-79..60;} 78 77 76 75 74 73 72 71 70 69 68 67 66 65 64 63 62 61 |61|610|183|');
        Observer.Expect('03_closed', '|R61;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; Previous() is called 39 times, answers Yes 39
    //  times, and ends on day 61 (at day 79 it answers Yes and reads further rows); the close reads day 61.
    [Test]
    procedure Close_Long_OpenEdit_Previous39_CloseReadsDay61()
    begin
        InitializeCalls('P39', 200, 100, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_P39', '99 98 97 96 95 94 93 92 91 90 89 88 87 86 85 84 83 82 81 80 79{-79..60;} 78 77 76 75 74 73 72 71 70 69 68 67 66 65 64 63 62 61 |61|610|183|');
        Observer.Expect('03_closed', '|R61;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; the part's Next() answers Yes on day 101, running no trigger; the close reads
    //  day 101.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_Long_RunModal_Next_CloseReadsDay101()
    begin
        InitializeCalls('N', 200, 100, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_N', 'Yes|101|1010|303|');
        Observer.Expect('03_closed', '|R101;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; the part's Next() answers Yes on day 101, running
    //  no trigger; the close reads day 101.
    [Test]
    procedure Close_Long_OpenEdit_Next_CloseReadsDay101()
    begin
        InitializeCalls('N', 200, 100, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_N', 'Yes|101|1010|303|');
        Observer.Expect('03_closed', '|R101;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; the part's First() answers Yes on day 1, reading rows; the close reads no row.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_Long_RunModal_First_CloseReadsNoRow()
    begin
        InitializeCalls('F', 200, 100, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_F', 'Yes|1|10|3|R100;R80;-79..1;N(-1)=0:1;');
        Observer.Expect('03_closed', '|');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; the part's First() answers Yes on day 1, reading
    //  rows; the close reads no row.
    [Test]
    procedure Close_Long_OpenEdit_First_CloseReadsNoRow()
    begin
        InitializeCalls('F', 200, 100, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_F', 'Yes|1|10|3|R100;R80;-79..1;N(-1)=0:1;');
        Observer.Expect('03_closed', '|');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; the part's Last() answers Yes on day 200, reading rows; the close reads no
    //  row.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_Long_RunModal_Last_CloseReadsNoRow()
    begin
        InitializeCalls('L', 200, 100, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_L', 'Yes|200|2000|600|R100;R119;+120..200;N(1)=0:200;');
        Observer.Expect('03_closed', '|');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; the part's Last() answers Yes on day 200, reading
    //  rows; the close reads no row.
    [Test]
    procedure Close_Long_OpenEdit_Last_CloseReadsNoRow()
    begin
        InitializeCalls('L', 200, 100, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_L', 'Yes|200|2000|600|R100;R119;+120..200;N(1)=0:200;');
        Observer.Expect('03_closed', '|');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; the part's Next() answers Yes on day 101, running no trigger; Previous() is
    //  called 2 times, answers Yes 2 times, and ends on day 99; the close reads day 99.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_Long_RunModal_Next_Previous2_CloseReadsDay99()
    begin
        InitializeCalls('N,P2', 200, 100, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_N', 'Yes|101|1010|303|');
        Observer.Expect('03_P2', '100 99 |99|990|297|');
        Observer.Expect('04_closed', '|R99;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; the part's Next() answers Yes on day 101, running
    //  no trigger; Previous() is called 2 times, answers Yes 2 times, and ends on day 99; the close reads day 99.
    [Test]
    procedure Close_Long_OpenEdit_Next_Previous2_CloseReadsDay99()
    begin
        InitializeCalls('N,P2', 200, 100, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_N', 'Yes|101|1010|303|');
        Observer.Expect('03_P2', '100 99 |99|990|297|');
        Observer.Expect('04_closed', '|R99;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; the part's First() answers Yes on day 1, reading rows; Previous() is called 2
    //  times, answers Yes 0 times and No 2 times, and ends on day 1; the close reads no row.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_Long_RunModal_First_Previous2_CloseReadsNoRow()
    begin
        InitializeCalls('F,P2', 200, 100, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_F', 'Yes|1|10|3|R100;R80;-79..1;N(-1)=0:1;');
        Observer.Expect('03_P2', '!1 !1 |1|10|3|');
        Observer.Expect('04_closed', '|');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; the part's First() answers Yes on day 1, reading
    //  rows; Previous() is called 2 times, answers Yes 0 times and No 2 times, and ends on day 1; the close reads no
    //  row.
    [Test]
    procedure Close_Long_OpenEdit_First_Previous2_CloseReadsNoRow()
    begin
        InitializeCalls('F,P2', 200, 100, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_F', 'Yes|1|10|3|R100;R80;-79..1;N(-1)=0:1;');
        Observer.Expect('03_P2', '!1 !1 |1|10|3|');
        Observer.Expect('04_closed', '|');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; the part's Last() answers Yes on day 200, reading rows; Previous() is called 2
    //  times, answers Yes 2 times, and ends on day 198; the close reads day 198.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_Long_RunModal_Last_Previous2_CloseReadsDay198()
    begin
        InitializeCalls('L,P2', 200, 100, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_L', 'Yes|200|2000|600|R100;R119;+120..200;N(1)=0:200;');
        Observer.Expect('03_P2', '199 198 |198|1980|594|');
        Observer.Expect('04_closed', '|R198;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; the part's Last() answers Yes on day 200, reading
    //  rows; Previous() is called 2 times, answers Yes 2 times, and ends on day 198; the close reads day 198.
    [Test]
    procedure Close_Long_OpenEdit_Last_Previous2_CloseReadsDay198()
    begin
        InitializeCalls('L,P2', 200, 100, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_L', 'Yes|200|2000|600|R100;R119;+120..200;N(1)=0:200;');
        Observer.Expect('03_P2', '199 198 |198|1980|594|');
        Observer.Expect('04_closed', '|R198;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; the part's Last() answers Yes on day 200, reading rows; Previous() is called
    //  21 times, answers Yes 21 times, and ends on day 179; the close reads day 179.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_Long_RunModal_Last_Previous21_CloseReadsDay179()
    begin
        InitializeCalls('L,P21', 200, 100, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_L', 'Yes|200|2000|600|R100;R119;+120..200;N(1)=0:200;');
        Observer.Expect('03_P21', '199 198 197 196 195 194 193 192 191 190 189 188 187 186 185 184 183 182 181 180 179 |179|1790|537|');
        Observer.Expect('04_closed', '|R179;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; the part's Last() answers Yes on day 200, reading
    //  rows; Previous() is called 21 times, answers Yes 21 times, and ends on day 179; the close reads day 179.
    [Test]
    procedure Close_Long_OpenEdit_Last_Previous21_CloseReadsDay179()
    begin
        InitializeCalls('L,P21', 200, 100, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_L', 'Yes|200|2000|600|R100;R119;+120..200;N(1)=0:200;');
        Observer.Expect('03_P21', '199 198 197 196 195 194 193 192 191 190 189 188 187 186 185 184 183 182 181 180 179 |179|1790|537|');
        Observer.Expect('04_closed', '|R179;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; the host's Next() answers Yes on day 100, reading rows; the close reads day
    //  100.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_Long_RunModal_HostNext_CloseReadsDay100()
    begin
        InitializeCalls('HN', 200, 100, 2, false);
        CallsRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_HN', 'Yes|100|1000|300|U(G/0):80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('03_closed', '|R100;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; the host's Next() answers Yes on day 100, reading
    //  rows; the close reads day 100.
    [Test]
    procedure Close_Long_OpenEdit_HostNext_CloseReadsDay100()
    begin
        InitializeCalls('HN', 200, 100, 2, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_HN', 'Yes|100|1000|300|U(G/0):80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('03_closed', '|R100;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; Previous() is called 2 times, answers Yes 2 times, and ends on day 98; the
    //  host's Next() answers Yes on day 98, reading rows; the close reads day 98.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_Long_RunModal_Previous2_HostNext_CloseReadsDay98()
    begin
        InitializeCalls('P2,HN', 200, 100, 2, false);
        CallsRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_P2', '99 98 |98|980|294|');
        Observer.Expect('03_HN', 'Yes|98|980|294|U(G/0):80;R98;F(=>)=Y:98;R98;+99..117;R98;-97..78;');
        Observer.Expect('04_closed', '|R98;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; Previous() is called 2 times, answers Yes 2
    //  times, and ends on day 98; the host's Next() answers Yes on day 98, reading rows; the close reads day 98.
    [Test]
    procedure Close_Long_OpenEdit_Previous2_HostNext_CloseReadsDay98()
    begin
        InitializeCalls('P2,HN', 200, 100, 2, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_P2', '99 98 |98|980|294|');
        Observer.Expect('03_HN', 'Yes|98|980|294|U(G/0):80;R98;F(=>)=Y:98;R98;+99..117;R98;-97..78;');
        Observer.Expect('04_closed', '|R98;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; the host's Next() answers Yes on day 100, reading rows; Previous() is called 2
    //  times, answers Yes 2 times, and ends on day 98; the close reads day 98.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_Long_RunModal_HostNext_Previous2_CloseReadsDay98()
    begin
        InitializeCalls('HN,P2', 200, 100, 2, false);
        CallsRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_HN', 'Yes|100|1000|300|U(G/0):80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('03_P2', '99 98 |98|980|294|');
        Observer.Expect('04_closed', '|R98;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; the host's Next() answers Yes on day 100, reading
    //  rows; Previous() is called 2 times, answers Yes 2 times, and ends on day 98; the close reads day 98.
    [Test]
    procedure Close_Long_OpenEdit_HostNext_Previous2_CloseReadsDay98()
    begin
        InitializeCalls('HN,P2', 200, 100, 2, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_HN', 'Yes|100|1000|300|U(G/0):80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('03_P2', '99 98 |98|980|294|');
        Observer.Expect('04_closed', '|R98;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; the host's Next() answers Yes on day 100, reading rows; the host's First()
    //  answers Yes on day 100, reading rows; the close reads day 100.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_Long_RunModal_HostNext_HostFirst_CloseReadsDay100()
    begin
        InitializeCalls('HN,HF', 200, 100, 2, false);
        CallsRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_HN', 'Yes|100|1000|300|U(G/0):80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('03_HF', 'Yes|100|1000|300|U(G/0):80;U(G/0):80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('04_closed', '|R100;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; the host's Next() answers Yes on day 100, reading
    //  rows; the host's First() answers Yes on day 100, reading rows; the close reads day 100.
    [Test]
    procedure Close_Long_OpenEdit_HostNext_HostFirst_CloseReadsDay100()
    begin
        InitializeCalls('HN,HF', 200, 100, 2, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_HN', 'Yes|100|1000|300|U(G/0):80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('03_HF', 'Yes|100|1000|300|U(G/0):80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('04_closed', '|R100;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; the close reads day 100.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_Long_RunModal_TwoHostRows_NoCall_CloseReadsDay100()
    begin
        InitializeCalls('', 200, 100, 2, false);
        CallsRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_closed', '|R100;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; the close reads day 100.
    [Test]
    procedure Close_Long_OpenEdit_TwoHostRows_NoCall_CloseReadsDay100()
    begin
        InitializeCalls('', 200, 100, 2, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_closed', '|R100;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; Previous() is called 2 times, answers Yes 2 times, and ends on day 98; the
    //  close reads day 98.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_Long_RunModal_TwoHostRows_Previous2_CloseReadsDay98()
    begin
        InitializeCalls('P2', 200, 100, 2, false);
        CallsRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_P2', '99 98 |98|980|294|');
        Observer.Expect('03_closed', '|R98;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; Previous() is called 2 times, answers Yes 2
    //  times, and ends on day 98; the close reads day 98.
    [Test]
    procedure Close_Long_OpenEdit_TwoHostRows_Previous2_CloseReadsDay98()
    begin
        InitializeCalls('P2', 200, 100, 2, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_P2', '99 98 |98|980|294|');
        Observer.Expect('03_closed', '|R98;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; the close reads day 100.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_Long_RunModal_UnfilteredRecord_NoCall_CloseReadsDay100()
    begin
        InitializeCalls('', 200, 100, 1, false);
        CallsRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_closed', '|R100;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; Previous() is called 2 times, answers Yes 2 times, and ends on day 98; the
    //  close reads day 98.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_Long_RunModal_UnfilteredRecord_Previous2_CloseReadsDay98()
    begin
        InitializeCalls('P2', 200, 100, 1, false);
        CallsRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_P2', '99 98 |98|980|294|');
        Observer.Expect('03_closed', '|R98;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 3; the close reads day 3.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_Few_RunModal_NoCall_CloseReadsDay3()
    begin
        InitializeCalls('', 4, 3, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '3|30|9|O;U(G/0):0;F(=><)=Y:3;R3;+4..4;N(1)=0:4;R3;-2..1;N(-1)=0:1;');
        Observer.Expect('02_closed', '|R3;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 3 after reading its rows twice; the close reads day 3.
    [Test]
    procedure Close_Few_OpenEdit_NoCall_CloseReadsDay3()
    begin
        InitializeCalls('', 4, 3, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '3|30|9|O;U(G/0):0;F(=><)=Y:3;R3;+4..4;N(1)=0:4;R3;-2..1;N(-1)=0:1;R3;F(=>)=Y:3;R3;+4..4;N(1)=0:4;R3;-2..1;N(-1)=0:1;');
        Observer.Expect('02_closed', '|R3;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 3; Previous() is called once, answers Yes once, and ends on day 2; the close reads
    //  day 2.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_Few_RunModal_Previous1_CloseReadsDay2()
    begin
        InitializeCalls('P1', 4, 3, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '3|30|9|O;U(G/0):0;F(=><)=Y:3;R3;+4..4;N(1)=0:4;R3;-2..1;N(-1)=0:1;');
        Observer.Expect('02_P1', '2 |2|20|6|');
        Observer.Expect('03_closed', '|R2;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 3 after reading its rows twice; Previous() is called once, answers Yes once, and
    //  ends on day 2; the close reads day 2.
    [Test]
    procedure Close_Few_OpenEdit_Previous1_CloseReadsDay2()
    begin
        InitializeCalls('P1', 4, 3, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '3|30|9|O;U(G/0):0;F(=><)=Y:3;R3;+4..4;N(1)=0:4;R3;-2..1;N(-1)=0:1;R3;F(=>)=Y:3;R3;+4..4;N(1)=0:4;R3;-2..1;N(-1)=0:1;');
        Observer.Expect('02_P1', '2 |2|20|6|');
        Observer.Expect('03_closed', '|R2;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 3; Previous() is called 2 times, answers Yes 2 times, and ends on day 1; the close
    //  reads no row.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_Few_RunModal_Previous2_CloseReadsNoRow()
    begin
        InitializeCalls('P2', 4, 3, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '3|30|9|O;U(G/0):0;F(=><)=Y:3;R3;+4..4;N(1)=0:4;R3;-2..1;N(-1)=0:1;');
        Observer.Expect('02_P2', '2 1 |1|10|3|');
        Observer.Expect('03_closed', '|');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 3 after reading its rows twice; Previous() is called 2 times, answers Yes 2 times,
    //  and ends on day 1; the close reads no row.
    [Test]
    procedure Close_Few_OpenEdit_Previous2_CloseReadsNoRow()
    begin
        InitializeCalls('P2', 4, 3, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '3|30|9|O;U(G/0):0;F(=><)=Y:3;R3;+4..4;N(1)=0:4;R3;-2..1;N(-1)=0:1;R3;F(=>)=Y:3;R3;+4..4;N(1)=0:4;R3;-2..1;N(-1)=0:1;');
        Observer.Expect('02_P2', '2 1 |1|10|3|');
        Observer.Expect('03_closed', '|');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 3; Previous() is called 3 times, answers Yes 2 times and No once, and ends on day
    //  1; the close reads no row.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_Few_RunModal_Previous3_CloseReadsNoRow()
    begin
        InitializeCalls('P3', 4, 3, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '3|30|9|O;U(G/0):0;F(=><)=Y:3;R3;+4..4;N(1)=0:4;R3;-2..1;N(-1)=0:1;');
        Observer.Expect('02_P3', '2 1 !1 |1|10|3|');
        Observer.Expect('03_closed', '|');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 3 after reading its rows twice; Previous() is called 3 times, answers Yes 2 times
    //  and No once, and ends on day 1; the close reads no row.
    [Test]
    procedure Close_Few_OpenEdit_Previous3_CloseReadsNoRow()
    begin
        InitializeCalls('P3', 4, 3, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '3|30|9|O;U(G/0):0;F(=><)=Y:3;R3;+4..4;N(1)=0:4;R3;-2..1;N(-1)=0:1;R3;F(=>)=Y:3;R3;+4..4;N(1)=0:4;R3;-2..1;N(-1)=0:1;');
        Observer.Expect('02_P3', '2 1 !1 |1|10|3|');
        Observer.Expect('03_closed', '|');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 3; Previous() is called 39 times, answers Yes 2 times and No 37 times, and ends on
    //  day 1; the close reads no row.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_Few_RunModal_Previous39_CloseReadsNoRow()
    begin
        InitializeCalls('P39', 4, 3, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '3|30|9|O;U(G/0):0;F(=><)=Y:3;R3;+4..4;N(1)=0:4;R3;-2..1;N(-1)=0:1;');
        Observer.Expect('02_P39', '2 1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 |1|10|3|');
        Observer.Expect('03_closed', '|');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 3 after reading its rows twice; Previous() is called 39 times, answers Yes 2 times
    //  and No 37 times, and ends on day 1; the close reads no row.
    [Test]
    procedure Close_Few_OpenEdit_Previous39_CloseReadsNoRow()
    begin
        InitializeCalls('P39', 4, 3, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '3|30|9|O;U(G/0):0;F(=><)=Y:3;R3;+4..4;N(1)=0:4;R3;-2..1;N(-1)=0:1;R3;F(=>)=Y:3;R3;+4..4;N(1)=0:4;R3;-2..1;N(-1)=0:1;');
        Observer.Expect('02_P39', '2 1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 !1 |1|10|3|');
        Observer.Expect('03_closed', '|');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 3; the part's Next() answers Yes on day 4, running no trigger; the close reads day
    //  4.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_Few_RunModal_Next_CloseReadsDay4()
    begin
        InitializeCalls('N', 4, 3, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '3|30|9|O;U(G/0):0;F(=><)=Y:3;R3;+4..4;N(1)=0:4;R3;-2..1;N(-1)=0:1;');
        Observer.Expect('02_N', 'Yes|4|40|12|');
        Observer.Expect('03_closed', '|R4;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 3 after reading its rows twice; the part's Next() answers Yes on day 4, running no
    //  trigger; the close reads day 4.
    [Test]
    procedure Close_Few_OpenEdit_Next_CloseReadsDay4()
    begin
        InitializeCalls('N', 4, 3, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '3|30|9|O;U(G/0):0;F(=><)=Y:3;R3;+4..4;N(1)=0:4;R3;-2..1;N(-1)=0:1;R3;F(=>)=Y:3;R3;+4..4;N(1)=0:4;R3;-2..1;N(-1)=0:1;');
        Observer.Expect('02_N', 'Yes|4|40|12|');
        Observer.Expect('03_closed', '|R4;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 3; the part's First() answers Yes on day 1, running no trigger; the close reads no
    //  row.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_Few_RunModal_First_CloseReadsNoRow()
    begin
        InitializeCalls('F', 4, 3, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '3|30|9|O;U(G/0):0;F(=><)=Y:3;R3;+4..4;N(1)=0:4;R3;-2..1;N(-1)=0:1;');
        Observer.Expect('02_F', 'Yes|1|10|3|');
        Observer.Expect('03_closed', '|');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 3 after reading its rows twice; the part's First() answers Yes on day 1, running no
    //  trigger; the close reads no row.
    [Test]
    procedure Close_Few_OpenEdit_First_CloseReadsNoRow()
    begin
        InitializeCalls('F', 4, 3, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '3|30|9|O;U(G/0):0;F(=><)=Y:3;R3;+4..4;N(1)=0:4;R3;-2..1;N(-1)=0:1;R3;F(=>)=Y:3;R3;+4..4;N(1)=0:4;R3;-2..1;N(-1)=0:1;');
        Observer.Expect('02_F', 'Yes|1|10|3|');
        Observer.Expect('03_closed', '|');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 3; the part's Last() answers Yes on day 4, running no trigger; the close reads day
    //  4.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_Few_RunModal_Last_CloseReadsDay4()
    begin
        InitializeCalls('L', 4, 3, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '3|30|9|O;U(G/0):0;F(=><)=Y:3;R3;+4..4;N(1)=0:4;R3;-2..1;N(-1)=0:1;');
        Observer.Expect('02_L', 'Yes|4|40|12|');
        Observer.Expect('03_closed', '|R4;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 3 after reading its rows twice; the part's Last() answers Yes on day 4, running no
    //  trigger; the close reads day 4.
    [Test]
    procedure Close_Few_OpenEdit_Last_CloseReadsDay4()
    begin
        InitializeCalls('L', 4, 3, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '3|30|9|O;U(G/0):0;F(=><)=Y:3;R3;+4..4;N(1)=0:4;R3;-2..1;N(-1)=0:1;R3;F(=>)=Y:3;R3;+4..4;N(1)=0:4;R3;-2..1;N(-1)=0:1;');
        Observer.Expect('02_L', 'Yes|4|40|12|');
        Observer.Expect('03_closed', '|R4;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 3; the host's Next() answers Yes on day 3, reading rows; the close reads day 3.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_Few_RunModal_HostNext_CloseReadsDay3()
    begin
        InitializeCalls('HN', 4, 3, 2, false);
        CallsRunModal();
        Observer.Expect('01_open', '3|30|9|O;U(G/0):0;F(=><)=Y:3;R3;+4..4;N(1)=0:4;R3;-2..1;N(-1)=0:1;');
        Observer.Expect('02_HN', 'Yes|3|30|9|U(G/0):1;R3;F(=>)=Y:3;R3;+4..4;N(1)=0:4;R3;-2..1;N(-1)=0:1;');
        Observer.Expect('03_closed', '|R3;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 3 after reading its rows twice; the host's Next() answers Yes on day 3, reading
    //  rows; the close reads day 3.
    [Test]
    procedure Close_Few_OpenEdit_HostNext_CloseReadsDay3()
    begin
        InitializeCalls('HN', 4, 3, 2, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '3|30|9|O;U(G/0):0;F(=><)=Y:3;R3;+4..4;N(1)=0:4;R3;-2..1;N(-1)=0:1;R3;F(=>)=Y:3;R3;+4..4;N(1)=0:4;R3;-2..1;N(-1)=0:1;');
        Observer.Expect('02_HN', 'Yes|3|30|9|U(G/0):1;R3;F(=>)=Y:3;R3;+4..4;N(1)=0:4;R3;-2..1;N(-1)=0:1;');
        Observer.Expect('03_closed', '|R3;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 195; the close reads day 195.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_NearEnd_RunModal_NoCall_CloseReadsDay195()
    begin
        InitializeCalls('', 200, 195, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '195|1950|585|O;U(G/0):0;F(=><)=Y:195;R195;+196..200;N(1)=0:200;R195;-194..175;');
        Observer.Expect('02_closed', '|R195;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 195 after reading its rows twice; the close reads day 195.
    [Test]
    procedure Close_NearEnd_OpenEdit_NoCall_CloseReadsDay195()
    begin
        InitializeCalls('', 200, 195, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '195|1950|585|O;U(G/0):0;F(=><)=Y:195;R195;+196..200;N(1)=0:200;R195;-194..175;R195;F(=>)=Y:195;R195;+196..200;N(1)=0:200;R195;-194..175;');
        Observer.Expect('02_closed', '|R195;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 195; Previous() is called 2 times, answers Yes 2 times, and ends on day 193; the
    //  close reads day 193.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_NearEnd_RunModal_Previous2_CloseReadsDay193()
    begin
        InitializeCalls('P2', 200, 195, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '195|1950|585|O;U(G/0):0;F(=><)=Y:195;R195;+196..200;N(1)=0:200;R195;-194..175;');
        Observer.Expect('02_P2', '194 193 |193|1930|579|');
        Observer.Expect('03_closed', '|R193;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 195 after reading its rows twice; Previous() is called 2 times, answers Yes 2
    //  times, and ends on day 193; the close reads day 193.
    [Test]
    procedure Close_NearEnd_OpenEdit_Previous2_CloseReadsDay193()
    begin
        InitializeCalls('P2', 200, 195, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '195|1950|585|O;U(G/0):0;F(=><)=Y:195;R195;+196..200;N(1)=0:200;R195;-194..175;R195;F(=>)=Y:195;R195;+196..200;N(1)=0:200;R195;-194..175;');
        Observer.Expect('02_P2', '194 193 |193|1930|579|');
        Observer.Expect('03_closed', '|R193;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 195; Previous() is called 21 times, answers Yes 21 times, and ends on day 174 (at
    //  day 174 it answers Yes and reads further rows); the close reads day 174.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_NearEnd_RunModal_Previous21_CloseReadsDay174()
    begin
        InitializeCalls('P21', 200, 195, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '195|1950|585|O;U(G/0):0;F(=><)=Y:195;R195;+196..200;N(1)=0:200;R195;-194..175;');
        Observer.Expect('02_P21', '194 193 192 191 190 189 188 187 186 185 184 183 182 181 180 179 178 177 176 175 174{-174..155;} |174|1740|522|');
        Observer.Expect('03_closed', '|R174;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 195 after reading its rows twice; Previous() is called 21 times, answers Yes 21
    //  times, and ends on day 174 (at day 174 it answers Yes and reads further rows); the close reads day 174.
    [Test]
    procedure Close_NearEnd_OpenEdit_Previous21_CloseReadsDay174()
    begin
        InitializeCalls('P21', 200, 195, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '195|1950|585|O;U(G/0):0;F(=><)=Y:195;R195;+196..200;N(1)=0:200;R195;-194..175;R195;F(=>)=Y:195;R195;+196..200;N(1)=0:200;R195;-194..175;');
        Observer.Expect('02_P21', '194 193 192 191 190 189 188 187 186 185 184 183 182 181 180 179 178 177 176 175 174{-174..155;} |174|1740|522|');
        Observer.Expect('03_closed', '|R174;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 195; Previous() is called 39 times, answers Yes 39 times, and ends on day 156 (at
    //  day 174 it answers Yes and reads further rows); the close reads day 156.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_NearEnd_RunModal_Previous39_CloseReadsDay156()
    begin
        InitializeCalls('P39', 200, 195, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '195|1950|585|O;U(G/0):0;F(=><)=Y:195;R195;+196..200;N(1)=0:200;R195;-194..175;');
        Observer.Expect('02_P39', '194 193 192 191 190 189 188 187 186 185 184 183 182 181 180 179 178 177 176 175 174{-174..155;} 173 172 171 170 169 168 167 166 165 164 163 162 161 160 159 158 157 156 |156|1560|468|');
        Observer.Expect('03_closed', '|R156;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 195 after reading its rows twice; Previous() is called 39 times, answers Yes 39
    //  times, and ends on day 156 (at day 174 it answers Yes and reads further rows); the close reads day 156.
    [Test]
    procedure Close_NearEnd_OpenEdit_Previous39_CloseReadsDay156()
    begin
        InitializeCalls('P39', 200, 195, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '195|1950|585|O;U(G/0):0;F(=><)=Y:195;R195;+196..200;N(1)=0:200;R195;-194..175;R195;F(=>)=Y:195;R195;+196..200;N(1)=0:200;R195;-194..175;');
        Observer.Expect('02_P39', '194 193 192 191 190 189 188 187 186 185 184 183 182 181 180 179 178 177 176 175 174{-174..155;} 173 172 171 170 169 168 167 166 165 164 163 162 161 160 159 158 157 156 |156|1560|468|');
        Observer.Expect('03_closed', '|R156;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 195; Previous() is called 65 times, answers Yes 63 times and No 2 times, and ends
    //  on day 132 (at day 174 it answers Yes and reads further rows, at day 155 it answers No and reads further rows,
    //  at day 135 it answers No and reads further rows); the close reads day 132.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_NearEnd_RunModal_Previous65_PreviousNoOnALaterRead_CloseReadsDay132()
    begin
        InitializeCalls('P65', 200, 195, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '195|1950|585|O;U(G/0):0;F(=><)=Y:195;R195;+196..200;N(1)=0:200;R195;-194..175;');
        Observer.Expect('02_P65', '194 193 192 191 190 189 188 187 186 185 184 183 182 181 180 179 178 177 176 175 174{-174..155;} 173 172 171 170 169 168 167 166 165 164 163 162 161 160 159 158 157 156 155 !155{-154..135;} 154 153 152 151 150 149 148 147 146 145 144 143 142 141 140 139 138 137 136 135 !135{-134..115;} 134 133 132 |132|1320|396|');
        Observer.Expect('03_closed', '|R132;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 195 after reading its rows twice; Previous() is called 65 times, answers Yes 63
    //  times and No 2 times, and ends on day 132 (at day 174 it answers Yes and reads further rows, at day 155 it
    //  answers No and reads further rows, at day 135 it answers No and reads further rows); the close reads day 132.
    [Test]
    procedure Close_NearEnd_OpenEdit_Previous65_PreviousNoOnALaterRead_CloseReadsDay132()
    begin
        InitializeCalls('P65', 200, 195, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '195|1950|585|O;U(G/0):0;F(=><)=Y:195;R195;+196..200;N(1)=0:200;R195;-194..175;R195;F(=>)=Y:195;R195;+196..200;N(1)=0:200;R195;-194..175;');
        Observer.Expect('02_P65', '194 193 192 191 190 189 188 187 186 185 184 183 182 181 180 179 178 177 176 175 174{-174..155;} 173 172 171 170 169 168 167 166 165 164 163 162 161 160 159 158 157 156 155 !155{-154..135;} 154 153 152 151 150 149 148 147 146 145 144 143 142 141 140 139 138 137 136 135 !135{-134..115;} 134 133 132 |132|1320|396|');
        Observer.Expect('03_closed', '|R132;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 195; the part's Next() answers Yes on day 196, running no trigger; the close reads
    //  day 196.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_NearEnd_RunModal_Next_CloseReadsDay196()
    begin
        InitializeCalls('N', 200, 195, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '195|1950|585|O;U(G/0):0;F(=><)=Y:195;R195;+196..200;N(1)=0:200;R195;-194..175;');
        Observer.Expect('02_N', 'Yes|196|1960|588|');
        Observer.Expect('03_closed', '|R196;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 195 after reading its rows twice; the part's Next() answers Yes on day 196, running
    //  no trigger; the close reads day 196.
    [Test]
    procedure Close_NearEnd_OpenEdit_Next_CloseReadsDay196()
    begin
        InitializeCalls('N', 200, 195, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '195|1950|585|O;U(G/0):0;F(=><)=Y:195;R195;+196..200;N(1)=0:200;R195;-194..175;R195;F(=>)=Y:195;R195;+196..200;N(1)=0:200;R195;-194..175;');
        Observer.Expect('02_N', 'Yes|196|1960|588|');
        Observer.Expect('03_closed', '|R196;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 195; the part's First() answers Yes on day 1, reading rows; the close reads no row.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_NearEnd_RunModal_First_CloseReadsNoRow()
    begin
        InitializeCalls('F', 200, 195, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '195|1950|585|O;U(G/0):0;F(=><)=Y:195;R195;+196..200;N(1)=0:200;R195;-194..175;');
        Observer.Expect('02_F', 'Yes|1|10|3|R195;R175;-174..1;N(-1)=0:1;');
        Observer.Expect('03_closed', '|');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 195 after reading its rows twice; the part's First() answers Yes on day 1, reading
    //  rows; the close reads no row.
    [Test]
    procedure Close_NearEnd_OpenEdit_First_CloseReadsNoRow()
    begin
        InitializeCalls('F', 200, 195, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '195|1950|585|O;U(G/0):0;F(=><)=Y:195;R195;+196..200;N(1)=0:200;R195;-194..175;R195;F(=>)=Y:195;R195;+196..200;N(1)=0:200;R195;-194..175;');
        Observer.Expect('02_F', 'Yes|1|10|3|R195;R175;-174..1;N(-1)=0:1;');
        Observer.Expect('03_closed', '|');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 195; the part's Last() answers Yes on day 200, running no trigger; the close reads
    //  day 200.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_NearEnd_RunModal_Last_CloseReadsDay200()
    begin
        InitializeCalls('L', 200, 195, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '195|1950|585|O;U(G/0):0;F(=><)=Y:195;R195;+196..200;N(1)=0:200;R195;-194..175;');
        Observer.Expect('02_L', 'Yes|200|2000|600|');
        Observer.Expect('03_closed', '|R200;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 195 after reading its rows twice; the part's Last() answers Yes on day 200, running
    //  no trigger; the close reads day 200.
    [Test]
    procedure Close_NearEnd_OpenEdit_Last_CloseReadsDay200()
    begin
        InitializeCalls('L', 200, 195, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '195|1950|585|O;U(G/0):0;F(=><)=Y:195;R195;+196..200;N(1)=0:200;R195;-194..175;R195;F(=>)=Y:195;R195;+196..200;N(1)=0:200;R195;-194..175;');
        Observer.Expect('02_L', 'Yes|200|2000|600|');
        Observer.Expect('03_closed', '|R200;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 5; the close reads day 5.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_NearStart_RunModal_NoCall_CloseReadsDay5()
    begin
        InitializeCalls('', 200, 5, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '5|50|15|O;U(G/0):0;F(=><)=Y:5;R5;+6..24;R5;-4..1;N(-1)=0:1;');
        Observer.Expect('02_closed', '|R5;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 5 after reading its rows twice; the close reads day 5.
    [Test]
    procedure Close_NearStart_OpenEdit_NoCall_CloseReadsDay5()
    begin
        InitializeCalls('', 200, 5, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '5|50|15|O;U(G/0):0;F(=><)=Y:5;R5;+6..24;R5;-4..1;N(-1)=0:1;R5;F(=>)=Y:5;R5;+6..24;R5;-4..1;N(-1)=0:1;');
        Observer.Expect('02_closed', '|R5;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 5; Previous() is called 2 times, answers Yes 2 times, and ends on day 3; the close
    //  reads day 3.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_NearStart_RunModal_Previous2_CloseReadsDay3()
    begin
        InitializeCalls('P2', 200, 5, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '5|50|15|O;U(G/0):0;F(=><)=Y:5;R5;+6..24;R5;-4..1;N(-1)=0:1;');
        Observer.Expect('02_P2', '4 3 |3|30|9|');
        Observer.Expect('03_closed', '|R3;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 5 after reading its rows twice; Previous() is called 2 times, answers Yes 2 times,
    //  and ends on day 3; the close reads day 3.
    [Test]
    procedure Close_NearStart_OpenEdit_Previous2_CloseReadsDay3()
    begin
        InitializeCalls('P2', 200, 5, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '5|50|15|O;U(G/0):0;F(=><)=Y:5;R5;+6..24;R5;-4..1;N(-1)=0:1;R5;F(=>)=Y:5;R5;+6..24;R5;-4..1;N(-1)=0:1;');
        Observer.Expect('02_P2', '4 3 |3|30|9|');
        Observer.Expect('03_closed', '|R3;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 5; Previous() is called 5 times, answers Yes 4 times and No once, and ends on day
    //  1; the close reads no row.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_NearStart_RunModal_Previous5_CloseReadsNoRow()
    begin
        InitializeCalls('P5', 200, 5, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '5|50|15|O;U(G/0):0;F(=><)=Y:5;R5;+6..24;R5;-4..1;N(-1)=0:1;');
        Observer.Expect('02_P5', '4 3 2 1 !1 |1|10|3|');
        Observer.Expect('03_closed', '|');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 5 after reading its rows twice; Previous() is called 5 times, answers Yes 4 times
    //  and No once, and ends on day 1; the close reads no row.
    [Test]
    procedure Close_NearStart_OpenEdit_Previous5_CloseReadsNoRow()
    begin
        InitializeCalls('P5', 200, 5, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '5|50|15|O;U(G/0):0;F(=><)=Y:5;R5;+6..24;R5;-4..1;N(-1)=0:1;R5;F(=>)=Y:5;R5;+6..24;R5;-4..1;N(-1)=0:1;');
        Observer.Expect('02_P5', '4 3 2 1 !1 |1|10|3|');
        Observer.Expect('03_closed', '|');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 5; the part's Next() answers Yes on day 6, running no trigger; the close reads day
    //  6.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_NearStart_RunModal_Next_CloseReadsDay6()
    begin
        InitializeCalls('N', 200, 5, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '5|50|15|O;U(G/0):0;F(=><)=Y:5;R5;+6..24;R5;-4..1;N(-1)=0:1;');
        Observer.Expect('02_N', 'Yes|6|60|18|');
        Observer.Expect('03_closed', '|R6;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 5 after reading its rows twice; the part's Next() answers Yes on day 6, running no
    //  trigger; the close reads day 6.
    [Test]
    procedure Close_NearStart_OpenEdit_Next_CloseReadsDay6()
    begin
        InitializeCalls('N', 200, 5, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '5|50|15|O;U(G/0):0;F(=><)=Y:5;R5;+6..24;R5;-4..1;N(-1)=0:1;R5;F(=>)=Y:5;R5;+6..24;R5;-4..1;N(-1)=0:1;');
        Observer.Expect('02_N', 'Yes|6|60|18|');
        Observer.Expect('03_closed', '|R6;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 5; the part's First() answers Yes on day 1, running no trigger; the close reads no
    //  row.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_NearStart_RunModal_First_CloseReadsNoRow()
    begin
        InitializeCalls('F', 200, 5, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '5|50|15|O;U(G/0):0;F(=><)=Y:5;R5;+6..24;R5;-4..1;N(-1)=0:1;');
        Observer.Expect('02_F', 'Yes|1|10|3|');
        Observer.Expect('03_closed', '|');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 5 after reading its rows twice; the part's First() answers Yes on day 1, running no
    //  trigger; the close reads no row.
    [Test]
    procedure Close_NearStart_OpenEdit_First_CloseReadsNoRow()
    begin
        InitializeCalls('F', 200, 5, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '5|50|15|O;U(G/0):0;F(=><)=Y:5;R5;+6..24;R5;-4..1;N(-1)=0:1;R5;F(=>)=Y:5;R5;+6..24;R5;-4..1;N(-1)=0:1;');
        Observer.Expect('02_F', 'Yes|1|10|3|');
        Observer.Expect('03_closed', '|');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 5; the part's Last() answers Yes on day 200, reading rows; the close reads no row.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_NearStart_RunModal_Last_CloseReadsNoRow()
    begin
        InitializeCalls('L', 200, 5, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '5|50|15|O;U(G/0):0;F(=><)=Y:5;R5;+6..24;R5;-4..1;N(-1)=0:1;');
        Observer.Expect('02_L', 'Yes|200|2000|600|R5;R24;+25..200;N(1)=0:200;');
        Observer.Expect('03_closed', '|');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 5 after reading its rows twice; the part's Last() answers Yes on day 200, reading
    //  rows; the close reads no row.
    [Test]
    procedure Close_NearStart_OpenEdit_Last_CloseReadsNoRow()
    begin
        InitializeCalls('L', 200, 5, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '5|50|15|O;U(G/0):0;F(=><)=Y:5;R5;+6..24;R5;-4..1;N(-1)=0:1;R5;F(=>)=Y:5;R5;+6..24;R5;-4..1;N(-1)=0:1;');
        Observer.Expect('02_L', 'Yes|200|2000|600|R5;R24;+25..200;N(1)=0:200;');
        Observer.Expect('03_closed', '|');
        Observer.Verify();
    end;

    // The walk cells: the trail holds each day a move ended on, in order. A run of moves with the same step that answered true
    // and ran nothing is written "first..last/step "; any other move is written as its day, with '!' before it when it
    // answered false and {log} after it when it ran a trigger.
    local procedure TrailStart()
    begin
        Trail := '';
        RunCount := 0;
    end;

    local procedure TrailFlush()
    begin
        if RunCount = 1 then
            Trail += Format(RunFrom) + ' ';
        if RunCount > 1 then
            Trail += Format(RunFrom) + '..' + Format(RunTo) + '/' + Format(RunStep) + ' ';
        RunCount := 0;
    end;

    local procedure TrailAdd(Moved: Boolean; Day: Integer)
    var
        Log: Text;
    begin
        Log := Compact(Walker.Take());
        if Moved and (Log = '') then begin
            if (RunCount > 1) and (Day - RunTo <> RunStep) then
                TrailFlush();
            if RunCount = 0 then
                RunFrom := Day
            else
                RunStep := Day - RunTo;
            RunTo := Day;
            RunCount += 1;
            exit;
        end;
        TrailFlush();
        if not Moved then
            Trail += '!';
        Trail += Format(Day);
        if Log <> '' then
            Trail += '{' + Log + '}';
        Trail += ' ';
    end;

    local procedure TrailText(): Text
    begin
        TrailFlush();
        exit(Trail);
    end;

    // T<day>: Previous() until the row is <day> or lower. E<day>: Next() until the row is <day> or higher. B: Previous() until
    // day 1 and once more. Each stops when a call answers false.
    local procedure Walk(var P: TestPage "XA RFW Host"; Op: Text)
    var
        Target: Integer;
        Count: Integer;
        Moved: Boolean;
    begin
        TrailStart();
        Moved := true;
        if Op = 'B' then
            Target := 1
        else
            Evaluate(Target, CopyStr(Op, 2));
        if Op.StartsWith('E') then
            while Moved and (Count < 500) and (P.Lines."Day No.".AsInteger() < Target) do begin
                Moved := P.Lines.Next();
                TrailAdd(Moved, P.Lines."Day No.".AsInteger());
                Count += 1;
            end
        else
            while Moved and (Count < 500) and (P.Lines."Day No.".AsInteger() > Target) do begin
                Moved := P.Lines.Previous();
                TrailAdd(Moved, P.Lines."Day No.".AsInteger());
                Count += 1;
            end;
        if Op = 'B' then begin
            Moved := P.Lines.Previous();
            TrailAdd(Moved, P.Lines."Day No.".AsInteger());
        end;
        CallStep(Op, TrailText() + '|' + CurrentPlain(P));
    end;

    // The close-trigger cells: A asks the update from the host's control (RefillLength 0) or PeriodLen.SetValue(RefillLength)
    // refills the part; then Previous() until the row is Target or lower (Target 0: no move; 1: also once more).
    local procedure InitializeClose(NewRefillLength: Integer; NewTarget: Integer)
    begin
        InitializeCalls('', 200, 100, 1, true);
        RefillLength := NewRefillLength;
        WalkTarget := NewTarget;
    end;

    local procedure CurrentCloseHost(var P: TestPage "PAG RFW Close Host"): Text
    begin
        exit(P.Lines."Day No.".Value() + '|' + P.Lines.Capacity.Value() + '|' + P.Lines.Allocated.Value());
    end;

    local procedure DriveCloseHost(var P: TestPage "PAG RFW Close Host")
    var
        Count: Integer;
        Moved: Boolean;
    begin
        CallStep('open', CurrentCloseHost(P));
        if RefillLength = 0 then
            P.Again.SetValue(true)
        else
            P.PeriodLen.SetValue(RefillLength);
        CallStep('refill', CurrentCloseHost(P));
        if WalkTarget = 0 then
            exit;
        TrailStart();
        Moved := true;
        while Moved and (Count < 500) and (P.Lines."Day No.".AsInteger() > WalkTarget) do begin
            Moved := P.Lines.Previous();
            TrailAdd(Moved, P.Lines."Day No.".AsInteger());
            Count += 1;
        end;
        if WalkTarget = 1 then begin
            Moved := P.Lines.Previous();
            TrailAdd(Moved, P.Lines."Day No.".AsInteger());
        end;
        CallStep('walk', TrailText() + '|' + CurrentCloseHost(P));
    end;

    local procedure CurrentClosePart(var P: TestPage "PAG RFW Close Lines Host"): Text
    begin
        exit(P.Lines."Day No.".Value() + '|' + P.Lines.Capacity.Value() + '|' + P.Lines.Allocated.Value());
    end;

    local procedure DriveClosePart(var P: TestPage "PAG RFW Close Lines Host")
    var
        Count: Integer;
        Moved: Boolean;
    begin
        CallStep('open', CurrentClosePart(P));
        if RefillLength = 0 then
            P.Again.SetValue(true)
        else
            P.PeriodLen.SetValue(RefillLength);
        CallStep('refill', CurrentClosePart(P));
        if WalkTarget = 0 then
            exit;
        TrailStart();
        Moved := true;
        while Moved and (Count < 500) and (P.Lines."Day No.".AsInteger() > WalkTarget) do begin
            Moved := P.Lines.Previous();
            TrailAdd(Moved, P.Lines."Day No.".AsInteger());
            Count += 1;
        end;
        if WalkTarget = 1 then begin
            Moved := P.Lines.Previous();
            TrailAdd(Moved, P.Lines."Day No.".AsInteger());
        end;
        CallStep('walk', TrailText() + '|' + CurrentClosePart(P));
    end;

    local procedure CloseHostRunModal()
    var
        HostRow: Record "XA RFW Host Row";
    begin
        HostRow.Get('A');
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"PAG RFW Close Host", HostRow);
        CallStep('closed', '');
    end;

    local procedure CloseHostOpenEdit()
    var
        P: TestPage "PAG RFW Close Host";
    begin
        P.OpenEdit();
        DriveCloseHost(P);
        P.Close();
        CallStep('closed', '');
    end;

    local procedure ClosePartRunModal()
    var
        HostRow: Record "XA RFW Host Row";
    begin
        HostRow.Get('A');
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"PAG RFW Close Lines Host", HostRow);
        CallStep('closed', '');
    end;

    local procedure ClosePartOpenEdit()
    var
        P: TestPage "PAG RFW Close Lines Host";
    begin
        P.OpenEdit();
        DriveClosePart(P);
        P.Close();
        CallStep('closed', '');
    end;

    [ModalPageHandler]
    procedure HandlerCloseHost(var P: TestPage "PAG RFW Close Host")
    begin
        DriveCloseHost(P);
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HandlerClosePart(var P: TestPage "PAG RFW Close Lines Host")
    begin
        DriveClosePart(P);
        P.OK().Invoke();
    end;

    // CLAIM: the part opens on day 100; after SetValue refilling the part to 1 row the part stands on day 1;
    //  Previous() is called once, answers Yes 0 times and No once, and ends on day 1; the part's Next() answers No on
    //  day 1, running no trigger; the close reads no row.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure ShortRefill_RunModal_1Rows_FromDay100_CloseReadsNoRow()
    begin
        InitializeCalls('R200,B,N', 200, 100, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_R200', '1|10|3|U(V/200):80;R100;F(=>)=N:100;F(=><)=Y:1;R1;N(1)=0:1;N(-1)=0:1;');
        Observer.Expect('03_B', '!1 |1|10|3|');
        Observer.Expect('04_N', 'No|1|10|3|');
        Observer.Expect('05_closed', '|');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; after SetValue refilling the part to 1 row the
    //  part stands on day 1; Previous() is called once, answers Yes 0 times and No once, and ends on day 1; the part's
    //  Next() answers No on day 1, running no trigger; the close reads no row.
    [Test]
    procedure ShortRefill_OpenEdit_1Rows_FromDay100_CloseReadsNoRow()
    begin
        InitializeCalls('R200,B,N', 200, 100, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_R200', '1|10|3|U(V/200):80;R100;F(=>)=N:100;F(=><)=Y:1;R1;N(1)=0:1;N(-1)=0:1;');
        Observer.Expect('03_B', '!1 |1|10|3|');
        Observer.Expect('04_N', 'No|1|10|3|');
        Observer.Expect('05_closed', '|');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 1; after SetValue refilling the part to 1 row the part stands on day 1; Previous()
    //  is called once, answers Yes 0 times and No once, and ends on day 1; the part's Next() answers No on day 1,
    //  running no trigger; the close reads no row.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure ShortRefill_RunModal_1Rows_FromFirstRow_CloseReadsNoRow()
    begin
        InitializeCalls('R200,B,N', 200, 1, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '1|10|3|O;U(G/0):0;F(=><)=Y:1;R1;+2..20;R1;N(-1)=0:1;');
        Observer.Expect('02_R200', '1|10|3|U(V/200):1;F(=>)=Y:1;R1;N(1)=0:1;N(-1)=0:1;');
        Observer.Expect('03_B', '!1 |1|10|3|');
        Observer.Expect('04_N', 'No|1|10|3|');
        Observer.Expect('05_closed', '|');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 1 after reading its rows twice; after SetValue refilling the part to 1 row the part
    //  stands on day 1; Previous() is called once, answers Yes 0 times and No once, and ends on day 1; the part's
    //  Next() answers No on day 1, running no trigger; the close reads no row.
    [Test]
    procedure ShortRefill_OpenEdit_1Rows_FromFirstRow_CloseReadsNoRow()
    begin
        InitializeCalls('R200,B,N', 200, 1, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '1|10|3|O;U(G/0):0;F(=><)=Y:1;R1;+2..20;R1;N(-1)=0:1;F(=>)=Y:1;R1;+2..20;R1;N(-1)=0:1;');
        Observer.Expect('02_R200', '1|10|3|U(V/200):1;F(=>)=Y:1;R1;N(1)=0:1;N(-1)=0:1;');
        Observer.Expect('03_B', '!1 |1|10|3|');
        Observer.Expect('04_N', 'No|1|10|3|');
        Observer.Expect('05_closed', '|');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 200; after SetValue refilling the part to 1 row the part stands on day 1;
    //  Previous() is called once, answers Yes 0 times and No once, and ends on day 1; the part's Next() answers No on
    //  day 1, running no trigger; the close reads no row.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure ShortRefill_RunModal_1Rows_FromDay200_CloseReadsNoRow()
    begin
        InitializeCalls('R200,B,N', 200, 200, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '200|2000|600|O;U(G/0):0;F(=><)=Y:200;R200;N(1)=0:200;-199..180;');
        Observer.Expect('02_R200', '1|10|3|U(V/200):180;R200;F(=>)=N:200;F(=><)=Y:1;R1;N(1)=0:1;N(-1)=0:1;');
        Observer.Expect('03_B', '!1 |1|10|3|');
        Observer.Expect('04_N', 'No|1|10|3|');
        Observer.Expect('05_closed', '|');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 200 after reading its rows twice; after SetValue refilling the part to 1 row the
    //  part stands on day 1; Previous() is called once, answers Yes 0 times and No once, and ends on day 1; the part's
    //  Next() answers No on day 1, running no trigger; the close reads no row.
    [Test]
    procedure ShortRefill_OpenEdit_1Rows_FromDay200_CloseReadsNoRow()
    begin
        InitializeCalls('R200,B,N', 200, 200, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '200|2000|600|O;U(G/0):0;F(=><)=Y:200;R200;N(1)=0:200;-199..180;R200;F(=>)=Y:200;R200;N(1)=0:200;-199..180;');
        Observer.Expect('02_R200', '1|10|3|U(V/200):180;R200;F(=>)=N:200;F(=><)=Y:1;R1;N(1)=0:1;N(-1)=0:1;');
        Observer.Expect('03_B', '!1 |1|10|3|');
        Observer.Expect('04_N', 'No|1|10|3|');
        Observer.Expect('05_closed', '|');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; after SetValue refilling the part to 2 rows the part stands on day 101;
    //  Previous() is called 2 times, answers Yes once and No once, and ends on day 1; the part's Next() answers Yes on
    //  day 101, running no trigger; the close reads day 101.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure ShortRefill_RunModal_2Rows_FromDay100_CloseReadsDay101()
    begin
        InitializeCalls('R100,B,N', 200, 100, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_R100', '101|1010|303|U(V/100):80;R100;F(=>)=Y:101;R101;N(1)=0:101;-1..1;N(-1)=0:1;');
        Observer.Expect('03_B', '1 !1 |1|10|3|');
        Observer.Expect('04_N', 'Yes|101|1010|303|');
        Observer.Expect('05_closed', '|R101;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; after SetValue refilling the part to 2 rows the
    //  part stands on day 101; Previous() is called 2 times, answers Yes once and No once, and ends on day 1; the
    //  part's Next() answers Yes on day 101, running no trigger; the close reads day 101.
    [Test]
    procedure ShortRefill_OpenEdit_2Rows_FromDay100_CloseReadsDay101()
    begin
        InitializeCalls('R100,B,N', 200, 100, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_R100', '101|1010|303|U(V/100):80;R100;F(=>)=Y:101;R101;N(1)=0:101;-1..1;N(-1)=0:1;');
        Observer.Expect('03_B', '1 !1 |1|10|3|');
        Observer.Expect('04_N', 'Yes|101|1010|303|');
        Observer.Expect('05_closed', '|R101;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 1; after SetValue refilling the part to 2 rows the part stands on day 1; Previous()
    //  is called once, answers Yes 0 times and No once, and ends on day 1; the part's Next() answers Yes on day 101,
    //  running no trigger; the close reads day 101.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure ShortRefill_RunModal_2Rows_FromFirstRow_CloseReadsDay101()
    begin
        InitializeCalls('R100,B,N', 200, 1, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '1|10|3|O;U(G/0):0;F(=><)=Y:1;R1;+2..20;R1;N(-1)=0:1;');
        Observer.Expect('02_R100', '1|10|3|U(V/100):1;F(=>)=Y:1;R1;+101..101;N(1)=0:101;R1;N(-1)=0:1;');
        Observer.Expect('03_B', '!1 |1|10|3|');
        Observer.Expect('04_N', 'Yes|101|1010|303|');
        Observer.Expect('05_closed', '|R101;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 1 after reading its rows twice; after SetValue refilling the part to 2 rows the
    //  part stands on day 1; Previous() is called once, answers Yes 0 times and No once, and ends on day 1; the part's
    //  Next() answers Yes on day 101, running no trigger; the close reads day 101.
    [Test]
    procedure ShortRefill_OpenEdit_2Rows_FromFirstRow_CloseReadsDay101()
    begin
        InitializeCalls('R100,B,N', 200, 1, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '1|10|3|O;U(G/0):0;F(=><)=Y:1;R1;+2..20;R1;N(-1)=0:1;F(=>)=Y:1;R1;+2..20;R1;N(-1)=0:1;');
        Observer.Expect('02_R100', '1|10|3|U(V/100):1;F(=>)=Y:1;R1;+101..101;N(1)=0:101;R1;N(-1)=0:1;');
        Observer.Expect('03_B', '!1 |1|10|3|');
        Observer.Expect('04_N', 'Yes|101|1010|303|');
        Observer.Expect('05_closed', '|R101;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 200; after SetValue refilling the part to 2 rows the part stands on day 101;
    //  Previous() is called 2 times, answers Yes once and No once, and ends on day 1; the part's Next() answers Yes on
    //  day 101, running no trigger; the close reads day 101.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure ShortRefill_RunModal_2Rows_FromDay200_CloseReadsDay101()
    begin
        InitializeCalls('R100,B,N', 200, 200, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '200|2000|600|O;U(G/0):0;F(=><)=Y:200;R200;N(1)=0:200;-199..180;');
        Observer.Expect('02_R100', '101|1010|303|U(V/100):180;R200;F(=>)=N:200;F(=><)=Y:101;R101;N(1)=0:101;-1..1;N(-1)=0:1;');
        Observer.Expect('03_B', '1 !1 |1|10|3|');
        Observer.Expect('04_N', 'Yes|101|1010|303|');
        Observer.Expect('05_closed', '|R101;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 200 after reading its rows twice; after SetValue refilling the part to 2 rows the
    //  part stands on day 101; Previous() is called 2 times, answers Yes once and No once, and ends on day 1; the
    //  part's Next() answers Yes on day 101, running no trigger; the close reads day 101.
    [Test]
    procedure ShortRefill_OpenEdit_2Rows_FromDay200_CloseReadsDay101()
    begin
        InitializeCalls('R100,B,N', 200, 200, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '200|2000|600|O;U(G/0):0;F(=><)=Y:200;R200;N(1)=0:200;-199..180;R200;F(=>)=Y:200;R200;N(1)=0:200;-199..180;');
        Observer.Expect('02_R100', '101|1010|303|U(V/100):180;R200;F(=>)=N:200;F(=><)=Y:101;R101;N(1)=0:101;-1..1;N(-1)=0:1;');
        Observer.Expect('03_B', '1 !1 |1|10|3|');
        Observer.Expect('04_N', 'Yes|101|1010|303|');
        Observer.Expect('05_closed', '|R101;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; after SetValue refilling the part to 19 rows the part stands on day 100;
    //  Previous() is called 10 times, answers Yes 9 times and No once, and ends on day 1; the part's Next() answers Yes
    //  on day 12, running no trigger; the close reads day 12.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure ShortRefill_RunModal_19Rows_FromDay100_CloseReadsDay12()
    begin
        InitializeCalls('R11,B,N', 200, 100, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_R11', '100|1000|300|U(V/11):80;R100;F(=>)=Y:100;R100;+111..111;+122..122;+133..133;+144..144;+155..155;+166..166;+177..177;+188..188;+199..199;N(1)=0:199;R100;-89..89;-78..78;-67..67;-56..56;-45..45;-34..34;-23..23;-12..12;-1..1;N(-1)=0:1;');
        Observer.Expect('03_B', '89..1/-11 !1 |1|10|3|');
        Observer.Expect('04_N', 'Yes|12|120|36|');
        Observer.Expect('05_closed', '|R12;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; after SetValue refilling the part to 19 rows the
    //  part stands on day 100; Previous() is called 10 times, answers Yes 9 times and No once, and ends on day 1; the
    //  part's Next() answers Yes on day 12, running no trigger; the close reads day 12.
    [Test]
    procedure ShortRefill_OpenEdit_19Rows_FromDay100_CloseReadsDay12()
    begin
        InitializeCalls('R11,B,N', 200, 100, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_R11', '100|1000|300|U(V/11):80;R100;F(=>)=Y:100;R100;+111..111;+122..122;+133..133;+144..144;+155..155;+166..166;+177..177;+188..188;+199..199;N(1)=0:199;R100;-89..89;-78..78;-67..67;-56..56;-45..45;-34..34;-23..23;-12..12;-1..1;N(-1)=0:1;');
        Observer.Expect('03_B', '89..1/-11 !1 |1|10|3|');
        Observer.Expect('04_N', 'Yes|12|120|36|');
        Observer.Expect('05_closed', '|R12;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 1; after SetValue refilling the part to 19 rows the part stands on day 1;
    //  Previous() is called once, answers Yes 0 times and No once, and ends on day 1; the part's Next() answers Yes on
    //  day 12, running no trigger; the close reads day 12.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure ShortRefill_RunModal_19Rows_FromFirstRow_CloseReadsDay12()
    begin
        InitializeCalls('R11,B,N', 200, 1, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '1|10|3|O;U(G/0):0;F(=><)=Y:1;R1;+2..20;R1;N(-1)=0:1;');
        Observer.Expect('02_R11', '1|10|3|U(V/11):1;F(=>)=Y:1;R1;+12..12;+23..23;+34..34;+45..45;+56..56;+67..67;+78..78;+89..89;+100..100;+111..111;+122..122;+133..133;+144..144;+155..155;+166..166;+177..177;+188..188;+199..199;N(1)=0:199;R1;N(-1)=0:1;');
        Observer.Expect('03_B', '!1 |1|10|3|');
        Observer.Expect('04_N', 'Yes|12|120|36|');
        Observer.Expect('05_closed', '|R12;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 1 after reading its rows twice; after SetValue refilling the part to 19 rows the
    //  part stands on day 1; Previous() is called once, answers Yes 0 times and No once, and ends on day 1; the part's
    //  Next() answers Yes on day 12, running no trigger; the close reads day 12.
    [Test]
    procedure ShortRefill_OpenEdit_19Rows_FromFirstRow_CloseReadsDay12()
    begin
        InitializeCalls('R11,B,N', 200, 1, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '1|10|3|O;U(G/0):0;F(=><)=Y:1;R1;+2..20;R1;N(-1)=0:1;F(=>)=Y:1;R1;+2..20;R1;N(-1)=0:1;');
        Observer.Expect('02_R11', '1|10|3|U(V/11):1;F(=>)=Y:1;R1;+12..12;+23..23;+34..34;+45..45;+56..56;+67..67;+78..78;+89..89;+100..100;+111..111;+122..122;+133..133;+144..144;+155..155;+166..166;+177..177;+188..188;+199..199;N(1)=0:199;R1;N(-1)=0:1;');
        Observer.Expect('03_B', '!1 |1|10|3|');
        Observer.Expect('04_N', 'Yes|12|120|36|');
        Observer.Expect('05_closed', '|R12;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 200; after SetValue refilling the part to 19 rows the part stands on day 199;
    //  Previous() is called 19 times, answers Yes 18 times and No once, and ends on day 1; the part's Next() answers
    //  Yes on day 12, running no trigger; the close reads day 12.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure ShortRefill_RunModal_19Rows_FromDay200_CloseReadsDay12()
    begin
        InitializeCalls('R11,B,N', 200, 200, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '200|2000|600|O;U(G/0):0;F(=><)=Y:200;R200;N(1)=0:200;-199..180;');
        Observer.Expect('02_R11', '199|1990|597|U(V/11):180;R200;F(=>)=N:200;F(=><)=Y:199;R199;N(1)=0:199;-188..188;-177..177;-166..166;-155..155;-144..144;-133..133;-122..122;-111..111;-100..100;-89..89;-78..78;-67..67;-56..56;-45..45;-34..34;-23..23;-12..12;-1..1;N(-1)=0:1;');
        Observer.Expect('03_B', '188..1/-11 !1 |1|10|3|');
        Observer.Expect('04_N', 'Yes|12|120|36|');
        Observer.Expect('05_closed', '|R12;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 200 after reading its rows twice; after SetValue refilling the part to 19 rows the
    //  part stands on day 199; Previous() is called 19 times, answers Yes 18 times and No once, and ends on day 1; the
    //  part's Next() answers Yes on day 12, running no trigger; the close reads day 12.
    [Test]
    procedure ShortRefill_OpenEdit_19Rows_FromDay200_CloseReadsDay12()
    begin
        InitializeCalls('R11,B,N', 200, 200, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '200|2000|600|O;U(G/0):0;F(=><)=Y:200;R200;N(1)=0:200;-199..180;R200;F(=>)=Y:200;R200;N(1)=0:200;-199..180;');
        Observer.Expect('02_R11', '199|1990|597|U(V/11):180;R200;F(=>)=N:200;F(=><)=Y:199;R199;N(1)=0:199;-188..188;-177..177;-166..166;-155..155;-144..144;-133..133;-122..122;-111..111;-100..100;-89..89;-78..78;-67..67;-56..56;-45..45;-34..34;-23..23;-12..12;-1..1;N(-1)=0:1;');
        Observer.Expect('03_B', '188..1/-11 !1 |1|10|3|');
        Observer.Expect('04_N', 'Yes|12|120|36|');
        Observer.Expect('05_closed', '|R12;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; after SetValue refilling the part to 20 rows the part stands on day 101;
    //  Previous() is called 11 times, answers Yes 10 times and No once, and ends on day 1; the part's Next() answers
    //  Yes on day 11, running no trigger; the close reads day 11.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure ShortRefill_RunModal_20Rows_FromDay100_CloseReadsDay11()
    begin
        InitializeCalls('R10,B,N', 200, 100, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_R10', '101|1010|303|U(V/10):80;R100;F(=>)=Y:101;R101;+111..111;+121..121;+131..131;+141..141;+151..151;+161..161;+171..171;+181..181;+191..191;N(1)=0:191;R101;-91..91;-81..81;-71..71;-61..61;-51..51;-41..41;-31..31;-21..21;-11..11;-1..1;N(-1)=0:1;');
        Observer.Expect('03_B', '91..1/-10 !1 |1|10|3|');
        Observer.Expect('04_N', 'Yes|11|110|33|');
        Observer.Expect('05_closed', '|R11;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; after SetValue refilling the part to 20 rows the
    //  part stands on day 101; Previous() is called 11 times, answers Yes 10 times and No once, and ends on day 1; the
    //  part's Next() answers Yes on day 11, running no trigger; the close reads day 11.
    [Test]
    procedure ShortRefill_OpenEdit_20Rows_FromDay100_CloseReadsDay11()
    begin
        InitializeCalls('R10,B,N', 200, 100, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_R10', '101|1010|303|U(V/10):80;R100;F(=>)=Y:101;R101;+111..111;+121..121;+131..131;+141..141;+151..151;+161..161;+171..171;+181..181;+191..191;N(1)=0:191;R101;-91..91;-81..81;-71..71;-61..61;-51..51;-41..41;-31..31;-21..21;-11..11;-1..1;N(-1)=0:1;');
        Observer.Expect('03_B', '91..1/-10 !1 |1|10|3|');
        Observer.Expect('04_N', 'Yes|11|110|33|');
        Observer.Expect('05_closed', '|R11;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 1; after SetValue refilling the part to 20 rows the part stands on day 1;
    //  Previous() is called once, answers Yes 0 times and No once, and ends on day 1; the part's Next() answers Yes on
    //  day 11, running no trigger; the close reads day 11.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure ShortRefill_RunModal_20Rows_FromFirstRow_CloseReadsDay11()
    begin
        InitializeCalls('R10,B,N', 200, 1, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '1|10|3|O;U(G/0):0;F(=><)=Y:1;R1;+2..20;R1;N(-1)=0:1;');
        Observer.Expect('02_R10', '1|10|3|U(V/10):1;F(=>)=Y:1;R1;+11..11;+21..21;+31..31;+41..41;+51..51;+61..61;+71..71;+81..81;+91..91;+101..101;+111..111;+121..121;+131..131;+141..141;+151..151;+161..161;+171..171;+181..181;+191..191;R1;N(-1)=0:1;');
        Observer.Expect('03_B', '!1 |1|10|3|');
        Observer.Expect('04_N', 'Yes|11|110|33|');
        Observer.Expect('05_closed', '|R11;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 1 after reading its rows twice; after SetValue refilling the part to 20 rows the
    //  part stands on day 1; Previous() is called once, answers Yes 0 times and No once, and ends on day 1; the part's
    //  Next() answers Yes on day 11, running no trigger; the close reads day 11.
    [Test]
    procedure ShortRefill_OpenEdit_20Rows_FromFirstRow_CloseReadsDay11()
    begin
        InitializeCalls('R10,B,N', 200, 1, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '1|10|3|O;U(G/0):0;F(=><)=Y:1;R1;+2..20;R1;N(-1)=0:1;F(=>)=Y:1;R1;+2..20;R1;N(-1)=0:1;');
        Observer.Expect('02_R10', '1|10|3|U(V/10):1;F(=>)=Y:1;R1;+11..11;+21..21;+31..31;+41..41;+51..51;+61..61;+71..71;+81..81;+91..91;+101..101;+111..111;+121..121;+131..131;+141..141;+151..151;+161..161;+171..171;+181..181;+191..191;R1;N(-1)=0:1;');
        Observer.Expect('03_B', '!1 |1|10|3|');
        Observer.Expect('04_N', 'Yes|11|110|33|');
        Observer.Expect('05_closed', '|R11;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 200; after SetValue refilling the part to 20 rows the part stands on day 191;
    //  Previous() is called 20 times, answers Yes 19 times and No once, and ends on day 1; the part's Next() answers
    //  Yes on day 11, running no trigger; the close reads day 11.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure ShortRefill_RunModal_20Rows_FromDay200_CloseReadsDay11()
    begin
        InitializeCalls('R10,B,N', 200, 200, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '200|2000|600|O;U(G/0):0;F(=><)=Y:200;R200;N(1)=0:200;-199..180;');
        Observer.Expect('02_R10', '191|1910|573|U(V/10):180;R200;F(=>)=N:200;F(=><)=Y:191;R191;N(1)=0:191;-181..181;-171..171;-161..161;-151..151;-141..141;-131..131;-121..121;-111..111;-101..101;-91..91;-81..81;-71..71;-61..61;-51..51;-41..41;-31..31;-21..21;-11..11;-1..1;N(-1)=0:1;');
        Observer.Expect('03_B', '181..1/-10 !1 |1|10|3|');
        Observer.Expect('04_N', 'Yes|11|110|33|');
        Observer.Expect('05_closed', '|R11;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 200 after reading its rows twice; after SetValue refilling the part to 20 rows the
    //  part stands on day 191; Previous() is called 20 times, answers Yes 19 times and No once, and ends on day 1; the
    //  part's Next() answers Yes on day 11, running no trigger; the close reads day 11.
    [Test]
    procedure ShortRefill_OpenEdit_20Rows_FromDay200_CloseReadsDay11()
    begin
        InitializeCalls('R10,B,N', 200, 200, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '200|2000|600|O;U(G/0):0;F(=><)=Y:200;R200;N(1)=0:200;-199..180;R200;F(=>)=Y:200;R200;N(1)=0:200;-199..180;');
        Observer.Expect('02_R10', '191|1910|573|U(V/10):180;R200;F(=>)=N:200;F(=><)=Y:191;R191;N(1)=0:191;-181..181;-171..171;-161..161;-151..151;-141..141;-131..131;-121..121;-111..111;-101..101;-91..91;-81..81;-71..71;-61..61;-51..51;-41..41;-31..31;-21..21;-11..11;-1..1;N(-1)=0:1;');
        Observer.Expect('03_B', '181..1/-10 !1 |1|10|3|');
        Observer.Expect('04_N', 'Yes|11|110|33|');
        Observer.Expect('05_closed', '|R11;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 250; after the update asked by the host control the part stands on day 250;
    //  Previous() is called 21 times, answers Yes 21 times, and ends on day 229 (at day 229 it answers Yes and reads
    //  further rows); Previous() is called once, answers Yes once, and ends on day 228; the close reads day 228.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Walk_RunModal_OneWindow_CloseReadsDay228()
    begin
        InitializeCalls('A,T229,P1', 400, 250, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '250|2500|750|O;U(G/0):0;F(=><)=Y:250;R250;+251..269;R250;-249..230;');
        Observer.Expect('02_A', '250|2500|750|A(V):230;R250;F(=>)=Y:250;R250;+251..269;R250;-249..230;');
        Observer.Expect('03_T229', '249..230/-1 229{-229..210;} |229|2290|687|');
        Observer.Expect('04_P1', '228 |228|2280|684|');
        Observer.Expect('05_closed', '|R228;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 250 after reading its rows twice; after the update asked by the host control the
    //  part stands on day 250; Previous() is called 21 times, answers Yes 21 times, and ends on day 229 (at day 229 it
    //  answers Yes and reads further rows); Previous() is called once, answers Yes once, and ends on day 228; the close
    //  reads day 228.
    [Test]
    procedure Walk_OpenEdit_OneWindow_CloseReadsDay228()
    begin
        InitializeCalls('A,T229,P1', 400, 250, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '250|2500|750|O;U(G/0):0;F(=><)=Y:250;R250;+251..269;R250;-249..230;R250;F(=>)=Y:250;R250;+251..269;R250;-249..230;');
        Observer.Expect('02_A', '250|2500|750|A(V):230;R250;F(=>)=Y:250;R250;+251..269;R250;-249..230;');
        Observer.Expect('03_T229', '249..230/-1 229{-229..210;} |229|2290|687|');
        Observer.Expect('04_P1', '228 |228|2280|684|');
        Observer.Expect('05_closed', '|R228;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 250; after the update asked by the host control the part stands on day 250;
    //  Previous() is called 41 times, answers Yes 40 times and No once, and ends on day 210 (at day 229 it answers Yes
    //  and reads further rows, at day 210 it answers No and reads further rows); Previous() is called once, answers Yes
    //  once, and ends on day 209; the close reads day 209.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Walk_RunModal_TargetDay209_PreviousNoOnALaterRead_CloseReadsDay209()
    begin
        InitializeCalls('A,T209,P1', 400, 250, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '250|2500|750|O;U(G/0):0;F(=><)=Y:250;R250;+251..269;R250;-249..230;');
        Observer.Expect('02_A', '250|2500|750|A(V):230;R250;F(=>)=Y:250;R250;+251..269;R250;-249..230;');
        Observer.Expect('03_T209', '249..230/-1 229{-229..210;} 228..210/-1 !210{-209..190;} |210|2100|630|');
        Observer.Expect('04_P1', '209 |209|2090|627|');
        Observer.Expect('05_closed', '|R209;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 250 after reading its rows twice; after the update asked by the host control the
    //  part stands on day 250; Previous() is called 41 times, answers Yes 40 times and No once, and ends on day 210 (at
    //  day 229 it answers Yes and reads further rows, at day 210 it answers No and reads further rows); Previous() is
    //  called once, answers Yes once, and ends on day 209; the close reads day 209.
    [Test]
    procedure Walk_OpenEdit_TargetDay209_PreviousNoOnALaterRead_CloseReadsDay209()
    begin
        InitializeCalls('A,T209,P1', 400, 250, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '250|2500|750|O;U(G/0):0;F(=><)=Y:250;R250;+251..269;R250;-249..230;R250;F(=>)=Y:250;R250;+251..269;R250;-249..230;');
        Observer.Expect('02_A', '250|2500|750|A(V):230;R250;F(=>)=Y:250;R250;+251..269;R250;-249..230;');
        Observer.Expect('03_T209', '249..230/-1 229{-229..210;} 228..210/-1 !210{-209..190;} |210|2100|630|');
        Observer.Expect('04_P1', '209 |209|2090|627|');
        Observer.Expect('05_closed', '|R209;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 250; after the update asked by the host control the part stands on day 250;
    //  Previous() is called 41 times, answers Yes 40 times and No once, and ends on day 210 (at day 229 it answers Yes
    //  and reads further rows, at day 210 it answers No and reads further rows); Previous() is called once, answers Yes
    //  once, and ends on day 209; the close reads day 209.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Walk_RunModal_TargetDay100_PreviousNoOnALaterRead_CloseReadsDay209()
    begin
        InitializeCalls('A,T100,P1', 400, 250, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '250|2500|750|O;U(G/0):0;F(=><)=Y:250;R250;+251..269;R250;-249..230;');
        Observer.Expect('02_A', '250|2500|750|A(V):230;R250;F(=>)=Y:250;R250;+251..269;R250;-249..230;');
        Observer.Expect('03_T100', '249..230/-1 229{-229..210;} 228..210/-1 !210{-209..190;} |210|2100|630|');
        Observer.Expect('04_P1', '209 |209|2090|627|');
        Observer.Expect('05_closed', '|R209;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 250 after reading its rows twice; after the update asked by the host control the
    //  part stands on day 250; Previous() is called 41 times, answers Yes 40 times and No once, and ends on day 210 (at
    //  day 229 it answers Yes and reads further rows, at day 210 it answers No and reads further rows); Previous() is
    //  called once, answers Yes once, and ends on day 209; the close reads day 209.
    [Test]
    procedure Walk_OpenEdit_TargetDay100_PreviousNoOnALaterRead_CloseReadsDay209()
    begin
        InitializeCalls('A,T100,P1', 400, 250, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '250|2500|750|O;U(G/0):0;F(=><)=Y:250;R250;+251..269;R250;-249..230;R250;F(=>)=Y:250;R250;+251..269;R250;-249..230;');
        Observer.Expect('02_A', '250|2500|750|A(V):230;R250;F(=>)=Y:250;R250;+251..269;R250;-249..230;');
        Observer.Expect('03_T100', '249..230/-1 229{-229..210;} 228..210/-1 !210{-209..190;} |210|2100|630|');
        Observer.Expect('04_P1', '209 |209|2090|627|');
        Observer.Expect('05_closed', '|R209;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 250; after the update asked by the host control the part stands on day 250;
    //  Previous() is called 42 times, answers Yes 41 times and No once, and ends on day 209 (at day 229 it answers Yes
    //  and reads further rows, at day 210 it answers No and reads further rows); the part's Next() answers Yes on day
    //  210, running no trigger; the close reads day 210.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Walk_RunModal_ToFirstRow_PreviousNoOnALaterRead_CloseReadsDay210()
    begin
        InitializeCalls('A,B,N', 400, 250, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '250|2500|750|O;U(G/0):0;F(=><)=Y:250;R250;+251..269;R250;-249..230;');
        Observer.Expect('02_A', '250|2500|750|A(V):230;R250;F(=>)=Y:250;R250;+251..269;R250;-249..230;');
        Observer.Expect('03_B', '249..230/-1 229{-229..210;} 228..210/-1 !210{-209..190;} 209 |209|2090|627|');
        Observer.Expect('04_N', 'Yes|210|2100|630|');
        Observer.Expect('05_closed', '|R210;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 250 after reading its rows twice; after the update asked by the host control the
    //  part stands on day 250; Previous() is called 42 times, answers Yes 41 times and No once, and ends on day 209 (at
    //  day 229 it answers Yes and reads further rows, at day 210 it answers No and reads further rows); the part's
    //  Next() answers Yes on day 210, running no trigger; the close reads day 210.
    [Test]
    procedure Walk_OpenEdit_ToFirstRow_PreviousNoOnALaterRead_CloseReadsDay210()
    begin
        InitializeCalls('A,B,N', 400, 250, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '250|2500|750|O;U(G/0):0;F(=><)=Y:250;R250;+251..269;R250;-249..230;R250;F(=>)=Y:250;R250;+251..269;R250;-249..230;');
        Observer.Expect('02_A', '250|2500|750|A(V):230;R250;F(=>)=Y:250;R250;+251..269;R250;-249..230;');
        Observer.Expect('03_B', '249..230/-1 229{-229..210;} 228..210/-1 !210{-209..190;} 209 |209|2090|627|');
        Observer.Expect('04_N', 'Yes|210|2100|630|');
        Observer.Expect('05_closed', '|R210;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 250; after the update asked by the host control the part stands on day 250;
    //  Previous() is called 21 times, answers Yes 21 times, and ends on day 229 (at day 229 it answers Yes and reads
    //  further rows); the part's First() answers Yes on day 1, reading rows; Previous() is called once, answers Yes 0
    //  times and No once, and ends on day 1; the part's Next() answers Yes on day 2, running no trigger; the close
    //  reads day 2.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Walk_RunModal_OneWindow_First_CloseReadsDay2()
    begin
        InitializeCalls('A,T229,F,P1,N', 400, 250, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '250|2500|750|O;U(G/0):0;F(=><)=Y:250;R250;+251..269;R250;-249..230;');
        Observer.Expect('02_A', '250|2500|750|A(V):230;R250;F(=>)=Y:250;R250;+251..269;R250;-249..230;');
        Observer.Expect('03_T229', '249..230/-1 229{-229..210;} |229|2290|687|');
        Observer.Expect('04_F', 'Yes|1|10|3|R229;R210;-209..1;N(-1)=0:1;');
        Observer.Expect('05_P1', '!1 |1|10|3|');
        Observer.Expect('06_N', 'Yes|2|20|6|');
        Observer.Expect('07_closed', '|R2;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 250 after reading its rows twice; after the update asked by the host control the
    //  part stands on day 250; Previous() is called 21 times, answers Yes 21 times, and ends on day 229 (at day 229 it
    //  answers Yes and reads further rows); the part's First() answers Yes on day 1, reading rows; Previous() is called
    //  once, answers Yes 0 times and No once, and ends on day 1; the part's Next() answers Yes on day 2, running no
    //  trigger; the close reads day 2.
    [Test]
    procedure Walk_OpenEdit_OneWindow_First_CloseReadsDay2()
    begin
        InitializeCalls('A,T229,F,P1,N', 400, 250, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '250|2500|750|O;U(G/0):0;F(=><)=Y:250;R250;+251..269;R250;-249..230;R250;F(=>)=Y:250;R250;+251..269;R250;-249..230;');
        Observer.Expect('02_A', '250|2500|750|A(V):230;R250;F(=>)=Y:250;R250;+251..269;R250;-249..230;');
        Observer.Expect('03_T229', '249..230/-1 229{-229..210;} |229|2290|687|');
        Observer.Expect('04_F', 'Yes|1|10|3|R229;R210;-209..1;N(-1)=0:1;');
        Observer.Expect('05_P1', '!1 |1|10|3|');
        Observer.Expect('06_N', 'Yes|2|20|6|');
        Observer.Expect('07_closed', '|R2;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 250; after the update asked by the host control the part stands on day 250;
    //  Previous() is called 21 times, answers Yes 21 times, and ends on day 229 (at day 229 it answers Yes and reads
    //  further rows); the part's Last() answers Yes on day 400, reading rows; Previous() is called once, answers Yes
    //  once, and ends on day 399; the close reads day 399.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Walk_RunModal_OneWindow_Last_CloseReadsDay399()
    begin
        InitializeCalls('A,T229,L,P1', 400, 250, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '250|2500|750|O;U(G/0):0;F(=><)=Y:250;R250;+251..269;R250;-249..230;');
        Observer.Expect('02_A', '250|2500|750|A(V):230;R250;F(=>)=Y:250;R250;+251..269;R250;-249..230;');
        Observer.Expect('03_T229', '249..230/-1 229{-229..210;} |229|2290|687|');
        Observer.Expect('04_L', 'Yes|400|4000|1200|R229;R269;+270..400;N(1)=0:400;');
        Observer.Expect('05_P1', '399 |399|3990|1197|');
        Observer.Expect('06_closed', '|R399;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 250 after reading its rows twice; after the update asked by the host control the
    //  part stands on day 250; Previous() is called 21 times, answers Yes 21 times, and ends on day 229 (at day 229 it
    //  answers Yes and reads further rows); the part's Last() answers Yes on day 400, reading rows; Previous() is
    //  called once, answers Yes once, and ends on day 399; the close reads day 399.
    [Test]
    procedure Walk_OpenEdit_OneWindow_Last_CloseReadsDay399()
    begin
        InitializeCalls('A,T229,L,P1', 400, 250, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '250|2500|750|O;U(G/0):0;F(=><)=Y:250;R250;+251..269;R250;-249..230;R250;F(=>)=Y:250;R250;+251..269;R250;-249..230;');
        Observer.Expect('02_A', '250|2500|750|A(V):230;R250;F(=>)=Y:250;R250;+251..269;R250;-249..230;');
        Observer.Expect('03_T229', '249..230/-1 229{-229..210;} |229|2290|687|');
        Observer.Expect('04_L', 'Yes|400|4000|1200|R229;R269;+270..400;N(1)=0:400;');
        Observer.Expect('05_P1', '399 |399|3990|1197|');
        Observer.Expect('06_closed', '|R399;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 250; after the update asked by the host control the part stands on day 250;
    //  Previous() is called 21 times, answers Yes 21 times, and ends on day 229 (at day 229 it answers Yes and reads
    //  further rows); Next() is called 40 times, answers Yes 40 times, and ends on day 269 (at day 269 it answers Yes
    //  and reads further rows); Previous() is called 2 times, answers Yes 2 times, and ends on day 267; the close reads
    //  day 267.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Walk_RunModal_OneWindow_NextOntoLastHeld_CloseReadsDay267()
    begin
        InitializeCalls('A,T229,E269,P2', 400, 250, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '250|2500|750|O;U(G/0):0;F(=><)=Y:250;R250;+251..269;R250;-249..230;');
        Observer.Expect('02_A', '250|2500|750|A(V):230;R250;F(=>)=Y:250;R250;+251..269;R250;-249..230;');
        Observer.Expect('03_T229', '249..230/-1 229{-229..210;} |229|2290|687|');
        Observer.Expect('04_E269', '230..268/1 269{R268;R269;+270..289;} |269|2690|807|');
        Observer.Expect('05_P2', '268 267 |267|2670|801|');
        Observer.Expect('06_closed', '|R267;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 250 after reading its rows twice; after the update asked by the host control the
    //  part stands on day 250; Previous() is called 21 times, answers Yes 21 times, and ends on day 229 (at day 229 it
    //  answers Yes and reads further rows); Next() is called 40 times, answers Yes 40 times, and ends on day 269 (at
    //  day 269 it answers Yes and reads further rows); Previous() is called 2 times, answers Yes 2 times, and ends on
    //  day 267; the close reads day 267.
    [Test]
    procedure Walk_OpenEdit_OneWindow_NextOntoLastHeld_CloseReadsDay267()
    begin
        InitializeCalls('A,T229,E269,P2', 400, 250, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '250|2500|750|O;U(G/0):0;F(=><)=Y:250;R250;+251..269;R250;-249..230;R250;F(=>)=Y:250;R250;+251..269;R250;-249..230;');
        Observer.Expect('02_A', '250|2500|750|A(V):230;R250;F(=>)=Y:250;R250;+251..269;R250;-249..230;');
        Observer.Expect('03_T229', '249..230/-1 229{-229..210;} |229|2290|687|');
        Observer.Expect('04_E269', '230..268/1 269{R268;R269;+270..289;} |269|2690|807|');
        Observer.Expect('05_P2', '268 267 |267|2670|801|');
        Observer.Expect('06_closed', '|R267;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 250; after the update asked by the host control the part stands on day 250;
    //  Previous() is called 21 times, answers Yes 21 times, and ends on day 229 (at day 229 it answers Yes and reads
    //  further rows); Next() is called 40 times, answers Yes 40 times, and ends on day 269 (at day 269 it answers Yes
    //  and reads further rows); the part's Next() answers Yes on day 270, running no trigger; Previous() is called 2
    //  times, answers Yes 2 times, and ends on day 268; the close reads day 268.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Walk_RunModal_OneWindow_NextPastLastHeld_CloseReadsDay268()
    begin
        InitializeCalls('A,T229,E269,N,P2', 400, 250, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '250|2500|750|O;U(G/0):0;F(=><)=Y:250;R250;+251..269;R250;-249..230;');
        Observer.Expect('02_A', '250|2500|750|A(V):230;R250;F(=>)=Y:250;R250;+251..269;R250;-249..230;');
        Observer.Expect('03_T229', '249..230/-1 229{-229..210;} |229|2290|687|');
        Observer.Expect('04_E269', '230..268/1 269{R268;R269;+270..289;} |269|2690|807|');
        Observer.Expect('05_N', 'Yes|270|2700|810|');
        Observer.Expect('06_P2', '269 268 |268|2680|804|');
        Observer.Expect('07_closed', '|R268;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 250 after reading its rows twice; after the update asked by the host control the
    //  part stands on day 250; Previous() is called 21 times, answers Yes 21 times, and ends on day 229 (at day 229 it
    //  answers Yes and reads further rows); Next() is called 40 times, answers Yes 40 times, and ends on day 269 (at
    //  day 269 it answers Yes and reads further rows); the part's Next() answers Yes on day 270, running no trigger;
    //  Previous() is called 2 times, answers Yes 2 times, and ends on day 268; the close reads day 268.
    [Test]
    procedure Walk_OpenEdit_OneWindow_NextPastLastHeld_CloseReadsDay268()
    begin
        InitializeCalls('A,T229,E269,N,P2', 400, 250, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '250|2500|750|O;U(G/0):0;F(=><)=Y:250;R250;+251..269;R250;-249..230;R250;F(=>)=Y:250;R250;+251..269;R250;-249..230;');
        Observer.Expect('02_A', '250|2500|750|A(V):230;R250;F(=>)=Y:250;R250;+251..269;R250;-249..230;');
        Observer.Expect('03_T229', '249..230/-1 229{-229..210;} |229|2290|687|');
        Observer.Expect('04_E269', '230..268/1 269{R268;R269;+270..289;} |269|2690|807|');
        Observer.Expect('05_N', 'Yes|270|2700|810|');
        Observer.Expect('06_P2', '269 268 |268|2680|804|');
        Observer.Expect('07_closed', '|R268;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 250; after the update asked by the host control the part stands on day 250;
    //  Previous() is called 21 times, answers Yes 21 times, and ends on day 229 (at day 229 it answers Yes and reads
    //  further rows); Next() is called 39 times, answers Yes 39 times, and ends on day 268; Previous() is called 2
    //  times, answers Yes 2 times, and ends on day 266; the close reads day 266.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Walk_RunModal_OneWindow_NextBelowLastHeld_CloseReadsDay266()
    begin
        InitializeCalls('A,T229,E268,P2', 400, 250, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '250|2500|750|O;U(G/0):0;F(=><)=Y:250;R250;+251..269;R250;-249..230;');
        Observer.Expect('02_A', '250|2500|750|A(V):230;R250;F(=>)=Y:250;R250;+251..269;R250;-249..230;');
        Observer.Expect('03_T229', '249..230/-1 229{-229..210;} |229|2290|687|');
        Observer.Expect('04_E268', '230..268/1 |268|2680|804|');
        Observer.Expect('05_P2', '267 266 |266|2660|798|');
        Observer.Expect('06_closed', '|R266;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 250 after reading its rows twice; after the update asked by the host control the
    //  part stands on day 250; Previous() is called 21 times, answers Yes 21 times, and ends on day 229 (at day 229 it
    //  answers Yes and reads further rows); Next() is called 39 times, answers Yes 39 times, and ends on day 268;
    //  Previous() is called 2 times, answers Yes 2 times, and ends on day 266; the close reads day 266.
    [Test]
    procedure Walk_OpenEdit_OneWindow_NextBelowLastHeld_CloseReadsDay266()
    begin
        InitializeCalls('A,T229,E268,P2', 400, 250, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '250|2500|750|O;U(G/0):0;F(=><)=Y:250;R250;+251..269;R250;-249..230;R250;F(=>)=Y:250;R250;+251..269;R250;-249..230;');
        Observer.Expect('02_A', '250|2500|750|A(V):230;R250;F(=>)=Y:250;R250;+251..269;R250;-249..230;');
        Observer.Expect('03_T229', '249..230/-1 229{-229..210;} |229|2290|687|');
        Observer.Expect('04_E268', '230..268/1 |268|2680|804|');
        Observer.Expect('05_P2', '267 266 |266|2660|798|');
        Observer.Expect('06_closed', '|R266;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 21; after the update asked by the host control the part stands on day 21;
    //  Previous() is called 21 times, answers Yes 20 times and No once, and ends on day 1; the part's Next() answers
    //  Yes on day 2, running no trigger; the close reads day 2.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Walk_RunModal_NoRowAboveHeld_CloseReadsDay2()
    begin
        InitializeCalls('A,B,N', 200, 21, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '21|210|63|O;U(G/0):0;F(=><)=Y:21;R21;+22..40;R21;-20..1;');
        Observer.Expect('02_A', '21|210|63|A(V):1;R21;F(=>)=Y:21;R21;+22..40;R21;-20..1;');
        Observer.Expect('03_B', '20..1/-1 !1{N(-1)=0:1;} |1|10|3|');
        Observer.Expect('04_N', 'Yes|2|20|6|');
        Observer.Expect('05_closed', '|R2;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 21 after reading its rows twice; after the update asked by the host control the
    //  part stands on day 21; Previous() is called 21 times, answers Yes 20 times and No once, and ends on day 1; the
    //  part's Next() answers Yes on day 2, running no trigger; the close reads day 2.
    [Test]
    procedure Walk_OpenEdit_NoRowAboveHeld_CloseReadsDay2()
    begin
        InitializeCalls('A,B,N', 200, 21, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '21|210|63|O;U(G/0):0;F(=><)=Y:21;R21;+22..40;R21;-20..1;R21;F(=>)=Y:21;R21;+22..40;R21;-20..1;');
        Observer.Expect('02_A', '21|210|63|A(V):1;R21;F(=>)=Y:21;R21;+22..40;R21;-20..1;');
        Observer.Expect('03_B', '20..1/-1 !1{N(-1)=0:1;} |1|10|3|');
        Observer.Expect('04_N', 'Yes|2|20|6|');
        Observer.Expect('05_closed', '|R2;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 41; after the update asked by the host control the part stands on day 41;
    //  Previous() is called 41 times, answers Yes 40 times and No once, and ends on day 1 (at day 20 it answers Yes and
    //  reads further rows); the part's Next() answers Yes on day 2, running no trigger; the close reads day 2.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Walk_RunModal_TwentyRowsAboveHeld_CloseReadsDay2()
    begin
        InitializeCalls('A,B,N', 200, 41, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '41|410|123|O;U(G/0):0;F(=><)=Y:41;R41;+42..60;R41;-40..21;');
        Observer.Expect('02_A', '41|410|123|A(V):21;R41;F(=>)=Y:41;R41;+42..60;R41;-40..21;');
        Observer.Expect('03_B', '40..21/-1 20{-20..1;} 19..1/-1 !1{N(-1)=0:1;} |1|10|3|');
        Observer.Expect('04_N', 'Yes|2|20|6|');
        Observer.Expect('05_closed', '|R2;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 41 after reading its rows twice; after the update asked by the host control the
    //  part stands on day 41; Previous() is called 41 times, answers Yes 40 times and No once, and ends on day 1 (at
    //  day 20 it answers Yes and reads further rows); the part's Next() answers Yes on day 2, running no trigger; the
    //  close reads day 2.
    [Test]
    procedure Walk_OpenEdit_TwentyRowsAboveHeld_CloseReadsDay2()
    begin
        InitializeCalls('A,B,N', 200, 41, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '41|410|123|O;U(G/0):0;F(=><)=Y:41;R41;+42..60;R41;-40..21;R41;F(=>)=Y:41;R41;+42..60;R41;-40..21;');
        Observer.Expect('02_A', '41|410|123|A(V):21;R41;F(=>)=Y:41;R41;+42..60;R41;-40..21;');
        Observer.Expect('03_B', '40..21/-1 20{-20..1;} 19..1/-1 !1{N(-1)=0:1;} |1|10|3|');
        Observer.Expect('04_N', 'Yes|2|20|6|');
        Observer.Expect('05_closed', '|R2;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 42; after the update asked by the host control the part stands on day 42;
    //  Previous() is called 42 times, answers Yes 41 times and No once, and ends on day 1 (at day 21 it answers Yes and
    //  reads further rows, at day 2 it answers No and reads further rows); the part's Next() answers Yes on day 2,
    //  running no trigger; the close reads day 2.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Walk_RunModal_TwentyOneRowsAboveHeld_PreviousNoOnALaterRead_CloseReadsDay2()
    begin
        InitializeCalls('A,B,N', 200, 42, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '42|420|126|O;U(G/0):0;F(=><)=Y:42;R42;+43..61;R42;-41..22;');
        Observer.Expect('02_A', '42|420|126|A(V):22;R42;F(=>)=Y:42;R42;+43..61;R42;-41..22;');
        Observer.Expect('03_B', '41..22/-1 21{-21..2;} 20..2/-1 !2{-1..1;N(-1)=0:1;} 1 |1|10|3|');
        Observer.Expect('04_N', 'Yes|2|20|6|');
        Observer.Expect('05_closed', '|R2;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 42 after reading its rows twice; after the update asked by the host control the
    //  part stands on day 42; Previous() is called 42 times, answers Yes 41 times and No once, and ends on day 1 (at
    //  day 21 it answers Yes and reads further rows, at day 2 it answers No and reads further rows); the part's Next()
    //  answers Yes on day 2, running no trigger; the close reads day 2.
    [Test]
    procedure Walk_OpenEdit_TwentyOneRowsAboveHeld_PreviousNoOnALaterRead_CloseReadsDay2()
    begin
        InitializeCalls('A,B,N', 200, 42, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '42|420|126|O;U(G/0):0;F(=><)=Y:42;R42;+43..61;R42;-41..22;R42;F(=>)=Y:42;R42;+43..61;R42;-41..22;');
        Observer.Expect('02_A', '42|420|126|A(V):22;R42;F(=>)=Y:42;R42;+43..61;R42;-41..22;');
        Observer.Expect('03_B', '41..22/-1 21{-21..2;} 20..2/-1 !2{-1..1;N(-1)=0:1;} 1 |1|10|3|');
        Observer.Expect('04_N', 'Yes|2|20|6|');
        Observer.Expect('05_closed', '|R2;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; after SetValue refilling the part to every second day the part stands on day
    //  101; Previous() is called 42 times, answers Yes 41 times and No once, and ends on day 19 (at day 59 it answers
    //  Yes and reads further rows, at day 21 it answers No and reads further rows); the part's Next() answers Yes on
    //  day 21, running no trigger; the close reads day 21.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Walk_RunModal_Refill2_ToFirstRow_PreviousNoOnALaterRead_CloseReadsDay21()
    begin
        InitializeCalls('R2,B,N', 200, 100, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_R2', '101|1010|303|U(V/2):80;R100;F(=>)=Y:101;R101;+103..103;+105..105;+107..107;+109..109;+111..111;+113..113;+115..115;+117..117;+119..119;+121..121;+123..123;+125..125;+127..127;+129..129;+131..131;+133..133;+135..135;+137..137;+139..139;R101;-99..99;-97..97;-95..95;-93..93;-91..91;-89..89;-87..87;-85..85;-83..83;-81..81;-79..79;-77..77;-75..75;-73..73;-71..71;-69..69;-67..67;-65..65;-63..63;-61..61;');
        Observer.Expect('03_B', '99..61/-2 59{-59..59;-57..57;-55..55;-53..53;-51..51;-49..49;-47..47;-45..45;-43..43;-41..41;-39..39;-37..37;-35..35;-33..33;-31..31;-29..29;-27..27;-25..25;-23..23;-21..21;} 57..21/-2 !21{-19..19;-17..17;-15..15;-13..13;-11..11;-9..9;-7..7;-5..5;-3..3;-1..1;N(-1)=0:1;} 19 |19|190|57|');
        Observer.Expect('04_N', 'Yes|21|210|63|');
        Observer.Expect('05_closed', '|R21;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; after SetValue refilling the part to every second
    //  day the part stands on day 101; Previous() is called 42 times, answers Yes 41 times and No once, and ends on day
    //  19 (at day 59 it answers Yes and reads further rows, at day 21 it answers No and reads further rows); the part's
    //  Next() answers Yes on day 21, running no trigger; the close reads day 21.
    [Test]
    procedure Walk_OpenEdit_Refill2_ToFirstRow_PreviousNoOnALaterRead_CloseReadsDay21()
    begin
        InitializeCalls('R2,B,N', 200, 100, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_R2', '101|1010|303|U(V/2):80;R100;F(=>)=Y:101;R101;+103..103;+105..105;+107..107;+109..109;+111..111;+113..113;+115..115;+117..117;+119..119;+121..121;+123..123;+125..125;+127..127;+129..129;+131..131;+133..133;+135..135;+137..137;+139..139;R101;-99..99;-97..97;-95..95;-93..93;-91..91;-89..89;-87..87;-85..85;-83..83;-81..81;-79..79;-77..77;-75..75;-73..73;-71..71;-69..69;-67..67;-65..65;-63..63;-61..61;');
        Observer.Expect('03_B', '99..61/-2 59{-59..59;-57..57;-55..55;-53..53;-51..51;-49..49;-47..47;-45..45;-43..43;-41..41;-39..39;-37..37;-35..35;-33..33;-31..31;-29..29;-27..27;-25..25;-23..23;-21..21;} 57..21/-2 !21{-19..19;-17..17;-15..15;-13..13;-11..11;-9..9;-7..7;-5..5;-3..3;-1..1;N(-1)=0:1;} 19 |19|190|57|');
        Observer.Expect('04_N', 'Yes|21|210|63|');
        Observer.Expect('05_closed', '|R21;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; after SetValue refilling the part to every second day the part stands on day
    //  101; Previous() is called 21 times, answers Yes 21 times, and ends on day 59 (at day 59 it answers Yes and reads
    //  further rows); the part's First() answers Yes on day 1, reading rows; Previous() is called once, answers Yes 0
    //  times and No once, and ends on day 1; the part's Next() answers Yes on day 3, running no trigger; the close
    //  reads day 3.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Walk_RunModal_Refill2_OneWindow_First_CloseReadsDay3()
    begin
        InitializeCalls('R2,T59,F,P1,N', 200, 100, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_R2', '101|1010|303|U(V/2):80;R100;F(=>)=Y:101;R101;+103..103;+105..105;+107..107;+109..109;+111..111;+113..113;+115..115;+117..117;+119..119;+121..121;+123..123;+125..125;+127..127;+129..129;+131..131;+133..133;+135..135;+137..137;+139..139;R101;-99..99;-97..97;-95..95;-93..93;-91..91;-89..89;-87..87;-85..85;-83..83;-81..81;-79..79;-77..77;-75..75;-73..73;-71..71;-69..69;-67..67;-65..65;-63..63;-61..61;');
        Observer.Expect('03_T59', '99..61/-2 59{-59..59;-57..57;-55..55;-53..53;-51..51;-49..49;-47..47;-45..45;-43..43;-41..41;-39..39;-37..37;-35..35;-33..33;-31..31;-29..29;-27..27;-25..25;-23..23;-21..21;} |59|590|177|');
        Observer.Expect('04_F', 'Yes|1|10|3|R59;R21;-19..19;-17..17;-15..15;-13..13;-11..11;-9..9;-7..7;-5..5;-3..3;-1..1;N(-1)=0:1;');
        Observer.Expect('05_P1', '!1 |1|10|3|');
        Observer.Expect('06_N', 'Yes|3|30|9|');
        Observer.Expect('07_closed', '|R3;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; after SetValue refilling the part to every second
    //  day the part stands on day 101; Previous() is called 21 times, answers Yes 21 times, and ends on day 59 (at day
    //  59 it answers Yes and reads further rows); the part's First() answers Yes on day 1, reading rows; Previous() is
    //  called once, answers Yes 0 times and No once, and ends on day 1; the part's Next() answers Yes on day 3, running
    //  no trigger; the close reads day 3.
    [Test]
    procedure Walk_OpenEdit_Refill2_OneWindow_First_CloseReadsDay3()
    begin
        InitializeCalls('R2,T59,F,P1,N', 200, 100, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_R2', '101|1010|303|U(V/2):80;R100;F(=>)=Y:101;R101;+103..103;+105..105;+107..107;+109..109;+111..111;+113..113;+115..115;+117..117;+119..119;+121..121;+123..123;+125..125;+127..127;+129..129;+131..131;+133..133;+135..135;+137..137;+139..139;R101;-99..99;-97..97;-95..95;-93..93;-91..91;-89..89;-87..87;-85..85;-83..83;-81..81;-79..79;-77..77;-75..75;-73..73;-71..71;-69..69;-67..67;-65..65;-63..63;-61..61;');
        Observer.Expect('03_T59', '99..61/-2 59{-59..59;-57..57;-55..55;-53..53;-51..51;-49..49;-47..47;-45..45;-43..43;-41..41;-39..39;-37..37;-35..35;-33..33;-31..31;-29..29;-27..27;-25..25;-23..23;-21..21;} |59|590|177|');
        Observer.Expect('04_F', 'Yes|1|10|3|R59;R21;-19..19;-17..17;-15..15;-13..13;-11..11;-9..9;-7..7;-5..5;-3..3;-1..1;N(-1)=0:1;');
        Observer.Expect('05_P1', '!1 |1|10|3|');
        Observer.Expect('06_N', 'Yes|3|30|9|');
        Observer.Expect('07_closed', '|R3;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; after SetValue refilling the part to every second day the part stands on day
    //  101; Previous() is called 21 times, answers Yes 21 times, and ends on day 59 (at day 59 it answers Yes and reads
    //  further rows); the part's Last() answers Yes on day 199, reading rows; Previous() is called once, answers Yes
    //  once, and ends on day 197; the close reads day 197.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Walk_RunModal_Refill2_OneWindow_Last_CloseReadsDay197()
    begin
        InitializeCalls('R2,T59,L,P1', 200, 100, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_R2', '101|1010|303|U(V/2):80;R100;F(=>)=Y:101;R101;+103..103;+105..105;+107..107;+109..109;+111..111;+113..113;+115..115;+117..117;+119..119;+121..121;+123..123;+125..125;+127..127;+129..129;+131..131;+133..133;+135..135;+137..137;+139..139;R101;-99..99;-97..97;-95..95;-93..93;-91..91;-89..89;-87..87;-85..85;-83..83;-81..81;-79..79;-77..77;-75..75;-73..73;-71..71;-69..69;-67..67;-65..65;-63..63;-61..61;');
        Observer.Expect('03_T59', '99..61/-2 59{-59..59;-57..57;-55..55;-53..53;-51..51;-49..49;-47..47;-45..45;-43..43;-41..41;-39..39;-37..37;-35..35;-33..33;-31..31;-29..29;-27..27;-25..25;-23..23;-21..21;} |59|590|177|');
        Observer.Expect('04_L', 'Yes|199|1990|597|R59;R139;+141..141;+143..143;+145..145;+147..147;+149..149;+151..151;+153..153;+155..155;+157..157;+159..159;+161..161;+163..163;+165..165;+167..167;+169..169;+171..171;+173..173;+175..175;+177..177;+179..179;+181..181;+183..183;+185..185;+187..187;+189..189;+191..191;+193..193;+195..195;+197..197;+199..199;N(1)=0:199;');
        Observer.Expect('05_P1', '197 |197|1970|591|');
        Observer.Expect('06_closed', '|R197;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; after SetValue refilling the part to every second
    //  day the part stands on day 101; Previous() is called 21 times, answers Yes 21 times, and ends on day 59 (at day
    //  59 it answers Yes and reads further rows); the part's Last() answers Yes on day 199, reading rows; Previous() is
    //  called once, answers Yes once, and ends on day 197; the close reads day 197.
    [Test]
    procedure Walk_OpenEdit_Refill2_OneWindow_Last_CloseReadsDay197()
    begin
        InitializeCalls('R2,T59,L,P1', 200, 100, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_R2', '101|1010|303|U(V/2):80;R100;F(=>)=Y:101;R101;+103..103;+105..105;+107..107;+109..109;+111..111;+113..113;+115..115;+117..117;+119..119;+121..121;+123..123;+125..125;+127..127;+129..129;+131..131;+133..133;+135..135;+137..137;+139..139;R101;-99..99;-97..97;-95..95;-93..93;-91..91;-89..89;-87..87;-85..85;-83..83;-81..81;-79..79;-77..77;-75..75;-73..73;-71..71;-69..69;-67..67;-65..65;-63..63;-61..61;');
        Observer.Expect('03_T59', '99..61/-2 59{-59..59;-57..57;-55..55;-53..53;-51..51;-49..49;-47..47;-45..45;-43..43;-41..41;-39..39;-37..37;-35..35;-33..33;-31..31;-29..29;-27..27;-25..25;-23..23;-21..21;} |59|590|177|');
        Observer.Expect('04_L', 'Yes|199|1990|597|R59;R139;+141..141;+143..143;+145..145;+147..147;+149..149;+151..151;+153..153;+155..155;+157..157;+159..159;+161..161;+163..163;+165..165;+167..167;+169..169;+171..171;+173..173;+175..175;+177..177;+179..179;+181..181;+183..183;+185..185;+187..187;+189..189;+191..191;+193..193;+195..195;+197..197;+199..199;N(1)=0:199;');
        Observer.Expect('05_P1', '197 |197|1970|591|');
        Observer.Expect('06_closed', '|R197;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; after SetValue refilling the part to every second day the part stands on day
    //  101; Previous() is called 21 times, answers Yes 21 times, and ends on day 59 (at day 59 it answers Yes and reads
    //  further rows); Next() is called 40 times, answers Yes 40 times, and ends on day 139 (at day 139 it answers Yes
    //  and reads further rows); the part's Next() answers Yes on day 141, running no trigger; Previous() is called 2
    //  times, answers Yes 2 times, and ends on day 137; the close reads day 137.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Walk_RunModal_Refill2_OneWindow_NextPastLastHeld_CloseReadsDay137()
    begin
        InitializeCalls('R2,T59,E139,N,P2', 200, 100, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_R2', '101|1010|303|U(V/2):80;R100;F(=>)=Y:101;R101;+103..103;+105..105;+107..107;+109..109;+111..111;+113..113;+115..115;+117..117;+119..119;+121..121;+123..123;+125..125;+127..127;+129..129;+131..131;+133..133;+135..135;+137..137;+139..139;R101;-99..99;-97..97;-95..95;-93..93;-91..91;-89..89;-87..87;-85..85;-83..83;-81..81;-79..79;-77..77;-75..75;-73..73;-71..71;-69..69;-67..67;-65..65;-63..63;-61..61;');
        Observer.Expect('03_T59', '99..61/-2 59{-59..59;-57..57;-55..55;-53..53;-51..51;-49..49;-47..47;-45..45;-43..43;-41..41;-39..39;-37..37;-35..35;-33..33;-31..31;-29..29;-27..27;-25..25;-23..23;-21..21;} |59|590|177|');
        Observer.Expect('04_E139', '61..137/2 139{R137;R139;+141..141;+143..143;+145..145;+147..147;+149..149;+151..151;+153..153;+155..155;+157..157;+159..159;+161..161;+163..163;+165..165;+167..167;+169..169;+171..171;+173..173;+175..175;+177..177;+179..179;} |139|1390|417|');
        Observer.Expect('05_N', 'Yes|141|1410|423|');
        Observer.Expect('06_P2', '139 137 |137|1370|411|');
        Observer.Expect('07_closed', '|R137;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; after SetValue refilling the part to every second
    //  day the part stands on day 101; Previous() is called 21 times, answers Yes 21 times, and ends on day 59 (at day
    //  59 it answers Yes and reads further rows); Next() is called 40 times, answers Yes 40 times, and ends on day 139
    //  (at day 139 it answers Yes and reads further rows); the part's Next() answers Yes on day 141, running no
    //  trigger; Previous() is called 2 times, answers Yes 2 times, and ends on day 137; the close reads day 137.
    [Test]
    procedure Walk_OpenEdit_Refill2_OneWindow_NextPastLastHeld_CloseReadsDay137()
    begin
        InitializeCalls('R2,T59,E139,N,P2', 200, 100, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_R2', '101|1010|303|U(V/2):80;R100;F(=>)=Y:101;R101;+103..103;+105..105;+107..107;+109..109;+111..111;+113..113;+115..115;+117..117;+119..119;+121..121;+123..123;+125..125;+127..127;+129..129;+131..131;+133..133;+135..135;+137..137;+139..139;R101;-99..99;-97..97;-95..95;-93..93;-91..91;-89..89;-87..87;-85..85;-83..83;-81..81;-79..79;-77..77;-75..75;-73..73;-71..71;-69..69;-67..67;-65..65;-63..63;-61..61;');
        Observer.Expect('03_T59', '99..61/-2 59{-59..59;-57..57;-55..55;-53..53;-51..51;-49..49;-47..47;-45..45;-43..43;-41..41;-39..39;-37..37;-35..35;-33..33;-31..31;-29..29;-27..27;-25..25;-23..23;-21..21;} |59|590|177|');
        Observer.Expect('04_E139', '61..137/2 139{R137;R139;+141..141;+143..143;+145..145;+147..147;+149..149;+151..151;+153..153;+155..155;+157..157;+159..159;+161..161;+163..163;+165..165;+167..167;+169..169;+171..171;+173..173;+175..175;+177..177;+179..179;} |139|1390|417|');
        Observer.Expect('05_N', 'Yes|141|1410|423|');
        Observer.Expect('06_P2', '139 137 |137|1370|411|');
        Observer.Expect('07_closed', '|R137;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; after the host control the part stands on day 100; the close reads day 100 and
    //  then runs the host's OnQueryClosePage (OK) and OnClosePage.
    [Test]
    [HandlerFunctions('HandlerCloseHost')]
    procedure HostTriggers_RunModal_NoWalk_CloseReadsDay100_ThenHostTriggers()
    begin
        InitializeClose(0, 0);
        CloseHostRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_refill', '100|1000|300|A(V):80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('03_closed', '|R100;HQ(OK);HC;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; after the host control the part stands on day
    //  100; the close reads day 100 and then runs the host's OnQueryClosePage (OK) and OnClosePage.
    [Test]
    procedure HostTriggers_OpenEdit_NoWalk_CloseReadsDay100_ThenHostTriggers()
    begin
        InitializeClose(0, 0);
        CloseHostOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_refill', '100|1000|300|A(V):80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('03_closed', '|R100;HQ(OK);HC;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; after the host control the part stands on day 100; Previous() is called 21
    //  times, answers Yes 21 times, and ends on day 79 (at day 79 it answers Yes and reads further rows); the close
    //  reads day 79 and then runs the host's OnQueryClosePage (OK) and OnClosePage.
    [Test]
    [HandlerFunctions('HandlerCloseHost')]
    procedure HostTriggers_RunModal_OneWindow_CloseReadsDay79_ThenHostTriggers()
    begin
        InitializeClose(0, 79);
        CloseHostRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_refill', '100|1000|300|A(V):80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('03_walk', '99..80/-1 79{-79..60;} |79|790|237|');
        Observer.Expect('04_closed', '|R79;HQ(OK);HC;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; after the host control the part stands on day
    //  100; Previous() is called 21 times, answers Yes 21 times, and ends on day 79 (at day 79 it answers Yes and reads
    //  further rows); the close reads day 79 and then runs the host's OnQueryClosePage (OK) and OnClosePage.
    [Test]
    procedure HostTriggers_OpenEdit_OneWindow_CloseReadsDay79_ThenHostTriggers()
    begin
        InitializeClose(0, 79);
        CloseHostOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_refill', '100|1000|300|A(V):80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('03_walk', '99..80/-1 79{-79..60;} |79|790|237|');
        Observer.Expect('04_closed', '|R79;HQ(OK);HC;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; after the host control the part stands on day 100; Previous() is called 42
    //  times, answers Yes 41 times and No once, and ends on day 59 (at day 79 it answers Yes and reads further rows, at
    //  day 60 it answers No and reads further rows); the close reads day 59 and then runs the host's OnQueryClosePage
    //  (OK) and OnClosePage.
    [Test]
    [HandlerFunctions('HandlerCloseHost')]
    procedure HostTriggers_RunModal_ToFirstRow_PreviousNoOnALaterRead_CloseReadsDay59_ThenHostTriggers()
    begin
        InitializeClose(0, 1);
        CloseHostRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_refill', '100|1000|300|A(V):80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('03_walk', '99..80/-1 79{-79..60;} 78..60/-1 !60{-59..40;} 59 |59|590|177|');
        Observer.Expect('04_closed', '|R59;HQ(OK);HC;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; after the host control the part stands on day
    //  100; Previous() is called 42 times, answers Yes 41 times and No once, and ends on day 59 (at day 79 it answers
    //  Yes and reads further rows, at day 60 it answers No and reads further rows); the close reads day 59 and then
    //  runs the host's OnQueryClosePage (OK) and OnClosePage.
    [Test]
    procedure HostTriggers_OpenEdit_ToFirstRow_PreviousNoOnALaterRead_CloseReadsDay59_ThenHostTriggers()
    begin
        InitializeClose(0, 1);
        CloseHostOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_refill', '100|1000|300|A(V):80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('03_walk', '99..80/-1 79{-79..60;} 78..60/-1 !60{-59..40;} 59 |59|590|177|');
        Observer.Expect('04_closed', '|R59;HQ(OK);HC;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; after the host control the part stands on day 101; Previous() is called 3
    //  times, answers Yes 2 times and No once, and ends on day 1; the close reads no row and then runs the host's
    //  OnQueryClosePage (OK) and OnClosePage.
    [Test]
    [HandlerFunctions('HandlerCloseHost')]
    procedure HostTriggers_RunModal_ShortRefill_ToFirstRow_CloseReadsNoRow_ThenHostTriggers()
    begin
        InitializeClose(50, 1);
        CloseHostRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_refill', '101|1010|303|U(V/50):80;R100;F(=>)=Y:101;R101;+151..151;N(1)=0:151;R101;-51..51;-1..1;N(-1)=0:1;');
        Observer.Expect('03_walk', '51..1/-50 !1 |1|10|3|');
        Observer.Expect('04_closed', '|HQ(OK);HC;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; after the host control the part stands on day
    //  101; Previous() is called 3 times, answers Yes 2 times and No once, and ends on day 1; the close reads no row
    //  and then runs the host's OnQueryClosePage (OK) and OnClosePage.
    [Test]
    procedure HostTriggers_OpenEdit_ShortRefill_ToFirstRow_CloseReadsNoRow_ThenHostTriggers()
    begin
        InitializeClose(50, 1);
        CloseHostOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_refill', '101|1010|303|U(V/50):80;R100;F(=>)=Y:101;R101;+151..151;N(1)=0:151;R101;-51..51;-1..1;N(-1)=0:1;');
        Observer.Expect('03_walk', '51..1/-50 !1 |1|10|3|');
        Observer.Expect('04_closed', '|HQ(OK);HC;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; after the host control the part stands on day 100; the close reads day 100 and
    //  then runs the part's OnClosePage.
    [Test]
    [HandlerFunctions('HandlerClosePart')]
    procedure PartTrigger_RunModal_NoWalk_CloseReadsDay100_ThenPartOnClosePage()
    begin
        InitializeClose(0, 0);
        ClosePartRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_refill', '100|1000|300|A(V):80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('03_closed', '|R100;LC;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; after the host control the part stands on day
    //  100; the close reads day 100 and then runs the part's OnClosePage.
    [Test]
    procedure PartTrigger_OpenEdit_NoWalk_CloseReadsDay100_ThenPartOnClosePage()
    begin
        InitializeClose(0, 0);
        ClosePartOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_refill', '100|1000|300|A(V):80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('03_closed', '|R100;LC;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; after the host control the part stands on day 100; Previous() is called 21
    //  times, answers Yes 21 times, and ends on day 79 (at day 79 it answers Yes and reads further rows); the close
    //  reads day 79 and then runs the part's OnClosePage.
    [Test]
    [HandlerFunctions('HandlerClosePart')]
    procedure PartTrigger_RunModal_OneWindow_CloseReadsDay79_ThenPartOnClosePage()
    begin
        InitializeClose(0, 79);
        ClosePartRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_refill', '100|1000|300|A(V):80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('03_walk', '99..80/-1 79{-79..60;} |79|790|237|');
        Observer.Expect('04_closed', '|R79;LC;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; after the host control the part stands on day
    //  100; Previous() is called 21 times, answers Yes 21 times, and ends on day 79 (at day 79 it answers Yes and reads
    //  further rows); the close reads day 79 and then runs the part's OnClosePage.
    [Test]
    procedure PartTrigger_OpenEdit_OneWindow_CloseReadsDay79_ThenPartOnClosePage()
    begin
        InitializeClose(0, 79);
        ClosePartOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_refill', '100|1000|300|A(V):80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('03_walk', '99..80/-1 79{-79..60;} |79|790|237|');
        Observer.Expect('04_closed', '|R79;LC;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; after the host control the part stands on day 100; Previous() is called 42
    //  times, answers Yes 41 times and No once, and ends on day 59 (at day 79 it answers Yes and reads further rows, at
    //  day 60 it answers No and reads further rows); the close reads day 59 and then runs the part's OnClosePage.
    [Test]
    [HandlerFunctions('HandlerClosePart')]
    procedure PartTrigger_RunModal_ToFirstRow_PreviousNoOnALaterRead_CloseReadsDay59_ThenPartOnClosePage()
    begin
        InitializeClose(0, 1);
        ClosePartRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_refill', '100|1000|300|A(V):80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('03_walk', '99..80/-1 79{-79..60;} 78..60/-1 !60{-59..40;} 59 |59|590|177|');
        Observer.Expect('04_closed', '|R59;LC;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; after the host control the part stands on day
    //  100; Previous() is called 42 times, answers Yes 41 times and No once, and ends on day 59 (at day 79 it answers
    //  Yes and reads further rows, at day 60 it answers No and reads further rows); the close reads day 59 and then
    //  runs the part's OnClosePage.
    [Test]
    procedure PartTrigger_OpenEdit_ToFirstRow_PreviousNoOnALaterRead_CloseReadsDay59_ThenPartOnClosePage()
    begin
        InitializeClose(0, 1);
        ClosePartOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_refill', '100|1000|300|A(V):80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('03_walk', '99..80/-1 79{-79..60;} 78..60/-1 !60{-59..40;} 59 |59|590|177|');
        Observer.Expect('04_closed', '|R59;LC;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; after the host control the part stands on day 101; Previous() is called 3
    //  times, answers Yes 2 times and No once, and ends on day 1; the close reads no row and then runs the part's
    //  OnClosePage.
    [Test]
    [HandlerFunctions('HandlerClosePart')]
    procedure PartTrigger_RunModal_ShortRefill_ToFirstRow_CloseReadsNoRow_ThenPartOnClosePage()
    begin
        InitializeClose(50, 1);
        ClosePartRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_refill', '101|1010|303|U(V/50):80;R100;F(=>)=Y:101;R101;+151..151;N(1)=0:151;R101;-51..51;-1..1;N(-1)=0:1;');
        Observer.Expect('03_walk', '51..1/-50 !1 |1|10|3|');
        Observer.Expect('04_closed', '|LC;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; after the host control the part stands on day
    //  101; Previous() is called 3 times, answers Yes 2 times and No once, and ends on day 1; the close reads no row
    //  and then runs the part's OnClosePage.
    [Test]
    procedure PartTrigger_OpenEdit_ShortRefill_ToFirstRow_CloseReadsNoRow_ThenPartOnClosePage()
    begin
        InitializeClose(50, 1);
        ClosePartOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_refill', '101|1010|303|U(V/50):80;R100;F(=>)=Y:101;R101;+151..151;N(1)=0:151;R101;-51..51;-1..1;N(-1)=0:1;');
        Observer.Expect('03_walk', '51..1/-50 !1 |1|10|3|');
        Observer.Expect('04_closed', '|LC;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HandlerOKNotInvoked(var P: TestPage "XA RFW Host")
    begin
        DriveCalls(P);
        // AL rejects a bare P.OK() (AL0192), so the handler reads a property of it and does not invoke it.
        if P.OK().Visible() then;
        CallStep('okNotInvoked', '');
    end;

    // CLAIM: the part opens on day 100; the part's Next() is called 2 times, answers Yes 2 times, and ends on day 102;
    //  the close reads day 102.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_Long_RunModal_Next2_CloseReadsDay102()
    begin
        InitializeCalls('M2', 200, 100, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_M2', '101 102 |102|1020|306|');
        Observer.Expect('03_closed', '|R102;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; the part's Next() is called 3 times, answers Yes 3 times, and ends on day 103;
    //  the close reads day 103.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_Long_RunModal_Next3_CloseReadsDay103()
    begin
        InitializeCalls('M3', 200, 100, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_M3', '101 102 103 |103|1030|309|');
        Observer.Expect('03_closed', '|R103;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; the part's Next() is called 19 times, answers Yes 19 times, and ends on day
    //  119 (at day 119 it answers Yes and reads further rows); the close reads day 119.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_Long_RunModal_Next19_CloseReadsDay119()
    begin
        InitializeCalls('M19', 200, 100, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_M19', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119{R118;R119;+120..139;} |119|1190|357|');
        Observer.Expect('03_closed', '|R119;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; the part's Next() is called 20 times, answers Yes 20 times, and ends on day
    //  120 (at day 119 it answers Yes and reads further rows); the close reads day 120.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_Long_RunModal_Next20_CloseReadsDay120()
    begin
        InitializeCalls('M20', 200, 100, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_M20', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119{R118;R119;+120..139;} 120 |120|1200|360|');
        Observer.Expect('03_closed', '|R120;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; the part's Next() is called 21 times, answers Yes 21 times, and ends on day
    //  121 (at day 119 it answers Yes and reads further rows); the close reads day 121.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_Long_RunModal_Next21_CloseReadsDay121()
    begin
        InitializeCalls('M21', 200, 100, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_M21', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119{R118;R119;+120..139;} 120 121 |121|1210|363|');
        Observer.Expect('03_closed', '|R121;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; the part's Next() is called 39 times, answers Yes 39 times, and ends on day
    //  139 (at day 119 it answers Yes and reads further rows, at day 139 it answers Yes and reads further rows); the
    //  close reads day 139.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_Long_RunModal_Next39_CloseReadsDay139()
    begin
        InitializeCalls('M39', 200, 100, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_M39', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119{R118;R119;+120..139;} 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139{R138;R139;+140..159;} |139|1390|417|');
        Observer.Expect('03_closed', '|R139;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; the part's Next() answers Yes on day 101, running no trigger; the host's
    //  Next() answers Yes on day 101, reading rows; the part's Next() answers Yes on day 102, running no trigger; the
    //  close reads day 102.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_Long_RunModal_Next_HostNext_Next_CloseReadsDay102()
    begin
        InitializeCalls('N,HN,N', 200, 100, 2, false);
        CallsRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_N', 'Yes|101|1010|303|');
        Observer.Expect('03_HN', 'Yes|101|1010|303|U(G/0):80;R101;F(=>)=Y:101;R101;+102..120;R101;-100..81;');
        Observer.Expect('04_N', 'Yes|102|1020|306|');
        Observer.Expect('05_closed', '|R102;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; the part's Next() is called 2 times, answers Yes
    //  2 times, and ends on day 102; the close reads day 102.
    [Test]
    procedure Close_Long_OpenEdit_Next2_CloseReadsDay102()
    begin
        InitializeCalls('M2', 200, 100, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_M2', '101 102 |102|1020|306|');
        Observer.Expect('03_closed', '|R102;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; the part's Next() is called 3 times, answers Yes
    //  3 times, and ends on day 103; the close reads day 103.
    [Test]
    procedure Close_Long_OpenEdit_Next3_CloseReadsDay103()
    begin
        InitializeCalls('M3', 200, 100, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_M3', '101 102 103 |103|1030|309|');
        Observer.Expect('03_closed', '|R103;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; the part's Next() is called 19 times, answers Yes
    //  19 times, and ends on day 119 (at day 119 it answers Yes and reads further rows); the close reads day 119.
    [Test]
    procedure Close_Long_OpenEdit_Next19_CloseReadsDay119()
    begin
        InitializeCalls('M19', 200, 100, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_M19', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119{R118;R119;+120..139;} |119|1190|357|');
        Observer.Expect('03_closed', '|R119;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; the part's Next() is called 20 times, answers Yes
    //  20 times, and ends on day 120 (at day 119 it answers Yes and reads further rows); the close reads day 120.
    [Test]
    procedure Close_Long_OpenEdit_Next20_CloseReadsDay120()
    begin
        InitializeCalls('M20', 200, 100, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_M20', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119{R118;R119;+120..139;} 120 |120|1200|360|');
        Observer.Expect('03_closed', '|R120;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; the part's Next() is called 21 times, answers Yes
    //  21 times, and ends on day 121 (at day 119 it answers Yes and reads further rows); the close reads day 121.
    [Test]
    procedure Close_Long_OpenEdit_Next21_CloseReadsDay121()
    begin
        InitializeCalls('M21', 200, 100, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_M21', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119{R118;R119;+120..139;} 120 121 |121|1210|363|');
        Observer.Expect('03_closed', '|R121;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; the part's Next() is called 39 times, answers Yes
    //  39 times, and ends on day 139 (at day 119 it answers Yes and reads further rows, at day 139 it answers Yes and
    //  reads further rows); the close reads day 139.
    [Test]
    procedure Close_Long_OpenEdit_Next39_CloseReadsDay139()
    begin
        InitializeCalls('M39', 200, 100, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_M39', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119{R118;R119;+120..139;} 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139{R138;R139;+140..159;} |139|1390|417|');
        Observer.Expect('03_closed', '|R139;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; the part's Next() answers Yes on day 101, running
    //  no trigger; the host's Next() answers Yes on day 101, reading rows; the part's Next() answers Yes on day 102,
    //  running no trigger; the close reads day 102.
    [Test]
    procedure Close_Long_OpenEdit_Next_HostNext_Next_CloseReadsDay102()
    begin
        InitializeCalls('N,HN,N', 200, 100, 2, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_N', 'Yes|101|1010|303|');
        Observer.Expect('03_HN', 'Yes|101|1010|303|U(G/0):80;R101;F(=>)=Y:101;R101;+102..120;R101;-100..81;');
        Observer.Expect('04_N', 'Yes|102|1020|306|');
        Observer.Expect('05_closed', '|R102;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100; Previous() is called 2 times, answers Yes 2 times, and ends on day 98; the
    //  handler reads P.OK().Visible(), does not invoke it and returns, running no trigger; the close reads day 98.
    [Test]
    [HandlerFunctions('HandlerOKNotInvoked')]
    procedure Close_Long_RunModal_Previous2_OKNotInvoked_CloseReadsDay98()
    begin
        InitializeCalls('P2', 200, 100, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_P2', '99 98 |98|980|294|');
        Observer.Expect('03_okNotInvoked', '|');
        Observer.Expect('04_closed', '|R98;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HandlerPageClose(var P: TestPage "XA RFW Host")
    begin
        DriveCalls(P);
        P.Close();
        CallStep('pageClose', '');
    end;

    local procedure CallsOpenEditOKInvoke()
    var
        P: TestPage "XA RFW Host";
    begin
        P.OpenEdit();
        DriveCalls(P);
        P.OK().Invoke();
        CallStep('closed', '');
    end;

    // CLAIM: the part opens on day 100; Previous() is called 2 times, answers Yes 2 times, and ends on day 98; the
    //  part's "Day No.".AssertEquals(98) succeeds, running no trigger; the close reads day 98.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Close_Long_RunModal_Previous2_AssertEquals_CloseReadsDay98()
    begin
        InitializeCalls('P2,Q98', 200, 100, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_P2', '99 98 |98|980|294|');
        Observer.Expect('03_Q98', '|');
        Observer.Expect('04_closed', '|R98;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; Previous() is called 2 times, answers Yes 2
    //  times, and ends on day 98; the part's "Day No.".AssertEquals(98) succeeds, running no trigger; the close reads
    //  day 98.
    [Test]
    procedure Close_Long_OpenEdit_Previous2_AssertEquals_CloseReadsDay98()
    begin
        InitializeCalls('P2,Q98', 200, 100, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_P2', '99 98 |98|980|294|');
        Observer.Expect('03_Q98', '|');
        Observer.Expect('04_closed', '|R98;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandlerPageClose')]
    procedure Close_Long_RunModal_Previous2_PageClose()
    begin
        InitializeCalls('P2', 200, 100, 1, true);
        asserterror CallsRunModal();
        CallStep('error', GetLastErrorText());
        Observer.Finish();
    end;

    // CLAIM: the part opens on day 100 after reading its rows twice; Previous() is called 2 times, answers Yes 2
    //  times, and ends on day 98; after P.OK().Invoke() the close reads day 98.
    [Test]
    procedure Close_Long_OpenEdit_Previous2_OKInvoke_CloseReadsDay98()
    begin
        InitializeCalls('P2', 200, 100, 1, false);
        CallsOpenEditOKInvoke();
        Observer.Expect('01_open', '100|1000|300|O;U(G/0):0;F(=><)=Y:100;R100;+101..119;R100;-99..80;R100;F(=>)=Y:100;R100;+101..119;R100;-99..80;');
        Observer.Expect('02_P2', '99 98 |98|980|294|');
        Observer.Expect('03_closed', '|R98;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 46; after the update asked by the host control the part stands on day 46;
    //  Previous() is called 50 times, answers Yes 45 times and No 5 times, and ends on day 1 (at day 25 it answers Yes
    //  and reads further rows, at day 6 it answers No and reads further rows); the part's Next() answers Yes on day 2,
    //  running no trigger; the close reads day 2.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Walk_RunModal_LaterShortLoad_PreviousNoOnALaterRead_CloseReadsDay2()
    begin
        InitializeCalls('A,P50,N', 200, 46, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '46|460|138|O;U(G/0):0;F(=><)=Y:46;R46;+47..65;R46;-45..26;');
        Observer.Expect('02_A', '46|460|138|A(V):26;R46;F(=>)=Y:46;R46;+47..65;R46;-45..26;');
        Observer.Expect('03_P50', '45 44 43 42 41 40 39 38 37 36 35 34 33 32 31 30 29 28 27 26 25{-25..6;} 24 23 22 21 20 19 18 17 16 15 14 13 12 11 10 9 8 7 6 !6{-5..1;N(-1)=0:1;} 5 4 3 2 1 !1 !1 !1 !1 |1|10|3|');
        Observer.Expect('04_N', 'Yes|2|20|6|');
        Observer.Expect('05_closed', '|R2;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 66; after the update asked by the host control the part stands on day 66;
    //  Previous() is called 70 times, answers Yes 65 times and No 5 times, and ends on day 1 (at day 45 it answers Yes
    //  and reads further rows, at day 26 it answers No and reads further rows, at day 6 it answers No and reads further
    //  rows); the part's Next() answers Yes on day 2, running no trigger; the close reads day 2.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Walk_RunModal_ThirdShortLoad_PreviousNoOnALaterRead_CloseReadsDay2()
    begin
        InitializeCalls('A,P70,N', 200, 66, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '66|660|198|O;U(G/0):0;F(=><)=Y:66;R66;+67..85;R66;-65..46;');
        Observer.Expect('02_A', '66|660|198|A(V):46;R66;F(=>)=Y:66;R66;+67..85;R66;-65..46;');
        Observer.Expect('03_P70', '65 64 63 62 61 60 59 58 57 56 55 54 53 52 51 50 49 48 47 46 45{-45..26;} 44 43 42 41 40 39 38 37 36 35 34 33 32 31 30 29 28 27 26 !26{-25..6;} 25 24 23 22 21 20 19 18 17 16 15 14 13 12 11 10 9 8 7 6 !6{-5..1;N(-1)=0:1;} 5 4 3 2 1 !1 !1 !1 |1|10|3|');
        Observer.Expect('04_N', 'Yes|2|20|6|');
        Observer.Expect('05_closed', '|R2;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 61; after the update asked by the host control the part stands on day 61;
    //  Previous() is called 63 times, answers Yes 60 times and No 3 times, and ends on day 1 (at day 40 it answers Yes
    //  and reads further rows, at day 21 it answers No and reads further rows); the part's Next() answers Yes on day 2,
    //  running no trigger; the close reads day 2.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure Walk_RunModal_LaterExactLoad_PreviousNoOnALaterRead_CloseReadsDay2()
    begin
        InitializeCalls('A,P63,N', 200, 61, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '61|610|183|O;U(G/0):0;F(=><)=Y:61;R61;+62..80;R61;-60..41;');
        Observer.Expect('02_A', '61|610|183|A(V):41;R61;F(=>)=Y:61;R61;+62..80;R61;-60..41;');
        Observer.Expect('03_P63', '60 59 58 57 56 55 54 53 52 51 50 49 48 47 46 45 44 43 42 41 40{-40..21;} 39 38 37 36 35 34 33 32 31 30 29 28 27 26 25 24 23 22 21 !21{-20..1;} 20 19 18 17 16 15 14 13 12 11 10 9 8 7 6 5 4 3 2 1 !1{N(-1)=0:1;} !1 |1|10|3|');
        Observer.Expect('04_N', 'Yes|2|20|6|');
        Observer.Expect('05_closed', '|R2;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 1; after SetValue refilling the part to 21 rows the part stands on day 1;
    //  Previous() is called once, answers Yes 0 times and No once, and ends on day 1; the part's Next() answers Yes on
    //  day 11, running no trigger; the close reads day 11.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure ShortRefill_RunModal_21Rows_FromFirstRow_CloseReadsDay11()
    begin
        InitializeCalls('R10,B,N', 201, 1, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '1|10|3|O;U(G/0):0;F(=><)=Y:1;R1;+2..20;R1;N(-1)=0:1;');
        Observer.Expect('02_R10', '1|10|3|U(V/10):1;F(=>)=Y:1;R1;+11..11;+21..21;+31..31;+41..41;+51..51;+61..61;+71..71;+81..81;+91..91;+101..101;+111..111;+121..121;+131..131;+141..141;+151..151;+161..161;+171..171;+181..181;+191..191;R1;N(-1)=0:1;');
        Observer.Expect('03_B', '!1 |1|10|3|');
        Observer.Expect('04_N', 'Yes|11|110|33|');
        Observer.Expect('05_closed', '|R11;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 1; after SetValue refilling the part to 40 rows the part stands on day 1;
    //  Previous() is called once, answers Yes 0 times and No once, and ends on day 1; the part's Next() answers Yes on
    //  day 6, running no trigger; the close reads day 6.
    [Test]
    [HandlerFunctions('HandlerCalls')]
    procedure ShortRefill_RunModal_40Rows_FromFirstRow_CloseReadsDay6()
    begin
        InitializeCalls('R5,B,N', 200, 1, 1, true);
        CallsRunModal();
        Observer.Expect('01_open', '1|10|3|O;U(G/0):0;F(=><)=Y:1;R1;+2..20;R1;N(-1)=0:1;');
        Observer.Expect('02_R5', '1|10|3|U(V/5):1;F(=>)=Y:1;R1;+6..6;+11..11;+16..16;+21..21;+26..26;+31..31;+36..36;+41..41;+46..46;+51..51;+56..56;+61..61;+66..66;+71..71;+76..76;+81..81;+86..86;+91..91;+96..96;R1;N(-1)=0:1;');
        Observer.Expect('03_B', '!1 |1|10|3|');
        Observer.Expect('04_N', 'Yes|6|60|18|');
        Observer.Expect('05_closed', '|R6;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 46 after reading its rows twice; after the update asked by the host control the
    //  part stands on day 46; Previous() is called 50 times, answers Yes 45 times and No 5 times, and ends on day 1 (at
    //  day 25 it answers Yes and reads further rows, at day 6 it answers No and reads further rows); the part's Next()
    //  answers Yes on day 2, running no trigger; the close reads day 2.
    [Test]
    procedure Walk_OpenEdit_LaterShortLoad_PreviousNoOnALaterRead_CloseReadsDay2()
    begin
        InitializeCalls('A,P50,N', 200, 46, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '46|460|138|O;U(G/0):0;F(=><)=Y:46;R46;+47..65;R46;-45..26;R46;F(=>)=Y:46;R46;+47..65;R46;-45..26;');
        Observer.Expect('02_A', '46|460|138|A(V):26;R46;F(=>)=Y:46;R46;+47..65;R46;-45..26;');
        Observer.Expect('03_P50', '45 44 43 42 41 40 39 38 37 36 35 34 33 32 31 30 29 28 27 26 25{-25..6;} 24 23 22 21 20 19 18 17 16 15 14 13 12 11 10 9 8 7 6 !6{-5..1;N(-1)=0:1;} 5 4 3 2 1 !1 !1 !1 !1 |1|10|3|');
        Observer.Expect('04_N', 'Yes|2|20|6|');
        Observer.Expect('05_closed', '|R2;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 66 after reading its rows twice; after the update asked by the host control the
    //  part stands on day 66; Previous() is called 70 times, answers Yes 65 times and No 5 times, and ends on day 1 (at
    //  day 45 it answers Yes and reads further rows, at day 26 it answers No and reads further rows, at day 6 it
    //  answers No and reads further rows); the part's Next() answers Yes on day 2, running no trigger; the close reads
    //  day 2.
    [Test]
    procedure Walk_OpenEdit_ThirdShortLoad_PreviousNoOnALaterRead_CloseReadsDay2()
    begin
        InitializeCalls('A,P70,N', 200, 66, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '66|660|198|O;U(G/0):0;F(=><)=Y:66;R66;+67..85;R66;-65..46;R66;F(=>)=Y:66;R66;+67..85;R66;-65..46;');
        Observer.Expect('02_A', '66|660|198|A(V):46;R66;F(=>)=Y:66;R66;+67..85;R66;-65..46;');
        Observer.Expect('03_P70', '65 64 63 62 61 60 59 58 57 56 55 54 53 52 51 50 49 48 47 46 45{-45..26;} 44 43 42 41 40 39 38 37 36 35 34 33 32 31 30 29 28 27 26 !26{-25..6;} 25 24 23 22 21 20 19 18 17 16 15 14 13 12 11 10 9 8 7 6 !6{-5..1;N(-1)=0:1;} 5 4 3 2 1 !1 !1 !1 |1|10|3|');
        Observer.Expect('04_N', 'Yes|2|20|6|');
        Observer.Expect('05_closed', '|R2;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 61 after reading its rows twice; after the update asked by the host control the
    //  part stands on day 61; Previous() is called 63 times, answers Yes 60 times and No 3 times, and ends on day 1 (at
    //  day 40 it answers Yes and reads further rows, at day 21 it answers No and reads further rows); the part's Next()
    //  answers Yes on day 2, running no trigger; the close reads day 2.
    [Test]
    procedure Walk_OpenEdit_LaterExactLoad_PreviousNoOnALaterRead_CloseReadsDay2()
    begin
        InitializeCalls('A,P63,N', 200, 61, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '61|610|183|O;U(G/0):0;F(=><)=Y:61;R61;+62..80;R61;-60..41;R61;F(=>)=Y:61;R61;+62..80;R61;-60..41;');
        Observer.Expect('02_A', '61|610|183|A(V):41;R61;F(=>)=Y:61;R61;+62..80;R61;-60..41;');
        Observer.Expect('03_P63', '60 59 58 57 56 55 54 53 52 51 50 49 48 47 46 45 44 43 42 41 40{-40..21;} 39 38 37 36 35 34 33 32 31 30 29 28 27 26 25 24 23 22 21 !21{-20..1;} 20 19 18 17 16 15 14 13 12 11 10 9 8 7 6 5 4 3 2 1 !1{N(-1)=0:1;} !1 |1|10|3|');
        Observer.Expect('04_N', 'Yes|2|20|6|');
        Observer.Expect('05_closed', '|R2;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 1 after reading its rows twice; after SetValue refilling the part to 21 rows the
    //  part stands on day 1; Previous() is called once, answers Yes 0 times and No once, and ends on day 1; the part's
    //  Next() answers Yes on day 11, running no trigger; the close reads day 11.
    [Test]
    procedure ShortRefill_OpenEdit_21Rows_FromFirstRow_CloseReadsDay11()
    begin
        InitializeCalls('R10,B,N', 201, 1, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '1|10|3|O;U(G/0):0;F(=><)=Y:1;R1;+2..20;R1;N(-1)=0:1;F(=>)=Y:1;R1;+2..20;R1;N(-1)=0:1;');
        Observer.Expect('02_R10', '1|10|3|U(V/10):1;F(=>)=Y:1;R1;+11..11;+21..21;+31..31;+41..41;+51..51;+61..61;+71..71;+81..81;+91..91;+101..101;+111..111;+121..121;+131..131;+141..141;+151..151;+161..161;+171..171;+181..181;+191..191;R1;N(-1)=0:1;');
        Observer.Expect('03_B', '!1 |1|10|3|');
        Observer.Expect('04_N', 'Yes|11|110|33|');
        Observer.Expect('05_closed', '|R11;');
        Observer.Verify();
    end;

    // CLAIM: the part opens on day 1 after reading its rows twice; after SetValue refilling the part to 40 rows the
    //  part stands on day 1; Previous() is called once, answers Yes 0 times and No once, and ends on day 1; the part's
    //  Next() answers Yes on day 6, running no trigger; the close reads day 6.
    [Test]
    procedure ShortRefill_OpenEdit_40Rows_FromFirstRow_CloseReadsDay6()
    begin
        InitializeCalls('R5,B,N', 200, 1, 1, false);
        CallsOpenEdit();
        Observer.Expect('01_open', '1|10|3|O;U(G/0):0;F(=><)=Y:1;R1;+2..20;R1;N(-1)=0:1;F(=>)=Y:1;R1;+2..20;R1;N(-1)=0:1;');
        Observer.Expect('02_R5', '1|10|3|U(V/5):1;F(=>)=Y:1;R1;+6..6;+11..11;+16..16;+21..21;+26..26;+31..31;+36..36;+41..41;+46..46;+51..51;+56..56;+61..61;+66..66;+71..71;+76..76;+81..81;+86..86;+91..91;+96..96;R1;N(-1)=0:1;');
        Observer.Expect('03_B', '!1 |1|10|3|');
        Observer.Expect('04_N', 'Yes|6|60|18|');
        Observer.Expect('05_closed', '|R6;');
        Observer.Verify();
    end;
}
