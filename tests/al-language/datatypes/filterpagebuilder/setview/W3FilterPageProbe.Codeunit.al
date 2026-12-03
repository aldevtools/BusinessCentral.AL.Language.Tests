//sub:filterpage
// FilterPageBuilder (md:224): default PageCaption, Format, error texts, copy of the record filters, unused results and RunModal with a FilterPageHandler.

codeunit 67763 "W3 FilterPage Probe"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        HandlerLog: Text;
        HandlerAnswer: Boolean;

    [TryFunction]
    local procedure TrySetViewEmpty(var FPB: FilterPageBuilder)
    begin
        FPB.SetView('Rows', '');
    end;

    [TryFunction]
    local procedure TrySetViewUnknown(var FPB: FilterPageBuilder)
    begin
        FPB.SetView('nope', 'SORTING(Id) WHERE(Id=1(1))');
    end;

    [Test]
    procedure Errors_SetViewOnUnknownControl()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Ok: Boolean;
    begin
        FPB.AddTable('Rows', Database::"W3 Row");
        Ok := TrySetViewUnknown(FPB);
        Observer.Observe('ok', Format(Ok));
        Observer.ObserveError('error');
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'Filter control nope is not defined in the FilterPageBuilder variable.');
        Observer.Expect('error|code', 'Argument');
        Observer.Verify();
    end;

    [Test]
    procedure UnusedResult_SetViewWithAnEmptyView()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Ok: Boolean;
    begin
        FPB.AddTable('Rows', Database::"W3 Row");
        Ok := TrySetViewEmpty(FPB);
        Observer.Observe('ok', Format(Ok));
        Observer.ObserveError('error');
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'The filter page view cannot be empty.');
        Observer.Expect('error|code', 'Argument');
        Observer.Verify();
    end;
}
