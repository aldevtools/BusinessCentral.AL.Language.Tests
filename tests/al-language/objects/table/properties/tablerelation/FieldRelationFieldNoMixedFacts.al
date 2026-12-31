// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tablerelation-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160, support app); related tables keyed by one field: "MD RelFam Target" (88340, Code[20],
//   FieldRelationFieldNoFamilies.al), and of XApp A "MD RelFam XA Target" (79962, Code[20], RelationFamiliesXa.al), "REC TRS K Code50 Tgt" and
//   "REC TRS K Code10 Tgt" (50333, Code[50], and 50331, Code[10], TrsXaKeys.al); the platform's Company table.
// Object ids: tables 51143..51200, enum 51201, codeunit 51201.
// local object: the source fields, their TableRelation, the key and the TableType of the source tables are what the tests measure.
// Probe (AL Runner issue 10396): Field.RelationTableNo and Field.RelationFieldNo of a TableRelation that names a table and no field, when facts
//   that are measured one by one come together: the length of the field, a where(), the app and the key type of the related table and a temporary source table;
//   and a field inside a key of one to five fields of other types, at each place, with NotBlank.
// Each test reads the fields with Record.Get on the Field table and gives RelationTableNo/RelationFieldNo; "no row": Get found none.
// Every cell reads the related table and 0.
// Measured by CI run 52935576404 on BC 27.5, 28.5 and 29.0: every cell reads as expected, alike on each version.
// Cells (200), by the name of the test:
//   The end of a name gives the related table: Own (this app) or Oth (XApp A) with a Code[20] key; Own50, Oth50: Code[50]; Own10, Oth10: Code[10].
//   FieldTable_Normal_*, FieldTable_Temporary_*   a field outside the key, every combination of Code[50], Code[20], Code[10] and Text[30], the six
//                 related tables, and no where(), one const or one filter; and Text[30] onto Company.
//   FieldTable_Key_<Place>_*   a Code[10] field with NotBlank in the key. C50: Code[50], without NotBlank but for NB. Tmp: the source table is
//                 temporary. FieldTable_Key_Comp_*: Text[30] onto Company.
// Nothing is written and no row is read but those of the Field table.
// Not measured: a where() on a field inside the key; Internal or obsolete related tables, FlowFields and modify() in these combinations; a related
//   table with a key of two or more fields.
// BC versions: 27, 28, 29 by CI

table 51143 "MD RelMix Target 50"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[50]) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 51144 "MD RelMix Target 10"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 51145 "MD RelMix Normal"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(10; Code50OwnPlain; Code[50])
        {
            TableRelation = "MD RelFam Target";
        }
        field(11; Code50OwnConst; Code[50])
        {
            TableRelation = "MD RelFam Target" where(F1 = const('A'));
        }
        field(12; Code50OwnFilter; Code[50])
        {
            TableRelation = "MD RelFam Target" where(F1 = filter('A|B'));
        }
        field(13; Code50OthPlain; Code[50])
        {
            TableRelation = "MD RelFam XA Target";
        }
        field(14; Code50OthConst; Code[50])
        {
            TableRelation = "MD RelFam XA Target" where(F1 = const('A'));
        }
        field(15; Code50OthFilter; Code[50])
        {
            TableRelation = "MD RelFam XA Target" where(F1 = filter('A|B'));
        }
        field(16; Code50Own50Plain; Code[50])
        {
            TableRelation = "MD RelMix Target 50";
        }
        field(17; Code50Own50Const; Code[50])
        {
            TableRelation = "MD RelMix Target 50" where(Name = const('A'));
        }
        field(18; Code50Own50Filter; Code[50])
        {
            TableRelation = "MD RelMix Target 50" where(Name = filter('A|B'));
        }
        field(19; Code50Oth50Plain; Code[50])
        {
            TableRelation = "REC TRS K Code50 Tgt";
        }
        field(20; Code50Oth50Const; Code[50])
        {
            TableRelation = "REC TRS K Code50 Tgt" where(Name = const('A'));
        }
        field(21; Code50Oth50Filter; Code[50])
        {
            TableRelation = "REC TRS K Code50 Tgt" where(Name = filter('A|B'));
        }
        field(22; Code50Own10Plain; Code[50])
        {
            TableRelation = "MD RelMix Target 10";
        }
        field(23; Code50Own10Const; Code[50])
        {
            TableRelation = "MD RelMix Target 10" where(Name = const('A'));
        }
        field(24; Code50Own10Filter; Code[50])
        {
            TableRelation = "MD RelMix Target 10" where(Name = filter('A|B'));
        }
        field(25; Code50Oth10Plain; Code[50])
        {
            TableRelation = "REC TRS K Code10 Tgt";
        }
        field(26; Code50Oth10Const; Code[50])
        {
            TableRelation = "REC TRS K Code10 Tgt" where(Name = const('A'));
        }
        field(27; Code50Oth10Filter; Code[50])
        {
            TableRelation = "REC TRS K Code10 Tgt" where(Name = filter('A|B'));
        }
        field(28; Code20OwnPlain; Code[20])
        {
            TableRelation = "MD RelFam Target";
        }
        field(29; Code20OwnConst; Code[20])
        {
            TableRelation = "MD RelFam Target" where(F1 = const('A'));
        }
        field(30; Code20OwnFilter; Code[20])
        {
            TableRelation = "MD RelFam Target" where(F1 = filter('A|B'));
        }
        field(31; Code20OthPlain; Code[20])
        {
            TableRelation = "MD RelFam XA Target";
        }
        field(32; Code20OthConst; Code[20])
        {
            TableRelation = "MD RelFam XA Target" where(F1 = const('A'));
        }
        field(33; Code20OthFilter; Code[20])
        {
            TableRelation = "MD RelFam XA Target" where(F1 = filter('A|B'));
        }
        field(34; Code20Own50Plain; Code[20])
        {
            TableRelation = "MD RelMix Target 50";
        }
        field(35; Code20Own50Const; Code[20])
        {
            TableRelation = "MD RelMix Target 50" where(Name = const('A'));
        }
        field(36; Code20Own50Filter; Code[20])
        {
            TableRelation = "MD RelMix Target 50" where(Name = filter('A|B'));
        }
        field(37; Code20Oth50Plain; Code[20])
        {
            TableRelation = "REC TRS K Code50 Tgt";
        }
        field(38; Code20Oth50Const; Code[20])
        {
            TableRelation = "REC TRS K Code50 Tgt" where(Name = const('A'));
        }
        field(39; Code20Oth50Filter; Code[20])
        {
            TableRelation = "REC TRS K Code50 Tgt" where(Name = filter('A|B'));
        }
        field(40; Code20Own10Plain; Code[20])
        {
            TableRelation = "MD RelMix Target 10";
        }
        field(41; Code20Own10Const; Code[20])
        {
            TableRelation = "MD RelMix Target 10" where(Name = const('A'));
        }
        field(42; Code20Own10Filter; Code[20])
        {
            TableRelation = "MD RelMix Target 10" where(Name = filter('A|B'));
        }
        field(43; Code20Oth10Plain; Code[20])
        {
            TableRelation = "REC TRS K Code10 Tgt";
        }
        field(44; Code20Oth10Const; Code[20])
        {
            TableRelation = "REC TRS K Code10 Tgt" where(Name = const('A'));
        }
        field(45; Code20Oth10Filter; Code[20])
        {
            TableRelation = "REC TRS K Code10 Tgt" where(Name = filter('A|B'));
        }
        field(46; Code10OwnPlain; Code[10])
        {
            TableRelation = "MD RelFam Target";
        }
        field(47; Code10OwnConst; Code[10])
        {
            TableRelation = "MD RelFam Target" where(F1 = const('A'));
        }
        field(48; Code10OwnFilter; Code[10])
        {
            TableRelation = "MD RelFam Target" where(F1 = filter('A|B'));
        }
        field(49; Code10OthPlain; Code[10])
        {
            TableRelation = "MD RelFam XA Target";
        }
        field(50; Code10OthConst; Code[10])
        {
            TableRelation = "MD RelFam XA Target" where(F1 = const('A'));
        }
        field(51; Code10OthFilter; Code[10])
        {
            TableRelation = "MD RelFam XA Target" where(F1 = filter('A|B'));
        }
        field(52; Code10Own50Plain; Code[10])
        {
            TableRelation = "MD RelMix Target 50";
        }
        field(53; Code10Own50Const; Code[10])
        {
            TableRelation = "MD RelMix Target 50" where(Name = const('A'));
        }
        field(54; Code10Own50Filter; Code[10])
        {
            TableRelation = "MD RelMix Target 50" where(Name = filter('A|B'));
        }
        field(55; Code10Oth50Plain; Code[10])
        {
            TableRelation = "REC TRS K Code50 Tgt";
        }
        field(56; Code10Oth50Const; Code[10])
        {
            TableRelation = "REC TRS K Code50 Tgt" where(Name = const('A'));
        }
        field(57; Code10Oth50Filter; Code[10])
        {
            TableRelation = "REC TRS K Code50 Tgt" where(Name = filter('A|B'));
        }
        field(58; Code10Own10Plain; Code[10])
        {
            TableRelation = "MD RelMix Target 10";
        }
        field(59; Code10Own10Const; Code[10])
        {
            TableRelation = "MD RelMix Target 10" where(Name = const('A'));
        }
        field(60; Code10Own10Filter; Code[10])
        {
            TableRelation = "MD RelMix Target 10" where(Name = filter('A|B'));
        }
        field(61; Code10Oth10Plain; Code[10])
        {
            TableRelation = "REC TRS K Code10 Tgt";
        }
        field(62; Code10Oth10Const; Code[10])
        {
            TableRelation = "REC TRS K Code10 Tgt" where(Name = const('A'));
        }
        field(63; Code10Oth10Filter; Code[10])
        {
            TableRelation = "REC TRS K Code10 Tgt" where(Name = filter('A|B'));
        }
        field(64; Text30OwnPlain; Text[30])
        {
            TableRelation = "MD RelFam Target";
        }
        field(65; Text30OwnConst; Text[30])
        {
            TableRelation = "MD RelFam Target" where(F1 = const('A'));
        }
        field(66; Text30OwnFilter; Text[30])
        {
            TableRelation = "MD RelFam Target" where(F1 = filter('A|B'));
        }
        field(67; Text30OthPlain; Text[30])
        {
            TableRelation = "MD RelFam XA Target";
        }
        field(68; Text30OthConst; Text[30])
        {
            TableRelation = "MD RelFam XA Target" where(F1 = const('A'));
        }
        field(69; Text30OthFilter; Text[30])
        {
            TableRelation = "MD RelFam XA Target" where(F1 = filter('A|B'));
        }
        field(70; Text30Own50Plain; Text[30])
        {
            TableRelation = "MD RelMix Target 50";
        }
        field(71; Text30Own50Const; Text[30])
        {
            TableRelation = "MD RelMix Target 50" where(Name = const('A'));
        }
        field(72; Text30Own50Filter; Text[30])
        {
            TableRelation = "MD RelMix Target 50" where(Name = filter('A|B'));
        }
        field(73; Text30Oth50Plain; Text[30])
        {
            TableRelation = "REC TRS K Code50 Tgt";
        }
        field(74; Text30Oth50Const; Text[30])
        {
            TableRelation = "REC TRS K Code50 Tgt" where(Name = const('A'));
        }
        field(75; Text30Oth50Filter; Text[30])
        {
            TableRelation = "REC TRS K Code50 Tgt" where(Name = filter('A|B'));
        }
        field(76; Text30Own10Plain; Text[30])
        {
            TableRelation = "MD RelMix Target 10";
        }
        field(77; Text30Own10Const; Text[30])
        {
            TableRelation = "MD RelMix Target 10" where(Name = const('A'));
        }
        field(78; Text30Own10Filter; Text[30])
        {
            TableRelation = "MD RelMix Target 10" where(Name = filter('A|B'));
        }
        field(79; Text30Oth10Plain; Text[30])
        {
            TableRelation = "REC TRS K Code10 Tgt";
        }
        field(80; Text30Oth10Const; Text[30])
        {
            TableRelation = "REC TRS K Code10 Tgt" where(Name = const('A'));
        }
        field(81; Text30Oth10Filter; Text[30])
        {
            TableRelation = "REC TRS K Code10 Tgt" where(Name = filter('A|B'));
        }
        field(82; CompanyPlain; Text[30])
        {
            TableRelation = Company;
        }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

