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

table 55230 "LT RR Meta Filtered"
{
    DataClassification = SystemMetadata;
    Caption = 'LT RR Meta Filtered Caption';

    fields
    {
        field(1; Id; Integer) { Caption = 'Row Id'; }
        field(2; Qty; Integer) { }
        field(3; Note; Text[20]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(Sec; Qty) { }
    }
}

table 55231 "LT RR Meta Control"
{
    DataClassification = SystemMetadata;
    Caption = 'LT RR Meta Control Caption';

    fields
    {
        field(1; Id; Integer) { Caption = 'Row Id'; }
        field(2; Qty; Integer) { }
        field(3; Note; Text[20]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(Sec; Qty) { }
    }
}

codeunit 55232 "LT RR Meta Global Filter"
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

    [Test]
    procedure Filtered_Name()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        Info: Text;
    begin
        Setup();
        RR.Open(Database::"LT RR Meta Filtered");
        Observer.Observe('name', RR.Name());
        Observer.Expect('name', 'LT RR Meta Filtered');
        Observer.Verify();
    end;

    [Test]
    procedure Filtered_Field1_Name()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        Info: Text;
    begin
        Setup();
        RR.Open(Database::"LT RR Meta Filtered");
        Observer.Observe('field 1 name', RR.Field(1).Name());
        Observer.Expect('field 1 name', 'Id');
        Observer.Verify();
    end;
}
