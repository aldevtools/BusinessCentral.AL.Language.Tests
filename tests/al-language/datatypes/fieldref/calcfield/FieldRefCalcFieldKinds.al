// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-calcfield-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own tables 79006 "LT FCK Row" and 79007 "LT FCK Child", test codeunit 79008
// Probe: al-runner issue 8001, item 8. FieldRef.CalcField() of a field that is not a FlowField: which text and code BC raises for each
//   field kind. "LT AS FieldRef CalcField"/CodeField_CalcField (LTASFieldRefCalcField.Codeunit.al) pins a Code field, and
//   CalcField_Errors_NonFlowField (recordref-fieldref/recordref/RfTFieldFilters.al) an Integer field and an Integer FlowFilter. This
//   file adds the other kinds, a key field and a Date FlowFilter, a Record.CalcFields twin of the Decimal cell, and a FlowField
//   control; its Integer cell repeats the RfTFieldFilters shape on this file's table, so all kinds are read on one table.
// MEASURED in run 50664933794, the same on BC 27.5, 28.5 and 29.0, as predicted: every non-FlowField cell raises "The <field> field in the LT FCK Row table must be a FlowField.", code
//   DB:Ok, as the Code field of LT AS and the Record.CalcFields cells of "CalcFields Field Class Tests" do. The Decimal cell was read
//   on a local BC 29 from a reduced repro of Microsoft's Data Classification tests (al-runner issue 8001): that text and DB:Ok, before this run.
//   FlowField control: 0 before, 5 after (two child rows, 2 and 3).
// Cells (one test each): Decimal, Integer, Text, Option, Date, Boolean, KeyCode (the primary key field), FlowFilter, RecordCalcFields
//   (Record.CalcFields of the Decimal field), FlowField (control).
// Not measured: a field of a table extension, a Blob (LT AS has it), a temporary record, a field of a system table.
// BC versions: 27-29