table 51146 "MD RelMix Temporary"
{
    DataClassification = SystemMetadata;
    TableType = Temporary;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(10; Code50OwnPlain; Code[50])
        {
            TableRelation = "MD RelFam Target";
        }
        field(11; Code50OwnConst; Code[50])
        {
            TableRelation = "MD RelFam Target" where(F1 = const('A'));
        }
        field(12; Code50OwnFilter; Code[50])
        {
            TableRelation = "MD RelFam Target" where(F1 = filter('A|B'));
        }
        field(13; Code50OthPlain; Code[50])
        {
            TableRelation = "MD RelFam XA Target";
        }
        field(14; Code50OthConst; Code[50])
        {
            TableRelation = "MD RelFam XA Target" where(F1 = const('A'));
        }
        field(15; Code50OthFilter; Code[50])
        {
            TableRelation = "MD RelFam XA Target" where(F1 = filter('A|B'));
        }
        field(16; Code50Own50Plain; Code[50])
        {
            TableRelation = "MD RelMix Target 50";
        }
        field(17; Code50Own50Const; Code[50])
        {
            TableRelation = "MD RelMix Target 50" where(Name = const('A'));
        }
        field(18; Code50Own50Filter; Code[50])
        {
            TableRelation = "MD RelMix Target 50" where(Name = filter('A|B'));
        }
        field(19; Code50Oth50Plain; Code[50])
        {
            TableRelation = "REC TRS K Code50 Tgt";
        }
        field(20; Code50Oth50Const; Code[50])
        {
            TableRelation = "REC TRS K Code50 Tgt" where(Name = const('A'));
        }
        field(21; Code50Oth50Filter; Code[50])
        {
            TableRelation = "REC TRS K Code50 Tgt" where(Name = filter('A|B'));
        }
        field(22; Code50Own10Plain; Code[50])
        {
            TableRelation = "MD RelMix Target 10";
        }
        field(23; Code50Own10Const; Code[50])
        {
            TableRelation = "MD RelMix Target 10" where(Name = const('A'));
        }
        field(24; Code50Own10Filter; Code[50])
        {
            TableRelation = "MD RelMix Target 10" where(Name = filter('A|B'));
        }
        field(25; Code50Oth10Plain; Code[50])
        {
            TableRelation = "REC TRS K Code10 Tgt";
        }
        field(26; Code50Oth10Const; Code[50])
        {
            TableRelation = "REC TRS K Code10 Tgt" where(Name = const('A'));
        }
        field(27; Code50Oth10Filter; Code[50])
        {
            TableRelation = "REC TRS K Code10 Tgt" where(Name = filter('A|B'));
        }
        field(28; Code20OwnPlain; Code[20])
        {
            TableRelation = "MD RelFam Target";
        }
        field(29; Code20OwnConst; Code[20])
        {
            TableRelation = "MD RelFam Target" where(F1 = const('A'));
        }
        field(30; Code20OwnFilter; Code[20])
        {
            TableRelation = "MD RelFam Target" where(F1 = filter('A|B'));
        }
        field(31; Code20OthPlain; Code[20])
        {
            TableRelation = "MD RelFam XA Target";
        }
        field(32; Code20OthConst; Code[20])
        {
            TableRelation = "MD RelFam XA Target" where(F1 = const('A'));
        }
        field(33; Code20OthFilter; Code[20])
        {
            TableRelation = "MD RelFam XA Target" where(F1 = filter('A|B'));
        }
        field(34; Code20Own50Plain; Code[20])
        {
            TableRelation = "MD RelMix Target 50";
        }
        field(35; Code20Own50Const; Code[20])
        {
            TableRelation = "MD RelMix Target 50" where(Name = const('A'));
        }
        field(36; Code20Own50Filter; Code[20])
        {
            TableRelation = "MD RelMix Target 50" where(Name = filter('A|B'));
        }
        field(37; Code20Oth50Plain; Code[20])
        {
            TableRelation = "REC TRS K Code50 Tgt";
        }
        field(38; Code20Oth50Const; Code[20])
        {
            TableRelation = "REC TRS K Code50 Tgt" where(Name = const('A'));
        }
        field(39; Code20Oth50Filter; Code[20])
        {
            TableRelation = "REC TRS K Code50 Tgt" where(Name = filter('A|B'));
        }
        field(40; Code20Own10Plain; Code[20])
        {
            TableRelation = "MD RelMix Target 10";
        }
        field(41; Code20Own10Const; Code[20])
        {
            TableRelation = "MD RelMix Target 10" where(Name = const('A'));
        }
        field(42; Code20Own10Filter; Code[20])
        {
            TableRelation = "MD RelMix Target 10" where(Name = filter('A|B'));
        }
        field(43; Code20Oth10Plain; Code[20])
        {
            TableRelation = "REC TRS K Code10 Tgt";
        }
        field(44; Code20Oth10Const; Code[20])
        {
            TableRelation = "REC TRS K Code10 Tgt" where(Name = const('A'));
        }
        field(45; Code20Oth10Filter; Code[20])
        {
            TableRelation = "REC TRS K Code10 Tgt" where(Name = filter('A|B'));
        }
        field(46; Code10OwnPlain; Code[10])
        {
            TableRelation = "MD RelFam Target";
        }
        field(47; Code10OwnConst; Code[10])
        {
            TableRelation = "MD RelFam Target" where(F1 = const('A'));
        }
        field(48; Code10OwnFilter; Code[10])
        {
            TableRelation = "MD RelFam Target" where(F1 = filter('A|B'));
        }
        field(49; Code10OthPlain; Code[10])
        {
            TableRelation = "MD RelFam XA Target";
        }
        field(50; Code10OthConst; Code[10])
        {
            TableRelation = "MD RelFam XA Target" where(F1 = const('A'));
        }
        field(51; Code10OthFilter; Code[10])
        {
            TableRelation = "MD RelFam XA Target" where(F1 = filter('A|B'));
        }
        field(52; Code10Own50Plain; Code[10])
        {
            TableRelation = "MD RelMix Target 50";
        }
        field(53; Code10Own50Const; Code[10])
        {
            TableRelation = "MD RelMix Target 50" where(Name = const('A'));
        }
        field(54; Code10Own50Filter; Code[10])
        {
            TableRelation = "MD RelMix Target 50" where(Name = filter('A|B'));
        }
        field(55; Code10Oth50Plain; Code[10])
        {
            TableRelation = "REC TRS K Code50 Tgt";
        }
        field(56; Code10Oth50Const; Code[10])
        {
            TableRelation = "REC TRS K Code50 Tgt" where(Name = const('A'));
        }
        field(57; Code10Oth50Filter; Code[10])
        {
            TableRelation = "REC TRS K Code50 Tgt" where(Name = filter('A|B'));
        }
        field(58; Code10Own10Plain; Code[10])
        {
            TableRelation = "MD RelMix Target 10";
        }
        field(59; Code10Own10Const; Code[10])
        {
            TableRelation = "MD RelMix Target 10" where(Name = const('A'));
        }
        field(60; Code10Own10Filter; Code[10])
        {
            TableRelation = "MD RelMix Target 10" where(Name = filter('A|B'));
        }
        field(61; Code10Oth10Plain; Code[10])
        {
            TableRelation = "REC TRS K Code10 Tgt";
        }
        field(62; Code10Oth10Const; Code[10])
        {
            TableRelation = "REC TRS K Code10 Tgt" where(Name = const('A'));
        }
        field(63; Code10Oth10Filter; Code[10])
        {
            TableRelation = "REC TRS K Code10 Tgt" where(Name = filter('A|B'));
        }
        field(64; Text30OwnPlain; Text[30])
        {
            TableRelation = "MD RelFam Target";
        }
        field(65; Text30OwnConst; Text[30])
        {
            TableRelation = "MD RelFam Target" where(F1 = const('A'));
        }
        field(66; Text30OwnFilter; Text[30])
        {
            TableRelation = "MD RelFam Target" where(F1 = filter('A|B'));
        }
        field(67; Text30OthPlain; Text[30])
        {
            TableRelation = "MD RelFam XA Target";
        }
        field(68; Text30OthConst; Text[30])
        {
            TableRelation = "MD RelFam XA Target" where(F1 = const('A'));
        }
        field(69; Text30OthFilter; Text[30])
        {
            TableRelation = "MD RelFam XA Target" where(F1 = filter('A|B'));
        }
        field(70; Text30Own50Plain; Text[30])
        {
            TableRelation = "MD RelMix Target 50";
        }
        field(71; Text30Own50Const; Text[30])
        {
            TableRelation = "MD RelMix Target 50" where(Name = const('A'));
        }
        field(72; Text30Own50Filter; Text[30])
        {
            TableRelation = "MD RelMix Target 50" where(Name = filter('A|B'));
        }
        field(73; Text30Oth50Plain; Text[30])
        {
            TableRelation = "REC TRS K Code50 Tgt";
        }
        field(74; Text30Oth50Const; Text[30])
        {
            TableRelation = "REC TRS K Code50 Tgt" where(Name = const('A'));
        }
        field(75; Text30Oth50Filter; Text[30])
        {
            TableRelation = "REC TRS K Code50 Tgt" where(Name = filter('A|B'));
        }
        field(76; Text30Own10Plain; Text[30])
        {
            TableRelation = "MD RelMix Target 10";
        }
        field(77; Text30Own10Const; Text[30])
        {
            TableRelation = "MD RelMix Target 10" where(Name = const('A'));
        }
        field(78; Text30Own10Filter; Text[30])
        {
            TableRelation = "MD RelMix Target 10" where(Name = filter('A|B'));
        }
        field(79; Text30Oth10Plain; Text[30])
        {
            TableRelation = "REC TRS K Code10 Tgt";
        }
        field(80; Text30Oth10Const; Text[30])
        {
            TableRelation = "REC TRS K Code10 Tgt" where(Name = const('A'));
        }
        field(81; Text30Oth10Filter; Text[30])
        {
            TableRelation = "REC TRS K Code10 Tgt" where(Name = filter('A|B'));
        }
        field(82; CompanyPlain; Text[30])
        {
            TableRelation = Company;
        }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

table 51147 "MD RelMix Whole Own"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Related; Code[10])
        {
            NotBlank = true;
            TableRelation = "MD RelFam Target";
        }
    }

    keys
    {
        key(PK; Related) { Clustered = true; }
    }
}

