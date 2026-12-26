// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); cross-app fixture A (HxhXaObjects.al), cross-app fixture B (HxhXbExtensions.al)
// Probe: TestPage.Filter.SetFilter on a Worksheet over a temporary table (al-runner issue 8230), three shapes:
//     NoParam, Param  the page raises two IncludeSender events of its own, in OnOpenPage and in the action, with a subscriber
//                     without (NoParam) and with (Param) the sender parameter
//     Quiet           a FactBox without a read trigger whose page extension (another app) has OnOpenPage; a second text on the row shown
//     InsertSet       a page that does not set InsertAllowed, with a FactBox that has OnAfterGetCurrRecord; a second text on the row shown
//   Six rows: DocType Quote, Order, Return Order, Quote, Order, Return Order; IsHist on rows 3 and 6. The cursor starts on row 3.
//   Observed, each with the code that ran since the previous one (EvOpen and EvFill = the subscribers, PartExtOpen = OnOpenPage of the
//   extension of the part, P = OnAfterGetCurrRecord of the part with the row id): open, then for each SetFilter N setN (Y when it
//   returned without an error), getN (both filters) and idN (the current row), then part (the row of the part) and ids (a walk from First).
// Results on BC 28.5 (standalone app): no filter from =0, =1 and =Order; SetFilter runs no subscriber and no OnOpenPage again. On a page
//   that does not set InsertAllowed the FactBox reads for the first filter and not for a second one that leaves the row.
// BC versions: 27 - 29

namespace AlLanguage.TestPage;

using AlLanguage.XappA;

