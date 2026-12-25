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
//   P and PX = OnAfterGetCurrRecord of the part and of its extension, with the row id): open, set
//   (Y when SetFilter returned without an error), get (both filters), id (the current row), ids (a walk from First).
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
    procedure Plain_Edit_EqZero_Boolean()
    begin
        Initialize();
        CellPlain(true, true, '=0', false);
        Observer.Finish();
    end;

    [Test]
    procedure Plain_Edit_EqOne_Boolean()
    begin
        Initialize();
        CellPlain(true, true, '=1', false);
        Observer.Finish();
    end;

    [Test]
    procedure Plain_Edit_EqOrder_Enum()
    begin
        Initialize();
        CellPlain(true, false, '=Order', false);
        Observer.Finish();
    end;

    [Test]
    procedure Plain_Edit_NotOrder_Enum()
    begin
        Initialize();
        CellPlain(true, false, '<>Order', false);
        Observer.Finish();
    end;

    [Test]
    procedure Plain_Edit_EqOrder_AfterNotQuote()
    begin
        Initialize();
        CellPlain(true, false, '=Order', true);
        Observer.Finish();
    end;

    [Test]
    procedure Plain_View_EqOne_Boolean()
    begin
        Initialize();
        CellPlain(false, true, '=1', false);
        Observer.Finish();
    end;

    [Test]
    procedure Plain_View_EqOrder_Enum()
    begin
        Initialize();
        CellPlain(false, false, '=Order', false);
        Observer.Finish();
    end;

    [Test]
    procedure CtlExt_Edit_EqZero_Boolean()
    begin
        Initialize();
        CellCtlExt(true, true, '=0', false);
        Observer.Finish();
    end;

    [Test]
    procedure CtlExt_Edit_EqOne_Boolean()
    begin
        Initialize();
        CellCtlExt(true, true, '=1', false);
        Observer.Finish();
    end;

    [Test]
    procedure CtlExt_Edit_EqOrder_Enum()
    begin
        Initialize();
        CellCtlExt(true, false, '=Order', false);
        Observer.Finish();
    end;

    [Test]
    procedure CtlExt_Edit_NotOrder_Enum()
    begin
        Initialize();
        CellCtlExt(true, false, '<>Order', false);
        Observer.Finish();
    end;

    [Test]
    procedure CtlExt_Edit_EqOrder_AfterNotQuote()
    begin
        Initialize();
        CellCtlExt(true, false, '=Order', true);
        Observer.Finish();
    end;

    [Test]
    procedure TrigExt_Edit_EqZero_Boolean()
    begin
        Initialize();
        CellTrigExt(true, true, '=0', false);
        Observer.Finish();
    end;

    [Test]
    procedure TrigExt_Edit_EqOne_Boolean()
    begin
        Initialize();
        CellTrigExt(true, true, '=1', false);
        Observer.Finish();
    end;

    [Test]
    procedure TrigExt_Edit_EqOrder_Enum()
    begin
        Initialize();
        CellTrigExt(true, false, '=Order', false);
        Observer.Finish();
    end;

    [Test]
    procedure TrigExt_Edit_NotOrder_Enum()
    begin
        Initialize();
        CellTrigExt(true, false, '<>Order', false);
        Observer.Finish();
    end;

    [Test]
    procedure TrigExt_Edit_EqOrder_AfterNotQuote()
    begin
        Initialize();
        CellTrigExt(true, false, '=Order', true);
        Observer.Finish();
    end;

    [Test]
    procedure TabExt_Edit_EqZero_Boolean()
    begin
        Initialize();
        CellTabExt(true, true, '=0', false);
        Observer.Finish();
    end;

    [Test]
    procedure TabExt_Edit_EqOne_Boolean()
    begin
        Initialize();
        CellTabExt(true, true, '=1', false);
        Observer.Finish();
    end;

    [Test]
    procedure TabExt_Edit_EqOrder_Enum()
    begin
        Initialize();
        CellTabExt(true, false, '=Order', false);
        Observer.Finish();
    end;

    [Test]
    procedure TabExt_Edit_NotOrder_Enum()
    begin
        Initialize();
        CellTabExt(true, false, '<>Order', false);
        Observer.Finish();
    end;

    [Test]
    procedure TabExt_Edit_EqOrder_AfterNotQuote()
    begin
        Initialize();
        CellTabExt(true, false, '=Order', true);
        Observer.Finish();
    end;

    [Test]
    procedure TabTrig_Edit_EqZero_Boolean()
    begin
        Initialize();
        CellTabTrig(true, true, '=0', false);
        Observer.Finish();
    end;

    [Test]
    procedure TabTrig_Edit_EqOne_Boolean()
    begin
        Initialize();
        CellTabTrig(true, true, '=1', false);
        Observer.Finish();
    end;

    [Test]
    procedure TabTrig_Edit_EqOrder_Enum()
    begin
        Initialize();
        CellTabTrig(true, false, '=Order', false);
        Observer.Finish();
    end;

    [Test]
    procedure TabTrig_Edit_NotOrder_Enum()
    begin
        Initialize();
        CellTabTrig(true, false, '<>Order', false);
        Observer.Finish();
    end;

    [Test]
    procedure TabTrig_Edit_EqOrder_AfterNotQuote()
    begin
        Initialize();
        CellTabTrig(true, false, '=Order', true);
        Observer.Finish();
    end;

    [Test]
    procedure Both_Edit_EqZero_Boolean()
    begin
        Initialize();
        CellBoth(true, true, '=0', false);
        Observer.Finish();
    end;

    [Test]
    procedure Both_Edit_EqOne_Boolean()
    begin
        Initialize();
        CellBoth(true, true, '=1', false);
        Observer.Finish();
    end;

    [Test]
    procedure Both_Edit_EqOrder_Enum()
    begin
        Initialize();
        CellBoth(true, false, '=Order', false);
        Observer.Finish();
    end;

    [Test]
    procedure Both_Edit_NotOrder_Enum()
    begin
        Initialize();
        CellBoth(true, false, '<>Order', false);
        Observer.Finish();
    end;

    [Test]
    procedure Both_Edit_EqOrder_AfterNotQuote()
    begin
        Initialize();
        CellBoth(true, false, '=Order', true);
        Observer.Finish();
    end;

    [Test]
    procedure Both_View_EqOne_Boolean()
    begin
        Initialize();
        CellBoth(false, true, '=1', false);
        Observer.Finish();
    end;

    [Test]
    procedure Both_View_EqOrder_Enum()
    begin
        Initialize();
        CellBoth(false, false, '=Order', false);
        Observer.Finish();
    end;

    [Test]
    procedure PartExt_Edit_EqZero_Boolean()
    begin
        Initialize();
        CellPartExt(true, true, '=0', false);
        Observer.Finish();
    end;

    [Test]
    procedure PartExt_Edit_EqOne_Boolean()
    begin
        Initialize();
        CellPartExt(true, true, '=1', false);
        Observer.Finish();
    end;

    [Test]
    procedure PartExt_Edit_EqOrder_Enum()
    begin
        Initialize();
        CellPartExt(true, false, '=Order', false);
        Observer.Finish();
    end;

    [Test]
    procedure PartExt_Edit_NotOrder_Enum()
    begin
        Initialize();
        CellPartExt(true, false, '<>Order', false);
        Observer.Finish();
    end;

    [Test]
    procedure PartExt_Edit_EqOrder_AfterNotQuote()
    begin
        Initialize();
        CellPartExt(true, false, '=Order', true);
        Observer.Finish();
    end;
}
