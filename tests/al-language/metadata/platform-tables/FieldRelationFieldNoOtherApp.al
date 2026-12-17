// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tablerelation-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160, support app); own tables 86034..86038, table extensions 86039 and 86040 and test codeunit
//   86041. Related tables of other apps, only named in a TableRelation: "ERK Code" (support app), "LT LM XA Setup", "LT LM XA Watch" and
//   "LT Y85 Pkg Order" (XApp A), "LT BW XB Master" (XApp B), and tables of Microsoft's apps and the platform.
// local object: the source fields, their TableRelation and the primary keys of their tables are what the tests measure.
// Probe (AL Runner issue 10396): Field.RelationTableNo and Field.RelationFieldNo of a TableRelation that names a table of ANOTHER app and
//   no field. FieldRelationFieldNo.al, FieldRelationFieldNoIntKeySource.al, FieldRelationFieldNoSourceLengths.al and
//   FieldRelationFieldNoKeyShapes.al have a source and a related table of one app (and User).
// Each test reads one field of the source and asserts three readings:
//     <cell>_reltable    Field.RelationTableNo
//     <cell>_relfield    Field.RelationFieldNo
//     <cell>_database    Database::<related table>, for a conditional relation the table of its first branch
//   The comment of each test has the first two, as RelationTableNo/RelationFieldNo.
// Read by this pull request's CI (run 49408017293) on BC 27.5, 28.5 and 29.0, the same on all three in every cell:
//   - A relation that names a table and no field reads the related table and 0, in all 46 cells that have one.
//   - A relation that names a field reads the related table and that field's number (5 cells).
//   - A conditional relation (if ... else, else if, or a single branch) reads 0/0 (4 cells).
//   Five of the cells were read before on BC 28.4 with a table of the same shape, with the same result: VendorNoField, CurrencyNoField,
//   DimSetNoField, OwnNoField and VendorNamed.
// Cells, by the name of the test FieldTable_<Group>_<Field>:
//   NoField, Control, Named   a plain relation, one to a table of this app, and relations that name a field (field 1, 2 or 3)
//   Where         where() with const, filter and field on Vendor, and const on the first key field of "Dimension Value"
//   Conditional   two tables with else, two with else if, one branch, and a table of this app in the first branch
//   Property      ValidateTableRelation = false, TestTableRelation = false, both, and NotBlank = true
//   Owner         related tables of the support app, XApp A, XApp B, Business Foundation, System Application and the platform
//   KeyShape      a source field of another type or length than the key, and keys of one to four fields
//   FlowClass     a FlowFilter (Code[20] and Code[10]) and a FlowField
//   InOwnKey      the source field is its table's whole key, also with NotBlank, or the first or second of two key fields
//   Extension     a field of a table extension of this app, on a table of this app and on Salutation (Base Application)
//   The source table's key is one Code[20] field and the source field is outside it, except in the group InOwnKey; Salutation has a Code[10] key.
// Nothing is written and no row is read but those of the Field table.
// Not measured, for a related table of another app (the four files above have more shapes within one app):
//   - a TableRelation that a table extension gives to an existing field with modify(), on a table of this app or of another app;
//   - a where() with two or more conditions, or with a filter or field condition on a key field of the related table;
//   - a conditional relation whose branches have a where() or name a field, or with three or more branches;
//   - a relation that names the other app's table with its namespace;
//   - a source type and a related key other than these pairs. Code[20] onto (Code[20]), (Code[10]), (Integer), (Code[20], Code[20]),
//     (Code[20], Text[30]), (Code[20], Integer), (Integer, Code[20], Code[20]), (Enum, Code[20], Integer) and (Enum, Code[20],
//     Integer, Integer). Code[10] onto (Code[10]), (Code[20]) and (Code[10], Code[10]). Integer onto (Integer), (Code[20]), (Integer,
//     Code[20]) and (Integer, Code[20], Code[20]). Text[30] onto (Text[30]). Text[50] onto (Code[20]);
//   - a source table with another key than one Code[20] field, (Code[20], Code[10]) and, for the extension of Salutation, one Code[10]
//     field; NotBlank on one field of a two-field key;
//   - a source field with Enabled = false or an ObsoleteState;
//   - a source or related table that is temporary, external, obsolete or Internal;
//   - a field of a table extension of this app on another table than one of this app or of Base Application (XApp A, XApp B, System
//     Application, Business Foundation, the platform), or one that relates to the table it extends;
//   - a field of a table extension of this app with a where(), a conditional relation, a FlowFilter, a FlowField or a property of the
//     group Property, or with a related key of two or more fields;
//   - a source field that another app declares, in its own table or in its table extension, with a related table of a third app;
//   - any other combination of two groups, such as a FlowFilter or FlowField with a where() or with a key of two or more fields,
//     TestTableRelation = false on a key field, or a key field onto a key of two or more fields.
//   The readings come from Record.Get on the Field table only: no RecordRef, filter or page read, and no FieldRef.Relation().
// BC versions: 27, 28, 29 by CI
table 86034 "MD RelApp Own"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; "Vendor No."; Code[20]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 86035 "MD RelApp Source"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Kind; Option)
        {
            OptionMembers = A,B;
        }
        field(10; VendorNoField; Code[20])
        {
            TableRelation = Vendor;
        }
        field(11; CurrencyNoField; Code[10])
        {
            TableRelation = Currency;
        }
        field(12; DimSetNoField; Integer)
        {
            TableRelation = "Dimension Set Entry";
        }
        field(13; OwnNoField; Code[20])
        {
            TableRelation = "MD RelApp Own";
        }
        field(14; VendorNamed; Code[20])
        {
            TableRelation = Vendor."No.";
        }
        field(15; PostCodeCity; Text[30])
        {
            TableRelation = "Post Code".City;
        }
        field(16; DimValueCode; Code[20])
        {
            TableRelation = "Dimension Value".Code;
        }
        field(17; DimensionName; Text[30])
        {
            TableRelation = Dimension.Name;
        }
        field(18; PkgOrderB; Code[10])
        {
            TableRelation = "LT Y85 Pkg Order".B;
        }
        field(20; WhereConst; Code[20])
        {
            TableRelation = Vendor where("Country/Region Code" = const('XX'));
        }
        field(21; WhereFilter; Code[20])
        {
            TableRelation = Vendor where("Country/Region Code" = filter('XX|YY'));
        }
        field(22; WhereField; Code[20])
        {
            TableRelation = Vendor where("Vendor Posting Group" = field(VendorNoField));
        }
        field(23; WhereConstTwoKeys; Code[20])
        {
            TableRelation = "Dimension Value" where("Dimension Code" = const('XX'));
        }
        field(30; CondTwoTables; Code[20])
        {
            TableRelation = if (Kind = const(A)) Vendor else Customer;
        }
        field(31; CondTwoIfs; Code[20])
        {
            TableRelation = if (Kind = const(A)) Vendor else if (Kind = const(B)) Customer;
        }
        field(32; CondOneBranch; Code[20])
        {
            TableRelation = if (Kind = const(A)) Vendor;
        }
        field(33; CondOwnAndOther; Code[20])
        {
            TableRelation = if (Kind = const(A)) "MD RelApp Own" else Vendor;
        }
        field(40; NoValidate; Code[20])
        {
            TableRelation = Vendor;
            ValidateTableRelation = false;
        }
        field(41; NoTest; Code[20])
        {
            TableRelation = Vendor;
#pragma warning disable AL0667 // the property is deprecated; it is under test
            TestTableRelation = false;
#pragma warning restore AL0667
        }
        field(42; NoValidateNoTest; Code[20])
        {
            TableRelation = Vendor;
            ValidateTableRelation = false;
#pragma warning disable AL0667 // the property is deprecated; it is under test
            TestTableRelation = false;
#pragma warning restore AL0667
        }
        field(43; NotBlankVendor; Code[20])
        {
            TableRelation = Vendor;
            NotBlank = true;
        }
        field(50; SupportRow; Code[20])
        {
            TableRelation = "ERK Code";
        }
        field(51; XAppARow; Code[20])
        {
            TableRelation = "LT LM XA Setup";
        }
        field(52; XAppATwoKeys; Code[20])
        {
            TableRelation = "LT LM XA Watch";
        }
        field(53; XAppAKeyOrder; Code[10])
        {
            TableRelation = "LT Y85 Pkg Order";
        }
        field(54; XAppBRow; Code[20])
        {
            TableRelation = "LT BW XB Master";
        }
        field(55; NoSeries; Code[20])
        {
            TableRelation = "No. Series";
        }
        field(56; LanguageCode; Code[10])
        {
            TableRelation = Language;
        }
        field(57; CompanyName; Text[30])
        {
            TableRelation = Company;
        }
        field(58; WindowsLanguageId; Integer)
        {
            TableRelation = "Windows Language";
        }
        field(60; Code10ToCode20; Code[10])
        {
            TableRelation = Vendor;
        }
        field(61; Code20ToCode10; Code[20])
        {
            TableRelation = Currency;
        }
        field(62; Text50ToCode20; Text[50])
        {
            TableRelation = Vendor;
        }
        field(63; IntegerToCode20; Integer)
        {
            TableRelation = Vendor;
        }
        field(64; Code20ToInteger; Code[20])
        {
            TableRelation = "G/L Entry";
        }
        field(65; IntegerToInteger; Integer)
        {
            TableRelation = "G/L Entry";
        }
        field(66; ToCodeCodeKey; Code[20])
        {
            TableRelation = "Dimension Value";
        }
        field(67; ToCodeTextKey; Code[20])
        {
            TableRelation = "Post Code";
        }
        field(68; CodeToThreeKeys; Code[20])
        {
            TableRelation = "Default Dimension";
        }
        field(69; IntegerToThreeKeys; Integer)
        {
            TableRelation = "Default Dimension";
        }
        field(70; CodeToEnumFirstKey; Code[20])
        {
            TableRelation = "Sales Line";
        }
        field(71; CodeToFourKeys; Code[20])
        {
            TableRelation = "Sales Comment Line";
        }
        field(80; FilterVendor; Code[20])
        {
            FieldClass = FlowFilter;
            TableRelation = Vendor;
        }
        field(81; FilterCurrency; Code[10])
        {
            FieldClass = FlowFilter;
            TableRelation = Currency;
        }
        field(82; FlowVendor; Code[20])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("MD RelApp Own"."Vendor No." where("Code" = field("No.")));
            TableRelation = Vendor;
            Editable = false;
        }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 86036 "MD RelApp Whole Key"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Vendor No."; Code[20])
        {
            TableRelation = Vendor;
        }
    }

    keys
    {
        key(PK; "Vendor No.") { Clustered = true; }
    }
}

