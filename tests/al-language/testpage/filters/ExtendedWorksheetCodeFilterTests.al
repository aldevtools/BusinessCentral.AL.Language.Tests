// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); cross-app fixture A (HxgXaObjects.al), cross-app fixture B (HxgXbExtensions.al)
// Probe: what TestPage.Filter.SetFilter does with the texts =0, =1, =Order, <>Order on a Worksheet over a temporary table when the page has code of
//   another app that is not a row trigger (al-runner issue 8230): controls whose Visible is a variable, subscribers to the events of the page, and a
//   FactBox part whose page extension has OnOpenPage. Host Plain is the control.
//   Hosts:
//     Plain    no extension, no subscriber, no part (control)
//     VisExt   a page extension whose OnOpenPage sets the variables its controls have as Visible
//     SubEvent the page raises two events of its own, in OnOpenPage and in the action; another app subscribes
//     SubRow   another app subscribes to OnAfterGetRecordEvent and OnAfterGetCurrRecordEvent of the page
//     PartOpen a FactBox part whose page extension has OnOpenPage and controls with a variable as Visible
//     All      the shapes of VisExt, SubEvent and PartOpen together
//   Six rows: DocType Quote, Order, Return Order, Quote, Order, Return Order; IsHist on rows 3 and 6. The cursor starts on row 3.
//   Observed, each with the code that ran since the previous one (ExtOpen and PartExtOpen = OnOpenPage of the extension of the host and of the
//   part, EvOpen and EvFill = the subscribers to the events of the page, SR and SC = the subscribers to OnAfterGetRecordEvent and
//   OnAfterGetCurrRecordEvent, P = OnAfterGetCurrRecord of the part, the last three with the row id): open, then for each SetFilter N setN (Y when it
//   returned without an error), getN (both filters) and idN (the current row), then part (the row of the part) and ids (a walk from First).
// Results: not measured yet, the first CI run gives the values.
// BC versions: 27.5, 28.5, 29.0

