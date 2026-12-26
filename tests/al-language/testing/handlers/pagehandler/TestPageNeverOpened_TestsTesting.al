// Split from TestPageNeverOpened_Tests.al (corpus restructure): the tests of this file that belong to testing/handlers/pagehandler.

codeunit 50135 "TPNO Never Opened Test Testing"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        HandlerDescr: Text;
        HandlerCalls: Integer;
        MessageCalls: Integer;

    local procedure Initialize(var Row: Record "TPNO Row")
    begin
        Row.DeleteAll();
        Row.Init();
        Row."No." := 'R1';
        Row.Descr := 'First row';
        Row.Insert();
        HandlerDescr := '';
        HandlerCalls := 0;
        MessageCalls := 0;
    end;

    // CLAIM 2, [PageHandler]: the page BC hands to the handler is open.
    [Test]
    [HandlerFunctions('TpnoRowCardHandler')]
    procedure PageHandler_ReceivesAnOpenPage()
    var
        Row: Record "TPNO Row";
    begin
        Initialize(Row);

        Page.Run(Page::"TPNO Row Card", Row);

        Assert.AreEqual(1, HandlerCalls, 'The [PageHandler] must run once.');
        Assert.AreEqual('First row', HandlerDescr, 'The page handed to a [PageHandler] must be open and readable.');
    end;

    [PageHandler]
    procedure TpnoRowCardHandler(var Card: TestPage "TPNO Row Card")
    begin
        HandlerCalls += 1;
        HandlerDescr := Card.Descr.Value();
    end;
}
