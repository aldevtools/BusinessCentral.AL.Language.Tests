// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/codeunit/codeunit-run-method
// Scope: OnPrem app, because a Cloud app may not call a procedure with Scope('OnPrem') (AL0296).
// Fixtures used: Probe Observer (codeunit 69160)
// local object: the attribute Scope('OnPrem') on the procedures of the call chain is under test.
// Probe (al-runner issue 10765): the object the missing-object error names as the caller when the procedure that asks for the
//   missing codeunit, report or table, or the procedure that calls it, has Scope('OnPrem'). The other attributes and routes are in
//   tests/al-language/datatypes/codeunit/run/MissingCallerFacts.al.
// Facts (observed on a local BC 28.5): the codeunit of the calling procedure, as without the attribute.
// BC versions: 27, 28, 29

codeunit 98375 "MCG Inner"
{
    [Scope('OnPrem')]
    procedure ScopedCodeunit()
    begin
        Codeunit.Run(99999999);
    end;

    [Scope('OnPrem')]
    procedure ScopedReport()
    begin
        Report.Run(99999999);
    end;

    [Scope('OnPrem')]
    procedure ScopedTable()
    var
        Ref: RecordRef;
    begin
        Ref.Open(99999999);
    end;

    procedure Plain()
    begin
        Codeunit.Run(99999999);
    end;
}

codeunit 98376 "MCG Outer"
{
    procedure ScopedCodeunit()
    var
        Inner: Codeunit "MCG Inner";
    begin
        Inner.ScopedCodeunit();
    end;

    procedure ScopedReport()
    var
        Inner: Codeunit "MCG Inner";
    begin
        Inner.ScopedReport();
    end;

    procedure ScopedTable()
    var
        Inner: Codeunit "MCG Inner";
    begin
        Inner.ScopedTable();
    end;

    [Scope('OnPrem')]
    procedure ScopedCaller()
    var
        Inner: Codeunit "MCG Inner";
    begin
        Inner.Plain();
    end;
}

codeunit 98377 "MCG Missing Caller Scope Facts"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure MissingCaller_Nested_Scope_Codeunit()
    var
        Observer: Codeunit "Probe Observer";
        Outer: Codeunit "MCG Outer";
    begin
        Initialize();

        ClearLastError();
        asserterror Outer.ScopedCodeunit();
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the CodeUnit object with the ID 99999999 from the object MCG Outer. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure MissingCaller_Nested_Scope_Report()
    var
        Observer: Codeunit "Probe Observer";
        Outer: Codeunit "MCG Outer";
    begin
        Initialize();

        ClearLastError();
        asserterror Outer.ScopedReport();
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Report object with the ID 99999999 from the object MCG Outer. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure MissingCaller_Nested_Scope_Table()
    var
        Observer: Codeunit "Probe Observer";
        Outer: Codeunit "MCG Outer";
    begin
        Initialize();

        ClearLastError();
        asserterror Outer.ScopedTable();
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Table object with the ID 99999999 from the object MCG Outer. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure MissingCaller_Nested_CallerScope()
    var
        Observer: Codeunit "Probe Observer";
        Outer: Codeunit "MCG Outer";
    begin
        Initialize();

        ClearLastError();
        asserterror Outer.ScopedCaller();
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the CodeUnit object with the ID 99999999 from the object MCG Outer. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    local procedure Initialize()
    begin
        // No table is used: nothing to clean.
    end;
}
