// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); cross-app fixture A (HxsXaObjects.al), cross-app fixture B (HxsXbExtensions.al, HxsSndXbExtensions.al),
//   HxsSndXaObjects.al
// Probe: TestPage.Filter.SetFilter with =0, =Order and <>Order on a Worksheet over a temporary table with a linked CardPart whose
//   OnAfterGetCurrRecord logs (al-runner issue 8230). Block A: an event of the page with a subscriber, raised in the OnValidate of a control
//   (with and without SetValue), OnAfterGetRecord, OnAfterGetCurrRecord, OnNewRecord, OnOpenPage, an action, a procedure called from
//   OnValidate, and the OnValidate of a page extension's control; also raised from a page extension's OnAfterValidate (ValModify), OnOpenPage
//   (OpenExt) and action (ActExt). Block B: row triggers of the page or of an extension, subscribers of the page's row events (RowSub,
//   CurrSub), a changed table row behind the part between two filters, a filter cleared with an empty text. Cells without _Once set the
//   filter twice.
//   Log: Ev = the subscriber, P = the part's OnAfterGetCurrRecord, R and C = the page's OnAfterGetRecord and OnAfterGetCurrRecord,
//   XR and XC = the extension's, SR and SC = the subscribers of the row events; the number is the row id.
// Results on BC 28.5 (standalone app): a second filter that leaves the row does not run the part's trigger, with or without row triggers,
//   and the part keeps its old value when its table row changed. SetFilter runs no OnValidate, OnNewRecord, OnOpenPage or action event.
//   Row triggers run again at SetFilter.
// ExtSnd_*: a page extension declares events with IncludeSender; as without it, SetFilter runs none of their subscribers (BC 28.5, standalone).
// BC versions: 27 - 29

namespace AlLanguage.TestPage;

using AlLanguage.XappA;