table 51148 "MD RelMix SecondOfTwo Own"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Integer) { }
        field(2; Related; Code[10])
        {
            NotBlank = true;
            TableRelation = "MD RelFam Target";
        }
    }

    keys
    {
        key(PK; K1, Related) { Clustered = true; }
    }
}

table 51149 "MD RelMix SecondAfterEnum Own"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Enum "MD RelMix Kind") { }
        field(2; Related; Code[10])
        {
            NotBlank = true;
            TableRelation = "MD RelFam Target";
        }
    }

    keys
    {
        key(PK; K1, Related) { Clustered = true; }
    }
}

table 51150 "MD RelMix LastOfThree Own"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Guid) { }
        field(2; K2; Text[50]) { }
        field(3; Related; Code[10])
        {
            NotBlank = true;
            TableRelation = "MD RelFam Target";
        }
    }

    keys
    {
        key(PK; K1, K2, Related) { Clustered = true; }
    }
}

table 51151 "MD RelMix LastOfFour Own"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Date) { }
        field(2; K2; Boolean) { }
        field(3; K3; Integer) { }
        field(4; Related; Code[10])
        {
            NotBlank = true;
            TableRelation = "MD RelFam Target";
        }
    }

    keys
    {
        key(PK; K1, K2, K3, Related) { Clustered = true; }
    }
}

table 51152 "MD RelMix LastOfFive Own"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Option)
        {
            OptionMembers = " ",One,Two;
        }
        field(2; K2; Code[20]) { }
        field(3; K3; BigInteger) { }
        field(4; K4; DateTime) { }
        field(5; Related; Code[10])
        {
            NotBlank = true;
            TableRelation = "MD RelFam Target";
        }
    }

    keys
    {
        key(PK; K1, K2, K3, K4, Related) { Clustered = true; }
    }
}

table 51153 "MD RelMix FirstOfTwo Own"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Related; Code[10])
        {
            NotBlank = true;
            TableRelation = "MD RelFam Target";
        }
        field(2; K2; Enum "MD RelMix Kind") { }
    }

    keys
    {
        key(PK; Related, K2) { Clustered = true; }
    }
}

table 51154 "MD RelMix FirstOfFour Own"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Related; Code[10])
        {
            NotBlank = true;
            TableRelation = "MD RelFam Target";
        }
        field(2; K2; Date) { }
        field(3; K3; Text[50]) { }
        field(4; K4; Boolean) { }
    }

    keys
    {
        key(PK; Related, K2, K3, K4) { Clustered = true; }
    }
}

table 51155 "MD RelMix MidOfThree Own"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Integer) { }
        field(2; Related; Code[10])
        {
            NotBlank = true;
            TableRelation = "MD RelFam Target";
        }
        field(3; K3; Enum "MD RelMix Kind") { }
    }

    keys
    {
        key(PK; K1, Related, K3) { Clustered = true; }
    }
}

table 51156 "MD RelMix SecondOfFour Own"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Text[50]) { }
        field(2; Related; Code[10])
        {
            NotBlank = true;
            TableRelation = "MD RelFam Target";
        }
        field(3; K3; Guid) { }
        field(4; K4; Option)
        {
            OptionMembers = " ",One,Two;
        }
    }

    keys
    {
        key(PK; K1, Related, K3, K4) { Clustered = true; }
    }
}

table 51157 "MD RelMix LastOfFour Tmp Own"
{
    DataClassification = SystemMetadata;
    TableType = Temporary;

    fields
    {
        field(1; K1; Date) { }
        field(2; K2; Boolean) { }
        field(3; K3; Integer) { }
        field(4; Related; Code[10])
        {
            NotBlank = true;
            TableRelation = "MD RelFam Target";
        }
    }

    keys
    {
        key(PK; K1, K2, K3, Related) { Clustered = true; }
    }
}

table 51158 "MD RelMix Whole Oth"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Related; Code[10])
        {
            NotBlank = true;
            TableRelation = "MD RelFam XA Target";
        }
    }

    keys
    {
        key(PK; Related) { Clustered = true; }
    }
}

table 51159 "MD RelMix SecondOfTwo Oth"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Integer) { }
        field(2; Related; Code[10])
        {
            NotBlank = true;
            TableRelation = "MD RelFam XA Target";
        }
    }

    keys
    {
        key(PK; K1, Related) { Clustered = true; }
    }
}

table 51160 "MD RelMix SecondAfterEnum Oth"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Enum "MD RelMix Kind") { }
        field(2; Related; Code[10])
        {
            NotBlank = true;
            TableRelation = "MD RelFam XA Target";
        }
    }

    keys
    {
        key(PK; K1, Related) { Clustered = true; }
    }
}

table 51161 "MD RelMix LastOfThree Oth"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Guid) { }
        field(2; K2; Text[50]) { }
        field(3; Related; Code[10])
        {
            NotBlank = true;
            TableRelation = "MD RelFam XA Target";
        }
    }

    keys
    {
        key(PK; K1, K2, Related) { Clustered = true; }
    }
}

table 51162 "MD RelMix LastOfFour Oth"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Date) { }
        field(2; K2; Boolean) { }
        field(3; K3; Integer) { }
        field(4; Related; Code[10])
        {
            NotBlank = true;
            TableRelation = "MD RelFam XA Target";
        }
    }

    keys
    {
        key(PK; K1, K2, K3, Related) { Clustered = true; }
    }
}

table 51163 "MD RelMix LastOfFive Oth"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Option)
        {
            OptionMembers = " ",One,Two;
        }
        field(2; K2; Code[20]) { }
        field(3; K3; BigInteger) { }
        field(4; K4; DateTime) { }
        field(5; Related; Code[10])
        {
            NotBlank = true;
            TableRelation = "MD RelFam XA Target";
        }
    }

    keys
    {
        key(PK; K1, K2, K3, K4, Related) { Clustered = true; }
    }
}

table 51164 "MD RelMix FirstOfTwo Oth"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Related; Code[10])
        {
            NotBlank = true;
            TableRelation = "MD RelFam XA Target";
        }
        field(2; K2; Enum "MD RelMix Kind") { }
    }

    keys
    {
        key(PK; Related, K2) { Clustered = true; }
    }
}

