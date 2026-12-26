// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
//
// More shapes of a host action that changes the filters of a part's Rec after the test filtered the part (al-runner 11805).
// Fact (asserted cells, the same values on BC 27.5, 28.5 and 29.0). The action of a Card without a source table changes
// Rec of a ListPart and calls no CurrPage.Update. Filter.GetFilter of the part still answers the test's filter, and the
// next host action reads it back on Rec:
//   - after SetView, SetRecFilter, CopyFilters or SetFilter (temporary part);
//   - on a stored part after Copy, a cleared SetRange, and Reset under a range or a two-field filter;
//   - through OpenView after Reset, SetRange or Copy (temporary part);
//   - with a filter on an Option, Boolean, Date, DateTime, Time, Duration, DateFormula, Guid, Decimal, BigInteger or Text field (temporary part) or a FlowField (stored part);
//   - when the action comes from a page extension;
//   - on a host with two or three parts, for the part the test filtered, whether it is the first or the last, and for two
//     filtered parts changed by one action;
//   - beside a CardPart.
// The walk is the same before and after, also when Next, Last or a value read is the first test call, except when the
// action deletes a row: that row is then gone from the walk. When the action
// leaves no row that the filter matches (temporary and stored), First answers No and GetFilter still answers the filter.
// On a temporary part, wherever the action leaves Rec (before, after or inside the test's filter, or blank), and on a
// stored part after Reset, FindLast or Copy, the part stays on the row the test was on: Next, Previous and a value read
// step from that row. When the action deletes the row the test was on (second
// or third), they step from the row before it.
// The same holds across two actions, the first moving Rec (Get, FindLast or Reset) before the second resets it: the part
// stays on the row the test was on. With the test on the line past the last row, it stays on that line (Previous reads
// the last row, Next answers No, the value is blank) after Get, FindLast or SetRecFilter. A field assigned, or Rec.Init,
// without Modify after Reset is not seen: the value read answers the stored value.
// A walk can list a line past the last row: 'SADDLE|SADDLE|' is the SADDLE row and that line.
// Not measured: an unfiltered part beside the filtered one (only its Rec, and only in
// the ChangeLast cells), a filtered part the action does not
// change, a part over a table with a SubPageLink, a host with a source table, a CardPart as the changed part, a second
// change, a part's CurrPage.Update, OpenView without a temporary part, and the full cross of these groups.
// Every cell: filter, walk, the action, what the page code saw, the first test call, walk, TestPage Filter.GetFilter, then a
// host action that reads Rec of the changed parts and of the first part.

