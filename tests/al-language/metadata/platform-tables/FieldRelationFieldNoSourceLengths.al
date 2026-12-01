// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-system-tables
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables 75920 and 75922 of FieldRelationFieldNo.al (a target keyed by one Code[20] field
//                and one keyed by two Code[10] fields); self-contained tables 75970-75972, codeunit 75973
// local object: the field lengths, classes and types of the source table are what the test checks (tables 75970-75972, codeunit 75973;
//               the ids are free on master and in the open pull requests)
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers (Windows); every literal asserted below is what those tiers produced.
//        Other builds are checked by the corpus CI matrix. A follow-up of FieldRelationFieldNo.al for the lengths and classes of the
//        source field (al-runner issues 8249 and 8592).
// Facts: Field.RelationFieldNo is 0 for a TableRelation that names a table and no field, whatever the length of the source field
//        relates to the length of the target key: a FlowFilter Code[2048], Code[250], Code[30], Code[20] or Code[10] field and a
//        Normal Code[50], Code[30] or Code[2048] field onto a table keyed by one Code[10] field; a FlowFilter Code[2048] field onto a
//        table keyed by one Code[20] or one Text[50] field or by two Code[10] fields; a FlowFilter Text[100] or Integer field onto
//        the Code[10] key; with ValidateTableRelation = false or not; with one `const` where. The source table's primary key is one
//        Code[10] field that is not related. RelationTableNo is the target table. A relation that names the key field gives 1.
// BC versions: 27.5, 28.5, 29.0

table 75970 "RFL Target Code10"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[10]) { }
        field(2; Name; Text[50]) { }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}

table 75971 "RFL Target Text50"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Name; Text[50]) { }
    }

    keys
    {
        key(PK; Name) { Clustered = true; }
    }
}

table 75972 "RFL Source"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Primary Key"; Code[10]) { }
        field(10; FFilter2048NoValidate; Code[2048])
        {
            FieldClass = FlowFilter;
            TableRelation = "RFL Target Code10";
            ValidateTableRelation = false;
        }
        field(11; FFilter2048; Code[2048]) { FieldClass = FlowFilter; TableRelation = "RFL Target Code10"; }
        field(12; FFilter250; Code[250]) { FieldClass = FlowFilter; TableRelation = "RFL Target Code10"; }
        field(13; FFilter30; Code[30]) { FieldClass = FlowFilter; TableRelation = "RFL Target Code10"; }
        field(14; FFilter10; Code[10]) { FieldClass = FlowFilter; TableRelation = "RFL Target Code10"; }
        field(15; FFilter20; Code[20]) { FieldClass = FlowFilter; TableRelation = "RFL Target Code10"; }
        field(16; Normal50; Code[50]) { TableRelation = "RFL Target Code10"; }
        field(17; Normal30NoValidate; Code[30]) { TableRelation = "RFL Target Code10"; ValidateTableRelation = false; }
        field(18; FFilter2048ToCode20; Code[2048]) { FieldClass = FlowFilter; TableRelation = "RFN Target One"; }
        field(19; FFilter2048ToText50; Code[2048]) { FieldClass = FlowFilter; TableRelation = "RFL Target Text50"; }
        field(20; FFilterText100; Text[100]) { FieldClass = FlowFilter; TableRelation = "RFL Target Code10"; }
        field(22; FFilter2048ToTwoKeys; Code[2048]) { FieldClass = FlowFilter; TableRelation = "RFN Target Two Keys"; }
        field(23; FFilter2048Where; Code[2048])
        {
            FieldClass = FlowFilter;
            TableRelation = "RFL Target Code10" where(Name = const('X'));
        }
        field(24; Normal2048; Code[2048]) { TableRelation = "RFL Target Code10"; }
        field(25; FFilter2048Named; Code[2048]) { FieldClass = FlowFilter; TableRelation = "RFL Target Code10".Code; }
        field(26; FFilterInteger; Integer) { FieldClass = FlowFilter; TableRelation = "RFL Target Code10"; }
    }

    keys
    {
        key(PK; "Primary Key") { Clustered = true; }
    }
}

codeunit 75973 "RFL Source Lengths Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Row(FieldNo: Integer): Text
    var
        FieldRec: Record Field;
    begin
        FieldRec.Get(Database::"RFL Source", FieldNo);
        exit(Format(FieldRec.RelationTableNo) + '/' + Format(FieldRec.RelationFieldNo));
    end;

    [Test]
    procedure FieldTable_NoField_FlowFilterLengthsOntoCode10Key()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('FlowFilter Code[2048], no validate', Row(10));
        Observer.Observe('FlowFilter Code[2048]', Row(11));
        Observer.Observe('FlowFilter Code[250]', Row(12));
        Observer.Observe('FlowFilter Code[30]', Row(13));
        Observer.Observe('FlowFilter Code[10]', Row(14));
        Observer.Observe('FlowFilter Code[20]', Row(15));
        Observer.Expect('FlowFilter Code[2048], no validate', '75970/0');
        Observer.Expect('FlowFilter Code[2048]', '75970/0');
        Observer.Expect('FlowFilter Code[250]', '75970/0');
        Observer.Expect('FlowFilter Code[30]', '75970/0');
        Observer.Expect('FlowFilter Code[10]', '75970/0');
        Observer.Expect('FlowFilter Code[20]', '75970/0');
        Observer.Verify();
    end;

    [Test]
    procedure FieldTable_NoField_NormalLengthsOntoCode10Key()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Normal Code[50]', Row(16));
        Observer.Observe('Normal Code[30], no validate', Row(17));
        Observer.Observe('Normal Code[2048]', Row(24));
        Observer.Expect('Normal Code[50]', '75970/0');
        Observer.Expect('Normal Code[30], no validate', '75970/0');
        Observer.Expect('Normal Code[2048]', '75970/0');
        Observer.Verify();
    end;

    [Test]
    procedure FieldTable_NoField_FlowFilterCode2048OntoOtherKeys()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('one Code[20] key', Row(18));
        Observer.Observe('one Text[50] key', Row(19));
        Observer.Observe('two Code[10] keys', Row(22));
        Observer.Expect('one Code[20] key', '75920/0');
        Observer.Expect('one Text[50] key', '75971/0');
        Observer.Expect('two Code[10] keys', '75922/0');
        Observer.Verify();
    end;

    [Test]
    procedure FieldTable_NoField_FlowFilterOtherTypesAndWhere()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('FlowFilter Text[100]', Row(20));
        Observer.Observe('FlowFilter Integer', Row(26));
        Observer.Observe('FlowFilter Code[2048], const where', Row(23));
        Observer.Expect('FlowFilter Text[100]', '75970/0');
        Observer.Expect('FlowFilter Integer', '75970/0');
        Observer.Expect('FlowFilter Code[2048], const where', '75970/0');
        Observer.Verify();
    end;

    [Test]
    procedure FieldTable_NamedField_FlowFilterCode2048OntoCode10Key()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('FlowFilter Code[2048], key field named', Row(25));
        Observer.Expect('FlowFilter Code[2048], key field named', '75970/1');
        Observer.Verify();
    end;
}
