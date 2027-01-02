// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-passing-parameters
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); ALT ChangeCompany Lib (codeunit 69972, TestRecordChangeCompanyRows.al, a second company);
//   own objects 78720..78728 (BVV Row, BVV Line, BVV Rows, BVV Rows Report, BVV Log, BVV Callee, BVV Publisher, BVV Subscriber,
//   BVV By Value View Tests), 69622 (BVV Company Probe), 69623 (BVV Company Tests)
// local object: the view (filters, filter groups, key, order, marks) of a record of an own table handed by value is what is under test.
// Probe (al-runner issue 8185): what a procedure sees of the caller's view when it gets a record of a stored table by value
//   (a Record parameter without var). Cells:
//   - a filter in filter group 0 (GetFilters, Count, FindFirst, GetView, CurrentKey, Ascending, FilterGroup in the callee), with a
//     codeunit procedure and with a local procedure of the test codeunit (the reporter's shape), and no filter as the control;
//   - a filter in filter group 1, 2, 4 and -1; the caller standing in filter group 2 (with its filter there, and with a filter in
//     group 0); the filters of every group as the callee reads them;
//   - Ascending(false) with and without a filter;
//   - a marked row with MarkedOnly off and on;
//   - SetLoadFields (AreFieldsLoaded after FindFirst in the callee); ChangeCompany to the current company; CurrentCompany() of the copy
//     for a caller that did ChangeCompany to a second company (codeunit 69623, at the end of this file);
//   - a declared secondary key (with and without a filter) and an ad hoc key (fields no key starts with);
//   - CalcFields of a FlowField with its FlowFilter in group 0 and in group 2;
//   - the copy handed on to Other.Copy, Other.CopyFilters, RecordRef.GetTable, Page.Run, Page.SetTableView and Report.SetTableView;
//   - a by-value parameter of an integration event (what the subscriber sees);
//   - a temporary record handed by value to a parameter that is not declared temporary;
//   - in every cell, the caller's filters after the call.
//   Added for al-runner issue 8248: a filter on a FlowField (with its FlowFilter) handed to a codeunit procedure and to a
//   local procedure; two filters in filter group -1 (the reporter's shape); a table procedure that gets its own Rec by value
//   (Rec.CountSameStatus(Rec), the shape of "Item Attribute Value".CheckValueUniqueness) after Get, with a FlowField filter
//   in the caller; whether a filter in filter group 1 is seen by another, fresh record variable of the same table.
// Already pinned elsewhere, not repeated: the primary key of the copy (record/keys-sorting/PwFlowFieldKeyRule.al).
// Facts (measured on 29.0; 27.5 and 28.5 by the final observe run and the corpus CI):
//   - a Record parameter without var starts with no filters in groups -1, 0, 2 and 4, whatever group the caller stands in
//     (GetFilters empty, Count of the whole table, FilterGroup 0); this holds for a plain filter, a filter on a FlowField with its
//     FlowFilter, two filters in filter group -1, a FlowFilter in group 0 or 2 (CalcFields in the callee sums every day);
//   - the copy has the primary key, ascending, GetView 'VERSION(1) SORTING(Id)', no marks (MarkedOnly No, 0 marked), all fields
//     loaded after SetLoadFields in the caller, and the session company (CurrentCompany() of the copy; for a caller that did
//     ChangeCompany to a second company too, see codeunit 69623: the copy answers the session company, not the caller's); a temporary record given to a parameter not declared
//     temporary arrives as a non-temporary record of the table;
//   - Copy, CopyFilters, RecordRef.GetTable, Page.Run, Page.SetTableView, Report.SetTableView in the callee and a by-value event
//     subscriber parameter see no filter either;
//   - a table procedure called as Rec.Proc(Rec): its own Rec keeps the caller's filters, the by-value parameter has none;
//   - a filter set in filter group 1 is seen by every record variable of the table in the session (a fresh variable, the callee's
//     copy), until one of them clears it (ByValue_Group1Filter_OtherInstance); Seed clears it for that reason;
//   - the caller's own filters, filter group, key, order and marks are unchanged after every call.
// BC versions: 27.5, 28.5, 29.0

table 78720 "BVV Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[20]) { }
        field(3; Status; Option) { OptionMembers = Open,Posted; }
        field(4; Amount; Decimal) { }
        field(5; Total; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("BVV Line".Amt where(RowId = field(Id), Day = field("Day Filter")));
        }
        field(6; "Day Filter"; Integer) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(ByName; Name) { }
    }

    procedure CountSameStatus(Copy: Record "BVV Row"): Text
    var
        Result: Text;
    begin
        Result := 'self f={' + Rec.GetFilters() + '} copy f={' + Copy.GetFilters() + '}';
        Copy.SetFilter(Id, '<>%1', Copy.Id);
        Copy.SetRange(Status, Copy.Status);
        exit(Result + ' same n=' + Format(Copy.Count()));
    end;

    procedure CompanyOfCopyRecord(Copy: Record "BVV Row"): Text
    begin
        exit('rec=' + Copy.CurrentCompany());
    end;

    procedure CompanyOfCopyRef(Copy: Record "BVV Row"): Text
    var
        RecRef: RecordRef;
    begin
        RecRef.GetTable(Copy);
        exit('ref=' + RecRef.CurrentCompany());
    end;
}

table 78721 "BVV Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; RowId; Integer) { }
        field(3; Day; Integer) { }
        field(4; Amt; Decimal) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

page 78722 "BVV Rows"
{
    PageType = List;
    SourceTable = "BVV Row";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
            }
        }
    }
}

report 78723 "BVV Rows Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "BVV Row")
        {
            trigger OnPreDataItem()
            var
                Log: Codeunit "BVV Log";
            begin
                Log.Add('report f={' + Row.GetFilters() + '} n=' + Format(Row.Count()));
            end;

            trigger OnAfterGetRecord()
            var
                Log: Codeunit "BVV Log";
            begin
                Log.Add('row ' + Format(Row.Id));
            end;
        }
    }
}

codeunit 78724 "BVV Log"
{
    SingleInstance = true;

    var
        Log: Text;

    procedure Add(Value: Text)
    begin
        Log += Value + ';';
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Log;
        Log := '';
        exit(Result);
    end;
}

codeunit 78725 "BVV Callee"
{
    procedure Describe(R: Record "BVV Row"): Text
    var
        First: Text;
        Result: Text;
    begin
        Result := 'f={' + R.GetFilters() + '} n=' + Format(R.Count()) + ' key=' + R.CurrentKey() + ' asc=' + Format(R.Ascending())
            + ' grp=' + Format(R.FilterGroup());
        if R.FindFirst() then
            First := Format(R.Id)
        else
            First := 'none';
        exit(Result + ' first=' + First);
    end;

    procedure View(R: Record "BVV Row"): Text
    begin
        exit(R.GetView());
    end;

    procedure Groups(R: Record "BVV Row"): Text
    var
        Result: Text;
        Group: Integer;
    begin
        foreach Group in GroupList() do begin
            R.FilterGroup(Group);
            Result += Format(Group) + '={' + R.GetFilters() + '} ';
        end;
        R.FilterGroup(0);
        exit(Result + 'n=' + Format(R.Count()));
    end;

    local procedure GroupList(): List of [Integer]
    var
        L: List of [Integer];
    begin
        L.Add(-1);
        L.Add(0);
        L.Add(1);
        L.Add(2);
        L.Add(4);
        exit(L);
    end;

    procedure Marks(R: Record "BVV Row"): Text
    var
        Result: Text;
    begin
        Result := 'mo=' + Format(R.MarkedOnly()) + ' n=' + Format(R.Count());
        R.MarkedOnly(true);
        exit(Result + ' marked n=' + Format(R.Count()));
    end;

    procedure LoadFields(R: Record "BVV Row"): Text
    begin
        if not R.FindFirst() then
            exit('none');
        exit('first=' + Format(R.Id) + ' amount loaded=' + Format(R.AreFieldsLoaded(R.Amount)) + ' name loaded=' + Format(R.AreFieldsLoaded(R.Name)));
    end;

    procedure Company(R: Record "BVV Row"): Text
    begin
        exit('company=' + R.CurrentCompany() + ' f={' + R.GetFilters() + '} n=' + Format(R.Count()));
    end;

    procedure Total(R: Record "BVV Row"): Text
    begin
        R.CalcFields(Total);
        exit('id=' + Format(R.Id) + ' total=' + Format(R.Total) + ' f={' + R.GetFilters() + '}');
    end;

    procedure Temp(R: Record "BVV Row"): Text
    begin
        exit('temp=' + Format(R.IsTemporary()) + ' f={' + R.GetFilters() + '} n=' + Format(R.Count()));
    end;

    procedure CopyTo(R: Record "BVV Row"): Text
    var
        Other: Record "BVV Row";
    begin
        Other.Copy(R);
        exit('f={' + Other.GetFilters() + '} n=' + Format(Other.Count()));
    end;

    procedure CopyFiltersTo(R: Record "BVV Row"): Text
    var
        Other: Record "BVV Row";
    begin
        Other.CopyFilters(R);
        exit('f={' + Other.GetFilters() + '} n=' + Format(Other.Count()));
    end;

    procedure RecRefOf(R: Record "BVV Row"): Text
    var
        RecRef: RecordRef;
    begin
        RecRef.GetTable(R);
        exit('f={' + RecRef.GetFilters() + '} n=' + Format(RecRef.Count()));
    end;

    procedure RunPage(R: Record "BVV Row")
    begin
        Page.Run(Page::"BVV Rows", R);
    end;

    procedure RunPageSetTableView(R: Record "BVV Row")
    var
        RowsPage: Page "BVV Rows";
    begin
        RowsPage.SetTableView(R);
        RowsPage.Run();
    end;

    procedure RunReport(R: Record "BVV Row")
    var
        Rep: Report "BVV Rows Report";
    begin
        Rep.SetTableView(R);
        Rep.UseRequestPage(false);
        Rep.Run();
    end;
}

