// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/attributes/devenv-messagehandler-attribute
// Scope: Cloud-compatible
// BC versions: 27, 28, 29
// local object: These tests exercise client messages from two property-specific Card fixtures.

codeunit 69696 "PAG Filtered Close Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        FilteredUnavailableMessages: Integer;

    [Test]
    [HandlerFunctions('FilteredCardMessage')]
    procedure Card_Close_AfterLeavingView_ShowsUnavailableRecord()
    var
        Row: Record "PAG Filtered Close Row" temporary;
        Card: TestPage "PAG Filtered Close Card";
    begin
        // [GIVEN] A trapped temporary Card with one row in the Posted = false view.
        Initialize(Row);
        Card.Trap();
        Page.Run(Page::"PAG Filtered Close Card", Row);

        // [WHEN] The action posts the row, moving it out of the view, and requests a close.
        Card.PostAndClose.Invoke();

        // [THEN] The unavailable-record message is delivered exactly once.
        if FilteredUnavailableMessages <> 1 then
            Error('Expected one unavailable-record message, got %1.', FilteredUnavailableMessages);
    end;

    [Test]
    procedure Card_Close_AfterRetainingRow_ShowsNoMessage()
    var
        Row: Record "PAG Filtered Close Row" temporary;
        Card: TestPage "PAG Retained Close Card";
    begin
        // [GIVEN] The same trapped Card with a view that still includes the row after posting.
        Initialize(Row);
        Card.Trap();
        Page.Run(Page::"PAG Retained Close Card", Row);

        // [WHEN] The matching action posts the row and requests a close.
        // [THEN] The call completes with no UI message and no message handler registered.
        Card.PostAndClose.Invoke();
    end;

    [Test]
    [HandlerFunctions('FilteredCardMessage')]
    procedure Card_Action_LeavesViewWithoutExplicitClose_ShowsUnavailableRecord()
    var
        Row: Record "PAG Filtered Close Row" temporary;
        Card: TestPage "PAG Filtered Close Card";
    begin
        // [GIVEN] A trapped temporary Card with one row in the Posted = false view.
        Initialize(Row);
        Card.Trap();
        Page.Run(Page::"PAG Filtered Close Card", Row);

        // [WHEN] The action posts the row without explicitly closing the Card.
        Card.PostRow.Invoke();

        // [THEN] The unavailable-record message is already delivered when the action returns.
        if FilteredUnavailableMessages <> 1 then
            Error('Expected one unavailable-record message, got %1.', FilteredUnavailableMessages);
    end;

    [MessageHandler]
    procedure FilteredCardMessage(MessageText: Text[1024])
    begin
        if StrPos(MessageText, 'The record that you tried to open is not available.') = 0 then
            Error('Unexpected message: %1.', MessageText);
        FilteredUnavailableMessages += 1;
    end;

    local procedure Initialize(var Row: Record "PAG Filtered Close Row" temporary)
    begin
        Row.DeleteAll();
        Clear(FilteredUnavailableMessages);
        Row.Id := 1;
        Row.RowKind := 7;
        Row.Insert();
    end;
}