table 51165 "MD RelMix FirstOfFour Oth"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Related; Code[10])
        {
            NotBlank = true;
            TableRelation = "MD RelFam XA Target";
        }
        field(2; K2; Date) { }
        field(3; K3; Text[50]) { }
        field(4; K4; Boolean) { }
    }

    keys
    {
        key(PK; Related, K2, K3, K4) { Clustered = true; }
    }
}

table 51166 "MD RelMix MidOfThree Oth"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Integer) { }
        field(2; Related; Code[10])
        {
            NotBlank = true;
            TableRelation = "MD RelFam XA Target";
        }
        field(3; K3; Enum "MD RelMix Kind") { }
    }

    keys
    {
        key(PK; K1, Related, K3) { Clustered = true; }
    }
}

table 51167 "MD RelMix SecondOfFour Oth"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Text[50]) { }
        field(2; Related; Code[10])
        {
            NotBlank = true;
            TableRelation = "MD RelFam XA Target";
        }
        field(3; K3; Guid) { }
        field(4; K4; Option)
        {
            OptionMembers = " ",One,Two;
        }
    }

    keys
    {
        key(PK; K1, Related, K3, K4) { Clustered = true; }
    }
}

table 51168 "MD RelMix LastOfFour Tmp Oth"
{
    DataClassification = SystemMetadata;
    TableType = Temporary;

    fields
    {
        field(1; K1; Date) { }
        field(2; K2; Boolean) { }
        field(3; K3; Integer) { }
        field(4; Related; Code[10])
        {
            NotBlank = true;
            TableRelation = "MD RelFam XA Target";
        }
    }

    keys
    {
        key(PK; K1, K2, K3, Related) { Clustered = true; }
    }
}

table 51169 "MD RelMix Whole Own10"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Related; Code[10])
        {
            NotBlank = true;
            TableRelation = "MD RelMix Target 10";
        }
    }

    keys
    {
        key(PK; Related) { Clustered = true; }
    }
}

table 51170 "MD RelMix SecondOfTwo Own10"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Integer) { }
        field(2; Related; Code[10])
        {
            NotBlank = true;
            TableRelation = "MD RelMix Target 10";
        }
    }

    keys
    {
        key(PK; K1, Related) { Clustered = true; }
    }
}

table 51171 "MD RelMix LastOfFour Own10"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Date) { }
        field(2; K2; Boolean) { }
        field(3; K3; Integer) { }
        field(4; Related; Code[10])
        {
            NotBlank = true;
            TableRelation = "MD RelMix Target 10";
        }
    }

    keys
    {
        key(PK; K1, K2, K3, Related) { Clustered = true; }
    }
}

table 51172 "MD RelMix LastOfFive Own10"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Option)
        {
            OptionMembers = " ",One,Two;
        }
        field(2; K2; Code[20]) { }
        field(3; K3; BigInteger) { }
        field(4; K4; DateTime) { }
        field(5; Related; Code[10])
        {
            NotBlank = true;
            TableRelation = "MD RelMix Target 10";
        }
    }

    keys
    {
        key(PK; K1, K2, K3, K4, Related) { Clustered = true; }
    }
}

table 51173 "MD RelMix MidOfThree Own10"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Integer) { }
        field(2; Related; Code[10])
        {
            NotBlank = true;
            TableRelation = "MD RelMix Target 10";
        }
        field(3; K3; Enum "MD RelMix Kind") { }
    }

    keys
    {
        key(PK; K1, Related, K3) { Clustered = true; }
    }
}

table 51174 "MD RelMix LastOfFour Tmp Own10"
{
    DataClassification = SystemMetadata;
    TableType = Temporary;

    fields
    {
        field(1; K1; Date) { }
        field(2; K2; Boolean) { }
        field(3; K3; Integer) { }
        field(4; Related; Code[10])
        {
            NotBlank = true;
            TableRelation = "MD RelMix Target 10";
        }
    }

    keys
    {
        key(PK; K1, K2, K3, Related) { Clustered = true; }
    }
}

table 51175 "MD RelMix Whole Oth10"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Related; Code[10])
        {
            NotBlank = true;
            TableRelation = "REC TRS K Code10 Tgt";
        }
    }

    keys
    {
        key(PK; Related) { Clustered = true; }
    }
}

table 51176 "MD RelMix SecondOfTwo Oth10"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Integer) { }
        field(2; Related; Code[10])
        {
            NotBlank = true;
            TableRelation = "REC TRS K Code10 Tgt";
        }
    }

    keys
    {
        key(PK; K1, Related) { Clustered = true; }
    }
}

table 51177 "MD RelMix LastOfFour Oth10"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Date) { }
        field(2; K2; Boolean) { }
        field(3; K3; Integer) { }
        field(4; Related; Code[10])
        {
            NotBlank = true;
            TableRelation = "REC TRS K Code10 Tgt";
        }
    }

    keys
    {
        key(PK; K1, K2, K3, Related) { Clustered = true; }
    }
}

table 51178 "MD RelMix LastOfFive Oth10"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Option)
        {
            OptionMembers = " ",One,Two;
        }
        field(2; K2; Code[20]) { }
        field(3; K3; BigInteger) { }
        field(4; K4; DateTime) { }
        field(5; Related; Code[10])
        {
            NotBlank = true;
            TableRelation = "REC TRS K Code10 Tgt";
        }
    }

    keys
    {
        key(PK; K1, K2, K3, K4, Related) { Clustered = true; }
    }
}

table 51179 "MD RelMix MidOfThree Oth10"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Integer) { }
        field(2; Related; Code[10])
        {
            NotBlank = true;
            TableRelation = "REC TRS K Code10 Tgt";
        }
        field(3; K3; Enum "MD RelMix Kind") { }
    }

    keys
    {
        key(PK; K1, Related, K3) { Clustered = true; }
    }
}

table 51180 "MD RelMix LastOfFour Tmp Oth10"
{
    DataClassification = SystemMetadata;
    TableType = Temporary;

    fields
    {
        field(1; K1; Date) { }
        field(2; K2; Boolean) { }
        field(3; K3; Integer) { }
        field(4; Related; Code[10])
        {
            NotBlank = true;
            TableRelation = "REC TRS K Code10 Tgt";
        }
    }

    keys
    {
        key(PK; K1, K2, K3, Related) { Clustered = true; }
    }
}

table 51181 "MD RelMix Whole C50 Own"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Related; Code[50])
        {
            TableRelation = "MD RelFam Target";
        }
    }

    keys
    {
        key(PK; Related) { Clustered = true; }
    }
}

table 51182 "MD RelMix LastOfFour C50 Own"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Date) { }
        field(2; K2; Boolean) { }
        field(3; K3; Integer) { }
        field(4; Related; Code[50])
        {
            TableRelation = "MD RelFam Target";
        }
    }

    keys
    {
        key(PK; K1, K2, K3, Related) { Clustered = true; }
    }
}

table 51183 "MD RelMix MidOfThree C50 Own"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Integer) { }
        field(2; Related; Code[50])
        {
            TableRelation = "MD RelFam Target";
        }
        field(3; K3; Enum "MD RelMix Kind") { }
    }

    keys
    {
        key(PK; K1, Related, K3) { Clustered = true; }
    }
}

table 51184 "MD RelMix Whole C50 NB Own"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Related; Code[50])
        {
            NotBlank = true;
            TableRelation = "MD RelFam Target";
        }
    }

    keys
    {
        key(PK; Related) { Clustered = true; }
    }
}

table 51185 "MD RelMix Whole C50 Oth"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Related; Code[50])
        {
            TableRelation = "MD RelFam XA Target";
        }
    }

    keys
    {
        key(PK; Related) { Clustered = true; }
    }
}

table 51186 "MD RelMix LastOfFour C50 Oth"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Date) { }
        field(2; K2; Boolean) { }
        field(3; K3; Integer) { }
        field(4; Related; Code[50])
        {
            TableRelation = "MD RelFam XA Target";
        }
    }

    keys
    {
        key(PK; K1, K2, K3, Related) { Clustered = true; }
    }
}

table 51187 "MD RelMix MidOfThree C50 Oth"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Integer) { }
        field(2; Related; Code[50])
        {
            TableRelation = "MD RelFam XA Target";
        }
        field(3; K3; Enum "MD RelMix Kind") { }
    }

    keys
    {
        key(PK; K1, Related, K3) { Clustered = true; }
    }
}

table 51188 "MD RelMix Whole C50 NB Oth"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Related; Code[50])
        {
            NotBlank = true;
            TableRelation = "MD RelFam XA Target";
        }
    }

    keys
    {
        key(PK; Related) { Clustered = true; }
    }
}

table 51189 "MD RelMix Whole C50 Own50"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Related; Code[50])
        {
            TableRelation = "MD RelMix Target 50";
        }
    }

    keys
    {
        key(PK; Related) { Clustered = true; }
    }
}

table 51190 "MD RelMix LastOfFour C50 Own50"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Date) { }
        field(2; K2; Boolean) { }
        field(3; K3; Integer) { }
        field(4; Related; Code[50])
        {
            TableRelation = "MD RelMix Target 50";
        }
    }

    keys
    {
        key(PK; K1, K2, K3, Related) { Clustered = true; }
    }
}

table 51191 "MD RelMix MidOfThree C50 Own50"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Integer) { }
        field(2; Related; Code[50])
        {
            TableRelation = "MD RelMix Target 50";
        }
        field(3; K3; Enum "MD RelMix Kind") { }
    }

    keys
    {
        key(PK; K1, Related, K3) { Clustered = true; }
    }
}

