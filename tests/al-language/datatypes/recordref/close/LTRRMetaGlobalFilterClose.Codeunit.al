// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 55230-55232 (LT RR Meta Filtered, LT RR Meta Control, LT RR Meta Global Filter)
// Probe: from al-runner issue 7874 (RecordRef metadata calls on a table while another Record variable holds a filter in filter group 1;
//   record/filters/FilterGroupOtherVariable.al measures only Count and GetFilters of a RecordRef in that state).
// Area: a table of 4 rows (Qty 1, 2, 1, 2). A Record variable sets Qty = 1 in filter group 1, goes back to group 0 and leaves scope
//   (the filter stands for the session). A RecordRef is then opened on the table. One call per test:
//   - Number, Name, Caption; FieldCount, FieldExist, KeyCount, IsTemporary; Close and reopen and Count;
//   - RecordId before any read, CurrentKeyIndex, KeyIndex(1), FieldIndex(1), Field(1) Name, Caption and Type, SecurityFiltering,
//     ReadPermission;
//   - the Count of the RecordRef after the call (the filter still applies to rows).
//   The control tests make the same calls on a table without a global filter.
// Every test starts by taking back an earlier filter, seeding the four rows and setting the filter again; the last test takes it back.
// What BC did (BC 29.0 on the local host): every metadata call answers as it does without a global filter (the control test): Number,
//   Name, Caption, FieldCount, FieldExist, KeyCount, IsTemporary, RecordId (table name and 0), CurrentKeyIndex, KeyIndex, FieldIndex,
//   Field(1) Name, Caption and Type, SecurityFiltering and ReadPermission; Close and reopen shows Count 2 under the filter and 4 without.
// Observation form: every test ends in Finish(); the values are what BC produced.
// BC versions: 27.5, 28.5, 29.0 (measured by the corpus CI)

codeunit 56619 "LT RR Meta Global Filter Close"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure SetFilter()
    var
        R: Record "LT RR Meta Filtered";
    begin
        R.FilterGroup(1);
        R.SetRange(Qty, 1);
        R.FilterGroup(0);
    end;

    local procedure ClearFilter()
    var
        R: Record "LT RR Meta Filtered";
    begin
        R.FilterGroup(1);
        R.SetRange(Qty);
        R.FilterGroup(0);
    end;

    // Takes back an earlier filter, seeds four rows, then sets the global filter.
    local procedure Setup()
    var
        R: Record "LT RR Meta Filtered";
    begin
        ClearFilter();
        R.DeleteAll();
        Add(1, 1);
        Add(2, 2);
        Add(3, 1);
        Add(4, 2);
        SetFilter();
    end;

    local procedure Add(NewId: Integer; NewQty: Integer)
    var
        R: Record "LT RR Meta Filtered";
    begin
        R.Init();
        R.Id := NewId;
        R.Qty := NewQty;
        R.Insert();
    end;

    local procedure SetupControl()
    var
        R: Record "LT RR Meta Control";
    begin
        R.DeleteAll();
        R.Init(); R.Id := 1; R.Qty := 1; R.Insert();
        R.Init(); R.Id := 2; R.Qty := 2; R.Insert();
        R.Init(); R.Id := 3; R.Qty := 1; R.Insert();
        R.Init(); R.Id := 4; R.Qty := 2; R.Insert();
    end;

    [Test]
    procedure Filtered_Close_Reopen_Count()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        Info: Text;
    begin
        Setup();
        RR.Open(Database::"LT RR Meta Filtered");
        RR.Close();
        RR.Open(Database::"LT RR Meta Filtered");
        Observer.Observe('count after reopen', Format(RR.Count()));
        Observer.Observe('name after reopen', RR.Name());
        Observer.Expect('count after reopen', '2');
        Observer.Expect('name after reopen', 'LT RR Meta Filtered');
        Observer.Verify();
    end;

    [Test]
    procedure Control_NoGlobalFilter_Close_Reopen_Count()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        Info: Text;
    begin
        SetupControl();
        RR.Open(Database::"LT RR Meta Control");
        RR.Close();
        RR.Open(Database::"LT RR Meta Control");
        Observer.Observe('count after reopen', Format(RR.Count()));
        Observer.Observe('name after reopen', RR.Name());
        Observer.Expect('count after reopen', '4');
        Observer.Expect('name after reopen', 'LT RR Meta Control');
        Observer.Verify();
    end;
}
