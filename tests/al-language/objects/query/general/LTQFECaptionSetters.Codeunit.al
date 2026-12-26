// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/query/queryinstance-columncaption-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160); own tables 66936, 66937, 66944, 66945, table extensions 66938-66943, queries 66946-66965,
//   report 66968. In other apps: table 62026 "LT TX QFE Src" (AL Language TX T) with its extensions 62026 (TX T), 62027 (TX R), 62028 (TX Q), 62029 (TX S1) and
//   62030 (TX S2); table extension 62031 (AL Language XApp C) of Base Application's table Union.
// local object: the captions that tables and table extensions give fields are under test, and which object gives them.
// BC versions: 27.0+
//
// Area (al-runner issue 7401): ColumnCaption and GetFilters of a query column when table extensions set the caption of the field. Each test has two
// forms: columns over a FlowField, whose CalcFormula is a Lookup of the field, and columns over the field itself (_Control).
// Every observation is "GetFilters with a filter on the first and the last column / ColumnCaption of every column".
//   Who sets the caption: the table, a table extension (one of three, two or all three of them), extensions in five apps, an extension in
//     another app than the table, the extension that declares the field, and one that changes a field of another app's extension.
//   How: Caption, CaptionML with other entries, a translation unit for either, nothing.
//   In which language: 1033, 2057, 1031, 2055, 1036; with translation files also 1030 and 3079; for the cultures and the sources of units also 1034, 3082 and 2058;
//     in a report with CurrReport.Language.
// A caption text names its field, the object that sets it (T table, E1-E3 and X1-X2 extensions here, XM R Q S1 S2 C extensions by app) and the language
// code; "da", "de", "at", "es" and "en" end the text of a translation unit.
// Facts:
//   - Each language is searched on its own. Of all objects that have an entry for it, the last one in the order of the extensions gives the text. An
//     extension without that entry leaves the entry of the table or of an earlier extension.
//   - Order: the table (or the extension that declares the field), then the extensions by app and in one app by object id. The apps that
//     extend the table are walked in ascending app id, and the apps an app depends on come before it: main, R, Q, S1, S2. R comes before
//     S1 although its app id is higher, because Q depends on R and has the lower id ("O R S1" reads the S1 text).
//   - An entry is a CaptionML text, a Caption (ENU), or the unit of the object's app for that culture. A unit counts for a Caption and for no Caption at
//     all, not for a CaptionML. A file in en-US replaces the Caption.
//   - A unit whose <source> is not the Caption of its object (another text, other letter case, a blank more, no <source>) is left out, and the search
//     goes on as if the file did not have it: the unit of the main language, of an earlier object, then English. FieldCaption leaves it out too.
//     Without a Caption, or with an empty one, the unit counts whatever its <source> says.
//   - Which entry a language takes: its own (DES), else that of its main language (DEU, a de-DE file), else ENU, else the field name. A
//     de-AT file counts under 3079 only, an es-ES file under 3082 only.
//   - In a report: first the language of the report, then GlobalLanguage, then ENU, also for units.
//   - Unit ids: an extension in the table's app writes "Table <table> - Field/Change <field>". All extensions of one app of another app's table write
//     "TableExtension <name of the extension with the lowest id> - Field/Change <field>".
// Left out: two extensions of one app that both have a unit for the same Caption (AL0570 where the app generates a translation file).

table 66936 "LT QFE Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "S Key"; Integer) { }
        field(10; "Four Two"; Text[50])
        {
            CaptionML = ENU = 'Four Two T ENU', ENG = 'Four Two T ENG', DEU = 'Four Two T DEU', DES = 'Four Two T DES';
        }
        field(11; "Four Enu"; Text[50])
        {
            CaptionML = ENU = 'Four Enu T ENU', ENG = 'Four Enu T ENG', DEU = 'Four Enu T DEU', DES = 'Four Enu T DES';
        }
        field(12; "Four Deu"; Text[50])
        {
            CaptionML = ENU = 'Four Deu T ENU', ENG = 'Four Deu T ENG', DEU = 'Four Deu T DEU', DES = 'Four Deu T DES';
        }
        field(13; "Four Fra"; Text[50])
        {
            CaptionML = ENU = 'Four Fra T ENU', ENG = 'Four Fra T ENG', DEU = 'Four Fra T DEU', DES = 'Four Fra T DES';
        }
        field(14; "Enu Deu"; Text[50])
        {
            CaptionML = ENU = 'Enu Deu T ENU';
        }
        field(15; "Deu Enu"; Text[50])
        {
            CaptionML = DEU = 'Deu Enu T DEU';
        }
        field(16; "Deu Fra"; Text[50])
        {
            CaptionML = DEU = 'Deu Fra T DEU';
        }
        field(17; "None Deu"; Text[50]) { }
        field(18; "Four Capt"; Text[50])
        {
            CaptionML = ENU = 'Four Capt T ENU', ENG = 'Four Capt T ENG', DEU = 'Four Capt T DEU', DES = 'Four Capt T DES';
        }
        field(19; "Capt Two"; Text[50])
        {
            Caption = 'Capt Two T';
        }
        field(20; "Capt 1"; Text[50])
        {
            Caption = 'Capt 1 T';
        }
        field(21; "Capt 2"; Text[50])
        {
            Caption = 'Capt 2 T';
        }
        field(22; "Capt 3"; Text[50])
        {
            Caption = 'Capt 3 T';
        }
        field(23; "ML 1"; Text[50])
        {
            CaptionML = ENU = 'ML 1 T ENU', ENG = 'ML 1 T ENG', DEU = 'ML 1 T DEU', DES = 'ML 1 T DES';
        }
        field(24; "ML 2"; Text[50])
        {
            CaptionML = ENU = 'ML 2 T ENU', ENG = 'ML 2 T ENG', DEU = 'ML 2 T DEU', DES = 'ML 2 T DES';
        }
        field(25; "ML 3"; Text[50])
        {
            CaptionML = ENU = 'ML 3 T ENU', ENG = 'ML 3 T ENG', DEU = 'ML 3 T DEU', DES = 'ML 3 T DES';
        }
        field(26; "Enu 1"; Text[50])
        {
            Caption = 'Enu 1 T';
        }
        field(27; "Enu 2"; Text[50])
        {
            Caption = 'Enu 2 T';
        }
        field(28; "Enu 3"; Text[50])
        {
            Caption = 'Enu 3 T';
        }
        field(29; "CC 12"; Text[50])
        {
            Caption = 'CC 12 T';
        }
        field(30; "CC 23"; Text[50])
        {
            Caption = 'CC 23 T';
        }
        field(31; "CC 13"; Text[50])
        {
            Caption = 'CC 13 T';
        }
        field(32; "CM 12"; Text[50])
        {
            Caption = 'CM 12 T';
        }
        field(33; "MC 12"; Text[50])
        {
            Caption = 'MC 12 T';
        }
        field(34; "MM 23"; Text[50])
        {
            CaptionML = ENU = 'MM 23 T ENU', ENG = 'MM 23 T ENG', DEU = 'MM 23 T DEU', DES = 'MM 23 T DES';
        }
        field(35; "MM 13"; Text[50])
        {
            CaptionML = ENU = 'MM 13 T ENU', ENG = 'MM 13 T ENG', DEU = 'MM 13 T DEU', DES = 'MM 13 T DES';
        }
        field(36; "MM 12"; Text[50]) { }
        field(37; "CCC"; Text[50])
        {
            Caption = 'CCC T';
        }
        field(38; "MMM"; Text[50])
        {
            CaptionML = ENU = 'MMM T ENU', ENG = 'MMM T ENG', DEU = 'MMM T DEU', DES = 'MMM T DES';
        }
        field(39; "MCM"; Text[50])
        {
            CaptionML = ENU = 'MCM T ENU', ENG = 'MCM T ENG', DEU = 'MCM T DEU', DES = 'MCM T DES';
        }
        field(40; "U Base Dan"; Text[50])
        {
            Caption = 'U Base Dan T';
        }
        field(41; "U Base Enu"; Text[50])
        {
            Caption = 'U Base Enu T';
        }
        field(42; "U Capt"; Text[50])
        {
            Caption = 'U Capt T';
        }
        field(43; "U Capt Unit"; Text[50])
        {
            Caption = 'U Capt Unit T';
        }
        field(44; "U Over Dan"; Text[50])
        {
            CaptionML = ENU = 'U Over Dan T ENU', DAN = 'U Over Dan T DAN', DEU = 'U Over Dan T DEU';
        }
        field(45; "U Then Dan"; Text[50])
        {
            Caption = 'U Then Dan T';
        }
        field(46; "Dan Then U"; Text[50])
        {
            Caption = 'Dan Then U T';
        }
        field(47; "U None"; Text[50]) { }
        field(48; "U Beside ML"; Text[50])
        {
            Caption = 'U Beside ML T';
        }
        field(49; "U Four"; Text[50])
        {
            Caption = 'U Four T';
        }
    }
    keys
    {
        key(PK; "S Key") { Clustered = true; }
    }
}

tableextension 66940 "LT QFE Alfa" extends "LT QFE Src"
{
    fields
    {
        modify("Capt 3")
        {
            Caption = 'Capt 3 E3';
        }
        modify("ML 3")
        {
            CaptionML = ENU = 'ML 3 E3 ENU', DEU = 'ML 3 E3 DEU';
        }
        modify("Enu 3")
        {
            CaptionML = DEU = 'Enu 3 E3 DEU', FRA = 'Enu 3 E3 FRA';
        }
        modify("CC 23")
        {
            Caption = 'CC 23 E3';
        }
        modify("CC 13")
        {
            Caption = 'CC 13 E3';
        }
        modify("MM 23")
        {
            CaptionML = DEU = 'MM 23 E3 DEU', FRA = 'MM 23 E3 FRA';
        }
        modify("MM 13")
        {
            CaptionML = ENU = 'MM 13 E3 ENU', DAN = 'MM 13 E3 DAN';
        }
        modify(CCC)
        {
            Caption = 'CCC E3';
        }
        modify(MMM)
        {
            CaptionML = FRA = 'MMM E3 FRA', DAN = 'MMM E3 DAN';
        }
        modify(MCM)
        {
            CaptionML = DEU = 'MCM E3 DEU';
        }
        modify("U Then Dan")
        {
            CaptionML = DAN = 'U Then Dan E3 DAN';
        }
        modify("Dan Then U")
        {
            Caption = 'Dan Then U E3';
        }
        field(66953; "D None Unit"; Text[50]) { }
        field(66956; "D Class"; Text[50])
        {
            Caption = 'D Class E3';
            CaptionClass = '3,Class';
        }
    }
}

tableextension 66939 "LT QFE Mike" extends "LT QFE Src"
{
    fields
    {
        modify("Capt 2")
        {
            Caption = 'Capt 2 E2';
        }
        modify("ML 2")
        {
            CaptionML = ENU = 'ML 2 E2 ENU', DEU = 'ML 2 E2 DEU';
        }
        modify("Enu 2")
        {
            CaptionML = DEU = 'Enu 2 E2 DEU', FRA = 'Enu 2 E2 FRA';
        }
        modify("CC 12")
        {
            Caption = 'CC 12 E2';
        }
        modify("CC 23")
        {
            Caption = 'CC 23 E2';
        }
        modify("CM 12")
        {
            CaptionML = ENU = 'CM 12 E2 ENU', DEU = 'CM 12 E2 DEU';
        }
        modify("MC 12")
        {
            Caption = 'MC 12 E2';
        }
        modify("MM 23")
        {
            CaptionML = ENU = 'MM 23 E2 ENU', DEU = 'MM 23 E2 DEU';
        }
        modify("MM 12")
        {
            CaptionML = DES = 'MM 12 E2 DES', FRA = 'MM 12 E2 FRA';
        }
        modify(CCC)
        {
            Caption = 'CCC E2';
        }
        modify(MMM)
        {
            CaptionML = DEU = 'MMM E2 DEU', FRA = 'MMM E2 FRA';
        }
        modify(MCM)
        {
            Caption = 'MCM E2';
        }
        modify("U Over Dan")
        {
            Caption = 'U Over Dan E2';
        }
        modify("U None")
        {
            Caption = 'U None E2';
        }
        modify("U Four")
        {
            CaptionML = DES = 'U Four E2 DES';
        }
        field(66951; "D Plain"; Text[50])
        {
            Caption = 'D Plain E2';
        }
        field(66954; "D ML"; Text[50])
        {
            CaptionML = ENU = 'D ML E2 ENU', DAN = 'D ML E2 DAN', DES = 'D ML E2 DES';
        }
        field(66957; "D German"; Text[50])
        {
            Caption = 'D German E2';
        }
    }
}