table 51192 "MD RelMix Whole C50 NB Own50"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Related; Code[50])
        {
            NotBlank = true;
            TableRelation = "MD RelMix Target 50";
        }
    }

    keys
    {
        key(PK; Related) { Clustered = true; }
    }
}

table 51193 "MD RelMix Whole C50 Oth50"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Related; Code[50])
        {
            TableRelation = "REC TRS K Code50 Tgt";
        }
    }

    keys
    {
        key(PK; Related) { Clustered = true; }
    }
}

table 51194 "MD RelMix LastOfFour C50 Oth50"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Date) { }
        field(2; K2; Boolean) { }
        field(3; K3; Integer) { }
        field(4; Related; Code[50])
        {
            TableRelation = "REC TRS K Code50 Tgt";
        }
    }

    keys
    {
        key(PK; K1, K2, K3, Related) { Clustered = true; }
    }
}

table 51195 "MD RelMix MidOfThree C50 Oth50"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Integer) { }
        field(2; Related; Code[50])
        {
            TableRelation = "REC TRS K Code50 Tgt";
        }
        field(3; K3; Enum "MD RelMix Kind") { }
    }

    keys
    {
        key(PK; K1, Related, K3) { Clustered = true; }
    }
}

table 51196 "MD RelMix Whole C50 NB Oth50"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Related; Code[50])
        {
            NotBlank = true;
            TableRelation = "REC TRS K Code50 Tgt";
        }
    }

    keys
    {
        key(PK; Related) { Clustered = true; }
    }
}

table 51197 "MD RelMix Comp Whole"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Related; Text[30])
        {
            TableRelation = Company;
        }
    }

    keys
    {
        key(PK; Related) { Clustered = true; }
    }
}

table 51198 "MD RelMix Comp AfterText"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Text[100]) { }
        field(2; Related; Text[30])
        {
            TableRelation = Company;
        }
    }

    keys
    {
        key(PK; K1, Related) { Clustered = true; }
    }
}

table 51199 "MD RelMix Comp AfterGuid"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Guid) { }
        field(2; Related; Text[30])
        {
            TableRelation = Company;
        }
    }

    keys
    {
        key(PK; K1, Related) { Clustered = true; }
    }
}

table 51200 "MD RelMix Comp MidOfThree"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Integer) { }
        field(2; Related; Text[30])
        {
            TableRelation = Company;
        }
        field(3; K3; Enum "MD RelMix Kind") { }
    }

    keys
    {
        key(PK; K1, Related, K3) { Clustered = true; }
    }
}

enum 51201 "MD RelMix Kind"
{
    Extensible = false;

    value(0; None) { }
    value(1; One) { }
    value(2; Two) { }
}

