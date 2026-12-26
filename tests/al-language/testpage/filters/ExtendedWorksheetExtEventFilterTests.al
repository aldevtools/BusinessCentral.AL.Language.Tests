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
// Results on BC 28.5 (a local server); the CI run confirms them on 27.5 and 29.0:
//   Every host gives the filters and the rows of host Plain. =0 and =1 on the Boolean field and =Order on the Enum field raise no error and set no
//   filter; they leave a filter that was there before as it is. <>Order and <>Quote do set a filter (GetFilter <>1 and <>0). Every SetFilter
//   call moves the cursor to the first row of the view, also when it sets no filter.
//   No subscriber runs at a SetFilter call or in the walk after it: the events of the page extension and of the page run only at open, at the fill
//   action and at the OnValidate of the control of the extension.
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
    procedure TestFilter_SetFilter_PlainEditEqZeroBoolean_NoFilter()
    // CLAIM: OpenEdit, host Plain (no extension, no subscriber (control)), SetFilter with =0 on the Boolean field: no error, both fields keep no filter, the walk gives rows 1,2,3,4,5,6.
    var
        P: TestPage "XA HXE Host Plain";
    begin
        Initialize();
        OpenPlain(P, true);
        StepPlain(P, '1', true, '=0');
        WalkPlain(P);
        Observer.Expect('open', '3:');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_PlainEditEqOneBoolean_NoFilter()
    // CLAIM: OpenEdit, host Plain (no extension, no subscriber (control)), SetFilter with =1 on the Boolean field: no error, both fields keep no filter, the walk gives rows 1,2,3,4,5,6.
    var
        P: TestPage "XA HXE Host Plain";
    begin
        Initialize();
        OpenPlain(P, true);
        StepPlain(P, '1', true, '=1');
        WalkPlain(P);
        Observer.Expect('open', '3:');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_PlainEditEqOrderEnum_NoFilter()
    // CLAIM: OpenEdit, host Plain (no extension, no subscriber (control)), SetFilter with =Order on the Enum field: no error, both fields keep no filter, the walk gives rows 1,2,3,4,5,6.
    var
        P: TestPage "XA HXE Host Plain";
    begin
        Initialize();
        OpenPlain(P, true);
        StepPlain(P, '1', false, '=Order');
        WalkPlain(P);
        Observer.Expect('open', '3:');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_PlainEditNotOrderEnum_FilterNotOrder()
    // CLAIM: OpenEdit, host Plain (no extension, no subscriber (control)), SetFilter with <>Order on the Enum field (a form that applies): no error, the Enum field has the filter <>1, the walk gives rows 1,3,4,6.
    var
        P: TestPage "XA HXE Host Plain";
    begin
        Initialize();
        OpenPlain(P, true);
        StepPlain(P, '1', false, '<>Order');
        WalkPlain(P);
        Observer.Expect('open', '3:');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('ids', '1,3,4,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_PlainEditEqOrderAfterNotQuote_FilterNotQuote()
    // CLAIM: OpenEdit, host Plain (no extension, no subscriber (control)), SetFilter with <>Quote and then =Order on the Enum field: no error, the Enum field keeps the filter <>0, the walk gives rows 2,3,5,6.
    var
        P: TestPage "XA HXE Host Plain";
    begin
        Initialize();
        OpenPlain(P, true);
        StepPlain(P, '1', false, '<>Quote');
        StepPlain(P, '2', false, '=Order');
        WalkPlain(P);
        Observer.Expect('open', '3:');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '<>0&');
        Observer.Expect('id1', '2:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '<>0&');
        Observer.Expect('id2', '2:');
        Observer.Expect('ids', '2,3,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_PlainEditEqZeroEqOrderNotOrder_FilterNotOrder()
    // CLAIM: OpenEdit, host Plain (no extension, no subscriber (control)), SetFilter with =0 on the Boolean field, then =Order and then <>Order on the Enum field: no error, the Enum field has the filter <>1, the walk gives rows 1,3,4,6.
    var
        P: TestPage "XA HXE Host Plain";
    begin
        Initialize();
        OpenPlain(P, true);
        StepPlain(P, '1', true, '=0');
        StepPlain(P, '2', false, '=Order');
        StepPlain(P, '3', false, '<>Order');
        WalkPlain(P);
        Observer.Expect('open', '3:');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('set3', 'Y:');
        Observer.Expect('get3', '<>1&');
        Observer.Expect('id3', '1:');
        Observer.Expect('ids', '1,3,4,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_PlainViewEqOneBoolean_NoFilter()
    // CLAIM: OpenView, host Plain (no extension, no subscriber (control)), SetFilter with =1 on the Boolean field: no error, both fields keep no filter, the walk gives rows 1,2,3,4,5,6.
    var
        P: TestPage "XA HXE Host Plain";
    begin
        Initialize();
        OpenPlain(P, false);
        StepPlain(P, '1', true, '=1');
        WalkPlain(P);
        Observer.Expect('open', '3:');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_PlainViewEqOrderEnum_NoFilter()
    // CLAIM: OpenView, host Plain (no extension, no subscriber (control)), SetFilter with =Order on the Enum field: no error, both fields keep no filter, the walk gives rows 1,2,3,4,5,6.
    var
        P: TestPage "XA HXE Host Plain";
    begin
        Initialize();
        OpenPlain(P, false);
        StepPlain(P, '1', false, '=Order');
        WalkPlain(P);
        Observer.Expect('open', '3:');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_ExtOpenEditEqZeroBoolean_NoFilter()
    // CLAIM: OpenEdit, host ExtOpen (a page extension declares an event and raises it in its own OnOpenPage; a codeunit subscribes), SetFilter with =0 on the Boolean field: no error, both fields keep no filter, the walk gives rows 1,2,3,4,5,6.
    var
        P: TestPage "XA HXE Host ExtOpen";
    begin
        Initialize();
        OpenExtOpen(P, true);
        StepExtOpen(P, '1', true, '=0');
        WalkExtOpen(P);
        Observer.Expect('open', '3:XOpen;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_ExtOpenEditEqOneBoolean_NoFilter()
    // CLAIM: OpenEdit, host ExtOpen (a page extension declares an event and raises it in its own OnOpenPage; a codeunit subscribes), SetFilter with =1 on the Boolean field: no error, both fields keep no filter, the walk gives rows 1,2,3,4,5,6.
    var
        P: TestPage "XA HXE Host ExtOpen";
    begin
        Initialize();
        OpenExtOpen(P, true);
        StepExtOpen(P, '1', true, '=1');
        WalkExtOpen(P);
        Observer.Expect('open', '3:XOpen;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_ExtOpenEditEqOrderEnum_NoFilter()
    // CLAIM: OpenEdit, host ExtOpen (a page extension declares an event and raises it in its own OnOpenPage; a codeunit subscribes), SetFilter with =Order on the Enum field: no error, both fields keep no filter, the walk gives rows 1,2,3,4,5,6.
    var
        P: TestPage "XA HXE Host ExtOpen";
    begin
        Initialize();
        OpenExtOpen(P, true);
        StepExtOpen(P, '1', false, '=Order');
        WalkExtOpen(P);
        Observer.Expect('open', '3:XOpen;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_ExtOpenEditNotOrderEnum_FilterNotOrder()
    // CLAIM: OpenEdit, host ExtOpen (a page extension declares an event and raises it in its own OnOpenPage; a codeunit subscribes), SetFilter with <>Order on the Enum field (a form that applies): no error, the Enum field has the filter <>1, the walk gives rows 1,3,4,6.
    var
        P: TestPage "XA HXE Host ExtOpen";
    begin
        Initialize();
        OpenExtOpen(P, true);
        StepExtOpen(P, '1', false, '<>Order');
        WalkExtOpen(P);
        Observer.Expect('open', '3:XOpen;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('ids', '1,3,4,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_ExtOpenEditEqOrderAfterNotQuote_FilterNotQuote()
    // CLAIM: OpenEdit, host ExtOpen (a page extension declares an event and raises it in its own OnOpenPage; a codeunit subscribes), SetFilter with <>Quote and then =Order on the Enum field: no error, the Enum field keeps the filter <>0, the walk gives rows 2,3,5,6.
    var
        P: TestPage "XA HXE Host ExtOpen";
    begin
        Initialize();
        OpenExtOpen(P, true);
        StepExtOpen(P, '1', false, '<>Quote');
        StepExtOpen(P, '2', false, '=Order');
        WalkExtOpen(P);
        Observer.Expect('open', '3:XOpen;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '<>0&');
        Observer.Expect('id1', '2:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '<>0&');
        Observer.Expect('id2', '2:');
        Observer.Expect('ids', '2,3,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_ExtOpenEditEqZeroEqOrderNotOrder_FilterNotOrder()
    // CLAIM: OpenEdit, host ExtOpen (a page extension declares an event and raises it in its own OnOpenPage; a codeunit subscribes), SetFilter with =0 on the Boolean field, then =Order and then <>Order on the Enum field: no error, the Enum field has the filter <>1, the walk gives rows 1,3,4,6.
    var
        P: TestPage "XA HXE Host ExtOpen";
    begin
        Initialize();
        OpenExtOpen(P, true);
        StepExtOpen(P, '1', true, '=0');
        StepExtOpen(P, '2', false, '=Order');
        StepExtOpen(P, '3', false, '<>Order');
        WalkExtOpen(P);
        Observer.Expect('open', '3:XOpen;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('set3', 'Y:');
        Observer.Expect('get3', '<>1&');
        Observer.Expect('id3', '1:');
        Observer.Expect('ids', '1,3,4,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_ExtValEditEqZeroBoolean_NoFilter()
    // CLAIM: OpenEdit, host ExtVal (a page extension declares an event and raises it in the OnValidate of its own control; a codeunit subscribes), SetFilter with =0 on the Boolean field: no error, both fields keep no filter, the walk gives rows 1,2,3,4,5,6.
    var
        P: TestPage "XA HXE Host ExtVal";
    begin
        Initialize();
        OpenExtVal(P, true);
        StepExtVal(P, '1', true, '=0');
        WalkExtVal(P);
        Observer.Expect('open', '3:');
        Observer.Expect('crit', '3:XCrit abc;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_ExtValEditEqOneBoolean_NoFilter()
    // CLAIM: OpenEdit, host ExtVal (a page extension declares an event and raises it in the OnValidate of its own control; a codeunit subscribes), SetFilter with =1 on the Boolean field: no error, both fields keep no filter, the walk gives rows 1,2,3,4,5,6.
    var
        P: TestPage "XA HXE Host ExtVal";
    begin
        Initialize();
        OpenExtVal(P, true);
        StepExtVal(P, '1', true, '=1');
        WalkExtVal(P);
        Observer.Expect('open', '3:');
        Observer.Expect('crit', '3:XCrit abc;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_ExtValEditEqOrderEnum_NoFilter()
    // CLAIM: OpenEdit, host ExtVal (a page extension declares an event and raises it in the OnValidate of its own control; a codeunit subscribes), SetFilter with =Order on the Enum field: no error, both fields keep no filter, the walk gives rows 1,2,3,4,5,6.
    var
        P: TestPage "XA HXE Host ExtVal";
    begin
        Initialize();
        OpenExtVal(P, true);
        StepExtVal(P, '1', false, '=Order');
        WalkExtVal(P);
        Observer.Expect('open', '3:');
        Observer.Expect('crit', '3:XCrit abc;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_ExtValEditNotOrderEnum_FilterNotOrder()
    // CLAIM: OpenEdit, host ExtVal (a page extension declares an event and raises it in the OnValidate of its own control; a codeunit subscribes), SetFilter with <>Order on the Enum field (a form that applies): no error, the Enum field has the filter <>1, the walk gives rows 1,3,4,6.
    var
        P: TestPage "XA HXE Host ExtVal";
    begin
        Initialize();
        OpenExtVal(P, true);
        StepExtVal(P, '1', false, '<>Order');
        WalkExtVal(P);
        Observer.Expect('open', '3:');
        Observer.Expect('crit', '3:XCrit abc;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('ids', '1,3,4,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_ExtValEditEqOrderAfterNotQuote_FilterNotQuote()
    // CLAIM: OpenEdit, host ExtVal (a page extension declares an event and raises it in the OnValidate of its own control; a codeunit subscribes), SetFilter with <>Quote and then =Order on the Enum field: no error, the Enum field keeps the filter <>0, the walk gives rows 2,3,5,6.
    var
        P: TestPage "XA HXE Host ExtVal";
    begin
        Initialize();
        OpenExtVal(P, true);
        StepExtVal(P, '1', false, '<>Quote');
        StepExtVal(P, '2', false, '=Order');
        WalkExtVal(P);
        Observer.Expect('open', '3:');
        Observer.Expect('crit', '3:XCrit abc;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '<>0&');
        Observer.Expect('id1', '2:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '<>0&');
        Observer.Expect('id2', '2:');
        Observer.Expect('ids', '2,3,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_ExtValEditEqZeroEqOrderNotOrder_FilterNotOrder()
    // CLAIM: OpenEdit, host ExtVal (a page extension declares an event and raises it in the OnValidate of its own control; a codeunit subscribes), SetFilter with =0 on the Boolean field, then =Order and then <>Order on the Enum field: no error, the Enum field has the filter <>1, the walk gives rows 1,3,4,6.
    var
        P: TestPage "XA HXE Host ExtVal";
    begin
        Initialize();
        OpenExtVal(P, true);
        StepExtVal(P, '1', true, '=0');
        StepExtVal(P, '2', false, '=Order');
        StepExtVal(P, '3', false, '<>Order');
        WalkExtVal(P);
        Observer.Expect('open', '3:');
        Observer.Expect('crit', '3:XCrit abc;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('set3', 'Y:');
        Observer.Expect('get3', '<>1&');
        Observer.Expect('id3', '1:');
        Observer.Expect('ids', '1,3,4,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_CallBackEditEqZeroBoolean_NoFilter()
    // CLAIM: OpenEdit, host CallBack (the page raises an event with IncludeSender; the subscriber calls a procedure of the page extension, which raises the event of the extension), SetFilter with =0 on the Boolean field: no error, both fields keep no filter, the walk gives rows 1,2,3,4,5,6.
    var
        P: TestPage "XA HXE Host CallBack";
    begin
        Initialize();
        OpenCallBack(P, true);
        StepCallBack(P, '1', true, '=0');
        WalkCallBack(P);
        Observer.Expect('open', '3:EvOpen;XClear;EvFill;XClear;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_CallBackEditEqOneBoolean_NoFilter()
    // CLAIM: OpenEdit, host CallBack (the page raises an event with IncludeSender; the subscriber calls a procedure of the page extension, which raises the event of the extension), SetFilter with =1 on the Boolean field: no error, both fields keep no filter, the walk gives rows 1,2,3,4,5,6.
    var
        P: TestPage "XA HXE Host CallBack";
    begin
        Initialize();
        OpenCallBack(P, true);
        StepCallBack(P, '1', true, '=1');
        WalkCallBack(P);
        Observer.Expect('open', '3:EvOpen;XClear;EvFill;XClear;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_CallBackEditEqOrderEnum_NoFilter()
    // CLAIM: OpenEdit, host CallBack (the page raises an event with IncludeSender; the subscriber calls a procedure of the page extension, which raises the event of the extension), SetFilter with =Order on the Enum field: no error, both fields keep no filter, the walk gives rows 1,2,3,4,5,6.
    var
        P: TestPage "XA HXE Host CallBack";
    begin
        Initialize();
        OpenCallBack(P, true);
        StepCallBack(P, '1', false, '=Order');
        WalkCallBack(P);
        Observer.Expect('open', '3:EvOpen;XClear;EvFill;XClear;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_CallBackEditNotOrderEnum_FilterNotOrder()
    // CLAIM: OpenEdit, host CallBack (the page raises an event with IncludeSender; the subscriber calls a procedure of the page extension, which raises the event of the extension), SetFilter with <>Order on the Enum field (a form that applies): no error, the Enum field has the filter <>1, the walk gives rows 1,3,4,6.
    var
        P: TestPage "XA HXE Host CallBack";
    begin
        Initialize();
        OpenCallBack(P, true);
        StepCallBack(P, '1', false, '<>Order');
        WalkCallBack(P);
        Observer.Expect('open', '3:EvOpen;XClear;EvFill;XClear;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('ids', '1,3,4,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_CallBackEditEqOrderAfterNotQuote_FilterNotQuote()
    // CLAIM: OpenEdit, host CallBack (the page raises an event with IncludeSender; the subscriber calls a procedure of the page extension, which raises the event of the extension), SetFilter with <>Quote and then =Order on the Enum field: no error, the Enum field keeps the filter <>0, the walk gives rows 2,3,5,6.
    var
        P: TestPage "XA HXE Host CallBack";
    begin
        Initialize();
        OpenCallBack(P, true);
        StepCallBack(P, '1', false, '<>Quote');
        StepCallBack(P, '2', false, '=Order');
        WalkCallBack(P);
        Observer.Expect('open', '3:EvOpen;XClear;EvFill;XClear;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '<>0&');
        Observer.Expect('id1', '2:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '<>0&');
        Observer.Expect('id2', '2:');
        Observer.Expect('ids', '2,3,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_CallBackEditEqZeroEqOrderNotOrder_FilterNotOrder()
    // CLAIM: OpenEdit, host CallBack (the page raises an event with IncludeSender; the subscriber calls a procedure of the page extension, which raises the event of the extension), SetFilter with =0 on the Boolean field, then =Order and then <>Order on the Enum field: no error, the Enum field has the filter <>1, the walk gives rows 1,3,4,6.
    var
        P: TestPage "XA HXE Host CallBack";
    begin
        Initialize();
        OpenCallBack(P, true);
        StepCallBack(P, '1', true, '=0');
        StepCallBack(P, '2', false, '=Order');
        StepCallBack(P, '3', false, '<>Order');
        WalkCallBack(P);
        Observer.Expect('open', '3:EvOpen;XClear;EvFill;XClear;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('set3', 'Y:');
        Observer.Expect('get3', '<>1&');
        Observer.Expect('id3', '1:');
        Observer.Expect('ids', '1,3,4,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_ManualEditEqZeroBoolean_NoFilter()
    // CLAIM: OpenEdit, host Manual (the page raises an event; a codeunit with EventSubscriberInstance = Manual subscribes), SetFilter with =0 on the Boolean field: no error, both fields keep no filter, the walk gives rows 1,2,3,4,5,6.
    var
        P: TestPage "XA HXE Host Manual";
    begin
        Initialize();
        BindSubscription(ManualSubs);
        OpenManual(P, true);
        StepManual(P, '1', true, '=0');
        WalkManual(P);
        Observer.Expect('open', '3:MOpen;MFill;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_ManualEditEqOneBoolean_NoFilter()
    // CLAIM: OpenEdit, host Manual (the page raises an event; a codeunit with EventSubscriberInstance = Manual subscribes), SetFilter with =1 on the Boolean field: no error, both fields keep no filter, the walk gives rows 1,2,3,4,5,6.
    var
        P: TestPage "XA HXE Host Manual";
    begin
        Initialize();
        BindSubscription(ManualSubs);
        OpenManual(P, true);
        StepManual(P, '1', true, '=1');
        WalkManual(P);
        Observer.Expect('open', '3:MOpen;MFill;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_ManualEditEqOrderEnum_NoFilter()
    // CLAIM: OpenEdit, host Manual (the page raises an event; a codeunit with EventSubscriberInstance = Manual subscribes), SetFilter with =Order on the Enum field: no error, both fields keep no filter, the walk gives rows 1,2,3,4,5,6.
    var
        P: TestPage "XA HXE Host Manual";
    begin
        Initialize();
        BindSubscription(ManualSubs);
        OpenManual(P, true);
        StepManual(P, '1', false, '=Order');
        WalkManual(P);
        Observer.Expect('open', '3:MOpen;MFill;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_ManualEditNotOrderEnum_FilterNotOrder()
    // CLAIM: OpenEdit, host Manual (the page raises an event; a codeunit with EventSubscriberInstance = Manual subscribes), SetFilter with <>Order on the Enum field (a form that applies): no error, the Enum field has the filter <>1, the walk gives rows 1,3,4,6.
    var
        P: TestPage "XA HXE Host Manual";
    begin
        Initialize();
        BindSubscription(ManualSubs);
        OpenManual(P, true);
        StepManual(P, '1', false, '<>Order');
        WalkManual(P);
        Observer.Expect('open', '3:MOpen;MFill;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('ids', '1,3,4,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_ManualEditEqOrderAfterNotQuote_FilterNotQuote()
    // CLAIM: OpenEdit, host Manual (the page raises an event; a codeunit with EventSubscriberInstance = Manual subscribes), SetFilter with <>Quote and then =Order on the Enum field: no error, the Enum field keeps the filter <>0, the walk gives rows 2,3,5,6.
    var
        P: TestPage "XA HXE Host Manual";
    begin
        Initialize();
        BindSubscription(ManualSubs);
        OpenManual(P, true);
        StepManual(P, '1', false, '<>Quote');
        StepManual(P, '2', false, '=Order');
        WalkManual(P);
        Observer.Expect('open', '3:MOpen;MFill;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '<>0&');
        Observer.Expect('id1', '2:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '<>0&');
        Observer.Expect('id2', '2:');
        Observer.Expect('ids', '2,3,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_ManualEditEqZeroEqOrderNotOrder_FilterNotOrder()
    // CLAIM: OpenEdit, host Manual (the page raises an event; a codeunit with EventSubscriberInstance = Manual subscribes), SetFilter with =0 on the Boolean field, then =Order and then <>Order on the Enum field: no error, the Enum field has the filter <>1, the walk gives rows 1,3,4,6.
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
        Observer.Expect('open', '3:MOpen;MFill;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('set3', 'Y:');
        Observer.Expect('get3', '<>1&');
        Observer.Expect('id3', '1:');
        Observer.Expect('ids', '1,3,4,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_ManualUnboundEqOneBoolean_NoFilter()
    // CLAIM: OpenEdit, host Manual (the page raises an event; a codeunit with EventSubscriberInstance = Manual subscribes, here not bound), SetFilter with =1 on the Boolean field: no error, both fields keep no filter, the walk gives rows 1,2,3,4,5,6.
    var
        P: TestPage "XA HXE Host Manual";
    begin
        Initialize();
        OpenManual(P, true);
        StepManual(P, '1', true, '=1');
        WalkManual(P);
        Observer.Expect('open', '3:');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_ManualUnboundEqOrderEnum_NoFilter()
    // CLAIM: OpenEdit, host Manual (the page raises an event; a codeunit with EventSubscriberInstance = Manual subscribes, here not bound), SetFilter with =Order on the Enum field: no error, both fields keep no filter, the walk gives rows 1,2,3,4,5,6.
    var
        P: TestPage "XA HXE Host Manual";
    begin
        Initialize();
        OpenManual(P, true);
        StepManual(P, '1', false, '=Order');
        WalkManual(P);
        Observer.Expect('open', '3:');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_AllEditEqZeroBoolean_NoFilter()
    // CLAIM: OpenEdit, host All (the shapes of ExtOpen, ExtVal, CallBack and Manual together), SetFilter with =0 on the Boolean field: no error, both fields keep no filter, the walk gives rows 1,2,3,4,5,6.
    var
        P: TestPage "XA HXE Host All";
    begin
        Initialize();
        BindSubscription(ManualSubs);
        OpenAll(P, true);
        StepAll(P, '1', true, '=0');
        WalkAll(P);
        Observer.Expect('open', '3:EvOpen;XClear;MOpen;XOpen;EvFill;XClear;MFill;');
        Observer.Expect('crit', '3:XCrit abc;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_AllEditEqOneBoolean_NoFilter()
    // CLAIM: OpenEdit, host All (the shapes of ExtOpen, ExtVal, CallBack and Manual together), SetFilter with =1 on the Boolean field: no error, both fields keep no filter, the walk gives rows 1,2,3,4,5,6.
    var
        P: TestPage "XA HXE Host All";
    begin
        Initialize();
        BindSubscription(ManualSubs);
        OpenAll(P, true);
        StepAll(P, '1', true, '=1');
        WalkAll(P);
        Observer.Expect('open', '3:EvOpen;XClear;MOpen;XOpen;EvFill;XClear;MFill;');
        Observer.Expect('crit', '3:XCrit abc;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_AllEditEqOrderEnum_NoFilter()
    // CLAIM: OpenEdit, host All (the shapes of ExtOpen, ExtVal, CallBack and Manual together), SetFilter with =Order on the Enum field: no error, both fields keep no filter, the walk gives rows 1,2,3,4,5,6.
    var
        P: TestPage "XA HXE Host All";
    begin
        Initialize();
        BindSubscription(ManualSubs);
        OpenAll(P, true);
        StepAll(P, '1', false, '=Order');
        WalkAll(P);
        Observer.Expect('open', '3:EvOpen;XClear;MOpen;XOpen;EvFill;XClear;MFill;');
        Observer.Expect('crit', '3:XCrit abc;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_AllEditNotOrderEnum_FilterNotOrder()
    // CLAIM: OpenEdit, host All (the shapes of ExtOpen, ExtVal, CallBack and Manual together), SetFilter with <>Order on the Enum field (a form that applies): no error, the Enum field has the filter <>1, the walk gives rows 1,3,4,6.
    var
        P: TestPage "XA HXE Host All";
    begin
        Initialize();
        BindSubscription(ManualSubs);
        OpenAll(P, true);
        StepAll(P, '1', false, '<>Order');
        WalkAll(P);
        Observer.Expect('open', '3:EvOpen;XClear;MOpen;XOpen;EvFill;XClear;MFill;');
        Observer.Expect('crit', '3:XCrit abc;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('ids', '1,3,4,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_AllEditEqOrderAfterNotQuote_FilterNotQuote()
    // CLAIM: OpenEdit, host All (the shapes of ExtOpen, ExtVal, CallBack and Manual together), SetFilter with <>Quote and then =Order on the Enum field: no error, the Enum field keeps the filter <>0, the walk gives rows 2,3,5,6.
    var
        P: TestPage "XA HXE Host All";
    begin
        Initialize();
        BindSubscription(ManualSubs);
        OpenAll(P, true);
        StepAll(P, '1', false, '<>Quote');
        StepAll(P, '2', false, '=Order');
        WalkAll(P);
        Observer.Expect('open', '3:EvOpen;XClear;MOpen;XOpen;EvFill;XClear;MFill;');
        Observer.Expect('crit', '3:XCrit abc;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '<>0&');
        Observer.Expect('id1', '2:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '<>0&');
        Observer.Expect('id2', '2:');
        Observer.Expect('ids', '2,3,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_AllEditEqZeroEqOrderNotOrder_FilterNotOrder()
    // CLAIM: OpenEdit, host All (the shapes of ExtOpen, ExtVal, CallBack and Manual together), SetFilter with =0 on the Boolean field, then =Order and then <>Order on the Enum field: no error, the Enum field has the filter <>1, the walk gives rows 1,3,4,6.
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
        Observer.Expect('open', '3:EvOpen;XClear;MOpen;XOpen;EvFill;XClear;MFill;');
        Observer.Expect('crit', '3:XCrit abc;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('set3', 'Y:');
        Observer.Expect('get3', '<>1&');
        Observer.Expect('id3', '1:');
        Observer.Expect('ids', '1,3,4,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_AllViewEqOneBoolean_NoFilter()
    // CLAIM: OpenView, host All (the shapes of ExtOpen, ExtVal, CallBack and Manual together), SetFilter with =1 on the Boolean field: no error, both fields keep no filter, the walk gives rows 1,2,3,4,5,6.
    var
        P: TestPage "XA HXE Host All";
    begin
        Initialize();
        BindSubscription(ManualSubs);
        OpenAll(P, false);
        StepAll(P, '1', true, '=1');
        WalkAll(P);
        Observer.Expect('open', '3:EvOpen;XClear;MOpen;XOpen;EvFill;XClear;MFill;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_AllViewEqOrderEnum_NoFilter()
    // CLAIM: OpenView, host All (the shapes of ExtOpen, ExtVal, CallBack and Manual together), SetFilter with =Order on the Enum field: no error, both fields keep no filter, the walk gives rows 1,2,3,4,5,6.
    var
        P: TestPage "XA HXE Host All";
    begin
        Initialize();
        BindSubscription(ManualSubs);
        OpenAll(P, false);
        StepAll(P, '1', false, '=Order');
        WalkAll(P);
        Observer.Expect('open', '3:EvOpen;XClear;MOpen;XOpen;EvFill;XClear;MFill;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;
}
