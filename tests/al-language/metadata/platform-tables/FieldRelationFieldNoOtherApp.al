// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tablerelation-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160, support app); own tables 86034..86038, table extensions 86039 and 86040 and test codeunit
//   86041. Related tables of other apps, only named in a TableRelation: "ERK Code" (support app), "LT LM XA Setup", "LT LM XA Watch" and
//   "LT Y85 Pkg Order" (XApp A), "LT BW XB Master" (XApp B), and tables of Microsoft's apps and the platform.
// local object: the source fields, their TableRelation and the primary keys of their tables are what the tests measure.
// Probe (AL Runner issue 10396): Field.RelationTableNo and Field.RelationFieldNo of a TableRelation that names a table of ANOTHER app and
//   no field. FieldRelationFieldNo.al, FieldRelationFieldNoIntKeySource.al, FieldRelationFieldNoSourceLengths.al and
//   FieldRelationFieldNoKeyShapes.al have a source and a related table of one app (and User).
// Observe round: every test ends with Observer.Finish(), so the tests fail on purpose and report what BC did (OBSERVE messages); the
//   assertions follow. Each test reads one field of the source and has three readings:
//     <cell>_reltable    Field.RelationTableNo
//     <cell>_relfield    Field.RelationFieldNo
//     <cell>_database    Database::<related table>, for a conditional relation the table of its first branch
//   The comment of each test has the values expected for the first two, as RelationTableNo/RelationFieldNo. _database is the object number.
// Measured on BC 28.4 (28.4.53241.56646, W1, BC on Linux) with a table of the same shape: VendorNoField 23/0, CurrencyNoField 4/0,
//   DimSetNoField 480/0, OwnNoField <own table>/0 and VendorNamed 23/1. Every other value is a PREDICTION until this pull request's CI
//   run gives the readings, and no cell has a reading of BC 27.5, 28.5 or 29.0 yet.
// Prediction, from the files above: the related table and 0 for a relation that names no field, the named field's number for one that does, and
//   0/0 for a conditional relation (if ... else), also one with a single branch.
// Cells, by the name of the test FieldTable_<Group>_<Field>:
//   NoField, Control, Named   the cells measured on BC 28.4, and four more relations that name a field which is not field 1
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
// Not measured: a TableRelation that a table extension gives to an existing field with modify(); a source field with Enabled = false or an
//   ObsoleteState; a source or related table that is temporary, external, obsolete or Internal; a source table of another app without
//   this app's extension (Item."Item Category Code" in FieldRelationFieldNo.al is one); an extension of a table of XApp A or B; FieldRef.Relation().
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

    // Code[20], TableRelation = Vendor (Base Application, key Code[20]). Measured on BC 28.4 with a table of the same shape: 23/0.
    [Test]
    procedure FieldTable_NoField_VendorNoField()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'vendornofield', Database::"MD RelApp Source", Row.FieldNo(VendorNoField), Database::Vendor);
        Observer.Finish();
    end;

    // Code[10], TableRelation = Currency (Base Application, key Code[10]). Measured on BC 28.4 with a table of the same shape: 4/0.
    [Test]
    procedure FieldTable_NoField_CurrencyNoField()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'currencynofield', Database::"MD RelApp Source", Row.FieldNo(CurrencyNoField), Database::Currency);
        Observer.Finish();
    end;

    // Integer, TableRelation = "Dimension Set Entry" (Base Application, key (Integer, Code[20])). Measured on BC 28.4 with a table of the same shape: 480/0.
    [Test]
    procedure FieldTable_NoField_DimSetNoField()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'dimsetnofield', Database::"MD RelApp Source", Row.FieldNo(DimSetNoField), Database::"Dimension Set Entry");
        Observer.Finish();
    end;

    // Code[20], TableRelation = "MD RelApp Own" (this app, key Code[20]). Measured on BC 28.4 with a table of the same shape: 86034/0.
    [Test]
    procedure FieldTable_Control_OwnNoField()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'ownnofield', Database::"MD RelApp Source", Row.FieldNo(OwnNoField), Database::"MD RelApp Own");
        Observer.Finish();
    end;

    // Code[20], TableRelation = Vendor."No." (Base Application, key Code[20]). Measured on BC 28.4 with a table of the same shape: 23/1.
    [Test]
    procedure FieldTable_Named_VendorNamed()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'vendornamed', Database::"MD RelApp Source", Row.FieldNo(VendorNamed), Database::Vendor);
        Observer.Finish();
    end;

    // Text[30], TableRelation = "Post Code".City (Base Application, key (Code[20], Text[30])). Prediction: 225/2.
    [Test]
    procedure FieldTable_Named_PostCodeCity()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'postcodecity', Database::"MD RelApp Source", Row.FieldNo(PostCodeCity), Database::"Post Code");
        Observer.Finish();
    end;

    // Code[20], TableRelation = "Dimension Value".Code (Base Application, key (Code[20], Code[20])). Prediction: 349/2.
    [Test]
    procedure FieldTable_Named_DimValueCode()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'dimvaluecode', Database::"MD RelApp Source", Row.FieldNo(DimValueCode), Database::"Dimension Value");
        Observer.Finish();
    end;

    // Text[30], TableRelation = Dimension.Name (Base Application, key Code[20]). Prediction: 348/2.
    [Test]
    procedure FieldTable_Named_DimensionName()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'dimensionname', Database::"MD RelApp Source", Row.FieldNo(DimensionName), Database::Dimension);
        Observer.Finish();
    end;

    // Code[10], TableRelation = "LT Y85 Pkg Order".B (XApp A, key (B, A), fields 3 and 2, both Code[10]). Prediction: 94442/3.
    [Test]
    procedure FieldTable_Named_PkgOrderB()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'pkgorderb', Database::"MD RelApp Source", Row.FieldNo(PkgOrderB), Database::"LT Y85 Pkg Order");
        Observer.Finish();
    end;

    // Code[20], TableRelation = Vendor where("Country/Region Code" = const('XX')) (Base Application, key Code[20]). Prediction: 23/0.
    [Test]
    procedure FieldTable_Where_WhereConst()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'whereconst', Database::"MD RelApp Source", Row.FieldNo(WhereConst), Database::Vendor);
        Observer.Finish();
    end;

    // Code[20], TableRelation = Vendor where("Country/Region Code" = filter('XX|YY')) (Base Application, key Code[20]). Prediction: 23/0.
    [Test]
    procedure FieldTable_Where_WhereFilter()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'wherefilter', Database::"MD RelApp Source", Row.FieldNo(WhereFilter), Database::Vendor);
        Observer.Finish();
    end;

    // Code[20], TableRelation = Vendor where("Vendor Posting Group" = field(VendorNoField)) (Base Application, key Code[20]). Prediction: 23/0.
    [Test]
    procedure FieldTable_Where_WhereField()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'wherefield', Database::"MD RelApp Source", Row.FieldNo(WhereField), Database::Vendor);
        Observer.Finish();
    end;

    // Code[20], TableRelation = "Dimension Value" where("Dimension Code" = const('XX')) (Base Application, key (Code[20], Code[20])). Prediction: 349/0.
    [Test]
    procedure FieldTable_Where_WhereConstTwoKeys()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'whereconsttwokeys', Database::"MD RelApp Source", Row.FieldNo(WhereConstTwoKeys), Database::"Dimension Value");
        Observer.Finish();
    end;

    // Code[20], TableRelation = if (Kind = const(A)) Vendor else Customer. Prediction: 0/0.
    [Test]
    procedure FieldTable_Conditional_CondTwoTables()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'condtwotables', Database::"MD RelApp Source", Row.FieldNo(CondTwoTables), Database::Vendor);
        Observer.Finish();
    end;

    // Code[20], TableRelation = if (Kind = const(A)) Vendor else if (Kind = const(B)) Customer. Prediction: 0/0.
    [Test]
    procedure FieldTable_Conditional_CondTwoIfs()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'condtwoifs', Database::"MD RelApp Source", Row.FieldNo(CondTwoIfs), Database::Vendor);
        Observer.Finish();
    end;

    // Code[20], TableRelation = if (Kind = const(A)) Vendor. Prediction: 0/0.
    [Test]
    procedure FieldTable_Conditional_CondOneBranch()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'condonebranch', Database::"MD RelApp Source", Row.FieldNo(CondOneBranch), Database::Vendor);
        Observer.Finish();
    end;

    // Code[20], TableRelation = if (Kind = const(A)) "MD RelApp Own" else Vendor. Prediction: 0/0.
    [Test]
    procedure FieldTable_Conditional_CondOwnAndOther()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'condownandother', Database::"MD RelApp Source", Row.FieldNo(CondOwnAndOther), Database::"MD RelApp Own");
        Observer.Finish();
    end;

    // Code[20], TableRelation = Vendor (Base Application, key Code[20]); ValidateTableRelation = false. Prediction: 23/0.
    [Test]
    procedure FieldTable_Property_NoValidate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'novalidate', Database::"MD RelApp Source", Row.FieldNo(NoValidate), Database::Vendor);
        Observer.Finish();
    end;

    // Code[20], TableRelation = Vendor (Base Application, key Code[20]); TestTableRelation = false. Prediction: 23/0.
    [Test]
    procedure FieldTable_Property_NoTest()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'notest', Database::"MD RelApp Source", Row.FieldNo(NoTest), Database::Vendor);
        Observer.Finish();
    end;

    // Code[20], TableRelation = Vendor (Base Application, key Code[20]); ValidateTableRelation = false; TestTableRelation = false. Prediction: 23/0.
    [Test]
    procedure FieldTable_Property_NoValidateNoTest()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'novalidatenotest', Database::"MD RelApp Source", Row.FieldNo(NoValidateNoTest), Database::Vendor);
        Observer.Finish();
    end;

    // Code[20], TableRelation = Vendor (Base Application, key Code[20]); NotBlank = true. Prediction: 23/0.
    [Test]
    procedure FieldTable_Property_NotBlankVendor()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'notblankvendor', Database::"MD RelApp Source", Row.FieldNo(NotBlankVendor), Database::Vendor);
        Observer.Finish();
    end;

    // Code[20], TableRelation = "ERK Code" (support app, key Code[20]). Prediction: 92010/0.
    [Test]
    procedure FieldTable_Owner_SupportRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'supportrow', Database::"MD RelApp Source", Row.FieldNo(SupportRow), Database::"ERK Code");
        Observer.Finish();
    end;

    // Code[20], TableRelation = "LT LM XA Setup" (XApp A, key Code[20]). Prediction: 98454/0.
    [Test]
    procedure FieldTable_Owner_XAppARow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'xapparow', Database::"MD RelApp Source", Row.FieldNo(XAppARow), Database::"LT LM XA Setup");
        Observer.Finish();
    end;

    // Code[20], TableRelation = "LT LM XA Watch" (XApp A, key (Code[20], Integer)). Prediction: 98455/0.
    [Test]
    procedure FieldTable_Owner_XAppATwoKeys()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'xappatwokeys', Database::"MD RelApp Source", Row.FieldNo(XAppATwoKeys), Database::"LT LM XA Watch");
        Observer.Finish();
    end;

    // Code[10], TableRelation = "LT Y85 Pkg Order" (XApp A, key (B, A), fields 3 and 2, both Code[10]). Prediction: 94442/0.
    [Test]
    procedure FieldTable_Owner_XAppAKeyOrder()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'xappakeyorder', Database::"MD RelApp Source", Row.FieldNo(XAppAKeyOrder), Database::"LT Y85 Pkg Order");
        Observer.Finish();
    end;

    // Code[20], TableRelation = "LT BW XB Master" (XApp B, key Code[20]). Prediction: 61110/0.
    [Test]
    procedure FieldTable_Owner_XAppBRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'xappbrow', Database::"MD RelApp Source", Row.FieldNo(XAppBRow), Database::"LT BW XB Master");
        Observer.Finish();
    end;

    // Code[20], TableRelation = "No. Series" (Business Foundation, key Code[20]). Prediction: 308/0.
    [Test]
    procedure FieldTable_Owner_NoSeries()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'noseries', Database::"MD RelApp Source", Row.FieldNo(NoSeries), Database::"No. Series");
        Observer.Finish();
    end;

    // Code[10], TableRelation = Language (System Application, key Code[10]). Prediction: 8/0.
    [Test]
    procedure FieldTable_Owner_LanguageCode()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'languagecode', Database::"MD RelApp Source", Row.FieldNo(LanguageCode), Database::Language);
        Observer.Finish();
    end;

    // Text[30], TableRelation = Company (platform, key Text[30]). Prediction: 2000000006/0.
    [Test]
    procedure FieldTable_Owner_CompanyName()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'companyname', Database::"MD RelApp Source", Row.FieldNo(CompanyName), Database::Company);
        Observer.Finish();
    end;

    // Integer, TableRelation = "Windows Language" (platform, key Integer). Prediction: 2000000045/0.
    [Test]
    procedure FieldTable_Owner_WindowsLanguageId()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'windowslanguageid', Database::"MD RelApp Source", Row.FieldNo(WindowsLanguageId), Database::"Windows Language");
        Observer.Finish();
    end;

    // Code[10], TableRelation = Vendor (Base Application, key Code[20]). Prediction: 23/0.
    [Test]
    procedure FieldTable_KeyShape_Code10ToCode20()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'code10tocode20', Database::"MD RelApp Source", Row.FieldNo(Code10ToCode20), Database::Vendor);
        Observer.Finish();
    end;

    // Code[20], TableRelation = Currency (Base Application, key Code[10]). Prediction: 4/0.
    [Test]
    procedure FieldTable_KeyShape_Code20ToCode10()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'code20tocode10', Database::"MD RelApp Source", Row.FieldNo(Code20ToCode10), Database::Currency);
        Observer.Finish();
    end;

    // Text[50], TableRelation = Vendor (Base Application, key Code[20]). Prediction: 23/0.
    [Test]
    procedure FieldTable_KeyShape_Text50ToCode20()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'text50tocode20', Database::"MD RelApp Source", Row.FieldNo(Text50ToCode20), Database::Vendor);
        Observer.Finish();
    end;

    // Integer, TableRelation = Vendor (Base Application, key Code[20]). Prediction: 23/0.
    [Test]
    procedure FieldTable_KeyShape_IntegerToCode20()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'integertocode20', Database::"MD RelApp Source", Row.FieldNo(IntegerToCode20), Database::Vendor);
        Observer.Finish();
    end;

    // Code[20], TableRelation = "G/L Entry" (Base Application, key Integer). Prediction: 17/0.
    [Test]
    procedure FieldTable_KeyShape_Code20ToInteger()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'code20tointeger', Database::"MD RelApp Source", Row.FieldNo(Code20ToInteger), Database::"G/L Entry");
        Observer.Finish();
    end;

    // Integer, TableRelation = "G/L Entry" (Base Application, key Integer). Prediction: 17/0.
    [Test]
    procedure FieldTable_KeyShape_IntegerToInteger()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'integertointeger', Database::"MD RelApp Source", Row.FieldNo(IntegerToInteger), Database::"G/L Entry");
        Observer.Finish();
    end;

    // Code[20], TableRelation = "Dimension Value" (Base Application, key (Code[20], Code[20])). Prediction: 349/0.
    [Test]
    procedure FieldTable_KeyShape_ToCodeCodeKey()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'tocodecodekey', Database::"MD RelApp Source", Row.FieldNo(ToCodeCodeKey), Database::"Dimension Value");
        Observer.Finish();
    end;

    // Code[20], TableRelation = "Post Code" (Base Application, key (Code[20], Text[30])). Prediction: 225/0.
    [Test]
    procedure FieldTable_KeyShape_ToCodeTextKey()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'tocodetextkey', Database::"MD RelApp Source", Row.FieldNo(ToCodeTextKey), Database::"Post Code");
        Observer.Finish();
    end;

    // Code[20], TableRelation = "Default Dimension" (Base Application, key (Integer, Code[20], Code[20])). Prediction: 352/0.
    [Test]
    procedure FieldTable_KeyShape_CodeToThreeKeys()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'codetothreekeys', Database::"MD RelApp Source", Row.FieldNo(CodeToThreeKeys), Database::"Default Dimension");
        Observer.Finish();
    end;

    // Integer, TableRelation = "Default Dimension" (Base Application, key (Integer, Code[20], Code[20])). Prediction: 352/0.
    [Test]
    procedure FieldTable_KeyShape_IntegerToThreeKeys()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'integertothreekeys', Database::"MD RelApp Source", Row.FieldNo(IntegerToThreeKeys), Database::"Default Dimension");
        Observer.Finish();
    end;

    // Code[20], TableRelation = "Sales Line" (Base Application, key (Enum, Code[20], Integer)). Prediction: 37/0.
    [Test]
    procedure FieldTable_KeyShape_CodeToEnumFirstKey()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'codetoenumfirstkey', Database::"MD RelApp Source", Row.FieldNo(CodeToEnumFirstKey), Database::"Sales Line");
        Observer.Finish();
    end;

    // Code[20], TableRelation = "Sales Comment Line" (Base Application, key (Enum, Code[20], Integer, Integer)). Prediction: 44/0.
    [Test]
    procedure FieldTable_KeyShape_CodeToFourKeys()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'codetofourkeys', Database::"MD RelApp Source", Row.FieldNo(CodeToFourKeys), Database::"Sales Comment Line");
        Observer.Finish();
    end;

    // Code[20], TableRelation = Vendor (Base Application, key Code[20]); FieldClass = FlowFilter. Prediction: 23/0.
    [Test]
    procedure FieldTable_FlowClass_FilterVendor()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'filtervendor', Database::"MD RelApp Source", Row.FieldNo(FilterVendor), Database::Vendor);
        Observer.Finish();
    end;

    // Code[10], TableRelation = Currency (Base Application, key Code[10]); FieldClass = FlowFilter. Prediction: 4/0.
    [Test]
    procedure FieldTable_FlowClass_FilterCurrency()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'filtercurrency', Database::"MD RelApp Source", Row.FieldNo(FilterCurrency), Database::Currency);
        Observer.Finish();
    end;

    // Code[20], TableRelation = Vendor (Base Application, key Code[20]); FieldClass = FlowField. Prediction: 23/0.
    [Test]
    procedure FieldTable_FlowClass_FlowVendor()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'flowvendor', Database::"MD RelApp Source", Row.FieldNo(FlowVendor), Database::Vendor);
        Observer.Finish();
    end;

    // Code[20], TableRelation = Vendor (Base Application, key Code[20]); the only field of its table's key. Prediction: 23/0.
    [Test]
    procedure FieldTable_InOwnKey_WholeKey()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Whole Key";
    begin
        ObserveRelation(Observer, 'wholekey', Database::"MD RelApp Whole Key", Row.FieldNo("Vendor No."), Database::Vendor);
        Observer.Finish();
    end;

    // Code[20], TableRelation = Vendor (Base Application, key Code[20]); the only field of its table's key; NotBlank = true. Prediction: 23/0.
    [Test]
    procedure FieldTable_InOwnKey_WholeKeyNotBlank()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Whole Key NB";
    begin
        ObserveRelation(Observer, 'wholekeynotblank', Database::"MD RelApp Whole Key NB", Row.FieldNo("Vendor No."), Database::Vendor);
        Observer.Finish();
    end;

    // Code[20], TableRelation = Vendor (Base Application, key Code[20]); the first field of its table's key (Code[20], Code[10]). Prediction: 23/0.
    [Test]
    procedure FieldTable_InOwnKey_FirstOfTwo()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Two Keys";
    begin
        ObserveRelation(Observer, 'firstoftwo', Database::"MD RelApp Two Keys", Row.FieldNo("Vendor No."), Database::Vendor);
        Observer.Finish();
    end;

    // Code[10], TableRelation = Currency (Base Application, key Code[10]); the second field of its table's key (Code[20], Code[10]). Prediction: 4/0.
    [Test]
    procedure FieldTable_InOwnKey_SecondOfTwo()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Two Keys";
    begin
        ObserveRelation(Observer, 'secondoftwo', Database::"MD RelApp Two Keys", Row.FieldNo("Currency Code"), Database::Currency);
        Observer.Finish();
    end;

    // Code[20], TableRelation = Vendor (Base Application, key Code[20]); a field of table extension 86039. Prediction: 23/0.
    [Test]
    procedure FieldTable_Extension_OfThisAppsTable_ExtVendor()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'extvendor', Database::"MD RelApp Source", Row.FieldNo(ExtVendor), Database::Vendor);
        Observer.Finish();
    end;

    // Code[10], TableRelation = Currency (Base Application, key Code[10]); a field of table extension 86039. Prediction: 4/0.
    [Test]
    procedure FieldTable_Extension_OfThisAppsTable_ExtCurrency()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'extcurrency', Database::"MD RelApp Source", Row.FieldNo(ExtCurrency), Database::Currency);
        Observer.Finish();
    end;

    // Code[20], TableRelation = "MD RelApp Own" (this app, key Code[20]); a field of table extension 86039. Prediction: 86034/0.
    [Test]
    procedure FieldTable_Extension_OfThisAppsTable_ExtOwn()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelApp Source";
    begin
        ObserveRelation(Observer, 'extown', Database::"MD RelApp Source", Row.FieldNo(ExtOwn), Database::"MD RelApp Own");
        Observer.Finish();
    end;

    // Code[20], TableRelation = Vendor (Base Application, key Code[20]); a field of table extension 86040. Prediction: 23/0.
    [Test]
    procedure FieldTable_Extension_OfBaseAppTable_Vendor()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record Salutation;
    begin
        ObserveRelation(Observer, 'salutation_vendor', Database::Salutation, Row.FieldNo("MD RelApp Vendor"), Database::Vendor);
        Observer.Finish();
    end;

    // Code[20], TableRelation = "LT BW XB Master" (XApp B, key Code[20]); a field of table extension 86040. Prediction: 61110/0.
    [Test]
    procedure FieldTable_Extension_OfBaseAppTable_XAppB()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record Salutation;
    begin
        ObserveRelation(Observer, 'salutation_xappb', Database::Salutation, Row.FieldNo("MD RelApp XApp"), Database::"LT BW XB Master");
        Observer.Finish();
    end;

    // Code[20], TableRelation = "MD RelApp Own" (this app, key Code[20]); a field of table extension 86040. Prediction: 86034/0.
    [Test]
    procedure FieldTable_Extension_OfBaseAppTable_Own()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record Salutation;
    begin
        ObserveRelation(Observer, 'salutation_own', Database::Salutation, Row.FieldNo("MD RelApp Own"), Database::"MD RelApp Own");
        Observer.Finish();
    end;
}
