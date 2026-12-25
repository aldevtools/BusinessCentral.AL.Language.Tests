// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); cross-app fixture A (HxfXaObjects.al), cross-app fixture B (HxfXbExtensions.al)
// Probe: what TestPage.Filter.SetFilter does with the texts =0, =1, =Order and <>Order on a Worksheet over a temporary table when another app
//   extends the page or its source table, or when the source table has triggers (al-runner issue 8230). WorksheetOpenEditTemp.al and
//   FilterFactsTests.al have the same texts on pages and tables without an extension; host Plain repeats that here as the control.
//   Hosts:
//     Plain    no extension, a table without code (control)
//     CtlExt   a page extension with a control and an action
//     TrigExt  a page extension with OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord
//     TabExt   the source table has a table extension (a field and four triggers)
//     TabTrig  the source table has its own triggers
//     Both     own table triggers, a table extension and a page extension
//     PartExt  a FactBox part (OnAfterGetCurrRecord) that has a page extension with a control and OnAfterGetCurrRecord
//   Six rows: DocType Quote, Order, Return Order, Quote, Order, Return Order; IsHist on rows 3 and 6. The cursor starts on row 3.
//   Observed, each with the triggers that ran since the previous one (R = OnAfterGetRecord, C = OnAfterGetCurrRecord,
//   P and PX = OnAfterGetCurrRecord of the part and of its extension, with the row id; OnOpenPage of the page extension on host TrigExt; OnInsert
//   of the source table on TabTrig and Both, ExtOnBeforeInsert and ExtOnAfterInsert of its table extension on TabExt and Both): open, set
//   (Y when SetFilter returned without an error), get (both filters), id (the current row), ids (a walk from First).
// Results (27.5, 28.5 and 29.0 alike): every host gives the filters and rows of host Plain. SetFilter with =0, =1 or =Order raises nothing and sets no
//   filter; a filter that was set before stays. <>Order applies. The page then stands on the first row of the view, and only the row triggers of
//   the page and of its part run, no table trigger.
// Not measured: an Enum with a value from an enumextension, other part triggers (WorksheetFactBoxAfterFilterTests.al
//   has those on parts without an extension).
// BC versions: 27.5, 28.5, 29.0