codeunit 80019 "XA HXG Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XA HXG Log";
        Observer: Codeunit "Probe Observer";

    local procedure Initialize()
    var
        Info: Record "XA HXG Line";
    begin
        Info.DeleteAll();
        Log.Take();
        ClearLastError();
    end;

    local procedure YN(Value: Boolean): Text
    begin
        if Value then
            exit('Y');
        exit('N');
    end;

    [TryFunction]
    local procedure SetPlain(var P: TestPage "XA HXG Host Plain"; OnBool: Boolean; FilterText: Text)
    begin
        if OnBool then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    local procedure OpenPlain(var P: TestPage "XA HXG Host Plain"; Edit: Boolean)
    begin
        Initialize();
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
    end;

    local procedure StepPlain(var P: TestPage "XA HXG Host Plain"; StepNo: Text; OnBool: Boolean; FilterText: Text)
    var
        Ok: Boolean;
    begin
        Ok := SetPlain(P, OnBool, FilterText);
        Observer.Observe('set' + StepNo, YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err' + StepNo);
        Observer.Observe('get' + StepNo, P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id' + StepNo, P.IdCtl.Value() + ':' + Log.Take());
    end;

    local procedure WalkPlain(var P: TestPage "XA HXG Host Plain")
    var
        Ids: Text;
        Guard: Integer;
    begin
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
    end;

    [TryFunction]
    local procedure SetVisExt(var P: TestPage "XA HXG Host VisExt"; OnBool: Boolean; FilterText: Text)
    begin
        if OnBool then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    local procedure OpenVisExt(var P: TestPage "XA HXG Host VisExt"; Edit: Boolean)
    begin
        Initialize();
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
    end;

    local procedure StepVisExt(var P: TestPage "XA HXG Host VisExt"; StepNo: Text; OnBool: Boolean; FilterText: Text)
    var
        Ok: Boolean;
    begin
        Ok := SetVisExt(P, OnBool, FilterText);
        Observer.Observe('set' + StepNo, YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err' + StepNo);
        Observer.Observe('get' + StepNo, P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id' + StepNo, P.IdCtl.Value() + ':' + Log.Take());
    end;

    local procedure WalkVisExt(var P: TestPage "XA HXG Host VisExt")
    var
        Ids: Text;
        Guard: Integer;
    begin
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
    end;

    [TryFunction]
    local procedure SetSubEvent(var P: TestPage "XA HXG Host SubEvent"; OnBool: Boolean; FilterText: Text)
    begin
        if OnBool then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    local procedure OpenSubEvent(var P: TestPage "XA HXG Host SubEvent"; Edit: Boolean)
    begin
        Initialize();
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
    end;

    local procedure StepSubEvent(var P: TestPage "XA HXG Host SubEvent"; StepNo: Text; OnBool: Boolean; FilterText: Text)
    var
        Ok: Boolean;
    begin
        Ok := SetSubEvent(P, OnBool, FilterText);
        Observer.Observe('set' + StepNo, YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err' + StepNo);
        Observer.Observe('get' + StepNo, P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id' + StepNo, P.IdCtl.Value() + ':' + Log.Take());
    end;

    local procedure WalkSubEvent(var P: TestPage "XA HXG Host SubEvent")
    var
        Ids: Text;
        Guard: Integer;
    begin
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
    end;

    [TryFunction]
    local procedure SetSubRow(var P: TestPage "XA HXG Host SubRow"; OnBool: Boolean; FilterText: Text)
    begin
        if OnBool then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    local procedure OpenSubRow(var P: TestPage "XA HXG Host SubRow"; Edit: Boolean)
    begin
        Initialize();
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
    end;

    local procedure StepSubRow(var P: TestPage "XA HXG Host SubRow"; StepNo: Text; OnBool: Boolean; FilterText: Text)
    var
        Ok: Boolean;
    begin
        Ok := SetSubRow(P, OnBool, FilterText);
        Observer.Observe('set' + StepNo, YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err' + StepNo);
        Observer.Observe('get' + StepNo, P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id' + StepNo, P.IdCtl.Value() + ':' + Log.Take());
    end;

    local procedure WalkSubRow(var P: TestPage "XA HXG Host SubRow")
    var
        Ids: Text;
        Guard: Integer;
    begin
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
    end;

    [TryFunction]
    local procedure SetPartOpen(var P: TestPage "XA HXG Host PartOpen"; OnBool: Boolean; FilterText: Text)
    begin
        if OnBool then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    local procedure OpenPartOpen(var P: TestPage "XA HXG Host PartOpen"; Edit: Boolean)
    begin
        Initialize();
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
    end;

    local procedure StepPartOpen(var P: TestPage "XA HXG Host PartOpen"; StepNo: Text; OnBool: Boolean; FilterText: Text)
    var
        Ok: Boolean;
    begin
        Ok := SetPartOpen(P, OnBool, FilterText);
        Observer.Observe('set' + StepNo, YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err' + StepNo);
        Observer.Observe('get' + StepNo, P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id' + StepNo, P.IdCtl.Value() + ':' + Log.Take());
    end;

    local procedure WalkPartOpen(var P: TestPage "XA HXG Host PartOpen")
    var
        Ids: Text;
        Guard: Integer;
    begin
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart."XB HXG ShownCtl".Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
    end;

    [TryFunction]
    local procedure SetAll(var P: TestPage "XA HXG Host All"; OnBool: Boolean; FilterText: Text)
    begin
        if OnBool then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    local procedure OpenAll(var P: TestPage "XA HXG Host All"; Edit: Boolean)
    begin
        Initialize();
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
    end;

    local procedure StepAll(var P: TestPage "XA HXG Host All"; StepNo: Text; OnBool: Boolean; FilterText: Text)
    var
        Ok: Boolean;
    begin
        Ok := SetAll(P, OnBool, FilterText);
        Observer.Observe('set' + StepNo, YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err' + StepNo);
        Observer.Observe('get' + StepNo, P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id' + StepNo, P.IdCtl.Value() + ':' + Log.Take());
    end;

    local procedure WalkAll(var P: TestPage "XA HXG Host All")
    var
        Ids: Text;
        Guard: Integer;
    begin
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart."XB HXG ShownCtl".Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
    end;

    [Test]
    procedure Plain_Edit_EqZero_Boolean()
    // CLAIM: OpenEdit, host Plain (no extension, no subscriber, no part (control)), SetFilter with =0 on the Boolean field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXG Host Plain";
    begin
        OpenPlain(P, true);
        StepPlain(P, '1', true, '=0');
        WalkPlain(P);
        Observer.Finish();
    end;

    [Test]
    procedure Plain_Edit_EqOne_Boolean()
    // CLAIM: OpenEdit, host Plain (no extension, no subscriber, no part (control)), SetFilter with =1 on the Boolean field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXG Host Plain";
    begin
        OpenPlain(P, true);
        StepPlain(P, '1', true, '=1');
        WalkPlain(P);
        Observer.Finish();
    end;

    [Test]
    procedure Plain_Edit_EqOrder_Enum()
    // CLAIM: OpenEdit, host Plain (no extension, no subscriber, no part (control)), SetFilter with =Order on the Enum field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXG Host Plain";
    begin
        OpenPlain(P, true);
        StepPlain(P, '1', false, '=Order');
        WalkPlain(P);
        Observer.Finish();
    end;

    [Test]
    procedure Plain_Edit_NotOrder_Enum()
    // CLAIM: OpenEdit, host Plain (no extension, no subscriber, no part (control)), SetFilter with <>Order on the Enum field (a form that applies): the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXG Host Plain";
    begin
        OpenPlain(P, true);
        StepPlain(P, '1', false, '<>Order');
        WalkPlain(P);
        Observer.Finish();
    end;

    [Test]
    procedure Plain_Edit_EqOrder_AfterNotQuote()
    // CLAIM: OpenEdit, host Plain (no extension, no subscriber, no part (control)), SetFilter with <>Quote and then =Order on the Enum field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXG Host Plain";
    begin
        OpenPlain(P, true);
        StepPlain(P, '1', false, '<>Quote');
        StepPlain(P, '2', false, '=Order');
        WalkPlain(P);
        Observer.Finish();
    end;

    [Test]
    procedure Plain_Edit_EqZero_EqOrder_NotOrder()
    // CLAIM: OpenEdit, host Plain (no extension, no subscriber, no part (control)), SetFilter with =0 on the Boolean field, then =Order and then <>Order on the Enum field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXG Host Plain";
    begin
        OpenPlain(P, true);
        StepPlain(P, '1', true, '=0');
        StepPlain(P, '2', false, '=Order');
        StepPlain(P, '3', false, '<>Order');
        WalkPlain(P);
        Observer.Finish();
    end;

    [Test]
    procedure Plain_View_EqOne_Boolean()
    // CLAIM: OpenView, host Plain (no extension, no subscriber, no part (control)), SetFilter with =1 on the Boolean field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXG Host Plain";
    begin
        OpenPlain(P, false);
        StepPlain(P, '1', true, '=1');
        WalkPlain(P);
        Observer.Finish();
    end;

    [Test]
    procedure Plain_View_EqOrder_Enum()
    // CLAIM: OpenView, host Plain (no extension, no subscriber, no part (control)), SetFilter with =Order on the Enum field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXG Host Plain";
    begin
        OpenPlain(P, false);
        StepPlain(P, '1', false, '=Order');
        WalkPlain(P);
        Observer.Finish();
    end;

    [Test]
    procedure VisExt_Edit_EqZero_Boolean()
    // CLAIM: OpenEdit, host VisExt (a page extension whose OnOpenPage sets the variables its controls have as Visible), SetFilter with =0 on the Boolean field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXG Host VisExt";
    begin
        OpenVisExt(P, true);
        StepVisExt(P, '1', true, '=0');
        WalkVisExt(P);
        Observer.Finish();
    end;

    [Test]
    procedure VisExt_Edit_EqOne_Boolean()
    // CLAIM: OpenEdit, host VisExt (a page extension whose OnOpenPage sets the variables its controls have as Visible), SetFilter with =1 on the Boolean field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXG Host VisExt";
    begin
        OpenVisExt(P, true);
        StepVisExt(P, '1', true, '=1');
        WalkVisExt(P);
        Observer.Finish();
    end;

    [Test]
    procedure VisExt_Edit_EqOrder_Enum()
    // CLAIM: OpenEdit, host VisExt (a page extension whose OnOpenPage sets the variables its controls have as Visible), SetFilter with =Order on the Enum field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXG Host VisExt";
    begin
        OpenVisExt(P, true);
        StepVisExt(P, '1', false, '=Order');
        WalkVisExt(P);
        Observer.Finish();
    end;

    [Test]
    procedure VisExt_Edit_NotOrder_Enum()
    // CLAIM: OpenEdit, host VisExt (a page extension whose OnOpenPage sets the variables its controls have as Visible), SetFilter with <>Order on the Enum field (a form that applies): the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXG Host VisExt";
    begin
        OpenVisExt(P, true);
        StepVisExt(P, '1', false, '<>Order');
        WalkVisExt(P);
        Observer.Finish();
    end;

    [Test]
    procedure VisExt_Edit_EqOrder_AfterNotQuote()
    // CLAIM: OpenEdit, host VisExt (a page extension whose OnOpenPage sets the variables its controls have as Visible), SetFilter with <>Quote and then =Order on the Enum field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXG Host VisExt";
    begin
        OpenVisExt(P, true);
        StepVisExt(P, '1', false, '<>Quote');
        StepVisExt(P, '2', false, '=Order');
        WalkVisExt(P);
        Observer.Finish();
    end;

    [Test]
    procedure VisExt_Edit_EqZero_EqOrder_NotOrder()
    // CLAIM: OpenEdit, host VisExt (a page extension whose OnOpenPage sets the variables its controls have as Visible), SetFilter with =0 on the Boolean field, then =Order and then <>Order on the Enum field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXG Host VisExt";
    begin
        OpenVisExt(P, true);
        StepVisExt(P, '1', true, '=0');
        StepVisExt(P, '2', false, '=Order');
        StepVisExt(P, '3', false, '<>Order');
        WalkVisExt(P);
        Observer.Finish();
    end;

    [Test]
    procedure SubEvent_Edit_EqZero_Boolean()
    // CLAIM: OpenEdit, host SubEvent (the page raises two events of its own, in OnOpenPage and in the action; another app subscribes), SetFilter with =0 on the Boolean field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXG Host SubEvent";
    begin
        OpenSubEvent(P, true);
        StepSubEvent(P, '1', true, '=0');
        WalkSubEvent(P);
        Observer.Finish();
    end;

    [Test]
    procedure SubEvent_Edit_EqOne_Boolean()
    // CLAIM: OpenEdit, host SubEvent (the page raises two events of its own, in OnOpenPage and in the action; another app subscribes), SetFilter with =1 on the Boolean field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXG Host SubEvent";
    begin
        OpenSubEvent(P, true);
        StepSubEvent(P, '1', true, '=1');
        WalkSubEvent(P);
        Observer.Finish();
    end;

    [Test]
    procedure SubEvent_Edit_EqOrder_Enum()
    // CLAIM: OpenEdit, host SubEvent (the page raises two events of its own, in OnOpenPage and in the action; another app subscribes), SetFilter with =Order on the Enum field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXG Host SubEvent";
    begin
        OpenSubEvent(P, true);
        StepSubEvent(P, '1', false, '=Order');
        WalkSubEvent(P);
        Observer.Finish();
    end;

    [Test]
    procedure SubEvent_Edit_NotOrder_Enum()
    // CLAIM: OpenEdit, host SubEvent (the page raises two events of its own, in OnOpenPage and in the action; another app subscribes), SetFilter with <>Order on the Enum field (a form that applies): the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXG Host SubEvent";
    begin
        OpenSubEvent(P, true);
        StepSubEvent(P, '1', false, '<>Order');
        WalkSubEvent(P);
        Observer.Finish();
    end;

    [Test]
    procedure SubEvent_Edit_EqOrder_AfterNotQuote()
    // CLAIM: OpenEdit, host SubEvent (the page raises two events of its own, in OnOpenPage and in the action; another app subscribes), SetFilter with <>Quote and then =Order on the Enum field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXG Host SubEvent";
    begin
        OpenSubEvent(P, true);
        StepSubEvent(P, '1', false, '<>Quote');
        StepSubEvent(P, '2', false, '=Order');
        WalkSubEvent(P);
        Observer.Finish();
    end;

    [Test]
    procedure SubEvent_Edit_EqZero_EqOrder_NotOrder()
    // CLAIM: OpenEdit, host SubEvent (the page raises two events of its own, in OnOpenPage and in the action; another app subscribes), SetFilter with =0 on the Boolean field, then =Order and then <>Order on the Enum field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXG Host SubEvent";
    begin
        OpenSubEvent(P, true);
        StepSubEvent(P, '1', true, '=0');
        StepSubEvent(P, '2', false, '=Order');
        StepSubEvent(P, '3', false, '<>Order');
        WalkSubEvent(P);
        Observer.Finish();
    end;

    [Test]
    procedure SubRow_Edit_EqZero_Boolean()
    // CLAIM: OpenEdit, host SubRow (another app subscribes to OnAfterGetRecordEvent and OnAfterGetCurrRecordEvent of the page), SetFilter with =0 on the Boolean field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXG Host SubRow";
    begin
        OpenSubRow(P, true);
        StepSubRow(P, '1', true, '=0');
        WalkSubRow(P);
        Observer.Finish();
    end;

    [Test]
    procedure SubRow_Edit_EqOne_Boolean()
    // CLAIM: OpenEdit, host SubRow (another app subscribes to OnAfterGetRecordEvent and OnAfterGetCurrRecordEvent of the page), SetFilter with =1 on the Boolean field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXG Host SubRow";
    begin
        OpenSubRow(P, true);
        StepSubRow(P, '1', true, '=1');
        WalkSubRow(P);
        Observer.Finish();
    end;

    [Test]
    procedure SubRow_Edit_EqOrder_Enum()
    // CLAIM: OpenEdit, host SubRow (another app subscribes to OnAfterGetRecordEvent and OnAfterGetCurrRecordEvent of the page), SetFilter with =Order on the Enum field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXG Host SubRow";
    begin
        OpenSubRow(P, true);
        StepSubRow(P, '1', false, '=Order');
        WalkSubRow(P);
        Observer.Finish();
    end;

    [Test]
    procedure SubRow_Edit_NotOrder_Enum()
    // CLAIM: OpenEdit, host SubRow (another app subscribes to OnAfterGetRecordEvent and OnAfterGetCurrRecordEvent of the page), SetFilter with <>Order on the Enum field (a form that applies): the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXG Host SubRow";
    begin
        OpenSubRow(P, true);
        StepSubRow(P, '1', false, '<>Order');
        WalkSubRow(P);
        Observer.Finish();
    end;

    [Test]
    procedure SubRow_Edit_EqOrder_AfterNotQuote()
    // CLAIM: OpenEdit, host SubRow (another app subscribes to OnAfterGetRecordEvent and OnAfterGetCurrRecordEvent of the page), SetFilter with <>Quote and then =Order on the Enum field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXG Host SubRow";
    begin
        OpenSubRow(P, true);
        StepSubRow(P, '1', false, '<>Quote');
        StepSubRow(P, '2', false, '=Order');
        WalkSubRow(P);
        Observer.Finish();
    end;

    [Test]
    procedure SubRow_Edit_EqZero_EqOrder_NotOrder()
    // CLAIM: OpenEdit, host SubRow (another app subscribes to OnAfterGetRecordEvent and OnAfterGetCurrRecordEvent of the page), SetFilter with =0 on the Boolean field, then =Order and then <>Order on the Enum field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXG Host SubRow";
    begin
        OpenSubRow(P, true);
        StepSubRow(P, '1', true, '=0');
        StepSubRow(P, '2', false, '=Order');
        StepSubRow(P, '3', false, '<>Order');
        WalkSubRow(P);
        Observer.Finish();
    end;

    [Test]
    procedure PartOpen_Edit_EqZero_Boolean()
    // CLAIM: OpenEdit, host PartOpen (a FactBox part whose page extension has OnOpenPage and controls with a variable as Visible), SetFilter with =0 on the Boolean field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXG Host PartOpen";
    begin
        OpenPartOpen(P, true);
        StepPartOpen(P, '1', true, '=0');
        WalkPartOpen(P);
        Observer.Finish();
    end;

    [Test]
    procedure PartOpen_Edit_EqOne_Boolean()
    // CLAIM: OpenEdit, host PartOpen (a FactBox part whose page extension has OnOpenPage and controls with a variable as Visible), SetFilter with =1 on the Boolean field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXG Host PartOpen";
    begin
        OpenPartOpen(P, true);
        StepPartOpen(P, '1', true, '=1');
        WalkPartOpen(P);
        Observer.Finish();
    end;

    [Test]
    procedure PartOpen_Edit_EqOrder_Enum()
    // CLAIM: OpenEdit, host PartOpen (a FactBox part whose page extension has OnOpenPage and controls with a variable as Visible), SetFilter with =Order on the Enum field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXG Host PartOpen";
    begin
        OpenPartOpen(P, true);
        StepPartOpen(P, '1', false, '=Order');
        WalkPartOpen(P);
        Observer.Finish();
    end;

    [Test]
    procedure PartOpen_Edit_NotOrder_Enum()
    // CLAIM: OpenEdit, host PartOpen (a FactBox part whose page extension has OnOpenPage and controls with a variable as Visible), SetFilter with <>Order on the Enum field (a form that applies): the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXG Host PartOpen";
    begin
        OpenPartOpen(P, true);
        StepPartOpen(P, '1', false, '<>Order');
        WalkPartOpen(P);
        Observer.Finish();
    end;

    [Test]
    procedure PartOpen_Edit_EqOrder_AfterNotQuote()
    // CLAIM: OpenEdit, host PartOpen (a FactBox part whose page extension has OnOpenPage and controls with a variable as Visible), SetFilter with <>Quote and then =Order on the Enum field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXG Host PartOpen";
    begin
        OpenPartOpen(P, true);
        StepPartOpen(P, '1', false, '<>Quote');
        StepPartOpen(P, '2', false, '=Order');
        WalkPartOpen(P);
        Observer.Finish();
    end;

    [Test]
    procedure PartOpen_Edit_EqZero_EqOrder_NotOrder()
    // CLAIM: OpenEdit, host PartOpen (a FactBox part whose page extension has OnOpenPage and controls with a variable as Visible), SetFilter with =0 on the Boolean field, then =Order and then <>Order on the Enum field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXG Host PartOpen";
    begin
        OpenPartOpen(P, true);
        StepPartOpen(P, '1', true, '=0');
        StepPartOpen(P, '2', false, '=Order');
        StepPartOpen(P, '3', false, '<>Order');
        WalkPartOpen(P);
        Observer.Finish();
    end;

    [Test]
    procedure All_Edit_EqZero_Boolean()
    // CLAIM: OpenEdit, host All (the shapes of VisExt, SubEvent and PartOpen together), SetFilter with =0 on the Boolean field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXG Host All";
    begin
        OpenAll(P, true);
        StepAll(P, '1', true, '=0');
        WalkAll(P);
        Observer.Finish();
    end;

    [Test]
    procedure All_Edit_EqOne_Boolean()
    // CLAIM: OpenEdit, host All (the shapes of VisExt, SubEvent and PartOpen together), SetFilter with =1 on the Boolean field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXG Host All";
    begin
        OpenAll(P, true);
        StepAll(P, '1', true, '=1');
        WalkAll(P);
        Observer.Finish();
    end;

    [Test]
    procedure All_Edit_EqOrder_Enum()
    // CLAIM: OpenEdit, host All (the shapes of VisExt, SubEvent and PartOpen together), SetFilter with =Order on the Enum field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXG Host All";
    begin
        OpenAll(P, true);
        StepAll(P, '1', false, '=Order');
        WalkAll(P);
        Observer.Finish();
    end;

    [Test]
    procedure All_Edit_NotOrder_Enum()
    // CLAIM: OpenEdit, host All (the shapes of VisExt, SubEvent and PartOpen together), SetFilter with <>Order on the Enum field (a form that applies): the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXG Host All";
    begin
        OpenAll(P, true);
        StepAll(P, '1', false, '<>Order');
        WalkAll(P);
        Observer.Finish();
    end;

    [Test]
    procedure All_Edit_EqOrder_AfterNotQuote()
    // CLAIM: OpenEdit, host All (the shapes of VisExt, SubEvent and PartOpen together), SetFilter with <>Quote and then =Order on the Enum field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXG Host All";
    begin
        OpenAll(P, true);
        StepAll(P, '1', false, '<>Quote');
        StepAll(P, '2', false, '=Order');
        WalkAll(P);
        Observer.Finish();
    end;

    [Test]
    procedure All_Edit_EqZero_EqOrder_NotOrder()
    // CLAIM: OpenEdit, host All (the shapes of VisExt, SubEvent and PartOpen together), SetFilter with =0 on the Boolean field, then =Order and then <>Order on the Enum field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXG Host All";
    begin
        OpenAll(P, true);
        StepAll(P, '1', true, '=0');
        StepAll(P, '2', false, '=Order');
        StepAll(P, '3', false, '<>Order');
        WalkAll(P);
        Observer.Finish();
    end;

    [Test]
    procedure All_View_EqOne_Boolean()
    // CLAIM: OpenView, host All (the shapes of VisExt, SubEvent and PartOpen together), SetFilter with =1 on the Boolean field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXG Host All";
    begin
        OpenAll(P, false);
        StepAll(P, '1', true, '=1');
        WalkAll(P);
        Observer.Finish();
    end;

    [Test]
    procedure All_View_EqOrder_Enum()
    // CLAIM: OpenView, host All (the shapes of VisExt, SubEvent and PartOpen together), SetFilter with =Order on the Enum field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXG Host All";
    begin
        OpenAll(P, false);
        StepAll(P, '1', false, '=Order');
        WalkAll(P);
        Observer.Finish();
    end;
}
