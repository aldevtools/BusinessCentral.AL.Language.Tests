// Split from TestPageRecordTriggers.al (corpus restructure): the tests of this file that belong to datatypes/testpage/data-type.

codeunit 50137 "TRT Tests Types"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Initialize()
    var
        Row: Record "TRT Row";
        Echo: Record "TRT Echo";
    begin
        Row.DeleteAll();
        Echo.DeleteAll();
    end;

    [Test]
    procedure OpenNew_RunsOnNewRecordBeforeTheFieldsAreSet()
    var
        Row: Record "TRT Row";
        Card: TestPage "TRT Card";
    begin
        Initialize();

        Card.OpenNew();
        Card."No.".SetValue('NEW-1');
        Card.OK().Invoke();

        Row.Get('NEW-1');
        // Kind::Tenant is 1 and only OnNewRecord sets it; a blank record carries Extension (0).
        if Row.Kind <> Row.Kind::Tenant then
            Error('Kind was %1, expected Tenant — OnNewRecord did not run.', Format(Row.Kind));
    end;

    // Verified against real BC, two platform facts, neither the original test's premise:
    //   1. TestPage.Cancel() needs a genuine client Cancel affordance — a plain Card page
    //      opened via OpenNew() (not run modally) has none, so TestPage.Cancel() raises
    //      "The built-in action = Cancel is not found on the page." regardless of what
    //      actions the page declares.
    //   2. Close() is NOT a discard. The row does not exist before Close() (confirmed by
    //      probing Row.Get() immediately before it) but does exist after — Close() on a
    //      dirty new-record Card page persists it, the same as OK() does. A plain
    //      SourceTable-bound Card page opened via OpenNew() has no client-level way to
    //      abandon a new row at all; that needs an explicit AL mechanism (e.g. an
    //      OnQueryClosePage guard, or InsertAllowed = false — see TestPageInsertAllowed_Tests),
    //      not a bare Close().
    [Test]
    procedure Close_WithoutOK_StillPersistsTheNewRow()
    var
        Row: Record "TRT Row";
        Card: TestPage "TRT Card";
    begin
        Initialize();

        Card.OpenNew();
        Card."No.".SetValue('CLOSED-NO-OK');
        if Row.Get('CLOSED-NO-OK') then
            Error('the row must not exist before Close() persists it — this assertion catches a '
                + 'test environment where the record was already inserted eagerly on SetValue.');
        Card.Close();

        if not Row.Get('CLOSED-NO-OK') then
            Error('Close() on a dirty new-record Card page must persist it, the same as OK() — '
                + 'if this starts failing, real BC has started letting Close() discard, and '
                + 'Cancel_DiscardsTheNewRow (see TestPageInsertAllowed_Tests for the pattern of '
                + 'proving a refused write) should be reinstated instead of this test.');
    end;
}
