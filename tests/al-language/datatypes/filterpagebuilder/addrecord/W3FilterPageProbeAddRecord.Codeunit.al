//sub:filterpage
// FilterPageBuilder (md:224): default PageCaption, Format, error texts, copy of the record filters, unused results and RunModal with a FilterPageHandler.

codeunit 56442 "W3 FilterPage Probe AddRecord"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        HandlerLog: Text;
        HandlerAnswer: Boolean;

    [Test]
    procedure AddRecord_CopiesTheFiltersOfTheRecord()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
        RecRef: RecordRef;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rec', Row);
        Row.SetFilter(Id, '5');
        Observer.Observe('record view after change', Row.GetView());
        Observer.Observe('builder view after record change', FPB.GetView('Rec'));
        FPB.SetView('Rec', 'SORTING(Id) WHERE(Id=1(7))');
        Observer.Observe('record filter after SetView', Row.GetFilter(Id));
        Observer.Observe('builder view after SetView', FPB.GetView('Rec'));
        Row.Reset();
        Row.SetFilter(Id, '2');
        RecRef.GetTable(Row);
        FPB.AddRecordRef('Ref', RecRef);
        RecRef.Reset();
        RecRef.Field(1).SetFilter('9');
        Observer.Observe('RecordRef view after change', RecRef.GetView());
        Observer.Observe('builder view of the RecordRef copy', FPB.GetView('Ref'));
        Observer.Expect('record view after change', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(5))');
        Observer.Expect('builder view after record change', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(1..3))');
        Observer.Expect('record filter after SetView', '5');
        Observer.Expect('builder view after SetView', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('RecordRef view after change', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(9))');
        Observer.Expect('builder view of the RecordRef copy', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(9))');
        Observer.Verify();
    end;
}
