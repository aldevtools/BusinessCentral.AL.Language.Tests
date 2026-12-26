// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
//
// What a filter the test set on a page (or on a part) does after page code changed the filters of Rec (al-runner 11805).
// Fact (asserted cells, the same values on BC 27.5, 28.5 and 29.0). A walk can list a line past the last row: the
// fixture has one SADDLE and one WHEEL row, so 'SADDLE|SADDLE|' is that row and the line past it. A walk stops at 8 lines.
//   - A host action changes a part's Rec and calls no CurrPage.Update: the part still shows the rows of the test filter,
//     Filter.GetFilter still answers it, and the part's next own action reads it back on Rec. Measured with Reset and a
//     SetRange of another value on parts over stored and temporary tables, on hosts with and without a source table;
//     with a cleared SetRange and Copy only on a temporary part on a host without a source table.
//   - The same change followed by the part's own CurrPage.Update(false): the page shows the rows of Rec's new filters.
//   - The same change from a List's own action, or from a part's own action, with or without Update: the rows of Rec's
//     new filters. From a part's own action measured only with Reset (temporary part on a host without a source table,
//     stored part on a host with one) and a SetRange of another value (that temporary part).
//   - From OnFindRecord after the filter: the rows of Rec's new filters. From OnAfterGetRecord armed after the filter:
//     the same after Reset and a cleared SetRange; after a SetRange of another value the walk shows SADDLE, WHEEL, WHEEL.
//   - A trigger armed before the filter has already run during the arm action. A test filter set after page code set
//     Rec to WHEEL shows SADDLE.
//   - After Reset or a SetRange of another value, the host's own CurrPage.Update(false) or (true) does not change that:
//     the part still shows the test filter.
//   - After Reset or a SetRange of another value, a second host action reads the test filter back on the part's Rec,
//     before the test calls the part again.
//   - A host action filters a field the test did not filter (SetRange on Qty): without the part's CurrPage.Update that
//     filter is gone at the part's next action and only the test's filter is on Rec; with it, both stay. A List's own
//     action keeps both without it.
//   - A FilterGroup(2) filter page code adds stays and narrows the rows the test filter shows. Measured on a List's own
//     action, from the trigger pages, and by a host action only on a temporary part on a host without a source table.
//   - Rec.Copy of an unfiltered record: a List's own action without Update shows a blank line first and Rec then counts
//     a fifth row; from OnAfterGetRecord the walk shows BELL, CHAIN, SADDLE, a blank and then all four rows (up to the 8 lines).
// Not measured: the full cross of the groups (each cell varies few facts from a base), the trigger pages over a temporary
// source or a host with a source table, a second change, a host action with no test filter set, a CardPart, a SubPageLink,
// OpenView, OpenNew, RunModal and Trap. The host CurrPage.Update, second host action and Qty cells use a temporary part on a
// host without a source table and a stored part on a host with one.
// Every cell: filter, walk, the change, walk, TestPage Filter.GetFilter, GoToKey('WHEEL'), walk, then an action that reads
// Rec's filters. The page code records Rec's filters and row count before and after its change.
// In the '_ArmedBeforeFilter' cells the trigger is armed before the test's filter, and there is no change after the first walk.
// The '_ThenQty' and '_ThenClear' cells set a second filter after that and walk again.
// The '_ThenHostPeek' cells run a second host action that reads the part's Rec before the second walk.

