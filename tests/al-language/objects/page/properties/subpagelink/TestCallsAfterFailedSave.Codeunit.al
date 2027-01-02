// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-subpagelink-property
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160), the hosts and the log of "PGF Host Save Error Tests" (codeunit 56291), the tables and
//   the link log of "PGF Failed Link Beside Tests" (codeunit 56000)
// BC versions: 27.5+
//
// Area: every call of a test page after the save of a typed row failed, or OnModifyRecord answered it with false, on a Card and on a
//   Document that opened with a part whose SubPageLink value fails its validation (al-runner issue 7392). The matrix:
//   - the situation: the typed row (Note of the host, Descr of the part Quiet), how its save fails (Error, TestField, an empty Error, a
//     missing Get, a veto), the call that asked for it, and what was typed since;
//   - the call: on the host, on the part Lines with the refused value and on the part Quiet, for the page, a field, an action, the filter;
//   - the page: a TestPage, or the handler of a page that Page.Run or Page.RunModal opened.
// One cell is one row of a test: the number of rows of Quiet, the steps, and the result of each step and of Close, the same on both hosts.
// A result is answer{runs of OnModifyRecord}[stored rows, where they changed]. A raised error is ERR code/text, with the page's caption as <host>.
// Skipped: steps that end the test in BC with an exception of its own.
codeunit 56298 "PGF Calls After Failed Save"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        SaveLog: Codeunit "PGF Host Save Log";
        HandlerSteps: Text;
        HandlerResult: Text;
        StoredBefore: Text;
        OnCard: Boolean;


    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Card_Host_Error_LinesLast_PageRun_1()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Error_LinesLast_PageRun_1();
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Document_Host_Error_LinesLast_PageRun_1()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Error_LinesLast_PageRun_1();
        Observer.Verify();
    end;

    local procedure Host_Error_LinesLast_PageRun_1()
    begin
        CellPageRun(2, 'Note:=error|Lines.Last|Quiet:=ok|SomeAction.Invoke',
            '{} No{MOD(error,K1)} {} {QMOD(ok)}[n1 ok quiet] {}');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Card_Host_Error_LinesLast_PageRun_2()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Error_LinesLast_PageRun_2();
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Document_Host_Error_LinesLast_PageRun_2()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Error_LinesLast_PageRun_2();
        Observer.Verify();
    end;

    local procedure Host_Error_LinesLast_PageRun_2()
    begin
        CellPageRun(2, 'Note:=error|Lines.Last|Quiet.FindFirstField(Quiet.Descr quiet)',
            '{} No{MOD(error,K1)} Yes{} {}');
        CellPageRun(2, 'Note:=error|Lines.Last|Quiet.LineAction.Invoke',
            '{} No{MOD(error,K1)} {ACTION} {}');
        CellPageRun(2, 'Note:=error|Lines.Last|Quiet:=ok|Quiet.FindFirstField(Quiet.Descr quiet)',
            '{} No{MOD(error,K1)} {} Yes{QMOD(ok)}[n1 ok quiet] {}');
        CellPageRun(2, 'Note:=error|Lines.Last|Quiet:=ok|Quiet.LineAction.Invoke',
            '{} No{MOD(error,K1)} {} {QMOD(ok) ACTION}[n1 ok quiet] {}');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Card_Host_Error_QuietLast_PageRun()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Error_QuietLast_PageRun();
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Document_Host_Error_QuietLast_PageRun()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Error_QuietLast_PageRun();
        Observer.Verify();
    end;

    local procedure Host_Error_QuietLast_PageRun()
    begin
        CellPageRun(2, 'Note:=error|Quiet.Last|SomeAction.Invoke',
            '{} Yes{MOD(error,K1)} {} {}');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Card_Host_TestField_LinesLast_PageRun_1()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_TestField_LinesLast_PageRun_1();
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Document_Host_TestField_LinesLast_PageRun_1()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_TestField_LinesLast_PageRun_1();
        Observer.Verify();
    end;

    local procedure Host_TestField_LinesLast_PageRun_1()
    begin
        CellPageRun(2, 'Note:=testfield|Lines.Last|Note:=ok|Lines.Last|SomeAction.Invoke',
            '{} No{MOD(testfield,K1)} {} No{} {} {MOD(ok,K1)}[ok quiet quiet]');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Card_Host_TestField_LinesLast_PageRun_2()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_TestField_LinesLast_PageRun_2();
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Document_Host_TestField_LinesLast_PageRun_2()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_TestField_LinesLast_PageRun_2();
        Observer.Verify();
    end;

    local procedure Host_TestField_LinesLast_PageRun_2()
    begin
        CellPageRun(2, 'Note:=testfield|Lines.Last|Note:=ok|Quiet.FindFirstField(Quiet.Descr quiet)',
            '{} No{MOD(testfield,K1)} {} Yes{} {MOD(ok,K1)}[ok quiet quiet]');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Card_Host_Veto_HostGoToKey_PageRun_1()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Veto_HostGoToKey_PageRun_1();
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Document_Host_Veto_HostGoToKey_PageRun_1()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Veto_HostGoToKey_PageRun_1();
        Observer.Verify();
    end;

    local procedure Host_Veto_HostGoToKey_PageRun_1()
    begin
        CellPageRun(2, 'Note:=veto|GoToKey(H1)|SomeAction.Invoke',
            '{} Yes{MOD(veto,K1)} {} {}');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Card_Host_Veto_HostGoToKey_PageRun_2()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Veto_HostGoToKey_PageRun_2();
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Document_Host_Veto_HostGoToKey_PageRun_2()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Veto_HostGoToKey_PageRun_2();
        Observer.Verify();
    end;

    local procedure Host_Veto_HostGoToKey_PageRun_2()
    begin
        CellPageRun(2, 'Note:=veto|GoToKey(H1)|Quiet.LineAction.Invoke',
            '{} Yes{MOD(veto,K1)} {ACTION} {}');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Card_Host_Veto_QuietLast_PageRun()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Veto_QuietLast_PageRun();
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Document_Host_Veto_QuietLast_PageRun()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Veto_QuietLast_PageRun();
        Observer.Verify();
    end;

    local procedure Host_Veto_QuietLast_PageRun()
    begin
        CellPageRun(2, 'Note:=veto|Quiet.Last|Quiet.FindFirstField(Quiet.Descr quiet)',
            '{} Yes{MOD(veto,K1)} Yes{} {}');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Card_Line_Error_LinesLast_PageRun_1()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Error_LinesLast_PageRun_1();
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Document_Line_Error_LinesLast_PageRun_1()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Error_LinesLast_PageRun_1();
        Observer.Verify();
    end;

    local procedure Line_Error_LinesLast_PageRun_1()
    begin
        CellPageRun(2, 'Quiet:=error|Lines.Last|Quiet.FindNextField(Quiet.Descr quiet)|Quiet.Row|Quiet:=fine|Lines.Last',
            '{} No{QMOD(error)} No{} error{} {} No{} {}');
        CellPageRun(2, 'Quiet:=error|Lines.Last|Quiet.FindPreviousField(Quiet.Descr quiet)|Quiet.Row|Quiet:=fine|Lines.Last',
            '{} No{QMOD(error)} No{} error{} {} No{} {}');
        CellPageRun(2, 'Quiet:=error|Lines.Last|Quiet.First|Quiet.Row|Quiet:=fine|Lines.Last',
            '{} No{QMOD(error)} Yes{} error{} {} No{} {}');
        CellPageRun(2, 'Quiet:=error|Lines.Last|Quiet.Last|Quiet.Row|Quiet:=fine|Lines.Last',
            '{} No{QMOD(error)} Yes{} error{} {} No{} {}');
        CellPageRun(2, 'Quiet:=error|Lines.Last|Quiet.Next|SomeAction.Invoke',
            '{} No{QMOD(error)} No{} {} {}');
        CellPageRun(2, 'Quiet:=error|Lines.Last|Quiet.Previous|Quiet.Row|Quiet:=fine|Lines.Last',
            '{} No{QMOD(error)} No{} error{} {} No{} {}');
        CellPageRun(2, 'Quiet:=error|Lines.Last|Note:=ok|SomeAction.Invoke',
            '{} No{QMOD(error)} {} {} {MOD(ok,K1)}[ok quiet quiet]');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Card_Line_Error_LinesLast_PageRun_2()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Error_LinesLast_PageRun_2();
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Document_Line_Error_LinesLast_PageRun_2()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Error_LinesLast_PageRun_2();
        Observer.Verify();
    end;

    local procedure Line_Error_LinesLast_PageRun_2()
    begin
        CellPageRun(2, 'Quiet:=error|Lines.Last|Quiet.GoToKey(H1 10000)|Quiet.Row|Quiet:=fine|Lines.Last',
            '{} No{QMOD(error)} Yes{} error{} {} No{} {}');
        CellPageRun(2, 'Quiet:=error|Lines.Last|Quiet.GoToKey(H1 99) unused|Quiet.Row|Quiet:=fine|Lines.Last',
            '{} No{QMOD(error)} ERR TestRowNotFound/The row does not exist on the TestPage.{} error{} {} No{} {}');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Card_Line_Error_QuietFilter_PageRun()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Error_QuietFilter_PageRun();
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Document_Line_Error_QuietFilter_PageRun()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Error_QuietFilter_PageRun();
        Observer.Verify();
    end;

    local procedure Line_Error_QuietFilter_PageRun()
    begin
        CellPageRun(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|SomeAction.Invoke',
            '{} {QMOD(error)} {} {}');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Card_Line_Error_QuietCall_PageRun_1()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Error_QuietCall_PageRun_1();
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Document_Line_Error_QuietCall_PageRun_1()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Error_QuietCall_PageRun_1();
        Observer.Verify();
    end;

    local procedure Line_Error_QuietCall_PageRun_1()
    begin
        CellPageRun(2, 'Quiet:=error|Quiet.FindNextField(Quiet.Descr quiet)|Quiet.Row|Quiet:=fine|Lines.Last',
            '{} No{QMOD(error)} error{} {} No{} {}');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Card_Line_Error_QuietCall_PageRun_2()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Error_QuietCall_PageRun_2();
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Document_Line_Error_QuietCall_PageRun_2()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Error_QuietCall_PageRun_2();
        Observer.Verify();
    end;

    local procedure Line_Error_QuietCall_PageRun_2()
    begin
        CellPageRun(2, 'Quiet:=error|Quiet.GoToKey(H1 20000)|Quiet.Row|Quiet:=fine|Lines.Last',
            '{} No{QMOD(error)} error{} {} No{} {}');
        CellPageRun(2, 'Quiet:=error|Quiet.GoToKey(H1 99) unused|Quiet.Row|Quiet:=fine|Lines.Last',
            '{} ERR TestRowNotFound/The row does not exist on the TestPage.{QMOD(error)} error{} {} No{} {}');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Card_Line_Error_QuietNext_PageRun()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Error_QuietNext_PageRun();
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Document_Line_Error_QuietNext_PageRun()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Error_QuietNext_PageRun();
        Observer.Verify();
    end;

    local procedure Line_Error_QuietNext_PageRun()
    begin
        CellPageRun(2, 'Quiet:=error|Quiet.Next|Quiet.Row|Quiet:=fine|Lines.Last',
            '{} No{QMOD(error)} error{} {} No{} {}');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Card_Line_TestField_LinesLast_PageRun_1()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_TestField_LinesLast_PageRun_1();
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Document_Line_TestField_LinesLast_PageRun_1()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_TestField_LinesLast_PageRun_1();
        Observer.Verify();
    end;

    local procedure Line_TestField_LinesLast_PageRun_1()
    begin
        CellPageRun(2, 'Quiet:=testfield|Lines.Last|Quiet:=ok|Quiet.Next|SomeAction.Invoke',
            '{} No{QMOD(testfield)} {} Yes{QMOD(ok)}[n1 ok quiet] {} {}');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Card_Line_TestField_LinesLast_PageRun_2()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_TestField_LinesLast_PageRun_2();
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Document_Line_TestField_LinesLast_PageRun_2()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_TestField_LinesLast_PageRun_2();
        Observer.Verify();
    end;

    local procedure Line_TestField_LinesLast_PageRun_2()
    begin
        CellPageRun(2, 'Quiet:=testfield|Lines.Last|Quiet:=ok|Lines.Last|Quiet.FindFirstField(Quiet.Descr quiet)',
            '{} No{QMOD(testfield)} {} No{} Yes{QMOD(ok)}[n1 ok quiet] {}');
        CellPageRun(2, 'Quiet:=testfield|Lines.Last|Quiet:=ok|Lines.Last|Quiet.LineAction.Invoke',
            '{} No{QMOD(testfield)} {} No{} {QMOD(ok) ACTION}[n1 ok quiet] {}');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Card_Line_TestField_QuietFilter_PageRun()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_TestField_QuietFilter_PageRun();
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Document_Line_TestField_QuietFilter_PageRun()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_TestField_QuietFilter_PageRun();
        Observer.Verify();
    end;

    local procedure Line_TestField_QuietFilter_PageRun()
    begin
        CellPageRun(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet:=ok|Lines.Last|SomeAction.Invoke',
            '{} {QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] {} {}');
        CellPageRun(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet:=ok|Lines.Last|Quiet.LineAction.Invoke',
            '{} {QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] {ACTION} {}');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Card_Line_TestField_QuietNext_PageRun()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_TestField_QuietNext_PageRun();
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Document_Line_TestField_QuietNext_PageRun()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_TestField_QuietNext_PageRun();
        Observer.Verify();
    end;

    local procedure Line_TestField_QuietNext_PageRun()
    begin
        CellPageRun(2, 'Quiet:=testfield|Quiet.Next|Quiet:=ok|Lines.Last|Quiet.FindFirstField(Quiet.Descr quiet)',
            '{} No{QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] Yes{} {}');
        CellPageRun(2, 'Quiet:=testfield|Quiet.Next|Quiet:=ok|Lines.Last|Quiet.LineAction.Invoke',
            '{} No{QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] {ACTION} {}');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Card_Line_Veto_LinesLast_PageRun()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Veto_LinesLast_PageRun();
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Document_Line_Veto_LinesLast_PageRun()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Veto_LinesLast_PageRun();
        Observer.Verify();
    end;

    local procedure Line_Veto_LinesLast_PageRun()
    begin
        CellPageRun(2, 'Quiet:=veto|Lines.Last|Quiet.FindFirstField(Quiet.Descr quiet)',
            '{} No{QMOD(veto)} Yes{} {}');
        CellPageRun(2, 'Quiet:=veto|Lines.Last|Quiet.Next|Quiet.LineAction.Invoke',
            '{} No{QMOD(veto)} Yes{} {ACTION} {}');
        CellPageRun(2, 'Quiet:=veto|Lines.Last|Quiet.LineAction.Invoke',
            '{} No{QMOD(veto)} {ACTION} {}');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Card_Line_Veto_QuietFilter_PageRun()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Veto_QuietFilter_PageRun();
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Document_Line_Veto_QuietFilter_PageRun()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Veto_QuietFilter_PageRun();
        Observer.Verify();
    end;

    local procedure Line_Veto_QuietFilter_PageRun()
    begin
        CellPageRun(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|SomeAction.Invoke',
            '{} {QMOD(veto)} {} {}');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Card_Line_Veto_QuietNext_PageRun()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Veto_QuietNext_PageRun();
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure Document_Line_Veto_QuietNext_PageRun()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Veto_QuietNext_PageRun();
        Observer.Verify();
    end;

    local procedure Line_Veto_QuietNext_PageRun()
    begin
        CellPageRun(2, 'Quiet:=veto|Quiet.Next|Quiet.FindFirstField(Quiet.Descr quiet)',
            '{} Yes{QMOD(veto)} Yes{} {}');
    end;

    [Test]
    [HandlerFunctions('CardModalHandler')]
    procedure Card_Host_Error_LinesLast_RunModal()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Error_LinesLast_RunModal();
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DocumentModalHandler')]
    procedure Document_Host_Error_LinesLast_RunModal()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Error_LinesLast_RunModal();
        Observer.Verify();
    end;

    local procedure Host_Error_LinesLast_RunModal()
    begin
        CellRunModal(2, 'Note:=error|Lines.Last|GoToKey(H1)|Quiet.Row',
            '{} No{MOD(error,K1)} Yes{} quiet{} {}');
        CellRunModal(2, 'Note:=error|Lines.Last|Last|Quiet.Row',
            '{} No{MOD(error,K1)} Yes{} quiet{} {}');
        CellRunModal(2, 'Note:=error|Lines.Last|Lines.Last|Quiet.Row',
            '{} No{MOD(error,K1)} No{} quiet{} {}');
    end;

    [Test]
    [HandlerFunctions('CardModalHandler')]
    procedure Card_Host_Veto_LinesLast_RunModal()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Veto_LinesLast_RunModal();
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DocumentModalHandler')]
    procedure Document_Host_Veto_LinesLast_RunModal()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Veto_LinesLast_RunModal();
        Observer.Verify();
    end;

    local procedure Host_Veto_LinesLast_RunModal()
    begin
        CellRunModal(2, 'Note:=veto|Lines.Last|GoToKey(H1)|Quiet.Row',
            '{} No{MOD(veto,K1)} Yes{} quiet{} {}');
        CellRunModal(2, 'Note:=veto|Lines.Last|Lines.Last|Quiet.Row',
            '{} No{MOD(veto,K1)} No{} quiet{} {}');
    end;

    [Test]
    [HandlerFunctions('CardModalHandler')]
    procedure Card_Line_Error_LinesLast_RunModal_1()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Error_LinesLast_RunModal_1();
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DocumentModalHandler')]
    procedure Document_Line_Error_LinesLast_RunModal_1()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Error_LinesLast_RunModal_1();
        Observer.Verify();
    end;

    local procedure Line_Error_LinesLast_RunModal_1()
    begin
        CellRunModal(2, 'Quiet:=error|Lines.Last|Quiet.FindPreviousField(Quiet.Descr zz) unused|Quiet.Row|Quiet:=fine|Lines.Last',
            '{} No{QMOD(error)} {} error{} {} No{} {}');
    end;

    [Test]
    [HandlerFunctions('CardModalHandler')]
    procedure Card_Line_Error_LinesLast_RunModal_2()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Error_LinesLast_RunModal_2();
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DocumentModalHandler')]
    procedure Document_Line_Error_LinesLast_RunModal_2()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Error_LinesLast_RunModal_2();
        Observer.Verify();
    end;

    local procedure Line_Error_LinesLast_RunModal_2()
    begin
        CellRunModal(2, 'Quiet:=error|Lines.Last|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Row|Quiet:=fine|Lines.Last',
            '{} No{QMOD(error)} {} error{} {} No{} {}');
    end;

    [Test]
    [HandlerFunctions('CardModalHandler')]
    procedure Card_Line_TestField_LinesLast_RunModal_1()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_TestField_LinesLast_RunModal_1();
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DocumentModalHandler')]
    procedure Document_Line_TestField_LinesLast_RunModal_1()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_TestField_LinesLast_RunModal_1();
        Observer.Verify();
    end;

    local procedure Line_TestField_LinesLast_RunModal_1()
    begin
        CellRunModal(2, 'Quiet:=testfield|Lines.Last|Quiet.FindNextField(Quiet.Descr quiet)|Quiet.Row|Quiet:=fine|Lines.Last',
            '{} No{QMOD(testfield)} No{QMOD(testfield)} testfield{} {} No{} {QMOD(fine)}[n1 fine quiet]');
        CellRunModal(2, 'Quiet:=testfield|Lines.Last|Quiet.FindPreviousField(Quiet.Descr zz) unused|Quiet.Row|Quiet:=fine|Lines.Last',
            '{} No{QMOD(testfield)} {} testfield{} {} No{} {QMOD(fine)}[n1 fine quiet]');
        CellRunModal(2, 'Quiet:=testfield|Lines.Last|Quiet.First|Quiet.Row|Quiet:=fine|Lines.Last',
            '{} No{QMOD(testfield)} Yes{} testfield{} {} No{} {QMOD(fine)}[n1 fine quiet]');
        CellRunModal(2, 'Quiet:=testfield|Lines.Last|Quiet.Last|Quiet.Row|Quiet:=fine|Lines.Last',
            '{} No{QMOD(testfield)} Yes{QMOD(testfield)} testfield{} {} No{} {QMOD(fine)}[n1 fine quiet]');
        CellRunModal(2, 'Quiet:=testfield|Lines.Last|Quiet.Next|Quiet.Row|Quiet:=fine|Lines.Last',
            '{} No{QMOD(testfield)} No{QMOD(testfield)} testfield{} {} No{} {QMOD(fine)}[n1 fine quiet]');
        CellRunModal(2, 'Quiet:=testfield|Lines.Last|Quiet.Previous|Quiet.Row|Quiet:=fine|Lines.Last',
            '{} No{QMOD(testfield)} No{} testfield{} {} No{} {QMOD(fine)}[n1 fine quiet]');
    end;

    [Test]
    [HandlerFunctions('CardModalHandler')]
    procedure Card_Line_TestField_LinesLast_RunModal_2()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_TestField_LinesLast_RunModal_2();
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DocumentModalHandler')]
    procedure Document_Line_TestField_LinesLast_RunModal_2()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_TestField_LinesLast_RunModal_2();
        Observer.Verify();
    end;

    local procedure Line_TestField_LinesLast_RunModal_2()
    begin
        CellRunModal(2, 'Quiet:=testfield|Lines.Last|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Row|Quiet:=fine|Lines.Last',
            '{} No{QMOD(testfield)} {QMOD(testfield)} testfield{} {} No{} {QMOD(fine)}[n1 fine quiet]');
        CellRunModal(2, 'Quiet:=testfield|Lines.Last|Quiet.GoToKey(H1 20000)|Quiet.Row|Quiet:=fine|Lines.Last',
            '{} No{QMOD(testfield)} No{QMOD(testfield)} testfield{} {} No{} {QMOD(fine)}[n1 fine quiet]');
    end;

    [Test]
    [HandlerFunctions('CardModalHandler')]
    procedure Card_Line_TestField_QuietFilter_RunModal()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_TestField_QuietFilter_RunModal();
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DocumentModalHandler')]
    procedure Document_Line_TestField_QuietFilter_RunModal()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_TestField_QuietFilter_RunModal();
        Observer.Verify();
    end;

    local procedure Line_TestField_QuietFilter_RunModal()
    begin
        CellRunModal(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Row|Quiet:=fine|Lines.Last',
            '{} {QMOD(testfield)} testfield{} {} No{QMOD(fine)}[n1 fine quiet] {}');
    end;

    [Test]
    [HandlerFunctions('CardModalHandler')]
    procedure Card_Line_TestField_QuietLast_RunModal()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_TestField_QuietLast_RunModal();
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DocumentModalHandler')]
    procedure Document_Line_TestField_QuietLast_RunModal()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_TestField_QuietLast_RunModal();
        Observer.Verify();
    end;

    local procedure Line_TestField_QuietLast_RunModal()
    begin
        CellRunModal(2, 'Quiet:=testfield|Quiet.Last|Quiet.Row|Quiet:=fine|Lines.Last',
            '{} Yes{QMOD(testfield)} testfield{} {} No{QMOD(fine)}[n1 fine quiet] {}');
    end;

    [Test]
    [HandlerFunctions('CardModalHandler')]
    procedure Card_Line_Veto_LinesLast_RunModal_1()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Veto_LinesLast_RunModal_1();
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DocumentModalHandler')]
    procedure Document_Line_Veto_LinesLast_RunModal_1()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Veto_LinesLast_RunModal_1();
        Observer.Verify();
    end;

    local procedure Line_Veto_LinesLast_RunModal_1()
    begin
        CellRunModal(2, 'Quiet:=veto|Lines.Last|Quiet.First|Quiet.Row|Quiet:=fine|Lines.Last',
            '{} No{QMOD(veto)} Yes{} veto{} {} No{} {QMOD(fine)}[n1 fine quiet]');
        CellRunModal(2, 'Quiet:=veto|Lines.Last|Quiet.Last|Quiet.Row|Quiet:=fine|Lines.Last',
            '{} No{QMOD(veto)} Yes{} quiet{} {} No{} {QMOD(fine)}[n1 quiet fine]');
        CellRunModal(2, 'Quiet:=veto|Lines.Last|Quiet.Previous|Quiet.Row|Quiet:=fine|Lines.Last',
            '{} No{QMOD(veto)} No{} veto{} {} No{} {QMOD(fine)}[n1 fine quiet]');
    end;

    [Test]
    [HandlerFunctions('CardModalHandler')]
    procedure Card_Line_Veto_LinesLast_RunModal_2()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Veto_LinesLast_RunModal_2();
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DocumentModalHandler')]
    procedure Document_Line_Veto_LinesLast_RunModal_2()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Veto_LinesLast_RunModal_2();
        Observer.Verify();
    end;

    local procedure Line_Veto_LinesLast_RunModal_2()
    begin
        CellRunModal(2, 'Quiet:=veto|Lines.Last|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Row|Quiet:=fine|Lines.Last',
            '{} No{QMOD(veto)} {} quiet{} {} No{} {QMOD(fine)}[n1 quiet fine]');
        CellRunModal(2, 'Quiet:=veto|Lines.Last|Quiet.FindNextField(Quiet.Descr quiet)|Quiet.Row|Quiet:=fine|Lines.Last',
            '{} No{QMOD(veto)} Yes{} quiet{} {} No{} {QMOD(fine)}[n1 quiet fine]');
    end;

    [Test]
    [HandlerFunctions('CardModalHandler')]
    procedure Card_Line_Veto_QuietCall_RunModal()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Veto_QuietCall_RunModal();
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DocumentModalHandler')]
    procedure Document_Line_Veto_QuietCall_RunModal()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Veto_QuietCall_RunModal();
        Observer.Verify();
    end;

    local procedure Line_Veto_QuietCall_RunModal()
    begin
        CellRunModal(2, 'Quiet:=veto|Quiet.FindNextField(Quiet.Descr quiet)|Quiet.Row|Quiet:=fine|Lines.Last',
            '{} Yes{QMOD(veto)} quiet{} {} No{QMOD(fine)}[n1 quiet fine] {}');
        CellRunModal(2, 'Quiet:=veto|Quiet.GoToKey(H1 20000)|Quiet.Row|Quiet:=fine|Lines.Last',
            '{} Yes{QMOD(veto)} quiet{} {} No{QMOD(fine)}[n1 quiet fine] {}');
    end;

    [Test]
    [HandlerFunctions('CardModalHandler')]
    procedure Card_Line_Veto_QuietLast_RunModal()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Veto_QuietLast_RunModal();
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DocumentModalHandler')]
    procedure Document_Line_Veto_QuietLast_RunModal()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Veto_QuietLast_RunModal();
        Observer.Verify();
    end;

    local procedure Line_Veto_QuietLast_RunModal()
    begin
        CellRunModal(2, 'Quiet:=veto|Quiet.Last|Quiet.Row|Quiet:=fine|Lines.Last',
            '{} Yes{QMOD(veto)} quiet{} {} No{QMOD(fine)}[n1 quiet fine] {}');
    end;

    [Test]
    procedure Card_Host_Empty_HostCall()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Empty_HostCall();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_Empty_HostCall()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Empty_HostCall();
        Observer.Verify();
    end;

    local procedure Host_Empty_HostCall()
    begin
        Cell(1, 'Note:=empty|Filter.SetFilter(Code H1)|Note:=fine|Lines.Last',
            '{} {MOD(empty,K1)} {} No{MOD(fine,K1)}[fine quiet] {}');
    end;

    [Test]
    procedure Card_Host_Empty_LinesLast()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Empty_LinesLast();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_Empty_LinesLast()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Empty_LinesLast();
        Observer.Verify();
    end;

    local procedure Host_Empty_LinesLast()
    begin
        Cell(1, 'Note:=empty|Lines.Last|Filter.SetFilter(Code H1)|Note:=fine|Lines.Last',
            '{} No{MOD(empty,K1)} {MOD(empty,K1)} {} No{} {MOD(fine,K1)}[fine quiet]');
        Cell(1, 'Note:=empty|Lines.Last|Note.Value',
            '{} No{MOD(empty,K1)} empty{} {MOD(empty,K1)}');
        Cell(1, 'Note:=empty|Lines.Last|Quiet.First',
            '{} No{MOD(empty,K1)} Yes{} {MOD(empty,K1)}');
        Cell(1, 'Note:=empty|Lines.Last|Quiet.Next',
            '{} No{MOD(empty,K1)} No{} {MOD(empty,K1)}');
        Cell(2, 'Note:=empty|Lines.Last|Quiet:=fine|Quiet.Next|Quiet:=fine|Lines.Last',
            '{} No{MOD(empty,K1)} {} Yes{QMOD(fine)}[n1 fine quiet] {} No{} {MOD(empty,K1)}');
    end;

    [Test]
    procedure Card_Host_Empty_LinesCall_1()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Empty_LinesCall_1();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_Empty_LinesCall_1()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Empty_LinesCall_1();
        Observer.Verify();
    end;

    local procedure Host_Empty_LinesCall_1()
    begin
        Cell(1, 'Note:=empty|Lines.New',
            '{} ERR DB:ClientInsertDenied/New method failed because Insert is not allowed. Page = PGF {MOD(empty,K1)} {MOD(empty,K1)}');
        Cell(1, 'Note:=empty|Lines.Next',
            '{} No{MOD(empty,K1)} {MOD(empty,K1)}');
        Cell(1, 'Note:=empty|Lines.Descr.SetValue(x)|Quiet.Last',
            '{} ERR TestRowNotFound/The row does not exist on the TestPage.{MOD(empty,K1)} Yes{} {MOD(empty,K1)}');
    end;

    [Test]
    procedure Card_Host_Empty_LinesCall_2()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Empty_LinesCall_2();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_Empty_LinesCall_2()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Empty_LinesCall_2();
        Observer.Verify();
    end;

    local procedure Host_Empty_LinesCall_2()
    begin
        Cell(1, 'Note:=empty|Lines.Descr.SetValue(x)|Quiet.Descr.Activate',
            '{} ERR TestRowNotFound/The row does not exist on the TestPage.{MOD(empty,K1)} {} {MOD(empty,K1)}');
    end;

    [Test]
    procedure Card_Host_Empty_QuietCall_1()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Empty_QuietCall_1();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_Empty_QuietCall_1()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Empty_QuietCall_1();
        Observer.Verify();
    end;

    local procedure Host_Empty_QuietCall_1()
    begin
        Cell(1, 'Note:=empty|Quiet.First',
            '{} Yes{MOD(empty,K1)} {MOD(empty,K1)}');
        Cell(1, 'Note:=empty|Quiet.New',
            '{} ERR DB:ClientInsertDenied/New method failed because Insert is not allowed. Page = PGF {MOD(empty,K1)} {MOD(empty,K1)}');
        Cell(1, 'Note:=empty|Quiet.Descr.SetValue(x)|Lines.Descr.SetValue(x)',
            '{} {MOD(empty,K1)} ERR TestRowNotFound/The row does not exist on the TestPage.{}[n1 x] {MOD(empty,K1)}');
        Cell(1, 'Note:=empty|Quiet.Descr.SetValue(x)|Quiet.Last',
            '{} {MOD(empty,K1)} Yes{} {MOD(empty,K1)}');
        Cell(1, 'Note:=empty|Quiet.Descr.SetValue(x)|Quiet.Descr.SetValue(x)',
            '{} {MOD(empty,K1)} {} {MOD(empty,K1)}');
        Cell(1, 'Note:=empty|Quiet.Descr.SetValue(x)|Note:=fine|Lines.Descr.SetValue(x)',
            '{} {MOD(empty,K1)} {}[n1 x] ERR TestRowNotFound/The row does not exist on the TestPage.{MOD(fine,K1)}[fine x] {}');
    end;

    [Test]
    procedure Card_Host_Empty_QuietCall_2()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Empty_QuietCall_2();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_Empty_QuietCall_2()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Empty_QuietCall_2();
        Observer.Verify();
    end;

    local procedure Host_Empty_QuietCall_2()
    begin
        Cell(1, 'Note:=empty|Quiet.Descr.Activate|Cancel.Invoke',
            '{} {MOD(empty,K1)} ERR TestActionNotFound/The built-in action = Cancel is not found on the page.{} {MOD(empty,K1)}');
        Cell(1, 'Note:=empty|Quiet.Descr.Activate|GoToKey(H1)',
            '{} {MOD(empty,K1)} Yes{MOD(empty,K1)} {MOD(empty,K1)}');
        Cell(1, 'Note:=empty|Quiet.Descr.Activate|Filter.SetCurrentKey(Code)',
            '{} {MOD(empty,K1)} {MOD(empty,K1)} {MOD(empty,K1)}');
        Cell(1, 'Note:=empty|Quiet.Descr.Activate|Quiet.Descr.SetValue(x)|OK.Invoke',
            '{} {MOD(empty,K1)} {} {MOD(empty,K1) MOD(empty,K1)}[n1 x] {MOD(empty,K1)}');
        Cell(1, 'Note:=empty|Quiet.Descr.Caption|Quiet.Visible',
            '{} Descr{MOD(empty,K1)} Yes{} {MOD(empty,K1)}');
        Cell(1, 'Note:=empty|Quiet.Descr.SetValue(x)|Quiet.Descr.Activate',
            '{} {MOD(empty,K1)} {} {MOD(empty,K1)}');
    end;

    [Test]
    procedure Card_Host_Empty_QuietNext()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Empty_QuietNext();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_Empty_QuietNext()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Empty_QuietNext();
        Observer.Verify();
    end;

    local procedure Host_Empty_QuietNext()
    begin
        Cell(1, 'Note:=empty|Quiet.Next',
            '{} No{MOD(empty,K1)} {MOD(empty,K1)}');
    end;

    [Test]
    procedure Card_Host_Empty_Typed()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Empty_Typed();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_Empty_Typed()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Empty_Typed();
        Observer.Verify();
    end;

    local procedure Host_Empty_Typed()
    begin
        Cell(1, 'Note:=empty|Quiet:=ok|Filter.SetFilter(Code H1)',
            '{} {MOD(empty,K1)} {MOD(empty,K1)} {MOD(empty,K1)}');
        Cell(1, 'Note:=empty|Quiet:=ok|GoToKey(H1)',
            '{} {MOD(empty,K1)} Yes{MOD(empty,K1)} {MOD(empty,K1)}');
    end;

    [Test]
    procedure Card_Host_Error_LinesLast_1()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Error_LinesLast_1();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_Error_LinesLast_1()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Error_LinesLast_1();
        Observer.Verify();
    end;

    local procedure Host_Error_LinesLast_1()
    begin
        Cell(1, 'Note:=error|Lines.Last|SomeAction.Invoke',
            '{} No{MOD(error,K1)} {} {}');
        Cell(1, 'Note:=error|Lines.Last|Quiet.First',
            '{} No{MOD(error,K1)} Yes{} {}');
        Cell(1, 'Note:=error|Lines.Last|Quiet.Next',
            '{} No{MOD(error,K1)} No{} {}');
        Cell(2, 'Note:=error|Lines.Last|Quiet:=ok|SomeAction.Invoke|Quiet.Row|Lines.Last',
            '{} No{MOD(error,K1)} {} {QMOD(ok)}[n1 ok quiet] ok{} No{} {}');
        Cell(2, 'Note:=error|Lines.Last|Quiet:=ok|FindFirstField(Note n1)|Quiet.Row|Lines.Last',
            '{} No{MOD(error,K1)} {} No{} ok{} No{} {}');
        Cell(2, 'Note:=error|Lines.Last|Quiet:=ok|FindNextField(Note n1)|Quiet.Row|Lines.Last',
            '{} No{MOD(error,K1)} {} No{} ok{} No{} {}');
        Cell(2, 'Note:=error|Lines.Last|Quiet:=ok|FindPreviousField(Note n1)|Quiet.Row|Lines.Last',
            '{} No{MOD(error,K1)} {} No{} ok{} No{} {}');
        Cell(2, 'Note:=error|Lines.Last|Quiet:=ok|First|Quiet.Row|Lines.Last',
            '{} No{MOD(error,K1)} {} Yes{} ok{} No{} {}');
        Cell(2, 'Note:=error|Lines.Last|Quiet:=ok|Last|Quiet.Row|Lines.Last',
            '{} No{MOD(error,K1)} {} Yes{} ok{} No{} {}');
        Cell(2, 'Note:=error|Lines.Last|Quiet:=ok|Previous|Quiet.Row|Lines.Last',
            '{} No{MOD(error,K1)} {} No{} ok{} No{} {}');
    end;

    [Test]
    procedure Card_Host_Error_LinesLast_2()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Error_LinesLast_2();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_Error_LinesLast_2()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Error_LinesLast_2();
        Observer.Verify();
    end;

    local procedure Host_Error_LinesLast_2()
    begin
        Cell(2, 'Note:=error|Lines.Last|Quiet:=ok|Lines.First|Quiet.Row|Lines.Last',
            '{} No{MOD(error,K1)} {} No{} ok{} No{} {}');
        Cell(2, 'Note:=error|Lines.Last|Quiet:=ok|Lines.New|Quiet.Row|Lines.Last',
            '{} No{MOD(error,K1)} {} ERR DB:ClientInsertDenied/New method failed because Insert is not allowed. Page = PGF {} ok{} No{} {}');
        Cell(2, 'Note:=error|Lines.Last|Quiet:=ok|Lines.Next|Quiet.Row|Lines.Last',
            '{} No{MOD(error,K1)} {} No{} ok{} No{} {}');
        Cell(2, 'Note:=error|Lines.Last|Quiet:=ok|Lines.Previous|Quiet.Row|Lines.Last',
            '{} No{MOD(error,K1)} {} No{} ok{} No{} {}');
        Cell(2, 'Note:=error|Lines.Last|Quiet:=ok|Quiet.FindPreviousField(Quiet.Descr quiet)|Quiet.Row|Lines.Last',
            '{} No{MOD(error,K1)} {} No{} ok{} No{} {}');
        Cell(2, 'Note:=error|Lines.Last|Quiet:=ok|Quiet.FindPreviousField(Quiet.Descr quiet) unused|Quiet.Row|Lines.Last',
            '{} No{MOD(error,K1)} {} {} ok{} No{} {}');
        Cell(2, 'Note:=error|Lines.Last|Quiet:=ok|Quiet.First|Quiet.Row|Lines.Last',
            '{} No{MOD(error,K1)} {} Yes{} ok{} No{} {}');
        Cell(2, 'Note:=error|Lines.Last|Quiet:=ok|Quiet.New|Quiet.Row|Lines.Last',
            '{} No{MOD(error,K1)} {} ERR DB:ClientInsertDenied/New method failed because Insert is not allowed. Page = PGF {} ok{} No{} {}');
        Cell(2, 'Note:=error|Lines.Last|Quiet:=ok|Quiet.Next|Quiet.Row|Lines.Last',
            '{} No{MOD(error,K1)} {} Yes{QMOD(ok)}[n1 ok quiet] quiet{} No{} {}');
        Cell(2, 'Note:=error|Lines.Last|Quiet:=ok|Quiet.Previous|Quiet.Row|Lines.Last',
            '{} No{MOD(error,K1)} {} No{} ok{} No{} {}');
    end;

    [Test]
    procedure Card_Host_Error_LinesLast_3()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Error_LinesLast_3();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_Error_LinesLast_3()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Error_LinesLast_3();
        Observer.Verify();
    end;

    local procedure Host_Error_LinesLast_3()
    begin
        Cell(1, 'Note:=error|Lines.Last|Quiet.Filter.SetFilter(Descr quiet)',
            '{} No{MOD(error,K1)} {} {}');
        Cell(2, 'Note:=error|Lines.Last|Quiet:=ok|SomeAction.Enabled|Note.AsInteger|Note.AssertEquals(n1)|Filter.CurrentKey|Note.Caption|Note.Editable|Note.Enabled|Note.ValidationErrorCount|Filter.GetFilter(Code)|Caption|Editable|Note.Value|Note.Visible|Lines.Descr.Editable|Lines.Descr.Value|Quiet.Descr.AsInteger|Quiet.Descr.AssertEquals(quiet)|Quiet.Descr.Caption|Quiet.Descr.Editable|Quiet.Descr.Enabled|Quiet.Descr.Visible|Quiet.Descr.ShowMandatory|Quiet.Caption|Quiet.Editable|Quiet.Enabled|Quiet.ValidationErrorCount|Quiet.Visible|Quiet.Row|Lines.Last',
            '{} No{MOD(error,K1)} {} Yes{} ERR Argument/Invalid Conversion. Source: String, Destination: NavInteger.{} ERR TestAssertEquals/AssertEquals for Field: Note Expected = ''n1'', Actual = ''erro{} Code{} Note{} No{} Yes{} 0{} {} <host> - H1{} Yes{} error{} Yes{} No{} {} ERR Argument/Invalid Conversion. Source: String, Destination: NavInteger.{} ERR TestAssertEquals/AssertEquals for Field: Descr Expected = ''quiet'', Actual = ''{} Descr{} No{} Yes{} Yes{} No{} PGF Quiet Save Part{} Yes{} Yes{} 0{} Yes{} ok{} No{} {}');
        Cell(2, 'Note:=error|Lines.Last|Quiet:=ok|Filter.Ascending(false)|Quiet.Row|Lines.Last',
            '{} No{MOD(error,K1)} {} {} ok{} No{} {}');
        Cell(2, 'Note:=error|Lines.Last|Quiet:=ok|Filter.SetCurrentKey(Code)|Quiet.Row|Lines.Last',
            '{} No{MOD(error,K1)} {} {} ok{} No{} {}');
        Cell(2, 'Note:=error|Lines.Last|Quiet:=ok|Quiet.Filter.SetFilter(Line No. )|Quiet.Row|Lines.Last',
            '{} No{MOD(error,K1)} {} {QMOD(ok)}[n1 ok quiet] ok{} No{} {}');
        Cell(2, 'Note:=error|Lines.Last|Quiet:=ok|Quiet.FindFirstField(Quiet.Descr quiet)|Quiet.Row|Lines.Last',
            '{} No{MOD(error,K1)} {} Yes{QMOD(ok)}[n1 ok quiet] quiet{} No{} {}');
        Cell(2, 'Note:=error|Lines.Last|Quiet:=ok|Quiet.FindNextField(Quiet.Descr quiet)|Quiet.Row|Lines.Last',
            '{} No{MOD(error,K1)} {} Yes{QMOD(ok)}[n1 ok quiet] quiet{} No{} {}');
        Cell(2, 'Note:=error|Lines.Last|Quiet:=ok|Quiet.FindNextField(Quiet.Descr quiet) unused|Quiet.Row|Lines.Last',
            '{} No{MOD(error,K1)} {} {QMOD(ok)}[n1 ok quiet] quiet{} No{} {}');
        Cell(2, 'Note:=error|Lines.Last|Quiet:=ok|Quiet.GoToKey(H1 10000)|Quiet.Row|Lines.Last',
            '{} No{MOD(error,K1)} {} Yes{} ok{} No{} {}');
        Cell(2, 'Note:=error|Lines.Last|Quiet:=ok|Quiet.GoToKey(H1 99) unused|Quiet.Row|Lines.Last',
            '{} No{MOD(error,K1)} {} ERR TestRowNotFound/The row does not exist on the TestPage.{QMOD(ok)}[n1 ok quiet] ok{} No{} {}');
    end;

    [Test]
    procedure Card_Host_Error_LinesLast_4()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Error_LinesLast_4();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_Error_LinesLast_4()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Error_LinesLast_4();
        Observer.Verify();
    end;

    local procedure Host_Error_LinesLast_4()
    begin
        Cell(2, 'Note:=error|Lines.Last|Quiet:=ok|Quiet.LineAction.Invoke|Quiet.Row|Lines.Last',
            '{} No{MOD(error,K1)} {} {QMOD(ok) ACTION}[n1 ok quiet] ok{} No{} {}');
        Cell(2, 'Note:=error|Lines.Last|Quiet:=ok|Quiet.GoToRecord(10000)|Quiet.Row|Lines.Last',
            '{} No{MOD(error,K1)} {} Yes{} ok{} No{} {}');
        Cell(2, 'Note:=error|Lines.Last|Quiet:=ok|Quiet.GoToRecord(20000) unused|Quiet.Row|Lines.Last',
            '{} No{MOD(error,K1)} {} {QMOD(ok)}[n1 ok quiet] quiet{} No{} {}');
    end;

    [Test]
    procedure Card_Host_Error_LinesCall_1()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Error_LinesCall_1();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_Error_LinesCall_1()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Error_LinesCall_1();
        Observer.Verify();
    end;

    local procedure Host_Error_LinesCall_1()
    begin
        Cell(1, 'Note:=error|Lines.Descr.SetValue(x)|Note:=fine|Lines.Descr.SetValue(x)',
            '{} ERR TestRowNotFound/The row does not exist on the TestPage.{MOD(error,K1)} {} ERR TestRowNotFound/The row does not exist on the TestPage.{} {}');
    end;

    [Test]
    procedure Card_Host_Error_LinesCall_2()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Error_LinesCall_2();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_Error_LinesCall_2()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Error_LinesCall_2();
        Observer.Verify();
    end;

    local procedure Host_Error_LinesCall_2()
    begin
        Cell(1, 'Note:=error|Lines.Descr.SetValue(x)|Quiet.Descr.Activate',
            '{} ERR TestRowNotFound/The row does not exist on the TestPage.{MOD(error,K1)} {} {}');
    end;

    [Test]
    procedure Card_Host_Error_QuietCall_1()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Error_QuietCall_1();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_Error_QuietCall_1()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Error_QuietCall_1();
        Observer.Verify();
    end;

    local procedure Host_Error_QuietCall_1()
    begin
        Cell(1, 'Note:=error|Quiet.Descr.SetValue(x)|Next',
            '{} {MOD(error,K1)} No{} {}');
        Cell(1, 'Note:=error|Quiet.Descr.SetValue(x)|Lines.Descr.SetValue(x)',
            '{} {MOD(error,K1)} ERR TestRowNotFound/The row does not exist on the TestPage.{}[n1 x] {}');
        Cell(1, 'Note:=error|Quiet.Descr.SetValue(x)|Quiet.Last',
            '{} {MOD(error,K1)} Yes{} {}');
        Cell(1, 'Note:=error|Quiet.Descr.SetValue(x)|Quiet.Descr.SetValue(x)',
            '{} {MOD(error,K1)} {} {}');
        Cell(1, 'Note:=error|Quiet.Descr.SetValue(x)|Note:=fine|Quiet.Last',
            '{} {MOD(error,K1)} {}[n1 x] Yes{} {}');
    end;

    [Test]
    procedure Card_Host_Error_QuietCall_2()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Error_QuietCall_2();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_Error_QuietCall_2()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Error_QuietCall_2();
        Observer.Verify();
    end;

    local procedure Host_Error_QuietCall_2()
    begin
        Cell(1, 'Note:=error|Quiet.Filter.SetFilter(Descr quiet)',
            '{} {MOD(error,K1)} {}');
        Cell(1, 'Note:=error|Quiet.Descr.SetValue(x)|Quiet.Descr.Activate',
            '{} {MOD(error,K1)} {} {}');
    end;

    [Test]
    procedure Card_Host_Error_Typed()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Error_Typed();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_Error_Typed()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Error_Typed();
        Observer.Verify();
    end;

    local procedure Host_Error_Typed()
    begin
        Cell(1, 'Note:=error|Quiet:=empty|Lines.Last',
            '{} {MOD(error,K1)} No{QMOD(empty)} {}');
        Cell(1, 'Note:=error|Quiet:=error|Lines.Last',
            '{} {MOD(error,K1)} No{QMOD(error)} {}');
        Cell(1, 'Note:=error|Quiet:=veto|Lines.Last',
            '{} {MOD(error,K1)} No{QMOD(veto)} {}');
    end;

    [Test]
    procedure Card_Host_Get_HostCall_1()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Get_HostCall_1();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_Get_HostCall_1()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Get_HostCall_1();
        Observer.Verify();
    end;

    local procedure Host_Get_HostCall_1()
    begin
        Cell(1, 'Note:=get|Filter.SetFilter(Code H1)|Note:=fine|Lines.Last',
            '{} {MOD(get,K1)} {} No{} {}');
        Cell(1, 'Note:=get|OK.Invoke|OK.Invoke',
            '{} {MOD(get,K1)} {} {}');
    end;

    [Test]
    procedure Card_Host_Get_HostCall_2()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Get_HostCall_2();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_Get_HostCall_2()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Get_HostCall_2();
        Observer.Verify();
    end;

    local procedure Host_Get_HostCall_2()
    begin
        Cell(1, 'Note:=get|Filter.Ascending(false)',
            '{} {MOD(get,K1)} {}');
        Cell(1, 'Note:=get|Filter.SetCurrentKey(Code)',
            '{} {MOD(get,K1)} {}');
    end;

    [Test]
    procedure Card_Host_Get_LinesLast()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Get_LinesLast();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_Get_LinesLast()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Get_LinesLast();
        Observer.Verify();
    end;

    local procedure Host_Get_LinesLast()
    begin
        Cell(1, 'Note:=get|Lines.Last|Note.Value',
            '{} No{MOD(get,K1)} get{} {}');
    end;

    [Test]
    procedure Card_Host_Get_QuietCall_1()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Get_QuietCall_1();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_Get_QuietCall_1()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Get_QuietCall_1();
        Observer.Verify();
    end;

    local procedure Host_Get_QuietCall_1()
    begin
        Cell(1, 'Note:=get|Quiet.Descr.Value := x',
            '{} {MOD(get,K1)} {}');
    end;

    [Test]
    procedure Card_Host_Get_QuietCall_2()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Get_QuietCall_2();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_Get_QuietCall_2()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Get_QuietCall_2();
        Observer.Verify();
    end;

    local procedure Host_Get_QuietCall_2()
    begin
        Cell(1, 'Note:=get|Quiet.Descr.Activate|Cancel.Invoke',
            '{} {MOD(get,K1)} ERR TestActionNotFound/The built-in action = Cancel is not found on the page.{} {}');
        Cell(1, 'Note:=get|Quiet.Descr.Activate|Filter.SetFilter(Code H1)',
            '{} {MOD(get,K1)} {} {}');
        Cell(1, 'Note:=get|Quiet.Descr.Activate|First',
            '{} {MOD(get,K1)} Yes{} {}');
        Cell(1, 'Note:=get|Quiet.Descr.Activate|GoToKey(H1)',
            '{} {MOD(get,K1)} Yes{} {}');
        Cell(1, 'Note:=get|Quiet.Descr.Activate|Filter.SetCurrentKey(Code)',
            '{} {MOD(get,K1)} {} {}');
        Cell(1, 'Note:=get|Quiet.Descr.Activate|Last',
            '{} {MOD(get,K1)} Yes{} {}');
        Cell(1, 'Note:=get|Quiet.Descr.Activate|Next',
            '{} {MOD(get,K1)} No{} {}');
        Cell(1, 'Note:=get|Quiet.Descr.Activate|Previous',
            '{} {MOD(get,K1)} No{} {}');
    end;

    [Test]
    procedure Card_Host_Get_Typed()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Get_Typed();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_Get_Typed()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Get_Typed();
        Observer.Verify();
    end;

    local procedure Host_Get_Typed()
    begin
        Cell(1, 'Note:=get|Quiet:=ok|Filter.SetFilter(Code H1)',
            '{} {MOD(get,K1)} {} {}');
        Cell(1, 'Note:=get|Quiet:=ok|GoToKey(H1)',
            '{} {MOD(get,K1)} Yes{} {}');
        Cell(1, 'Note:=get|Quiet:=ok|OK.Invoke',
            '{} {MOD(get,K1)} {QMOD(ok)}[n1 ok] {}');
    end;

    [Test]
    procedure Card_Host_TestField_Typed()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_TestField_Typed();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_TestField_Typed()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_TestField_Typed();
        Observer.Verify();
    end;

    local procedure Host_TestField_Typed()
    begin
        Cell(1, 'Note:=testfield|Quiet:=empty|Lines.Last',
            '{} {MOD(testfield,K1)} No{QMOD(empty)} {MOD(testfield,K1)}');
        Cell(1, 'Note:=testfield|Quiet:=error|Lines.Last',
            '{} {MOD(testfield,K1)} No{QMOD(error)} {MOD(testfield,K1)}');
        Cell(1, 'Note:=testfield|Quiet:=veto|Lines.Last',
            '{} {MOD(testfield,K1)} No{QMOD(veto)} {MOD(testfield,K1)}');
    end;

    [Test]
    procedure Card_Host_Veto_Close()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Veto_Close();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_Veto_Close()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Veto_Close();
        Observer.Verify();
    end;

    local procedure Host_Veto_Close()
    begin
        Cell(1, 'Note:=veto',
            '{} {MOD(veto,K1)}');
    end;

    [Test]
    procedure Card_Host_Veto_HostCall()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Veto_HostCall();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_Veto_HostCall()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Veto_HostCall();
        Observer.Verify();
    end;

    local procedure Host_Veto_HostCall()
    begin
        Cell(1, 'Note:=veto|Filter.SetFilter(Code H1)',
            '{} {MOD(veto,K1)} {}');
        Cell(1, 'Note:=veto|First',
            '{} Yes{MOD(veto,K1)} {}');
        Cell(1, 'Note:=veto|OK.Invoke',
            '{} {MOD(veto,K1)} ERR TestPageNotOpened/The TestPage is not open.{}');
        Cell(1, 'Note:=veto|Previous',
            '{} No{MOD(veto,K1)} {}');
    end;

    [Test]
    procedure Card_Host_Veto_LinesLast_1()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Veto_LinesLast_1();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_Veto_LinesLast_1()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Veto_LinesLast_1();
        Observer.Verify();
    end;

    local procedure Host_Veto_LinesLast_1()
    begin
        Cell(1, 'Note:=veto|Lines.Last|First',
            '{} No{MOD(veto,K1)} Yes{} {}');
        Cell(1, 'Note:=veto|Lines.Last|GoToKey(H1)',
            '{} No{MOD(veto,K1)} Yes{} {}');
        Cell(1, 'Note:=veto|Lines.Last|Previous',
            '{} No{MOD(veto,K1)} No{} {}');
        Cell(1, 'Note:=veto|Lines.Last|Note.Value',
            '{} No{MOD(veto,K1)} veto{} {}');
        Cell(1, 'Note:=veto|Lines.Last|Quiet.First',
            '{} No{MOD(veto,K1)} Yes{} {}');
        Cell(1, 'Note:=veto|Lines.Last|Quiet.Next',
            '{} No{MOD(veto,K1)} No{} {}');
        Cell(2, 'Note:=veto|Lines.Last|Quiet:=fine|Quiet.Next|Quiet:=fine|Lines.Last',
            '{} No{MOD(veto,K1)} {} Yes{QMOD(fine)}[n1 fine quiet] {} No{} {QMOD(fine)}[n1 fine fine]');
    end;

    [Test]
    procedure Card_Host_Veto_LinesLast_2()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Veto_LinesLast_2();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_Veto_LinesLast_2()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Veto_LinesLast_2();
        Observer.Verify();
    end;

    local procedure Host_Veto_LinesLast_2()
    begin
        Cell(1, 'Note:=veto|Lines.Last|Cancel.Invoke',
            '{} No{MOD(veto,K1)} ERR TestActionNotFound/The built-in action = Cancel is not found on the page.{} {}');
        Cell(2, 'Note:=veto|Lines.Last|Note:=ok|Lines.Last|Quiet.Filter.SetFilter(Line No. )|Quiet.Row|Lines.Last',
            '{} No{MOD(veto,K1)} {} No{} {} quiet{} No{} {MOD(ok,K1)}[ok quiet quiet]');
    end;

    [Test]
    procedure Card_Host_Veto_LinesCall_1()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Veto_LinesCall_1();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_Veto_LinesCall_1()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Veto_LinesCall_1();
        Observer.Verify();
    end;

    local procedure Host_Veto_LinesCall_1()
    begin
        Cell(1, 'Note:=veto|Lines.New',
            '{} ERR DB:ClientInsertDenied/New method failed because Insert is not allowed. Page = PGF {MOD(veto,K1)} {}');
        Cell(1, 'Note:=veto|Lines.Next',
            '{} No{MOD(veto,K1)} {}');
        Cell(1, 'Note:=veto|Lines.Descr.SetValue(x)|Lines.Descr.SetValue(x)',
            '{} ERR TestRowNotFound/The row does not exist on the TestPage.{MOD(veto,K1)} ERR TestRowNotFound/The row does not exist on the TestPage.{} {}');
    end;

    [Test]
    procedure Card_Host_Veto_LinesCall_2()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Veto_LinesCall_2();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_Veto_LinesCall_2()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Veto_LinesCall_2();
        Observer.Verify();
    end;

    local procedure Host_Veto_LinesCall_2()
    begin
        Cell(1, 'Note:=veto|Lines.Descr.SetValue(x)|Quiet.Descr.Activate',
            '{} ERR TestRowNotFound/The row does not exist on the TestPage.{MOD(veto,K1)} {} {}');
    end;

    [Test]
    procedure Card_Host_Veto_QuietCall_1()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Veto_QuietCall_1();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_Veto_QuietCall_1()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Veto_QuietCall_1();
        Observer.Verify();
    end;

    local procedure Host_Veto_QuietCall_1()
    begin
        Cell(1, 'Note:=veto|Quiet.First',
            '{} Yes{MOD(veto,K1)} {}');
        Cell(1, 'Note:=veto|Quiet.New',
            '{} ERR DB:ClientInsertDenied/New method failed because Insert is not allowed. Page = PGF {MOD(veto,K1)} {}');
        Cell(1, 'Note:=veto|Quiet.Descr.SetValue(x)|Lines.Descr.SetValue(x)',
            '{} {MOD(veto,K1)} ERR TestRowNotFound/The row does not exist on the TestPage.{}[n1 x] {}');
        Cell(1, 'Note:=veto|Quiet.Descr.SetValue(x)|Quiet.Last',
            '{} {MOD(veto,K1)} Yes{} {}[n1 x]');
        Cell(1, 'Note:=veto|Quiet.Descr.SetValue(x)|Quiet.Descr.SetValue(x)',
            '{} {MOD(veto,K1)} {} {}[n1 x]');
        Cell(1, 'Note:=veto|Quiet.Descr.SetValue(x)|Note:=fine|Quiet.Last',
            '{} {MOD(veto,K1)} {}[n1 x] Yes{} {MOD(fine,K1)}[fine x]');
        Cell(1, 'Note:=veto|Quiet.Descr.Value := x',
            '{} {MOD(veto,K1)} {}[n1 x]');
    end;

    [Test]
    procedure Card_Host_Veto_QuietCall_2()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Veto_QuietCall_2();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_Veto_QuietCall_2()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Veto_QuietCall_2();
        Observer.Verify();
    end;

    local procedure Host_Veto_QuietCall_2()
    begin
        Cell(1, 'Note:=veto|Quiet.Descr.Activate|Quiet.Descr.SetValue(x)|OK.Invoke',
            '{} {MOD(veto,K1)} {} {}[n1 x] ERR TestPageNotOpened/The TestPage is not open.{}');
        Cell(1, 'Note:=veto|Quiet.Descr.Caption|Quiet.Visible',
            '{} Descr{MOD(veto,K1)} Yes{} {}');
        Cell(1, 'Note:=veto|Quiet.Filter.SetFilter(Descr quiet)',
            '{} {MOD(veto,K1)} {}');
        Cell(1, 'Note:=veto|Quiet.Descr.SetValue(x)|Quiet.Descr.Activate',
            '{} {MOD(veto,K1)} {} {}[n1 x]');
    end;

    [Test]
    procedure Card_Host_Veto_QuietNext()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Veto_QuietNext();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_Veto_QuietNext()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Veto_QuietNext();
        Observer.Verify();
    end;

    local procedure Host_Veto_QuietNext()
    begin
        Cell(1, 'Note:=veto|Quiet.Next',
            '{} No{MOD(veto,K1)} {}');
    end;

    [Test]
    procedure Card_Line_Empty_LinesLast_1()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Empty_LinesLast_1();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Empty_LinesLast_1()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Empty_LinesLast_1();
        Observer.Verify();
    end;

    local procedure Line_Empty_LinesLast_1()
    begin
        Cell(1, 'Quiet:=empty|Lines.Last|GoToKey(H1)',
            '{} No{QMOD(empty)} Yes{} {QMOD(empty)}');
        Cell(1, 'Quiet:=empty|Lines.Last|OK.Invoke',
            '{} No{QMOD(empty)} {QMOD(empty)} {QMOD(empty)}');
        Cell(1, 'Quiet:=empty|Lines.Last|Lines.Descr.SetValue(x)',
            '{} No{QMOD(empty)} ERR TestRowNotFound/The row does not exist on the TestPage.{} {QMOD(empty)}');
        Cell(1, 'Quiet:=empty|Lines.Last|Quiet.Last',
            '{} No{QMOD(empty)} Yes{} {QMOD(empty)}');
        Cell(2, 'Quiet:=empty|Lines.Last|Quiet.New|Quiet:=fine',
            '{} No{QMOD(empty)} ERR DB:ClientInsertDenied/New method failed because Insert is not allowed. Page = PGF {} {} {QMOD(fine)}[n1 fine quiet]');
        Cell(2, 'Quiet:=empty|Lines.Last|Quiet.Next|Quiet.First|Quiet:=fine',
            '{} No{QMOD(empty)} No{QMOD(empty)} Yes{} {} {QMOD(fine)}[n1 fine quiet]');
        Cell(2, 'Quiet:=empty|Lines.Last|Quiet.Next|Quiet:=fine|GoToKey(H1)',
            '{} No{QMOD(empty)} No{QMOD(empty)} {} Yes{} {QMOD(fine)}[n1 fine quiet]');
    end;

    [Test]
    procedure Card_Line_Empty_LinesLast_2()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Empty_LinesLast_2();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Empty_LinesLast_2()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Empty_LinesLast_2();
        Observer.Verify();
    end;

    local procedure Line_Empty_LinesLast_2()
    begin
        Cell(2, 'Quiet:=empty|Lines.Last|Quiet.Next|Quiet:=fine|OK.Invoke',
            '{} No{QMOD(empty)} No{QMOD(empty)} {} {QMOD(fine)}[n1 fine quiet] ERR TestPageNotOpened/The TestPage is not open.{}');
    end;

    [Test]
    procedure Card_Line_Error_Close()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Error_Close();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Error_Close()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Error_Close();
        Observer.Verify();
    end;

    local procedure Line_Error_Close()
    begin
        Cell(1, 'Quiet:=error',
            '{} {QMOD(error)}');
    end;

    [Test]
    procedure Card_Line_Error_HostCall()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Error_HostCall();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Error_HostCall()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Error_HostCall();
        Observer.Verify();
    end;

    local procedure Line_Error_HostCall()
    begin
        Cell(1, 'Quiet:=error|OK.Invoke',
            '{} {QMOD(error)} {}');
    end;

    [Test]
    procedure Card_Line_Error_LinesLast_1()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Error_LinesLast_1();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Error_LinesLast_1()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Error_LinesLast_1();
        Observer.Verify();
    end;

    local procedure Line_Error_LinesLast_1()
    begin
        Cell(1, 'Quiet:=error|Lines.Last|GoToKey(H1)',
            '{} No{QMOD(error)} Yes{} {}');
        Cell(1, 'Quiet:=error|Lines.Last|Last',
            '{} No{QMOD(error)} Yes{} {}');
        Cell(1, 'Quiet:=error|Lines.Last|Lines.Descr.SetValue(x)',
            '{} No{QMOD(error)} ERR TestRowNotFound/The row does not exist on the TestPage.{} {}');
        Cell(1, 'Quiet:=error|Lines.Last|Quiet.Last',
            '{} No{QMOD(error)} Yes{} {}');
        Cell(2, 'Quiet:=error|Lines.Last|SomeAction.Invoke|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} {} error{} No{} {}');
        Cell(2, 'Quiet:=error|Lines.Last|First|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} Yes{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Lines.Last|OK.Invoke|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} {} error{} No{} {}');
        Cell(2, 'Quiet:=error|Lines.Last|Previous|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} No{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Lines.Last|Lines.First|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} No{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Lines.Last|Lines.New|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} ERR DB:ClientInsertDenied/New method failed because Insert is not allowed. Page = PGF {} error{} No{} {}');
    end;

    [Test]
    procedure Card_Line_Error_LinesLast_2()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Error_LinesLast_2();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Error_LinesLast_2()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Error_LinesLast_2();
        Observer.Verify();
    end;

    local procedure Line_Error_LinesLast_2()
    begin
        Cell(2, 'Quiet:=error|Lines.Last|Lines.Next|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} No{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Lines.Last|Lines.Previous|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} No{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Lines.Last|Quiet.FindNextField(Quiet.Descr quiet)|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} No{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Lines.Last|Quiet.FindNextField(Quiet.Descr quiet) unused|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} {} error{} No{} {}');
        Cell(2, 'Quiet:=error|Lines.Last|Quiet.FindPreviousField(Quiet.Descr quiet)|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} No{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Lines.Last|Quiet.FindPreviousField(Quiet.Descr quiet) unused|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} {} error{} No{} {}');
        Cell(2, 'Quiet:=error|Lines.Last|Quiet.First|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} Yes{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Lines.Last|Quiet.New|Quiet:=fine',
            '{} No{QMOD(error)} ERR DB:ClientInsertDenied/New method failed because Insert is not allowed. Page = PGF {} {} {}');
        Cell(2, 'Quiet:=error|Lines.Last|Quiet.Previous|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} No{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Lines.Last|Note:=ok|SomeAction.Invoke|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} {} {} error{} No{} {MOD(ok,K1)}[ok quiet quiet]');
    end;

    [Test]
    procedure Card_Line_Error_LinesLast_3()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Error_LinesLast_3();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Error_LinesLast_3()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Error_LinesLast_3();
        Observer.Verify();
    end;

    local procedure Line_Error_LinesLast_3()
    begin
        Cell(2, 'Quiet:=error|Lines.Last|Note:=ok|Filter.SetFilter(Code H1)|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} {} {MOD(ok,K1)}[ok quiet quiet] error{} No{} {}');
        Cell(2, 'Quiet:=error|Lines.Last|Note:=ok|First|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} {} Yes{MOD(ok,K1)}[ok quiet quiet] error{} No{} {}');
        Cell(2, 'Quiet:=error|Lines.Last|Note:=ok|GoToKey(H1)|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} {} Yes{MOD(ok,K1)}[ok quiet quiet] error{} No{} {}');
        Cell(2, 'Quiet:=error|Lines.Last|Note:=ok|Previous|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} {} No{MOD(ok,K1)}[ok quiet quiet] error{} No{} {}');
        Cell(2, 'Quiet:=error|Lines.Last|Note:=ok|Lines.First|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} {} No{} error{} No{} {MOD(ok,K1)}[ok quiet quiet]');
        Cell(2, 'Quiet:=error|Lines.Last|Note:=ok|Lines.New|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} {} ERR DB:ClientInsertDenied/New method failed because Insert is not allowed. Page = PGF {} error{} No{} {MOD(ok,K1)}[ok quiet quiet]');
        Cell(2, 'Quiet:=error|Lines.Last|Note:=ok|Lines.Next|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} {} No{} error{} No{} {MOD(ok,K1)}[ok quiet quiet]');
        Cell(2, 'Quiet:=error|Lines.Last|Note:=ok|Lines.Previous|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} {} No{} error{} No{} {MOD(ok,K1)}[ok quiet quiet]');
        Cell(2, 'Quiet:=error|Lines.Last|Note:=ok|Lines.Descr.SetValue(x)|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} {} ERR TestRowNotFound/The row does not exist on the TestPage.{MOD(ok,K1)}[ok quiet quiet] error{} No{} {}');
        Cell(2, 'Quiet:=error|Lines.Last|Note:=ok|Quiet.FindNextField(Quiet.Descr quiet)|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} {} No{} error{} No{} {MOD(ok,K1)}[ok quiet quiet]');
    end;

    [Test]
    procedure Card_Line_Error_LinesLast_4()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Error_LinesLast_4();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Error_LinesLast_4()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Error_LinesLast_4();
        Observer.Verify();
    end;

    local procedure Line_Error_LinesLast_4()
    begin
        Cell(2, 'Quiet:=error|Lines.Last|Note:=ok|Quiet.FindNextField(Quiet.Descr quiet) unused|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} {} {} error{} No{} {MOD(ok,K1)}[ok quiet quiet]');
        Cell(2, 'Quiet:=error|Lines.Last|Note:=ok|Quiet.FindPreviousField(Quiet.Descr quiet)|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} {} No{} error{} No{} {MOD(ok,K1)}[ok quiet quiet]');
        Cell(2, 'Quiet:=error|Lines.Last|Note:=ok|Quiet.FindPreviousField(Quiet.Descr quiet) unused|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} {} {} error{} No{} {MOD(ok,K1)}[ok quiet quiet]');
        Cell(2, 'Quiet:=error|Lines.Last|Note:=ok|Quiet.First|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} {} Yes{} error{} No{} {MOD(ok,K1)}[ok quiet quiet]');
        Cell(2, 'Quiet:=error|Lines.Last|Note:=ok|Quiet.Last|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} {} Yes{} error{} No{} {MOD(ok,K1)}[ok quiet quiet]');
        Cell(2, 'Quiet:=error|Lines.Last|Note:=ok|Quiet.New|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} {} ERR DB:ClientInsertDenied/New method failed because Insert is not allowed. Page = PGF {} error{} No{} {MOD(ok,K1)}[ok quiet quiet]');
        Cell(2, 'Quiet:=error|Lines.Last|Note:=ok|Quiet.Next|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} {} No{} error{} No{} {MOD(ok,K1)}[ok quiet quiet]');
        Cell(2, 'Quiet:=error|Lines.Last|Note:=ok|Quiet.Previous|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} {} No{} error{} No{} {MOD(ok,K1)}[ok quiet quiet]');
        Cell(2, 'Quiet:=error|Lines.Last|Note:=ok|Note:=fine|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} {} {} error{} No{} {MOD(fine,K1)}[fine quiet quiet]');
    end;

    [Test]
    procedure Card_Line_Error_LinesLast_5()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Error_LinesLast_5();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Error_LinesLast_5()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Error_LinesLast_5();
        Observer.Verify();
    end;

    local procedure Line_Error_LinesLast_5()
    begin
        Cell(2, 'Quiet:=error|Lines.Last|SomeAction.Enabled|Note.AsInteger|Note.AssertEquals(n1)|Filter.CurrentKey|Note.Caption|Note.Editable|Note.Enabled|Note.ValidationErrorCount|Filter.Ascending|Filter.GetFilter(Code)|Caption|Editable|Note.Value|Note.Visible|Lines.Descr.Editable|Lines.Descr.Value|Quiet.Descr.AsInteger|Quiet.Descr.AssertEquals(quiet)|Quiet.Filter.CurrentKey|Quiet.Descr.Caption|Quiet.Descr.Editable|Quiet.Descr.Enabled|Quiet.Descr.Visible|Quiet.Filter.GetFilter(Line No.)|Quiet.Descr.ShowMandatory|Quiet.LineAction.Enabled|Quiet.Caption|Quiet.Editable|Quiet.Enabled|Quiet.Visible|Quiet.Descr.ValidationErrorCount|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} Yes{} ERR Argument/Invalid Conversion. Source: String, Destination: NavInteger.{} {} Code{} Note{} No{} Yes{} 0{} Yes{} {} <host> - H1{} Yes{} n1{} Yes{} No{} {} ERR Argument/Invalid Conversion. Source: String, Destination: NavInteger.{} ERR TestAssertEquals/AssertEquals for Field: Descr Expected = ''quiet'', Actual = ''{} Head Code,Line No.{} Descr{} No{} Yes{} Yes{} {} No{} Yes{} PGF Quiet Save Part{} Yes{} Yes{} Yes{} 0{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Lines.Last|Edit.Invoke|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} {} error{} No{} {}');
        Cell(2, 'Quiet:=error|Lines.Last|Note.Activate|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} {} error{} No{} {}');
        Cell(2, 'Quiet:=error|Lines.Last|FindFirstField(Note n1)|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} Yes{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Lines.Last|FindPreviousField(Note n1)|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} No{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Lines.Last|Filter.SetCurrentKey(Code)|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} {} error{} No{} {}');
        Cell(2, 'Quiet:=error|Lines.Last|Quiet.Filter.SetFilter(Line No. 20000)|Filter.SetFilter(Code H1)',
            '{} No{QMOD(error)} {} {} {}');
        Cell(2, 'Quiet:=error|Lines.Last|Quiet.Filter.SetFilter(Line No. 20000)|GoToKey(H1)',
            '{} No{QMOD(error)} {} Yes{} {}');
        Cell(2, 'Quiet:=error|Lines.Last|Quiet.Filter.SetFilter(Line No. 20000)|Last',
            '{} No{QMOD(error)} {} Yes{} {}');
        Cell(2, 'Quiet:=error|Lines.Last|Quiet.Filter.SetFilter(Line No. 20000)|OK.Invoke',
            '{} No{QMOD(error)} {} {} {}');
    end;

    [Test]
    procedure Card_Line_Error_LinesLast_6()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Error_LinesLast_6();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Error_LinesLast_6()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Error_LinesLast_6();
        Observer.Verify();
    end;

    local procedure Line_Error_LinesLast_6()
    begin
        Cell(2, 'Quiet:=error|Lines.Last|Quiet.Filter.SetFilter(Line No. 20000)|Lines.Descr.SetValue(x)|Quiet.Row',
            '{} No{QMOD(error)} {} ERR TestRowNotFound/The row does not exist on the TestPage.{} error{} {}');
        Cell(2, 'Quiet:=error|Lines.Last|Quiet.Filter.SetFilter(Line No. 20000)|Note:=ok|Quiet:=fine|Lines.Last',
            '{} No{QMOD(error)} {} {} {MOD(ok,K1)}[ok quiet quiet] No{} {}');
        Cell(2, 'Quiet:=error|Lines.Last|Quiet.Filter.Ascending(false)|Quiet.First|Quiet.Row',
            '{} No{QMOD(error)} {} Yes{} error{} {}');
        Cell(2, 'Quiet:=error|Lines.Last|Quiet.Filter.SetCurrentKey(Line No.)|Quiet.Last|Quiet.Row',
            '{} No{QMOD(error)} {} Yes{} error{} {}');
        Cell(2, 'Quiet:=error|Lines.Last|Quiet.GoToKey(H1 10000)|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} Yes{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Lines.Last|Quiet.GoToKey(H1 99) unused|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} ERR TestRowNotFound/The row does not exist on the TestPage.{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Lines.Last|Quiet.Next|Quiet.Filter.SetFilter(Line No. )|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} No{} {} error{} No{} {}');
        Cell(2, 'Quiet:=error|Lines.Last|Quiet.GoToRecord(10000)|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} Yes{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Lines.Last|Quiet.GoToRecord(20000) unused|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} ERR TestRowNotFound/The row does not exist on the TestPage.{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Lines.Last|Note:=ok|SomeAction.Enabled|Note.AsInteger|Note.AssertEquals(n1)|Filter.CurrentKey|Note.Caption|Note.Editable|Note.Enabled|Note.ValidationErrorCount|Filter.Ascending|Filter.GetFilter(Code)|Caption|Editable|Note.Value|Note.Visible|Lines.Descr.Editable|Lines.Descr.Value|Quiet.Descr.AsInteger|Quiet.Descr.AssertEquals(quiet)|Quiet.Filter.CurrentKey|Quiet.Descr.Caption|Quiet.Descr.Editable|Quiet.Descr.Enabled|Quiet.Descr.Visible|Quiet.Filter.GetFilter(Line No.)|Quiet.Descr.ShowMandatory|Quiet.LineAction.Enabled|Quiet.Caption|Quiet.Editable|Quiet.Enabled|Quiet.Visible|Quiet.Descr.ValidationErrorCount|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} {} Yes{} ERR Argument/Invalid Conversion. Source: String, Destination: NavInteger.{} ERR TestAssertEquals/AssertEquals for Field: Note Expected = ''n1'', Actual = ''ok''{} Code{} Note{} No{} Yes{} 0{} Yes{} {} <host> - H1{} Yes{} ok{} Yes{} No{} {} ERR Argument/Invalid Conversion. Source: String, Destination: NavInteger.{} ERR TestAssertEquals/AssertEquals for Field: Descr Expected = ''quiet'', Actual = ''{} Head Code,Line No.{} Descr{} No{} Yes{} Yes{} {} No{} Yes{} PGF Quiet Save Part{} Yes{} Yes{} Yes{} 0{} error{} No{} {MOD(ok,K1)}[ok quiet quiet]');
    end;

    [Test]
    procedure Card_Line_Error_LinesLast_7()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Error_LinesLast_7();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Error_LinesLast_7()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Error_LinesLast_7();
        Observer.Verify();
    end;

    local procedure Line_Error_LinesLast_7()
    begin
        Cell(2, 'Quiet:=error|Lines.Last|Note:=ok|Edit.Invoke|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} {} {} error{} No{} {MOD(ok,K1)}[ok quiet quiet]');
        Cell(2, 'Quiet:=error|Lines.Last|Note:=ok|Note.Activate|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} {} {} error{} No{} {MOD(ok,K1)}[ok quiet quiet]');
        Cell(2, 'Quiet:=error|Lines.Last|Note:=ok|FindPreviousField(Note n1)|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} {} No{MOD(ok,K1)}[ok quiet quiet] error{} No{} {}');
        Cell(2, 'Quiet:=error|Lines.Last|Note:=ok|Filter.SetCurrentKey(Code)|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} {} {MOD(ok,K1)}[ok quiet quiet] error{} No{} {}');
        Cell(2, 'Quiet:=error|Lines.Last|Note:=ok|Quiet.Descr.Activate|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} {} {MOD(ok,K1)}[ok quiet quiet] error{} No{} {}');
        Cell(2, 'Quiet:=error|Lines.Last|Note:=ok|Quiet.Filter.SetFilter(Line No. )|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} {} {} error{} No{} {MOD(ok,K1)}[ok quiet quiet]');
        Cell(2, 'Quiet:=error|Lines.Last|Note:=ok|Quiet.Filter.Ascending(false)|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} {} {} error{} No{} {MOD(ok,K1)}[ok quiet quiet]');
        Cell(2, 'Quiet:=error|Lines.Last|Note:=ok|Quiet.Filter.SetCurrentKey(Line No.)|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} {} {} error{} No{} {MOD(ok,K1)}[ok quiet quiet]');
        Cell(2, 'Quiet:=error|Lines.Last|Note:=ok|Quiet.GoToKey(H1 10000)|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} {} Yes{} error{} No{} {MOD(ok,K1)}[ok quiet quiet]');
        Cell(2, 'Quiet:=error|Lines.Last|Note:=ok|Quiet.GoToKey(H1 99) unused|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} {} ERR TestRowNotFound/The row does not exist on the TestPage.{} error{} No{} {MOD(ok,K1)}[ok quiet quiet]');
    end;

    [Test]
    procedure Card_Line_Error_LinesLast_8()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Error_LinesLast_8();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Error_LinesLast_8()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Error_LinesLast_8();
        Observer.Verify();
    end;

    local procedure Line_Error_LinesLast_8()
    begin
        Cell(2, 'Quiet:=error|Lines.Last|Note:=ok|Quiet.GoToRecord(10000)|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} {} Yes{} error{} No{} {MOD(ok,K1)}[ok quiet quiet]');
        Cell(2, 'Quiet:=error|Lines.Last|Note:=ok|Quiet.GoToRecord(20000) unused|Quiet.Row|Lines.Last',
            '{} No{QMOD(error)} {} ERR TestRowNotFound/The row does not exist on the TestPage.{} error{} No{} {MOD(ok,K1)}[ok quiet quiet]');
    end;

    [Test]
    procedure Card_Line_Error_LinesCall()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Error_LinesCall();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Error_LinesCall()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Error_LinesCall();
        Observer.Verify();
    end;

    local procedure Line_Error_LinesCall()
    begin
        Cell(1, 'Quiet:=error|Lines.Descr.Value',
            '{} {QMOD(error)} {}');
        Cell(1, 'Quiet:=error|Lines.Descr.SetValue(x)',
            '{} ERR TestRowNotFound/The row does not exist on the TestPage.{QMOD(error)} {}');
    end;

    [Test]
    procedure Card_Line_Veto_Close()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Veto_Close();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Veto_Close()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Veto_Close();
        Observer.Verify();
    end;

    local procedure Line_Veto_Close()
    begin
        Cell(1, 'Quiet:=veto',
            '{} {QMOD(veto)}');
    end;

    [Test]
    procedure Card_Line_Veto_HostCall()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Veto_HostCall();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Veto_HostCall()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Veto_HostCall();
        Observer.Verify();
    end;

    local procedure Line_Veto_HostCall()
    begin
        Cell(1, 'Quiet:=veto|OK.Invoke',
            '{} {QMOD(veto)} ERR TestPageNotOpened/The TestPage is not open.{}');
    end;

    [Test]
    procedure Card_Line_Veto_LinesLast_1()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Veto_LinesLast_1();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Veto_LinesLast_1()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Veto_LinesLast_1();
        Observer.Verify();
    end;

    local procedure Line_Veto_LinesLast_1()
    begin
        Cell(1, 'Quiet:=veto|Lines.Last|Filter.SetFilter(Code H1)',
            '{} No{QMOD(veto)} {} {}');
        Cell(1, 'Quiet:=veto|Lines.Last|GoToKey(H1)',
            '{} No{QMOD(veto)} Yes{} {}');
        Cell(1, 'Quiet:=veto|Lines.Last|OK.Invoke',
            '{} No{QMOD(veto)} {} ERR TestPageNotOpened/The TestPage is not open.{}');
        Cell(1, 'Quiet:=veto|Lines.Last|Lines.Descr.SetValue(x)',
            '{} No{QMOD(veto)} ERR TestRowNotFound/The row does not exist on the TestPage.{} {}');
        Cell(1, 'Quiet:=veto|Lines.Last|Quiet.Last',
            '{} No{QMOD(veto)} Yes{} {}');
        Cell(2, 'Quiet:=veto|Lines.Last|Previous|Quiet.Row|Lines.Last',
            '{} No{QMOD(veto)} No{} veto{} No{} {}');
        Cell(2, 'Quiet:=veto|Lines.Last|Lines.First|Quiet.Row|Lines.Last',
            '{} No{QMOD(veto)} No{} veto{} No{} {}');
        Cell(2, 'Quiet:=veto|Lines.Last|Lines.New|Quiet.Row|Lines.Last',
            '{} No{QMOD(veto)} ERR DB:ClientInsertDenied/New method failed because Insert is not allowed. Page = PGF {} veto{} No{} {}');
        Cell(2, 'Quiet:=veto|Lines.Last|Lines.Next|Quiet.Row|Lines.Last',
            '{} No{QMOD(veto)} No{} veto{} No{} {}');
        Cell(2, 'Quiet:=veto|Lines.Last|Lines.Previous|Quiet.Row|Lines.Last',
            '{} No{QMOD(veto)} No{} veto{} No{} {}');
    end;

    [Test]
    procedure Card_Line_Veto_LinesLast_2()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Veto_LinesLast_2();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Veto_LinesLast_2()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Veto_LinesLast_2();
        Observer.Verify();
    end;

    local procedure Line_Veto_LinesLast_2()
    begin
        Cell(2, 'Quiet:=veto|Lines.Last|Quiet.First|Quiet.Row|Lines.Last',
            '{} No{QMOD(veto)} Yes{} veto{} No{} {}');
        Cell(2, 'Quiet:=veto|Lines.Last|Quiet.New|Quiet:=fine',
            '{} No{QMOD(veto)} ERR DB:ClientInsertDenied/New method failed because Insert is not allowed. Page = PGF {} {} {QMOD(fine)}[n1 fine quiet]');
        Cell(2, 'Quiet:=veto|Lines.Last|Quiet.Next|Quiet:=fine|Note:=ok|Lines.Last',
            '{} No{QMOD(veto)} Yes{} {} {} No{} {MOD(ok,K1) QMOD(fine)}[ok quiet fine]');
        Cell(2, 'Quiet:=veto|Lines.Last|Quiet.Previous|Quiet.Row|Lines.Last',
            '{} No{QMOD(veto)} No{} veto{} No{} {}');
        Cell(2, 'Quiet:=veto|Lines.Last|Note:=fine|Quiet.Row|Lines.Last',
            '{} No{QMOD(veto)} {} veto{} No{} {MOD(fine,K1)}[fine quiet quiet]');
    end;

    [Test]
    procedure Card_Line_Veto_LinesLast_3()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Veto_LinesLast_3();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Veto_LinesLast_3()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Veto_LinesLast_3();
        Observer.Verify();
    end;

    local procedure Line_Veto_LinesLast_3()
    begin
        Cell(2, 'Quiet:=veto|Lines.Last|SomeAction.Enabled|Note.AsInteger|Note.AssertEquals(n1)|Filter.CurrentKey|Note.Caption|Note.Editable|Note.Enabled|Note.ValidationErrorCount|Filter.Ascending|Filter.GetFilter(Code)|Caption|Editable|Note.Value|Note.Visible|Lines.Descr.Editable|Lines.Descr.Value|Quiet.Descr.AsInteger|Quiet.Descr.AssertEquals(quiet)|Quiet.Filter.CurrentKey|Quiet.Descr.Caption|Quiet.Descr.Editable|Quiet.Descr.Enabled|Quiet.Descr.Visible|Quiet.Filter.GetFilter(Line No.)|Quiet.Descr.ShowMandatory|Quiet.LineAction.Enabled|Quiet.Caption|Quiet.Editable|Quiet.Enabled|Quiet.ValidationErrorCount|Quiet.Visible|Quiet.Descr.ValidationErrorCount|Quiet.Row|Lines.Last',
            '{} No{QMOD(veto)} Yes{} ERR Argument/Invalid Conversion. Source: String, Destination: NavInteger.{} {} Code{} Note{} No{} Yes{} 0{} Yes{} {} <host> - H1{} Yes{} n1{} Yes{} No{} {} ERR Argument/Invalid Conversion. Source: String, Destination: NavInteger.{} ERR TestAssertEquals/AssertEquals for Field: Descr Expected = ''quiet'', Actual = ''{} Head Code,Line No.{} Descr{} No{} Yes{} Yes{} {} No{} Yes{} PGF Quiet Save Part{} Yes{} Yes{} 0{} Yes{} 0{} veto{} No{} {}');
        Cell(2, 'Quiet:=veto|Lines.Last|Edit.Invoke|Quiet.Row|Lines.Last',
            '{} No{QMOD(veto)} {} veto{} No{} {}');
        Cell(2, 'Quiet:=veto|Lines.Last|Note.Activate|Quiet.Row|Lines.Last',
            '{} No{QMOD(veto)} {} veto{} No{} {}');
        Cell(2, 'Quiet:=veto|Lines.Last|FindPreviousField(Note n1)|Quiet.Row|Lines.Last',
            '{} No{QMOD(veto)} No{} veto{} No{} {}');
        Cell(2, 'Quiet:=veto|Lines.Last|Filter.SetCurrentKey(Code)|Quiet.Row|Lines.Last',
            '{} No{QMOD(veto)} {} veto{} No{} {}');
        Cell(2, 'Quiet:=veto|Lines.Last|Quiet.Descr.Activate|Quiet.Row|Lines.Last',
            '{} No{QMOD(veto)} {} veto{} No{} {}');
        Cell(2, 'Quiet:=veto|Lines.Last|Quiet.Filter.SetFilter(Line No. 20000)|Note:=ok|Lines.Last',
            '{} No{QMOD(veto)} {} {} No{} {MOD(ok,K1)}[ok quiet quiet]');
        Cell(2, 'Quiet:=veto|Lines.Last|Quiet.Filter.Ascending(false)|Quiet.Last|Quiet.Row',
            '{} No{QMOD(veto)} {} Yes{} quiet{} {}');
        Cell(2, 'Quiet:=veto|Lines.Last|Quiet.GoToKey(H1 99) unused|Quiet.Row|Lines.Last',
            '{} No{QMOD(veto)} ERR TestRowNotFound/The row does not exist on the TestPage.{} veto{} No{} {}');
        Cell(2, 'Quiet:=veto|Lines.Last|Quiet.LineAction.Invoke|Quiet.Row|Lines.Last',
            '{} No{QMOD(veto)} {ACTION} quiet{} No{} {}');
    end;

    [Test]
    procedure Card_Line_Veto_LinesLast_4()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Veto_LinesLast_4();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Veto_LinesLast_4()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Veto_LinesLast_4();
        Observer.Verify();
    end;

    local procedure Line_Veto_LinesLast_4()
    begin
        Cell(2, 'Quiet:=veto|Lines.Last|Quiet:=ok|Lines.Last|Quiet.Filter.SetFilter(Line No. )|Quiet.Row|Lines.Last',
            '{} No{QMOD(veto)} {} No{} {QMOD(ok)}[n1 ok quiet] ok{} No{} {}');
    end;

    [Test]
    procedure Card_Line_Veto_LinesCall()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Veto_LinesCall();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Veto_LinesCall()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Veto_LinesCall();
        Observer.Verify();
    end;

    local procedure Line_Veto_LinesCall()
    begin
        Cell(1, 'Quiet:=veto|Lines.Descr.Value',
            '{} {QMOD(veto)} {}');
        Cell(1, 'Quiet:=veto|Lines.Descr.SetValue(x)',
            '{} ERR TestRowNotFound/The row does not exist on the TestPage.{QMOD(veto)} {}');
    end;

    [Test]
    procedure Card_Line_Veto_Typed()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Veto_Typed();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Veto_Typed()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Veto_Typed();
        Observer.Verify();
    end;

    local procedure Line_Veto_Typed()
    begin
        Cell(1, 'Quiet:=veto|Note:=ok',
            '{} {QMOD(veto)} {MOD(ok,K1)}[ok quiet]');
    end;

    [Test]
    procedure Card_Line_Error_QuietCall_1()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Error_QuietCall_1();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Error_QuietCall_1()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Error_QuietCall_1();
        Observer.Verify();
    end;

    local procedure Line_Error_QuietCall_1()
    begin
        Cell(2, 'Quiet.Next|Quiet:=error|Quiet.FindPreviousField(Quiet.Descr quiet)|Quiet.Row|Quiet:=fine|Lines.Last',
            'Yes{} {} No{QMOD(error)} error{} {} No{} {}');
        Cell(2, 'Quiet.Next|Quiet:=error|Quiet.FindPreviousField(Quiet.Descr quiet) unused|Quiet.Row|Quiet:=fine|Lines.Last',
            'Yes{} {} {QMOD(error)} error{} {} No{} {}');
        Cell(2, 'Quiet.Next|Quiet:=error|Quiet.First|Quiet.Row|Quiet:=fine|Lines.Last',
            'Yes{} {} No{QMOD(error)} error{} {} No{} {}');
        Cell(2, 'Quiet.Next|Quiet:=error|Quiet.Previous|Quiet.Row|Quiet:=fine|Lines.Last',
            'Yes{} {} No{QMOD(error)} error{} {} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.FindNextField(Quiet.Descr quiet)|Quiet.Row|Quiet:=fine|Lines.Last',
            '{} No{QMOD(error)} error{} {} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.FindNextField(Quiet.Descr quiet) unused|Quiet.Row|Quiet:=fine|Lines.Last',
            '{} {QMOD(error)} error{} {} No{} {}');
    end;

    [Test]
    procedure Card_Line_Error_QuietCall_2()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Error_QuietCall_2();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Error_QuietCall_2()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Error_QuietCall_2();
        Observer.Verify();
    end;

    local procedure Line_Error_QuietCall_2()
    begin
        Cell(2, 'Quiet:=error|Quiet.Filter.Ascending(false)|Quiet.Next|Quiet.Row',
            '{} {QMOD(error)} No{} error{} {}');
        Cell(2, 'Quiet:=error|Quiet.GoToKey(H1 20000)|Filter.SetFilter(Code H1)',
            '{} No{QMOD(error)} {} {}');
        Cell(2, 'Quiet:=error|Quiet.GoToKey(H1 99) unused|Quiet.Row|Quiet:=fine|Lines.Last',
            '{} ERR TestRowNotFound/The row does not exist on the TestPage.{QMOD(error)} error{} {} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.GoToRecord(20000)|Quiet.Row|Quiet:=fine|Lines.Last',
            '{} No{QMOD(error)} error{} {} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.GoToRecord(20000) unused|Quiet.Row|Quiet:=fine|Lines.Last',
            '{} ERR TestRowNotFound/The row does not exist on the TestPage.{QMOD(error)} error{} {} No{} {}');
    end;

    [Test]
    procedure Card_Line_Veto_QuietCall_1()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Veto_QuietCall_1();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Veto_QuietCall_1()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Veto_QuietCall_1();
        Observer.Verify();
    end;

    local procedure Line_Veto_QuietCall_1()
    begin
        Cell(2, 'Quiet.Next|Quiet:=veto|Quiet.First|Quiet.Row|Quiet:=fine|Lines.Last',
            'Yes{} {} Yes{QMOD(veto)} quiet{} {} No{QMOD(fine)}[n1 fine quiet] {}');
        Cell(2, 'Quiet.Next|Quiet:=veto|Quiet.Previous|Quiet.Row|Quiet:=fine|Lines.Last',
            'Yes{} {} Yes{QMOD(veto)} quiet{} {} No{QMOD(fine)}[n1 fine quiet] {}');
    end;

    [Test]
    procedure Card_Line_Veto_QuietCall_2()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Veto_QuietCall_2();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Veto_QuietCall_2()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Veto_QuietCall_2();
        Observer.Verify();
    end;

    local procedure Line_Veto_QuietCall_2()
    begin
        Cell(2, 'Quiet:=veto|Quiet.Filter.Ascending(false)|Quiet.Next|Quiet.Row',
            '{} {QMOD(veto)} Yes{} quiet{} {}');
        Cell(2, 'Quiet:=veto|Quiet.GoToKey(H1 99) unused|Quiet.Row|Quiet:=fine|Lines.Last',
            '{} ERR TestRowNotFound/The row does not exist on the TestPage.{QMOD(veto)} veto{} {} No{QMOD(fine)}[n1 fine quiet] {}');
    end;

    [Test]
    procedure Card_Host_Error_HostGoToKey_1()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Error_HostGoToKey_1();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_Error_HostGoToKey_1()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Error_HostGoToKey_1();
        Observer.Verify();
    end;

    local procedure Host_Error_HostGoToKey_1()
    begin
        Cell(2, 'Note:=error|GoToKey(H1)|FindFirstField(Note n1)|Quiet.Row|Lines.Last',
            '{} Yes{MOD(error,K1)} No{} quiet{} No{} {}');
        Cell(2, 'Note:=error|GoToKey(H1)|FindNextField(Note n1)|Quiet.Row|Lines.Last',
            '{} Yes{MOD(error,K1)} No{} quiet{} No{} {}');
        Cell(2, 'Note:=error|GoToKey(H1)|FindPreviousField(Note n1)|Quiet.Row|Lines.Last',
            '{} Yes{MOD(error,K1)} No{} quiet{} No{} {}');
        Cell(2, 'Note:=error|GoToKey(H1)|Lines.First|Quiet.Row|Lines.Last',
            '{} Yes{MOD(error,K1)} No{} quiet{} No{} {}');
        Cell(2, 'Note:=error|GoToKey(H1)|Lines.New|Quiet.Row|Lines.Last',
            '{} Yes{MOD(error,K1)} ERR DB:ClientInsertDenied/New method failed because Insert is not allowed. Page = PGF {} quiet{} No{} {}');
        Cell(2, 'Note:=error|GoToKey(H1)|Lines.Next|Quiet.Row|Lines.Last',
            '{} Yes{MOD(error,K1)} No{} quiet{} No{} {}');
        Cell(2, 'Note:=error|GoToKey(H1)|Lines.Previous|Quiet.Row|Lines.Last',
            '{} Yes{MOD(error,K1)} No{} quiet{} No{} {}');
        Cell(2, 'Note:=error|GoToKey(H1)|Quiet.FindPreviousField(Quiet.Descr quiet)|Quiet.Row|Lines.Last',
            '{} Yes{MOD(error,K1)} No{} quiet{} No{} {}');
        Cell(2, 'Note:=error|GoToKey(H1)|Quiet.FindPreviousField(Quiet.Descr quiet) unused|Quiet.Row|Lines.Last',
            '{} Yes{MOD(error,K1)} {} quiet{} No{} {}');
        Cell(2, 'Note:=error|GoToKey(H1)|Quiet.New|Quiet.Row|Lines.Last',
            '{} Yes{MOD(error,K1)} ERR DB:ClientInsertDenied/New method failed because Insert is not allowed. Page = PGF {} quiet{} No{} {}');
    end;

    [Test]
    procedure Card_Host_Error_HostGoToKey_2()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Error_HostGoToKey_2();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_Error_HostGoToKey_2()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Error_HostGoToKey_2();
        Observer.Verify();
    end;

    local procedure Host_Error_HostGoToKey_2()
    begin
        Cell(2, 'Note:=error|GoToKey(H1)|Quiet.Previous|Quiet.Row|Lines.Last',
            '{} Yes{MOD(error,K1)} No{} quiet{} No{} {}');
    end;

    [Test]
    procedure Card_Host_Error_HostGoToKey_3()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Error_HostGoToKey_3();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_Error_HostGoToKey_3()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Error_HostGoToKey_3();
        Observer.Verify();
    end;

    local procedure Host_Error_HostGoToKey_3()
    begin
        Cell(2, 'Note:=error|GoToKey(H1)|SomeAction.Enabled|Note.AsInteger|Note.AssertEquals(n1)|Filter.CurrentKey|Note.Caption|Note.Editable|Note.Enabled|Note.ValidationErrorCount|Filter.GetFilter(Code)|Caption|Editable|Note.Visible|Lines.Descr.Editable|Lines.Descr.Value|Quiet.Descr.AsInteger|Quiet.Descr.AssertEquals(quiet)|Quiet.Descr.Caption|Quiet.Descr.Editable|Quiet.Descr.Enabled|Quiet.Descr.Visible|Quiet.Descr.ShowMandatory|Quiet.Caption|Quiet.Editable|Quiet.Enabled|Quiet.ValidationErrorCount|Quiet.Visible|Quiet.Row|Lines.Last',
            '{} Yes{MOD(error,K1)} Yes{} ERR Argument/Invalid Conversion. Source: String, Destination: NavInteger.{} ERR TestAssertEquals/AssertEquals for Field: Note Expected = ''n1'', Actual = ''erro{} Code{} Note{} No{} Yes{} 0{} {} <host> - H1{} Yes{} Yes{} No{} {} ERR Argument/Invalid Conversion. Source: String, Destination: NavInteger.{} {} Descr{} No{} Yes{} Yes{} No{} PGF Quiet Save Part{} Yes{} Yes{} 0{} Yes{} quiet{} No{} {}');
        Cell(2, 'Note:=error|GoToKey(H1)|Filter.Ascending(false)|Quiet.Row|Lines.Last',
            '{} Yes{MOD(error,K1)} {} quiet{} No{} {}');
        Cell(2, 'Note:=error|GoToKey(H1)|Edit.Invoke|Quiet.Row|Lines.Last',
            '{} Yes{MOD(error,K1)} {} quiet{} No{} {}');
        Cell(2, 'Note:=error|GoToKey(H1)|Note.Activate|Quiet.Row|Lines.Last',
            '{} Yes{MOD(error,K1)} {} quiet{} No{} {}');
        Cell(2, 'Note:=error|GoToKey(H1)|View.Invoke|Quiet.Row|Lines.Last',
            '{} Yes{MOD(error,K1)} {} quiet{} No{} {}');
        Cell(2, 'Note:=error|GoToKey(H1)|Quiet.FindFirstField(Quiet.Descr quiet)|Quiet.Row|Lines.Last',
            '{} Yes{MOD(error,K1)} Yes{} quiet{} No{} {}');
        Cell(2, 'Note:=error|GoToKey(H1)|Quiet.FindNextField(Quiet.Descr quiet)|Quiet.Row|Lines.Last',
            '{} Yes{MOD(error,K1)} Yes{} quiet{} No{} {}');
        Cell(2, 'Note:=error|GoToKey(H1)|Quiet.GoToKey(H1 10000)|Quiet.Row|Lines.Last',
            '{} Yes{MOD(error,K1)} Yes{} quiet{} No{} {}');
        Cell(2, 'Note:=error|GoToKey(H1)|Quiet.GoToKey(H1 99) unused|Quiet.Row|Lines.Last',
            '{} Yes{MOD(error,K1)} ERR TestRowNotFound/The row does not exist on the TestPage.{} quiet{} No{} {}');
        Cell(2, 'Note:=error|GoToKey(H1)|Quiet.LineAction.Invoke|Quiet.Row|Lines.Last',
            '{} Yes{MOD(error,K1)} {ACTION} quiet{} No{} {}');
    end;

    [Test]
    procedure Card_Host_Error_HostGoToKey_4()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Error_HostGoToKey_4();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_Error_HostGoToKey_4()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Error_HostGoToKey_4();
        Observer.Verify();
    end;

    local procedure Host_Error_HostGoToKey_4()
    begin
        Cell(2, 'Note:=error|GoToKey(H1)|Quiet.GoToRecord(10000)|Quiet.Row|Lines.Last',
            '{} Yes{MOD(error,K1)} Yes{} quiet{} No{} {}');
        Cell(2, 'Note:=error|GoToKey(H1)|Quiet.GoToRecord(20000) unused|Quiet.Row|Lines.Last',
            '{} Yes{MOD(error,K1)} {} quiet{} No{} {}');
    end;

    [Test]
    procedure Card_Host_TestField_HostGoToKey_1()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_TestField_HostGoToKey_1();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_TestField_HostGoToKey_1()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_TestField_HostGoToKey_1();
        Observer.Verify();
    end;

    local procedure Host_TestField_HostGoToKey_1()
    begin
        Cell(2, 'Note:=testfield|GoToKey(H1)|Lines.First|Quiet.Row|Lines.Last',
            '{} Yes{MOD(testfield,K1)} No{MOD(testfield,K1)} quiet{} No{} {MOD(testfield,K1)}');
        Cell(2, 'Note:=testfield|GoToKey(H1)|Lines.New|Quiet.Row|Lines.Last',
            '{} Yes{MOD(testfield,K1)} ERR DB:ClientInsertDenied/New method failed because Insert is not allowed. Page = PGF {MOD(testfield,K1)} quiet{} No{} {MOD(testfield,K1)}');
        Cell(2, 'Note:=testfield|GoToKey(H1)|Lines.Next|Quiet.Row|Lines.Last',
            '{} Yes{MOD(testfield,K1)} No{MOD(testfield,K1)} quiet{} No{} {MOD(testfield,K1)}');
        Cell(2, 'Note:=testfield|GoToKey(H1)|Lines.Previous|Quiet.Row|Lines.Last',
            '{} Yes{MOD(testfield,K1)} No{MOD(testfield,K1)} quiet{} No{} {MOD(testfield,K1)}');
        Cell(2, 'Note:=testfield|GoToKey(H1)|Quiet.New|Quiet.Row|Lines.Last',
            '{} Yes{MOD(testfield,K1)} ERR DB:ClientInsertDenied/New method failed because Insert is not allowed. Page = PGF {MOD(testfield,K1)} quiet{} No{} {MOD(testfield,K1)}');
        Cell(2, 'Note:=testfield|GoToKey(H1)|Quiet.Previous|Quiet.Row|Lines.Last',
            '{} Yes{MOD(testfield,K1)} No{MOD(testfield,K1)} quiet{} No{} {MOD(testfield,K1)}');
    end;

    [Test]
    procedure Card_Host_TestField_HostGoToKey_2()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_TestField_HostGoToKey_2();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_TestField_HostGoToKey_2()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_TestField_HostGoToKey_2();
        Observer.Verify();
    end;

    local procedure Host_TestField_HostGoToKey_2()
    begin
        Cell(2, 'Note:=testfield|GoToKey(H1)|SomeAction.Enabled|Note.AsInteger|Note.AssertEquals(n1)|Filter.CurrentKey|Note.Caption|Note.Editable|Note.Enabled|Note.ValidationErrorCount|Filter.GetFilter(Code)|Caption|Editable|Note.Visible|Lines.Descr.Editable|Lines.Descr.Value|Quiet.Descr.AsInteger|Quiet.Descr.AssertEquals(quiet)|Quiet.Filter.CurrentKey|Quiet.Descr.Caption|Quiet.Descr.Editable|Quiet.Descr.Enabled|Quiet.Descr.Visible|Quiet.Filter.GetFilter(Line No.)|Quiet.Descr.ShowMandatory|Quiet.LineAction.Enabled|Quiet.Caption|Quiet.Editable|Quiet.Enabled|Quiet.ValidationErrorCount|Quiet.Visible|Quiet.Descr.ValidationErrorCount|Quiet.Row|Lines.Last',
            '{} Yes{MOD(testfield,K1)} Yes{} ERR Argument/Invalid Conversion. Source: String, Destination: NavInteger.{} ERR TestAssertEquals/AssertEquals for Field: Note Expected = ''n1'', Actual = ''test{} Code{} Note{} No{} Yes{} 0{} {} <host> - H1{} Yes{} Yes{} No{MOD(testfield,K1)} {} ERR Argument/Invalid Conversion. Source: String, Destination: NavInteger.{} {} Head Code,Line No.{} Descr{} No{} Yes{} Yes{} {} No{} Yes{} PGF Quiet Save Part{} Yes{} Yes{} 0{} Yes{} 0{} quiet{} No{} {MOD(testfield,K1)}');
        Cell(2, 'Note:=testfield|GoToKey(H1)|Filter.Ascending(false)|Quiet.Row|Lines.Last',
            '{} Yes{MOD(testfield,K1)} {MOD(testfield,K1)} quiet{MOD(testfield,K1)} No{} {MOD(testfield,K1)}');
        Cell(2, 'Note:=testfield|GoToKey(H1)|Note.Activate|Quiet.Row|Lines.Last',
            '{} Yes{MOD(testfield,K1)} {} quiet{MOD(testfield,K1)} No{} {MOD(testfield,K1)}');
        Cell(2, 'Note:=testfield|GoToKey(H1)|Quiet.Filter.Ascending(false)|Quiet.Row|Lines.Last',
            '{} Yes{MOD(testfield,K1)} {MOD(testfield,K1)} quiet{} No{} {MOD(testfield,K1)}');
        Cell(2, 'Note:=testfield|GoToKey(H1)|Quiet.FindFirstField(Quiet.Descr quiet)|Quiet.Row|Lines.Last',
            '{} Yes{MOD(testfield,K1)} Yes{MOD(testfield,K1)} quiet{} No{} {MOD(testfield,K1)}');
        Cell(2, 'Note:=testfield|GoToKey(H1)|Quiet.FindNextField(Quiet.Descr quiet)|Quiet.Row|Lines.Last',
            '{} Yes{MOD(testfield,K1)} Yes{MOD(testfield,K1)} quiet{} No{} {MOD(testfield,K1)}');
        Cell(2, 'Note:=testfield|GoToKey(H1)|Quiet.GoToKey(H1 10000)|Quiet.Row|Lines.Last',
            '{} Yes{MOD(testfield,K1)} Yes{MOD(testfield,K1)} quiet{} No{} {MOD(testfield,K1)}');
        Cell(2, 'Note:=testfield|GoToKey(H1)|Quiet.GoToKey(H1 99) unused|Quiet.Row|Lines.Last',
            '{} Yes{MOD(testfield,K1)} ERR TestRowNotFound/The row does not exist on the TestPage.{MOD(testfield,K1)} quiet{} No{} {MOD(testfield,K1)}');
        Cell(2, 'Note:=testfield|GoToKey(H1)|Quiet.GoToRecord(10000)|Quiet.Row|Lines.Last',
            '{} Yes{MOD(testfield,K1)} Yes{MOD(testfield,K1)} quiet{} No{} {MOD(testfield,K1)}');
        Cell(2, 'Note:=testfield|GoToKey(H1)|Quiet.GoToRecord(20000) unused|Quiet.Row|Lines.Last',
            '{} Yes{MOD(testfield,K1)} {MOD(testfield,K1)} quiet{} No{} {MOD(testfield,K1)}');
    end;

    [Test]
    procedure Card_Host_TestField_LinesLast_1()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_TestField_LinesLast_1();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_TestField_LinesLast_1()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_TestField_LinesLast_1();
        Observer.Verify();
    end;

    local procedure Host_TestField_LinesLast_1()
    begin
        Cell(2, 'Note:=testfield|Lines.Last|Note:=ok|First|Quiet.Row|Lines.Last',
            '{} No{MOD(testfield,K1)} {} Yes{MOD(ok,K1)}[ok quiet quiet] quiet{} No{} {}');
        Cell(2, 'Note:=testfield|Lines.Last|Note:=ok|Previous|Quiet.Row|Lines.Last',
            '{} No{MOD(testfield,K1)} {} No{MOD(ok,K1)}[ok quiet quiet] quiet{} No{} {}');
        Cell(2, 'Note:=testfield|Lines.Last|Quiet:=ok|SomeAction.Invoke|Quiet.Row|Lines.Last',
            '{} No{MOD(testfield,K1)} {} {QMOD(ok)}[n1 ok quiet] ok{} No{} {MOD(testfield,K1)}');
        Cell(2, 'Note:=testfield|Lines.Last|Quiet:=ok|Lines.First|Quiet.Row|Lines.Last',
            '{} No{MOD(testfield,K1)} {} No{} ok{} No{} {MOD(testfield,K1)}');
        Cell(2, 'Note:=testfield|Lines.Last|Quiet:=ok|Lines.New|Quiet.Row|Lines.Last',
            '{} No{MOD(testfield,K1)} {} ERR DB:ClientInsertDenied/New method failed because Insert is not allowed. Page = PGF {} ok{} No{} {MOD(testfield,K1)}');
        Cell(2, 'Note:=testfield|Lines.Last|Quiet:=ok|Lines.Next|Quiet.Row|Lines.Last',
            '{} No{MOD(testfield,K1)} {} No{} ok{} No{} {MOD(testfield,K1)}');
        Cell(2, 'Note:=testfield|Lines.Last|Quiet:=ok|Lines.Previous|Quiet.Row|Lines.Last',
            '{} No{MOD(testfield,K1)} {} No{} ok{} No{} {MOD(testfield,K1)}');
        Cell(2, 'Note:=testfield|Lines.Last|Quiet:=ok|Quiet.FindPreviousField(Quiet.Descr quiet)|Quiet.Row|Lines.Last',
            '{} No{MOD(testfield,K1)} {} No{} ok{} No{} {MOD(testfield,K1)}');
        Cell(2, 'Note:=testfield|Lines.Last|Quiet:=ok|Quiet.FindPreviousField(Quiet.Descr quiet) unused|Quiet.Row|Lines.Last',
            '{} No{MOD(testfield,K1)} {} {} ok{} No{} {MOD(testfield,K1)}');
        Cell(2, 'Note:=testfield|Lines.Last|Quiet:=ok|Quiet.New|Quiet.Row|Lines.Last',
            '{} No{MOD(testfield,K1)} {} ERR DB:ClientInsertDenied/New method failed because Insert is not allowed. Page = PGF {} ok{} No{} {MOD(testfield,K1)}');
    end;

    [Test]
    procedure Card_Host_TestField_LinesLast_2()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_TestField_LinesLast_2();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_TestField_LinesLast_2()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_TestField_LinesLast_2();
        Observer.Verify();
    end;

    local procedure Host_TestField_LinesLast_2()
    begin
        Cell(2, 'Note:=testfield|Lines.Last|Note:=ok|FindPreviousField(Note n1)|Quiet.Row|Lines.Last',
            '{} No{MOD(testfield,K1)} {} No{MOD(ok,K1)}[ok quiet quiet] quiet{} No{} {}');
        Cell(2, 'Note:=testfield|Lines.Last|Quiet:=ok|SomeAction.Enabled|Note.AsInteger|Note.AssertEquals(n1)|Filter.CurrentKey|Note.Caption|Note.Editable|Note.Enabled|Note.ValidationErrorCount|Filter.GetFilter(Code)|Caption|Editable|Note.Value|Note.Visible|Lines.Descr.Editable|Lines.Descr.Value|Quiet.Descr.AsInteger|Quiet.Descr.AssertEquals(quiet)|Quiet.Filter.CurrentKey|Quiet.Descr.Caption|Quiet.Descr.Editable|Quiet.Descr.Enabled|Quiet.Descr.Visible|Quiet.Filter.GetFilter(Line No.)|Quiet.Descr.ShowMandatory|Quiet.LineAction.Enabled|Quiet.Caption|Quiet.Editable|Quiet.Enabled|Quiet.ValidationErrorCount|Quiet.Visible|Quiet.Descr.ValidationErrorCount|Quiet.Row|Lines.Last',
            '{} No{MOD(testfield,K1)} {} Yes{} ERR Argument/Invalid Conversion. Source: String, Destination: NavInteger.{} ERR TestAssertEquals/AssertEquals for Field: Note Expected = ''n1'', Actual = ''test{} Code{} Note{} No{} Yes{} 0{} {} <host> - H1{} Yes{} testfield{} Yes{} No{} {} ERR Argument/Invalid Conversion. Source: String, Destination: NavInteger.{} ERR TestAssertEquals/AssertEquals for Field: Descr Expected = ''quiet'', Actual = ''{} Head Code,Line No.{} Descr{} No{} Yes{} Yes{} {} No{} Yes{} PGF Quiet Save Part{} Yes{} Yes{} 0{} Yes{} 0{} ok{} No{} {MOD(testfield,K1)}');
        Cell(2, 'Note:=testfield|Lines.Last|Quiet:=ok|Filter.Ascending(false)|Quiet.Row|Lines.Last',
            '{} No{MOD(testfield,K1)} {} {MOD(testfield,K1)} ok{} No{} {MOD(testfield,K1)}');
        Cell(2, 'Note:=testfield|Lines.Last|Quiet:=ok|Filter.SetCurrentKey(Code)|Quiet.Row|Lines.Last',
            '{} No{MOD(testfield,K1)} {} {MOD(testfield,K1)} ok{} No{} {MOD(testfield,K1)}');
        Cell(2, 'Note:=testfield|Lines.Last|Quiet:=ok|Quiet.Filter.SetFilter(Line No. )|Quiet.Row|Lines.Last',
            '{} No{MOD(testfield,K1)} {} {QMOD(ok)}[n1 ok quiet] ok{} No{} {MOD(testfield,K1)}');
        Cell(2, 'Note:=testfield|Lines.Last|Quiet:=ok|Quiet.Filter.Ascending(false)|Quiet.Row|Lines.Last',
            '{} No{MOD(testfield,K1)} {} {QMOD(ok)}[n1 ok quiet] quiet{} No{} {MOD(testfield,K1)}');
        Cell(2, 'Note:=testfield|Lines.Last|Quiet:=ok|Quiet.FindFirstField(Quiet.Descr quiet)|Quiet.Row|Lines.Last',
            '{} No{MOD(testfield,K1)} {} Yes{QMOD(ok)}[n1 ok quiet] quiet{} No{} {MOD(testfield,K1)}');
        Cell(2, 'Note:=testfield|Lines.Last|Quiet:=ok|Quiet.FindNextField(Quiet.Descr quiet)|Quiet.Row|Lines.Last',
            '{} No{MOD(testfield,K1)} {} Yes{QMOD(ok)}[n1 ok quiet] quiet{} No{} {MOD(testfield,K1)}');
        Cell(2, 'Note:=testfield|Lines.Last|Quiet:=ok|Quiet.FindNextField(Quiet.Descr quiet) unused|Quiet.Row|Lines.Last',
            '{} No{MOD(testfield,K1)} {} {QMOD(ok)}[n1 ok quiet] quiet{} No{} {MOD(testfield,K1)}');
        Cell(2, 'Note:=testfield|Lines.Last|Quiet:=ok|Quiet.GoToKey(H1 99) unused|Quiet.Row|Lines.Last',
            '{} No{MOD(testfield,K1)} {} ERR TestRowNotFound/The row does not exist on the TestPage.{QMOD(ok)}[n1 ok quiet] ok{} No{} {MOD(testfield,K1)}');
    end;

    [Test]
    procedure Card_Host_TestField_LinesLast_3()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_TestField_LinesLast_3();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_TestField_LinesLast_3()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_TestField_LinesLast_3();
        Observer.Verify();
    end;

    local procedure Host_TestField_LinesLast_3()
    begin
        Cell(2, 'Note:=testfield|Lines.Last|Quiet:=ok|Quiet.GoToRecord(20000) unused|Quiet.Row|Lines.Last',
            '{} No{MOD(testfield,K1)} {} {QMOD(ok)}[n1 ok quiet] quiet{} No{} {MOD(testfield,K1)}');
    end;

    [Test]
    procedure Card_Host_TestField_QuietLast()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_TestField_QuietLast();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_TestField_QuietLast()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_TestField_QuietLast();
        Observer.Verify();
    end;

    local procedure Host_TestField_QuietLast()
    begin
        Cell(2, 'Note:=testfield|Quiet.Last|Note:=ok|Lines.Last|Quiet.Filter.SetFilter(Line No. )|Quiet.Row|Lines.Last',
            '{} Yes{MOD(testfield,K1)} {} No{} {} quiet{} No{} {MOD(ok,K1)}[ok quiet quiet]');
    end;

    [Test]
    procedure Card_Host_Veto_HostGoToKey_1()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Veto_HostGoToKey_1();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_Veto_HostGoToKey_1()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Veto_HostGoToKey_1();
        Observer.Verify();
    end;

    local procedure Host_Veto_HostGoToKey_1()
    begin
        Cell(2, 'Note:=veto|GoToKey(H1)|Filter.SetFilter(Code H1)|Quiet.Row|Lines.Last',
            '{} Yes{MOD(veto,K1)} {} quiet{} No{} {}');
        Cell(2, 'Note:=veto|GoToKey(H1)|Lines.First|Quiet.Row|Lines.Last',
            '{} Yes{MOD(veto,K1)} No{} quiet{} No{} {}');
        Cell(2, 'Note:=veto|GoToKey(H1)|Lines.New|Quiet.Row|Lines.Last',
            '{} Yes{MOD(veto,K1)} ERR DB:ClientInsertDenied/New method failed because Insert is not allowed. Page = PGF {} quiet{} No{} {}');
        Cell(2, 'Note:=veto|GoToKey(H1)|Lines.Next|Quiet.Row|Lines.Last',
            '{} Yes{MOD(veto,K1)} No{} quiet{} No{} {}');
        Cell(2, 'Note:=veto|GoToKey(H1)|Lines.Previous|Quiet.Row|Lines.Last',
            '{} Yes{MOD(veto,K1)} No{} quiet{} No{} {}');
        Cell(2, 'Note:=veto|GoToKey(H1)|Quiet.New|Quiet.Row|Lines.Last',
            '{} Yes{MOD(veto,K1)} ERR DB:ClientInsertDenied/New method failed because Insert is not allowed. Page = PGF {} quiet{} No{} {}');
        Cell(2, 'Note:=veto|GoToKey(H1)|Quiet.Previous|Quiet.Row|Lines.Last',
            '{} Yes{MOD(veto,K1)} No{} quiet{} No{} {}');
        Cell(2, 'Note:=veto|GoToKey(H1)|Quiet:=error|Quiet.Row|Lines.Last',
            '{} Yes{MOD(veto,K1)} {} error{} No{QMOD(error)} {}');
        Cell(2, 'Note:=veto|GoToKey(H1)|Quiet:=testfield|Quiet.Row|Lines.Last',
            '{} Yes{MOD(veto,K1)} {} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Note:=veto|GoToKey(H1)|Quiet:=veto|Quiet.Row|Lines.Last',
            '{} Yes{MOD(veto,K1)} {} veto{} No{QMOD(veto)} {}');
    end;

    [Test]
    procedure Card_Host_Veto_HostGoToKey_2()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Veto_HostGoToKey_2();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_Veto_HostGoToKey_2()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Veto_HostGoToKey_2();
        Observer.Verify();
    end;

    local procedure Host_Veto_HostGoToKey_2()
    begin
        Cell(2, 'Note:=veto|GoToKey(H1)|SomeAction.Enabled|Note.AsInteger|Note.AssertEquals(n1)|Filter.CurrentKey|Note.Caption|Note.Editable|Note.Enabled|Note.ValidationErrorCount|Filter.Ascending|Filter.GetFilter(Code)|Caption|Editable|Note.Visible|Lines.Descr.Editable|Lines.Descr.Value|Quiet.Descr.AsInteger|Quiet.Descr.AssertEquals(quiet)|Quiet.Filter.CurrentKey|Quiet.Descr.Caption|Quiet.Descr.Editable|Quiet.Descr.Enabled|Quiet.Descr.Visible|Quiet.Filter.GetFilter(Line No.)|Quiet.Descr.ShowMandatory|Quiet.LineAction.Enabled|Quiet.Caption|Quiet.Editable|Quiet.Enabled|Quiet.ValidationErrorCount|Quiet.Visible|Quiet.Descr.ValidationErrorCount|Quiet.Row|Lines.Last',
            '{} Yes{MOD(veto,K1)} Yes{} ERR Argument/Invalid Conversion. Source: String, Destination: NavInteger.{} {} Code{} Note{} No{} Yes{} 0{} Yes{} {} <host> - H1{} Yes{} Yes{} No{} {} ERR Argument/Invalid Conversion. Source: String, Destination: NavInteger.{} {} Head Code,Line No.{} Descr{} No{} Yes{} Yes{} {} No{} Yes{} PGF Quiet Save Part{} Yes{} Yes{} 0{} Yes{} 0{} quiet{} No{} {}');
        Cell(2, 'Note:=veto|GoToKey(H1)|Note.Activate|Quiet.Row|Lines.Last',
            '{} Yes{MOD(veto,K1)} {} quiet{} No{} {}');
        Cell(2, 'Note:=veto|GoToKey(H1)|FindFirstField(Note n1)|Quiet.Row|Lines.Last',
            '{} Yes{MOD(veto,K1)} Yes{} quiet{} No{} {}');
        Cell(2, 'Note:=veto|GoToKey(H1)|FindPreviousField(Note n1)|Quiet.Row|Lines.Last',
            '{} Yes{MOD(veto,K1)} No{} quiet{} No{} {}');
        Cell(2, 'Note:=veto|GoToKey(H1)|Filter.SetCurrentKey(Code)|Quiet.Row|Lines.Last',
            '{} Yes{MOD(veto,K1)} {} quiet{} No{} {}');
        Cell(2, 'Note:=veto|GoToKey(H1)|Quiet.Filter.Ascending(false)|Quiet.Row|Lines.Last',
            '{} Yes{MOD(veto,K1)} {} quiet{} No{} {}');
        Cell(2, 'Note:=veto|GoToKey(H1)|Quiet.FindFirstField(Quiet.Descr quiet)|Quiet.Row|Lines.Last',
            '{} Yes{MOD(veto,K1)} Yes{} quiet{} No{} {}');
        Cell(2, 'Note:=veto|GoToKey(H1)|Quiet.FindNextField(Quiet.Descr quiet)|Quiet.Row|Lines.Last',
            '{} Yes{MOD(veto,K1)} Yes{} quiet{} No{} {}');
        Cell(2, 'Note:=veto|GoToKey(H1)|Quiet.FindPreviousField(Quiet.Descr quiet)|Quiet.Row|Lines.Last',
            '{} Yes{MOD(veto,K1)} No{} quiet{} No{} {}');
        Cell(2, 'Note:=veto|GoToKey(H1)|Quiet.FindPreviousField(Quiet.Descr quiet) unused|Quiet.Row|Lines.Last',
            '{} Yes{MOD(veto,K1)} {} quiet{} No{} {}');
    end;

    [Test]
    procedure Card_Host_Veto_HostGoToKey_3()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Veto_HostGoToKey_3();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_Veto_HostGoToKey_3()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Veto_HostGoToKey_3();
        Observer.Verify();
    end;

    local procedure Host_Veto_HostGoToKey_3()
    begin
        Cell(2, 'Note:=veto|GoToKey(H1)|Quiet.GoToKey(H1 10000)|Quiet.Row|Lines.Last',
            '{} Yes{MOD(veto,K1)} Yes{} quiet{} No{} {}');
        Cell(2, 'Note:=veto|GoToKey(H1)|Quiet.GoToKey(H1 99) unused|Quiet.Row|Lines.Last',
            '{} Yes{MOD(veto,K1)} ERR TestRowNotFound/The row does not exist on the TestPage.{} quiet{} No{} {}');
        Cell(2, 'Note:=veto|GoToKey(H1)|Quiet.GoToRecord(10000)|Quiet.Row|Lines.Last',
            '{} Yes{MOD(veto,K1)} Yes{} quiet{} No{} {}');
        Cell(2, 'Note:=veto|GoToKey(H1)|Quiet.GoToRecord(20000) unused|Quiet.Row|Lines.Last',
            '{} Yes{MOD(veto,K1)} {} quiet{} No{} {}');
    end;

    [Test]
    procedure Card_Host_Veto_QuietLast()
    // CLAIM: on a Card the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Host_Veto_QuietLast();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Host_Veto_QuietLast()
    // CLAIM: on a Document the save of the host fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Host_Veto_QuietLast();
        Observer.Verify();
    end;

    local procedure Host_Veto_QuietLast()
    begin
        Cell(2, 'Note:=veto|Quiet.Last|OK.Invoke|Quiet.Row|Lines.Last',
            '{} Yes{MOD(veto,K1)} {} ERR TestPageNotOpened/The TestPage is not open.{} ERR TestPageNotOpened/The TestPage is not open.{} ERR TestPageNotOpened/The TestPage is not open.{}');
    end;

    [Test]
    procedure Card_Line_Empty_QuietNext()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Empty_QuietNext();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Empty_QuietNext()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Empty_QuietNext();
        Observer.Verify();
    end;

    local procedure Line_Empty_QuietNext()
    begin
        Cell(2, 'Quiet:=empty|Quiet.Next|Quiet:=fine|OK.Invoke',
            '{} No{QMOD(empty)} {} {QMOD(fine)}[n1 fine quiet] ERR TestPageNotOpened/The TestPage is not open.{}');
    end;

    [Test]
    procedure Card_Line_Error_QuietFilter_1()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Error_QuietFilter_1();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Error_QuietFilter_1()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Error_QuietFilter_1();
        Observer.Verify();
    end;

    local procedure Line_Error_QuietFilter_1()
    begin
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|SomeAction.Invoke|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} {} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|SomeAction.Enabled|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} Yes{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Note.AsInteger|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} ERR Argument/Invalid Conversion. Source: String, Destination: NavInteger.{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Note.AssertEquals(n1)|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} {} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Filter.CurrentKey|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} Code{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Edit.Invoke|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} {} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Note.Activate|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} {} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Note.Caption|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} Note{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Note.Editable|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} No{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Note.Enabled|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} Yes{} error{} No{} {}');
    end;

    [Test]
    procedure Card_Line_Error_QuietFilter_2()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Error_QuietFilter_2();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Error_QuietFilter_2()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Error_QuietFilter_2();
        Observer.Verify();
    end;

    local procedure Line_Error_QuietFilter_2()
    begin
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Note.ValidationErrorCount|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} 0{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|FindFirstField(Note n1)|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} Yes{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|FindPreviousField(Note n1)|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} No{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|First|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} Yes{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Filter.Ascending|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} Yes{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Filter.GetFilter(Code)|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} {} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Filter.SetCurrentKey(Code)|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} {} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Caption|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} <host> - H1{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Editable|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} Yes{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Previous|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} No{} error{} No{} {}');
    end;

    [Test]
    procedure Card_Line_Error_QuietFilter_3()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Error_QuietFilter_3();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Error_QuietFilter_3()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Error_QuietFilter_3();
        Observer.Verify();
    end;

    local procedure Line_Error_QuietFilter_3()
    begin
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Note.Value|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} n1{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Note.Visible|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} Yes{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Lines.Descr.Editable|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} No{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Lines.First|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} No{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Lines.New|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} ERR DB:ClientInsertDenied/New method failed because Insert is not allowed. Page = PGF {} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Lines.Next|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} No{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Lines.Previous|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} No{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Lines.Descr.Value|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} {} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Descr.Activate|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} {} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Descr.AsInteger|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} ERR Argument/Invalid Conversion. Source: String, Destination: NavInteger.{} error{} No{} {}');
    end;

    [Test]
    procedure Card_Line_Error_QuietFilter_4()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Error_QuietFilter_4();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Error_QuietFilter_4()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Error_QuietFilter_4();
        Observer.Verify();
    end;

    local procedure Line_Error_QuietFilter_4()
    begin
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Descr.AssertEquals(quiet)|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} ERR TestAssertEquals/AssertEquals for Field: Descr Expected = ''quiet'', Actual = ''{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Filter.Ascending(false)|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} {} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Descr.Caption|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} Descr{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Descr.Editable|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} No{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Descr.Enabled|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} Yes{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Filter.SetCurrentKey(Line No.)|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} {} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Descr.Visible|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} Yes{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.FindNextField(Quiet.Descr quiet)|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} No{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.FindNextField(Quiet.Descr quiet) unused|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} {} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.FindPreviousField(Quiet.Descr quiet)|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} No{} error{} No{} {}');
    end;

    [Test]
    procedure Card_Line_Error_QuietFilter_5()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Error_QuietFilter_5();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Error_QuietFilter_5()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Error_QuietFilter_5();
        Observer.Verify();
    end;

    local procedure Line_Error_QuietFilter_5()
    begin
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.FindPreviousField(Quiet.Descr quiet) unused|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} {} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.GoToKey(H1 10000)|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} Yes{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.GoToKey(H1 99) unused|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} ERR TestRowNotFound/The row does not exist on the TestPage.{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Descr.ShowMandatory|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} No{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.New|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} ERR DB:ClientInsertDenied/New method failed because Insert is not allowed. Page = PGF {} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.LineAction.Enabled|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} Yes{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Caption|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} PGF Quiet Save Part{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Editable|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} Yes{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Enabled|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} Yes{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Visible|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} Yes{} error{} No{} {}');
    end;

    [Test]
    procedure Card_Line_Error_QuietFilter_6()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Error_QuietFilter_6();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Error_QuietFilter_6()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Error_QuietFilter_6();
        Observer.Verify();
    end;

    local procedure Line_Error_QuietFilter_6()
    begin
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Previous|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} No{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.GoToRecord(10000)|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} Yes{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.GoToRecord(20000) unused|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} ERR TestRowNotFound/The row does not exist on the TestPage.{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Descr.ValidationErrorCount|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} 0{} error{} No{} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Note:=error|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} {} error{} No{MOD(error,K1)} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Note:=testfield|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} {} error{} No{MOD(testfield,K1)} {MOD(testfield,K1)}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Note:=veto|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} {} error{} No{MOD(veto,K1)} {}');
        Cell(2, 'Quiet:=error|Quiet.Filter.SetFilter(Line No. 20000)|Quiet:=ok|Lines.Last|Quiet.Filter.SetFilter(Line No. )|Quiet.Row|Lines.Last',
            '{} {QMOD(error)} {} No{} {} ok{} No{} {}');
    end;

    [Test]
    procedure Card_Line_Error_QuietLast()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Error_QuietLast();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Error_QuietLast()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Error_QuietLast();
        Observer.Verify();
    end;

    local procedure Line_Error_QuietLast()
    begin
        Cell(2, 'Quiet:=error|Quiet.Last|Quiet:=fine',
            '{} Yes{QMOD(error)} {} {}');
    end;

    [Test]
    procedure Card_Line_Error_QuietNext_1()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Error_QuietNext_1();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Error_QuietNext_1()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Error_QuietNext_1();
        Observer.Verify();
    end;

    local procedure Line_Error_QuietNext_1()
    begin
        Cell(2, 'Quiet:=error|Quiet.Next|Note:=ok|Quiet:=fine|Lines.Last',
            '{} No{QMOD(error)} {} {MOD(ok,K1)}[ok quiet quiet] No{} {}');
    end;

    [Test]
    procedure Card_Line_Error_QuietNext_2()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Error_QuietNext_2();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Error_QuietNext_2()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Error_QuietNext_2();
        Observer.Verify();
    end;

    local procedure Line_Error_QuietNext_2()
    begin
        Cell(2, 'Quiet:=error|Quiet.Next|Quiet.Descr.Activate|Lines.Last',
            '{} No{QMOD(error)} {} No{} {}');
    end;

    [Test]
    procedure Card_Line_TestField_LinesLast_1()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_TestField_LinesLast_1();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_TestField_LinesLast_1()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_TestField_LinesLast_1();
        Observer.Verify();
    end;

    local procedure Line_TestField_LinesLast_1()
    begin
        Cell(2, 'Quiet:=testfield|Lines.Last|Previous|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} No{} testfield{} No{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Lines.Last|Lines.First|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} No{} testfield{} No{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Lines.Last|Lines.New|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} ERR DB:ClientInsertDenied/New method failed because Insert is not allowed. Page = PGF {} testfield{} No{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Lines.Last|Lines.Next|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} No{} testfield{} No{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Lines.Last|Lines.Previous|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} No{} testfield{} No{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet.FindNextField(Quiet.Descr quiet)|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} No{QMOD(testfield)} testfield{} No{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet.FindNextField(Quiet.Descr quiet) unused|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {QMOD(testfield)} testfield{} No{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet.FindPreviousField(Quiet.Descr quiet)|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} No{} testfield{} No{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet.FindPreviousField(Quiet.Descr quiet) unused|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} testfield{} No{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet.Previous|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} No{} testfield{} No{} {QMOD(testfield)}');
    end;

    [Test]
    procedure Card_Line_TestField_LinesLast_2()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_TestField_LinesLast_2();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_TestField_LinesLast_2()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_TestField_LinesLast_2();
        Observer.Verify();
    end;

    local procedure Line_TestField_LinesLast_2()
    begin
        Cell(2, 'Quiet:=testfield|Lines.Last|Note:=ok|GoToKey(H1)|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} Yes{MOD(ok,K1)}[ok quiet quiet] testfield{} No{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Lines.Last|Note:=ok|OK.Invoke|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} {MOD(ok,K1) QMOD(testfield)}[ok quiet quiet] testfield{} No{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Lines.Last|Note:=ok|Previous|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{MOD(ok,K1)}[ok quiet quiet] testfield{} No{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Lines.Last|Note:=ok|Lines.First|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{} testfield{} No{} {MOD(ok,K1) QMOD(testfield)}[ok quiet quiet]');
        Cell(2, 'Quiet:=testfield|Lines.Last|Note:=ok|Lines.New|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} ERR DB:ClientInsertDenied/New method failed because Insert is not allowed. Page = PGF {} testfield{} No{} {MOD(ok,K1) QMOD(testfield)}[ok quiet quiet]');
        Cell(2, 'Quiet:=testfield|Lines.Last|Note:=ok|Lines.Next|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{} testfield{} No{} {MOD(ok,K1) QMOD(testfield)}[ok quiet quiet]');
        Cell(2, 'Quiet:=testfield|Lines.Last|Note:=ok|Lines.Previous|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{} testfield{} No{} {MOD(ok,K1) QMOD(testfield)}[ok quiet quiet]');
        Cell(2, 'Quiet:=testfield|Lines.Last|Note:=ok|Lines.Descr.SetValue(x)|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} ERR TestRowNotFound/The row does not exist on the TestPage.{MOD(ok,K1)}[ok quiet quiet] testfield{} No{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Lines.Last|Note:=ok|Quiet.New|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} ERR DB:ClientInsertDenied/New method failed because Insert is not allowed. Page = PGF {} testfield{} No{} {MOD(ok,K1) QMOD(testfield)}[ok quiet quiet]');
        Cell(2, 'Quiet:=testfield|Lines.Last|Note:=ok|Note:=fine|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} {} testfield{} No{} {MOD(fine,K1) QMOD(testfield)}[fine quiet quiet]');
    end;

    [Test]
    procedure Card_Line_TestField_LinesLast_3()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_TestField_LinesLast_3();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_TestField_LinesLast_3()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_TestField_LinesLast_3();
        Observer.Verify();
    end;

    local procedure Line_TestField_LinesLast_3()
    begin
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet:=ok|Lines.Last|Previous|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{} No{} ok{} No{} {QMOD(ok)}[n1 ok quiet]');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet:=ok|Lines.Last|Lines.First|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{} No{} ok{} No{} {QMOD(ok)}[n1 ok quiet]');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet:=ok|Lines.Last|Lines.New|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{} ERR DB:ClientInsertDenied/New method failed because Insert is not allowed. Page = PGF {} ok{} No{} {QMOD(ok)}[n1 ok quiet]');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet:=ok|Lines.Last|Lines.Next|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{} No{} ok{} No{} {QMOD(ok)}[n1 ok quiet]');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet:=ok|Lines.Last|Lines.Previous|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{} No{} ok{} No{} {QMOD(ok)}[n1 ok quiet]');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet:=ok|Lines.Last|Lines.Descr.SetValue(x)|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{} ERR TestRowNotFound/The row does not exist on the TestPage.{} ok{} No{} {QMOD(ok)}[n1 ok quiet]');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet:=ok|Lines.Last|Quiet.FindPreviousField(Quiet.Descr quiet)|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{} No{} ok{} No{} {QMOD(ok)}[n1 ok quiet]');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet:=ok|Lines.Last|Quiet.FindPreviousField(Quiet.Descr quiet) unused|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{} {} ok{} No{} {QMOD(ok)}[n1 ok quiet]');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet:=ok|Lines.Last|Quiet.First|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{} Yes{} ok{} No{} {QMOD(ok)}[n1 ok quiet]');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet:=ok|Lines.Last|Quiet.Last|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{} Yes{QMOD(ok)}[n1 ok quiet] quiet{} No{} {}');
    end;

    [Test]
    procedure Card_Line_TestField_LinesLast_4()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_TestField_LinesLast_4();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_TestField_LinesLast_4()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_TestField_LinesLast_4();
        Observer.Verify();
    end;

    local procedure Line_TestField_LinesLast_4()
    begin
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet:=ok|Lines.Last|Quiet.New|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{} ERR DB:ClientInsertDenied/New method failed because Insert is not allowed. Page = PGF {} ok{} No{} {QMOD(ok)}[n1 ok quiet]');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet:=ok|Lines.Last|Quiet.Previous|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{} No{} ok{} No{} {QMOD(ok)}[n1 ok quiet]');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet:=ok|Lines.Last|Note:=fine|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{} {} ok{} No{} {MOD(fine,K1) QMOD(ok)}[fine ok quiet]');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet:=ok|Lines.Last|Quiet:=fine|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{} {} fine{} No{} {QMOD(fine)}[n1 fine quiet]');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet:=ok|Quiet.Next|Note:=fine|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} Yes{QMOD(ok)}[n1 ok quiet] {} quiet{} No{} {MOD(fine,K1)}[fine ok quiet]');
    end;

    [Test]
    procedure Card_Line_TestField_LinesLast_5()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_TestField_LinesLast_5();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_TestField_LinesLast_5()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_TestField_LinesLast_5();
        Observer.Verify();
    end;

    local procedure Line_TestField_LinesLast_5()
    begin
        Cell(2, 'Quiet:=testfield|Lines.Last|SomeAction.Enabled|Note.AsInteger|Note.AssertEquals(n1)|Filter.CurrentKey|Note.Caption|Note.Editable|Note.Enabled|Note.ValidationErrorCount|Filter.Ascending|Filter.GetFilter(Code)|Caption|Editable|Note.Value|Note.Visible|Lines.Descr.Editable|Lines.Descr.Value|Quiet.Descr.AsInteger|Quiet.Descr.AssertEquals(quiet)|Quiet.Filter.CurrentKey|Quiet.Descr.Caption|Quiet.Descr.Editable|Quiet.Descr.Enabled|Quiet.Descr.Visible|Quiet.Filter.GetFilter(Line No.)|Quiet.Descr.ShowMandatory|Quiet.LineAction.Enabled|Quiet.Caption|Quiet.Editable|Quiet.Enabled|Quiet.Visible|Quiet.Descr.ValidationErrorCount|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} Yes{} ERR Argument/Invalid Conversion. Source: String, Destination: NavInteger.{} {} Code{} Note{} No{} Yes{} 0{} Yes{} {} <host> - H1{} Yes{} n1{} Yes{} No{} {} ERR Argument/Invalid Conversion. Source: String, Destination: NavInteger.{} ERR TestAssertEquals/AssertEquals for Field: Descr Expected = ''quiet'', Actual = ''{} Head Code,Line No.{} Descr{} No{} Yes{} Yes{} {} No{} Yes{} PGF Quiet Save Part{} Yes{} Yes{} Yes{} 0{} testfield{} No{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Lines.Last|Edit.Invoke|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} testfield{} No{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Lines.Last|Note.Activate|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} testfield{} No{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Lines.Last|FindPreviousField(Note n1)|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} No{} testfield{} No{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Lines.Last|View.Invoke|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} testfield{} No{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet.Descr.Activate|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} testfield{} No{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet.Filter.SetFilter(Line No. 10000)|Quiet.First|Quiet.Row',
            '{} No{QMOD(testfield)} {QMOD(testfield)} Yes{} testfield{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet.Filter.SetFilter(Line No. 10000)|Quiet.Last|Quiet.Row',
            '{} No{QMOD(testfield)} {QMOD(testfield)} Yes{QMOD(testfield)} testfield{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet.Filter.SetFilter(Line No. 20000)|GoToKey(H1)',
            '{} No{QMOD(testfield)} {QMOD(testfield)} Yes{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet.Filter.SetFilter(Line No. 20000)|OK.Invoke',
            '{} No{QMOD(testfield)} {QMOD(testfield)} {QMOD(testfield)} {QMOD(testfield)}');
    end;

    [Test]
    procedure Card_Line_TestField_LinesLast_6()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_TestField_LinesLast_6();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_TestField_LinesLast_6()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_TestField_LinesLast_6();
        Observer.Verify();
    end;

    local procedure Line_TestField_LinesLast_6()
    begin
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet.Filter.SetFilter(Line No. 20000)|Lines.Descr.SetValue(x)|Quiet.Row',
            '{} No{QMOD(testfield)} {QMOD(testfield)} ERR TestRowNotFound/The row does not exist on the TestPage.{} testfield{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Descr.Activate|Lines.Last',
            '{} No{QMOD(testfield)} {QMOD(testfield)} {} No{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet.Filter.SetFilter(Line No. 20000)|Note:=ok|Lines.Last',
            '{} No{QMOD(testfield)} {QMOD(testfield)} {} No{} {MOD(ok,K1) QMOD(testfield)}[ok quiet quiet]');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet.Filter.SetFilter(Line No. 20000)|Note:=ok|Quiet:=fine|Lines.Last',
            '{} No{QMOD(testfield)} {QMOD(testfield)} {} {MOD(ok,K1)}[ok quiet quiet] No{} {QMOD(fine)}[ok fine quiet]');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet.Filter.SetFilter(Line No. 20000)|Quiet:=fine|GoToKey(H1)',
            '{} No{QMOD(testfield)} {QMOD(testfield)} {} Yes{} {QMOD(fine)}[n1 fine quiet]');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet.Filter.Ascending(false)|Quiet.Next|Quiet.Row',
            '{} No{QMOD(testfield)} {QMOD(testfield)} No{QMOD(testfield)} testfield{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet.Filter.SetCurrentKey(Line No.)|Quiet.Row|Quiet:=fine|Lines.Last',
            '{} No{QMOD(testfield)} {QMOD(testfield)} testfield{} {} No{} {QMOD(fine)}[n1 fine quiet]');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet.GoToKey(H1 10000)|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} Yes{} testfield{} No{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet.GoToKey(H1 99) unused|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} ERR TestRowNotFound/The row does not exist on the TestPage.{QMOD(testfield)} testfield{} No{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet.Next|Quiet.Filter.SetFilter(Line No. )|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} No{QMOD(testfield)} {QMOD(testfield)} testfield{} No{} {QMOD(testfield)}');
    end;

    [Test]
    procedure Card_Line_TestField_LinesLast_7()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_TestField_LinesLast_7();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_TestField_LinesLast_7()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_TestField_LinesLast_7();
        Observer.Verify();
    end;

    local procedure Line_TestField_LinesLast_7()
    begin
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet.GoToRecord(10000)|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} Yes{} testfield{} No{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet.GoToRecord(20000) unused|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} ERR TestRowNotFound/The row does not exist on the TestPage.{QMOD(testfield)} testfield{} No{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Lines.Last|Note:=ok|SomeAction.Enabled|Note.AsInteger|Note.AssertEquals(n1)|Filter.CurrentKey|Note.Caption|Note.Editable|Note.Enabled|Note.ValidationErrorCount|Filter.Ascending|Filter.GetFilter(Code)|Caption|Editable|Note.Value|Note.Visible|Lines.Descr.Editable|Lines.Descr.Value|Quiet.Descr.AsInteger|Quiet.Descr.AssertEquals(quiet)|Quiet.Filter.CurrentKey|Quiet.Descr.Caption|Quiet.Descr.Editable|Quiet.Descr.Enabled|Quiet.Descr.Visible|Quiet.Filter.GetFilter(Line No.)|Quiet.Descr.ShowMandatory|Quiet.LineAction.Enabled|Quiet.Caption|Quiet.Editable|Quiet.Enabled|Quiet.Visible|Quiet.Descr.ValidationErrorCount|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} Yes{} ERR Argument/Invalid Conversion. Source: String, Destination: NavInteger.{} ERR TestAssertEquals/AssertEquals for Field: Note Expected = ''n1'', Actual = ''ok''{} Code{} Note{} No{} Yes{} 0{} Yes{} {} <host> - H1{} Yes{} ok{} Yes{} No{} {} ERR Argument/Invalid Conversion. Source: String, Destination: NavInteger.{} ERR TestAssertEquals/AssertEquals for Field: Descr Expected = ''quiet'', Actual = ''{} Head Code,Line No.{} Descr{} No{} Yes{} Yes{} {} No{} Yes{} PGF Quiet Save Part{} Yes{} Yes{} Yes{} 0{} testfield{} No{} {MOD(ok,K1) QMOD(testfield)}[ok quiet quiet]');
        Cell(2, 'Quiet:=testfield|Lines.Last|Note:=ok|Edit.Invoke|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} {} testfield{} No{} {MOD(ok,K1) QMOD(testfield)}[ok quiet quiet]');
        Cell(2, 'Quiet:=testfield|Lines.Last|Note:=ok|Note.Activate|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} {} testfield{} No{} {MOD(ok,K1) QMOD(testfield)}[ok quiet quiet]');
        Cell(2, 'Quiet:=testfield|Lines.Last|Note:=ok|FindPreviousField(Note n1)|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{MOD(ok,K1)}[ok quiet quiet] testfield{} No{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Lines.Last|Note:=ok|Quiet.Descr.Activate|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} {MOD(ok,K1)}[ok quiet quiet] testfield{} No{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet:=ok|Lines.Last|SomeAction.Enabled|Note.AsInteger|Note.AssertEquals(n1)|Filter.CurrentKey|Note.Caption|Note.Editable|Note.Enabled|Note.ValidationErrorCount|Filter.Ascending|Filter.GetFilter(Code)|Caption|Editable|Note.Value|Note.Visible|Lines.Descr.Editable|Lines.Descr.Value|Quiet.Descr.AsInteger|Quiet.Descr.AssertEquals(quiet)|Quiet.Filter.CurrentKey|Quiet.Descr.Caption|Quiet.Descr.Editable|Quiet.Descr.Enabled|Quiet.Descr.Visible|Quiet.Filter.GetFilter(Line No.)|Quiet.Descr.ShowMandatory|Quiet.LineAction.Enabled|Quiet.Caption|Quiet.Editable|Quiet.Enabled|Quiet.ValidationErrorCount|Quiet.Visible|Quiet.Descr.ValidationErrorCount|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{} Yes{} ERR Argument/Invalid Conversion. Source: String, Destination: NavInteger.{} {} Code{} Note{} No{} Yes{} 0{} Yes{} {} <host> - H1{} Yes{} n1{} Yes{} No{} {} ERR Argument/Invalid Conversion. Source: String, Destination: NavInteger.{} ERR TestAssertEquals/AssertEquals for Field: Descr Expected = ''quiet'', Actual = ''{} Head Code,Line No.{} Descr{} No{} Yes{} Yes{} {} No{} Yes{} PGF Quiet Save Part{} Yes{} Yes{} 0{} Yes{} 0{} ok{} No{} {QMOD(ok)}[n1 ok quiet]');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet:=ok|Lines.Last|Edit.Invoke|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{} {} ok{} No{} {QMOD(ok)}[n1 ok quiet]');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet:=ok|Lines.Last|Note.Activate|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{} {} ok{} No{} {QMOD(ok)}[n1 ok quiet]');
    end;

    [Test]
    procedure Card_Line_TestField_LinesLast_8()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_TestField_LinesLast_8();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_TestField_LinesLast_8()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_TestField_LinesLast_8();
        Observer.Verify();
    end;

    local procedure Line_TestField_LinesLast_8()
    begin
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet:=ok|Lines.Last|FindPreviousField(Note n1)|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{} No{} ok{} No{} {QMOD(ok)}[n1 ok quiet]');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet:=ok|Lines.Last|View.Invoke|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{} {} ok{} No{} {QMOD(ok)}[n1 ok quiet]');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet:=ok|Lines.Last|Quiet.Descr.Activate|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{} {} ok{} No{} {QMOD(ok)}[n1 ok quiet]');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet:=ok|Lines.Last|Quiet.Filter.SetFilter(Line No. )|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{} {QMOD(ok)}[n1 ok quiet] ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet:=ok|Lines.Last|Quiet.Filter.Ascending(false)|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{} {QMOD(ok)}[n1 ok quiet] quiet{} No{} {}');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet:=ok|Lines.Last|Quiet.FindFirstField(Quiet.Descr quiet)|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{} Yes{QMOD(ok)}[n1 ok quiet] quiet{} No{} {}');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet:=ok|Lines.Last|Quiet.FindNextField(Quiet.Descr quiet)|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{} Yes{QMOD(ok)}[n1 ok quiet] quiet{} No{} {}');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet:=ok|Lines.Last|Quiet.FindNextField(Quiet.Descr quiet) unused|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{} {QMOD(ok)}[n1 ok quiet] quiet{} No{} {}');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet:=ok|Lines.Last|Quiet.GoToKey(H1 10000)|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{} Yes{} ok{} No{} {QMOD(ok)}[n1 ok quiet]');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet:=ok|Lines.Last|Quiet.GoToKey(H1 99) unused|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{} ERR TestRowNotFound/The row does not exist on the TestPage.{QMOD(ok)}[n1 ok quiet] ok{} No{} {}');
    end;

    [Test]
    procedure Card_Line_TestField_LinesLast_9()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_TestField_LinesLast_9();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_TestField_LinesLast_9()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_TestField_LinesLast_9();
        Observer.Verify();
    end;

    local procedure Line_TestField_LinesLast_9()
    begin
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet:=ok|Lines.Last|Quiet.LineAction.Invoke|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{} {QMOD(ok) ACTION}[n1 ok quiet] ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet:=ok|Lines.Last|Quiet.GoToRecord(10000)|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{} Yes{} ok{} No{} {QMOD(ok)}[n1 ok quiet]');
        Cell(2, 'Quiet:=testfield|Lines.Last|Quiet:=ok|Lines.Last|Quiet.GoToRecord(20000) unused|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{} {QMOD(ok)}[n1 ok quiet] quiet{} No{} {}');
    end;

    [Test]
    procedure Card_Line_TestField_QuietCall()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_TestField_QuietCall();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_TestField_QuietCall()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_TestField_QuietCall();
        Observer.Verify();
    end;

    local procedure Line_TestField_QuietCall()
    begin
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 10000)|Quiet.First|Quiet.Row',
            '{} {QMOD(testfield)} Yes{} testfield{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 10000)|Quiet.Last|Quiet.Row',
            '{} {QMOD(testfield)} Yes{QMOD(testfield)} testfield{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetCurrentKey(Line No.)|Quiet.Next|Quiet.Row',
            '{} {QMOD(testfield)} No{QMOD(testfield)} testfield{} {QMOD(testfield)}');
    end;

    [Test]
    procedure Card_Line_TestField_QuietFilter_1()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_TestField_QuietFilter_1();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_TestField_QuietFilter_1()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_TestField_QuietFilter_1();
        Observer.Verify();
    end;

    local procedure Line_TestField_QuietFilter_1()
    begin
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|SomeAction.Enabled|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} Yes{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Note.AsInteger|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} ERR Argument/Invalid Conversion. Source: String, Destination: NavInteger.{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Note.AssertEquals(n1)|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} {} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Filter.CurrentKey|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} Code{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Note.Caption|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} Note{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Note.Editable|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} No{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Note.Enabled|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} Yes{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Note.ValidationErrorCount|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} 0{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|FindPreviousField(Note n1)|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} No{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Filter.Ascending|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} Yes{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
    end;

    [Test]
    procedure Card_Line_TestField_QuietFilter_2()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_TestField_QuietFilter_2();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_TestField_QuietFilter_2()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_TestField_QuietFilter_2();
        Observer.Verify();
    end;

    local procedure Line_TestField_QuietFilter_2()
    begin
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Filter.GetFilter(Code)|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} {} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|GoToKey(H1)|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} Yes{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Caption|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} <host> - H1{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Editable|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} Yes{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Previous|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} No{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Note.Value|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} n1{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Note.Visible|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} Yes{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Lines.Descr.Editable|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} No{QMOD(testfield)} testfield{} No{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Lines.First|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} No{QMOD(testfield)} testfield{} No{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Lines.New|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} ERR DB:ClientInsertDenied/New method failed because Insert is not allowed. Page = PGF {QMOD(testfield)} testfield{} No{} {QMOD(testfield)}');
    end;

    [Test]
    procedure Card_Line_TestField_QuietFilter_3()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_TestField_QuietFilter_3();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_TestField_QuietFilter_3()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_TestField_QuietFilter_3();
        Observer.Verify();
    end;

    local procedure Line_TestField_QuietFilter_3()
    begin
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Lines.Next|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} No{QMOD(testfield)} testfield{} No{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Lines.Previous|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} No{QMOD(testfield)} testfield{} No{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Lines.Descr.Value|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} {QMOD(testfield)} testfield{} No{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Lines.Descr.SetValue(x)|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} ERR TestRowNotFound/The row does not exist on the TestPage.{QMOD(testfield)} testfield{} No{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Descr.Activate|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} {} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Descr.AsInteger|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} ERR Argument/Invalid Conversion. Source: String, Destination: NavInteger.{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Descr.AssertEquals(quiet)|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} ERR TestAssertEquals/AssertEquals for Field: Descr Expected = ''quiet'', Actual = ''{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Filter.SetFilter(Line No. )|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} {QMOD(testfield)} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Filter.Ascending(false)|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} {QMOD(testfield)} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Descr.Caption|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} Descr{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
    end;

    [Test]
    procedure Card_Line_TestField_QuietFilter_4()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_TestField_QuietFilter_4();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_TestField_QuietFilter_4()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_TestField_QuietFilter_4();
        Observer.Verify();
    end;

    local procedure Line_TestField_QuietFilter_4()
    begin
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Descr.Editable|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} No{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Descr.Enabled|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} Yes{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Filter.SetCurrentKey(Line No.)|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} {QMOD(testfield)} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Descr.Visible|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} Yes{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.FindNextField(Quiet.Descr quiet)|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} No{QMOD(testfield)} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.FindNextField(Quiet.Descr quiet) unused|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} {QMOD(testfield)} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.FindPreviousField(Quiet.Descr quiet)|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} No{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.FindPreviousField(Quiet.Descr quiet) unused|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} {} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.GoToKey(H1 10000)|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} Yes{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.GoToKey(H1 99) unused|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} ERR TestRowNotFound/The row does not exist on the TestPage.{QMOD(testfield)} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
    end;

    [Test]
    procedure Card_Line_TestField_QuietFilter_5()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_TestField_QuietFilter_5();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_TestField_QuietFilter_5()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_TestField_QuietFilter_5();
        Observer.Verify();
    end;

    local procedure Line_TestField_QuietFilter_5()
    begin
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Descr.ShowMandatory|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} No{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.New|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} ERR DB:ClientInsertDenied/New method failed because Insert is not allowed. Page = PGF {} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.LineAction.Enabled|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} Yes{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Caption|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} PGF Quiet Save Part{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Editable|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} Yes{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Enabled|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} Yes{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Visible|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} Yes{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Previous|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} No{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.GoToRecord(10000)|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} Yes{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.GoToRecord(20000) unused|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} ERR TestRowNotFound/The row does not exist on the TestPage.{QMOD(testfield)} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
    end;

    [Test]
    procedure Card_Line_TestField_QuietFilter_6()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_TestField_QuietFilter_6();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_TestField_QuietFilter_6()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_TestField_QuietFilter_6();
        Observer.Verify();
    end;

    local procedure Line_TestField_QuietFilter_6()
    begin
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Descr.ValidationErrorCount|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} 0{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Note:=error|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} {QMOD(testfield)} testfield{} No{MOD(error,K1)} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Note:=testfield|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} {QMOD(testfield)} testfield{} No{MOD(testfield,K1)} {MOD(testfield,K1)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Note:=veto|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} {QMOD(testfield)} testfield{} No{MOD(veto,K1)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet:=ok|Lines.Last|SomeAction.Invoke|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] {} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet:=ok|Lines.Last|SomeAction.Enabled|Note.AsInteger|Note.AssertEquals(n1)|Filter.CurrentKey|Note.Caption|Note.Editable|Note.Enabled|Note.ValidationErrorCount|Filter.Ascending|Filter.GetFilter(Code)|Caption|Editable|Note.Value|Note.Visible|Lines.Descr.Editable|Lines.Descr.Value|Quiet.Descr.AsInteger|Quiet.Descr.AssertEquals(quiet)|Quiet.Descr.Caption|Quiet.Descr.Editable|Quiet.Descr.Enabled|Quiet.Descr.Visible|Quiet.Descr.ShowMandatory|Quiet.LineAction.Enabled|Quiet.Caption|Quiet.Editable|Quiet.Enabled|Quiet.Visible|Quiet.Descr.ValidationErrorCount|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] Yes{} ERR Argument/Invalid Conversion. Source: String, Destination: NavInteger.{} {} Code{} Note{} No{} Yes{} 0{} Yes{} {} <host> - H1{} Yes{} n1{} Yes{} No{} {} ERR Argument/Invalid Conversion. Source: String, Destination: NavInteger.{} ERR TestAssertEquals/AssertEquals for Field: Descr Expected = ''quiet'', Actual = ''{} Descr{} No{} Yes{} Yes{} No{} Yes{} PGF Quiet Save Part{} Yes{} Yes{} Yes{} 0{} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet:=ok|Lines.Last|Edit.Invoke|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] {} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet:=ok|Lines.Last|Note.Activate|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] {} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet:=ok|Lines.Last|Filter.SetFilter(Code H1)|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] {} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet:=ok|Lines.Last|FindFirstField(Note n1)|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] Yes{} ok{} No{} {}');
    end;

    [Test]
    procedure Card_Line_TestField_QuietFilter_7()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_TestField_QuietFilter_7();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_TestField_QuietFilter_7()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_TestField_QuietFilter_7();
        Observer.Verify();
    end;

    local procedure Line_TestField_QuietFilter_7()
    begin
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet:=ok|Lines.Last|FindPreviousField(Note n1)|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] No{} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet:=ok|Lines.Last|First|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] Yes{} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet:=ok|Lines.Last|GoToKey(H1)|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] Yes{} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet:=ok|Lines.Last|Filter.SetCurrentKey(Code)|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] {} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet:=ok|Lines.Last|OK.Invoke|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] {} ERR TestPageNotOpened/The TestPage is not open.{} ERR TestPageNotOpened/The TestPage is not open.{} ERR TestPageNotOpened/The TestPage is not open.{}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet:=ok|Lines.Last|Previous|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] No{} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet:=ok|Lines.Last|View.Invoke|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] {} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet:=ok|Lines.Last|Lines.First|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] No{} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet:=ok|Lines.Last|Lines.New|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] ERR DB:ClientInsertDenied/New method failed because Insert is not allowed. Page = PGF {} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet:=ok|Lines.Last|Lines.Next|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] No{} ok{} No{} {}');
    end;

    [Test]
    procedure Card_Line_TestField_QuietFilter_8()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_TestField_QuietFilter_8();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_TestField_QuietFilter_8()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_TestField_QuietFilter_8();
        Observer.Verify();
    end;

    local procedure Line_TestField_QuietFilter_8()
    begin
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet:=ok|Lines.Last|Lines.Previous|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] No{} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet:=ok|Lines.Last|Lines.Descr.SetValue(x)|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] ERR TestRowNotFound/The row does not exist on the TestPage.{} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet:=ok|Lines.Last|Quiet.Descr.Activate|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] {} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet:=ok|Lines.Last|Quiet.GoToKey(H1 10000)|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] Yes{} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet:=ok|Lines.Last|Quiet.GoToKey(H1 99) unused|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] ERR TestRowNotFound/The row does not exist on the TestPage.{} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet:=ok|Lines.Last|Quiet.New|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] ERR DB:ClientInsertDenied/New method failed because Insert is not allowed. Page = PGF {} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet:=ok|Lines.Last|Quiet.GoToRecord(10000)|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] Yes{} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet:=ok|Lines.Last|Quiet.GoToRecord(20000) unused|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] {} quiet{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet:=ok|Lines.Last|Note:=fine|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] {} ok{} No{} {MOD(fine,K1)}[fine ok quiet]');
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet:=ok|Lines.Last|Quiet:=fine|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] {} fine{} No{} {QMOD(fine)}[n1 fine quiet]');
    end;

    [Test]
    procedure Card_Line_TestField_QuietFilter_9()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_TestField_QuietFilter_9();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_TestField_QuietFilter_9()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_TestField_QuietFilter_9();
        Observer.Verify();
    end;

    local procedure Line_TestField_QuietFilter_9()
    begin
        Cell(2, 'Quiet:=testfield|Quiet.Filter.SetFilter(Line No. 20000)|Quiet:=veto|Quiet.Row|Lines.Last',
            '{} {QMOD(testfield)} {} veto{} No{QMOD(veto)} {}');
    end;

    [Test]
    procedure Card_Line_TestField_QuietNext_1()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_TestField_QuietNext_1();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_TestField_QuietNext_1()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_TestField_QuietNext_1();
        Observer.Verify();
    end;

    local procedure Line_TestField_QuietNext_1()
    begin
        Cell(2, 'Quiet:=testfield|Quiet.Next|Note.Editable|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} No{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|GoToKey(H1)',
            '{} No{QMOD(testfield)} Yes{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Caption|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} <host> - H1{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Editable|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} Yes{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Previous|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} No{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Note.Value|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} n1{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Lines.Descr.Editable|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} No{QMOD(testfield)} testfield{} No{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Lines.First|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} No{QMOD(testfield)} testfield{} No{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Lines.New|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} ERR DB:ClientInsertDenied/New method failed because Insert is not allowed. Page = PGF {QMOD(testfield)} testfield{} No{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Lines.Next|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} No{QMOD(testfield)} testfield{} No{} {QMOD(testfield)}');
    end;

    [Test]
    procedure Card_Line_TestField_QuietNext_2()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_TestField_QuietNext_2();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_TestField_QuietNext_2()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_TestField_QuietNext_2();
        Observer.Verify();
    end;

    local procedure Line_TestField_QuietNext_2()
    begin
        Cell(2, 'Quiet:=testfield|Quiet.Next|Lines.Previous|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} No{QMOD(testfield)} testfield{} No{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Lines.Descr.Value|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {QMOD(testfield)} testfield{} No{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Lines.Descr.SetValue(x)|Quiet.Row',
            '{} No{QMOD(testfield)} ERR TestRowNotFound/The row does not exist on the TestPage.{QMOD(testfield)} testfield{} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet.Descr.Editable|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} No{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet.FindNextField(Quiet.Descr quiet)|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} No{QMOD(testfield)} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet.FindNextField(Quiet.Descr quiet) unused|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {QMOD(testfield)} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet.FindPreviousField(Quiet.Descr quiet)|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} No{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet.FindPreviousField(Quiet.Descr quiet) unused|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet.First|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} Yes{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet.Last|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} Yes{QMOD(testfield)} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
    end;

    [Test]
    procedure Card_Line_TestField_QuietNext_3()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_TestField_QuietNext_3();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_TestField_QuietNext_3()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_TestField_QuietNext_3();
        Observer.Verify();
    end;

    local procedure Line_TestField_QuietNext_3()
    begin
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet.New|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} ERR DB:ClientInsertDenied/New method failed because Insert is not allowed. Page = PGF {} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet.Next|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} No{QMOD(testfield)} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet.Previous|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} No{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Note:=ok|Quiet:=fine|Lines.Last',
            '{} No{QMOD(testfield)} {QMOD(testfield)} {MOD(ok,K1)}[ok quiet quiet] No{QMOD(fine)}[ok fine quiet] {}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet:=fine|GoToKey(H1)',
            '{} No{QMOD(testfield)} {} Yes{} {QMOD(fine)}[n1 fine quiet]');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet:=ok|Lines.Last|SomeAction.Invoke|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] {} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet:=ok|Lines.Last|Filter.SetFilter(Code H1)|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] {} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet:=ok|Lines.Last|First|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] Yes{} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet:=ok|Lines.Last|GoToKey(H1)|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] Yes{} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet:=ok|Lines.Last|OK.Invoke|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] {} ERR TestPageNotOpened/The TestPage is not open.{} ERR TestPageNotOpened/The TestPage is not open.{} ERR TestPageNotOpened/The TestPage is not open.{}');
    end;

    [Test]
    procedure Card_Line_TestField_QuietNext_4()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_TestField_QuietNext_4();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_TestField_QuietNext_4()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_TestField_QuietNext_4();
        Observer.Verify();
    end;

    local procedure Line_TestField_QuietNext_4()
    begin
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet:=ok|Lines.Last|Previous|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] No{} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet:=ok|Lines.Last|Lines.First|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] No{} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet:=ok|Lines.Last|Lines.New|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] ERR DB:ClientInsertDenied/New method failed because Insert is not allowed. Page = PGF {} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet:=ok|Lines.Last|Lines.Next|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] No{} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet:=ok|Lines.Last|Lines.Previous|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] No{} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet:=ok|Lines.Last|Lines.Descr.SetValue(x)|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] ERR TestRowNotFound/The row does not exist on the TestPage.{} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet:=ok|Lines.Last|Quiet.First|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] Yes{} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet:=ok|Lines.Last|Quiet.Last|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] Yes{} quiet{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet:=ok|Lines.Last|Quiet.New|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] ERR DB:ClientInsertDenied/New method failed because Insert is not allowed. Page = PGF {} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet:=ok|Lines.Last|Quiet.Next|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] Yes{} quiet{} No{} {}');
    end;

    [Test]
    procedure Card_Line_TestField_QuietNext_5()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_TestField_QuietNext_5();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_TestField_QuietNext_5()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_TestField_QuietNext_5();
        Observer.Verify();
    end;

    local procedure Line_TestField_QuietNext_5()
    begin
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet:=ok|Lines.Last|Quiet.Previous|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] No{} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet:=ok|Lines.Last|Quiet:=fine|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] {} fine{} No{} {QMOD(fine)}[n1 fine quiet]');
    end;

    [Test]
    procedure Card_Line_TestField_QuietNext_6()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_TestField_QuietNext_6();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_TestField_QuietNext_6()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_TestField_QuietNext_6();
        Observer.Verify();
    end;

    local procedure Line_TestField_QuietNext_6()
    begin
        Cell(2, 'Quiet:=testfield|Quiet.Next|SomeAction.Enabled|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} Yes{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Note.AsInteger|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} ERR Argument/Invalid Conversion. Source: String, Destination: NavInteger.{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Note.AssertEquals(n1)|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Filter.CurrentKey|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} Code{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Note.Caption|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} Note{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Note.Enabled|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} Yes{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Note.ValidationErrorCount|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} 0{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|FindPreviousField(Note n1)|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} No{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Filter.Ascending|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} Yes{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Filter.GetFilter(Code)|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
    end;

    [Test]
    procedure Card_Line_TestField_QuietNext_7()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_TestField_QuietNext_7();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_TestField_QuietNext_7()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_TestField_QuietNext_7();
        Observer.Verify();
    end;

    local procedure Line_TestField_QuietNext_7()
    begin
        Cell(2, 'Quiet:=testfield|Quiet.Next|Note.Visible|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} Yes{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet.Descr.Activate|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet.Descr.AsInteger|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} ERR Argument/Invalid Conversion. Source: String, Destination: NavInteger.{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet.Descr.AssertEquals(quiet)|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} ERR TestAssertEquals/AssertEquals for Field: Descr Expected = ''quiet'', Actual = ''{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet.Filter.CurrentKey|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} Head Code,Line No.{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet.Filter.SetFilter(Line No. )|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {QMOD(testfield)} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet.Filter.Ascending(false)|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {QMOD(testfield)} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet.Descr.Caption|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} Descr{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet.Descr.Enabled|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} Yes{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet.Filter.SetCurrentKey(Line No.)|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {QMOD(testfield)} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
    end;

    [Test]
    procedure Card_Line_TestField_QuietNext_8()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_TestField_QuietNext_8();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_TestField_QuietNext_8()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_TestField_QuietNext_8();
        Observer.Verify();
    end;

    local procedure Line_TestField_QuietNext_8()
    begin
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet.Descr.Visible|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} Yes{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet.Filter.GetFilter(Line No.)|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet.GoToKey(H1 10000)|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} Yes{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet.GoToKey(H1 99) unused|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} ERR TestRowNotFound/The row does not exist on the TestPage.{QMOD(testfield)} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet.Descr.ShowMandatory|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} No{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet.LineAction.Enabled|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} Yes{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet.Caption|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} PGF Quiet Save Part{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet.Editable|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} Yes{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet.Enabled|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} Yes{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet.Visible|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} Yes{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
    end;

    [Test]
    procedure Card_Line_TestField_QuietNext_9()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_TestField_QuietNext_9();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_TestField_QuietNext_9()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_TestField_QuietNext_9();
        Observer.Verify();
    end;

    local procedure Line_TestField_QuietNext_9()
    begin
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet.GoToRecord(10000)|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} Yes{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet.GoToRecord(20000) unused|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} ERR TestRowNotFound/The row does not exist on the TestPage.{QMOD(testfield)} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet.Descr.ValidationErrorCount|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} 0{} testfield{} No{QMOD(testfield)} {QMOD(testfield)}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet:=ok|Lines.Last|SomeAction.Enabled|Note.AsInteger|Note.AssertEquals(n1)|Filter.CurrentKey|Note.Caption|Note.Editable|Note.Enabled|Note.ValidationErrorCount|Filter.Ascending|Filter.GetFilter(Code)|Caption|Editable|Note.Value|Note.Visible|Lines.Descr.Editable|Lines.Descr.Value|Quiet.Descr.AsInteger|Quiet.Descr.AssertEquals(quiet)|Quiet.Filter.CurrentKey|Quiet.Descr.Caption|Quiet.Descr.Editable|Quiet.Descr.Enabled|Quiet.Descr.Visible|Quiet.Filter.GetFilter(Line No.)|Quiet.Descr.ShowMandatory|Quiet.LineAction.Enabled|Quiet.Caption|Quiet.Editable|Quiet.Enabled|Quiet.ValidationErrorCount|Quiet.Visible|Quiet.Descr.ValidationErrorCount|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] Yes{} ERR Argument/Invalid Conversion. Source: String, Destination: NavInteger.{} {} Code{} Note{} No{} Yes{} 0{} Yes{} {} <host> - H1{} Yes{} n1{} Yes{} No{} {} ERR Argument/Invalid Conversion. Source: String, Destination: NavInteger.{} ERR TestAssertEquals/AssertEquals for Field: Descr Expected = ''quiet'', Actual = ''{} Head Code,Line No.{} Descr{} No{} Yes{} Yes{} {} No{} Yes{} PGF Quiet Save Part{} Yes{} Yes{} 0{} Yes{} 0{} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet:=ok|Lines.Last|Edit.Invoke|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] {} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet:=ok|Lines.Last|Note.Activate|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] {} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet:=ok|Lines.Last|FindFirstField(Note n1)|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] Yes{} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet:=ok|Lines.Last|FindPreviousField(Note n1)|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] No{} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet:=ok|Lines.Last|Filter.SetCurrentKey(Code)|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] {} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet:=ok|Lines.Last|View.Invoke|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] {} ok{} No{} {}');
    end;

    [Test]
    procedure Card_Line_TestField_QuietNext_10()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_TestField_QuietNext_10();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_TestField_QuietNext_10()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_TestField_QuietNext_10();
        Observer.Verify();
    end;

    local procedure Line_TestField_QuietNext_10()
    begin
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet:=ok|Lines.Last|Quiet.Descr.Activate|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] {} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet:=ok|Lines.Last|Quiet.Filter.SetFilter(Line No. )|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] {} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet:=ok|Lines.Last|Quiet.Filter.Ascending(false)|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] {} quiet{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet:=ok|Lines.Last|Quiet.FindFirstField(Quiet.Descr quiet)|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] Yes{} quiet{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet:=ok|Lines.Last|Quiet.FindNextField(Quiet.Descr quiet)|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] Yes{} quiet{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet:=ok|Lines.Last|Quiet.FindPreviousField(Quiet.Descr quiet)|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] No{} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet:=ok|Lines.Last|Quiet.FindPreviousField(Quiet.Descr quiet) unused|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] {} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet:=ok|Lines.Last|Quiet.GoToKey(H1 10000)|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] Yes{} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet:=ok|Lines.Last|Quiet.GoToKey(H1 99) unused|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] ERR TestRowNotFound/The row does not exist on the TestPage.{} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet:=ok|Lines.Last|Quiet.LineAction.Invoke|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] {ACTION} ok{} No{} {}');
    end;

    [Test]
    procedure Card_Line_TestField_QuietNext_11()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_TestField_QuietNext_11();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_TestField_QuietNext_11()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_TestField_QuietNext_11();
        Observer.Verify();
    end;

    local procedure Line_TestField_QuietNext_11()
    begin
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet:=ok|Lines.Last|Quiet.GoToRecord(10000)|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] Yes{} ok{} No{} {}');
        Cell(2, 'Quiet:=testfield|Quiet.Next|Quiet:=ok|Lines.Last|Quiet.GoToRecord(20000) unused|Quiet.Row|Lines.Last',
            '{} No{QMOD(testfield)} {} No{QMOD(ok)}[n1 ok quiet] {} quiet{} No{} {}');
    end;

    [Test]
    procedure Card_Line_Veto_QuietFilter_1()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Veto_QuietFilter_1();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Veto_QuietFilter_1()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Veto_QuietFilter_1();
        Observer.Verify();
    end;

    local procedure Line_Veto_QuietFilter_1()
    begin
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|SomeAction.Invoke|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} {} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|SomeAction.Enabled|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} Yes{} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Note.AsInteger|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} ERR Argument/Invalid Conversion. Source: String, Destination: NavInteger.{} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Note.AssertEquals(n1)|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} {} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Filter.CurrentKey|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} Code{} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Edit.Invoke|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} {} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Note.Activate|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} {} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Note.Caption|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} Note{} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Note.Editable|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} No{} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Note.Enabled|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} Yes{} quiet{} No{} {}');
    end;

    [Test]
    procedure Card_Line_Veto_QuietFilter_2()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Veto_QuietFilter_2();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Veto_QuietFilter_2()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Veto_QuietFilter_2();
        Observer.Verify();
    end;

    local procedure Line_Veto_QuietFilter_2()
    begin
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Note.ValidationErrorCount|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} 0{} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|FindFirstField(Note n1)|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} Yes{} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|FindPreviousField(Note n1)|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} No{} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|First|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} Yes{} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Filter.Ascending|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} Yes{} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Filter.GetFilter(Code)|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} {} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Filter.SetCurrentKey(Code)|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} {} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Caption|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} <host> - H1{} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Editable|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} Yes{} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Previous|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} No{} quiet{} No{} {}');
    end;

    [Test]
    procedure Card_Line_Veto_QuietFilter_3()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Veto_QuietFilter_3();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Veto_QuietFilter_3()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Veto_QuietFilter_3();
        Observer.Verify();
    end;

    local procedure Line_Veto_QuietFilter_3()
    begin
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Note.Value|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} n1{} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|View.Invoke|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} {} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Note.Visible|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} Yes{} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Lines.Descr.Editable|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} No{} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Lines.First|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} No{} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Lines.New|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} ERR DB:ClientInsertDenied/New method failed because Insert is not allowed. Page = PGF {} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Lines.Next|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} No{} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Lines.Previous|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} No{} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Lines.Descr.Value|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} {} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Descr.AsInteger|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} ERR Argument/Invalid Conversion. Source: String, Destination: NavInteger.{} quiet{} No{} {}');
    end;

    [Test]
    procedure Card_Line_Veto_QuietFilter_4()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Veto_QuietFilter_4();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Veto_QuietFilter_4()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Veto_QuietFilter_4();
        Observer.Verify();
    end;

    local procedure Line_Veto_QuietFilter_4()
    begin
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Descr.AssertEquals(quiet)|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} {} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Filter.CurrentKey|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} Head Code,Line No.{} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Filter.Ascending(false)|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} {} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Descr.Caption|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} Descr{} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Descr.Editable|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} No{} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Descr.Enabled|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} Yes{} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Descr.Visible|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} Yes{} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.FindFirstField(Quiet.Descr quiet)|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} Yes{} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.FindNextField(Quiet.Descr quiet)|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} No{} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Filter.GetFilter(Line No.)|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} 20000{} quiet{} No{} {}');
    end;

    [Test]
    procedure Card_Line_Veto_QuietFilter_5()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Veto_QuietFilter_5();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Veto_QuietFilter_5()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Veto_QuietFilter_5();
        Observer.Verify();
    end;

    local procedure Line_Veto_QuietFilter_5()
    begin
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.GoToKey(H1 99) unused|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} ERR TestRowNotFound/The row does not exist on the TestPage.{} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Descr.ShowMandatory|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} No{} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.New|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} ERR DB:ClientInsertDenied/New method failed because Insert is not allowed. Page = PGF {} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.LineAction.Invoke|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} {ACTION} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.LineAction.Enabled|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} Yes{} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Caption|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} PGF Quiet Save Part{} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Editable|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} Yes{} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Enabled|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} Yes{} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Visible|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} Yes{} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.GoToRecord(20000) unused|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} {} quiet{} No{} {}');
    end;

    [Test]
    procedure Card_Line_Veto_QuietFilter_6()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Veto_QuietFilter_6();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Veto_QuietFilter_6()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Veto_QuietFilter_6();
        Observer.Verify();
    end;

    local procedure Line_Veto_QuietFilter_6()
    begin
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Descr.ValidationErrorCount|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} 0{} quiet{} No{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Quiet.Descr.Value := x|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} {} x{} No{}[n1 quiet x] {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Note:=error|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} {} quiet{} No{MOD(error,K1)} {}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Note:=testfield|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} {} quiet{} No{MOD(testfield,K1)} {MOD(testfield,K1)}');
        Cell(2, 'Quiet:=veto|Quiet.Filter.SetFilter(Line No. 20000)|Quiet:=ok|Lines.Last|Quiet.Filter.SetFilter(Line No. )|Quiet.Row|Lines.Last',
            '{} {QMOD(veto)} {} No{QMOD(ok)}[n1 quiet ok] {} quiet{} No{} {}');
    end;

    [Test]
    procedure Card_Line_Veto_QuietLast()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Veto_QuietLast();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Veto_QuietLast()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Veto_QuietLast();
        Observer.Verify();
    end;

    local procedure Line_Veto_QuietLast()
    begin
        Cell(2, 'Quiet:=veto|Quiet.Last|Quiet:=fine',
            '{} Yes{QMOD(veto)} {} {QMOD(fine)}[n1 quiet fine]');
    end;

    [Test]
    procedure Card_Line_Veto_QuietNext_1()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Veto_QuietNext_1();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Veto_QuietNext_1()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Veto_QuietNext_1();
        Observer.Verify();
    end;

    local procedure Line_Veto_QuietNext_1()
    begin
        Cell(2, 'Quiet:=veto|Quiet.Next|Filter.SetFilter(Code H1)',
            '{} Yes{QMOD(veto)} {} {}');
        Cell(2, 'Quiet:=veto|Quiet.Next|GoToKey(H1)',
            '{} Yes{QMOD(veto)} Yes{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Next|OK.Invoke',
            '{} Yes{QMOD(veto)} {} ERR TestPageNotOpened/The TestPage is not open.{}');
        Cell(2, 'Quiet:=veto|Quiet.Next|Lines.Descr.SetValue(x)|Quiet.Row',
            '{} Yes{QMOD(veto)} ERR TestRowNotFound/The row does not exist on the TestPage.{} quiet{} {}');
        Cell(2, 'Quiet:=veto|Quiet.Next|Note:=ok|Quiet:=fine|Lines.Last',
            '{} Yes{QMOD(veto)} {} {MOD(ok,K1)}[ok quiet quiet] No{QMOD(fine)}[ok quiet fine] {}');
        Cell(2, 'Quiet:=veto|Quiet.Next|Note:=veto|Quiet.Row|Lines.Last',
            '{} Yes{QMOD(veto)} {} quiet{} No{MOD(veto,K1)} {}');
        Cell(2, 'Quiet:=veto|Quiet.Next|Quiet:=fine|GoToKey(H1)',
            '{} Yes{QMOD(veto)} {} Yes{} {QMOD(fine)}[n1 quiet fine]');
        Cell(2, 'Quiet:=veto|Quiet.Next|Quiet:=fine|OK.Invoke',
            '{} Yes{QMOD(veto)} {} {QMOD(fine)}[n1 quiet fine] ERR TestPageNotOpened/The TestPage is not open.{}');
    end;

    [Test]
    procedure Card_Line_Veto_QuietNext_2()
    // CLAIM: on a Card the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(true);
        Line_Veto_QuietNext_2();
        Observer.Verify();
    end;

    [Test]
    procedure Document_Line_Veto_QuietNext_2()
    // CLAIM: on a Document the save of the row of the part Quiet fails as the name says; every later call answers, runs OnModifyRecord and stores as its cell lists.
    begin
        Initialize(false);
        Line_Veto_QuietNext_2();
        Observer.Verify();
    end;

    local procedure Line_Veto_QuietNext_2()
    begin
        Cell(2, 'Quiet:=veto|Quiet.Next|Quiet.Descr.Activate|Lines.Last',
            '{} Yes{QMOD(veto)} {} No{} {}');
    end;

    local procedure Cell(Rows: Integer; Steps: Text; Expected: Text)
    var
        Result: Text;
    begin
        if OnCard then
            Result := RunCard(Rows, Steps)
        else
            Result := RunDocument(Rows, Steps);
        Observer.Observe(Steps, Result);
        Observer.Expect(Steps, Expected);
    end;

    local procedure CellPageRun(Rows: Integer; Steps: Text; Expected: Text)
    var
        Result: Text;
    begin
        if OnCard then
            Result := RunInHandler(Page::"PGF Card Save Host", false, Rows, Steps)
        else
            Result := RunInHandler(Page::"PGF Document Save Host", false, Rows, Steps);
        Observer.Observe(Steps, Result);
        Observer.Expect(Steps, Expected);
    end;

    local procedure CellRunModal(Rows: Integer; Steps: Text; Expected: Text)
    var
        Result: Text;
    begin
        if OnCard then
            Result := RunInHandler(Page::"PGF Card Save Host", true, Rows, Steps)
        else
            Result := RunInHandler(Page::"PGF Document Save Host", true, Rows, Steps);
        Observer.Observe(Steps, Result);
        Observer.Expect(Steps, Expected);
    end;

    local procedure RunInHandler(PageId: Integer; Modal: Boolean; Rows: Integer; Steps: Text): Text
    var
        HostRow: Record "PGF Host Row";
    begin
        Seed(Rows);
        HandlerSteps := Steps;
        HandlerResult := '';
        HostRow.Get('H1');
        if Modal then
            Page.RunModal(PageId, HostRow)
        else
            Page.Run(PageId, HostRow);
        HandlerResult += StepResult('');
        exit(HandlerResult.Trim());
    end;

    local procedure RunCard(Rows: Integer; Steps: Text): Text
    var
        P: TestPage "PGF Card Save Host";
        StepName: Text;
        Answer: Text;
        Result: Text;
    begin
        Seed(Rows);
        P.OpenEdit();
        foreach StepName in Steps.Split('|') do begin
            Answer := '';
            if not TryCardStep(P, StepName, Answer) then
                Answer := Failure();
            Result += StepResult(Answer);
        end;
        Answer := '';
        if not TryCloseCard(P) then
            Answer := Failure();
        Result += StepResult(Answer);
        exit(Result.Trim());
    end;

    [PageHandler]
    procedure CardHandler(var P: TestPage "PGF Card Save Host")
    begin
        LoopCard(P);
    end;

    [ModalPageHandler]
    procedure CardModalHandler(var P: TestPage "PGF Card Save Host")
    begin
        LoopCard(P);
    end;

    local procedure LoopCard(var P: TestPage "PGF Card Save Host")
    var
        StepName: Text;
        Answer: Text;
    begin
        foreach StepName in HandlerSteps.Split('|') do begin
            Answer := '';
            if not TryCardStep(P, StepName, Answer) then
                Answer := Failure();
            HandlerResult += StepResult(Answer);
        end;
    end;

    [TryFunction]
    local procedure TryCloseCard(var P: TestPage "PGF Card Save Host")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryCardStep(var P: TestPage "PGF Card Save Host"; StepName: Text; var Answer: Text)
    var
        QuietRow: Record "PGF Quiet Row";
    begin
        if StepName.StartsWith('Note:=') then begin
            P.Note.SetValue(StepName.Substring(7));
            exit;
        end;
        if StepName.StartsWith('Quiet:=') then begin
            P.Quiet.Descr.SetValue(StepName.Substring(8));
            exit;
        end;
        case StepName of
            'Cancel.Invoke':
                P.Cancel().Invoke();
            'Caption':
                Answer := P.Caption();
            'Edit.Invoke':
                P.Edit().Invoke();
            'Editable':
                Answer := Format(P.Editable());
            'Filter.Ascending':
                Answer := Format(P.Filter.Ascending());
            'Filter.Ascending(false)':
                P.Filter.Ascending(false);
            'Filter.CurrentKey':
                Answer := P.Filter.CurrentKey();
            'Filter.GetFilter(Code)':
                Answer := P.Filter.GetFilter("Code");
            'Filter.SetCurrentKey(Code)':
                P.Filter.SetCurrentKey("Code");
            'Filter.SetFilter(Code H1)':
                P.Filter.SetFilter("Code", 'H1');
            'FindFirstField(Note n1)':
                Answer := Format(P.FindFirstField(P.Note, 'n1'));
            'FindNextField(Note n1)':
                Answer := Format(P.FindNextField(P.Note, 'n1'));
            'FindPreviousField(Note n1)':
                Answer := Format(P.FindPreviousField(P.Note, 'n1'));
            'First':
                Answer := Format(P.First());
            'GoToKey(H1)':
                Answer := Format(P.GoToKey('H1'));
            'Last':
                Answer := Format(P.Last());
            'Lines.Descr.Editable':
                Answer := Format(P.Lines.Descr.Editable());
            'Lines.Descr.SetValue(x)':
                P.Lines.Descr.SetValue('x');
            'Lines.Descr.Value':
                Answer := P.Lines.Descr.Value();
            'Lines.First':
                Answer := Format(P.Lines.First());
            'Lines.Last':
                Answer := Format(P.Lines.Last());
            'Lines.New':
                P.Lines.New();
            'Lines.Next':
                Answer := Format(P.Lines.Next());
            'Lines.Previous':
                Answer := Format(P.Lines.Previous());
            'Next':
                Answer := Format(P.Next());
            'Note.Activate':
                P.Note.Activate();
            'Note.AsInteger':
                Answer := Format(P.Note.AsInteger());
            'Note.AssertEquals(n1)':
                P.Note.AssertEquals('n1');
            'Note.Caption':
                Answer := P.Note.Caption();
            'Note.Editable':
                Answer := Format(P.Note.Editable());
            'Note.Enabled':
                Answer := Format(P.Note.Enabled());
            'Note.ValidationErrorCount':
                Answer := Format(P.Note.ValidationErrorCount());
            'Note.Value':
                Answer := P.Note.Value();
            'Note.Visible':
                Answer := Format(P.Note.Visible());
            'OK.Invoke':
                P.OK().Invoke();
            'Previous':
                Answer := Format(P.Previous());
            'Quiet.Caption':
                Answer := P.Quiet.Caption();
            'Quiet.Descr.Activate':
                P.Quiet.Descr.Activate();
            'Quiet.Descr.AsInteger':
                Answer := Format(P.Quiet.Descr.AsInteger());
            'Quiet.Descr.AssertEquals(quiet)':
                P.Quiet.Descr.AssertEquals('quiet');
            'Quiet.Descr.Caption':
                Answer := P.Quiet.Descr.Caption();
            'Quiet.Descr.Editable':
                Answer := Format(P.Quiet.Descr.Editable());
            'Quiet.Descr.Enabled':
                Answer := Format(P.Quiet.Descr.Enabled());
            'Quiet.Descr.SetValue(x)':
                P.Quiet.Descr.SetValue('x');
            'Quiet.Descr.ShowMandatory':
                Answer := Format(P.Quiet.Descr.ShowMandatory());
            'Quiet.Descr.ValidationErrorCount':
                Answer := Format(P.Quiet.Descr.ValidationErrorCount());
            'Quiet.Descr.Value := x':
                P.Quiet.Descr.Value := 'x';
            'Quiet.Descr.Visible':
                Answer := Format(P.Quiet.Descr.Visible());
            'Quiet.Editable':
                Answer := Format(P.Quiet.Editable());
            'Quiet.Enabled':
                Answer := Format(P.Quiet.Enabled());
            'Quiet.Filter.Ascending(false)':
                P.Quiet.Filter.Ascending(false);
            'Quiet.Filter.CurrentKey':
                Answer := P.Quiet.Filter.CurrentKey();
            'Quiet.Filter.GetFilter(Line No.)':
                Answer := P.Quiet.Filter.GetFilter("Line No.");
            'Quiet.Filter.SetCurrentKey(Line No.)':
                P.Quiet.Filter.SetCurrentKey("Line No.");
            'Quiet.Filter.SetFilter(Descr quiet)':
                P.Quiet.Filter.SetFilter(Descr, 'quiet');
            'Quiet.Filter.SetFilter(Line No. )':
                P.Quiet.Filter.SetFilter("Line No.", '');
            'Quiet.Filter.SetFilter(Line No. 10000)':
                P.Quiet.Filter.SetFilter("Line No.", '10000');
            'Quiet.Filter.SetFilter(Line No. 20000)':
                P.Quiet.Filter.SetFilter("Line No.", '20000');
            'Quiet.FindFirstField(Quiet.Descr quiet)':
                Answer := Format(P.Quiet.FindFirstField(P.Quiet.Descr, 'quiet'));
            'Quiet.FindNextField(Quiet.Descr quiet)':
                Answer := Format(P.Quiet.FindNextField(P.Quiet.Descr, 'quiet'));
            'Quiet.FindNextField(Quiet.Descr quiet) unused':
                P.Quiet.FindNextField(P.Quiet.Descr, 'quiet');
            'Quiet.FindPreviousField(Quiet.Descr quiet)':
                Answer := Format(P.Quiet.FindPreviousField(P.Quiet.Descr, 'quiet'));
            'Quiet.FindPreviousField(Quiet.Descr quiet) unused':
                P.Quiet.FindPreviousField(P.Quiet.Descr, 'quiet');
            'Quiet.FindPreviousField(Quiet.Descr zz) unused':
                P.Quiet.FindPreviousField(P.Quiet.Descr, 'zz');
            'Quiet.First':
                Answer := Format(P.Quiet.First());
            'Quiet.GoToKey(H1 10000)':
                Answer := Format(P.Quiet.GoToKey('H1', 10000));
            'Quiet.GoToKey(H1 20000)':
                Answer := Format(P.Quiet.GoToKey('H1', 20000));
            'Quiet.GoToKey(H1 99) unused':
                P.Quiet.GoToKey('H1', 99);
            'Quiet.GoToRecord(10000)':
                begin
                    QuietRow.Get('H1', 10000);
                    Answer := Format(P.Quiet.GoToRecord(QuietRow));
                end;
            'Quiet.GoToRecord(20000)':
                begin
                    QuietRow.Get('H1', 20000);
                    Answer := Format(P.Quiet.GoToRecord(QuietRow));
                end;
            'Quiet.GoToRecord(20000) unused':
                begin
                    QuietRow.Get('H1', 20000);
                    P.Quiet.GoToRecord(QuietRow);
                end;
            'Quiet.Last':
                Answer := Format(P.Quiet.Last());
            'Quiet.LineAction.Enabled':
                Answer := Format(P.Quiet.LineAction.Enabled());
            'Quiet.LineAction.Invoke':
                P.Quiet.LineAction.Invoke();
            'Quiet.New':
                P.Quiet.New();
            'Quiet.Next':
                Answer := Format(P.Quiet.Next());
            'Quiet.Previous':
                Answer := Format(P.Quiet.Previous());
            'Quiet.Row':
                Answer := P.Quiet.Descr.Value();
            'Quiet.ValidationErrorCount':
                Answer := Format(P.Quiet.ValidationErrorCount());
            'Quiet.Visible':
                Answer := Format(P.Quiet.Visible());
            'SomeAction.Enabled':
                Answer := Format(P.SomeAction.Enabled());
            'SomeAction.Invoke':
                P.SomeAction.Invoke();
            'View.Invoke':
                P.View().Invoke();
            else
                Error('The step %1 is not written.', StepName);
        end;
    end;

    local procedure RunDocument(Rows: Integer; Steps: Text): Text
    var
        P: TestPage "PGF Document Save Host";
        StepName: Text;
        Answer: Text;
        Result: Text;
    begin
        Seed(Rows);
        P.OpenEdit();
        foreach StepName in Steps.Split('|') do begin
            Answer := '';
            if not TryDocumentStep(P, StepName, Answer) then
                Answer := Failure();
            Result += StepResult(Answer);
        end;
        Answer := '';
        if not TryCloseDocument(P) then
            Answer := Failure();
        Result += StepResult(Answer);
        exit(Result.Trim());
    end;

    [PageHandler]
    procedure DocumentHandler(var P: TestPage "PGF Document Save Host")
    begin
        LoopDocument(P);
    end;

    [ModalPageHandler]
    procedure DocumentModalHandler(var P: TestPage "PGF Document Save Host")
    begin
        LoopDocument(P);
    end;

    local procedure LoopDocument(var P: TestPage "PGF Document Save Host")
    var
        StepName: Text;
        Answer: Text;
    begin
        foreach StepName in HandlerSteps.Split('|') do begin
            Answer := '';
            if not TryDocumentStep(P, StepName, Answer) then
                Answer := Failure();
            HandlerResult += StepResult(Answer);
        end;
    end;

    [TryFunction]
    local procedure TryCloseDocument(var P: TestPage "PGF Document Save Host")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryDocumentStep(var P: TestPage "PGF Document Save Host"; StepName: Text; var Answer: Text)
    var
        QuietRow: Record "PGF Quiet Row";
    begin
        if StepName.StartsWith('Note:=') then begin
            P.Note.SetValue(StepName.Substring(7));
            exit;
        end;
        if StepName.StartsWith('Quiet:=') then begin
            P.Quiet.Descr.SetValue(StepName.Substring(8));
            exit;
        end;
        case StepName of
            'Cancel.Invoke':
                P.Cancel().Invoke();
            'Caption':
                Answer := P.Caption();
            'Edit.Invoke':
                P.Edit().Invoke();
            'Editable':
                Answer := Format(P.Editable());
            'Filter.Ascending':
                Answer := Format(P.Filter.Ascending());
            'Filter.Ascending(false)':
                P.Filter.Ascending(false);
            'Filter.CurrentKey':
                Answer := P.Filter.CurrentKey();
            'Filter.GetFilter(Code)':
                Answer := P.Filter.GetFilter("Code");
            'Filter.SetCurrentKey(Code)':
                P.Filter.SetCurrentKey("Code");
            'Filter.SetFilter(Code H1)':
                P.Filter.SetFilter("Code", 'H1');
            'FindFirstField(Note n1)':
                Answer := Format(P.FindFirstField(P.Note, 'n1'));
            'FindNextField(Note n1)':
                Answer := Format(P.FindNextField(P.Note, 'n1'));
            'FindPreviousField(Note n1)':
                Answer := Format(P.FindPreviousField(P.Note, 'n1'));
            'First':
                Answer := Format(P.First());
            'GoToKey(H1)':
                Answer := Format(P.GoToKey('H1'));
            'Last':
                Answer := Format(P.Last());
            'Lines.Descr.Editable':
                Answer := Format(P.Lines.Descr.Editable());
            'Lines.Descr.SetValue(x)':
                P.Lines.Descr.SetValue('x');
            'Lines.Descr.Value':
                Answer := P.Lines.Descr.Value();
            'Lines.First':
                Answer := Format(P.Lines.First());
            'Lines.Last':
                Answer := Format(P.Lines.Last());
            'Lines.New':
                P.Lines.New();
            'Lines.Next':
                Answer := Format(P.Lines.Next());
            'Lines.Previous':
                Answer := Format(P.Lines.Previous());
            'Next':
                Answer := Format(P.Next());
            'Note.Activate':
                P.Note.Activate();
            'Note.AsInteger':
                Answer := Format(P.Note.AsInteger());
            'Note.AssertEquals(n1)':
                P.Note.AssertEquals('n1');
            'Note.Caption':
                Answer := P.Note.Caption();
            'Note.Editable':
                Answer := Format(P.Note.Editable());
            'Note.Enabled':
                Answer := Format(P.Note.Enabled());
            'Note.ValidationErrorCount':
                Answer := Format(P.Note.ValidationErrorCount());
            'Note.Value':
                Answer := P.Note.Value();
            'Note.Visible':
                Answer := Format(P.Note.Visible());
            'OK.Invoke':
                P.OK().Invoke();
            'Previous':
                Answer := Format(P.Previous());
            'Quiet.Caption':
                Answer := P.Quiet.Caption();
            'Quiet.Descr.Activate':
                P.Quiet.Descr.Activate();
            'Quiet.Descr.AsInteger':
                Answer := Format(P.Quiet.Descr.AsInteger());
            'Quiet.Descr.AssertEquals(quiet)':
                P.Quiet.Descr.AssertEquals('quiet');
            'Quiet.Descr.Caption':
                Answer := P.Quiet.Descr.Caption();
            'Quiet.Descr.Editable':
                Answer := Format(P.Quiet.Descr.Editable());
            'Quiet.Descr.Enabled':
                Answer := Format(P.Quiet.Descr.Enabled());
            'Quiet.Descr.SetValue(x)':
                P.Quiet.Descr.SetValue('x');
            'Quiet.Descr.ShowMandatory':
                Answer := Format(P.Quiet.Descr.ShowMandatory());
            'Quiet.Descr.ValidationErrorCount':
                Answer := Format(P.Quiet.Descr.ValidationErrorCount());
            'Quiet.Descr.Value := x':
                P.Quiet.Descr.Value := 'x';
            'Quiet.Descr.Visible':
                Answer := Format(P.Quiet.Descr.Visible());
            'Quiet.Editable':
                Answer := Format(P.Quiet.Editable());
            'Quiet.Enabled':
                Answer := Format(P.Quiet.Enabled());
            'Quiet.Filter.Ascending(false)':
                P.Quiet.Filter.Ascending(false);
            'Quiet.Filter.CurrentKey':
                Answer := P.Quiet.Filter.CurrentKey();
            'Quiet.Filter.GetFilter(Line No.)':
                Answer := P.Quiet.Filter.GetFilter("Line No.");
            'Quiet.Filter.SetCurrentKey(Line No.)':
                P.Quiet.Filter.SetCurrentKey("Line No.");
            'Quiet.Filter.SetFilter(Descr quiet)':
                P.Quiet.Filter.SetFilter(Descr, 'quiet');
            'Quiet.Filter.SetFilter(Line No. )':
                P.Quiet.Filter.SetFilter("Line No.", '');
            'Quiet.Filter.SetFilter(Line No. 10000)':
                P.Quiet.Filter.SetFilter("Line No.", '10000');
            'Quiet.Filter.SetFilter(Line No. 20000)':
                P.Quiet.Filter.SetFilter("Line No.", '20000');
            'Quiet.FindFirstField(Quiet.Descr quiet)':
                Answer := Format(P.Quiet.FindFirstField(P.Quiet.Descr, 'quiet'));
            'Quiet.FindNextField(Quiet.Descr quiet)':
                Answer := Format(P.Quiet.FindNextField(P.Quiet.Descr, 'quiet'));
            'Quiet.FindNextField(Quiet.Descr quiet) unused':
                P.Quiet.FindNextField(P.Quiet.Descr, 'quiet');
            'Quiet.FindPreviousField(Quiet.Descr quiet)':
                Answer := Format(P.Quiet.FindPreviousField(P.Quiet.Descr, 'quiet'));
            'Quiet.FindPreviousField(Quiet.Descr quiet) unused':
                P.Quiet.FindPreviousField(P.Quiet.Descr, 'quiet');
            'Quiet.FindPreviousField(Quiet.Descr zz) unused':
                P.Quiet.FindPreviousField(P.Quiet.Descr, 'zz');
            'Quiet.First':
                Answer := Format(P.Quiet.First());
            'Quiet.GoToKey(H1 10000)':
                Answer := Format(P.Quiet.GoToKey('H1', 10000));
            'Quiet.GoToKey(H1 20000)':
                Answer := Format(P.Quiet.GoToKey('H1', 20000));
            'Quiet.GoToKey(H1 99) unused':
                P.Quiet.GoToKey('H1', 99);
            'Quiet.GoToRecord(10000)':
                begin
                    QuietRow.Get('H1', 10000);
                    Answer := Format(P.Quiet.GoToRecord(QuietRow));
                end;
            'Quiet.GoToRecord(20000)':
                begin
                    QuietRow.Get('H1', 20000);
                    Answer := Format(P.Quiet.GoToRecord(QuietRow));
                end;
            'Quiet.GoToRecord(20000) unused':
                begin
                    QuietRow.Get('H1', 20000);
                    P.Quiet.GoToRecord(QuietRow);
                end;
            'Quiet.Last':
                Answer := Format(P.Quiet.Last());
            'Quiet.LineAction.Enabled':
                Answer := Format(P.Quiet.LineAction.Enabled());
            'Quiet.LineAction.Invoke':
                P.Quiet.LineAction.Invoke();
            'Quiet.New':
                P.Quiet.New();
            'Quiet.Next':
                Answer := Format(P.Quiet.Next());
            'Quiet.Previous':
                Answer := Format(P.Quiet.Previous());
            'Quiet.Row':
                Answer := P.Quiet.Descr.Value();
            'Quiet.ValidationErrorCount':
                Answer := Format(P.Quiet.ValidationErrorCount());
            'Quiet.Visible':
                Answer := Format(P.Quiet.Visible());
            'SomeAction.Enabled':
                Answer := Format(P.SomeAction.Enabled());
            'SomeAction.Invoke':
                P.SomeAction.Invoke();
            'View.Invoke':
                P.View().Invoke();
            else
                Error('The step %1 is not written.', StepName);
        end;
    end;

    local procedure Failure(): Text
    begin
        exit('ERR ' + GetLastErrorCode() + '/' + CopyStr(WithoutHost(GetLastErrorText()), 1, 60));
    end;

    local procedure WithoutHost(ErrorText: Text): Text
    begin
        exit(ErrorText.Replace('PGF Card Save Host', '<host>').Replace('PGF Document Save Host', '<host>'));
    end;

    local procedure StepResult(Answer: Text) Result: Text
    var
        StoredNow: Text;
    begin
        Result := ' ' + WithoutHost(Answer) + '{' + SaveLog.Take() + '}';
        StoredNow := Stored();
        if StoredNow <> StoredBefore then
            Result += '[' + StoredNow + ']';
        StoredBefore := StoredNow;
    end;

    local procedure Stored() Result: Text
    var
        HostRow: Record "PGF Host Row";
        QuietRow: Record "PGF Quiet Row";
    begin
        HostRow.Get('H1');
        Result := HostRow.Note;
        if QuietRow.FindSet() then
            repeat
                Result += ' ' + QuietRow.Descr;
            until QuietRow.Next() = 0;
    end;

    // The save that fails rolls back to the last Commit.
    local procedure Seed(Rows: Integer)
    var
        HostRow: Record "PGF Host Row";
        LinkRow: Record "PGF Link Row";
        QuietRow: Record "PGF Quiet Row";
        LinkLog: Codeunit "PGF Link Log";
        i: Integer;
    begin
        HostRow.DeleteAll();
        LinkRow.DeleteAll();
        QuietRow.DeleteAll();
        for i := 1 to 2 do begin
            HostRow."Code" := 'H' + Format(i);
            HostRow.Note := 'n1';
            HostRow.Kind := 'K1';
            HostRow.Insert();
        end;
        for i := 1 to Rows do begin
            QuietRow."Head Code" := 'H1';
            QuietRow."Line No." := i * 10000;
            QuietRow.Descr := 'quiet';
            QuietRow.Insert();
        end;
        Commit();
        LinkLog.Reset('all');
        SaveLog.Reset();
        StoredBefore := Stored();
    end;

    local procedure Initialize(CardHost: Boolean)
    begin
        OnCard := CardHost;
        Observer.Discard();
        Seed(1);
    end;
}
