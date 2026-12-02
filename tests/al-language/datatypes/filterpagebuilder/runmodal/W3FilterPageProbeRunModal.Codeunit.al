//sub:filterpage
// FilterPageBuilder (md:224): default PageCaption, Format, error texts, copy of the record filters, unused results and RunModal with a FilterPageHandler.

codeunit 56440 "W3 FilterPage Probe RunModal"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        HandlerLog: Text;
        HandlerAnswer: Boolean;

    [FilterPageHandler]
    procedure ConfirmHandler(var Rows: RecordRef): Boolean
    begin
        HandlerLog += 'handler table=' + Format(Rows.Number() = Database::"W3 Row") + ' view=[' + Rows.GetView() + ']';
        Rows.Field(1).SetFilter('4..6');
        exit(HandlerAnswer);
    end;

    [Test]
    [HandlerFunctions('ConfirmHandler')]
    procedure RunModal_WithAFilterPageHandler_Confirmed()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
        Answer: Boolean;
    begin
        HandlerLog := '';
        HandlerAnswer := true;
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddField('Rows', Row.Id);
        Answer := FPB.RunModal();
        Observer.Observe('RunModal', Format(Answer));
        Observer.Observe('handler', HandlerLog);
        Observer.Observe('builder view', FPB.GetView('Rows'));
        Observer.Observe('record filter', Row.GetFilter(Id));
        Observer.Expect('RunModal', 'Yes');
        Observer.Expect('handler', 'handler table=Yes view=[VERSION(1) SORTING(Id) WHERE(Id=FILTER(1..3))]');
        Observer.Expect('builder view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(4..6))');
        Observer.Expect('record filter', '1..3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ConfirmHandler')]
    procedure RunModal_WithAFilterPageHandler_Cancelled()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
        Answer: Boolean;
    begin
        HandlerLog := '';
        HandlerAnswer := false;
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddField('Rows', Row.Id);
        Answer := FPB.RunModal();
        Observer.Observe('RunModal', Format(Answer));
        Observer.Observe('handler', HandlerLog);
        Observer.Observe('builder view', FPB.GetView('Rows'));
        Observer.Expect('RunModal', 'No');
        Observer.Expect('handler', 'handler table=Yes view=[VERSION(1) SORTING(Id) WHERE(Id=FILTER(1..3))]');
        Observer.Expect('builder view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(4..6))');
        Observer.Verify();
    end;
}
