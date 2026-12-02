// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-run-integer-record-fieldref-method
// Scope: in-scope. Page.Run and Page.RunModal with a Variant that holds no value (and one that holds an Integer) as the record, with page id 0 and with the id of a card page (no PageHandler: the run with a handler raised an uninitialized-variable error of the test host and was not measured).
// Fixtures used: Probe Observer (codeunit 69160); own table 77811 (FC Dots Row, from record/filters/FilterDotsOnlyTypes.al); own objects 77814-77815 (Page Run Unassigned Variant, FC Dots Card)
// Probe: from al-runner issue 8213, part 3 (Page.Run with an unassigned Variant). Observed on
//   Windows BC containers 27.5, 28.5 and 29.0; every literal asserted below is what BC produced. The corpus CI matrix checks it on BC on Linux.
// Facts: Page.Run and Page.RunModal with a Variant that holds no value raise the error NotInitialized, with page id 0 and with the id of a card page, and a Variant that holds an Integer raises Conversion; error texts as asserted.
// BC versions: 27, 28, 29

page 77815 "FC Dots Card"
{
    PageType = Card;
    SourceTable = "FC Dots Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
        }
    }
}

codeunit 77814 "Page Run Unassigned Variant"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure PageRun_Zero_UnassignedVariant()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
    begin
        asserterror Page.Run(0, V);
        Observer.ObserveError('run');
        Observer.Expect('run|text', 'Microsoft.Dynamics.Nav.Runtime.NavVariant variable not initialized.');
        Observer.Expect('run|code', 'NotInitialized');
        Observer.Verify();
    end;

    [Test]
    procedure PageRunModal_Zero_UnassignedVariant()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
    begin
        asserterror Page.RunModal(0, V);
        Observer.ObserveError('runModal');
        Observer.Expect('runModal|text', 'Microsoft.Dynamics.Nav.Runtime.NavVariant variable not initialized.');
        Observer.Expect('runModal|code', 'NotInitialized');
        Observer.Verify();
    end;

    [Test]
    procedure PageRun_Zero_IntegerVariant()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
    begin
        V := 5;
        asserterror Page.Run(0, V);
        Observer.ObserveError('run');
        Observer.Expect('run|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle.');
        Observer.Expect('run|code', 'Conversion');
        Observer.Verify();
    end;

    [Test]
    procedure PageRun_Card_UnassignedVariant_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
    begin
        asserterror Page.Run(Page::"FC Dots Card", V);
        Observer.ObserveError('run');
        Observer.Expect('run|text', 'Microsoft.Dynamics.Nav.Runtime.NavVariant variable not initialized.');
        Observer.Expect('run|code', 'NotInitialized');
        Observer.Verify();
    end;

    [Test]
    procedure PageRun_NoHandler_RefusedBeforeOnOpenPage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Take();
        asserterror Page.Run(Page::"LT UiMode Card");
        Observer.ObserveError('run');
        Observer.Observe('log', Log.Take());
        Observer.Expect('run|text', 'Unhandled UI: Page 97536');
        Observer.Expect('run|code', 'MissingUIHandler');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    var
        Log: Codeunit "LT UiMode Log";
        Observer: Codeunit "Probe Observer";

    local procedure Meta(PageId: Integer; Prefix: Text)
    var
        PageMeta: Record "Page Metadata";
    begin
        if not PageMeta.Get(PageId) then begin
            Observer.Observe(Prefix + ' meta', 'not found');
            exit;
        end;
        Observer.Observe(Prefix + ' card page id', Format(PageMeta.CardPageID));
        Observer.Observe(Prefix + ' insert allowed', Format(PageMeta.InsertAllowed));
        Observer.Observe(Prefix + ' modify allowed', Format(PageMeta.ModifyAllowed));
        Observer.Observe(Prefix + ' delete allowed', Format(PageMeta.DeleteAllowed));
    end;

    local procedure Seed()
    var
        R: Record "LT Z Row";
    begin
        R.DeleteAll();
        R.Id := 1;
        R.Name := 'One';
        R.Insert();
        R.Id := 2;
        R.Name := 'Two';
        R.Insert();
    end;

    [Test]
    procedure ZSearchTermsML_PageRunsUnchanged()
    var
        P: TestPage "LT Z XB Base";
    begin
        Seed();
        Meta(Page::"LT Z XB Base", 'ml');
        P.OpenEdit();
        P.First();
        Observer.Observe('name', P.Name.Value());
        Observer.Observe('name editable', Format(P.Name.Editable()));
        Observer.Observe('delete it visible', Format(P.DeleteIt.Visible()));
        P.Close();
        Observer.Expect('ml card page id', '0');
        Observer.Expect('ml insert allowed', 'Yes');
        Observer.Expect('ml modify allowed', 'Yes');
        Observer.Expect('ml delete allowed', 'Yes');
        Observer.Expect('name', 'One');
        Observer.Expect('name editable', 'Yes');
        Observer.Expect('delete it visible', 'Yes');
        Observer.Verify();
    end;
}