tableextension 66938 "LT QFE Zulu" extends "LT QFE Src"
{
    fields
    {
        modify("Four Two")
        {
            CaptionML = ENU = 'Four Two E1 ENU', DEU = 'Four Two E1 DEU';
        }
        modify("Four Enu")
        {
            CaptionML = ENU = 'Four Enu E1 ENU';
        }
        modify("Four Deu")
        {
            CaptionML = DEU = 'Four Deu E1 DEU';
        }
        modify("Four Fra")
        {
            CaptionML = FRA = 'Four Fra E1 FRA', DES = 'Four Fra E1 DES';
        }
        modify("Enu Deu")
        {
            CaptionML = DEU = 'Enu Deu E1 DEU';
        }
        modify("Deu Enu")
        {
            CaptionML = ENU = 'Deu Enu E1 ENU';
        }
        modify("Deu Fra")
        {
            CaptionML = FRA = 'Deu Fra E1 FRA';
        }
        modify("None Deu")
        {
            CaptionML = DEU = 'None Deu E1 DEU';
        }
        modify("Four Capt")
        {
            Caption = 'Four Capt E1';
        }
        modify("Capt Two")
        {
            CaptionML = ENG = 'Capt Two E1 ENG', DEU = 'Capt Two E1 DEU';
        }
        modify("Capt 1")
        {
            Caption = 'Capt 1 E1';
        }
        modify("ML 1")
        {
            CaptionML = ENU = 'ML 1 E1 ENU', DEU = 'ML 1 E1 DEU';
        }
        modify("Enu 1")
        {
            CaptionML = DEU = 'Enu 1 E1 DEU', FRA = 'Enu 1 E1 FRA';
        }
        modify("CC 12")
        {
            Caption = 'CC 12 E1';
        }
        modify("CC 13")
        {
            Caption = 'CC 13 E1';
        }
        modify("CM 12")
        {
            Caption = 'CM 12 E1';
        }
        modify("MC 12")
        {
            CaptionML = ENU = 'MC 12 E1 ENU', DEU = 'MC 12 E1 DEU';
        }
        modify("MM 13")
        {
            CaptionML = DEU = 'MM 13 E1 DEU', DAN = 'MM 13 E1 DAN';
        }
        modify("MM 12")
        {
            CaptionML = DEU = 'MM 12 E1 DEU';
        }
        modify(CCC)
        {
            Caption = 'CCC E1';
        }
        modify(MMM)
        {
            CaptionML = ENU = 'MMM E1 ENU', DEU = 'MMM E1 DEU';
        }
        modify(MCM)
        {
            CaptionML = ENU = 'MCM E1 ENU', DAN = 'MCM E1 DAN';
        }
        modify("U Base Dan")
        {
            CaptionML = DAN = 'U Base Dan E1 DAN';
        }
        modify("U Base Enu")
        {
            CaptionML = ENU = 'U Base Enu E1 ENU', DEU = 'U Base Enu E1 DEU';
        }
        modify("U Capt")
        {
            Caption = 'U Capt E1';
        }
        modify("U Capt Unit")
        {
            Caption = 'U Capt Unit E1';
        }
        modify("U Then Dan")
        {
            Caption = 'U Then Dan E1';
        }
        modify("Dan Then U")
        {
            CaptionML = DAN = 'Dan Then U E1 DAN', DEU = 'Dan Then U E1 DEU';
        }
        modify("U Beside ML")
        {
            CaptionML = ENU = 'U Beside ML E1 ENU';
        }
        field(66950; "D Unit"; Text[50])
        {
            Caption = 'D Unit E1';
        }
        field(66952; "D None"; Text[50]) { }
        field(66955; "D ML Unit"; Text[50])
        {
            CaptionML = ENU = 'D ML Unit E1 ENU';
        }
    }
}

table 66937 "LT QFE Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(10; "H Four Two"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."Four Two");
            Editable = false;
        }
        field(11; "H Four Enu"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."Four Enu");
            Editable = false;
        }
        field(12; "H Four Deu"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."Four Deu");
            Editable = false;
        }
        field(13; "H Four Fra"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."Four Fra");
            Editable = false;
        }
        field(14; "H Enu Deu"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."Enu Deu");
            Editable = false;
        }
        field(15; "H Deu Enu"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."Deu Enu");
            Editable = false;
        }
        field(16; "H Deu Fra"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."Deu Fra");
            Editable = false;
        }
        field(17; "H None Deu"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."None Deu");
            Editable = false;
        }
        field(18; "H Four Capt"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."Four Capt");
            Editable = false;
        }
        field(19; "H Capt Two"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."Capt Two");
            Editable = false;
        }
        field(20; "H Capt 1"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."Capt 1");
            Editable = false;
        }
        field(21; "H Capt 2"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."Capt 2");
            Editable = false;
        }
        field(22; "H Capt 3"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."Capt 3");
            Editable = false;
        }
        field(23; "H ML 1"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."ML 1");
            Editable = false;
        }
        field(24; "H ML 2"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."ML 2");
            Editable = false;
        }
        field(25; "H ML 3"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."ML 3");
            Editable = false;
        }
        field(26; "H Enu 1"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."Enu 1");
            Editable = false;
        }
        field(27; "H Enu 2"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."Enu 2");
            Editable = false;
        }
        field(28; "H Enu 3"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."Enu 3");
            Editable = false;
        }
        field(29; "H CC 12"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."CC 12");
            Editable = false;
        }
        field(30; "H CC 23"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."CC 23");
            Editable = false;
        }
        field(31; "H CC 13"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."CC 13");
            Editable = false;
        }
        field(32; "H CM 12"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."CM 12");
            Editable = false;
        }
        field(33; "H MC 12"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."MC 12");
            Editable = false;
        }
        field(34; "H MM 23"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."MM 23");
            Editable = false;
        }
        field(35; "H MM 13"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."MM 13");
            Editable = false;
        }
        field(36; "H MM 12"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."MM 12");
            Editable = false;
        }
        field(37; "H CCC"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."CCC");
            Editable = false;
        }
        field(38; "H MMM"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."MMM");
            Editable = false;
        }
        field(39; "H MCM"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."MCM");
            Editable = false;
        }
        field(40; "H U Base Dan"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."U Base Dan");
            Editable = false;
        }
        field(41; "H U Base Enu"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."U Base Enu");
            Editable = false;
        }
        field(42; "H U Capt"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."U Capt");
            Editable = false;
        }
        field(43; "H U Capt Unit"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."U Capt Unit");
            Editable = false;
        }
        field(44; "H U Over Dan"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."U Over Dan");
            Editable = false;
        }
        field(45; "H U Then Dan"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."U Then Dan");
            Editable = false;
        }
        field(46; "H Dan Then U"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."Dan Then U");
            Editable = false;
        }
        field(47; "H U None"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."U None");
            Editable = false;
        }
        field(48; "H U Beside ML"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."U Beside ML");
            Editable = false;
        }
        field(49; "H U Four"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."U Four");
            Editable = false;
        }
        field(50; "H D Unit"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."D Unit");
            Editable = false;
        }
        field(51; "H D Plain"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."D Plain");
            Editable = false;
        }
        field(52; "H D None"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."D None");
            Editable = false;
        }
        field(53; "H D None Unit"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."D None Unit");
            Editable = false;
        }
        field(54; "H D ML"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."D ML");
            Editable = false;
        }
        field(55; "H D ML Unit"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."D ML Unit");
            Editable = false;
        }
        field(56; "H D Class"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."D Class");
            Editable = false;
        }
        field(57; "H D German"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFE Src"."D German");
            Editable = false;
        }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

tableextension 66942 "LT QFE Union Alfa" extends Union
{
    fields
    {
        modify(Address)
        {
            Caption = 'Address X2';
        }
        modify("Address 2")
        {
            Caption = 'Address 2 X2';
        }
        modify("Home Page")
        {
            CaptionML = DEU = 'Home Page X2 DEU';
        }
        modify("E-Mail")
        {
            Caption = 'E-Mail X2';
        }
        field(66918; "X None"; Text[50]) { }
        field(66919; "X None Unit"; Text[50]) { }
        field(66920; "X ML"; Text[50])
        {
            CaptionML = ENU = 'X ML X2 ENU', DEU = 'X ML X2 DEU';
        }
        modify("C Changed Unit")
        {
            Caption = 'C Changed Unit X2';
        }
    }
}

tableextension 66941 "LT QFE Union Zulu" extends Union
{
    fields
    {
        modify(Name)
        {
            Caption = 'Name X1';
        }
        modify(City)
        {
            CaptionML = DAN = 'City X1 DAN', DEU = 'City X1 DEU';
        }
        modify("Home Page")
        {
            Caption = 'Home Page X1';
        }
        modify("E-Mail")
        {
            Caption = 'E-Mail X1';
        }
        field(66916; "X Unit"; Text[50])
        {
            Caption = 'X Unit X1';
        }
        field(66917; "X Plain"; Text[50])
        {
            Caption = 'X Plain X1';
        }
        field(66921; "X Class"; Text[50])
        {
            Caption = 'X Class X1';
            CaptionClass = '3,Class';
        }
        modify("C Changed")
        {
            CaptionML = DEU = 'C Changed X1 DEU';
        }
    }
}

table 66944 "LT QFE Union Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(10; "H Name"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup(Union."Name");
            Editable = false;
        }
        field(11; "H Address"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup(Union."Address");
            Editable = false;
        }
        field(12; "H City"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup(Union."City");
            Editable = false;
        }
        field(13; "H Address 2"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup(Union."Address 2");
            Editable = false;
        }
        field(14; "H Home Page"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup(Union."Home Page");
            Editable = false;
        }
        field(15; "H E-Mail"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup(Union."E-Mail");
            Editable = false;
        }
        field(16; "H X Unit"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup(Union."X Unit");
            Editable = false;
        }
        field(17; "H X Plain"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup(Union."X Plain");
            Editable = false;
        }
        field(18; "H X None"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup(Union."X None");
            Editable = false;
        }
        field(19; "H X None Unit"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup(Union."X None Unit");
            Editable = false;
        }
        field(20; "H X ML"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup(Union."X ML");
            Editable = false;
        }
        field(21; "H X Class"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup(Union."X Class");
            Editable = false;
        }
        field(22; "H C Unit"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup(Union."C Unit");
            Editable = false;
        }
        field(23; "H C Changed"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup(Union."C Changed");
            Editable = false;
        }
        field(24; "H C Changed Unit"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup(Union."C Changed Unit");
            Editable = false;
        }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

tableextension 66943 "LT QFE TX Main" extends "LT TX QFE Src"
{
    fields
    {
        modify("O XM R")
        {
            Caption = 'O XM R XM';
        }
        modify("O XM S1")
        {
            Caption = 'O XM S1 XM';
        }
        modify("O XM S2")
        {
            Caption = 'O XM S2 XM';
        }
        modify("O All")
        {
            Caption = 'O All XM';
        }
        modify("A Two")
        {
            Caption = 'A Two XM';
        }
    }
}

table 66945 "LT QFE TX Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(10; "H O Q S1"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT TX QFE Src"."O Q S1");
            Editable = false;
        }
        field(11; "H O R S1"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT TX QFE Src"."O R S1");
            Editable = false;
        }
        field(12; "H O R Q"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT TX QFE Src"."O R Q");
            Editable = false;
        }
        field(13; "H O S1 S2"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT TX QFE Src"."O S1 S2");
            Editable = false;
        }
        field(14; "H O S2 R"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT TX QFE Src"."O S2 R");
            Editable = false;
        }
        field(15; "H O XM R"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT TX QFE Src"."O XM R");
            Editable = false;
        }
        field(16; "H O XM S1"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT TX QFE Src"."O XM S1");
            Editable = false;
        }
        field(17; "H O XM S2"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT TX QFE Src"."O XM S2");
            Editable = false;
        }
        field(18; "H O All"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT TX QFE Src"."O All");
            Editable = false;
        }
        field(19; "H O ML"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT TX QFE Src"."O ML");
            Editable = false;
        }
        field(20; "H A Unit"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT TX QFE Src"."A Unit");
            Editable = false;
        }
        field(21; "H A Dan"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT TX QFE Src"."A Dan");
            Editable = false;
        }
        field(22; "H A Base"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT TX QFE Src"."A Base");
            Editable = false;
        }
        field(23; "H A Two"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT TX QFE Src"."A Two");
            Editable = false;
        }
        field(24; "H F English"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT TX QFE Src"."F English");
            Editable = false;
        }
        field(25; "H F German"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT TX QFE Src"."F German");
            Editable = false;
        }
        field(26; "H F Austrian"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT TX QFE Src"."F Austrian");
            Editable = false;
        }
        field(27; "H F Both German"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT TX QFE Src"."F Both German");
            Editable = false;
        }
        field(28; "H F Spanish"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT TX QFE Src"."F Spanish");
            Editable = false;
        }
        field(29; "H F Engl German"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT TX QFE Src"."F Engl German");
            Editable = false;
        }
        field(30; "H F Engl None"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT TX QFE Src"."F Engl None");
            Editable = false;
        }
        field(31; "H F Engl ML"; Text[100])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT TX QFE Src"."F Engl ML");
            Editable = false;
        }
        field(32; "H W Good"; Text[50])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT TX QFE Src"."W Good");
        }
        field(33; "H W Old"; Text[50])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT TX QFE Src"."W Old");
        }
        field(34; "H W Case"; Text[50])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT TX QFE Src"."W Case");
        }
        field(35; "H W Space"; Text[50])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT TX QFE Src"."W Space");
        }
        field(36; "H W Name"; Text[50])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT TX QFE Src"."W Name");
        }
        field(37; "H W Missing"; Text[50])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT TX QFE Src"."W Missing");
        }
        field(38; "H W None"; Text[50])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT TX QFE Src"."W None");
        }
        field(39; "H W Empty"; Text[50])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT TX QFE Src"."W Empty");
        }
        field(40; "H W Old Dan"; Text[50])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT TX QFE Src"."W Old Dan");
        }
        field(41; "H W Old Engl"; Text[50])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT TX QFE Src"."W Old Engl");
        }
        field(42; "H W Old Austr"; Text[50])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT TX QFE Src"."W Old Austr");
        }
        field(43; "H W Ext Old"; Text[50])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT TX QFE Src"."W Ext Old");
        }
        field(44; "H W Ext Falls"; Text[50])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT TX QFE Src"."W Ext Falls");
        }
        field(45; "H W Ext Good"; Text[50])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT TX QFE Src"."W Ext Good");
        }
        field(46; "H W Ext None"; Text[50])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT TX QFE Src"."W Ext None");
        }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

query 66946 "LT QFE Flow ByEntry"
{
    QueryType = Normal;

    elements
    {
        dataitem(Item; "LT QFE Host")
        {
            column(FourTwo; "H Four Two") { }
            column(FourEnu; "H Four Enu") { }
            column(FourDeu; "H Four Deu") { }
            column(FourFra; "H Four Fra") { }
            column(EnuDeu; "H Enu Deu") { }
            column(DeuEnu; "H Deu Enu") { }
            column(DeuFra; "H Deu Fra") { }
            column(NoneDeu; "H None Deu") { }
            column(FourCapt; "H Four Capt") { }
            column(CaptTwo; "H Capt Two") { }
        }
    }
}

