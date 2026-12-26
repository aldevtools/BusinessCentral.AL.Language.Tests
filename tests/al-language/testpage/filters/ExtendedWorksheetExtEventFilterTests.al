// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); cross-app fixture A (HxeXaObjects.al), cross-app fixture B (HxeXbExtensions.al)
// Probe: what TestPage.Filter.SetFilter does with the texts =0, =1, =Order, <>Order on a Worksheet over a temporary table when the events of the page are
//   not only its own (al-runner issue 8230): an event that a page extension declares and raises, a subscriber that calls back into the page
//   extension, and a manual subscriber. Host Plain is the control. The other shapes are in corpus PR 2870.
//   Hosts:
//     Plain    no extension, no subscriber (control)
//     ExtOpen  a page extension declares an event and raises it in its own OnOpenPage; a codeunit subscribes
//     ExtVal   a page extension declares an event and raises it in the OnValidate of its own control; a codeunit subscribes
//     CallBack the page raises an event with IncludeSender; the subscriber calls a procedure of the page extension, which raises the event of the extension
//     Manual   the page raises an event; a codeunit with EventSubscriberInstance = Manual subscribes
//     All      the shapes of ExtOpen, ExtVal, CallBack and Manual together
//   Six rows: DocType Quote, Order, Return Order, Quote, Order, Return Order; IsHist on rows 3 and 6. The cursor starts on row 3.
//   Observed, each with the code that ran since the previous one (XOpen, XCrit and XClear = the subscribers to the events of the page extension,
//   EvOpen and EvFill = the subscribers to the events of the page that call back, MOpen and MFill = the manual subscribers): open, then for each
//   SetFilter N setN (Y when it returned without an error), getN (both filters) and idN (the current row), then ids (a walk from First).
//   In the OpenEdit cells of ExtVal and All the test types in the control of the extension before the first SetFilter (crit = the row after it).
// Results: not measured yet, the first CI run gives the values.
// BC versions: 27.5, 28.5, 29.0