codeunit 69863 "LT FSR2 Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Ctl: Codeunit "LT FSR2 Ctl";

    local procedure Initialize(Op: Text)
    var
        Row: Record "LT FSR2 Row";
        UseRow: Record "LT FSR2 Use";
    begin
        Observer.Discard();
        Row.DeleteAll();
        UseRow.DeleteAll();
        UseRow."Entry No." := 1;
        UseRow."Component No." := 'SADDLE';
        UseRow.Insert();
        Ctl.Setup(Op);
        Ctl.Fill(Row);
    end;

    [TryFunction]
    local procedure TryWalk_Host_Lines(var P: TestPage "LT FSR2 Host"; var Walk: Text)
    var
        Steps: Integer;
    begin
        if not P.Lines.First() then begin
            Walk := 'no first';
            exit;
        end;
        repeat
            Walk += P.Lines.ComponentNo.Value + '|';
            Steps += 1;
        until (Steps = 8) or (not P.Lines.Next());
    end;

    local procedure Look_Host_Lines(var P: TestPage "LT FSR2 Host"; Name: Text)
    var
        Walk: Text;
    begin
        if TryWalk_Host_Lines(P, Walk) then
            Observer.Observe(Name, Walk)
        else begin
            Observer.Observe(Name, Walk);
            Observer.ObserveError(Name);
        end;
    end;

    [TryFunction]
    local procedure TryShown_Host_Lines(var P: TestPage "LT FSR2 Host"; var Shown: Text)
    begin
        Shown := P.Lines.Filter.GetFilter("Component No.") + ';' + P.Lines.Filter.GetFilter(Qty) + ';' + P.Lines.Filter.GetFilter(Kind) + ';' +
          P.Lines.Filter.GetFilter(Flag) + ';' + P.Lines.Filter.GetFilter(Day) + ';' + P.Lines.Filter.GetFilter(Amount) + ';' +
          P.Lines.Filter.GetFilter(Name) + ';' + P.Lines.Filter.GetFilter(Uses);
    end;

    [TryFunction]
    local procedure TryMove_Host_Lines(var P: TestPage "LT FSR2 Host"; Move: Text; var Answer: Text)
    begin
        case Move of
            'next':
                Answer := Format(P.Lines.Next(), 0, 9) + ' ';
            'last':
                Answer := Format(P.Lines.Last(), 0, 9) + ' ';
            'previous':
                Answer := Format(P.Lines.Previous(), 0, 9) + ' ';
            'qty':
                Answer := P.Lines.Qty.Value + ' ';
        end;
        Answer += P.Lines.ComponentNo.Value;
    end;

    [TryFunction]
    local procedure TryWalk_MixedHost_Lines(var P: TestPage "LT FSR2 Mixed Host"; var Walk: Text)
    var
        Steps: Integer;
    begin
        if not P.Lines.First() then begin
            Walk := 'no first';
            exit;
        end;
        repeat
            Walk += P.Lines.ComponentNo.Value + '|';
            Steps += 1;
        until (Steps = 8) or (not P.Lines.Next());
    end;

    local procedure Look_MixedHost_Lines(var P: TestPage "LT FSR2 Mixed Host"; Name: Text)
    var
        Walk: Text;
    begin
        if TryWalk_MixedHost_Lines(P, Walk) then
            Observer.Observe(Name, Walk)
        else begin
            Observer.Observe(Name, Walk);
            Observer.ObserveError(Name);
        end;
    end;

    [TryFunction]
    local procedure TryShown_MixedHost_Lines(var P: TestPage "LT FSR2 Mixed Host"; var Shown: Text)
    begin
        Shown := P.Lines.Filter.GetFilter("Component No.") + ';' + P.Lines.Filter.GetFilter(Qty) + ';' + P.Lines.Filter.GetFilter(Kind) + ';' +
          P.Lines.Filter.GetFilter(Flag) + ';' + P.Lines.Filter.GetFilter(Day) + ';' + P.Lines.Filter.GetFilter(Amount) + ';' +
          P.Lines.Filter.GetFilter(Name) + ';' + P.Lines.Filter.GetFilter(Uses);
    end;

    [TryFunction]
    local procedure TryMove_MixedHost_Lines(var P: TestPage "LT FSR2 Mixed Host"; Move: Text; var Answer: Text)
    begin
        case Move of
            'next':
                Answer := Format(P.Lines.Next(), 0, 9) + ' ';
            'last':
                Answer := Format(P.Lines.Last(), 0, 9) + ' ';
            'previous':
                Answer := Format(P.Lines.Previous(), 0, 9) + ' ';
            'qty':
                Answer := P.Lines.Qty.Value + ' ';
        end;
        Answer += P.Lines.ComponentNo.Value;
    end;

    [TryFunction]
    local procedure TryWalk_TempHost_Lines(var P: TestPage "LT FSR2 Temp Host"; var Walk: Text)
    var
        Steps: Integer;
    begin
        if not P.Lines.First() then begin
            Walk := 'no first';
            exit;
        end;
        repeat
            Walk += P.Lines.ComponentNo.Value + '|';
            Steps += 1;
        until (Steps = 8) or (not P.Lines.Next());
    end;

    local procedure Look_TempHost_Lines(var P: TestPage "LT FSR2 Temp Host"; Name: Text)
    var
        Walk: Text;
    begin
        if TryWalk_TempHost_Lines(P, Walk) then
            Observer.Observe(Name, Walk)
        else begin
            Observer.Observe(Name, Walk);
            Observer.ObserveError(Name);
        end;
    end;

    [TryFunction]
    local procedure TryShown_TempHost_Lines(var P: TestPage "LT FSR2 Temp Host"; var Shown: Text)
    begin
        Shown := P.Lines.Filter.GetFilter("Component No.") + ';' + P.Lines.Filter.GetFilter(Qty) + ';' + P.Lines.Filter.GetFilter(Kind) + ';' +
          P.Lines.Filter.GetFilter(Flag) + ';' + P.Lines.Filter.GetFilter(Day) + ';' + P.Lines.Filter.GetFilter(Amount) + ';' +
          P.Lines.Filter.GetFilter(Name) + ';' + P.Lines.Filter.GetFilter(Uses);
    end;

    [TryFunction]
    local procedure TryMove_TempHost_Lines(var P: TestPage "LT FSR2 Temp Host"; Move: Text; var Answer: Text)
    begin
        case Move of
            'next':
                Answer := Format(P.Lines.Next(), 0, 9) + ' ';
            'last':
                Answer := Format(P.Lines.Last(), 0, 9) + ' ';
            'previous':
                Answer := Format(P.Lines.Previous(), 0, 9) + ' ';
            'qty':
                Answer := P.Lines.Qty.Value + ' ';
        end;
        Answer += P.Lines.ComponentNo.Value;
    end;

    [TryFunction]
    local procedure TryWalk_ThreeHost_Lines(var P: TestPage "LT FSR2 Three Host"; var Walk: Text)
    var
        Steps: Integer;
    begin
        if not P.Lines.First() then begin
            Walk := 'no first';
            exit;
        end;
        repeat
            Walk += P.Lines.ComponentNo.Value + '|';
            Steps += 1;
        until (Steps = 8) or (not P.Lines.Next());
    end;

    local procedure Look_ThreeHost_Lines(var P: TestPage "LT FSR2 Three Host"; Name: Text)
    var
        Walk: Text;
    begin
        if TryWalk_ThreeHost_Lines(P, Walk) then
            Observer.Observe(Name, Walk)
        else begin
            Observer.Observe(Name, Walk);
            Observer.ObserveError(Name);
        end;
    end;

    [TryFunction]
    local procedure TryShown_ThreeHost_Lines(var P: TestPage "LT FSR2 Three Host"; var Shown: Text)
    begin
        Shown := P.Lines.Filter.GetFilter("Component No.") + ';' + P.Lines.Filter.GetFilter(Qty) + ';' + P.Lines.Filter.GetFilter(Kind) + ';' +
          P.Lines.Filter.GetFilter(Flag) + ';' + P.Lines.Filter.GetFilter(Day) + ';' + P.Lines.Filter.GetFilter(Amount) + ';' +
          P.Lines.Filter.GetFilter(Name) + ';' + P.Lines.Filter.GetFilter(Uses);
    end;

    [TryFunction]
    local procedure TryMove_ThreeHost_Lines(var P: TestPage "LT FSR2 Three Host"; Move: Text; var Answer: Text)
    begin
        case Move of
            'next':
                Answer := Format(P.Lines.Next(), 0, 9) + ' ';
            'last':
                Answer := Format(P.Lines.Last(), 0, 9) + ' ';
            'previous':
                Answer := Format(P.Lines.Previous(), 0, 9) + ' ';
            'qty':
                Answer := P.Lines.Qty.Value + ' ';
        end;
        Answer += P.Lines.ComponentNo.Value;
    end;

    [TryFunction]
    local procedure TryWalk_ThreeHost_Third(var P: TestPage "LT FSR2 Three Host"; var Walk: Text)
    var
        Steps: Integer;
    begin
        if not P.Third.First() then begin
            Walk := 'no first';
            exit;
        end;
        repeat
            Walk += P.Third.ComponentNo.Value + '|';
            Steps += 1;
        until (Steps = 8) or (not P.Third.Next());
    end;

    local procedure Look_ThreeHost_Third(var P: TestPage "LT FSR2 Three Host"; Name: Text)
    var
        Walk: Text;
    begin
        if TryWalk_ThreeHost_Third(P, Walk) then
            Observer.Observe(Name, Walk)
        else begin
            Observer.Observe(Name, Walk);
            Observer.ObserveError(Name);
        end;
    end;

    [TryFunction]
    local procedure TryShown_ThreeHost_Third(var P: TestPage "LT FSR2 Three Host"; var Shown: Text)
    begin
        Shown := P.Third.Filter.GetFilter("Component No.") + ';' + P.Third.Filter.GetFilter(Qty) + ';' + P.Third.Filter.GetFilter(Kind) + ';' +
          P.Third.Filter.GetFilter(Flag) + ';' + P.Third.Filter.GetFilter(Day) + ';' + P.Third.Filter.GetFilter(Amount) + ';' +
          P.Third.Filter.GetFilter(Name) + ';' + P.Third.Filter.GetFilter(Uses);
    end;

    [TryFunction]
    local procedure TryMove_ThreeHost_Third(var P: TestPage "LT FSR2 Three Host"; Move: Text; var Answer: Text)
    begin
        case Move of
            'next':
                Answer := Format(P.Third.Next(), 0, 9) + ' ';
            'last':
                Answer := Format(P.Third.Last(), 0, 9) + ' ';
            'previous':
                Answer := Format(P.Third.Previous(), 0, 9) + ' ';
            'qty':
                Answer := P.Third.Qty.Value + ' ';
        end;
        Answer += P.Third.ComponentNo.Value;
    end;

    [TryFunction]
    local procedure TryWalk_TwoHost_Lines(var P: TestPage "LT FSR2 Two Host"; var Walk: Text)
    var
        Steps: Integer;
    begin
        if not P.Lines.First() then begin
            Walk := 'no first';
            exit;
        end;
        repeat
            Walk += P.Lines.ComponentNo.Value + '|';
            Steps += 1;
        until (Steps = 8) or (not P.Lines.Next());
    end;

    local procedure Look_TwoHost_Lines(var P: TestPage "LT FSR2 Two Host"; Name: Text)
    var
        Walk: Text;
    begin
        if TryWalk_TwoHost_Lines(P, Walk) then
            Observer.Observe(Name, Walk)
        else begin
            Observer.Observe(Name, Walk);
            Observer.ObserveError(Name);
        end;
    end;

    [TryFunction]
    local procedure TryShown_TwoHost_Lines(var P: TestPage "LT FSR2 Two Host"; var Shown: Text)
    begin
        Shown := P.Lines.Filter.GetFilter("Component No.") + ';' + P.Lines.Filter.GetFilter(Qty) + ';' + P.Lines.Filter.GetFilter(Kind) + ';' +
          P.Lines.Filter.GetFilter(Flag) + ';' + P.Lines.Filter.GetFilter(Day) + ';' + P.Lines.Filter.GetFilter(Amount) + ';' +
          P.Lines.Filter.GetFilter(Name) + ';' + P.Lines.Filter.GetFilter(Uses);
    end;

    [TryFunction]
    local procedure TryMove_TwoHost_Lines(var P: TestPage "LT FSR2 Two Host"; Move: Text; var Answer: Text)
    begin
        case Move of
            'next':
                Answer := Format(P.Lines.Next(), 0, 9) + ' ';
            'last':
                Answer := Format(P.Lines.Last(), 0, 9) + ' ';
            'previous':
                Answer := Format(P.Lines.Previous(), 0, 9) + ' ';
            'qty':
                Answer := P.Lines.Qty.Value + ' ';
        end;
        Answer += P.Lines.ComponentNo.Value;
    end;

    [TryFunction]
    local procedure TryWalk_TwoHost_Other(var P: TestPage "LT FSR2 Two Host"; var Walk: Text)
    var
        Steps: Integer;
    begin
        if not P.Other.First() then begin
            Walk := 'no first';
            exit;
        end;
        repeat
            Walk += P.Other.ComponentNo.Value + '|';
            Steps += 1;
        until (Steps = 8) or (not P.Other.Next());
    end;

    local procedure Look_TwoHost_Other(var P: TestPage "LT FSR2 Two Host"; Name: Text)
    var
        Walk: Text;
    begin
        if TryWalk_TwoHost_Other(P, Walk) then
            Observer.Observe(Name, Walk)
        else begin
            Observer.Observe(Name, Walk);
            Observer.ObserveError(Name);
        end;
    end;

    [TryFunction]
    local procedure TryShown_TwoHost_Other(var P: TestPage "LT FSR2 Two Host"; var Shown: Text)
    begin
        Shown := P.Other.Filter.GetFilter("Component No.") + ';' + P.Other.Filter.GetFilter(Qty) + ';' + P.Other.Filter.GetFilter(Kind) + ';' +
          P.Other.Filter.GetFilter(Flag) + ';' + P.Other.Filter.GetFilter(Day) + ';' + P.Other.Filter.GetFilter(Amount) + ';' +
          P.Other.Filter.GetFilter(Name) + ';' + P.Other.Filter.GetFilter(Uses);
    end;

    [TryFunction]
    local procedure TryMove_TwoHost_Other(var P: TestPage "LT FSR2 Two Host"; Move: Text; var Answer: Text)
    begin
        case Move of
            'next':
                Answer := Format(P.Other.Next(), 0, 9) + ' ';
            'last':
                Answer := Format(P.Other.Last(), 0, 9) + ' ';
            'previous':
                Answer := Format(P.Other.Previous(), 0, 9) + ' ';
            'qty':
                Answer := P.Other.Qty.Value + ' ';
        end;
        Answer += P.Other.ComponentNo.Value;
    end;

    [TryFunction]
    local procedure TryAct_Host_HostChange(var P: TestPage "LT FSR2 Host")
    begin
        P.HostChange.Invoke();
    end;

    [TryFunction]
    local procedure TryAct_Host_HostPeek(var P: TestPage "LT FSR2 Host")
    begin
        P.HostPeek.Invoke();
    end;

    [TryFunction]
    local procedure TryAct_MixedHost_HostChange(var P: TestPage "LT FSR2 Mixed Host")
    begin
        P.HostChange.Invoke();
    end;

    [TryFunction]
    local procedure TryAct_MixedHost_HostPeek(var P: TestPage "LT FSR2 Mixed Host")
    begin
        P.HostPeek.Invoke();
    end;

    [TryFunction]
    local procedure TryAct_TempHost_ExtChange(var P: TestPage "LT FSR2 Temp Host")
    begin
        P.ExtChange.Invoke();
    end;

    [TryFunction]
    local procedure TryAct_TempHost_HostChange(var P: TestPage "LT FSR2 Temp Host")
    begin
        P.HostChange.Invoke();
    end;

    [TryFunction]
    local procedure TryAct_TempHost_HostPeek(var P: TestPage "LT FSR2 Temp Host")
    begin
        P.HostPeek.Invoke();
    end;

    [TryFunction]
    local procedure TryAct_ThreeHost_ChangeThird(var P: TestPage "LT FSR2 Three Host")
    begin
        P.ChangeThird.Invoke();
    end;

    [TryFunction]
    local procedure TryAct_ThreeHost_HostChange(var P: TestPage "LT FSR2 Three Host")
    begin
        P.HostChange.Invoke();
    end;

    [TryFunction]
    local procedure TryAct_ThreeHost_HostPeek(var P: TestPage "LT FSR2 Three Host")
    begin
        P.HostPeek.Invoke();
    end;

    [TryFunction]
    local procedure TryAct_ThreeHost_PeekThird(var P: TestPage "LT FSR2 Three Host")
    begin
        P.PeekThird.Invoke();
    end;

    [TryFunction]
    local procedure TryAct_TwoHost_ChangeBoth(var P: TestPage "LT FSR2 Two Host")
    begin
        P.ChangeBoth.Invoke();
    end;

    [TryFunction]
    local procedure TryAct_TwoHost_ChangeOther(var P: TestPage "LT FSR2 Two Host")
    begin
        P.ChangeOther.Invoke();
    end;

    [TryFunction]
    local procedure TryAct_TwoHost_HostChange(var P: TestPage "LT FSR2 Two Host")
    begin
        P.HostChange.Invoke();
    end;

    [TryFunction]
    local procedure TryAct_TwoHost_HostPeek(var P: TestPage "LT FSR2 Two Host")
    begin
        P.HostPeek.Invoke();
    end;

    [TryFunction]
    local procedure TryAct_TwoHost_PeekOther(var P: TestPage "LT FSR2 Two Host")
    begin
        P.PeekOther.Invoke();
    end;

    [Test]
    procedure TempPart_SetView()
    // CLAIM: after the action Lines walks SADDLE, SADDLE.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('setview');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [Component No.: SADDLE;n=1] after [Component No.: WHEEL;n=1] ');
        Observer.Expect('walk1 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('getfilter Lines', 'SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: SADDLE;n=1] after [Component No.: WHEEL;n=1] peek [Component No.: SADDLE;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_SetRecFilter()
    // CLAIM: after the action Lines walks SADDLE, SADDLE.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('setrecfilter');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [Component No.: SADDLE;n=1] after [Component No.: CHAIN;n=1] ');
        Observer.Expect('walk1 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('getfilter Lines', 'SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: SADDLE;n=1] after [Component No.: CHAIN;n=1] peek [Component No.: SADDLE;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_CopyFilters()
    // CLAIM: after the action Lines walks SADDLE, SADDLE.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('copyfilters');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [Component No.: SADDLE;n=1] after [Component No.: WHEEL;n=1] ');
        Observer.Expect('walk1 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('getfilter Lines', 'SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: SADDLE;n=1] after [Component No.: WHEEL;n=1] peek [Component No.: SADDLE;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_SetFilter()
    // CLAIM: after the action Lines walks SADDLE, SADDLE.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('setfilter');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [Component No.: SADDLE;n=1] after [Component No.: W*|C*;n=2] ');
        Observer.Expect('walk1 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('getfilter Lines', 'SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: SADDLE;n=1] after [Component No.: W*|C*;n=2] peek [Component No.: SADDLE;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure StoredPart_Copy()
    // CLAIM: after the action Lines walks SADDLE, SADDLE.
    var
        P: TestPage "LT FSR2 Host";
        Seen: Text;
    begin
        Initialize('copy');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Look_Host_Lines(P, 'walk0 Lines');
        if not TryAct_Host_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        Look_Host_Lines(P, 'walk1 Lines');
        if not TryShown_Host_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_Host_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [Component No.: SADDLE;n=1] after [;n=4] ');
        Observer.Expect('walk1 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('getfilter Lines', 'SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: SADDLE;n=1] after [;n=4] peek [Component No.: SADDLE;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure StoredPart_SetRangeClear()
    // CLAIM: after the action Lines walks SADDLE, SADDLE.
    var
        P: TestPage "LT FSR2 Host";
        Seen: Text;
    begin
        Initialize('clear');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Look_Host_Lines(P, 'walk0 Lines');
        if not TryAct_Host_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        Look_Host_Lines(P, 'walk1 Lines');
        if not TryShown_Host_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_Host_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [Component No.: SADDLE;n=1] after [;n=4] ');
        Observer.Expect('walk1 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('getfilter Lines', 'SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: SADDLE;n=1] after [;n=4] peek [Component No.: SADDLE;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure StoredPart_RangeReset()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE.
    var
        P: TestPage "LT FSR2 Host";
        Seen: Text;
    begin
        Initialize('reset');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..SADDLE');
        Look_Host_Lines(P, 'walk0 Lines');
        if not TryAct_Host_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        Look_Host_Lines(P, 'walk1 Lines');
        if not TryShown_Host_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_Host_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('log after change', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] ');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('getfilter Lines', 'BELL..SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] peek [Component No.: BELL..SADDLE;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure StoredPart_TwoFieldsReset()
    // CLAIM: after the action Lines walks CHAIN, SADDLE.
    var
        P: TestPage "LT FSR2 Host";
        Seen: Text;
    begin
        Initialize('reset');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..SADDLE');
        P.Lines.Filter.SetFilter(Qty, '2|4');
        Look_Host_Lines(P, 'walk0 Lines');
        if not TryAct_Host_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        Look_Host_Lines(P, 'walk1 Lines');
        if not TryShown_Host_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_Host_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'CHAIN|SADDLE||');
        Observer.Expect('log after change', 'before [Component No.: BELL..SADDLE, Qty: 2|4;n=2] after [;n=4] ');
        Observer.Expect('walk1 Lines', 'CHAIN|SADDLE||');
        Observer.Expect('getfilter Lines', 'BELL..SADDLE;2|4;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..SADDLE, Qty: 2|4;n=2] after [;n=4] peek [Component No.: BELL..SADDLE, Qty: 2|4;n=2] ');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Reset()
    // CLAIM: after the action Lines walks SADDLE, SADDLE.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('reset');
        P.OpenView();
        P.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [Component No.: SADDLE;n=1] after [;n=4] ');
        Observer.Expect('walk1 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('getfilter Lines', 'SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: SADDLE;n=1] after [;n=4] peek [Component No.: SADDLE;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_SetRangeOther()
    // CLAIM: after the action Lines walks SADDLE, SADDLE.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('other');
        P.OpenView();
        P.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [Component No.: SADDLE;n=1] after [Component No.: WHEEL;n=1] ');
        Observer.Expect('walk1 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('getfilter Lines', 'SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: SADDLE;n=1] after [Component No.: WHEEL;n=1] peek [Component No.: SADDLE;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Copy()
    // CLAIM: after the action Lines walks SADDLE, SADDLE.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('copy');
        P.OpenView();
        P.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [Component No.: SADDLE;n=1] after [;n=4] ');
        Observer.Expect('walk1 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('getfilter Lines', 'SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: SADDLE;n=1] after [;n=4] peek [Component No.: SADDLE;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_NoMatchLeft()
    // CLAIM: after the action Lines walks no first.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('nomatch');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [Component No.: SADDLE;n=1] after [;n=1] ');
        Observer.Expect('walk1 Lines', 'no first');
        Observer.Expect('getfilter Lines', 'SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: SADDLE;n=1] after [;n=1] peek [Component No.: SADDLE;n=0] ');
        Observer.Verify();
    end;

    [Test]
    procedure StoredPart_NoMatchLeft()
    // CLAIM: after the action Lines walks no first.
    var
        P: TestPage "LT FSR2 Host";
        Seen: Text;
    begin
        Initialize('nomatch');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Look_Host_Lines(P, 'walk0 Lines');
        P.HostChange.Invoke();
        Observer.Observe('log after change', Ctl.Log());
        Look_Host_Lines(P, 'walk1 Lines');
        if not TryShown_Host_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_Host_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [Component No.: SADDLE;n=1] after [;n=1] ');
        Observer.Expect('walk1 Lines', 'no first');
        Observer.Expect('getfilter Lines', 'SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: SADDLE;n=1] after [;n=1] peek [Component No.: SADDLE;n=0] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_Reset_ThenNext()
    // CLAIM: after the action Lines walks SADDLE, SADDLE, after the first call, next, answered false SADDLE.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('reset');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'next', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [Component No.: SADDLE;n=1] after [;n=4] ');
        Observer.Expect('first call', 'false SADDLE');
        Observer.Expect('walk1 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('getfilter Lines', 'SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: SADDLE;n=1] after [;n=4] peek [Component No.: SADDLE;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_Reset_ThenLast()
    // CLAIM: after the action Lines walks SADDLE, SADDLE, after the first call, last, answered true SADDLE.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('reset');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'last', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [Component No.: SADDLE;n=1] after [;n=4] ');
        Observer.Expect('first call', 'true SADDLE');
        Observer.Expect('walk1 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('getfilter Lines', 'SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: SADDLE;n=1] after [;n=4] peek [Component No.: SADDLE;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_Reset_ThenValue()
    // CLAIM: after the action Lines walks SADDLE, SADDLE, after the first call, value, answered SADDLE.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('reset');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'value', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [Component No.: SADDLE;n=1] after [;n=4] ');
        Observer.Expect('first call', 'SADDLE');
        Observer.Expect('walk1 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('getfilter Lines', 'SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: SADDLE;n=1] after [;n=4] peek [Component No.: SADDLE;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_OptionFilter_Reset()
    // CLAIM: after the action Lines walks SADDLE.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('reset');
        P.OpenEdit();
        P.Lines.Filter.SetFilter(Kind, 'Large');
        Look_TempHost_Lines(P, 'walk0 Lines');
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'SADDLE||');
        Observer.Expect('log after change', 'before [Kind: Large;n=1] after [;n=4] ');
        Observer.Expect('walk1 Lines', 'SADDLE||');
        Observer.Expect('getfilter Lines', ';;Large;;;;;');
        Observer.Expect('rec', 'before [Kind: Large;n=1] after [;n=4] peek [Kind: Large;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_BooleanFilter_Reset()
    // CLAIM: after the action Lines walks SADDLE.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('reset');
        P.OpenEdit();
        P.Lines.Filter.SetFilter(Flag, 'Yes');
        Look_TempHost_Lines(P, 'walk0 Lines');
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'SADDLE||');
        Observer.Expect('log after change', 'before [Flag: Yes;n=1] after [;n=4] ');
        Observer.Expect('walk1 Lines', 'SADDLE||');
        Observer.Expect('getfilter Lines', ';;;Yes;;;;');
        Observer.Expect('rec', 'before [Flag: Yes;n=1] after [;n=4] peek [Flag: Yes;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_DateFilter_Reset()
    // CLAIM: after the action Lines walks SADDLE.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('reset');
        P.OpenEdit();
        P.Lines.Filter.SetFilter(Day, Format(20260102D));
        Look_TempHost_Lines(P, 'walk0 Lines');
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'SADDLE||');
        Observer.Expect('log after change', 'before [Day: 01/02/26;n=1] after [;n=4] ');
        Observer.Expect('walk1 Lines', 'SADDLE||');
        Observer.Expect('getfilter Lines', ';;;;01/02/26;;;');
        Observer.Expect('rec', 'before [Day: 01/02/26;n=1] after [;n=4] peek [Day: 01/02/26;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_DecimalFilter_Reset()
    // CLAIM: after the action Lines walks SADDLE.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('reset');
        P.OpenEdit();
        P.Lines.Filter.SetFilter(Amount, Format(2.5));
        Look_TempHost_Lines(P, 'walk0 Lines');
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'SADDLE||');
        Observer.Expect('log after change', 'before [Amount: 2.5;n=1] after [;n=4] ');
        Observer.Expect('walk1 Lines', 'SADDLE||');
        Observer.Expect('getfilter Lines', ';;;;;2.5;;');
        Observer.Expect('rec', 'before [Amount: 2.5;n=1] after [;n=4] peek [Amount: 2.5;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_TextFilter_Reset()
    // CLAIM: after the action Lines walks SADDLE.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('reset');
        P.OpenEdit();
        P.Lines.Filter.SetFilter(Name, 'saddle');
        Look_TempHost_Lines(P, 'walk0 Lines');
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'SADDLE||');
        Observer.Expect('log after change', 'before [Name: saddle;n=1] after [;n=4] ');
        Observer.Expect('walk1 Lines', 'SADDLE||');
        Observer.Expect('getfilter Lines', ';;;;;;saddle;');
        Observer.Expect('rec', 'before [Name: saddle;n=1] after [;n=4] peek [Name: saddle;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure StoredPart_FlowFieldFilter_Reset()
    // CLAIM: after the action Lines walks SADDLE.
    var
        P: TestPage "LT FSR2 Host";
        Seen: Text;
    begin
        Initialize('reset');
        P.OpenEdit();
        P.Lines.Filter.SetFilter(Uses, '1');
        Look_Host_Lines(P, 'walk0 Lines');
        if not TryAct_Host_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        Look_Host_Lines(P, 'walk1 Lines');
        if not TryShown_Host_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_Host_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'SADDLE||');
        Observer.Expect('log after change', 'before [Uses: 1;n=1] after [;n=4] ');
        Observer.Expect('walk1 Lines', 'SADDLE||');
        Observer.Expect('getfilter Lines', ';;;;;;;1');
        Observer.Expect('rec', 'before [Uses: 1;n=1] after [;n=4] peek [Uses: 1;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_ExtensionAction_Reset()
    // CLAIM: after the action Lines walks SADDLE, SADDLE.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('reset');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        if not TryAct_TempHost_ExtChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [Component No.: SADDLE;n=1] after [;n=4] ');
        Observer.Expect('walk1 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('getfilter Lines', 'SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: SADDLE;n=1] after [;n=4] peek [Component No.: SADDLE;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TwoParts_ChangeFirst()
    // CLAIM: after the action Lines walks SADDLE, SADDLE.
    var
        P: TestPage "LT FSR2 Two Host";
        Seen: Text;
    begin
        Initialize('reset');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Look_TwoHost_Lines(P, 'walk0 Lines');
        if not TryAct_TwoHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        Look_TwoHost_Lines(P, 'walk1 Lines');
        if not TryShown_TwoHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TwoHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [Component No.: SADDLE;n=1] after [;n=4] ');
        Observer.Expect('walk1 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('getfilter Lines', 'SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: SADDLE;n=1] after [;n=4] peek [Component No.: SADDLE;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TwoParts_ChangeLast()
    // CLAIM: after the action Other walks BELL, BELL.
    var
        P: TestPage "LT FSR2 Two Host";
        Seen: Text;
    begin
        Initialize('reset');
        P.OpenEdit();
        P.Other.Filter.SetFilter("Component No.", 'BELL');
        Look_TwoHost_Other(P, 'walk0 Other');
        if not TryAct_TwoHost_ChangeOther(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        Look_TwoHost_Other(P, 'walk1 Other');
        if not TryShown_TwoHost_Other(P, Seen) then
            Observer.ObserveError('getfilter Other');
        Observer.Observe('getfilter Other', Seen);
        Seen := '';
        if not TryAct_TwoHost_PeekOther(P) then
            Observer.ObserveError('peek Other');
        if not TryAct_TwoHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Other', 'BELL|BELL|');
        Observer.Expect('log after change', 'before [Component No.: BELL;n=1] after [;n=4] ');
        Observer.Expect('walk1 Other', 'BELL|BELL|');
        Observer.Expect('getfilter Other', 'BELL;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL;n=1] after [;n=4] peek [Component No.: BELL;n=1] peek [;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure TwoParts_BothFiltered_ChangeBoth()
    // CLAIM: after the action Lines walks SADDLE, SADDLE, Other walks BELL, BELL.
    var
        P: TestPage "LT FSR2 Two Host";
        Seen: Text;
    begin
        Initialize('reset');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        P.Other.Filter.SetFilter("Component No.", 'BELL');
        Look_TwoHost_Lines(P, 'walk0 Lines');
        Look_TwoHost_Other(P, 'walk0 Other');
        if not TryAct_TwoHost_ChangeBoth(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        Look_TwoHost_Lines(P, 'walk1 Lines');
        if not TryShown_TwoHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        Look_TwoHost_Other(P, 'walk1 Other');
        if not TryShown_TwoHost_Other(P, Seen) then
            Observer.ObserveError('getfilter Other');
        Observer.Observe('getfilter Other', Seen);
        Seen := '';
        if not TryAct_TwoHost_PeekOther(P) then
            Observer.ObserveError('peek Other');
        if not TryAct_TwoHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('walk0 Other', 'BELL|BELL|');
        Observer.Expect('log after change', 'before [Component No.: SADDLE;n=1] after [;n=4] before [Component No.: BELL;n=1] after [;n=4] ');
        Observer.Expect('walk1 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('getfilter Lines', 'SADDLE;;;;;;;');
        Observer.Expect('walk1 Other', 'BELL|BELL|');
        Observer.Expect('getfilter Other', 'BELL;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: SADDLE;n=1] after [;n=4] before [Component No.: BELL;n=1] after [;n=4] peek [Component No.: BELL;n=1] peek [Component No.: SADDLE;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure ThreeParts_ChangeFirst()
    // CLAIM: after the action Lines walks SADDLE, SADDLE.
    var
        P: TestPage "LT FSR2 Three Host";
        Seen: Text;
    begin
        Initialize('reset');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Look_ThreeHost_Lines(P, 'walk0 Lines');
        if not TryAct_ThreeHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        Look_ThreeHost_Lines(P, 'walk1 Lines');
        if not TryShown_ThreeHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_ThreeHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [Component No.: SADDLE;n=1] after [;n=4] ');
        Observer.Expect('walk1 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('getfilter Lines', 'SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: SADDLE;n=1] after [;n=4] peek [Component No.: SADDLE;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure ThreeParts_ChangeLast()
    // CLAIM: after the action Third walks BELL, BELL.
    var
        P: TestPage "LT FSR2 Three Host";
        Seen: Text;
    begin
        Initialize('reset');
        P.OpenEdit();
        P.Third.Filter.SetFilter("Component No.", 'BELL');
        Look_ThreeHost_Third(P, 'walk0 Third');
        if not TryAct_ThreeHost_ChangeThird(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        Look_ThreeHost_Third(P, 'walk1 Third');
        if not TryShown_ThreeHost_Third(P, Seen) then
            Observer.ObserveError('getfilter Third');
        Observer.Observe('getfilter Third', Seen);
        Seen := '';
        if not TryAct_ThreeHost_PeekThird(P) then
            Observer.ObserveError('peek Third');
        if not TryAct_ThreeHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Third', 'BELL|BELL|');
        Observer.Expect('log after change', 'before [Component No.: BELL;n=1] after [;n=4] ');
        Observer.Expect('walk1 Third', 'BELL|BELL|');
        Observer.Expect('getfilter Third', 'BELL;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL;n=1] after [;n=4] peek [Component No.: BELL;n=1] peek [;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure ListPartAndCardPart_Reset()
    // CLAIM: after the action Lines walks SADDLE, SADDLE.
    var
        P: TestPage "LT FSR2 Mixed Host";
        Seen: Text;
    begin
        Initialize('reset');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Look_MixedHost_Lines(P, 'walk0 Lines');
        if not TryAct_MixedHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        Look_MixedHost_Lines(P, 'walk1 Lines');
        if not TryShown_MixedHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_MixedHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [Component No.: SADDLE;n=1] after [;n=4] ');
        Observer.Expect('walk1 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('getfilter Lines', 'SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: SADDLE;n=1] after [;n=4] peek [Component No.: SADDLE;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_RecBefore_ThenNext()
    // CLAIM: after the action Lines walks SADDLE, SADDLE, after the first call, next, answered true SADDLE.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('getchain');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'next', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [Component No.: SADDLE;n=1] after [;n=4] ');
        Observer.Expect('first call', 'true SADDLE');
        Observer.Expect('walk1 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('getfilter Lines', 'SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: SADDLE;n=1] after [;n=4] peek [Component No.: SADDLE;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_RecBefore_ThenPrevious()
    // CLAIM: after the action Lines walks SADDLE, SADDLE, after the first call, previous, answered false SADDLE.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('getchain');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'previous', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [Component No.: SADDLE;n=1] after [;n=4] ');
        Observer.Expect('first call', 'false SADDLE');
        Observer.Expect('walk1 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('getfilter Lines', 'SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: SADDLE;n=1] after [;n=4] peek [Component No.: SADDLE;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_RecBefore_ThenValue()
    // CLAIM: after the action Lines walks SADDLE, SADDLE, after the first call, value, answered SADDLE.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('getchain');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'value', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [Component No.: SADDLE;n=1] after [;n=4] ');
        Observer.Expect('first call', 'SADDLE');
        Observer.Expect('walk1 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('getfilter Lines', 'SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: SADDLE;n=1] after [;n=4] peek [Component No.: SADDLE;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_RecAfter_ThenNext()
    // CLAIM: after the action Lines walks SADDLE, SADDLE, after the first call, next, answered true SADDLE.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('findlast');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'next', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [Component No.: SADDLE;n=1] after [;n=4] ');
        Observer.Expect('first call', 'true SADDLE');
        Observer.Expect('walk1 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('getfilter Lines', 'SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: SADDLE;n=1] after [;n=4] peek [Component No.: SADDLE;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_RecAfter_ThenPrevious()
    // CLAIM: after the action Lines walks SADDLE, SADDLE, after the first call, previous, answered false SADDLE.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('findlast');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'previous', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [Component No.: SADDLE;n=1] after [;n=4] ');
        Observer.Expect('first call', 'false SADDLE');
        Observer.Expect('walk1 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('getfilter Lines', 'SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: SADDLE;n=1] after [;n=4] peek [Component No.: SADDLE;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_RecAfter_ThenValue()
    // CLAIM: after the action Lines walks SADDLE, SADDLE, after the first call, value, answered SADDLE.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('findlast');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'value', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [Component No.: SADDLE;n=1] after [;n=4] ');
        Observer.Expect('first call', 'SADDLE');
        Observer.Expect('walk1 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('getfilter Lines', 'SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: SADDLE;n=1] after [;n=4] peek [Component No.: SADDLE;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_RecInRange_ThenNext()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, after the first call, next, answered true CHAIN.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('getchain');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'next', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('log after change', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] ');
        Observer.Expect('first call', 'true CHAIN');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('getfilter Lines', 'BELL..SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] peek [Component No.: BELL..SADDLE;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_RecInRange_ThenPrevious()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, after the first call, previous, answered false BELL.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('getchain');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'previous', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('log after change', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] ');
        Observer.Expect('first call', 'false BELL');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('getfilter Lines', 'BELL..SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] peek [Component No.: BELL..SADDLE;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_RecInRange_ThenValue()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, after the first call, value, answered BELL.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('getchain');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'value', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('log after change', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] ');
        Observer.Expect('first call', 'BELL');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('getfilter Lines', 'BELL..SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] peek [Component No.: BELL..SADDLE;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_RecBlank_ThenNext()
    // CLAIM: after the action Lines walks SADDLE, SADDLE, after the first call, next, answered true SADDLE.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('copy');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'next', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [Component No.: SADDLE;n=1] after [;n=4] ');
        Observer.Expect('first call', 'true SADDLE');
        Observer.Expect('walk1 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('getfilter Lines', 'SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: SADDLE;n=1] after [;n=4] peek [Component No.: SADDLE;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_RecBlank_ThenPrevious()
    // CLAIM: after the action Lines walks SADDLE, SADDLE, after the first call, previous, answered false SADDLE.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('copy');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'previous', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [Component No.: SADDLE;n=1] after [;n=4] ');
        Observer.Expect('first call', 'false SADDLE');
        Observer.Expect('walk1 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('getfilter Lines', 'SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: SADDLE;n=1] after [;n=4] peek [Component No.: SADDLE;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_RecBlank_ThenValue()
    // CLAIM: after the action Lines walks SADDLE, SADDLE, after the first call, value, answered SADDLE.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('copy');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'value', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [Component No.: SADDLE;n=1] after [;n=4] ');
        Observer.Expect('first call', 'SADDLE');
        Observer.Expect('walk1 Lines', 'SADDLE|SADDLE|');
        Observer.Expect('getfilter Lines', 'SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: SADDLE;n=1] after [;n=4] peek [Component No.: SADDLE;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_OnSecond_Reset_ThenNext()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, after the first call, next, answered true SADDLE.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('reset');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'next', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('row before', 'CHAIN');
        Observer.Expect('log after change', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] ');
        Observer.Expect('first call', 'true SADDLE');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('getfilter Lines', 'BELL..SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] peek [Component No.: BELL..SADDLE;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_OnSecond_Reset_ThenPrevious()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, after the first call, previous, answered true BELL.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('reset');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'previous', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('row before', 'CHAIN');
        Observer.Expect('log after change', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] ');
        Observer.Expect('first call', 'true BELL');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('getfilter Lines', 'BELL..SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] peek [Component No.: BELL..SADDLE;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_OnSecond_Reset_ThenValue()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, after the first call, value, answered CHAIN.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('reset');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'value', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('row before', 'CHAIN');
        Observer.Expect('log after change', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] ');
        Observer.Expect('first call', 'CHAIN');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('getfilter Lines', 'BELL..SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] peek [Component No.: BELL..SADDLE;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_OnSecond_FindLast_ThenNext()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, after the first call, next, answered true SADDLE.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('findlast');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'next', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('row before', 'CHAIN');
        Observer.Expect('log after change', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] ');
        Observer.Expect('first call', 'true SADDLE');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('getfilter Lines', 'BELL..SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] peek [Component No.: BELL..SADDLE;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_OnSecond_FindLast_ThenPrevious()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, after the first call, previous, answered true BELL.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('findlast');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'previous', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('row before', 'CHAIN');
        Observer.Expect('log after change', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] ');
        Observer.Expect('first call', 'true BELL');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('getfilter Lines', 'BELL..SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] peek [Component No.: BELL..SADDLE;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_OnSecond_FindLast_ThenValue()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, after the first call, value, answered CHAIN.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('findlast');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'value', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('row before', 'CHAIN');
        Observer.Expect('log after change', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] ');
        Observer.Expect('first call', 'CHAIN');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('getfilter Lines', 'BELL..SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] peek [Component No.: BELL..SADDLE;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_OnSecond_Copy_ThenNext()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, after the first call, next, answered true SADDLE.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('copy');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'next', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('row before', 'CHAIN');
        Observer.Expect('log after change', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] ');
        Observer.Expect('first call', 'true SADDLE');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('getfilter Lines', 'BELL..SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] peek [Component No.: BELL..SADDLE;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_OnSecond_Copy_ThenPrevious()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, after the first call, previous, answered true BELL.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('copy');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'previous', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('row before', 'CHAIN');
        Observer.Expect('log after change', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] ');
        Observer.Expect('first call', 'true BELL');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('getfilter Lines', 'BELL..SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] peek [Component No.: BELL..SADDLE;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_OnSecond_Copy_ThenValue()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, after the first call, value, answered CHAIN.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('copy');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'value', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('row before', 'CHAIN');
        Observer.Expect('log after change', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] ');
        Observer.Expect('first call', 'CHAIN');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('getfilter Lines', 'BELL..SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] peek [Component No.: BELL..SADDLE;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_OnSecond_DeleteCurrent_ThenNext()
    // CLAIM: after the action (Reset, then Delete of the current row) Lines walks BELL, SADDLE, after the first call, next, answered true SADDLE.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('delchain');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'next', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('row before', 'CHAIN');
        Observer.Expect('log after change', 'before [Component No.: BELL..SADDLE;n=3] after [;n=3] ');
        Observer.Expect('first call', 'true SADDLE');
        Observer.Expect('walk1 Lines', 'BELL|SADDLE||');
        Observer.Expect('getfilter Lines', 'BELL..SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..SADDLE;n=3] after [;n=3] peek [Component No.: BELL..SADDLE;n=2] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_OnSecond_DeleteCurrent_ThenPrevious()
    // CLAIM: after the action (Reset, then Delete of the current row) Lines walks BELL, SADDLE, after the first call, previous, answered false BELL.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('delchain');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'previous', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('row before', 'CHAIN');
        Observer.Expect('log after change', 'before [Component No.: BELL..SADDLE;n=3] after [;n=3] ');
        Observer.Expect('first call', 'false BELL');
        Observer.Expect('walk1 Lines', 'BELL|SADDLE||');
        Observer.Expect('getfilter Lines', 'BELL..SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..SADDLE;n=3] after [;n=3] peek [Component No.: BELL..SADDLE;n=2] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_OnSecond_DeleteCurrent_ThenValue()
    // CLAIM: after the action (Reset, then Delete of the current row) Lines walks BELL, SADDLE, after the first call, value, answered BELL.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('delchain');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'value', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('row before', 'CHAIN');
        Observer.Expect('log after change', 'before [Component No.: BELL..SADDLE;n=3] after [;n=3] ');
        Observer.Expect('first call', 'BELL');
        Observer.Expect('walk1 Lines', 'BELL|SADDLE||');
        Observer.Expect('getfilter Lines', 'BELL..SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..SADDLE;n=3] after [;n=3] peek [Component No.: BELL..SADDLE;n=2] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_OnThird_DeleteCurrent_ThenNext()
    // CLAIM: after the action (Reset, then Delete of the current row) Lines walks BELL, CHAIN, WHEEL, after the first call, next, answered true WHEEL.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('delsaddle');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..WHEEL');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'next', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('row before', 'SADDLE');
        Observer.Expect('log after change', 'before [Component No.: BELL..WHEEL;n=4] after [;n=3] ');
        Observer.Expect('first call', 'true WHEEL');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|WHEEL||');
        Observer.Expect('getfilter Lines', 'BELL..WHEEL;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..WHEEL;n=4] after [;n=3] peek [Component No.: BELL..WHEEL;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_OnThird_DeleteCurrent_ThenPrevious()
    // CLAIM: after the action (Reset, then Delete of the current row) Lines walks BELL, CHAIN, WHEEL, after the first call, previous, answered true BELL.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('delsaddle');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..WHEEL');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'previous', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('row before', 'SADDLE');
        Observer.Expect('log after change', 'before [Component No.: BELL..WHEEL;n=4] after [;n=3] ');
        Observer.Expect('first call', 'true BELL');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|WHEEL||');
        Observer.Expect('getfilter Lines', 'BELL..WHEEL;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..WHEEL;n=4] after [;n=3] peek [Component No.: BELL..WHEEL;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_OnThird_DeleteCurrent_ThenValue()
    // CLAIM: after the action (Reset, then Delete of the current row) Lines walks BELL, CHAIN, WHEEL, after the first call, value, answered CHAIN.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('delsaddle');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..WHEEL');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'value', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('row before', 'SADDLE');
        Observer.Expect('log after change', 'before [Component No.: BELL..WHEEL;n=4] after [;n=3] ');
        Observer.Expect('first call', 'CHAIN');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|WHEEL||');
        Observer.Expect('getfilter Lines', 'BELL..WHEEL;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..WHEEL;n=4] after [;n=3] peek [Component No.: BELL..WHEEL;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure StoredPart_OnSecond_Reset_ThenNext()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, after the first call, next, answered true SADDLE.
    var
        P: TestPage "LT FSR2 Host";
        Seen: Text;
    begin
        Initialize('reset');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..SADDLE');
        Look_Host_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_Host_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_Host_Lines(P, 'next', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_Host_Lines(P, 'walk1 Lines');
        if not TryShown_Host_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_Host_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('row before', 'CHAIN');
        Observer.Expect('log after change', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] ');
        Observer.Expect('first call', 'true SADDLE');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('getfilter Lines', 'BELL..SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] peek [Component No.: BELL..SADDLE;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure StoredPart_OnSecond_Reset_ThenPrevious()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, after the first call, previous, answered true BELL.
    var
        P: TestPage "LT FSR2 Host";
        Seen: Text;
    begin
        Initialize('reset');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..SADDLE');
        Look_Host_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_Host_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_Host_Lines(P, 'previous', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_Host_Lines(P, 'walk1 Lines');
        if not TryShown_Host_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_Host_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('row before', 'CHAIN');
        Observer.Expect('log after change', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] ');
        Observer.Expect('first call', 'true BELL');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('getfilter Lines', 'BELL..SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] peek [Component No.: BELL..SADDLE;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure StoredPart_OnSecond_Reset_ThenValue()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, after the first call, value, answered CHAIN.
    var
        P: TestPage "LT FSR2 Host";
        Seen: Text;
    begin
        Initialize('reset');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..SADDLE');
        Look_Host_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_Host_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_Host_Lines(P, 'value', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_Host_Lines(P, 'walk1 Lines');
        if not TryShown_Host_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_Host_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('row before', 'CHAIN');
        Observer.Expect('log after change', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] ');
        Observer.Expect('first call', 'CHAIN');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('getfilter Lines', 'BELL..SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] peek [Component No.: BELL..SADDLE;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure StoredPart_OnSecond_FindLast_ThenNext()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, after the first call, next, answered true SADDLE.
    var
        P: TestPage "LT FSR2 Host";
        Seen: Text;
    begin
        Initialize('findlast');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..SADDLE');
        Look_Host_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_Host_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_Host_Lines(P, 'next', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_Host_Lines(P, 'walk1 Lines');
        if not TryShown_Host_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_Host_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('row before', 'CHAIN');
        Observer.Expect('log after change', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] ');
        Observer.Expect('first call', 'true SADDLE');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('getfilter Lines', 'BELL..SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] peek [Component No.: BELL..SADDLE;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure StoredPart_OnSecond_FindLast_ThenPrevious()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, after the first call, previous, answered true BELL.
    var
        P: TestPage "LT FSR2 Host";
        Seen: Text;
    begin
        Initialize('findlast');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..SADDLE');
        Look_Host_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_Host_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_Host_Lines(P, 'previous', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_Host_Lines(P, 'walk1 Lines');
        if not TryShown_Host_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_Host_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('row before', 'CHAIN');
        Observer.Expect('log after change', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] ');
        Observer.Expect('first call', 'true BELL');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('getfilter Lines', 'BELL..SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] peek [Component No.: BELL..SADDLE;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure StoredPart_OnSecond_FindLast_ThenValue()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, after the first call, value, answered CHAIN.
    var
        P: TestPage "LT FSR2 Host";
        Seen: Text;
    begin
        Initialize('findlast');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..SADDLE');
        Look_Host_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_Host_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_Host_Lines(P, 'value', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_Host_Lines(P, 'walk1 Lines');
        if not TryShown_Host_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_Host_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('row before', 'CHAIN');
        Observer.Expect('log after change', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] ');
        Observer.Expect('first call', 'CHAIN');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('getfilter Lines', 'BELL..SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] peek [Component No.: BELL..SADDLE;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure StoredPart_OnSecond_Copy_ThenNext()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, after the first call, next, answered true SADDLE.
    var
        P: TestPage "LT FSR2 Host";
        Seen: Text;
    begin
        Initialize('copy');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..SADDLE');
        Look_Host_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_Host_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_Host_Lines(P, 'next', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_Host_Lines(P, 'walk1 Lines');
        if not TryShown_Host_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_Host_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('row before', 'CHAIN');
        Observer.Expect('log after change', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] ');
        Observer.Expect('first call', 'true SADDLE');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('getfilter Lines', 'BELL..SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] peek [Component No.: BELL..SADDLE;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure StoredPart_OnSecond_Copy_ThenPrevious()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, after the first call, previous, answered true BELL.
    var
        P: TestPage "LT FSR2 Host";
        Seen: Text;
    begin
        Initialize('copy');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..SADDLE');
        Look_Host_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_Host_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_Host_Lines(P, 'previous', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_Host_Lines(P, 'walk1 Lines');
        if not TryShown_Host_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_Host_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('row before', 'CHAIN');
        Observer.Expect('log after change', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] ');
        Observer.Expect('first call', 'true BELL');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('getfilter Lines', 'BELL..SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] peek [Component No.: BELL..SADDLE;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure StoredPart_OnSecond_Copy_ThenValue()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, after the first call, value, answered CHAIN.
    var
        P: TestPage "LT FSR2 Host";
        Seen: Text;
    begin
        Initialize('copy');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..SADDLE');
        Look_Host_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_Host_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_Host_Lines(P, 'value', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_Host_Lines(P, 'walk1 Lines');
        if not TryShown_Host_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_Host_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('row before', 'CHAIN');
        Observer.Expect('log after change', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] ');
        Observer.Expect('first call', 'CHAIN');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('getfilter Lines', 'BELL..SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] peek [Component No.: BELL..SADDLE;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure StoredPart_OnThird_DeleteCurrent_ThenNext()
    // CLAIM: after the action (Reset, then Delete of the current row) Lines walks BELL, CHAIN, WHEEL, after the first call, next, answered true WHEEL.
    var
        P: TestPage "LT FSR2 Host";
        Seen: Text;
    begin
        Initialize('delsaddle');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..WHEEL');
        Look_Host_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        P.HostChange.Invoke();
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_Host_Lines(P, 'next', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_Host_Lines(P, 'walk1 Lines');
        if not TryShown_Host_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_Host_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('row before', 'SADDLE');
        Observer.Expect('log after change', 'before [Component No.: BELL..WHEEL;n=4] after [;n=3] ');
        Observer.Expect('first call', 'true WHEEL');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|WHEEL||');
        Observer.Expect('getfilter Lines', 'BELL..WHEEL;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..WHEEL;n=4] after [;n=3] peek [Component No.: BELL..WHEEL;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure StoredPart_OnThird_DeleteCurrent_ThenPrevious()
    // CLAIM: after the action (Reset, then Delete of the current row) Lines walks BELL, CHAIN, WHEEL, after the first call, previous, answered true BELL.
    var
        P: TestPage "LT FSR2 Host";
        Seen: Text;
    begin
        Initialize('delsaddle');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..WHEEL');
        Look_Host_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        P.HostChange.Invoke();
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_Host_Lines(P, 'previous', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_Host_Lines(P, 'walk1 Lines');
        if not TryShown_Host_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_Host_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('row before', 'SADDLE');
        Observer.Expect('log after change', 'before [Component No.: BELL..WHEEL;n=4] after [;n=3] ');
        Observer.Expect('first call', 'true BELL');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|WHEEL||');
        Observer.Expect('getfilter Lines', 'BELL..WHEEL;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..WHEEL;n=4] after [;n=3] peek [Component No.: BELL..WHEEL;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure StoredPart_OnThird_DeleteCurrent_ThenValue()
    // CLAIM: after the action (Reset, then Delete of the current row) Lines walks BELL, CHAIN, WHEEL, after the first call, value, answered CHAIN.
    var
        P: TestPage "LT FSR2 Host";
        Seen: Text;
    begin
        Initialize('delsaddle');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..WHEEL');
        Look_Host_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        P.HostChange.Invoke();
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_Host_Lines(P, 'value', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_Host_Lines(P, 'walk1 Lines');
        if not TryShown_Host_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_Host_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('row before', 'SADDLE');
        Observer.Expect('log after change', 'before [Component No.: BELL..WHEEL;n=4] after [;n=3] ');
        Observer.Expect('first call', 'CHAIN');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|WHEEL||');
        Observer.Expect('getfilter Lines', 'BELL..WHEEL;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..WHEEL;n=4] after [;n=3] peek [Component No.: BELL..WHEEL;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_TwoActions_GetThenReset_ThenNext()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, WHEEL, after the first call, next, answered true WHEEL.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('two_getchain');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..WHEEL');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('first change');
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'next', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('row before', 'SADDLE');
        Observer.Expect('log after change', 'before [Component No.: BELL..WHEEL;n=4] after [Component No.: BELL..WHEEL;n=4] before [Component No.: BELL..WHEEL;n=4] after [;n=4] ');
        Observer.Expect('first call', 'true WHEEL');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('getfilter Lines', 'BELL..WHEEL;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..WHEEL;n=4] after [Component No.: BELL..WHEEL;n=4] before [Component No.: BELL..WHEEL;n=4] after [;n=4] peek [Component No.: BELL..WHEEL;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_TwoActions_GetThenReset_ThenPrevious()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, WHEEL, after the first call, previous, answered true CHAIN.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('two_getchain');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..WHEEL');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('first change');
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'previous', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('row before', 'SADDLE');
        Observer.Expect('log after change', 'before [Component No.: BELL..WHEEL;n=4] after [Component No.: BELL..WHEEL;n=4] before [Component No.: BELL..WHEEL;n=4] after [;n=4] ');
        Observer.Expect('first call', 'true CHAIN');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('getfilter Lines', 'BELL..WHEEL;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..WHEEL;n=4] after [Component No.: BELL..WHEEL;n=4] before [Component No.: BELL..WHEEL;n=4] after [;n=4] peek [Component No.: BELL..WHEEL;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_TwoActions_GetThenReset_ThenValue()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, WHEEL, after the first call, value, answered SADDLE.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('two_getchain');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..WHEEL');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('first change');
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'value', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('row before', 'SADDLE');
        Observer.Expect('log after change', 'before [Component No.: BELL..WHEEL;n=4] after [Component No.: BELL..WHEEL;n=4] before [Component No.: BELL..WHEEL;n=4] after [;n=4] ');
        Observer.Expect('first call', 'SADDLE');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('getfilter Lines', 'BELL..WHEEL;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..WHEEL;n=4] after [Component No.: BELL..WHEEL;n=4] before [Component No.: BELL..WHEEL;n=4] after [;n=4] peek [Component No.: BELL..WHEEL;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_TwoActions_FindLastThenReset_ThenNext()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, WHEEL, after the first call, next, answered true WHEEL.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('two_findlast');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..WHEEL');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('first change');
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'next', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('row before', 'SADDLE');
        Observer.Expect('log after change', 'before [Component No.: BELL..WHEEL;n=4] after [Component No.: BELL..WHEEL;n=4] before [Component No.: BELL..WHEEL;n=4] after [;n=4] ');
        Observer.Expect('first call', 'true WHEEL');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('getfilter Lines', 'BELL..WHEEL;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..WHEEL;n=4] after [Component No.: BELL..WHEEL;n=4] before [Component No.: BELL..WHEEL;n=4] after [;n=4] peek [Component No.: BELL..WHEEL;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_TwoActions_FindLastThenReset_ThenPrevious()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, WHEEL, after the first call, previous, answered true CHAIN.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('two_findlast');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..WHEEL');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('first change');
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'previous', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('row before', 'SADDLE');
        Observer.Expect('log after change', 'before [Component No.: BELL..WHEEL;n=4] after [Component No.: BELL..WHEEL;n=4] before [Component No.: BELL..WHEEL;n=4] after [;n=4] ');
        Observer.Expect('first call', 'true CHAIN');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('getfilter Lines', 'BELL..WHEEL;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..WHEEL;n=4] after [Component No.: BELL..WHEEL;n=4] before [Component No.: BELL..WHEEL;n=4] after [;n=4] peek [Component No.: BELL..WHEEL;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_TwoActions_FindLastThenReset_ThenValue()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, WHEEL, after the first call, value, answered SADDLE.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('two_findlast');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..WHEEL');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('first change');
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'value', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('row before', 'SADDLE');
        Observer.Expect('log after change', 'before [Component No.: BELL..WHEEL;n=4] after [Component No.: BELL..WHEEL;n=4] before [Component No.: BELL..WHEEL;n=4] after [;n=4] ');
        Observer.Expect('first call', 'SADDLE');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('getfilter Lines', 'BELL..WHEEL;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..WHEEL;n=4] after [Component No.: BELL..WHEEL;n=4] before [Component No.: BELL..WHEEL;n=4] after [;n=4] peek [Component No.: BELL..WHEEL;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_TwoActions_ResetTwice_ThenNext()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, WHEEL, after the first call, next, answered true WHEEL.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('two_reset');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..WHEEL');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('first change');
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'next', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('row before', 'SADDLE');
        Observer.Expect('log after change', 'before [Component No.: BELL..WHEEL;n=4] after [;n=4] before [Component No.: BELL..WHEEL;n=4] after [;n=4] ');
        Observer.Expect('first call', 'true WHEEL');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('getfilter Lines', 'BELL..WHEEL;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..WHEEL;n=4] after [;n=4] before [Component No.: BELL..WHEEL;n=4] after [;n=4] peek [Component No.: BELL..WHEEL;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_TwoActions_ResetTwice_ThenPrevious()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, WHEEL, after the first call, previous, answered true CHAIN.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('two_reset');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..WHEEL');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('first change');
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'previous', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('row before', 'SADDLE');
        Observer.Expect('log after change', 'before [Component No.: BELL..WHEEL;n=4] after [;n=4] before [Component No.: BELL..WHEEL;n=4] after [;n=4] ');
        Observer.Expect('first call', 'true CHAIN');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('getfilter Lines', 'BELL..WHEEL;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..WHEEL;n=4] after [;n=4] before [Component No.: BELL..WHEEL;n=4] after [;n=4] peek [Component No.: BELL..WHEEL;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_TwoActions_ResetTwice_ThenValue()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, WHEEL, after the first call, value, answered SADDLE.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('two_reset');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..WHEEL');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('first change');
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'value', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('row before', 'SADDLE');
        Observer.Expect('log after change', 'before [Component No.: BELL..WHEEL;n=4] after [;n=4] before [Component No.: BELL..WHEEL;n=4] after [;n=4] ');
        Observer.Expect('first call', 'SADDLE');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('getfilter Lines', 'BELL..WHEEL;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..WHEEL;n=4] after [;n=4] before [Component No.: BELL..WHEEL;n=4] after [;n=4] peek [Component No.: BELL..WHEEL;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure StoredPart_TwoActions_GetThenReset_ThenValue()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, WHEEL, after the first call, value, answered SADDLE.
    var
        P: TestPage "LT FSR2 Host";
        Seen: Text;
    begin
        Initialize('two_getchain');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..WHEEL');
        Look_Host_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_Host_HostChange(P) then
            Observer.ObserveError('first change');
        if not TryAct_Host_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_Host_Lines(P, 'value', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_Host_Lines(P, 'walk1 Lines');
        if not TryShown_Host_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_Host_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('row before', 'SADDLE');
        Observer.Expect('log after change', 'before [Component No.: BELL..WHEEL;n=4] after [Component No.: BELL..WHEEL;n=4] before [Component No.: BELL..WHEEL;n=4] after [;n=4] ');
        Observer.Expect('first call', 'SADDLE');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('getfilter Lines', 'BELL..WHEEL;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..WHEEL;n=4] after [Component No.: BELL..WHEEL;n=4] before [Component No.: BELL..WHEEL;n=4] after [;n=4] peek [Component No.: BELL..WHEEL;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure StoredPart_TwoActions_FindLastThenReset_ThenValue()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, WHEEL, after the first call, value, answered SADDLE.
    var
        P: TestPage "LT FSR2 Host";
        Seen: Text;
    begin
        Initialize('two_findlast');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..WHEEL');
        Look_Host_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_Host_HostChange(P) then
            Observer.ObserveError('first change');
        if not TryAct_Host_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_Host_Lines(P, 'value', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_Host_Lines(P, 'walk1 Lines');
        if not TryShown_Host_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_Host_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('row before', 'SADDLE');
        Observer.Expect('log after change', 'before [Component No.: BELL..WHEEL;n=4] after [Component No.: BELL..WHEEL;n=4] before [Component No.: BELL..WHEEL;n=4] after [;n=4] ');
        Observer.Expect('first call', 'SADDLE');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('getfilter Lines', 'BELL..WHEEL;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..WHEEL;n=4] after [Component No.: BELL..WHEEL;n=4] before [Component No.: BELL..WHEEL;n=4] after [;n=4] peek [Component No.: BELL..WHEEL;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure StoredPart_TwoActions_ResetTwice_ThenValue()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, WHEEL, after the first call, value, answered SADDLE.
    var
        P: TestPage "LT FSR2 Host";
        Seen: Text;
    begin
        Initialize('two_reset');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..WHEEL');
        Look_Host_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_Host_HostChange(P) then
            Observer.ObserveError('first change');
        if not TryAct_Host_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_Host_Lines(P, 'value', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_Host_Lines(P, 'walk1 Lines');
        if not TryShown_Host_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_Host_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('row before', 'SADDLE');
        Observer.Expect('log after change', 'before [Component No.: BELL..WHEEL;n=4] after [;n=4] before [Component No.: BELL..WHEEL;n=4] after [;n=4] ');
        Observer.Expect('first call', 'SADDLE');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('getfilter Lines', 'BELL..WHEEL;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..WHEEL;n=4] after [;n=4] before [Component No.: BELL..WHEEL;n=4] after [;n=4] peek [Component No.: BELL..WHEEL;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_OnLine_Get_ThenNext()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, after the first call, next, answered false.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('getchain');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        while P.Lines.Next() do;
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'next', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('row before', '');
        Observer.Expect('log after change', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] ');
        Observer.Expect('first call', 'false ');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('getfilter Lines', 'BELL..SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] peek [Component No.: BELL..SADDLE;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_OnLine_Get_ThenPrevious()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, after the first call, previous, answered true SADDLE.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('getchain');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        while P.Lines.Next() do;
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'previous', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('row before', '');
        Observer.Expect('log after change', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] ');
        Observer.Expect('first call', 'true SADDLE');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('getfilter Lines', 'BELL..SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] peek [Component No.: BELL..SADDLE;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_OnLine_Get_ThenValue()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, after the first call, value, answered blank.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('getchain');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        while P.Lines.Next() do;
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'value', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('row before', '');
        Observer.Expect('log after change', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] ');
        Observer.Expect('first call', '');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('getfilter Lines', 'BELL..SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] peek [Component No.: BELL..SADDLE;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure StoredPart_OnLine_Get_ThenPrevious()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, after the first call, previous, answered true SADDLE.
    var
        P: TestPage "LT FSR2 Host";
        Seen: Text;
    begin
        Initialize('getchain');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..SADDLE');
        Look_Host_Lines(P, 'walk0 Lines');
        P.Lines.First();
        while P.Lines.Next() do;
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_Host_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_Host_Lines(P, 'previous', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_Host_Lines(P, 'walk1 Lines');
        if not TryShown_Host_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_Host_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('row before', '');
        Observer.Expect('log after change', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] ');
        Observer.Expect('first call', 'true SADDLE');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('getfilter Lines', 'BELL..SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] peek [Component No.: BELL..SADDLE;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_OnLine_FindLast_ThenNext()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, after the first call, next, answered false.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('findlast');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        while P.Lines.Next() do;
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'next', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('row before', '');
        Observer.Expect('log after change', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] ');
        Observer.Expect('first call', 'false ');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('getfilter Lines', 'BELL..SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] peek [Component No.: BELL..SADDLE;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_OnLine_FindLast_ThenPrevious()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, after the first call, previous, answered true SADDLE.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('findlast');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        while P.Lines.Next() do;
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'previous', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('row before', '');
        Observer.Expect('log after change', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] ');
        Observer.Expect('first call', 'true SADDLE');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('getfilter Lines', 'BELL..SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] peek [Component No.: BELL..SADDLE;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_OnLine_FindLast_ThenValue()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, after the first call, value, answered blank.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('findlast');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        while P.Lines.Next() do;
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'value', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('row before', '');
        Observer.Expect('log after change', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] ');
        Observer.Expect('first call', '');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('getfilter Lines', 'BELL..SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] peek [Component No.: BELL..SADDLE;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure StoredPart_OnLine_FindLast_ThenPrevious()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, after the first call, previous, answered true SADDLE.
    var
        P: TestPage "LT FSR2 Host";
        Seen: Text;
    begin
        Initialize('findlast');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..SADDLE');
        Look_Host_Lines(P, 'walk0 Lines');
        P.Lines.First();
        while P.Lines.Next() do;
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_Host_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_Host_Lines(P, 'previous', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_Host_Lines(P, 'walk1 Lines');
        if not TryShown_Host_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_Host_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('row before', '');
        Observer.Expect('log after change', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] ');
        Observer.Expect('first call', 'true SADDLE');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('getfilter Lines', 'BELL..SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..SADDLE;n=3] after [;n=4] peek [Component No.: BELL..SADDLE;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_OnLine_SetRecFilter_ThenNext()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, after the first call, next, answered false.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('setrecfilter');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        while P.Lines.Next() do;
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'next', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('row before', '');
        Observer.Expect('log after change', 'before [Component No.: BELL..SADDLE;n=3] after [Component No.: CHAIN;n=1] ');
        Observer.Expect('first call', 'false ');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('getfilter Lines', 'BELL..SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..SADDLE;n=3] after [Component No.: CHAIN;n=1] peek [Component No.: BELL..SADDLE;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_OnLine_SetRecFilter_ThenPrevious()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, after the first call, previous, answered true SADDLE.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('setrecfilter');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        while P.Lines.Next() do;
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'previous', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('row before', '');
        Observer.Expect('log after change', 'before [Component No.: BELL..SADDLE;n=3] after [Component No.: CHAIN;n=1] ');
        Observer.Expect('first call', 'true SADDLE');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('getfilter Lines', 'BELL..SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..SADDLE;n=3] after [Component No.: CHAIN;n=1] peek [Component No.: BELL..SADDLE;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_OnLine_SetRecFilter_ThenValue()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, after the first call, value, answered blank.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('setrecfilter');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        while P.Lines.Next() do;
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'value', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('row before', '');
        Observer.Expect('log after change', 'before [Component No.: BELL..SADDLE;n=3] after [Component No.: CHAIN;n=1] ');
        Observer.Expect('first call', '');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('getfilter Lines', 'BELL..SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..SADDLE;n=3] after [Component No.: CHAIN;n=1] peek [Component No.: BELL..SADDLE;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure StoredPart_OnLine_SetRecFilter_ThenPrevious()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, after the first call, previous, answered true SADDLE.
    var
        P: TestPage "LT FSR2 Host";
        Seen: Text;
    begin
        Initialize('setrecfilter');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..SADDLE');
        Look_Host_Lines(P, 'walk0 Lines');
        P.Lines.First();
        while P.Lines.Next() do;
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_Host_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_Host_Lines(P, 'previous', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_Host_Lines(P, 'walk1 Lines');
        if not TryShown_Host_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_Host_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('row before', '');
        Observer.Expect('log after change', 'before [Component No.: BELL..SADDLE;n=3] after [Component No.: CHAIN;n=1] ');
        Observer.Expect('first call', 'true SADDLE');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('getfilter Lines', 'BELL..SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..SADDLE;n=3] after [Component No.: CHAIN;n=1] peek [Component No.: BELL..SADDLE;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_BufferAssign_ThenQty()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, after the first call, Qty read, answered 4 CHAIN.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('buffer');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'qty', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('row before', 'CHAIN');
        Observer.Expect('log after change', 'before [Component No.: BELL..SADDLE;n=3] row CHAIN 4 changed CHAIN 9 after [;n=4] ');
        Observer.Expect('first call', '4 CHAIN');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('getfilter Lines', 'BELL..SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..SADDLE;n=3] row CHAIN 4 changed CHAIN 9 after [;n=4] peek [Component No.: BELL..SADDLE;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure StoredPart_BufferAssign_ThenQty()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, after the first call, Qty read, answered 4 CHAIN.
    var
        P: TestPage "LT FSR2 Host";
        Seen: Text;
    begin
        Initialize('buffer');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..SADDLE');
        Look_Host_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_Host_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_Host_Lines(P, 'qty', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_Host_Lines(P, 'walk1 Lines');
        if not TryShown_Host_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_Host_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('row before', 'CHAIN');
        Observer.Expect('log after change', 'before [Component No.: BELL..SADDLE;n=3] row CHAIN 4 changed CHAIN 9 after [;n=4] ');
        Observer.Expect('first call', '4 CHAIN');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('getfilter Lines', 'BELL..SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..SADDLE;n=3] row CHAIN 4 changed CHAIN 9 after [;n=4] peek [Component No.: BELL..SADDLE;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_BufferInit_ThenQty()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, after the first call, Qty read, answered 4 CHAIN.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('init');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..SADDLE');
        Look_TempHost_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_TempHost_Lines(P, 'qty', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('row before', 'CHAIN');
        Observer.Expect('log after change', 'before [Component No.: BELL..SADDLE;n=3] row CHAIN 4 changed CHAIN 0 after [;n=4] ');
        Observer.Expect('first call', '4 CHAIN');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('getfilter Lines', 'BELL..SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..SADDLE;n=3] row CHAIN 4 changed CHAIN 0 after [;n=4] peek [Component No.: BELL..SADDLE;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure StoredPart_BufferInit_ThenQty()
    // CLAIM: after the action Lines walks BELL, CHAIN, SADDLE, after the first call, Qty read, answered 4 CHAIN.
    var
        P: TestPage "LT FSR2 Host";
        Seen: Text;
    begin
        Initialize('init');
        P.OpenEdit();
        P.Lines.Filter.SetFilter("Component No.", 'BELL..SADDLE');
        Look_Host_Lines(P, 'walk0 Lines');
        P.Lines.First();
        P.Lines.Next();
        Observer.Observe('row before', P.Lines.ComponentNo.Value);
        if not TryAct_Host_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        if not TryMove_Host_Lines(P, 'qty', Seen) then
            Observer.ObserveError('move');
        Observer.Observe('first call', Seen);
        Seen := '';
        Look_Host_Lines(P, 'walk1 Lines');
        if not TryShown_Host_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_Host_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('row before', 'CHAIN');
        Observer.Expect('log after change', 'before [Component No.: BELL..SADDLE;n=3] row CHAIN 4 changed CHAIN 0 after [;n=4] ');
        Observer.Expect('first call', '4 CHAIN');
        Observer.Expect('walk1 Lines', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('getfilter Lines', 'BELL..SADDLE;;;;;;;');
        Observer.Expect('rec', 'before [Component No.: BELL..SADDLE;n=3] row CHAIN 4 changed CHAIN 0 after [;n=4] peek [Component No.: BELL..SADDLE;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_DateTimeFilter_Reset()
    // CLAIM: after the action Lines walks SADDLE.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('reset');
        P.OpenEdit();
        P.Lines.Filter.SetFilter(Moment, Format(CreateDateTime(20260102D, 100000T)));
        Look_TempHost_Lines(P, 'walk0 Lines');
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        Observer.Observe('getfilter Moment', P.Lines.Filter.GetFilter(Moment));
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'SADDLE||');
        Observer.Expect('log after change', 'before [Moment: 01/02/26 10:00 AM;n=1] after [;n=4] ');
        Observer.Expect('getfilter Moment', '01/02/26 10:00 AM');
        Observer.Expect('walk1 Lines', 'SADDLE||');
        Observer.Expect('getfilter Lines', ';;;;;;;');
        Observer.Expect('rec', 'before [Moment: 01/02/26 10:00 AM;n=1] after [;n=4] peek [Moment: 01/02/26 10:00 AM;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_TimeFilter_Reset()
    // CLAIM: after the action Lines walks SADDLE.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('reset');
        P.OpenEdit();
        P.Lines.Filter.SetFilter(Hour, Format(100000T));
        Look_TempHost_Lines(P, 'walk0 Lines');
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        Observer.Observe('getfilter Hour', P.Lines.Filter.GetFilter(Hour));
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'SADDLE||');
        Observer.Expect('log after change', 'before [Hour: 10:00:00 AM;n=1] after [;n=4] ');
        Observer.Expect('getfilter Hour', '10:00:00 AM');
        Observer.Expect('walk1 Lines', 'SADDLE||');
        Observer.Expect('getfilter Lines', ';;;;;;;');
        Observer.Expect('rec', 'before [Hour: 10:00:00 AM;n=1] after [;n=4] peek [Hour: 10:00:00 AM;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_GuidFilter_Reset()
    // CLAIM: after the action Lines walks SADDLE.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('reset');
        P.OpenEdit();
        P.Lines.Filter.SetFilter(Token, '{22222222-2222-2222-2222-222222222222}');
        Look_TempHost_Lines(P, 'walk0 Lines');
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        Observer.Observe('getfilter Token', P.Lines.Filter.GetFilter(Token));
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'SADDLE||');
        Observer.Expect('log after change', 'before [Token: {22222222-2222-2222-2222-222222222222};n=1] after [;n=4] ');
        Observer.Expect('getfilter Token', '{22222222-2222-2222-2222-222222222222}');
        Observer.Expect('walk1 Lines', 'SADDLE||');
        Observer.Expect('getfilter Lines', ';;;;;;;');
        Observer.Expect('rec', 'before [Token: {22222222-2222-2222-2222-222222222222};n=1] after [;n=4] peek [Token: {22222222-2222-2222-2222-222222222222};n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_BigIntegerFilter_Reset()
    // CLAIM: after the action Lines walks SADDLE.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('reset');
        P.OpenEdit();
        P.Lines.Filter.SetFilter(Big, '5000000002');
        Look_TempHost_Lines(P, 'walk0 Lines');
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        Observer.Observe('getfilter Big', P.Lines.Filter.GetFilter(Big));
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'SADDLE||');
        Observer.Expect('log after change', 'before [Big: 5000000002;n=1] after [;n=4] ');
        Observer.Expect('getfilter Big', '5000000002');
        Observer.Expect('walk1 Lines', 'SADDLE||');
        Observer.Expect('getfilter Lines', ';;;;;;;');
        Observer.Expect('rec', 'before [Big: 5000000002;n=1] after [;n=4] peek [Big: 5000000002;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_DateFormulaFilter_Reset()
    // CLAIM: after the action Lines walks SADDLE.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
    begin
        Initialize('reset');
        P.OpenEdit();
        P.Lines.Filter.SetFilter(Formula, '2D');
        Look_TempHost_Lines(P, 'walk0 Lines');
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        Observer.Observe('getfilter Formula', P.Lines.Filter.GetFilter(Formula));
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'SADDLE||');
        Observer.Expect('log after change', 'before [Formula: 2D;n=1] after [;n=4] ');
        Observer.Expect('getfilter Formula', '2D');
        Observer.Expect('walk1 Lines', 'SADDLE||');
        Observer.Expect('getfilter Lines', ';;;;;;;');
        Observer.Expect('rec', 'before [Formula: 2D;n=1] after [;n=4] peek [Formula: 2D;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TempPart_DurationFilter_Reset()
    // CLAIM: after the action Lines walks SADDLE.
    var
        P: TestPage "LT FSR2 Temp Host";
        Seen: Text;
        Span: Duration;
    begin
        Span := 120000;
        Initialize('reset');
        P.OpenEdit();
        P.Lines.Filter.SetFilter(Span, Format(Span));
        Look_TempHost_Lines(P, 'walk0 Lines');
        if not TryAct_TempHost_HostChange(P) then
            Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        Observer.Observe('getfilter Span', P.Lines.Filter.GetFilter(Span));
        Look_TempHost_Lines(P, 'walk1 Lines');
        if not TryShown_TempHost_Lines(P, Seen) then
            Observer.ObserveError('getfilter Lines');
        Observer.Observe('getfilter Lines', Seen);
        Seen := '';
        if not TryAct_TempHost_HostPeek(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Expect('walk0 Lines', 'SADDLE||');
        Observer.Expect('log after change', 'before [Span: 2 minutes;n=1] after [;n=4] ');
        Observer.Expect('getfilter Span', '2 minutes');
        Observer.Expect('walk1 Lines', 'SADDLE||');
        Observer.Expect('getfilter Lines', ';;;;;;;');
        Observer.Expect('rec', 'before [Span: 2 minutes;n=1] after [;n=4] peek [Span: 2 minutes;n=1] ');
        Observer.Verify();
    end;
}
