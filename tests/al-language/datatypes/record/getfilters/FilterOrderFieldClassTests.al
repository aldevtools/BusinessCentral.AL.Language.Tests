// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-getfilters-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); FilterOrderFieldClassObjects.al
// Probe (al-runner issue 9510): in which order do GetFilters, GetView and the error of a Find list filters on stored fields, FlowFields and FlowFilters?
// Area: 188 tests. The test name is Shape_Surface.
//   Shapes: the order of the SetRange calls, a FlowFilter with a lower or a higher number than the FlowField, used by its formula or not; lookup, sum,
//   exist and count; stored fields below and above; SystemId; fields of a table extension; fields declared out of number order; expressions and ranges;
//   captions; a temporary record; MarkedOnly; Ascending(false); filter group 2; filters from CopyFilters, Copy, CopyFilter, SetView, a var parameter
//   and an assignment (which takes none).
//   Surfaces: Record.GetFilters; Record.GetView(true) and GetView(false); the same two of a RecordRef from GetTable; the error of FindFirst, FindLast
//   and FindSet on an empty table. Single tests: Rec in OnOpenPage, filters set through FieldRefs, filters in two filter groups.
// Predicted, not measured yet: stored fields first (also those of a table extension), then FlowFilters, then FlowFields, then SystemId; by field number
//   inside each class; the order of the SetRange calls does not matter.
// Measured elsewhere: the FlowFilter set first and the FlowField second, GetFilters only (record/filters/ByValueRecordView.al); several stored fields
//   (PnAGetFilters.al, same folder).
// Not measured: a filter page, a report's request page, a query, FilterPageBuilder.
// BC versions: 27.5, 28.5, 29.0