codeunit 78726 "BVV Publisher"
{
    procedure Raise(var R: Record "BVV Row")
    begin
        OnThing(R);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnThing(R: Record "BVV Row")
    begin
    end;
}

codeunit 78727 "BVV Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVV Publisher", 'OnThing', '', false, false)]
    local procedure HandleThing(R: Record "BVV Row")
    var
        Log: Codeunit "BVV Log";
    begin
        Log.Add('sub f={' + R.GetFilters() + '} n=' + Format(R.Count()));
    end;
}

codeunit 78728 "BVV By Value View Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Callee: Codeunit "BVV Callee";
        Log: Codeunit "BVV Log";

    // Rows 1 (A, Open), 2 (B, Posted), 3 (C, Open); lines of row 1: day 1 amount 5, day 2 amount 7.
    local procedure Seed()
    var
        Row: Record "BVV Row";
        Line: Record "BVV Line";
    begin
        // A filter in filter group 1 that an earlier test left is seen by this variable too (measured:
        // ByValue_Group1Filter_OtherInstance), and DeleteAll would keep the rows it hides. So clear it first.
        Row.FilterGroup(1);
        Row.SetRange(Status);
        Row.FilterGroup(0);
        Row.DeleteAll();
        Line.DeleteAll();
        AddRow(1, 'C-NAME', Row.Status::Open, 30);
        AddRow(2, 'B-NAME', Row.Status::Posted, 20);
        AddRow(3, 'A-NAME', Row.Status::Open, 10);
        Line.Id := 1;
        Line.RowId := 1;
        Line.Day := 1;
        Line.Amt := 5;
        Line.Insert();
        Line.Id := 2;
        Line.RowId := 1;
        Line.Day := 2;
        Line.Amt := 7;
        Line.Insert();
        Log.Take();
    end;

    local procedure AddRow(Id: Integer; Name: Text[20]; Status: Option; Amount: Decimal)
    var
        Row: Record "BVV Row";
    begin
        Row.Id := Id;
        Row.Name := Name;
        Row.Status := Status;
        Row.Amount := Amount;
        Row.Insert();
    end;

    local procedure DescribeLocal(R: Record "BVV Row"): Text
    var
        First: Text;
    begin
        if R.FindFirst() then
            First := Format(R.Id)
        else
            First := 'none';
        exit('f={' + R.GetFilters() + '} n=' + Format(R.Count()) + ' first=' + First);
    end;

    local procedure ObserveCaller(var Observer: Codeunit "Probe Observer"; var Row: Record "BVV Row")
    begin
        Observer.Observe('caller after', 'f={' + Row.GetFilters() + '} n=' + Format(Row.Count()) + ' grp=' + Format(Row.FilterGroup()));
    end;

    local procedure SetGroupFilter(var Row: Record "BVV Row"; Group: Integer)
    begin
        Row.FilterGroup(Group);
        Row.SetRange(Status, Row.Status::Posted);
        Row.FilterGroup(0);
    end;

    [Test]
    procedure ByValue_NoFilter_Control()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
    begin
        Seed();
        Observer.Observe('callee', Callee.Describe(Row));
        ObserveCaller(Observer, Row);
        Observer.Expect('callee', 'f={} n=3 key=Id asc=Yes grp=0 first=1');
        Observer.Expect('caller after', 'f={} n=3 grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_Group0Filter_Codeunit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
    begin
        Seed();
        Row.SetRange(Status, Row.Status::Posted);
        Observer.Observe('callee', Callee.Describe(Row));
        Observer.Observe('callee view', Callee.View(Row));
        Observer.Observe('callee groups', Callee.Groups(Row));
        ObserveCaller(Observer, Row);
        Observer.Expect('callee', 'f={} n=3 key=Id asc=Yes grp=0 first=1');
        Observer.Expect('callee view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('callee groups', '-1={} 0={} 1={} 2={} 4={} n=3');
        Observer.Expect('caller after', 'f={Status: Posted} n=1 grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_Group0Filter_LocalProcedure()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
    begin
        Seed();
        Row.SetRange(Status, Row.Status::Posted);
        Observer.Observe('callee', DescribeLocal(Row));
        ObserveCaller(Observer, Row);
        Observer.Expect('callee', 'f={} n=3 first=1');
        Observer.Expect('caller after', 'f={Status: Posted} n=1 grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_Group0Filter_AfterFind()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
    begin
        Seed();
        Row.SetRange(Status, Row.Status::Open);
        Row.FindLast();
        Observer.Observe('caller row', Format(Row.Id));
        Observer.Observe('callee', Callee.Describe(Row));
        ObserveCaller(Observer, Row);
        Observer.Expect('caller row', '3');
        Observer.Expect('callee', 'f={} n=3 key=Id asc=Yes grp=0 first=1');
        Observer.Expect('caller after', 'f={Status: Open} n=2 grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_Group1Filter()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
    begin
        Seed();
        SetGroupFilter(Row, 1);
        Observer.Observe('callee', Callee.Describe(Row));
        Observer.Observe('callee groups', Callee.Groups(Row));
        ObserveCaller(Observer, Row);
        Row.FilterGroup(1);
        Row.SetRange(Status);
        Row.FilterGroup(0);
        Observer.Expect('callee', 'f={} n=1 key=Id asc=Yes grp=0 first=2');
        Observer.Expect('callee groups', '-1={} 0={} 1={Status: Posted} 2={} 4={} n=1');
        Observer.Expect('caller after', 'f={} n=1 grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_Group1Filter_OtherInstance()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
        Other: Record "BVV Row";
    begin
        Seed();
        SetGroupFilter(Row, 1);
        Other.FilterGroup(1);
        Observer.Observe('other group 1', 'f={' + Other.GetFilters() + '}');
        Other.FilterGroup(0);
        Observer.Observe('other', 'f={' + Other.GetFilters() + '} n=' + Format(Other.Count()));
        Observer.Observe('callee', Callee.Describe(Row));
        ObserveCaller(Observer, Row);
        Row.FilterGroup(1);
        Row.SetRange(Status);
        Row.FilterGroup(0);
        Observer.Observe('other after clear', 'n=' + Format(Other.Count()));
        Observer.Expect('other group 1', 'f={Status: Posted}');
        Observer.Expect('other', 'f={} n=1');
        Observer.Expect('callee', 'f={} n=1 key=Id asc=Yes grp=0 first=2');
        Observer.Expect('caller after', 'f={} n=1 grp=0');
        Observer.Expect('other after clear', 'n=3');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_Group2Filter()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
    begin
        Seed();
        SetGroupFilter(Row, 2);
        Observer.Observe('callee', Callee.Describe(Row));
        Observer.Observe('callee groups', Callee.Groups(Row));
        ObserveCaller(Observer, Row);
        Observer.Expect('callee', 'f={} n=3 key=Id asc=Yes grp=0 first=1');
        Observer.Expect('callee groups', '-1={} 0={} 1={} 2={} 4={} n=3');
        Observer.Expect('caller after', 'f={} n=1 grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_Group4Filter()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
    begin
        Seed();
        SetGroupFilter(Row, 4);
        Observer.Observe('callee', Callee.Describe(Row));
        Observer.Observe('callee groups', Callee.Groups(Row));
        ObserveCaller(Observer, Row);
        Observer.Expect('callee', 'f={} n=3 key=Id asc=Yes grp=0 first=1');
        Observer.Expect('callee groups', '-1={} 0={} 1={} 2={} 4={} n=3');
        Observer.Expect('caller after', 'f={} n=1 grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_GroupMinus1Filter()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
    begin
        Seed();
        SetGroupFilter(Row, -1);
        Observer.Observe('callee', Callee.Describe(Row));
        Observer.Observe('callee groups', Callee.Groups(Row));
        ObserveCaller(Observer, Row);
        Observer.Expect('callee', 'f={} n=3 key=Id asc=Yes grp=0 first=1');
        Observer.Expect('callee groups', '-1={} 0={} 1={} 2={} 4={} n=3');
        Observer.Expect('caller after', 'f={} n=1 grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_GroupMinus1_TwoFields()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
    begin
        Seed();
        Row.FilterGroup(-1);
        Row.SetFilter(Id, '2');
        Row.SetFilter(Name, 'NOTHING');
        Row.FilterGroup(0);
        Observer.Observe('callee', Callee.Describe(Row));
        Observer.Observe('callee local', DescribeLocal(Row));
        Observer.Observe('callee groups', Callee.Groups(Row));
        ObserveCaller(Observer, Row);
        Observer.Expect('callee', 'f={} n=3 key=Id asc=Yes grp=0 first=1');
        Observer.Expect('callee local', 'f={} n=3 first=1');
        Observer.Expect('callee groups', '-1={} 0={} 1={} 2={} 4={} n=3');
        Observer.Expect('caller after', 'f={} n=1 grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_FlowFieldFilter_Codeunit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
    begin
        Seed();
        Row.SetRange("Day Filter", 1);
        Row.SetRange(Total, 0);
        Observer.Observe('callee', Callee.Describe(Row));
        Observer.Observe('callee view', Callee.View(Row));
        ObserveCaller(Observer, Row);
        Observer.Expect('callee', 'f={} n=3 key=Id asc=Yes grp=0 first=1');
        Observer.Expect('callee view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'f={Day Filter: 1, Total: 0} n=2 grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_FlowFieldFilter_LocalProcedure()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
    begin
        Seed();
        Row.SetRange("Day Filter", 1);
        Row.SetRange(Total, 0);
        Observer.Observe('callee', DescribeLocal(Row));
        ObserveCaller(Observer, Row);
        Observer.Expect('callee', 'f={} n=3 first=1');
        Observer.Expect('caller after', 'f={Day Filter: 1, Total: 0} n=2 grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_TableProcedure_OwnRecByValue()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
    begin
        Seed();
        Row.SetRange("Day Filter", 1);
        Row.SetRange(Total, 0);
        Row.Get(3);
        Observer.Observe('same status', Row.CountSameStatus(Row));
        ObserveCaller(Observer, Row);
        Observer.Expect('same status', 'self f={Day Filter: 1, Total: 0} copy f={} same n=1');
        Observer.Expect('caller after', 'f={Day Filter: 1, Total: 0} n=2 grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_CallerInGroup2_FilterInGroup2()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
    begin
        Seed();
        Row.FilterGroup(2);
        Row.SetRange(Status, Row.Status::Posted);
        Observer.Observe('callee', Callee.Describe(Row));
        Observer.Observe('callee groups', Callee.Groups(Row));
        ObserveCaller(Observer, Row);
        Row.FilterGroup(0);
        Observer.Expect('callee', 'f={} n=3 key=Id asc=Yes grp=0 first=1');
        Observer.Expect('callee groups', '-1={} 0={} 1={} 2={} 4={} n=3');
        Observer.Expect('caller after', 'f={Status: Posted} n=1 grp=2');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_CallerInGroup2_FilterInGroup0()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
    begin
        Seed();
        Row.SetRange(Status, Row.Status::Posted);
        Row.FilterGroup(2);
        Observer.Observe('callee', Callee.Describe(Row));
        Observer.Observe('callee groups', Callee.Groups(Row));
        ObserveCaller(Observer, Row);
        Row.FilterGroup(0);
        Observer.Expect('callee', 'f={} n=3 key=Id asc=Yes grp=0 first=1');
        Observer.Expect('callee groups', '-1={} 0={} 1={} 2={} 4={} n=3');
        Observer.Expect('caller after', 'f={} n=1 grp=2');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_Descending_NoFilter()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
    begin
        Seed();
        Row.Ascending(false);
        Observer.Observe('callee', Callee.Describe(Row));
        Observer.Observe('caller asc', Format(Row.Ascending()));
        ObserveCaller(Observer, Row);
        Observer.Expect('callee', 'f={} n=3 key=Id asc=Yes grp=0 first=1');
        Observer.Expect('caller asc', 'No');
        Observer.Expect('caller after', 'f={} n=3 grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_Descending_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
    begin
        Seed();
        Row.Ascending(false);
        Row.SetRange(Status, Row.Status::Open);
        Observer.Observe('callee', Callee.Describe(Row));
        Observer.Observe('callee view', Callee.View(Row));
        ObserveCaller(Observer, Row);
        Observer.Expect('callee', 'f={} n=3 key=Id asc=Yes grp=0 first=1');
        Observer.Expect('callee view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'f={Status: Open} n=2 grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_Marks_MarkedOnlyOff()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
    begin
        Seed();
        Row.Get(2);
        Row.Mark(true);
        Observer.Observe('callee marks', Callee.Marks(Row));
        Observer.Observe('callee', Callee.Describe(Row));
        Row.MarkedOnly(true);
        Observer.Observe('caller marked n', Format(Row.Count()));
        Observer.Expect('callee marks', 'mo=No n=3 marked n=0');
        Observer.Expect('callee', 'f={} n=3 key=Id asc=Yes grp=0 first=1');
        Observer.Expect('caller marked n', '1');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_Marks_MarkedOnlyOn()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
    begin
        Seed();
        Row.Get(2);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Observer.Observe('callee marks', Callee.Marks(Row));
        Observer.Observe('callee', Callee.Describe(Row));
        Observer.Observe('caller marked n', Format(Row.Count()));
        Observer.Expect('callee marks', 'mo=No n=3 marked n=0');
        Observer.Expect('callee', 'f={} n=3 key=Id asc=Yes grp=0 first=1');
        Observer.Expect('caller marked n', '1');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_SetLoadFields()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
    begin
        Seed();
        Row.SetLoadFields(Name);
        Row.SetRange(Status, Row.Status::Posted);
        Observer.Observe('callee load', Callee.LoadFields(Row));
        Observer.Observe('callee', Callee.Describe(Row));
        ObserveCaller(Observer, Row);
        Observer.Expect('callee load', 'first=1 amount loaded=Yes name loaded=Yes');
        Observer.Expect('callee', 'f={} n=3 key=Id asc=Yes grp=0 first=1');
        Observer.Expect('caller after', 'f={Status: Posted} n=1 grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_ChangeCompany_Current()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
    begin
        Seed();
        Row.ChangeCompany(CompanyName());
        Row.SetRange(Status, Row.Status::Posted);
        Observer.Observe('callee company', Callee.Company(Row));
        Observer.Observe('callee', Callee.Describe(Row));
        ObserveCaller(Observer, Row);
        Observer.Expect('callee company', 'company=<Company> f={} n=3');
        Observer.Expect('callee', 'f={} n=3 key=Id asc=Yes grp=0 first=1');
        Observer.Expect('caller after', 'f={Status: Posted} n=1 grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_SecondaryKey_NoFilter()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
    begin
        Seed();
        Row.SetCurrentKey(Name);
        Observer.Observe('callee', Callee.Describe(Row));
        Observer.Observe('callee view', Callee.View(Row));
        Observer.Observe('caller key', Row.CurrentKey());
        Observer.Expect('callee', 'f={} n=3 key=Id asc=Yes grp=0 first=1');
        Observer.Expect('callee view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller key', 'Name');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_SecondaryKey_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
    begin
        Seed();
        Row.SetCurrentKey(Name);
        Row.SetRange(Status, Row.Status::Open);
        Observer.Observe('callee', Callee.Describe(Row));
        Observer.Observe('callee view', Callee.View(Row));
        ObserveCaller(Observer, Row);
        Observer.Expect('callee', 'f={} n=3 key=Id asc=Yes grp=0 first=1');
        Observer.Expect('callee view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'f={Status: Open} n=2 grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_AdHocKey_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
    begin
        Seed();
        Row.SetCurrentKey(Amount);
        Row.SetRange(Status, Row.Status::Open);
        Observer.Observe('callee', Callee.Describe(Row));
        Observer.Observe('callee view', Callee.View(Row));
        Observer.Observe('caller key', Row.CurrentKey());
        ObserveCaller(Observer, Row);
        Observer.Expect('callee', 'f={} n=3 key=Id asc=Yes grp=0 first=1');
        Observer.Expect('callee view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller key', 'Amount');
        Observer.Expect('caller after', 'f={Status: Open} n=2 grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_CalcFields_FlowFilterGroup0()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
    begin
        Seed();
        Row.Get(1);
        Row.SetFilter("Day Filter", '1');
        Observer.Observe('callee total', Callee.Total(Row));
        Row.CalcFields(Total);
        Observer.Observe('caller total', Format(Row.Total));
        ObserveCaller(Observer, Row);
        Observer.Expect('callee total', 'id=1 total=12 f={}');
        Observer.Expect('caller total', '5');
        Observer.Expect('caller after', 'f={Day Filter: 1} n=3 grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_CalcFields_FlowFilterGroup2()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
    begin
        Seed();
        Row.Get(1);
        Row.FilterGroup(2);
        Row.SetFilter("Day Filter", '1');
        Row.FilterGroup(0);
        Observer.Observe('callee total', Callee.Total(Row));
        Row.CalcFields(Total);
        Observer.Observe('caller total', Format(Row.Total));
        ObserveCaller(Observer, Row);
        Observer.Expect('callee total', 'id=1 total=12 f={}');
        Observer.Expect('caller total', '5');
        Observer.Expect('caller after', 'f={} n=3 grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_HandOn_Copy()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
    begin
        Seed();
        Row.SetRange(Status, Row.Status::Posted);
        Observer.Observe('copy', Callee.CopyTo(Row));
        Observer.Observe('copy filters', Callee.CopyFiltersTo(Row));
        Observer.Observe('recref', Callee.RecRefOf(Row));
        ObserveCaller(Observer, Row);
        Observer.Expect('copy', 'f={} n=3');
        Observer.Expect('copy filters', 'f={} n=3');
        Observer.Expect('recref', 'f={} n=3');
        Observer.Expect('caller after', 'f={Status: Posted} n=1 grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_HandOn_Group2_Copy()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
    begin
        Seed();
        SetGroupFilter(Row, 2);
        Observer.Observe('copy', Callee.CopyTo(Row));
        Observer.Observe('copy filters', Callee.CopyFiltersTo(Row));
        Observer.Observe('recref', Callee.RecRefOf(Row));
        ObserveCaller(Observer, Row);
        Observer.Expect('copy', 'f={} n=3');
        Observer.Expect('copy filters', 'f={} n=3');
        Observer.Expect('recref', 'f={} n=3');
        Observer.Expect('caller after', 'f={} n=1 grp=0');
        Observer.Verify();
    end;

    local procedure PageRows(var Rows: TestPage "BVV Rows"): Text
    var
        Result: Text;
    begin
        if Rows.First() then
            repeat
                Result += Rows.Id.Value() + ' ';
            until not Rows.Next();
        Rows.Close();
        exit(Result);
    end;

    [Test]
    procedure ByValue_HandOn_PageRun()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
        Rows: TestPage "BVV Rows";
    begin
        Seed();
        Row.SetRange(Status, Row.Status::Posted);
        Rows.Trap();
        Callee.RunPage(Row);
        Observer.Observe('page rows', PageRows(Rows));
        ObserveCaller(Observer, Row);
        Observer.Expect('page rows', '1 2 3 ');
        Observer.Expect('caller after', 'f={Status: Posted} n=1 grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_HandOn_PageSetTableView()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
        Rows: TestPage "BVV Rows";
    begin
        Seed();
        Row.SetRange(Status, Row.Status::Posted);
        Rows.Trap();
        Callee.RunPageSetTableView(Row);
        Observer.Observe('page rows', PageRows(Rows));
        ObserveCaller(Observer, Row);
        Observer.Expect('page rows', '1 2 3 ');
        Observer.Expect('caller after', 'f={Status: Posted} n=1 grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_HandOn_ReportSetTableView()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
    begin
        Seed();
        Row.SetRange(Status, Row.Status::Posted);
        Callee.RunReport(Row);
        Observer.Observe('report', Log.Take());
        ObserveCaller(Observer, Row);
        Observer.Expect('report', 'report f={} n=3;row 1;row 2;row 3;');
        Observer.Expect('caller after', 'f={Status: Posted} n=1 grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_EventSubscriberParameter()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
        Publisher: Codeunit "BVV Publisher";
    begin
        Seed();
        Row.SetRange(Status, Row.Status::Posted);
        Publisher.Raise(Row);
        Observer.Observe('subscriber', Log.Take());
        ObserveCaller(Observer, Row);
        Observer.Expect('subscriber', 'sub f={} n=3;');
        Observer.Expect('caller after', 'f={Status: Posted} n=1 grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_TemporaryToPlainParameter()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
        TempRow: Record "BVV Row" temporary;
    begin
        Seed();
        Row.DeleteAll();
        TempRow.Id := 1;
        TempRow.Status := TempRow.Status::Open;
        TempRow.Insert();
        TempRow.Id := 2;
        TempRow.Status := TempRow.Status::Posted;
        TempRow.Insert();
        TempRow.SetRange(Status, TempRow.Status::Posted);
        Observer.Observe('callee temp', Callee.Temp(TempRow));
        Observer.Observe('callee', Callee.Describe(TempRow));
        ObserveCaller(Observer, TempRow);
        Observer.Expect('callee temp', 'temp=No f={} n=0');
        Observer.Expect('callee', 'f={} n=0 key=Id asc=Yes grp=0 first=none');
        Observer.Expect('caller after', 'f={Status: Posted} n=1 grp=0');
        Observer.Verify();
    end;
}

report 78729 "BVV Proc Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "BVV Row")
        {
            DataItemTableView = sorting(Name) where(Status = filter(Open));

            dataitem(Line; "BVV Line")
            {
                DataItemLink = RowId = field(Id);

                trigger OnAfterGetRecord()
                begin
                    if (Mode <> 5) or LineDone then
                        exit;
                    LineDone := true;
                    Outcome := 'line f={' + Line.GetFilters() + '} n=' + Format(Line.Count()) + ' callee ' + DescribeLine(Line);
                end;
            }

            trigger OnAfterGetRecord()
            var
                Callee: Codeunit "BVV Callee";
                OtherInstance: Report "BVV Proc Report";
            begin
                if Done or (Mode in [5, 6]) then
                    exit;
                Done := true;
                case Mode of
                    1:
                        begin
                            Reset();
                            SetRange(Status, Status);
                            Outcome := 'item f={' + GetFilters() + '} callee ' + Describe(Row) + ' rows ' + ReadByName(Row);
                        end;
                    2:
                        Outcome := 'callee ' + Describe(Row) + ' groups ' + Groups(Row);
                    3:
                        Outcome := 'callee ' + Callee.Describe(Row) + ' groups ' + Callee.Groups(Row);
                    4:
                        begin
                            Reset();
                            SetRange(Status, Status);
                            Outcome := Recurse(Row, 1);
                        end;
                    7:
                        begin
                            Reset();
                            SetRange(Status, Status);
                            Outcome := 'other instance ' + OtherInstance.Describe(Row);
                        end;
                end;
                Outcome += ' item after f={' + GetFilters() + '} n=' + Format(Count()) + ' key=' + CurrentKey();
            end;
        }
    }

    var
        Mode: Integer;
        Done: Boolean;
        LineDone: Boolean;
        Outcome: Text;

    trigger OnPreReport()
    var
        PreRow: Record "BVV Row";
    begin
        if Mode <> 6 then
            exit;
        PreRow.SetCurrentKey(Name);
        PreRow.SetRange(Status, PreRow.Status::Open);
        Outcome := 'pre report ' + Describe(PreRow) + ' caller after f={' + PreRow.GetFilters() + '} key=' + PreRow.CurrentKey();
    end;

    procedure SetMode(NewMode: Integer)
    begin
        Mode := NewMode;
    end;

    procedure GetResult(): Text
    begin
        exit(Outcome);
    end;

    local procedure Recurse(R: Record "BVV Row"; Level: Integer): Text
    var
        Found: Text;
        Inner: Text;
    begin
        Found := 'level' + Format(Level) + ' in id=' + Format(R.Id) + ' f={' + R.GetFilters() + '} key=' + R.CurrentKey();
        if Level = 2 then
            exit(Found + ' ' + Describe(R));
        R.SetCurrentKey(Name);
        R.SetRange(Status, R.Status::Open);
        R.SetFilter(Amount, '<%1', 30);
        if R.FindFirst() then
            Inner := Recurse(R, Level + 1)
        else
            Inner := 'none';
        exit(Found + ' | ' + Inner + ' | level' + Format(Level) + ' after id=' + Format(R.Id) + ' f={' + R.GetFilters() + '} key=' + R.CurrentKey());
    end;

    local procedure DescribeLine(L: Record "BVV Line"): Text
    var
        First: Text;
    begin
        if L.FindFirst() then
            First := Format(L.Id)
        else
            First := 'none';
        exit('id=' + Format(L.Id) + ' f={' + L.GetFilters() + '} n=' + Format(L.Count()) + ' first=' + First);
    end;

    procedure Describe(R: Record "BVV Row"): Text
    var
        First: Text;
        Result: Text;
    begin
        Result := 'f={' + R.GetFilters() + '} n=' + Format(R.Count()) + ' key=' + R.CurrentKey() + ' asc=' + Format(R.Ascending())
            + ' grp=' + Format(R.FilterGroup());
        if R.FindFirst() then
            First := Format(R.Id)
        else
            First := 'none';
        exit(Result + ' first=' + First);
    end;

    procedure View(R: Record "BVV Row"): Text
    begin
        exit(R.GetView());
    end;

    procedure ReadByName(R: Record "BVV Row"): Text
    var
        Ids: Text;
    begin
        R.SetCurrentKey(Name);
        if R.FindSet() then
            repeat
                Ids += Format(R.Id) + ',';
            until R.Next() = 0;
        exit('f={' + R.GetFilters() + '} ids=' + Ids);
    end;

    procedure Groups(R: Record "BVV Row"): Text
    var
        Result: Text;
        Group: Integer;
    begin
        for Group := -1 to 7 do begin
            R.FilterGroup(Group);
            Result += Format(Group) + '={' + R.GetFilters() + '} ';
        end;
        R.FilterGroup(0);
        exit(Result + 'n=' + Format(R.Count()));
    end;

    procedure Marks(R: Record "BVV Row"): Text
    var
        Result: Text;
    begin
        Result := 'mo=' + Format(R.MarkedOnly()) + ' n=' + Format(R.Count());
        R.MarkedOnly(true);
        exit(Result + ' marked n=' + Format(R.Count()));
    end;

    procedure LoadFields(R: Record "BVV Row"): Text
    begin
        if not R.FindFirst() then
            exit('none');
        exit('first=' + Format(R.Id) + ' amount loaded=' + Format(R.AreFieldsLoaded(R.Amount)) + ' name loaded=' + Format(R.AreFieldsLoaded(R.Name)));
    end;

    procedure Total(R: Record "BVV Row"): Text
    begin
        R.CalcFields(Total);
        exit('id=' + Format(R.Id) + ' total=' + Format(R.Total) + ' f={' + R.GetFilters() + '}');
    end;

    procedure KeyAndLoad(R: Record "BVV Row"): Text
    var
        Result: Text;
    begin
        Result := 'key=' + R.CurrentKey();
        if not R.FindFirst() then
            exit(Result + ' none');
        exit(Result + ' first=' + Format(R.Id) + ' amount loaded=' + Format(R.AreFieldsLoaded(R.Amount)) + ' name loaded=' + Format(R.AreFieldsLoaded(R.Name)));
    end;
}

page 78730 "BVV Proc Page"
{
    PageType = List;
    SourceTable = "BVV Row";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(DescribeRows)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "BVV Row";
                    Rep: Report "BVV Proc Report";
                begin
                    Row.SetCurrentKey(Name);
                    Row.SetRange(Status, Row.Status::Open);
                    Error('%1', Rep.Describe(Row) + ' caller after f={' + Row.GetFilters() + '} key=' + Row.CurrentKey());
                end;
            }
            action(DescribeRec)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Rep: Report "BVV Proc Report";
                begin
                    Error('%1', Rep.Describe(Rec));
                end;
            }
        }
    }
}

codeunit 78731 "BVV Report Procedure Tests"
{
    // Added for al-runner issue 8386: a record handed by value to a procedure of a report (report 78729 "BVV Proc Report",
    // page 78730 "BVV Proc Page"). Cells: the running report hands its data item to a local procedure of the report after
    // Reset and SetRange in OnAfterGetRecord (the shape of report 99001026 "Replan Production Order", whose DeleteProdOrders
    // calls SetCurrentKey on its copy); the data item with its DataItemTableView (sorting and a where filter) and a
    // SetTableView filter, to a local procedure and to a codeunit procedure; a local procedure that hands its own copy, after
    // SetCurrentKey on a declared secondary key, three filters and FindFirst, to itself; a child data item with a DataItemLink
    // to a local procedure; a local record handed from OnPreReport and from the request page's OnOpenPage; the data item
    // handed to another instance of the same
    // report; the report's global procedures called on a Report variable that is not run, from the test
    // codeunit (a filter in group 0; a declared secondary key with and without a filter; an ad hoc key with Ascending(false);
    // filters in groups -1, 4 and 2 with the caller standing in group 2; a mark with MarkedOnly; SetLoadFields before a read
    // and a FlowField filter; CalcFields with a FlowFilter) and from a page action, with a local record and with the page's
    // own Rec (under a SourceTableView, and under a user filter); a key on a FlowField with a SetLoadFields before a read,
    // handed to a codeunit procedure and to a report procedure.
    // Facts (measured on 29.1): in every cell the report procedure's copy has the view of a fresh record (no filters in
    // groups -1 to 7, the primary key, ascending, filter group 0, no marks, all fields loaded) and the current row's fields;
    // a DataItemTableView filter and a DataItemLink filter are not handed either; the caller's view is unchanged.

    Subtype = Test;
    TestPermissions = Disabled;

    // Rows 1 (C-NAME, Open, 30), 2 (B-NAME, Posted, 20), 3 (A-NAME, Open, 10); lines of row 1: day 1 amount 5, day 2 amount 7.
    // No filter in filter group 1: none of these tests sets one.
    local procedure Seed()
    var
        Row: Record "BVV Row";
        Line: Record "BVV Line";
    begin
        Row.DeleteAll();
        Line.DeleteAll();
        AddRow(1, 'C-NAME', Row.Status::Open, 30);
        AddRow(2, 'B-NAME', Row.Status::Posted, 20);
        AddRow(3, 'A-NAME', Row.Status::Open, 10);
        Line.Id := 1;
        Line.RowId := 1;
        Line.Day := 1;
        Line.Amt := 5;
        Line.Insert();
        Line.Id := 2;
        Line.RowId := 1;
        Line.Day := 2;
        Line.Amt := 7;
        Line.Insert();
    end;

    local procedure AddRow(Id: Integer; Name: Text[20]; Status: Option; Amount: Decimal)
    var
        Row: Record "BVV Row";
    begin
        Row.Id := Id;
        Row.Name := Name;
        Row.Status := Status;
        Row.Amount := Amount;
        Row.Insert();
    end;

    local procedure ObserveCaller(var Observer: Codeunit "Probe Observer"; var Row: Record "BVV Row")
    begin
        Observer.Observe('caller after', 'f={' + Row.GetFilters() + '} n=' + Format(Row.Count()) + ' grp=' + Format(Row.FilterGroup()));
    end;

    local procedure RunProcReport(Mode: Integer; var Row: Record "BVV Row"): Text
    var
        Rep: Report "BVV Proc Report";
    begin
        Rep.SetMode(Mode);
        Rep.SetTableView(Row);
        Rep.UseRequestPage(false);
        Rep.RunModal();
        exit(Rep.GetResult());
    end;

    [Test]
    procedure ByValue_ReportProcedure_DataItemAfterReset()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
    begin
        Seed();
        Row.SetFilter(Amount, '>=%1', 20);
        Observer.Observe('report', RunProcReport(1, Row));
        ObserveCaller(Observer, Row);
        Observer.Expect('report', 'item f={Status: Open} callee f={} n=3 key=Id asc=Yes grp=0 first=1 rows f={} ids=3,2,1, item after f={Status: Open} n=2 key=Id');
        Observer.Expect('caller after', 'f={Amount: >=20} n=2 grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_ReportProcedure_DataItemNested()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
    begin
        Seed();
        Row.SetFilter(Amount, '>=%1', 20);
        Observer.Observe('report', RunProcReport(4, Row));
        ObserveCaller(Observer, Row);
        Observer.Expect('report', 'level1 in id=1 f={} key=Id | level2 in id=3 f={} key=Id f={} n=3 key=Id asc=Yes grp=0 first=1 | level1 after id=3 f={Status: Open, Amount: <30} key=Name item after f={Status: Open} n=2 key=Id');
        Observer.Expect('caller after', 'f={Amount: >=20} n=2 grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_ReportProcedure_ChildDataItemLink()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
        Line: Record "BVV Line";
    begin
        Seed();
        Line.Id := 3;
        Line.RowId := 2;
        Line.Day := 1;
        Line.Amt := 9;
        Line.Insert();
        Row.SetFilter(Amount, '>=%1', 20);
        Observer.Observe('report', RunProcReport(5, Row));
        ObserveCaller(Observer, Row);
        Observer.Expect('report', 'line f={} n=2 callee id=1 f={} n=3 first=1');
        Observer.Expect('caller after', 'f={Amount: >=20} n=2 grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_ReportProcedure_FromCodeunit_SecondaryKeyNoFilter()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
        Rep: Report "BVV Proc Report";
    begin
        Seed();
        Row.SetCurrentKey(Name);
        Observer.Observe('callee', Rep.Describe(Row));
        Observer.Observe('callee view', Rep.View(Row));
        Observer.Observe('caller key', Row.CurrentKey());
        Observer.Expect('callee', 'f={} n=3 key=Id asc=Yes grp=0 first=1');
        Observer.Expect('callee view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller key', 'Name');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_ReportProcedure_FromPageAction()
    var
        Observer: Codeunit "Probe Observer";
        Rows: TestPage "BVV Proc Page";
    begin
        Seed();
        Rows.OpenView();
        asserterror Rows.DescribeRows.Invoke();
        Observer.Observe('page caller', GetLastErrorText());
        Rows.Close();
        Observer.Expect('page caller', 'f={} n=3 key=Id asc=Yes grp=0 first=1 caller after f={Status: Open} key=Name');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_ReportProcedure_FromCodeunit_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
        Rep: Report "BVV Proc Report";
    begin
        Seed();
        Row.SetRange(Status, Row.Status::Posted);
        Observer.Observe('callee', Rep.Describe(Row));
        Observer.Observe('callee view', Rep.View(Row));
        Observer.Observe('callee groups', Rep.Groups(Row));
        ObserveCaller(Observer, Row);
        Observer.Expect('callee', 'f={} n=3 key=Id asc=Yes grp=0 first=1');
        Observer.Expect('callee view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('callee groups', '-1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} 7={} n=3');
        Observer.Expect('caller after', 'f={Status: Posted} n=1 grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_ReportProcedure_FromCodeunit_SecondaryKey()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
        Rep: Report "BVV Proc Report";
    begin
        Seed();
        Row.SetCurrentKey(Name);
        Row.SetRange(Status, Row.Status::Open);
        Observer.Observe('callee', Rep.Describe(Row));
        Observer.Observe('callee view', Rep.View(Row));
        Observer.Observe('callee rows', Rep.ReadByName(Row));
        Observer.Observe('caller key', Row.CurrentKey());
        ObserveCaller(Observer, Row);
        Observer.Expect('callee', 'f={} n=3 key=Id asc=Yes grp=0 first=1');
        Observer.Expect('callee view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('callee rows', 'f={} ids=3,2,1,');
        Observer.Expect('caller key', 'Name');
        Observer.Expect('caller after', 'f={Status: Open} n=2 grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_ReportProcedure_FromCodeunit_AdHocKeyDescending()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
        Rep: Report "BVV Proc Report";
    begin
        Seed();
        Row.SetCurrentKey(Amount);
        Row.Ascending(false);
        Row.SetRange(Status, Row.Status::Open);
        Observer.Observe('callee', Rep.Describe(Row));
        Observer.Observe('callee view', Rep.View(Row));
        Observer.Observe('caller key', Row.CurrentKey() + ' asc=' + Format(Row.Ascending()));
        ObserveCaller(Observer, Row);
        Observer.Expect('callee', 'f={} n=3 key=Id asc=Yes grp=0 first=1');
        Observer.Expect('callee view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller key', 'Amount asc=No');
        Observer.Expect('caller after', 'f={Status: Open} n=2 grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_ReportProcedure_FromCodeunit_FilterGroups()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
        Rep: Report "BVV Proc Report";
    begin
        Seed();
        Row.FilterGroup(-1);
        Row.SetFilter(Id, '2');
        Row.SetFilter(Name, 'NOTHING');
        Row.FilterGroup(4);
        Row.SetRange(Status, Row.Status::Posted);
        Row.FilterGroup(2);
        Row.SetRange(Amount, 20);
        Observer.Observe('callee', Rep.Describe(Row));
        Observer.Observe('callee groups', Rep.Groups(Row));
        ObserveCaller(Observer, Row);
        Row.FilterGroup(0);
        Observer.Expect('callee', 'f={} n=3 key=Id asc=Yes grp=0 first=1');
        Observer.Expect('callee groups', '-1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} 7={} n=3');
        Observer.Expect('caller after', 'f={Amount: 20} n=1 grp=2');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_ReportProcedure_FromCodeunit_Marks()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
        Rep: Report "BVV Proc Report";
    begin
        Seed();
        Row.Get(2);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Observer.Observe('callee marks', Rep.Marks(Row));
        Observer.Observe('callee', Rep.Describe(Row));
        Observer.Observe('caller marked n', Format(Row.Count()));
        Observer.Expect('callee marks', 'mo=No n=3 marked n=0');
        Observer.Expect('callee', 'f={} n=3 key=Id asc=Yes grp=0 first=1');
        Observer.Expect('caller marked n', '1');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_ReportProcedure_FromCodeunit_LoadFieldsFlowField()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
        Rep: Report "BVV Proc Report";
    begin
        Seed();
        Row.SetLoadFields(Name);
        Row.SetRange("Day Filter", 1);
        Row.SetRange(Total, 0);
        Observer.Observe('callee load', Rep.LoadFields(Row));
        Observer.Observe('callee', Rep.Describe(Row));
        Observer.Expect('callee load', 'first=1 amount loaded=Yes name loaded=Yes');
        Observer.Expect('callee', 'f={} n=3 key=Id asc=Yes grp=0 first=1');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_ReportProcedure_FromCodeunit_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
        Rep: Report "BVV Proc Report";
    begin
        Seed();
        Row.Get(1);
        Row.SetFilter("Day Filter", '1');
        Observer.Observe('callee total', Rep.Total(Row));
        ObserveCaller(Observer, Row);
        Observer.Expect('callee total', 'id=1 total=12 f={}');
        Observer.Expect('caller after', 'f={Day Filter: 1} n=3 grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_ReportProcedure_FromOnPreReport()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
    begin
        Seed();
        Row.SetFilter(Amount, '>=%1', 20);
        Observer.Observe('report', RunProcReport(6, Row));
        ObserveCaller(Observer, Row);
        Observer.Expect('report', 'pre report f={} n=3 key=Id asc=Yes grp=0 first=1 caller after f={Status: Open} key=Name');
        Observer.Expect('caller after', 'f={Amount: >=20} n=2 grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_ReportProcedure_DataItemToOtherInstance()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
    begin
        Seed();
        Row.SetFilter(Amount, '>=%1', 20);
        Observer.Observe('report', RunProcReport(7, Row));
        ObserveCaller(Observer, Row);
        Observer.Expect('report', 'other instance f={} n=3 key=Id asc=Yes grp=0 first=1 item after f={Status: Open} n=2 key=Id');
        Observer.Expect('caller after', 'f={Amount: >=20} n=2 grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_FlowFieldKeyLoadFields_CodeunitProcedure()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
        KeyCallee: Codeunit "BVV Key Callee";
    begin
        Seed();
        Row.SetLoadFields(Name);
        Row.SetCurrentKey(Total);
        Observer.Observe('callee', KeyCallee.KeyAndLoad(Row));
        Observer.Observe('caller key', Row.CurrentKey());
        Observer.Expect('callee', 'key=Id first=1 amount loaded=Yes name loaded=Yes');
        Observer.Expect('caller key', 'Total');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_FlowFieldKeyLoadFields_ReportProcedure()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
        Rep: Report "BVV Proc Report";
    begin
        Seed();
        Row.SetLoadFields(Name);
        Row.SetCurrentKey(Total);
        Observer.Observe('callee', Rep.KeyAndLoad(Row));
        Observer.Observe('caller key', Row.CurrentKey());
        Observer.Expect('callee', 'key=Id first=1 amount loaded=Yes name loaded=Yes');
        Observer.Expect('caller key', 'Total');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_ReportProcedure_FromPageRec_SourceTableView()
    var
        Observer: Codeunit "Probe Observer";
        Rows: TestPage "BVV Proc View Page";
    begin
        Seed();
        Rows.OpenView();
        Rows.First();
        asserterror Rows.DescribeRec.Invoke();
        Observer.Observe('page rec', GetLastErrorText());
        Rows.Close();
        Observer.Expect('page rec', 'f={} n=3 key=Id asc=Yes grp=0 first=1');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_ReportProcedure_FromPageRec_UserFilter()
    var
        Observer: Codeunit "Probe Observer";
        Rows: TestPage "BVV Proc Page";
    begin
        Seed();
        Rows.OpenView();
        Rows.Filter.SetFilter(Id, '2..3');
        Rows.First();
        asserterror Rows.DescribeRec.Invoke();
        Observer.Observe('page rec', GetLastErrorText());
        Rows.Close();
        Observer.Expect('page rec', 'f={} n=3 key=Id asc=Yes grp=0 first=1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ProcReportRequestPageHandler')]
    procedure ByValue_ReportProcedure_FromRequestPage()
    var
        Observer: Codeunit "Probe Observer";
        Rep: Report "BVV Request Report";
    begin
        Seed();
        // A run whose request page opens needs a transaction of its own: no write may be pending.
        Commit();
        Rep.RunModal();
        Observer.Observe('report', Rep.GetResult());
        Observer.Expect('report', 'request page f={} n=3 key=Id grp=0 first=1 caller after f={Status: Open} key=Name');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure ProcReportRequestPageHandler(var RequestPage: TestRequestPage "BVV Request Report")
    begin
        RequestPage.OK().Invoke();
    end;

    [Test]
    procedure ByValue_ReportProcedure_DataItemView()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
    begin
        Seed();
        Row.SetFilter(Amount, '>=%1', 20);
        Observer.Observe('report', RunProcReport(2, Row));
        ObserveCaller(Observer, Row);
        Observer.Expect('report', 'callee f={} n=3 key=Id asc=Yes grp=0 first=1 groups -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} 7={} n=3 item after f={Amount: >=20} n=1 key=Name');
        Observer.Expect('caller after', 'f={Amount: >=20} n=2 grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_ReportProcedure_DataItemViewToCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVV Row";
    begin
        Seed();
        Row.SetFilter(Amount, '>=%1', 20);
        Observer.Observe('report', RunProcReport(3, Row));
        ObserveCaller(Observer, Row);
        Observer.Expect('report', 'callee f={} n=3 key=Id asc=Yes grp=0 first=1 groups -1={} 0={} 1={} 2={} 4={} n=3 item after f={Amount: >=20} n=1 key=Name');
        Observer.Expect('caller after', 'f={Amount: >=20} n=2 grp=0');
        Observer.Verify();
    end;
}

page 78733 "BVV Proc View Page"
{
    PageType = List;
    SourceTable = "BVV Row";
    SourceTableView = where(Status = const(Open));
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(DescribeRec)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Rep: Report "BVV Proc Report";
                begin
                    Error('%1', Rep.Describe(Rec));
                end;
            }
        }
    }
}

codeunit 78732 "BVV Key Callee"
{
    procedure KeyAndLoad(R: Record "BVV Row"): Text
    var
        Result: Text;
    begin
        Result := 'key=' + R.CurrentKey();
        if not R.FindFirst() then
            exit(Result + ' none');
        exit(Result + ' first=' + Format(R.Id) + ' amount loaded=' + Format(R.AreFieldsLoaded(R.Amount)) + ' name loaded=' + Format(R.AreFieldsLoaded(R.Name)));
    end;
}

report 78734 "BVV Request Report"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "BVV Row")
        {
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ShownField; Shown)
                {
                    ApplicationArea = All;
                    Caption = 'Shown';
                }
            }
        }

        trigger OnOpenPage()
        var
            ReqRow: Record "BVV Row";
        begin
            ReqRow.SetCurrentKey(Name);
            ReqRow.SetRange(Status, ReqRow.Status::Open);
            Outcome := 'request page ' + Describe(ReqRow) + ' caller after f={' + ReqRow.GetFilters() + '} key=' + ReqRow.CurrentKey();
        end;
    }

    var
        Shown: Boolean;
        Outcome: Text;

    procedure GetResult(): Text
    begin
        exit(Outcome);
    end;

    local procedure Describe(R: Record "BVV Row"): Text
    var
        First: Text;
    begin
        if R.FindFirst() then
            First := Format(R.Id)
        else
            First := 'none';
        exit('f={' + R.GetFilters() + '} n=' + Format(R.Count()) + ' key=' + R.CurrentKey() + ' grp=' + Format(R.FilterGroup()) + ' first=' + First);
    end;
}

// local object: the copy's route through integration events (a publisher with a by-value parameter, a publisher with a var parameter read by
//   a subscriber with and without var) and the database modify trigger is under test (standing rule 2); SingleInstance so that the
//   subscribers hand their reading to the test; the trigger subscriber reads only after Arm().
codeunit 69622 "BVV Company Probe"
{
    SingleInstance = true;

    var
        Armed: Boolean;
        RecReading: Text;
        RefReading: Text;
        VarPubRecReading: Text;
        VarPubRefReading: Text;
        VarPubVarSubRecReading: Text;
        VarPubVarSubRefReading: Text;

    procedure Reset()
    begin
        Armed := false;
        RecReading := '';
        RefReading := '';
        VarPubRecReading := '';
        VarPubRefReading := '';
        VarPubVarSubRecReading := '';
        VarPubVarSubRefReading := '';
    end;

    procedure Arm()
    begin
        Armed := true;
    end;

    procedure Take(Kind: Text): Text
    begin
        case Kind of
            'Record':
                exit(RecReading);
            'VarPubRecord':
                exit(VarPubRecReading);
            'VarPubRecordRef':
                exit(VarPubRefReading);
            'VarPubVarSubRecord':
                exit(VarPubVarSubRecReading);
            'VarPubVarSubRecordRef':
                exit(VarPubVarSubRefReading);
        end;
        exit(RefReading);
    end;

    procedure Raise(R: Record "BVV Row")
    begin
        OnCompany(R);
    end;

    procedure RaiseVar(var R: Record "BVV Row")
    begin
        OnCompany(R);
    end;

    procedure RaiseVarPublisher(var R: Record "BVV Row")
    begin
        OnCompanyVar(R);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnCompany(R: Record "BVV Row")
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnCompanyVar(var R: Record "BVV Row")
    begin
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVV Company Probe", 'OnCompany', '', false, false)]
    local procedure HandleCompany(R: Record "BVV Row")
    var
        RecRef: RecordRef;
    begin
        RecRef.GetTable(R);
        RecReading := 'rec=' + R.CurrentCompany();
        RefReading := 'ref=' + RecRef.CurrentCompany();
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVV Company Probe", 'OnCompanyVar', '', false, false)]
    local procedure HandleCompanyVarPublisher(R: Record "BVV Row")
    var
        RecRef: RecordRef;
    begin
        RecRef.GetTable(R);
        VarPubRecReading := 'rec=' + R.CurrentCompany();
        VarPubRefReading := 'ref=' + RecRef.CurrentCompany();
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVV Company Probe", 'OnCompanyVar', '', false, false)]
    local procedure HandleCompanyVarPublisherVarSubscriber(var R: Record "BVV Row")
    var
        RecRef: RecordRef;
    begin
        RecRef.GetTable(R);
        VarPubVarSubRecReading := 'rec=' + R.CurrentCompany();
        VarPubVarSubRefReading := 'ref=' + RecRef.CurrentCompany();
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::GlobalTriggerManagement, 'OnAfterGetDatabaseTableTriggerSetup', '', false, false)]
    local procedure SetupTriggers(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        if TableId = Database::"BVV Row" then
            OnDatabaseModify := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::GlobalTriggerManagement, 'OnBeforeOnDatabaseModify', '', false, false)]
    local procedure ReadOnModify(RecRef: RecordRef)
    begin
        if Armed and (RecRef.Number() = Database::"BVV Row") then
            RefReading := 'ref=' + RecRef.CurrentCompany();
    end;
}

// local object: the caller of the by-value copy has to stand in a second company, and creating a company creates all of its tables, which
//   takes minutes on the Linux tier while the harness stops a codeunit after ten minutes (see "ALT ChangeCompany Lib" 69972); so this
//   is a codeunit of its own with one test, which creates the company once and reads every cell in it.
codeunit 69623 "BVV Company Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "ALT ChangeCompany Lib";

    // Added (al-runner issue 10586): the company a by-value copy reports, for a caller that did ChangeCompany to a second company (the
    // company of "ALT ChangeCompany Lib"), so that the company of the session and the company of the caller differ. Read as
    // Record.CurrentCompany() and as RecordRef.CurrentCompany() after RecordRef.GetTable (both in one cell), for the views the caller's record
    // can hold (ReadIsolation of every level, a descending order, a key, SetLoadFields, SetAutoCalcFields, marks, filter groups 2 and -1, a
    // temporary caller, the shape of an inventory adjustment loop) and for the routes the copy takes (a RecordRef parameter, an event
    // whose publisher parameter is by value, an event whose publisher parameter is var read by a subscriber without and by one with var,
    // a table procedure, the database modify trigger). The route cells are named after their publisher: "by-value publisher" cells raise the
    // event with a by-value publisher parameter (the "via var procedure" cells reach it from a procedure that takes the record by var), "var
    // publisher" cells raise the event whose publisher parameter is var.
    // Already pinned elsewhere, not repeated: RecVariant_CompanyAssociation_IsNotCarried (datatypes/record/currentcompany) takes a record of
    // another company through a Variant and GetTable, CW_Variant_KeepsOrDropsChangeCompany (recordref-fieldref/CwVariantChangeCompany.al)
    // Variant := Record and a Variant passed by var; so there is no Variant route here. ByValue_ChangeCompany_Current (codeunit 78728
    // above) pins the company of a by-value copy of a filtered caller that did ChangeCompany to the current company, which cannot tell the
    // session company from the caller's. Conn_StoredRec_ByValuePub_PlainSub_Company and Conn_StoredRec_VarPub_PlainSub_Company
    // (ByValueSubscriberCrmStateTests.al) also have the caller in a second company and raise an event, for a TableType = CRM table; this file
    // uses a normal table.
    // Facts: the copy of a record handed by value to a procedure answers the session company for each of the 16 caller views here. The other
    // routes and the RecordRef of the database modify trigger are measured for two caller views, Get and a ReadUncommitted FindSet (the
    // "via var procedure" cells only for the FindSet), and answer the session company there too, except a RecordRef parameter and a
    // subscriber with var on a var publisher parameter, which keep the company of the caller; see the CLAIM line of the test.

    local procedure OtherCompany(): Text[30]
    begin
        exit(Lib.CompanyNameUnderTest());
    end;

    // Rows 1 (A, Open), 2 (B, Posted), 3 (C, Open) in the session company and in the other company.
    local procedure SeedBothCompanies()
    var
        Row: Record "BVV Row";
    begin
        // A filter in filter group 1 that an earlier test left is seen by this variable too, and DeleteAll would keep the rows it hides.
        Row.FilterGroup(1);
        Row.SetRange(Status);
        Row.FilterGroup(0);
        Row.DeleteAll();
        AddRows(Row);
        Clear(Row);
        Row.ChangeCompany(OtherCompany());
        Row.DeleteAll();
        AddRows(Row);
    end;

    local procedure AddRows(var Row: Record "BVV Row")
    begin
        AddRow(Row, 1, 'C-NAME', Row.Status::Open, 30);
        AddRow(Row, 2, 'B-NAME', Row.Status::Posted, 20);
        AddRow(Row, 3, 'A-NAME', Row.Status::Open, 10);
    end;

    local procedure AddRow(var Row: Record "BVV Row"; Id: Integer; Name: Text[20]; Status: Option; Amount: Decimal)
    begin
        Row.Init();
        Row.Id := Id;
        Row.Name := Name;
        Row.Status := Status;
        Row.Amount := Amount;
        Row.Insert();
    end;

    local procedure CallerInOtherCompany(var Row: Record "BVV Row")
    begin
        Clear(Row);
        Row.ChangeCompany(OtherCompany());
    end;

    local procedure Finish(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BVV Row";
    begin
        Row.DeleteAll();
        Lib.DeleteCompany();
        Observer.Verify();
    end;

    local procedure SetGroupFilter(var Row: Record "BVV Row"; Group: Integer)
    begin
        Row.FilterGroup(Group);
        Row.SetRange(Status, Row.Status::Posted);
        Row.FilterGroup(0);
    end;

    local procedure CompanyOfRecord(R: Record "BVV Row"): Text
    begin
        exit('rec=' + R.CurrentCompany());
    end;

    local procedure CompanyOfRef(R: Record "BVV Row"): Text
    var
        RecRef: RecordRef;
    begin
        RecRef.GetTable(R);
        exit('ref=' + RecRef.CurrentCompany());
    end;

    local procedure CompanyOfRefParameter(RecRef: RecordRef): Text
    begin
        exit('refparam=' + RecRef.CurrentCompany());
    end;

    // The copy is on the session company (ObserveCopy), so it is read again there before it is modified: its row version is the one of the
    // row of the other company, and BC refuses to save a record whose row version is not the stored one of its own company.
    local procedure ModifyByValue(R: Record "BVV Row")
    begin
        R.Get(R.Id);
        R.Amount := R.Amount + 1;
        R.Modify(true);
    end;

    local procedure AmountIn(CompanyToRead: Text[30]; Id: Integer): Text
    var
        Row: Record "BVV Row";
    begin
        Row.ChangeCompany(CompanyToRead);
        Row.Get(Id);
        exit(Format(Row.Amount));
    end;

    // The caller is in the other company (the first observation of each cell proves it), the copy is read twice.
    local procedure ObserveCopy(var Observer: Codeunit "Probe Observer"; CellName: Text; var Row: Record "BVV Row")
    begin
        Observer.Observe(CellName + ' caller', 'caller=' + Row.CurrentCompany());
        Observer.Observe(CellName + ' record', CompanyOfRecord(Row));
        Observer.Observe(CellName + ' recordref', CompanyOfRef(Row));
        Observer.Expect(CellName + ' caller', 'caller=' + OtherCompany());
        Observer.Expect(CellName + ' record', 'rec=<Company>');
        Observer.Expect(CellName + ' recordref', 'ref=<Company>');
    end;

    [Test]
    procedure ByValue_CurrentCompany_CallerInOtherCompany_AnswersSessionCompanyExceptRecordRefParameter()
    // CLAIM: when its caller did ChangeCompany to a second company, a record handed by value to a procedure, to a table procedure, to the subscriber of an event whose publisher parameter is by value, or to a subscriber without var of an event whose publisher parameter is var has CurrentCompany() of the session company (the procedure for each of the 16 caller views, the other routes and the RecordRef of the database modify trigger of the copy for a caller after Get and after a ReadUncommitted FindSet); a RecordRef parameter and a subscriber with var of an event whose publisher parameter is var keep the caller's company.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.InsertCompany();
        SeedBothCompanies();
        ObserveReadIsolationCells(Observer);
        ObserveViewCells(Observer);
        ObserveRouteCells(Observer);
        ObserveModifyTriggerCells(Observer);
        Finish(Observer);
    end;

    local procedure ObserveReadIsolationCells(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BVV Row";
    begin
        CallerInOtherCompany(Row);
        Row.ReadIsolation(IsolationLevel::ReadUncommitted);
        Row.SetRange(Status, Row.Status::Open);
        Row.FindSet();
        ObserveCopy(Observer, 'read uncommitted find set', Row);

        CallerInOtherCompany(Row);
        Row.ReadIsolation(IsolationLevel::ReadCommitted);
        Row.SetRange(Status, Row.Status::Open);
        Row.FindSet();
        ObserveCopy(Observer, 'read committed find set', Row);

        CallerInOtherCompany(Row);
        Row.ReadIsolation(IsolationLevel::RepeatableRead);
        Row.SetRange(Status, Row.Status::Open);
        Row.FindSet();
        ObserveCopy(Observer, 'repeatable read find set', Row);

        CallerInOtherCompany(Row);
        Row.ReadIsolation(IsolationLevel::UpdLock);
        Row.SetRange(Status, Row.Status::Open);
        Row.FindSet();
        ObserveCopy(Observer, 'upd lock find set', Row);

        CallerInOtherCompany(Row);
        Row.ReadIsolation(IsolationLevel::ReadUncommitted);
        Row.Get(1);
        ObserveCopy(Observer, 'read uncommitted get', Row);

    end;

    local procedure ObserveViewCells(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "BVV Row";
        TempRow: Record "BVV Row" temporary;
    begin
        CallerInOtherCompany(Row);
        Row.Get(1);
        ObserveCopy(Observer, 'get', Row);

        CallerInOtherCompany(Row);
        Row.SetRange(Status, Row.Status::Open);
        Row.FindFirst();
        ObserveCopy(Observer, 'range find first', Row);

        CallerInOtherCompany(Row);
        Row.SetCurrentKey(Name);
        Row.SetRange(Status, Row.Status::Open);
        Row.FindSet();
        ObserveCopy(Observer, 'key range find set', Row);

        CallerInOtherCompany(Row);
        Row.SetRange(Status, Row.Status::Open);
        Row.SetLoadFields(Name, Amount);
        Row.FindSet();
        ObserveCopy(Observer, 'load fields find set', Row);

        CallerInOtherCompany(Row);
        Row.SetAscending(Id, false);
        Row.FindFirst();
        ObserveCopy(Observer, 'descending find first', Row);

        CallerInOtherCompany(Row);
        Row.SetAutoCalcFields(Total);
        Row.FindFirst();
        ObserveCopy(Observer, 'auto calc fields find first', Row);

        CallerInOtherCompany(Row);
        Row.FindFirst();
        Row.Mark(true);
        Row.MarkedOnly(true);
        Row.FindFirst();
        ObserveCopy(Observer, 'marked only find first', Row);

        CallerInOtherCompany(Row);
        SetGroupFilter(Row, 2);
        Row.FindFirst();
        ObserveCopy(Observer, 'filter group 2 find first', Row);

        CallerInOtherCompany(Row);
        SetGroupFilter(Row, -1);
        Row.FindFirst();
        ObserveCopy(Observer, 'filter group -1 find first', Row);

        // The caller of an inventory adjustment loop: ReadUncommitted, a key, two filters, SetLoadFields, FindSet.
        CallerInOtherCompany(Row);
        Row.ReadIsolation(IsolationLevel::ReadUncommitted);
        Row.SetCurrentKey(Name);
        Row.SetRange(Status, Row.Status::Open);
        Row.SetRange(Amount, 10, 30);
        Row.SetLoadFields(Name, Amount);
        Row.FindSet();
        ObserveCopy(Observer, 'adjust loop shape', Row);

        TempRow.ChangeCompany(OtherCompany());
        TempRow.Id := 9;
        TempRow.Insert();
        TempRow.ReadIsolation(IsolationLevel::ReadUncommitted);
        TempRow.FindFirst();
        ObserveCopy(Observer, 'temporary read uncommitted', TempRow);

    end;

    local procedure ObserveRouteCells(var Observer: Codeunit "Probe Observer")
    var
        Probe: Codeunit "BVV Company Probe";
        Row: Record "BVV Row";
    begin
        CallerInOtherCompany(Row);
        Row.Get(1);
        Observer.Observe('record ref parameter get', CompanyOfRefParameter(Row));
        Probe.Reset();
        Probe.Raise(Row);
        Observer.Observe('by-value publisher get record', Probe.Take('Record'));
        Observer.Observe('by-value publisher get recordref', Probe.Take('RecordRef'));
        Probe.Reset();
        Probe.RaiseVarPublisher(Row);
        Observer.Observe('var publisher get, subscriber without var record', Probe.Take('VarPubRecord'));
        Observer.Observe('var publisher get, subscriber without var recordref', Probe.Take('VarPubRecordRef'));
        Observer.Observe('var publisher get, subscriber with var record', Probe.Take('VarPubVarSubRecord'));
        Observer.Observe('var publisher get, subscriber with var recordref', Probe.Take('VarPubVarSubRecordRef'));
        Observer.Observe('table procedure get record', Row.CompanyOfCopyRecord(Row));
        Observer.Observe('table procedure get recordref', Row.CompanyOfCopyRef(Row));
        Observer.Expect('record ref parameter get', 'refparam=' + OtherCompany());
        Observer.Expect('by-value publisher get record', 'rec=<Company>');
        Observer.Expect('by-value publisher get recordref', 'ref=<Company>');
        Observer.Expect('var publisher get, subscriber without var record', 'rec=<Company>');
        Observer.Expect('var publisher get, subscriber without var recordref', 'ref=<Company>');
        Observer.Expect('var publisher get, subscriber with var record', 'rec=' + OtherCompany());
        Observer.Expect('var publisher get, subscriber with var recordref', 'ref=' + OtherCompany());
        Observer.Expect('table procedure get record', 'rec=<Company>');
        Observer.Expect('table procedure get recordref', 'ref=<Company>');

        CallerInOtherCompany(Row);
        Row.ReadIsolation(IsolationLevel::ReadUncommitted);
        Row.SetRange(Status, Row.Status::Open);
        Row.FindSet();
        Observer.Observe('record ref parameter find set', CompanyOfRefParameter(Row));
        Probe.Reset();
        Probe.Raise(Row);
        Observer.Observe('by-value publisher find set record', Probe.Take('Record'));
        Observer.Observe('by-value publisher find set recordref', Probe.Take('RecordRef'));
        Probe.Reset();
        Probe.RaiseVar(Row);
        Observer.Observe('by-value publisher via var procedure find set record', Probe.Take('Record'));
        Observer.Observe('by-value publisher via var procedure find set recordref', Probe.Take('RecordRef'));
        Probe.Reset();
        Probe.RaiseVarPublisher(Row);
        Observer.Observe('var publisher find set, subscriber without var record', Probe.Take('VarPubRecord'));
        Observer.Observe('var publisher find set, subscriber without var recordref', Probe.Take('VarPubRecordRef'));
        Observer.Observe('var publisher find set, subscriber with var record', Probe.Take('VarPubVarSubRecord'));
        Observer.Observe('var publisher find set, subscriber with var recordref', Probe.Take('VarPubVarSubRecordRef'));
        Observer.Observe('table procedure find set record', Row.CompanyOfCopyRecord(Row));
        Observer.Observe('table procedure find set recordref', Row.CompanyOfCopyRef(Row));
        Observer.Expect('record ref parameter find set', 'refparam=' + OtherCompany());
        Observer.Expect('by-value publisher find set record', 'rec=<Company>');
        Observer.Expect('by-value publisher find set recordref', 'ref=<Company>');
        Observer.Expect('by-value publisher via var procedure find set record', 'rec=<Company>');
        Observer.Expect('by-value publisher via var procedure find set recordref', 'ref=<Company>');
        Observer.Expect('var publisher find set, subscriber without var record', 'rec=<Company>');
        Observer.Expect('var publisher find set, subscriber without var recordref', 'ref=<Company>');
        Observer.Expect('var publisher find set, subscriber with var record', 'rec=' + OtherCompany());
        Observer.Expect('var publisher find set, subscriber with var recordref', 'ref=' + OtherCompany());
        Observer.Expect('table procedure find set record', 'rec=<Company>');
        Observer.Expect('table procedure find set recordref', 'ref=<Company>');

    end;

    local procedure ObserveModifyTriggerCells(var Observer: Codeunit "Probe Observer")
    var
        Probe: Codeunit "BVV Company Probe";
        Row: Record "BVV Row";
    begin
        CallerInOtherCompany(Row);
        Row.Get(1);
        Probe.Reset();
        Probe.Arm();
        ModifyByValue(Row);
        Observer.Observe('trigger by value procedure get', Probe.Take('RecordRef'));
        Observer.Observe('amount of row 1 after get', 'session=' + AmountIn(CompanyName(), 1) + ' other=' + AmountIn(OtherCompany(), 1));
        Observer.Expect('trigger by value procedure get', 'ref=<Company>');
        Observer.Expect('amount of row 1 after get', 'session=31 other=30');

        CallerInOtherCompany(Row);
        Row.ReadIsolation(IsolationLevel::ReadUncommitted);
        Row.SetRange(Status, Row.Status::Open);
        Row.FindSet();
        Probe.Reset();
        Probe.Arm();
        ModifyByValue(Row);
        Observer.Observe('trigger by value procedure read uncommitted find set', Probe.Take('RecordRef'));
        Observer.Observe('amount of row 1 after find set', 'session=' + AmountIn(CompanyName(), 1) + ' other=' + AmountIn(OtherCompany(), 1));
        Observer.Expect('trigger by value procedure read uncommitted find set', 'ref=<Company>');
        Observer.Expect('amount of row 1 after find set', 'session=32 other=30');

    end;
}