codeunit 80149 "XA HXE Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XA HXE Log";
        Observer: Codeunit "Probe Observer";
        ManualSubs: Codeunit "XB HXE Manual Subs";

    local procedure Initialize()
    begin
        if UnbindSubscription(ManualSubs) then;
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
    local procedure SetPlain(var P: TestPage "XA HXE Host Plain"; OnBool: Boolean; FilterText: Text)
    begin
        if OnBool then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    local procedure OpenPlain(var P: TestPage "XA HXE Host Plain"; Edit: Boolean)
    begin
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
    end;

    local procedure StepPlain(var P: TestPage "XA HXE Host Plain"; StepNo: Text; OnBool: Boolean; FilterText: Text)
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

    local procedure WalkPlain(var P: TestPage "XA HXE Host Plain")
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
    local procedure SetExtOpen(var P: TestPage "XA HXE Host ExtOpen"; OnBool: Boolean; FilterText: Text)
    begin
        if OnBool then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    local procedure OpenExtOpen(var P: TestPage "XA HXE Host ExtOpen"; Edit: Boolean)
    begin
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
    end;

    local procedure StepExtOpen(var P: TestPage "XA HXE Host ExtOpen"; StepNo: Text; OnBool: Boolean; FilterText: Text)
    var
        Ok: Boolean;
    begin
        Ok := SetExtOpen(P, OnBool, FilterText);
        Observer.Observe('set' + StepNo, YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err' + StepNo);
        Observer.Observe('get' + StepNo, P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id' + StepNo, P.IdCtl.Value() + ':' + Log.Take());
    end;

    local procedure WalkExtOpen(var P: TestPage "XA HXE Host ExtOpen")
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
    local procedure SetExtVal(var P: TestPage "XA HXE Host ExtVal"; OnBool: Boolean; FilterText: Text)
    begin
        if OnBool then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    local procedure OpenExtVal(var P: TestPage "XA HXE Host ExtVal"; Edit: Boolean)
    begin
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        if Edit then begin
            P."XB HXE CritCtl".SetValue('abc');
            Observer.Observe('crit', P.IdCtl.Value() + ':' + Log.Take());
        end;
    end;

    local procedure StepExtVal(var P: TestPage "XA HXE Host ExtVal"; StepNo: Text; OnBool: Boolean; FilterText: Text)
    var
        Ok: Boolean;
    begin
        Ok := SetExtVal(P, OnBool, FilterText);
        Observer.Observe('set' + StepNo, YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err' + StepNo);
        Observer.Observe('get' + StepNo, P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id' + StepNo, P.IdCtl.Value() + ':' + Log.Take());
    end;

    local procedure WalkExtVal(var P: TestPage "XA HXE Host ExtVal")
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
    local procedure SetCallBack(var P: TestPage "XA HXE Host CallBack"; OnBool: Boolean; FilterText: Text)
    begin
        if OnBool then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    local procedure OpenCallBack(var P: TestPage "XA HXE Host CallBack"; Edit: Boolean)
    begin
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
    end;

    local procedure StepCallBack(var P: TestPage "XA HXE Host CallBack"; StepNo: Text; OnBool: Boolean; FilterText: Text)
    var
        Ok: Boolean;
    begin
        Ok := SetCallBack(P, OnBool, FilterText);
        Observer.Observe('set' + StepNo, YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err' + StepNo);
        Observer.Observe('get' + StepNo, P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id' + StepNo, P.IdCtl.Value() + ':' + Log.Take());
    end;

    local procedure WalkCallBack(var P: TestPage "XA HXE Host CallBack")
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
    local procedure SetManual(var P: TestPage "XA HXE Host Manual"; OnBool: Boolean; FilterText: Text)
    begin
        if OnBool then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    local procedure OpenManual(var P: TestPage "XA HXE Host Manual"; Edit: Boolean)
    begin
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
    end;

    local procedure StepManual(var P: TestPage "XA HXE Host Manual"; StepNo: Text; OnBool: Boolean; FilterText: Text)
    var
        Ok: Boolean;
    begin
        Ok := SetManual(P, OnBool, FilterText);
        Observer.Observe('set' + StepNo, YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err' + StepNo);
        Observer.Observe('get' + StepNo, P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id' + StepNo, P.IdCtl.Value() + ':' + Log.Take());
    end;

    local procedure WalkManual(var P: TestPage "XA HXE Host Manual")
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
    local procedure SetAll(var P: TestPage "XA HXE Host All"; OnBool: Boolean; FilterText: Text)
    begin
        if OnBool then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    local procedure OpenAll(var P: TestPage "XA HXE Host All"; Edit: Boolean)
    begin
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        if Edit then begin
            P."XB HXE CritCtl".SetValue('abc');
            Observer.Observe('crit', P.IdCtl.Value() + ':' + Log.Take());
        end;
    end;

    local procedure StepAll(var P: TestPage "XA HXE Host All"; StepNo: Text; OnBool: Boolean; FilterText: Text)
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

    local procedure WalkAll(var P: TestPage "XA HXE Host All")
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

    [Test]
    procedure Plain_Edit_EqZero_Boolean()
    // CLAIM: OpenEdit, host Plain (no extension, no subscriber (control)), SetFilter with =0 on the Boolean field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXE Host Plain";
    begin
        Initialize();
        OpenPlain(P, true);
        StepPlain(P, '1', true, '=0');
        WalkPlain(P);
        Observer.Finish();
    end;

    [Test]
    procedure Plain_Edit_EqOne_Boolean()
    // CLAIM: OpenEdit, host Plain (no extension, no subscriber (control)), SetFilter with =1 on the Boolean field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXE Host Plain";
    begin
        Initialize();
        OpenPlain(P, true);
        StepPlain(P, '1', true, '=1');
        WalkPlain(P);
        Observer.Finish();
    end;

    [Test]
    procedure Plain_Edit_EqOrder_Enum()
    // CLAIM: OpenEdit, host Plain (no extension, no subscriber (control)), SetFilter with =Order on the Enum field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXE Host Plain";
    begin
        Initialize();
        OpenPlain(P, true);
        StepPlain(P, '1', false, '=Order');
        WalkPlain(P);
        Observer.Finish();
    end;

    [Test]
    procedure Plain_Edit_NotOrder_Enum()
    // CLAIM: OpenEdit, host Plain (no extension, no subscriber (control)), SetFilter with <>Order on the Enum field (a form that applies): the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXE Host Plain";
    begin
        Initialize();
        OpenPlain(P, true);
        StepPlain(P, '1', false, '<>Order');
        WalkPlain(P);
        Observer.Finish();
    end;

    [Test]
    procedure Plain_Edit_EqOrder_AfterNotQuote()
    // CLAIM: OpenEdit, host Plain (no extension, no subscriber (control)), SetFilter with <>Quote and then =Order on the Enum field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXE Host Plain";
    begin
        Initialize();
        OpenPlain(P, true);
        StepPlain(P, '1', false, '<>Quote');
        StepPlain(P, '2', false, '=Order');
        WalkPlain(P);
        Observer.Finish();
    end;

    [Test]
    procedure Plain_Edit_EqZero_EqOrder_NotOrder()
    // CLAIM: OpenEdit, host Plain (no extension, no subscriber (control)), SetFilter with =0 on the Boolean field, then =Order and then <>Order on the Enum field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXE Host Plain";
    begin
        Initialize();
        OpenPlain(P, true);
        StepPlain(P, '1', true, '=0');
        StepPlain(P, '2', false, '=Order');
        StepPlain(P, '3', false, '<>Order');
        WalkPlain(P);
        Observer.Finish();
    end;

    [Test]
    procedure Plain_View_EqOne_Boolean()
    // CLAIM: OpenView, host Plain (no extension, no subscriber (control)), SetFilter with =1 on the Boolean field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXE Host Plain";
    begin
        Initialize();
        OpenPlain(P, false);
        StepPlain(P, '1', true, '=1');
        WalkPlain(P);
        Observer.Finish();
    end;

    [Test]
    procedure Plain_View_EqOrder_Enum()
    // CLAIM: OpenView, host Plain (no extension, no subscriber (control)), SetFilter with =Order on the Enum field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXE Host Plain";
    begin
        Initialize();
        OpenPlain(P, false);
        StepPlain(P, '1', false, '=Order');
        WalkPlain(P);
        Observer.Finish();
    end;

    [Test]
    procedure ExtOpen_Edit_EqZero_Boolean()
    // CLAIM: OpenEdit, host ExtOpen (a page extension declares an event and raises it in its own OnOpenPage; a codeunit subscribes), SetFilter with =0 on the Boolean field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXE Host ExtOpen";
    begin
        Initialize();
        OpenExtOpen(P, true);
        StepExtOpen(P, '1', true, '=0');
        WalkExtOpen(P);
        Observer.Finish();
    end;

    [Test]
    procedure ExtOpen_Edit_EqOne_Boolean()
    // CLAIM: OpenEdit, host ExtOpen (a page extension declares an event and raises it in its own OnOpenPage; a codeunit subscribes), SetFilter with =1 on the Boolean field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXE Host ExtOpen";
    begin
        Initialize();
        OpenExtOpen(P, true);
        StepExtOpen(P, '1', true, '=1');
        WalkExtOpen(P);
        Observer.Finish();
    end;

    [Test]
    procedure ExtOpen_Edit_EqOrder_Enum()
    // CLAIM: OpenEdit, host ExtOpen (a page extension declares an event and raises it in its own OnOpenPage; a codeunit subscribes), SetFilter with =Order on the Enum field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXE Host ExtOpen";
    begin
        Initialize();
        OpenExtOpen(P, true);
        StepExtOpen(P, '1', false, '=Order');
        WalkExtOpen(P);
        Observer.Finish();
    end;

    [Test]
    procedure ExtOpen_Edit_NotOrder_Enum()
    // CLAIM: OpenEdit, host ExtOpen (a page extension declares an event and raises it in its own OnOpenPage; a codeunit subscribes), SetFilter with <>Order on the Enum field (a form that applies): the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXE Host ExtOpen";
    begin
        Initialize();
        OpenExtOpen(P, true);
        StepExtOpen(P, '1', false, '<>Order');
        WalkExtOpen(P);
        Observer.Finish();
    end;

    [Test]
    procedure ExtOpen_Edit_EqOrder_AfterNotQuote()
    // CLAIM: OpenEdit, host ExtOpen (a page extension declares an event and raises it in its own OnOpenPage; a codeunit subscribes), SetFilter with <>Quote and then =Order on the Enum field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXE Host ExtOpen";
    begin
        Initialize();
        OpenExtOpen(P, true);
        StepExtOpen(P, '1', false, '<>Quote');
        StepExtOpen(P, '2', false, '=Order');
        WalkExtOpen(P);
        Observer.Finish();
    end;

    [Test]
    procedure ExtOpen_Edit_EqZero_EqOrder_NotOrder()
    // CLAIM: OpenEdit, host ExtOpen (a page extension declares an event and raises it in its own OnOpenPage; a codeunit subscribes), SetFilter with =0 on the Boolean field, then =Order and then <>Order on the Enum field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXE Host ExtOpen";
    begin
        Initialize();
        OpenExtOpen(P, true);
        StepExtOpen(P, '1', true, '=0');
        StepExtOpen(P, '2', false, '=Order');
        StepExtOpen(P, '3', false, '<>Order');
        WalkExtOpen(P);
        Observer.Finish();
    end;

    [Test]
    procedure ExtVal_Edit_EqZero_Boolean()
    // CLAIM: OpenEdit, host ExtVal (a page extension declares an event and raises it in the OnValidate of its own control; a codeunit subscribes), SetFilter with =0 on the Boolean field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXE Host ExtVal";
    begin
        Initialize();
        OpenExtVal(P, true);
        StepExtVal(P, '1', true, '=0');
        WalkExtVal(P);
        Observer.Finish();
    end;

    [Test]
    procedure ExtVal_Edit_EqOne_Boolean()
    // CLAIM: OpenEdit, host ExtVal (a page extension declares an event and raises it in the OnValidate of its own control; a codeunit subscribes), SetFilter with =1 on the Boolean field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXE Host ExtVal";
    begin
        Initialize();
        OpenExtVal(P, true);
        StepExtVal(P, '1', true, '=1');
        WalkExtVal(P);
        Observer.Finish();
    end;

    [Test]
    procedure ExtVal_Edit_EqOrder_Enum()
    // CLAIM: OpenEdit, host ExtVal (a page extension declares an event and raises it in the OnValidate of its own control; a codeunit subscribes), SetFilter with =Order on the Enum field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXE Host ExtVal";
    begin
        Initialize();
        OpenExtVal(P, true);
        StepExtVal(P, '1', false, '=Order');
        WalkExtVal(P);
        Observer.Finish();
    end;

    [Test]
    procedure ExtVal_Edit_NotOrder_Enum()
    // CLAIM: OpenEdit, host ExtVal (a page extension declares an event and raises it in the OnValidate of its own control; a codeunit subscribes), SetFilter with <>Order on the Enum field (a form that applies): the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXE Host ExtVal";
    begin
        Initialize();
        OpenExtVal(P, true);
        StepExtVal(P, '1', false, '<>Order');
        WalkExtVal(P);
        Observer.Finish();
    end;

    [Test]
    procedure ExtVal_Edit_EqOrder_AfterNotQuote()
    // CLAIM: OpenEdit, host ExtVal (a page extension declares an event and raises it in the OnValidate of its own control; a codeunit subscribes), SetFilter with <>Quote and then =Order on the Enum field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXE Host ExtVal";
    begin
        Initialize();
        OpenExtVal(P, true);
        StepExtVal(P, '1', false, '<>Quote');
        StepExtVal(P, '2', false, '=Order');
        WalkExtVal(P);
        Observer.Finish();
    end;

    [Test]
    procedure ExtVal_Edit_EqZero_EqOrder_NotOrder()
    // CLAIM: OpenEdit, host ExtVal (a page extension declares an event and raises it in the OnValidate of its own control; a codeunit subscribes), SetFilter with =0 on the Boolean field, then =Order and then <>Order on the Enum field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXE Host ExtVal";
    begin
        Initialize();
        OpenExtVal(P, true);
        StepExtVal(P, '1', true, '=0');
        StepExtVal(P, '2', false, '=Order');
        StepExtVal(P, '3', false, '<>Order');
        WalkExtVal(P);
        Observer.Finish();
    end;

    [Test]
    procedure CallBack_Edit_EqZero_Boolean()
    // CLAIM: OpenEdit, host CallBack (the page raises an event with IncludeSender; the subscriber calls a procedure of the page extension, which raises the event of the extension), SetFilter with =0 on the Boolean field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXE Host CallBack";
    begin
        Initialize();
        OpenCallBack(P, true);
        StepCallBack(P, '1', true, '=0');
        WalkCallBack(P);
        Observer.Finish();
    end;

    [Test]
    procedure CallBack_Edit_EqOne_Boolean()
    // CLAIM: OpenEdit, host CallBack (the page raises an event with IncludeSender; the subscriber calls a procedure of the page extension, which raises the event of the extension), SetFilter with =1 on the Boolean field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXE Host CallBack";
    begin
        Initialize();
        OpenCallBack(P, true);
        StepCallBack(P, '1', true, '=1');
        WalkCallBack(P);
        Observer.Finish();
    end;

    [Test]
    procedure CallBack_Edit_EqOrder_Enum()
    // CLAIM: OpenEdit, host CallBack (the page raises an event with IncludeSender; the subscriber calls a procedure of the page extension, which raises the event of the extension), SetFilter with =Order on the Enum field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXE Host CallBack";
    begin
        Initialize();
        OpenCallBack(P, true);
        StepCallBack(P, '1', false, '=Order');
        WalkCallBack(P);
        Observer.Finish();
    end;

    [Test]
    procedure CallBack_Edit_NotOrder_Enum()
    // CLAIM: OpenEdit, host CallBack (the page raises an event with IncludeSender; the subscriber calls a procedure of the page extension, which raises the event of the extension), SetFilter with <>Order on the Enum field (a form that applies): the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXE Host CallBack";
    begin
        Initialize();
        OpenCallBack(P, true);
        StepCallBack(P, '1', false, '<>Order');
        WalkCallBack(P);
        Observer.Finish();
    end;

    [Test]
    procedure CallBack_Edit_EqOrder_AfterNotQuote()
    // CLAIM: OpenEdit, host CallBack (the page raises an event with IncludeSender; the subscriber calls a procedure of the page extension, which raises the event of the extension), SetFilter with <>Quote and then =Order on the Enum field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXE Host CallBack";
    begin
        Initialize();
        OpenCallBack(P, true);
        StepCallBack(P, '1', false, '<>Quote');
        StepCallBack(P, '2', false, '=Order');
        WalkCallBack(P);
        Observer.Finish();
    end;

    [Test]
    procedure CallBack_Edit_EqZero_EqOrder_NotOrder()
    // CLAIM: OpenEdit, host CallBack (the page raises an event with IncludeSender; the subscriber calls a procedure of the page extension, which raises the event of the extension), SetFilter with =0 on the Boolean field, then =Order and then <>Order on the Enum field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXE Host CallBack";
    begin
        Initialize();
        OpenCallBack(P, true);
        StepCallBack(P, '1', true, '=0');
        StepCallBack(P, '2', false, '=Order');
        StepCallBack(P, '3', false, '<>Order');
        WalkCallBack(P);
        Observer.Finish();
    end;

    [Test]
    procedure Manual_Edit_EqZero_Boolean()
    // CLAIM: OpenEdit, host Manual (the page raises an event; a codeunit with EventSubscriberInstance = Manual subscribes), SetFilter with =0 on the Boolean field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXE Host Manual";
    begin
        Initialize();
        BindSubscription(ManualSubs);
        OpenManual(P, true);
        StepManual(P, '1', true, '=0');
        WalkManual(P);
        Observer.Finish();
    end;

    [Test]
    procedure Manual_Edit_EqOne_Boolean()
    // CLAIM: OpenEdit, host Manual (the page raises an event; a codeunit with EventSubscriberInstance = Manual subscribes), SetFilter with =1 on the Boolean field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXE Host Manual";
    begin
        Initialize();
        BindSubscription(ManualSubs);
        OpenManual(P, true);
        StepManual(P, '1', true, '=1');
        WalkManual(P);
        Observer.Finish();
    end;

    [Test]
    procedure Manual_Edit_EqOrder_Enum()
    // CLAIM: OpenEdit, host Manual (the page raises an event; a codeunit with EventSubscriberInstance = Manual subscribes), SetFilter with =Order on the Enum field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXE Host Manual";
    begin
        Initialize();
        BindSubscription(ManualSubs);
        OpenManual(P, true);
        StepManual(P, '1', false, '=Order');
        WalkManual(P);
        Observer.Finish();
    end;

    [Test]
    procedure Manual_Edit_NotOrder_Enum()
    // CLAIM: OpenEdit, host Manual (the page raises an event; a codeunit with EventSubscriberInstance = Manual subscribes), SetFilter with <>Order on the Enum field (a form that applies): the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXE Host Manual";
    begin
        Initialize();
        BindSubscription(ManualSubs);
        OpenManual(P, true);
        StepManual(P, '1', false, '<>Order');
        WalkManual(P);
        Observer.Finish();
    end;

    [Test]
    procedure Manual_Edit_EqOrder_AfterNotQuote()
    // CLAIM: OpenEdit, host Manual (the page raises an event; a codeunit with EventSubscriberInstance = Manual subscribes), SetFilter with <>Quote and then =Order on the Enum field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXE Host Manual";
    begin
        Initialize();
        BindSubscription(ManualSubs);
        OpenManual(P, true);
        StepManual(P, '1', false, '<>Quote');
        StepManual(P, '2', false, '=Order');
        WalkManual(P);
        Observer.Finish();
    end;

    [Test]
    procedure Manual_Edit_EqZero_EqOrder_NotOrder()
    // CLAIM: OpenEdit, host Manual (the page raises an event; a codeunit with EventSubscriberInstance = Manual subscribes), SetFilter with =0 on the Boolean field, then =Order and then <>Order on the Enum field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXE Host Manual";
    begin
        Initialize();
        BindSubscription(ManualSubs);
        OpenManual(P, true);
        StepManual(P, '1', true, '=0');
        StepManual(P, '2', false, '=Order');
        StepManual(P, '3', false, '<>Order');
        WalkManual(P);
        Observer.Finish();
    end;

    [Test]
    procedure Manual_Unbound_EqOne_Boolean()
    // CLAIM: OpenEdit, host Manual (the page raises an event; a codeunit with EventSubscriberInstance = Manual subscribes, here not bound), SetFilter with =1 on the Boolean field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXE Host Manual";
    begin
        Initialize();
        OpenManual(P, true);
        StepManual(P, '1', true, '=1');
        WalkManual(P);
        Observer.Finish();
    end;

    [Test]
    procedure Manual_Unbound_EqOrder_Enum()
    // CLAIM: OpenEdit, host Manual (the page raises an event; a codeunit with EventSubscriberInstance = Manual subscribes, here not bound), SetFilter with =Order on the Enum field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXE Host Manual";
    begin
        Initialize();
        OpenManual(P, true);
        StepManual(P, '1', false, '=Order');
        WalkManual(P);
        Observer.Finish();
    end;

    [Test]
    procedure All_Edit_EqZero_Boolean()
    // CLAIM: OpenEdit, host All (the shapes of ExtOpen, ExtVal, CallBack and Manual together), SetFilter with =0 on the Boolean field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXE Host All";
    begin
        Initialize();
        BindSubscription(ManualSubs);
        OpenAll(P, true);
        StepAll(P, '1', true, '=0');
        WalkAll(P);
        Observer.Finish();
    end;

    [Test]
    procedure All_Edit_EqOne_Boolean()
    // CLAIM: OpenEdit, host All (the shapes of ExtOpen, ExtVal, CallBack and Manual together), SetFilter with =1 on the Boolean field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXE Host All";
    begin
        Initialize();
        BindSubscription(ManualSubs);
        OpenAll(P, true);
        StepAll(P, '1', true, '=1');
        WalkAll(P);
        Observer.Finish();
    end;

    [Test]
    procedure All_Edit_EqOrder_Enum()
    // CLAIM: OpenEdit, host All (the shapes of ExtOpen, ExtVal, CallBack and Manual together), SetFilter with =Order on the Enum field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXE Host All";
    begin
        Initialize();
        BindSubscription(ManualSubs);
        OpenAll(P, true);
        StepAll(P, '1', false, '=Order');
        WalkAll(P);
        Observer.Finish();
    end;

    [Test]
    procedure All_Edit_NotOrder_Enum()
    // CLAIM: OpenEdit, host All (the shapes of ExtOpen, ExtVal, CallBack and Manual together), SetFilter with <>Order on the Enum field (a form that applies): the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXE Host All";
    begin
        Initialize();
        BindSubscription(ManualSubs);
        OpenAll(P, true);
        StepAll(P, '1', false, '<>Order');
        WalkAll(P);
        Observer.Finish();
    end;

    [Test]
    procedure All_Edit_EqOrder_AfterNotQuote()
    // CLAIM: OpenEdit, host All (the shapes of ExtOpen, ExtVal, CallBack and Manual together), SetFilter with <>Quote and then =Order on the Enum field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXE Host All";
    begin
        Initialize();
        BindSubscription(ManualSubs);
        OpenAll(P, true);
        StepAll(P, '1', false, '<>Quote');
        StepAll(P, '2', false, '=Order');
        WalkAll(P);
        Observer.Finish();
    end;

    [Test]
    procedure All_Edit_EqZero_EqOrder_NotOrder()
    // CLAIM: OpenEdit, host All (the shapes of ExtOpen, ExtVal, CallBack and Manual together), SetFilter with =0 on the Boolean field, then =Order and then <>Order on the Enum field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXE Host All";
    begin
        Initialize();
        BindSubscription(ManualSubs);
        OpenAll(P, true);
        StepAll(P, '1', true, '=0');
        StepAll(P, '2', false, '=Order');
        StepAll(P, '3', false, '<>Order');
        WalkAll(P);
        Observer.Finish();
    end;

    [Test]
    procedure All_View_EqOne_Boolean()
    // CLAIM: OpenView, host All (the shapes of ExtOpen, ExtVal, CallBack and Manual together), SetFilter with =1 on the Boolean field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXE Host All";
    begin
        Initialize();
        BindSubscription(ManualSubs);
        OpenAll(P, false);
        StepAll(P, '1', true, '=1');
        WalkAll(P);
        Observer.Finish();
    end;

    [Test]
    procedure All_View_EqOrder_Enum()
    // CLAIM: OpenView, host All (the shapes of ExtOpen, ExtVal, CallBack and Manual together), SetFilter with =Order on the Enum field: the filters, the rows and the code that ran.
    var
        P: TestPage "XA HXE Host All";
    begin
        Initialize();
        BindSubscription(ManualSubs);
        OpenAll(P, false);
        StepAll(P, '1', false, '=Order');
        WalkAll(P);
        Observer.Finish();
    end;
}
