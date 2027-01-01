// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-handling-errors-using-try-methods
// Scope: in-scope. A [TryFunction] declared in a table, page or report extension that takes an interface by value, called
//   with an interface variable without an implementation, from outside and from its own object.
// Fixtures used: Library Assert; "TAE Side", "TAE Worker" (TryArgReceiverFixtures.al), TryArgExtensionFixtures.al.
// Probe: written for al-runner issue 12871, observed on BC 28.5. Every literal asserted below is what BC produced.
// Facts: an outcome is `<result>|<body ran>|<last error text>|<code>` when the call returned, and
//   `raised||<last error text>|<code>` when the error left the statement.
// Results: the used call traps the read in every extension kind, also when the object calls its own; a statement raises.
// BC versions: 27, 28, 29

codeunit 77329 "TAE Extension Kind Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Ran: Boolean;
        Ended: Boolean;
        Outcome: Text;

    [Test] procedure TableExtension_Called() begin Run('Table|Called', false, Trapped()); end;
    [Test] procedure TableExtension_Own() begin Run('Table|Own', false, Raised()); end;
    [Test] procedure TableExtension_Statement() begin Run('Table|Statement', false, Raised()); end;
    [Test] procedure TableExtension_OwnStatement() begin Run('Table|OwnStatement', false, Raised()); end;
    [Test] procedure TableExtension_Assigned() begin Run('Table|Called', true, 'Yes|Yes||'); end;
    [Test] procedure PageExtension_Called() begin Run('Page|Called', false, Trapped()); end;
    [Test] procedure PageExtension_Own() begin Run('Page|Own', false, Raised()); end;
    [Test] procedure PageExtension_Statement() begin Run('Page|Statement', false, Raised()); end;
    [Test] procedure PageExtension_OwnStatement() begin Run('Page|OwnStatement', false, Raised()); end;
    [Test] procedure PageExtension_Assigned() begin Run('Page|Called', true, 'Yes|Yes||'); end;
    [Test] procedure ReportExtension_Called() begin Run('Report|Called', false, Trapped()); end;
    [Test] procedure ReportExtension_Own() begin Run('Report|Own', false, Raised()); end;
    [Test] procedure ReportExtension_Statement() begin Run('Report|Statement', false, Raised()); end;
    [Test] procedure ReportExtension_OwnStatement() begin Run('Report|OwnStatement', false, Raised()); end;
    [Test] procedure ReportExtension_Assigned() begin Run('Report|Called', true, 'Yes|Yes||'); end;

    local procedure Trapped(): Text
    begin
        exit('No|No|Interface not initialized|InvalidOperation');
    end;

    local procedure Raised(): Text
    begin
        exit('raised||Interface not initialized|InvalidOperation');
    end;

    local procedure Run(Shape: Text; Assigned: Boolean; Expected: Text)
    var
        Row: Record "TAE Ext Row";
        ExtPage: Page "TAE Ext Page";
        ExtReport: Report "TAE Ext Report";
        Item: Codeunit "TAE Worker";
        Side: Interface "TAE Side";
    begin
        Ran := false;
        Ended := false;
        Outcome := '';
        ClearLastError();
        if Assigned then
            Side := Item;
        case Shape of
            'Table|Called':
                asserterror Finish(Row.TryTake(Side, Ran));
            'Table|Own':
                asserterror Finish(Row.Own(Side, Ran));
            'Table|Statement':
                asserterror
                begin
                    Row.TryTake(Side, Ran);
                    Finish(true);
                end;
            'Table|OwnStatement':
                asserterror
                begin
                    Row.OwnStatement(Side, Ran);
                    Finish(true);
                end;
            'Page|Called':
                asserterror Finish(ExtPage.TryTake(Side, Ran));
            'Page|Own':
                asserterror Finish(ExtPage.Own(Side, Ran));
            'Page|Statement':
                asserterror
                begin
                    ExtPage.TryTake(Side, Ran);
                    Finish(true);
                end;
            'Page|OwnStatement':
                asserterror
                begin
                    ExtPage.OwnStatement(Side, Ran);
                    Finish(true);
                end;
            'Report|Called':
                asserterror Finish(ExtReport.TryTake(Side, Ran));
            'Report|Own':
                asserterror Finish(ExtReport.Own(Side, Ran));
            'Report|Statement':
                asserterror
                begin
                    ExtReport.TryTake(Side, Ran);
                    Finish(true);
                end;
            'Report|OwnStatement':
                asserterror
                begin
                    ExtReport.OwnStatement(Side, Ran);
                    Finish(true);
                end;
        end;
        if not Ended then
            Outcome := 'raised||' + GetLastErrorText() + '|' + GetLastErrorCode();
        Assert.AreEqual(Expected, Outcome, 'outcome');
    end;

    local procedure Finish(Result: Boolean)
    begin
        Ended := true;
        Outcome := Format(Result) + '|' + Format(Ran) + '|' + GetLastErrorText() + '|' + GetLastErrorCode();
        Error('stop');
    end;
}