codeunit 80030 "XA HXH Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XA HXH Log";
        Observer: Codeunit "Probe Observer";

    local procedure Initialize()
    var
        Info: Record "XA HXH Line";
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
    local procedure SetNoParam(var P: TestPage "XA HXH Host NoParam"; OnBool: Boolean; FilterText: Text)
    begin
        if OnBool then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    local procedure OpenNoParam(var P: TestPage "XA HXH Host NoParam")
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
    end;

    local procedure StepNoParam(var P: TestPage "XA HXH Host NoParam"; StepNo: Text; OnBool: Boolean; FilterText: Text)
    var
        Ok: Boolean;
    begin
        Ok := SetNoParam(P, OnBool, FilterText);
        Observer.Observe('set' + StepNo, YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err' + StepNo);
        Observer.Observe('get' + StepNo, P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id' + StepNo, P.IdCtl.Value() + ':' + Log.Take());
    end;

    local procedure WalkNoParam(var P: TestPage "XA HXH Host NoParam")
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
    local procedure SetParam(var P: TestPage "XA HXH Host Param"; OnBool: Boolean; FilterText: Text)
    begin
        if OnBool then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    local procedure OpenParam(var P: TestPage "XA HXH Host Param")
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
    end;

    local procedure StepParam(var P: TestPage "XA HXH Host Param"; StepNo: Text; OnBool: Boolean; FilterText: Text)
    var
        Ok: Boolean;
    begin
        Ok := SetParam(P, OnBool, FilterText);
        Observer.Observe('set' + StepNo, YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err' + StepNo);
        Observer.Observe('get' + StepNo, P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id' + StepNo, P.IdCtl.Value() + ':' + Log.Take());
    end;

    local procedure WalkParam(var P: TestPage "XA HXH Host Param")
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
    local procedure SetQuiet(var P: TestPage "XA HXH Host Quiet"; OnBool: Boolean; FilterText: Text)
    begin
        if OnBool then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    local procedure OpenQuiet(var P: TestPage "XA HXH Host Quiet")
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
    end;

    local procedure StepQuiet(var P: TestPage "XA HXH Host Quiet"; StepNo: Text; OnBool: Boolean; FilterText: Text)
    var
        Ok: Boolean;
    begin
        Ok := SetQuiet(P, OnBool, FilterText);
        Observer.Observe('set' + StepNo, YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err' + StepNo);
        Observer.Observe('get' + StepNo, P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id' + StepNo, P.IdCtl.Value() + ':' + Log.Take());
    end;

    local procedure WalkQuiet(var P: TestPage "XA HXH Host Quiet")
    var
        Ids: Text;
        Guard: Integer;
    begin
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
    end;

    [TryFunction]
    local procedure SetInsertSet(var P: TestPage "XA HXH Host InsertSet"; OnBool: Boolean; FilterText: Text)
    begin
        if OnBool then
            P.Filter.SetFilter(IsHist, FilterText)
        else
            P.Filter.SetFilter(DocType, FilterText);
    end;

    local procedure OpenInsertSet(var P: TestPage "XA HXH Host InsertSet")
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
    end;

    local procedure StepInsertSet(var P: TestPage "XA HXH Host InsertSet"; StepNo: Text; OnBool: Boolean; FilterText: Text)
    var
        Ok: Boolean;
    begin
        Ok := SetInsertSet(P, OnBool, FilterText);
        Observer.Observe('set' + StepNo, YN(Ok) + ':' + Log.Take());
        if not Ok then
            Observer.ObserveError('err' + StepNo);
        Observer.Observe('get' + StepNo, P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('id' + StepNo, P.IdCtl.Value() + ':' + Log.Take());
    end;

    local procedure WalkInsertSet(var P: TestPage "XA HXH Host InsertSet")
    var
        Ids: Text;
        Guard: Integer;
    begin
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
    end;

    [Test]
    procedure SenderNoParam_EqZero()
    // CLAIM: OpenEdit, a page with IncludeSender events of its own and a subscriber without the sender parameter, SetFilter =0 on the Boolean field: no error and no subscriber runs again, rows 1,2,3,4,5,6.
    var
        P: TestPage "XA HXH Host NoParam";
    begin
        OpenNoParam(P);
        StepNoParam(P, '1', true, '=0');
        WalkNoParam(P);
        Observer.Expect('open', '3:EvOpen;EvFill;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure SenderNoParam_EqOne()
    // CLAIM: OpenEdit, a page with IncludeSender events of its own and a subscriber without the sender parameter, SetFilter =1 on the Boolean field: no error and no subscriber runs again, rows 1,2,3,4,5,6.
    var
        P: TestPage "XA HXH Host NoParam";
    begin
        OpenNoParam(P);
        StepNoParam(P, '1', true, '=1');
        WalkNoParam(P);
        Observer.Expect('open', '3:EvOpen;EvFill;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure SenderNoParam_EqOrder()
    // CLAIM: OpenEdit, a page with IncludeSender events of its own and a subscriber without the sender parameter, SetFilter =Order on the Enum field: no error and no subscriber runs again, rows 1,2,3,4,5,6.
    var
        P: TestPage "XA HXH Host NoParam";
    begin
        OpenNoParam(P);
        StepNoParam(P, '1', false, '=Order');
        WalkNoParam(P);
        Observer.Expect('open', '3:EvOpen;EvFill;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure SenderNoParam_Yes()
    // CLAIM: OpenEdit, a page with IncludeSender events of its own and a subscriber without the sender parameter, SetFilter Yes on the Boolean field: no error and no subscriber runs again, rows 3,6.
    var
        P: TestPage "XA HXH Host NoParam";
    begin
        OpenNoParam(P);
        StepNoParam(P, '1', true, 'Yes');
        WalkNoParam(P);
        Observer.Expect('open', '3:EvOpen;EvFill;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '&Yes');
        Observer.Expect('id1', '3:');
        Observer.Expect('ids', '3,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure SenderParam_EqZero()
    // CLAIM: OpenEdit, a page with IncludeSender events of its own and a subscriber with the sender parameter, SetFilter =0 on the Boolean field: no error and no subscriber runs again, rows 1,2,3,4,5,6.
    var
        P: TestPage "XA HXH Host Param";
    begin
        OpenParam(P);
        StepParam(P, '1', true, '=0');
        WalkParam(P);
        Observer.Expect('open', '3:EvOpen;EvFill;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure SenderParam_EqOne()
    // CLAIM: OpenEdit, a page with IncludeSender events of its own and a subscriber with the sender parameter, SetFilter =1 on the Boolean field: no error and no subscriber runs again, rows 1,2,3,4,5,6.
    var
        P: TestPage "XA HXH Host Param";
    begin
        OpenParam(P);
        StepParam(P, '1', true, '=1');
        WalkParam(P);
        Observer.Expect('open', '3:EvOpen;EvFill;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure SenderParam_EqOrder()
    // CLAIM: OpenEdit, a page with IncludeSender events of its own and a subscriber with the sender parameter, SetFilter =Order on the Enum field: no error and no subscriber runs again, rows 1,2,3,4,5,6.
    var
        P: TestPage "XA HXH Host Param";
    begin
        OpenParam(P);
        StepParam(P, '1', false, '=Order');
        WalkParam(P);
        Observer.Expect('open', '3:EvOpen;EvFill;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure SenderParam_Yes()
    // CLAIM: OpenEdit, a page with IncludeSender events of its own and a subscriber with the sender parameter, SetFilter Yes on the Boolean field: no error and no subscriber runs again, rows 3,6.
    var
        P: TestPage "XA HXH Host Param";
    begin
        OpenParam(P);
        StepParam(P, '1', true, 'Yes');
        WalkParam(P);
        Observer.Expect('open', '3:EvOpen;EvFill;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '&Yes');
        Observer.Expect('id1', '3:');
        Observer.Expect('ids', '3,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure Quiet_EqZero_EqOrder()
    // CLAIM: OpenEdit, a FactBox without a read trigger whose page extension has OnOpenPage, SetFilter =0 and then =Order on the row shown: OnOpenPage does not run again.
    var
        P: TestPage "XA HXH Host Quiet";
    begin
        OpenQuiet(P);
        StepQuiet(P, '1', true, '=0');
        StepQuiet(P, '2', false, '=Order');
        WalkQuiet(P);
        Observer.Expect('open', '3:PartExtOpen;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', ':');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure Quiet_EqOrder_EqZero()
    // CLAIM: OpenEdit, a FactBox without a read trigger whose page extension has OnOpenPage, SetFilter =Order and then =0 on the row shown: OnOpenPage does not run again.
    var
        P: TestPage "XA HXH Host Quiet";
    begin
        OpenQuiet(P);
        StepQuiet(P, '1', false, '=Order');
        StepQuiet(P, '2', true, '=0');
        WalkQuiet(P);
        Observer.Expect('open', '3:PartExtOpen;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', ':');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure Quiet_NotOrder_EqZero()
    // CLAIM: OpenEdit, a FactBox without a read trigger whose page extension has OnOpenPage, SetFilter <>Order and then =0 on the row shown: OnOpenPage does not run again.
    var
        P: TestPage "XA HXH Host Quiet";
    begin
        OpenQuiet(P);
        StepQuiet(P, '1', false, '<>Order');
        StepQuiet(P, '2', true, '=0');
        WalkQuiet(P);
        Observer.Expect('open', '3:PartExtOpen;');
        Observer.Expect('set1', 'Y:');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '2:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '<>1&');
        Observer.Expect('id2', '2:');
        Observer.Expect('part', ':');
        Observer.Expect('ids', '2,3,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure InsertAllowedNotSet_EqZero_EqOrder()
    // CLAIM: OpenEdit, a Worksheet that does not set InsertAllowed, SetFilter =0 and then =Order on the row shown: the FactBox runs OnAfterGetCurrRecord for the first filter and not for the second.
    var
        P: TestPage "XA HXH Host InsertSet";
    begin
        OpenInsertSet(P);
        StepInsertSet(P, '1', true, '=0');
        StepInsertSet(P, '2', false, '=Order');
        WalkInsertSet(P);
        Observer.Expect('open', '3:P:0;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', ':');
        Observer.Expect('ids', '1,2,3,4,5,6,0,:P:2;P:3;P:4;P:5;P:6;P:0;');
        Observer.Verify();
    end;

    [Test]
    procedure InsertAllowedNotSet_EqOrder_EqZero()
    // CLAIM: OpenEdit, a Worksheet that does not set InsertAllowed, SetFilter =Order and then =0 on the row shown: the FactBox runs OnAfterGetCurrRecord for the first filter and not for the second.
    var
        P: TestPage "XA HXH Host InsertSet";
    begin
        OpenInsertSet(P);
        StepInsertSet(P, '1', false, '=Order');
        StepInsertSet(P, '2', true, '=0');
        WalkInsertSet(P);
        Observer.Expect('open', '3:P:0;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:1;');
        Observer.Expect('get1', '&');
        Observer.Expect('id1', '1:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '&');
        Observer.Expect('id2', '1:');
        Observer.Expect('part', ':');
        Observer.Expect('ids', '1,2,3,4,5,6,0,:P:2;P:3;P:4;P:5;P:6;P:0;');
        Observer.Verify();
    end;

    [Test]
    procedure InsertAllowedNotSet_NotOrder_EqZero()
    // CLAIM: OpenEdit, a Worksheet that does not set InsertAllowed, SetFilter <>Order and then =0 on the row shown: the FactBox runs OnAfterGetCurrRecord for the first filter and not for the second.
    var
        P: TestPage "XA HXH Host InsertSet";
    begin
        OpenInsertSet(P);
        StepInsertSet(P, '1', false, '<>Order');
        StepInsertSet(P, '2', true, '=0');
        WalkInsertSet(P);
        Observer.Expect('open', '3:P:0;P:1;P:2;P:3;');
        Observer.Expect('set1', 'Y:P:2;');
        Observer.Expect('get1', '<>1&');
        Observer.Expect('id1', '2:');
        Observer.Expect('set2', 'Y:');
        Observer.Expect('get2', '<>1&');
        Observer.Expect('id2', '2:');
        Observer.Expect('part', ':');
        Observer.Expect('ids', '2,3,5,6,0,:P:3;P:5;P:6;P:0;');
        Observer.Verify();
    end;
}
