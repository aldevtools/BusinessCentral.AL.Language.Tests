// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// Scope: in-scope
// Fixtures: WorksheetCallerMatrixObjects.al
// What TestPage.Filter.SetFilter does with =0 and =1 on a Boolean field and on an Enum field (no empty caption) of a Worksheet over a
// temporary table whose event has a subscriber. Each test filters =0 on one page instance, then =1 on another.
//   Run_*: a test calls a procedure (or none) on the page variable, runs it and traps the page.
//   Caller_*: the test opens the page with OpenEdit or OpenView. The hosts differ in who calls the procedure that raises the event: a
//   test method, another page's action, an action a page extension adds to another page, nobody; "New" hosts have OnNewRecord.
//   Plain hosts have no event (control). Invoked_*: that other action is invoked and runs the page, which the test traps.
// A result reads: the subscribers run by the call, the current row after it, then open, set (SetFilter), get (GetFilter), id (current
// row) and ids (a walk from First), each with the subscribers ('sub') and OnNewRecord runs ('new') since the previous step.
// BC versions: 27.5, 28.5, 29.0

codeunit 65319 "XA R2 WCM Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XA R2 Log";
        NoFilterTok: Label 'open=3: set= get= id=1: ids=1,2,3,4,5,6,:', Locked = true;
        NoFilterNewTok: Label 'open=3:new; set= get= id=1: ids=1,2,3,4,5,6,:', Locked = true;

    local procedure Check(Expected: Text; Actual: Text)
    begin
        if Actual <> Expected then
            Error('Expected <%1>, actual <%2>', Expected, Actual);
    end;

    // The same observation for =0 and for =1.
    local procedure Same(One: Text): Text
    begin
        exit('0[' + One + '] 1[' + One + ']');
    end;

    local procedure Run(Shape: Text; UseKind: Boolean): Text
    begin
        exit('0[' + RunOne(Shape, UseKind, '=0') + '] 1[' + RunOne(Shape, UseKind, '=1') + ']');
    end;

    local procedure RunOne(Shape: Text; UseKind: Boolean; FilterText: Text) R: Text
    var
        P: TestPage "XA R2 Run";
        Host: Page "XA R2 Run";
        Ids: Text;
        Guard: Integer;
    begin
        Log.Take();
        P.Trap();
        case Shape of
            'noop':
                Host.Noop();
            'raise':
                Host.Raise();
            'fill':
                Host.FillRec();
            'filterid':
                Host.FilterId();
            'filtersame':
                if UseKind then
                    Host.FilterKind()
                else
                    Host.FilterHist();
            'setvar':
                Host.SetVar();
        end;
        R := 'call=' + Log.Take();
        Host.Run();
        R += ' pre=' + P.IdCtl.Value() + '/' + P.VarCtl.Value() + ':' + Log.Take();
        P.Fill.Invoke();
        P.GoToKey(3);
        R += ' open=' + P.IdCtl.Value() + ':' + Log.Take();
        if UseKind then begin
            P.Filter.SetFilter(Kind, FilterText);
            R += ' set=' + Log.Take() + ' get=' + P.Filter.GetFilter(Kind);
        end else begin
            P.Filter.SetFilter(IsHist, FilterText);
            R += ' set=' + Log.Take() + ' get=' + P.Filter.GetFilter(IsHist);
        end;
        R += ' id=' + P.IdCtl.Value() + ':' + Log.Take();
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        R += ' ids=' + Ids + ':' + Log.Take();
        P.Close();
    end;

    local procedure Open(HostName: Text; Edit: Boolean; UseKind: Boolean): Text
    begin
        exit('0[' + OpenOne(HostName, Edit, UseKind, '=0') + '] 1[' + OpenOne(HostName, Edit, UseKind, '=1') + ']');
    end;

    local procedure OpenOne(HostName: Text; Edit: Boolean; UseKind: Boolean; FilterText: Text): Text
    begin
        Log.Take();
        case HostName of
            'test':
                exit(OnTest(Edit, UseKind, FilterText));
            'testnew':
                exit(OnTestNew(Edit, UseKind, FilterText));
            'page':
                exit(OnPage(Edit, UseKind, FilterText));
            'pagenew':
                exit(OnPageNew(Edit, UseKind, FilterText));
            'none':
                exit(OnNone(Edit, UseKind, FilterText));
            'nonenew':
                exit(OnNoneNew(Edit, UseKind, FilterText));
            'ext':
                exit(OnExt(Edit, UseKind, FilterText));
            'extnew':
                exit(OnExtNew(Edit, UseKind, FilterText));
            'plain':
                exit(OnPlain(Edit, UseKind, FilterText));
            'plainnew':
                exit(OnPlainNew(Edit, UseKind, FilterText));
        end;
    end;

    local procedure OnTest(Edit: Boolean; UseKind: Boolean; FilterText: Text) R: Text
    var
        P: TestPage "XA R2 Test";
        Ids: Text;
        Guard: Integer;
    begin
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        P.GoToKey(3);
        R := 'open=' + P.IdCtl.Value() + ':' + Log.Take();
        if UseKind then begin
            P.Filter.SetFilter(Kind, FilterText);
            R += ' set=' + Log.Take() + ' get=' + P.Filter.GetFilter(Kind);
        end else begin
            P.Filter.SetFilter(IsHist, FilterText);
            R += ' set=' + Log.Take() + ' get=' + P.Filter.GetFilter(IsHist);
        end;
        R += ' id=' + P.IdCtl.Value() + ':' + Log.Take();
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        R += ' ids=' + Ids + ':' + Log.Take();
        P.Close();
    end;

    local procedure OnTestNew(Edit: Boolean; UseKind: Boolean; FilterText: Text) R: Text
    var
        P: TestPage "XA R2 Test New";
        Ids: Text;
        Guard: Integer;
    begin
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        P.GoToKey(3);
        R := 'open=' + P.IdCtl.Value() + ':' + Log.Take();
        if UseKind then begin
            P.Filter.SetFilter(Kind, FilterText);
            R += ' set=' + Log.Take() + ' get=' + P.Filter.GetFilter(Kind);
        end else begin
            P.Filter.SetFilter(IsHist, FilterText);
            R += ' set=' + Log.Take() + ' get=' + P.Filter.GetFilter(IsHist);
        end;
        R += ' id=' + P.IdCtl.Value() + ':' + Log.Take();
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        R += ' ids=' + Ids + ':' + Log.Take();
        P.Close();
    end;

    local procedure OnPage(Edit: Boolean; UseKind: Boolean; FilterText: Text) R: Text
    var
        P: TestPage "XA R2 Page";
        Ids: Text;
        Guard: Integer;
    begin
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        P.GoToKey(3);
        R := 'open=' + P.IdCtl.Value() + ':' + Log.Take();
        if UseKind then begin
            P.Filter.SetFilter(Kind, FilterText);
            R += ' set=' + Log.Take() + ' get=' + P.Filter.GetFilter(Kind);
        end else begin
            P.Filter.SetFilter(IsHist, FilterText);
            R += ' set=' + Log.Take() + ' get=' + P.Filter.GetFilter(IsHist);
        end;
        R += ' id=' + P.IdCtl.Value() + ':' + Log.Take();
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        R += ' ids=' + Ids + ':' + Log.Take();
        P.Close();
    end;

    local procedure OnPageNew(Edit: Boolean; UseKind: Boolean; FilterText: Text) R: Text
    var
        P: TestPage "XA R2 Page New";
        Ids: Text;
        Guard: Integer;
    begin
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        P.GoToKey(3);
        R := 'open=' + P.IdCtl.Value() + ':' + Log.Take();
        if UseKind then begin
            P.Filter.SetFilter(Kind, FilterText);
            R += ' set=' + Log.Take() + ' get=' + P.Filter.GetFilter(Kind);
        end else begin
            P.Filter.SetFilter(IsHist, FilterText);
            R += ' set=' + Log.Take() + ' get=' + P.Filter.GetFilter(IsHist);
        end;
        R += ' id=' + P.IdCtl.Value() + ':' + Log.Take();
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        R += ' ids=' + Ids + ':' + Log.Take();
        P.Close();
    end;

    local procedure OnNone(Edit: Boolean; UseKind: Boolean; FilterText: Text) R: Text
    var
        P: TestPage "XA R2 None";
        Ids: Text;
        Guard: Integer;
    begin
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        P.GoToKey(3);
        R := 'open=' + P.IdCtl.Value() + ':' + Log.Take();
        if UseKind then begin
            P.Filter.SetFilter(Kind, FilterText);
            R += ' set=' + Log.Take() + ' get=' + P.Filter.GetFilter(Kind);
        end else begin
            P.Filter.SetFilter(IsHist, FilterText);
            R += ' set=' + Log.Take() + ' get=' + P.Filter.GetFilter(IsHist);
        end;
        R += ' id=' + P.IdCtl.Value() + ':' + Log.Take();
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        R += ' ids=' + Ids + ':' + Log.Take();
        P.Close();
    end;

    local procedure OnNoneNew(Edit: Boolean; UseKind: Boolean; FilterText: Text) R: Text
    var
        P: TestPage "XA R2 None New";
        Ids: Text;
        Guard: Integer;
    begin
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        P.GoToKey(3);
        R := 'open=' + P.IdCtl.Value() + ':' + Log.Take();
        if UseKind then begin
            P.Filter.SetFilter(Kind, FilterText);
            R += ' set=' + Log.Take() + ' get=' + P.Filter.GetFilter(Kind);
        end else begin
            P.Filter.SetFilter(IsHist, FilterText);
            R += ' set=' + Log.Take() + ' get=' + P.Filter.GetFilter(IsHist);
        end;
        R += ' id=' + P.IdCtl.Value() + ':' + Log.Take();
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        R += ' ids=' + Ids + ':' + Log.Take();
        P.Close();
    end;

    local procedure OnExt(Edit: Boolean; UseKind: Boolean; FilterText: Text) R: Text
    var
        P: TestPage "XA R2 Ext";
        Ids: Text;
        Guard: Integer;
    begin
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        P.GoToKey(3);
        R := 'open=' + P.IdCtl.Value() + ':' + Log.Take();
        if UseKind then begin
            P.Filter.SetFilter(Kind, FilterText);
            R += ' set=' + Log.Take() + ' get=' + P.Filter.GetFilter(Kind);
        end else begin
            P.Filter.SetFilter(IsHist, FilterText);
            R += ' set=' + Log.Take() + ' get=' + P.Filter.GetFilter(IsHist);
        end;
        R += ' id=' + P.IdCtl.Value() + ':' + Log.Take();
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        R += ' ids=' + Ids + ':' + Log.Take();
        P.Close();
    end;

    local procedure OnExtNew(Edit: Boolean; UseKind: Boolean; FilterText: Text) R: Text
    var
        P: TestPage "XA R2 Ext New";
        Ids: Text;
        Guard: Integer;
    begin
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        P.GoToKey(3);
        R := 'open=' + P.IdCtl.Value() + ':' + Log.Take();
        if UseKind then begin
            P.Filter.SetFilter(Kind, FilterText);
            R += ' set=' + Log.Take() + ' get=' + P.Filter.GetFilter(Kind);
        end else begin
            P.Filter.SetFilter(IsHist, FilterText);
            R += ' set=' + Log.Take() + ' get=' + P.Filter.GetFilter(IsHist);
        end;
        R += ' id=' + P.IdCtl.Value() + ':' + Log.Take();
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        R += ' ids=' + Ids + ':' + Log.Take();
        P.Close();
    end;

    local procedure OnPlain(Edit: Boolean; UseKind: Boolean; FilterText: Text) R: Text
    var
        P: TestPage "XA R2 Plain";
        Ids: Text;
        Guard: Integer;
    begin
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        P.GoToKey(3);
        R := 'open=' + P.IdCtl.Value() + ':' + Log.Take();
        if UseKind then begin
            P.Filter.SetFilter(Kind, FilterText);
            R += ' set=' + Log.Take() + ' get=' + P.Filter.GetFilter(Kind);
        end else begin
            P.Filter.SetFilter(IsHist, FilterText);
            R += ' set=' + Log.Take() + ' get=' + P.Filter.GetFilter(IsHist);
        end;
        R += ' id=' + P.IdCtl.Value() + ':' + Log.Take();
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        R += ' ids=' + Ids + ':' + Log.Take();
        P.Close();
    end;

    local procedure OnPlainNew(Edit: Boolean; UseKind: Boolean; FilterText: Text) R: Text
    var
        P: TestPage "XA R2 Plain New";
        Ids: Text;
        Guard: Integer;
    begin
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        P.GoToKey(3);
        R := 'open=' + P.IdCtl.Value() + ':' + Log.Take();
        if UseKind then begin
            P.Filter.SetFilter(Kind, FilterText);
            R += ' set=' + Log.Take() + ' get=' + P.Filter.GetFilter(Kind);
        end else begin
            P.Filter.SetFilter(IsHist, FilterText);
            R += ' set=' + Log.Take() + ' get=' + P.Filter.GetFilter(IsHist);
        end;
        R += ' id=' + P.IdCtl.Value() + ':' + Log.Take();
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        R += ' ids=' + Ids + ':' + Log.Take();
        P.Close();
    end;

    // The other page's action, invoked: it calls Raise() and runs the host, which the test traps.
    local procedure Invoked(Caller: Text; UseKind: Boolean): Text
    begin
        exit('0[' + InvokedOne(Caller, UseKind, '=0') + '] 1[' + InvokedOne(Caller, UseKind, '=1') + ']');
    end;

    local procedure InvokedOne(Caller: Text; UseKind: Boolean; FilterText: Text) R: Text
    var
        P: TestPage "XA R2 Page";
        PExt: TestPage "XA R2 Ext";
        Launcher: TestPage "XA R2 Launcher";
        Countries: TestPage "Countries/Regions";
        Ids: Text;
        Guard: Integer;
    begin
        Log.Take();
        if Caller = 'page' then begin
            Launcher.OpenEdit();
            P.Trap();
            Launcher.CallPage.Invoke();
            R := 'call=' + Log.Take();
            P.Fill.Invoke();
            P.GoToKey(3);
            R += ' open=' + P.IdCtl.Value() + ':' + Log.Take();
            if UseKind then begin
                P.Filter.SetFilter(Kind, FilterText);
                R += ' set=' + Log.Take() + ' get=' + P.Filter.GetFilter(Kind);
            end else begin
                P.Filter.SetFilter(IsHist, FilterText);
                R += ' set=' + Log.Take() + ' get=' + P.Filter.GetFilter(IsHist);
            end;
            R += ' id=' + P.IdCtl.Value() + ':' + Log.Take();
            if P.First() then
                repeat
                    Ids += P.IdCtl.Value() + ',';
                    Guard += 1;
                until (Guard > 9) or not P.Next();
            P.Close();
            Launcher.Close();
        end else begin
            Countries.OpenEdit();
            PExt.Trap();
            Countries.XAR2CallExt.Invoke();
            R := 'call=' + Log.Take();
            PExt.Fill.Invoke();
            PExt.GoToKey(3);
            R += ' open=' + PExt.IdCtl.Value() + ':' + Log.Take();
            if UseKind then begin
                PExt.Filter.SetFilter(Kind, FilterText);
                R += ' set=' + Log.Take() + ' get=' + PExt.Filter.GetFilter(Kind);
            end else begin
                PExt.Filter.SetFilter(IsHist, FilterText);
                R += ' set=' + Log.Take() + ' get=' + PExt.Filter.GetFilter(IsHist);
            end;
            R += ' id=' + PExt.IdCtl.Value() + ':' + Log.Take();
            if PExt.First() then
                repeat
                    Ids += PExt.IdCtl.Value() + ',';
                    Guard += 1;
                until (Guard > 9) or not PExt.Next();
            PExt.Close();
            Countries.Close();
        end;
        R += ' ids=' + Ids + ':' + Log.Take();
    end;

    // The test method that is the caller of the "Test" hosts.
    [Test]
    procedure Caller_TestMethod_RaisesOnBothHosts()
    var
        Host: Page "XA R2 Test";
        HostNew: Page "XA R2 Test New";
    begin
        Log.Take();
        Host.Raise();
        HostNew.Raise();
        Check('sub;sub;', Log.Take());
    end;

    [Test]
    procedure Run_None_Bool()
    begin
        Check(Same('call= pre=/: ' + NoFilterTok), Run('none', false));
    end;

    [Test]
    procedure Run_None_Enum()
    begin
        Check(Same('call= pre=/: ' + NoFilterTok), Run('none', true));
    end;

    [Test]
    procedure Run_Noop_Bool()
    begin
        Check(Same('call= pre=/: ' + NoFilterTok), Run('noop', false));
    end;

    [Test]
    procedure Run_Noop_Enum()
    begin
        Check(Same('call= pre=/: ' + NoFilterTok), Run('noop', true));
    end;

    [Test]
    procedure Run_Raise_Bool()
    begin
        Check(Same('call=sub; pre=/: ' + NoFilterTok), Run('raise', false));
    end;

    [Test]
    procedure Run_Raise_Enum()
    begin
        Check(Same('call=sub; pre=/: ' + NoFilterTok), Run('raise', true));
    end;

    [Test]
    procedure Run_FillRec_Bool()
    begin
        Check(Same('call= pre=6/: ' + NoFilterTok), Run('fill', false));
    end;

    [Test]
    procedure Run_FillRec_Enum()
    begin
        Check(Same('call= pre=6/: ' + NoFilterTok), Run('fill', true));
    end;

    [Test]
    procedure Run_FilterOtherField_Bool()
    begin
        Check(Same('call= pre=/: open=3: set= get= id=2: ids=2,3,4,5,:'), Run('filterid', false));
    end;

    [Test]
    procedure Run_FilterOtherField_Enum()
    begin
        Check(Same('call= pre=/: open=3: set= get= id=2: ids=2,3,4,5,:'), Run('filterid', true));
    end;

    [Test]
    procedure Run_FilterSameField_Bool()
    begin
        Check(Same('call= pre=/: open=3: set= get=1 id=3: ids=3,6,:'), Run('filtersame', false));
    end;

    [Test]
    procedure Run_FilterSameField_Enum()
    begin
        Check(Same('call= pre=/: open=3: set= get=1 id=3: ids=3,6,:'), Run('filtersame', true));
    end;

    [Test]
    procedure Run_SetPageVar_Bool()
    begin
        Check(Same('call= pre=/set: ' + NoFilterTok), Run('setvar', false));
    end;

    [Test]
    procedure Run_SetPageVar_Enum()
    begin
        Check(Same('call= pre=/set: ' + NoFilterTok), Run('setvar', true));
    end;

    [Test]
    procedure Caller_Test_Edit_Bool()
    begin
        Check(Same(NoFilterTok), Open('test', true, false));
    end;

    [Test]
    procedure Caller_Test_Edit_Enum()
    begin
        Check(Same(NoFilterTok), Open('test', true, true));
    end;

    [Test]
    procedure Caller_Test_View_Bool()
    begin
        Check(Same(NoFilterTok), Open('test', false, false));
    end;

    [Test]
    procedure Caller_Test_View_Enum()
    begin
        Check(Same(NoFilterTok), Open('test', false, true));
    end;

    [Test]
    procedure Caller_TestNew_Edit_Bool()
    begin
        Check(Same(NoFilterNewTok), Open('testnew', true, false));
    end;

    [Test]
    procedure Caller_TestNew_Edit_Enum()
    begin
        Check(Same(NoFilterNewTok), Open('testnew', true, true));
    end;

    [Test]
    procedure Caller_TestNew_View_Bool()
    begin
        Check(Same(NoFilterNewTok), Open('testnew', false, false));
    end;

    [Test]
    procedure Caller_TestNew_View_Enum()
    begin
        Check(Same(NoFilterNewTok), Open('testnew', false, true));
    end;

    [Test]
    procedure Caller_Page_Edit_Bool()
    begin
        Check(Same(NoFilterTok), Open('page', true, false));
    end;

    [Test]
    procedure Caller_Page_Edit_Enum()
    begin
        Check(Same(NoFilterTok), Open('page', true, true));
    end;

    [Test]
    procedure Caller_Page_View_Bool()
    begin
        Check(Same(NoFilterTok), Open('page', false, false));
    end;

    [Test]
    procedure Caller_Page_View_Enum()
    begin
        Check(Same(NoFilterTok), Open('page', false, true));
    end;

    [Test]
    procedure Caller_PageNew_Edit_Bool()
    begin
        Check(Same(NoFilterNewTok), Open('pagenew', true, false));
    end;

    [Test]
    procedure Caller_PageNew_Edit_Enum()
    begin
        Check(Same(NoFilterNewTok), Open('pagenew', true, true));
    end;

    [Test]
    procedure Caller_PageNew_View_Bool()
    begin
        Check(Same(NoFilterNewTok), Open('pagenew', false, false));
    end;

    [Test]
    procedure Caller_PageNew_View_Enum()
    begin
        Check(Same(NoFilterNewTok), Open('pagenew', false, true));
    end;

    [Test]
    procedure Caller_None_Edit_Bool()
    begin
        Check(Same(NoFilterTok), Open('none', true, false));
    end;

    [Test]
    procedure Caller_None_Edit_Enum()
    begin
        Check(Same(NoFilterTok), Open('none', true, true));
    end;

    [Test]
    procedure Caller_None_View_Bool()
    begin
        Check(Same(NoFilterTok), Open('none', false, false));
    end;

    [Test]
    procedure Caller_None_View_Enum()
    begin
        Check(Same(NoFilterTok), Open('none', false, true));
    end;

    [Test]
    procedure Caller_NoneNew_Edit_Bool()
    begin
        Check(Same(NoFilterNewTok), Open('nonenew', true, false));
    end;

    [Test]
    procedure Caller_NoneNew_Edit_Enum()
    begin
        Check(Same(NoFilterNewTok), Open('nonenew', true, true));
    end;

    [Test]
    procedure Caller_NoneNew_View_Bool()
    begin
        Check(Same(NoFilterNewTok), Open('nonenew', false, false));
    end;

    [Test]
    procedure Caller_NoneNew_View_Enum()
    begin
        Check(Same(NoFilterNewTok), Open('nonenew', false, true));
    end;

    [Test]
    procedure Caller_ExtAction_Edit_Bool()
    begin
        Check(Same(NoFilterTok), Open('ext', true, false));
    end;

    [Test]
    procedure Caller_ExtAction_Edit_Enum()
    begin
        Check(Same(NoFilterTok), Open('ext', true, true));
    end;

    [Test]
    procedure Caller_ExtAction_View_Bool()
    begin
        Check(Same(NoFilterTok), Open('ext', false, false));
    end;

    [Test]
    procedure Caller_ExtAction_View_Enum()
    begin
        Check(Same(NoFilterTok), Open('ext', false, true));
    end;

    [Test]
    procedure Caller_ExtActionNew_Edit_Bool()
    begin
        Check(Same(NoFilterNewTok), Open('extnew', true, false));
    end;

    [Test]
    procedure Caller_ExtActionNew_Edit_Enum()
    begin
        Check(Same(NoFilterNewTok), Open('extnew', true, true));
    end;

    [Test]
    procedure Caller_ExtActionNew_View_Bool()
    begin
        Check(Same(NoFilterNewTok), Open('extnew', false, false));
    end;

    [Test]
    procedure Caller_ExtActionNew_View_Enum()
    begin
        Check(Same(NoFilterNewTok), Open('extnew', false, true));
    end;

    [Test]
    procedure Caller_Plain_Edit_Bool()
    begin
        Check(Same(NoFilterTok), Open('plain', true, false));
    end;

    [Test]
    procedure Caller_Plain_Edit_Enum()
    begin
        Check(Same(NoFilterTok), Open('plain', true, true));
    end;

    [Test]
    procedure Caller_Plain_View_Bool()
    begin
        Check(Same(NoFilterTok), Open('plain', false, false));
    end;

    [Test]
    procedure Caller_Plain_View_Enum()
    begin
        Check(Same(NoFilterTok), Open('plain', false, true));
    end;

    [Test]
    procedure Caller_PlainNew_Edit_Bool()
    begin
        Check(Same(NoFilterNewTok), Open('plainnew', true, false));
    end;

    [Test]
    procedure Caller_PlainNew_Edit_Enum()
    begin
        Check(Same(NoFilterNewTok), Open('plainnew', true, true));
    end;

    [Test]
    procedure Caller_PlainNew_View_Bool()
    begin
        Check(Same(NoFilterNewTok), Open('plainnew', false, false));
    end;

    [Test]
    procedure Caller_PlainNew_View_Enum()
    begin
        Check(Same(NoFilterNewTok), Open('plainnew', false, true));
    end;

    [Test]
    procedure Invoked_PageAction_Bool()
    begin
        Check(Same('call=sub; ' + NoFilterTok), Invoked('page', false));
    end;

    [Test]
    procedure Invoked_PageAction_Enum()
    begin
        Check(Same('call=sub; ' + NoFilterTok), Invoked('page', true));
    end;

    [Test]
    procedure Invoked_ExtAction_Bool()
    begin
        Check(Same('call=sub; ' + NoFilterTok), Invoked('ext', false));
    end;

    [Test]
    procedure Invoked_ExtAction_Enum()
    begin
        Check(Same('call=sub; ' + NoFilterTok), Invoked('ext', true));
    end;
}
