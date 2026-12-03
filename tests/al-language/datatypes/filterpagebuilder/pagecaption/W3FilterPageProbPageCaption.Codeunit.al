//sub:filterpage
// FilterPageBuilder (md:224): default PageCaption, Format, error texts, copy of the record filters, unused results and RunModal with a FilterPageHandler.

codeunit 56441 "W3 FilterPage Prob PageCaption"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        HandlerLog: Text;
        HandlerAnswer: Boolean;

    [Test]
    procedure PageCaption_DefaultOfAFreshBuilder()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Observer.Observe('PageCaption', FPB.PageCaption());
        Observer.Observe('is empty', Format(FPB.PageCaption() = ''));
        Observer.Observe('Format', Format(FPB));
        Observer.Observe('Count', Format(FPB.Count()));
        Observer.Expect('PageCaption', 'Filter Page');
        Observer.Expect('is empty', 'No');
        Observer.Expect('Format', '');
        Observer.Expect('Count', '0');
        Observer.Verify();
    end;
}