codeunit 87198 "GFO Filter Order Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "GFO Log";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure FilterThenField_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: a FlowFilter, then the FlowField that uses it (the next higher number first).
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Day Filter", 1);
        Row.SetRange(Total, 0);
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Day Filter: 1, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure FilterThenField_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: a FlowFilter, then the FlowField that uses it (the next higher number first).
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Day Filter", 1);
        Row.SetRange(Total, 0);
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Day Filter=FILTER(1),Total=FILTER(0))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field6=FILTER(1),Field5=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure FilterThenField_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: a FlowFilter, then the FlowField that uses it (the next higher number first).
    var
        Row: Record "GFO Row";
        RecRef: RecordRef;
    begin
        Initialize();
        Row.SetRange("Day Filter", 1);
        Row.SetRange(Total, 0);
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Day Filter: 1, Total: 0');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Day Filter=FILTER(1),Total=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure FilterThenField_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: a FlowFilter, then the FlowField that uses it (the next higher number first).
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Day Filter", 1);
        Row.SetRange(Total, 0);
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Total: 0');
        Observer.Expect('FindLast', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Total: 0');
        Observer.Expect('FindSet', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure FieldThenFilter_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: the FlowField, then its FlowFilter.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Day Filter: 1, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure FieldThenFilter_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: the FlowField, then its FlowFilter.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Day Filter=FILTER(1),Total=FILTER(0))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field6=FILTER(1),Field5=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure FieldThenFilter_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: the FlowField, then its FlowFilter.
    var
        Row: Record "GFO Row";
        RecRef: RecordRef;
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Day Filter: 1, Total: 0');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Day Filter=FILTER(1),Total=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure FieldThenFilter_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: the FlowField, then its FlowFilter.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Total: 0');
        Observer.Expect('FindLast', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Total: 0');
        Observer.Expect('FindSet', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure FieldFilterField_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: the FlowField, its FlowFilter, and the FlowField again.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Row.SetRange(Total, 0);
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Day Filter: 1, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure FieldFilterField_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: the FlowField, its FlowFilter, and the FlowField again.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Row.SetRange(Total, 0);
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Day Filter=FILTER(1),Total=FILTER(0))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field6=FILTER(1),Field5=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure FieldFilterField_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: the FlowField, its FlowFilter, and the FlowField again.
    var
        Row: Record "GFO Row";
        RecRef: RecordRef;
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Row.SetRange(Total, 0);
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Day Filter: 1, Total: 0');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Day Filter=FILTER(1),Total=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure FieldFilterField_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: the FlowField, its FlowFilter, and the FlowField again.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Row.SetRange(Total, 0);
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Total: 0');
        Observer.Expect('FindLast', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Total: 0');
        Observer.Expect('FindSet', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure FilterClearedSetAgain_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: a FlowFilter and a FlowField; the FlowFilter is cleared and set again.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Day Filter", 1);
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter");
        Row.SetRange("Day Filter", 1);
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Day Filter: 1, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure FilterClearedSetAgain_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: a FlowFilter and a FlowField; the FlowFilter is cleared and set again.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Day Filter", 1);
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter");
        Row.SetRange("Day Filter", 1);
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Day Filter=FILTER(1),Total=FILTER(0))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field6=FILTER(1),Field5=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure FilterClearedSetAgain_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: a FlowFilter and a FlowField; the FlowFilter is cleared and set again.
    var
        Row: Record "GFO Row";
        RecRef: RecordRef;
    begin
        Initialize();
        Row.SetRange("Day Filter", 1);
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter");
        Row.SetRange("Day Filter", 1);
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Day Filter: 1, Total: 0');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Day Filter=FILTER(1),Total=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure FilterClearedSetAgain_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: a FlowFilter and a FlowField; the FlowFilter is cleared and set again.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Day Filter", 1);
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter");
        Row.SetRange("Day Filter", 1);
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Total: 0');
        Observer.Expect('FindLast', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Total: 0');
        Observer.Expect('FindSet', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure LowFilterFirst_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: a FlowFilter with a lower number than its FlowField, set first.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Early Filter", 2);
        Row.SetRange("Has Lines", true);
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Early Filter: 2, Has Lines: Yes');
        Observer.Verify();
    end;

    [Test]
    procedure LowFilterFirst_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: a FlowFilter with a lower number than its FlowField, set first.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Early Filter", 2);
        Row.SetRange("Has Lines", true);
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Early Filter=FILTER(2),Has Lines=FILTER(true))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field3=FILTER(2),Field7=FILTER(true))');
        Observer.Verify();
    end;

    [Test]
    procedure LowFilterFirst_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: a FlowFilter with a lower number than its FlowField, set first.
    var
        Row: Record "GFO Row";
        RecRef: RecordRef;
    begin
        Initialize();
        Row.SetRange("Early Filter", 2);
        Row.SetRange("Has Lines", true);
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Early Filter: 2, Has Lines: Yes');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Early Filter=FILTER(2),Has Lines=FILTER(true))');
        Observer.Verify();
    end;

    [Test]
    procedure LowFilterFirst_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: a FlowFilter with a lower number than its FlowField, set first.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Early Filter", 2);
        Row.SetRange("Has Lines", true);
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Row within the filter.\\Filters: Early Filter: 2, Has Lines: Yes');
        Observer.Expect('FindLast', 'There is no GFO Row within the filter.\\Filters: Early Filter: 2, Has Lines: Yes');
        Observer.Expect('FindSet', 'There is no GFO Row within the filter.\\Filters: Early Filter: 2, Has Lines: Yes');
        Observer.Verify();
    end;

    [Test]
    procedure LowFilterLast_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: a FlowFilter with a lower number than its FlowField, set last.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Has Lines", true);
        Row.SetRange("Early Filter", 2);
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Early Filter: 2, Has Lines: Yes');
        Observer.Verify();
    end;

    [Test]
    procedure LowFilterLast_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: a FlowFilter with a lower number than its FlowField, set last.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Has Lines", true);
        Row.SetRange("Early Filter", 2);
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Early Filter=FILTER(2),Has Lines=FILTER(true))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field3=FILTER(2),Field7=FILTER(true))');
        Observer.Verify();
    end;

    [Test]
    procedure LowFilterLast_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: a FlowFilter with a lower number than its FlowField, set last.
    var
        Row: Record "GFO Row";
        RecRef: RecordRef;
    begin
        Initialize();
        Row.SetRange("Has Lines", true);
        Row.SetRange("Early Filter", 2);
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Early Filter: 2, Has Lines: Yes');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Early Filter=FILTER(2),Has Lines=FILTER(true))');
        Observer.Verify();
    end;

    [Test]
    procedure LowFilterLast_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: a FlowFilter with a lower number than its FlowField, set last.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Has Lines", true);
        Row.SetRange("Early Filter", 2);
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Row within the filter.\\Filters: Early Filter: 2, Has Lines: Yes');
        Observer.Expect('FindLast', 'There is no GFO Row within the filter.\\Filters: Early Filter: 2, Has Lines: Yes');
        Observer.Expect('FindSet', 'There is no GFO Row within the filter.\\Filters: Early Filter: 2, Has Lines: Yes');
        Observer.Verify();
    end;

    [Test]
    procedure UnusedFilterFirst_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: a FlowFilter that the FlowField does not use, set first.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Spare Filter", 3);
        Row.SetRange(Total, 0);
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Spare Filter: 3, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure UnusedFilterFirst_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: a FlowFilter that the FlowField does not use, set first.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Spare Filter", 3);
        Row.SetRange(Total, 0);
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Spare Filter=FILTER(3),Total=FILTER(0))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field8=FILTER(3),Field5=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure UnusedFilterFirst_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: a FlowFilter that the FlowField does not use, set first.
    var
        Row: Record "GFO Row";
        RecRef: RecordRef;
    begin
        Initialize();
        Row.SetRange("Spare Filter", 3);
        Row.SetRange(Total, 0);
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Spare Filter: 3, Total: 0');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Spare Filter=FILTER(3),Total=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure UnusedFilterFirst_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: a FlowFilter that the FlowField does not use, set first.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Spare Filter", 3);
        Row.SetRange(Total, 0);
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Row within the filter.\\Filters: Spare Filter: 3, Total: 0');
        Observer.Expect('FindLast', 'There is no GFO Row within the filter.\\Filters: Spare Filter: 3, Total: 0');
        Observer.Expect('FindSet', 'There is no GFO Row within the filter.\\Filters: Spare Filter: 3, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure UnusedFilterLast_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: a FlowFilter that the FlowField does not use, set last.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Spare Filter", 3);
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Spare Filter: 3, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure UnusedFilterLast_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: a FlowFilter that the FlowField does not use, set last.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Spare Filter", 3);
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Spare Filter=FILTER(3),Total=FILTER(0))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field8=FILTER(3),Field5=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure UnusedFilterLast_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: a FlowFilter that the FlowField does not use, set last.
    var
        Row: Record "GFO Row";
        RecRef: RecordRef;
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Spare Filter", 3);
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Spare Filter: 3, Total: 0');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Spare Filter=FILTER(3),Total=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure UnusedFilterLast_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: a FlowFilter that the FlowField does not use, set last.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Spare Filter", 3);
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Row within the filter.\\Filters: Spare Filter: 3, Total: 0');
        Observer.Expect('FindLast', 'There is no GFO Row within the filter.\\Filters: Spare Filter: 3, Total: 0');
        Observer.Expect('FindSet', 'There is no GFO Row within the filter.\\Filters: Spare Filter: 3, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure FieldWithoutFlowFilter_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: a FlowFilter and a FlowField whose formula has no FlowFilter.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Day Filter", 1);
        Row.SetRange("No. of Lines", 0);
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Day Filter: 1, No. of Lines: 0');
        Observer.Verify();
    end;

    [Test]
    procedure FieldWithoutFlowFilter_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: a FlowFilter and a FlowField whose formula has no FlowFilter.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Day Filter", 1);
        Row.SetRange("No. of Lines", 0);
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Day Filter=FILTER(1),No. of Lines=FILTER(0))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field6=FILTER(1),Field12=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure FieldWithoutFlowFilter_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: a FlowFilter and a FlowField whose formula has no FlowFilter.
    var
        Row: Record "GFO Row";
        RecRef: RecordRef;
    begin
        Initialize();
        Row.SetRange("Day Filter", 1);
        Row.SetRange("No. of Lines", 0);
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Day Filter: 1, No. of Lines: 0');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Day Filter=FILTER(1),No. of Lines=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure FieldWithoutFlowFilter_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: a FlowFilter and a FlowField whose formula has no FlowFilter.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Day Filter", 1);
        Row.SetRange("No. of Lines", 0);
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, No. of Lines: 0');
        Observer.Expect('FindLast', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, No. of Lines: 0');
        Observer.Expect('FindSet', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, No. of Lines: 0');
        Observer.Verify();
    end;

    [Test]
    procedure LookupField_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: a lookup FlowField and its FlowFilter.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Line Name", 'X');
        Row.SetRange("Day Filter", 1);
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Day Filter: 1, Line Name: X');
        Observer.Verify();
    end;

    [Test]
    procedure LookupField_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: a lookup FlowField and its FlowFilter.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Line Name", 'X');
        Row.SetRange("Day Filter", 1);
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Day Filter=FILTER(1),Line Name=FILTER(X))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field6=FILTER(1),Field4=FILTER(X))');
        Observer.Verify();
    end;

    [Test]
    procedure LookupField_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: a lookup FlowField and its FlowFilter.
    var
        Row: Record "GFO Row";
        RecRef: RecordRef;
    begin
        Initialize();
        Row.SetRange("Line Name", 'X');
        Row.SetRange("Day Filter", 1);
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Day Filter: 1, Line Name: X');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Day Filter=FILTER(1),Line Name=FILTER(X))');
        Observer.Verify();
    end;

    [Test]
    procedure LookupField_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: a lookup FlowField and its FlowFilter.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Line Name", 'X');
        Row.SetRange("Day Filter", 1);
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Line Name: X');
        Observer.Expect('FindLast', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Line Name: X');
        Observer.Expect('FindSet', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Line Name: X');
        Observer.Verify();
    end;

    [Test]
    procedure TwoFiltersOneField_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: two FlowFilters around one FlowField.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Spare Filter", 3);
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Day Filter: 1, Spare Filter: 3, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure TwoFiltersOneField_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: two FlowFilters around one FlowField.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Spare Filter", 3);
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Day Filter=FILTER(1),Spare Filter=FILTER(3),Total=FILTER(0))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field6=FILTER(1),Field8=FILTER(3),Field5=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure TwoFiltersOneField_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: two FlowFilters around one FlowField.
    var
        Row: Record "GFO Row";
        RecRef: RecordRef;
    begin
        Initialize();
        Row.SetRange("Spare Filter", 3);
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Day Filter: 1, Spare Filter: 3, Total: 0');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Day Filter=FILTER(1),Spare Filter=FILTER(3),Total=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure TwoFiltersOneField_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: two FlowFilters around one FlowField.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Spare Filter", 3);
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Spare Filter: 3, Total: 0');
        Observer.Expect('FindLast', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Spare Filter: 3, Total: 0');
        Observer.Expect('FindSet', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Spare Filter: 3, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure OneFilterTwoFields_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: one FlowFilter and two FlowFields.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Has Lines", true);
        Row.SetRange("Day Filter", 1);
        Row.SetRange("Line Name", 'X');
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Day Filter: 1, Line Name: X, Has Lines: Yes');
        Observer.Verify();
    end;

    [Test]
    procedure OneFilterTwoFields_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: one FlowFilter and two FlowFields.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Has Lines", true);
        Row.SetRange("Day Filter", 1);
        Row.SetRange("Line Name", 'X');
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Day Filter=FILTER(1),Line Name=FILTER(X),Has Lines=FILTER(true))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field6=FILTER(1),Field4=FILTER(X),Field7=FILTER(true))');
        Observer.Verify();
    end;

    [Test]
    procedure OneFilterTwoFields_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: one FlowFilter and two FlowFields.
    var
        Row: Record "GFO Row";
        RecRef: RecordRef;
    begin
        Initialize();
        Row.SetRange("Has Lines", true);
        Row.SetRange("Day Filter", 1);
        Row.SetRange("Line Name", 'X');
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Day Filter: 1, Line Name: X, Has Lines: Yes');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Day Filter=FILTER(1),Line Name=FILTER(X),Has Lines=FILTER(true))');
        Observer.Verify();
    end;

    [Test]
    procedure OneFilterTwoFields_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: one FlowFilter and two FlowFields.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Has Lines", true);
        Row.SetRange("Day Filter", 1);
        Row.SetRange("Line Name", 'X');
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Line Name: X, Has Lines: Yes');
        Observer.Expect('FindLast', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Line Name: X, Has Lines: Yes');
        Observer.Expect('FindSet', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Line Name: X, Has Lines: Yes');
        Observer.Verify();
    end;

    [Test]
    procedure TwoFieldsReversed_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: two FlowFields, the higher number first.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Has Lines", true);
        Row.SetRange(Total, 0);
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Total: 0, Has Lines: Yes');
        Observer.Verify();
    end;

    [Test]
    procedure TwoFieldsReversed_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: two FlowFields, the higher number first.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Has Lines", true);
        Row.SetRange(Total, 0);
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Total=FILTER(0),Has Lines=FILTER(true))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field5=FILTER(0),Field7=FILTER(true))');
        Observer.Verify();
    end;

    [Test]
    procedure TwoFieldsReversed_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: two FlowFields, the higher number first.
    var
        Row: Record "GFO Row";
        RecRef: RecordRef;
    begin
        Initialize();
        Row.SetRange("Has Lines", true);
        Row.SetRange(Total, 0);
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Total: 0, Has Lines: Yes');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Total=FILTER(0),Has Lines=FILTER(true))');
        Observer.Verify();
    end;

    [Test]
    procedure TwoFieldsReversed_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: two FlowFields, the higher number first.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Has Lines", true);
        Row.SetRange(Total, 0);
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Row within the filter.\\Filters: Total: 0, Has Lines: Yes');
        Observer.Expect('FindLast', 'There is no GFO Row within the filter.\\Filters: Total: 0, Has Lines: Yes');
        Observer.Expect('FindSet', 'There is no GFO Row within the filter.\\Filters: Total: 0, Has Lines: Yes');
        Observer.Verify();
    end;

    [Test]
    procedure TwoFiltersReversed_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: two FlowFilters, the higher number first.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Spare Filter", 3);
        Row.SetRange("Early Filter", 2);
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Early Filter: 2, Spare Filter: 3');
        Observer.Verify();
    end;

    [Test]
    procedure TwoFiltersReversed_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: two FlowFilters, the higher number first.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Spare Filter", 3);
        Row.SetRange("Early Filter", 2);
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Early Filter=FILTER(2),Spare Filter=FILTER(3))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field3=FILTER(2),Field8=FILTER(3))');
        Observer.Verify();
    end;

    [Test]
    procedure TwoFiltersReversed_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: two FlowFilters, the higher number first.
    var
        Row: Record "GFO Row";
        RecRef: RecordRef;
    begin
        Initialize();
        Row.SetRange("Spare Filter", 3);
        Row.SetRange("Early Filter", 2);
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Early Filter: 2, Spare Filter: 3');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Early Filter=FILTER(2),Spare Filter=FILTER(3))');
        Observer.Verify();
    end;

    [Test]
    procedure TwoFiltersReversed_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: two FlowFilters, the higher number first.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Spare Filter", 3);
        Row.SetRange("Early Filter", 2);
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Row within the filter.\\Filters: Early Filter: 2, Spare Filter: 3');
        Observer.Expect('FindLast', 'There is no GFO Row within the filter.\\Filters: Early Filter: 2, Spare Filter: 3');
        Observer.Expect('FindSet', 'There is no GFO Row within the filter.\\Filters: Early Filter: 2, Spare Filter: 3');
        Observer.Verify();
    end;

    [Test]
    procedure LowStored_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: a FlowField, a FlowFilter and a stored field with a lower number.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Row.SetRange(Kind, 'K');
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Kind: K, Day Filter: 1, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure LowStored_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: a FlowField, a FlowFilter and a stored field with a lower number.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Row.SetRange(Kind, 'K');
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Kind=FILTER(K),Day Filter=FILTER(1),Total=FILTER(0))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field2=FILTER(K),Field6=FILTER(1),Field5=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure LowStored_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: a FlowField, a FlowFilter and a stored field with a lower number.
    var
        Row: Record "GFO Row";
        RecRef: RecordRef;
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Row.SetRange(Kind, 'K');
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Kind: K, Day Filter: 1, Total: 0');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Kind=FILTER(K),Day Filter=FILTER(1),Total=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure LowStored_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: a FlowField, a FlowFilter and a stored field with a lower number.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Row.SetRange(Kind, 'K');
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Row within the filter.\\Filters: Kind: K, Day Filter: 1, Total: 0');
        Observer.Expect('FindLast', 'There is no GFO Row within the filter.\\Filters: Kind: K, Day Filter: 1, Total: 0');
        Observer.Expect('FindSet', 'There is no GFO Row within the filter.\\Filters: Kind: K, Day Filter: 1, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure HighStored_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: a FlowField, a FlowFilter and a stored field with a higher number.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Row.SetRange("Late Code", 'L');
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Late Code: L, Day Filter: 1, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure HighStored_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: a FlowField, a FlowFilter and a stored field with a higher number.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Row.SetRange("Late Code", 'L');
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Late Code=FILTER(L),Day Filter=FILTER(1),Total=FILTER(0))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field9=FILTER(L),Field6=FILTER(1),Field5=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure HighStored_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: a FlowField, a FlowFilter and a stored field with a higher number.
    var
        Row: Record "GFO Row";
        RecRef: RecordRef;
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Row.SetRange("Late Code", 'L');
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Late Code: L, Day Filter: 1, Total: 0');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Late Code=FILTER(L),Day Filter=FILTER(1),Total=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure HighStored_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: a FlowField, a FlowFilter and a stored field with a higher number.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Row.SetRange("Late Code", 'L');
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Row within the filter.\\Filters: Late Code: L, Day Filter: 1, Total: 0');
        Observer.Expect('FindLast', 'There is no GFO Row within the filter.\\Filters: Late Code: L, Day Filter: 1, Total: 0');
        Observer.Expect('FindSet', 'There is no GFO Row within the filter.\\Filters: Late Code: L, Day Filter: 1, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure HighStoredAndField_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: a FlowField and a stored field with a higher number.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Late Code", 'L');
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Late Code: L, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure HighStoredAndField_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: a FlowField and a stored field with a higher number.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Late Code", 'L');
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Late Code=FILTER(L),Total=FILTER(0))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field9=FILTER(L),Field5=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure HighStoredAndField_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: a FlowField and a stored field with a higher number.
    var
        Row: Record "GFO Row";
        RecRef: RecordRef;
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Late Code", 'L');
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Late Code: L, Total: 0');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Late Code=FILTER(L),Total=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure HighStoredAndField_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: a FlowField and a stored field with a higher number.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Late Code", 'L');
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Row within the filter.\\Filters: Late Code: L, Total: 0');
        Observer.Expect('FindLast', 'There is no GFO Row within the filter.\\Filters: Late Code: L, Total: 0');
        Observer.Expect('FindSet', 'There is no GFO Row within the filter.\\Filters: Late Code: L, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure HighStoredAndFilter_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: a FlowFilter and a stored field with a higher number.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Day Filter", 1);
        Row.SetRange("Late Code", 'L');
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Late Code: L, Day Filter: 1');
        Observer.Verify();
    end;

    [Test]
    procedure HighStoredAndFilter_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: a FlowFilter and a stored field with a higher number.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Day Filter", 1);
        Row.SetRange("Late Code", 'L');
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Late Code=FILTER(L),Day Filter=FILTER(1))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field9=FILTER(L),Field6=FILTER(1))');
        Observer.Verify();
    end;

    [Test]
    procedure HighStoredAndFilter_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: a FlowFilter and a stored field with a higher number.
    var
        Row: Record "GFO Row";
        RecRef: RecordRef;
    begin
        Initialize();
        Row.SetRange("Day Filter", 1);
        Row.SetRange("Late Code", 'L');
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Late Code: L, Day Filter: 1');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Late Code=FILTER(L),Day Filter=FILTER(1))');
        Observer.Verify();
    end;

    [Test]
    procedure HighStoredAndFilter_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: a FlowFilter and a stored field with a higher number.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Day Filter", 1);
        Row.SetRange("Late Code", 'L');
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Row within the filter.\\Filters: Late Code: L, Day Filter: 1');
        Observer.Expect('FindLast', 'There is no GFO Row within the filter.\\Filters: Late Code: L, Day Filter: 1');
        Observer.Expect('FindSet', 'There is no GFO Row within the filter.\\Filters: Late Code: L, Day Filter: 1');
        Observer.Verify();
    end;

    [Test]
    procedure StoredBetween_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: two stored fields around a FlowFilter and a FlowField, and the key last.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange(Kind, 'K');
        Row.SetRange("Day Filter", 1);
        Row.SetRange("Has Lines", true);
        Row.SetRange("Late Code", 'L');
        Row.SetRange(Id, 1);
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Id: 1, Kind: K, Late Code: L, Day Filter: 1, Has Lines: Yes');
        Observer.Verify();
    end;

    [Test]
    procedure StoredBetween_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: two stored fields around a FlowFilter and a FlowField, and the key last.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange(Kind, 'K');
        Row.SetRange("Day Filter", 1);
        Row.SetRange("Has Lines", true);
        Row.SetRange("Late Code", 'L');
        Row.SetRange(Id, 1);
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(1),Kind=FILTER(K),Late Code=FILTER(L),Day Filter=FILTER(1),Has Lines=FILTER(true))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field1=FILTER(1),Field2=FILTER(K),Field9=FILTER(L),Field6=FILTER(1),Field7=FILTER(true))');
        Observer.Verify();
    end;

    [Test]
    procedure StoredBetween_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: two stored fields around a FlowFilter and a FlowField, and the key last.
    var
        Row: Record "GFO Row";
        RecRef: RecordRef;
    begin
        Initialize();
        Row.SetRange(Kind, 'K');
        Row.SetRange("Day Filter", 1);
        Row.SetRange("Has Lines", true);
        Row.SetRange("Late Code", 'L');
        Row.SetRange(Id, 1);
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Id: 1, Kind: K, Late Code: L, Day Filter: 1, Has Lines: Yes');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(1),Kind=FILTER(K),Late Code=FILTER(L),Day Filter=FILTER(1),Has Lines=FILTER(true))');
        Observer.Verify();
    end;

    [Test]
    procedure StoredBetween_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: two stored fields around a FlowFilter and a FlowField, and the key last.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange(Kind, 'K');
        Row.SetRange("Day Filter", 1);
        Row.SetRange("Has Lines", true);
        Row.SetRange("Late Code", 'L');
        Row.SetRange(Id, 1);
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Row within the filter.\\Filters: Id: 1, Kind: K, Late Code: L, Day Filter: 1, Has Lines: Yes');
        Observer.Expect('FindLast', 'There is no GFO Row within the filter.\\Filters: Id: 1, Kind: K, Late Code: L, Day Filter: 1, Has Lines: Yes');
        Observer.Expect('FindSet', 'There is no GFO Row within the filter.\\Filters: Id: 1, Kind: K, Late Code: L, Day Filter: 1, Has Lines: Yes');
        Observer.Verify();
    end;

    [Test]
    procedure AllOfThem_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: every class, from high to low.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("No. of Lines", 0);
        Row.SetRange("Late Code", 'L');
        Row.SetRange("Has Lines", true);
        Row.SetRange("Spare Filter", 3);
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Row.SetRange("Line Name", 'X');
        Row.SetRange("Early Filter", 2);
        Row.SetRange(Kind, 'K');
        Row.SetRange(Id, 1);
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Id: 1, Kind: K, Late Code: L, Early Filter: 2, Day Filter: 1, Spare Filter: 3, Line Name: X, Total: 0, Has Lines: Yes, No. of Lines: 0');
        Observer.Verify();
    end;

    [Test]
    procedure AllOfThem_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: every class, from high to low.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("No. of Lines", 0);
        Row.SetRange("Late Code", 'L');
        Row.SetRange("Has Lines", true);
        Row.SetRange("Spare Filter", 3);
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Row.SetRange("Line Name", 'X');
        Row.SetRange("Early Filter", 2);
        Row.SetRange(Kind, 'K');
        Row.SetRange(Id, 1);
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(1),Kind=FILTER(K),Late Code=FILTER(L),Early Filter=FILTER(2),Day Filter=FILTER(1),Spare Filter=FILTER(3),Line Name=FILTER(X),Total=FILTER(0),Has Lines=FILTER(true),No. of Lines=FILTER(0))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field1=FILTER(1),Field2=FILTER(K),Field9=FILTER(L),Field3=FILTER(2),Field6=FILTER(1),Field8=FILTER(3),Field4=FILTER(X),Field5=FILTER(0),Field7=FILTER(true),Field12=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure AllOfThem_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: every class, from high to low.
    var
        Row: Record "GFO Row";
        RecRef: RecordRef;
    begin
        Initialize();
        Row.SetRange("No. of Lines", 0);
        Row.SetRange("Late Code", 'L');
        Row.SetRange("Has Lines", true);
        Row.SetRange("Spare Filter", 3);
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Row.SetRange("Line Name", 'X');
        Row.SetRange("Early Filter", 2);
        Row.SetRange(Kind, 'K');
        Row.SetRange(Id, 1);
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Id: 1, Kind: K, Late Code: L, Early Filter: 2, Day Filter: 1, Spare Filter: 3, Line Name: X, Total: 0, Has Lines: Yes, No. of Lines: 0');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(1),Kind=FILTER(K),Late Code=FILTER(L),Early Filter=FILTER(2),Day Filter=FILTER(1),Spare Filter=FILTER(3),Line Name=FILTER(X),Total=FILTER(0),Has Lines=FILTER(true),No. of Lines=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure AllOfThem_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: every class, from high to low.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("No. of Lines", 0);
        Row.SetRange("Late Code", 'L');
        Row.SetRange("Has Lines", true);
        Row.SetRange("Spare Filter", 3);
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Row.SetRange("Line Name", 'X');
        Row.SetRange("Early Filter", 2);
        Row.SetRange(Kind, 'K');
        Row.SetRange(Id, 1);
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Row within the filter.\\Filters: Id: 1, Kind: K, Late Code: L, Early Filter: 2, Day Filter: 1, Spare Filter: 3, Line Name: X, Total: 0, Has Lines: Yes, No. of Lines: 0');
        Observer.Expect('FindLast', 'There is no GFO Row within the filter.\\Filters: Id: 1, Kind: K, Late Code: L, Early Filter: 2, Day Filter: 1, Spare Filter: 3, Line Name: X, Total: 0, Has Lines: Yes, No. of Lines: 0');
        Observer.Expect('FindSet', 'There is no GFO Row within the filter.\\Filters: Id: 1, Kind: K, Late Code: L, Early Filter: 2, Day Filter: 1, Spare Filter: 3, Line Name: X, Total: 0, Has Lines: Yes, No. of Lines: 0');
        Observer.Verify();
    end;

    [Test]
    procedure Expressions_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: filter expressions.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetFilter(Total, '<>%1', 5);
        Row.SetFilter("Day Filter", '1|3');
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Day Filter: 1|3, Total: <>5');
        Observer.Verify();
    end;

    [Test]
    procedure Expressions_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: filter expressions.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetFilter(Total, '<>%1', 5);
        Row.SetFilter("Day Filter", '1|3');
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Day Filter=FILTER(1|3),Total=FILTER(<>5))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field6=FILTER(1|3),Field5=FILTER(<>5))');
        Observer.Verify();
    end;

    [Test]
    procedure Expressions_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: filter expressions.
    var
        Row: Record "GFO Row";
        RecRef: RecordRef;
    begin
        Initialize();
        Row.SetFilter(Total, '<>%1', 5);
        Row.SetFilter("Day Filter", '1|3');
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Day Filter: 1|3, Total: <>5');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Day Filter=FILTER(1|3),Total=FILTER(<>5))');
        Observer.Verify();
    end;

    [Test]
    procedure Expressions_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: filter expressions.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetFilter(Total, '<>%1', 5);
        Row.SetFilter("Day Filter", '1|3');
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1|3, Total: <>5');
        Observer.Expect('FindLast', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1|3, Total: <>5');
        Observer.Expect('FindSet', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1|3, Total: <>5');
        Observer.Verify();
    end;

    [Test]
    procedure Ranges_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: ranges.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange(Total, 1, 5);
        Row.SetRange("Day Filter", 2, 4);
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Day Filter: 2..4, Total: 1..5');
        Observer.Verify();
    end;

    [Test]
    procedure Ranges_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: ranges.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange(Total, 1, 5);
        Row.SetRange("Day Filter", 2, 4);
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Day Filter=FILTER(2..4),Total=FILTER(1..5))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field6=FILTER(2..4),Field5=FILTER(1..5))');
        Observer.Verify();
    end;

    [Test]
    procedure Ranges_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: ranges.
    var
        Row: Record "GFO Row";
        RecRef: RecordRef;
    begin
        Initialize();
        Row.SetRange(Total, 1, 5);
        Row.SetRange("Day Filter", 2, 4);
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Day Filter: 2..4, Total: 1..5');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Day Filter=FILTER(2..4),Total=FILTER(1..5))');
        Observer.Verify();
    end;

    [Test]
    procedure Ranges_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: ranges.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange(Total, 1, 5);
        Row.SetRange("Day Filter", 2, 4);
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Row within the filter.\\Filters: Day Filter: 2..4, Total: 1..5');
        Observer.Expect('FindLast', 'There is no GFO Row within the filter.\\Filters: Day Filter: 2..4, Total: 1..5');
        Observer.Expect('FindSet', 'There is no GFO Row within the filter.\\Filters: Day Filter: 2..4, Total: 1..5');
        Observer.Verify();
    end;

    [Test]
    procedure Captions_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: a FlowField and a FlowFilter with a Caption.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Cap Sum", 0);
        Row.SetRange("Cap Filter", 4);
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Z Day: 4, A Sum: 0');
        Observer.Verify();
    end;

    [Test]
    procedure Captions_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: a FlowField and a FlowFilter with a Caption.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Cap Sum", 0);
        Row.SetRange("Cap Filter", 4);
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Z Day=FILTER(4),A Sum=FILTER(0))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field11=FILTER(4),Field10=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure Captions_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: a FlowField and a FlowFilter with a Caption.
    var
        Row: Record "GFO Row";
        RecRef: RecordRef;
    begin
        Initialize();
        Row.SetRange("Cap Sum", 0);
        Row.SetRange("Cap Filter", 4);
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Z Day: 4, A Sum: 0');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Z Day=FILTER(4),A Sum=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure Captions_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: a FlowField and a FlowFilter with a Caption.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Cap Sum", 0);
        Row.SetRange("Cap Filter", 4);
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Row within the filter.\\Filters: Z Day: 4, A Sum: 0');
        Observer.Expect('FindLast', 'There is no GFO Row within the filter.\\Filters: Z Day: 4, A Sum: 0');
        Observer.Expect('FindSet', 'There is no GFO Row within the filter.\\Filters: Z Day: 4, A Sum: 0');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdField_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: SystemId, a FlowField, a FlowFilter and a stored field.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange(SystemId, RowGuid());
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Row.SetRange("Late Code", 'L');
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Late Code: L, Day Filter: 1, Total: 0, System ID: {7E57C0DE-0000-4000-8000-00000000A0A0}');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdField_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: SystemId, a FlowField, a FlowFilter and a stored field.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange(SystemId, RowGuid());
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Row.SetRange("Late Code", 'L');
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Late Code=FILTER(L),Day Filter=FILTER(1),Total=FILTER(0),System ID=FILTER({7E57C0DE-0000-4000-8000-00000000A0A0}))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field9=FILTER(L),Field6=FILTER(1),Field5=FILTER(0),Field2000000000=FILTER({7E57C0DE-0000-4000-8000-00000000A0A0}))');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdField_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: SystemId, a FlowField, a FlowFilter and a stored field.
    var
        Row: Record "GFO Row";
        RecRef: RecordRef;
    begin
        Initialize();
        Row.SetRange(SystemId, RowGuid());
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Row.SetRange("Late Code", 'L');
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Late Code: L, Day Filter: 1, Total: 0, System ID: {7E57C0DE-0000-4000-8000-00000000A0A0}');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Late Code=FILTER(L),Day Filter=FILTER(1),Total=FILTER(0),System ID=FILTER({7E57C0DE-0000-4000-8000-00000000A0A0}))');
        Observer.Verify();
    end;

    [Test]
    procedure SystemIdField_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: SystemId, a FlowField, a FlowFilter and a stored field.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange(SystemId, RowGuid());
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Row.SetRange("Late Code", 'L');
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Row within the filter.\\Filters: Late Code: L, Day Filter: 1, Total: 0, System ID: {7E57C0DE-0000-4000-8000-00000000A0A0}');
        Observer.Expect('FindLast', 'There is no GFO Row within the filter.\\Filters: Late Code: L, Day Filter: 1, Total: 0, System ID: {7E57C0DE-0000-4000-8000-00000000A0A0}');
        Observer.Expect('FindSet', 'There is no GFO Row within the filter.\\Filters: Late Code: L, Day Filter: 1, Total: 0, System ID: {7E57C0DE-0000-4000-8000-00000000A0A0}');
        Observer.Verify();
    end;

    [Test]
    procedure ExtField_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: a FlowField of a table extension and a FlowFilter of the table.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Ext Total", 0);
        Row.SetRange("Day Filter", 1);
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Day Filter: 1, Ext Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure ExtField_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: a FlowField of a table extension and a FlowFilter of the table.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Ext Total", 0);
        Row.SetRange("Day Filter", 1);
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Day Filter=FILTER(1),Ext Total=FILTER(0))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field6=FILTER(1),Field87199=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure ExtField_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: a FlowField of a table extension and a FlowFilter of the table.
    var
        Row: Record "GFO Row";
        RecRef: RecordRef;
    begin
        Initialize();
        Row.SetRange("Ext Total", 0);
        Row.SetRange("Day Filter", 1);
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Day Filter: 1, Ext Total: 0');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Day Filter=FILTER(1),Ext Total=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure ExtField_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: a FlowField of a table extension and a FlowFilter of the table.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Ext Total", 0);
        Row.SetRange("Day Filter", 1);
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Ext Total: 0');
        Observer.Expect('FindLast', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Ext Total: 0');
        Observer.Expect('FindSet', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Ext Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure ExtFilter_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: a FlowField of the table and a FlowFilter of a table extension.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Ext Filter", 5);
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Ext Filter: 5, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure ExtFilter_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: a FlowField of the table and a FlowFilter of a table extension.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Ext Filter", 5);
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Ext Filter=FILTER(5),Total=FILTER(0))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field87198=FILTER(5),Field5=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure ExtFilter_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: a FlowField of the table and a FlowFilter of a table extension.
    var
        Row: Record "GFO Row";
        RecRef: RecordRef;
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Ext Filter", 5);
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Ext Filter: 5, Total: 0');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Ext Filter=FILTER(5),Total=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure ExtFilter_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: a FlowField of the table and a FlowFilter of a table extension.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Ext Filter", 5);
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Row within the filter.\\Filters: Ext Filter: 5, Total: 0');
        Observer.Expect('FindLast', 'There is no GFO Row within the filter.\\Filters: Ext Filter: 5, Total: 0');
        Observer.Expect('FindSet', 'There is no GFO Row within the filter.\\Filters: Ext Filter: 5, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure ExtBoth_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: a FlowField and a FlowFilter of a table extension, declared out of number order.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Ext Total", 0);
        Row.SetRange("Ext Filter", 5);
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Ext Filter: 5, Ext Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure ExtBoth_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: a FlowField and a FlowFilter of a table extension, declared out of number order.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Ext Total", 0);
        Row.SetRange("Ext Filter", 5);
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Ext Filter=FILTER(5),Ext Total=FILTER(0))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field87198=FILTER(5),Field87199=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure ExtBoth_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: a FlowField and a FlowFilter of a table extension, declared out of number order.
    var
        Row: Record "GFO Row";
        RecRef: RecordRef;
    begin
        Initialize();
        Row.SetRange("Ext Total", 0);
        Row.SetRange("Ext Filter", 5);
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Ext Filter: 5, Ext Total: 0');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Ext Filter=FILTER(5),Ext Total=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure ExtBoth_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: a FlowField and a FlowFilter of a table extension, declared out of number order.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Ext Total", 0);
        Row.SetRange("Ext Filter", 5);
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Row within the filter.\\Filters: Ext Filter: 5, Ext Total: 0');
        Observer.Expect('FindLast', 'There is no GFO Row within the filter.\\Filters: Ext Filter: 5, Ext Total: 0');
        Observer.Expect('FindSet', 'There is no GFO Row within the filter.\\Filters: Ext Filter: 5, Ext Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure ExtStored_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: a FlowField and a FlowFilter of the table and a stored field of a table extension.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Row.SetRange("Ext Code", 'E');
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Ext Code: E, Day Filter: 1, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure ExtStored_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: a FlowField and a FlowFilter of the table and a stored field of a table extension.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Row.SetRange("Ext Code", 'E');
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Ext Code=FILTER(E),Day Filter=FILTER(1),Total=FILTER(0))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field87200=FILTER(E),Field6=FILTER(1),Field5=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure ExtStored_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: a FlowField and a FlowFilter of the table and a stored field of a table extension.
    var
        Row: Record "GFO Row";
        RecRef: RecordRef;
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Row.SetRange("Ext Code", 'E');
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Ext Code: E, Day Filter: 1, Total: 0');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Ext Code=FILTER(E),Day Filter=FILTER(1),Total=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure ExtStored_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: a FlowField and a FlowFilter of the table and a stored field of a table extension.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Row.SetRange("Ext Code", 'E');
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Row within the filter.\\Filters: Ext Code: E, Day Filter: 1, Total: 0');
        Observer.Expect('FindLast', 'There is no GFO Row within the filter.\\Filters: Ext Code: E, Day Filter: 1, Total: 0');
        Observer.Expect('FindSet', 'There is no GFO Row within the filter.\\Filters: Ext Code: E, Day Filter: 1, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure ExtAll_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: every class, from the table and from a table extension.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Ext Total", 0);
        Row.SetRange(Total, 0);
        Row.SetRange("Ext Filter", 5);
        Row.SetRange("Day Filter", 1);
        Row.SetRange("Ext Code", 'E');
        Row.SetRange("Late Code", 'L');
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Late Code: L, Ext Code: E, Day Filter: 1, Ext Filter: 5, Total: 0, Ext Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure ExtAll_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: every class, from the table and from a table extension.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Ext Total", 0);
        Row.SetRange(Total, 0);
        Row.SetRange("Ext Filter", 5);
        Row.SetRange("Day Filter", 1);
        Row.SetRange("Ext Code", 'E');
        Row.SetRange("Late Code", 'L');
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Late Code=FILTER(L),Ext Code=FILTER(E),Day Filter=FILTER(1),Ext Filter=FILTER(5),Total=FILTER(0),Ext Total=FILTER(0))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field9=FILTER(L),Field87200=FILTER(E),Field6=FILTER(1),Field87198=FILTER(5),Field5=FILTER(0),Field87199=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure ExtAll_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: every class, from the table and from a table extension.
    var
        Row: Record "GFO Row";
        RecRef: RecordRef;
    begin
        Initialize();
        Row.SetRange("Ext Total", 0);
        Row.SetRange(Total, 0);
        Row.SetRange("Ext Filter", 5);
        Row.SetRange("Day Filter", 1);
        Row.SetRange("Ext Code", 'E');
        Row.SetRange("Late Code", 'L');
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Late Code: L, Ext Code: E, Day Filter: 1, Ext Filter: 5, Total: 0, Ext Total: 0');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Late Code=FILTER(L),Ext Code=FILTER(E),Day Filter=FILTER(1),Ext Filter=FILTER(5),Total=FILTER(0),Ext Total=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure ExtAll_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: every class, from the table and from a table extension.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Ext Total", 0);
        Row.SetRange(Total, 0);
        Row.SetRange("Ext Filter", 5);
        Row.SetRange("Day Filter", 1);
        Row.SetRange("Ext Code", 'E');
        Row.SetRange("Late Code", 'L');
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Row within the filter.\\Filters: Late Code: L, Ext Code: E, Day Filter: 1, Ext Filter: 5, Total: 0, Ext Total: 0');
        Observer.Expect('FindLast', 'There is no GFO Row within the filter.\\Filters: Late Code: L, Ext Code: E, Day Filter: 1, Ext Filter: 5, Total: 0, Ext Total: 0');
        Observer.Expect('FindSet', 'There is no GFO Row within the filter.\\Filters: Late Code: L, Ext Code: E, Day Filter: 1, Ext Filter: 5, Total: 0, Ext Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure SwappedStored_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: two stored fields declared out of number order.
    var
        Row: Record "GFO Swapped";
    begin
        Initialize();
        Row.SetRange("High Code", 'H');
        Row.SetRange("Low Code", 'W');
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Low Code: W, High Code: H');
        Observer.Verify();
    end;

    [Test]
    procedure SwappedStored_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: two stored fields declared out of number order.
    var
        Row: Record "GFO Swapped";
    begin
        Initialize();
        Row.SetRange("High Code", 'H');
        Row.SetRange("Low Code", 'W');
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Low Code=FILTER(W),High Code=FILTER(H))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field2=FILTER(W),Field9=FILTER(H))');
        Observer.Verify();
    end;

    [Test]
    procedure SwappedStored_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: two stored fields declared out of number order.
    var
        Row: Record "GFO Swapped";
        RecRef: RecordRef;
    begin
        Initialize();
        Row.SetRange("High Code", 'H');
        Row.SetRange("Low Code", 'W');
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Low Code: W, High Code: H');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Low Code=FILTER(W),High Code=FILTER(H))');
        Observer.Verify();
    end;

    [Test]
    procedure SwappedStored_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: two stored fields declared out of number order.
    var
        Row: Record "GFO Swapped";
    begin
        Initialize();
        Row.SetRange("High Code", 'H');
        Row.SetRange("Low Code", 'W');
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Swapped within the filter.\\Filters: Low Code: W, High Code: H');
        Observer.Expect('FindLast', 'There is no GFO Swapped within the filter.\\Filters: Low Code: W, High Code: H');
        Observer.Expect('FindSet', 'There is no GFO Swapped within the filter.\\Filters: Low Code: W, High Code: H');
        Observer.Verify();
    end;

    [Test]
    procedure SwappedPair_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: a FlowField declared before its FlowFilter, which has a lower number.
    var
        Row: Record "GFO Swapped";
    begin
        Initialize();
        Row.SetRange("Swap Total", 0);
        Row.SetRange("Swap Filter", 1);
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Swap Filter: 1, Swap Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure SwappedPair_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: a FlowField declared before its FlowFilter, which has a lower number.
    var
        Row: Record "GFO Swapped";
    begin
        Initialize();
        Row.SetRange("Swap Total", 0);
        Row.SetRange("Swap Filter", 1);
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Swap Filter=FILTER(1),Swap Total=FILTER(0))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field3=FILTER(1),Field8=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure SwappedPair_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: a FlowField declared before its FlowFilter, which has a lower number.
    var
        Row: Record "GFO Swapped";
        RecRef: RecordRef;
    begin
        Initialize();
        Row.SetRange("Swap Total", 0);
        Row.SetRange("Swap Filter", 1);
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Swap Filter: 1, Swap Total: 0');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Swap Filter=FILTER(1),Swap Total=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure SwappedPair_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: a FlowField declared before its FlowFilter, which has a lower number.
    var
        Row: Record "GFO Swapped";
    begin
        Initialize();
        Row.SetRange("Swap Total", 0);
        Row.SetRange("Swap Filter", 1);
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Swapped within the filter.\\Filters: Swap Filter: 1, Swap Total: 0');
        Observer.Expect('FindLast', 'There is no GFO Swapped within the filter.\\Filters: Swap Filter: 1, Swap Total: 0');
        Observer.Expect('FindSet', 'There is no GFO Swapped within the filter.\\Filters: Swap Filter: 1, Swap Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure SwappedTwoFields_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: two FlowFields declared out of number order.
    var
        Row: Record "GFO Swapped";
    begin
        Initialize();
        Row.SetRange("Swap Total", 0);
        Row.SetRange("Low Total", 0);
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Low Total: 0, Swap Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure SwappedTwoFields_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: two FlowFields declared out of number order.
    var
        Row: Record "GFO Swapped";
    begin
        Initialize();
        Row.SetRange("Swap Total", 0);
        Row.SetRange("Low Total", 0);
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Low Total=FILTER(0),Swap Total=FILTER(0))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field4=FILTER(0),Field8=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure SwappedTwoFields_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: two FlowFields declared out of number order.
    var
        Row: Record "GFO Swapped";
        RecRef: RecordRef;
    begin
        Initialize();
        Row.SetRange("Swap Total", 0);
        Row.SetRange("Low Total", 0);
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Low Total: 0, Swap Total: 0');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Low Total=FILTER(0),Swap Total=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure SwappedTwoFields_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: two FlowFields declared out of number order.
    var
        Row: Record "GFO Swapped";
    begin
        Initialize();
        Row.SetRange("Swap Total", 0);
        Row.SetRange("Low Total", 0);
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Swapped within the filter.\\Filters: Low Total: 0, Swap Total: 0');
        Observer.Expect('FindLast', 'There is no GFO Swapped within the filter.\\Filters: Low Total: 0, Swap Total: 0');
        Observer.Expect('FindSet', 'There is no GFO Swapped within the filter.\\Filters: Low Total: 0, Swap Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure SwappedTwoFilters_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: two FlowFilters declared out of number order.
    var
        Row: Record "GFO Swapped";
    begin
        Initialize();
        Row.SetRange("High Filter", 2);
        Row.SetRange("Swap Filter", 1);
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Swap Filter: 1, High Filter: 2');
        Observer.Verify();
    end;

    [Test]
    procedure SwappedTwoFilters_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: two FlowFilters declared out of number order.
    var
        Row: Record "GFO Swapped";
    begin
        Initialize();
        Row.SetRange("High Filter", 2);
        Row.SetRange("Swap Filter", 1);
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Swap Filter=FILTER(1),High Filter=FILTER(2))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field3=FILTER(1),Field10=FILTER(2))');
        Observer.Verify();
    end;

    [Test]
    procedure SwappedTwoFilters_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: two FlowFilters declared out of number order.
    var
        Row: Record "GFO Swapped";
        RecRef: RecordRef;
    begin
        Initialize();
        Row.SetRange("High Filter", 2);
        Row.SetRange("Swap Filter", 1);
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Swap Filter: 1, High Filter: 2');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Swap Filter=FILTER(1),High Filter=FILTER(2))');
        Observer.Verify();
    end;

    [Test]
    procedure SwappedTwoFilters_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: two FlowFilters declared out of number order.
    var
        Row: Record "GFO Swapped";
    begin
        Initialize();
        Row.SetRange("High Filter", 2);
        Row.SetRange("Swap Filter", 1);
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Swapped within the filter.\\Filters: Swap Filter: 1, High Filter: 2');
        Observer.Expect('FindLast', 'There is no GFO Swapped within the filter.\\Filters: Swap Filter: 1, High Filter: 2');
        Observer.Expect('FindSet', 'There is no GFO Swapped within the filter.\\Filters: Swap Filter: 1, High Filter: 2');
        Observer.Verify();
    end;

    [Test]
    procedure SwappedAll_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: every class, declared out of number order.
    var
        Row: Record "GFO Swapped";
    begin
        Initialize();
        Row.SetRange("Swap Total", 0);
        Row.SetRange("High Code", 'H');
        Row.SetRange("High Filter", 2);
        Row.SetRange("Low Code", 'W');
        Row.SetRange("Low Total", 0);
        Row.SetRange("Swap Filter", 1);
        Row.SetRange(Id, 1);
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Id: 1, Low Code: W, High Code: H, Swap Filter: 1, High Filter: 2, Low Total: 0, Swap Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure SwappedAll_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: every class, declared out of number order.
    var
        Row: Record "GFO Swapped";
    begin
        Initialize();
        Row.SetRange("Swap Total", 0);
        Row.SetRange("High Code", 'H');
        Row.SetRange("High Filter", 2);
        Row.SetRange("Low Code", 'W');
        Row.SetRange("Low Total", 0);
        Row.SetRange("Swap Filter", 1);
        Row.SetRange(Id, 1);
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(1),Low Code=FILTER(W),High Code=FILTER(H),Swap Filter=FILTER(1),High Filter=FILTER(2),Low Total=FILTER(0),Swap Total=FILTER(0))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field1=FILTER(1),Field2=FILTER(W),Field9=FILTER(H),Field3=FILTER(1),Field10=FILTER(2),Field4=FILTER(0),Field8=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure SwappedAll_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: every class, declared out of number order.
    var
        Row: Record "GFO Swapped";
        RecRef: RecordRef;
    begin
        Initialize();
        Row.SetRange("Swap Total", 0);
        Row.SetRange("High Code", 'H');
        Row.SetRange("High Filter", 2);
        Row.SetRange("Low Code", 'W');
        Row.SetRange("Low Total", 0);
        Row.SetRange("Swap Filter", 1);
        Row.SetRange(Id, 1);
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Id: 1, Low Code: W, High Code: H, Swap Filter: 1, High Filter: 2, Low Total: 0, Swap Total: 0');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(1),Low Code=FILTER(W),High Code=FILTER(H),Swap Filter=FILTER(1),High Filter=FILTER(2),Low Total=FILTER(0),Swap Total=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure SwappedAll_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: every class, declared out of number order.
    var
        Row: Record "GFO Swapped";
    begin
        Initialize();
        Row.SetRange("Swap Total", 0);
        Row.SetRange("High Code", 'H');
        Row.SetRange("High Filter", 2);
        Row.SetRange("Low Code", 'W');
        Row.SetRange("Low Total", 0);
        Row.SetRange("Swap Filter", 1);
        Row.SetRange(Id, 1);
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Swapped within the filter.\\Filters: Id: 1, Low Code: W, High Code: H, Swap Filter: 1, High Filter: 2, Low Total: 0, Swap Total: 0');
        Observer.Expect('FindLast', 'There is no GFO Swapped within the filter.\\Filters: Id: 1, Low Code: W, High Code: H, Swap Filter: 1, High Filter: 2, Low Total: 0, Swap Total: 0');
        Observer.Expect('FindSet', 'There is no GFO Swapped within the filter.\\Filters: Id: 1, Low Code: W, High Code: H, Swap Filter: 1, High Filter: 2, Low Total: 0, Swap Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: a temporary record.
    var
        Row: Record "GFO Row" temporary;
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Day Filter: 1, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: a temporary record.
    var
        Row: Record "GFO Row" temporary;
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Day Filter=FILTER(1),Total=FILTER(0))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field6=FILTER(1),Field5=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: a temporary record.
    var
        Row: Record "GFO Row" temporary;
        RecRef: RecordRef;
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Day Filter: 1, Total: 0');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Day Filter=FILTER(1),Total=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: a temporary record.
    var
        Row: Record "GFO Row" temporary;
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Total: 0');
        Observer.Expect('FindLast', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Total: 0');
        Observer.Expect('FindSet', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure MarkedOnly_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: the pair and MarkedOnly.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Row.MarkedOnly(true);
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Day Filter: 1, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure MarkedOnly_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: the pair and MarkedOnly.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Row.MarkedOnly(true);
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Day Filter=FILTER(1),Total=FILTER(0))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field6=FILTER(1),Field5=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure MarkedOnly_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: the pair and MarkedOnly.
    var
        Row: Record "GFO Row";
        RecRef: RecordRef;
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Row.MarkedOnly(true);
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Day Filter: 1, Total: 0');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Day Filter=FILTER(1),Total=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure MarkedOnly_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: the pair and MarkedOnly.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Row.MarkedOnly(true);
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Total: 0');
        Observer.Expect('FindLast', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Total: 0');
        Observer.Expect('FindSet', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure Group2_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: the pair in filter group 2, which stays the current group.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.FilterGroup(2);
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Day Filter: 1, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure Group2_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: the pair in filter group 2, which stays the current group.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.FilterGroup(2);
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Day Filter=FILTER(1),Total=FILTER(0))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field6=FILTER(1),Field5=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure Group2_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: the pair in filter group 2, which stays the current group.
    var
        Row: Record "GFO Row";
        RecRef: RecordRef;
    begin
        Initialize();
        Row.FilterGroup(2);
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Day Filter: 1, Total: 0');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Day Filter=FILTER(1),Total=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure Group2_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: the pair in filter group 2, which stays the current group.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.FilterGroup(2);
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Total: 0');
        Observer.Expect('FindLast', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Total: 0');
        Observer.Expect('FindSet', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure OtherOrderInKey_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: the pair on a descending record.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Row.Ascending(false);
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Day Filter: 1, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure OtherOrderInKey_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: the pair on a descending record.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Row.Ascending(false);
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) ORDER(Descending) WHERE(Day Filter=FILTER(1),Total=FILTER(0))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) ORDER(Descending) WHERE(Field6=FILTER(1),Field5=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure OtherOrderInKey_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: the pair on a descending record.
    var
        Row: Record "GFO Row";
        RecRef: RecordRef;
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Row.Ascending(false);
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Day Filter: 1, Total: 0');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) ORDER(Descending) WHERE(Day Filter=FILTER(1),Total=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure OtherOrderInKey_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: the pair on a descending record.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Row.Ascending(false);
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Total: 0');
        Observer.Expect('FindLast', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Total: 0');
        Observer.Expect('FindSet', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilters_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: filters that came with CopyFilters.
    var
        Other: Record "GFO Row";
        Row: Record "GFO Row";
    begin
        Initialize();
        Other.SetRange(Total, 0);
        Other.SetRange("Day Filter", 1);
        Row.CopyFilters(Other);
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Day Filter: 1, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilters_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: filters that came with CopyFilters.
    var
        Other: Record "GFO Row";
        Row: Record "GFO Row";
    begin
        Initialize();
        Other.SetRange(Total, 0);
        Other.SetRange("Day Filter", 1);
        Row.CopyFilters(Other);
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Day Filter=FILTER(1),Total=FILTER(0))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field6=FILTER(1),Field5=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilters_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: filters that came with CopyFilters.
    var
        Other: Record "GFO Row";
        Row: Record "GFO Row";
        RecRef: RecordRef;
    begin
        Initialize();
        Other.SetRange(Total, 0);
        Other.SetRange("Day Filter", 1);
        Row.CopyFilters(Other);
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Day Filter: 1, Total: 0');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Day Filter=FILTER(1),Total=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilters_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: filters that came with CopyFilters.
    var
        Other: Record "GFO Row";
        Row: Record "GFO Row";
    begin
        Initialize();
        Other.SetRange(Total, 0);
        Other.SetRange("Day Filter", 1);
        Row.CopyFilters(Other);
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Total: 0');
        Observer.Expect('FindLast', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Total: 0');
        Observer.Expect('FindSet', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: filters that came with Copy.
    var
        Other: Record "GFO Row";
        Row: Record "GFO Row";
    begin
        Initialize();
        Other.SetRange(Total, 0);
        Other.SetRange("Day Filter", 1);
        Row.Copy(Other);
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Day Filter: 1, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: filters that came with Copy.
    var
        Other: Record "GFO Row";
        Row: Record "GFO Row";
    begin
        Initialize();
        Other.SetRange(Total, 0);
        Other.SetRange("Day Filter", 1);
        Row.Copy(Other);
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Day Filter=FILTER(1),Total=FILTER(0))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field6=FILTER(1),Field5=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: filters that came with Copy.
    var
        Other: Record "GFO Row";
        Row: Record "GFO Row";
        RecRef: RecordRef;
    begin
        Initialize();
        Other.SetRange(Total, 0);
        Other.SetRange("Day Filter", 1);
        Row.Copy(Other);
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Day Filter: 1, Total: 0');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Day Filter=FILTER(1),Total=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: filters that came with Copy.
    var
        Other: Record "GFO Row";
        Row: Record "GFO Row";
    begin
        Initialize();
        Other.SetRange(Total, 0);
        Other.SetRange("Day Filter", 1);
        Row.Copy(Other);
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Total: 0');
        Observer.Expect('FindLast', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Total: 0');
        Observer.Expect('FindSet', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure Assigned_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: a plain assignment, which takes no filters.
    var
        Other: Record "GFO Row";
        Row: Record "GFO Row";
    begin
        Initialize();
        Other.SetRange(Total, 0);
        Other.SetRange("Day Filter", 1);
        Row := Other;
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', '');
        Observer.Verify();
    end;

    [Test]
    procedure Assigned_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: a plain assignment, which takes no filters.
    var
        Other: Record "GFO Row";
        Row: Record "GFO Row";
    begin
        Initialize();
        Other.SetRange(Total, 0);
        Other.SetRange("Day Filter", 1);
        Row := Other;
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id)');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1)');
        Observer.Verify();
    end;

    [Test]
    procedure Assigned_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: a plain assignment, which takes no filters.
    var
        Other: Record "GFO Row";
        Row: Record "GFO Row";
        RecRef: RecordRef;
    begin
        Initialize();
        Other.SetRange(Total, 0);
        Other.SetRange("Day Filter", 1);
        Row := Other;
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', '');
        Observer.Expect('view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: filters that came with SetView.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetView('WHERE(Total=FILTER(0),Day Filter=FILTER(1))');
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Day Filter: 1, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: filters that came with SetView.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetView('WHERE(Total=FILTER(0),Day Filter=FILTER(1))');
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Day Filter=FILTER(1),Total=FILTER(0))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field6=FILTER(1),Field5=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: filters that came with SetView.
    var
        Row: Record "GFO Row";
        RecRef: RecordRef;
    begin
        Initialize();
        Row.SetView('WHERE(Total=FILTER(0),Day Filter=FILTER(1))');
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Day Filter: 1, Total: 0');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Day Filter=FILTER(1),Total=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: filters that came with SetView.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetView('WHERE(Total=FILTER(0),Day Filter=FILTER(1))');
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Total: 0');
        Observer.Expect('FindLast', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Total: 0');
        Observer.Expect('FindSet', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure SetViewFieldNumbers_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: filters that came with SetView by field number.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetView('WHERE(Field5=FILTER(0),Field6=FILTER(1))');
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Day Filter: 1, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure SetViewFieldNumbers_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: filters that came with SetView by field number.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetView('WHERE(Field5=FILTER(0),Field6=FILTER(1))');
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Day Filter=FILTER(1),Total=FILTER(0))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field6=FILTER(1),Field5=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure SetViewFieldNumbers_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: filters that came with SetView by field number.
    var
        Row: Record "GFO Row";
        RecRef: RecordRef;
    begin
        Initialize();
        Row.SetView('WHERE(Field5=FILTER(0),Field6=FILTER(1))');
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Day Filter: 1, Total: 0');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Day Filter=FILTER(1),Total=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure SetViewFieldNumbers_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: filters that came with SetView by field number.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetView('WHERE(Field5=FILTER(0),Field6=FILTER(1))');
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Total: 0');
        Observer.Expect('FindLast', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Total: 0');
        Observer.Expect('FindSet', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure VarParameter_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: filters that another procedure set through a var parameter.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        SetPair(Row);
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Day Filter: 1, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure VarParameter_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: filters that another procedure set through a var parameter.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        SetPair(Row);
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Day Filter=FILTER(1),Total=FILTER(0))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field6=FILTER(1),Field5=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure VarParameter_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: filters that another procedure set through a var parameter.
    var
        Row: Record "GFO Row";
        RecRef: RecordRef;
    begin
        Initialize();
        SetPair(Row);
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Day Filter: 1, Total: 0');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Day Filter=FILTER(1),Total=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure VarParameter_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: filters that another procedure set through a var parameter.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        SetPair(Row);
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Total: 0');
        Observer.Expect('FindLast', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Total: 0');
        Observer.Expect('FindSet', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilter_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: a FlowFilter that came with CopyFilter from a stored field of another record.
    var
        Other: Record "GFO Row";
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Other.SetRange(Id, 3);
        Other.CopyFilter(Id, Row."Spare Filter");
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Spare Filter: 3, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilter_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: a FlowFilter that came with CopyFilter from a stored field of another record.
    var
        Other: Record "GFO Row";
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Other.SetRange(Id, 3);
        Other.CopyFilter(Id, Row."Spare Filter");
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Spare Filter=FILTER(3),Total=FILTER(0))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field8=FILTER(3),Field5=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilter_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: a FlowFilter that came with CopyFilter from a stored field of another record.
    var
        Other: Record "GFO Row";
        Row: Record "GFO Row";
        RecRef: RecordRef;
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Other.SetRange(Id, 3);
        Other.CopyFilter(Id, Row."Spare Filter");
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Spare Filter: 3, Total: 0');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Spare Filter=FILTER(3),Total=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilter_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: a FlowFilter that came with CopyFilter from a stored field of another record.
    var
        Other: Record "GFO Row";
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Other.SetRange(Id, 3);
        Other.CopyFilter(Id, Row."Spare Filter");
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Row within the filter.\\Filters: Spare Filter: 3, Total: 0');
        Observer.Expect('FindLast', 'There is no GFO Row within the filter.\\Filters: Spare Filter: 3, Total: 0');
        Observer.Expect('FindSet', 'There is no GFO Row within the filter.\\Filters: Spare Filter: 3, Total: 0');
        Observer.Verify();
    end;

    [Test]
    procedure LookupByCode_GetFilters()
    // CLAIM: GetFilters lists the filters in this order: a stored field, a FlowFilter, a FlowField and the key, in that order.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Late Code", 'L');
        Row.SetRange("Day Filter", 1);
        Row.SetRange("Has Lines", true);
        Row.SetRange(Id, 1);
        Observer.Observe('filters', Row.GetFilters());
        Observer.Expect('filters', 'Id: 1, Late Code: L, Day Filter: 1, Has Lines: Yes');
        Observer.Verify();
    end;

    [Test]
    procedure LookupByCode_GetView()
    // CLAIM: GetView, with names and with field numbers, lists the filters in this order: a stored field, a FlowFilter, a FlowField and the key, in that order.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Late Code", 'L');
        Row.SetRange("Day Filter", 1);
        Row.SetRange("Has Lines", true);
        Row.SetRange(Id, 1);
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('numbers', Row.GetView(false));
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(1),Late Code=FILTER(L),Day Filter=FILTER(1),Has Lines=FILTER(true))');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(Field1=FILTER(1),Field9=FILTER(L),Field6=FILTER(1),Field7=FILTER(true))');
        Observer.Verify();
    end;

    [Test]
    procedure LookupByCode_RecordRef()
    // CLAIM: GetFilters and GetView of a RecordRef on the record list the filters in this order: a stored field, a FlowFilter, a FlowField and the key, in that order.
    var
        Row: Record "GFO Row";
        RecRef: RecordRef;
    begin
        Initialize();
        Row.SetRange("Late Code", 'L');
        Row.SetRange("Day Filter", 1);
        Row.SetRange("Has Lines", true);
        Row.SetRange(Id, 1);
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Id: 1, Late Code: L, Day Filter: 1, Has Lines: Yes');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(1),Late Code=FILTER(L),Day Filter=FILTER(1),Has Lines=FILTER(true))');
        Observer.Verify();
    end;

    [Test]
    procedure LookupByCode_FindError()
    // CLAIM: the error of FindFirst, FindLast and FindSet on an empty table lists the filters in this order: a stored field, a FlowFilter, a FlowField and the key, in that order.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.SetRange("Late Code", 'L');
        Row.SetRange("Day Filter", 1);
        Row.SetRange("Has Lines", true);
        Row.SetRange(Id, 1);
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        asserterror Row.FindLast();
        Observer.Observe('FindLast', GetLastErrorText());
        asserterror Row.FindSet();
        Observer.Observe('FindSet', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Row within the filter.\\Filters: Id: 1, Late Code: L, Day Filter: 1, Has Lines: Yes');
        Observer.Expect('FindLast', 'There is no GFO Row within the filter.\\Filters: Id: 1, Late Code: L, Day Filter: 1, Has Lines: Yes');
        Observer.Expect('FindSet', 'There is no GFO Row within the filter.\\Filters: Id: 1, Late Code: L, Day Filter: 1, Has Lines: Yes');
        Observer.Verify();
    end;

    [Test]
    procedure OpenPage_FieldThenFilter()
    // CLAIM: Rec of a page that gets the record with its filters lists them in OnOpenPage: the FlowField, then its FlowFilter.
    var
        Row: Record "GFO Row";
        Rows: TestPage "GFO Rows";
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Rows.Trap();
        Page.Run(Page::"GFO Rows", Row);
        Observer.Observe('open', Log.Take());
        Rows.Close();
        Observer.Expect('open', 'Day Filter: 1, Total: 0 / VERSION(1) SORTING(Id) WHERE(Day Filter=FILTER(1),Total=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure OpenPage_HighStored()
    // CLAIM: Rec of a page that gets the record with its filters lists them in OnOpenPage: a FlowField, a FlowFilter and a stored field with a higher number.
    var
        Row: Record "GFO Row";
        Rows: TestPage "GFO Rows";
    begin
        Initialize();
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Row.SetRange("Late Code", 'L');
        Rows.Trap();
        Page.Run(Page::"GFO Rows", Row);
        Observer.Observe('open', Log.Take());
        Rows.Close();
        Observer.Expect('open', 'Late Code: L, Day Filter: 1, Total: 0 / VERSION(1) SORTING(Id) WHERE(Late Code=FILTER(L),Day Filter=FILTER(1),Total=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRef_HighStored()
    // CLAIM: filters that were set through FieldRefs of a RecordRef: a FlowField, a FlowFilter and a stored field with a higher number.
    var
        RecRef: RecordRef;
    begin
        Initialize();
        RecRef.Open(Database::"GFO Row");
        RecRef.Field(5).SetRange(0);
        RecRef.Field(6).SetRange(1);
        RecRef.Field(9).SetRange('L');
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('view', RecRef.GetView(true));
        Observer.Expect('filters', 'Late Code: L, Day Filter: 1, Total: 0');
        Observer.Expect('view', 'VERSION(1) SORTING(Id) WHERE(Late Code=FILTER(L),Day Filter=FILTER(1),Total=FILTER(0))');
        Observer.Verify();
    end;

    [Test]
    procedure TwoGroups_GetFilters()
    // CLAIM: GetFilters gives the filters of the current filter group only, each group in its own order.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.FilterGroup(2);
        Row.SetRange("Late Code", 'L');
        Row.SetRange(Kind, 'K');
        Row.FilterGroup(0);
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        Observer.Observe('group 0', Row.GetFilters());
        Row.FilterGroup(2);
        Observer.Observe('group 2', Row.GetFilters());
        Observer.Expect('group 0', 'Day Filter: 1, Total: 0');
        Observer.Expect('group 2', 'Kind: K, Late Code: L');
        Observer.Verify();
    end;

    [Test]
    procedure TwoGroups_FindError()
    // CLAIM: the error of FindFirst with filters in filter groups 0 and 2 lists them in this order: those of the pair in group 0 and those of two stored fields in group 2.
    var
        Row: Record "GFO Row";
    begin
        Initialize();
        Row.FilterGroup(2);
        Row.SetRange("Late Code", 'L');
        Row.SetRange(Kind, 'K');
        Row.FilterGroup(0);
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
        asserterror Row.FindFirst();
        Observer.Observe('FindFirst', GetLastErrorText());
        Observer.Expect('FindFirst', 'There is no GFO Row within the filter.\\Filters: Day Filter: 1, Total: 0, Kind: K, Late Code: L');
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        Line: Record "GFO Line";
        Row: Record "GFO Row";
        Swapped: Record "GFO Swapped";
    begin
        Clear(Observer);
        Log.Put('');
        Line.DeleteAll();
        Row.DeleteAll();
        Swapped.DeleteAll();
    end;

    local procedure SetPair(var Row: Record "GFO Row")
    begin
        Row.SetRange(Total, 0);
        Row.SetRange("Day Filter", 1);
    end;

    local procedure RowGuid() Result: Guid
    begin
        Evaluate(Result, '{7E57C0DE-0000-4000-8000-00000000A0A0}');
    end;
}