table 79006 "LT FCK Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Amount; Decimal) { }
        field(4; Qty; Integer) { }
        field(5; Kind; Option) { OptionMembers = A,B; }
        field(6; Day; Date) { }
        field(7; "Day Filter"; Date) { FieldClass = FlowFilter; }
        field(8; "Child Sum"; Decimal) { FieldClass = FlowField; CalcFormula = sum("LT FCK Child".Amount where(Parent = field("No."))); }
        field(9; Flag; Boolean) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 79007 "LT FCK Child"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Parent; Code[10]) { }
        field(3; Amount; Decimal) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 79008 "LT FCK CalcField Kinds"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Initialize()
    var
        Row: Record "LT FCK Row";
        Child: Record "LT FCK Child";
    begin
        Row.DeleteAll();
        Child.DeleteAll();
        Row."No." := 'A';
        Row.Name := 'Alpha';
        Row.Amount := 7;
        Row.Qty := 3;
        Row.Kind := Row.Kind::B;
        Row.Day := 20260101D;
        Row.Flag := true;
        Row.Insert();
        Child.Id := 1;
        Child.Parent := 'A';
        Child.Amount := 2;
        Child.Insert();
        Child.Id := 2;
        Child.Amount := 3;
        Child.Insert();
    end;

    local procedure ObserveCalcField(Cell: Text; FieldNo: Integer; Expected: Text)
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
    begin
        Initialize();
        Ref.Open(Database::"LT FCK Row");
        Ref.FindFirst();
        ClearLastError();
        if TryCalcField(Ref, FieldNo) then
            Observer.Observe(Cell, 'ok:' + Format(Ref.Field(FieldNo).Value))
        else
            Observer.Observe(Cell, GetLastErrorText() + '|' + GetLastErrorCode());
        Observer.Expect(Cell, Expected);
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryCalcField(var Ref: RecordRef; FieldNo: Integer)
    begin
        Ref.Field(FieldNo).CalcField();
    end;

    [TryFunction]
    local procedure TryRecordCalcFields(var Row: Record "LT FCK Row")
    begin
        Row.CalcFields(Amount);
    end;

    // CLAIM: FieldRef.CalcField of a normal Decimal field raises the FlowField text, code DB:Ok (measured; also read on a local BC 29).
    [Test]
    procedure FieldRef_CalcField_Decimal_RaisesMustBeFlowField()
    begin
        ObserveCalcField('decimal', 3, 'The Amount field in the LT FCK Row table must be a FlowField.|DB:Ok');
    end;

    // CLAIM: the same for a normal Integer field (measured).
    [Test]
    procedure FieldRef_CalcField_Integer_RaisesMustBeFlowField()
    begin
        ObserveCalcField('integer', 4, 'The Qty field in the LT FCK Row table must be a FlowField.|DB:Ok');
    end;

    // CLAIM: the same for a normal Text field (measured).
    [Test]
    procedure FieldRef_CalcField_Text_RaisesMustBeFlowField()
    begin
        ObserveCalcField('text', 2, 'The Name field in the LT FCK Row table must be a FlowField.|DB:Ok');
    end;

    // CLAIM: the same for a normal Option field (measured).
    [Test]
    procedure FieldRef_CalcField_Option_RaisesMustBeFlowField()
    begin
        ObserveCalcField('option', 5, 'The Kind field in the LT FCK Row table must be a FlowField.|DB:Ok');
    end;

    // CLAIM: the same for a normal Date field (measured).
    [Test]
    procedure FieldRef_CalcField_Date_RaisesMustBeFlowField()
    begin
        ObserveCalcField('date', 6, 'The Day field in the LT FCK Row table must be a FlowField.|DB:Ok');
    end;

    // CLAIM: the same for a normal Boolean field (measured).
    [Test]
    procedure FieldRef_CalcField_Boolean_RaisesMustBeFlowField()
    begin
        ObserveCalcField('boolean', 9, 'The Flag field in the LT FCK Row table must be a FlowField.|DB:Ok');
    end;

    // CLAIM: the same for the primary key field (measured).
    [Test]
    procedure FieldRef_CalcField_KeyCode_RaisesMustBeFlowField()
    begin
        ObserveCalcField('keycode', 1, 'The No. field in the LT FCK Row table must be a FlowField.|DB:Ok');
    end;

    // CLAIM: the same for a FlowFilter field, as Record.CalcFields does (measured).
    [Test]
    procedure FieldRef_CalcField_FlowFilter_RaisesMustBeFlowField()
    begin
        ObserveCalcField('flowfilter', 7, 'The Day Filter field in the LT FCK Row table must be a FlowField.|DB:Ok');
    end;

    // CLAIM: Record.CalcFields of the same Decimal field raises the same text and code (measured), the twin of the Decimal cell.
    [Test]
    procedure Record_CalcFields_Decimal_RaisesMustBeFlowField()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FCK Row";
    begin
        Initialize();
        Row.FindFirst();
        ClearLastError();
        if TryRecordCalcFields(Row) then
            Observer.Observe('recordcalcfields', 'ok:' + Format(Row.Amount))
        else
            Observer.Observe('recordcalcfields', GetLastErrorText() + '|' + GetLastErrorCode());
        Observer.Expect('recordcalcfields', 'The Amount field in the LT FCK Row table must be a FlowField.|DB:Ok');
        Observer.Verify();
    end;

    // CLAIM: control: FieldRef.CalcField of the FlowField reads 0 before and 5 after (measured).
    [Test]
    procedure FieldRef_CalcField_FlowField_SumsTheChildren()
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
    begin
        Initialize();
        Ref.Open(Database::"LT FCK Row");
        Ref.FindFirst();
        Observer.Observe('flow_before', Format(Ref.Field(8).Value));
        Ref.Field(8).CalcField();
        Observer.Observe('flow_after', Format(Ref.Field(8).Value));
        Observer.Expect('flow_before', '0');
        Observer.Expect('flow_after', '5');
        Observer.Verify();
    end;
}