codeunit 80031 "XA HXS Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XA HXS Log";
        Observer: Codeunit "Probe Observer";

    local procedure Initialize()
    var
        Info: Record "XA HXS Line";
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
    local procedure TrySetVal(var P: TestPage "XA HXS Val"; FieldName: Text; FilterText: Text)
    begin
        if FieldName = 'IsHist' then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    [TryFunction]
    local procedure TrySetRow(var P: TestPage "XA HXS Row"; FieldName: Text; FilterText: Text)
    begin
        if FieldName = 'IsHist' then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    [TryFunction]
    local procedure TrySetCurr(var P: TestPage "XA HXS Curr"; FieldName: Text; FilterText: Text)
    begin
        if FieldName = 'IsHist' then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    [TryFunction]
    local procedure TrySetNew(var P: TestPage "XA HXS New"; FieldName: Text; FilterText: Text)
    begin
        if FieldName = 'IsHist' then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    [TryFunction]
    local procedure TrySetOpen(var P: TestPage "XA HXS Open"; FieldName: Text; FilterText: Text)
    begin
        if FieldName = 'IsHist' then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    [TryFunction]
    local procedure TrySetAct(var P: TestPage "XA HXS Act"; FieldName: Text; FilterText: Text)
    begin
        if FieldName = 'IsHist' then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    [TryFunction]
    local procedure TrySetProcVal(var P: TestPage "XA HXS ProcVal"; FieldName: Text; FilterText: Text)
    begin
        if FieldName = 'IsHist' then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    [TryFunction]
    local procedure TrySetProcValOpen(var P: TestPage "XA HXS ProcValOpen"; FieldName: Text; FilterText: Text)
    begin
        if FieldName = 'IsHist' then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    [TryFunction]
    local procedure TrySetExtVal(var P: TestPage "XA HXS ExtVal"; FieldName: Text; FilterText: Text)
    begin
        if FieldName = 'IsHist' then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    [TryFunction]
    local procedure TrySetExtValOpen(var P: TestPage "XA HXS ExtValOpen"; FieldName: Text; FilterText: Text)
    begin
        if FieldName = 'IsHist' then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    [TryFunction]
    local procedure TrySetRowOwn(var P: TestPage "XA HXS RowOwn"; FieldName: Text; FilterText: Text)
    begin
        if FieldName = 'IsHist' then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    [TryFunction]
    local procedure TrySetCurrOwn(var P: TestPage "XA HXS CurrOwn"; FieldName: Text; FilterText: Text)
    begin
        if FieldName = 'IsHist' then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    [TryFunction]
    local procedure TrySetRowExt(var P: TestPage "XA HXS RowExt"; FieldName: Text; FilterText: Text)
    begin
        if FieldName = 'IsHist' then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    [TryFunction]
    local procedure TrySetCurrExt(var P: TestPage "XA HXS CurrExt"; FieldName: Text; FilterText: Text)
    begin
        if FieldName = 'IsHist' then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    [TryFunction]
    local procedure TrySetRowNone(var P: TestPage "XA HXS RowNone"; FieldName: Text; FilterText: Text)
    begin
        if FieldName = 'IsHist' then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    [TryFunction]
    local procedure TrySetValModify(var P: TestPage "XA HXS ValModify"; FieldName: Text; FilterText: Text)
    begin
        if FieldName = 'IsHist' then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    [TryFunction]
    local procedure TrySetOpenExt(var P: TestPage "XA HXS OpenExt"; FieldName: Text; FilterText: Text)
    begin
        if FieldName = 'IsHist' then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    [TryFunction]
    local procedure TrySetActExt(var P: TestPage "XA HXS ActExt"; FieldName: Text; FilterText: Text)
    begin
        if FieldName = 'IsHist' then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    [TryFunction]
    local procedure TrySetRowSub(var P: TestPage "XA HXS RowSub"; FieldName: Text; FilterText: Text)
    begin
        if FieldName = 'IsHist' then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    [TryFunction]
    local procedure TrySetCurrSub(var P: TestPage "XA HXS CurrSub"; FieldName: Text; FilterText: Text)
    begin
        if FieldName = 'IsHist' then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    [Test]
    procedure Val_EqZero()
    var
        P: TestPage "XA HXS Val";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetVal(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetVal(P, 'IsHist', '=0');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ValSetValue_EqZero()
    var
        P: TestPage "XA HXS Val";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.HistCtl.SetValue(true);
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetVal(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetVal(P, 'IsHist', '=0');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:Ev:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure Val_EqOrder()
    var
        P: TestPage "XA HXS Val";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetVal(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetVal(P, 'DocType', '=Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ValSetValue_EqOrder()
    var
        P: TestPage "XA HXS Val";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.HistCtl.SetValue(true);
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetVal(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetVal(P, 'DocType', '=Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:Ev:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure Val_NotOrder()
    var
        P: TestPage "XA HXS Val";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetVal(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetVal(P, 'DocType', '<>Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '<>1&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ValSetValue_NotOrder()
    var
        P: TestPage "XA HXS Val";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.HistCtl.SetValue(true);
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetVal(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetVal(P, 'DocType', '<>Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:Ev:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '<>1&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure Row_EqZero()
    var
        P: TestPage "XA HXS Row";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRow(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRow(P, 'IsHist', '=0');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;Ev:1;Ev:1;Ev:2;Ev:3;Ev:4;Ev:5;Ev:6;Ev:1;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:Ev:1;Ev:2;Ev:3;Ev:4;Ev:5;Ev:6;P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:Ev:1;Ev:2;Ev:3;Ev:4;Ev:5;Ev:6;');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure Row_EqOrder()
    var
        P: TestPage "XA HXS Row";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRow(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRow(P, 'DocType', '=Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;Ev:1;Ev:1;Ev:2;Ev:3;Ev:4;Ev:5;Ev:6;Ev:1;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:Ev:1;Ev:2;Ev:3;Ev:4;Ev:5;Ev:6;P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:Ev:1;Ev:2;Ev:3;Ev:4;Ev:5;Ev:6;');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure Row_NotOrder()
    var
        P: TestPage "XA HXS Row";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRow(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRow(P, 'DocType', '<>Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;Ev:1;Ev:1;Ev:2;Ev:3;Ev:4;Ev:5;Ev:6;Ev:1;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:Ev:1;Ev:3;Ev:4;Ev:6;P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:Ev:1;Ev:3;Ev:4;Ev:6;');
        Observer.Expect('get2', '<>1&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_EqZero()
    var
        P: TestPage "XA HXS Curr";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetCurr(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetCurr(P, 'IsHist', '=0');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;Ev:1;P:1;P:1;Ev:2;P:2;Ev:3;P:3;');
        Observer.Expect('set1', 'Y:Ev:1;P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:Ev:1;');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:Ev:2;P:2;Ev:3;P:3;Ev:4;P:4;Ev:5;P:5;Ev:6;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_EqOrder()
    var
        P: TestPage "XA HXS Curr";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetCurr(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetCurr(P, 'DocType', '=Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;Ev:1;P:1;P:1;Ev:2;P:2;Ev:3;P:3;');
        Observer.Expect('set1', 'Y:Ev:1;P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:Ev:1;');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:Ev:2;P:2;Ev:3;P:3;Ev:4;P:4;Ev:5;P:5;Ev:6;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_NotOrder()
    var
        P: TestPage "XA HXS Curr";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetCurr(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetCurr(P, 'DocType', '<>Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;Ev:1;P:1;P:1;Ev:2;P:2;Ev:3;P:3;');
        Observer.Expect('set1', 'Y:Ev:1;P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:Ev:1;');
        Observer.Expect('get2', '<>1&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:Ev:3;P:3;Ev:4;P:4;Ev:6;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure New_EqZero()
    var
        P: TestPage "XA HXS New";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetNew(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetNew(P, 'IsHist', '=0');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure New_EqOrder()
    var
        P: TestPage "XA HXS New";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetNew(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetNew(P, 'DocType', '=Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure New_NotOrder()
    var
        P: TestPage "XA HXS New";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetNew(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetNew(P, 'DocType', '<>Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '<>1&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure Open_EqZero()
    var
        P: TestPage "XA HXS Open";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetOpen(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetOpen(P, 'IsHist', '=0');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure Open_EqOrder()
    var
        P: TestPage "XA HXS Open";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetOpen(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetOpen(P, 'DocType', '=Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure Open_NotOrder()
    var
        P: TestPage "XA HXS Open";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetOpen(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetOpen(P, 'DocType', '<>Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '<>1&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure Act_EqZero()
    var
        P: TestPage "XA HXS Act";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetAct(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetAct(P, 'IsHist', '=0');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;Ev:1;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure Act_EqOrder()
    var
        P: TestPage "XA HXS Act";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetAct(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetAct(P, 'DocType', '=Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;Ev:1;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure Act_NotOrder()
    var
        P: TestPage "XA HXS Act";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetAct(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetAct(P, 'DocType', '<>Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;Ev:1;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '<>1&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ProcVal_EqZero()
    var
        P: TestPage "XA HXS ProcVal";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetProcVal(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetProcVal(P, 'IsHist', '=0');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ProcValSetValue_EqZero()
    var
        P: TestPage "XA HXS ProcVal";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.HistCtl.SetValue(true);
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetProcVal(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetProcVal(P, 'IsHist', '=0');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:Ev:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ProcVal_EqOrder()
    var
        P: TestPage "XA HXS ProcVal";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetProcVal(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetProcVal(P, 'DocType', '=Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ProcValSetValue_EqOrder()
    var
        P: TestPage "XA HXS ProcVal";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.HistCtl.SetValue(true);
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetProcVal(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetProcVal(P, 'DocType', '=Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:Ev:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ProcVal_NotOrder()
    var
        P: TestPage "XA HXS ProcVal";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetProcVal(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetProcVal(P, 'DocType', '<>Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '<>1&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ProcValSetValue_NotOrder()
    var
        P: TestPage "XA HXS ProcVal";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.HistCtl.SetValue(true);
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetProcVal(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetProcVal(P, 'DocType', '<>Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:Ev:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '<>1&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ProcValOpen_EqZero()
    var
        P: TestPage "XA HXS ProcValOpen";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetProcValOpen(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetProcValOpen(P, 'IsHist', '=0');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ProcValOpenSetValue_EqZero()
    var
        P: TestPage "XA HXS ProcValOpen";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.HistCtl.SetValue(true);
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetProcValOpen(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetProcValOpen(P, 'IsHist', '=0');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:Ev:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ProcValOpen_EqOrder()
    var
        P: TestPage "XA HXS ProcValOpen";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetProcValOpen(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetProcValOpen(P, 'DocType', '=Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ProcValOpenSetValue_EqOrder()
    var
        P: TestPage "XA HXS ProcValOpen";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.HistCtl.SetValue(true);
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetProcValOpen(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetProcValOpen(P, 'DocType', '=Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:Ev:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ProcValOpen_NotOrder()
    var
        P: TestPage "XA HXS ProcValOpen";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetProcValOpen(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetProcValOpen(P, 'DocType', '<>Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '<>1&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ProcValOpenSetValue_NotOrder()
    var
        P: TestPage "XA HXS ProcValOpen";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.HistCtl.SetValue(true);
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetProcValOpen(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetProcValOpen(P, 'DocType', '<>Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:Ev:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '<>1&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ExtVal_EqZero()
    var
        P: TestPage "XA HXS ExtVal";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetExtVal(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetExtVal(P, 'IsHist', '=0');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ExtValSetValue_EqZero()
    var
        P: TestPage "XA HXS ExtVal";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P."XB HXS ExtCtl".SetValue(true);
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetExtVal(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetExtVal(P, 'IsHist', '=0');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:Ev:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ExtVal_EqOrder()
    var
        P: TestPage "XA HXS ExtVal";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetExtVal(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetExtVal(P, 'DocType', '=Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ExtValSetValue_EqOrder()
    var
        P: TestPage "XA HXS ExtVal";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P."XB HXS ExtCtl".SetValue(true);
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetExtVal(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetExtVal(P, 'DocType', '=Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:Ev:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ExtVal_NotOrder()
    var
        P: TestPage "XA HXS ExtVal";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetExtVal(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetExtVal(P, 'DocType', '<>Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '<>1&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ExtValSetValue_NotOrder()
    var
        P: TestPage "XA HXS ExtVal";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P."XB HXS ExtCtl".SetValue(true);
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetExtVal(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetExtVal(P, 'DocType', '<>Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:Ev:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '<>1&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ExtValOpen_EqZero()
    var
        P: TestPage "XA HXS ExtValOpen";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetExtValOpen(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetExtValOpen(P, 'IsHist', '=0');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ExtValOpenSetValue_EqZero()
    var
        P: TestPage "XA HXS ExtValOpen";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P."XB HXS ExtCtl".SetValue(true);
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetExtValOpen(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetExtValOpen(P, 'IsHist', '=0');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:Ev:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ExtValOpen_EqOrder()
    var
        P: TestPage "XA HXS ExtValOpen";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetExtValOpen(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetExtValOpen(P, 'DocType', '=Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ExtValOpenSetValue_EqOrder()
    var
        P: TestPage "XA HXS ExtValOpen";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P."XB HXS ExtCtl".SetValue(true);
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetExtValOpen(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetExtValOpen(P, 'DocType', '=Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:Ev:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ExtValOpen_NotOrder()
    var
        P: TestPage "XA HXS ExtValOpen";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetExtValOpen(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetExtValOpen(P, 'DocType', '<>Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '<>1&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ExtValOpenSetValue_NotOrder()
    var
        P: TestPage "XA HXS ExtValOpen";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P."XB HXS ExtCtl".SetValue(true);
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetExtValOpen(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetExtValOpen(P, 'DocType', '<>Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:Ev:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '<>1&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure RowOwn_EqZero()
    var
        P: TestPage "XA HXS RowOwn";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowOwn(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowOwn(P, 'IsHist', '=0');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;R:1;R:1;R:2;R:3;R:4;R:5;R:6;R:1;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:R:1;R:2;R:3;R:4;R:5;R:6;P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:R:1;R:2;R:3;R:4;R:5;R:6;');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure RowOwn_EqOrder()
    var
        P: TestPage "XA HXS RowOwn";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowOwn(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowOwn(P, 'DocType', '=Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;R:1;R:1;R:2;R:3;R:4;R:5;R:6;R:1;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:R:1;R:2;R:3;R:4;R:5;R:6;P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:R:1;R:2;R:3;R:4;R:5;R:6;');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure RowOwn_NotOrder()
    var
        P: TestPage "XA HXS RowOwn";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowOwn(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowOwn(P, 'DocType', '<>Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;R:1;R:1;R:2;R:3;R:4;R:5;R:6;R:1;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:R:1;R:3;R:4;R:6;P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:R:1;R:3;R:4;R:6;');
        Observer.Expect('get2', '<>1&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure RowOwn_NotOrder_EqOrder()
    var
        P: TestPage "XA HXS RowOwn";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowOwn(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowOwn(P, 'DocType', '=Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;R:1;R:1;R:2;R:3;R:4;R:5;R:6;R:1;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:R:1;R:3;R:4;R:6;P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:R:1;R:3;R:4;R:6;');
        Observer.Expect('get2', '<>1&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwn_EqZero()
    var
        P: TestPage "XA HXS CurrOwn";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetCurrOwn(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetCurrOwn(P, 'IsHist', '=0');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:C:0;P:0;C:1;P:1;P:1;C:2;P:2;C:3;P:3;');
        Observer.Expect('set1', 'Y:C:1;P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:C:1;');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:C:2;P:2;C:3;P:3;C:4;P:4;C:5;P:5;C:6;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwn_EqOrder()
    var
        P: TestPage "XA HXS CurrOwn";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetCurrOwn(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetCurrOwn(P, 'DocType', '=Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:C:0;P:0;C:1;P:1;P:1;C:2;P:2;C:3;P:3;');
        Observer.Expect('set1', 'Y:C:1;P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:C:1;');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:C:2;P:2;C:3;P:3;C:4;P:4;C:5;P:5;C:6;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwn_NotOrder()
    var
        P: TestPage "XA HXS CurrOwn";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetCurrOwn(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetCurrOwn(P, 'DocType', '<>Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:C:0;P:0;C:1;P:1;P:1;C:2;P:2;C:3;P:3;');
        Observer.Expect('set1', 'Y:C:1;P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:C:1;');
        Observer.Expect('get2', '<>1&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:C:3;P:3;C:4;P:4;C:6;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwn_NotOrder_EqOrder()
    var
        P: TestPage "XA HXS CurrOwn";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetCurrOwn(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetCurrOwn(P, 'DocType', '=Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:C:0;P:0;C:1;P:1;P:1;C:2;P:2;C:3;P:3;');
        Observer.Expect('set1', 'Y:C:1;P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:C:1;');
        Observer.Expect('get2', '<>1&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:C:3;P:3;C:4;P:4;C:6;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure RowExt_EqZero()
    var
        P: TestPage "XA HXS RowExt";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowExt(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowExt(P, 'IsHist', '=0');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;XR:1;XR:1;XR:2;XR:3;XR:4;XR:5;XR:6;XR:1;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:XR:1;XR:2;XR:3;XR:4;XR:5;XR:6;P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:XR:1;XR:2;XR:3;XR:4;XR:5;XR:6;');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure RowExt_EqOrder()
    var
        P: TestPage "XA HXS RowExt";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowExt(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowExt(P, 'DocType', '=Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;XR:1;XR:1;XR:2;XR:3;XR:4;XR:5;XR:6;XR:1;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:XR:1;XR:2;XR:3;XR:4;XR:5;XR:6;P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:XR:1;XR:2;XR:3;XR:4;XR:5;XR:6;');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure RowExt_NotOrder()
    var
        P: TestPage "XA HXS RowExt";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowExt(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowExt(P, 'DocType', '<>Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;XR:1;XR:1;XR:2;XR:3;XR:4;XR:5;XR:6;XR:1;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:XR:1;XR:3;XR:4;XR:6;P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:XR:1;XR:3;XR:4;XR:6;');
        Observer.Expect('get2', '<>1&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure RowExt_NotOrder_EqOrder()
    var
        P: TestPage "XA HXS RowExt";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowExt(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowExt(P, 'DocType', '=Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;XR:1;XR:1;XR:2;XR:3;XR:4;XR:5;XR:6;XR:1;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:XR:1;XR:3;XR:4;XR:6;P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:XR:1;XR:3;XR:4;XR:6;');
        Observer.Expect('get2', '<>1&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure CurrExt_EqZero()
    var
        P: TestPage "XA HXS CurrExt";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetCurrExt(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetCurrExt(P, 'IsHist', '=0');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:XC:0;P:0;XC:1;P:1;P:1;XC:2;P:2;XC:3;P:3;');
        Observer.Expect('set1', 'Y:XC:1;P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:XC:1;');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:XC:2;P:2;XC:3;P:3;XC:4;P:4;XC:5;P:5;XC:6;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure CurrExt_EqOrder()
    var
        P: TestPage "XA HXS CurrExt";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetCurrExt(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetCurrExt(P, 'DocType', '=Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:XC:0;P:0;XC:1;P:1;P:1;XC:2;P:2;XC:3;P:3;');
        Observer.Expect('set1', 'Y:XC:1;P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:XC:1;');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:XC:2;P:2;XC:3;P:3;XC:4;P:4;XC:5;P:5;XC:6;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure CurrExt_NotOrder()
    var
        P: TestPage "XA HXS CurrExt";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetCurrExt(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetCurrExt(P, 'DocType', '<>Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:XC:0;P:0;XC:1;P:1;P:1;XC:2;P:2;XC:3;P:3;');
        Observer.Expect('set1', 'Y:XC:1;P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:XC:1;');
        Observer.Expect('get2', '<>1&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:XC:3;P:3;XC:4;P:4;XC:6;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure CurrExt_NotOrder_EqOrder()
    var
        P: TestPage "XA HXS CurrExt";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetCurrExt(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetCurrExt(P, 'DocType', '=Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:XC:0;P:0;XC:1;P:1;P:1;XC:2;P:2;XC:3;P:3;');
        Observer.Expect('set1', 'Y:XC:1;P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:XC:1;');
        Observer.Expect('get2', '<>1&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:XC:3;P:3;XC:4;P:4;XC:6;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure RowNone_EqZero()
    var
        P: TestPage "XA HXS RowNone";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowNone(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowNone(P, 'IsHist', '=0');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure RowNone_EqOrder()
    var
        P: TestPage "XA HXS RowNone";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowNone(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowNone(P, 'DocType', '=Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure RowNone_NotOrder()
    var
        P: TestPage "XA HXS RowNone";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowNone(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowNone(P, 'DocType', '<>Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '<>1&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure RowNone_NotOrder_EqOrder()
    var
        P: TestPage "XA HXS RowNone";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowNone(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowNone(P, 'DocType', '=Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '<>1&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure RowNoneChanged_EqZero()
    var
        P: TestPage "XA HXS RowNone";
        Line: Record "XA HXS Line";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowNone(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part1', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        Line.Get(1);
        Line.DocType := Line.DocType::"Return Order";
        Line.Modify();
        Ok := TrySetRowNone(P, 'IsHist', '=0');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part1', '1,Quote:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure RowNoneCleared_EqZero()
    var
        P: TestPage "XA HXS RowNone";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowNone(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowNone(P, 'IsHist', '');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure RowNoneChanged_EqOrder()
    var
        P: TestPage "XA HXS RowNone";
        Line: Record "XA HXS Line";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowNone(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part1', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        Line.Get(1);
        Line.DocType := Line.DocType::"Return Order";
        Line.Modify();
        Ok := TrySetRowNone(P, 'DocType', '=Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part1', '1,Quote:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure RowNoneCleared_EqOrder()
    var
        P: TestPage "XA HXS RowNone";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowNone(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowNone(P, 'DocType', '');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure RowNoneChanged_NotOrder()
    var
        P: TestPage "XA HXS RowNone";
        Line: Record "XA HXS Line";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowNone(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part1', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        Line.Get(1);
        Line.DocType := Line.DocType::"Return Order";
        Line.Modify();
        Ok := TrySetRowNone(P, 'DocType', '<>Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part1', '1,Quote:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '<>1&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure RowNoneCleared_NotOrder()
    var
        P: TestPage "XA HXS RowNone";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowNone(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowNone(P, 'DocType', '');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure RowNoneCleared_False()
    var
        P: TestPage "XA HXS RowNone";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowNone(P, 'IsHist', 'false');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowNone(P, 'IsHist', '');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure Val_EqZero_Once()
    var
        P: TestPage "XA HXS Val";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetVal(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ValSetValue_EqZero_Once()
    var
        P: TestPage "XA HXS Val";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.HistCtl.SetValue(true);
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetVal(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:Ev:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure Val_EqOrder_Once()
    var
        P: TestPage "XA HXS Val";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetVal(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ValSetValue_EqOrder_Once()
    var
        P: TestPage "XA HXS Val";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.HistCtl.SetValue(true);
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetVal(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:Ev:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure Val_NotOrder_Once()
    var
        P: TestPage "XA HXS Val";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetVal(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ValSetValue_NotOrder_Once()
    var
        P: TestPage "XA HXS Val";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.HistCtl.SetValue(true);
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetVal(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:Ev:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure Row_EqZero_Once()
    var
        P: TestPage "XA HXS Row";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRow(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;Ev:1;Ev:1;Ev:2;Ev:3;Ev:4;Ev:5;Ev:6;Ev:1;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:Ev:1;Ev:2;Ev:3;Ev:4;Ev:5;Ev:6;P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure Row_EqOrder_Once()
    var
        P: TestPage "XA HXS Row";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRow(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;Ev:1;Ev:1;Ev:2;Ev:3;Ev:4;Ev:5;Ev:6;Ev:1;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:Ev:1;Ev:2;Ev:3;Ev:4;Ev:5;Ev:6;P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure Row_NotOrder_Once()
    var
        P: TestPage "XA HXS Row";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRow(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;Ev:1;Ev:1;Ev:2;Ev:3;Ev:4;Ev:5;Ev:6;Ev:1;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:Ev:1;Ev:3;Ev:4;Ev:6;P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_EqZero_Once()
    var
        P: TestPage "XA HXS Curr";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetCurr(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;Ev:1;P:1;P:1;Ev:2;P:2;Ev:3;P:3;');
        Observer.Expect('set1', 'Y:Ev:1;P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:Ev:2;P:2;Ev:3;P:3;Ev:4;P:4;Ev:5;P:5;Ev:6;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_EqOrder_Once()
    var
        P: TestPage "XA HXS Curr";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetCurr(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;Ev:1;P:1;P:1;Ev:2;P:2;Ev:3;P:3;');
        Observer.Expect('set1', 'Y:Ev:1;P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:Ev:2;P:2;Ev:3;P:3;Ev:4;P:4;Ev:5;P:5;Ev:6;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_NotOrder_Once()
    var
        P: TestPage "XA HXS Curr";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetCurr(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;Ev:1;P:1;P:1;Ev:2;P:2;Ev:3;P:3;');
        Observer.Expect('set1', 'Y:Ev:1;P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:Ev:3;P:3;Ev:4;P:4;Ev:6;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure New_EqZero_Once()
    var
        P: TestPage "XA HXS New";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetNew(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure New_EqOrder_Once()
    var
        P: TestPage "XA HXS New";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetNew(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure New_NotOrder_Once()
    var
        P: TestPage "XA HXS New";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetNew(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure Open_EqZero_Once()
    var
        P: TestPage "XA HXS Open";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetOpen(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure Open_EqOrder_Once()
    var
        P: TestPage "XA HXS Open";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetOpen(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure Open_NotOrder_Once()
    var
        P: TestPage "XA HXS Open";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetOpen(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure Act_EqZero_Once()
    var
        P: TestPage "XA HXS Act";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetAct(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;Ev:1;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure Act_EqOrder_Once()
    var
        P: TestPage "XA HXS Act";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetAct(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;Ev:1;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure Act_NotOrder_Once()
    var
        P: TestPage "XA HXS Act";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetAct(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;Ev:1;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ProcVal_EqZero_Once()
    var
        P: TestPage "XA HXS ProcVal";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetProcVal(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ProcValSetValue_EqZero_Once()
    var
        P: TestPage "XA HXS ProcVal";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.HistCtl.SetValue(true);
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetProcVal(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:Ev:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ProcVal_EqOrder_Once()
    var
        P: TestPage "XA HXS ProcVal";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetProcVal(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ProcValSetValue_EqOrder_Once()
    var
        P: TestPage "XA HXS ProcVal";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.HistCtl.SetValue(true);
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetProcVal(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:Ev:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ProcVal_NotOrder_Once()
    var
        P: TestPage "XA HXS ProcVal";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetProcVal(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ProcValSetValue_NotOrder_Once()
    var
        P: TestPage "XA HXS ProcVal";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.HistCtl.SetValue(true);
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetProcVal(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:Ev:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ProcValOpen_EqZero_Once()
    var
        P: TestPage "XA HXS ProcValOpen";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetProcValOpen(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ProcValOpenSetValue_EqZero_Once()
    var
        P: TestPage "XA HXS ProcValOpen";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.HistCtl.SetValue(true);
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetProcValOpen(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:Ev:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ProcValOpen_EqOrder_Once()
    var
        P: TestPage "XA HXS ProcValOpen";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetProcValOpen(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ProcValOpenSetValue_EqOrder_Once()
    var
        P: TestPage "XA HXS ProcValOpen";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.HistCtl.SetValue(true);
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetProcValOpen(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:Ev:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ProcValOpen_NotOrder_Once()
    var
        P: TestPage "XA HXS ProcValOpen";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetProcValOpen(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ProcValOpenSetValue_NotOrder_Once()
    var
        P: TestPage "XA HXS ProcValOpen";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.HistCtl.SetValue(true);
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetProcValOpen(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:Ev:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ExtVal_EqZero_Once()
    var
        P: TestPage "XA HXS ExtVal";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetExtVal(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ExtValSetValue_EqZero_Once()
    var
        P: TestPage "XA HXS ExtVal";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P."XB HXS ExtCtl".SetValue(true);
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetExtVal(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:Ev:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ExtVal_EqOrder_Once()
    var
        P: TestPage "XA HXS ExtVal";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetExtVal(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ExtValSetValue_EqOrder_Once()
    var
        P: TestPage "XA HXS ExtVal";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P."XB HXS ExtCtl".SetValue(true);
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetExtVal(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:Ev:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ExtVal_NotOrder_Once()
    var
        P: TestPage "XA HXS ExtVal";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetExtVal(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ExtValSetValue_NotOrder_Once()
    var
        P: TestPage "XA HXS ExtVal";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P."XB HXS ExtCtl".SetValue(true);
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetExtVal(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:Ev:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ExtValOpen_EqZero_Once()
    var
        P: TestPage "XA HXS ExtValOpen";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetExtValOpen(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ExtValOpenSetValue_EqZero_Once()
    var
        P: TestPage "XA HXS ExtValOpen";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P."XB HXS ExtCtl".SetValue(true);
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetExtValOpen(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:Ev:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ExtValOpen_EqOrder_Once()
    var
        P: TestPage "XA HXS ExtValOpen";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetExtValOpen(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ExtValOpenSetValue_EqOrder_Once()
    var
        P: TestPage "XA HXS ExtValOpen";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P."XB HXS ExtCtl".SetValue(true);
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetExtValOpen(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:Ev:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ExtValOpen_NotOrder_Once()
    var
        P: TestPage "XA HXS ExtValOpen";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetExtValOpen(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ExtValOpenSetValue_NotOrder_Once()
    var
        P: TestPage "XA HXS ExtValOpen";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P."XB HXS ExtCtl".SetValue(true);
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetExtValOpen(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:Ev:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure RowOwn_EqZero_Once()
    var
        P: TestPage "XA HXS RowOwn";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowOwn(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;R:1;R:1;R:2;R:3;R:4;R:5;R:6;R:1;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:R:1;R:2;R:3;R:4;R:5;R:6;P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure RowOwn_EqOrder_Once()
    var
        P: TestPage "XA HXS RowOwn";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowOwn(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;R:1;R:1;R:2;R:3;R:4;R:5;R:6;R:1;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:R:1;R:2;R:3;R:4;R:5;R:6;P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure RowOwn_NotOrder_Once()
    var
        P: TestPage "XA HXS RowOwn";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowOwn(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;R:1;R:1;R:2;R:3;R:4;R:5;R:6;R:1;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:R:1;R:3;R:4;R:6;P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwn_EqZero_Once()
    var
        P: TestPage "XA HXS CurrOwn";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetCurrOwn(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:C:0;P:0;C:1;P:1;P:1;C:2;P:2;C:3;P:3;');
        Observer.Expect('set1', 'Y:C:1;P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:C:2;P:2;C:3;P:3;C:4;P:4;C:5;P:5;C:6;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwn_EqOrder_Once()
    var
        P: TestPage "XA HXS CurrOwn";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetCurrOwn(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:C:0;P:0;C:1;P:1;P:1;C:2;P:2;C:3;P:3;');
        Observer.Expect('set1', 'Y:C:1;P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:C:2;P:2;C:3;P:3;C:4;P:4;C:5;P:5;C:6;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwn_NotOrder_Once()
    var
        P: TestPage "XA HXS CurrOwn";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetCurrOwn(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:C:0;P:0;C:1;P:1;P:1;C:2;P:2;C:3;P:3;');
        Observer.Expect('set1', 'Y:C:1;P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:C:3;P:3;C:4;P:4;C:6;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure RowExt_EqZero_Once()
    var
        P: TestPage "XA HXS RowExt";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowExt(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;XR:1;XR:1;XR:2;XR:3;XR:4;XR:5;XR:6;XR:1;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:XR:1;XR:2;XR:3;XR:4;XR:5;XR:6;P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure RowExt_EqOrder_Once()
    var
        P: TestPage "XA HXS RowExt";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowExt(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;XR:1;XR:1;XR:2;XR:3;XR:4;XR:5;XR:6;XR:1;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:XR:1;XR:2;XR:3;XR:4;XR:5;XR:6;P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure RowExt_NotOrder_Once()
    var
        P: TestPage "XA HXS RowExt";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowExt(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;XR:1;XR:1;XR:2;XR:3;XR:4;XR:5;XR:6;XR:1;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:XR:1;XR:3;XR:4;XR:6;P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure CurrExt_EqZero_Once()
    var
        P: TestPage "XA HXS CurrExt";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetCurrExt(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:XC:0;P:0;XC:1;P:1;P:1;XC:2;P:2;XC:3;P:3;');
        Observer.Expect('set1', 'Y:XC:1;P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:XC:2;P:2;XC:3;P:3;XC:4;P:4;XC:5;P:5;XC:6;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure CurrExt_EqOrder_Once()
    var
        P: TestPage "XA HXS CurrExt";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetCurrExt(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:XC:0;P:0;XC:1;P:1;P:1;XC:2;P:2;XC:3;P:3;');
        Observer.Expect('set1', 'Y:XC:1;P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:XC:2;P:2;XC:3;P:3;XC:4;P:4;XC:5;P:5;XC:6;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure CurrExt_NotOrder_Once()
    var
        P: TestPage "XA HXS CurrExt";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetCurrExt(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:XC:0;P:0;XC:1;P:1;P:1;XC:2;P:2;XC:3;P:3;');
        Observer.Expect('set1', 'Y:XC:1;P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:XC:3;P:3;XC:4;P:4;XC:6;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure RowNone_EqZero_Once()
    var
        P: TestPage "XA HXS RowNone";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowNone(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure RowNone_EqOrder_Once()
    var
        P: TestPage "XA HXS RowNone";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowNone(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure RowNone_NotOrder_Once()
    var
        P: TestPage "XA HXS RowNone";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowNone(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ValModify_EqZero()
    var
        P: TestPage "XA HXS ValModify";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetValModify(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetValModify(P, 'IsHist', '=0');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ValModifySetValue_EqZero()
    var
        P: TestPage "XA HXS ValModify";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.HistCtl.SetValue(true);
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetValModify(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetValModify(P, 'IsHist', '=0');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:Ev:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ValModify_EqOrder()
    var
        P: TestPage "XA HXS ValModify";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetValModify(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetValModify(P, 'DocType', '=Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ValModifySetValue_EqOrder()
    var
        P: TestPage "XA HXS ValModify";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.HistCtl.SetValue(true);
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetValModify(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetValModify(P, 'DocType', '=Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:Ev:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ValModify_NotOrder()
    var
        P: TestPage "XA HXS ValModify";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetValModify(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetValModify(P, 'DocType', '<>Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '<>1&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ValModifySetValue_NotOrder()
    var
        P: TestPage "XA HXS ValModify";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.HistCtl.SetValue(true);
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetValModify(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetValModify(P, 'DocType', '<>Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:Ev:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '<>1&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenExt_EqZero()
    var
        P: TestPage "XA HXS OpenExt";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetOpenExt(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetOpenExt(P, 'IsHist', '=0');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenExt_EqOrder()
    var
        P: TestPage "XA HXS OpenExt";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetOpenExt(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetOpenExt(P, 'DocType', '=Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenExt_NotOrder()
    var
        P: TestPage "XA HXS OpenExt";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetOpenExt(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetOpenExt(P, 'DocType', '<>Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '<>1&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ActExt_EqZero()
    var
        P: TestPage "XA HXS ActExt";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetActExt(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetActExt(P, 'IsHist', '=0');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ActExtSetValue_EqZero()
    var
        P: TestPage "XA HXS ActExt";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P."XB HXS RaiseCtl".Invoke();
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetActExt(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetActExt(P, 'IsHist', '=0');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:Ev:3;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ActExt_EqOrder()
    var
        P: TestPage "XA HXS ActExt";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetActExt(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetActExt(P, 'DocType', '=Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ActExtSetValue_EqOrder()
    var
        P: TestPage "XA HXS ActExt";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P."XB HXS RaiseCtl".Invoke();
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetActExt(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetActExt(P, 'DocType', '=Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:Ev:3;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ActExt_NotOrder()
    var
        P: TestPage "XA HXS ActExt";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetActExt(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetActExt(P, 'DocType', '<>Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '<>1&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ActExtSetValue_NotOrder()
    var
        P: TestPage "XA HXS ActExt";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P."XB HXS RaiseCtl".Invoke();
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetActExt(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetActExt(P, 'DocType', '<>Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:Ev:3;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '<>1&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure RowSub_EqZero()
    var
        P: TestPage "XA HXS RowSub";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowSub(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowSub(P, 'IsHist', '=0');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;SR:1;SR:1;SR:2;SR:3;SR:4;SR:5;SR:6;SR:1;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:SR:1;SR:2;SR:3;SR:4;SR:5;SR:6;P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:SR:1;SR:2;SR:3;SR:4;SR:5;SR:6;');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure RowSub_EqOrder()
    var
        P: TestPage "XA HXS RowSub";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowSub(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowSub(P, 'DocType', '=Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;SR:1;SR:1;SR:2;SR:3;SR:4;SR:5;SR:6;SR:1;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:SR:1;SR:2;SR:3;SR:4;SR:5;SR:6;P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:SR:1;SR:2;SR:3;SR:4;SR:5;SR:6;');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure RowSub_NotOrder()
    var
        P: TestPage "XA HXS RowSub";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowSub(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowSub(P, 'DocType', '<>Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;SR:1;SR:1;SR:2;SR:3;SR:4;SR:5;SR:6;SR:1;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:SR:1;SR:3;SR:4;SR:6;P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:SR:1;SR:3;SR:4;SR:6;');
        Observer.Expect('get2', '<>1&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure RowSub_NotOrder_EqOrder()
    var
        P: TestPage "XA HXS RowSub";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowSub(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowSub(P, 'DocType', '=Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;SR:1;SR:1;SR:2;SR:3;SR:4;SR:5;SR:6;SR:1;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:SR:1;SR:3;SR:4;SR:6;P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:SR:1;SR:3;SR:4;SR:6;');
        Observer.Expect('get2', '<>1&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure CurrSub_EqZero()
    var
        P: TestPage "XA HXS CurrSub";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetCurrSub(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetCurrSub(P, 'IsHist', '=0');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:SC:0;P:0;SC:1;P:1;P:1;SC:2;P:2;SC:3;P:3;');
        Observer.Expect('set1', 'Y:SC:1;P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:SC:1;');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:SC:2;P:2;SC:3;P:3;SC:4;P:4;SC:5;P:5;SC:6;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure CurrSub_EqOrder()
    var
        P: TestPage "XA HXS CurrSub";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetCurrSub(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetCurrSub(P, 'DocType', '=Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:SC:0;P:0;SC:1;P:1;P:1;SC:2;P:2;SC:3;P:3;');
        Observer.Expect('set1', 'Y:SC:1;P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:SC:1;');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:SC:2;P:2;SC:3;P:3;SC:4;P:4;SC:5;P:5;SC:6;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure CurrSub_NotOrder()
    var
        P: TestPage "XA HXS CurrSub";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetCurrSub(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetCurrSub(P, 'DocType', '<>Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:SC:0;P:0;SC:1;P:1;P:1;SC:2;P:2;SC:3;P:3;');
        Observer.Expect('set1', 'Y:SC:1;P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:SC:1;');
        Observer.Expect('get2', '<>1&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:SC:3;P:3;SC:4;P:4;SC:6;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure CurrSub_NotOrder_EqOrder()
    var
        P: TestPage "XA HXS CurrSub";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetCurrSub(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetCurrSub(P, 'DocType', '=Order');
        Observer.Observe('set2', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err2');
        Observer.Observe('get2', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id2', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:SC:0;P:0;SC:1;P:1;P:1;SC:2;P:2;SC:3;P:3;');
        Observer.Expect('set1', 'Y:SC:1;P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:SC:1;');
        Observer.Expect('get2', '<>1&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:SC:3;P:3;SC:4;P:4;SC:6;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ValModify_EqZero_Once()
    var
        P: TestPage "XA HXS ValModify";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetValModify(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ValModifySetValue_EqZero_Once()
    var
        P: TestPage "XA HXS ValModify";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.HistCtl.SetValue(true);
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetValModify(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:Ev:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ValModify_EqOrder_Once()
    var
        P: TestPage "XA HXS ValModify";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetValModify(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ValModifySetValue_EqOrder_Once()
    var
        P: TestPage "XA HXS ValModify";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.HistCtl.SetValue(true);
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetValModify(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:Ev:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ValModify_NotOrder_Once()
    var
        P: TestPage "XA HXS ValModify";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetValModify(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ValModifySetValue_NotOrder_Once()
    var
        P: TestPage "XA HXS ValModify";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.HistCtl.SetValue(true);
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetValModify(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:Ev:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenExt_EqZero_Once()
    var
        P: TestPage "XA HXS OpenExt";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetOpenExt(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenExt_EqOrder_Once()
    var
        P: TestPage "XA HXS OpenExt";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetOpenExt(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenExt_NotOrder_Once()
    var
        P: TestPage "XA HXS OpenExt";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetOpenExt(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:Ev:0;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ActExt_EqZero_Once()
    var
        P: TestPage "XA HXS ActExt";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetActExt(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ActExtSetValue_EqZero_Once()
    var
        P: TestPage "XA HXS ActExt";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P."XB HXS RaiseCtl".Invoke();
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetActExt(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:Ev:3;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ActExt_EqOrder_Once()
    var
        P: TestPage "XA HXS ActExt";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetActExt(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ActExtSetValue_EqOrder_Once()
    var
        P: TestPage "XA HXS ActExt";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P."XB HXS RaiseCtl".Invoke();
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetActExt(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:Ev:3;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ActExt_NotOrder_Once()
    var
        P: TestPage "XA HXS ActExt";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetActExt(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ActExtSetValue_NotOrder_Once()
    var
        P: TestPage "XA HXS ActExt";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P."XB HXS RaiseCtl".Invoke();
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetActExt(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:Ev:3;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure RowSub_EqZero_Once()
    var
        P: TestPage "XA HXS RowSub";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowSub(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;SR:1;SR:1;SR:2;SR:3;SR:4;SR:5;SR:6;SR:1;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:SR:1;SR:2;SR:3;SR:4;SR:5;SR:6;P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure RowSub_EqOrder_Once()
    var
        P: TestPage "XA HXS RowSub";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowSub(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;SR:1;SR:1;SR:2;SR:3;SR:4;SR:5;SR:6;SR:1;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:SR:1;SR:2;SR:3;SR:4;SR:5;SR:6;P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure RowSub_NotOrder_Once()
    var
        P: TestPage "XA HXS RowSub";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetRowSub(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:P:0;SR:1;SR:1;SR:2;SR:3;SR:4;SR:5;SR:6;SR:1;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:SR:1;SR:3;SR:4;SR:6;P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:P:3;P:4;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure CurrSub_EqZero_Once()
    var
        P: TestPage "XA HXS CurrSub";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetCurrSub(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:SC:0;P:0;SC:1;P:1;P:1;SC:2;P:2;SC:3;P:3;');
        Observer.Expect('set1', 'Y:SC:1;P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:SC:2;P:2;SC:3;P:3;SC:4;P:4;SC:5;P:5;SC:6;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure CurrSub_EqOrder_Once()
    var
        P: TestPage "XA HXS CurrSub";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetCurrSub(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:SC:0;P:0;SC:1;P:1;P:1;SC:2;P:2;SC:3;P:3;');
        Observer.Expect('set1', 'Y:SC:1;P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,2,3,4,5,6,:SC:2;P:2;SC:3;P:3;SC:4;P:4;SC:5;P:5;SC:6;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure CurrSub_NotOrder_Once()
    var
        P: TestPage "XA HXS CurrSub";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetCurrSub(P, 'DocType', '<>Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:SC:0;P:0;SC:1;P:1;P:1;SC:2;P:2;SC:3;P:3;');
        Observer.Expect('set1', 'Y:SC:1;P:1;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '1:');
        Observer.Expect('part', '1,Quote:');
        Observer.Expect('ids', '1,3,4,6,:SC:3;P:3;SC:4;P:4;SC:6;P:6;');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetExtSnd(var P: TestPage "XA HXS ExtSnd"; FieldName: Text; FilterText: Text)
    begin
        if FieldName = 'IsHist' then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    [Test]
    procedure ExtSnd_EqZero()
    // CLAIM: OpenEdit, host ExtSnd (a page extension declares events with IncludeSender, raises them in its OnOpenPage and in the OnValidate of its control; a subscriber calls a procedure of the extension on the sender, which raises a third one), SetFilter with =0 on the Boolean field.
    var
        P: TestPage "XA HXS ExtSnd";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetExtSnd(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:XOpen;XClear;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ExtSnd_EqOrder()
    // CLAIM: OpenEdit, host ExtSnd (a page extension declares events with IncludeSender, raises them in its OnOpenPage and in the OnValidate of its control; a subscriber calls a procedure of the extension on the sender, which raises a third one), SetFilter with =Order on the Enum field.
    var
        P: TestPage "XA HXS ExtSnd";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetExtSnd(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:XOpen;XClear;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ExtSnd_Validate_EqZero()
    // CLAIM: OpenEdit, host ExtSnd (a page extension declares events with IncludeSender, raises them in its OnOpenPage and in the OnValidate of its control; a subscriber calls a procedure of the extension on the sender, which raises a third one), SetValue on the extension control, then SetFilter with =0 on the Boolean field.
    var
        P: TestPage "XA HXS ExtSnd";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P."XB HXS ExtCtl".SetValue('abc');
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetExtSnd(P, 'IsHist', '=0');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:XOpen;XClear;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:XVal;XClear;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;

    [Test]
    procedure ExtSnd_Validate_EqOrder()
    // CLAIM: OpenEdit, host ExtSnd (a page extension declares events with IncludeSender, raises them in its OnOpenPage and in the OnValidate of its control; a subscriber calls a procedure of the extension on the sender, which raises a third one), SetValue on the extension control, then SetFilter with =Order on the Enum field.
    var
        P: TestPage "XA HXS ExtSnd";
        Ids: Text;
        Guard: Integer;
        Ok: Boolean;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P."XB HXS ExtCtl".SetValue('abc');
        Observer.Observe('val', P.IdCtl.Value() + ':' + Log.Take());
        Ok := TrySetExtSnd(P, 'DocType', '=Order');
        Observer.Observe('set1', YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err1');
        Observer.Observe('get1', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id1', P.IdCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:XOpen;XClear;P:0;P:1;P:1;P:2;P:3;');
        Observer.Expect('val', '3:XVal;XClear;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:P:2;P:3;P:4;P:5;P:6;');
        Observer.Verify();
    end;
}