query 66947 "LT QFE Normal ByEntry"
{
    QueryType = Normal;

    elements
    {
        dataitem(Item; "LT QFE Src")
        {
            column(FourTwo; "Four Two") { }
            column(FourEnu; "Four Enu") { }
            column(FourDeu; "Four Deu") { }
            column(FourFra; "Four Fra") { }
            column(EnuDeu; "Enu Deu") { }
            column(DeuEnu; "Deu Enu") { }
            column(DeuFra; "Deu Fra") { }
            column(NoneDeu; "None Deu") { }
            column(FourCapt; "Four Capt") { }
            column(CaptTwo; "Capt Two") { }
        }
    }
}

query 66948 "LT QFE Flow OneOfThree"
{
    QueryType = Normal;

    elements
    {
        dataitem(Item; "LT QFE Host")
        {
            column(Capt1; "H Capt 1") { }
            column(Capt2; "H Capt 2") { }
            column(Capt3; "H Capt 3") { }
            column(ML1; "H ML 1") { }
            column(ML2; "H ML 2") { }
            column(ML3; "H ML 3") { }
            column(Enu1; "H Enu 1") { }
            column(Enu2; "H Enu 2") { }
            column(Enu3; "H Enu 3") { }
        }
    }
}

query 66949 "LT QFE Normal OneOfThree"
{
    QueryType = Normal;

    elements
    {
        dataitem(Item; "LT QFE Src")
        {
            column(Capt1; "Capt 1") { }
            column(Capt2; "Capt 2") { }
            column(Capt3; "Capt 3") { }
            column(ML1; "ML 1") { }
            column(ML2; "ML 2") { }
            column(ML3; "ML 3") { }
            column(Enu1; "Enu 1") { }
            column(Enu2; "Enu 2") { }
            column(Enu3; "Enu 3") { }
        }
    }
}

query 66950 "LT QFE Flow SeveralOfThree"
{
    QueryType = Normal;

    elements
    {
        dataitem(Item; "LT QFE Host")
        {
            column(CC12; "H CC 12") { }
            column(CC23; "H CC 23") { }
            column(CC13; "H CC 13") { }
            column(CM12; "H CM 12") { }
            column(MC12; "H MC 12") { }
            column(MM23; "H MM 23") { }
            column(MM13; "H MM 13") { }
            column(MM12; "H MM 12") { }
            column(CCC; "H CCC") { }
            column(MMM; "H MMM") { }
            column(MCM; "H MCM") { }
        }
    }
}

query 66951 "LT QFE Normal SeveralOfThree"
{
    QueryType = Normal;

    elements
    {
        dataitem(Item; "LT QFE Src")
        {
            column(CC12; "CC 12") { }
            column(CC23; "CC 23") { }
            column(CC13; "CC 13") { }
            column(CM12; "CM 12") { }
            column(MC12; "MC 12") { }
            column(MM23; "MM 23") { }
            column(MM13; "MM 13") { }
            column(MM12; "MM 12") { }
            column(CCC; "CCC") { }
            column(MMM; "MMM") { }
            column(MCM; "MCM") { }
        }
    }
}

query 66952 "LT QFE Flow Units"
{
    QueryType = Normal;

    elements
    {
        dataitem(Item; "LT QFE Host")
        {
            column(UBaseDan; "H U Base Dan") { }
            column(UBaseEnu; "H U Base Enu") { }
            column(UCapt; "H U Capt") { }
            column(UCaptUnit; "H U Capt Unit") { }
            column(UOverDan; "H U Over Dan") { }
            column(UThenDan; "H U Then Dan") { }
            column(DanThenU; "H Dan Then U") { }
            column(UNone; "H U None") { }
            column(UBesideML; "H U Beside ML") { }
            column(UFour; "H U Four") { }
        }
    }
}

query 66953 "LT QFE Normal Units"
{
    QueryType = Normal;

    elements
    {
        dataitem(Item; "LT QFE Src")
        {
            column(UBaseDan; "U Base Dan") { }
            column(UBaseEnu; "U Base Enu") { }
            column(UCapt; "U Capt") { }
            column(UCaptUnit; "U Capt Unit") { }
            column(UOverDan; "U Over Dan") { }
            column(UThenDan; "U Then Dan") { }
            column(DanThenU; "Dan Then U") { }
            column(UNone; "U None") { }
            column(UBesideML; "U Beside ML") { }
            column(UFour; "U Four") { }
        }
    }
}

query 66954 "LT QFE Flow Declared"
{
    QueryType = Normal;

    elements
    {
        dataitem(Item; "LT QFE Host")
        {
            column(DUnit; "H D Unit") { }
            column(DPlain; "H D Plain") { }
            column(DNone; "H D None") { }
            column(DNoneUnit; "H D None Unit") { }
            column(DML; "H D ML") { }
            column(DMLUnit; "H D ML Unit") { }
            column(DClass; "H D Class") { }
            column(DGerman; "H D German") { }
        }
    }
}

query 66955 "LT QFE Normal Declared"
{
    QueryType = Normal;

    elements
    {
        dataitem(Item; "LT QFE Src")
        {
            column(DUnit; "D Unit") { }
            column(DPlain; "D Plain") { }
            column(DNone; "D None") { }
            column(DNoneUnit; "D None Unit") { }
            column(DML; "D ML") { }
            column(DMLUnit; "D ML Unit") { }
            column(DClass; "D Class") { }
            column(DGerman; "D German") { }
        }
    }
}

query 66956 "LT QFE Flow Foreign"
{
    QueryType = Normal;

    elements
    {
        dataitem(Item; "LT QFE Union Host")
        {
            column(Name; "H Name") { }
            column(Address; "H Address") { }
            column(City; "H City") { }
            column(Address2; "H Address 2") { }
            column(HomePage; "H Home Page") { }
            column(EMail; "H E-Mail") { }
            column(XUnit; "H X Unit") { }
            column(XPlain; "H X Plain") { }
            column(XNone; "H X None") { }
            column(XNoneUnit; "H X None Unit") { }
            column(XML; "H X ML") { }
            column(XClass; "H X Class") { }
            column(CUnit; "H C Unit") { }
            column(CChanged; "H C Changed") { }
            column(CChangedUnit; "H C Changed Unit") { }
        }
    }
}

query 66957 "LT QFE Normal Foreign"
{
    QueryType = Normal;

    elements
    {
        dataitem(Item; "Union")
        {
            column(Name; "Name") { }
            column(Address; "Address") { }
            column(City; "City") { }
            column(Address2; "Address 2") { }
            column(HomePage; "Home Page") { }
            column(EMail; "E-Mail") { }
            column(XUnit; "X Unit") { }
            column(XPlain; "X Plain") { }
            column(XNone; "X None") { }
            column(XNoneUnit; "X None Unit") { }
            column(XML; "X ML") { }
            column(XClass; "X Class") { }
            column(CUnit; "C Unit") { }
            column(CChanged; "C Changed") { }
            column(CChangedUnit; "C Changed Unit") { }
        }
    }
}

query 66958 "LT QFE Flow AcrossApps"
{
    QueryType = Normal;

    elements
    {
        dataitem(Item; "LT QFE TX Host")
        {
            column(OQS1; "H O Q S1") { }
            column(ORS1; "H O R S1") { }
            column(ORQ; "H O R Q") { }
            column(OS1S2; "H O S1 S2") { }
            column(OS2R; "H O S2 R") { }
            column(OXMR; "H O XM R") { }
            column(OXMS1; "H O XM S1") { }
            column(OXMS2; "H O XM S2") { }
            column(OAll; "H O All") { }
            column(OML; "H O ML") { }
        }
    }
}

query 66959 "LT QFE Normal AcrossApps"
{
    QueryType = Normal;

    elements
    {
        dataitem(Item; "LT TX QFE Src")
        {
            column(OQS1; "O Q S1") { }
            column(ORS1; "O R S1") { }
            column(ORQ; "O R Q") { }
            column(OS1S2; "O S1 S2") { }
            column(OS2R; "O S2 R") { }
            column(OXMR; "O XM R") { }
            column(OXMS1; "O XM S1") { }
            column(OXMS2; "O XM S2") { }
            column(OAll; "O All") { }
            column(OML; "O ML") { }
        }
    }
}

query 66960 "LT QFE Flow UnitsAcrossApps"
{
    QueryType = Normal;

    elements
    {
        dataitem(Item; "LT QFE TX Host")
        {
            column(AUnit; "H A Unit") { }
            column(ADan; "H A Dan") { }
            column(ABase; "H A Base") { }
            column(ATwo; "H A Two") { }
        }
    }
}

query 66961 "LT QFE Normal UnitsAcrossApps"
{
    QueryType = Normal;

    elements
    {
        dataitem(Item; "LT TX QFE Src")
        {
            column(AUnit; "A Unit") { }
            column(ADan; "A Dan") { }
            column(ABase; "A Base") { }
            column(ATwo; "A Two") { }
        }
    }
}

query 66964 "LT QFE Flow UnitSources"
{
    QueryType = Normal;

    elements
    {
        dataitem(Item; "LT QFE TX Host")
        {
            column(WGood; "H W Good") { }
            column(WOld; "H W Old") { }
            column(WCase; "H W Case") { }
            column(WSpace; "H W Space") { }
            column(WName; "H W Name") { }
            column(WMissing; "H W Missing") { }
            column(WNone; "H W None") { }
            column(WEmpty; "H W Empty") { }
            column(WOldDan; "H W Old Dan") { }
            column(WOldEngl; "H W Old Engl") { }
            column(WOldAustr; "H W Old Austr") { }
            column(WExtOld; "H W Ext Old") { }
            column(WExtFalls; "H W Ext Falls") { }
            column(WExtGood; "H W Ext Good") { }
            column(WExtNone; "H W Ext None") { }
        }
    }
}

query 66965 "LT QFE Normal UnitSources"
{
    QueryType = Normal;

    elements
    {
        dataitem(Item; "LT TX QFE Src")
        {
            column(WGood; "W Good") { }
            column(WOld; "W Old") { }
            column(WCase; "W Case") { }
            column(WSpace; "W Space") { }
            column(WName; "W Name") { }
            column(WMissing; "W Missing") { }
            column(WNone; "W None") { }
            column(WEmpty; "W Empty") { }
            column(WOldDan; "W Old Dan") { }
            column(WOldEngl; "W Old Engl") { }
            column(WOldAustr; "W Old Austr") { }
            column(WExtOld; "W Ext Old") { }
            column(WExtFalls; "W Ext Falls") { }
            column(WExtGood; "W Ext Good") { }
            column(WExtNone; "W Ext None") { }
        }
    }
}

query 66962 "LT QFE Flow FileCultures"
{
    QueryType = Normal;

    elements
    {
        dataitem(Item; "LT QFE TX Host")
        {
            column(FEnglish; "H F English") { }
            column(FGerman; "H F German") { }
            column(FAustrian; "H F Austrian") { }
            column(FBothGerman; "H F Both German") { }
            column(FSpanish; "H F Spanish") { }
            column(FEnglGerman; "H F Engl German") { }
            column(FEnglNone; "H F Engl None") { }
            column(FEnglML; "H F Engl ML") { }
        }
    }
}

query 66963 "LT QFE Normal FileCultures"
{
    QueryType = Normal;

    elements
    {
        dataitem(Item; "LT TX QFE Src")
        {
            column(FEnglish; "F English") { }
            column(FGerman; "F German") { }
            column(FAustrian; "F Austrian") { }
            column(FBothGerman; "F Both German") { }
            column(FSpanish; "F Spanish") { }
            column(FEnglGerman; "F Engl German") { }
            column(FEnglNone; "F Engl None") { }
            column(FEnglML; "F Engl ML") { }
        }
    }
}

report 66968 "LT QFE Language Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Loop; Integer)
        {
            DataItemTableView = where(Number = const(1));
        }
    }

    trigger OnPreReport()
    begin
        CurrReport.Language := LanguageId;
        Names.Add(ColumnNames());
    end;

    procedure SetUp(NewLanguageId: Integer; NewFlow: Boolean; NewNames: List of [Text])
    begin
        LanguageId := NewLanguageId;
        Flow := NewFlow;
        Names := NewNames;
    end;

    local procedure ColumnNames(): Text
    var
        FlowUnits: Query "LT QFE Flow Units";
        FlowForeign: Query "LT QFE Flow Foreign";
        NormalUnits: Query "LT QFE Normal Units";
        NormalForeign: Query "LT QFE Normal Foreign";
    begin
        if Flow then
            exit(FlowUnits.ColumnCaption(UBaseDan) + ' | ' +
                FlowUnits.ColumnCaption(UBaseEnu) + ' | ' +
                FlowUnits.ColumnCaption(UCapt) + ' | ' +
                FlowUnits.ColumnCaption(UCaptUnit) + ' | ' +
                FlowUnits.ColumnCaption(UOverDan) + ' | ' +
                FlowUnits.ColumnCaption(UThenDan) + ' | ' +
                FlowUnits.ColumnCaption(DanThenU) + ' | ' +
                FlowUnits.ColumnCaption(UNone) + ' | ' +
                FlowUnits.ColumnCaption(UBesideML) + ' | ' +
                FlowUnits.ColumnCaption(UFour) + ' | ' +
                FlowForeign.ColumnCaption(Name) + ' | ' +
                FlowForeign.ColumnCaption(Address) + ' | ' +
                FlowForeign.ColumnCaption(City) + ' | ' +
                FlowForeign.ColumnCaption(Address2) + ' | ' +
                FlowForeign.ColumnCaption(HomePage));
        exit(NormalUnits.ColumnCaption(UBaseDan) + ' | ' +
                NormalUnits.ColumnCaption(UBaseEnu) + ' | ' +
                NormalUnits.ColumnCaption(UCapt) + ' | ' +
                NormalUnits.ColumnCaption(UCaptUnit) + ' | ' +
                NormalUnits.ColumnCaption(UOverDan) + ' | ' +
                NormalUnits.ColumnCaption(UThenDan) + ' | ' +
                NormalUnits.ColumnCaption(DanThenU) + ' | ' +
                NormalUnits.ColumnCaption(UNone) + ' | ' +
                NormalUnits.ColumnCaption(UBesideML) + ' | ' +
                NormalUnits.ColumnCaption(UFour) + ' | ' +
                NormalForeign.ColumnCaption(Name) + ' | ' +
                NormalForeign.ColumnCaption(Address) + ' | ' +
                NormalForeign.ColumnCaption(City) + ' | ' +
                NormalForeign.ColumnCaption(Address2) + ' | ' +
                NormalForeign.ColumnCaption(HomePage));
    end;

    var
        Names: List of [Text];
        LanguageId: Integer;
        Flow: Boolean;
}