codeunit 69861 "LT FSR Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Ctl: Codeunit "LT FSR Ctl";

    local procedure Initialize(Op: Text; DoUpdate: Boolean; Place: Text; ArmRefresh: Boolean)
    var
        Row: Record "LT FSR Row";
        Head: Record "LT FSR Head";
    begin
        Observer.Discard();
        Row.DeleteAll();
        Ctl.Setup(Op, DoUpdate, Place, ArmRefresh);
        Ctl.Fill(Row);
        Head.DeleteAll();
        Head."Code" := 'H';
        Head.Insert();
    end;

    local procedure Look_List(var P: TestPage "LT FSR List"; Name: Text)
    var
        Walk: Text;
    begin
        if TryWalk_List(P, Walk) then
            Observer.Observe(Name, Walk)
        else begin
            Observer.Observe(Name, Walk);
            Observer.ObserveError(Name);
        end;
    end;

    [TryFunction]
    local procedure TryWalk_List(var P: TestPage "LT FSR List"; var Walk: Text)
    var
        Steps: Integer;
    begin
        if not P.First() then begin
            Walk := 'no first';
            exit;
        end;
        repeat
            Walk += P.ComponentNo.Value + '|';
            Steps += 1;
        until (Steps = 8) or (not P.Next());
    end;

    [TryFunction]
    local procedure TryFilter_List(var P: TestPage "LT FSR List"; Component: Text; Quantity: Text)
    begin
        P.Filter.SetFilter("Component No.", Component);
        if Quantity <> '-' then
            P.Filter.SetFilter(Qty, Quantity);
    end;

    [TryFunction]
    local procedure TryQty_List(var P: TestPage "LT FSR List"; Quantity: Text)
    begin
        P.Filter.SetFilter(Qty, Quantity);
    end;

    [TryFunction]
    local procedure TryPeek_List(var P: TestPage "LT FSR List")
    begin
        P.Peek.Invoke();
    end;

    [TryFunction]
    local procedure TryClose_List(var P: TestPage "LT FSR List")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryGoToKey_List(var P: TestPage "LT FSR List"; var Answer: Text)
    begin
        Answer := Format(P.GoToKey('WHEEL'), 0, 9);
        Answer += ' ' + P.ComponentNo.Value;
    end;

    [TryFunction]
    local procedure TryShown_List(var P: TestPage "LT FSR List"; var Shown: Text)
    begin
        Shown := P.Filter.GetFilter("Component No.") + ';' + P.Filter.GetFilter(Qty);
    end;

    [TryFunction]
    local procedure TryChange_List_OWN(var P: TestPage "LT FSR List")
    begin
        P.Change.Invoke();
    end;

    local procedure Run_List_OWN(Op: Text; DoUpdate: Boolean; Component: Text; Quantity: Text; ThenFilter: Text; ArmRefresh: Boolean)
    var
        P: TestPage "LT FSR List";
        Seen: Text;
    begin
        Initialize(Op, DoUpdate, 'OWN', ArmRefresh);
        P.OpenEdit();
        // 'armfirst': the trigger is armed before the test's filter. 'log after arm' shows whether it has run by then.
        if ThenFilter = 'armfirst' then begin
            if not TryChange_List_OWN(P) then
                Observer.ObserveError('change');
            Observer.Observe('log after arm', Ctl.Log());
        end;
        if not TryFilter_List(P, Component, Quantity) then
            Observer.ObserveError('filter');
        Look_List(P, 'walk0');
        if ThenFilter <> 'armfirst' then
            if not TryChange_List_OWN(P) then
                Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        Look_List(P, 'walk1');
        Observer.Observe('log after walk1', Ctl.Log());
        case ThenFilter of
            'qty':
                if not TryQty_List(P, '1|2|3') then
                    Observer.ObserveError('second filter');
            'clear':
                if not TryFilter_List(P, '', '-') then
                    Observer.ObserveError('second filter');
        end;
        if (ThenFilter = 'qty') or (ThenFilter = 'clear') then
            Look_List(P, 'walk after second filter');
        if not TryShown_List(P, Seen) then
            Observer.ObserveError('getfilter');
        Observer.Observe('getfilter', Seen);
        Seen := '';
        if not TryGoToKey_List(P, Seen) then
            Observer.ObserveError('gotokey');
        Observer.Observe('gotokey', Seen);
        Look_List(P, 'walk2');
        if not TryPeek_List(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        if not TryClose_List(P) then
            Observer.ObserveError('close');
    end;

    local procedure Look_TList(var P: TestPage "LT FSR Temp List"; Name: Text)
    var
        Walk: Text;
    begin
        if TryWalk_TList(P, Walk) then
            Observer.Observe(Name, Walk)
        else begin
            Observer.Observe(Name, Walk);
            Observer.ObserveError(Name);
        end;
    end;

    [TryFunction]
    local procedure TryWalk_TList(var P: TestPage "LT FSR Temp List"; var Walk: Text)
    var
        Steps: Integer;
    begin
        if not P.First() then begin
            Walk := 'no first';
            exit;
        end;
        repeat
            Walk += P.ComponentNo.Value + '|';
            Steps += 1;
        until (Steps = 8) or (not P.Next());
    end;

    [TryFunction]
    local procedure TryFilter_TList(var P: TestPage "LT FSR Temp List"; Component: Text; Quantity: Text)
    begin
        P.Filter.SetFilter("Component No.", Component);
        if Quantity <> '-' then
            P.Filter.SetFilter(Qty, Quantity);
    end;

    [TryFunction]
    local procedure TryQty_TList(var P: TestPage "LT FSR Temp List"; Quantity: Text)
    begin
        P.Filter.SetFilter(Qty, Quantity);
    end;

    [TryFunction]
    local procedure TryPeek_TList(var P: TestPage "LT FSR Temp List")
    begin
        P.Peek.Invoke();
    end;

    [TryFunction]
    local procedure TryClose_TList(var P: TestPage "LT FSR Temp List")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryGoToKey_TList(var P: TestPage "LT FSR Temp List"; var Answer: Text)
    begin
        Answer := Format(P.GoToKey('WHEEL'), 0, 9);
        Answer += ' ' + P.ComponentNo.Value;
    end;

    [TryFunction]
    local procedure TryShown_TList(var P: TestPage "LT FSR Temp List"; var Shown: Text)
    begin
        Shown := P.Filter.GetFilter("Component No.") + ';' + P.Filter.GetFilter(Qty);
    end;

    [TryFunction]
    local procedure TryChange_TList_OWN(var P: TestPage "LT FSR Temp List")
    begin
        P.Change.Invoke();
    end;

    local procedure Run_TList_OWN(Op: Text; DoUpdate: Boolean; Component: Text; Quantity: Text; ThenFilter: Text; ArmRefresh: Boolean)
    var
        P: TestPage "LT FSR Temp List";
        Seen: Text;
    begin
        Initialize(Op, DoUpdate, 'OWN', ArmRefresh);
        P.OpenEdit();
        // 'armfirst': the trigger is armed before the test's filter. 'log after arm' shows whether it has run by then.
        if ThenFilter = 'armfirst' then begin
            if not TryChange_TList_OWN(P) then
                Observer.ObserveError('change');
            Observer.Observe('log after arm', Ctl.Log());
        end;
        if not TryFilter_TList(P, Component, Quantity) then
            Observer.ObserveError('filter');
        Look_TList(P, 'walk0');
        if ThenFilter <> 'armfirst' then
            if not TryChange_TList_OWN(P) then
                Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        Look_TList(P, 'walk1');
        Observer.Observe('log after walk1', Ctl.Log());
        case ThenFilter of
            'qty':
                if not TryQty_TList(P, '1|2|3') then
                    Observer.ObserveError('second filter');
            'clear':
                if not TryFilter_TList(P, '', '-') then
                    Observer.ObserveError('second filter');
        end;
        if (ThenFilter = 'qty') or (ThenFilter = 'clear') then
            Look_TList(P, 'walk after second filter');
        if not TryShown_TList(P, Seen) then
            Observer.ObserveError('getfilter');
        Observer.Observe('getfilter', Seen);
        Seen := '';
        if not TryGoToKey_TList(P, Seen) then
            Observer.ObserveError('gotokey');
        Observer.Observe('gotokey', Seen);
        Look_TList(P, 'walk2');
        if not TryPeek_TList(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        if not TryClose_TList(P) then
            Observer.ObserveError('close');
    end;

    local procedure Look_SrcPart(var P: TestPage "LT FSR Src Host"; Name: Text)
    var
        Walk: Text;
    begin
        if TryWalk_SrcPart(P, Walk) then
            Observer.Observe(Name, Walk)
        else begin
            Observer.Observe(Name, Walk);
            Observer.ObserveError(Name);
        end;
    end;

    [TryFunction]
    local procedure TryWalk_SrcPart(var P: TestPage "LT FSR Src Host"; var Walk: Text)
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

    [TryFunction]
    local procedure TryFilter_SrcPart(var P: TestPage "LT FSR Src Host"; Component: Text; Quantity: Text)
    begin
        P.Lines.Filter.SetFilter("Component No.", Component);
        if Quantity <> '-' then
            P.Lines.Filter.SetFilter(Qty, Quantity);
    end;

    [TryFunction]
    local procedure TryQty_SrcPart(var P: TestPage "LT FSR Src Host"; Quantity: Text)
    begin
        P.Lines.Filter.SetFilter(Qty, Quantity);
    end;

    [TryFunction]
    local procedure TryPeek_SrcPart(var P: TestPage "LT FSR Src Host")
    begin
        P.Lines.Peek.Invoke();
    end;

    [TryFunction]
    local procedure TryClose_SrcPart(var P: TestPage "LT FSR Src Host")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryGoToKey_SrcPart(var P: TestPage "LT FSR Src Host"; var Answer: Text)
    begin
        Answer := Format(P.Lines.GoToKey('WHEEL'), 0, 9);
        Answer += ' ' + P.Lines.ComponentNo.Value;
    end;

    [TryFunction]
    local procedure TryShown_SrcPart(var P: TestPage "LT FSR Src Host"; var Shown: Text)
    begin
        Shown := P.Lines.Filter.GetFilter("Component No.") + ';' + P.Lines.Filter.GetFilter(Qty);
    end;

    [TryFunction]
    local procedure TryHostPeek_SrcPart(var P: TestPage "LT FSR Src Host")
    begin
        P.HostPeek.Invoke();
    end;

    [TryFunction]
    local procedure TryChange_SrcPart_HOST(var P: TestPage "LT FSR Src Host")
    begin
        P.HostChange.Invoke();
    end;

    local procedure Run_SrcPart_HOST(Op: Text; DoUpdate: Boolean; Component: Text; Quantity: Text; ThenFilter: Text; ArmRefresh: Boolean)
    var
        P: TestPage "LT FSR Src Host";
        Seen: Text;
    begin
        Initialize(Op, DoUpdate, 'HOST', ArmRefresh);
        if ThenFilter = 'hostupdfalse' then
            Ctl.SetHostUpdate(1);
        if ThenFilter = 'hostupdtrue' then
            Ctl.SetHostUpdate(2);
        P.OpenEdit();
        // 'armfirst': the trigger is armed before the test's filter. 'log after arm' shows whether it has run by then.
        if ThenFilter = 'armfirst' then begin
            if not TryChange_SrcPart_HOST(P) then
                Observer.ObserveError('change');
            Observer.Observe('log after arm', Ctl.Log());
        end;
        if not TryFilter_SrcPart(P, Component, Quantity) then
            Observer.ObserveError('filter');
        Look_SrcPart(P, 'walk0');
        if ThenFilter <> 'armfirst' then
            if not TryChange_SrcPart_HOST(P) then
                Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        // A second host action reads the part's Rec before the test calls the part again.
        if ThenFilter = 'hostpeek' then begin
            if not TryHostPeek_SrcPart(P) then
                Observer.ObserveError('host peek');
            Observer.Observe('log after host peek', Ctl.Log());
        end;
        Look_SrcPart(P, 'walk1');
        Observer.Observe('log after walk1', Ctl.Log());
        case ThenFilter of
            'qty':
                if not TryQty_SrcPart(P, '1|2|3') then
                    Observer.ObserveError('second filter');
            'clear':
                if not TryFilter_SrcPart(P, '', '-') then
                    Observer.ObserveError('second filter');
        end;
        if (ThenFilter = 'qty') or (ThenFilter = 'clear') then
            Look_SrcPart(P, 'walk after second filter');
        if not TryShown_SrcPart(P, Seen) then
            Observer.ObserveError('getfilter');
        Observer.Observe('getfilter', Seen);
        Seen := '';
        if not TryGoToKey_SrcPart(P, Seen) then
            Observer.ObserveError('gotokey');
        Observer.Observe('gotokey', Seen);
        Look_SrcPart(P, 'walk2');
        if not TryPeek_SrcPart(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        if not TryClose_SrcPart(P) then
            Observer.ObserveError('close');
    end;

    [TryFunction]
    local procedure TryChange_SrcPart_PART(var P: TestPage "LT FSR Src Host")
    begin
        P.Lines.Change.Invoke();
    end;

    local procedure Run_SrcPart_PART(Op: Text; DoUpdate: Boolean; Component: Text; Quantity: Text; ThenFilter: Text; ArmRefresh: Boolean)
    var
        P: TestPage "LT FSR Src Host";
        Seen: Text;
    begin
        Initialize(Op, DoUpdate, 'PART', ArmRefresh);
        P.OpenEdit();
        // 'armfirst': the trigger is armed before the test's filter. 'log after arm' shows whether it has run by then.
        if ThenFilter = 'armfirst' then begin
            if not TryChange_SrcPart_PART(P) then
                Observer.ObserveError('change');
            Observer.Observe('log after arm', Ctl.Log());
        end;
        if not TryFilter_SrcPart(P, Component, Quantity) then
            Observer.ObserveError('filter');
        Look_SrcPart(P, 'walk0');
        if ThenFilter <> 'armfirst' then
            if not TryChange_SrcPart_PART(P) then
                Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        Look_SrcPart(P, 'walk1');
        Observer.Observe('log after walk1', Ctl.Log());
        case ThenFilter of
            'qty':
                if not TryQty_SrcPart(P, '1|2|3') then
                    Observer.ObserveError('second filter');
            'clear':
                if not TryFilter_SrcPart(P, '', '-') then
                    Observer.ObserveError('second filter');
        end;
        if (ThenFilter = 'qty') or (ThenFilter = 'clear') then
            Look_SrcPart(P, 'walk after second filter');
        if not TryShown_SrcPart(P, Seen) then
            Observer.ObserveError('getfilter');
        Observer.Observe('getfilter', Seen);
        Seen := '';
        if not TryGoToKey_SrcPart(P, Seen) then
            Observer.ObserveError('gotokey');
        Observer.Observe('gotokey', Seen);
        Look_SrcPart(P, 'walk2');
        if not TryPeek_SrcPart(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        if not TryClose_SrcPart(P) then
            Observer.ObserveError('close');
    end;

    local procedure Look_SrcTPart(var P: TestPage "LT FSR Src Temp Host"; Name: Text)
    var
        Walk: Text;
    begin
        if TryWalk_SrcTPart(P, Walk) then
            Observer.Observe(Name, Walk)
        else begin
            Observer.Observe(Name, Walk);
            Observer.ObserveError(Name);
        end;
    end;

    [TryFunction]
    local procedure TryWalk_SrcTPart(var P: TestPage "LT FSR Src Temp Host"; var Walk: Text)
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

    [TryFunction]
    local procedure TryFilter_SrcTPart(var P: TestPage "LT FSR Src Temp Host"; Component: Text; Quantity: Text)
    begin
        P.Lines.Filter.SetFilter("Component No.", Component);
        if Quantity <> '-' then
            P.Lines.Filter.SetFilter(Qty, Quantity);
    end;

    [TryFunction]
    local procedure TryQty_SrcTPart(var P: TestPage "LT FSR Src Temp Host"; Quantity: Text)
    begin
        P.Lines.Filter.SetFilter(Qty, Quantity);
    end;

    [TryFunction]
    local procedure TryPeek_SrcTPart(var P: TestPage "LT FSR Src Temp Host")
    begin
        P.Lines.Peek.Invoke();
    end;

    [TryFunction]
    local procedure TryClose_SrcTPart(var P: TestPage "LT FSR Src Temp Host")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryGoToKey_SrcTPart(var P: TestPage "LT FSR Src Temp Host"; var Answer: Text)
    begin
        Answer := Format(P.Lines.GoToKey('WHEEL'), 0, 9);
        Answer += ' ' + P.Lines.ComponentNo.Value;
    end;

    [TryFunction]
    local procedure TryShown_SrcTPart(var P: TestPage "LT FSR Src Temp Host"; var Shown: Text)
    begin
        Shown := P.Lines.Filter.GetFilter("Component No.") + ';' + P.Lines.Filter.GetFilter(Qty);
    end;

    [TryFunction]
    local procedure TryHostPeek_SrcTPart(var P: TestPage "LT FSR Src Temp Host")
    begin
        P.HostPeek.Invoke();
    end;

    [TryFunction]
    local procedure TryChange_SrcTPart_HOST(var P: TestPage "LT FSR Src Temp Host")
    begin
        P.HostChange.Invoke();
    end;

    local procedure Run_SrcTPart_HOST(Op: Text; DoUpdate: Boolean; Component: Text; Quantity: Text; ThenFilter: Text; ArmRefresh: Boolean)
    var
        P: TestPage "LT FSR Src Temp Host";
        Seen: Text;
    begin
        Initialize(Op, DoUpdate, 'HOST', ArmRefresh);
        if ThenFilter = 'hostupdfalse' then
            Ctl.SetHostUpdate(1);
        if ThenFilter = 'hostupdtrue' then
            Ctl.SetHostUpdate(2);
        P.OpenEdit();
        // 'armfirst': the trigger is armed before the test's filter. 'log after arm' shows whether it has run by then.
        if ThenFilter = 'armfirst' then begin
            if not TryChange_SrcTPart_HOST(P) then
                Observer.ObserveError('change');
            Observer.Observe('log after arm', Ctl.Log());
        end;
        if not TryFilter_SrcTPart(P, Component, Quantity) then
            Observer.ObserveError('filter');
        Look_SrcTPart(P, 'walk0');
        if ThenFilter <> 'armfirst' then
            if not TryChange_SrcTPart_HOST(P) then
                Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        // A second host action reads the part's Rec before the test calls the part again.
        if ThenFilter = 'hostpeek' then begin
            if not TryHostPeek_SrcTPart(P) then
                Observer.ObserveError('host peek');
            Observer.Observe('log after host peek', Ctl.Log());
        end;
        Look_SrcTPart(P, 'walk1');
        Observer.Observe('log after walk1', Ctl.Log());
        case ThenFilter of
            'qty':
                if not TryQty_SrcTPart(P, '1|2|3') then
                    Observer.ObserveError('second filter');
            'clear':
                if not TryFilter_SrcTPart(P, '', '-') then
                    Observer.ObserveError('second filter');
        end;
        if (ThenFilter = 'qty') or (ThenFilter = 'clear') then
            Look_SrcTPart(P, 'walk after second filter');
        if not TryShown_SrcTPart(P, Seen) then
            Observer.ObserveError('getfilter');
        Observer.Observe('getfilter', Seen);
        Seen := '';
        if not TryGoToKey_SrcTPart(P, Seen) then
            Observer.ObserveError('gotokey');
        Observer.Observe('gotokey', Seen);
        Look_SrcTPart(P, 'walk2');
        if not TryPeek_SrcTPart(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        if not TryClose_SrcTPart(P) then
            Observer.ObserveError('close');
    end;

    local procedure Look_Part(var P: TestPage "LT FSR Host"; Name: Text)
    var
        Walk: Text;
    begin
        if TryWalk_Part(P, Walk) then
            Observer.Observe(Name, Walk)
        else begin
            Observer.Observe(Name, Walk);
            Observer.ObserveError(Name);
        end;
    end;

    [TryFunction]
    local procedure TryWalk_Part(var P: TestPage "LT FSR Host"; var Walk: Text)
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

    [TryFunction]
    local procedure TryFilter_Part(var P: TestPage "LT FSR Host"; Component: Text; Quantity: Text)
    begin
        P.Lines.Filter.SetFilter("Component No.", Component);
        if Quantity <> '-' then
            P.Lines.Filter.SetFilter(Qty, Quantity);
    end;

    [TryFunction]
    local procedure TryQty_Part(var P: TestPage "LT FSR Host"; Quantity: Text)
    begin
        P.Lines.Filter.SetFilter(Qty, Quantity);
    end;

    [TryFunction]
    local procedure TryPeek_Part(var P: TestPage "LT FSR Host")
    begin
        P.Lines.Peek.Invoke();
    end;

    [TryFunction]
    local procedure TryClose_Part(var P: TestPage "LT FSR Host")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryGoToKey_Part(var P: TestPage "LT FSR Host"; var Answer: Text)
    begin
        Answer := Format(P.Lines.GoToKey('WHEEL'), 0, 9);
        Answer += ' ' + P.Lines.ComponentNo.Value;
    end;

    [TryFunction]
    local procedure TryShown_Part(var P: TestPage "LT FSR Host"; var Shown: Text)
    begin
        Shown := P.Lines.Filter.GetFilter("Component No.") + ';' + P.Lines.Filter.GetFilter(Qty);
    end;

    [TryFunction]
    local procedure TryHostPeek_Part(var P: TestPage "LT FSR Host")
    begin
        P.HostPeek.Invoke();
    end;

    [TryFunction]
    local procedure TryChange_Part_HOST(var P: TestPage "LT FSR Host")
    begin
        P.HostChange.Invoke();
    end;

    local procedure Run_Part_HOST(Op: Text; DoUpdate: Boolean; Component: Text; Quantity: Text; ThenFilter: Text; ArmRefresh: Boolean)
    var
        P: TestPage "LT FSR Host";
        Seen: Text;
    begin
        Initialize(Op, DoUpdate, 'HOST', ArmRefresh);
        if ThenFilter = 'hostupdfalse' then
            Ctl.SetHostUpdate(1);
        if ThenFilter = 'hostupdtrue' then
            Ctl.SetHostUpdate(2);
        P.OpenEdit();
        // 'armfirst': the trigger is armed before the test's filter. 'log after arm' shows whether it has run by then.
        if ThenFilter = 'armfirst' then begin
            if not TryChange_Part_HOST(P) then
                Observer.ObserveError('change');
            Observer.Observe('log after arm', Ctl.Log());
        end;
        if not TryFilter_Part(P, Component, Quantity) then
            Observer.ObserveError('filter');
        Look_Part(P, 'walk0');
        if ThenFilter <> 'armfirst' then
            if not TryChange_Part_HOST(P) then
                Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        // A second host action reads the part's Rec before the test calls the part again.
        if ThenFilter = 'hostpeek' then begin
            if not TryHostPeek_Part(P) then
                Observer.ObserveError('host peek');
            Observer.Observe('log after host peek', Ctl.Log());
        end;
        Look_Part(P, 'walk1');
        Observer.Observe('log after walk1', Ctl.Log());
        case ThenFilter of
            'qty':
                if not TryQty_Part(P, '1|2|3') then
                    Observer.ObserveError('second filter');
            'clear':
                if not TryFilter_Part(P, '', '-') then
                    Observer.ObserveError('second filter');
        end;
        if (ThenFilter = 'qty') or (ThenFilter = 'clear') then
            Look_Part(P, 'walk after second filter');
        if not TryShown_Part(P, Seen) then
            Observer.ObserveError('getfilter');
        Observer.Observe('getfilter', Seen);
        Seen := '';
        if not TryGoToKey_Part(P, Seen) then
            Observer.ObserveError('gotokey');
        Observer.Observe('gotokey', Seen);
        Look_Part(P, 'walk2');
        if not TryPeek_Part(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        if not TryClose_Part(P) then
            Observer.ObserveError('close');
    end;

    local procedure Look_TPart(var P: TestPage "LT FSR Temp Host"; Name: Text)
    var
        Walk: Text;
    begin
        if TryWalk_TPart(P, Walk) then
            Observer.Observe(Name, Walk)
        else begin
            Observer.Observe(Name, Walk);
            Observer.ObserveError(Name);
        end;
    end;

    [TryFunction]
    local procedure TryWalk_TPart(var P: TestPage "LT FSR Temp Host"; var Walk: Text)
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

    [TryFunction]
    local procedure TryFilter_TPart(var P: TestPage "LT FSR Temp Host"; Component: Text; Quantity: Text)
    begin
        P.Lines.Filter.SetFilter("Component No.", Component);
        if Quantity <> '-' then
            P.Lines.Filter.SetFilter(Qty, Quantity);
    end;

    [TryFunction]
    local procedure TryQty_TPart(var P: TestPage "LT FSR Temp Host"; Quantity: Text)
    begin
        P.Lines.Filter.SetFilter(Qty, Quantity);
    end;

    [TryFunction]
    local procedure TryPeek_TPart(var P: TestPage "LT FSR Temp Host")
    begin
        P.Lines.Peek.Invoke();
    end;

    [TryFunction]
    local procedure TryClose_TPart(var P: TestPage "LT FSR Temp Host")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryGoToKey_TPart(var P: TestPage "LT FSR Temp Host"; var Answer: Text)
    begin
        Answer := Format(P.Lines.GoToKey('WHEEL'), 0, 9);
        Answer += ' ' + P.Lines.ComponentNo.Value;
    end;

    [TryFunction]
    local procedure TryShown_TPart(var P: TestPage "LT FSR Temp Host"; var Shown: Text)
    begin
        Shown := P.Lines.Filter.GetFilter("Component No.") + ';' + P.Lines.Filter.GetFilter(Qty);
    end;

    [TryFunction]
    local procedure TryHostPeek_TPart(var P: TestPage "LT FSR Temp Host")
    begin
        P.HostPeek.Invoke();
    end;

    [TryFunction]
    local procedure TryChange_TPart_HOST(var P: TestPage "LT FSR Temp Host")
    begin
        P.HostChange.Invoke();
    end;

    local procedure Run_TPart_HOST(Op: Text; DoUpdate: Boolean; Component: Text; Quantity: Text; ThenFilter: Text; ArmRefresh: Boolean)
    var
        P: TestPage "LT FSR Temp Host";
        Seen: Text;
    begin
        Initialize(Op, DoUpdate, 'HOST', ArmRefresh);
        if ThenFilter = 'hostupdfalse' then
            Ctl.SetHostUpdate(1);
        if ThenFilter = 'hostupdtrue' then
            Ctl.SetHostUpdate(2);
        P.OpenEdit();
        // 'armfirst': the trigger is armed before the test's filter. 'log after arm' shows whether it has run by then.
        if ThenFilter = 'armfirst' then begin
            if not TryChange_TPart_HOST(P) then
                Observer.ObserveError('change');
            Observer.Observe('log after arm', Ctl.Log());
        end;
        if not TryFilter_TPart(P, Component, Quantity) then
            Observer.ObserveError('filter');
        Look_TPart(P, 'walk0');
        if ThenFilter <> 'armfirst' then
            if not TryChange_TPart_HOST(P) then
                Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        // A second host action reads the part's Rec before the test calls the part again.
        if ThenFilter = 'hostpeek' then begin
            if not TryHostPeek_TPart(P) then
                Observer.ObserveError('host peek');
            Observer.Observe('log after host peek', Ctl.Log());
        end;
        Look_TPart(P, 'walk1');
        Observer.Observe('log after walk1', Ctl.Log());
        case ThenFilter of
            'qty':
                if not TryQty_TPart(P, '1|2|3') then
                    Observer.ObserveError('second filter');
            'clear':
                if not TryFilter_TPart(P, '', '-') then
                    Observer.ObserveError('second filter');
        end;
        if (ThenFilter = 'qty') or (ThenFilter = 'clear') then
            Look_TPart(P, 'walk after second filter');
        if not TryShown_TPart(P, Seen) then
            Observer.ObserveError('getfilter');
        Observer.Observe('getfilter', Seen);
        Seen := '';
        if not TryGoToKey_TPart(P, Seen) then
            Observer.ObserveError('gotokey');
        Observer.Observe('gotokey', Seen);
        Look_TPart(P, 'walk2');
        if not TryPeek_TPart(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        if not TryClose_TPart(P) then
            Observer.ObserveError('close');
    end;

    [TryFunction]
    local procedure TryChange_TPart_PART(var P: TestPage "LT FSR Temp Host")
    begin
        P.Lines.Change.Invoke();
    end;

    local procedure Run_TPart_PART(Op: Text; DoUpdate: Boolean; Component: Text; Quantity: Text; ThenFilter: Text; ArmRefresh: Boolean)
    var
        P: TestPage "LT FSR Temp Host";
        Seen: Text;
    begin
        Initialize(Op, DoUpdate, 'PART', ArmRefresh);
        P.OpenEdit();
        // 'armfirst': the trigger is armed before the test's filter. 'log after arm' shows whether it has run by then.
        if ThenFilter = 'armfirst' then begin
            if not TryChange_TPart_PART(P) then
                Observer.ObserveError('change');
            Observer.Observe('log after arm', Ctl.Log());
        end;
        if not TryFilter_TPart(P, Component, Quantity) then
            Observer.ObserveError('filter');
        Look_TPart(P, 'walk0');
        if ThenFilter <> 'armfirst' then
            if not TryChange_TPart_PART(P) then
                Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        Look_TPart(P, 'walk1');
        Observer.Observe('log after walk1', Ctl.Log());
        case ThenFilter of
            'qty':
                if not TryQty_TPart(P, '1|2|3') then
                    Observer.ObserveError('second filter');
            'clear':
                if not TryFilter_TPart(P, '', '-') then
                    Observer.ObserveError('second filter');
        end;
        if (ThenFilter = 'qty') or (ThenFilter = 'clear') then
            Look_TPart(P, 'walk after second filter');
        if not TryShown_TPart(P, Seen) then
            Observer.ObserveError('getfilter');
        Observer.Observe('getfilter', Seen);
        Seen := '';
        if not TryGoToKey_TPart(P, Seen) then
            Observer.ObserveError('gotokey');
        Observer.Observe('gotokey', Seen);
        Look_TPart(P, 'walk2');
        if not TryPeek_TPart(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        if not TryClose_TPart(P) then
            Observer.ObserveError('close');
    end;

    local procedure Look_TrgList(var P: TestPage "LT FSR Trg List"; Name: Text)
    var
        Walk: Text;
    begin
        if TryWalk_TrgList(P, Walk) then
            Observer.Observe(Name, Walk)
        else begin
            Observer.Observe(Name, Walk);
            Observer.ObserveError(Name);
        end;
    end;

    [TryFunction]
    local procedure TryWalk_TrgList(var P: TestPage "LT FSR Trg List"; var Walk: Text)
    var
        Steps: Integer;
    begin
        if not P.First() then begin
            Walk := 'no first';
            exit;
        end;
        repeat
            Walk += P.ComponentNo.Value + '|';
            Steps += 1;
        until (Steps = 8) or (not P.Next());
    end;

    [TryFunction]
    local procedure TryFilter_TrgList(var P: TestPage "LT FSR Trg List"; Component: Text; Quantity: Text)
    begin
        P.Filter.SetFilter("Component No.", Component);
        if Quantity <> '-' then
            P.Filter.SetFilter(Qty, Quantity);
    end;

    [TryFunction]
    local procedure TryQty_TrgList(var P: TestPage "LT FSR Trg List"; Quantity: Text)
    begin
        P.Filter.SetFilter(Qty, Quantity);
    end;

    [TryFunction]
    local procedure TryPeek_TrgList(var P: TestPage "LT FSR Trg List")
    begin
        P.Peek.Invoke();
    end;

    [TryFunction]
    local procedure TryClose_TrgList(var P: TestPage "LT FSR Trg List")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryGoToKey_TrgList(var P: TestPage "LT FSR Trg List"; var Answer: Text)
    begin
        Answer := Format(P.GoToKey('WHEEL'), 0, 9);
        Answer += ' ' + P.ComponentNo.Value;
    end;

    [TryFunction]
    local procedure TryShown_TrgList(var P: TestPage "LT FSR Trg List"; var Shown: Text)
    begin
        Shown := P.Filter.GetFilter("Component No.") + ';' + P.Filter.GetFilter(Qty);
    end;

    [TryFunction]
    local procedure TryChange_TrgList_AGR(var P: TestPage "LT FSR Trg List")
    begin
        P.Arm.Invoke();
    end;

    local procedure Run_TrgList_AGR(Op: Text; DoUpdate: Boolean; Component: Text; Quantity: Text; ThenFilter: Text; ArmRefresh: Boolean)
    var
        P: TestPage "LT FSR Trg List";
        Seen: Text;
    begin
        Initialize(Op, DoUpdate, 'AGR', ArmRefresh);
        P.OpenEdit();
        // 'armfirst': the trigger is armed before the test's filter. 'log after arm' shows whether it has run by then.
        if ThenFilter = 'armfirst' then begin
            if not TryChange_TrgList_AGR(P) then
                Observer.ObserveError('change');
            Observer.Observe('log after arm', Ctl.Log());
        end;
        if not TryFilter_TrgList(P, Component, Quantity) then
            Observer.ObserveError('filter');
        Look_TrgList(P, 'walk0');
        if ThenFilter <> 'armfirst' then
            if not TryChange_TrgList_AGR(P) then
                Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        Look_TrgList(P, 'walk1');
        Observer.Observe('log after walk1', Ctl.Log());
        case ThenFilter of
            'qty':
                if not TryQty_TrgList(P, '1|2|3') then
                    Observer.ObserveError('second filter');
            'clear':
                if not TryFilter_TrgList(P, '', '-') then
                    Observer.ObserveError('second filter');
        end;
        if (ThenFilter = 'qty') or (ThenFilter = 'clear') then
            Look_TrgList(P, 'walk after second filter');
        if not TryShown_TrgList(P, Seen) then
            Observer.ObserveError('getfilter');
        Observer.Observe('getfilter', Seen);
        Seen := '';
        if not TryGoToKey_TrgList(P, Seen) then
            Observer.ObserveError('gotokey');
        Observer.Observe('gotokey', Seen);
        Look_TrgList(P, 'walk2');
        if not TryPeek_TrgList(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        if not TryClose_TrgList(P) then
            Observer.ObserveError('close');
    end;

    [TryFunction]
    local procedure TryChange_TrgList_FIND(var P: TestPage "LT FSR Trg List")
    begin
        P.Arm.Invoke();
    end;

    local procedure Run_TrgList_FIND(Op: Text; DoUpdate: Boolean; Component: Text; Quantity: Text; ThenFilter: Text; ArmRefresh: Boolean)
    var
        P: TestPage "LT FSR Trg List";
        Seen: Text;
    begin
        Initialize(Op, DoUpdate, 'FIND', ArmRefresh);
        P.OpenEdit();
        // 'armfirst': the trigger is armed before the test's filter. 'log after arm' shows whether it has run by then.
        if ThenFilter = 'armfirst' then begin
            if not TryChange_TrgList_FIND(P) then
                Observer.ObserveError('change');
            Observer.Observe('log after arm', Ctl.Log());
        end;
        if not TryFilter_TrgList(P, Component, Quantity) then
            Observer.ObserveError('filter');
        Look_TrgList(P, 'walk0');
        if ThenFilter <> 'armfirst' then
            if not TryChange_TrgList_FIND(P) then
                Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        Look_TrgList(P, 'walk1');
        Observer.Observe('log after walk1', Ctl.Log());
        case ThenFilter of
            'qty':
                if not TryQty_TrgList(P, '1|2|3') then
                    Observer.ObserveError('second filter');
            'clear':
                if not TryFilter_TrgList(P, '', '-') then
                    Observer.ObserveError('second filter');
        end;
        if (ThenFilter = 'qty') or (ThenFilter = 'clear') then
            Look_TrgList(P, 'walk after second filter');
        if not TryShown_TrgList(P, Seen) then
            Observer.ObserveError('getfilter');
        Observer.Observe('getfilter', Seen);
        Seen := '';
        if not TryGoToKey_TrgList(P, Seen) then
            Observer.ObserveError('gotokey');
        Observer.Observe('gotokey', Seen);
        Look_TrgList(P, 'walk2');
        if not TryPeek_TrgList(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        if not TryClose_TrgList(P) then
            Observer.ObserveError('close');
    end;

    local procedure Look_TrgPart(var P: TestPage "LT FSR Trg Host"; Name: Text)
    var
        Walk: Text;
    begin
        if TryWalk_TrgPart(P, Walk) then
            Observer.Observe(Name, Walk)
        else begin
            Observer.Observe(Name, Walk);
            Observer.ObserveError(Name);
        end;
    end;

    [TryFunction]
    local procedure TryWalk_TrgPart(var P: TestPage "LT FSR Trg Host"; var Walk: Text)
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

    [TryFunction]
    local procedure TryFilter_TrgPart(var P: TestPage "LT FSR Trg Host"; Component: Text; Quantity: Text)
    begin
        P.Lines.Filter.SetFilter("Component No.", Component);
        if Quantity <> '-' then
            P.Lines.Filter.SetFilter(Qty, Quantity);
    end;

    [TryFunction]
    local procedure TryQty_TrgPart(var P: TestPage "LT FSR Trg Host"; Quantity: Text)
    begin
        P.Lines.Filter.SetFilter(Qty, Quantity);
    end;

    [TryFunction]
    local procedure TryPeek_TrgPart(var P: TestPage "LT FSR Trg Host")
    begin
        P.Lines.Peek.Invoke();
    end;

    [TryFunction]
    local procedure TryClose_TrgPart(var P: TestPage "LT FSR Trg Host")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryGoToKey_TrgPart(var P: TestPage "LT FSR Trg Host"; var Answer: Text)
    begin
        Answer := Format(P.Lines.GoToKey('WHEEL'), 0, 9);
        Answer += ' ' + P.Lines.ComponentNo.Value;
    end;

    [TryFunction]
    local procedure TryShown_TrgPart(var P: TestPage "LT FSR Trg Host"; var Shown: Text)
    begin
        Shown := P.Lines.Filter.GetFilter("Component No.") + ';' + P.Lines.Filter.GetFilter(Qty);
    end;

    [TryFunction]
    local procedure TryChange_TrgPart_AGR(var P: TestPage "LT FSR Trg Host")
    begin
        P.Lines.Arm.Invoke();
    end;

    local procedure Run_TrgPart_AGR(Op: Text; DoUpdate: Boolean; Component: Text; Quantity: Text; ThenFilter: Text; ArmRefresh: Boolean)
    var
        P: TestPage "LT FSR Trg Host";
        Seen: Text;
    begin
        Initialize(Op, DoUpdate, 'AGR', ArmRefresh);
        P.OpenEdit();
        // 'armfirst': the trigger is armed before the test's filter. 'log after arm' shows whether it has run by then.
        if ThenFilter = 'armfirst' then begin
            if not TryChange_TrgPart_AGR(P) then
                Observer.ObserveError('change');
            Observer.Observe('log after arm', Ctl.Log());
        end;
        if not TryFilter_TrgPart(P, Component, Quantity) then
            Observer.ObserveError('filter');
        Look_TrgPart(P, 'walk0');
        if ThenFilter <> 'armfirst' then
            if not TryChange_TrgPart_AGR(P) then
                Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        Look_TrgPart(P, 'walk1');
        Observer.Observe('log after walk1', Ctl.Log());
        case ThenFilter of
            'qty':
                if not TryQty_TrgPart(P, '1|2|3') then
                    Observer.ObserveError('second filter');
            'clear':
                if not TryFilter_TrgPart(P, '', '-') then
                    Observer.ObserveError('second filter');
        end;
        if (ThenFilter = 'qty') or (ThenFilter = 'clear') then
            Look_TrgPart(P, 'walk after second filter');
        if not TryShown_TrgPart(P, Seen) then
            Observer.ObserveError('getfilter');
        Observer.Observe('getfilter', Seen);
        Seen := '';
        if not TryGoToKey_TrgPart(P, Seen) then
            Observer.ObserveError('gotokey');
        Observer.Observe('gotokey', Seen);
        Look_TrgPart(P, 'walk2');
        if not TryPeek_TrgPart(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        if not TryClose_TrgPart(P) then
            Observer.ObserveError('close');
    end;

    [TryFunction]
    local procedure TryChange_TrgPart_FIND(var P: TestPage "LT FSR Trg Host")
    begin
        P.Lines.Arm.Invoke();
    end;

    local procedure Run_TrgPart_FIND(Op: Text; DoUpdate: Boolean; Component: Text; Quantity: Text; ThenFilter: Text; ArmRefresh: Boolean)
    var
        P: TestPage "LT FSR Trg Host";
        Seen: Text;
    begin
        Initialize(Op, DoUpdate, 'FIND', ArmRefresh);
        P.OpenEdit();
        // 'armfirst': the trigger is armed before the test's filter. 'log after arm' shows whether it has run by then.
        if ThenFilter = 'armfirst' then begin
            if not TryChange_TrgPart_FIND(P) then
                Observer.ObserveError('change');
            Observer.Observe('log after arm', Ctl.Log());
        end;
        if not TryFilter_TrgPart(P, Component, Quantity) then
            Observer.ObserveError('filter');
        Look_TrgPart(P, 'walk0');
        if ThenFilter <> 'armfirst' then
            if not TryChange_TrgPart_FIND(P) then
                Observer.ObserveError('change');
        Observer.Observe('log after change', Ctl.Log());
        Look_TrgPart(P, 'walk1');
        Observer.Observe('log after walk1', Ctl.Log());
        case ThenFilter of
            'qty':
                if not TryQty_TrgPart(P, '1|2|3') then
                    Observer.ObserveError('second filter');
            'clear':
                if not TryFilter_TrgPart(P, '', '-') then
                    Observer.ObserveError('second filter');
        end;
        if (ThenFilter = 'qty') or (ThenFilter = 'clear') then
            Look_TrgPart(P, 'walk after second filter');
        if not TryShown_TrgPart(P, Seen) then
            Observer.ObserveError('getfilter');
        Observer.Observe('getfilter', Seen);
        Seen := '';
        if not TryGoToKey_TrgPart(P, Seen) then
            Observer.ObserveError('gotokey');
        Observer.Observe('gotokey', Seen);
        Look_TrgPart(P, 'walk2');
        if not TryPeek_TrgPart(P) then
            Observer.ObserveError('peek');
        Observer.Observe('rec', Ctl.Log());
        if not TryClose_TrgPart(P) then
            Observer.ObserveError('close');
    end;

    [Test]
    procedure List_One_Nothing_OwnAction_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_List_OWN('none', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure List_One_Nothing_OwnAction_Update_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_List_OWN('none', true, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure List_One_Reset_OwnAction_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_List_OWN('reset', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure List_One_Reset_OwnAction_Update_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_List_OWN('reset', true, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure List_One_SetRangeClear_OwnAction_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_List_OWN('clear', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure List_One_SetRangeClear_OwnAction_Update_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_List_OWN('clear', true, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure List_One_SetRangeOther_OwnAction_ShowsWheel()
    // CLAIM: the part or page then shows WHEEL, WHEEL; TestPage Filter.GetFilter answers 'WHEEL;'.
    begin
        Run_List_OWN('other', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('walk1', 'WHEEL|WHEEL|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('getfilter', 'WHEEL;');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'WHEEL|WHEEL|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] peek [WHEEL;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure List_One_SetRangeOther_OwnAction_Update_ShowsWheel()
    // CLAIM: the part or page then shows WHEEL, WHEEL; TestPage Filter.GetFilter answers 'WHEEL;'.
    begin
        Run_List_OWN('other', true, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('walk1', 'WHEEL|WHEEL|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('getfilter', 'WHEEL;');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'WHEEL|WHEEL|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] peek [WHEEL;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure List_One_FilterGroup2_OwnAction_ShowsSaddle()
    // CLAIM: the part or page then shows SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_List_OWN('group2', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=WHEEL|SADDLE;n=1] ');
        Observer.Expect('walk1', 'SADDLE||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=WHEEL|SADDLE;n=1] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false ');
        Observer.Expect('walk2', 'SADDLE||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=WHEEL|SADDLE;n=1] peek [SADDLE;;g2=WHEEL|SADDLE;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure List_One_FilterGroup2_OwnAction_Update_ShowsSaddle()
    // CLAIM: the part or page then shows SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_List_OWN('group2', true, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=WHEEL|SADDLE;n=1] ');
        Observer.Expect('walk1', 'SADDLE||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=WHEEL|SADDLE;n=1] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false ');
        Observer.Expect('walk2', 'SADDLE||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=WHEEL|SADDLE;n=1] peek [SADDLE;;g2=WHEEL|SADDLE;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure List_One_Copy_OwnAction_ShowsBlankLineAndAllRows()
    // CLAIM: the part or page then shows , BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_List_OWN('copy', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', '|BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', '|BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [;;g2=;n=5] ');
        Observer.Verify();
    end;

    [Test]
    procedure List_One_Copy_OwnAction_Update_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_List_OWN('copy', true, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure List_One_CopyFiltered_OwnAction_ShowsWheel()
    // CLAIM: the part or page then shows WHEEL, WHEEL; TestPage Filter.GetFilter answers 'WHEEL;'.
    begin
        Run_List_OWN('copyfiltered', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('walk1', 'WHEEL|WHEEL|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('getfilter', 'WHEEL;');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'WHEEL|WHEEL|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] peek [WHEEL;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure List_One_CopyFiltered_OwnAction_Update_ShowsWheel()
    // CLAIM: the part or page then shows WHEEL, WHEEL; TestPage Filter.GetFilter answers 'WHEEL;'.
    begin
        Run_List_OWN('copyfiltered', true, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('walk1', 'WHEEL|WHEEL|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('getfilter', 'WHEEL;');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'WHEEL|WHEEL|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] peek [WHEEL;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TPart_One_Nothing_HostAction_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_TPart_HOST('none', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TPart_One_Nothing_HostAction_Update_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_TPart_HOST('none', true, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TPart_One_Reset_HostAction_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_TPart_HOST('reset', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TPart_One_Reset_HostAction_Update_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_TPart_HOST('reset', true, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure TPart_One_SetRangeClear_HostAction_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_TPart_HOST('clear', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TPart_One_SetRangeClear_HostAction_Update_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_TPart_HOST('clear', true, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure TPart_One_SetRangeOther_HostAction_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_TPart_HOST('other', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TPart_One_SetRangeOther_HostAction_Update_ShowsWheel()
    // CLAIM: the part or page then shows WHEEL, WHEEL; TestPage Filter.GetFilter answers 'WHEEL;'.
    begin
        Run_TPart_HOST('other', true, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('walk1', 'WHEEL|WHEEL|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('getfilter', 'WHEEL;');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'WHEEL|WHEEL|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] peek [WHEEL;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TPart_One_FilterGroup2_HostAction_ShowsSaddle()
    // CLAIM: the part or page then shows SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_TPart_HOST('group2', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=WHEEL|SADDLE;n=1] ');
        Observer.Expect('walk1', 'SADDLE||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=WHEEL|SADDLE;n=1] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false ');
        Observer.Expect('walk2', 'SADDLE||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=WHEEL|SADDLE;n=1] peek [SADDLE;;g2=WHEEL|SADDLE;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TPart_One_FilterGroup2_HostAction_Update_ShowsSaddle()
    // CLAIM: the part or page then shows SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_TPart_HOST('group2', true, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=WHEEL|SADDLE;n=1] ');
        Observer.Expect('walk1', 'SADDLE||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=WHEEL|SADDLE;n=1] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false ');
        Observer.Expect('walk2', 'SADDLE||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=WHEEL|SADDLE;n=1] peek [SADDLE;;g2=WHEEL|SADDLE;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TPart_One_Copy_HostAction_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_TPart_HOST('copy', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TPart_One_Copy_HostAction_Update_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_TPart_HOST('copy', true, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure TPart_One_CopyFiltered_HostAction_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_TPart_HOST('copyfiltered', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TPart_One_CopyFiltered_HostAction_Update_ShowsWheel()
    // CLAIM: the part or page then shows WHEEL, WHEEL; TestPage Filter.GetFilter answers 'WHEEL;'.
    begin
        Run_TPart_HOST('copyfiltered', true, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('walk1', 'WHEEL|WHEEL|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('getfilter', 'WHEEL;');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'WHEEL|WHEEL|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] peek [WHEEL;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TPart_One_Reset_PartAction_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_TPart_PART('reset', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure TPart_One_Reset_PartAction_Update_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_TPart_PART('reset', true, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure TPart_One_SetRangeOther_PartAction_ShowsWheel()
    // CLAIM: the part or page then shows WHEEL, WHEEL; TestPage Filter.GetFilter answers 'WHEEL;'.
    begin
        Run_TPart_PART('other', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('walk1', 'WHEEL|WHEEL|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('getfilter', 'WHEEL;');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'WHEEL|WHEEL|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] peek [WHEEL;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TPart_One_SetRangeOther_PartAction_Update_ShowsWheel()
    // CLAIM: the part or page then shows WHEEL, WHEEL; TestPage Filter.GetFilter answers 'WHEEL;'.
    begin
        Run_TPart_PART('other', true, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('walk1', 'WHEEL|WHEEL|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('getfilter', 'WHEEL;');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'WHEEL|WHEEL|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] peek [WHEEL;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgList_One_Nothing_OnAfterGetRecord_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_TrgList_AGR('none', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgList_One_Reset_OnAfterGetRecord_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_TrgList_AGR('reset', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgList_One_SetRangeClear_OnAfterGetRecord_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_TrgList_AGR('clear', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgList_One_SetRangeOther_OnAfterGetRecord_ShowsSaddleThenWheel()
    // CLAIM: the part or page then shows SADDLE, WHEEL, WHEEL; TestPage Filter.GetFilter answers 'WHEEL;'.
    begin
        Run_TrgList_AGR('other', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('walk1', 'SADDLE|WHEEL|WHEEL|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('getfilter', 'WHEEL;');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'SADDLE|WHEEL|WHEEL|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] peek [WHEEL;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgList_One_FilterGroup2_OnAfterGetRecord_ShowsSaddle()
    // CLAIM: the part or page then shows SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_TrgList_AGR('group2', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=WHEEL|SADDLE;n=1] ');
        Observer.Expect('walk1', 'SADDLE||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=WHEEL|SADDLE;n=1] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false ');
        Observer.Expect('walk2', 'SADDLE||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=WHEEL|SADDLE;n=1] peek [SADDLE;;g2=WHEEL|SADDLE;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgList_One_Copy_OnAfterGetRecord_ShowsBlankLineThenAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, , BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_TrgList_AGR('copy', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE||BELL|CHAIN|SADDLE|WHEEL|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE||BELL|CHAIN|SADDLE|WHEEL|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgList_One_Reset_OnAfterGetRecord_Update_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_TrgList_AGR('reset', true, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgList_One_Reset_OnAfterGetRecord_NoRefresh_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_TrgList_AGR('reset', false, 'SADDLE', '-', '', false);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgList_One_Nothing_OnFindRecord_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_TrgList_FIND('none', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgList_One_Reset_OnFindRecord_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_TrgList_FIND('reset', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgList_One_SetRangeClear_OnFindRecord_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_TrgList_FIND('clear', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgList_One_SetRangeOther_OnFindRecord_ShowsWheel()
    // CLAIM: the part or page then shows WHEEL, WHEEL; TestPage Filter.GetFilter answers 'WHEEL;'.
    begin
        Run_TrgList_FIND('other', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('walk1', 'WHEEL|WHEEL|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('getfilter', 'WHEEL;');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'WHEEL|WHEEL|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] peek [WHEEL;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgList_One_FilterGroup2_OnFindRecord_ShowsSaddle()
    // CLAIM: the part or page then shows SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_TrgList_FIND('group2', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=WHEEL|SADDLE;n=1] ');
        Observer.Expect('walk1', 'SADDLE||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=WHEEL|SADDLE;n=1] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false ');
        Observer.Expect('walk2', 'SADDLE||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=WHEEL|SADDLE;n=1] peek [SADDLE;;g2=WHEEL|SADDLE;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgList_One_Copy_OnFindRecord_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_TrgList_FIND('copy', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgList_One_Reset_OnFindRecord_Update_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_TrgList_FIND('reset', true, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgList_One_Reset_OnFindRecord_NoRefresh_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_TrgList_FIND('reset', false, 'SADDLE', '-', '', false);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgPart_One_Nothing_OnAfterGetRecord_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_TrgPart_AGR('none', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgPart_One_Reset_OnAfterGetRecord_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_TrgPart_AGR('reset', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgPart_One_SetRangeClear_OnAfterGetRecord_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_TrgPart_AGR('clear', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgPart_One_SetRangeOther_OnAfterGetRecord_ShowsSaddleThenWheel()
    // CLAIM: the part or page then shows SADDLE, WHEEL, WHEEL; TestPage Filter.GetFilter answers 'WHEEL;'.
    begin
        Run_TrgPart_AGR('other', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('walk1', 'SADDLE|WHEEL|WHEEL|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('getfilter', 'WHEEL;');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'SADDLE|WHEEL|WHEEL|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] peek [WHEEL;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgPart_One_FilterGroup2_OnAfterGetRecord_ShowsSaddle()
    // CLAIM: the part or page then shows SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_TrgPart_AGR('group2', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=WHEEL|SADDLE;n=1] ');
        Observer.Expect('walk1', 'SADDLE||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=WHEEL|SADDLE;n=1] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false ');
        Observer.Expect('walk2', 'SADDLE||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=WHEEL|SADDLE;n=1] peek [SADDLE;;g2=WHEEL|SADDLE;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgPart_One_Copy_OnAfterGetRecord_ShowsBlankLineThenAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, , BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_TrgPart_AGR('copy', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE||BELL|CHAIN|SADDLE|WHEEL|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE||BELL|CHAIN|SADDLE|WHEEL|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgPart_One_Reset_OnAfterGetRecord_Update_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_TrgPart_AGR('reset', true, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgPart_One_Reset_OnAfterGetRecord_NoRefresh_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_TrgPart_AGR('reset', false, 'SADDLE', '-', '', false);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgPart_One_Nothing_OnFindRecord_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_TrgPart_FIND('none', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgPart_One_Reset_OnFindRecord_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_TrgPart_FIND('reset', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgPart_One_SetRangeClear_OnFindRecord_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_TrgPart_FIND('clear', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgPart_One_SetRangeOther_OnFindRecord_ShowsWheel()
    // CLAIM: the part or page then shows WHEEL, WHEEL; TestPage Filter.GetFilter answers 'WHEEL;'.
    begin
        Run_TrgPart_FIND('other', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('walk1', 'WHEEL|WHEEL|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('getfilter', 'WHEEL;');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'WHEEL|WHEEL|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] peek [WHEEL;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgPart_One_FilterGroup2_OnFindRecord_ShowsSaddle()
    // CLAIM: the part or page then shows SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_TrgPart_FIND('group2', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=WHEEL|SADDLE;n=1] ');
        Observer.Expect('walk1', 'SADDLE||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=WHEEL|SADDLE;n=1] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false ');
        Observer.Expect('walk2', 'SADDLE||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=WHEEL|SADDLE;n=1] peek [SADDLE;;g2=WHEEL|SADDLE;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgPart_One_Copy_OnFindRecord_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_TrgPart_FIND('copy', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgPart_One_Reset_OnFindRecord_Update_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_TrgPart_FIND('reset', true, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgPart_One_Reset_OnFindRecord_NoRefresh_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_TrgPart_FIND('reset', false, 'SADDLE', '-', '', false);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure TList_One_Nothing_OwnAction_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_TList_OWN('none', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TList_One_Nothing_OwnAction_Update_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_TList_OWN('none', true, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TList_One_Reset_OwnAction_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_TList_OWN('reset', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure TList_One_Reset_OwnAction_Update_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_TList_OWN('reset', true, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure TList_One_SetRangeOther_OwnAction_ShowsWheel()
    // CLAIM: the part or page then shows WHEEL, WHEEL; TestPage Filter.GetFilter answers 'WHEEL;'.
    begin
        Run_TList_OWN('other', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('walk1', 'WHEEL|WHEEL|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('getfilter', 'WHEEL;');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'WHEEL|WHEEL|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] peek [WHEEL;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TList_One_SetRangeOther_OwnAction_Update_ShowsWheel()
    // CLAIM: the part or page then shows WHEEL, WHEEL; TestPage Filter.GetFilter answers 'WHEEL;'.
    begin
        Run_TList_OWN('other', true, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('walk1', 'WHEEL|WHEEL|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('getfilter', 'WHEEL;');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'WHEEL|WHEEL|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] peek [WHEEL;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure SrcPart_One_Nothing_HostAction_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_SrcPart_HOST('none', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure SrcPart_One_Nothing_HostAction_Update_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_SrcPart_HOST('none', true, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure SrcPart_One_Reset_HostAction_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_SrcPart_HOST('reset', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure SrcPart_One_Reset_HostAction_Update_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_SrcPart_HOST('reset', true, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure SrcPart_One_SetRangeOther_HostAction_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_SrcPart_HOST('other', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure SrcPart_One_SetRangeOther_HostAction_Update_ShowsWheel()
    // CLAIM: the part or page then shows WHEEL, WHEEL; TestPage Filter.GetFilter answers 'WHEEL;'.
    begin
        Run_SrcPart_HOST('other', true, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('walk1', 'WHEEL|WHEEL|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('getfilter', 'WHEEL;');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'WHEEL|WHEEL|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] peek [WHEEL;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure SrcTPart_One_Nothing_HostAction_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_SrcTPart_HOST('none', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure SrcTPart_One_Nothing_HostAction_Update_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_SrcTPart_HOST('none', true, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure SrcTPart_One_Reset_HostAction_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_SrcTPart_HOST('reset', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure SrcTPart_One_Reset_HostAction_Update_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_SrcTPart_HOST('reset', true, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure SrcTPart_One_SetRangeOther_HostAction_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_SrcTPart_HOST('other', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure SrcTPart_One_SetRangeOther_HostAction_Update_ShowsWheel()
    // CLAIM: the part or page then shows WHEEL, WHEEL; TestPage Filter.GetFilter answers 'WHEEL;'.
    begin
        Run_SrcTPart_HOST('other', true, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('walk1', 'WHEEL|WHEEL|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('getfilter', 'WHEEL;');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'WHEEL|WHEEL|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] peek [WHEEL;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure Part_One_Nothing_HostAction_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_Part_HOST('none', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure Part_One_Nothing_HostAction_Update_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_Part_HOST('none', true, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [SADDLE;;g2=;n=1] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure Part_One_Reset_HostAction_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_Part_HOST('reset', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure Part_One_Reset_HostAction_Update_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_Part_HOST('reset', true, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure Part_One_SetRangeOther_HostAction_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_Part_HOST('other', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure Part_One_SetRangeOther_HostAction_Update_ShowsWheel()
    // CLAIM: the part or page then shows WHEEL, WHEEL; TestPage Filter.GetFilter answers 'WHEEL;'.
    begin
        Run_Part_HOST('other', true, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('walk1', 'WHEEL|WHEEL|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('getfilter', 'WHEEL;');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'WHEEL|WHEEL|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] peek [WHEEL;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure SrcPart_One_Reset_PartAction_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_SrcPart_PART('reset', false, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure SrcPart_One_Reset_PartAction_Update_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_SrcPart_PART('reset', true, 'SADDLE', '-', '', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgList_One_Nothing_OnAfterGetRecord_ArmedBeforeFilter_NoRefresh_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_TrgList_AGR('none', false, 'SADDLE', '-', 'armfirst', false);
        Observer.Expect('log after arm', 'before [;;g2=;n=4] after [;;g2=;n=4] ');
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [;;g2=;n=4] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [;;g2=;n=4] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [;;g2=;n=4] after [;;g2=;n=4] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgList_One_Reset_OnAfterGetRecord_ArmedBeforeFilter_NoRefresh_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_TrgList_AGR('reset', false, 'SADDLE', '-', 'armfirst', false);
        Observer.Expect('log after arm', 'before [;;g2=;n=4] after [;;g2=;n=4] ');
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [;;g2=;n=4] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [;;g2=;n=4] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [;;g2=;n=4] after [;;g2=;n=4] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgList_One_SetRangeOther_OnAfterGetRecord_ArmedBeforeFilter_NoRefresh_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_TrgList_AGR('other', false, 'SADDLE', '-', 'armfirst', false);
        Observer.Expect('log after arm', 'before [;;g2=;n=4] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [;;g2=;n=4] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [;;g2=;n=4] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [;;g2=;n=4] after [WHEEL;;g2=;n=1] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgList_One_Nothing_OnFindRecord_ArmedBeforeFilter_NoRefresh_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_TrgList_FIND('none', false, 'SADDLE', '-', 'armfirst', false);
        Observer.Expect('log after arm', 'before [;;g2=;n=4] after [;;g2=;n=4] ');
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [;;g2=;n=4] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [;;g2=;n=4] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [;;g2=;n=4] after [;;g2=;n=4] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgList_One_Reset_OnFindRecord_ArmedBeforeFilter_NoRefresh_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_TrgList_FIND('reset', false, 'SADDLE', '-', 'armfirst', false);
        Observer.Expect('log after arm', 'before [;;g2=;n=4] after [;;g2=;n=4] ');
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [;;g2=;n=4] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [;;g2=;n=4] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [;;g2=;n=4] after [;;g2=;n=4] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgList_One_SetRangeOther_OnFindRecord_ArmedBeforeFilter_NoRefresh_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_TrgList_FIND('other', false, 'SADDLE', '-', 'armfirst', false);
        Observer.Expect('log after arm', 'before [;;g2=;n=4] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [;;g2=;n=4] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [;;g2=;n=4] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [;;g2=;n=4] after [WHEEL;;g2=;n=1] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgPart_One_Nothing_OnAfterGetRecord_ArmedBeforeFilter_NoRefresh_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_TrgPart_AGR('none', false, 'SADDLE', '-', 'armfirst', false);
        Observer.Expect('log after arm', 'before [;;g2=;n=4] after [;;g2=;n=4] ');
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [;;g2=;n=4] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [;;g2=;n=4] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [;;g2=;n=4] after [;;g2=;n=4] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgPart_One_Reset_OnAfterGetRecord_ArmedBeforeFilter_NoRefresh_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_TrgPart_AGR('reset', false, 'SADDLE', '-', 'armfirst', false);
        Observer.Expect('log after arm', 'before [;;g2=;n=4] after [;;g2=;n=4] ');
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [;;g2=;n=4] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [;;g2=;n=4] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [;;g2=;n=4] after [;;g2=;n=4] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgPart_One_SetRangeOther_OnAfterGetRecord_ArmedBeforeFilter_NoRefresh_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_TrgPart_AGR('other', false, 'SADDLE', '-', 'armfirst', false);
        Observer.Expect('log after arm', 'before [;;g2=;n=4] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [;;g2=;n=4] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [;;g2=;n=4] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [;;g2=;n=4] after [WHEEL;;g2=;n=1] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgPart_One_Nothing_OnFindRecord_ArmedBeforeFilter_NoRefresh_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_TrgPart_FIND('none', false, 'SADDLE', '-', 'armfirst', false);
        Observer.Expect('log after arm', 'before [;;g2=;n=4] after [;;g2=;n=4] ');
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [;;g2=;n=4] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [;;g2=;n=4] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [;;g2=;n=4] after [;;g2=;n=4] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgPart_One_Reset_OnFindRecord_ArmedBeforeFilter_NoRefresh_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_TrgPart_FIND('reset', false, 'SADDLE', '-', 'armfirst', false);
        Observer.Expect('log after arm', 'before [;;g2=;n=4] after [;;g2=;n=4] ');
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [;;g2=;n=4] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [;;g2=;n=4] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [;;g2=;n=4] after [;;g2=;n=4] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TrgPart_One_SetRangeOther_OnFindRecord_ArmedBeforeFilter_NoRefresh_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_TrgPart_FIND('other', false, 'SADDLE', '-', 'armfirst', false);
        Observer.Expect('log after arm', 'before [;;g2=;n=4] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [;;g2=;n=4] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [;;g2=;n=4] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [;;g2=;n=4] after [WHEEL;;g2=;n=1] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure List_Range_Nothing_OwnAction_ViewKept()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE; TestPage Filter.GetFilter answers 'BELL..SADDLE;'.
    begin
        Run_List_OWN('none', false, 'BELL..SADDLE', '-', '', true);
        Observer.Expect('walk0', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('log after change', 'before [BELL..SADDLE;;g2=;n=3] after [BELL..SADDLE;;g2=;n=3] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('log after walk1', 'before [BELL..SADDLE;;g2=;n=3] after [BELL..SADDLE;;g2=;n=3] ');
        Observer.Expect('getfilter', 'BELL..SADDLE;');
        Observer.Expect('gotokey', 'false ');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('rec', 'before [BELL..SADDLE;;g2=;n=3] after [BELL..SADDLE;;g2=;n=3] peek [BELL..SADDLE;;g2=;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure List_Range_Reset_OwnAction_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_List_OWN('reset', false, 'BELL..SADDLE', '-', '', true);
        Observer.Expect('walk0', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('log after change', 'before [BELL..SADDLE;;g2=;n=3] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [BELL..SADDLE;;g2=;n=3] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [BELL..SADDLE;;g2=;n=3] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure List_Range_SetRangeOther_OwnAction_ShowsWheel()
    // CLAIM: the part or page then shows WHEEL, WHEEL; TestPage Filter.GetFilter answers 'WHEEL;'.
    begin
        Run_List_OWN('other', false, 'BELL..SADDLE', '-', '', true);
        Observer.Expect('walk0', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('log after change', 'before [BELL..SADDLE;;g2=;n=3] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('walk1', 'WHEEL|WHEEL|');
        Observer.Expect('log after walk1', 'before [BELL..SADDLE;;g2=;n=3] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('getfilter', 'WHEEL;');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'WHEEL|WHEEL|');
        Observer.Expect('rec', 'before [BELL..SADDLE;;g2=;n=3] after [WHEEL;;g2=;n=1] peek [WHEEL;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure List_Range_FilterGroup2_OwnAction_ShowsSaddle()
    // CLAIM: the part or page then shows SADDLE; TestPage Filter.GetFilter answers 'BELL..SADDLE;'.
    begin
        Run_List_OWN('group2', false, 'BELL..SADDLE', '-', '', true);
        Observer.Expect('walk0', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('log after change', 'before [BELL..SADDLE;;g2=;n=3] after [BELL..SADDLE;;g2=WHEEL|SADDLE;n=1] ');
        Observer.Expect('walk1', 'SADDLE||');
        Observer.Expect('log after walk1', 'before [BELL..SADDLE;;g2=;n=3] after [BELL..SADDLE;;g2=WHEEL|SADDLE;n=1] ');
        Observer.Expect('getfilter', 'BELL..SADDLE;');
        Observer.Expect('gotokey', 'false ');
        Observer.Expect('walk2', 'SADDLE||');
        Observer.Expect('rec', 'before [BELL..SADDLE;;g2=;n=3] after [BELL..SADDLE;;g2=WHEEL|SADDLE;n=1] peek [BELL..SADDLE;;g2=WHEEL|SADDLE;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure List_Range_Reset_OwnAction_Update_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_List_OWN('reset', true, 'BELL..SADDLE', '-', '', true);
        Observer.Expect('walk0', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('log after change', 'before [BELL..SADDLE;;g2=;n=3] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [BELL..SADDLE;;g2=;n=3] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [BELL..SADDLE;;g2=;n=3] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure TPart_Range_Nothing_HostAction_ViewKept()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE; TestPage Filter.GetFilter answers 'BELL..SADDLE;'.
    begin
        Run_TPart_HOST('none', false, 'BELL..SADDLE', '-', '', true);
        Observer.Expect('walk0', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('log after change', 'before [BELL..SADDLE;;g2=;n=3] after [BELL..SADDLE;;g2=;n=3] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('log after walk1', 'before [BELL..SADDLE;;g2=;n=3] after [BELL..SADDLE;;g2=;n=3] ');
        Observer.Expect('getfilter', 'BELL..SADDLE;');
        Observer.Expect('gotokey', 'false ');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('rec', 'before [BELL..SADDLE;;g2=;n=3] after [BELL..SADDLE;;g2=;n=3] peek [BELL..SADDLE;;g2=;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure TPart_Range_Reset_HostAction_ViewKept()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE; TestPage Filter.GetFilter answers 'BELL..SADDLE;'.
    begin
        Run_TPart_HOST('reset', false, 'BELL..SADDLE', '-', '', true);
        Observer.Expect('walk0', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('log after change', 'before [BELL..SADDLE;;g2=;n=3] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('log after walk1', 'before [BELL..SADDLE;;g2=;n=3] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', 'BELL..SADDLE;');
        Observer.Expect('gotokey', 'false ');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('rec', 'before [BELL..SADDLE;;g2=;n=3] after [;;g2=;n=4] peek [BELL..SADDLE;;g2=;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure TPart_Range_SetRangeOther_HostAction_ViewKept()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE; TestPage Filter.GetFilter answers 'BELL..SADDLE;'.
    begin
        Run_TPart_HOST('other', false, 'BELL..SADDLE', '-', '', true);
        Observer.Expect('walk0', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('log after change', 'before [BELL..SADDLE;;g2=;n=3] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('log after walk1', 'before [BELL..SADDLE;;g2=;n=3] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('getfilter', 'BELL..SADDLE;');
        Observer.Expect('gotokey', 'false ');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('rec', 'before [BELL..SADDLE;;g2=;n=3] after [WHEEL;;g2=;n=1] peek [BELL..SADDLE;;g2=;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure TPart_Range_FilterGroup2_HostAction_ShowsSaddle()
    // CLAIM: the part or page then shows SADDLE; TestPage Filter.GetFilter answers 'BELL..SADDLE;'.
    begin
        Run_TPart_HOST('group2', false, 'BELL..SADDLE', '-', '', true);
        Observer.Expect('walk0', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('log after change', 'before [BELL..SADDLE;;g2=;n=3] after [BELL..SADDLE;;g2=WHEEL|SADDLE;n=1] ');
        Observer.Expect('walk1', 'SADDLE||');
        Observer.Expect('log after walk1', 'before [BELL..SADDLE;;g2=;n=3] after [BELL..SADDLE;;g2=WHEEL|SADDLE;n=1] ');
        Observer.Expect('getfilter', 'BELL..SADDLE;');
        Observer.Expect('gotokey', 'false ');
        Observer.Expect('walk2', 'SADDLE||');
        Observer.Expect('rec', 'before [BELL..SADDLE;;g2=;n=3] after [BELL..SADDLE;;g2=WHEEL|SADDLE;n=1] peek [BELL..SADDLE;;g2=WHEEL|SADDLE;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TPart_Range_Reset_HostAction_Update_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_TPart_HOST('reset', true, 'BELL..SADDLE', '-', '', true);
        Observer.Expect('walk0', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('log after change', 'before [BELL..SADDLE;;g2=;n=3] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [BELL..SADDLE;;g2=;n=3] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [BELL..SADDLE;;g2=;n=3] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure List_TwoFields_Nothing_OwnAction_ViewKept()
    // CLAIM: the part or page then shows CHAIN, SADDLE; TestPage Filter.GetFilter answers 'BELL..SADDLE;2|4'.
    begin
        Run_List_OWN('none', false, 'BELL..SADDLE', '2|4', '', true);
        Observer.Expect('walk0', 'CHAIN|SADDLE||');
        Observer.Expect('log after change', 'before [BELL..SADDLE;2|4;g2=;n=2] after [BELL..SADDLE;2|4;g2=;n=2] ');
        Observer.Expect('walk1', 'CHAIN|SADDLE||');
        Observer.Expect('log after walk1', 'before [BELL..SADDLE;2|4;g2=;n=2] after [BELL..SADDLE;2|4;g2=;n=2] ');
        Observer.Expect('getfilter', 'BELL..SADDLE;2|4');
        Observer.Expect('gotokey', 'false ');
        Observer.Expect('walk2', 'CHAIN|SADDLE||');
        Observer.Expect('rec', 'before [BELL..SADDLE;2|4;g2=;n=2] after [BELL..SADDLE;2|4;g2=;n=2] peek [BELL..SADDLE;2|4;g2=;n=2] ');
        Observer.Verify();
    end;

    [Test]
    procedure List_TwoFields_Reset_OwnAction_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_List_OWN('reset', false, 'BELL..SADDLE', '2|4', '', true);
        Observer.Expect('walk0', 'CHAIN|SADDLE||');
        Observer.Expect('log after change', 'before [BELL..SADDLE;2|4;g2=;n=2] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [BELL..SADDLE;2|4;g2=;n=2] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [BELL..SADDLE;2|4;g2=;n=2] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure List_TwoFields_SetRangeOther_OwnAction_ShowsNoRow()
    // CLAIM: the part or page then shows no row; TestPage Filter.GetFilter answers 'WHEEL;2|4'.
    begin
        Run_List_OWN('other', false, 'BELL..SADDLE', '2|4', '', true);
        Observer.Expect('walk0', 'CHAIN|SADDLE||');
        Observer.Expect('log after change', 'before [BELL..SADDLE;2|4;g2=;n=2] after [WHEEL;2|4;g2=;n=0] ');
        Observer.Expect('walk1', 'no first');
        Observer.Expect('log after walk1', 'before [BELL..SADDLE;2|4;g2=;n=2] after [WHEEL;2|4;g2=;n=0] ');
        Observer.Expect('getfilter', 'WHEEL;2|4');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'no first');
        Observer.Expect('rec', 'before [BELL..SADDLE;2|4;g2=;n=2] after [WHEEL;2|4;g2=;n=0] peek [WHEEL;2|4;g2=;n=0] ');
        Observer.Verify();
    end;

    [Test]
    procedure List_TwoFields_FilterGroup2_OwnAction_ShowsSaddle()
    // CLAIM: the part or page then shows SADDLE; TestPage Filter.GetFilter answers 'BELL..SADDLE;2|4'.
    begin
        Run_List_OWN('group2', false, 'BELL..SADDLE', '2|4', '', true);
        Observer.Expect('walk0', 'CHAIN|SADDLE||');
        Observer.Expect('log after change', 'before [BELL..SADDLE;2|4;g2=;n=2] after [BELL..SADDLE;2|4;g2=WHEEL|SADDLE;n=1] ');
        Observer.Expect('walk1', 'SADDLE||');
        Observer.Expect('log after walk1', 'before [BELL..SADDLE;2|4;g2=;n=2] after [BELL..SADDLE;2|4;g2=WHEEL|SADDLE;n=1] ');
        Observer.Expect('getfilter', 'BELL..SADDLE;2|4');
        Observer.Expect('gotokey', 'false ');
        Observer.Expect('walk2', 'SADDLE||');
        Observer.Expect('rec', 'before [BELL..SADDLE;2|4;g2=;n=2] after [BELL..SADDLE;2|4;g2=WHEEL|SADDLE;n=1] peek [BELL..SADDLE;2|4;g2=WHEEL|SADDLE;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure List_TwoFields_Reset_OwnAction_Update_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_List_OWN('reset', true, 'BELL..SADDLE', '2|4', '', true);
        Observer.Expect('walk0', 'CHAIN|SADDLE||');
        Observer.Expect('log after change', 'before [BELL..SADDLE;2|4;g2=;n=2] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [BELL..SADDLE;2|4;g2=;n=2] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [BELL..SADDLE;2|4;g2=;n=2] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure TPart_TwoFields_Nothing_HostAction_ViewKept()
    // CLAIM: the part or page then shows CHAIN, SADDLE; TestPage Filter.GetFilter answers 'BELL..SADDLE;2|4'.
    begin
        Run_TPart_HOST('none', false, 'BELL..SADDLE', '2|4', '', true);
        Observer.Expect('walk0', 'CHAIN|SADDLE||');
        Observer.Expect('log after change', 'before [BELL..SADDLE;2|4;g2=;n=2] after [BELL..SADDLE;2|4;g2=;n=2] ');
        Observer.Expect('walk1', 'CHAIN|SADDLE||');
        Observer.Expect('log after walk1', 'before [BELL..SADDLE;2|4;g2=;n=2] after [BELL..SADDLE;2|4;g2=;n=2] ');
        Observer.Expect('getfilter', 'BELL..SADDLE;2|4');
        Observer.Expect('gotokey', 'false ');
        Observer.Expect('walk2', 'CHAIN|SADDLE||');
        Observer.Expect('rec', 'before [BELL..SADDLE;2|4;g2=;n=2] after [BELL..SADDLE;2|4;g2=;n=2] peek [BELL..SADDLE;2|4;g2=;n=2] ');
        Observer.Verify();
    end;

    [Test]
    procedure TPart_TwoFields_Reset_HostAction_ViewKept()
    // CLAIM: the part or page then shows CHAIN, SADDLE; TestPage Filter.GetFilter answers 'BELL..SADDLE;2|4'.
    begin
        Run_TPart_HOST('reset', false, 'BELL..SADDLE', '2|4', '', true);
        Observer.Expect('walk0', 'CHAIN|SADDLE||');
        Observer.Expect('log after change', 'before [BELL..SADDLE;2|4;g2=;n=2] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'CHAIN|SADDLE||');
        Observer.Expect('log after walk1', 'before [BELL..SADDLE;2|4;g2=;n=2] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', 'BELL..SADDLE;2|4');
        Observer.Expect('gotokey', 'false ');
        Observer.Expect('walk2', 'CHAIN|SADDLE||');
        Observer.Expect('rec', 'before [BELL..SADDLE;2|4;g2=;n=2] after [;;g2=;n=4] peek [BELL..SADDLE;2|4;g2=;n=2] ');
        Observer.Verify();
    end;

    [Test]
    procedure TPart_TwoFields_SetRangeOther_HostAction_ViewKept()
    // CLAIM: the part or page then shows CHAIN, SADDLE; TestPage Filter.GetFilter answers 'BELL..SADDLE;2|4'.
    begin
        Run_TPart_HOST('other', false, 'BELL..SADDLE', '2|4', '', true);
        Observer.Expect('walk0', 'CHAIN|SADDLE||');
        Observer.Expect('log after change', 'before [BELL..SADDLE;2|4;g2=;n=2] after [WHEEL;2|4;g2=;n=0] ');
        Observer.Expect('walk1', 'CHAIN|SADDLE||');
        Observer.Expect('log after walk1', 'before [BELL..SADDLE;2|4;g2=;n=2] after [WHEEL;2|4;g2=;n=0] ');
        Observer.Expect('getfilter', 'BELL..SADDLE;2|4');
        Observer.Expect('gotokey', 'false ');
        Observer.Expect('walk2', 'CHAIN|SADDLE||');
        Observer.Expect('rec', 'before [BELL..SADDLE;2|4;g2=;n=2] after [WHEEL;2|4;g2=;n=0] peek [BELL..SADDLE;2|4;g2=;n=2] ');
        Observer.Verify();
    end;

    [Test]
    procedure TPart_TwoFields_FilterGroup2_HostAction_ShowsSaddle()
    // CLAIM: the part or page then shows SADDLE; TestPage Filter.GetFilter answers 'BELL..SADDLE;2|4'.
    begin
        Run_TPart_HOST('group2', false, 'BELL..SADDLE', '2|4', '', true);
        Observer.Expect('walk0', 'CHAIN|SADDLE||');
        Observer.Expect('log after change', 'before [BELL..SADDLE;2|4;g2=;n=2] after [BELL..SADDLE;2|4;g2=WHEEL|SADDLE;n=1] ');
        Observer.Expect('walk1', 'SADDLE||');
        Observer.Expect('log after walk1', 'before [BELL..SADDLE;2|4;g2=;n=2] after [BELL..SADDLE;2|4;g2=WHEEL|SADDLE;n=1] ');
        Observer.Expect('getfilter', 'BELL..SADDLE;2|4');
        Observer.Expect('gotokey', 'false ');
        Observer.Expect('walk2', 'SADDLE||');
        Observer.Expect('rec', 'before [BELL..SADDLE;2|4;g2=;n=2] after [BELL..SADDLE;2|4;g2=WHEEL|SADDLE;n=1] peek [BELL..SADDLE;2|4;g2=WHEEL|SADDLE;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TPart_TwoFields_Reset_HostAction_Update_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_TPart_HOST('reset', true, 'BELL..SADDLE', '2|4', '', true);
        Observer.Expect('walk0', 'CHAIN|SADDLE||');
        Observer.Expect('log after change', 'before [BELL..SADDLE;2|4;g2=;n=2] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [BELL..SADDLE;2|4;g2=;n=2] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [BELL..SADDLE;2|4;g2=;n=2] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure List_One_Reset_OwnAction_ThenQty_ShowsAllButQtyFour()
    // CLAIM: the part or page then shows BELL, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';1|2|3'.
    begin
        Run_List_OWN('reset', false, 'SADDLE', '-', 'qty', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk after second filter', 'BELL|SADDLE|WHEEL||');
        Observer.Expect('getfilter', ';1|2|3');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [;1|2|3;g2=;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure List_One_Reset_OwnAction_ThenClear_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_List_OWN('reset', false, 'SADDLE', '-', 'clear', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk after second filter', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure TPart_One_Reset_HostAction_ThenQty_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;1|2|3'.
    begin
        Run_TPart_HOST('reset', false, 'SADDLE', '-', 'qty', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk after second filter', 'SADDLE|SADDLE|');
        Observer.Expect('getfilter', 'SADDLE;1|2|3');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [SADDLE;1|2|3;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TPart_One_Reset_HostAction_ThenClear_ShowsAllRows()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE, WHEEL; TestPage Filter.GetFilter answers ';'.
    begin
        Run_TPart_HOST('reset', false, 'SADDLE', '-', 'clear', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk after second filter', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('getfilter', ';');
        Observer.Expect('gotokey', 'true WHEEL');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE|WHEEL||');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [;;g2=;n=4] ');
        Observer.Verify();
    end;

    [Test]
    procedure TPart_One_Reset_HostAction_HostUpdateFalse_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_TPart_HOST('reset', false, 'SADDLE', '-', 'hostupdfalse', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TPart_One_Reset_HostAction_HostUpdateTrue_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_TPart_HOST('reset', false, 'SADDLE', '-', 'hostupdtrue', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TPart_One_Reset_HostAction_ThenHostPeek_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_TPart_HOST('reset', false, 'SADDLE', '-', 'hostpeek', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('log after host peek', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [SADDLE;;g2=;n=1] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [SADDLE;;g2=;n=1] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [SADDLE;;g2=;n=1] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TPart_One_SetRangeOther_HostAction_HostUpdateFalse_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_TPart_HOST('other', false, 'SADDLE', '-', 'hostupdfalse', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TPart_One_SetRangeOther_HostAction_HostUpdateTrue_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_TPart_HOST('other', false, 'SADDLE', '-', 'hostupdtrue', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TPart_One_SetRangeOther_HostAction_ThenHostPeek_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_TPart_HOST('other', false, 'SADDLE', '-', 'hostpeek', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('log after host peek', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] peek [SADDLE;;g2=;n=1] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] peek [SADDLE;;g2=;n=1] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] peek [SADDLE;;g2=;n=1] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure TPart_Range_SetRangeQty_HostAction_ViewKept()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE; TestPage Filter.GetFilter answers 'BELL..SADDLE;'.
    begin
        Run_TPart_HOST('qty', false, 'BELL..SADDLE', '-', '', true);
        Observer.Expect('walk0', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('log after change', 'before [BELL..SADDLE;;g2=;n=3] after [BELL..SADDLE;2..3;g2=;n=2] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('log after walk1', 'before [BELL..SADDLE;;g2=;n=3] after [BELL..SADDLE;2..3;g2=;n=2] ');
        Observer.Expect('getfilter', 'BELL..SADDLE;');
        Observer.Expect('gotokey', 'false ');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('rec', 'before [BELL..SADDLE;;g2=;n=3] after [BELL..SADDLE;2..3;g2=;n=2] peek [BELL..SADDLE;;g2=;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure TPart_Range_SetRangeQty_HostAction_Update_ShowsBellAndSaddle()
    // CLAIM: the part or page then shows BELL, SADDLE; TestPage Filter.GetFilter answers 'BELL..SADDLE;2..3'.
    begin
        Run_TPart_HOST('qty', true, 'BELL..SADDLE', '-', '', true);
        Observer.Expect('walk0', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('log after change', 'before [BELL..SADDLE;;g2=;n=3] after [BELL..SADDLE;2..3;g2=;n=2] ');
        Observer.Expect('walk1', 'BELL|SADDLE||');
        Observer.Expect('log after walk1', 'before [BELL..SADDLE;;g2=;n=3] after [BELL..SADDLE;2..3;g2=;n=2] ');
        Observer.Expect('getfilter', 'BELL..SADDLE;2..3');
        Observer.Expect('gotokey', 'false ');
        Observer.Expect('walk2', 'BELL|SADDLE||');
        Observer.Expect('rec', 'before [BELL..SADDLE;;g2=;n=3] after [BELL..SADDLE;2..3;g2=;n=2] peek [BELL..SADDLE;2..3;g2=;n=2] ');
        Observer.Verify();
    end;

    [Test]
    procedure SrcPart_One_Reset_HostAction_HostUpdateFalse_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_SrcPart_HOST('reset', false, 'SADDLE', '-', 'hostupdfalse', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure SrcPart_One_Reset_HostAction_HostUpdateTrue_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_SrcPart_HOST('reset', false, 'SADDLE', '-', 'hostupdtrue', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure SrcPart_One_Reset_HostAction_ThenHostPeek_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_SrcPart_HOST('reset', false, 'SADDLE', '-', 'hostpeek', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] ');
        Observer.Expect('log after host peek', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [SADDLE;;g2=;n=1] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [SADDLE;;g2=;n=1] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [;;g2=;n=4] peek [SADDLE;;g2=;n=1] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure SrcPart_One_SetRangeOther_HostAction_HostUpdateFalse_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_SrcPart_HOST('other', false, 'SADDLE', '-', 'hostupdfalse', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure SrcPart_One_SetRangeOther_HostAction_HostUpdateTrue_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_SrcPart_HOST('other', false, 'SADDLE', '-', 'hostupdtrue', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure SrcPart_One_SetRangeOther_HostAction_ThenHostPeek_ViewKept()
    // CLAIM: the part or page then shows SADDLE, SADDLE; TestPage Filter.GetFilter answers 'SADDLE;'.
    begin
        Run_SrcPart_HOST('other', false, 'SADDLE', '-', 'hostpeek', true);
        Observer.Expect('walk0', 'SADDLE|SADDLE|');
        Observer.Expect('log after change', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] ');
        Observer.Expect('log after host peek', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] peek [SADDLE;;g2=;n=1] ');
        Observer.Expect('walk1', 'SADDLE|SADDLE|');
        Observer.Expect('log after walk1', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] peek [SADDLE;;g2=;n=1] ');
        Observer.Expect('getfilter', 'SADDLE;');
        Observer.Expect('gotokey', 'false SADDLE');
        Observer.Expect('walk2', 'SADDLE|SADDLE|');
        Observer.Expect('rec', 'before [SADDLE;;g2=;n=1] after [WHEEL;;g2=;n=1] peek [SADDLE;;g2=;n=1] peek [SADDLE;;g2=;n=1] ');
        Observer.Verify();
    end;

    [Test]
    procedure SrcPart_Range_SetRangeQty_HostAction_ViewKept()
    // CLAIM: the part or page then shows BELL, CHAIN, SADDLE; TestPage Filter.GetFilter answers 'BELL..SADDLE;'.
    begin
        Run_SrcPart_HOST('qty', false, 'BELL..SADDLE', '-', '', true);
        Observer.Expect('walk0', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('log after change', 'before [BELL..SADDLE;;g2=;n=3] after [BELL..SADDLE;2..3;g2=;n=2] ');
        Observer.Expect('walk1', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('log after walk1', 'before [BELL..SADDLE;;g2=;n=3] after [BELL..SADDLE;2..3;g2=;n=2] ');
        Observer.Expect('getfilter', 'BELL..SADDLE;');
        Observer.Expect('gotokey', 'false ');
        Observer.Expect('walk2', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('rec', 'before [BELL..SADDLE;;g2=;n=3] after [BELL..SADDLE;2..3;g2=;n=2] peek [BELL..SADDLE;;g2=;n=3] ');
        Observer.Verify();
    end;

    [Test]
    procedure SrcPart_Range_SetRangeQty_HostAction_Update_ShowsBellAndSaddle()
    // CLAIM: the part or page then shows BELL, SADDLE; TestPage Filter.GetFilter answers 'BELL..SADDLE;2..3'.
    begin
        Run_SrcPart_HOST('qty', true, 'BELL..SADDLE', '-', '', true);
        Observer.Expect('walk0', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('log after change', 'before [BELL..SADDLE;;g2=;n=3] after [BELL..SADDLE;2..3;g2=;n=2] ');
        Observer.Expect('walk1', 'BELL|SADDLE||');
        Observer.Expect('log after walk1', 'before [BELL..SADDLE;;g2=;n=3] after [BELL..SADDLE;2..3;g2=;n=2] ');
        Observer.Expect('getfilter', 'BELL..SADDLE;2..3');
        Observer.Expect('gotokey', 'false ');
        Observer.Expect('walk2', 'BELL|SADDLE||');
        Observer.Expect('rec', 'before [BELL..SADDLE;;g2=;n=3] after [BELL..SADDLE;2..3;g2=;n=2] peek [BELL..SADDLE;2..3;g2=;n=2] ');
        Observer.Verify();
    end;

    [Test]
    procedure List_Range_SetRangeQty_OwnAction_ShowsBellAndSaddle()
    // CLAIM: the part or page then shows BELL, SADDLE; TestPage Filter.GetFilter answers 'BELL..SADDLE;2..3'.
    begin
        Run_List_OWN('qty', false, 'BELL..SADDLE', '-', '', true);
        Observer.Expect('walk0', 'BELL|CHAIN|SADDLE||');
        Observer.Expect('log after change', 'before [BELL..SADDLE;;g2=;n=3] after [BELL..SADDLE;2..3;g2=;n=2] ');
        Observer.Expect('walk1', 'BELL|SADDLE||');
        Observer.Expect('log after walk1', 'before [BELL..SADDLE;;g2=;n=3] after [BELL..SADDLE;2..3;g2=;n=2] ');
        Observer.Expect('getfilter', 'BELL..SADDLE;2..3');
        Observer.Expect('gotokey', 'false ');
        Observer.Expect('walk2', 'BELL|SADDLE||');
        Observer.Expect('rec', 'before [BELL..SADDLE;;g2=;n=3] after [BELL..SADDLE;2..3;g2=;n=2] peek [BELL..SADDLE;2..3;g2=;n=2] ');
        Observer.Verify();
    end;
}