codeunit 80018 "XA HXF Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XA HXF Log";
        Observer: Codeunit "Probe Observer";

    local procedure Initialize()
    var
        Info: Record "XA HXF Plain";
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
    local procedure SetPlain(var P: TestPage "XA HXF Host Plain"; OnBool: Boolean; FilterText: Text)
    begin
        if OnBool then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    local procedure CellPlain(Edit: Boolean; OnBool: Boolean; FilterText: Text; NotQuoteFirst: Boolean)
    var
        P: TestPage "XA HXF Host Plain";
        Ok: Boolean;
        Ids: Text;
        Guard: Integer;
    begin
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        P.GoToKey(3);
        if NotQuoteFirst then begin
            P.Filter.SetFilter(DocType, '<>Quote');
            P.GoToKey(3);
        end;
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := SetPlain(P, OnBool, FilterText);
        Observer.Observe('set', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id', P.IdCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
    end;

    [TryFunction]
    local procedure SetCtlExt(var P: TestPage "XA HXF Host CtlExt"; OnBool: Boolean; FilterText: Text)
    begin
        if OnBool then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    local procedure CellCtlExt(Edit: Boolean; OnBool: Boolean; FilterText: Text; NotQuoteFirst: Boolean)
    var
        P: TestPage "XA HXF Host CtlExt";
        Ok: Boolean;
        Ids: Text;
        Guard: Integer;
    begin
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        P.GoToKey(3);
        if NotQuoteFirst then begin
            P.Filter.SetFilter(DocType, '<>Quote');
            P.GoToKey(3);
        end;
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := SetCtlExt(P, OnBool, FilterText);
        Observer.Observe('set', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id', P.IdCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
    end;

    [TryFunction]
    local procedure SetTrigExt(var P: TestPage "XA HXF Host TrigExt"; OnBool: Boolean; FilterText: Text)
    begin
        if OnBool then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    local procedure CellTrigExt(Edit: Boolean; OnBool: Boolean; FilterText: Text; NotQuoteFirst: Boolean)
    var
        P: TestPage "XA HXF Host TrigExt";
        Ok: Boolean;
        Ids: Text;
        Guard: Integer;
    begin
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        P.GoToKey(3);
        if NotQuoteFirst then begin
            P.Filter.SetFilter(DocType, '<>Quote');
            P.GoToKey(3);
        end;
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := SetTrigExt(P, OnBool, FilterText);
        Observer.Observe('set', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id', P.IdCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
    end;

    [TryFunction]
    local procedure SetTabExt(var P: TestPage "XA HXF Host TabExt"; OnBool: Boolean; FilterText: Text)
    begin
        if OnBool then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    local procedure CellTabExt(Edit: Boolean; OnBool: Boolean; FilterText: Text; NotQuoteFirst: Boolean)
    var
        P: TestPage "XA HXF Host TabExt";
        Ok: Boolean;
        Ids: Text;
        Guard: Integer;
    begin
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        P.GoToKey(3);
        if NotQuoteFirst then begin
            P.Filter.SetFilter(DocType, '<>Quote');
            P.GoToKey(3);
        end;
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := SetTabExt(P, OnBool, FilterText);
        Observer.Observe('set', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id', P.IdCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
    end;

    [TryFunction]
    local procedure SetTabTrig(var P: TestPage "XA HXF Host TabTrig"; OnBool: Boolean; FilterText: Text)
    begin
        if OnBool then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    local procedure CellTabTrig(Edit: Boolean; OnBool: Boolean; FilterText: Text; NotQuoteFirst: Boolean)
    var
        P: TestPage "XA HXF Host TabTrig";
        Ok: Boolean;
        Ids: Text;
        Guard: Integer;
    begin
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        P.GoToKey(3);
        if NotQuoteFirst then begin
            P.Filter.SetFilter(DocType, '<>Quote');
            P.GoToKey(3);
        end;
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := SetTabTrig(P, OnBool, FilterText);
        Observer.Observe('set', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id', P.IdCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
    end;

    [TryFunction]
    local procedure SetBoth(var P: TestPage "XA HXF Host Both"; OnBool: Boolean; FilterText: Text)
    begin
        if OnBool then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    local procedure CellBoth(Edit: Boolean; OnBool: Boolean; FilterText: Text; NotQuoteFirst: Boolean)
    var
        P: TestPage "XA HXF Host Both";
        Ok: Boolean;
        Ids: Text;
        Guard: Integer;
    begin
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        P.GoToKey(3);
        if NotQuoteFirst then begin
            P.Filter.SetFilter(DocType, '<>Quote');
            P.GoToKey(3);
        end;
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := SetBoth(P, OnBool, FilterText);
        Observer.Observe('set', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id', P.IdCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
    end;

    [TryFunction]
    local procedure SetPartExt(var P: TestPage "XA HXF Host PartExt"; OnBool: Boolean; FilterText: Text)
    begin
        if OnBool then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    local procedure CellPartExt(Edit: Boolean; OnBool: Boolean; FilterText: Text; NotQuoteFirst: Boolean)
    var
        P: TestPage "XA HXF Host PartExt";
        Ok: Boolean;
        Ids: Text;
        Guard: Integer;
    begin
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        P.GoToKey(3);
        if NotQuoteFirst then begin
            P.Filter.SetFilter(DocType, '<>Quote');
            P.GoToKey(3);
        end;
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := SetPartExt(P, OnBool, FilterText);
        Observer.Observe('set', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart."XB HXF DocCtl".Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
    end;

    [Test]
    procedure Plain_Edit_EqZero_Boolean_NoFilter()
    // CLAIM: OpenEdit, host Plain (no extension, a table without code (control)), SetFilter with =0 on the Boolean field: no error and no filter.
    begin
        Initialize();
        CellPlain(true, true, '=0', false);
        Observer.Expect('open', '3:');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Edit_EqOne_Boolean_NoFilter()
    // CLAIM: OpenEdit, host Plain (no extension, a table without code (control)), SetFilter with =1 on the Boolean field: no error and no filter.
    begin
        Initialize();
        CellPlain(true, true, '=1', false);
        Observer.Expect('open', '3:');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Edit_EqOrder_Enum_NoFilter()
    // CLAIM: OpenEdit, host Plain (no extension, a table without code (control)), SetFilter with =Order on the Enum field: no error and no filter.
    begin
        Initialize();
        CellPlain(true, false, '=Order', false);
        Observer.Expect('open', '3:');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Edit_NotOrder_Enum_FilterApplied()
    // CLAIM: OpenEdit, host Plain (no extension, a table without code (control)), SetFilter with <>Order on the Enum field: the filter applies.
    begin
        Initialize();
        CellPlain(true, false, '<>Order', false);
        Observer.Expect('open', '3:');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '<>1&');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,3,4,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Edit_EqOrder_AfterNotQuote_EarlierFilterStays()
    // CLAIM: OpenEdit, host Plain (no extension, a table without code (control)), SetFilter with <>Quote and then =Order on the Enum field: the first filter stays.
    begin
        Initialize();
        CellPlain(true, false, '=Order', true);
        Observer.Expect('open', '3:');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '<>0&');
        Observer.Expect('id', '2:');
        Observer.Expect('ids', '2,3,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_View_EqOne_Boolean_NoFilter()
    // CLAIM: OpenView, host Plain (no extension, a table without code (control)), SetFilter with =1 on the Boolean field: no error and no filter.
    begin
        Initialize();
        CellPlain(false, true, '=1', false);
        Observer.Expect('open', '3:');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_View_EqOrder_Enum_NoFilter()
    // CLAIM: OpenView, host Plain (no extension, a table without code (control)), SetFilter with =Order on the Enum field: no error and no filter.
    begin
        Initialize();
        CellPlain(false, false, '=Order', false);
        Observer.Expect('open', '3:');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure CtlExt_Edit_EqZero_Boolean_NoFilter()
    // CLAIM: OpenEdit, host CtlExt (a page extension with a control and an action), SetFilter with =0 on the Boolean field: no error and no filter.
    begin
        Initialize();
        CellCtlExt(true, true, '=0', false);
        Observer.Expect('open', '3:');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure CtlExt_Edit_EqOne_Boolean_NoFilter()
    // CLAIM: OpenEdit, host CtlExt (a page extension with a control and an action), SetFilter with =1 on the Boolean field: no error and no filter.
    begin
        Initialize();
        CellCtlExt(true, true, '=1', false);
        Observer.Expect('open', '3:');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure CtlExt_Edit_EqOrder_Enum_NoFilter()
    // CLAIM: OpenEdit, host CtlExt (a page extension with a control and an action), SetFilter with =Order on the Enum field: no error and no filter.
    begin
        Initialize();
        CellCtlExt(true, false, '=Order', false);
        Observer.Expect('open', '3:');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure CtlExt_Edit_NotOrder_Enum_FilterApplied()
    // CLAIM: OpenEdit, host CtlExt (a page extension with a control and an action), SetFilter with <>Order on the Enum field: the filter applies.
    begin
        Initialize();
        CellCtlExt(true, false, '<>Order', false);
        Observer.Expect('open', '3:');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '<>1&');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,3,4,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure CtlExt_Edit_EqOrder_AfterNotQuote_EarlierFilterStays()
    // CLAIM: OpenEdit, host CtlExt (a page extension with a control and an action), SetFilter with <>Quote and then =Order on the Enum field: the first filter stays.
    begin
        Initialize();
        CellCtlExt(true, false, '=Order', true);
        Observer.Expect('open', '3:');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '<>0&');
        Observer.Expect('id', '2:');
        Observer.Expect('ids', '2,3,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TrigExt_Edit_EqZero_Boolean_NoFilter()
    // CLAIM: OpenEdit, host TrigExt (a page extension with OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord), SetFilter with =0 on the Boolean field: no error and no filter.
    begin
        Initialize();
        CellTrigExt(true, true, '=0', false);
        Observer.Expect('open', '3:OnOpenPage;C:0;R:1;R:1;R:2;R:3;R:4;R:5;R:6;R:1;R:1;C:1;R:2;R:2;C:2;R:3;R:3;C:3;');
        Observer.Expect('set', 'Y:R:1;R:2;R:3;R:4;R:5;R:6;R:1;R:1;C:1;');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:R:2;R:2;C:2;R:3;R:3;C:3;R:4;R:4;C:4;R:5;R:5;C:5;R:6;R:6;C:6;');
        Observer.Verify();
    end;

    [Test]
    procedure TrigExt_Edit_EqOne_Boolean_NoFilter()
    // CLAIM: OpenEdit, host TrigExt (a page extension with OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord), SetFilter with =1 on the Boolean field: no error and no filter.
    begin
        Initialize();
        CellTrigExt(true, true, '=1', false);
        Observer.Expect('open', '3:OnOpenPage;C:0;R:1;R:1;R:2;R:3;R:4;R:5;R:6;R:1;R:1;C:1;R:2;R:2;C:2;R:3;R:3;C:3;');
        Observer.Expect('set', 'Y:R:1;R:2;R:3;R:4;R:5;R:6;R:1;R:1;C:1;');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:R:2;R:2;C:2;R:3;R:3;C:3;R:4;R:4;C:4;R:5;R:5;C:5;R:6;R:6;C:6;');
        Observer.Verify();
    end;

    [Test]
    procedure TrigExt_Edit_EqOrder_Enum_NoFilter()
    // CLAIM: OpenEdit, host TrigExt (a page extension with OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord), SetFilter with =Order on the Enum field: no error and no filter.
    begin
        Initialize();
        CellTrigExt(true, false, '=Order', false);
        Observer.Expect('open', '3:OnOpenPage;C:0;R:1;R:1;R:2;R:3;R:4;R:5;R:6;R:1;R:1;C:1;R:2;R:2;C:2;R:3;R:3;C:3;');
        Observer.Expect('set', 'Y:R:1;R:2;R:3;R:4;R:5;R:6;R:1;R:1;C:1;');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:R:2;R:2;C:2;R:3;R:3;C:3;R:4;R:4;C:4;R:5;R:5;C:5;R:6;R:6;C:6;');
        Observer.Verify();
    end;

    [Test]
    procedure TrigExt_Edit_NotOrder_Enum_FilterApplied()
    // CLAIM: OpenEdit, host TrigExt (a page extension with OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord), SetFilter with <>Order on the Enum field: the filter applies.
    begin
        Initialize();
        CellTrigExt(true, false, '<>Order', false);
        Observer.Expect('open', '3:OnOpenPage;C:0;R:1;R:1;R:2;R:3;R:4;R:5;R:6;R:1;R:1;C:1;R:2;R:2;C:2;R:3;R:3;C:3;');
        Observer.Expect('set', 'Y:R:1;R:3;R:4;R:6;R:1;R:1;C:1;');
        Observer.Expect('get', '<>1&');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,3,4,6,:R:3;R:3;C:3;R:4;R:4;C:4;R:6;R:6;C:6;');
        Observer.Verify();
    end;

    [Test]
    procedure TrigExt_Edit_EqOrder_AfterNotQuote_EarlierFilterStays()
    // CLAIM: OpenEdit, host TrigExt (a page extension with OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord), SetFilter with <>Quote and then =Order on the Enum field: the first filter stays.
    begin
        Initialize();
        CellTrigExt(true, false, '=Order', true);
        Observer.Expect('open', '3:OnOpenPage;C:0;R:1;R:1;R:2;R:3;R:4;R:5;R:6;R:1;R:1;C:1;R:2;R:2;C:2;R:3;R:3;C:3;R:2;R:3;R:5;R:6;R:2;R:2;C:2;R:3;R:3;C:3;');
        Observer.Expect('set', 'Y:R:2;R:3;R:5;R:6;R:2;R:2;C:2;');
        Observer.Expect('get', '<>0&');
        Observer.Expect('id', '2:');
        Observer.Expect('ids', '2,3,5,6,:R:3;R:3;C:3;R:5;R:5;C:5;R:6;R:6;C:6;');
        Observer.Verify();
    end;

    [Test]
    procedure TabExt_Edit_EqZero_Boolean_NoFilter()
    // CLAIM: OpenEdit, host TabExt (the source table has a table extension (a field and four triggers)), SetFilter with =0 on the Boolean field: no error and no filter.
    begin
        Initialize();
        CellTabExt(true, true, '=0', false);
        Observer.Expect('open', '3:ExtOnBeforeInsert;ExtOnAfterInsert;ExtOnBeforeInsert;ExtOnAfterInsert;ExtOnBeforeInsert;ExtOnAfterInsert;ExtOnBeforeInsert;ExtOnAfterInsert;ExtOnBeforeInsert;ExtOnAfterInsert;ExtOnBeforeInsert;ExtOnAfterInsert;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TabExt_Edit_EqOne_Boolean_NoFilter()
    // CLAIM: OpenEdit, host TabExt (the source table has a table extension (a field and four triggers)), SetFilter with =1 on the Boolean field: no error and no filter.
    begin
        Initialize();
        CellTabExt(true, true, '=1', false);
        Observer.Expect('open', '3:ExtOnBeforeInsert;ExtOnAfterInsert;ExtOnBeforeInsert;ExtOnAfterInsert;ExtOnBeforeInsert;ExtOnAfterInsert;ExtOnBeforeInsert;ExtOnAfterInsert;ExtOnBeforeInsert;ExtOnAfterInsert;ExtOnBeforeInsert;ExtOnAfterInsert;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TabExt_Edit_EqOrder_Enum_NoFilter()
    // CLAIM: OpenEdit, host TabExt (the source table has a table extension (a field and four triggers)), SetFilter with =Order on the Enum field: no error and no filter.
    begin
        Initialize();
        CellTabExt(true, false, '=Order', false);
        Observer.Expect('open', '3:ExtOnBeforeInsert;ExtOnAfterInsert;ExtOnBeforeInsert;ExtOnAfterInsert;ExtOnBeforeInsert;ExtOnAfterInsert;ExtOnBeforeInsert;ExtOnAfterInsert;ExtOnBeforeInsert;ExtOnAfterInsert;ExtOnBeforeInsert;ExtOnAfterInsert;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TabExt_Edit_NotOrder_Enum_FilterApplied()
    // CLAIM: OpenEdit, host TabExt (the source table has a table extension (a field and four triggers)), SetFilter with <>Order on the Enum field: the filter applies.
    begin
        Initialize();
        CellTabExt(true, false, '<>Order', false);
        Observer.Expect('open', '3:ExtOnBeforeInsert;ExtOnAfterInsert;ExtOnBeforeInsert;ExtOnAfterInsert;ExtOnBeforeInsert;ExtOnAfterInsert;ExtOnBeforeInsert;ExtOnAfterInsert;ExtOnBeforeInsert;ExtOnAfterInsert;ExtOnBeforeInsert;ExtOnAfterInsert;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '<>1&');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,3,4,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TabExt_Edit_EqOrder_AfterNotQuote_EarlierFilterStays()
    // CLAIM: OpenEdit, host TabExt (the source table has a table extension (a field and four triggers)), SetFilter with <>Quote and then =Order on the Enum field: the first filter stays.
    begin
        Initialize();
        CellTabExt(true, false, '=Order', true);
        Observer.Expect('open', '3:ExtOnBeforeInsert;ExtOnAfterInsert;ExtOnBeforeInsert;ExtOnAfterInsert;ExtOnBeforeInsert;ExtOnAfterInsert;ExtOnBeforeInsert;ExtOnAfterInsert;ExtOnBeforeInsert;ExtOnAfterInsert;ExtOnBeforeInsert;ExtOnAfterInsert;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '<>0&');
        Observer.Expect('id', '2:');
        Observer.Expect('ids', '2,3,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TabTrig_Edit_EqZero_Boolean_NoFilter()
    // CLAIM: OpenEdit, host TabTrig (the source table has its own triggers), SetFilter with =0 on the Boolean field: no error and no filter.
    begin
        Initialize();
        CellTabTrig(true, true, '=0', false);
        Observer.Expect('open', '3:OnInsert;OnInsert;OnInsert;OnInsert;OnInsert;OnInsert;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TabTrig_Edit_EqOne_Boolean_NoFilter()
    // CLAIM: OpenEdit, host TabTrig (the source table has its own triggers), SetFilter with =1 on the Boolean field: no error and no filter.
    begin
        Initialize();
        CellTabTrig(true, true, '=1', false);
        Observer.Expect('open', '3:OnInsert;OnInsert;OnInsert;OnInsert;OnInsert;OnInsert;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TabTrig_Edit_EqOrder_Enum_NoFilter()
    // CLAIM: OpenEdit, host TabTrig (the source table has its own triggers), SetFilter with =Order on the Enum field: no error and no filter.
    begin
        Initialize();
        CellTabTrig(true, false, '=Order', false);
        Observer.Expect('open', '3:OnInsert;OnInsert;OnInsert;OnInsert;OnInsert;OnInsert;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TabTrig_Edit_NotOrder_Enum_FilterApplied()
    // CLAIM: OpenEdit, host TabTrig (the source table has its own triggers), SetFilter with <>Order on the Enum field: the filter applies.
    begin
        Initialize();
        CellTabTrig(true, false, '<>Order', false);
        Observer.Expect('open', '3:OnInsert;OnInsert;OnInsert;OnInsert;OnInsert;OnInsert;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '<>1&');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,3,4,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TabTrig_Edit_EqOrder_AfterNotQuote_EarlierFilterStays()
    // CLAIM: OpenEdit, host TabTrig (the source table has its own triggers), SetFilter with <>Quote and then =Order on the Enum field: the first filter stays.
    begin
        Initialize();
        CellTabTrig(true, false, '=Order', true);
        Observer.Expect('open', '3:OnInsert;OnInsert;OnInsert;OnInsert;OnInsert;OnInsert;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '<>0&');
        Observer.Expect('id', '2:');
        Observer.Expect('ids', '2,3,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Edit_EqZero_Boolean_NoFilter()
    // CLAIM: OpenEdit, host Both (own table triggers, a table extension and a page extension), SetFilter with =0 on the Boolean field: no error and no filter.
    begin
        Initialize();
        CellBoth(true, true, '=0', false);
        Observer.Expect('open', '3:ExtOnBeforeInsert;OnInsert;ExtOnAfterInsert;ExtOnBeforeInsert;OnInsert;ExtOnAfterInsert;ExtOnBeforeInsert;OnInsert;ExtOnAfterInsert;ExtOnBeforeInsert;OnInsert;ExtOnAfterInsert;ExtOnBeforeInsert;OnInsert;ExtOnAfterInsert;ExtOnBeforeInsert;OnInsert;ExtOnAfterInsert;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Edit_EqOne_Boolean_NoFilter()
    // CLAIM: OpenEdit, host Both (own table triggers, a table extension and a page extension), SetFilter with =1 on the Boolean field: no error and no filter.
    begin
        Initialize();
        CellBoth(true, true, '=1', false);
        Observer.Expect('open', '3:ExtOnBeforeInsert;OnInsert;ExtOnAfterInsert;ExtOnBeforeInsert;OnInsert;ExtOnAfterInsert;ExtOnBeforeInsert;OnInsert;ExtOnAfterInsert;ExtOnBeforeInsert;OnInsert;ExtOnAfterInsert;ExtOnBeforeInsert;OnInsert;ExtOnAfterInsert;ExtOnBeforeInsert;OnInsert;ExtOnAfterInsert;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Edit_EqOrder_Enum_NoFilter()
    // CLAIM: OpenEdit, host Both (own table triggers, a table extension and a page extension), SetFilter with =Order on the Enum field: no error and no filter.
    begin
        Initialize();
        CellBoth(true, false, '=Order', false);
        Observer.Expect('open', '3:ExtOnBeforeInsert;OnInsert;ExtOnAfterInsert;ExtOnBeforeInsert;OnInsert;ExtOnAfterInsert;ExtOnBeforeInsert;OnInsert;ExtOnAfterInsert;ExtOnBeforeInsert;OnInsert;ExtOnAfterInsert;ExtOnBeforeInsert;OnInsert;ExtOnAfterInsert;ExtOnBeforeInsert;OnInsert;ExtOnAfterInsert;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Edit_NotOrder_Enum_FilterApplied()
    // CLAIM: OpenEdit, host Both (own table triggers, a table extension and a page extension), SetFilter with <>Order on the Enum field: the filter applies.
    begin
        Initialize();
        CellBoth(true, false, '<>Order', false);
        Observer.Expect('open', '3:ExtOnBeforeInsert;OnInsert;ExtOnAfterInsert;ExtOnBeforeInsert;OnInsert;ExtOnAfterInsert;ExtOnBeforeInsert;OnInsert;ExtOnAfterInsert;ExtOnBeforeInsert;OnInsert;ExtOnAfterInsert;ExtOnBeforeInsert;OnInsert;ExtOnAfterInsert;ExtOnBeforeInsert;OnInsert;ExtOnAfterInsert;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '<>1&');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,3,4,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Edit_EqOrder_AfterNotQuote_EarlierFilterStays()
    // CLAIM: OpenEdit, host Both (own table triggers, a table extension and a page extension), SetFilter with <>Quote and then =Order on the Enum field: the first filter stays.
    begin
        Initialize();
        CellBoth(true, false, '=Order', true);
        Observer.Expect('open', '3:ExtOnBeforeInsert;OnInsert;ExtOnAfterInsert;ExtOnBeforeInsert;OnInsert;ExtOnAfterInsert;ExtOnBeforeInsert;OnInsert;ExtOnAfterInsert;ExtOnBeforeInsert;OnInsert;ExtOnAfterInsert;ExtOnBeforeInsert;OnInsert;ExtOnAfterInsert;ExtOnBeforeInsert;OnInsert;ExtOnAfterInsert;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '<>0&');
        Observer.Expect('id', '2:');
        Observer.Expect('ids', '2,3,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_View_EqOne_Boolean_NoFilter()
    // CLAIM: OpenView, host Both (own table triggers, a table extension and a page extension), SetFilter with =1 on the Boolean field: no error and no filter.
    begin
        Initialize();
        CellBoth(false, true, '=1', false);
        Observer.Expect('open', '3:ExtOnBeforeInsert;OnInsert;ExtOnAfterInsert;ExtOnBeforeInsert;OnInsert;ExtOnAfterInsert;ExtOnBeforeInsert;OnInsert;ExtOnAfterInsert;ExtOnBeforeInsert;OnInsert;ExtOnAfterInsert;ExtOnBeforeInsert;OnInsert;ExtOnAfterInsert;ExtOnBeforeInsert;OnInsert;ExtOnAfterInsert;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_View_EqOrder_Enum_NoFilter()
    // CLAIM: OpenView, host Both (own table triggers, a table extension and a page extension), SetFilter with =Order on the Enum field: no error and no filter.
    begin
        Initialize();
        CellBoth(false, false, '=Order', false);
        Observer.Expect('open', '3:ExtOnBeforeInsert;OnInsert;ExtOnAfterInsert;ExtOnBeforeInsert;OnInsert;ExtOnAfterInsert;ExtOnBeforeInsert;OnInsert;ExtOnAfterInsert;ExtOnBeforeInsert;OnInsert;ExtOnAfterInsert;ExtOnBeforeInsert;OnInsert;ExtOnAfterInsert;ExtOnBeforeInsert;OnInsert;ExtOnAfterInsert;');
        Observer.Expect('set', 'Y:');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure PartExt_Edit_EqZero_Boolean_NoFilter()
    // CLAIM: OpenEdit, host PartExt (a FactBox part (OnAfterGetCurrRecord) that has a page extension with a control and OnAfterGetCurrRecord), SetFilter with =0 on the Boolean field: no error and no filter.
    begin
        Initialize();
        CellPartExt(true, true, '=0', false);
        Observer.Expect('open', '3:P:0;PX:0;P:1;PX:1;P:1;PX:1;P:2;PX:2;P:3;PX:3;');
        Observer.Expect('set', 'Y:P:1;PX:1;');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;PX:2;P:3;PX:3;P:4;PX:4;P:5;PX:5;P:6;PX:6;');
        Observer.Verify();
    end;

    [Test]
    procedure PartExt_Edit_EqOne_Boolean_NoFilter()
    // CLAIM: OpenEdit, host PartExt (a FactBox part (OnAfterGetCurrRecord) that has a page extension with a control and OnAfterGetCurrRecord), SetFilter with =1 on the Boolean field: no error and no filter.
    begin
        Initialize();
        CellPartExt(true, true, '=1', false);
        Observer.Expect('open', '3:P:0;PX:0;P:1;PX:1;P:1;PX:1;P:2;PX:2;P:3;PX:3;');
        Observer.Expect('set', 'Y:P:1;PX:1;');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;PX:2;P:3;PX:3;P:4;PX:4;P:5;PX:5;P:6;PX:6;');
        Observer.Verify();
    end;

    [Test]
    procedure PartExt_Edit_EqOrder_Enum_NoFilter()
    // CLAIM: OpenEdit, host PartExt (a FactBox part (OnAfterGetCurrRecord) that has a page extension with a control and OnAfterGetCurrRecord), SetFilter with =Order on the Enum field: no error and no filter.
    begin
        Initialize();
        CellPartExt(true, false, '=Order', false);
        Observer.Expect('open', '3:P:0;PX:0;P:1;PX:1;P:1;PX:1;P:2;PX:2;P:3;PX:3;');
        Observer.Expect('set', 'Y:P:1;PX:1;');
        Observer.Expect('get', '&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;PX:2;P:3;PX:3;P:4;PX:4;P:5;PX:5;P:6;PX:6;');
        Observer.Verify();
    end;

    [Test]
    procedure PartExt_Edit_NotOrder_Enum_FilterApplied()
    // CLAIM: OpenEdit, host PartExt (a FactBox part (OnAfterGetCurrRecord) that has a page extension with a control and OnAfterGetCurrRecord), SetFilter with <>Order on the Enum field: the filter applies.
    begin
        Initialize();
        CellPartExt(true, false, '<>Order', false);
        Observer.Expect('open', '3:P:0;PX:0;P:1;PX:1;P:1;PX:1;P:2;PX:2;P:3;PX:3;');
        Observer.Expect('set', 'Y:P:1;PX:1;');
        Observer.Expect('get', '<>1&');
        Observer.Expect('id', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;PX:3;P:4;PX:4;P:6;PX:6;');
        Observer.Verify();
    end;

    [Test]
    procedure PartExt_Edit_EqOrder_AfterNotQuote_EarlierFilterStays()
    // CLAIM: OpenEdit, host PartExt (a FactBox part (OnAfterGetCurrRecord) that has a page extension with a control and OnAfterGetCurrRecord), SetFilter with <>Quote and then =Order on the Enum field: the first filter stays.
    begin
        Initialize();
        CellPartExt(true, false, '=Order', true);
        Observer.Expect('open', '3:P:0;PX:0;P:1;PX:1;P:1;PX:1;P:2;PX:2;P:3;PX:3;P:2;PX:2;P:3;PX:3;');
        Observer.Expect('set', 'Y:P:2;PX:2;');
        Observer.Expect('get', '<>0&');
        Observer.Expect('id', '2:');
        Observer.Expect('part', '2,Order:');
        Observer.Expect('ids', '2,3,5,6,:P:3;PX:3;P:5;PX:5;P:6;PX:6;');
        Observer.Verify();
    end;
}