table 86037 "MD RelApp Whole Key NB"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Vendor No."; Code[20])
        {
            TableRelation = Vendor;
            NotBlank = true;
        }
    }

    keys
    {
        key(PK; "Vendor No.") { Clustered = true; }
    }
}

table 86038 "MD RelApp Two Keys"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Vendor No."; Code[20])
        {
            TableRelation = Vendor;
        }
        field(2; "Currency Code"; Code[10])
        {
            TableRelation = Currency;
        }
    }

    keys
    {
        key(PK; "Vendor No.", "Currency Code") { Clustered = true; }
    }
}

tableextension 86039 "MD RelApp Source Ext" extends "MD RelApp Source"
{
    fields
    {
        field(86043; ExtVendor; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = Vendor;
        }
        field(86044; ExtCurrency; Code[10])
        {
            DataClassification = SystemMetadata;
            TableRelation = Currency;
        }
        field(86045; ExtOwn; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = "MD RelApp Own";
        }
    }
}

tableextension 86040 "MD RelApp Salutation Ext" extends Salutation
{
    fields
    {
        field(86046; "MD RelApp Vendor"; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = Vendor;
        }
        field(86047; "MD RelApp XApp"; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = "LT BW XB Master";
        }
        field(86048; "MD RelApp Own"; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = "MD RelApp Own";
        }
    }
}