codeunit 66969 "LT QFE Caption Setters"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ColumnCaption_FlowField_CaptionMLEntries()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveLanguages(Observer, 'FlowByEntry', '1033,2057,1031,2055,1036');
        Observer.Expect('1033', 'Four Two E1 ENU: X, Capt Two T: X / Four Two E1 ENU | Four Enu E1 ENU | Four Deu T ENU | Four Fra T ENU | Enu Deu T ENU | Deu Enu E1 ENU | Deu Fra | None Deu | Four Capt E1 | Capt Two T');
        Observer.Expect('2057', 'Four Two T ENG: X, Capt Two E1 ENG: X / Four Two T ENG | Four Enu T ENG | Four Deu T ENG | Four Fra T ENG | Enu Deu T ENU | Deu Enu E1 ENU | Deu Fra | None Deu | Four Capt T ENG | Capt Two E1 ENG');
        Observer.Expect('1031', 'Four Two E1 DEU: X, Capt Two E1 DEU: X / Four Two E1 DEU | Four Enu T DEU | Four Deu E1 DEU | Four Fra T DEU | Enu Deu E1 DEU | Deu Enu T DEU | Deu Fra T DEU | None Deu E1 DEU | Four Capt T DEU | Capt Two E1 DEU');
        Observer.Expect('2055', 'Four Two T DES: X, Capt Two E1 DEU: X / Four Two T DES | Four Enu T DES | Four Deu T DES | Four Fra E1 DES | Enu Deu E1 DEU | Deu Enu T DEU | Deu Fra T DEU | None Deu E1 DEU | Four Capt T DES | Capt Two E1 DEU');
        Observer.Expect('1036', 'Four Two E1 ENU: X, Capt Two T: X / Four Two E1 ENU | Four Enu E1 ENU | Four Deu T ENU | Four Fra E1 FRA | Enu Deu T ENU | Deu Enu E1 ENU | Deu Fra E1 FRA | None Deu | Four Capt E1 | Capt Two T');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_NormalField_CaptionMLEntries_Control()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveLanguages(Observer, 'NormalByEntry', '1033,2057,1031,2055,1036');
        Observer.Expect('1033', 'Four Two E1 ENU: X, Capt Two T: X / Four Two E1 ENU | Four Enu E1 ENU | Four Deu T ENU | Four Fra T ENU | Enu Deu T ENU | Deu Enu E1 ENU | Deu Fra | None Deu | Four Capt E1 | Capt Two T');
        Observer.Expect('2057', 'Four Two T ENG: X, Capt Two E1 ENG: X / Four Two T ENG | Four Enu T ENG | Four Deu T ENG | Four Fra T ENG | Enu Deu T ENU | Deu Enu E1 ENU | Deu Fra | None Deu | Four Capt T ENG | Capt Two E1 ENG');
        Observer.Expect('1031', 'Four Two E1 DEU: X, Capt Two E1 DEU: X / Four Two E1 DEU | Four Enu T DEU | Four Deu E1 DEU | Four Fra T DEU | Enu Deu E1 DEU | Deu Enu T DEU | Deu Fra T DEU | None Deu E1 DEU | Four Capt T DEU | Capt Two E1 DEU');
        Observer.Expect('2055', 'Four Two T DES: X, Capt Two E1 DEU: X / Four Two T DES | Four Enu T DES | Four Deu T DES | Four Fra E1 DES | Enu Deu E1 DEU | Deu Enu T DEU | Deu Fra T DEU | None Deu E1 DEU | Four Capt T DES | Capt Two E1 DEU');
        Observer.Expect('1036', 'Four Two E1 ENU: X, Capt Two T: X / Four Two E1 ENU | Four Enu E1 ENU | Four Deu T ENU | Four Fra E1 FRA | Enu Deu T ENU | Deu Enu E1 ENU | Deu Fra E1 FRA | None Deu | Four Capt E1 | Capt Two T');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_FlowField_OneOfThreeExtensions()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveLanguages(Observer, 'FlowOneOfThree', '1033,2057,1031,2055,1036');
        Observer.Expect('1033', 'Capt 1 E1: X, Enu 3 T: X / Capt 1 E1 | Capt 2 E2 | Capt 3 E3 | ML 1 E1 ENU | ML 2 E2 ENU | ML 3 E3 ENU | Enu 1 T | Enu 2 T | Enu 3 T');
        Observer.Expect('2057', 'Capt 1 E1: X, Enu 3 T: X / Capt 1 E1 | Capt 2 E2 | Capt 3 E3 | ML 1 T ENG | ML 2 T ENG | ML 3 T ENG | Enu 1 T | Enu 2 T | Enu 3 T');
        Observer.Expect('1031', 'Capt 1 E1: X, Enu 3 E3 DEU: X / Capt 1 E1 | Capt 2 E2 | Capt 3 E3 | ML 1 E1 DEU | ML 2 E2 DEU | ML 3 E3 DEU | Enu 1 E1 DEU | Enu 2 E2 DEU | Enu 3 E3 DEU');
        Observer.Expect('2055', 'Capt 1 E1: X, Enu 3 E3 DEU: X / Capt 1 E1 | Capt 2 E2 | Capt 3 E3 | ML 1 T DES | ML 2 T DES | ML 3 T DES | Enu 1 E1 DEU | Enu 2 E2 DEU | Enu 3 E3 DEU');
        Observer.Expect('1036', 'Capt 1 E1: X, Enu 3 E3 FRA: X / Capt 1 E1 | Capt 2 E2 | Capt 3 E3 | ML 1 E1 ENU | ML 2 E2 ENU | ML 3 E3 ENU | Enu 1 E1 FRA | Enu 2 E2 FRA | Enu 3 E3 FRA');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_NormalField_OneOfThreeExtensions_Control()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveLanguages(Observer, 'NormalOneOfThree', '1033,2057,1031,2055,1036');
        Observer.Expect('1033', 'Capt 1 E1: X, Enu 3 T: X / Capt 1 E1 | Capt 2 E2 | Capt 3 E3 | ML 1 E1 ENU | ML 2 E2 ENU | ML 3 E3 ENU | Enu 1 T | Enu 2 T | Enu 3 T');
        Observer.Expect('2057', 'Capt 1 E1: X, Enu 3 T: X / Capt 1 E1 | Capt 2 E2 | Capt 3 E3 | ML 1 T ENG | ML 2 T ENG | ML 3 T ENG | Enu 1 T | Enu 2 T | Enu 3 T');
        Observer.Expect('1031', 'Capt 1 E1: X, Enu 3 E3 DEU: X / Capt 1 E1 | Capt 2 E2 | Capt 3 E3 | ML 1 E1 DEU | ML 2 E2 DEU | ML 3 E3 DEU | Enu 1 E1 DEU | Enu 2 E2 DEU | Enu 3 E3 DEU');
        Observer.Expect('2055', 'Capt 1 E1: X, Enu 3 E3 DEU: X / Capt 1 E1 | Capt 2 E2 | Capt 3 E3 | ML 1 T DES | ML 2 T DES | ML 3 T DES | Enu 1 E1 DEU | Enu 2 E2 DEU | Enu 3 E3 DEU');
        Observer.Expect('1036', 'Capt 1 E1: X, Enu 3 E3 FRA: X / Capt 1 E1 | Capt 2 E2 | Capt 3 E3 | ML 1 E1 ENU | ML 2 E2 ENU | ML 3 E3 ENU | Enu 1 E1 FRA | Enu 2 E2 FRA | Enu 3 E3 FRA');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_FlowField_SeveralExtensions()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveLanguages(Observer, 'FlowSeveralOfThree', '1033,2057,1031,2055,1036,1030');
        Observer.Expect('1033', 'CC 12 E2: X, MCM E2: X / CC 12 E2 | CC 23 E3 | CC 13 E3 | CM 12 E2 ENU | MC 12 E2 | MM 23 E2 ENU | MM 13 E3 ENU | MM 12 | CCC E3 | MMM E1 ENU | MCM E2');
        Observer.Expect('2057', 'CC 12 E2: X, MCM T ENG: X / CC 12 E2 | CC 23 E3 | CC 13 E3 | CM 12 E2 ENU | MC 12 E2 | MM 23 T ENG | MM 13 T ENG | MM 12 | CCC E3 | MMM T ENG | MCM T ENG');
        Observer.Expect('1031', 'CC 12 E2: X, MCM E3 DEU: X / CC 12 E2 | CC 23 E3 | CC 13 E3 | CM 12 E2 DEU | MC 12 E1 DEU | MM 23 E3 DEU | MM 13 E1 DEU | MM 12 E1 DEU | CCC E3 | MMM E2 DEU | MCM E3 DEU');
        Observer.Expect('2055', 'CC 12 E2: X, MCM T DES: X / CC 12 E2 | CC 23 E3 | CC 13 E3 | CM 12 E2 DEU | MC 12 E1 DEU | MM 23 T DES | MM 13 T DES | MM 12 E2 DES | CCC E3 | MMM T DES | MCM T DES');
        Observer.Expect('1036', 'CC 12 E2: X, MCM E2: X / CC 12 E2 | CC 23 E3 | CC 13 E3 | CM 12 E2 ENU | MC 12 E2 | MM 23 E3 FRA | MM 13 E3 ENU | MM 12 E2 FRA | CCC E3 | MMM E3 FRA | MCM E2');
        Observer.Expect('1030', 'CC 12 E2: X, MCM E1 DAN: X / CC 12 E2 | CC 23 E3 | CC 13 E3 | CM 12 E2 ENU | MC 12 E2 | MM 23 E2 ENU | MM 13 E3 DAN | MM 12 | CCC E3 | MMM E3 DAN | MCM E1 DAN');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_NormalField_SeveralExtensions_Control()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveLanguages(Observer, 'NormalSeveralOfThree', '1033,2057,1031,2055,1036,1030');
        Observer.Expect('1033', 'CC 12 E2: X, MCM E2: X / CC 12 E2 | CC 23 E3 | CC 13 E3 | CM 12 E2 ENU | MC 12 E2 | MM 23 E2 ENU | MM 13 E3 ENU | MM 12 | CCC E3 | MMM E1 ENU | MCM E2');
        Observer.Expect('2057', 'CC 12 E2: X, MCM T ENG: X / CC 12 E2 | CC 23 E3 | CC 13 E3 | CM 12 E2 ENU | MC 12 E2 | MM 23 T ENG | MM 13 T ENG | MM 12 | CCC E3 | MMM T ENG | MCM T ENG');
        Observer.Expect('1031', 'CC 12 E2: X, MCM E3 DEU: X / CC 12 E2 | CC 23 E3 | CC 13 E3 | CM 12 E2 DEU | MC 12 E1 DEU | MM 23 E3 DEU | MM 13 E1 DEU | MM 12 E1 DEU | CCC E3 | MMM E2 DEU | MCM E3 DEU');
        Observer.Expect('2055', 'CC 12 E2: X, MCM T DES: X / CC 12 E2 | CC 23 E3 | CC 13 E3 | CM 12 E2 DEU | MC 12 E1 DEU | MM 23 T DES | MM 13 T DES | MM 12 E2 DES | CCC E3 | MMM T DES | MCM T DES');
        Observer.Expect('1036', 'CC 12 E2: X, MCM E2: X / CC 12 E2 | CC 23 E3 | CC 13 E3 | CM 12 E2 ENU | MC 12 E2 | MM 23 E3 FRA | MM 13 E3 ENU | MM 12 E2 FRA | CCC E3 | MMM E3 FRA | MCM E2');
        Observer.Expect('1030', 'CC 12 E2: X, MCM E1 DAN: X / CC 12 E2 | CC 23 E3 | CC 13 E3 | CM 12 E2 ENU | MC 12 E2 | MM 23 E2 ENU | MM 13 E3 DAN | MM 12 | CCC E3 | MMM E3 DAN | MCM E1 DAN');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_FlowField_TranslationUnits()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveLanguages(Observer, 'FlowUnits', '1033,1030,1031,2055,3079,1036');
        Observer.Expect('1033', 'U Base Dan T: X, U Four T: X / U Base Dan T | U Base Enu E1 ENU | U Capt E1 | U Capt Unit E1 | U Over Dan E2 | U Then Dan E1 | Dan Then U E3 | U None E2 | U Beside ML E1 ENU | U Four T');
        Observer.Expect('1030', 'U Base Dan E1 DAN: X, U Four T: X / U Base Dan E1 DAN | U Base Enu T da | U Capt T da | U Capt Unit E1 da | U Over Dan E2 da | U Then Dan E3 DAN | Dan Then U E3 da | U None T da | U Beside ML E1 ENU | U Four T');
        Observer.Expect('1031', 'U Base Dan T: X, U Four T de: X / U Base Dan T | U Base Enu E1 DEU | U Capt E1 | U Capt Unit T de | U Over Dan T DEU | U Then Dan E1 de | Dan Then U E1 DEU | U None E2 de | U Beside ML E1 ENU | U Four T de');
        Observer.Expect('2055', 'U Base Dan T: X, U Four E2 DES: X / U Base Dan T | U Base Enu E1 DEU | U Capt E1 | U Capt Unit T de | U Over Dan T DEU | U Then Dan E1 de | Dan Then U E1 DEU | U None E2 de | U Beside ML E1 ENU | U Four E2 DES');
        Observer.Expect('3079', 'U Base Dan T: X, U Four T de: X / U Base Dan T | U Base Enu E1 DEU | U Capt E1 | U Capt Unit T de | U Over Dan T DEU | U Then Dan E1 de | Dan Then U E1 DEU | U None E2 de | U Beside ML E1 ENU | U Four T de');
        Observer.Expect('1036', 'U Base Dan T: X, U Four T: X / U Base Dan T | U Base Enu E1 ENU | U Capt E1 | U Capt Unit E1 | U Over Dan E2 | U Then Dan E1 | Dan Then U E3 | U None E2 | U Beside ML E1 ENU | U Four T');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_NormalField_TranslationUnits_Control()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveLanguages(Observer, 'NormalUnits', '1033,1030,1031,2055,3079,1036');
        Observer.Expect('1033', 'U Base Dan T: X, U Four T: X / U Base Dan T | U Base Enu E1 ENU | U Capt E1 | U Capt Unit E1 | U Over Dan E2 | U Then Dan E1 | Dan Then U E3 | U None E2 | U Beside ML E1 ENU | U Four T');
        Observer.Expect('1030', 'U Base Dan E1 DAN: X, U Four T: X / U Base Dan E1 DAN | U Base Enu T da | U Capt T da | U Capt Unit E1 da | U Over Dan E2 da | U Then Dan E3 DAN | Dan Then U E3 da | U None T da | U Beside ML E1 ENU | U Four T');
        Observer.Expect('1031', 'U Base Dan T: X, U Four T de: X / U Base Dan T | U Base Enu E1 DEU | U Capt E1 | U Capt Unit T de | U Over Dan T DEU | U Then Dan E1 de | Dan Then U E1 DEU | U None E2 de | U Beside ML E1 ENU | U Four T de');
        Observer.Expect('2055', 'U Base Dan T: X, U Four E2 DES: X / U Base Dan T | U Base Enu E1 DEU | U Capt E1 | U Capt Unit T de | U Over Dan T DEU | U Then Dan E1 de | Dan Then U E1 DEU | U None E2 de | U Beside ML E1 ENU | U Four E2 DES');
        Observer.Expect('3079', 'U Base Dan T: X, U Four T de: X / U Base Dan T | U Base Enu E1 DEU | U Capt E1 | U Capt Unit T de | U Over Dan T DEU | U Then Dan E1 de | Dan Then U E1 DEU | U None E2 de | U Beside ML E1 ENU | U Four T de');
        Observer.Expect('1036', 'U Base Dan T: X, U Four T: X / U Base Dan T | U Base Enu E1 ENU | U Capt E1 | U Capt Unit E1 | U Over Dan E2 | U Then Dan E1 | Dan Then U E3 | U None E2 | U Beside ML E1 ENU | U Four T');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_FlowField_FieldOfAnExtension()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveLanguages(Observer, 'FlowDeclared', '1033,1030,1031,2055,3079,1036');
        Observer.Expect('1033', 'D Unit E1: X, D German E2: X / D Unit E1 | D Plain E2 | D None | D None Unit | D ML E2 ENU | D ML Unit E1 ENU | D Class E3 | D German E2');
        Observer.Expect('1030', 'D Unit E1 da: X, D German E2: X / D Unit E1 da | D Plain E2 | D None | D None Unit E3 da | D ML E2 DAN | D ML Unit E1 ENU | D Class E3 da | D German E2');
        Observer.Expect('1031', 'D Unit E1: X, D German E2 de: X / D Unit E1 | D Plain E2 | D None | D None Unit E3 de | D ML E2 ENU | D ML Unit E1 ENU | D Class E3 | D German E2 de');
        Observer.Expect('2055', 'D Unit E1: X, D German E2 de: X / D Unit E1 | D Plain E2 | D None | D None Unit E3 de | D ML E2 DES | D ML Unit E1 ENU | D Class E3 | D German E2 de');
        Observer.Expect('3079', 'D Unit E1: X, D German E2 de: X / D Unit E1 | D Plain E2 | D None | D None Unit E3 de | D ML E2 ENU | D ML Unit E1 ENU | D Class E3 | D German E2 de');
        Observer.Expect('1036', 'D Unit E1: X, D German E2: X / D Unit E1 | D Plain E2 | D None | D None Unit | D ML E2 ENU | D ML Unit E1 ENU | D Class E3 | D German E2');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_NormalField_FieldOfAnExtension_Control()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveLanguages(Observer, 'NormalDeclared', '1033,1030,1031,2055,3079,1036');
        Observer.Expect('1033', 'D Unit E1: X, D German E2: X / D Unit E1 | D Plain E2 | D None | D None Unit | D ML E2 ENU | D ML Unit E1 ENU | D Class E3 | D German E2');
        Observer.Expect('1030', 'D Unit E1 da: X, D German E2: X / D Unit E1 da | D Plain E2 | D None | D None Unit E3 da | D ML E2 DAN | D ML Unit E1 ENU | D Class E3 da | D German E2');
        Observer.Expect('1031', 'D Unit E1: X, D German E2 de: X / D Unit E1 | D Plain E2 | D None | D None Unit E3 de | D ML E2 ENU | D ML Unit E1 ENU | D Class E3 | D German E2 de');
        Observer.Expect('2055', 'D Unit E1: X, D German E2 de: X / D Unit E1 | D Plain E2 | D None | D None Unit E3 de | D ML E2 DES | D ML Unit E1 ENU | D Class E3 | D German E2 de');
        Observer.Expect('3079', 'D Unit E1: X, D German E2 de: X / D Unit E1 | D Plain E2 | D None | D None Unit E3 de | D ML E2 ENU | D ML Unit E1 ENU | D Class E3 | D German E2 de');
        Observer.Expect('1036', 'D Unit E1: X, D German E2: X / D Unit E1 | D Plain E2 | D None | D None Unit | D ML E2 ENU | D ML Unit E1 ENU | D Class E3 | D German E2');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_FlowField_TableOfAnotherApp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveLanguages(Observer, 'FlowForeign', '1033,1030,1031,2055,3079,1036');
        Observer.Expect('1033', 'Name X1: X, C Changed Unit X2: X / Name X1 | Address X2 | City | Address 2 X2 | Home Page X1 | E-Mail X2 | X Unit X1 | X Plain X1 | X None | X None Unit | X ML X2 ENU | X Class X1 | C Unit C | C Changed C | C Changed Unit X2');
        Observer.Expect('1030', 'Name X1 da: X, C Changed Unit X2 da: X / Name X1 da | Address X2 da | City X1 DAN | Address 2 X2 | Home Page X1 da | E-Mail X2 | X Unit X1 da | X Plain X1 | X None | X None Unit X2 da | X ML X2 ENU | X Class X1 da | C Unit C da | C Changed C da | C Changed Unit X2 da');
        Observer.Expect('1031', 'Name X1: X, C Changed Unit C de: X / Name X1 | Address X2 de | City X1 DEU | Address 2 X2 | Home Page X2 DEU | E-Mail X2 | X Unit X1 | X Plain X1 | X None | X None Unit | X ML X2 DEU | X Class X1 de | C Unit C | C Changed X1 DEU | C Changed Unit C de');
        Observer.Expect('2055', 'Name X1: X, C Changed Unit C de: X / Name X1 | Address X2 de | City X1 DEU | Address 2 X2 | Home Page X2 DEU | E-Mail X2 | X Unit X1 | X Plain X1 | X None | X None Unit | X ML X2 DEU | X Class X1 de | C Unit C | C Changed X1 DEU | C Changed Unit C de');
        Observer.Expect('3079', 'Name X1: X, C Changed Unit C de: X / Name X1 | Address X2 de | City X1 DEU | Address 2 X2 | Home Page X2 DEU | E-Mail X2 | X Unit X1 | X Plain X1 | X None | X None Unit | X ML X2 DEU | X Class X1 de | C Unit C | C Changed X1 DEU | C Changed Unit C de');
        Observer.Expect('1036', 'Name X1: X, C Changed Unit X2: X / Name X1 | Address X2 | City | Address 2 X2 | Home Page X1 | E-Mail X2 | X Unit X1 | X Plain X1 | X None | X None Unit | X ML X2 ENU | X Class X1 | C Unit C | C Changed C | C Changed Unit X2');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_NormalField_TableOfAnotherApp_Control()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveLanguages(Observer, 'NormalForeign', '1033,1030,1031,2055,3079,1036');
        Observer.Expect('1033', 'Name X1: X, C Changed Unit X2: X / Name X1 | Address X2 | City | Address 2 X2 | Home Page X1 | E-Mail X2 | X Unit X1 | X Plain X1 | X None | X None Unit | X ML X2 ENU | X Class X1 | C Unit C | C Changed C | C Changed Unit X2');
        Observer.Expect('1030', 'Name X1 da: X, C Changed Unit X2 da: X / Name X1 da | Address X2 da | City X1 DAN | Address 2 X2 | Home Page X1 da | E-Mail X2 | X Unit X1 da | X Plain X1 | X None | X None Unit X2 da | X ML X2 ENU | X Class X1 da | C Unit C da | C Changed C da | C Changed Unit X2 da');
        Observer.Expect('1031', 'Name X1: X, C Changed Unit C de: X / Name X1 | Address X2 de | City X1 DEU | Address 2 X2 | Home Page X2 DEU | E-Mail X2 | X Unit X1 | X Plain X1 | X None | X None Unit | X ML X2 DEU | X Class X1 de | C Unit C | C Changed X1 DEU | C Changed Unit C de');
        Observer.Expect('2055', 'Name X1: X, C Changed Unit C de: X / Name X1 | Address X2 de | City X1 DEU | Address 2 X2 | Home Page X2 DEU | E-Mail X2 | X Unit X1 | X Plain X1 | X None | X None Unit | X ML X2 DEU | X Class X1 de | C Unit C | C Changed X1 DEU | C Changed Unit C de');
        Observer.Expect('3079', 'Name X1: X, C Changed Unit C de: X / Name X1 | Address X2 de | City X1 DEU | Address 2 X2 | Home Page X2 DEU | E-Mail X2 | X Unit X1 | X Plain X1 | X None | X None Unit | X ML X2 DEU | X Class X1 de | C Unit C | C Changed X1 DEU | C Changed Unit C de');
        Observer.Expect('1036', 'Name X1: X, C Changed Unit X2: X / Name X1 | Address X2 | City | Address 2 X2 | Home Page X1 | E-Mail X2 | X Unit X1 | X Plain X1 | X None | X None Unit | X ML X2 ENU | X Class X1 | C Unit C | C Changed C | C Changed Unit X2');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_FlowField_ExtensionsOfSeveralApps()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveLanguages(Observer, 'FlowAcrossApps', '1033,1031,1036,1030');
        Observer.Expect('1033', 'O Q S1 S1: X, O ML S2 ENU: X / O Q S1 S1 | O R S1 S1 | O R Q Q | O S1 S2 S2 | O S2 R S2 | O XM R R | O XM S1 S1 | O XM S2 S2 | O All S2 | O ML S2 ENU');
        Observer.Expect('1031', 'O Q S1 S1: X, O ML S1 DEU: X / O Q S1 S1 | O R S1 S1 | O R Q Q | O S1 S2 S2 | O S2 R S2 | O XM R R | O XM S1 S1 | O XM S2 S2 | O All S2 | O ML S1 DEU');
        Observer.Expect('1036', 'O Q S1 S1: X, O ML Q FRA: X / O Q S1 S1 | O R S1 S1 | O R Q Q | O S1 S2 S2 | O S2 R S2 | O XM R R | O XM S1 S1 | O XM S2 S2 | O All S2 | O ML Q FRA');
        Observer.Expect('1030', 'O Q S1 S1: X, O ML S1 DAN: X / O Q S1 S1 | O R S1 S1 | O R Q Q | O S1 S2 S2 | O S2 R S2 | O XM R R | O XM S1 S1 | O XM S2 S2 | O All S2 | O ML S1 DAN');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_NormalField_ExtensionsOfSeveralApps_Control()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveLanguages(Observer, 'NormalAcrossApps', '1033,1031,1036,1030');
        Observer.Expect('1033', 'O Q S1 S1: X, O ML S2 ENU: X / O Q S1 S1 | O R S1 S1 | O R Q Q | O S1 S2 S2 | O S2 R S2 | O XM R R | O XM S1 S1 | O XM S2 S2 | O All S2 | O ML S2 ENU');
        Observer.Expect('1031', 'O Q S1 S1: X, O ML S1 DEU: X / O Q S1 S1 | O R S1 S1 | O R Q Q | O S1 S2 S2 | O S2 R S2 | O XM R R | O XM S1 S1 | O XM S2 S2 | O All S2 | O ML S1 DEU');
        Observer.Expect('1036', 'O Q S1 S1: X, O ML Q FRA: X / O Q S1 S1 | O R S1 S1 | O R Q Q | O S1 S2 S2 | O S2 R S2 | O XM R R | O XM S1 S1 | O XM S2 S2 | O All S2 | O ML Q FRA');
        Observer.Expect('1030', 'O Q S1 S1: X, O ML S1 DAN: X / O Q S1 S1 | O R S1 S1 | O R Q Q | O S1 S2 S2 | O S2 R S2 | O XM R R | O XM S1 S1 | O XM S2 S2 | O All S2 | O ML S1 DAN');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_FlowField_UnitsOfSeveralApps()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveLanguages(Observer, 'FlowUnitsAcrossApps', '1033,1030,1031,2055,3079,1036');
        Observer.Expect('1033', 'A Unit S1: X, A Two S1: X / A Unit S1 | A Dan S1 | A Base T | A Two S1');
        Observer.Expect('1030', 'A Unit S1 da: X, A Two S1 da: X / A Unit S1 da | A Dan S2 DAN | A Base T da | A Two S1 da');
        Observer.Expect('1031', 'A Unit S2 DEU: X, A Two XM de: X / A Unit S2 DEU | A Dan S1 | A Base S1 DEU | A Two XM de');
        Observer.Expect('2055', 'A Unit S2 DEU: X, A Two XM de: X / A Unit S2 DEU | A Dan S1 | A Base S1 DEU | A Two XM de');
        Observer.Expect('3079', 'A Unit S2 DEU: X, A Two XM de: X / A Unit S2 DEU | A Dan S1 | A Base S1 DEU | A Two XM de');
        Observer.Expect('1036', 'A Unit S1: X, A Two S1: X / A Unit S1 | A Dan S1 | A Base T | A Two S1');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_NormalField_UnitsOfSeveralApps_Control()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveLanguages(Observer, 'NormalUnitsAcrossApps', '1033,1030,1031,2055,3079,1036');
        Observer.Expect('1033', 'A Unit S1: X, A Two S1: X / A Unit S1 | A Dan S1 | A Base T | A Two S1');
        Observer.Expect('1030', 'A Unit S1 da: X, A Two S1 da: X / A Unit S1 da | A Dan S2 DAN | A Base T da | A Two S1 da');
        Observer.Expect('1031', 'A Unit S2 DEU: X, A Two XM de: X / A Unit S2 DEU | A Dan S1 | A Base S1 DEU | A Two XM de');
        Observer.Expect('2055', 'A Unit S2 DEU: X, A Two XM de: X / A Unit S2 DEU | A Dan S1 | A Base S1 DEU | A Two XM de');
        Observer.Expect('3079', 'A Unit S2 DEU: X, A Two XM de: X / A Unit S2 DEU | A Dan S1 | A Base S1 DEU | A Two XM de');
        Observer.Expect('1036', 'A Unit S1: X, A Two S1: X / A Unit S1 | A Dan S1 | A Base T | A Two S1');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_FlowField_CulturesOfTranslationFiles()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveLanguages(Observer, 'FlowFileCultures', '1033,2057,1031,2055,3079,1034,3082,2058,1036');
        Observer.Expect('1033', 'F English T en: X, F Engl ML T ENU: X / F English T en | F German T | F Austrian T | F Both German T | F Spanish T | F Engl German T en | F Engl None T en | F Engl ML T ENU');
        Observer.Expect('2057', 'F English T en: X, F Engl ML T ENU: X / F English T en | F German T | F Austrian T | F Both German T | F Spanish T | F Engl German T en | F Engl None T en | F Engl ML T ENU');
        Observer.Expect('1031', 'F English T en: X, F Engl ML T ENU: X / F English T en | F German T de | F Austrian T | F Both German T de | F Spanish T | F Engl German T de | F Engl None T en | F Engl ML T ENU');
        Observer.Expect('2055', 'F English T en: X, F Engl ML T ENU: X / F English T en | F German T de | F Austrian T | F Both German T de | F Spanish T | F Engl German T de | F Engl None T en | F Engl ML T ENU');
        Observer.Expect('3079', 'F English T en: X, F Engl ML T ENU: X / F English T en | F German T de | F Austrian T at | F Both German T at | F Spanish T | F Engl German T de | F Engl None T en | F Engl ML T ENU');
        Observer.Expect('1034', 'F English T en: X, F Engl ML T ENU: X / F English T en | F German T | F Austrian T | F Both German T | F Spanish T | F Engl German T en | F Engl None T en | F Engl ML T ENU');
        Observer.Expect('3082', 'F English T en: X, F Engl ML T ENU: X / F English T en | F German T | F Austrian T | F Both German T | F Spanish T es | F Engl German T en | F Engl None T en | F Engl ML T ENU');
        Observer.Expect('2058', 'F English T en: X, F Engl ML T ENU: X / F English T en | F German T | F Austrian T | F Both German T | F Spanish T | F Engl German T en | F Engl None T en | F Engl ML T ENU');
        Observer.Expect('1036', 'F English T en: X, F Engl ML T FRA: X / F English T en | F German T | F Austrian T | F Both German T | F Spanish T | F Engl German T en | F Engl None T en | F Engl ML T FRA');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_NormalField_CulturesOfTranslationFiles_Control()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveLanguages(Observer, 'NormalFileCultures', '1033,2057,1031,2055,3079,1034,3082,2058,1036');
        Observer.Expect('1033', 'F English T en: X, F Engl ML T ENU: X / F English T en | F German T | F Austrian T | F Both German T | F Spanish T | F Engl German T en | F Engl None T en | F Engl ML T ENU');
        Observer.Expect('2057', 'F English T en: X, F Engl ML T ENU: X / F English T en | F German T | F Austrian T | F Both German T | F Spanish T | F Engl German T en | F Engl None T en | F Engl ML T ENU');
        Observer.Expect('1031', 'F English T en: X, F Engl ML T ENU: X / F English T en | F German T de | F Austrian T | F Both German T de | F Spanish T | F Engl German T de | F Engl None T en | F Engl ML T ENU');
        Observer.Expect('2055', 'F English T en: X, F Engl ML T ENU: X / F English T en | F German T de | F Austrian T | F Both German T de | F Spanish T | F Engl German T de | F Engl None T en | F Engl ML T ENU');
        Observer.Expect('3079', 'F English T en: X, F Engl ML T ENU: X / F English T en | F German T de | F Austrian T at | F Both German T at | F Spanish T | F Engl German T de | F Engl None T en | F Engl ML T ENU');
        Observer.Expect('1034', 'F English T en: X, F Engl ML T ENU: X / F English T en | F German T | F Austrian T | F Both German T | F Spanish T | F Engl German T en | F Engl None T en | F Engl ML T ENU');
        Observer.Expect('3082', 'F English T en: X, F Engl ML T ENU: X / F English T en | F German T | F Austrian T | F Both German T | F Spanish T es | F Engl German T en | F Engl None T en | F Engl ML T ENU');
        Observer.Expect('2058', 'F English T en: X, F Engl ML T ENU: X / F English T en | F German T | F Austrian T | F Both German T | F Spanish T | F Engl German T en | F Engl None T en | F Engl ML T ENU');
        Observer.Expect('1036', 'F English T en: X, F Engl ML T FRA: X / F English T en | F German T | F Austrian T | F Both German T | F Spanish T | F Engl German T en | F Engl None T en | F Engl ML T FRA');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_FlowField_ReportLanguage_ExtensionsAndUnits()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('session 1033, report 1030', ReportNames(1033, 1030, true));
        Observer.Observe('session 1030, report 1033', ReportNames(1030, 1033, true));
        Observer.Observe('session 1031, report 1030', ReportNames(1031, 1030, true));
        Observer.Observe('session 1030, report 1031', ReportNames(1030, 1031, true));
        Observer.Observe('session 1036, report 1030', ReportNames(1036, 1030, true));
        Observer.Observe('session 1030, report 1036', ReportNames(1030, 1036, true));
        Observer.Observe('session 1033, report 2055', ReportNames(1033, 2055, true));
        Observer.Expect('session 1033, report 1030', 'U Base Dan E1 DAN | U Base Enu T da | U Capt T da | U Capt Unit E1 da | U Over Dan E2 da | U Then Dan E3 DAN | Dan Then U E3 da | U None T da | U Beside ML E1 ENU | U Four T | Name X1 da | Address X2 da | City X1 DAN | Address 2 X2 | Home Page X1 da');
        Observer.Expect('session 1030, report 1033', 'U Base Dan T | U Base Enu E1 ENU | U Capt E1 | U Capt Unit E1 | U Over Dan E2 | U Then Dan E1 | Dan Then U E3 | U None E2 | U Beside ML E1 ENU | U Four T | Name X1 | Address X2 | City | Address 2 X2 | Home Page X1');
        Observer.Expect('session 1031, report 1030', 'U Base Dan E1 DAN | U Base Enu T da | U Capt T da | U Capt Unit E1 da | U Over Dan E2 da | U Then Dan E3 DAN | Dan Then U E3 da | U None T da | U Beside ML E1 ENU | U Four T de | Name X1 da | Address X2 da | City X1 DAN | Address 2 X2 | Home Page X1 da');
        Observer.Expect('session 1030, report 1031', 'U Base Dan E1 DAN | U Base Enu E1 DEU | U Capt T da | U Capt Unit T de | U Over Dan T DEU | U Then Dan E1 de | Dan Then U E1 DEU | U None E2 de | U Beside ML E1 ENU | U Four T de | Name X1 da | Address X2 de | City X1 DEU | Address 2 X2 | Home Page X2 DEU');
        Observer.Expect('session 1036, report 1030', 'U Base Dan E1 DAN | U Base Enu T da | U Capt T da | U Capt Unit E1 da | U Over Dan E2 da | U Then Dan E3 DAN | Dan Then U E3 da | U None T da | U Beside ML E1 ENU | U Four T | Name X1 da | Address X2 da | City X1 DAN | Address 2 X2 | Home Page X1 da');
        Observer.Expect('session 1030, report 1036', 'U Base Dan E1 DAN | U Base Enu T da | U Capt T da | U Capt Unit E1 da | U Over Dan E2 da | U Then Dan E3 DAN | Dan Then U E3 da | U None T da | U Beside ML E1 ENU | U Four T | Name X1 da | Address X2 da | City X1 DAN | Address 2 X2 | Home Page X1 da');
        Observer.Expect('session 1033, report 2055', 'U Base Dan T | U Base Enu E1 DEU | U Capt E1 | U Capt Unit T de | U Over Dan T DEU | U Then Dan E1 de | Dan Then U E1 DEU | U None E2 de | U Beside ML E1 ENU | U Four E2 DES | Name X1 | Address X2 de | City X1 DEU | Address 2 X2 | Home Page X2 DEU');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_NormalField_ReportLanguage_ExtensionsAndUnits_Control()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('session 1033, report 1030', ReportNames(1033, 1030, false));
        Observer.Observe('session 1030, report 1033', ReportNames(1030, 1033, false));
        Observer.Observe('session 1031, report 1030', ReportNames(1031, 1030, false));
        Observer.Observe('session 1030, report 1031', ReportNames(1030, 1031, false));
        Observer.Observe('session 1036, report 1030', ReportNames(1036, 1030, false));
        Observer.Observe('session 1030, report 1036', ReportNames(1030, 1036, false));
        Observer.Observe('session 1033, report 2055', ReportNames(1033, 2055, false));
        Observer.Expect('session 1033, report 1030', 'U Base Dan E1 DAN | U Base Enu T da | U Capt T da | U Capt Unit E1 da | U Over Dan E2 da | U Then Dan E3 DAN | Dan Then U E3 da | U None T da | U Beside ML E1 ENU | U Four T | Name X1 da | Address X2 da | City X1 DAN | Address 2 X2 | Home Page X1 da');
        Observer.Expect('session 1030, report 1033', 'U Base Dan T | U Base Enu E1 ENU | U Capt E1 | U Capt Unit E1 | U Over Dan E2 | U Then Dan E1 | Dan Then U E3 | U None E2 | U Beside ML E1 ENU | U Four T | Name X1 | Address X2 | City | Address 2 X2 | Home Page X1');
        Observer.Expect('session 1031, report 1030', 'U Base Dan E1 DAN | U Base Enu T da | U Capt T da | U Capt Unit E1 da | U Over Dan E2 da | U Then Dan E3 DAN | Dan Then U E3 da | U None T da | U Beside ML E1 ENU | U Four T de | Name X1 da | Address X2 da | City X1 DAN | Address 2 X2 | Home Page X1 da');
        Observer.Expect('session 1030, report 1031', 'U Base Dan E1 DAN | U Base Enu E1 DEU | U Capt T da | U Capt Unit T de | U Over Dan T DEU | U Then Dan E1 de | Dan Then U E1 DEU | U None E2 de | U Beside ML E1 ENU | U Four T de | Name X1 da | Address X2 de | City X1 DEU | Address 2 X2 | Home Page X2 DEU');
        Observer.Expect('session 1036, report 1030', 'U Base Dan E1 DAN | U Base Enu T da | U Capt T da | U Capt Unit E1 da | U Over Dan E2 da | U Then Dan E3 DAN | Dan Then U E3 da | U None T da | U Beside ML E1 ENU | U Four T | Name X1 da | Address X2 da | City X1 DAN | Address 2 X2 | Home Page X1 da');
        Observer.Expect('session 1030, report 1036', 'U Base Dan E1 DAN | U Base Enu T da | U Capt T da | U Capt Unit E1 da | U Over Dan E2 da | U Then Dan E3 DAN | Dan Then U E3 da | U None T da | U Beside ML E1 ENU | U Four T | Name X1 da | Address X2 da | City X1 DAN | Address 2 X2 | Home Page X1 da');
        Observer.Expect('session 1033, report 2055', 'U Base Dan T | U Base Enu E1 DEU | U Capt E1 | U Capt Unit T de | U Over Dan T DEU | U Then Dan E1 de | Dan Then U E1 DEU | U None E2 de | U Beside ML E1 ENU | U Four E2 DES | Name X1 | Address X2 de | City X1 DEU | Address 2 X2 | Home Page X2 DEU');
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        Cleanup: Codeunit ALTFixtureCleanup;
    begin
        Cleanup.Initialize();
    end;

    // The names the cells of `Shape` get in each of `Languages`; the session language is back before each observation.
    local procedure ObserveLanguages(var Observer: Codeunit "Probe Observer"; Shape: Text; Languages: Text)
    var
        Language: Text;
        LanguageId: Integer;
        SessionLanguage: Integer;
        Names: Text;
    begin
        SessionLanguage := GlobalLanguage();
        foreach Language in Languages.Split(',') do begin
            Evaluate(LanguageId, Language);
            GlobalLanguage(LanguageId);
            case Shape of
                'FlowByEntry':
                    Names := FlowByEntry();
                'NormalByEntry':
                    Names := NormalByEntry();
                'FlowOneOfThree':
                    Names := FlowOneOfThree();
                'NormalOneOfThree':
                    Names := NormalOneOfThree();
                'FlowSeveralOfThree':
                    Names := FlowSeveralOfThree();
                'NormalSeveralOfThree':
                    Names := NormalSeveralOfThree();
                'FlowUnits':
                    Names := FlowUnits();
                'NormalUnits':
                    Names := NormalUnits();
                'FlowDeclared':
                    Names := FlowDeclared();
                'NormalDeclared':
                    Names := NormalDeclared();
                'FlowForeign':
                    Names := FlowForeign();
                'NormalForeign':
                    Names := NormalForeign();
                'FlowAcrossApps':
                    Names := FlowAcrossApps();
                'NormalAcrossApps':
                    Names := NormalAcrossApps();
                'FlowUnitsAcrossApps':
                    Names := FlowUnitsAcrossApps();
                'NormalUnitsAcrossApps':
                    Names := NormalUnitsAcrossApps();
                'FlowFileCultures':
                    Names := FlowFileCultures();
                'NormalFileCultures':
                    Names := NormalFileCultures();
                'FlowUnitSources':
                    Names := FlowUnitSources();
                'NormalUnitSources':
                    Names := NormalUnitSources();
                'FieldUnitSources':
                    Names := FieldUnitSources();
            end;
            GlobalLanguage(SessionLanguage);
            Observer.Observe(Language, Names);
        end;
    end;

    // The captions in OnPreReport of a report that sets `CurrReport.Language`, run under `Session`.
    local procedure ReportNames(Session: Integer; ReportLanguage: Integer; Flow: Boolean): Text
    var
        LanguageReport: Report "LT QFE Language Report";
        Names: List of [Text];
        SessionLanguage: Integer;
    begin
        SessionLanguage := GlobalLanguage();
        GlobalLanguage(Session);
        LanguageReport.SetUp(ReportLanguage, Flow, Names);
        LanguageReport.Run();
        GlobalLanguage(SessionLanguage);
        exit(Names.Get(1));
    end;

    local procedure FlowByEntry(): Text
    var
        Names: Query "LT QFE Flow ByEntry";
    begin
        Names.SetFilter(FourTwo, 'X');
        Names.SetFilter(CaptTwo, 'X');
        exit(Names.GetFilters() + ' / ' + Names.ColumnCaption(FourTwo) +
            ' | ' + Names.ColumnCaption(FourEnu) +
            ' | ' + Names.ColumnCaption(FourDeu) +
            ' | ' + Names.ColumnCaption(FourFra) +
            ' | ' + Names.ColumnCaption(EnuDeu) +
            ' | ' + Names.ColumnCaption(DeuEnu) +
            ' | ' + Names.ColumnCaption(DeuFra) +
            ' | ' + Names.ColumnCaption(NoneDeu) +
            ' | ' + Names.ColumnCaption(FourCapt) +
            ' | ' + Names.ColumnCaption(CaptTwo));
    end;

    local procedure NormalByEntry(): Text
    var
        Names: Query "LT QFE Normal ByEntry";
    begin
        Names.SetFilter(FourTwo, 'X');
        Names.SetFilter(CaptTwo, 'X');
        exit(Names.GetFilters() + ' / ' + Names.ColumnCaption(FourTwo) +
            ' | ' + Names.ColumnCaption(FourEnu) +
            ' | ' + Names.ColumnCaption(FourDeu) +
            ' | ' + Names.ColumnCaption(FourFra) +
            ' | ' + Names.ColumnCaption(EnuDeu) +
            ' | ' + Names.ColumnCaption(DeuEnu) +
            ' | ' + Names.ColumnCaption(DeuFra) +
            ' | ' + Names.ColumnCaption(NoneDeu) +
            ' | ' + Names.ColumnCaption(FourCapt) +
            ' | ' + Names.ColumnCaption(CaptTwo));
    end;

    local procedure FlowOneOfThree(): Text
    var
        Names: Query "LT QFE Flow OneOfThree";
    begin
        Names.SetFilter(Capt1, 'X');
        Names.SetFilter(Enu3, 'X');
        exit(Names.GetFilters() + ' / ' + Names.ColumnCaption(Capt1) +
            ' | ' + Names.ColumnCaption(Capt2) +
            ' | ' + Names.ColumnCaption(Capt3) +
            ' | ' + Names.ColumnCaption(ML1) +
            ' | ' + Names.ColumnCaption(ML2) +
            ' | ' + Names.ColumnCaption(ML3) +
            ' | ' + Names.ColumnCaption(Enu1) +
            ' | ' + Names.ColumnCaption(Enu2) +
            ' | ' + Names.ColumnCaption(Enu3));
    end;

    local procedure NormalOneOfThree(): Text
    var
        Names: Query "LT QFE Normal OneOfThree";
    begin
        Names.SetFilter(Capt1, 'X');
        Names.SetFilter(Enu3, 'X');
        exit(Names.GetFilters() + ' / ' + Names.ColumnCaption(Capt1) +
            ' | ' + Names.ColumnCaption(Capt2) +
            ' | ' + Names.ColumnCaption(Capt3) +
            ' | ' + Names.ColumnCaption(ML1) +
            ' | ' + Names.ColumnCaption(ML2) +
            ' | ' + Names.ColumnCaption(ML3) +
            ' | ' + Names.ColumnCaption(Enu1) +
            ' | ' + Names.ColumnCaption(Enu2) +
            ' | ' + Names.ColumnCaption(Enu3));
    end;

    local procedure FlowSeveralOfThree(): Text
    var
        Names: Query "LT QFE Flow SeveralOfThree";
    begin
        Names.SetFilter(CC12, 'X');
        Names.SetFilter(MCM, 'X');
        exit(Names.GetFilters() + ' / ' + Names.ColumnCaption(CC12) +
            ' | ' + Names.ColumnCaption(CC23) +
            ' | ' + Names.ColumnCaption(CC13) +
            ' | ' + Names.ColumnCaption(CM12) +
            ' | ' + Names.ColumnCaption(MC12) +
            ' | ' + Names.ColumnCaption(MM23) +
            ' | ' + Names.ColumnCaption(MM13) +
            ' | ' + Names.ColumnCaption(MM12) +
            ' | ' + Names.ColumnCaption(CCC) +
            ' | ' + Names.ColumnCaption(MMM) +
            ' | ' + Names.ColumnCaption(MCM));
    end;

    local procedure NormalSeveralOfThree(): Text
    var
        Names: Query "LT QFE Normal SeveralOfThree";
    begin
        Names.SetFilter(CC12, 'X');
        Names.SetFilter(MCM, 'X');
        exit(Names.GetFilters() + ' / ' + Names.ColumnCaption(CC12) +
            ' | ' + Names.ColumnCaption(CC23) +
            ' | ' + Names.ColumnCaption(CC13) +
            ' | ' + Names.ColumnCaption(CM12) +
            ' | ' + Names.ColumnCaption(MC12) +
            ' | ' + Names.ColumnCaption(MM23) +
            ' | ' + Names.ColumnCaption(MM13) +
            ' | ' + Names.ColumnCaption(MM12) +
            ' | ' + Names.ColumnCaption(CCC) +
            ' | ' + Names.ColumnCaption(MMM) +
            ' | ' + Names.ColumnCaption(MCM));
    end;

    local procedure FlowUnits(): Text
    var
        Names: Query "LT QFE Flow Units";
    begin
        Names.SetFilter(UBaseDan, 'X');
        Names.SetFilter(UFour, 'X');
        exit(Names.GetFilters() + ' / ' + Names.ColumnCaption(UBaseDan) +
            ' | ' + Names.ColumnCaption(UBaseEnu) +
            ' | ' + Names.ColumnCaption(UCapt) +
            ' | ' + Names.ColumnCaption(UCaptUnit) +
            ' | ' + Names.ColumnCaption(UOverDan) +
            ' | ' + Names.ColumnCaption(UThenDan) +
            ' | ' + Names.ColumnCaption(DanThenU) +
            ' | ' + Names.ColumnCaption(UNone) +
            ' | ' + Names.ColumnCaption(UBesideML) +
            ' | ' + Names.ColumnCaption(UFour));
    end;

    local procedure NormalUnits(): Text
    var
        Names: Query "LT QFE Normal Units";
    begin
        Names.SetFilter(UBaseDan, 'X');
        Names.SetFilter(UFour, 'X');
        exit(Names.GetFilters() + ' / ' + Names.ColumnCaption(UBaseDan) +
            ' | ' + Names.ColumnCaption(UBaseEnu) +
            ' | ' + Names.ColumnCaption(UCapt) +
            ' | ' + Names.ColumnCaption(UCaptUnit) +
            ' | ' + Names.ColumnCaption(UOverDan) +
            ' | ' + Names.ColumnCaption(UThenDan) +
            ' | ' + Names.ColumnCaption(DanThenU) +
            ' | ' + Names.ColumnCaption(UNone) +
            ' | ' + Names.ColumnCaption(UBesideML) +
            ' | ' + Names.ColumnCaption(UFour));
    end;

    local procedure FlowDeclared(): Text
    var
        Names: Query "LT QFE Flow Declared";
    begin
        Names.SetFilter(DUnit, 'X');
        Names.SetFilter(DGerman, 'X');
        exit(Names.GetFilters() + ' / ' + Names.ColumnCaption(DUnit) +
            ' | ' + Names.ColumnCaption(DPlain) +
            ' | ' + Names.ColumnCaption(DNone) +
            ' | ' + Names.ColumnCaption(DNoneUnit) +
            ' | ' + Names.ColumnCaption(DML) +
            ' | ' + Names.ColumnCaption(DMLUnit) +
            ' | ' + Names.ColumnCaption(DClass) +
            ' | ' + Names.ColumnCaption(DGerman));
    end;

    local procedure NormalDeclared(): Text
    var
        Names: Query "LT QFE Normal Declared";
    begin
        Names.SetFilter(DUnit, 'X');
        Names.SetFilter(DGerman, 'X');
        exit(Names.GetFilters() + ' / ' + Names.ColumnCaption(DUnit) +
            ' | ' + Names.ColumnCaption(DPlain) +
            ' | ' + Names.ColumnCaption(DNone) +
            ' | ' + Names.ColumnCaption(DNoneUnit) +
            ' | ' + Names.ColumnCaption(DML) +
            ' | ' + Names.ColumnCaption(DMLUnit) +
            ' | ' + Names.ColumnCaption(DClass) +
            ' | ' + Names.ColumnCaption(DGerman));
    end;

    local procedure FlowForeign(): Text
    var
        Names: Query "LT QFE Flow Foreign";
    begin
        Names.SetFilter(Name, 'X');
        Names.SetFilter(CChangedUnit, 'X');
        exit(Names.GetFilters() + ' / ' + Names.ColumnCaption(Name) +
            ' | ' + Names.ColumnCaption(Address) +
            ' | ' + Names.ColumnCaption(City) +
            ' | ' + Names.ColumnCaption(Address2) +
            ' | ' + Names.ColumnCaption(HomePage) +
            ' | ' + Names.ColumnCaption(EMail) +
            ' | ' + Names.ColumnCaption(XUnit) +
            ' | ' + Names.ColumnCaption(XPlain) +
            ' | ' + Names.ColumnCaption(XNone) +
            ' | ' + Names.ColumnCaption(XNoneUnit) +
            ' | ' + Names.ColumnCaption(XML) +
            ' | ' + Names.ColumnCaption(XClass) +
            ' | ' + Names.ColumnCaption(CUnit) +
            ' | ' + Names.ColumnCaption(CChanged) +
            ' | ' + Names.ColumnCaption(CChangedUnit));
    end;

    local procedure NormalForeign(): Text
    var
        Names: Query "LT QFE Normal Foreign";
    begin
        Names.SetFilter(Name, 'X');
        Names.SetFilter(CChangedUnit, 'X');
        exit(Names.GetFilters() + ' / ' + Names.ColumnCaption(Name) +
            ' | ' + Names.ColumnCaption(Address) +
            ' | ' + Names.ColumnCaption(City) +
            ' | ' + Names.ColumnCaption(Address2) +
            ' | ' + Names.ColumnCaption(HomePage) +
            ' | ' + Names.ColumnCaption(EMail) +
            ' | ' + Names.ColumnCaption(XUnit) +
            ' | ' + Names.ColumnCaption(XPlain) +
            ' | ' + Names.ColumnCaption(XNone) +
            ' | ' + Names.ColumnCaption(XNoneUnit) +
            ' | ' + Names.ColumnCaption(XML) +
            ' | ' + Names.ColumnCaption(XClass) +
            ' | ' + Names.ColumnCaption(CUnit) +
            ' | ' + Names.ColumnCaption(CChanged) +
            ' | ' + Names.ColumnCaption(CChangedUnit));
    end;

    local procedure FlowAcrossApps(): Text
    var
        Names: Query "LT QFE Flow AcrossApps";
    begin
        Names.SetFilter(OQS1, 'X');
        Names.SetFilter(OML, 'X');
        exit(Names.GetFilters() + ' / ' + Names.ColumnCaption(OQS1) +
            ' | ' + Names.ColumnCaption(ORS1) +
            ' | ' + Names.ColumnCaption(ORQ) +
            ' | ' + Names.ColumnCaption(OS1S2) +
            ' | ' + Names.ColumnCaption(OS2R) +
            ' | ' + Names.ColumnCaption(OXMR) +
            ' | ' + Names.ColumnCaption(OXMS1) +
            ' | ' + Names.ColumnCaption(OXMS2) +
            ' | ' + Names.ColumnCaption(OAll) +
            ' | ' + Names.ColumnCaption(OML));
    end;

    local procedure NormalAcrossApps(): Text
    var
        Names: Query "LT QFE Normal AcrossApps";
    begin
        Names.SetFilter(OQS1, 'X');
        Names.SetFilter(OML, 'X');
        exit(Names.GetFilters() + ' / ' + Names.ColumnCaption(OQS1) +
            ' | ' + Names.ColumnCaption(ORS1) +
            ' | ' + Names.ColumnCaption(ORQ) +
            ' | ' + Names.ColumnCaption(OS1S2) +
            ' | ' + Names.ColumnCaption(OS2R) +
            ' | ' + Names.ColumnCaption(OXMR) +
            ' | ' + Names.ColumnCaption(OXMS1) +
            ' | ' + Names.ColumnCaption(OXMS2) +
            ' | ' + Names.ColumnCaption(OAll) +
            ' | ' + Names.ColumnCaption(OML));
    end;

    local procedure FlowUnitsAcrossApps(): Text
    var
        Names: Query "LT QFE Flow UnitsAcrossApps";
    begin
        Names.SetFilter(AUnit, 'X');
        Names.SetFilter(ATwo, 'X');
        exit(Names.GetFilters() + ' / ' + Names.ColumnCaption(AUnit) +
            ' | ' + Names.ColumnCaption(ADan) +
            ' | ' + Names.ColumnCaption(ABase) +
            ' | ' + Names.ColumnCaption(ATwo));
    end;

    local procedure NormalUnitsAcrossApps(): Text
    var
        Names: Query "LT QFE Normal UnitsAcrossApps";
    begin
        Names.SetFilter(AUnit, 'X');
        Names.SetFilter(ATwo, 'X');
        exit(Names.GetFilters() + ' / ' + Names.ColumnCaption(AUnit) +
            ' | ' + Names.ColumnCaption(ADan) +
            ' | ' + Names.ColumnCaption(ABase) +
            ' | ' + Names.ColumnCaption(ATwo));
    end;

    local procedure FlowFileCultures(): Text
    var
        Names: Query "LT QFE Flow FileCultures";
    begin
        Names.SetFilter(FEnglish, 'X');
        Names.SetFilter(FEnglML, 'X');
        exit(Names.GetFilters() + ' / ' + Names.ColumnCaption(FEnglish) +
            ' | ' + Names.ColumnCaption(FGerman) +
            ' | ' + Names.ColumnCaption(FAustrian) +
            ' | ' + Names.ColumnCaption(FBothGerman) +
            ' | ' + Names.ColumnCaption(FSpanish) +
            ' | ' + Names.ColumnCaption(FEnglGerman) +
            ' | ' + Names.ColumnCaption(FEnglNone) +
            ' | ' + Names.ColumnCaption(FEnglML));
    end;

    local procedure NormalFileCultures(): Text
    var
        Names: Query "LT QFE Normal FileCultures";
    begin
        Names.SetFilter(FEnglish, 'X');
        Names.SetFilter(FEnglML, 'X');
        exit(Names.GetFilters() + ' / ' + Names.ColumnCaption(FEnglish) +
            ' | ' + Names.ColumnCaption(FGerman) +
            ' | ' + Names.ColumnCaption(FAustrian) +
            ' | ' + Names.ColumnCaption(FBothGerman) +
            ' | ' + Names.ColumnCaption(FSpanish) +
            ' | ' + Names.ColumnCaption(FEnglGerman) +
            ' | ' + Names.ColumnCaption(FEnglNone) +
            ' | ' + Names.ColumnCaption(FEnglML));
    end;

    local procedure FlowUnitSources(): Text
    var
        Names: Query "LT QFE Flow UnitSources";
    begin
        Names.SetFilter(WGood, 'X');
        Names.SetFilter(WExtNone, 'X');
        exit(Names.GetFilters() + ' / ' + Names.ColumnCaption(WGood) +
            ' | ' + Names.ColumnCaption(WOld) +
            ' | ' + Names.ColumnCaption(WCase) +
            ' | ' + Names.ColumnCaption(WSpace) +
            ' | ' + Names.ColumnCaption(WName) +
            ' | ' + Names.ColumnCaption(WMissing) +
            ' | ' + Names.ColumnCaption(WNone) +
            ' | ' + Names.ColumnCaption(WEmpty) +
            ' | ' + Names.ColumnCaption(WOldDan) +
            ' | ' + Names.ColumnCaption(WOldEngl) +
            ' | ' + Names.ColumnCaption(WOldAustr) +
            ' | ' + Names.ColumnCaption(WExtOld) +
            ' | ' + Names.ColumnCaption(WExtFalls) +
            ' | ' + Names.ColumnCaption(WExtGood) +
            ' | ' + Names.ColumnCaption(WExtNone));
    end;

    local procedure NormalUnitSources(): Text
    var
        Names: Query "LT QFE Normal UnitSources";
    begin
        Names.SetFilter(WGood, 'X');
        Names.SetFilter(WExtNone, 'X');
        exit(Names.GetFilters() + ' / ' + Names.ColumnCaption(WGood) +
            ' | ' + Names.ColumnCaption(WOld) +
            ' | ' + Names.ColumnCaption(WCase) +
            ' | ' + Names.ColumnCaption(WSpace) +
            ' | ' + Names.ColumnCaption(WName) +
            ' | ' + Names.ColumnCaption(WMissing) +
            ' | ' + Names.ColumnCaption(WNone) +
            ' | ' + Names.ColumnCaption(WEmpty) +
            ' | ' + Names.ColumnCaption(WOldDan) +
            ' | ' + Names.ColumnCaption(WOldEngl) +
            ' | ' + Names.ColumnCaption(WOldAustr) +
            ' | ' + Names.ColumnCaption(WExtOld) +
            ' | ' + Names.ColumnCaption(WExtFalls) +
            ' | ' + Names.ColumnCaption(WExtGood) +
            ' | ' + Names.ColumnCaption(WExtNone));
    end;

    local procedure FieldUnitSources(): Text
    var
        Source: Record "LT TX QFE Src";
    begin
        exit(Source.FieldCaption("W Good") +
            ' | ' + Source.FieldCaption("W Old") +
            ' | ' + Source.FieldCaption("W Case") +
            ' | ' + Source.FieldCaption("W Space") +
            ' | ' + Source.FieldCaption("W Name") +
            ' | ' + Source.FieldCaption("W Missing") +
            ' | ' + Source.FieldCaption("W None") +
            ' | ' + Source.FieldCaption("W Empty") +
            ' | ' + Source.FieldCaption("W Old Dan") +
            ' | ' + Source.FieldCaption("W Old Engl") +
            ' | ' + Source.FieldCaption("W Old Austr") +
            ' | ' + Source.FieldCaption("W Ext Old") +
            ' | ' + Source.FieldCaption("W Ext Falls") +
            ' | ' + Source.FieldCaption("W Ext Good") +
            ' | ' + Source.FieldCaption("W Ext None"));
    end;

    [Test]
    procedure ColumnCaption_FlowField_SourceOfTheUnit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveLanguages(Observer, 'FlowUnitSources', '1033,2057,1030,1031,3079,1036');
        Observer.Expect('1033', 'W Good T en: X, W Ext None E: X / W Good T en | W Old T | W Case T | W Space T | W Name T | W Missing T | W None T en | W Empty T en | W Old Dan T en | W Old Engl T | W Old Austr T | W Ext Old E | W Ext Falls E | W Ext Good E en | W Ext None E');
        Observer.Expect('2057', 'W Good T en: X, W Ext None E: X / W Good T en | W Old T | W Case T | W Space T | W Name T | W Missing T | W None T en | W Empty T en | W Old Dan T en | W Old Engl T | W Old Austr T | W Ext Old E | W Ext Falls E | W Ext Good E en | W Ext None E');
        Observer.Expect('1030', 'W Good T da: X, W Ext None T da: X / W Good T da | W Old T | W Case T | W Space T | W Name T | W Missing T | W None T da | W Empty T da | W Old Dan T en | W Old Engl T da | W Old Austr T | W Ext Old E | W Ext Falls T da | W Ext Good E da | W Ext None T da');
        Observer.Expect('1031', 'W Good T de: X, W Ext None T de: X / W Good T de | W Old T | W Case T | W Space T | W Name T | W Missing T | W None T de | W Empty T de | W Old Dan T de | W Old Engl T | W Old Austr T de | W Ext Old E | W Ext Falls T de | W Ext Good E de | W Ext None T de');
        Observer.Expect('3079', 'W Good T de: X, W Ext None T de: X / W Good T de | W Old T | W Case T | W Space T | W Name T | W Missing T | W None T de | W Empty T de | W Old Dan T de | W Old Engl T | W Old Austr T de | W Ext Old E | W Ext Falls T de | W Ext Good E de | W Ext None T de');
        Observer.Expect('1036', 'W Good T en: X, W Ext None E: X / W Good T en | W Old T | W Case T | W Space T | W Name T | W Missing T | W None T en | W Empty T en | W Old Dan T en | W Old Engl T | W Old Austr T | W Ext Old E | W Ext Falls E | W Ext Good E en | W Ext None E');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_NormalField_SourceOfTheUnit_Control()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveLanguages(Observer, 'NormalUnitSources', '1033,2057,1030,1031,3079,1036');
        Observer.Expect('1033', 'W Good T en: X, W Ext None E: X / W Good T en | W Old T | W Case T | W Space T | W Name T | W Missing T | W None T en | W Empty T en | W Old Dan T en | W Old Engl T | W Old Austr T | W Ext Old E | W Ext Falls E | W Ext Good E en | W Ext None E');
        Observer.Expect('2057', 'W Good T en: X, W Ext None E: X / W Good T en | W Old T | W Case T | W Space T | W Name T | W Missing T | W None T en | W Empty T en | W Old Dan T en | W Old Engl T | W Old Austr T | W Ext Old E | W Ext Falls E | W Ext Good E en | W Ext None E');
        Observer.Expect('1030', 'W Good T da: X, W Ext None T da: X / W Good T da | W Old T | W Case T | W Space T | W Name T | W Missing T | W None T da | W Empty T da | W Old Dan T en | W Old Engl T da | W Old Austr T | W Ext Old E | W Ext Falls T da | W Ext Good E da | W Ext None T da');
        Observer.Expect('1031', 'W Good T de: X, W Ext None T de: X / W Good T de | W Old T | W Case T | W Space T | W Name T | W Missing T | W None T de | W Empty T de | W Old Dan T de | W Old Engl T | W Old Austr T de | W Ext Old E | W Ext Falls T de | W Ext Good E de | W Ext None T de');
        Observer.Expect('3079', 'W Good T de: X, W Ext None T de: X / W Good T de | W Old T | W Case T | W Space T | W Name T | W Missing T | W None T de | W Empty T de | W Old Dan T de | W Old Engl T | W Old Austr T de | W Ext Old E | W Ext Falls T de | W Ext Good E de | W Ext None T de');
        Observer.Expect('1036', 'W Good T en: X, W Ext None E: X / W Good T en | W Old T | W Case T | W Space T | W Name T | W Missing T | W None T en | W Empty T en | W Old Dan T en | W Old Engl T | W Old Austr T | W Ext Old E | W Ext Falls E | W Ext Good E en | W Ext None E');
        Observer.Verify();
    end;

    [Test]
    procedure FieldCaption_SourceOfTheUnit_Control()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveLanguages(Observer, 'FieldUnitSources', '1033,2057,1030,1031,3079,1036');
        Observer.Expect('1033', 'W Good T en | W Old T | W Case T | W Space T | W Name T | W Missing T | W None T en | W Empty T en | W Old Dan T en | W Old Engl T | W Old Austr T | W Ext Old E | W Ext Falls E | W Ext Good E en | W Ext None E');
        Observer.Expect('2057', 'W Good T en | W Old T | W Case T | W Space T | W Name T | W Missing T | W None T en | W Empty T en | W Old Dan T en | W Old Engl T | W Old Austr T | W Ext Old E | W Ext Falls E | W Ext Good E en | W Ext None E');
        Observer.Expect('1030', 'W Good T da | W Old T | W Case T | W Space T | W Name T | W Missing T | W None T da | W Empty T da | W Old Dan T en | W Old Engl T da | W Old Austr T | W Ext Old E | W Ext Falls T da | W Ext Good E da | W Ext None T da');
        Observer.Expect('1031', 'W Good T de | W Old T | W Case T | W Space T | W Name T | W Missing T | W None T de | W Empty T de | W Old Dan T de | W Old Engl T | W Old Austr T de | W Ext Old E | W Ext Falls T de | W Ext Good E de | W Ext None T de');
        Observer.Expect('3079', 'W Good T de | W Old T | W Case T | W Space T | W Name T | W Missing T | W None T de | W Empty T de | W Old Dan T de | W Old Engl T | W Old Austr T de | W Ext Old E | W Ext Falls T de | W Ext Good E de | W Ext None T de');
        Observer.Expect('1036', 'W Good T en | W Old T | W Case T | W Space T | W Name T | W Missing T | W None T en | W Empty T en | W Old Dan T en | W Old Engl T | W Old Austr T | W Ext Old E | W Ext Falls E | W Ext Good E en | W Ext None E');
        Observer.Verify();
    end;
}
