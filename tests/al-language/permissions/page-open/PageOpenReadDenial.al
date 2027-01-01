// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-permissions-on-database-objects
// Scope: in-scope
// Fixtures used: Probe Observer (69160); PageOpenReadDenialObjects.al (89126-89149); Permissions Mock (131006) from the dependency.
// Facts (BC 27.5, 28.5, 29.0), a page open whose OnAfterGetRecord reads a table without Read:
// - With the asserterror in the frame that opens the page (Page.Run, a page variable's Run, OpenView, OpenEdit) the error is the
//   read denial, DB:ClientReadDenied.
// - With the asserterror above the procedure that opens the page (also two calls above, a procedure of another codeunit, OnRun
//   through Codeunit.Run) it is "Page <caption> has to close.", FormAbort:Permission, and no close trigger runs.
// - RunModal, its result used or not, gives the denial text with ClientPageAbort:FormAbort in either place.
// - A page procedure run on the variable before Run, on a List or a Card: one that changes nothing or calls SetFilter on Rec
//   changes neither answer. After one that sets a page global that OnAfterGetRecord reads, calls SetRange or filters in a filter
//   group, sorts or marks Rec, writes a row (with and without Commit) or binds a manual subscriber, the open from a called
//   procedure still gives "has to close".
// - Page.RunModal without a variable, and RunModal of a Card variable, give ClientPageAbort:FormAbort too.
// Not measured: a TryFunction or a Codeunit.Run whose result is used as the catcher, OpenNew, a page handler, a record handed to the page, another
// trigger, page type or page extension, and those last procedure states with the asserterror in the opening frame.
// BC versions: 27, 28, 29

