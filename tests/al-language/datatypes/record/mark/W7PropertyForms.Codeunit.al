// Batch 7 probes: Mark, MarkedOnly, Ascending, FilterGroup, WorkDate, UseRequestPage and ErrorInfo members as assignments and as calls. Observe only.
table 68555 "W7 PF Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Txt; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    procedure AssignUnqualified(): Text
    begin
        Mark := true;
        MarkedOnly := false;
        Ascending := false;
        FilterGroup := 3;
        exit('mark=' + Format(Mark()) + ' marked only=' + Format(MarkedOnly()) + ' ascending=' + Format(Ascending()) + ' filter group=' + Format(FilterGroup()));
    end;

    procedure CallUnqualified(): Text
    begin
        Mark(true);
        MarkedOnly(false);
        Ascending(false);
        FilterGroup(3);
        exit('mark=' + Format(Mark) + ' marked only=' + Format(MarkedOnly) + ' ascending=' + Format(Ascending) + ' filter group=' + Format(FilterGroup));
    end;
}

report 68557 "W7 PF Report"
{
    ProcessingOnly = true;
    UseRequestPage = true;
}

codeunit 68556 "W7 Property Forms"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed()
    var
        Row: Record "W7 PF Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Row.Id := 2;
        Row.Insert();
        Row.Id := 3;
        Row.Insert();
    end;

    [Test]
    procedure Mark_AssignmentAndCall()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W7 PF Row";
    begin
        Seed();
        Row.Get(2);
        Observer.Observe('before', Format(Row.Mark()));
        Row.Mark := true;
        Observer.Observe('after assignment, read as call', Format(Row.Mark()));
        Observer.Observe('after assignment, read as property', Format(Row.Mark));
        Row.Mark(false);
        Observer.Observe('after call with false, read as property', Format(Row.Mark));
        Row.Mark(true);
        Observer.Observe('after call with true, read as call', Format(Row.Mark()));
        Row.Mark := false;
        Observer.Observe('after assignment of false', Format(Row.Mark()));
        Row.Mark := not Row.Mark;
        Observer.Observe('after assignment of not Mark', Format(Row.Mark()));
        Row.Get(1);
        Observer.Observe('other record, not marked', Format(Row.Mark()));
        Row.Mark := true;
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Observer.Observe('marked only count', Format(Row.Count()));
        Row.MarkedOnly := false;
        Observer.Observe('count after MarkedOnly := false', Format(Row.Count()));
        Observer.Expect('before', 'No');
        Observer.Expect('after assignment, read as call', 'Yes');
        Observer.Expect('after assignment, read as property', 'Yes');
        Observer.Expect('after call with false, read as property', 'No');
        Observer.Expect('after call with true, read as call', 'Yes');
        Observer.Expect('after assignment of false', 'No');
        Observer.Expect('after assignment of not Mark', 'Yes');
        Observer.Expect('other record, not marked', 'No');
        Observer.Expect('marked only count', '3');
        Observer.Expect('count after MarkedOnly := false', '3');
        Observer.Verify();
    end;
}
