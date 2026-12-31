// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); cross-app fixture A (WfcXaObjects.al), cross-app fixture B (WfcXbExtensions.al)
// Probe (al-runner issue 6924): what TestPage.Filter.SetFilter does with =0 and =1 on a Boolean field of a Worksheet over a temporary table, when an event
//   of the page has a subscriber and is raised in a public procedure whose callers are no trigger of the page. The corpus has events that
//   the triggers of the page raise (corpus PRs 2870, 2919 and 2923).
//   Hosts:
//     Plain     no extension, no subscriber (control)
//     Own*      the page raises its event in a public procedure of the page
//     Ext*      a page extension raises its event in a public procedure of the extension
//     *None     nobody calls the procedure
//     *Test     only a test calls the procedure
//     *Page     only an action of another page (OwnPage) or an action that an extension adds to another page (ExtPage) calls it
//   Edit cells: the test opens the host with OpenEdit, so no event was raised before the filter. Called cells: the test, or the action of the
//   other page, calls the procedure on a page variable and runs that page, which the test traps.
//   Six rows, IsHist on rows 3 and 6. The cursor starts on row 3.
//   Observed, each with the subscribers that ran since the previous one (Own, Ext): call (Called cells), open, set (SetFilter), get (GetFilter), id (the
//   current row), ids (a walk from First).
// Results (BC 27.5, 28.5 and 29.0 gave the same values): every host gives the values of host Plain, and no subscriber runs at SetFilter or in the walk after it.
// Not measured: a manual subscriber, an event with IncludeSender, OpenView, another field type, a filter that applies (corpus PR 2923 has these for
//   events of triggers).
// BC versions: 27.5, 28.5, 29.0