codeunit 51201 "MD RelMix Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // The Field row of one field, as RelationTableNo/RelationFieldNo; "no row": Get found none.
    local procedure ObserveRelation(var Observer: Codeunit "Probe Observer"; Cell: Text; TableNo: Integer; FieldNo: Integer)
    var
        FieldRec: Record Field;
    begin
        if FieldRec.Get(TableNo, FieldNo) then
            Observer.Observe(Cell, Format(FieldRec.RelationTableNo) + '/' + Format(FieldRec.RelationFieldNo))
        else
            Observer.Observe(Cell, 'no row');
    end;

    // Code[50] outside the key of a normal table, onto a table of this app with a Code[20] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Normal_Code50_Own()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Normal", 10);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Normal", 11);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Normal", 12);
        Observer.Expect('plain', '88340/0');
        Observer.Expect('const', '88340/0');
        Observer.Expect('filter', '88340/0');
        Observer.Verify();
    end;

    // Code[50] outside the key of a normal table, onto a table of XApp A with a Code[20] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Normal_Code50_Oth()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Normal", 13);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Normal", 14);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Normal", 15);
        Observer.Expect('plain', '79962/0');
        Observer.Expect('const', '79962/0');
        Observer.Expect('filter', '79962/0');
        Observer.Verify();
    end;

    // Code[50] outside the key of a normal table, onto a table of this app with a Code[50] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Normal_Code50_Own50()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Normal", 16);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Normal", 17);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Normal", 18);
        Observer.Expect('plain', '51143/0');
        Observer.Expect('const', '51143/0');
        Observer.Expect('filter', '51143/0');
        Observer.Verify();
    end;

    // Code[50] outside the key of a normal table, onto a table of XApp A with a Code[50] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Normal_Code50_Oth50()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Normal", 19);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Normal", 20);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Normal", 21);
        Observer.Expect('plain', '50333/0');
        Observer.Expect('const', '50333/0');
        Observer.Expect('filter', '50333/0');
        Observer.Verify();
    end;

    // Code[50] outside the key of a normal table, onto a table of this app with a Code[10] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Normal_Code50_Own10()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Normal", 22);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Normal", 23);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Normal", 24);
        Observer.Expect('plain', '51144/0');
        Observer.Expect('const', '51144/0');
        Observer.Expect('filter', '51144/0');
        Observer.Verify();
    end;

    // Code[50] outside the key of a normal table, onto a table of XApp A with a Code[10] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Normal_Code50_Oth10()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Normal", 25);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Normal", 26);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Normal", 27);
        Observer.Expect('plain', '50331/0');
        Observer.Expect('const', '50331/0');
        Observer.Expect('filter', '50331/0');
        Observer.Verify();
    end;

    // Code[20] outside the key of a normal table, onto a table of this app with a Code[20] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Normal_Code20_Own()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Normal", 28);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Normal", 29);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Normal", 30);
        Observer.Expect('plain', '88340/0');
        Observer.Expect('const', '88340/0');
        Observer.Expect('filter', '88340/0');
        Observer.Verify();
    end;

    // Code[20] outside the key of a normal table, onto a table of XApp A with a Code[20] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Normal_Code20_Oth()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Normal", 31);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Normal", 32);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Normal", 33);
        Observer.Expect('plain', '79962/0');
        Observer.Expect('const', '79962/0');
        Observer.Expect('filter', '79962/0');
        Observer.Verify();
    end;

    // Code[20] outside the key of a normal table, onto a table of this app with a Code[50] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Normal_Code20_Own50()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Normal", 34);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Normal", 35);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Normal", 36);
        Observer.Expect('plain', '51143/0');
        Observer.Expect('const', '51143/0');
        Observer.Expect('filter', '51143/0');
        Observer.Verify();
    end;

    // Code[20] outside the key of a normal table, onto a table of XApp A with a Code[50] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Normal_Code20_Oth50()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Normal", 37);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Normal", 38);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Normal", 39);
        Observer.Expect('plain', '50333/0');
        Observer.Expect('const', '50333/0');
        Observer.Expect('filter', '50333/0');
        Observer.Verify();
    end;

    // Code[20] outside the key of a normal table, onto a table of this app with a Code[10] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Normal_Code20_Own10()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Normal", 40);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Normal", 41);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Normal", 42);
        Observer.Expect('plain', '51144/0');
        Observer.Expect('const', '51144/0');
        Observer.Expect('filter', '51144/0');
        Observer.Verify();
    end;

    // Code[20] outside the key of a normal table, onto a table of XApp A with a Code[10] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Normal_Code20_Oth10()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Normal", 43);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Normal", 44);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Normal", 45);
        Observer.Expect('plain', '50331/0');
        Observer.Expect('const', '50331/0');
        Observer.Expect('filter', '50331/0');
        Observer.Verify();
    end;

    // Code[10] outside the key of a normal table, onto a table of this app with a Code[20] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Normal_Code10_Own()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Normal", 46);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Normal", 47);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Normal", 48);
        Observer.Expect('plain', '88340/0');
        Observer.Expect('const', '88340/0');
        Observer.Expect('filter', '88340/0');
        Observer.Verify();
    end;

    // Code[10] outside the key of a normal table, onto a table of XApp A with a Code[20] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Normal_Code10_Oth()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Normal", 49);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Normal", 50);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Normal", 51);
        Observer.Expect('plain', '79962/0');
        Observer.Expect('const', '79962/0');
        Observer.Expect('filter', '79962/0');
        Observer.Verify();
    end;

    // Code[10] outside the key of a normal table, onto a table of this app with a Code[50] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Normal_Code10_Own50()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Normal", 52);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Normal", 53);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Normal", 54);
        Observer.Expect('plain', '51143/0');
        Observer.Expect('const', '51143/0');
        Observer.Expect('filter', '51143/0');
        Observer.Verify();
    end;

    // Code[10] outside the key of a normal table, onto a table of XApp A with a Code[50] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Normal_Code10_Oth50()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Normal", 55);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Normal", 56);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Normal", 57);
        Observer.Expect('plain', '50333/0');
        Observer.Expect('const', '50333/0');
        Observer.Expect('filter', '50333/0');
        Observer.Verify();
    end;

    // Code[10] outside the key of a normal table, onto a table of this app with a Code[10] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Normal_Code10_Own10()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Normal", 58);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Normal", 59);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Normal", 60);
        Observer.Expect('plain', '51144/0');
        Observer.Expect('const', '51144/0');
        Observer.Expect('filter', '51144/0');
        Observer.Verify();
    end;

    // Code[10] outside the key of a normal table, onto a table of XApp A with a Code[10] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Normal_Code10_Oth10()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Normal", 61);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Normal", 62);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Normal", 63);
        Observer.Expect('plain', '50331/0');
        Observer.Expect('const', '50331/0');
        Observer.Expect('filter', '50331/0');
        Observer.Verify();
    end;

    // Text[30] outside the key of a normal table, onto a table of this app with a Code[20] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Normal_Text30_Own()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Normal", 64);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Normal", 65);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Normal", 66);
        Observer.Expect('plain', '88340/0');
        Observer.Expect('const', '88340/0');
        Observer.Expect('filter', '88340/0');
        Observer.Verify();
    end;

    // Text[30] outside the key of a normal table, onto a table of XApp A with a Code[20] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Normal_Text30_Oth()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Normal", 67);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Normal", 68);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Normal", 69);
        Observer.Expect('plain', '79962/0');
        Observer.Expect('const', '79962/0');
        Observer.Expect('filter', '79962/0');
        Observer.Verify();
    end;

    // Text[30] outside the key of a normal table, onto a table of this app with a Code[50] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Normal_Text30_Own50()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Normal", 70);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Normal", 71);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Normal", 72);
        Observer.Expect('plain', '51143/0');
        Observer.Expect('const', '51143/0');
        Observer.Expect('filter', '51143/0');
        Observer.Verify();
    end;

    // Text[30] outside the key of a normal table, onto a table of XApp A with a Code[50] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Normal_Text30_Oth50()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Normal", 73);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Normal", 74);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Normal", 75);
        Observer.Expect('plain', '50333/0');
        Observer.Expect('const', '50333/0');
        Observer.Expect('filter', '50333/0');
        Observer.Verify();
    end;

    // Text[30] outside the key of a normal table, onto a table of this app with a Code[10] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Normal_Text30_Own10()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Normal", 76);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Normal", 77);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Normal", 78);
        Observer.Expect('plain', '51144/0');
        Observer.Expect('const', '51144/0');
        Observer.Expect('filter', '51144/0');
        Observer.Verify();
    end;

    // Text[30] outside the key of a normal table, onto a table of XApp A with a Code[10] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Normal_Text30_Oth10()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Normal", 79);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Normal", 80);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Normal", 81);
        Observer.Expect('plain', '50331/0');
        Observer.Expect('const', '50331/0');
        Observer.Expect('filter', '50331/0');
        Observer.Verify();
    end;

    // Text[30] outside the key of a normal table, onto Company.
    [Test]
    procedure FieldTable_Normal_Text30_Company()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'company', Database::"MD RelMix Normal", 82);
        Observer.Expect('company', '2000000006/0');
        Observer.Verify();
    end;

    // Code[50] outside the key of a temporary table, onto a table of this app with a Code[20] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Temporary_Code50_Own()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Temporary", 10);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Temporary", 11);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Temporary", 12);
        Observer.Expect('plain', '88340/0');
        Observer.Expect('const', '88340/0');
        Observer.Expect('filter', '88340/0');
        Observer.Verify();
    end;

    // Code[50] outside the key of a temporary table, onto a table of XApp A with a Code[20] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Temporary_Code50_Oth()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Temporary", 13);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Temporary", 14);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Temporary", 15);
        Observer.Expect('plain', '79962/0');
        Observer.Expect('const', '79962/0');
        Observer.Expect('filter', '79962/0');
        Observer.Verify();
    end;

    // Code[50] outside the key of a temporary table, onto a table of this app with a Code[50] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Temporary_Code50_Own50()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Temporary", 16);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Temporary", 17);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Temporary", 18);
        Observer.Expect('plain', '51143/0');
        Observer.Expect('const', '51143/0');
        Observer.Expect('filter', '51143/0');
        Observer.Verify();
    end;

    // Code[50] outside the key of a temporary table, onto a table of XApp A with a Code[50] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Temporary_Code50_Oth50()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Temporary", 19);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Temporary", 20);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Temporary", 21);
        Observer.Expect('plain', '50333/0');
        Observer.Expect('const', '50333/0');
        Observer.Expect('filter', '50333/0');
        Observer.Verify();
    end;

    // Code[50] outside the key of a temporary table, onto a table of this app with a Code[10] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Temporary_Code50_Own10()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Temporary", 22);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Temporary", 23);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Temporary", 24);
        Observer.Expect('plain', '51144/0');
        Observer.Expect('const', '51144/0');
        Observer.Expect('filter', '51144/0');
        Observer.Verify();
    end;

    // Code[50] outside the key of a temporary table, onto a table of XApp A with a Code[10] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Temporary_Code50_Oth10()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Temporary", 25);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Temporary", 26);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Temporary", 27);
        Observer.Expect('plain', '50331/0');
        Observer.Expect('const', '50331/0');
        Observer.Expect('filter', '50331/0');
        Observer.Verify();
    end;

    // Code[20] outside the key of a temporary table, onto a table of this app with a Code[20] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Temporary_Code20_Own()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Temporary", 28);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Temporary", 29);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Temporary", 30);
        Observer.Expect('plain', '88340/0');
        Observer.Expect('const', '88340/0');
        Observer.Expect('filter', '88340/0');
        Observer.Verify();
    end;

    // Code[20] outside the key of a temporary table, onto a table of XApp A with a Code[20] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Temporary_Code20_Oth()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Temporary", 31);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Temporary", 32);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Temporary", 33);
        Observer.Expect('plain', '79962/0');
        Observer.Expect('const', '79962/0');
        Observer.Expect('filter', '79962/0');
        Observer.Verify();
    end;

    // Code[20] outside the key of a temporary table, onto a table of this app with a Code[50] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Temporary_Code20_Own50()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Temporary", 34);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Temporary", 35);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Temporary", 36);
        Observer.Expect('plain', '51143/0');
        Observer.Expect('const', '51143/0');
        Observer.Expect('filter', '51143/0');
        Observer.Verify();
    end;

    // Code[20] outside the key of a temporary table, onto a table of XApp A with a Code[50] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Temporary_Code20_Oth50()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Temporary", 37);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Temporary", 38);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Temporary", 39);
        Observer.Expect('plain', '50333/0');
        Observer.Expect('const', '50333/0');
        Observer.Expect('filter', '50333/0');
        Observer.Verify();
    end;

    // Code[20] outside the key of a temporary table, onto a table of this app with a Code[10] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Temporary_Code20_Own10()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Temporary", 40);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Temporary", 41);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Temporary", 42);
        Observer.Expect('plain', '51144/0');
        Observer.Expect('const', '51144/0');
        Observer.Expect('filter', '51144/0');
        Observer.Verify();
    end;

    // Code[20] outside the key of a temporary table, onto a table of XApp A with a Code[10] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Temporary_Code20_Oth10()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Temporary", 43);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Temporary", 44);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Temporary", 45);
        Observer.Expect('plain', '50331/0');
        Observer.Expect('const', '50331/0');
        Observer.Expect('filter', '50331/0');
        Observer.Verify();
    end;

    // Code[10] outside the key of a temporary table, onto a table of this app with a Code[20] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Temporary_Code10_Own()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Temporary", 46);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Temporary", 47);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Temporary", 48);
        Observer.Expect('plain', '88340/0');
        Observer.Expect('const', '88340/0');
        Observer.Expect('filter', '88340/0');
        Observer.Verify();
    end;

    // Code[10] outside the key of a temporary table, onto a table of XApp A with a Code[20] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Temporary_Code10_Oth()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Temporary", 49);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Temporary", 50);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Temporary", 51);
        Observer.Expect('plain', '79962/0');
        Observer.Expect('const', '79962/0');
        Observer.Expect('filter', '79962/0');
        Observer.Verify();
    end;

    // Code[10] outside the key of a temporary table, onto a table of this app with a Code[50] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Temporary_Code10_Own50()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Temporary", 52);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Temporary", 53);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Temporary", 54);
        Observer.Expect('plain', '51143/0');
        Observer.Expect('const', '51143/0');
        Observer.Expect('filter', '51143/0');
        Observer.Verify();
    end;

    // Code[10] outside the key of a temporary table, onto a table of XApp A with a Code[50] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Temporary_Code10_Oth50()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Temporary", 55);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Temporary", 56);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Temporary", 57);
        Observer.Expect('plain', '50333/0');
        Observer.Expect('const', '50333/0');
        Observer.Expect('filter', '50333/0');
        Observer.Verify();
    end;

    // Code[10] outside the key of a temporary table, onto a table of this app with a Code[10] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Temporary_Code10_Own10()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Temporary", 58);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Temporary", 59);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Temporary", 60);
        Observer.Expect('plain', '51144/0');
        Observer.Expect('const', '51144/0');
        Observer.Expect('filter', '51144/0');
        Observer.Verify();
    end;

    // Code[10] outside the key of a temporary table, onto a table of XApp A with a Code[10] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Temporary_Code10_Oth10()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Temporary", 61);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Temporary", 62);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Temporary", 63);
        Observer.Expect('plain', '50331/0');
        Observer.Expect('const', '50331/0');
        Observer.Expect('filter', '50331/0');
        Observer.Verify();
    end;

    // Text[30] outside the key of a temporary table, onto a table of this app with a Code[20] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Temporary_Text30_Own()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Temporary", 64);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Temporary", 65);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Temporary", 66);
        Observer.Expect('plain', '88340/0');
        Observer.Expect('const', '88340/0');
        Observer.Expect('filter', '88340/0');
        Observer.Verify();
    end;

    // Text[30] outside the key of a temporary table, onto a table of XApp A with a Code[20] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Temporary_Text30_Oth()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Temporary", 67);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Temporary", 68);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Temporary", 69);
        Observer.Expect('plain', '79962/0');
        Observer.Expect('const', '79962/0');
        Observer.Expect('filter', '79962/0');
        Observer.Verify();
    end;

    // Text[30] outside the key of a temporary table, onto a table of this app with a Code[50] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Temporary_Text30_Own50()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Temporary", 70);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Temporary", 71);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Temporary", 72);
        Observer.Expect('plain', '51143/0');
        Observer.Expect('const', '51143/0');
        Observer.Expect('filter', '51143/0');
        Observer.Verify();
    end;

    // Text[30] outside the key of a temporary table, onto a table of XApp A with a Code[50] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Temporary_Text30_Oth50()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Temporary", 73);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Temporary", 74);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Temporary", 75);
        Observer.Expect('plain', '50333/0');
        Observer.Expect('const', '50333/0');
        Observer.Expect('filter', '50333/0');
        Observer.Verify();
    end;

    // Text[30] outside the key of a temporary table, onto a table of this app with a Code[10] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Temporary_Text30_Own10()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Temporary", 76);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Temporary", 77);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Temporary", 78);
        Observer.Expect('plain', '51144/0');
        Observer.Expect('const', '51144/0');
        Observer.Expect('filter', '51144/0');
        Observer.Verify();
    end;

    // Text[30] outside the key of a temporary table, onto a table of XApp A with a Code[10] key: no where(), one const, one filter.
    [Test]
    procedure FieldTable_Temporary_Text30_Oth10()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'plain', Database::"MD RelMix Temporary", 79);
        ObserveRelation(Observer, 'const', Database::"MD RelMix Temporary", 80);
        ObserveRelation(Observer, 'filter', Database::"MD RelMix Temporary", 81);
        Observer.Expect('plain', '50331/0');
        Observer.Expect('const', '50331/0');
        Observer.Expect('filter', '50331/0');
        Observer.Verify();
    end;

    // Text[30] outside the key of a temporary table, onto Company.
    [Test]
    procedure FieldTable_Temporary_Text30_Company()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'company', Database::"MD RelMix Temporary", 82);
        Observer.Expect('company', '2000000006/0');
        Observer.Verify();
    end;

    // Code[10], NotBlank, field 1 of the key (Code[10]), onto a table of this app with a Code[20] key.
    [Test]
    procedure FieldTable_Key_Whole_Own()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix Whole Own", 1);
        Observer.Expect('relation', '88340/0');
        Observer.Verify();
    end;

    // Code[10], NotBlank, field 2 of the key (Integer, Code[10]), onto a table of this app with a Code[20] key.
    [Test]
    procedure FieldTable_Key_SecondOfTwo_Own()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix SecondOfTwo Own", 2);
        Observer.Expect('relation', '88340/0');
        Observer.Verify();
    end;

    // Code[10], NotBlank, field 2 of the key (Enum, Code[10]), onto a table of this app with a Code[20] key.
    [Test]
    procedure FieldTable_Key_SecondAfterEnum_Own()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix SecondAfterEnum Own", 2);
        Observer.Expect('relation', '88340/0');
        Observer.Verify();
    end;

    // Code[10], NotBlank, field 3 of the key (Guid, Text[50], Code[10]), onto a table of this app with a Code[20] key.
    [Test]
    procedure FieldTable_Key_LastOfThree_Own()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix LastOfThree Own", 3);
        Observer.Expect('relation', '88340/0');
        Observer.Verify();
    end;

    // Code[10], NotBlank, field 4 of the key (Date, Boolean, Integer, Code[10]), onto a table of this app with a Code[20] key.
    [Test]
    procedure FieldTable_Key_LastOfFour_Own()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix LastOfFour Own", 4);
        Observer.Expect('relation', '88340/0');
        Observer.Verify();
    end;

    // Code[10], NotBlank, field 5 of the key (Option, Code[20], BigInteger, DateTime, Code[10]), onto a table of this app with a Code[20] key.
    [Test]
    procedure FieldTable_Key_LastOfFive_Own()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix LastOfFive Own", 5);
        Observer.Expect('relation', '88340/0');
        Observer.Verify();
    end;

    // Code[10], NotBlank, field 1 of the key (Code[10], Enum), onto a table of this app with a Code[20] key.
    [Test]
    procedure FieldTable_Key_FirstOfTwo_Own()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix FirstOfTwo Own", 1);
        Observer.Expect('relation', '88340/0');
        Observer.Verify();
    end;

    // Code[10], NotBlank, field 1 of the key (Code[10], Date, Text[50], Boolean), onto a table of this app with a Code[20] key.
    [Test]
    procedure FieldTable_Key_FirstOfFour_Own()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix FirstOfFour Own", 1);
        Observer.Expect('relation', '88340/0');
        Observer.Verify();
    end;

    // Code[10], NotBlank, field 2 of the key (Integer, Code[10], Enum), onto a table of this app with a Code[20] key.
    [Test]
    procedure FieldTable_Key_MidOfThree_Own()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix MidOfThree Own", 2);
        Observer.Expect('relation', '88340/0');
        Observer.Verify();
    end;

    // Code[10], NotBlank, field 2 of the key (Text[50], Code[10], Guid, Option), onto a table of this app with a Code[20] key.
    [Test]
    procedure FieldTable_Key_SecondOfFour_Own()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix SecondOfFour Own", 2);
        Observer.Expect('relation', '88340/0');
        Observer.Verify();
    end;

    // Code[10], NotBlank, field 4 of the key (Date, Boolean, Integer, Code[10]) of a temporary table, onto a table of this app with a Code[20] key.
    [Test]
    procedure FieldTable_Key_LastOfFour_Tmp_Own()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix LastOfFour Tmp Own", 4);
        Observer.Expect('relation', '88340/0');
        Observer.Verify();
    end;

    // Code[10], NotBlank, field 1 of the key (Code[10]), onto a table of XApp A with a Code[20] key.
    [Test]
    procedure FieldTable_Key_Whole_Oth()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix Whole Oth", 1);
        Observer.Expect('relation', '79962/0');
        Observer.Verify();
    end;

    // Code[10], NotBlank, field 2 of the key (Integer, Code[10]), onto a table of XApp A with a Code[20] key.
    [Test]
    procedure FieldTable_Key_SecondOfTwo_Oth()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix SecondOfTwo Oth", 2);
        Observer.Expect('relation', '79962/0');
        Observer.Verify();
    end;

    // Code[10], NotBlank, field 2 of the key (Enum, Code[10]), onto a table of XApp A with a Code[20] key.
    [Test]
    procedure FieldTable_Key_SecondAfterEnum_Oth()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix SecondAfterEnum Oth", 2);
        Observer.Expect('relation', '79962/0');
        Observer.Verify();
    end;

    // Code[10], NotBlank, field 3 of the key (Guid, Text[50], Code[10]), onto a table of XApp A with a Code[20] key.
    [Test]
    procedure FieldTable_Key_LastOfThree_Oth()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix LastOfThree Oth", 3);
        Observer.Expect('relation', '79962/0');
        Observer.Verify();
    end;

    // Code[10], NotBlank, field 4 of the key (Date, Boolean, Integer, Code[10]), onto a table of XApp A with a Code[20] key.
    [Test]
    procedure FieldTable_Key_LastOfFour_Oth()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix LastOfFour Oth", 4);
        Observer.Expect('relation', '79962/0');
        Observer.Verify();
    end;

    // Code[10], NotBlank, field 5 of the key (Option, Code[20], BigInteger, DateTime, Code[10]), onto a table of XApp A with a Code[20] key.
    [Test]
    procedure FieldTable_Key_LastOfFive_Oth()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix LastOfFive Oth", 5);
        Observer.Expect('relation', '79962/0');
        Observer.Verify();
    end;

    // Code[10], NotBlank, field 1 of the key (Code[10], Enum), onto a table of XApp A with a Code[20] key.
    [Test]
    procedure FieldTable_Key_FirstOfTwo_Oth()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix FirstOfTwo Oth", 1);
        Observer.Expect('relation', '79962/0');
        Observer.Verify();
    end;

    // Code[10], NotBlank, field 1 of the key (Code[10], Date, Text[50], Boolean), onto a table of XApp A with a Code[20] key.
    [Test]
    procedure FieldTable_Key_FirstOfFour_Oth()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix FirstOfFour Oth", 1);
        Observer.Expect('relation', '79962/0');
        Observer.Verify();
    end;

    // Code[10], NotBlank, field 2 of the key (Integer, Code[10], Enum), onto a table of XApp A with a Code[20] key.
    [Test]
    procedure FieldTable_Key_MidOfThree_Oth()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix MidOfThree Oth", 2);
        Observer.Expect('relation', '79962/0');
        Observer.Verify();
    end;

    // Code[10], NotBlank, field 2 of the key (Text[50], Code[10], Guid, Option), onto a table of XApp A with a Code[20] key.
    [Test]
    procedure FieldTable_Key_SecondOfFour_Oth()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix SecondOfFour Oth", 2);
        Observer.Expect('relation', '79962/0');
        Observer.Verify();
    end;

    // Code[10], NotBlank, field 4 of the key (Date, Boolean, Integer, Code[10]) of a temporary table, onto a table of XApp A with a Code[20] key.
    [Test]
    procedure FieldTable_Key_LastOfFour_Tmp_Oth()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix LastOfFour Tmp Oth", 4);
        Observer.Expect('relation', '79962/0');
        Observer.Verify();
    end;

    // Code[10], NotBlank, field 1 of the key (Code[10]), onto a table of this app with a Code[10] key.
    [Test]
    procedure FieldTable_Key_Whole_Own10()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix Whole Own10", 1);
        Observer.Expect('relation', '51144/0');
        Observer.Verify();
    end;

    // Code[10], NotBlank, field 2 of the key (Integer, Code[10]), onto a table of this app with a Code[10] key.
    [Test]
    procedure FieldTable_Key_SecondOfTwo_Own10()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix SecondOfTwo Own10", 2);
        Observer.Expect('relation', '51144/0');
        Observer.Verify();
    end;

    // Code[10], NotBlank, field 4 of the key (Date, Boolean, Integer, Code[10]), onto a table of this app with a Code[10] key.
    [Test]
    procedure FieldTable_Key_LastOfFour_Own10()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix LastOfFour Own10", 4);
        Observer.Expect('relation', '51144/0');
        Observer.Verify();
    end;

    // Code[10], NotBlank, field 5 of the key (Option, Code[20], BigInteger, DateTime, Code[10]), onto a table of this app with a Code[10] key.
    [Test]
    procedure FieldTable_Key_LastOfFive_Own10()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix LastOfFive Own10", 5);
        Observer.Expect('relation', '51144/0');
        Observer.Verify();
    end;

    // Code[10], NotBlank, field 2 of the key (Integer, Code[10], Enum), onto a table of this app with a Code[10] key.
    [Test]
    procedure FieldTable_Key_MidOfThree_Own10()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix MidOfThree Own10", 2);
        Observer.Expect('relation', '51144/0');
        Observer.Verify();
    end;

    // Code[10], NotBlank, field 4 of the key (Date, Boolean, Integer, Code[10]) of a temporary table, onto a table of this app with a Code[10] key.
    [Test]
    procedure FieldTable_Key_LastOfFour_Tmp_Own10()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix LastOfFour Tmp Own10", 4);
        Observer.Expect('relation', '51144/0');
        Observer.Verify();
    end;

    // Code[10], NotBlank, field 1 of the key (Code[10]), onto a table of XApp A with a Code[10] key.
    [Test]
    procedure FieldTable_Key_Whole_Oth10()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix Whole Oth10", 1);
        Observer.Expect('relation', '50331/0');
        Observer.Verify();
    end;

    // Code[10], NotBlank, field 2 of the key (Integer, Code[10]), onto a table of XApp A with a Code[10] key.
    [Test]
    procedure FieldTable_Key_SecondOfTwo_Oth10()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix SecondOfTwo Oth10", 2);
        Observer.Expect('relation', '50331/0');
        Observer.Verify();
    end;

    // Code[10], NotBlank, field 4 of the key (Date, Boolean, Integer, Code[10]), onto a table of XApp A with a Code[10] key.
    [Test]
    procedure FieldTable_Key_LastOfFour_Oth10()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix LastOfFour Oth10", 4);
        Observer.Expect('relation', '50331/0');
        Observer.Verify();
    end;

    // Code[10], NotBlank, field 5 of the key (Option, Code[20], BigInteger, DateTime, Code[10]), onto a table of XApp A with a Code[10] key.
    [Test]
    procedure FieldTable_Key_LastOfFive_Oth10()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix LastOfFive Oth10", 5);
        Observer.Expect('relation', '50331/0');
        Observer.Verify();
    end;

    // Code[10], NotBlank, field 2 of the key (Integer, Code[10], Enum), onto a table of XApp A with a Code[10] key.
    [Test]
    procedure FieldTable_Key_MidOfThree_Oth10()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix MidOfThree Oth10", 2);
        Observer.Expect('relation', '50331/0');
        Observer.Verify();
    end;

    // Code[10], NotBlank, field 4 of the key (Date, Boolean, Integer, Code[10]) of a temporary table, onto a table of XApp A with a Code[10] key.
    [Test]
    procedure FieldTable_Key_LastOfFour_Tmp_Oth10()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix LastOfFour Tmp Oth10", 4);
        Observer.Expect('relation', '50331/0');
        Observer.Verify();
    end;

    // Code[50], field 1 of the key (Code[50]), onto a table of this app with a Code[20] key.
    [Test]
    procedure FieldTable_Key_Whole_C50_Own()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix Whole C50 Own", 1);
        Observer.Expect('relation', '88340/0');
        Observer.Verify();
    end;

    // Code[50], field 4 of the key (Date, Boolean, Integer, Code[50]), onto a table of this app with a Code[20] key.
    [Test]
    procedure FieldTable_Key_LastOfFour_C50_Own()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix LastOfFour C50 Own", 4);
        Observer.Expect('relation', '88340/0');
        Observer.Verify();
    end;

    // Code[50], field 2 of the key (Integer, Code[50], Enum), onto a table of this app with a Code[20] key.
    [Test]
    procedure FieldTable_Key_MidOfThree_C50_Own()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix MidOfThree C50 Own", 2);
        Observer.Expect('relation', '88340/0');
        Observer.Verify();
    end;

    // Code[50], NotBlank, field 1 of the key (Code[50]), onto a table of this app with a Code[20] key.
    [Test]
    procedure FieldTable_Key_Whole_C50_NB_Own()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix Whole C50 NB Own", 1);
        Observer.Expect('relation', '88340/0');
        Observer.Verify();
    end;

    // Code[50], field 1 of the key (Code[50]), onto a table of XApp A with a Code[20] key.
    [Test]
    procedure FieldTable_Key_Whole_C50_Oth()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix Whole C50 Oth", 1);
        Observer.Expect('relation', '79962/0');
        Observer.Verify();
    end;

    // Code[50], field 4 of the key (Date, Boolean, Integer, Code[50]), onto a table of XApp A with a Code[20] key.
    [Test]
    procedure FieldTable_Key_LastOfFour_C50_Oth()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix LastOfFour C50 Oth", 4);
        Observer.Expect('relation', '79962/0');
        Observer.Verify();
    end;

    // Code[50], field 2 of the key (Integer, Code[50], Enum), onto a table of XApp A with a Code[20] key.
    [Test]
    procedure FieldTable_Key_MidOfThree_C50_Oth()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix MidOfThree C50 Oth", 2);
        Observer.Expect('relation', '79962/0');
        Observer.Verify();
    end;

    // Code[50], NotBlank, field 1 of the key (Code[50]), onto a table of XApp A with a Code[20] key.
    [Test]
    procedure FieldTable_Key_Whole_C50_NB_Oth()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix Whole C50 NB Oth", 1);
        Observer.Expect('relation', '79962/0');
        Observer.Verify();
    end;

    // Code[50], field 1 of the key (Code[50]), onto a table of this app with a Code[50] key.
    [Test]
    procedure FieldTable_Key_Whole_C50_Own50()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix Whole C50 Own50", 1);
        Observer.Expect('relation', '51143/0');
        Observer.Verify();
    end;

    // Code[50], field 4 of the key (Date, Boolean, Integer, Code[50]), onto a table of this app with a Code[50] key.
    [Test]
    procedure FieldTable_Key_LastOfFour_C50_Own50()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix LastOfFour C50 Own50", 4);
        Observer.Expect('relation', '51143/0');
        Observer.Verify();
    end;

    // Code[50], field 2 of the key (Integer, Code[50], Enum), onto a table of this app with a Code[50] key.
    [Test]
    procedure FieldTable_Key_MidOfThree_C50_Own50()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix MidOfThree C50 Own50", 2);
        Observer.Expect('relation', '51143/0');
        Observer.Verify();
    end;

    // Code[50], NotBlank, field 1 of the key (Code[50]), onto a table of this app with a Code[50] key.
    [Test]
    procedure FieldTable_Key_Whole_C50_NB_Own50()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix Whole C50 NB Own50", 1);
        Observer.Expect('relation', '51143/0');
        Observer.Verify();
    end;

    // Code[50], field 1 of the key (Code[50]), onto a table of XApp A with a Code[50] key.
    [Test]
    procedure FieldTable_Key_Whole_C50_Oth50()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix Whole C50 Oth50", 1);
        Observer.Expect('relation', '50333/0');
        Observer.Verify();
    end;

    // Code[50], field 4 of the key (Date, Boolean, Integer, Code[50]), onto a table of XApp A with a Code[50] key.
    [Test]
    procedure FieldTable_Key_LastOfFour_C50_Oth50()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix LastOfFour C50 Oth50", 4);
        Observer.Expect('relation', '50333/0');
        Observer.Verify();
    end;

    // Code[50], field 2 of the key (Integer, Code[50], Enum), onto a table of XApp A with a Code[50] key.
    [Test]
    procedure FieldTable_Key_MidOfThree_C50_Oth50()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix MidOfThree C50 Oth50", 2);
        Observer.Expect('relation', '50333/0');
        Observer.Verify();
    end;

    // Code[50], NotBlank, field 1 of the key (Code[50]), onto a table of XApp A with a Code[50] key.
    [Test]
    procedure FieldTable_Key_Whole_C50_NB_Oth50()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix Whole C50 NB Oth50", 1);
        Observer.Expect('relation', '50333/0');
        Observer.Verify();
    end;

    // Text[30], field 1 of the key (Text[30]), onto Company.
    [Test]
    procedure FieldTable_Key_Comp_Whole()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix Comp Whole", 1);
        Observer.Expect('relation', '2000000006/0');
        Observer.Verify();
    end;

    // Text[30], field 2 of the key (Text[100], Text[30]), onto Company.
    [Test]
    procedure FieldTable_Key_Comp_AfterText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix Comp AfterText", 2);
        Observer.Expect('relation', '2000000006/0');
        Observer.Verify();
    end;

    // Text[30], field 2 of the key (Guid, Text[30]), onto Company.
    [Test]
    procedure FieldTable_Key_Comp_AfterGuid()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix Comp AfterGuid", 2);
        Observer.Expect('relation', '2000000006/0');
        Observer.Verify();
    end;

    // Text[30], field 2 of the key (Integer, Text[30], Enum), onto Company.
    [Test]
    procedure FieldTable_Key_Comp_MidOfThree()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'relation', Database::"MD RelMix Comp MidOfThree", 2);
        Observer.Expect('relation', '2000000006/0');
        Observer.Verify();
    end;
}