codeunit 89128 "PERM PageOpen Read Denial"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Mock: Codeunit "Permissions Mock";
        Log: Codeunit "PERM PageOpen Log";

    // CLAIM: a page variable Run in the frame of the asserterror raises the read denial (DB:ClientReadDenied).
    [Test]
    procedure SameFrameVarRunReadsTheDenial()
    var
        Opened: TestPage "PERM PageOpen Exact";
        Opening: Page "PERM PageOpen Exact";
    begin
        InitializeExact('PERM PO EXACT');
        asserterror begin
            Opened.Trap();
            Opening.Run();
        end;
        Finally();
        Observer.Expect('open', 'Sorry, the current permissions prevented the action. (TableData 89127 PERM PageOpen Extra Read: AL Language Coverage Tests) | DB:ClientReadDenied');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: Page.Run in the frame of the asserterror raises the read denial.
    [Test]
    procedure SameFrameStaticRunReadsTheDenial()
    var
        Opened: TestPage "PERM PageOpen Exact";
    begin
        InitializeExact('PERM PO EXACT');
        asserterror begin
            Opened.Trap();
            Page.Run(Page::"PERM PageOpen Exact");
            Error('PERM opened');
        end;
        Finally();
        Observer.Expect('open', 'Sorry, the current permissions prevented the action. (TableData 89127 PERM PageOpen Extra Read: AL Language Coverage Tests) | DB:ClientReadDenied');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: OpenView in the frame of the asserterror raises the read denial.
    [Test]
    procedure SameFrameOpenViewReadsTheDenial()
    var
        Opened: TestPage "PERM PageOpen Exact";
    begin
        InitializeExact('PERM PO EXACT');
        asserterror begin
            Opened.OpenView();
            Error('PERM opened');
        end;
        Finally();
        Observer.Expect('open', 'Sorry, the current permissions prevented the action. (TableData 89127 PERM PageOpen Extra Read: AL Language Coverage Tests) | DB:ClientReadDenied');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: OpenEdit in the frame of the asserterror raises the read denial.
    [Test]
    procedure SameFrameOpenEditReadsTheDenial()
    var
        Opened: TestPage "PERM PageOpen Exact";
    begin
        InitializeExact('PERM PO EXACT');
        asserterror begin
            Opened.OpenEdit();
            Error('PERM opened');
        end;
        Finally();
        Observer.Expect('open', 'Sorry, the current permissions prevented the action. (TableData 89127 PERM PageOpen Extra Read: AL Language Coverage Tests) | DB:ClientReadDenied');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: Trap() before the asserterror changes nothing: the Run it guards raises the read denial.
    [Test]
    procedure TrapBeforeSameFrameRunReadsTheDenial()
    var
        Opened: TestPage "PERM PageOpen Exact";
        Opening: Page "PERM PageOpen Exact";
    begin
        InitializeExact('PERM PO EXACT');
        Opened.Trap();
        asserterror Opening.Run();
        Finally();
        Observer.Expect('open', 'Sorry, the current permissions prevented the action. (TableData 89127 PERM PageOpen Extra Read: AL Language Coverage Tests) | DB:ClientReadDenied');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: an asserterror inside the procedure that opens the page raises the read denial.
    [Test]
    procedure AsserterrorInTheOpeningProcedureReadsTheDenial()
    var
        Opened: TestPage "PERM PageOpen Plain";
    begin
        Initialize(1, 'PERM PO READ');
        AssertRunInside(Opened);
        Finally();
        Observer.Expect('open', 'Sorry, the current permissions prevented the action. (TableData 89127 PERM PageOpen Extra Read: AL Language Coverage Tests) | DB:ClientReadDenied');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: Run of the caller page variable from a called procedure closes the page (FormAbort:Permission).
    [Test]
    procedure ProcedureRunOfOuterPageVarClosesThePage()
    var
        Opened: TestPage "PERM PageOpen Exact";
        Opening: Page "PERM PageOpen Exact";
    begin
        InitializeExact('PERM PO EXACT');
        asserterror RunExactWith(Opened, Opening);
        Observer.Observe('before stop', GetLastErrorText() + ' | ' + GetLastErrorCode());
        Mock.Stop();
        Observer.Observe('after stop', GetLastErrorText() + ' | ' + GetLastErrorCode());
        Observer.Expect('before stop', 'Page PERM PageOpen Exact has to close. | FormAbort:Permission');
        Observer.Expect('after stop', 'Page PERM PageOpen Exact has to close. | FormAbort:Permission');
        Observer.Verify();
    end;

    // CLAIM: a procedure that only calls Run, after Trap() in the test method, closes the page.
    [Test]
    procedure ProcedureThatOnlyRunsClosesThePage()
    var
        Opened: TestPage "PERM PageOpen Exact";
        Opening: Page "PERM PageOpen Exact";
    begin
        InitializeExact('PERM PO EXACT');
        Opened.Trap();
        asserterror RunOnly(Opening);
        Finally();
        Observer.Expect('open', 'Page PERM PageOpen Exact has to close. | FormAbort:Permission');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: Page.Run from a called procedure closes the page.
    [Test]
    procedure ProcedureStaticRunClosesThePage()
    var
        Opened: TestPage "PERM PageOpen Exact";
    begin
        InitializeExact('PERM PO EXACT');
        asserterror StaticRunExact(Opened);
        Finally();
        Observer.Expect('open', 'Page PERM PageOpen Exact has to close. | FormAbort:Permission');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: OpenView from a called procedure closes the page.
    [Test]
    procedure ProcedureOpenViewClosesThePage()
    var
        Opened: TestPage "PERM PageOpen Exact";
    begin
        InitializeExact('PERM PO EXACT');
        asserterror OpenViewExact(Opened);
        Finally();
        Observer.Expect('open', 'Page PERM PageOpen Exact has to close. | FormAbort:Permission');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: OpenEdit from a called procedure closes the page.
    [Test]
    procedure ProcedureOpenEditClosesThePage()
    var
        Opened: TestPage "PERM PageOpen Exact";
    begin
        InitializeExact('PERM PO EXACT');
        asserterror OpenEditExact(Opened);
        Finally();
        Observer.Expect('open', 'Page PERM PageOpen Exact has to close. | FormAbort:Permission');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: a Run two calls below the asserterror closes the page.
    [Test]
    procedure NestedProcedureRunClosesThePage()
    var
        Opened: TestPage "PERM PageOpen Exact";
    begin
        InitializeExact('PERM PO EXACT');
        asserterror OuterRunExact(Opened);
        Finally();
        Observer.Expect('open', 'Page PERM PageOpen Exact has to close. | FormAbort:Permission');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: a Run in a procedure of another codeunit closes the page.
    [Test]
    procedure CodeunitProcedureRunClosesThePage()
    var
        Opened: TestPage "PERM PageOpen Plain";
        Opener: Codeunit "PERM PageOpen Opener";
    begin
        Initialize(1, 'PERM PO READ');
        Opened.Trap();
        asserterror begin
            Opener.RunPlain();
            Error('PERM opened');
        end;
        Finally();
        Observer.Expect('open', 'Page PERM PageOpen Plain has to close. | FormAbort:Permission');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: a Run in OnRun of a codeunit started by Codeunit.Run closes the page.
    [Test]
    procedure CodeunitOnRunRunClosesThePage()
    var
        Opened: TestPage "PERM PageOpen Plain";
    begin
        Initialize(1, 'PERM PO READ');
        Opened.Trap();
        asserterror begin
            Codeunit.Run(Codeunit::"PERM PageOpen Opener");
            Error('PERM opened');
        end;
        Finally();
        Observer.Expect('open', 'Page PERM PageOpen Plain has to close. | FormAbort:Permission');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: the close error names the page Caption.
    [Test]
    procedure ClosedPageTextShowsTheCaption()
    var
        Opened: TestPage "PERM PageOpen Caption";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror begin
            RunCaption(Opened);
            Error('PERM opened');
        end;
        Finally();
        Observer.Expect('open', 'Page PERM PageOpen Shown Caption has to close. | FormAbort:Permission');
        Observer.Expect('log', 'get;');
        Observer.Verify();
    end;

    // CLAIM: Get with its result unused closes the page.
    [Test]
    procedure GetStatementDenialClosesThePage()
    var
        Opened: TestPage "PERM PageOpen Stmt";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror begin
            RunStmt(Opened);
            Error('PERM opened');
        end;
        Finally();
        Observer.Expect('open', 'Page PERM PageOpen Stmt has to close. | FormAbort:Permission');
        Observer.Expect('log', 'get;');
        Observer.Verify();
    end;

    // CLAIM: a read by a codeunit the trigger calls closes the page.
    [Test]
    procedure CodeunitReadDenialClosesThePage()
    var
        Opened: TestPage "PERM PageOpen Unit";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror begin
            RunUnit(Opened);
            Error('PERM opened');
        end;
        Finally();
        Observer.Expect('open', 'Page PERM PageOpen Unit has to close. | FormAbort:Permission');
        Observer.Expect('log', 'get;');
        Observer.Verify();
    end;

    // CLAIM: CalcFields over the denied table closes the page.
    [Test]
    procedure CalcFieldsDenialClosesThePage()
    var
        Opened: TestPage "PERM PageOpen Calc";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror begin
            RunCalc(Opened);
            Error('PERM opened');
        end;
        Finally();
        Observer.Expect('open', 'Page PERM PageOpen Calc has to close. | FormAbort:Permission');
        Observer.Expect('log', 'get;');
        Observer.Verify();
    end;

    // CLAIM: FindSet on the denied table closes the page.
    [Test]
    procedure FindSetDenialClosesThePage()
    var
        Opened: TestPage "PERM PageOpen FindSet";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror begin
            RunFindSet(Opened);
            Error('PERM opened');
        end;
        Finally();
        Observer.Expect('open', 'Page PERM PageOpen FindSet has to close. | FormAbort:Permission');
        Observer.Expect('log', 'get;');
        Observer.Verify();
    end;

    // CLAIM: IsEmpty on the denied table closes the page.
    [Test]
    procedure IsEmptyDenialClosesThePage()
    var
        Opened: TestPage "PERM PageOpen IsEmpty";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror begin
            RunIsEmpty(Opened);
            Error('PERM opened');
        end;
        Finally();
        Observer.Expect('open', 'Page PERM PageOpen IsEmpty has to close. | FormAbort:Permission');
        Observer.Expect('log', 'get;');
        Observer.Verify();
    end;

    // CLAIM: a page closed at its open runs neither OnQueryClosePage nor OnClosePage.
    [Test]
    procedure ClosedPageRunsNoCloseTriggers()
    var
        Opened: TestPage "PERM PageOpen List";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror begin
            RunList(Opened);
            Error('PERM opened');
        end;
        Finally();
        Observer.Expect('open', 'Page PERM PageOpen List has to close. | FormAbort:Permission');
        Observer.Expect('log', 'get;');
        Observer.Verify();
    end;

    // CLAIM: a page variable Run in a called procedure closes a List of one row.
    [Test]
    procedure OneRowProcedureRunClosesThePage()
    var
        Opened: TestPage "PERM PageOpen Plain";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror RunPlain(Opened);
        Finally();
        Observer.Expect('open', 'Page PERM PageOpen Plain has to close. | FormAbort:Permission');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: a List of two rows closes the page as one row does.
    [Test]
    procedure TwoRowsClosesThePage()
    var
        Opened: TestPage "PERM PageOpen Plain";
    begin
        Initialize(2, 'PERM PO READ');
        asserterror begin
            RunPlain(Opened);
            Error('PERM opened');
        end;
        Finally();
        Observer.Expect('open', 'Page PERM PageOpen Plain has to close. | FormAbort:Permission');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: a Card closes as a List does.
    [Test]
    procedure CardClosesThePage()
    var
        Opened: TestPage "PERM PageOpen PlainCard";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror RunPlainCard(Opened);
        Finally();
        Observer.Expect('open', 'Page PERM PageOpen PlainCard has to close. | FormAbort:Permission');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: with Read on the table the same procedure opens the page.
    [Test]
    procedure GrantedReadOpensThePage()
    var
        Opened: TestPage "PERM PageOpen Plain";
    begin
        Initialize(1, 'PERM PO GRANT');
        asserterror begin
            RunPlain(Opened);
            Error('PERM opened [' + Opened."Code".Value() + ']');
        end;
        Finally();
        Observer.Expect('open', 'PERM opened [R1] | Dialog');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: with no rows the trigger does not run and the page opens.
    [Test]
    procedure NoRowsOpensThePage()
    var
        Opened: TestPage "PERM PageOpen List";
        Value: Text;
    begin
        Initialize(0, 'PERM PO DENY');
        asserterror begin
            Opened.Trap();
            Page.Run(Page::"PERM PageOpen List");
            Value := Opened."Code".Value();
            Opened.Close();
            Error('PERM opened [' + Value + ']');
        end;
        Finally();
        Observer.Expect('open', 'PERM opened [] | Dialog');
        Observer.Expect('log', 'query close;close;');
        Observer.Verify();
    end;

    // CLAIM: RunModal from a called procedure raises the denial text with ClientPageAbort:FormAbort.
    [Test]
    [HandlerFunctions('PlainHandler')]
    procedure ProcedureRunModalIsAPageAbort()
    begin
        Initialize(1, 'PERM PO READ');
        asserterror RunModalPlain();
        Finally();
        // The denied open raises before the handler runs; this granted open runs it.
        Page.RunModal(Page::"PERM PageOpen Plain");
        Observer.Expect('open', 'Sorry, the current permissions prevented the action. (TableData 89127 PERM PageOpen Extra Read: AL Language Coverage Tests) | ClientPageAbort:FormAbort');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: RunModal in the frame of the asserterror raises the same ClientPageAbort:FormAbort.
    [Test]
    [HandlerFunctions('PlainHandler')]
    procedure SameFrameRunModalIsAPageAbort()
    var
        Opening: Page "PERM PageOpen Plain";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror begin
            Opening.RunModal();
            Error('PERM opened');
        end;
        Finally();
        // The denied open raises before the handler runs; this granted open runs it.
        Page.RunModal(Page::"PERM PageOpen Plain");
        Observer.Expect('open', 'Sorry, the current permissions prevented the action. (TableData 89127 PERM PageOpen Extra Read: AL Language Coverage Tests) | ClientPageAbort:FormAbort');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: a page procedure that changes nothing, then Run of a List from a called procedure: it closes the page (FormAbort:Permission).
    [Test]
    procedure ListProcedureAfterNothing()
    var
        Opened: TestPage "PERM PageOpen Procs";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror RunProcsAfterNothing(Opened);
        Finally();
        Observer.Expect('open', 'Page PERM PageOpen Procs has to close. | FormAbort:Permission');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: a page procedure that changes nothing, then Run of a List in the frame of the asserterror: it raises the read denial (DB:ClientReadDenied).
    [Test]
    procedure ListSameFrameAfterNothing()
    var
        Opened: TestPage "PERM PageOpen Procs";
        Opening: Page "PERM PageOpen Procs";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror begin
            Opening.Nothing();
            Opened.Trap();
            Opening.Run();
            Error('PERM opened');
        end;
        Finally();
        Observer.Expect('open', 'Sorry, the current permissions prevented the action. (TableData 89127 PERM PageOpen Extra Read: AL Language Coverage Tests) | DB:ClientReadDenied');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: a page procedure that filters Rec, then Run of a List from a called procedure: it closes the page (FormAbort:Permission).
    [Test]
    procedure ListProcedureAfterNarrow()
    var
        Opened: TestPage "PERM PageOpen Procs";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror RunProcsAfterNarrow(Opened);
        Finally();
        Observer.Expect('open', 'Page PERM PageOpen Procs has to close. | FormAbort:Permission');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: a page procedure that filters Rec, then Run of a List in the frame of the asserterror: it raises the read denial (DB:ClientReadDenied).
    [Test]
    procedure ListSameFrameAfterNarrow()
    var
        Opened: TestPage "PERM PageOpen Procs";
        Opening: Page "PERM PageOpen Procs";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror begin
            Opening.Narrow();
            Opened.Trap();
            Opening.Run();
            Error('PERM opened');
        end;
        Finally();
        Observer.Expect('open', 'Sorry, the current permissions prevented the action. (TableData 89127 PERM PageOpen Extra Read: AL Language Coverage Tests) | DB:ClientReadDenied');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: a page procedure that changes nothing, then Run of a Card from a called procedure: it closes the page (FormAbort:Permission).
    [Test]
    procedure CardProcedureAfterNothing()
    var
        Opened: TestPage "PERM PageOpen ProcsCard";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror RunProcsCardAfterNothing(Opened);
        Finally();
        Observer.Expect('open', 'Page PERM PageOpen ProcsCard has to close. | FormAbort:Permission');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: a page procedure that changes nothing, then Run of a Card in the frame of the asserterror: it raises the read denial (DB:ClientReadDenied).
    [Test]
    procedure CardSameFrameAfterNothing()
    var
        Opened: TestPage "PERM PageOpen ProcsCard";
        Opening: Page "PERM PageOpen ProcsCard";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror begin
            Opening.Nothing();
            Opened.Trap();
            Opening.Run();
            Error('PERM opened');
        end;
        Finally();
        Observer.Expect('open', 'Sorry, the current permissions prevented the action. (TableData 89127 PERM PageOpen Extra Read: AL Language Coverage Tests) | DB:ClientReadDenied');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: a page procedure that filters Rec, then Run of a Card from a called procedure: it closes the page (FormAbort:Permission).
    [Test]
    procedure CardProcedureAfterNarrow()
    var
        Opened: TestPage "PERM PageOpen ProcsCard";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror RunProcsCardAfterNarrow(Opened);
        Finally();
        Observer.Expect('open', 'Page PERM PageOpen ProcsCard has to close. | FormAbort:Permission');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: a page procedure that filters Rec, then Run of a Card in the frame of the asserterror: it raises the read denial (DB:ClientReadDenied).
    [Test]
    procedure CardSameFrameAfterNarrow()
    var
        Opened: TestPage "PERM PageOpen ProcsCard";
        Opening: Page "PERM PageOpen ProcsCard";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror begin
            Opening.Narrow();
            Opened.Trap();
            Opening.Run();
            Error('PERM opened');
        end;
        Finally();
        Observer.Expect('open', 'Sorry, the current permissions prevented the action. (TableData 89127 PERM PageOpen Extra Read: AL Language Coverage Tests) | DB:ClientReadDenied');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: Page.RunModal without a page variable, from a called procedure: it raises the denial text with ClientPageAbort:FormAbort.
    [Test]
    [HandlerFunctions('PlainHandler')]
    procedure ProcedureStaticRunModal()
    begin
        Initialize(1, 'PERM PO READ');
        asserterror StaticRunModalPlain();
        Finally();
        // The denied open raises before the handler runs; this granted open runs it.
        Page.RunModal(Page::"PERM PageOpen Plain");
        Observer.Expect('open', 'Sorry, the current permissions prevented the action. (TableData 89127 PERM PageOpen Extra Read: AL Language Coverage Tests) | ClientPageAbort:FormAbort');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: Page.RunModal without a page variable, in the frame of the asserterror: it raises the denial text with ClientPageAbort:FormAbort.
    [Test]
    [HandlerFunctions('PlainHandler')]
    procedure SameFrameStaticRunModal()
    begin
        Initialize(1, 'PERM PO READ');
        asserterror begin
            Page.RunModal(Page::"PERM PageOpen Plain");
            Error('PERM opened');
        end;
        Finally();
        // The denied open raises before the handler runs; this granted open runs it.
        Page.RunModal(Page::"PERM PageOpen Plain");
        Observer.Expect('open', 'Sorry, the current permissions prevented the action. (TableData 89127 PERM PageOpen Extra Read: AL Language Coverage Tests) | ClientPageAbort:FormAbort');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: RunModal of a Card page variable: it raises the denial text with ClientPageAbort:FormAbort.
    [Test]
    [HandlerFunctions('PlainCardHandler')]
    procedure CardProcedureRunModal()
    begin
        Initialize(1, 'PERM PO READ');
        asserterror RunModalPlainCard();
        Finally();
        // The denied open raises before the handler runs; this granted open runs it.
        Page.RunModal(Page::"PERM PageOpen PlainCard");
        Observer.Expect('open', 'Sorry, the current permissions prevented the action. (TableData 89127 PERM PageOpen Extra Read: AL Language Coverage Tests) | ClientPageAbort:FormAbort');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: RunModal with its result assigned, from a called procedure: it raises the denial text with ClientPageAbort:FormAbort.
    [Test]
    [HandlerFunctions('PlainHandler')]
    procedure ProcedureRunModalResultAssigned()
    begin
        Initialize(1, 'PERM PO READ');
        asserterror RunModalAssigned();
        Finally();
        // The denied open raises before the handler runs; this granted open runs it.
        Page.RunModal(Page::"PERM PageOpen Plain");
        Observer.Expect('open', 'Sorry, the current permissions prevented the action. (TableData 89127 PERM PageOpen Extra Read: AL Language Coverage Tests) | ClientPageAbort:FormAbort');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: RunModal with its result assigned, in the frame of the asserterror: it raises the denial text with ClientPageAbort:FormAbort.
    [Test]
    [HandlerFunctions('PlainHandler')]
    procedure SameFrameRunModalResultAssigned()
    var
        Opening: Page "PERM PageOpen Plain";
        Answer: Action;
    begin
        Initialize(1, 'PERM PO READ');
        asserterror begin
            Answer := Opening.RunModal();
            Error('PERM opened %1', Answer);
        end;
        Finally();
        // The denied open raises before the handler runs; this granted open runs it.
        Page.RunModal(Page::"PERM PageOpen Plain");
        Observer.Expect('open', 'Sorry, the current permissions prevented the action. (TableData 89127 PERM PageOpen Extra Read: AL Language Coverage Tests) | ClientPageAbort:FormAbort');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: RunModal with its result compared, from a called procedure: it raises the denial text with ClientPageAbort:FormAbort.
    [Test]
    [HandlerFunctions('PlainHandler')]
    procedure ProcedureRunModalResultCompared()
    begin
        Initialize(1, 'PERM PO READ');
        asserterror RunModalCompared();
        Finally();
        // The denied open raises before the handler runs; this granted open runs it.
        Page.RunModal(Page::"PERM PageOpen Plain");
        Observer.Expect('open', 'Sorry, the current permissions prevented the action. (TableData 89127 PERM PageOpen Extra Read: AL Language Coverage Tests) | ClientPageAbort:FormAbort');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: RunModal with its result compared, in the frame of the asserterror: it raises the denial text with ClientPageAbort:FormAbort.
    [Test]
    [HandlerFunctions('PlainHandler')]
    procedure SameFrameRunModalResultCompared()
    var
        Opening: Page "PERM PageOpen Plain";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror begin
            if Opening.RunModal() = Action::OK then
                Error('PERM OK');
            Error('PERM other');
        end;
        Finally();
        // The denied open raises before the handler runs; this granted open runs it.
        Page.RunModal(Page::"PERM PageOpen Plain");
        Observer.Expect('open', 'Sorry, the current permissions prevented the action. (TableData 89127 PERM PageOpen Extra Read: AL Language Coverage Tests) | ClientPageAbort:FormAbort');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: a page procedure that sets a page global that OnAfterGetRecord reads, then Run of a List from a called procedure: it closes the page (FormAbort:Permission).
    [Test]
    procedure ListProcedureAfterSetFlag()
    var
        Opened: TestPage "PERM PageOpen Procs";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror RunProcsAfterSetFlag(Opened);
        Finally();
        Observer.Expect('open', 'Page PERM PageOpen Procs has to close. | FormAbort:Permission');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: a page procedure that sets a range on Rec, then Run of a List from a called procedure: it closes the page (FormAbort:Permission).
    [Test]
    procedure ListProcedureAfterRange()
    var
        Opened: TestPage "PERM PageOpen Procs";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror RunProcsAfterRange(Opened);
        Finally();
        Observer.Expect('open', 'Page PERM PageOpen Procs has to close. | FormAbort:Permission');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: a page procedure that filters Rec in another filter group, then Run of a List from a called procedure: it closes the page (FormAbort:Permission).
    [Test]
    procedure ListProcedureAfterGroup()
    var
        Opened: TestPage "PERM PageOpen Procs";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror RunProcsAfterGroup(Opened);
        Finally();
        Observer.Expect('open', 'Page PERM PageOpen Procs has to close. | FormAbort:Permission');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: a page procedure that sorts Rec descending, then Run of a List from a called procedure: it closes the page (FormAbort:Permission).
    [Test]
    procedure ListProcedureAfterSort()
    var
        Opened: TestPage "PERM PageOpen Procs";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror RunProcsAfterSort(Opened);
        Finally();
        Observer.Expect('open', 'Page PERM PageOpen Procs has to close. | FormAbort:Permission');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: a page procedure that marks a row and filters on the mark, then Run of a List from a called procedure: it closes the page (FormAbort:Permission).
    [Test]
    procedure ListProcedureAfterMark()
    var
        Opened: TestPage "PERM PageOpen Procs";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror RunProcsAfterMark(Opened);
        Finally();
        Observer.Expect('open', 'Page PERM PageOpen Procs has to close. | FormAbort:Permission');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: a page procedure that writes a row, then Run of a List from a called procedure: it closes the page (FormAbort:Permission).
    [Test]
    procedure ListProcedureAfterWrite()
    var
        Opened: TestPage "PERM PageOpen Procs";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror RunProcsAfterWrite(Opened);
        Finally();
        Observer.Expect('open', 'Page PERM PageOpen Procs has to close. | FormAbort:Permission');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: a page procedure that writes a row and commits, then Run of a List from a called procedure: it closes the page (FormAbort:Permission).
    [Test]
    procedure ListProcedureAfterWriteCommit()
    var
        Opened: TestPage "PERM PageOpen Procs";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror RunProcsAfterWriteCommit(Opened);
        Finally();
        Observer.Expect('open', 'Page PERM PageOpen Procs has to close. | FormAbort:Permission');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: a page procedure that binds a manual subscriber, then Run of a List from a called procedure: it closes the page (FormAbort:Permission).
    [Test]
    procedure ListProcedureAfterBind()
    var
        Opened: TestPage "PERM PageOpen Procs";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror RunProcsAfterBind(Opened);
        Finally();
        Observer.Expect('open', 'Page PERM PageOpen Procs has to close. | FormAbort:Permission');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: a page procedure that sets a page global that OnAfterGetRecord reads, then Run of a Card from a called procedure: it closes the page (FormAbort:Permission).
    [Test]
    procedure CardProcedureAfterSetFlag()
    var
        Opened: TestPage "PERM PageOpen ProcsCard";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror RunProcsCardAfterSetFlag(Opened);
        Finally();
        Observer.Expect('open', 'Page PERM PageOpen ProcsCard has to close. | FormAbort:Permission');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: a page procedure that sets a range on Rec, then Run of a Card from a called procedure: it closes the page (FormAbort:Permission).
    [Test]
    procedure CardProcedureAfterRange()
    var
        Opened: TestPage "PERM PageOpen ProcsCard";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror RunProcsCardAfterRange(Opened);
        Finally();
        Observer.Expect('open', 'Page PERM PageOpen ProcsCard has to close. | FormAbort:Permission');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: a page procedure that filters Rec in another filter group, then Run of a Card from a called procedure: it closes the page (FormAbort:Permission).
    [Test]
    procedure CardProcedureAfterGroup()
    var
        Opened: TestPage "PERM PageOpen ProcsCard";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror RunProcsCardAfterGroup(Opened);
        Finally();
        Observer.Expect('open', 'Page PERM PageOpen ProcsCard has to close. | FormAbort:Permission');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: a page procedure that sorts Rec descending, then Run of a Card from a called procedure: it closes the page (FormAbort:Permission).
    [Test]
    procedure CardProcedureAfterSort()
    var
        Opened: TestPage "PERM PageOpen ProcsCard";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror RunProcsCardAfterSort(Opened);
        Finally();
        Observer.Expect('open', 'Page PERM PageOpen ProcsCard has to close. | FormAbort:Permission');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: a page procedure that marks a row and filters on the mark, then Run of a Card from a called procedure: it closes the page (FormAbort:Permission).
    [Test]
    procedure CardProcedureAfterMark()
    var
        Opened: TestPage "PERM PageOpen ProcsCard";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror RunProcsCardAfterMark(Opened);
        Finally();
        Observer.Expect('open', 'Page PERM PageOpen ProcsCard has to close. | FormAbort:Permission');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: a page procedure that writes a row, then Run of a Card from a called procedure: it closes the page (FormAbort:Permission).
    [Test]
    procedure CardProcedureAfterWrite()
    var
        Opened: TestPage "PERM PageOpen ProcsCard";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror RunProcsCardAfterWrite(Opened);
        Finally();
        Observer.Expect('open', 'Page PERM PageOpen ProcsCard has to close. | FormAbort:Permission');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: a page procedure that writes a row and commits, then Run of a Card from a called procedure: it closes the page (FormAbort:Permission).
    [Test]
    procedure CardProcedureAfterWriteCommit()
    var
        Opened: TestPage "PERM PageOpen ProcsCard";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror RunProcsCardAfterWriteCommit(Opened);
        Finally();
        Observer.Expect('open', 'Page PERM PageOpen ProcsCard has to close. | FormAbort:Permission');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    // CLAIM: a page procedure that binds a manual subscriber, then Run of a Card from a called procedure: it closes the page (FormAbort:Permission).
    [Test]
    procedure CardProcedureAfterBind()
    var
        Opened: TestPage "PERM PageOpen ProcsCard";
    begin
        Initialize(1, 'PERM PO READ');
        asserterror RunProcsCardAfterBind(Opened);
        Finally();
        Observer.Expect('open', 'Page PERM PageOpen ProcsCard has to close. | FormAbort:Permission');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure PlainCardHandler(var Opened: TestPage "PERM PageOpen PlainCard")
    begin
        Log.Add('handler');
        Opened.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure PlainHandler(var Opened: TestPage "PERM PageOpen Plain")
    begin
        Log.Add('handler ' + Opened."Code".Value());
        Opened.OK().Invoke();
    end;

    local procedure Initialize(RowCount: Integer; SetName: Code[20])
    var
        Row: Record "PERM PageOpen Row";
        FlowRow: Record "PERM PageOpen FlowRow";
        Extra: Record "PERM PageOpen Extra";
        Written: Record "PERM PageOpen Written";
        Index: Integer;
    begin
        Written.DeleteAll();
        Row.DeleteAll();
        FlowRow.DeleteAll();
        Extra.DeleteAll();
        for Index := 1 to RowCount do begin
            Row."Code" := 'R' + Format(Index);
            Row.Insert();
            FlowRow."Code" := Row."Code";
            FlowRow.Insert();
            Extra."Code" := Row."Code";
            Extra.Insert();
        end;
        Commit();
        Log.Take();
        ClearLastError();
        Mock.Start();
        Mock.Set(SetName);
    end;

    local procedure Finally()
    var
        ErrorText: Text;
        ErrorCode: Text;
    begin
        ErrorText := GetLastErrorText();
        ErrorCode := GetLastErrorCode();
        Mock.Stop();
        ClearLastError();
        Observer.Observe('open', ErrorText + ' | ' + ErrorCode);
        Observer.Observe('log', Log.Take());
    end;

    local procedure InitializeExact(SetName: Code[20])
    var
        Row: Record "PERM PageOpen ExactRow";
    begin
        Row.DeleteAll();
        Row."Code" := 'R1';
        Row.Insert();
        Initialize(1, SetName);
    end;

    local procedure RunExact(var Opened: TestPage "PERM PageOpen Exact")
    var
        Opening: Page "PERM PageOpen Exact";
    begin
        Opened.Trap();
        Opening.Run();
    end;

    local procedure RunExactWith(var Opened: TestPage "PERM PageOpen Exact"; var Opening: Page "PERM PageOpen Exact")
    begin
        Opened.Trap();
        Opening.Run();
    end;

    local procedure RunOnly(var Opening: Page "PERM PageOpen Exact")
    begin
        Opening.Run();
    end;

    local procedure RunPlain(var Opened: TestPage "PERM PageOpen Plain")
    var
        Opening: Page "PERM PageOpen Plain";
    begin
        Opened.Trap();
        Opening.Run();
    end;

    local procedure StaticRunExact(var Opened: TestPage "PERM PageOpen Exact")
    begin
        Opened.Trap();
        Page.Run(Page::"PERM PageOpen Exact");
    end;

    local procedure OpenViewExact(var Opened: TestPage "PERM PageOpen Exact")
    begin
        Opened.OpenView();
    end;

    local procedure OpenEditExact(var Opened: TestPage "PERM PageOpen Exact")
    begin
        Opened.OpenEdit();
    end;

    local procedure RunModalPlain()
    var
        Opening: Page "PERM PageOpen Plain";
    begin
        Opening.RunModal();
    end;

    local procedure RunPlainCard(var Opened: TestPage "PERM PageOpen PlainCard")
    var
        Opening: Page "PERM PageOpen PlainCard";
    begin
        Opened.Trap();
        Opening.Run();
    end;

    local procedure OuterRunExact(var Opened: TestPage "PERM PageOpen Exact")
    begin
        RunExact(Opened);
    end;

    local procedure RunCaption(var Opened: TestPage "PERM PageOpen Caption")
    var
        Opening: Page "PERM PageOpen Caption";
    begin
        Opened.Trap();
        Opening.Run();
    end;

    local procedure RunStmt(var Opened: TestPage "PERM PageOpen Stmt")
    var
        Opening: Page "PERM PageOpen Stmt";
    begin
        Opened.Trap();
        Opening.Run();
    end;

    local procedure RunUnit(var Opened: TestPage "PERM PageOpen Unit")
    var
        Opening: Page "PERM PageOpen Unit";
    begin
        Opened.Trap();
        Opening.Run();
    end;

    local procedure RunCalc(var Opened: TestPage "PERM PageOpen Calc")
    var
        Opening: Page "PERM PageOpen Calc";
    begin
        Opened.Trap();
        Opening.Run();
    end;

    local procedure RunFindSet(var Opened: TestPage "PERM PageOpen FindSet")
    var
        Opening: Page "PERM PageOpen FindSet";
    begin
        Opened.Trap();
        Opening.Run();
    end;

    local procedure RunIsEmpty(var Opened: TestPage "PERM PageOpen IsEmpty")
    var
        Opening: Page "PERM PageOpen IsEmpty";
    begin
        Opened.Trap();
        Opening.Run();
    end;

    local procedure RunList(var Opened: TestPage "PERM PageOpen List")
    var
        Opening: Page "PERM PageOpen List";
    begin
        Opened.Trap();
        Opening.Run();
    end;

    local procedure AssertRunInside(var Opened: TestPage "PERM PageOpen Plain")
    var
        Opening: Page "PERM PageOpen Plain";
    begin
        asserterror begin
            Opened.Trap();
            Opening.Run();
            Error('PERM opened');
        end;
    end;

    local procedure RunProcsAfterNothing(var Opened: TestPage "PERM PageOpen Procs")
    var
        Opening: Page "PERM PageOpen Procs";
    begin
        Opening.Nothing();
        Opened.Trap();
        Opening.Run();
    end;

    local procedure RunProcsAfterNarrow(var Opened: TestPage "PERM PageOpen Procs")
    var
        Opening: Page "PERM PageOpen Procs";
    begin
        Opening.Narrow();
        Opened.Trap();
        Opening.Run();
    end;

    local procedure RunProcsCardAfterNothing(var Opened: TestPage "PERM PageOpen ProcsCard")
    var
        Opening: Page "PERM PageOpen ProcsCard";
    begin
        Opening.Nothing();
        Opened.Trap();
        Opening.Run();
    end;

    local procedure RunProcsCardAfterNarrow(var Opened: TestPage "PERM PageOpen ProcsCard")
    var
        Opening: Page "PERM PageOpen ProcsCard";
    begin
        Opening.Narrow();
        Opened.Trap();
        Opening.Run();
    end;

    local procedure StaticRunModalPlain()
    begin
        Page.RunModal(Page::"PERM PageOpen Plain");
    end;

    local procedure RunModalPlainCard()
    var
        Opening: Page "PERM PageOpen PlainCard";
    begin
        Opening.RunModal();
    end;

    local procedure RunModalAssigned()
    var
        Opening: Page "PERM PageOpen Plain";
        Answer: Action;
    begin
        Answer := Opening.RunModal();
        Error('PERM opened %1', Answer);
    end;

    local procedure RunModalCompared()
    var
        Opening: Page "PERM PageOpen Plain";
    begin
        if Opening.RunModal() = Action::OK then
            Error('PERM OK');
        Error('PERM other');
    end;

    local procedure RunProcsAfterSetFlag(var Opened: TestPage "PERM PageOpen Procs")
    var
        Opening: Page "PERM PageOpen Procs";
    begin
        Opening.SetFlag();
        Opened.Trap();
        Opening.Run();
    end;

    local procedure RunProcsAfterRange(var Opened: TestPage "PERM PageOpen Procs")
    var
        Opening: Page "PERM PageOpen Procs";
    begin
        Opening.SetARange();
        Opened.Trap();
        Opening.Run();
    end;

    local procedure RunProcsAfterGroup(var Opened: TestPage "PERM PageOpen Procs")
    var
        Opening: Page "PERM PageOpen Procs";
    begin
        Opening.GroupFilter();
        Opened.Trap();
        Opening.Run();
    end;

    local procedure RunProcsAfterSort(var Opened: TestPage "PERM PageOpen Procs")
    var
        Opening: Page "PERM PageOpen Procs";
    begin
        Opening.SortDown();
        Opened.Trap();
        Opening.Run();
    end;

    local procedure RunProcsAfterMark(var Opened: TestPage "PERM PageOpen Procs")
    var
        Opening: Page "PERM PageOpen Procs";
    begin
        Opening.MarkRow();
        Opened.Trap();
        Opening.Run();
    end;

    local procedure RunProcsAfterWrite(var Opened: TestPage "PERM PageOpen Procs")
    var
        Opening: Page "PERM PageOpen Procs";
    begin
        Opening.WriteRow();
        Opened.Trap();
        Opening.Run();
    end;

    local procedure RunProcsAfterWriteCommit(var Opened: TestPage "PERM PageOpen Procs")
    var
        Opening: Page "PERM PageOpen Procs";
    begin
        Opening.WriteAndCommit();
        Opened.Trap();
        Opening.Run();
    end;

    local procedure RunProcsAfterBind(var Opened: TestPage "PERM PageOpen Procs")
    var
        Opening: Page "PERM PageOpen Procs";
    begin
        Opening.BindOne();
        Opened.Trap();
        Opening.Run();
    end;

    local procedure RunProcsCardAfterSetFlag(var Opened: TestPage "PERM PageOpen ProcsCard")
    var
        Opening: Page "PERM PageOpen ProcsCard";
    begin
        Opening.SetFlag();
        Opened.Trap();
        Opening.Run();
    end;

    local procedure RunProcsCardAfterRange(var Opened: TestPage "PERM PageOpen ProcsCard")
    var
        Opening: Page "PERM PageOpen ProcsCard";
    begin
        Opening.SetARange();
        Opened.Trap();
        Opening.Run();
    end;

    local procedure RunProcsCardAfterGroup(var Opened: TestPage "PERM PageOpen ProcsCard")
    var
        Opening: Page "PERM PageOpen ProcsCard";
    begin
        Opening.GroupFilter();
        Opened.Trap();
        Opening.Run();
    end;

    local procedure RunProcsCardAfterSort(var Opened: TestPage "PERM PageOpen ProcsCard")
    var
        Opening: Page "PERM PageOpen ProcsCard";
    begin
        Opening.SortDown();
        Opened.Trap();
        Opening.Run();
    end;

    local procedure RunProcsCardAfterMark(var Opened: TestPage "PERM PageOpen ProcsCard")
    var
        Opening: Page "PERM PageOpen ProcsCard";
    begin
        Opening.MarkRow();
        Opened.Trap();
        Opening.Run();
    end;

    local procedure RunProcsCardAfterWrite(var Opened: TestPage "PERM PageOpen ProcsCard")
    var
        Opening: Page "PERM PageOpen ProcsCard";
    begin
        Opening.WriteRow();
        Opened.Trap();
        Opening.Run();
    end;

    local procedure RunProcsCardAfterWriteCommit(var Opened: TestPage "PERM PageOpen ProcsCard")
    var
        Opening: Page "PERM PageOpen ProcsCard";
    begin
        Opening.WriteAndCommit();
        Opened.Trap();
        Opening.Run();
    end;

    local procedure RunProcsCardAfterBind(var Opened: TestPage "PERM PageOpen ProcsCard")
    var
        Opening: Page "PERM PageOpen ProcsCard";
    begin
        Opening.BindOne();
        Opened.Trap();
        Opening.Run();
    end;
}
