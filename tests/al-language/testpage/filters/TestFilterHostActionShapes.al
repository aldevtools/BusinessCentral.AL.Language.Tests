// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
//
// More shapes of a host action that changes the filters of a part's Rec after the test filtered the part (al-runner 11805).
// Every cell: filter, walk, the action, what the page code saw, the first test call, walk, TestPage Filter.GetFilter, then a
// host action that reads the first part's Rec.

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
        Observer.Finish();
    end;

    [Test]
    procedure TempPart_SetRecFilter()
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
        Observer.Finish();
    end;

    [Test]
    procedure TempPart_CopyFilters()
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
        Observer.Finish();
    end;

    [Test]
    procedure TempPart_SetFilter()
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
        Observer.Finish();
    end;

    [Test]
    procedure StoredPart_Copy()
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
        Observer.Finish();
    end;

    [Test]
    procedure StoredPart_SetRangeClear()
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
        Observer.Finish();
    end;

    [Test]
    procedure StoredPart_RangeReset()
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
        Observer.Finish();
    end;

    [Test]
    procedure StoredPart_TwoFieldsReset()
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_Reset()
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_SetRangeOther()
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_Copy()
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
        Observer.Finish();
    end;

    [Test]
    procedure TempPart_NoMatchLeft()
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
        Observer.Finish();
    end;

    [Test]
    procedure StoredPart_NoMatchLeft()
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
        Observer.Finish();
    end;

    [Test]
    procedure TempPart_Reset_ThenNext()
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
        Observer.Finish();
    end;

    [Test]
    procedure TempPart_Reset_ThenLast()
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
        Observer.Finish();
    end;

    [Test]
    procedure TempPart_Reset_ThenValue()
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
        Observer.Finish();
    end;

    [Test]
    procedure TempPart_OptionFilter_Reset()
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
        Observer.Finish();
    end;

    [Test]
    procedure TempPart_BooleanFilter_Reset()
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
        Observer.Finish();
    end;

    [Test]
    procedure TempPart_DateFilter_Reset()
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
        Observer.Finish();
    end;

    [Test]
    procedure TempPart_DecimalFilter_Reset()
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
        Observer.Finish();
    end;

    [Test]
    procedure TempPart_TextFilter_Reset()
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
        Observer.Finish();
    end;

    [Test]
    procedure StoredPart_FlowFieldFilter_Reset()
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
        Observer.Finish();
    end;

    [Test]
    procedure TempPart_ExtensionAction_Reset()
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
        Observer.Finish();
    end;

    [Test]
    procedure TwoParts_ChangeFirst()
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
        Observer.Finish();
    end;

    [Test]
    procedure TwoParts_ChangeLast()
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
        Observer.Finish();
    end;

    [Test]
    procedure TwoParts_BothFiltered_ChangeBoth()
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
        Observer.Finish();
    end;

    [Test]
    procedure ThreeParts_ChangeFirst()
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
        Observer.Finish();
    end;

    [Test]
    procedure ThreeParts_ChangeLast()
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
        Observer.Finish();
    end;

    [Test]
    procedure ListPartAndCardPart_Reset()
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
        Observer.Finish();
    end;
}
