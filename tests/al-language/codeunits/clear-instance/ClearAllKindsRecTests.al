// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method
// Scope: in-scope
// Fixtures used: the objects in ClearAllKindsRecObjects.al, table and codeunit "CAK Handler" in ClearAllKindsObjects.al
// Probe: measured on BC 28.5 on Linux (al-runner issue 12493), observed first, then asserted.
// State text: no = record number, amt = amount, f = record filters, n = object global, q = request page global.
// Facts:
//   - A page keeps its own Rec, unsaved field values and filters through ClearAll(), run or not. Its globals are cleared.
//   - A report's data item record, its filters and its request page global are cleared.
//   - In a running report the data item keeps iterating: after ClearAll() in OnPreReport the table view applies again.
//     After ClearAll() in the first OnAfterGetRecord BC delivers record B again, then C.
//   - Sharing a codeunit instance does not change what happens to Rec and the data item.
// Not measured: BC 27.5 and 29.0. A report over more records than its filtered view.

codeunit 94366 "CAK Rec Dataitem Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        R: Text;

    local procedure A(Tag: Text; T: Text)
    begin
        R += ' {' + Tag + '}' + T;
    end;

    local procedure Expect(Cell: Text; Expected: Text)
    var
        Actual: Text;
    begin
        Actual := R;
        R := '';
        Assert.AreEqual(Expected, Actual, Cell);
    end;

    local procedure Init()
    var
        Row: Record "CAK Row";
    begin
        R := '';
        Row.DeleteAll();
        Row."No." := 'B';
        Row.Amount := 1;
        Row.Insert();
        Row."No." := 'C';
        Row.Amount := 2;
        Row.Insert();
    end;

    [Test]
    procedure ClearAll_Page_KeepsRec_ClearsGlobal()
    var
        P: Page "CAK Rec Page";
    begin
        Init();
        P.Position();
        A('before', P.Info());
        P.DoClearAll();
        A('after', P.Info());
        Expect('B1 page not run, nothing shared', ' {before}no=B amt=5 f=No.: B n=7 {after}no=B amt=5 f=No.: B n=0');
    end;

    [Test]
    procedure ClearAll_Page_KeepsRec_SharedCallerVariable()
    var
        P: Page "CAK Rec Page";
        V: Codeunit "CAK Handler";
    begin
        Init();
        V.SetValue('Y');
        P.Position();
        P.Use(V);
        P.DoClearAll();
        A('after', P.Info());
        A('v', V.State());
        A('cur', P.CurState());
        Expect('B2 page, caller variable', ' {after}no=B amt=5 f=No.: B n=0 {v}v= c=0 r= f= t=1 {cur}v= c=0 r= f= t=1');
    end;

    [Test]
    procedure ClearAll_Page_KeepsRec_SharedOwnGlobal()
    var
        P: Page "CAK Rec Page";
    begin
        Init();
        P.Position();
        P.ShareOwn();
        P.DoClearAll();
        A('after', P.Info());
        A('def', P.DefState());
        A('cur', P.CurState());
        Expect('B3 page, own global', ' {after}no=B amt=5 f=No.: B n=0 {def}v= c=0 r= f= t=1 {cur}v= c=0 r= f= t=1');
    end;

    [Test]
    procedure ClearAll_OpenPage_KeepsRecAndFilter_CallerVariable()
    var
        V: Codeunit "CAK Handler";
        Log: Codeunit "CAK Rec Log";
        P: TestPage "CAK Rec Page";
    begin
        Init();
        V.SetValue('Y');
        Log.Reset('', V);
        P.OpenEdit();
        P.Filter.SetFilter("No.", 'B|C');
        P.GoToKey('C');
        P.DoIt.Invoke();
        A('log', Log.Get());
        A('tp', P.NoF.Value() + ' ' + P.Filter.GetFilter("No.") + ' next=' + Format(P.Previous()) + ' ' + P.NoF.Value());
        A('v', V.State());
        P.Close();
        Expect('B4 open page, caller variable',
            ' {log} {before}no=C amt=2 f=No.: B|C n=7 {after}no=C amt=2 f=No.: B|C n=0 {def}v= c=0 r= f= t=0 {cur}v= c=0 r= f= t=1 {tp}C B|C next=Yes B {v}v= c=0 r= f= t=1');
    end;

    [Test]
    procedure ClearAll_OpenPage_KeepsRecAndFilter_OwnGlobal()
    var
        V: Codeunit "CAK Handler";
        Log: Codeunit "CAK Rec Log";
        P: TestPage "CAK Rec Page";
    begin
        Init();
        Log.Reset('own', V);
        P.OpenEdit();
        P.Filter.SetFilter("No.", 'B|C');
        P.GoToKey('C');
        P.DoIt.Invoke();
        A('log', Log.Get());
        A('tp', P.NoF.Value() + ' ' + P.Filter.GetFilter("No."));
        P.Close();
        Expect('B5 open page, own global',
            ' {log} {before}no=C amt=2 f=No.: B|C n=7 {after}no=C amt=2 f=No.: B|C n=0 {def}v= c=0 r= f= t=1 {cur}v= c=0 r= f= t=1 {tp}C B|C');
    end;

    [Test]
    procedure ClearAll_Report_ClearsDataItemRecordAndRequestGlobal()
    var
        P: Report "CAK Rec Report";
    begin
        Init();
        P.Position();
        A('before', P.Info());
        P.DoClearAll();
        A('after', P.Info());
        Expect('B6 report not run, nothing shared', ' {before}no=B amt=5 f=No.: B n=7 q=set {after}no= amt=0 f= n=0 q=');
    end;

    [Test]
    procedure ClearAll_Report_ClearsDataItem_SharedCallerVariable()
    var
        P: Report "CAK Rec Report";
        V: Codeunit "CAK Handler";
    begin
        Init();
        V.SetValue('Y');
        P.Position();
        P.Use(V);
        P.DoClearAll();
        A('after', P.Info());
        A('v', V.State());
        A('cur', P.CurState());
        Expect('B7 report, caller variable', ' {after}no= amt=0 f= n=0 q= {v}v= c=0 r= f= t=1 {cur}v= c=0 r= f= t=1');
    end;

    [Test]
    procedure ClearAll_Report_ClearsDataItem_SharedOwnGlobal()
    var
        P: Report "CAK Rec Report";
    begin
        Init();
        P.Position();
        P.ShareOwn();
        P.DoClearAll();
        A('after', P.Info());
        A('def', P.DefState());
        A('cur', P.CurState());
        Expect('B8 report, own global', ' {after}no= amt=0 f= n=0 q= {def}v= c=0 r= f= t=1 {cur}v= c=0 r= f= t=1');
    end;

    local procedure RunReport(Mode: Text)
    var
        V: Codeunit "CAK Handler";
        Log: Codeunit "CAK Rec Log";
        Row: Record "CAK Row";
        P: Report "CAK Rec Report";
    begin
        Init();
        Commit();
        V.SetValue('Y');
        Log.Reset(Mode, V);
        Row.SetFilter("No.", 'B|C');
        P.SetTableView(Row);
        P.RunModal();
        A('log', Log.Get());
        A('v', V.State());
    end;

    [Test]
    [HandlerFunctions('ReqHandler')]
    procedure RunningReport_NoClearAll_KeepsViewAndRequestGlobal()
    begin
        RunReport('');
        Expect('B9 running report without ClearAll',
            ' {log} {pre}no= amt=0 f=No.: B|C n=0 q=typed {rec}no=B amt=1 f=No.: B|C n=0 q=typed {rec}no=C amt=2 f=No.: B|C n=0 q=typed {postitem}no=C amt=2 f=No.: B|C n=0 q=typed {v}v=Y c=0 r=Y f=No.: Y t=1');
    end;

    [Test]
    [HandlerFunctions('ReqHandler')]
    procedure ClearAll_InOnPreReport_DataItemViewAppliesAgain()
    begin
        RunReport('pre');
        Expect('B10 ClearAll in OnPreReport',
            ' {log} {pre}no= amt=0 f=No.: B|C n=0 q=typed {preafter}no= amt=0 f= n=0 q= {cur}v= c=0 r= f= t=1 {rec}no=B amt=1 f=No.: B|C n=0 q= {rec}no=C amt=2 f=No.: B|C n=0 q= {postitem}no=C amt=2 f=No.: B|C n=0 q= {v}v= c=0 r= f= t=1');
    end;

    [Test]
    [HandlerFunctions('ReqHandler')]
    procedure ClearAll_InOnAfterGetRecord_RecordsDeliveredAgain()
    begin
        RunReport('rec');
        Expect('B11 ClearAll in the first OnAfterGetRecord',
            ' {log} {pre}no= amt=0 f=No.: B|C n=0 q=typed {rec}no=B amt=1 f=No.: B|C n=0 q=typed {recafter}no= amt=0 f= n=0 q= {cur}v= c=0 r= f= t=1 {rec}no=B amt=1 f= n=0 q= {rec}no=C amt=2 f= n=0 q= {postitem}no=C amt=2 f= n=0 q= {v}v= c=0 r= f= t=1');
    end;

    [RequestPageHandler]
    procedure ReqHandler(var P: TestRequestPage "CAK Rec Report")
    begin
        P.ReqF.SetValue('typed');
        P.OK().Invoke();
    end;
}