codeunit 86041 "MD RelApp Relation Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // The Field row of one field: RelationTableNo, RelationFieldNo, and the number of the table the relation names.
    local procedure ObserveRelation(var Observer: Codeunit "Probe Observer"; Cell: Text; TableNo: Integer; FieldNo: Integer; RelatedTableNo: Integer)
    var
        FieldRec: Record Field;
    begin
        FieldRec.Get(TableNo, FieldNo);
        Observer.Observe(Cell + '_reltable', Format(FieldRec.RelationTableNo));
        Observer.Observe(Cell + '_relfield', Format(FieldRec.RelationFieldNo));
        Observer.Observe(Cell + '_database', Format(RelatedTableNo));
    end;

    // Code[20], TableRelation = Vendor (Base Application, key Code[20]). BC: 23/0.
    [Test]
    procedure FieldTable_NoField_VendorNoField()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'vendornofield', Database::"MD RelApp Source", Row.FieldNo(VendorNoField), Database::Vendor);
        Observer.Expect('vendornofield_reltable', '23');
        Observer.Expect('vendornofield_relfield', '0');
        Observer.Expect('vendornofield_database', '23');
        Observer.Verify();
    end;

    // Code[10], TableRelation = Currency (Base Application, key Code[10]). BC: 4/0.
    [Test]
    procedure FieldTable_NoField_CurrencyNoField()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'currencynofield', Database::"MD RelApp Source", Row.FieldNo(CurrencyNoField), Database::Currency);
        Observer.Expect('currencynofield_reltable', '4');
        Observer.Expect('currencynofield_relfield', '0');
        Observer.Expect('currencynofield_database', '4');
        Observer.Verify();
    end;

    // Integer, TableRelation = "Dimension Set Entry" (Base Application, key (Integer, Code[20])). BC: 480/0.
    [Test]
    procedure FieldTable_NoField_DimSetNoField()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'dimsetnofield', Database::"MD RelApp Source", Row.FieldNo(DimSetNoField), Database::"Dimension Set Entry");
        Observer.Expect('dimsetnofield_reltable', '480');
        Observer.Expect('dimsetnofield_relfield', '0');
        Observer.Expect('dimsetnofield_database', '480');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelApp Own" (this app, key Code[20]). BC: 86034/0.
    [Test]
    procedure FieldTable_Control_OwnNoField()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'ownnofield', Database::"MD RelApp Source", Row.FieldNo(OwnNoField), Database::"MD RelApp Own");
        Observer.Expect('ownnofield_reltable', '86034');
        Observer.Expect('ownnofield_relfield', '0');
        Observer.Expect('ownnofield_database', '86034');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor."No." (Base Application, key Code[20]). BC: 23/1.
    [Test]
    procedure FieldTable_Named_VendorNamed()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'vendornamed', Database::"MD RelApp Source", Row.FieldNo(VendorNamed), Database::Vendor);
        Observer.Expect('vendornamed_reltable', '23');
        Observer.Expect('vendornamed_relfield', '1');
        Observer.Expect('vendornamed_database', '23');
        Observer.Verify();
    end;

    // Text[30], TableRelation = "Post Code".City (Base Application, key (Code[20], Text[30])). BC: 225/2.
    [Test]
    procedure FieldTable_Named_PostCodeCity()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'postcodecity', Database::"MD RelApp Source", Row.FieldNo(PostCodeCity), Database::"Post Code");
        Observer.Expect('postcodecity_reltable', '225');
        Observer.Expect('postcodecity_relfield', '2');
        Observer.Expect('postcodecity_database', '225');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "Dimension Value".Code (Base Application, key (Code[20], Code[20])). BC: 349/2.
    [Test]
    procedure FieldTable_Named_DimValueCode()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'dimvaluecode', Database::"MD RelApp Source", Row.FieldNo(DimValueCode), Database::"Dimension Value");
        Observer.Expect('dimvaluecode_reltable', '349');
        Observer.Expect('dimvaluecode_relfield', '2');
        Observer.Expect('dimvaluecode_database', '349');
        Observer.Verify();
    end;

    // Text[30], TableRelation = Dimension.Name (Base Application, key Code[20]). BC: 348/2.
    [Test]
    procedure FieldTable_Named_DimensionName()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'dimensionname', Database::"MD RelApp Source", Row.FieldNo(DimensionName), Database::Dimension);
        Observer.Expect('dimensionname_reltable', '348');
        Observer.Expect('dimensionname_relfield', '2');
        Observer.Expect('dimensionname_database', '348');
        Observer.Verify();
    end;

    // Code[10], TableRelation = "LT Y85 Pkg Order".B (XApp A, key (B, A), fields 3 and 2, both Code[10]). BC: 94442/3.
    [Test]
    procedure FieldTable_Named_PkgOrderB()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'pkgorderb', Database::"MD RelApp Source", Row.FieldNo(PkgOrderB), Database::"LT Y85 Pkg Order");
        Observer.Expect('pkgorderb_reltable', '94442');
        Observer.Expect('pkgorderb_relfield', '3');
        Observer.Expect('pkgorderb_database', '94442');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor where("Country/Region Code" = const('XX')) (Base Application, key Code[20]). BC: 23/0.
    [Test]
    procedure FieldTable_Where_WhereConst()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'whereconst', Database::"MD RelApp Source", Row.FieldNo(WhereConst), Database::Vendor);
        Observer.Expect('whereconst_reltable', '23');
        Observer.Expect('whereconst_relfield', '0');
        Observer.Expect('whereconst_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor where("Country/Region Code" = filter('XX|YY')) (Base Application, key Code[20]). BC: 23/0.
    [Test]
    procedure FieldTable_Where_WhereFilter()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'wherefilter', Database::"MD RelApp Source", Row.FieldNo(WhereFilter), Database::Vendor);
        Observer.Expect('wherefilter_reltable', '23');
        Observer.Expect('wherefilter_relfield', '0');
        Observer.Expect('wherefilter_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor where("Vendor Posting Group" = field(VendorNoField)) (Base Application, key Code[20]). BC: 23/0.
    [Test]
    procedure FieldTable_Where_WhereField()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'wherefield', Database::"MD RelApp Source", Row.FieldNo(WhereField), Database::Vendor);
        Observer.Expect('wherefield_reltable', '23');
        Observer.Expect('wherefield_relfield', '0');
        Observer.Expect('wherefield_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "Dimension Value" where("Dimension Code" = const('XX')) (Base Application, key (Code[20], Code[20])). BC: 349/0.
    [Test]
    procedure FieldTable_Where_WhereConstTwoKeys()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'whereconsttwokeys', Database::"MD RelApp Source", Row.FieldNo(WhereConstTwoKeys), Database::"Dimension Value");
        Observer.Expect('whereconsttwokeys_reltable', '349');
        Observer.Expect('whereconsttwokeys_relfield', '0');
        Observer.Expect('whereconsttwokeys_database', '349');
        Observer.Verify();
    end;

    // Code[20], TableRelation = if (Kind = const(A)) Vendor else Customer. BC: 0/0.
    [Test]
    procedure FieldTable_Conditional_CondTwoTables()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'condtwotables', Database::"MD RelApp Source", Row.FieldNo(CondTwoTables), Database::Vendor);
        Observer.Expect('condtwotables_reltable', '0');
        Observer.Expect('condtwotables_relfield', '0');
        Observer.Expect('condtwotables_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = if (Kind = const(A)) Vendor else if (Kind = const(B)) Customer. BC: 0/0.
    [Test]
    procedure FieldTable_Conditional_CondTwoIfs()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'condtwoifs', Database::"MD RelApp Source", Row.FieldNo(CondTwoIfs), Database::Vendor);
        Observer.Expect('condtwoifs_reltable', '0');
        Observer.Expect('condtwoifs_relfield', '0');
        Observer.Expect('condtwoifs_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = if (Kind = const(A)) Vendor. BC: 0/0.
    [Test]
    procedure FieldTable_Conditional_CondOneBranch()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'condonebranch', Database::"MD RelApp Source", Row.FieldNo(CondOneBranch), Database::Vendor);
        Observer.Expect('condonebranch_reltable', '0');
        Observer.Expect('condonebranch_relfield', '0');
        Observer.Expect('condonebranch_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = if (Kind = const(A)) "MD RelApp Own" else Vendor. BC: 0/0.
    [Test]
    procedure FieldTable_Conditional_CondOwnAndOther()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'condownandother', Database::"MD RelApp Source", Row.FieldNo(CondOwnAndOther), Database::"MD RelApp Own");
        Observer.Expect('condownandother_reltable', '0');
        Observer.Expect('condownandother_relfield', '0');
        Observer.Expect('condownandother_database', '86034');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor (Base Application, key Code[20]); ValidateTableRelation = false. BC: 23/0.
    [Test]
    procedure FieldTable_Property_NoValidate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'novalidate', Database::"MD RelApp Source", Row.FieldNo(NoValidate), Database::Vendor);
        Observer.Expect('novalidate_reltable', '23');
        Observer.Expect('novalidate_relfield', '0');
        Observer.Expect('novalidate_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor (Base Application, key Code[20]); TestTableRelation = false. BC: 23/0.
    [Test]
    procedure FieldTable_Property_NoTest()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'notest', Database::"MD RelApp Source", Row.FieldNo(NoTest), Database::Vendor);
        Observer.Expect('notest_reltable', '23');
        Observer.Expect('notest_relfield', '0');
        Observer.Expect('notest_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor (Base Application, key Code[20]); ValidateTableRelation = false; TestTableRelation = false. BC: 23/0.
    [Test]
    procedure FieldTable_Property_NoValidateNoTest()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'novalidatenotest', Database::"MD RelApp Source", Row.FieldNo(NoValidateNoTest), Database::Vendor);
        Observer.Expect('novalidatenotest_reltable', '23');
        Observer.Expect('novalidatenotest_relfield', '0');
        Observer.Expect('novalidatenotest_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor (Base Application, key Code[20]); NotBlank = true. BC: 23/0.
    [Test]
    procedure FieldTable_Property_NotBlankVendor()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'notblankvendor', Database::"MD RelApp Source", Row.FieldNo(NotBlankVendor), Database::Vendor);
        Observer.Expect('notblankvendor_reltable', '23');
        Observer.Expect('notblankvendor_relfield', '0');
        Observer.Expect('notblankvendor_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "ERK Code" (support app, key Code[20]). BC: 92010/0.
    [Test]
    procedure FieldTable_Owner_SupportRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'supportrow', Database::"MD RelApp Source", Row.FieldNo(SupportRow), Database::"ERK Code");
        Observer.Expect('supportrow_reltable', '92010');
        Observer.Expect('supportrow_relfield', '0');
        Observer.Expect('supportrow_database', '92010');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "LT LM XA Setup" (XApp A, key Code[20]). BC: 98454/0.
    [Test]
    procedure FieldTable_Owner_XAppARow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'xapparow', Database::"MD RelApp Source", Row.FieldNo(XAppARow), Database::"LT LM XA Setup");
        Observer.Expect('xapparow_reltable', '98454');
        Observer.Expect('xapparow_relfield', '0');
        Observer.Expect('xapparow_database', '98454');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "LT LM XA Watch" (XApp A, key (Code[20], Integer)). BC: 98455/0.
    [Test]
    procedure FieldTable_Owner_XAppATwoKeys()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'xappatwokeys', Database::"MD RelApp Source", Row.FieldNo(XAppATwoKeys), Database::"LT LM XA Watch");
        Observer.Expect('xappatwokeys_reltable', '98455');
        Observer.Expect('xappatwokeys_relfield', '0');
        Observer.Expect('xappatwokeys_database', '98455');
        Observer.Verify();
    end;

    // Code[10], TableRelation = "LT Y85 Pkg Order" (XApp A, key (B, A), fields 3 and 2, both Code[10]). BC: 94442/0.
    [Test]
    procedure FieldTable_Owner_XAppAKeyOrder()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'xappakeyorder', Database::"MD RelApp Source", Row.FieldNo(XAppAKeyOrder), Database::"LT Y85 Pkg Order");
        Observer.Expect('xappakeyorder_reltable', '94442');
        Observer.Expect('xappakeyorder_relfield', '0');
        Observer.Expect('xappakeyorder_database', '94442');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "LT BW XB Master" (XApp B, key Code[20]). BC: 61110/0.
    [Test]
    procedure FieldTable_Owner_XAppBRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'xappbrow', Database::"MD RelApp Source", Row.FieldNo(XAppBRow), Database::"LT BW XB Master");
        Observer.Expect('xappbrow_reltable', '61110');
        Observer.Expect('xappbrow_relfield', '0');
        Observer.Expect('xappbrow_database', '61110');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "No. Series" (Business Foundation, key Code[20]). BC: 308/0.
    [Test]
    procedure FieldTable_Owner_NoSeries()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'noseries', Database::"MD RelApp Source", Row.FieldNo(NoSeries), Database::"No. Series");
        Observer.Expect('noseries_reltable', '308');
        Observer.Expect('noseries_relfield', '0');
        Observer.Expect('noseries_database', '308');
        Observer.Verify();
    end;

    // Code[10], TableRelation = Language (System Application, key Code[10]). BC: 8/0.
    [Test]
    procedure FieldTable_Owner_LanguageCode()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'languagecode', Database::"MD RelApp Source", Row.FieldNo(LanguageCode), Database::Language);
        Observer.Expect('languagecode_reltable', '8');
        Observer.Expect('languagecode_relfield', '0');
        Observer.Expect('languagecode_database', '8');
        Observer.Verify();
    end;

    // Text[30], TableRelation = Company (platform, key Text[30]). BC: 2000000006/0.
    [Test]
    procedure FieldTable_Owner_CompanyName()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'companyname', Database::"MD RelApp Source", Row.FieldNo(CompanyName), Database::Company);
        Observer.Expect('companyname_reltable', '2000000006');
        Observer.Expect('companyname_relfield', '0');
        Observer.Expect('companyname_database', '2000000006');
        Observer.Verify();
    end;

    // Integer, TableRelation = "Windows Language" (platform, key Integer). BC: 2000000045/0.
    [Test]
    procedure FieldTable_Owner_WindowsLanguageId()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'windowslanguageid', Database::"MD RelApp Source", Row.FieldNo(WindowsLanguageId), Database::"Windows Language");
        Observer.Expect('windowslanguageid_reltable', '2000000045');
        Observer.Expect('windowslanguageid_relfield', '0');
        Observer.Expect('windowslanguageid_database', '2000000045');
        Observer.Verify();
    end;

    // Code[10], TableRelation = Vendor (Base Application, key Code[20]). BC: 23/0.
    [Test]
    procedure FieldTable_KeyShape_Code10ToCode20()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'code10tocode20', Database::"MD RelApp Source", Row.FieldNo(Code10ToCode20), Database::Vendor);
        Observer.Expect('code10tocode20_reltable', '23');
        Observer.Expect('code10tocode20_relfield', '0');
        Observer.Expect('code10tocode20_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Currency (Base Application, key Code[10]). BC: 4/0.
    [Test]
    procedure FieldTable_KeyShape_Code20ToCode10()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'code20tocode10', Database::"MD RelApp Source", Row.FieldNo(Code20ToCode10), Database::Currency);
        Observer.Expect('code20tocode10_reltable', '4');
        Observer.Expect('code20tocode10_relfield', '0');
        Observer.Expect('code20tocode10_database', '4');
        Observer.Verify();
    end;

    // Text[50], TableRelation = Vendor (Base Application, key Code[20]). BC: 23/0.
    [Test]
    procedure FieldTable_KeyShape_Text50ToCode20()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'text50tocode20', Database::"MD RelApp Source", Row.FieldNo(Text50ToCode20), Database::Vendor);
        Observer.Expect('text50tocode20_reltable', '23');
        Observer.Expect('text50tocode20_relfield', '0');
        Observer.Expect('text50tocode20_database', '23');
        Observer.Verify();
    end;

    // Integer, TableRelation = Vendor (Base Application, key Code[20]). BC: 23/0.
    [Test]
    procedure FieldTable_KeyShape_IntegerToCode20()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'integertocode20', Database::"MD RelApp Source", Row.FieldNo(IntegerToCode20), Database::Vendor);
        Observer.Expect('integertocode20_reltable', '23');
        Observer.Expect('integertocode20_relfield', '0');
        Observer.Expect('integertocode20_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "G/L Entry" (Base Application, key Integer). BC: 17/0.
    [Test]
    procedure FieldTable_KeyShape_Code20ToInteger()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'code20tointeger', Database::"MD RelApp Source", Row.FieldNo(Code20ToInteger), Database::"G/L Entry");
        Observer.Expect('code20tointeger_reltable', '17');
        Observer.Expect('code20tointeger_relfield', '0');
        Observer.Expect('code20tointeger_database', '17');
        Observer.Verify();
    end;

    // Integer, TableRelation = "G/L Entry" (Base Application, key Integer). BC: 17/0.
    [Test]
    procedure FieldTable_KeyShape_IntegerToInteger()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'integertointeger', Database::"MD RelApp Source", Row.FieldNo(IntegerToInteger), Database::"G/L Entry");
        Observer.Expect('integertointeger_reltable', '17');
        Observer.Expect('integertointeger_relfield', '0');
        Observer.Expect('integertointeger_database', '17');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "Dimension Value" (Base Application, key (Code[20], Code[20])). BC: 349/0.
    [Test]
    procedure FieldTable_KeyShape_ToCodeCodeKey()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'tocodecodekey', Database::"MD RelApp Source", Row.FieldNo(ToCodeCodeKey), Database::"Dimension Value");
        Observer.Expect('tocodecodekey_reltable', '349');
        Observer.Expect('tocodecodekey_relfield', '0');
        Observer.Expect('tocodecodekey_database', '349');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "Post Code" (Base Application, key (Code[20], Text[30])). BC: 225/0.
    [Test]
    procedure FieldTable_KeyShape_ToCodeTextKey()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'tocodetextkey', Database::"MD RelApp Source", Row.FieldNo(ToCodeTextKey), Database::"Post Code");
        Observer.Expect('tocodetextkey_reltable', '225');
        Observer.Expect('tocodetextkey_relfield', '0');
        Observer.Expect('tocodetextkey_database', '225');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "Default Dimension" (Base Application, key (Integer, Code[20], Code[20])). BC: 352/0.
    [Test]
    procedure FieldTable_KeyShape_CodeToThreeKeys()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'codetothreekeys', Database::"MD RelApp Source", Row.FieldNo(CodeToThreeKeys), Database::"Default Dimension");
        Observer.Expect('codetothreekeys_reltable', '352');
        Observer.Expect('codetothreekeys_relfield', '0');
        Observer.Expect('codetothreekeys_database', '352');
        Observer.Verify();
    end;

    // Integer, TableRelation = "Default Dimension" (Base Application, key (Integer, Code[20], Code[20])). BC: 352/0.
    [Test]
    procedure FieldTable_KeyShape_IntegerToThreeKeys()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'integertothreekeys', Database::"MD RelApp Source", Row.FieldNo(IntegerToThreeKeys), Database::"Default Dimension");
        Observer.Expect('integertothreekeys_reltable', '352');
        Observer.Expect('integertothreekeys_relfield', '0');
        Observer.Expect('integertothreekeys_database', '352');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "Sales Line" (Base Application, key (Enum, Code[20], Integer)). BC: 37/0.
    [Test]
    procedure FieldTable_KeyShape_CodeToEnumFirstKey()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'codetoenumfirstkey', Database::"MD RelApp Source", Row.FieldNo(CodeToEnumFirstKey), Database::"Sales Line");
        Observer.Expect('codetoenumfirstkey_reltable', '37');
        Observer.Expect('codetoenumfirstkey_relfield', '0');
        Observer.Expect('codetoenumfirstkey_database', '37');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "Sales Comment Line" (Base Application, key (Enum, Code[20], Integer, Integer)). BC: 44/0.
    [Test]
    procedure FieldTable_KeyShape_CodeToFourKeys()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'codetofourkeys', Database::"MD RelApp Source", Row.FieldNo(CodeToFourKeys), Database::"Sales Comment Line");
        Observer.Expect('codetofourkeys_reltable', '44');
        Observer.Expect('codetofourkeys_relfield', '0');
        Observer.Expect('codetofourkeys_database', '44');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor (Base Application, key Code[20]); FieldClass = FlowFilter. BC: 23/0.
    [Test]
    procedure FieldTable_FlowClass_FilterVendor()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'filtervendor', Database::"MD RelApp Source", Row.FieldNo(FilterVendor), Database::Vendor);
        Observer.Expect('filtervendor_reltable', '23');
        Observer.Expect('filtervendor_relfield', '0');
        Observer.Expect('filtervendor_database', '23');
        Observer.Verify();
    end;

    // Code[10], TableRelation = Currency (Base Application, key Code[10]); FieldClass = FlowFilter. BC: 4/0.
    [Test]
    procedure FieldTable_FlowClass_FilterCurrency()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'filtercurrency', Database::"MD RelApp Source", Row.FieldNo(FilterCurrency), Database::Currency);
        Observer.Expect('filtercurrency_reltable', '4');
        Observer.Expect('filtercurrency_relfield', '0');
        Observer.Expect('filtercurrency_database', '4');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor (Base Application, key Code[20]); FieldClass = FlowField. BC: 23/0.
    [Test]
    procedure FieldTable_FlowClass_FlowVendor()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'flowvendor', Database::"MD RelApp Source", Row.FieldNo(FlowVendor), Database::Vendor);
        Observer.Expect('flowvendor_reltable', '23');
        Observer.Expect('flowvendor_relfield', '0');
        Observer.Expect('flowvendor_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor (Base Application, key Code[20]); the only field of its table's key. BC: 23/0.
    [Test]
    procedure FieldTable_InOwnKey_WholeKey()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Whole Key";
    begin
        ObserveRelation(Observer, 'wholekey', Database::"MD RelApp Whole Key", Row.FieldNo("Vendor No."), Database::Vendor);
        Observer.Expect('wholekey_reltable', '23');
        Observer.Expect('wholekey_relfield', '0');
        Observer.Expect('wholekey_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor (Base Application, key Code[20]); the only field of its table's key; NotBlank = true. BC: 23/0.
    [Test]
    procedure FieldTable_InOwnKey_WholeKeyNotBlank()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Whole Key NB";
    begin
        ObserveRelation(Observer, 'wholekeynotblank', Database::"MD RelApp Whole Key NB", Row.FieldNo("Vendor No."), Database::Vendor);
        Observer.Expect('wholekeynotblank_reltable', '23');
        Observer.Expect('wholekeynotblank_relfield', '0');
        Observer.Expect('wholekeynotblank_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor (Base Application, key Code[20]); the first field of its table's key (Code[20], Code[10]). BC: 23/0.
    [Test]
    procedure FieldTable_InOwnKey_FirstOfTwo()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Two Keys";
    begin
        ObserveRelation(Observer, 'firstoftwo', Database::"MD RelApp Two Keys", Row.FieldNo("Vendor No."), Database::Vendor);
        Observer.Expect('firstoftwo_reltable', '23');
        Observer.Expect('firstoftwo_relfield', '0');
        Observer.Expect('firstoftwo_database', '23');
        Observer.Verify();
    end;

    // Code[10], TableRelation = Currency (Base Application, key Code[10]); the second field of its table's key (Code[20], Code[10]). BC: 4/0.
    [Test]
    procedure FieldTable_InOwnKey_SecondOfTwo()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Two Keys";
    begin
        ObserveRelation(Observer, 'secondoftwo', Database::"MD RelApp Two Keys", Row.FieldNo("Currency Code"), Database::Currency);
        Observer.Expect('secondoftwo_reltable', '4');
        Observer.Expect('secondoftwo_relfield', '0');
        Observer.Expect('secondoftwo_database', '4');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor (Base Application, key Code[20]); a field of table extension 86039. BC: 23/0.
    [Test]
    procedure FieldTable_Extension_OfThisAppsTable_ExtVendor()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'extvendor', Database::"MD RelApp Source", Row.FieldNo(ExtVendor), Database::Vendor);
        Observer.Expect('extvendor_reltable', '23');
        Observer.Expect('extvendor_relfield', '0');
        Observer.Expect('extvendor_database', '23');
        Observer.Verify();
    end;

    // Code[10], TableRelation = Currency (Base Application, key Code[10]); a field of table extension 86039. BC: 4/0.
    [Test]
    procedure FieldTable_Extension_OfThisAppsTable_ExtCurrency()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'extcurrency', Database::"MD RelApp Source", Row.FieldNo(ExtCurrency), Database::Currency);
        Observer.Expect('extcurrency_reltable', '4');
        Observer.Expect('extcurrency_relfield', '0');
        Observer.Expect('extcurrency_database', '4');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelApp Own" (this app, key Code[20]); a field of table extension 86039. BC: 86034/0.
    [Test]
    procedure FieldTable_Extension_OfThisAppsTable_ExtOwn()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'extown', Database::"MD RelApp Source", Row.FieldNo(ExtOwn), Database::"MD RelApp Own");
        Observer.Expect('extown_reltable', '86034');
        Observer.Expect('extown_relfield', '0');
        Observer.Expect('extown_database', '86034');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor (Base Application, key Code[20]); a field of table extension 86040. BC: 23/0.
    [Test]
    procedure FieldTable_Extension_OfBaseAppTable_Vendor()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record Salutation;
    begin
        ObserveRelation(Observer, 'salutation_vendor', Database::Salutation, Row.FieldNo("MD RelApp Vendor"), Database::Vendor);
        Observer.Expect('salutation_vendor_reltable', '23');
        Observer.Expect('salutation_vendor_relfield', '0');
        Observer.Expect('salutation_vendor_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "LT BW XB Master" (XApp B, key Code[20]); a field of table extension 86040. BC: 61110/0.
    [Test]
    procedure FieldTable_Extension_OfBaseAppTable_XAppB()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record Salutation;
    begin
        ObserveRelation(Observer, 'salutation_xappb', Database::Salutation, Row.FieldNo("MD RelApp XApp"), Database::"LT BW XB Master");
        Observer.Expect('salutation_xappb_reltable', '61110');
        Observer.Expect('salutation_xappb_relfield', '0');
        Observer.Expect('salutation_xappb_database', '61110');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelApp Own" (this app, key Code[20]); a field of table extension 86040. BC: 86034/0.
    [Test]
    procedure FieldTable_Extension_OfBaseAppTable_Own()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record Salutation;
    begin
        ObserveRelation(Observer, 'salutation_own', Database::Salutation, Row.FieldNo("MD RelApp Own"), Database::"MD RelApp Own");
        Observer.Expect('salutation_own_reltable', '86034');
        Observer.Expect('salutation_own_relfield', '0');
        Observer.Expect('salutation_own_database', '86034');
        Observer.Verify();
    end;
}