codeunit 87400 "XA WFC Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XA WFC Log";
        Observer: Codeunit "Probe Observer";

    local procedure Initialize()
    begin
        Observer.Discard();
        Log.Take();
        ClearLastError();
    end;

    [Test]
    procedure TestFilter_SetFilter_PlainEditEqZero_NoFilter()
    // CLAIM: host Plain (no extension, no subscriber (control)), opened with OpenEdit, SetFilter with =0 on the Boolean field: no error, no filter, no subscriber runs, the page stands on row 1 and the walk gives all six rows.
    var
        P: TestPage "XA WFC Plain";
        Ids: Text;
        Guard: Integer;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('set', Log.Take());
        Observer.Observe('get', P.Filter.GetFilter(IsHist));
        Observer.Observe('id', P.IdCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:');
        Observer.Expect('set', '');
        Observer.Expect('get', '');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_PlainEditEqOne_NoFilter()
    // CLAIM: host Plain (no extension, no subscriber (control)), opened with OpenEdit, SetFilter with =1 on the Boolean field: no error, no filter, no subscriber runs, the page stands on row 1 and the walk gives all six rows.
    var
        P: TestPage "XA WFC Plain";
        Ids: Text;
        Guard: Integer;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.Filter.SetFilter(IsHist, '=1');
        Observer.Observe('set', Log.Take());
        Observer.Observe('get', P.Filter.GetFilter(IsHist));
        Observer.Observe('id', P.IdCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:');
        Observer.Expect('set', '');
        Observer.Expect('get', '');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_OwnNoneEditEqZero_NoFilter()
    // CLAIM: host OwnNone (the page raises its event in a public procedure of the page; nobody calls the procedure), opened with OpenEdit, SetFilter with =0 on the Boolean field: no error, no filter, no subscriber runs, the page stands on row 1 and the walk gives all six rows.
    var
        P: TestPage "XA WFC Own None";
        Ids: Text;
        Guard: Integer;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('set', Log.Take());
        Observer.Observe('get', P.Filter.GetFilter(IsHist));
        Observer.Observe('id', P.IdCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:');
        Observer.Expect('set', '');
        Observer.Expect('get', '');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_OwnNoneEditEqOne_NoFilter()
    // CLAIM: host OwnNone (the page raises its event in a public procedure of the page; nobody calls the procedure), opened with OpenEdit, SetFilter with =1 on the Boolean field: no error, no filter, no subscriber runs, the page stands on row 1 and the walk gives all six rows.
    var
        P: TestPage "XA WFC Own None";
        Ids: Text;
        Guard: Integer;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.Filter.SetFilter(IsHist, '=1');
        Observer.Observe('set', Log.Take());
        Observer.Observe('get', P.Filter.GetFilter(IsHist));
        Observer.Observe('id', P.IdCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:');
        Observer.Expect('set', '');
        Observer.Expect('get', '');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_OwnTestEditEqZero_NoFilter()
    // CLAIM: host OwnTest (the page raises its event in a public procedure of the page; only a test calls the procedure), opened with OpenEdit, SetFilter with =0 on the Boolean field: no error, no filter, no subscriber runs, the page stands on row 1 and the walk gives all six rows.
    var
        P: TestPage "XA WFC Own Test";
        Ids: Text;
        Guard: Integer;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('set', Log.Take());
        Observer.Observe('get', P.Filter.GetFilter(IsHist));
        Observer.Observe('id', P.IdCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:');
        Observer.Expect('set', '');
        Observer.Expect('get', '');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_OwnTestEditEqOne_NoFilter()
    // CLAIM: host OwnTest (the page raises its event in a public procedure of the page; only a test calls the procedure), opened with OpenEdit, SetFilter with =1 on the Boolean field: no error, no filter, no subscriber runs, the page stands on row 1 and the walk gives all six rows.
    var
        P: TestPage "XA WFC Own Test";
        Ids: Text;
        Guard: Integer;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.Filter.SetFilter(IsHist, '=1');
        Observer.Observe('set', Log.Take());
        Observer.Observe('get', P.Filter.GetFilter(IsHist));
        Observer.Observe('id', P.IdCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:');
        Observer.Expect('set', '');
        Observer.Expect('get', '');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_OwnPageEditEqZero_NoFilter()
    // CLAIM: host OwnPage (the page raises its event in a public procedure of the page; only an action of another page calls the procedure), opened with OpenEdit, SetFilter with =0 on the Boolean field: no error, no filter, no subscriber runs, the page stands on row 1 and the walk gives all six rows.
    var
        P: TestPage "XA WFC Own Page";
        Ids: Text;
        Guard: Integer;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('set', Log.Take());
        Observer.Observe('get', P.Filter.GetFilter(IsHist));
        Observer.Observe('id', P.IdCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:');
        Observer.Expect('set', '');
        Observer.Expect('get', '');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_OwnPageEditEqOne_NoFilter()
    // CLAIM: host OwnPage (the page raises its event in a public procedure of the page; only an action of another page calls the procedure), opened with OpenEdit, SetFilter with =1 on the Boolean field: no error, no filter, no subscriber runs, the page stands on row 1 and the walk gives all six rows.
    var
        P: TestPage "XA WFC Own Page";
        Ids: Text;
        Guard: Integer;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.Filter.SetFilter(IsHist, '=1');
        Observer.Observe('set', Log.Take());
        Observer.Observe('get', P.Filter.GetFilter(IsHist));
        Observer.Observe('id', P.IdCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:');
        Observer.Expect('set', '');
        Observer.Expect('get', '');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_ExtNoneEditEqZero_NoFilter()
    // CLAIM: host ExtNone (a page extension raises its event in a public procedure of the extension; nobody calls the procedure), opened with OpenEdit, SetFilter with =0 on the Boolean field: no error, no filter, no subscriber runs, the page stands on row 1 and the walk gives all six rows.
    var
        P: TestPage "XA WFC Ext None";
        Ids: Text;
        Guard: Integer;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('set', Log.Take());
        Observer.Observe('get', P.Filter.GetFilter(IsHist));
        Observer.Observe('id', P.IdCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:');
        Observer.Expect('set', '');
        Observer.Expect('get', '');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_ExtNoneEditEqOne_NoFilter()
    // CLAIM: host ExtNone (a page extension raises its event in a public procedure of the extension; nobody calls the procedure), opened with OpenEdit, SetFilter with =1 on the Boolean field: no error, no filter, no subscriber runs, the page stands on row 1 and the walk gives all six rows.
    var
        P: TestPage "XA WFC Ext None";
        Ids: Text;
        Guard: Integer;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.Filter.SetFilter(IsHist, '=1');
        Observer.Observe('set', Log.Take());
        Observer.Observe('get', P.Filter.GetFilter(IsHist));
        Observer.Observe('id', P.IdCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:');
        Observer.Expect('set', '');
        Observer.Expect('get', '');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_ExtTestEditEqZero_NoFilter()
    // CLAIM: host ExtTest (a page extension raises its event in a public procedure of the extension; only a test calls the procedure), opened with OpenEdit, SetFilter with =0 on the Boolean field: no error, no filter, no subscriber runs, the page stands on row 1 and the walk gives all six rows.
    var
        P: TestPage "XA WFC Ext Test";
        Ids: Text;
        Guard: Integer;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('set', Log.Take());
        Observer.Observe('get', P.Filter.GetFilter(IsHist));
        Observer.Observe('id', P.IdCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:');
        Observer.Expect('set', '');
        Observer.Expect('get', '');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_ExtTestEditEqOne_NoFilter()
    // CLAIM: host ExtTest (a page extension raises its event in a public procedure of the extension; only a test calls the procedure), opened with OpenEdit, SetFilter with =1 on the Boolean field: no error, no filter, no subscriber runs, the page stands on row 1 and the walk gives all six rows.
    var
        P: TestPage "XA WFC Ext Test";
        Ids: Text;
        Guard: Integer;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.Filter.SetFilter(IsHist, '=1');
        Observer.Observe('set', Log.Take());
        Observer.Observe('get', P.Filter.GetFilter(IsHist));
        Observer.Observe('id', P.IdCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:');
        Observer.Expect('set', '');
        Observer.Expect('get', '');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_ExtPageEditEqZero_NoFilter()
    // CLAIM: host ExtPage (a page extension raises its event in a public procedure of the extension; only an action that an extension adds to another page calls the procedure), opened with OpenEdit, SetFilter with =0 on the Boolean field: no error, no filter, no subscriber runs, the page stands on row 1 and the walk gives all six rows.
    var
        P: TestPage "XA WFC Ext Page";
        Ids: Text;
        Guard: Integer;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('set', Log.Take());
        Observer.Observe('get', P.Filter.GetFilter(IsHist));
        Observer.Observe('id', P.IdCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:');
        Observer.Expect('set', '');
        Observer.Expect('get', '');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_ExtPageEditEqOne_NoFilter()
    // CLAIM: host ExtPage (a page extension raises its event in a public procedure of the extension; only an action that an extension adds to another page calls the procedure), opened with OpenEdit, SetFilter with =1 on the Boolean field: no error, no filter, no subscriber runs, the page stands on row 1 and the walk gives all six rows.
    var
        P: TestPage "XA WFC Ext Page";
        Ids: Text;
        Guard: Integer;
    begin
        Initialize();
        P.OpenEdit();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.Filter.SetFilter(IsHist, '=1');
        Observer.Observe('set', Log.Take());
        Observer.Observe('get', P.Filter.GetFilter(IsHist));
        Observer.Observe('id', P.IdCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '3:');
        Observer.Expect('set', '');
        Observer.Expect('get', '');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_OwnTestCalledEqZero_NoFilter()
    // CLAIM: host OwnTest (the page raises its event in a public procedure of the page; only a test calls the procedure), the test calls the procedure, runs the page and traps it, SetFilter with =0 on the Boolean field: no error, no filter, the subscriber runs once at the call and no subscriber runs at SetFilter or in the walk, the page stands on row 1 and the walk gives all six rows.
    var
        P: TestPage "XA WFC Own Test";
        Host: Page "XA WFC Own Test";
        Ids: Text;
        Guard: Integer;
    begin
        Initialize();
        P.Trap();
        Host.ClearFilters();
        Observer.Observe('call', Log.Take());
        Host.Run();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('set', Log.Take());
        Observer.Observe('get', P.Filter.GetFilter(IsHist));
        Observer.Observe('id', P.IdCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('call', 'Own;');
        Observer.Expect('open', '3:');
        Observer.Expect('set', '');
        Observer.Expect('get', '');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_OwnTestCalledEqOne_NoFilter()
    // CLAIM: host OwnTest (the page raises its event in a public procedure of the page; only a test calls the procedure), the test calls the procedure, runs the page and traps it, SetFilter with =1 on the Boolean field: no error, no filter, the subscriber runs once at the call and no subscriber runs at SetFilter or in the walk, the page stands on row 1 and the walk gives all six rows.
    var
        P: TestPage "XA WFC Own Test";
        Host: Page "XA WFC Own Test";
        Ids: Text;
        Guard: Integer;
    begin
        Initialize();
        P.Trap();
        Host.ClearFilters();
        Observer.Observe('call', Log.Take());
        Host.Run();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.Filter.SetFilter(IsHist, '=1');
        Observer.Observe('set', Log.Take());
        Observer.Observe('get', P.Filter.GetFilter(IsHist));
        Observer.Observe('id', P.IdCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('call', 'Own;');
        Observer.Expect('open', '3:');
        Observer.Expect('set', '');
        Observer.Expect('get', '');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_OwnPageCalledEqZero_NoFilter()
    // CLAIM: host OwnPage (the page raises its event in a public procedure of the page; only an action of another page calls the procedure), the action of the other page calls the procedure and runs the page, the test traps it, SetFilter with =0 on the Boolean field: no error, no filter, the subscriber runs once at the call and no subscriber runs at SetFilter or in the walk, the page stands on row 1 and the walk gives all six rows.
    var
        P: TestPage "XA WFC Own Page";
        Launcher: TestPage "XA WFC Launcher";
        Ids: Text;
        Guard: Integer;
    begin
        Initialize();
        Launcher.OpenEdit();
        P.Trap();
        Launcher.OpenOwn.Invoke();
        Observer.Observe('call', Log.Take());
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('set', Log.Take());
        Observer.Observe('get', P.Filter.GetFilter(IsHist));
        Observer.Observe('id', P.IdCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Launcher.Close();
        Observer.Expect('call', 'Own;');
        Observer.Expect('open', '3:');
        Observer.Expect('set', '');
        Observer.Expect('get', '');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_OwnPageCalledEqOne_NoFilter()
    // CLAIM: host OwnPage (the page raises its event in a public procedure of the page; only an action of another page calls the procedure), the action of the other page calls the procedure and runs the page, the test traps it, SetFilter with =1 on the Boolean field: no error, no filter, the subscriber runs once at the call and no subscriber runs at SetFilter or in the walk, the page stands on row 1 and the walk gives all six rows.
    var
        P: TestPage "XA WFC Own Page";
        Launcher: TestPage "XA WFC Launcher";
        Ids: Text;
        Guard: Integer;
    begin
        Initialize();
        Launcher.OpenEdit();
        P.Trap();
        Launcher.OpenOwn.Invoke();
        Observer.Observe('call', Log.Take());
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.Filter.SetFilter(IsHist, '=1');
        Observer.Observe('set', Log.Take());
        Observer.Observe('get', P.Filter.GetFilter(IsHist));
        Observer.Observe('id', P.IdCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Launcher.Close();
        Observer.Expect('call', 'Own;');
        Observer.Expect('open', '3:');
        Observer.Expect('set', '');
        Observer.Expect('get', '');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_ExtTestCalledEqZero_NoFilter()
    // CLAIM: host ExtTest (a page extension raises its event in a public procedure of the extension; only a test calls the procedure), the test calls the procedure, runs the page and traps it, SetFilter with =0 on the Boolean field: no error, no filter, the subscriber runs once at the call and no subscriber runs at SetFilter or in the walk, the page stands on row 1 and the walk gives all six rows.
    var
        P: TestPage "XA WFC Ext Test";
        Host: Page "XA WFC Ext Test";
        Ids: Text;
        Guard: Integer;
    begin
        Initialize();
        P.Trap();
        Host."XB WFC AddCriteria"();
        Observer.Observe('call', Log.Take());
        Host.Run();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('set', Log.Take());
        Observer.Observe('get', P.Filter.GetFilter(IsHist));
        Observer.Observe('id', P.IdCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('call', 'Ext;');
        Observer.Expect('open', '3:');
        Observer.Expect('set', '');
        Observer.Expect('get', '');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_ExtTestCalledEqOne_NoFilter()
    // CLAIM: host ExtTest (a page extension raises its event in a public procedure of the extension; only a test calls the procedure), the test calls the procedure, runs the page and traps it, SetFilter with =1 on the Boolean field: no error, no filter, the subscriber runs once at the call and no subscriber runs at SetFilter or in the walk, the page stands on row 1 and the walk gives all six rows.
    var
        P: TestPage "XA WFC Ext Test";
        Host: Page "XA WFC Ext Test";
        Ids: Text;
        Guard: Integer;
    begin
        Initialize();
        P.Trap();
        Host."XB WFC AddCriteria"();
        Observer.Observe('call', Log.Take());
        Host.Run();
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.Filter.SetFilter(IsHist, '=1');
        Observer.Observe('set', Log.Take());
        Observer.Observe('get', P.Filter.GetFilter(IsHist));
        Observer.Observe('id', P.IdCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Observer.Expect('call', 'Ext;');
        Observer.Expect('open', '3:');
        Observer.Expect('set', '');
        Observer.Expect('get', '');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_ExtPageCalledEqZero_NoFilter()
    // CLAIM: host ExtPage (a page extension raises its event in a public procedure of the extension; only an action that an extension adds to another page calls the procedure), the action of the other page calls the procedure and runs the page, the test traps it, SetFilter with =0 on the Boolean field: no error, no filter, the subscriber runs once at the call and no subscriber runs at SetFilter or in the walk, the page stands on row 1 and the walk gives all six rows.
    var
        P: TestPage "XA WFC Ext Page";
        Launcher: TestPage "XA WFC Launcher";
        Ids: Text;
        Guard: Integer;
    begin
        Initialize();
        Launcher.OpenEdit();
        P.Trap();
        Launcher."XB WFC OpenExt".Invoke();
        Observer.Observe('call', Log.Take());
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('set', Log.Take());
        Observer.Observe('get', P.Filter.GetFilter(IsHist));
        Observer.Observe('id', P.IdCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Launcher.Close();
        Observer.Expect('call', 'Ext;');
        Observer.Expect('open', '3:');
        Observer.Expect('set', '');
        Observer.Expect('get', '');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;

    [Test]
    procedure TestFilter_SetFilter_ExtPageCalledEqOne_NoFilter()
    // CLAIM: host ExtPage (a page extension raises its event in a public procedure of the extension; only an action that an extension adds to another page calls the procedure), the action of the other page calls the procedure and runs the page, the test traps it, SetFilter with =1 on the Boolean field: no error, no filter, the subscriber runs once at the call and no subscriber runs at SetFilter or in the walk, the page stands on row 1 and the walk gives all six rows.
    var
        P: TestPage "XA WFC Ext Page";
        Launcher: TestPage "XA WFC Launcher";
        Ids: Text;
        Guard: Integer;
    begin
        Initialize();
        Launcher.OpenEdit();
        P.Trap();
        Launcher."XB WFC OpenExt".Invoke();
        Observer.Observe('call', Log.Take());
        P.Fill.Invoke();
        P.GoToKey(3);
        Observer.Observe('open', P.IdCtl.Value() + ':' + Log.Take());
        P.Filter.SetFilter(IsHist, '=1');
        Observer.Observe('set', Log.Take());
        Observer.Observe('get', P.Filter.GetFilter(IsHist));
        Observer.Observe('id', P.IdCtl.Value() + ':' + Log.Take());
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        Observer.Observe('ids', Ids + ':' + Log.Take());
        P.Close();
        Launcher.Close();
        Observer.Expect('call', 'Ext;');
        Observer.Expect('open', '3:');
        Observer.Expect('set', '');
        Observer.Expect('get', '');
        Observer.Expect('id', '1:');
        Observer.Expect('ids', '1,2,3,4,5,6,:');
        Observer.Verify();
    end;
}
