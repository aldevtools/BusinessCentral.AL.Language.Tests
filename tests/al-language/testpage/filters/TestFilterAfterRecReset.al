// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
//
// What a filter the test set on a page (or on a part) does after page code changed the filters of Rec (al-runner 11805).
// Every cell: filter, walk, the change, walk, TestPage Filter.GetFilter, GoToKey('WHEEL'), walk, then an action that reads
// Rec's filters. The page code records Rec's filters and row count before and after its change.
// Observe round: the values are not asserted yet.

codeunit 69861 "LT FSR Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Ctl: Codeunit "LT FSR Ctl";

    local procedure Initialize(Op: Text; DoUpdate: Boolean; Place: Text)
    var
        Row: Record "LT FSR Row";
        Head: Record "LT FSR Head";
    begin
        Observer.Discard();
        Row.DeleteAll();
        Ctl.Setup(Op, DoUpdate, Place);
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

    local procedure Run_List_OWN(Op: Text; DoUpdate: Boolean; Component: Text; Quantity: Text; ThenFilter: Text)
    var
        P: TestPage "LT FSR List";
        Seen: Text;
    begin
        Initialize(Op, DoUpdate, 'OWN');
        P.OpenEdit();
        if not TryFilter_List(P, Component, Quantity) then
            Observer.ObserveError('filter');
        Look_List(P, 'walk0');
        if not TryChange_List_OWN(P) then
            Observer.ObserveError('change');
        Look_List(P, 'walk1');
        case ThenFilter of
            'qty':
                if not TryFilter_List(P, Component, '1|2|3') then
                    Observer.ObserveError('second filter');
            'clear':
                if not TryFilter_List(P, '', '-') then
                    Observer.ObserveError('second filter');
        end;
        if ThenFilter <> '' then
            Look_List(P, 'walk after second filter');
        if not TryShown_List(P, Seen) then
            Observer.ObserveError('getfilter');
        Observer.Observe('getfilter', Seen);
        Seen := '';
        if not TryGoToKey_List(P, Seen) then
            Observer.ObserveError('gotokey');
        Observer.Observe('gotokey', Seen);
        Look_List(P, 'walk2');
        P.Peek.Invoke();
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Finish();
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

    local procedure Run_TList_OWN(Op: Text; DoUpdate: Boolean; Component: Text; Quantity: Text; ThenFilter: Text)
    var
        P: TestPage "LT FSR Temp List";
        Seen: Text;
    begin
        Initialize(Op, DoUpdate, 'OWN');
        P.OpenEdit();
        if not TryFilter_TList(P, Component, Quantity) then
            Observer.ObserveError('filter');
        Look_TList(P, 'walk0');
        if not TryChange_TList_OWN(P) then
            Observer.ObserveError('change');
        Look_TList(P, 'walk1');
        case ThenFilter of
            'qty':
                if not TryFilter_TList(P, Component, '1|2|3') then
                    Observer.ObserveError('second filter');
            'clear':
                if not TryFilter_TList(P, '', '-') then
                    Observer.ObserveError('second filter');
        end;
        if ThenFilter <> '' then
            Look_TList(P, 'walk after second filter');
        if not TryShown_TList(P, Seen) then
            Observer.ObserveError('getfilter');
        Observer.Observe('getfilter', Seen);
        Seen := '';
        if not TryGoToKey_TList(P, Seen) then
            Observer.ObserveError('gotokey');
        Observer.Observe('gotokey', Seen);
        Look_TList(P, 'walk2');
        P.Peek.Invoke();
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Finish();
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
    local procedure TryChange_SrcPart_HOST(var P: TestPage "LT FSR Src Host")
    begin
        P.HostChange.Invoke();
    end;

    local procedure Run_SrcPart_HOST(Op: Text; DoUpdate: Boolean; Component: Text; Quantity: Text; ThenFilter: Text)
    var
        P: TestPage "LT FSR Src Host";
        Seen: Text;
    begin
        Initialize(Op, DoUpdate, 'HOST');
        P.OpenEdit();
        if not TryFilter_SrcPart(P, Component, Quantity) then
            Observer.ObserveError('filter');
        Look_SrcPart(P, 'walk0');
        if not TryChange_SrcPart_HOST(P) then
            Observer.ObserveError('change');
        Look_SrcPart(P, 'walk1');
        case ThenFilter of
            'qty':
                if not TryFilter_SrcPart(P, Component, '1|2|3') then
                    Observer.ObserveError('second filter');
            'clear':
                if not TryFilter_SrcPart(P, '', '-') then
                    Observer.ObserveError('second filter');
        end;
        if ThenFilter <> '' then
            Look_SrcPart(P, 'walk after second filter');
        if not TryShown_SrcPart(P, Seen) then
            Observer.ObserveError('getfilter');
        Observer.Observe('getfilter', Seen);
        Seen := '';
        if not TryGoToKey_SrcPart(P, Seen) then
            Observer.ObserveError('gotokey');
        Observer.Observe('gotokey', Seen);
        Look_SrcPart(P, 'walk2');
        P.Lines.Peek.Invoke();
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Finish();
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
    local procedure TryChange_SrcTPart_HOST(var P: TestPage "LT FSR Src Temp Host")
    begin
        P.HostChange.Invoke();
    end;

    local procedure Run_SrcTPart_HOST(Op: Text; DoUpdate: Boolean; Component: Text; Quantity: Text; ThenFilter: Text)
    var
        P: TestPage "LT FSR Src Temp Host";
        Seen: Text;
    begin
        Initialize(Op, DoUpdate, 'HOST');
        P.OpenEdit();
        if not TryFilter_SrcTPart(P, Component, Quantity) then
            Observer.ObserveError('filter');
        Look_SrcTPart(P, 'walk0');
        if not TryChange_SrcTPart_HOST(P) then
            Observer.ObserveError('change');
        Look_SrcTPart(P, 'walk1');
        case ThenFilter of
            'qty':
                if not TryFilter_SrcTPart(P, Component, '1|2|3') then
                    Observer.ObserveError('second filter');
            'clear':
                if not TryFilter_SrcTPart(P, '', '-') then
                    Observer.ObserveError('second filter');
        end;
        if ThenFilter <> '' then
            Look_SrcTPart(P, 'walk after second filter');
        if not TryShown_SrcTPart(P, Seen) then
            Observer.ObserveError('getfilter');
        Observer.Observe('getfilter', Seen);
        Seen := '';
        if not TryGoToKey_SrcTPart(P, Seen) then
            Observer.ObserveError('gotokey');
        Observer.Observe('gotokey', Seen);
        Look_SrcTPart(P, 'walk2');
        P.Lines.Peek.Invoke();
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Finish();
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
    local procedure TryChange_Part_HOST(var P: TestPage "LT FSR Host")
    begin
        P.HostChange.Invoke();
    end;

    local procedure Run_Part_HOST(Op: Text; DoUpdate: Boolean; Component: Text; Quantity: Text; ThenFilter: Text)
    var
        P: TestPage "LT FSR Host";
        Seen: Text;
    begin
        Initialize(Op, DoUpdate, 'HOST');
        P.OpenEdit();
        if not TryFilter_Part(P, Component, Quantity) then
            Observer.ObserveError('filter');
        Look_Part(P, 'walk0');
        if not TryChange_Part_HOST(P) then
            Observer.ObserveError('change');
        Look_Part(P, 'walk1');
        case ThenFilter of
            'qty':
                if not TryFilter_Part(P, Component, '1|2|3') then
                    Observer.ObserveError('second filter');
            'clear':
                if not TryFilter_Part(P, '', '-') then
                    Observer.ObserveError('second filter');
        end;
        if ThenFilter <> '' then
            Look_Part(P, 'walk after second filter');
        if not TryShown_Part(P, Seen) then
            Observer.ObserveError('getfilter');
        Observer.Observe('getfilter', Seen);
        Seen := '';
        if not TryGoToKey_Part(P, Seen) then
            Observer.ObserveError('gotokey');
        Observer.Observe('gotokey', Seen);
        Look_Part(P, 'walk2');
        P.Lines.Peek.Invoke();
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Finish();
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
    local procedure TryChange_TPart_HOST(var P: TestPage "LT FSR Temp Host")
    begin
        P.HostChange.Invoke();
    end;

    local procedure Run_TPart_HOST(Op: Text; DoUpdate: Boolean; Component: Text; Quantity: Text; ThenFilter: Text)
    var
        P: TestPage "LT FSR Temp Host";
        Seen: Text;
    begin
        Initialize(Op, DoUpdate, 'HOST');
        P.OpenEdit();
        if not TryFilter_TPart(P, Component, Quantity) then
            Observer.ObserveError('filter');
        Look_TPart(P, 'walk0');
        if not TryChange_TPart_HOST(P) then
            Observer.ObserveError('change');
        Look_TPart(P, 'walk1');
        case ThenFilter of
            'qty':
                if not TryFilter_TPart(P, Component, '1|2|3') then
                    Observer.ObserveError('second filter');
            'clear':
                if not TryFilter_TPart(P, '', '-') then
                    Observer.ObserveError('second filter');
        end;
        if ThenFilter <> '' then
            Look_TPart(P, 'walk after second filter');
        if not TryShown_TPart(P, Seen) then
            Observer.ObserveError('getfilter');
        Observer.Observe('getfilter', Seen);
        Seen := '';
        if not TryGoToKey_TPart(P, Seen) then
            Observer.ObserveError('gotokey');
        Observer.Observe('gotokey', Seen);
        Look_TPart(P, 'walk2');
        P.Lines.Peek.Invoke();
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Finish();
    end;

    [TryFunction]
    local procedure TryChange_TPart_PART(var P: TestPage "LT FSR Temp Host")
    begin
        P.Lines.Change.Invoke();
    end;

    local procedure Run_TPart_PART(Op: Text; DoUpdate: Boolean; Component: Text; Quantity: Text; ThenFilter: Text)
    var
        P: TestPage "LT FSR Temp Host";
        Seen: Text;
    begin
        Initialize(Op, DoUpdate, 'PART');
        P.OpenEdit();
        if not TryFilter_TPart(P, Component, Quantity) then
            Observer.ObserveError('filter');
        Look_TPart(P, 'walk0');
        if not TryChange_TPart_PART(P) then
            Observer.ObserveError('change');
        Look_TPart(P, 'walk1');
        case ThenFilter of
            'qty':
                if not TryFilter_TPart(P, Component, '1|2|3') then
                    Observer.ObserveError('second filter');
            'clear':
                if not TryFilter_TPart(P, '', '-') then
                    Observer.ObserveError('second filter');
        end;
        if ThenFilter <> '' then
            Look_TPart(P, 'walk after second filter');
        if not TryShown_TPart(P, Seen) then
            Observer.ObserveError('getfilter');
        Observer.Observe('getfilter', Seen);
        Seen := '';
        if not TryGoToKey_TPart(P, Seen) then
            Observer.ObserveError('gotokey');
        Observer.Observe('gotokey', Seen);
        Look_TPart(P, 'walk2');
        P.Lines.Peek.Invoke();
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Finish();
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

    local procedure Run_TrgList_AGR(Op: Text; DoUpdate: Boolean; Component: Text; Quantity: Text; ThenFilter: Text)
    var
        P: TestPage "LT FSR Trg List";
        Seen: Text;
    begin
        Initialize(Op, DoUpdate, 'AGR');
        P.OpenEdit();
        if not TryFilter_TrgList(P, Component, Quantity) then
            Observer.ObserveError('filter');
        Look_TrgList(P, 'walk0');
        if not TryChange_TrgList_AGR(P) then
            Observer.ObserveError('change');
        Look_TrgList(P, 'walk1');
        case ThenFilter of
            'qty':
                if not TryFilter_TrgList(P, Component, '1|2|3') then
                    Observer.ObserveError('second filter');
            'clear':
                if not TryFilter_TrgList(P, '', '-') then
                    Observer.ObserveError('second filter');
        end;
        if ThenFilter <> '' then
            Look_TrgList(P, 'walk after second filter');
        if not TryShown_TrgList(P, Seen) then
            Observer.ObserveError('getfilter');
        Observer.Observe('getfilter', Seen);
        Seen := '';
        if not TryGoToKey_TrgList(P, Seen) then
            Observer.ObserveError('gotokey');
        Observer.Observe('gotokey', Seen);
        Look_TrgList(P, 'walk2');
        P.Peek.Invoke();
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Finish();
    end;

    [TryFunction]
    local procedure TryChange_TrgList_FIND(var P: TestPage "LT FSR Trg List")
    begin
        P.Arm.Invoke();
    end;

    local procedure Run_TrgList_FIND(Op: Text; DoUpdate: Boolean; Component: Text; Quantity: Text; ThenFilter: Text)
    var
        P: TestPage "LT FSR Trg List";
        Seen: Text;
    begin
        Initialize(Op, DoUpdate, 'FIND');
        P.OpenEdit();
        if not TryFilter_TrgList(P, Component, Quantity) then
            Observer.ObserveError('filter');
        Look_TrgList(P, 'walk0');
        if not TryChange_TrgList_FIND(P) then
            Observer.ObserveError('change');
        Look_TrgList(P, 'walk1');
        case ThenFilter of
            'qty':
                if not TryFilter_TrgList(P, Component, '1|2|3') then
                    Observer.ObserveError('second filter');
            'clear':
                if not TryFilter_TrgList(P, '', '-') then
                    Observer.ObserveError('second filter');
        end;
        if ThenFilter <> '' then
            Look_TrgList(P, 'walk after second filter');
        if not TryShown_TrgList(P, Seen) then
            Observer.ObserveError('getfilter');
        Observer.Observe('getfilter', Seen);
        Seen := '';
        if not TryGoToKey_TrgList(P, Seen) then
            Observer.ObserveError('gotokey');
        Observer.Observe('gotokey', Seen);
        Look_TrgList(P, 'walk2');
        P.Peek.Invoke();
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Finish();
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

    local procedure Run_TrgPart_AGR(Op: Text; DoUpdate: Boolean; Component: Text; Quantity: Text; ThenFilter: Text)
    var
        P: TestPage "LT FSR Trg Host";
        Seen: Text;
    begin
        Initialize(Op, DoUpdate, 'AGR');
        P.OpenEdit();
        if not TryFilter_TrgPart(P, Component, Quantity) then
            Observer.ObserveError('filter');
        Look_TrgPart(P, 'walk0');
        if not TryChange_TrgPart_AGR(P) then
            Observer.ObserveError('change');
        Look_TrgPart(P, 'walk1');
        case ThenFilter of
            'qty':
                if not TryFilter_TrgPart(P, Component, '1|2|3') then
                    Observer.ObserveError('second filter');
            'clear':
                if not TryFilter_TrgPart(P, '', '-') then
                    Observer.ObserveError('second filter');
        end;
        if ThenFilter <> '' then
            Look_TrgPart(P, 'walk after second filter');
        if not TryShown_TrgPart(P, Seen) then
            Observer.ObserveError('getfilter');
        Observer.Observe('getfilter', Seen);
        Seen := '';
        if not TryGoToKey_TrgPart(P, Seen) then
            Observer.ObserveError('gotokey');
        Observer.Observe('gotokey', Seen);
        Look_TrgPart(P, 'walk2');
        P.Lines.Peek.Invoke();
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Finish();
    end;

    [TryFunction]
    local procedure TryChange_TrgPart_FIND(var P: TestPage "LT FSR Trg Host")
    begin
        P.Lines.Arm.Invoke();
    end;

    local procedure Run_TrgPart_FIND(Op: Text; DoUpdate: Boolean; Component: Text; Quantity: Text; ThenFilter: Text)
    var
        P: TestPage "LT FSR Trg Host";
        Seen: Text;
    begin
        Initialize(Op, DoUpdate, 'FIND');
        P.OpenEdit();
        if not TryFilter_TrgPart(P, Component, Quantity) then
            Observer.ObserveError('filter');
        Look_TrgPart(P, 'walk0');
        if not TryChange_TrgPart_FIND(P) then
            Observer.ObserveError('change');
        Look_TrgPart(P, 'walk1');
        case ThenFilter of
            'qty':
                if not TryFilter_TrgPart(P, Component, '1|2|3') then
                    Observer.ObserveError('second filter');
            'clear':
                if not TryFilter_TrgPart(P, '', '-') then
                    Observer.ObserveError('second filter');
        end;
        if ThenFilter <> '' then
            Look_TrgPart(P, 'walk after second filter');
        if not TryShown_TrgPart(P, Seen) then
            Observer.ObserveError('getfilter');
        Observer.Observe('getfilter', Seen);
        Seen := '';
        if not TryGoToKey_TrgPart(P, Seen) then
            Observer.ObserveError('gotokey');
        Observer.Observe('gotokey', Seen);
        Look_TrgPart(P, 'walk2');
        P.Lines.Peek.Invoke();
        Observer.Observe('rec', Ctl.Log());
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure List_One_Nothing_OwnAction()
    begin
        Run_List_OWN('none', false, 'SADDLE', '-', '');
    end;

    [Test]
    procedure List_One_Nothing_OwnAction_Update()
    begin
        Run_List_OWN('none', true, 'SADDLE', '-', '');
    end;

    [Test]
    procedure List_One_Reset_OwnAction()
    begin
        Run_List_OWN('reset', false, 'SADDLE', '-', '');
    end;

    [Test]
    procedure List_One_Reset_OwnAction_Update()
    begin
        Run_List_OWN('reset', true, 'SADDLE', '-', '');
    end;

    [Test]
    procedure List_One_SetRangeClear_OwnAction()
    begin
        Run_List_OWN('clear', false, 'SADDLE', '-', '');
    end;

    [Test]
    procedure List_One_SetRangeClear_OwnAction_Update()
    begin
        Run_List_OWN('clear', true, 'SADDLE', '-', '');
    end;

    [Test]
    procedure List_One_SetRangeOther_OwnAction()
    begin
        Run_List_OWN('other', false, 'SADDLE', '-', '');
    end;

    [Test]
    procedure List_One_SetRangeOther_OwnAction_Update()
    begin
        Run_List_OWN('other', true, 'SADDLE', '-', '');
    end;

    [Test]
    procedure List_One_FilterGroup2_OwnAction()
    begin
        Run_List_OWN('group2', false, 'SADDLE', '-', '');
    end;

    [Test]
    procedure List_One_FilterGroup2_OwnAction_Update()
    begin
        Run_List_OWN('group2', true, 'SADDLE', '-', '');
    end;

    [Test]
    procedure List_One_Copy_OwnAction()
    begin
        Run_List_OWN('copy', false, 'SADDLE', '-', '');
    end;

    [Test]
    procedure List_One_Copy_OwnAction_Update()
    begin
        Run_List_OWN('copy', true, 'SADDLE', '-', '');
    end;

    [Test]
    procedure List_One_CopyFiltered_OwnAction()
    begin
        Run_List_OWN('copyfiltered', false, 'SADDLE', '-', '');
    end;

    [Test]
    procedure List_One_CopyFiltered_OwnAction_Update()
    begin
        Run_List_OWN('copyfiltered', true, 'SADDLE', '-', '');
    end;

    [Test]
    procedure TPart_One_Nothing_HostAction()
    begin
        Run_TPart_HOST('none', false, 'SADDLE', '-', '');
    end;

    [Test]
    procedure TPart_One_Nothing_HostAction_Update()
    begin
        Run_TPart_HOST('none', true, 'SADDLE', '-', '');
    end;

    [Test]
    procedure TPart_One_Reset_HostAction()
    begin
        Run_TPart_HOST('reset', false, 'SADDLE', '-', '');
    end;

    [Test]
    procedure TPart_One_Reset_HostAction_Update()
    begin
        Run_TPart_HOST('reset', true, 'SADDLE', '-', '');
    end;

    [Test]
    procedure TPart_One_SetRangeClear_HostAction()
    begin
        Run_TPart_HOST('clear', false, 'SADDLE', '-', '');
    end;

    [Test]
    procedure TPart_One_SetRangeClear_HostAction_Update()
    begin
        Run_TPart_HOST('clear', true, 'SADDLE', '-', '');
    end;

    [Test]
    procedure TPart_One_SetRangeOther_HostAction()
    begin
        Run_TPart_HOST('other', false, 'SADDLE', '-', '');
    end;

    [Test]
    procedure TPart_One_SetRangeOther_HostAction_Update()
    begin
        Run_TPart_HOST('other', true, 'SADDLE', '-', '');
    end;

    [Test]
    procedure TPart_One_FilterGroup2_HostAction()
    begin
        Run_TPart_HOST('group2', false, 'SADDLE', '-', '');
    end;

    [Test]
    procedure TPart_One_FilterGroup2_HostAction_Update()
    begin
        Run_TPart_HOST('group2', true, 'SADDLE', '-', '');
    end;

    [Test]
    procedure TPart_One_Copy_HostAction()
    begin
        Run_TPart_HOST('copy', false, 'SADDLE', '-', '');
    end;

    [Test]
    procedure TPart_One_Copy_HostAction_Update()
    begin
        Run_TPart_HOST('copy', true, 'SADDLE', '-', '');
    end;

    [Test]
    procedure TPart_One_CopyFiltered_HostAction()
    begin
        Run_TPart_HOST('copyfiltered', false, 'SADDLE', '-', '');
    end;

    [Test]
    procedure TPart_One_CopyFiltered_HostAction_Update()
    begin
        Run_TPart_HOST('copyfiltered', true, 'SADDLE', '-', '');
    end;

    [Test]
    procedure TPart_One_Reset_PartAction()
    begin
        Run_TPart_PART('reset', false, 'SADDLE', '-', '');
    end;

    [Test]
    procedure TPart_One_Reset_PartAction_Update()
    begin
        Run_TPart_PART('reset', true, 'SADDLE', '-', '');
    end;

    [Test]
    procedure TPart_One_SetRangeOther_PartAction()
    begin
        Run_TPart_PART('other', false, 'SADDLE', '-', '');
    end;

    [Test]
    procedure TPart_One_SetRangeOther_PartAction_Update()
    begin
        Run_TPart_PART('other', true, 'SADDLE', '-', '');
    end;

    [Test]
    procedure TrgList_One_Reset_OnAfterGetRecord_Update()
    begin
        Run_TrgList_AGR('reset', true, 'SADDLE', '-', '');
    end;

    [Test]
    procedure TrgList_One_SetRangeClear_OnAfterGetRecord_Update()
    begin
        Run_TrgList_AGR('clear', true, 'SADDLE', '-', '');
    end;

    [Test]
    procedure TrgList_One_SetRangeOther_OnAfterGetRecord_Update()
    begin
        Run_TrgList_AGR('other', true, 'SADDLE', '-', '');
    end;

    [Test]
    procedure TrgList_One_Reset_OnAfterGetRecord()
    begin
        Run_TrgList_AGR('reset', false, 'SADDLE', '-', '');
    end;

    [Test]
    procedure TrgList_One_Reset_OnFindRecord_Update()
    begin
        Run_TrgList_FIND('reset', true, 'SADDLE', '-', '');
    end;

    [Test]
    procedure TrgList_One_SetRangeClear_OnFindRecord_Update()
    begin
        Run_TrgList_FIND('clear', true, 'SADDLE', '-', '');
    end;

    [Test]
    procedure TrgList_One_SetRangeOther_OnFindRecord_Update()
    begin
        Run_TrgList_FIND('other', true, 'SADDLE', '-', '');
    end;

    [Test]
    procedure TrgList_One_Reset_OnFindRecord()
    begin
        Run_TrgList_FIND('reset', false, 'SADDLE', '-', '');
    end;

    [Test]
    procedure TrgPart_One_Reset_OnAfterGetRecord_Update()
    begin
        Run_TrgPart_AGR('reset', true, 'SADDLE', '-', '');
    end;

    [Test]
    procedure TrgPart_One_SetRangeClear_OnAfterGetRecord_Update()
    begin
        Run_TrgPart_AGR('clear', true, 'SADDLE', '-', '');
    end;

    [Test]
    procedure TrgPart_One_SetRangeOther_OnAfterGetRecord_Update()
    begin
        Run_TrgPart_AGR('other', true, 'SADDLE', '-', '');
    end;

    [Test]
    procedure TrgPart_One_Reset_OnAfterGetRecord()
    begin
        Run_TrgPart_AGR('reset', false, 'SADDLE', '-', '');
    end;

    [Test]
    procedure TrgPart_One_Reset_OnFindRecord_Update()
    begin
        Run_TrgPart_FIND('reset', true, 'SADDLE', '-', '');
    end;

    [Test]
    procedure TrgPart_One_SetRangeClear_OnFindRecord_Update()
    begin
        Run_TrgPart_FIND('clear', true, 'SADDLE', '-', '');
    end;

    [Test]
    procedure TrgPart_One_SetRangeOther_OnFindRecord_Update()
    begin
        Run_TrgPart_FIND('other', true, 'SADDLE', '-', '');
    end;

    [Test]
    procedure TrgPart_One_Reset_OnFindRecord()
    begin
        Run_TrgPart_FIND('reset', false, 'SADDLE', '-', '');
    end;

    [Test]
    procedure TList_One_Reset_OwnAction()
    begin
        Run_TList_OWN('reset', false, 'SADDLE', '-', '');
    end;

    [Test]
    procedure TList_One_Reset_OwnAction_Update()
    begin
        Run_TList_OWN('reset', true, 'SADDLE', '-', '');
    end;

    [Test]
    procedure TList_One_SetRangeOther_OwnAction()
    begin
        Run_TList_OWN('other', false, 'SADDLE', '-', '');
    end;

    [Test]
    procedure TList_One_SetRangeOther_OwnAction_Update()
    begin
        Run_TList_OWN('other', true, 'SADDLE', '-', '');
    end;

    [Test]
    procedure SrcPart_One_Reset_HostAction()
    begin
        Run_SrcPart_HOST('reset', false, 'SADDLE', '-', '');
    end;

    [Test]
    procedure SrcPart_One_Reset_HostAction_Update()
    begin
        Run_SrcPart_HOST('reset', true, 'SADDLE', '-', '');
    end;

    [Test]
    procedure SrcPart_One_SetRangeOther_HostAction()
    begin
        Run_SrcPart_HOST('other', false, 'SADDLE', '-', '');
    end;

    [Test]
    procedure SrcPart_One_SetRangeOther_HostAction_Update()
    begin
        Run_SrcPart_HOST('other', true, 'SADDLE', '-', '');
    end;

    [Test]
    procedure SrcTPart_One_Reset_HostAction()
    begin
        Run_SrcTPart_HOST('reset', false, 'SADDLE', '-', '');
    end;

    [Test]
    procedure SrcTPart_One_Reset_HostAction_Update()
    begin
        Run_SrcTPart_HOST('reset', true, 'SADDLE', '-', '');
    end;

    [Test]
    procedure SrcTPart_One_SetRangeOther_HostAction()
    begin
        Run_SrcTPart_HOST('other', false, 'SADDLE', '-', '');
    end;

    [Test]
    procedure SrcTPart_One_SetRangeOther_HostAction_Update()
    begin
        Run_SrcTPart_HOST('other', true, 'SADDLE', '-', '');
    end;

    [Test]
    procedure Part_One_Reset_HostAction()
    begin
        Run_Part_HOST('reset', false, 'SADDLE', '-', '');
    end;

    [Test]
    procedure Part_One_Reset_HostAction_Update()
    begin
        Run_Part_HOST('reset', true, 'SADDLE', '-', '');
    end;

    [Test]
    procedure Part_One_SetRangeOther_HostAction()
    begin
        Run_Part_HOST('other', false, 'SADDLE', '-', '');
    end;

    [Test]
    procedure Part_One_SetRangeOther_HostAction_Update()
    begin
        Run_Part_HOST('other', true, 'SADDLE', '-', '');
    end;

    [Test]
    procedure List_Range_Nothing_OwnAction()
    begin
        Run_List_OWN('none', false, 'BELL..SADDLE', '-', '');
    end;

    [Test]
    procedure List_Range_Reset_OwnAction()
    begin
        Run_List_OWN('reset', false, 'BELL..SADDLE', '-', '');
    end;

    [Test]
    procedure List_Range_SetRangeOther_OwnAction()
    begin
        Run_List_OWN('other', false, 'BELL..SADDLE', '-', '');
    end;

    [Test]
    procedure List_Range_FilterGroup2_OwnAction()
    begin
        Run_List_OWN('group2', false, 'BELL..SADDLE', '-', '');
    end;

    [Test]
    procedure TPart_Range_Nothing_HostAction()
    begin
        Run_TPart_HOST('none', false, 'BELL..SADDLE', '-', '');
    end;

    [Test]
    procedure TPart_Range_Reset_HostAction()
    begin
        Run_TPart_HOST('reset', false, 'BELL..SADDLE', '-', '');
    end;

    [Test]
    procedure TPart_Range_SetRangeOther_HostAction()
    begin
        Run_TPart_HOST('other', false, 'BELL..SADDLE', '-', '');
    end;

    [Test]
    procedure TPart_Range_FilterGroup2_HostAction()
    begin
        Run_TPart_HOST('group2', false, 'BELL..SADDLE', '-', '');
    end;

    [Test]
    procedure List_TwoFields_Nothing_OwnAction()
    begin
        Run_List_OWN('none', false, 'BELL..SADDLE', '2|4', '');
    end;

    [Test]
    procedure List_TwoFields_Reset_OwnAction()
    begin
        Run_List_OWN('reset', false, 'BELL..SADDLE', '2|4', '');
    end;

    [Test]
    procedure List_TwoFields_SetRangeOther_OwnAction()
    begin
        Run_List_OWN('other', false, 'BELL..SADDLE', '2|4', '');
    end;

    [Test]
    procedure List_TwoFields_FilterGroup2_OwnAction()
    begin
        Run_List_OWN('group2', false, 'BELL..SADDLE', '2|4', '');
    end;

    [Test]
    procedure TPart_TwoFields_Nothing_HostAction()
    begin
        Run_TPart_HOST('none', false, 'BELL..SADDLE', '2|4', '');
    end;

    [Test]
    procedure TPart_TwoFields_Reset_HostAction()
    begin
        Run_TPart_HOST('reset', false, 'BELL..SADDLE', '2|4', '');
    end;

    [Test]
    procedure TPart_TwoFields_SetRangeOther_HostAction()
    begin
        Run_TPart_HOST('other', false, 'BELL..SADDLE', '2|4', '');
    end;

    [Test]
    procedure TPart_TwoFields_FilterGroup2_HostAction()
    begin
        Run_TPart_HOST('group2', false, 'BELL..SADDLE', '2|4', '');
    end;

    [Test]
    procedure List_One_Reset_OwnAction_ThenQty()
    begin
        Run_List_OWN('reset', false, 'SADDLE', '-', 'qty');
    end;

    [Test]
    procedure List_One_Reset_OwnAction_ThenClear()
    begin
        Run_List_OWN('reset', false, 'SADDLE', '-', 'clear');
    end;

    [Test]
    procedure TPart_One_Reset_HostAction_ThenQty()
    begin
        Run_TPart_HOST('reset', false, 'SADDLE', '-', 'qty');
    end;

    [Test]
    procedure TPart_One_Reset_HostAction_ThenClear()
    begin
        Run_TPart_HOST('reset', false, 'SADDLE', '-', 'clear');
    end;
}
