// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-query-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own tables 75088-75090, 97050, 65316-65318, 65320-65322, 65324-65326, 65329, table extensions 65323, 65324, 65328, queries 75091-75096, 65325-65357, 90830-90835, report 65358,
//   enum ALT Color (60010), table LT DK Row (82861, localization/app-xliff/TranslatedCaptionsDa.al), test codeunit 75097, codeunit 66966
// local object: the FlowFields (Lookup, Count, Exist) of the third data item of a join chain are the subject of the probe; no shared fixture has them
// Probe (observe only): al-runner issue 7401 (follow-up to 6990). QueryOuterFlowFilters.al and QueryOuterFlowKinds.al pin a filter() element and a
//   column over a FlowField of a data item joined directly below the top data item. This probe asks the same one level deeper:
//   Contact > Line > Header, with the FlowFields on Header, for the join types
//     Inner Outer   Line InnerJoin, Header LeftOuterJoin (the reported chain)
//     Outer Outer   Line LeftOuterJoin, Header LeftOuterJoin
//     Default       no SqlJoinType on either
//     Inner Inner   both InnerJoin (control)
//   each as filter() elements over the Lookup, Count and Exist FlowFields (SetFilter and SetRange on them, then the rows) and, for the first two,
//   as plain columns over them (values, and SetRange on the column). The queries are global variables of the test codeunit, as in the report.
//   Rows: contact C1 has line 1 (header H1), line 2 (header H2) and line 3 (header H9, which does not exist); C2 has line 4 (header H3);
//   C3 has no line. Header H1 has customer K1 (Alpha), H2 has K2 (Beta), H3 has K9 (no such customer), H4 has no line.
//   "Customer Name" = lookup(Customer.Name), "Line Count" = count(Line where Header No.), "Has Customer" = exist(Customer).
//   A row is observed as contact/line/header, with [name|count|has] for the column queries.
// Area of the GetFilters_* tests at the end (tables 65316-65318, 65320-65322, 65324-65326, 65329, table extensions 65323, 65324 and 65328, queries 65325-65357, 90830-90835), written against a local
//   BC 28.5.54976.60507 service tier: the name that GetFilters() and ColumnCaption() give a query column or filter() element over a FlowField. Each
//   cell is observed as "GetFilters / ColumnCaption" with a filter on that column only.
//   Cells: Count and Exist over tables whose primary key is field 1, another field, several fields, a field with a Caption, or not declared; Count over the
//   data item's own table and over a table the query joins; Sum, Average, Min and Max of Decimal, Integer and Date fields; Lookup of each field type, of the key field, and of fields with a
//   Caption, an empty Caption, CaptionML, a Caption that a table extension modifies or a CaptionClass, and of a field that is a FlowField itself;
//     negated Sum, Exist, Count, Average, Min, Max and Lookup; FlowFields with a Caption, without a condition, with a const or filter condition and with a FlowFilter;
//   FlowFields and source fields of a table extension; system fields; tables of Base Application and the User table; as column and as filter()
//     element; in one data item, above a join, one data item below the
//   top one (no SqlJoinType, inner, left, right and full outer, cross), two below (inner, left, right and full outer) and three below (inner and left
//     outer); columns with Caption, ReverseSign, Method and ColumnFilter; a DataItemTableFilter; several filters at once.
//   Facts:
//   - The name is the caption of the field the CalcFormula reads: the field that Sum, Average, Min, Max and Lookup name, the first field of the primary
//     key of the counted table for Count, and "timestamp" for Exist, also when negated. It is the same at every place in the query.
//   - Neither the name and Caption of the FlowField nor the Caption of the query column changes it.
//   - A column with a Method over a FlowField goes by the name of the column, also when the column has a Caption. A column with a Method over a normal
//     field goes by its Caption (control).
//   - A CaptionClass of the source field is not used, whether '3,...', another area or an expression: the Caption is, else the field name. The same holds for a
//     column over a normal field (control).
//   - Under GlobalLanguage 1031 the name stays "timestamp", while the value reads "Ja". A source field that the app's da-DK file
//     translates gives its Danish caption under 1030, for Lookup and Count, as a column over the field itself does (control).
//   - System fields give "System ID", "Created At", "Created By", "Modified At", "Modified By" and "timestamp" (SystemRowVersion), under 1031
//     "System-ID", "Erstellt am", "Erstellt von", "Geändert am", "Geändert von" and "timestamp", as a column over the system field itself does (control).
//   - An empty Caption gives an empty name. CaptionML follows the language (ENU, DEU). A Caption modified by a table extension gives the new one. All three
//     as a column over the field itself does (control). A Lookup of a field that is a FlowField itself gives the caption of that field, one step only.
//   Cells of the last 20 tests, each for the FlowField column and for a column over the field itself (control), per language as "GetFilters of all
//     columns / ColumnCaption of each": a CaptionClass without a comma, empty, without a Caption, set by the table, by a table extension or by both,
//     as a text or an expression; CaptionML with ENU, DEU and FRA, ENU only, ENU and DEU, the codes of main languages, codes of single regions, and ENG
//     and ENA without ENU; a Caption that a table extension changes with CaptionML and the reverse; a da-DK translation file; system fields; filter()
//     elements over FlowFilter fields; negated formulas.
//   Facts:
//   - A FlowFilter field in a filter() element goes by its own caption, or by the Caption of the element. Its CaptionClass is not used either.
//   - CaptionML: the entry of the language itself (DES under 2055), else the entry of its main language (DEU), else ENU, else the field name.
//   - A Caption is the ENU entry. What a table extension sets replaces the entries of the same language only.
//   - The da-DK file counts for a field without a Caption and beside a CaptionClass, but not beside a CaptionML. A Caption that a table extension of the
//     same app sets has a unit of its own (Table ... - Change ...), which goes before the unit of the field.
//   - System fields have their captions in the language of the session. Under 1078, 2068, 4103 and 5132 they are the English ones.
//   - In a report the captions of the app are searched in the language of the report (CurrReport.Language or that of its variable) first, then in
//     GlobalLanguage, then ENU.
//   - The captions of system fields follow neither the report nor a GlobalLanguage(n) of a called procedure that has returned: they have the language
//     that the running procedure or one of its callers set.
//   Left out: GlobalLanguage(n) inside a report, and CaptionML under 1028, 1078, 2052 and 3076. More captions set by table extensions: LTQFECaptionSetters.Codeunit.al.
//   Left out: a Count over a virtual or a temporary table, because BC refuses such a query (28.5: "Query not supported due to FlowField").
// BC versions: 27, 28, 29

table 75088 "LT QOJ Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Line No."; Integer) { }
        field(2; "Contact No."; Code[10]) { }
        field(3; "Header No."; Code[10]) { }
    }
    keys
    {
        key(PK; "Line No.") { Clustered = true; }
    }
}

table 75089 "LT QOJ Header"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; "Customer No."; Code[10]) { }
        field(10; "Customer Name"; Text[30])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT QOJ Customer".Name where("No." = field("Customer No.")));
            Editable = false;
        }
        field(11; "Line Count"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT QOJ Line" where("Header No." = field("No.")));
            Editable = false;
        }
        field(12; "Has Customer"; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LT QOJ Customer" where("No." = field("Customer No.")));
            Editable = false;
        }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 75090 "LT QOJ Customer"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[30]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

query 75091 "LT QOJ Inner Outer Filter"
{
    QueryType = Normal;
    OrderBy = ascending(ContactNo), ascending(LineNo);

    elements
    {
        dataitem(Contact; "LT FB Row")
        {
            column(ContactNo; "No.") { }

            dataitem(Line; "LT QOJ Line")
            {
                DataItemLink = "Contact No." = Contact."No.";
                SqlJoinType = InnerJoin;
                column(LineNo; "Line No.") { }

                dataitem(Hdr; "LT QOJ Header")
                {
                    DataItemLink = "No." = Line."Header No.";
                    SqlJoinType = LeftOuterJoin;
                    column(HdrNo; "No.") { }
                    filter(Hdr_Customer_Name; "Customer Name") { }
                    filter(Hdr_Line_Count; "Line Count") { }
                    filter(Hdr_Has_Customer; "Has Customer") { }
                }
            }
        }
    }
}

query 75092 "LT QOJ Inner Outer Column"
{
    QueryType = Normal;
    OrderBy = ascending(ContactNo), ascending(LineNo);

    elements
    {
        dataitem(Contact; "LT FB Row")
        {
            column(ContactNo; "No.") { }

            dataitem(Line; "LT QOJ Line")
            {
                DataItemLink = "Contact No." = Contact."No.";
                SqlJoinType = InnerJoin;
                column(LineNo; "Line No.") { }

                dataitem(Hdr; "LT QOJ Header")
                {
                    DataItemLink = "No." = Line."Header No.";
                    SqlJoinType = LeftOuterJoin;
                    column(HdrNo; "No.") { }
                    column(Hdr_Customer_Name; "Customer Name") { }
                    column(Hdr_Line_Count; "Line Count") { }
                    column(Hdr_Has_Customer; "Has Customer") { }
                }
            }
        }
    }
}

query 75093 "LT QOJ Outer Outer Filter"
{
    QueryType = Normal;
    OrderBy = ascending(ContactNo), ascending(LineNo);

    elements
    {
        dataitem(Contact; "LT FB Row")
        {
            column(ContactNo; "No.") { }

            dataitem(Line; "LT QOJ Line")
            {
                DataItemLink = "Contact No." = Contact."No.";
                SqlJoinType = LeftOuterJoin;
                column(LineNo; "Line No.") { }

                dataitem(Hdr; "LT QOJ Header")
                {
                    DataItemLink = "No." = Line."Header No.";
                    SqlJoinType = LeftOuterJoin;
                    column(HdrNo; "No.") { }
                    filter(Hdr_Customer_Name; "Customer Name") { }
                    filter(Hdr_Line_Count; "Line Count") { }
                    filter(Hdr_Has_Customer; "Has Customer") { }
                }
            }
        }
    }
}

query 75094 "LT QOJ Outer Outer Column"
{
    QueryType = Normal;
    OrderBy = ascending(ContactNo), ascending(LineNo);

    elements
    {
        dataitem(Contact; "LT FB Row")
        {
            column(ContactNo; "No.") { }

            dataitem(Line; "LT QOJ Line")
            {
                DataItemLink = "Contact No." = Contact."No.";
                SqlJoinType = LeftOuterJoin;
                column(LineNo; "Line No.") { }

                dataitem(Hdr; "LT QOJ Header")
                {
                    DataItemLink = "No." = Line."Header No.";
                    SqlJoinType = LeftOuterJoin;
                    column(HdrNo; "No.") { }
                    column(Hdr_Customer_Name; "Customer Name") { }
                    column(Hdr_Line_Count; "Line Count") { }
                    column(Hdr_Has_Customer; "Has Customer") { }
                }
            }
        }
    }
}

query 75095 "LT QOJ Default Filter"
{
    QueryType = Normal;
    OrderBy = ascending(ContactNo), ascending(LineNo);

    elements
    {
        dataitem(Contact; "LT FB Row")
        {
            column(ContactNo; "No.") { }

            dataitem(Line; "LT QOJ Line")
            {
                DataItemLink = "Contact No." = Contact."No.";
                column(LineNo; "Line No.") { }

                dataitem(Hdr; "LT QOJ Header")
                {
                    DataItemLink = "No." = Line."Header No.";
                    column(HdrNo; "No.") { }
                    filter(Hdr_Customer_Name; "Customer Name") { }
                    filter(Hdr_Line_Count; "Line Count") { }
                    filter(Hdr_Has_Customer; "Has Customer") { }
                }
            }
        }
    }
}

query 75096 "LT QOJ Inner Inner Filter"
{
    QueryType = Normal;
    OrderBy = ascending(ContactNo), ascending(LineNo);

    elements
    {
        dataitem(Contact; "LT FB Row")
        {
            column(ContactNo; "No.") { }

            dataitem(Line; "LT QOJ Line")
            {
                DataItemLink = "Contact No." = Contact."No.";
                SqlJoinType = InnerJoin;
                column(LineNo; "Line No.") { }

                dataitem(Hdr; "LT QOJ Header")
                {
                    DataItemLink = "No." = Line."Header No.";
                    SqlJoinType = InnerJoin;
                    column(HdrNo; "No.") { }
                    filter(Hdr_Customer_Name; "Customer Name") { }
                    filter(Hdr_Line_Count; "Line Count") { }
                    filter(Hdr_Has_Customer; "Has Customer") { }
                }
            }
        }
    }
}

table 65324 "LT QFN Src A"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "A One"; Code[10]) { }
        field(7; "A Key"; Integer) { }
        field(8; "A Link"; Code[10]) { }
        field(9; "A Amount"; Decimal) { }
        field(10; "A Quantity"; Integer) { }
        field(12; "A Captioned"; Text[30])
        {
            Caption = 'A Field Caption';
        }
        field(13; "A Class"; Text[30])
        {
            Caption = 'A Class Caption';
            CaptionClass = '3,A Class Text';
        }
        field(14; "A Class Only"; Text[30])
        {
            CaptionClass = '3,A Class Text';
        }
        field(15; "A Class Area"; Text[30])
        {
            Caption = 'A Area Caption';
            CaptionClass = '1,1,1';
        }
        field(16; "A Class Event"; Text[30])
        {
            Caption = 'A Event Caption';
            CaptionClass = 'QFN,Any';
        }
        field(17; "A Class Code"; Text[30])
        {
            Caption = 'A Code Caption';
            CaptionClass = ClassFromCode();
        }
        field(18; "A Empty Caption"; Text[30])
        {
            Caption = '';
        }
        field(19; "A Two Captions"; Text[30])
        {
            CaptionML = ENU = 'A English Caption', DEU = 'A German Caption';
        }
        field(41; "A Flow"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT QFN Src B");
            Editable = false;
        }
        field(40; "A Modified"; Text[30])
        {
            Caption = 'A Before Modify';
        }
        field(20; "A Code"; Code[10]) { }
        field(21; "A Text"; Text[30]) { }
        field(22; "A Integer"; Integer) { }
        field(23; "A BigInteger"; BigInteger) { }
        field(24; "A Decimal"; Decimal) { }
        field(25; "A Boolean"; Boolean) { }
        field(26; "A Date"; Date) { }
        field(27; "A Time"; Time) { }
        field(28; "A DateTime"; DateTime) { }
        field(29; "A Duration"; Duration) { }
        field(30; "A Guid"; Guid) { }
        field(31; "A Option"; Option)
        {
            OptionMembers = X,Y;
        }
        field(32; "A Enum"; Enum "ALT Color") { }
    }
    keys
    {
        key(PK; "A Key") { Clustered = true; }
    }

    local procedure ClassFromCode(): Text
    begin
        exit('3,A Class From Code');
    end;
}

table 65316 "LT QFN Src B"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(9; "B Nine"; Integer) { }
        field(5; "B Five"; Integer) { }
        field(3; "B Three"; Integer) { }
        field(8; "B Link"; Code[10]) { }
    }
    keys
    {
        key(PK; "B Five") { Clustered = true; }
    }
}

table 65317 "LT QFN Src C"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "C One"; Integer) { }
        field(20; "C Twenty"; Integer) { }
        field(10; "C Ten"; Integer) { }
        field(8; "C Link"; Code[10]) { }
    }
    keys
    {
        key(PK; "C Twenty", "C Ten", "C One") { Clustered = true; }
        key(K2; "C Link", "C Ten") { }
    }
}

table 65318 "LT QFN Src D"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(3; "D Link"; Code[10]) { }
        field(6; "D Six"; Integer)
        {
            Caption = 'D Six Caption';
        }
        field(1; "D One"; Integer) { }
    }
    keys
    {
        key(PK; "D Six") { Clustered = true; }
    }
}

table 65325 "LT QFN Src E"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(4; "E Four"; Integer) { }
        field(2; "E Two"; Integer) { }
        field(3; "E Link"; Code[10]) { }
    }
}

table 65320 "LT QFN Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; "Src Link"; Code[10]) { }
        field(3; "Date Filter"; Date)
        {
            FieldClass = FlowFilter;
        }
        field(4; Num; Integer)
        {
            Caption = 'Num Caption';
        }
        field(100; "Count A"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT QFN Src A" where("A Link" = field("Src Link")));
            Editable = false;
        }
        field(101; "Exist A"; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LT QFN Src A" where("A Link" = field("Src Link")));
            Editable = false;
        }
        field(102; "Count B"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT QFN Src B" where("B Link" = field("Src Link")));
            Editable = false;
        }
        field(103; "Exist B"; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LT QFN Src B" where("B Link" = field("Src Link")));
            Editable = false;
        }
        field(104; "Count C"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT QFN Src C" where("C Link" = field("Src Link")));
            Editable = false;
        }
        field(105; "Exist C"; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LT QFN Src C" where("C Link" = field("Src Link")));
            Editable = false;
        }
        field(106; "Count D"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT QFN Src D" where("D Link" = field("Src Link")));
            Editable = false;
        }
        field(107; "Exist D"; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LT QFN Src D" where("D Link" = field("Src Link")));
            Editable = false;
        }
        field(108; "Count E"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT QFN Src E" where("E Link" = field("Src Link")));
            Editable = false;
        }
        field(109; "Exist E"; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LT QFN Src E" where("E Link" = field("Src Link")));
            Editable = false;
        }
        field(110; "Not Exist A"; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = -exist("LT QFN Src A" where("A Link" = field("Src Link")));
            Editable = false;
        }
        field(111; "Count Host"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT QFN Host" where("Src Link" = field("Src Link")));
            Editable = false;
        }
        field(112; "Count Line"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT QFN Line" where("Host No." = field("No.")));
            Editable = false;
        }
        field(113; "Sum Decimal"; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT QFN Src A"."A Amount" where("A Link" = field("Src Link")));
            Editable = false;
        }
        field(114; "Minus Sum"; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = -sum("LT QFN Src A"."A Amount" where("A Link" = field("Src Link")));
            Editable = false;
        }
        field(115; "Sum Integer"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT QFN Src A"."A Quantity" where("A Link" = field("Src Link")));
            Editable = false;
        }
        field(116; "Average Decimal"; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = average("LT QFN Src A"."A Amount" where("A Link" = field("Src Link")));
            Editable = false;
        }
        field(117; "Min Decimal"; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = min("LT QFN Src A"."A Amount" where("A Link" = field("Src Link")));
            Editable = false;
        }
        field(118; "Max Decimal"; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = max("LT QFN Src A"."A Amount" where("A Link" = field("Src Link")));
            Editable = false;
        }
        field(119; "Min Date"; Date)
        {
            FieldClass = FlowField;
            CalcFormula = min("LT QFN Src A"."A Date" where("A Link" = field("Src Link")));
            Editable = false;
        }
        field(120; "Max Integer"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = max("LT QFN Src A"."A Quantity" where("A Link" = field("Src Link")));
            Editable = false;
        }
        field(121; "Lookup One"; Code[10])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT QFN Src A"."A One" where("A Link" = field("Src Link")));
            Editable = false;
        }
        field(122; "Lookup Key"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT QFN Src A"."A Key" where("A Link" = field("Src Link")));
            Editable = false;
        }
        field(123; "Lookup Captioned"; Text[30])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT QFN Src A"."A Captioned" where("A Link" = field("Src Link")));
            Editable = false;
        }
        field(124; "Lookup Class"; Text[30])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT QFN Src A"."A Class" where("A Link" = field("Src Link")));
            Editable = false;
        }
        field(125; "Lookup Class Only"; Text[30])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT QFN Src A"."A Class Only" where("A Link" = field("Src Link")));
            Editable = false;
        }
        field(126; "Lookup Class Area"; Text[30])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT QFN Src A"."A Class Area" where("A Link" = field("Src Link")));
            Editable = false;
        }
        field(127; "Lookup Class Event"; Text[30])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT QFN Src A"."A Class Event" where("A Link" = field("Src Link")));
            Editable = false;
        }
        field(128; "Lookup Class Code"; Text[30])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT QFN Src A"."A Class Code" where("A Link" = field("Src Link")));
            Editable = false;
        }
        field(129; "Lookup Empty Caption"; Text[30])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT QFN Src A"."A Empty Caption" where("A Link" = field("Src Link")));
            Editable = false;
        }
        field(130; "Lookup Two Captions"; Text[30])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT QFN Src A"."A Two Captions" where("A Link" = field("Src Link")));
            Editable = false;
        }
        field(131; "Lookup Modified"; Text[30])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT QFN Src A"."A Modified" where("A Link" = field("Src Link")));
            Editable = false;
        }
        field(132; "Lookup Code"; Code[10])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT QFN Src A"."A Code" where("A Link" = field("Src Link")));
            Editable = false;
        }
        field(133; "Lookup Text"; Text[30])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT QFN Src A"."A Text" where("A Link" = field("Src Link")));
            Editable = false;
        }
        field(134; "Lookup Integer"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT QFN Src A"."A Integer" where("A Link" = field("Src Link")));
            Editable = false;
        }
        field(135; "Lookup BigInteger"; BigInteger)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT QFN Src A"."A BigInteger" where("A Link" = field("Src Link")));
            Editable = false;
        }
        field(136; "Lookup Decimal"; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT QFN Src A"."A Decimal" where("A Link" = field("Src Link")));
            Editable = false;
        }
        field(137; "Lookup Boolean"; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT QFN Src A"."A Boolean" where("A Link" = field("Src Link")));
            Editable = false;
        }
        field(138; "Lookup Date"; Date)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT QFN Src A"."A Date" where("A Link" = field("Src Link")));
            Editable = false;
        }
        field(139; "Lookup Time"; Time)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT QFN Src A"."A Time" where("A Link" = field("Src Link")));
            Editable = false;
        }
        field(140; "Lookup DateTime"; DateTime)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT QFN Src A"."A DateTime" where("A Link" = field("Src Link")));
            Editable = false;
        }
        field(141; "Lookup Duration"; Duration)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT QFN Src A"."A Duration" where("A Link" = field("Src Link")));
            Editable = false;
        }
        field(142; "Lookup Guid"; Guid)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT QFN Src A"."A Guid" where("A Link" = field("Src Link")));
            Editable = false;
        }
        field(143; "Lookup Option"; Option)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT QFN Src A"."A Option" where("A Link" = field("Src Link")));
            Editable = false;
            OptionMembers = X,Y;
        }
        field(144; "Lookup Enum"; Enum "ALT Color")
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT QFN Src A"."A Enum" where("A Link" = field("Src Link")));
            Editable = false;
        }
        field(145; "Capt Count"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT QFN Src A" where("A Link" = field("Src Link")));
            Editable = false;
            Caption = 'Flow Caption';
        }
        field(146; "Capt Exist"; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LT QFN Src A" where("A Link" = field("Src Link")));
            Editable = false;
            Caption = 'Flow Caption';
        }
        field(147; "Capt Sum"; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT QFN Src A"."A Amount" where("A Link" = field("Src Link")));
            Editable = false;
            Caption = 'Flow Caption';
        }
        field(148; "Capt Lookup"; Text[30])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT QFN Src A"."A Text" where("A Link" = field("Src Link")));
            Editable = false;
            Caption = 'Flow Caption';
        }
        field(149; "All Count"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT QFN Src A");
            Editable = false;
        }
        field(150; "All Exist"; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LT QFN Src A");
            Editable = false;
        }
        field(151; "All Sum"; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT QFN Src A"."A Amount");
            Editable = false;
        }
        field(152; "Two Count"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT QFN Src A" where("A Link" = field("Src Link"), "A Quantity" = const(1)));
            Editable = false;
        }
        field(153; "Two Exist"; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LT QFN Src A" where("A Link" = field("Src Link"), "A Quantity" = filter(> 1)));
            Editable = false;
        }
        field(154; "Date Sum"; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT QFN Src A"."A Amount" where("A Link" = field("Src Link"), "A Date" = field("Date Filter")));
            Editable = false;
        }
        field(155; "Ext Lookup"; Text[30])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT QFN Src A"."A Ext Field" where("A Link" = field("Src Link")));
            Editable = false;
        }
        field(156; "Lookup Flow"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT QFN Src A"."A Flow" where("A Link" = field("Src Link")));
            Editable = false;
        }
        field(157; "Sys System Id"; Guid)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT QFN Src A".SystemId where("A Link" = field("Src Link")));
            Editable = false;
        }
        field(158; "Sys Created At"; DateTime)
        {
            FieldClass = FlowField;
            CalcFormula = min("LT QFN Src A".SystemCreatedAt where("A Link" = field("Src Link")));
            Editable = false;
        }
        field(159; "Sys Created By"; Guid)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT QFN Src A".SystemCreatedBy where("A Link" = field("Src Link")));
            Editable = false;
        }
        field(160; "Sys Modified At"; DateTime)
        {
            FieldClass = FlowField;
            CalcFormula = max("LT QFN Src A".SystemModifiedAt where("A Link" = field("Src Link")));
            Editable = false;
        }
        field(161; "Sys Modified By"; Guid)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT QFN Src A".SystemModifiedBy where("A Link" = field("Src Link")));
            Editable = false;
        }
        field(162; "Sys Row Version"; BigInteger)
        {
            FieldClass = FlowField;
            CalcFormula = max("LT QFN Src A".SystemRowVersion where("A Link" = field("Src Link")));
            Editable = false;
        }
        field(163; "Count Sales Line"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("Sales Line" where("Line No." = field(Num)));
            Editable = false;
        }
        field(164; "Lookup Customer"; Text[100])
        {
            FieldClass = FlowField;
            CalcFormula = lookup(Customer.Name where("No." = field("Src Link")));
            Editable = false;
        }
        field(165; "Count User"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count(User where("User Name" = field("Src Link")));
            Editable = false;
        }
        field(166; "Lookup User"; Code[50])
        {
            FieldClass = FlowField;
            CalcFormula = lookup(User."User Name" where("User Name" = field("Src Link")));
            Editable = false;
        }
        field(167; "Danish Lookup"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT DK Row".K where(K = field(Num)));
            Editable = false;
        }
        field(168; "Danish Count"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT DK Row" where(K = field(Num)));
            Editable = false;
        }
        field(169; "Danish Exist"; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LT DK Row" where(K = field(Num)));
            Editable = false;
        }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 65321 "LT QFN Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(4; "Host No."; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; "Top No."; Integer) { }
    }
    keys
    {
        key(PK; "Line No.") { Clustered = true; }
    }
}

table 65322 "LT QFN Top"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Top No."; Integer) { }
    }
    keys
    {
        key(PK; "Top No.") { Clustered = true; }
    }
}

tableextension 65323 "LT QFN Src A Ext" extends "LT QFN Src A"
{
    fields
    {
        field(65323; "A Ext Field"; Text[30]) { }
        modify("A Modified")
        {
            Caption = 'A After Modify';
        }
    }
}

tableextension 65324 "LT QFN Host Ext" extends "LT QFN Host"
{
    fields
    {
        field(65324; "Ext Count"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT QFN Src B" where("B Link" = field("Src Link")));
            Editable = false;
        }
        field(65325; "Ext Text"; Text[30])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT QFN Src A"."A Text" where("A Link" = field("Src Link")));
            Editable = false;
        }
    }
}

query 65325 "LT QFN One Item Column"
{
    QueryType = Normal;

    elements
    {
        dataitem(Host; "LT QFN Host")
        {
            column(HostNo; "No.") { }
            column(CountA; "Count A") { }
            column(ExistA; "Exist A") { }
            column(CountB; "Count B") { }
            column(ExistB; "Exist B") { }
            column(CountC; "Count C") { }
            column(ExistC; "Exist C") { }
            column(CountD; "Count D") { }
            column(ExistD; "Exist D") { }
            column(CountE; "Count E") { }
            column(ExistE; "Exist E") { }
            column(NotExistA; "Not Exist A") { }
            column(CountHost; "Count Host") { }
            column(CountLine; "Count Line") { }
            column(SumDecimal; "Sum Decimal") { }
            column(MinusSum; "Minus Sum") { }
            column(SumInteger; "Sum Integer") { }
            column(AverageDecimal; "Average Decimal") { }
            column(MinDecimal; "Min Decimal") { }
            column(MaxDecimal; "Max Decimal") { }
            column(MinDate; "Min Date") { }
            column(MaxInteger; "Max Integer") { }
            column(LookupOne; "Lookup One") { }
            column(LookupKey; "Lookup Key") { }
            column(LookupCaptioned; "Lookup Captioned") { }
            column(LookupClass; "Lookup Class") { }
            column(LookupClassOnly; "Lookup Class Only") { }
            column(LookupClassArea; "Lookup Class Area") { }
            column(LookupClassEvent; "Lookup Class Event") { }
            column(LookupClassCode; "Lookup Class Code") { }
            column(LookupCode; "Lookup Code") { }
            column(LookupText; "Lookup Text") { }
            column(LookupInteger; "Lookup Integer") { }
            column(LookupBigInteger; "Lookup BigInteger") { }
            column(LookupDecimal; "Lookup Decimal") { }
            column(LookupBoolean; "Lookup Boolean") { }
            column(LookupDate; "Lookup Date") { }
            column(LookupTime; "Lookup Time") { }
            column(LookupDateTime; "Lookup DateTime") { }
            column(LookupDuration; "Lookup Duration") { }
            column(LookupGuid; "Lookup Guid") { }
            column(LookupOption; "Lookup Option") { }
            column(LookupEnum; "Lookup Enum") { }
            column(CaptCount; "Capt Count") { }
            column(CaptExist; "Capt Exist") { }
            column(CaptSum; "Capt Sum") { }
            column(CaptLookup; "Capt Lookup") { }
            column(AllCount; "All Count") { }
            column(AllExist; "All Exist") { }
            column(AllSum; "All Sum") { }
            column(TwoCount; "Two Count") { }
            column(TwoExist; "Two Exist") { }
            column(DateSum; "Date Sum") { }
            column(ExtLookup; "Ext Lookup") { }
            column(ExtCount; "Ext Count") { }
            column(ExtText; "Ext Text") { }
        }
    }
}

query 65326 "LT QFN One Item Filter"
{
    QueryType = Normal;

    elements
    {
        dataitem(Host; "LT QFN Host")
        {
            column(HostNo; "No.") { }
            filter(CountA; "Count A") { }
            filter(ExistA; "Exist A") { }
            filter(CountB; "Count B") { }
            filter(ExistB; "Exist B") { }
            filter(CountC; "Count C") { }
            filter(ExistC; "Exist C") { }
            filter(CountD; "Count D") { }
            filter(ExistD; "Exist D") { }
            filter(CountE; "Count E") { }
            filter(ExistE; "Exist E") { }
            filter(NotExistA; "Not Exist A") { }
            filter(CountHost; "Count Host") { }
            filter(CountLine; "Count Line") { }
            filter(SumDecimal; "Sum Decimal") { }
            filter(MinusSum; "Minus Sum") { }
            filter(SumInteger; "Sum Integer") { }
            filter(AverageDecimal; "Average Decimal") { }
            filter(MinDecimal; "Min Decimal") { }
            filter(MaxDecimal; "Max Decimal") { }
            filter(MinDate; "Min Date") { }
            filter(MaxInteger; "Max Integer") { }
            filter(LookupOne; "Lookup One") { }
            filter(LookupKey; "Lookup Key") { }
            filter(LookupCaptioned; "Lookup Captioned") { }
            filter(LookupClass; "Lookup Class") { }
            filter(LookupClassOnly; "Lookup Class Only") { }
            filter(LookupClassArea; "Lookup Class Area") { }
            filter(LookupClassEvent; "Lookup Class Event") { }
            filter(LookupClassCode; "Lookup Class Code") { }
            filter(LookupCode; "Lookup Code") { }
            filter(LookupText; "Lookup Text") { }
            filter(LookupInteger; "Lookup Integer") { }
            filter(LookupBigInteger; "Lookup BigInteger") { }
            filter(LookupDecimal; "Lookup Decimal") { }
            filter(LookupBoolean; "Lookup Boolean") { }
            filter(LookupDate; "Lookup Date") { }
            filter(LookupTime; "Lookup Time") { }
            filter(LookupDateTime; "Lookup DateTime") { }
            filter(LookupDuration; "Lookup Duration") { }
            filter(LookupGuid; "Lookup Guid") { }
            filter(LookupOption; "Lookup Option") { }
            filter(LookupEnum; "Lookup Enum") { }
            filter(CaptCount; "Capt Count") { }
            filter(CaptExist; "Capt Exist") { }
            filter(CaptSum; "Capt Sum") { }
            filter(CaptLookup; "Capt Lookup") { }
            filter(AllCount; "All Count") { }
            filter(AllExist; "All Exist") { }
            filter(AllSum; "All Sum") { }
            filter(TwoCount; "Two Count") { }
            filter(TwoExist; "Two Exist") { }
            filter(DateSum; "Date Sum") { }
            filter(ExtLookup; "Ext Lookup") { }
            filter(ExtCount; "Ext Count") { }
            filter(ExtText; "Ext Text") { }
        }
    }
}

query 65327 "LT QFN Child Inner Column"
{
    QueryType = Normal;

    elements
    {
        dataitem(Line; "LT QFN Line")
        {
            column(LineNo; "Line No.") { }
            dataitem(Host; "LT QFN Host")
            {
                DataItemLink = "No." = Line."Host No.";
                SqlJoinType = InnerJoin;
                column(HostNo; "No.") { }
                column(CountA; "Count A") { }
                column(ExistA; "Exist A") { }
                column(CountB; "Count B") { }
                column(ExistB; "Exist B") { }
                column(CountC; "Count C") { }
                column(ExistC; "Exist C") { }
                column(CountD; "Count D") { }
                column(ExistD; "Exist D") { }
                column(CountE; "Count E") { }
                column(ExistE; "Exist E") { }
                column(NotExistA; "Not Exist A") { }
                column(CountHost; "Count Host") { }
                column(CountLine; "Count Line") { }
                column(SumDecimal; "Sum Decimal") { }
                column(MinusSum; "Minus Sum") { }
                column(SumInteger; "Sum Integer") { }
                column(AverageDecimal; "Average Decimal") { }
                column(MinDecimal; "Min Decimal") { }
                column(MaxDecimal; "Max Decimal") { }
                column(MinDate; "Min Date") { }
                column(MaxInteger; "Max Integer") { }
                column(LookupOne; "Lookup One") { }
                column(LookupKey; "Lookup Key") { }
                column(LookupCaptioned; "Lookup Captioned") { }
                column(LookupClass; "Lookup Class") { }
                column(LookupClassOnly; "Lookup Class Only") { }
                column(LookupClassArea; "Lookup Class Area") { }
                column(LookupClassEvent; "Lookup Class Event") { }
                column(LookupClassCode; "Lookup Class Code") { }
                column(LookupCode; "Lookup Code") { }
                column(LookupText; "Lookup Text") { }
                column(LookupInteger; "Lookup Integer") { }
                column(LookupBigInteger; "Lookup BigInteger") { }
                column(LookupDecimal; "Lookup Decimal") { }
                column(LookupBoolean; "Lookup Boolean") { }
                column(LookupDate; "Lookup Date") { }
                column(LookupTime; "Lookup Time") { }
                column(LookupDateTime; "Lookup DateTime") { }
                column(LookupDuration; "Lookup Duration") { }
                column(LookupGuid; "Lookup Guid") { }
                column(LookupOption; "Lookup Option") { }
                column(LookupEnum; "Lookup Enum") { }
                column(CaptCount; "Capt Count") { }
                column(CaptExist; "Capt Exist") { }
                column(CaptSum; "Capt Sum") { }
                column(CaptLookup; "Capt Lookup") { }
                column(AllCount; "All Count") { }
                column(AllExist; "All Exist") { }
                column(AllSum; "All Sum") { }
                column(TwoCount; "Two Count") { }
                column(TwoExist; "Two Exist") { }
                column(DateSum; "Date Sum") { }
                column(ExtLookup; "Ext Lookup") { }
                column(ExtCount; "Ext Count") { }
                column(ExtText; "Ext Text") { }
            }
        }
    }
}

query 65328 "LT QFN Child Inner Filter"
{
    QueryType = Normal;

    elements
    {
        dataitem(Line; "LT QFN Line")
        {
            column(LineNo; "Line No.") { }
            dataitem(Host; "LT QFN Host")
            {
                DataItemLink = "No." = Line."Host No.";
                SqlJoinType = InnerJoin;
                column(HostNo; "No.") { }
                filter(CountA; "Count A") { }
                filter(ExistA; "Exist A") { }
                filter(CountB; "Count B") { }
                filter(ExistB; "Exist B") { }
                filter(CountC; "Count C") { }
                filter(ExistC; "Exist C") { }
                filter(CountD; "Count D") { }
                filter(ExistD; "Exist D") { }
                filter(CountE; "Count E") { }
                filter(ExistE; "Exist E") { }
                filter(NotExistA; "Not Exist A") { }
                filter(CountHost; "Count Host") { }
                filter(CountLine; "Count Line") { }
                filter(SumDecimal; "Sum Decimal") { }
                filter(MinusSum; "Minus Sum") { }
                filter(SumInteger; "Sum Integer") { }
                filter(AverageDecimal; "Average Decimal") { }
                filter(MinDecimal; "Min Decimal") { }
                filter(MaxDecimal; "Max Decimal") { }
                filter(MinDate; "Min Date") { }
                filter(MaxInteger; "Max Integer") { }
                filter(LookupOne; "Lookup One") { }
                filter(LookupKey; "Lookup Key") { }
                filter(LookupCaptioned; "Lookup Captioned") { }
                filter(LookupClass; "Lookup Class") { }
                filter(LookupClassOnly; "Lookup Class Only") { }
                filter(LookupClassArea; "Lookup Class Area") { }
                filter(LookupClassEvent; "Lookup Class Event") { }
                filter(LookupClassCode; "Lookup Class Code") { }
                filter(LookupCode; "Lookup Code") { }
                filter(LookupText; "Lookup Text") { }
                filter(LookupInteger; "Lookup Integer") { }
                filter(LookupBigInteger; "Lookup BigInteger") { }
                filter(LookupDecimal; "Lookup Decimal") { }
                filter(LookupBoolean; "Lookup Boolean") { }
                filter(LookupDate; "Lookup Date") { }
                filter(LookupTime; "Lookup Time") { }
                filter(LookupDateTime; "Lookup DateTime") { }
                filter(LookupDuration; "Lookup Duration") { }
                filter(LookupGuid; "Lookup Guid") { }
                filter(LookupOption; "Lookup Option") { }
                filter(LookupEnum; "Lookup Enum") { }
                filter(CaptCount; "Capt Count") { }
                filter(CaptExist; "Capt Exist") { }
                filter(CaptSum; "Capt Sum") { }
                filter(CaptLookup; "Capt Lookup") { }
                filter(AllCount; "All Count") { }
                filter(AllExist; "All Exist") { }
                filter(AllSum; "All Sum") { }
                filter(TwoCount; "Two Count") { }
                filter(TwoExist; "Two Exist") { }
                filter(DateSum; "Date Sum") { }
                filter(ExtLookup; "Ext Lookup") { }
                filter(ExtCount; "Ext Count") { }
                filter(ExtText; "Ext Text") { }
            }
        }
    }
}

query 65329 "LT QFN Child Outer Column"
{
    QueryType = Normal;

    elements
    {
        dataitem(Line; "LT QFN Line")
        {
            column(LineNo; "Line No.") { }
            dataitem(Host; "LT QFN Host")
            {
                DataItemLink = "No." = Line."Host No.";
                SqlJoinType = LeftOuterJoin;
                column(HostNo; "No.") { }
                column(CountA; "Count A") { }
                column(ExistA; "Exist A") { }
                column(CountB; "Count B") { }
                column(ExistB; "Exist B") { }
                column(CountC; "Count C") { }
                column(ExistC; "Exist C") { }
                column(CountD; "Count D") { }
                column(ExistD; "Exist D") { }
                column(CountE; "Count E") { }
                column(ExistE; "Exist E") { }
                column(NotExistA; "Not Exist A") { }
                column(CountHost; "Count Host") { }
                column(CountLine; "Count Line") { }
                column(SumDecimal; "Sum Decimal") { }
                column(MinusSum; "Minus Sum") { }
                column(SumInteger; "Sum Integer") { }
                column(AverageDecimal; "Average Decimal") { }
                column(MinDecimal; "Min Decimal") { }
                column(MaxDecimal; "Max Decimal") { }
                column(MinDate; "Min Date") { }
                column(MaxInteger; "Max Integer") { }
                column(LookupOne; "Lookup One") { }
                column(LookupKey; "Lookup Key") { }
                column(LookupCaptioned; "Lookup Captioned") { }
                column(LookupClass; "Lookup Class") { }
                column(LookupClassOnly; "Lookup Class Only") { }
                column(LookupClassArea; "Lookup Class Area") { }
                column(LookupClassEvent; "Lookup Class Event") { }
                column(LookupClassCode; "Lookup Class Code") { }
                column(LookupCode; "Lookup Code") { }
                column(LookupText; "Lookup Text") { }
                column(LookupInteger; "Lookup Integer") { }
                column(LookupBigInteger; "Lookup BigInteger") { }
                column(LookupDecimal; "Lookup Decimal") { }
                column(LookupBoolean; "Lookup Boolean") { }
                column(LookupDate; "Lookup Date") { }
                column(LookupTime; "Lookup Time") { }
                column(LookupDateTime; "Lookup DateTime") { }
                column(LookupDuration; "Lookup Duration") { }
                column(LookupGuid; "Lookup Guid") { }
                column(LookupOption; "Lookup Option") { }
                column(LookupEnum; "Lookup Enum") { }
                column(CaptCount; "Capt Count") { }
                column(CaptExist; "Capt Exist") { }
                column(CaptSum; "Capt Sum") { }
                column(CaptLookup; "Capt Lookup") { }
                column(AllCount; "All Count") { }
                column(AllExist; "All Exist") { }
                column(AllSum; "All Sum") { }
                column(TwoCount; "Two Count") { }
                column(TwoExist; "Two Exist") { }
                column(DateSum; "Date Sum") { }
                column(ExtLookup; "Ext Lookup") { }
                column(ExtCount; "Ext Count") { }
                column(ExtText; "Ext Text") { }
            }
        }
    }
}

query 65330 "LT QFN Child Outer Filter"
{
    QueryType = Normal;

    elements
    {
        dataitem(Line; "LT QFN Line")
        {
            column(LineNo; "Line No.") { }
            dataitem(Host; "LT QFN Host")
            {
                DataItemLink = "No." = Line."Host No.";
                SqlJoinType = LeftOuterJoin;
                column(HostNo; "No.") { }
                filter(CountA; "Count A") { }
                filter(CountB; "Count B") { }
                filter(CountC; "Count C") { }
                filter(CountD; "Count D") { }
                filter(CountE; "Count E") { }
                filter(ExistA; "Exist A") { }
                filter(ExistD; "Exist D") { }
                filter(LookupText; "Lookup Text") { }
                filter(LookupCaptioned; "Lookup Captioned") { }
                filter(CaptCount; "Capt Count") { }
                filter(CaptExist; "Capt Exist") { }
                filter(CaptLookup; "Capt Lookup") { }
                filter(CountLine; "Count Line") { }
                filter(ExtText; "Ext Text") { }
                filter(ExtCount; "Ext Count") { }
            }
        }
    }
}

query 65331 "LT QFN Child Outer Filter 2"
{
    QueryType = Normal;

    elements
    {
        dataitem(Line; "LT QFN Line")
        {
            column(LineNo; "Line No.") { }
            dataitem(Host; "LT QFN Host")
            {
                DataItemLink = "No." = Line."Host No.";
                SqlJoinType = LeftOuterJoin;
                column(HostNo; "No.") { }
                filter(ExistB; "Exist B") { }
                filter(ExistC; "Exist C") { }
                filter(ExistE; "Exist E") { }
                filter(NotExistA; "Not Exist A") { }
                filter(CountHost; "Count Host") { }
                filter(SumDecimal; "Sum Decimal") { }
                filter(MinusSum; "Minus Sum") { }
                filter(SumInteger; "Sum Integer") { }
                filter(AverageDecimal; "Average Decimal") { }
                filter(MinDecimal; "Min Decimal") { }
                filter(MaxDecimal; "Max Decimal") { }
                filter(MinDate; "Min Date") { }
                filter(MaxInteger; "Max Integer") { }
                filter(LookupOne; "Lookup One") { }
                filter(LookupKey; "Lookup Key") { }
                filter(LookupClass; "Lookup Class") { }
                filter(LookupClassOnly; "Lookup Class Only") { }
                filter(LookupClassArea; "Lookup Class Area") { }
                filter(LookupClassEvent; "Lookup Class Event") { }
                filter(LookupClassCode; "Lookup Class Code") { }
                filter(LookupCode; "Lookup Code") { }
                filter(LookupInteger; "Lookup Integer") { }
                filter(LookupBigInteger; "Lookup BigInteger") { }
                filter(LookupDecimal; "Lookup Decimal") { }
                filter(LookupBoolean; "Lookup Boolean") { }
                filter(LookupDate; "Lookup Date") { }
                filter(LookupTime; "Lookup Time") { }
                filter(LookupDateTime; "Lookup DateTime") { }
                filter(LookupDuration; "Lookup Duration") { }
                filter(LookupGuid; "Lookup Guid") { }
                filter(LookupOption; "Lookup Option") { }
                filter(LookupEnum; "Lookup Enum") { }
                filter(CaptSum; "Capt Sum") { }
                filter(AllCount; "All Count") { }
                filter(AllExist; "All Exist") { }
                filter(AllSum; "All Sum") { }
                filter(TwoCount; "Two Count") { }
                filter(TwoExist; "Two Exist") { }
                filter(DateSum; "Date Sum") { }
                filter(ExtLookup; "Ext Lookup") { }
            }
        }
    }
}

query 65332 "LT QFN Child Default Column"
{
    QueryType = Normal;

    elements
    {
        dataitem(Line; "LT QFN Line")
        {
            column(LineNo; "Line No.") { }
            dataitem(Host; "LT QFN Host")
            {
                DataItemLink = "No." = Line."Host No.";
                column(HostNo; "No.") { }
                column(CountA; "Count A") { }
                column(CountB; "Count B") { }
                column(ExistA; "Exist A") { }
                column(LookupText; "Lookup Text") { }
                column(LookupCaptioned; "Lookup Captioned") { }
                column(SumDecimal; "Sum Decimal") { }
                column(MinDecimal; "Min Decimal") { }
                column(CaptCount; "Capt Count") { }
                column(CaptLookup; "Capt Lookup") { }
            }
        }
    }
}

query 65333 "LT QFN Child Right Column"
{
    QueryType = Normal;

    elements
    {
        dataitem(Line; "LT QFN Line")
        {
            column(LineNo; "Line No.") { }
            dataitem(Host; "LT QFN Host")
            {
                DataItemLink = "No." = Line."Host No.";
                SqlJoinType = RightOuterJoin;
                column(HostNo; "No.") { }
                column(CountA; "Count A") { }
                column(CountB; "Count B") { }
                column(ExistA; "Exist A") { }
                column(LookupText; "Lookup Text") { }
                column(LookupCaptioned; "Lookup Captioned") { }
                column(SumDecimal; "Sum Decimal") { }
                column(MinDecimal; "Min Decimal") { }
                column(CaptCount; "Capt Count") { }
                column(CaptLookup; "Capt Lookup") { }
            }
        }
    }
}

query 65334 "LT QFN Child Full Column"
{
    QueryType = Normal;

    elements
    {
        dataitem(Line; "LT QFN Line")
        {
            column(LineNo; "Line No.") { }
            dataitem(Host; "LT QFN Host")
            {
                DataItemLink = "No." = Line."Host No.";
                SqlJoinType = FullOuterJoin;
                column(HostNo; "No.") { }
                column(CountA; "Count A") { }
                column(CountB; "Count B") { }
                column(ExistA; "Exist A") { }
                column(LookupText; "Lookup Text") { }
                column(LookupCaptioned; "Lookup Captioned") { }
                column(SumDecimal; "Sum Decimal") { }
                column(MinDecimal; "Min Decimal") { }
                column(CaptCount; "Capt Count") { }
                column(CaptLookup; "Capt Lookup") { }
            }
        }
    }
}

query 65335 "LT QFN Third Outer Column"
{
    QueryType = Normal;
    OrderBy = ascending(TopNo), ascending(LineNo);

    elements
    {
        dataitem(Top; "LT QFN Top")
        {
            column(TopNo; "Top No.") { }
            dataitem(Line; "LT QFN Line")
            {
                DataItemLink = "Top No." = Top."Top No.";
                SqlJoinType = LeftOuterJoin;
                column(LineNo; "Line No.") { }
                dataitem(Host; "LT QFN Host")
                {
                    DataItemLink = "No." = Line."Host No.";
                    SqlJoinType = LeftOuterJoin;
                    column(HostNo; "No.") { }
                    column(CountA; "Count A") { }
                    column(CountB; "Count B") { }
                    column(CountC; "Count C") { }
                    column(CountD; "Count D") { }
                    column(CountE; "Count E") { }
                    column(ExistA; "Exist A") { }
                    column(ExistD; "Exist D") { }
                    column(LookupText; "Lookup Text") { }
                    column(LookupCaptioned; "Lookup Captioned") { }
                    column(CaptCount; "Capt Count") { }
                    column(CaptExist; "Capt Exist") { }
                    column(CaptLookup; "Capt Lookup") { }
                    column(CountLine; "Count Line") { }
                    column(ExtText; "Ext Text") { }
                    column(ExtCount; "Ext Count") { }
                }
            }
        }
    }
}

query 65336 "LT QFN Third Outer Filter"
{
    QueryType = Normal;
    OrderBy = ascending(TopNo), ascending(LineNo);

    elements
    {
        dataitem(Top; "LT QFN Top")
        {
            column(TopNo; "Top No.") { }
            dataitem(Line; "LT QFN Line")
            {
                DataItemLink = "Top No." = Top."Top No.";
                SqlJoinType = LeftOuterJoin;
                column(LineNo; "Line No.") { }
                dataitem(Host; "LT QFN Host")
                {
                    DataItemLink = "No." = Line."Host No.";
                    SqlJoinType = LeftOuterJoin;
                    column(HostNo; "No.") { }
                    filter(CountA; "Count A") { }
                    filter(CountB; "Count B") { }
                    filter(CountC; "Count C") { }
                    filter(CountD; "Count D") { }
                    filter(CountE; "Count E") { }
                    filter(ExistA; "Exist A") { }
                    filter(ExistD; "Exist D") { }
                    filter(LookupText; "Lookup Text") { }
                    filter(LookupCaptioned; "Lookup Captioned") { }
                    filter(CaptCount; "Capt Count") { }
                    filter(CaptExist; "Capt Exist") { }
                    filter(CaptLookup; "Capt Lookup") { }
                    filter(CountLine; "Count Line") { }
                    filter(ExtText; "Ext Text") { }
                    filter(ExtCount; "Ext Count") { }
                }
            }
        }
    }
}

query 65337 "LT QFN Third Outer Column 2"
{
    QueryType = Normal;
    OrderBy = ascending(TopNo), ascending(LineNo);

    elements
    {
        dataitem(Top; "LT QFN Top")
        {
            column(TopNo; "Top No.") { }
            dataitem(Line; "LT QFN Line")
            {
                DataItemLink = "Top No." = Top."Top No.";
                SqlJoinType = LeftOuterJoin;
                column(LineNo; "Line No.") { }
                dataitem(Host; "LT QFN Host")
                {
                    DataItemLink = "No." = Line."Host No.";
                    SqlJoinType = LeftOuterJoin;
                    column(HostNo; "No.") { }
                    column(ExistB; "Exist B") { }
                    column(ExistC; "Exist C") { }
                    column(ExistE; "Exist E") { }
                    column(NotExistA; "Not Exist A") { }
                    column(CountHost; "Count Host") { }
                    column(SumDecimal; "Sum Decimal") { }
                    column(MinusSum; "Minus Sum") { }
                    column(SumInteger; "Sum Integer") { }
                    column(AverageDecimal; "Average Decimal") { }
                    column(MinDecimal; "Min Decimal") { }
                    column(MaxDecimal; "Max Decimal") { }
                    column(MinDate; "Min Date") { }
                    column(MaxInteger; "Max Integer") { }
                    column(LookupOne; "Lookup One") { }
                    column(LookupKey; "Lookup Key") { }
                    column(LookupClass; "Lookup Class") { }
                    column(LookupClassOnly; "Lookup Class Only") { }
                    column(LookupClassArea; "Lookup Class Area") { }
                    column(LookupClassEvent; "Lookup Class Event") { }
                    column(LookupClassCode; "Lookup Class Code") { }
                    column(LookupCode; "Lookup Code") { }
                    column(LookupInteger; "Lookup Integer") { }
                    column(LookupBigInteger; "Lookup BigInteger") { }
                    column(LookupDecimal; "Lookup Decimal") { }
                    column(LookupBoolean; "Lookup Boolean") { }
                    column(LookupDate; "Lookup Date") { }
                    column(LookupTime; "Lookup Time") { }
                    column(LookupDateTime; "Lookup DateTime") { }
                    column(LookupDuration; "Lookup Duration") { }
                    column(LookupGuid; "Lookup Guid") { }
                    column(LookupOption; "Lookup Option") { }
                    column(LookupEnum; "Lookup Enum") { }
                    column(CaptSum; "Capt Sum") { }
                    column(AllCount; "All Count") { }
                    column(AllExist; "All Exist") { }
                    column(AllSum; "All Sum") { }
                    column(TwoCount; "Two Count") { }
                    column(TwoExist; "Two Exist") { }
                    column(DateSum; "Date Sum") { }
                    column(ExtLookup; "Ext Lookup") { }
                }
            }
        }
    }
}

query 65338 "LT QFN Third Inner Column"
{
    QueryType = Normal;

    elements
    {
        dataitem(Top; "LT QFN Top")
        {
            column(TopNo; "Top No.") { }
            dataitem(Line; "LT QFN Line")
            {
                DataItemLink = "Top No." = Top."Top No.";
                SqlJoinType = InnerJoin;
                column(LineNo; "Line No.") { }
                dataitem(Host; "LT QFN Host")
                {
                    DataItemLink = "No." = Line."Host No.";
                    SqlJoinType = InnerJoin;
                    column(HostNo; "No.") { }
                    column(CountA; "Count A") { }
                    column(ExistA; "Exist A") { }
                    column(CountB; "Count B") { }
                    column(ExistB; "Exist B") { }
                    column(CountC; "Count C") { }
                    column(ExistC; "Exist C") { }
                    column(CountD; "Count D") { }
                    column(ExistD; "Exist D") { }
                    column(CountE; "Count E") { }
                    column(ExistE; "Exist E") { }
                    column(NotExistA; "Not Exist A") { }
                    column(CountHost; "Count Host") { }
                    column(CountLine; "Count Line") { }
                    column(SumDecimal; "Sum Decimal") { }
                    column(MinusSum; "Minus Sum") { }
                    column(SumInteger; "Sum Integer") { }
                    column(AverageDecimal; "Average Decimal") { }
                    column(MinDecimal; "Min Decimal") { }
                    column(MaxDecimal; "Max Decimal") { }
                    column(MinDate; "Min Date") { }
                    column(MaxInteger; "Max Integer") { }
                    column(LookupOne; "Lookup One") { }
                    column(LookupKey; "Lookup Key") { }
                    column(LookupCaptioned; "Lookup Captioned") { }
                    column(LookupClass; "Lookup Class") { }
                    column(LookupClassOnly; "Lookup Class Only") { }
                    column(LookupClassArea; "Lookup Class Area") { }
                    column(LookupClassEvent; "Lookup Class Event") { }
                    column(LookupClassCode; "Lookup Class Code") { }
                    column(LookupCode; "Lookup Code") { }
                    column(LookupText; "Lookup Text") { }
                    column(LookupInteger; "Lookup Integer") { }
                    column(LookupBigInteger; "Lookup BigInteger") { }
                    column(LookupDecimal; "Lookup Decimal") { }
                    column(LookupBoolean; "Lookup Boolean") { }
                    column(LookupDate; "Lookup Date") { }
                    column(LookupTime; "Lookup Time") { }
                    column(LookupDateTime; "Lookup DateTime") { }
                    column(LookupDuration; "Lookup Duration") { }
                    column(LookupGuid; "Lookup Guid") { }
                    column(LookupOption; "Lookup Option") { }
                    column(LookupEnum; "Lookup Enum") { }
                    column(CaptCount; "Capt Count") { }
                    column(CaptExist; "Capt Exist") { }
                    column(CaptSum; "Capt Sum") { }
                    column(CaptLookup; "Capt Lookup") { }
                    column(AllCount; "All Count") { }
                    column(AllExist; "All Exist") { }
                    column(AllSum; "All Sum") { }
                    column(TwoCount; "Two Count") { }
                    column(TwoExist; "Two Exist") { }
                    column(DateSum; "Date Sum") { }
                    column(ExtLookup; "Ext Lookup") { }
                    column(ExtCount; "Ext Count") { }
                    column(ExtText; "Ext Text") { }
                }
            }
        }
    }
}

query 65339 "LT QFN Third Inner Filter"
{
    QueryType = Normal;

    elements
    {
        dataitem(Top; "LT QFN Top")
        {
            column(TopNo; "Top No.") { }
            dataitem(Line; "LT QFN Line")
            {
                DataItemLink = "Top No." = Top."Top No.";
                SqlJoinType = InnerJoin;
                column(LineNo; "Line No.") { }
                dataitem(Host; "LT QFN Host")
                {
                    DataItemLink = "No." = Line."Host No.";
                    SqlJoinType = InnerJoin;
                    column(HostNo; "No.") { }
                    filter(CountA; "Count A") { }
                    filter(ExistA; "Exist A") { }
                    filter(CountB; "Count B") { }
                    filter(ExistB; "Exist B") { }
                    filter(CountC; "Count C") { }
                    filter(ExistC; "Exist C") { }
                    filter(CountD; "Count D") { }
                    filter(ExistD; "Exist D") { }
                    filter(CountE; "Count E") { }
                    filter(ExistE; "Exist E") { }
                    filter(NotExistA; "Not Exist A") { }
                    filter(CountHost; "Count Host") { }
                    filter(CountLine; "Count Line") { }
                    filter(SumDecimal; "Sum Decimal") { }
                    filter(MinusSum; "Minus Sum") { }
                    filter(SumInteger; "Sum Integer") { }
                    filter(AverageDecimal; "Average Decimal") { }
                    filter(MinDecimal; "Min Decimal") { }
                    filter(MaxDecimal; "Max Decimal") { }
                    filter(MinDate; "Min Date") { }
                    filter(MaxInteger; "Max Integer") { }
                    filter(LookupOne; "Lookup One") { }
                    filter(LookupKey; "Lookup Key") { }
                    filter(LookupCaptioned; "Lookup Captioned") { }
                    filter(LookupClass; "Lookup Class") { }
                    filter(LookupClassOnly; "Lookup Class Only") { }
                    filter(LookupClassArea; "Lookup Class Area") { }
                    filter(LookupClassEvent; "Lookup Class Event") { }
                    filter(LookupClassCode; "Lookup Class Code") { }
                    filter(LookupCode; "Lookup Code") { }
                    filter(LookupText; "Lookup Text") { }
                    filter(LookupInteger; "Lookup Integer") { }
                    filter(LookupBigInteger; "Lookup BigInteger") { }
                    filter(LookupDecimal; "Lookup Decimal") { }
                    filter(LookupBoolean; "Lookup Boolean") { }
                    filter(LookupDate; "Lookup Date") { }
                    filter(LookupTime; "Lookup Time") { }
                    filter(LookupDateTime; "Lookup DateTime") { }
                    filter(LookupDuration; "Lookup Duration") { }
                    filter(LookupGuid; "Lookup Guid") { }
                    filter(LookupOption; "Lookup Option") { }
                    filter(LookupEnum; "Lookup Enum") { }
                    filter(CaptCount; "Capt Count") { }
                    filter(CaptExist; "Capt Exist") { }
                    filter(CaptSum; "Capt Sum") { }
                    filter(CaptLookup; "Capt Lookup") { }
                    filter(AllCount; "All Count") { }
                    filter(AllExist; "All Exist") { }
                    filter(AllSum; "All Sum") { }
                    filter(TwoCount; "Two Count") { }
                    filter(TwoExist; "Two Exist") { }
                    filter(DateSum; "Date Sum") { }
                    filter(ExtLookup; "Ext Lookup") { }
                    filter(ExtCount; "Ext Count") { }
                    filter(ExtText; "Ext Text") { }
                }
            }
        }
    }
}

query 65340 "LT QFN Third Right Column"
{
    QueryType = Normal;

    elements
    {
        dataitem(Top; "LT QFN Top")
        {
            column(TopNo; "Top No.") { }
            dataitem(Line; "LT QFN Line")
            {
                DataItemLink = "Top No." = Top."Top No.";
                SqlJoinType = RightOuterJoin;
                column(LineNo; "Line No.") { }
                dataitem(Host; "LT QFN Host")
                {
                    DataItemLink = "No." = Line."Host No.";
                    SqlJoinType = RightOuterJoin;
                    column(HostNo; "No.") { }
                    column(CountA; "Count A") { }
                    column(CountB; "Count B") { }
                    column(ExistA; "Exist A") { }
                    column(LookupText; "Lookup Text") { }
                    column(LookupCaptioned; "Lookup Captioned") { }
                    column(SumDecimal; "Sum Decimal") { }
                    column(MinDecimal; "Min Decimal") { }
                    column(CaptCount; "Capt Count") { }
                    column(CaptLookup; "Capt Lookup") { }
                }
            }
        }
    }
}

query 65341 "LT QFN Fourth Inner Column"
{
    QueryType = Normal;

    elements
    {
        dataitem(Top; "LT QFN Top")
        {
            column(TopNo; "Top No.") { }
            dataitem(Line; "LT QFN Line")
            {
                DataItemLink = "Top No." = Top."Top No.";
                SqlJoinType = InnerJoin;
                column(LineNo; "Line No.") { }
                dataitem(Line2; "LT QFN Line")
                {
                    DataItemLink = "Line No." = Line."Line No.";
                    SqlJoinType = InnerJoin;
                    column(Line2No; "Line No.") { }
                    dataitem(Host; "LT QFN Host")
                    {
                        DataItemLink = "No." = Line2."Host No.";
                        SqlJoinType = InnerJoin;
                        column(HostNo; "No.") { }
                        column(CountA; "Count A") { }
                        column(CountB; "Count B") { }
                        column(ExistA; "Exist A") { }
                        column(LookupText; "Lookup Text") { }
                        column(LookupCaptioned; "Lookup Captioned") { }
                        column(SumDecimal; "Sum Decimal") { }
                        column(MinDecimal; "Min Decimal") { }
                        column(CaptCount; "Capt Count") { }
                        column(CaptLookup; "Capt Lookup") { }
                    }
                }
            }
        }
    }
}

query 65342 "LT QFN Fourth Outer Column"
{
    QueryType = Normal;

    elements
    {
        dataitem(Top; "LT QFN Top")
        {
            column(TopNo; "Top No.") { }
            dataitem(Line; "LT QFN Line")
            {
                DataItemLink = "Top No." = Top."Top No.";
                SqlJoinType = LeftOuterJoin;
                column(LineNo; "Line No.") { }
                dataitem(Line2; "LT QFN Line")
                {
                    DataItemLink = "Line No." = Line."Line No.";
                    SqlJoinType = LeftOuterJoin;
                    column(Line2No; "Line No.") { }
                    dataitem(Host; "LT QFN Host")
                    {
                        DataItemLink = "No." = Line2."Host No.";
                        SqlJoinType = LeftOuterJoin;
                        column(HostNo; "No.") { }
                        column(CountA; "Count A") { }
                        column(CountB; "Count B") { }
                        column(ExistA; "Exist A") { }
                        column(LookupText; "Lookup Text") { }
                        column(LookupCaptioned; "Lookup Captioned") { }
                        column(SumDecimal; "Sum Decimal") { }
                        column(MinDecimal; "Min Decimal") { }
                        column(CaptCount; "Capt Count") { }
                        column(CaptLookup; "Capt Lookup") { }
                    }
                }
            }
        }
    }
}

query 65343 "LT QFN Host Above"
{
    QueryType = Normal;

    elements
    {
        dataitem(Host; "LT QFN Host")
        {
            column(HostNo; "No.") { }
            column(CountA; "Count A") { }
            column(CountB; "Count B") { }
            column(ExistA; "Exist A") { }
            column(LookupText; "Lookup Text") { }
            column(LookupCaptioned; "Lookup Captioned") { }
            column(SumDecimal; "Sum Decimal") { }
            column(MinDecimal; "Min Decimal") { }
            column(CaptCount; "Capt Count") { }
            column(CaptLookup; "Capt Lookup") { }
            dataitem(Line; "LT QFN Line")
            {
                DataItemLink = "Host No." = Host."No.";
                SqlJoinType = LeftOuterJoin;
                column(LineNo; "Line No.") { }
            }
        }
    }
}

query 65344 "LT QFN Column Caption"
{
    QueryType = Normal;

    elements
    {
        dataitem(Host; "LT QFN Host")
        {
            column(HostNo; "No.") { }
            column(CountA; "Count A") { Caption = 'Column Caption'; }
            column(CountB; "Count B") { Caption = 'Column Caption'; }
            column(ExistA; "Exist A") { Caption = 'Column Caption'; }
            column(LookupText; "Lookup Text") { Caption = 'Column Caption'; }
            column(LookupCaptioned; "Lookup Captioned") { Caption = 'Column Caption'; }
            column(SumDecimal; "Sum Decimal") { Caption = 'Column Caption'; }
            column(MinDecimal; "Min Decimal") { Caption = 'Column Caption'; }
            column(CaptCount; "Capt Count") { Caption = 'Column Caption'; }
            column(CaptLookup; "Capt Lookup") { Caption = 'Column Caption'; }
        }
    }
}

query 65345 "LT QFN Third Column Caption"
{
    QueryType = Normal;
    OrderBy = ascending(TopNo), ascending(LineNo);

    elements
    {
        dataitem(Top; "LT QFN Top")
        {
            column(TopNo; "Top No.") { }
            dataitem(Line; "LT QFN Line")
            {
                DataItemLink = "Top No." = Top."Top No.";
                SqlJoinType = LeftOuterJoin;
                column(LineNo; "Line No.") { }
                dataitem(Host; "LT QFN Host")
                {
                    DataItemLink = "No." = Line."Host No.";
                    SqlJoinType = LeftOuterJoin;
                    column(HostNo; "No.") { }
                    column(CountA; "Count A") { Caption = 'Column Caption'; }
                    column(CountB; "Count B") { Caption = 'Column Caption'; }
                    column(CountC; "Count C") { Caption = 'Column Caption'; }
                    column(CountD; "Count D") { Caption = 'Column Caption'; }
                    column(CountE; "Count E") { Caption = 'Column Caption'; }
                    column(ExistA; "Exist A") { Caption = 'Column Caption'; }
                    column(ExistD; "Exist D") { Caption = 'Column Caption'; }
                    column(LookupText; "Lookup Text") { Caption = 'Column Caption'; }
                    column(LookupCaptioned; "Lookup Captioned") { Caption = 'Column Caption'; }
                    column(CaptCount; "Capt Count") { Caption = 'Column Caption'; }
                    column(CaptExist; "Capt Exist") { Caption = 'Column Caption'; }
                    column(CaptLookup; "Capt Lookup") { Caption = 'Column Caption'; }
                    column(CountLine; "Count Line") { Caption = 'Column Caption'; }
                    column(ExtText; "Ext Text") { Caption = 'Column Caption'; }
                    column(ExtCount; "Ext Count") { Caption = 'Column Caption'; }
                }
            }
        }
    }
}

query 65346 "LT QFN Reverse Sign"
{
    QueryType = Normal;

    elements
    {
        dataitem(Host; "LT QFN Host")
        {
            column(HostNo; "No.") { }
            column(CountA; "Count A") { ReverseSign = true; }
            column(CountB; "Count B") { ReverseSign = true; }
            column(SumDecimal; "Sum Decimal") { ReverseSign = true; }
            column(AverageDecimal; "Average Decimal") { ReverseSign = true; }
            column(MinDecimal; "Min Decimal") { ReverseSign = true; }
            column(MaxDecimal; "Max Decimal") { ReverseSign = true; }
            column(CaptCount; "Capt Count") { ReverseSign = true; }
            column(CaptSum; "Capt Sum") { ReverseSign = true; }
        }
    }
}

query 65347 "LT QFN Method"
{
    QueryType = Normal;

    elements
    {
        dataitem(Host; "LT QFN Host")
        {
            column(CountA; "Count A") { Method = Sum; }
            column(CountB; "Count B") { Method = Max; }
            column(SumDecimal; "Sum Decimal") { Method = Sum; }
            column(AverageDecimal; "Average Decimal") { Method = Average; }
            column(MinDecimal; "Min Decimal") { Method = Min; }
            column(MaxDecimal; "Max Decimal") { Method = Max; }
            column(CaptCount; "Capt Count") { Method = Sum; }
            column(CaptSum; "Capt Sum") { Method = Sum; }
            column(MinDate; "Min Date") { Method = Year; }
        }
    }
}

query 65348 "LT QFN Method Caption"
{
    QueryType = Normal;

    elements
    {
        dataitem(Host; "LT QFN Host")
        {
            column(CountA; "Count A") { Method = Sum; Caption = 'Column Caption'; }
            column(CountB; "Count B") { Method = Max; Caption = 'Column Caption'; }
            column(SumDecimal; "Sum Decimal") { Method = Sum; Caption = 'Column Caption'; }
            column(AverageDecimal; "Average Decimal") { Method = Average; Caption = 'Column Caption'; }
            column(MinDecimal; "Min Decimal") { Method = Min; Caption = 'Column Caption'; }
            column(MaxDecimal; "Max Decimal") { Method = Max; Caption = 'Column Caption'; }
            column(CaptCount; "Capt Count") { Method = Sum; Caption = 'Column Caption'; }
            column(CaptSum; "Capt Sum") { Method = Sum; Caption = 'Column Caption'; }
            column(MinDate; "Min Date") { Method = Year; Caption = 'Column Caption'; }
        }
    }
}

query 65349 "LT QFN Column Filter"
{
    QueryType = Normal;

    elements
    {
        dataitem(Host; "LT QFN Host")
        {
            column(HostNo; "No.") { }
            column(CountA; "Count A") { ColumnFilter = CountA = filter(> 0); }
            column(LookupInteger; "Lookup Integer") { ColumnFilter = LookupInteger = filter(> 0); }
        }
    }
}

query 65350 "LT QFN Table Filter"
{
    QueryType = Normal;

    elements
    {
        dataitem(Host; "LT QFN Host")
        {
            DataItemTableFilter = Num = const(1);
            column(HostNo; "No.") { }
            column(CountA; "Count A") { }
            column(CountB; "Count B") { }
            column(ExistA; "Exist A") { }
            column(LookupText; "Lookup Text") { }
            column(LookupCaptioned; "Lookup Captioned") { }
            column(SumDecimal; "Sum Decimal") { }
            column(MinDecimal; "Min Decimal") { }
            column(CaptCount; "Capt Count") { }
            column(CaptLookup; "Capt Lookup") { }
        }
    }
}

query 65351 "LT QFN Child Cross Column"
{
    QueryType = Normal;

    elements
    {
        dataitem(Line; "LT QFN Line")
        {
            column(LineNo; "Line No.") { }
            dataitem(Host; "LT QFN Host")
            {
                SqlJoinType = CrossJoin;
                column(HostNo; "No.") { }
                column(CountA; "Count A") { }
                column(CountB; "Count B") { }
                column(ExistA; "Exist A") { }
                column(LookupText; "Lookup Text") { }
                column(LookupCaptioned; "Lookup Captioned") { }
                column(SumDecimal; "Sum Decimal") { }
                column(MinDecimal; "Min Decimal") { }
                column(CaptCount; "Capt Count") { }
                column(CaptLookup; "Capt Lookup") { }
            }
        }
    }
}

query 65352 "LT QFN Third Full Column"
{
    QueryType = Normal;

    elements
    {
        dataitem(Top; "LT QFN Top")
        {
            column(TopNo; "Top No.") { }
            dataitem(Line; "LT QFN Line")
            {
                DataItemLink = "Top No." = Top."Top No.";
                SqlJoinType = FullOuterJoin;
                column(LineNo; "Line No.") { }
                dataitem(Host; "LT QFN Host")
                {
                    DataItemLink = "No." = Line."Host No.";
                    SqlJoinType = FullOuterJoin;
                    column(HostNo; "No.") { }
                    column(CountA; "Count A") { }
                    column(CountB; "Count B") { }
                    column(ExistA; "Exist A") { }
                    column(LookupText; "Lookup Text") { }
                    column(LookupCaptioned; "Lookup Captioned") { }
                    column(SumDecimal; "Sum Decimal") { }
                    column(MinDecimal; "Min Decimal") { }
                    column(CaptCount; "Capt Count") { }
                    column(CaptLookup; "Capt Lookup") { }
                }
            }
        }
    }
}

query 65353 "LT QFN Caption Texts"
{
    QueryType = Normal;

    elements
    {
        dataitem(Host; "LT QFN Host")
        {
            column(HostNo; "No.") { }
            column(LookupEmptyCaption; "Lookup Empty Caption") { }
            column(LookupTwoCaptions; "Lookup Two Captions") { }
            column(LookupModified; "Lookup Modified") { }
            column(LookupFlow; "Lookup Flow") { }
        }
    }
}

query 90830 "LT QFN Text Control"
{
    QueryType = Normal;

    elements
    {
        dataitem(Src; "LT QFN Src A")
        {
            column(EmptyCaption; "A Empty Caption") { }
            column(TwoCaptions; "A Two Captions") { }
            column(Modified; "A Modified") { }
            column(SysId; SystemId) { }
            column(SysCreatedAt; SystemCreatedAt) { }
            column(SysCreatedBy; SystemCreatedBy) { }
            column(SysModifiedAt; SystemModifiedAt) { }
            column(SysModifiedBy; SystemModifiedBy) { }
            column(SysRowVersion; SystemRowVersion) { }
        }
    }
}

query 90831 "LT QFN System Fields"
{
    QueryType = Normal;

    elements
    {
        dataitem(Host; "LT QFN Host")
        {
            column(HostNo; "No.") { }
            column(SysSystemId; "Sys System Id") { }
            column(SysCreatedAt; "Sys Created At") { }
            column(SysCreatedBy; "Sys Created By") { }
            column(SysModifiedAt; "Sys Modified At") { }
            column(SysModifiedBy; "Sys Modified By") { }
            column(SysRowVersion; "Sys Row Version") { }
        }
    }
}

query 90832 "LT QFN Microsoft Tables"
{
    QueryType = Normal;

    elements
    {
        dataitem(Host; "LT QFN Host")
        {
            column(HostNo; "No.") { }
            column(CountSalesLine; "Count Sales Line") { }
            column(LookupCustomer; "Lookup Customer") { }
            column(CountUser; "Count User") { }
            column(LookupUser; "Lookup User") { }
        }
    }
}

query 90833 "LT QFN Danish Source"
{
    QueryType = Normal;

    elements
    {
        dataitem(Host; "LT QFN Host")
        {
            column(HostNo; "No.") { }
            column(DanishLookup; "Danish Lookup") { }
            column(DanishCount; "Danish Count") { }
            column(DanishExist; "Danish Exist") { }
        }
    }
}

query 90834 "LT QFN Danish Control"
{
    QueryType = Normal;

    elements
    {
        dataitem(DanishRow; "LT DK Row")
        {
            column(KeyField; K) { }
        }
    }
}

query 90835 "LT QFN Control"
{
    QueryType = Normal;

    elements
    {
        dataitem(Src; "LT QFN Src A")
        {
            column(KeyField; "A Key") { }
            column(Captioned; "A Captioned") { }
            column(ClassField; "A Class") { }
            column(ClassOnly; "A Class Only") { }
            column(ClassArea; "A Class Area") { }
            column(ClassEvent; "A Class Event") { }
            column(ClassCode; "A Class Code") { }
            column(OneCaption; "A One") { Caption = 'Column Caption'; }
            filter(TextCaption; "A Text") { Caption = 'Filter Caption'; }
            column(Amount; "A Amount") { Method = Sum; }
            column(AmountCaption; "A Quantity") { Method = Sum; Caption = 'Sum Caption'; }
            column(Number) { Method = Count; Caption = 'Count Caption'; }
        }
    }
}

table 65326 "LT QFN Cap Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "S Key"; Integer) { }
        field(2; "S Link"; Code[10]) { }
        field(3; "S Amount"; Decimal) { Caption = 'S Amount Cap'; }
        field(10; "S No Comma"; Text[30])
        {
            Caption = 'S No Comma Cap';
            CaptionClass = 'NoComma';
        }
        field(11; "S Class Empty"; Text[30])
        {
            Caption = 'S Class Empty Cap';
            CaptionClass = '';
        }
        field(12; "S Class No Cap"; Text[30])
        {
            CaptionClass = 'NoComma';
        }
        field(13; "S Class Both"; Text[30])
        {
            Caption = 'S Class Both Cap';
            CaptionClass = '3,Base';
        }
        field(14; "S Class Expr Ext"; Text[30])
        {
            Caption = 'S Class Expr Ext Cap';
            CaptionClass = '3,Base';
        }
        field(15; "S Class Expr Base"; Text[30])
        {
            Caption = 'S Class Expr Base Cap';
            CaptionClass = ClassFromCode();
        }
        field(16; "S Class Ext"; Text[30])
        {
            Caption = 'S Class Ext Cap';
        }
        field(17; "S Three"; Text[30])
        {
            CaptionML = ENU = 'S Three ENU', DEU = 'S Three DEU', FRA = 'S Three FRA';
        }
        field(18; "S Eng"; Text[30])
        {
            CaptionML = ENU = 'S Eng ENU';
        }
        field(19; "S Two"; Text[30])
        {
            CaptionML = ENU = 'S Two ENU', DEU = 'S Two DEU';
        }
        field(20; "S All"; Text[30])
        {
            CaptionML = ENU = 'S All ENU', ENG = 'S All ENG', DEU = 'S All DEU', DAN = 'S All DAN', FRA = 'S All FRA', ESP = 'S All ESP', PTB = 'S All PTB', NOR = 'S All NOR', NLD = 'S All NLD', SVE = 'S All SVE', ITA = 'S All ITA', FIN = 'S All FIN';
        }
        field(21; "S Own"; Text[30])
        {
            CaptionML = ENU = 'S Own ENU', ENA = 'S Own ENA', DES = 'S Own DES', FRB = 'S Own FRB', ESN = 'S Own ESN', ESM = 'S Own ESM', PTG = 'S Own PTG', NON = 'S Own NON', NLB = 'S Own NLB';
        }
        field(22; "S No Eng"; Text[30])
        {
            CaptionML = ENG = 'S No Eng ENG', ENA = 'S No Eng ENA';
        }
        field(23; "S Capt ML"; Text[30])
        {
            Caption = 'S Capt ML Base';
        }
        field(24; "S ML Capt"; Text[30])
        {
            CaptionML = ENU = 'S ML Capt ENU', DEU = 'S ML Capt DEU', DAN = 'S ML Capt DAN';
        }
        field(25; "S Dan Class"; Text[30])
        {
            Caption = 'S Dan Class Cap';
            CaptionClass = '3,Txt';
        }
        field(26; "S Dan ML"; Text[30])
        {
            CaptionML = ENU = 'S Dan ML ENU', DAN = 'S Dan ML DAN';
        }
        field(27; "S Dan Eng"; Text[30])
        {
            CaptionML = ENU = 'S Dan Eng ENU';
        }
        field(28; "S Dan None"; Text[30]) { }
        field(29; "S Dan Mod"; Text[30])
        {
            Caption = 'S Dan Mod Base';
        }
        field(30; "S Dan Mod Base"; Text[30])
        {
            Caption = 'S Dan Mod Base Base';
        }
        field(31; "S Dan Free"; Text[30])
        {
            Caption = 'S Dan Free Cap';
            CaptionClass = '3,Txt';
        }
    }
    keys
    {
        key(PK; "S Key") { Clustered = true; }
    }

    procedure ClassFromCode(): Text
    begin
        exit('3,Code');
    end;
}

table 65329 "LT QFN Cap Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; "Src Link"; Code[10]) { }
        field(10; "L No Comma"; Text[30])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFN Cap Src"."S No Comma" where("S Link" = field("Src Link")));
            Editable = false;
        }
        field(11; "L Class Empty"; Text[30])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFN Cap Src"."S Class Empty" where("S Link" = field("Src Link")));
            Editable = false;
        }
        field(12; "L Class No Cap"; Text[30])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFN Cap Src"."S Class No Cap" where("S Link" = field("Src Link")));
            Editable = false;
        }
        field(13; "L Class Both"; Text[30])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFN Cap Src"."S Class Both" where("S Link" = field("Src Link")));
            Editable = false;
        }
        field(14; "L Class Expr Ext"; Text[30])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFN Cap Src"."S Class Expr Ext" where("S Link" = field("Src Link")));
            Editable = false;
        }
        field(15; "L Class Expr Base"; Text[30])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFN Cap Src"."S Class Expr Base" where("S Link" = field("Src Link")));
            Editable = false;
        }
        field(16; "L Class Ext"; Text[30])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFN Cap Src"."S Class Ext" where("S Link" = field("Src Link")));
            Editable = false;
        }
        field(17; "L Three"; Text[30])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFN Cap Src"."S Three" where("S Link" = field("Src Link")));
            Editable = false;
        }
        field(18; "L Eng"; Text[30])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFN Cap Src"."S Eng" where("S Link" = field("Src Link")));
            Editable = false;
        }
        field(19; "L Two"; Text[30])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFN Cap Src"."S Two" where("S Link" = field("Src Link")));
            Editable = false;
        }
        field(20; "L All"; Text[30])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFN Cap Src"."S All" where("S Link" = field("Src Link")));
            Editable = false;
        }
        field(21; "L Own"; Text[30])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFN Cap Src"."S Own" where("S Link" = field("Src Link")));
            Editable = false;
        }
        field(22; "L No Eng"; Text[30])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFN Cap Src"."S No Eng" where("S Link" = field("Src Link")));
            Editable = false;
        }
        field(23; "L Capt ML"; Text[30])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFN Cap Src"."S Capt ML" where("S Link" = field("Src Link")));
            Editable = false;
        }
        field(24; "L ML Capt"; Text[30])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFN Cap Src"."S ML Capt" where("S Link" = field("Src Link")));
            Editable = false;
        }
        field(25; "L Dan Class"; Text[30])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFN Cap Src"."S Dan Class" where("S Link" = field("Src Link")));
            Editable = false;
        }
        field(26; "L Dan ML"; Text[30])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFN Cap Src"."S Dan ML" where("S Link" = field("Src Link")));
            Editable = false;
        }
        field(27; "L Dan Eng"; Text[30])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFN Cap Src"."S Dan Eng" where("S Link" = field("Src Link")));
            Editable = false;
        }
        field(28; "L Dan None"; Text[30])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFN Cap Src"."S Dan None" where("S Link" = field("Src Link")));
            Editable = false;
        }
        field(29; "L Dan Mod"; Text[30])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFN Cap Src"."S Dan Mod" where("S Link" = field("Src Link")));
            Editable = false;
        }
        field(30; "L Dan Mod Base"; Text[30])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFN Cap Src"."S Dan Mod Base" where("S Link" = field("Src Link")));
            Editable = false;
        }
        field(31; "L Dan Free"; Text[30])
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = lookup("LT QFN Cap Src"."S Dan Free" where("S Link" = field("Src Link")));
            Editable = false;
        }
        field(32; "Neg Count"; Integer)
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = -count("LT QFN Cap Src" where("S Link" = field("Src Link")));
            Editable = false;
        }
        field(33; "Neg Average"; Decimal)
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = -average("LT QFN Cap Src"."S Amount" where("S Link" = field("Src Link")));
            Editable = false;
        }
        field(34; "Neg Min"; Decimal)
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = -min("LT QFN Cap Src"."S Amount" where("S Link" = field("Src Link")));
            Editable = false;
        }
        field(35; "Neg Max"; Decimal)
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = -max("LT QFN Cap Src"."S Amount" where("S Link" = field("Src Link")));
            Editable = false;
        }
        field(36; "Neg Lookup"; Decimal)
        {
            FieldClass = FlowField;
            Caption = 'Own Caption';
            CalcFormula = -lookup("LT QFN Cap Src"."S Amount" where("S Link" = field("Src Link")));
            Editable = false;
        }
        field(37; "FF Plain"; Code[20])
        {
            FieldClass = FlowFilter;
        }
        field(38; "FF Caption"; Code[20])
        {
            FieldClass = FlowFilter;
            Caption = 'FF Caption Cap';
        }
        field(39; "FF Class"; Code[20])
        {
            FieldClass = FlowFilter;
            Caption = 'FF Class Cap';
            CaptionClass = '3,Txt';
        }
        field(40; "FF No Comma"; Code[20])
        {
            FieldClass = FlowFilter;
            Caption = 'FF No Comma Cap';
            CaptionClass = 'NoComma';
        }
        field(41; "FF ML"; Code[20])
        {
            FieldClass = FlowFilter;
            CaptionML = ENU = 'FF ML ENU', DEU = 'FF ML DEU', FRA = 'FF ML FRA';
        }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

tableextension 65328 "LT QFN Cap Src Ext" extends "LT QFN Cap Src"
{
    fields
    {
        modify("S Class Both")
        {
            CaptionClass = '3,Ext';
        }
        modify("S Class Expr Ext")
        {
            CaptionClass = ClassFromExtension();
        }
        modify("S Class Expr Base")
        {
            CaptionClass = '3,Ext';
        }
        modify("S Class Ext")
        {
            CaptionClass = 'NoComma';
        }
        modify("S Capt ML")
        {
            CaptionML = DEU = 'S Capt ML Ext DEU';
        }
        modify("S ML Capt")
        {
            Caption = 'S ML Capt Ext';
        }
        modify("S Dan Mod")
        {
            Caption = 'S Dan Mod Ext';
        }
        modify("S Dan Mod Base")
        {
            Caption = 'S Dan Mod Base Ext';
        }
    }

    procedure ClassFromExtension(): Text
    begin
        exit('3,Code');
    end;
}

query 65354 "LT QFN Cap Flow"
{
    QueryType = Normal;

    elements
    {
        dataitem(Host; "LT QFN Cap Host")
        {
            column(HostNo; "No.") { }
            column(NoComma; "L No Comma") { }
            column(ClassEmpty; "L Class Empty") { }
            column(ClassNoCap; "L Class No Cap") { }
            column(ClassBoth; "L Class Both") { }
            column(ClassExprExt; "L Class Expr Ext") { }
            column(ClassExprBase; "L Class Expr Base") { }
            column(ClassExt; "L Class Ext") { }
            column(Three; "L Three") { }
            column(Eng; "L Eng") { }
            column(Two; "L Two") { }
            column(All; "L All") { }
            column(Own; "L Own") { }
            column(NoEng; "L No Eng") { }
            column(CaptML; "L Capt ML") { }
            column(MLCapt; "L ML Capt") { }
            column(DanClass; "L Dan Class") { }
            column(DanML; "L Dan ML") { }
            column(DanEng; "L Dan Eng") { }
            column(DanNone; "L Dan None") { }
            column(DanMod; "L Dan Mod") { }
            column(DanModBase; "L Dan Mod Base") { }
            column(DanFree; "L Dan Free") { }
        }
    }
}

query 65355 "LT QFN Cap Normal"
{
    QueryType = Normal;

    elements
    {
        dataitem(Src; "LT QFN Cap Src")
        {
            column(KeyField; "S Key") { }
            column(NoComma; "S No Comma") { }
            column(ClassEmpty; "S Class Empty") { }
            column(ClassNoCap; "S Class No Cap") { }
            column(ClassBoth; "S Class Both") { }
            column(ClassExprExt; "S Class Expr Ext") { }
            column(ClassExprBase; "S Class Expr Base") { }
            column(ClassExt; "S Class Ext") { }
            column(Three; "S Three") { }
            column(Eng; "S Eng") { }
            column(Two; "S Two") { }
            column(All; "S All") { }
            column(Own; "S Own") { }
            column(NoEng; "S No Eng") { }
            column(CaptML; "S Capt ML") { }
            column(MLCapt; "S ML Capt") { }
            column(DanClass; "S Dan Class") { }
            column(DanML; "S Dan ML") { }
            column(DanEng; "S Dan Eng") { }
            column(DanNone; "S Dan None") { }
            column(DanMod; "S Dan Mod") { }
            column(DanModBase; "S Dan Mod Base") { }
            column(DanFree; "S Dan Free") { }
        }
    }
}

query 65356 "LT QFN Cap Flow Filter"
{
    QueryType = Normal;

    elements
    {
        dataitem(Host; "LT QFN Cap Host")
        {
            column(HostNo; "No.") { }
            filter(FFPlain; "FF Plain") { }
            filter(FFCaption; "FF Caption") { }
            filter(FFClass; "FF Class") { }
            filter(FFNoComma; "FF No Comma") { }
            filter(FFML; "FF ML") { }
            filter(FFWithCaption; "FF Caption") { Caption = 'Element Caption'; }
        }
    }
}

query 65357 "LT QFN Negated"
{
    QueryType = Normal;

    elements
    {
        dataitem(Host; "LT QFN Cap Host")
        {
            column(HostNo; "No.") { }
            column(NegCount; "Neg Count") { }
            column(NegAverage; "Neg Average") { }
            column(NegMin; "Neg Min") { }
            column(NegMax; "Neg Max") { }
            column(NegLookup; "Neg Lookup") { }
        }
    }
}

report 65358 "LT QFN Language Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Loop; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnAfterGetRecord()
            begin
                Names.Add(ColumnNames());
            end;
        }
    }

    trigger OnPreReport()
    begin
        if LanguageId <> 0 then
            CurrReport.Language := LanguageId;
        Names.Add(ColumnNames());
    end;

    procedure SetUp(NewLanguageId: Integer; NewFlow: Boolean; NewNames: List of [Text])
    begin
        Names := NewNames;
        LanguageId := NewLanguageId;
        Flow := NewFlow;
    end;

    local procedure ColumnNames(): Text
    var
        FlowQuery: Query "LT QFN Cap Flow";
        FlowSystem: Query "LT QFN System Fields";
        NormalQuery: Query "LT QFN Cap Normal";
        NormalSystem: Query "LT QFN Text Control";
    begin
        if Flow then begin
            FlowQuery.SetFilter(Two, 'X');
            exit(FlowSystem.ColumnCaption(SysCreatedBy) + ' | ' + FlowQuery.GetFilters() + ' | ' + FlowQuery.ColumnCaption(Three) + ' | ' +
                FlowQuery.ColumnCaption(All) + ' | ' + FlowQuery.ColumnCaption(MLCapt));
        end;
        NormalQuery.SetFilter(Two, 'X');
        exit(NormalSystem.ColumnCaption(SysCreatedBy) + ' | ' + NormalQuery.GetFilters() + ' | ' + NormalQuery.ColumnCaption(Three) + ' | ' +
            NormalQuery.ColumnCaption(All) + ' | ' + NormalQuery.ColumnCaption(MLCapt));
    end;

    var
        Names: List of [Text];
        LanguageId: Integer;
        Flow: Boolean;
}

codeunit 75097 "LT QOJ Outer Flow Below Join"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        QInnerOuterF: Query "LT QOJ Inner Outer Filter";
        QInnerOuterC: Query "LT QOJ Inner Outer Column";
        QOuterOuterF: Query "LT QOJ Outer Outer Filter";
        QOuterOuterC: Query "LT QOJ Outer Outer Column";
        QDefaultF: Query "LT QOJ Default Filter";
        QInnerInnerF: Query "LT QOJ Inner Inner Filter";

    local procedure AddLine(LineNo: Integer; ContactNo: Code[10]; HeaderNo: Code[10])
    var
        Line: Record "LT QOJ Line";
    begin
        Line.Init();
        Line."Line No." := LineNo;
        Line."Contact No." := ContactNo;
        Line."Header No." := HeaderNo;
        Line.Insert();
    end;

    local procedure AddHeader(No: Code[10]; CustomerNo: Code[10])
    var
        Header: Record "LT QOJ Header";
    begin
        Header.Init();
        Header."No." := No;
        Header."Customer No." := CustomerNo;
        Header.Insert();
    end;

    local procedure Seed()
    var
        Contact: Record "LT FB Row";
        Line: Record "LT QOJ Line";
        Header: Record "LT QOJ Header";
        Customer: Record "LT QOJ Customer";
    begin
        Contact.DeleteAll();
        Line.DeleteAll();
        Header.DeleteAll();
        Customer.DeleteAll();
        Contact."No." := 'C1';
        Contact.Insert();
        Contact."No." := 'C2';
        Contact.Insert();
        Contact."No." := 'C3';
        Contact.Insert();
        AddLine(1, 'C1', 'H1');
        AddLine(2, 'C1', 'H2');
        AddLine(3, 'C1', 'H9');
        AddLine(4, 'C2', 'H3');
        AddHeader('H1', 'K1');
        AddHeader('H2', 'K2');
        AddHeader('H3', 'K9');
        AddHeader('H4', 'K1');
        Customer."No." := 'K1';
        Customer.Name := 'Alpha';
        Customer.Insert();
        Customer."No." := 'K2';
        Customer.Name := 'Beta';
        Customer.Insert();
    end;

    [TryFunction]
    local procedure TryRows_QInnerOuterF(Step: Integer; var Rows: Text)
    begin
        Clear(QInnerOuterF);
        case Step of
            1:
                ;
            2:
                QInnerOuterF.SetFilter(Hdr_Customer_Name, 'Alpha');
            3:
                QInnerOuterF.SetRange(Hdr_Customer_Name, '');
            4:
                QInnerOuterF.SetFilter(Hdr_Customer_Name, '<>Alpha');
            5:
                QInnerOuterF.SetFilter(Hdr_Customer_Name, '@*a');
            6:
                QInnerOuterF.SetRange(Hdr_Line_Count, 1);
            7:
                QInnerOuterF.SetRange(Hdr_Line_Count, 0);
            8:
                QInnerOuterF.SetFilter(Hdr_Line_Count, '>0');
            9:
                QInnerOuterF.SetRange(Hdr_Has_Customer, true);
            10:
                QInnerOuterF.SetRange(Hdr_Has_Customer, false);
            11:
                begin
                    QInnerOuterF.SetFilter(Hdr_Customer_Name, 'Alpha|Beta');
                    QInnerOuterF.SetRange(ContactNo, 'C1');
                end;
        end;
        Rows := 'filters [' + QInnerOuterF.GetFilters() + '] rows ';
        QInnerOuterF.Open();
        while QInnerOuterF.Read() do
            Rows += QInnerOuterF.ContactNo + '/' + Format(QInnerOuterF.LineNo) + '/' + QInnerOuterF.HdrNo + ' ';
        QInnerOuterF.Close();
    end;

    [TryFunction]
    local procedure TryRows_QInnerOuterC(Step: Integer; var Rows: Text)
    begin
        Clear(QInnerOuterC);
        case Step of
            1:
                ;
            2:
                QInnerOuterC.SetFilter(Hdr_Customer_Name, 'Alpha');
            3:
                QInnerOuterC.SetRange(Hdr_Customer_Name, '');
            4:
                QInnerOuterC.SetFilter(Hdr_Customer_Name, '<>Alpha');
            5:
                QInnerOuterC.SetFilter(Hdr_Customer_Name, '@*a');
            6:
                QInnerOuterC.SetRange(Hdr_Line_Count, 1);
            7:
                QInnerOuterC.SetRange(Hdr_Line_Count, 0);
            8:
                QInnerOuterC.SetFilter(Hdr_Line_Count, '>0');
            9:
                QInnerOuterC.SetRange(Hdr_Has_Customer, true);
            10:
                QInnerOuterC.SetRange(Hdr_Has_Customer, false);
            11:
                begin
                    QInnerOuterC.SetFilter(Hdr_Customer_Name, 'Alpha|Beta');
                    QInnerOuterC.SetRange(ContactNo, 'C1');
                end;
        end;
        Rows := 'filters [' + QInnerOuterC.GetFilters() + '] rows ';
        QInnerOuterC.Open();
        while QInnerOuterC.Read() do
            Rows += QInnerOuterC.ContactNo + '/' + Format(QInnerOuterC.LineNo) + '/' + QInnerOuterC.HdrNo + '[' + QInnerOuterC.Hdr_Customer_Name + '|' + Format(QInnerOuterC.Hdr_Line_Count) + '|' + Format(QInnerOuterC.Hdr_Has_Customer) + ']' + ' ';
        QInnerOuterC.Close();
    end;

    [TryFunction]
    local procedure TryRows_QOuterOuterF(Step: Integer; var Rows: Text)
    begin
        Clear(QOuterOuterF);
        case Step of
            1:
                ;
            2:
                QOuterOuterF.SetFilter(Hdr_Customer_Name, 'Alpha');
            3:
                QOuterOuterF.SetRange(Hdr_Customer_Name, '');
            4:
                QOuterOuterF.SetFilter(Hdr_Customer_Name, '<>Alpha');
            5:
                QOuterOuterF.SetFilter(Hdr_Customer_Name, '@*a');
            6:
                QOuterOuterF.SetRange(Hdr_Line_Count, 1);
            7:
                QOuterOuterF.SetRange(Hdr_Line_Count, 0);
            8:
                QOuterOuterF.SetFilter(Hdr_Line_Count, '>0');
            9:
                QOuterOuterF.SetRange(Hdr_Has_Customer, true);
            10:
                QOuterOuterF.SetRange(Hdr_Has_Customer, false);
            11:
                begin
                    QOuterOuterF.SetFilter(Hdr_Customer_Name, 'Alpha|Beta');
                    QOuterOuterF.SetRange(ContactNo, 'C1');
                end;
        end;
        Rows := 'filters [' + QOuterOuterF.GetFilters() + '] rows ';
        QOuterOuterF.Open();
        while QOuterOuterF.Read() do
            Rows += QOuterOuterF.ContactNo + '/' + Format(QOuterOuterF.LineNo) + '/' + QOuterOuterF.HdrNo + ' ';
        QOuterOuterF.Close();
    end;

    [TryFunction]
    local procedure TryRows_QOuterOuterC(Step: Integer; var Rows: Text)
    begin
        Clear(QOuterOuterC);
        case Step of
            1:
                ;
            2:
                QOuterOuterC.SetFilter(Hdr_Customer_Name, 'Alpha');
            3:
                QOuterOuterC.SetRange(Hdr_Customer_Name, '');
            4:
                QOuterOuterC.SetFilter(Hdr_Customer_Name, '<>Alpha');
            5:
                QOuterOuterC.SetFilter(Hdr_Customer_Name, '@*a');
            6:
                QOuterOuterC.SetRange(Hdr_Line_Count, 1);
            7:
                QOuterOuterC.SetRange(Hdr_Line_Count, 0);
            8:
                QOuterOuterC.SetFilter(Hdr_Line_Count, '>0');
            9:
                QOuterOuterC.SetRange(Hdr_Has_Customer, true);
            10:
                QOuterOuterC.SetRange(Hdr_Has_Customer, false);
            11:
                begin
                    QOuterOuterC.SetFilter(Hdr_Customer_Name, 'Alpha|Beta');
                    QOuterOuterC.SetRange(ContactNo, 'C1');
                end;
        end;
        Rows := 'filters [' + QOuterOuterC.GetFilters() + '] rows ';
        QOuterOuterC.Open();
        while QOuterOuterC.Read() do
            Rows += QOuterOuterC.ContactNo + '/' + Format(QOuterOuterC.LineNo) + '/' + QOuterOuterC.HdrNo + '[' + QOuterOuterC.Hdr_Customer_Name + '|' + Format(QOuterOuterC.Hdr_Line_Count) + '|' + Format(QOuterOuterC.Hdr_Has_Customer) + ']' + ' ';
        QOuterOuterC.Close();
    end;

    [TryFunction]
    local procedure TryRows_QDefaultF(Step: Integer; var Rows: Text)
    begin
        Clear(QDefaultF);
        case Step of
            1:
                ;
            2:
                QDefaultF.SetFilter(Hdr_Customer_Name, 'Alpha');
            3:
                QDefaultF.SetRange(Hdr_Customer_Name, '');
            4:
                QDefaultF.SetFilter(Hdr_Customer_Name, '<>Alpha');
            5:
                QDefaultF.SetFilter(Hdr_Customer_Name, '@*a');
            6:
                QDefaultF.SetRange(Hdr_Line_Count, 1);
            7:
                QDefaultF.SetRange(Hdr_Line_Count, 0);
            8:
                QDefaultF.SetFilter(Hdr_Line_Count, '>0');
            9:
                QDefaultF.SetRange(Hdr_Has_Customer, true);
            10:
                QDefaultF.SetRange(Hdr_Has_Customer, false);
            11:
                begin
                    QDefaultF.SetFilter(Hdr_Customer_Name, 'Alpha|Beta');
                    QDefaultF.SetRange(ContactNo, 'C1');
                end;
        end;
        Rows := 'filters [' + QDefaultF.GetFilters() + '] rows ';
        QDefaultF.Open();
        while QDefaultF.Read() do
            Rows += QDefaultF.ContactNo + '/' + Format(QDefaultF.LineNo) + '/' + QDefaultF.HdrNo + ' ';
        QDefaultF.Close();
    end;

    [TryFunction]
    local procedure TryRows_QInnerInnerF(Step: Integer; var Rows: Text)
    begin
        Clear(QInnerInnerF);
        case Step of
            1:
                ;
            2:
                QInnerInnerF.SetFilter(Hdr_Customer_Name, 'Alpha');
            3:
                QInnerInnerF.SetRange(Hdr_Customer_Name, '');
            4:
                QInnerInnerF.SetFilter(Hdr_Customer_Name, '<>Alpha');
            5:
                QInnerInnerF.SetFilter(Hdr_Customer_Name, '@*a');
            6:
                QInnerInnerF.SetRange(Hdr_Line_Count, 1);
            7:
                QInnerInnerF.SetRange(Hdr_Line_Count, 0);
            8:
                QInnerInnerF.SetFilter(Hdr_Line_Count, '>0');
            9:
                QInnerInnerF.SetRange(Hdr_Has_Customer, true);
            10:
                QInnerInnerF.SetRange(Hdr_Has_Customer, false);
            11:
                begin
                    QInnerInnerF.SetFilter(Hdr_Customer_Name, 'Alpha|Beta');
                    QInnerInnerF.SetRange(ContactNo, 'C1');
                end;
        end;
        Rows := 'filters [' + QInnerInnerF.GetFilters() + '] rows ';
        QInnerInnerF.Open();
        while QInnerInnerF.Read() do
            Rows += QInnerInnerF.ContactNo + '/' + Format(QInnerInnerF.LineNo) + '/' + QInnerInnerF.HdrNo + ' ';
        QInnerInnerF.Close();
    end;

    local procedure StepName(Step: Integer): Text
    begin
        case Step of
            1:
                exit('no filter');
            2:
                exit('name Alpha');
            3:
                exit('name blank');
            4:
                exit('name <>Alpha');
            5:
                exit('name @*a');
            6:
                exit('count 1');
            7:
                exit('count 0');
            8:
                exit('count >0');
            9:
                exit('has customer true');
            10:
                exit('has customer false');
            11:
                exit('name Alpha|Beta and contact C1');
        end;
    end;

    local procedure Run(QueryNo: Integer; Step: Integer; var Rows: Text): Boolean
    begin
        case QueryNo of
            1:
                exit(TryRows_QInnerOuterF(Step, Rows));
            2:
                exit(TryRows_QInnerOuterC(Step, Rows));
            3:
                exit(TryRows_QOuterOuterF(Step, Rows));
            4:
                exit(TryRows_QOuterOuterC(Step, Rows));
            5:
                exit(TryRows_QDefaultF(Step, Rows));
            6:
                exit(TryRows_QInnerInnerF(Step, Rows));
        end;
    end;

    local procedure ObserveSteps(var Observer: Codeunit "Probe Observer"; QueryNo: Integer; FromStep: Integer; ToStep: Integer)
    var
        Step: Integer;
        Rows: Text;
    begin
        Seed();
        for Step := FromStep to ToStep do begin
            Rows := '';
            ClearLastError();
            if Run(QueryNo, Step, Rows) then
                Observer.Observe(StepName(Step), Rows)
            else
                Observer.ObserveError(StepName(Step));
        end;
    end;

    [Test]
    procedure InnerThenLeftOuter_FilterElements_NameFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveSteps(Observer, 1, 1, 5);
        Observer.Expect('no filter', 'filters [] rows C1/1/H1 C1/2/H2 C1/3/ C2/4/H3 ');
        Observer.Expect('name Alpha', 'filters [Name: Alpha] rows C1/1/H1 ');
        Observer.Expect('name blank', 'filters [Name: ''''] rows C1/3/ C2/4/H3 ');
        Observer.Expect('name <>Alpha', 'filters [Name: <>Alpha] rows C1/2/H2 C1/3/ C2/4/H3 ');
        Observer.Expect('name @*a', 'filters [Name: @*a] rows C1/1/H1 C1/2/H2 ');
        Observer.Verify();
    end;

    [Test]
    procedure InnerThenLeftOuter_FilterElements_CountAndExistFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveSteps(Observer, 1, 6, 11);
        Observer.Expect('count 1', 'filters [Line No.: 1] rows C1/1/H1 C1/2/H2 C2/4/H3 ');
        Observer.Expect('count 0', 'filters [Line No.: 0] rows C1/3/ ');
        Observer.Expect('count >0', 'filters [Line No.: >0] rows C1/1/H1 C1/2/H2 C2/4/H3 ');
        Observer.Expect('has customer true', 'filters [timestamp: Yes] rows C1/1/H1 C1/2/H2 ');
        Observer.Expect('has customer false', 'filters [timestamp: No] rows C1/3/ C2/4/H3 ');
        Observer.Expect('name Alpha|Beta and contact C1', 'filters [Name: Alpha|Beta, No.: C1] rows C1/1/H1 C1/2/H2 ');
        Observer.Verify();
    end;

    [Test]
    procedure InnerThenLeftOuter_Columns_NameFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveSteps(Observer, 2, 1, 5);
        Observer.Expect('no filter', 'filters [] rows C1/1/H1[Alpha|1|Yes] C1/2/H2[Beta|1|Yes] C1/3/[|0|No] C2/4/H3[|1|No] ');
        Observer.Expect('name Alpha', 'filters [Name: Alpha] rows C1/1/H1[Alpha|1|Yes] ');
        Observer.Expect('name blank', 'filters [Name: ''''] rows C1/3/[|0|No] C2/4/H3[|1|No] ');
        Observer.Expect('name <>Alpha', 'filters [Name: <>Alpha] rows C1/2/H2[Beta|1|Yes] C1/3/[|0|No] C2/4/H3[|1|No] ');
        Observer.Expect('name @*a', 'filters [Name: @*a] rows C1/1/H1[Alpha|1|Yes] C1/2/H2[Beta|1|Yes] ');
        Observer.Verify();
    end;

    [Test]
    procedure InnerThenLeftOuter_Columns_CountAndExistFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveSteps(Observer, 2, 6, 11);
        Observer.Expect('count 1', 'filters [Line No.: 1] rows C1/1/H1[Alpha|1|Yes] C1/2/H2[Beta|1|Yes] C2/4/H3[|1|No] ');
        Observer.Expect('count 0', 'filters [Line No.: 0] rows C1/3/[|0|No] ');
        Observer.Expect('count >0', 'filters [Line No.: >0] rows C1/1/H1[Alpha|1|Yes] C1/2/H2[Beta|1|Yes] C2/4/H3[|1|No] ');
        Observer.Expect('has customer true', 'filters [timestamp: Yes] rows C1/1/H1[Alpha|1|Yes] C1/2/H2[Beta|1|Yes] ');
        Observer.Expect('has customer false', 'filters [timestamp: No] rows C1/3/[|0|No] C2/4/H3[|1|No] ');
        Observer.Expect('name Alpha|Beta and contact C1', 'filters [No.: C1, Name: Alpha|Beta] rows C1/1/H1[Alpha|1|Yes] C1/2/H2[Beta|1|Yes] ');
        Observer.Verify();
    end;

    [Test]
    procedure LeftOuterThenLeftOuter_FilterElements_NameFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveSteps(Observer, 3, 1, 5);
        Observer.Expect('no filter', 'filters [] rows C1/1/H1 C1/2/H2 C1/3/ C2/4/H3 C3/0/ ');
        Observer.Expect('name Alpha', 'filters [Name: Alpha] rows C1/1/H1 ');
        Observer.Expect('name blank', 'filters [Name: ''''] rows C1/3/ C2/4/H3 C3/0/ ');
        Observer.Expect('name <>Alpha', 'filters [Name: <>Alpha] rows C1/2/H2 C1/3/ C2/4/H3 C3/0/ ');
        Observer.Expect('name @*a', 'filters [Name: @*a] rows C1/1/H1 C1/2/H2 ');
        Observer.Verify();
    end;

    [Test]
    procedure LeftOuterThenLeftOuter_FilterElements_CountAndExistFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveSteps(Observer, 3, 6, 11);
        Observer.Expect('count 1', 'filters [Line No.: 1] rows C1/1/H1 C1/2/H2 C2/4/H3 ');
        Observer.Expect('count 0', 'filters [Line No.: 0] rows C1/3/ C3/0/ ');
        Observer.Expect('count >0', 'filters [Line No.: >0] rows C1/1/H1 C1/2/H2 C2/4/H3 ');
        Observer.Expect('has customer true', 'filters [timestamp: Yes] rows C1/1/H1 C1/2/H2 ');
        Observer.Expect('has customer false', 'filters [timestamp: No] rows C1/3/ C2/4/H3 C3/0/ ');
        Observer.Expect('name Alpha|Beta and contact C1', 'filters [Name: Alpha|Beta, No.: C1] rows C1/1/H1 C1/2/H2 ');
        Observer.Verify();
    end;

    [Test]
    procedure LeftOuterThenLeftOuter_Columns_NameFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveSteps(Observer, 4, 1, 5);
        Observer.Expect('no filter', 'filters [] rows C1/1/H1[Alpha|1|Yes] C1/2/H2[Beta|1|Yes] C1/3/[|0|No] C2/4/H3[|1|No] C3/0/[|0|No] ');
        Observer.Expect('name Alpha', 'filters [Name: Alpha] rows C1/1/H1[Alpha|1|Yes] ');
        Observer.Expect('name blank', 'filters [Name: ''''] rows C1/3/[|0|No] C2/4/H3[|1|No] C3/0/[|0|No] ');
        Observer.Expect('name <>Alpha', 'filters [Name: <>Alpha] rows C1/2/H2[Beta|1|Yes] C1/3/[|0|No] C2/4/H3[|1|No] C3/0/[|0|No] ');
        Observer.Expect('name @*a', 'filters [Name: @*a] rows C1/1/H1[Alpha|1|Yes] C1/2/H2[Beta|1|Yes] ');
        Observer.Verify();
    end;

    [Test]
    procedure LeftOuterThenLeftOuter_Columns_CountAndExistFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveSteps(Observer, 4, 6, 11);
        Observer.Expect('count 1', 'filters [Line No.: 1] rows C1/1/H1[Alpha|1|Yes] C1/2/H2[Beta|1|Yes] C2/4/H3[|1|No] ');
        Observer.Expect('count 0', 'filters [Line No.: 0] rows C1/3/[|0|No] C3/0/[|0|No] ');
        Observer.Expect('count >0', 'filters [Line No.: >0] rows C1/1/H1[Alpha|1|Yes] C1/2/H2[Beta|1|Yes] C2/4/H3[|1|No] ');
        Observer.Expect('has customer true', 'filters [timestamp: Yes] rows C1/1/H1[Alpha|1|Yes] C1/2/H2[Beta|1|Yes] ');
        Observer.Expect('has customer false', 'filters [timestamp: No] rows C1/3/[|0|No] C2/4/H3[|1|No] C3/0/[|0|No] ');
        Observer.Expect('name Alpha|Beta and contact C1', 'filters [No.: C1, Name: Alpha|Beta] rows C1/1/H1[Alpha|1|Yes] C1/2/H2[Beta|1|Yes] ');
        Observer.Verify();
    end;

    [Test]
    procedure DefaultJoins_FilterElements_NameFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveSteps(Observer, 5, 1, 5);
        Observer.Expect('no filter', 'filters [] rows C1/1/H1 C1/2/H2 C1/3/ C2/4/H3 C3/0/ ');
        Observer.Expect('name Alpha', 'filters [Name: Alpha] rows C1/1/H1 ');
        Observer.Expect('name blank', 'filters [Name: ''''] rows C1/3/ C2/4/H3 C3/0/ ');
        Observer.Expect('name <>Alpha', 'filters [Name: <>Alpha] rows C1/2/H2 C1/3/ C2/4/H3 C3/0/ ');
        Observer.Expect('name @*a', 'filters [Name: @*a] rows C1/1/H1 C1/2/H2 ');
        Observer.Verify();
    end;

    [Test]
    procedure DefaultJoins_FilterElements_CountAndExistFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveSteps(Observer, 5, 6, 11);
        Observer.Expect('count 1', 'filters [Line No.: 1] rows C1/1/H1 C1/2/H2 C2/4/H3 ');
        Observer.Expect('count 0', 'filters [Line No.: 0] rows C1/3/ C3/0/ ');
        Observer.Expect('count >0', 'filters [Line No.: >0] rows C1/1/H1 C1/2/H2 C2/4/H3 ');
        Observer.Expect('has customer true', 'filters [timestamp: Yes] rows C1/1/H1 C1/2/H2 ');
        Observer.Expect('has customer false', 'filters [timestamp: No] rows C1/3/ C2/4/H3 C3/0/ ');
        Observer.Expect('name Alpha|Beta and contact C1', 'filters [Name: Alpha|Beta, No.: C1] rows C1/1/H1 C1/2/H2 ');
        Observer.Verify();
    end;

    [Test]
    procedure InnerThenInner_FilterElements_Control_NameFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveSteps(Observer, 6, 1, 5);
        Observer.Expect('no filter', 'filters [] rows C1/1/H1 C1/2/H2 C2/4/H3 ');
        Observer.Expect('name Alpha', 'filters [Name: Alpha] rows C1/1/H1 ');
        Observer.Expect('name blank', 'filters [Name: ''''] rows C2/4/H3 ');
        Observer.Expect('name <>Alpha', 'filters [Name: <>Alpha] rows C1/2/H2 C2/4/H3 ');
        Observer.Expect('name @*a', 'filters [Name: @*a] rows C1/1/H1 C1/2/H2 ');
        Observer.Verify();
    end;

    [Test]
    procedure InnerThenInner_FilterElements_Control_CountAndExistFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveSteps(Observer, 6, 6, 11);
        Observer.Expect('count 1', 'filters [Line No.: 1] rows C1/1/H1 C1/2/H2 C2/4/H3 ');
        Observer.Expect('count 0', 'filters [Line No.: 0] rows ');
        Observer.Expect('count >0', 'filters [Line No.: >0] rows C1/1/H1 C1/2/H2 C2/4/H3 ');
        Observer.Expect('has customer true', 'filters [timestamp: Yes] rows C1/1/H1 C1/2/H2 ');
        Observer.Expect('has customer false', 'filters [timestamp: No] rows C2/4/H3 ');
        Observer.Expect('name Alpha|Beta and contact C1', 'filters [Name: Alpha|Beta, No.: C1] rows C1/1/H1 C1/2/H2 ');
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        SrcA: Record "LT QFN Src A";
        SrcB: Record "LT QFN Src B";
        SrcC: Record "LT QFN Src C";
        SrcD: Record "LT QFN Src D";
        SrcE: Record "LT QFN Src E";
        Host: Record "LT QFN Host";
        HostLine: Record "LT QFN Line";
        TopRow: Record "LT QFN Top";
        CapSrc: Record "LT QFN Cap Src";
        CapHost: Record "LT QFN Cap Host";
    begin
        SrcA.DeleteAll();
        SrcB.DeleteAll();
        SrcC.DeleteAll();
        SrcD.DeleteAll();
        SrcE.DeleteAll();
        Host.DeleteAll();
        HostLine.DeleteAll();
        TopRow.DeleteAll();
        CapSrc.DeleteAll();
        CapHost.DeleteAll();
    end;

    // Line 1 of host H1 (link L1: one row of Src A, two of Src B), line 2 of host H2 (link L2: no row).
    local procedure SeedNames()
    var
        SrcA: Record "LT QFN Src A";
        SrcB: Record "LT QFN Src B";
        Host: Record "LT QFN Host";
        HostLine: Record "LT QFN Line";
        i: Integer;
    begin
        SrcA."A Key" := 1;
        SrcA."A Link" := 'L1';
        SrcA."A Captioned" := 'Found';
        SrcA.Insert();
        for i := 1 to 2 do begin
            SrcB."B Five" := i;
            SrcB."B Link" := 'L1';
            SrcB.Insert();
            Host."No." := 'H' + Format(i);
            Host."Src Link" := 'L' + Format(i);
            Host.Insert();
            HostLine."Line No." := i;
            HostLine."Host No." := Host."No.";
            HostLine.Insert();
        end;
    end;

    [Test]
    procedure GetFilters_FlowField_OneDataItem_Columns_CountAndExist()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN One Item Column";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(CountA, 1);
        Observer.Observe('Count A', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountA));
        Clear(Q);
        Q.SetRange(ExistA, true);
        Observer.Observe('Exist A', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistA));
        Clear(Q);
        Q.SetRange(CountB, 1);
        Observer.Observe('Count B', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountB));
        Clear(Q);
        Q.SetRange(ExistB, true);
        Observer.Observe('Exist B', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistB));
        Clear(Q);
        Q.SetRange(CountC, 1);
        Observer.Observe('Count C', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountC));
        Clear(Q);
        Q.SetRange(ExistC, true);
        Observer.Observe('Exist C', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistC));
        Clear(Q);
        Q.SetRange(CountD, 1);
        Observer.Observe('Count D', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountD));
        Clear(Q);
        Q.SetRange(ExistD, true);
        Observer.Observe('Exist D', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistD));
        Clear(Q);
        Q.SetRange(CountE, 1);
        Observer.Observe('Count E', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountE));
        Clear(Q);
        Q.SetRange(ExistE, true);
        Observer.Observe('Exist E', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistE));
        Clear(Q);
        Q.SetRange(NotExistA, true);
        Observer.Observe('Not Exist A', Q.GetFilters() + ' / ' + Q.ColumnCaption(NotExistA));
        Clear(Q);
        Q.SetRange(CountHost, 1);
        Observer.Observe('Count Host', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountHost));
        Clear(Q);
        Q.SetRange(CountLine, 1);
        Observer.Observe('Count Line', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountLine));
        Observer.Expect('Count A', 'A Key: 1 / A Key');
        Observer.Expect('Exist A', 'timestamp: Yes / timestamp');
        Observer.Expect('Count B', 'B Five: 1 / B Five');
        Observer.Expect('Exist B', 'timestamp: Yes / timestamp');
        Observer.Expect('Count C', 'C Twenty: 1 / C Twenty');
        Observer.Expect('Exist C', 'timestamp: Yes / timestamp');
        Observer.Expect('Count D', 'D Six Caption: 1 / D Six Caption');
        Observer.Expect('Exist D', 'timestamp: Yes / timestamp');
        Observer.Expect('Count E', 'E Two: 1 / E Two');
        Observer.Expect('Exist E', 'timestamp: Yes / timestamp');
        Observer.Expect('Not Exist A', 'timestamp: Yes / timestamp');
        Observer.Expect('Count Host', 'No.: 1 / No.');
        Observer.Expect('Count Line', 'Line No.: 1 / Line No.');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_OneDataItem_Columns_Totals()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN One Item Column";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(SumDecimal, 1);
        Observer.Observe('Sum Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(SumDecimal));
        Clear(Q);
        Q.SetRange(MinusSum, 1);
        Observer.Observe('Minus Sum', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinusSum));
        Clear(Q);
        Q.SetRange(SumInteger, 1);
        Observer.Observe('Sum Integer', Q.GetFilters() + ' / ' + Q.ColumnCaption(SumInteger));
        Clear(Q);
        Q.SetRange(AverageDecimal, 1);
        Observer.Observe('Average Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(AverageDecimal));
        Clear(Q);
        Q.SetRange(MinDecimal, 1);
        Observer.Observe('Min Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinDecimal));
        Clear(Q);
        Q.SetRange(MaxDecimal, 1);
        Observer.Observe('Max Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(MaxDecimal));
        Clear(Q);
        Q.SetRange(MinDate, DMY2Date(2, 1, 2026));
        Observer.Observe('Min Date', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinDate));
        Clear(Q);
        Q.SetRange(MaxInteger, 1);
        Observer.Observe('Max Integer', Q.GetFilters() + ' / ' + Q.ColumnCaption(MaxInteger));
        Observer.Expect('Sum Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Minus Sum', 'A Amount: 1 / A Amount');
        Observer.Expect('Sum Integer', 'A Quantity: 1 / A Quantity');
        Observer.Expect('Average Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Min Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Max Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Min Date', 'A Date: 01/02/26 / A Date');
        Observer.Expect('Max Integer', 'A Quantity: 1 / A Quantity');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_OneDataItem_Columns_Lookup()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN One Item Column";
        OneGuid: Guid;
    begin
        Initialize();
        Evaluate(OneGuid, '{00000000-0000-0000-0000-000000000001}');
        Clear(Q);
        Q.SetRange(LookupOne, 'X');
        Observer.Observe('Lookup One', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupOne));
        Clear(Q);
        Q.SetRange(LookupKey, 1);
        Observer.Observe('Lookup Key', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupKey));
        Clear(Q);
        Q.SetRange(LookupCaptioned, 'X');
        Observer.Observe('Lookup Captioned', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupCaptioned));
        Clear(Q);
        Q.SetRange(LookupClass, 'X');
        Observer.Observe('Lookup Class', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClass));
        Clear(Q);
        Q.SetRange(LookupClassOnly, 'X');
        Observer.Observe('Lookup Class Only', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClassOnly));
        Clear(Q);
        Q.SetRange(LookupClassArea, 'X');
        Observer.Observe('Lookup Class Area', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClassArea));
        Clear(Q);
        Q.SetRange(LookupClassEvent, 'X');
        Observer.Observe('Lookup Class Event', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClassEvent));
        Clear(Q);
        Q.SetRange(LookupClassCode, 'X');
        Observer.Observe('Lookup Class Code', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClassCode));
        Clear(Q);
        Q.SetRange(LookupCode, 'X');
        Observer.Observe('Lookup Code', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupCode));
        Clear(Q);
        Q.SetRange(LookupText, 'X');
        Observer.Observe('Lookup Text', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupText));
        Clear(Q);
        Q.SetRange(LookupInteger, 1);
        Observer.Observe('Lookup Integer', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupInteger));
        Clear(Q);
        Q.SetRange(LookupBigInteger, 1);
        Observer.Observe('Lookup BigInteger', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupBigInteger));
        Clear(Q);
        Q.SetRange(LookupDecimal, 1);
        Observer.Observe('Lookup Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupDecimal));
        Clear(Q);
        Q.SetRange(LookupBoolean, true);
        Observer.Observe('Lookup Boolean', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupBoolean));
        Clear(Q);
        Q.SetRange(LookupDate, DMY2Date(2, 1, 2026));
        Observer.Observe('Lookup Date', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupDate));
        Clear(Q);
        Q.SetRange(LookupTime, 100000T);
        Observer.Observe('Lookup Time', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupTime));
        Clear(Q);
        Q.SetRange(LookupDateTime, CreateDateTime(DMY2Date(2, 1, 2026), 100000T));
        Observer.Observe('Lookup DateTime', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupDateTime));
        Clear(Q);
        Q.SetRange(LookupDuration, 3600000);
        Observer.Observe('Lookup Duration', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupDuration));
        Clear(Q);
        Q.SetRange(LookupGuid, OneGuid);
        Observer.Observe('Lookup Guid', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupGuid));
        Clear(Q);
        Q.SetRange(LookupOption, 1);
        Observer.Observe('Lookup Option', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupOption));
        Clear(Q);
        Q.SetRange(LookupEnum, Enum::"ALT Color"::Red);
        Observer.Observe('Lookup Enum', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupEnum));
        Observer.Expect('Lookup One', 'A One: X / A One');
        Observer.Expect('Lookup Key', 'A Key: 1 / A Key');
        Observer.Expect('Lookup Captioned', 'A Field Caption: X / A Field Caption');
        Observer.Expect('Lookup Class', 'A Class Caption: X / A Class Caption');
        Observer.Expect('Lookup Class Only', 'A Class Only: X / A Class Only');
        Observer.Expect('Lookup Class Area', 'A Area Caption: X / A Area Caption');
        Observer.Expect('Lookup Class Event', 'A Event Caption: X / A Event Caption');
        Observer.Expect('Lookup Class Code', 'A Code Caption: X / A Code Caption');
        Observer.Expect('Lookup Code', 'A Code: X / A Code');
        Observer.Expect('Lookup Text', 'A Text: X / A Text');
        Observer.Expect('Lookup Integer', 'A Integer: 1 / A Integer');
        Observer.Expect('Lookup BigInteger', 'A BigInteger: 1 / A BigInteger');
        Observer.Expect('Lookup Decimal', 'A Decimal: 1 / A Decimal');
        Observer.Expect('Lookup Boolean', 'A Boolean: Yes / A Boolean');
        Observer.Expect('Lookup Date', 'A Date: 01/02/26 / A Date');
        Observer.Expect('Lookup Time', 'A Time: 10:00:00 AM / A Time');
        Observer.Expect('Lookup DateTime', 'A DateTime: 01/02/26 10:00 AM / A DateTime');
        Observer.Expect('Lookup Duration', 'A Duration: 1 hour / A Duration');
        Observer.Expect('Lookup Guid', 'A Guid: {00000000-0000-0000-0000-000000000001} / A Guid');
        Observer.Expect('Lookup Option', 'A Option: Y / A Option');
        Observer.Expect('Lookup Enum', 'A Enum: Red / A Enum');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_OneDataItem_Columns_CaptionsAndConditions()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN One Item Column";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(CaptCount, 1);
        Observer.Observe('Capt Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptCount));
        Clear(Q);
        Q.SetRange(CaptExist, true);
        Observer.Observe('Capt Exist', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptExist));
        Clear(Q);
        Q.SetRange(CaptSum, 1);
        Observer.Observe('Capt Sum', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptSum));
        Clear(Q);
        Q.SetRange(CaptLookup, 'X');
        Observer.Observe('Capt Lookup', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptLookup));
        Clear(Q);
        Q.SetRange(AllCount, 1);
        Observer.Observe('All Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(AllCount));
        Clear(Q);
        Q.SetRange(AllExist, true);
        Observer.Observe('All Exist', Q.GetFilters() + ' / ' + Q.ColumnCaption(AllExist));
        Clear(Q);
        Q.SetRange(AllSum, 1);
        Observer.Observe('All Sum', Q.GetFilters() + ' / ' + Q.ColumnCaption(AllSum));
        Clear(Q);
        Q.SetRange(TwoCount, 1);
        Observer.Observe('Two Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(TwoCount));
        Clear(Q);
        Q.SetRange(TwoExist, true);
        Observer.Observe('Two Exist', Q.GetFilters() + ' / ' + Q.ColumnCaption(TwoExist));
        Clear(Q);
        Q.SetRange(DateSum, 1);
        Observer.Observe('Date Sum', Q.GetFilters() + ' / ' + Q.ColumnCaption(DateSum));
        Clear(Q);
        Q.SetRange(ExtLookup, 'X');
        Observer.Observe('Ext Lookup', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExtLookup));
        Clear(Q);
        Q.SetRange(ExtCount, 1);
        Observer.Observe('Ext Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExtCount));
        Clear(Q);
        Q.SetRange(ExtText, 'X');
        Observer.Observe('Ext Text', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExtText));
        Observer.Expect('Capt Count', 'A Key: 1 / A Key');
        Observer.Expect('Capt Exist', 'timestamp: Yes / timestamp');
        Observer.Expect('Capt Sum', 'A Amount: 1 / A Amount');
        Observer.Expect('Capt Lookup', 'A Text: X / A Text');
        Observer.Expect('All Count', 'A Key: 1 / A Key');
        Observer.Expect('All Exist', 'timestamp: Yes / timestamp');
        Observer.Expect('All Sum', 'A Amount: 1 / A Amount');
        Observer.Expect('Two Count', 'A Key: 1 / A Key');
        Observer.Expect('Two Exist', 'timestamp: Yes / timestamp');
        Observer.Expect('Date Sum', 'A Amount: 1 / A Amount');
        Observer.Expect('Ext Lookup', 'A Ext Field: X / A Ext Field');
        Observer.Expect('Ext Count', 'B Five: 1 / B Five');
        Observer.Expect('Ext Text', 'A Text: X / A Text');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_OneDataItem_FilterElements_CountAndExist()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN One Item Filter";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(CountA, 1);
        Observer.Observe('Count A', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountA));
        Clear(Q);
        Q.SetRange(ExistA, true);
        Observer.Observe('Exist A', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistA));
        Clear(Q);
        Q.SetRange(CountB, 1);
        Observer.Observe('Count B', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountB));
        Clear(Q);
        Q.SetRange(ExistB, true);
        Observer.Observe('Exist B', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistB));
        Clear(Q);
        Q.SetRange(CountC, 1);
        Observer.Observe('Count C', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountC));
        Clear(Q);
        Q.SetRange(ExistC, true);
        Observer.Observe('Exist C', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistC));
        Clear(Q);
        Q.SetRange(CountD, 1);
        Observer.Observe('Count D', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountD));
        Clear(Q);
        Q.SetRange(ExistD, true);
        Observer.Observe('Exist D', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistD));
        Clear(Q);
        Q.SetRange(CountE, 1);
        Observer.Observe('Count E', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountE));
        Clear(Q);
        Q.SetRange(ExistE, true);
        Observer.Observe('Exist E', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistE));
        Clear(Q);
        Q.SetRange(NotExistA, true);
        Observer.Observe('Not Exist A', Q.GetFilters() + ' / ' + Q.ColumnCaption(NotExistA));
        Clear(Q);
        Q.SetRange(CountHost, 1);
        Observer.Observe('Count Host', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountHost));
        Clear(Q);
        Q.SetRange(CountLine, 1);
        Observer.Observe('Count Line', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountLine));
        Observer.Expect('Count A', 'A Key: 1 / A Key');
        Observer.Expect('Exist A', 'timestamp: Yes / timestamp');
        Observer.Expect('Count B', 'B Five: 1 / B Five');
        Observer.Expect('Exist B', 'timestamp: Yes / timestamp');
        Observer.Expect('Count C', 'C Twenty: 1 / C Twenty');
        Observer.Expect('Exist C', 'timestamp: Yes / timestamp');
        Observer.Expect('Count D', 'D Six Caption: 1 / D Six Caption');
        Observer.Expect('Exist D', 'timestamp: Yes / timestamp');
        Observer.Expect('Count E', 'E Two: 1 / E Two');
        Observer.Expect('Exist E', 'timestamp: Yes / timestamp');
        Observer.Expect('Not Exist A', 'timestamp: Yes / timestamp');
        Observer.Expect('Count Host', 'No.: 1 / No.');
        Observer.Expect('Count Line', 'Line No.: 1 / Line No.');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_OneDataItem_FilterElements_Totals()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN One Item Filter";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(SumDecimal, 1);
        Observer.Observe('Sum Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(SumDecimal));
        Clear(Q);
        Q.SetRange(MinusSum, 1);
        Observer.Observe('Minus Sum', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinusSum));
        Clear(Q);
        Q.SetRange(SumInteger, 1);
        Observer.Observe('Sum Integer', Q.GetFilters() + ' / ' + Q.ColumnCaption(SumInteger));
        Clear(Q);
        Q.SetRange(AverageDecimal, 1);
        Observer.Observe('Average Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(AverageDecimal));
        Clear(Q);
        Q.SetRange(MinDecimal, 1);
        Observer.Observe('Min Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinDecimal));
        Clear(Q);
        Q.SetRange(MaxDecimal, 1);
        Observer.Observe('Max Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(MaxDecimal));
        Clear(Q);
        Q.SetRange(MinDate, DMY2Date(2, 1, 2026));
        Observer.Observe('Min Date', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinDate));
        Clear(Q);
        Q.SetRange(MaxInteger, 1);
        Observer.Observe('Max Integer', Q.GetFilters() + ' / ' + Q.ColumnCaption(MaxInteger));
        Observer.Expect('Sum Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Minus Sum', 'A Amount: 1 / A Amount');
        Observer.Expect('Sum Integer', 'A Quantity: 1 / A Quantity');
        Observer.Expect('Average Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Min Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Max Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Min Date', 'A Date: 01/02/26 / A Date');
        Observer.Expect('Max Integer', 'A Quantity: 1 / A Quantity');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_OneDataItem_FilterElements_Lookup()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN One Item Filter";
        OneGuid: Guid;
    begin
        Initialize();
        Evaluate(OneGuid, '{00000000-0000-0000-0000-000000000001}');
        Clear(Q);
        Q.SetRange(LookupOne, 'X');
        Observer.Observe('Lookup One', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupOne));
        Clear(Q);
        Q.SetRange(LookupKey, 1);
        Observer.Observe('Lookup Key', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupKey));
        Clear(Q);
        Q.SetRange(LookupCaptioned, 'X');
        Observer.Observe('Lookup Captioned', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupCaptioned));
        Clear(Q);
        Q.SetRange(LookupClass, 'X');
        Observer.Observe('Lookup Class', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClass));
        Clear(Q);
        Q.SetRange(LookupClassOnly, 'X');
        Observer.Observe('Lookup Class Only', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClassOnly));
        Clear(Q);
        Q.SetRange(LookupClassArea, 'X');
        Observer.Observe('Lookup Class Area', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClassArea));
        Clear(Q);
        Q.SetRange(LookupClassEvent, 'X');
        Observer.Observe('Lookup Class Event', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClassEvent));
        Clear(Q);
        Q.SetRange(LookupClassCode, 'X');
        Observer.Observe('Lookup Class Code', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClassCode));
        Clear(Q);
        Q.SetRange(LookupCode, 'X');
        Observer.Observe('Lookup Code', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupCode));
        Clear(Q);
        Q.SetRange(LookupText, 'X');
        Observer.Observe('Lookup Text', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupText));
        Clear(Q);
        Q.SetRange(LookupInteger, 1);
        Observer.Observe('Lookup Integer', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupInteger));
        Clear(Q);
        Q.SetRange(LookupBigInteger, 1);
        Observer.Observe('Lookup BigInteger', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupBigInteger));
        Clear(Q);
        Q.SetRange(LookupDecimal, 1);
        Observer.Observe('Lookup Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupDecimal));
        Clear(Q);
        Q.SetRange(LookupBoolean, true);
        Observer.Observe('Lookup Boolean', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupBoolean));
        Clear(Q);
        Q.SetRange(LookupDate, DMY2Date(2, 1, 2026));
        Observer.Observe('Lookup Date', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupDate));
        Clear(Q);
        Q.SetRange(LookupTime, 100000T);
        Observer.Observe('Lookup Time', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupTime));
        Clear(Q);
        Q.SetRange(LookupDateTime, CreateDateTime(DMY2Date(2, 1, 2026), 100000T));
        Observer.Observe('Lookup DateTime', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupDateTime));
        Clear(Q);
        Q.SetRange(LookupDuration, 3600000);
        Observer.Observe('Lookup Duration', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupDuration));
        Clear(Q);
        Q.SetRange(LookupGuid, OneGuid);
        Observer.Observe('Lookup Guid', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupGuid));
        Clear(Q);
        Q.SetRange(LookupOption, 1);
        Observer.Observe('Lookup Option', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupOption));
        Clear(Q);
        Q.SetRange(LookupEnum, Enum::"ALT Color"::Red);
        Observer.Observe('Lookup Enum', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupEnum));
        Observer.Expect('Lookup One', 'A One: X / A One');
        Observer.Expect('Lookup Key', 'A Key: 1 / A Key');
        Observer.Expect('Lookup Captioned', 'A Field Caption: X / A Field Caption');
        Observer.Expect('Lookup Class', 'A Class Caption: X / A Class Caption');
        Observer.Expect('Lookup Class Only', 'A Class Only: X / A Class Only');
        Observer.Expect('Lookup Class Area', 'A Area Caption: X / A Area Caption');
        Observer.Expect('Lookup Class Event', 'A Event Caption: X / A Event Caption');
        Observer.Expect('Lookup Class Code', 'A Code Caption: X / A Code Caption');
        Observer.Expect('Lookup Code', 'A Code: X / A Code');
        Observer.Expect('Lookup Text', 'A Text: X / A Text');
        Observer.Expect('Lookup Integer', 'A Integer: 1 / A Integer');
        Observer.Expect('Lookup BigInteger', 'A BigInteger: 1 / A BigInteger');
        Observer.Expect('Lookup Decimal', 'A Decimal: 1 / A Decimal');
        Observer.Expect('Lookup Boolean', 'A Boolean: Yes / A Boolean');
        Observer.Expect('Lookup Date', 'A Date: 01/02/26 / A Date');
        Observer.Expect('Lookup Time', 'A Time: 10:00:00 AM / A Time');
        Observer.Expect('Lookup DateTime', 'A DateTime: 01/02/26 10:00 AM / A DateTime');
        Observer.Expect('Lookup Duration', 'A Duration: 1 hour / A Duration');
        Observer.Expect('Lookup Guid', 'A Guid: {00000000-0000-0000-0000-000000000001} / A Guid');
        Observer.Expect('Lookup Option', 'A Option: Y / A Option');
        Observer.Expect('Lookup Enum', 'A Enum: Red / A Enum');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_OneDataItem_FilterElements_CaptionsAndConditions()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN One Item Filter";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(CaptCount, 1);
        Observer.Observe('Capt Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptCount));
        Clear(Q);
        Q.SetRange(CaptExist, true);
        Observer.Observe('Capt Exist', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptExist));
        Clear(Q);
        Q.SetRange(CaptSum, 1);
        Observer.Observe('Capt Sum', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptSum));
        Clear(Q);
        Q.SetRange(CaptLookup, 'X');
        Observer.Observe('Capt Lookup', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptLookup));
        Clear(Q);
        Q.SetRange(AllCount, 1);
        Observer.Observe('All Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(AllCount));
        Clear(Q);
        Q.SetRange(AllExist, true);
        Observer.Observe('All Exist', Q.GetFilters() + ' / ' + Q.ColumnCaption(AllExist));
        Clear(Q);
        Q.SetRange(AllSum, 1);
        Observer.Observe('All Sum', Q.GetFilters() + ' / ' + Q.ColumnCaption(AllSum));
        Clear(Q);
        Q.SetRange(TwoCount, 1);
        Observer.Observe('Two Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(TwoCount));
        Clear(Q);
        Q.SetRange(TwoExist, true);
        Observer.Observe('Two Exist', Q.GetFilters() + ' / ' + Q.ColumnCaption(TwoExist));
        Clear(Q);
        Q.SetRange(DateSum, 1);
        Observer.Observe('Date Sum', Q.GetFilters() + ' / ' + Q.ColumnCaption(DateSum));
        Clear(Q);
        Q.SetRange(ExtLookup, 'X');
        Observer.Observe('Ext Lookup', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExtLookup));
        Clear(Q);
        Q.SetRange(ExtCount, 1);
        Observer.Observe('Ext Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExtCount));
        Clear(Q);
        Q.SetRange(ExtText, 'X');
        Observer.Observe('Ext Text', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExtText));
        Observer.Expect('Capt Count', 'A Key: 1 / A Key');
        Observer.Expect('Capt Exist', 'timestamp: Yes / timestamp');
        Observer.Expect('Capt Sum', 'A Amount: 1 / A Amount');
        Observer.Expect('Capt Lookup', 'A Text: X / A Text');
        Observer.Expect('All Count', 'A Key: 1 / A Key');
        Observer.Expect('All Exist', 'timestamp: Yes / timestamp');
        Observer.Expect('All Sum', 'A Amount: 1 / A Amount');
        Observer.Expect('Two Count', 'A Key: 1 / A Key');
        Observer.Expect('Two Exist', 'timestamp: Yes / timestamp');
        Observer.Expect('Date Sum', 'A Amount: 1 / A Amount');
        Observer.Expect('Ext Lookup', 'A Ext Field: X / A Ext Field');
        Observer.Expect('Ext Count', 'B Five: 1 / B Five');
        Observer.Expect('Ext Text', 'A Text: X / A Text');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_InnerJoinedChild_Columns_CountAndExist()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Child Inner Column";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(CountA, 1);
        Observer.Observe('Count A', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountA));
        Clear(Q);
        Q.SetRange(ExistA, true);
        Observer.Observe('Exist A', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistA));
        Clear(Q);
        Q.SetRange(CountB, 1);
        Observer.Observe('Count B', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountB));
        Clear(Q);
        Q.SetRange(ExistB, true);
        Observer.Observe('Exist B', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistB));
        Clear(Q);
        Q.SetRange(CountC, 1);
        Observer.Observe('Count C', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountC));
        Clear(Q);
        Q.SetRange(ExistC, true);
        Observer.Observe('Exist C', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistC));
        Clear(Q);
        Q.SetRange(CountD, 1);
        Observer.Observe('Count D', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountD));
        Clear(Q);
        Q.SetRange(ExistD, true);
        Observer.Observe('Exist D', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistD));
        Clear(Q);
        Q.SetRange(CountE, 1);
        Observer.Observe('Count E', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountE));
        Clear(Q);
        Q.SetRange(ExistE, true);
        Observer.Observe('Exist E', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistE));
        Clear(Q);
        Q.SetRange(NotExistA, true);
        Observer.Observe('Not Exist A', Q.GetFilters() + ' / ' + Q.ColumnCaption(NotExistA));
        Clear(Q);
        Q.SetRange(CountHost, 1);
        Observer.Observe('Count Host', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountHost));
        Clear(Q);
        Q.SetRange(CountLine, 1);
        Observer.Observe('Count Line', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountLine));
        Observer.Expect('Count A', 'A Key: 1 / A Key');
        Observer.Expect('Exist A', 'timestamp: Yes / timestamp');
        Observer.Expect('Count B', 'B Five: 1 / B Five');
        Observer.Expect('Exist B', 'timestamp: Yes / timestamp');
        Observer.Expect('Count C', 'C Twenty: 1 / C Twenty');
        Observer.Expect('Exist C', 'timestamp: Yes / timestamp');
        Observer.Expect('Count D', 'D Six Caption: 1 / D Six Caption');
        Observer.Expect('Exist D', 'timestamp: Yes / timestamp');
        Observer.Expect('Count E', 'E Two: 1 / E Two');
        Observer.Expect('Exist E', 'timestamp: Yes / timestamp');
        Observer.Expect('Not Exist A', 'timestamp: Yes / timestamp');
        Observer.Expect('Count Host', 'No.: 1 / No.');
        Observer.Expect('Count Line', 'Line No.: 1 / Line No.');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_InnerJoinedChild_Columns_Totals()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Child Inner Column";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(SumDecimal, 1);
        Observer.Observe('Sum Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(SumDecimal));
        Clear(Q);
        Q.SetRange(MinusSum, 1);
        Observer.Observe('Minus Sum', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinusSum));
        Clear(Q);
        Q.SetRange(SumInteger, 1);
        Observer.Observe('Sum Integer', Q.GetFilters() + ' / ' + Q.ColumnCaption(SumInteger));
        Clear(Q);
        Q.SetRange(AverageDecimal, 1);
        Observer.Observe('Average Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(AverageDecimal));
        Clear(Q);
        Q.SetRange(MinDecimal, 1);
        Observer.Observe('Min Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinDecimal));
        Clear(Q);
        Q.SetRange(MaxDecimal, 1);
        Observer.Observe('Max Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(MaxDecimal));
        Clear(Q);
        Q.SetRange(MinDate, DMY2Date(2, 1, 2026));
        Observer.Observe('Min Date', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinDate));
        Clear(Q);
        Q.SetRange(MaxInteger, 1);
        Observer.Observe('Max Integer', Q.GetFilters() + ' / ' + Q.ColumnCaption(MaxInteger));
        Observer.Expect('Sum Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Minus Sum', 'A Amount: 1 / A Amount');
        Observer.Expect('Sum Integer', 'A Quantity: 1 / A Quantity');
        Observer.Expect('Average Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Min Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Max Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Min Date', 'A Date: 01/02/26 / A Date');
        Observer.Expect('Max Integer', 'A Quantity: 1 / A Quantity');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_InnerJoinedChild_Columns_Lookup()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Child Inner Column";
        OneGuid: Guid;
    begin
        Initialize();
        Evaluate(OneGuid, '{00000000-0000-0000-0000-000000000001}');
        Clear(Q);
        Q.SetRange(LookupOne, 'X');
        Observer.Observe('Lookup One', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupOne));
        Clear(Q);
        Q.SetRange(LookupKey, 1);
        Observer.Observe('Lookup Key', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupKey));
        Clear(Q);
        Q.SetRange(LookupCaptioned, 'X');
        Observer.Observe('Lookup Captioned', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupCaptioned));
        Clear(Q);
        Q.SetRange(LookupClass, 'X');
        Observer.Observe('Lookup Class', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClass));
        Clear(Q);
        Q.SetRange(LookupClassOnly, 'X');
        Observer.Observe('Lookup Class Only', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClassOnly));
        Clear(Q);
        Q.SetRange(LookupClassArea, 'X');
        Observer.Observe('Lookup Class Area', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClassArea));
        Clear(Q);
        Q.SetRange(LookupClassEvent, 'X');
        Observer.Observe('Lookup Class Event', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClassEvent));
        Clear(Q);
        Q.SetRange(LookupClassCode, 'X');
        Observer.Observe('Lookup Class Code', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClassCode));
        Clear(Q);
        Q.SetRange(LookupCode, 'X');
        Observer.Observe('Lookup Code', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupCode));
        Clear(Q);
        Q.SetRange(LookupText, 'X');
        Observer.Observe('Lookup Text', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupText));
        Clear(Q);
        Q.SetRange(LookupInteger, 1);
        Observer.Observe('Lookup Integer', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupInteger));
        Clear(Q);
        Q.SetRange(LookupBigInteger, 1);
        Observer.Observe('Lookup BigInteger', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupBigInteger));
        Clear(Q);
        Q.SetRange(LookupDecimal, 1);
        Observer.Observe('Lookup Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupDecimal));
        Clear(Q);
        Q.SetRange(LookupBoolean, true);
        Observer.Observe('Lookup Boolean', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupBoolean));
        Clear(Q);
        Q.SetRange(LookupDate, DMY2Date(2, 1, 2026));
        Observer.Observe('Lookup Date', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupDate));
        Clear(Q);
        Q.SetRange(LookupTime, 100000T);
        Observer.Observe('Lookup Time', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupTime));
        Clear(Q);
        Q.SetRange(LookupDateTime, CreateDateTime(DMY2Date(2, 1, 2026), 100000T));
        Observer.Observe('Lookup DateTime', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupDateTime));
        Clear(Q);
        Q.SetRange(LookupDuration, 3600000);
        Observer.Observe('Lookup Duration', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupDuration));
        Clear(Q);
        Q.SetRange(LookupGuid, OneGuid);
        Observer.Observe('Lookup Guid', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupGuid));
        Clear(Q);
        Q.SetRange(LookupOption, 1);
        Observer.Observe('Lookup Option', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupOption));
        Clear(Q);
        Q.SetRange(LookupEnum, Enum::"ALT Color"::Red);
        Observer.Observe('Lookup Enum', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupEnum));
        Observer.Expect('Lookup One', 'A One: X / A One');
        Observer.Expect('Lookup Key', 'A Key: 1 / A Key');
        Observer.Expect('Lookup Captioned', 'A Field Caption: X / A Field Caption');
        Observer.Expect('Lookup Class', 'A Class Caption: X / A Class Caption');
        Observer.Expect('Lookup Class Only', 'A Class Only: X / A Class Only');
        Observer.Expect('Lookup Class Area', 'A Area Caption: X / A Area Caption');
        Observer.Expect('Lookup Class Event', 'A Event Caption: X / A Event Caption');
        Observer.Expect('Lookup Class Code', 'A Code Caption: X / A Code Caption');
        Observer.Expect('Lookup Code', 'A Code: X / A Code');
        Observer.Expect('Lookup Text', 'A Text: X / A Text');
        Observer.Expect('Lookup Integer', 'A Integer: 1 / A Integer');
        Observer.Expect('Lookup BigInteger', 'A BigInteger: 1 / A BigInteger');
        Observer.Expect('Lookup Decimal', 'A Decimal: 1 / A Decimal');
        Observer.Expect('Lookup Boolean', 'A Boolean: Yes / A Boolean');
        Observer.Expect('Lookup Date', 'A Date: 01/02/26 / A Date');
        Observer.Expect('Lookup Time', 'A Time: 10:00:00 AM / A Time');
        Observer.Expect('Lookup DateTime', 'A DateTime: 01/02/26 10:00 AM / A DateTime');
        Observer.Expect('Lookup Duration', 'A Duration: 1 hour / A Duration');
        Observer.Expect('Lookup Guid', 'A Guid: {00000000-0000-0000-0000-000000000001} / A Guid');
        Observer.Expect('Lookup Option', 'A Option: Y / A Option');
        Observer.Expect('Lookup Enum', 'A Enum: Red / A Enum');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_InnerJoinedChild_Columns_CaptionsAndConditions()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Child Inner Column";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(CaptCount, 1);
        Observer.Observe('Capt Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptCount));
        Clear(Q);
        Q.SetRange(CaptExist, true);
        Observer.Observe('Capt Exist', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptExist));
        Clear(Q);
        Q.SetRange(CaptSum, 1);
        Observer.Observe('Capt Sum', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptSum));
        Clear(Q);
        Q.SetRange(CaptLookup, 'X');
        Observer.Observe('Capt Lookup', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptLookup));
        Clear(Q);
        Q.SetRange(AllCount, 1);
        Observer.Observe('All Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(AllCount));
        Clear(Q);
        Q.SetRange(AllExist, true);
        Observer.Observe('All Exist', Q.GetFilters() + ' / ' + Q.ColumnCaption(AllExist));
        Clear(Q);
        Q.SetRange(AllSum, 1);
        Observer.Observe('All Sum', Q.GetFilters() + ' / ' + Q.ColumnCaption(AllSum));
        Clear(Q);
        Q.SetRange(TwoCount, 1);
        Observer.Observe('Two Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(TwoCount));
        Clear(Q);
        Q.SetRange(TwoExist, true);
        Observer.Observe('Two Exist', Q.GetFilters() + ' / ' + Q.ColumnCaption(TwoExist));
        Clear(Q);
        Q.SetRange(DateSum, 1);
        Observer.Observe('Date Sum', Q.GetFilters() + ' / ' + Q.ColumnCaption(DateSum));
        Clear(Q);
        Q.SetRange(ExtLookup, 'X');
        Observer.Observe('Ext Lookup', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExtLookup));
        Clear(Q);
        Q.SetRange(ExtCount, 1);
        Observer.Observe('Ext Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExtCount));
        Clear(Q);
        Q.SetRange(ExtText, 'X');
        Observer.Observe('Ext Text', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExtText));
        Observer.Expect('Capt Count', 'A Key: 1 / A Key');
        Observer.Expect('Capt Exist', 'timestamp: Yes / timestamp');
        Observer.Expect('Capt Sum', 'A Amount: 1 / A Amount');
        Observer.Expect('Capt Lookup', 'A Text: X / A Text');
        Observer.Expect('All Count', 'A Key: 1 / A Key');
        Observer.Expect('All Exist', 'timestamp: Yes / timestamp');
        Observer.Expect('All Sum', 'A Amount: 1 / A Amount');
        Observer.Expect('Two Count', 'A Key: 1 / A Key');
        Observer.Expect('Two Exist', 'timestamp: Yes / timestamp');
        Observer.Expect('Date Sum', 'A Amount: 1 / A Amount');
        Observer.Expect('Ext Lookup', 'A Ext Field: X / A Ext Field');
        Observer.Expect('Ext Count', 'B Five: 1 / B Five');
        Observer.Expect('Ext Text', 'A Text: X / A Text');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_InnerJoinedChild_FilterElements_CountAndExist()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Child Inner Filter";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(CountA, 1);
        Observer.Observe('Count A', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountA));
        Clear(Q);
        Q.SetRange(ExistA, true);
        Observer.Observe('Exist A', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistA));
        Clear(Q);
        Q.SetRange(CountB, 1);
        Observer.Observe('Count B', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountB));
        Clear(Q);
        Q.SetRange(ExistB, true);
        Observer.Observe('Exist B', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistB));
        Clear(Q);
        Q.SetRange(CountC, 1);
        Observer.Observe('Count C', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountC));
        Clear(Q);
        Q.SetRange(ExistC, true);
        Observer.Observe('Exist C', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistC));
        Clear(Q);
        Q.SetRange(CountD, 1);
        Observer.Observe('Count D', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountD));
        Clear(Q);
        Q.SetRange(ExistD, true);
        Observer.Observe('Exist D', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistD));
        Clear(Q);
        Q.SetRange(CountE, 1);
        Observer.Observe('Count E', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountE));
        Clear(Q);
        Q.SetRange(ExistE, true);
        Observer.Observe('Exist E', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistE));
        Clear(Q);
        Q.SetRange(NotExistA, true);
        Observer.Observe('Not Exist A', Q.GetFilters() + ' / ' + Q.ColumnCaption(NotExistA));
        Clear(Q);
        Q.SetRange(CountHost, 1);
        Observer.Observe('Count Host', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountHost));
        Clear(Q);
        Q.SetRange(CountLine, 1);
        Observer.Observe('Count Line', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountLine));
        Observer.Expect('Count A', 'A Key: 1 / A Key');
        Observer.Expect('Exist A', 'timestamp: Yes / timestamp');
        Observer.Expect('Count B', 'B Five: 1 / B Five');
        Observer.Expect('Exist B', 'timestamp: Yes / timestamp');
        Observer.Expect('Count C', 'C Twenty: 1 / C Twenty');
        Observer.Expect('Exist C', 'timestamp: Yes / timestamp');
        Observer.Expect('Count D', 'D Six Caption: 1 / D Six Caption');
        Observer.Expect('Exist D', 'timestamp: Yes / timestamp');
        Observer.Expect('Count E', 'E Two: 1 / E Two');
        Observer.Expect('Exist E', 'timestamp: Yes / timestamp');
        Observer.Expect('Not Exist A', 'timestamp: Yes / timestamp');
        Observer.Expect('Count Host', 'No.: 1 / No.');
        Observer.Expect('Count Line', 'Line No.: 1 / Line No.');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_InnerJoinedChild_FilterElements_Totals()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Child Inner Filter";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(SumDecimal, 1);
        Observer.Observe('Sum Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(SumDecimal));
        Clear(Q);
        Q.SetRange(MinusSum, 1);
        Observer.Observe('Minus Sum', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinusSum));
        Clear(Q);
        Q.SetRange(SumInteger, 1);
        Observer.Observe('Sum Integer', Q.GetFilters() + ' / ' + Q.ColumnCaption(SumInteger));
        Clear(Q);
        Q.SetRange(AverageDecimal, 1);
        Observer.Observe('Average Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(AverageDecimal));
        Clear(Q);
        Q.SetRange(MinDecimal, 1);
        Observer.Observe('Min Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinDecimal));
        Clear(Q);
        Q.SetRange(MaxDecimal, 1);
        Observer.Observe('Max Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(MaxDecimal));
        Clear(Q);
        Q.SetRange(MinDate, DMY2Date(2, 1, 2026));
        Observer.Observe('Min Date', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinDate));
        Clear(Q);
        Q.SetRange(MaxInteger, 1);
        Observer.Observe('Max Integer', Q.GetFilters() + ' / ' + Q.ColumnCaption(MaxInteger));
        Observer.Expect('Sum Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Minus Sum', 'A Amount: 1 / A Amount');
        Observer.Expect('Sum Integer', 'A Quantity: 1 / A Quantity');
        Observer.Expect('Average Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Min Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Max Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Min Date', 'A Date: 01/02/26 / A Date');
        Observer.Expect('Max Integer', 'A Quantity: 1 / A Quantity');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_InnerJoinedChild_FilterElements_Lookup()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Child Inner Filter";
        OneGuid: Guid;
    begin
        Initialize();
        Evaluate(OneGuid, '{00000000-0000-0000-0000-000000000001}');
        Clear(Q);
        Q.SetRange(LookupOne, 'X');
        Observer.Observe('Lookup One', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupOne));
        Clear(Q);
        Q.SetRange(LookupKey, 1);
        Observer.Observe('Lookup Key', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupKey));
        Clear(Q);
        Q.SetRange(LookupCaptioned, 'X');
        Observer.Observe('Lookup Captioned', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupCaptioned));
        Clear(Q);
        Q.SetRange(LookupClass, 'X');
        Observer.Observe('Lookup Class', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClass));
        Clear(Q);
        Q.SetRange(LookupClassOnly, 'X');
        Observer.Observe('Lookup Class Only', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClassOnly));
        Clear(Q);
        Q.SetRange(LookupClassArea, 'X');
        Observer.Observe('Lookup Class Area', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClassArea));
        Clear(Q);
        Q.SetRange(LookupClassEvent, 'X');
        Observer.Observe('Lookup Class Event', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClassEvent));
        Clear(Q);
        Q.SetRange(LookupClassCode, 'X');
        Observer.Observe('Lookup Class Code', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClassCode));
        Clear(Q);
        Q.SetRange(LookupCode, 'X');
        Observer.Observe('Lookup Code', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupCode));
        Clear(Q);
        Q.SetRange(LookupText, 'X');
        Observer.Observe('Lookup Text', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupText));
        Clear(Q);
        Q.SetRange(LookupInteger, 1);
        Observer.Observe('Lookup Integer', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupInteger));
        Clear(Q);
        Q.SetRange(LookupBigInteger, 1);
        Observer.Observe('Lookup BigInteger', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupBigInteger));
        Clear(Q);
        Q.SetRange(LookupDecimal, 1);
        Observer.Observe('Lookup Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupDecimal));
        Clear(Q);
        Q.SetRange(LookupBoolean, true);
        Observer.Observe('Lookup Boolean', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupBoolean));
        Clear(Q);
        Q.SetRange(LookupDate, DMY2Date(2, 1, 2026));
        Observer.Observe('Lookup Date', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupDate));
        Clear(Q);
        Q.SetRange(LookupTime, 100000T);
        Observer.Observe('Lookup Time', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupTime));
        Clear(Q);
        Q.SetRange(LookupDateTime, CreateDateTime(DMY2Date(2, 1, 2026), 100000T));
        Observer.Observe('Lookup DateTime', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupDateTime));
        Clear(Q);
        Q.SetRange(LookupDuration, 3600000);
        Observer.Observe('Lookup Duration', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupDuration));
        Clear(Q);
        Q.SetRange(LookupGuid, OneGuid);
        Observer.Observe('Lookup Guid', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupGuid));
        Clear(Q);
        Q.SetRange(LookupOption, 1);
        Observer.Observe('Lookup Option', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupOption));
        Clear(Q);
        Q.SetRange(LookupEnum, Enum::"ALT Color"::Red);
        Observer.Observe('Lookup Enum', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupEnum));
        Observer.Expect('Lookup One', 'A One: X / A One');
        Observer.Expect('Lookup Key', 'A Key: 1 / A Key');
        Observer.Expect('Lookup Captioned', 'A Field Caption: X / A Field Caption');
        Observer.Expect('Lookup Class', 'A Class Caption: X / A Class Caption');
        Observer.Expect('Lookup Class Only', 'A Class Only: X / A Class Only');
        Observer.Expect('Lookup Class Area', 'A Area Caption: X / A Area Caption');
        Observer.Expect('Lookup Class Event', 'A Event Caption: X / A Event Caption');
        Observer.Expect('Lookup Class Code', 'A Code Caption: X / A Code Caption');
        Observer.Expect('Lookup Code', 'A Code: X / A Code');
        Observer.Expect('Lookup Text', 'A Text: X / A Text');
        Observer.Expect('Lookup Integer', 'A Integer: 1 / A Integer');
        Observer.Expect('Lookup BigInteger', 'A BigInteger: 1 / A BigInteger');
        Observer.Expect('Lookup Decimal', 'A Decimal: 1 / A Decimal');
        Observer.Expect('Lookup Boolean', 'A Boolean: Yes / A Boolean');
        Observer.Expect('Lookup Date', 'A Date: 01/02/26 / A Date');
        Observer.Expect('Lookup Time', 'A Time: 10:00:00 AM / A Time');
        Observer.Expect('Lookup DateTime', 'A DateTime: 01/02/26 10:00 AM / A DateTime');
        Observer.Expect('Lookup Duration', 'A Duration: 1 hour / A Duration');
        Observer.Expect('Lookup Guid', 'A Guid: {00000000-0000-0000-0000-000000000001} / A Guid');
        Observer.Expect('Lookup Option', 'A Option: Y / A Option');
        Observer.Expect('Lookup Enum', 'A Enum: Red / A Enum');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_InnerJoinedChild_FilterElements_CaptionsAndConditions()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Child Inner Filter";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(CaptCount, 1);
        Observer.Observe('Capt Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptCount));
        Clear(Q);
        Q.SetRange(CaptExist, true);
        Observer.Observe('Capt Exist', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptExist));
        Clear(Q);
        Q.SetRange(CaptSum, 1);
        Observer.Observe('Capt Sum', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptSum));
        Clear(Q);
        Q.SetRange(CaptLookup, 'X');
        Observer.Observe('Capt Lookup', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptLookup));
        Clear(Q);
        Q.SetRange(AllCount, 1);
        Observer.Observe('All Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(AllCount));
        Clear(Q);
        Q.SetRange(AllExist, true);
        Observer.Observe('All Exist', Q.GetFilters() + ' / ' + Q.ColumnCaption(AllExist));
        Clear(Q);
        Q.SetRange(AllSum, 1);
        Observer.Observe('All Sum', Q.GetFilters() + ' / ' + Q.ColumnCaption(AllSum));
        Clear(Q);
        Q.SetRange(TwoCount, 1);
        Observer.Observe('Two Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(TwoCount));
        Clear(Q);
        Q.SetRange(TwoExist, true);
        Observer.Observe('Two Exist', Q.GetFilters() + ' / ' + Q.ColumnCaption(TwoExist));
        Clear(Q);
        Q.SetRange(DateSum, 1);
        Observer.Observe('Date Sum', Q.GetFilters() + ' / ' + Q.ColumnCaption(DateSum));
        Clear(Q);
        Q.SetRange(ExtLookup, 'X');
        Observer.Observe('Ext Lookup', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExtLookup));
        Clear(Q);
        Q.SetRange(ExtCount, 1);
        Observer.Observe('Ext Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExtCount));
        Clear(Q);
        Q.SetRange(ExtText, 'X');
        Observer.Observe('Ext Text', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExtText));
        Observer.Expect('Capt Count', 'A Key: 1 / A Key');
        Observer.Expect('Capt Exist', 'timestamp: Yes / timestamp');
        Observer.Expect('Capt Sum', 'A Amount: 1 / A Amount');
        Observer.Expect('Capt Lookup', 'A Text: X / A Text');
        Observer.Expect('All Count', 'A Key: 1 / A Key');
        Observer.Expect('All Exist', 'timestamp: Yes / timestamp');
        Observer.Expect('All Sum', 'A Amount: 1 / A Amount');
        Observer.Expect('Two Count', 'A Key: 1 / A Key');
        Observer.Expect('Two Exist', 'timestamp: Yes / timestamp');
        Observer.Expect('Date Sum', 'A Amount: 1 / A Amount');
        Observer.Expect('Ext Lookup', 'A Ext Field: X / A Ext Field');
        Observer.Expect('Ext Count', 'B Five: 1 / B Five');
        Observer.Expect('Ext Text', 'A Text: X / A Text');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_LeftOuterJoinedChild_Columns_CountAndExist()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Child Outer Column";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(CountA, 1);
        Observer.Observe('Count A', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountA));
        Clear(Q);
        Q.SetRange(ExistA, true);
        Observer.Observe('Exist A', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistA));
        Clear(Q);
        Q.SetRange(CountB, 1);
        Observer.Observe('Count B', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountB));
        Clear(Q);
        Q.SetRange(ExistB, true);
        Observer.Observe('Exist B', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistB));
        Clear(Q);
        Q.SetRange(CountC, 1);
        Observer.Observe('Count C', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountC));
        Clear(Q);
        Q.SetRange(ExistC, true);
        Observer.Observe('Exist C', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistC));
        Clear(Q);
        Q.SetRange(CountD, 1);
        Observer.Observe('Count D', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountD));
        Clear(Q);
        Q.SetRange(ExistD, true);
        Observer.Observe('Exist D', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistD));
        Clear(Q);
        Q.SetRange(CountE, 1);
        Observer.Observe('Count E', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountE));
        Clear(Q);
        Q.SetRange(ExistE, true);
        Observer.Observe('Exist E', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistE));
        Clear(Q);
        Q.SetRange(NotExistA, true);
        Observer.Observe('Not Exist A', Q.GetFilters() + ' / ' + Q.ColumnCaption(NotExistA));
        Clear(Q);
        Q.SetRange(CountHost, 1);
        Observer.Observe('Count Host', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountHost));
        Clear(Q);
        Q.SetRange(CountLine, 1);
        Observer.Observe('Count Line', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountLine));
        Observer.Expect('Count A', 'A Key: 1 / A Key');
        Observer.Expect('Exist A', 'timestamp: Yes / timestamp');
        Observer.Expect('Count B', 'B Five: 1 / B Five');
        Observer.Expect('Exist B', 'timestamp: Yes / timestamp');
        Observer.Expect('Count C', 'C Twenty: 1 / C Twenty');
        Observer.Expect('Exist C', 'timestamp: Yes / timestamp');
        Observer.Expect('Count D', 'D Six Caption: 1 / D Six Caption');
        Observer.Expect('Exist D', 'timestamp: Yes / timestamp');
        Observer.Expect('Count E', 'E Two: 1 / E Two');
        Observer.Expect('Exist E', 'timestamp: Yes / timestamp');
        Observer.Expect('Not Exist A', 'timestamp: Yes / timestamp');
        Observer.Expect('Count Host', 'No.: 1 / No.');
        Observer.Expect('Count Line', 'Line No.: 1 / Line No.');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_LeftOuterJoinedChild_Columns_Totals()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Child Outer Column";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(SumDecimal, 1);
        Observer.Observe('Sum Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(SumDecimal));
        Clear(Q);
        Q.SetRange(MinusSum, 1);
        Observer.Observe('Minus Sum', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinusSum));
        Clear(Q);
        Q.SetRange(SumInteger, 1);
        Observer.Observe('Sum Integer', Q.GetFilters() + ' / ' + Q.ColumnCaption(SumInteger));
        Clear(Q);
        Q.SetRange(AverageDecimal, 1);
        Observer.Observe('Average Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(AverageDecimal));
        Clear(Q);
        Q.SetRange(MinDecimal, 1);
        Observer.Observe('Min Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinDecimal));
        Clear(Q);
        Q.SetRange(MaxDecimal, 1);
        Observer.Observe('Max Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(MaxDecimal));
        Clear(Q);
        Q.SetRange(MinDate, DMY2Date(2, 1, 2026));
        Observer.Observe('Min Date', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinDate));
        Clear(Q);
        Q.SetRange(MaxInteger, 1);
        Observer.Observe('Max Integer', Q.GetFilters() + ' / ' + Q.ColumnCaption(MaxInteger));
        Observer.Expect('Sum Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Minus Sum', 'A Amount: 1 / A Amount');
        Observer.Expect('Sum Integer', 'A Quantity: 1 / A Quantity');
        Observer.Expect('Average Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Min Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Max Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Min Date', 'A Date: 01/02/26 / A Date');
        Observer.Expect('Max Integer', 'A Quantity: 1 / A Quantity');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_LeftOuterJoinedChild_Columns_Lookup()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Child Outer Column";
        OneGuid: Guid;
    begin
        Initialize();
        Evaluate(OneGuid, '{00000000-0000-0000-0000-000000000001}');
        Clear(Q);
        Q.SetRange(LookupOne, 'X');
        Observer.Observe('Lookup One', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupOne));
        Clear(Q);
        Q.SetRange(LookupKey, 1);
        Observer.Observe('Lookup Key', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupKey));
        Clear(Q);
        Q.SetRange(LookupCaptioned, 'X');
        Observer.Observe('Lookup Captioned', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupCaptioned));
        Clear(Q);
        Q.SetRange(LookupClass, 'X');
        Observer.Observe('Lookup Class', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClass));
        Clear(Q);
        Q.SetRange(LookupClassOnly, 'X');
        Observer.Observe('Lookup Class Only', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClassOnly));
        Clear(Q);
        Q.SetRange(LookupClassArea, 'X');
        Observer.Observe('Lookup Class Area', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClassArea));
        Clear(Q);
        Q.SetRange(LookupClassEvent, 'X');
        Observer.Observe('Lookup Class Event', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClassEvent));
        Clear(Q);
        Q.SetRange(LookupClassCode, 'X');
        Observer.Observe('Lookup Class Code', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClassCode));
        Clear(Q);
        Q.SetRange(LookupCode, 'X');
        Observer.Observe('Lookup Code', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupCode));
        Clear(Q);
        Q.SetRange(LookupText, 'X');
        Observer.Observe('Lookup Text', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupText));
        Clear(Q);
        Q.SetRange(LookupInteger, 1);
        Observer.Observe('Lookup Integer', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupInteger));
        Clear(Q);
        Q.SetRange(LookupBigInteger, 1);
        Observer.Observe('Lookup BigInteger', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupBigInteger));
        Clear(Q);
        Q.SetRange(LookupDecimal, 1);
        Observer.Observe('Lookup Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupDecimal));
        Clear(Q);
        Q.SetRange(LookupBoolean, true);
        Observer.Observe('Lookup Boolean', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupBoolean));
        Clear(Q);
        Q.SetRange(LookupDate, DMY2Date(2, 1, 2026));
        Observer.Observe('Lookup Date', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupDate));
        Clear(Q);
        Q.SetRange(LookupTime, 100000T);
        Observer.Observe('Lookup Time', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupTime));
        Clear(Q);
        Q.SetRange(LookupDateTime, CreateDateTime(DMY2Date(2, 1, 2026), 100000T));
        Observer.Observe('Lookup DateTime', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupDateTime));
        Clear(Q);
        Q.SetRange(LookupDuration, 3600000);
        Observer.Observe('Lookup Duration', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupDuration));
        Clear(Q);
        Q.SetRange(LookupGuid, OneGuid);
        Observer.Observe('Lookup Guid', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupGuid));
        Clear(Q);
        Q.SetRange(LookupOption, 1);
        Observer.Observe('Lookup Option', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupOption));
        Clear(Q);
        Q.SetRange(LookupEnum, Enum::"ALT Color"::Red);
        Observer.Observe('Lookup Enum', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupEnum));
        Observer.Expect('Lookup One', 'A One: X / A One');
        Observer.Expect('Lookup Key', 'A Key: 1 / A Key');
        Observer.Expect('Lookup Captioned', 'A Field Caption: X / A Field Caption');
        Observer.Expect('Lookup Class', 'A Class Caption: X / A Class Caption');
        Observer.Expect('Lookup Class Only', 'A Class Only: X / A Class Only');
        Observer.Expect('Lookup Class Area', 'A Area Caption: X / A Area Caption');
        Observer.Expect('Lookup Class Event', 'A Event Caption: X / A Event Caption');
        Observer.Expect('Lookup Class Code', 'A Code Caption: X / A Code Caption');
        Observer.Expect('Lookup Code', 'A Code: X / A Code');
        Observer.Expect('Lookup Text', 'A Text: X / A Text');
        Observer.Expect('Lookup Integer', 'A Integer: 1 / A Integer');
        Observer.Expect('Lookup BigInteger', 'A BigInteger: 1 / A BigInteger');
        Observer.Expect('Lookup Decimal', 'A Decimal: 1 / A Decimal');
        Observer.Expect('Lookup Boolean', 'A Boolean: Yes / A Boolean');
        Observer.Expect('Lookup Date', 'A Date: 01/02/26 / A Date');
        Observer.Expect('Lookup Time', 'A Time: 10:00:00 AM / A Time');
        Observer.Expect('Lookup DateTime', 'A DateTime: 01/02/26 10:00 AM / A DateTime');
        Observer.Expect('Lookup Duration', 'A Duration: 1 hour / A Duration');
        Observer.Expect('Lookup Guid', 'A Guid: {00000000-0000-0000-0000-000000000001} / A Guid');
        Observer.Expect('Lookup Option', 'A Option: Y / A Option');
        Observer.Expect('Lookup Enum', 'A Enum: Red / A Enum');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_LeftOuterJoinedChild_Columns_CaptionsAndConditions()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Child Outer Column";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(CaptCount, 1);
        Observer.Observe('Capt Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptCount));
        Clear(Q);
        Q.SetRange(CaptExist, true);
        Observer.Observe('Capt Exist', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptExist));
        Clear(Q);
        Q.SetRange(CaptSum, 1);
        Observer.Observe('Capt Sum', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptSum));
        Clear(Q);
        Q.SetRange(CaptLookup, 'X');
        Observer.Observe('Capt Lookup', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptLookup));
        Clear(Q);
        Q.SetRange(AllCount, 1);
        Observer.Observe('All Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(AllCount));
        Clear(Q);
        Q.SetRange(AllExist, true);
        Observer.Observe('All Exist', Q.GetFilters() + ' / ' + Q.ColumnCaption(AllExist));
        Clear(Q);
        Q.SetRange(AllSum, 1);
        Observer.Observe('All Sum', Q.GetFilters() + ' / ' + Q.ColumnCaption(AllSum));
        Clear(Q);
        Q.SetRange(TwoCount, 1);
        Observer.Observe('Two Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(TwoCount));
        Clear(Q);
        Q.SetRange(TwoExist, true);
        Observer.Observe('Two Exist', Q.GetFilters() + ' / ' + Q.ColumnCaption(TwoExist));
        Clear(Q);
        Q.SetRange(DateSum, 1);
        Observer.Observe('Date Sum', Q.GetFilters() + ' / ' + Q.ColumnCaption(DateSum));
        Clear(Q);
        Q.SetRange(ExtLookup, 'X');
        Observer.Observe('Ext Lookup', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExtLookup));
        Clear(Q);
        Q.SetRange(ExtCount, 1);
        Observer.Observe('Ext Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExtCount));
        Clear(Q);
        Q.SetRange(ExtText, 'X');
        Observer.Observe('Ext Text', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExtText));
        Observer.Expect('Capt Count', 'A Key: 1 / A Key');
        Observer.Expect('Capt Exist', 'timestamp: Yes / timestamp');
        Observer.Expect('Capt Sum', 'A Amount: 1 / A Amount');
        Observer.Expect('Capt Lookup', 'A Text: X / A Text');
        Observer.Expect('All Count', 'A Key: 1 / A Key');
        Observer.Expect('All Exist', 'timestamp: Yes / timestamp');
        Observer.Expect('All Sum', 'A Amount: 1 / A Amount');
        Observer.Expect('Two Count', 'A Key: 1 / A Key');
        Observer.Expect('Two Exist', 'timestamp: Yes / timestamp');
        Observer.Expect('Date Sum', 'A Amount: 1 / A Amount');
        Observer.Expect('Ext Lookup', 'A Ext Field: X / A Ext Field');
        Observer.Expect('Ext Count', 'B Five: 1 / B Five');
        Observer.Expect('Ext Text', 'A Text: X / A Text');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_LeftOuterJoinedChild_FilterElements()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Child Outer Filter";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(CountA, 1);
        Observer.Observe('Count A', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountA));
        Clear(Q);
        Q.SetRange(CountB, 1);
        Observer.Observe('Count B', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountB));
        Clear(Q);
        Q.SetRange(CountC, 1);
        Observer.Observe('Count C', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountC));
        Clear(Q);
        Q.SetRange(CountD, 1);
        Observer.Observe('Count D', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountD));
        Clear(Q);
        Q.SetRange(CountE, 1);
        Observer.Observe('Count E', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountE));
        Clear(Q);
        Q.SetRange(ExistA, true);
        Observer.Observe('Exist A', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistA));
        Clear(Q);
        Q.SetRange(ExistD, true);
        Observer.Observe('Exist D', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistD));
        Clear(Q);
        Q.SetRange(LookupText, 'X');
        Observer.Observe('Lookup Text', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupText));
        Clear(Q);
        Q.SetRange(LookupCaptioned, 'X');
        Observer.Observe('Lookup Captioned', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupCaptioned));
        Clear(Q);
        Q.SetRange(CaptCount, 1);
        Observer.Observe('Capt Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptCount));
        Clear(Q);
        Q.SetRange(CaptExist, true);
        Observer.Observe('Capt Exist', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptExist));
        Clear(Q);
        Q.SetRange(CaptLookup, 'X');
        Observer.Observe('Capt Lookup', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptLookup));
        Clear(Q);
        Q.SetRange(CountLine, 1);
        Observer.Observe('Count Line', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountLine));
        Clear(Q);
        Q.SetRange(ExtText, 'X');
        Observer.Observe('Ext Text', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExtText));
        Clear(Q);
        Q.SetRange(ExtCount, 1);
        Observer.Observe('Ext Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExtCount));
        Observer.Expect('Count A', 'A Key: 1 / A Key');
        Observer.Expect('Count B', 'B Five: 1 / B Five');
        Observer.Expect('Count C', 'C Twenty: 1 / C Twenty');
        Observer.Expect('Count D', 'D Six Caption: 1 / D Six Caption');
        Observer.Expect('Count E', 'E Two: 1 / E Two');
        Observer.Expect('Exist A', 'timestamp: Yes / timestamp');
        Observer.Expect('Exist D', 'timestamp: Yes / timestamp');
        Observer.Expect('Lookup Text', 'A Text: X / A Text');
        Observer.Expect('Lookup Captioned', 'A Field Caption: X / A Field Caption');
        Observer.Expect('Capt Count', 'A Key: 1 / A Key');
        Observer.Expect('Capt Exist', 'timestamp: Yes / timestamp');
        Observer.Expect('Capt Lookup', 'A Text: X / A Text');
        Observer.Expect('Count Line', 'Line No.: 1 / Line No.');
        Observer.Expect('Ext Text', 'A Text: X / A Text');
        Observer.Expect('Ext Count', 'B Five: 1 / B Five');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_LeftOuterJoinedChild_MoreFilterElements_CountAndExist()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Child Outer Filter 2";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(ExistB, true);
        Observer.Observe('Exist B', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistB));
        Clear(Q);
        Q.SetRange(ExistC, true);
        Observer.Observe('Exist C', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistC));
        Clear(Q);
        Q.SetRange(ExistE, true);
        Observer.Observe('Exist E', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistE));
        Clear(Q);
        Q.SetRange(NotExistA, true);
        Observer.Observe('Not Exist A', Q.GetFilters() + ' / ' + Q.ColumnCaption(NotExistA));
        Clear(Q);
        Q.SetRange(CountHost, 1);
        Observer.Observe('Count Host', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountHost));
        Observer.Expect('Exist B', 'timestamp: Yes / timestamp');
        Observer.Expect('Exist C', 'timestamp: Yes / timestamp');
        Observer.Expect('Exist E', 'timestamp: Yes / timestamp');
        Observer.Expect('Not Exist A', 'timestamp: Yes / timestamp');
        Observer.Expect('Count Host', 'No.: 1 / No.');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_LeftOuterJoinedChild_MoreFilterElements_Totals()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Child Outer Filter 2";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(SumDecimal, 1);
        Observer.Observe('Sum Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(SumDecimal));
        Clear(Q);
        Q.SetRange(MinusSum, 1);
        Observer.Observe('Minus Sum', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinusSum));
        Clear(Q);
        Q.SetRange(SumInteger, 1);
        Observer.Observe('Sum Integer', Q.GetFilters() + ' / ' + Q.ColumnCaption(SumInteger));
        Clear(Q);
        Q.SetRange(AverageDecimal, 1);
        Observer.Observe('Average Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(AverageDecimal));
        Clear(Q);
        Q.SetRange(MinDecimal, 1);
        Observer.Observe('Min Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinDecimal));
        Clear(Q);
        Q.SetRange(MaxDecimal, 1);
        Observer.Observe('Max Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(MaxDecimal));
        Clear(Q);
        Q.SetRange(MinDate, DMY2Date(2, 1, 2026));
        Observer.Observe('Min Date', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinDate));
        Clear(Q);
        Q.SetRange(MaxInteger, 1);
        Observer.Observe('Max Integer', Q.GetFilters() + ' / ' + Q.ColumnCaption(MaxInteger));
        Observer.Expect('Sum Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Minus Sum', 'A Amount: 1 / A Amount');
        Observer.Expect('Sum Integer', 'A Quantity: 1 / A Quantity');
        Observer.Expect('Average Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Min Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Max Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Min Date', 'A Date: 01/02/26 / A Date');
        Observer.Expect('Max Integer', 'A Quantity: 1 / A Quantity');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_LeftOuterJoinedChild_MoreFilterElements_Lookup()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Child Outer Filter 2";
        OneGuid: Guid;
    begin
        Initialize();
        Evaluate(OneGuid, '{00000000-0000-0000-0000-000000000001}');
        Clear(Q);
        Q.SetRange(LookupOne, 'X');
        Observer.Observe('Lookup One', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupOne));
        Clear(Q);
        Q.SetRange(LookupKey, 1);
        Observer.Observe('Lookup Key', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupKey));
        Clear(Q);
        Q.SetRange(LookupClass, 'X');
        Observer.Observe('Lookup Class', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClass));
        Clear(Q);
        Q.SetRange(LookupClassOnly, 'X');
        Observer.Observe('Lookup Class Only', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClassOnly));
        Clear(Q);
        Q.SetRange(LookupClassArea, 'X');
        Observer.Observe('Lookup Class Area', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClassArea));
        Clear(Q);
        Q.SetRange(LookupClassEvent, 'X');
        Observer.Observe('Lookup Class Event', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClassEvent));
        Clear(Q);
        Q.SetRange(LookupClassCode, 'X');
        Observer.Observe('Lookup Class Code', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClassCode));
        Clear(Q);
        Q.SetRange(LookupCode, 'X');
        Observer.Observe('Lookup Code', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupCode));
        Clear(Q);
        Q.SetRange(LookupInteger, 1);
        Observer.Observe('Lookup Integer', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupInteger));
        Clear(Q);
        Q.SetRange(LookupBigInteger, 1);
        Observer.Observe('Lookup BigInteger', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupBigInteger));
        Clear(Q);
        Q.SetRange(LookupDecimal, 1);
        Observer.Observe('Lookup Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupDecimal));
        Clear(Q);
        Q.SetRange(LookupBoolean, true);
        Observer.Observe('Lookup Boolean', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupBoolean));
        Clear(Q);
        Q.SetRange(LookupDate, DMY2Date(2, 1, 2026));
        Observer.Observe('Lookup Date', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupDate));
        Clear(Q);
        Q.SetRange(LookupTime, 100000T);
        Observer.Observe('Lookup Time', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupTime));
        Clear(Q);
        Q.SetRange(LookupDateTime, CreateDateTime(DMY2Date(2, 1, 2026), 100000T));
        Observer.Observe('Lookup DateTime', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupDateTime));
        Clear(Q);
        Q.SetRange(LookupDuration, 3600000);
        Observer.Observe('Lookup Duration', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupDuration));
        Clear(Q);
        Q.SetRange(LookupGuid, OneGuid);
        Observer.Observe('Lookup Guid', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupGuid));
        Clear(Q);
        Q.SetRange(LookupOption, 1);
        Observer.Observe('Lookup Option', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupOption));
        Clear(Q);
        Q.SetRange(LookupEnum, Enum::"ALT Color"::Red);
        Observer.Observe('Lookup Enum', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupEnum));
        Observer.Expect('Lookup One', 'A One: X / A One');
        Observer.Expect('Lookup Key', 'A Key: 1 / A Key');
        Observer.Expect('Lookup Class', 'A Class Caption: X / A Class Caption');
        Observer.Expect('Lookup Class Only', 'A Class Only: X / A Class Only');
        Observer.Expect('Lookup Class Area', 'A Area Caption: X / A Area Caption');
        Observer.Expect('Lookup Class Event', 'A Event Caption: X / A Event Caption');
        Observer.Expect('Lookup Class Code', 'A Code Caption: X / A Code Caption');
        Observer.Expect('Lookup Code', 'A Code: X / A Code');
        Observer.Expect('Lookup Integer', 'A Integer: 1 / A Integer');
        Observer.Expect('Lookup BigInteger', 'A BigInteger: 1 / A BigInteger');
        Observer.Expect('Lookup Decimal', 'A Decimal: 1 / A Decimal');
        Observer.Expect('Lookup Boolean', 'A Boolean: Yes / A Boolean');
        Observer.Expect('Lookup Date', 'A Date: 01/02/26 / A Date');
        Observer.Expect('Lookup Time', 'A Time: 10:00:00 AM / A Time');
        Observer.Expect('Lookup DateTime', 'A DateTime: 01/02/26 10:00 AM / A DateTime');
        Observer.Expect('Lookup Duration', 'A Duration: 1 hour / A Duration');
        Observer.Expect('Lookup Guid', 'A Guid: {00000000-0000-0000-0000-000000000001} / A Guid');
        Observer.Expect('Lookup Option', 'A Option: Y / A Option');
        Observer.Expect('Lookup Enum', 'A Enum: Red / A Enum');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_LeftOuterJoinedChild_MoreFilterElements_CaptionsAndConditions()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Child Outer Filter 2";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(CaptSum, 1);
        Observer.Observe('Capt Sum', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptSum));
        Clear(Q);
        Q.SetRange(AllCount, 1);
        Observer.Observe('All Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(AllCount));
        Clear(Q);
        Q.SetRange(AllExist, true);
        Observer.Observe('All Exist', Q.GetFilters() + ' / ' + Q.ColumnCaption(AllExist));
        Clear(Q);
        Q.SetRange(AllSum, 1);
        Observer.Observe('All Sum', Q.GetFilters() + ' / ' + Q.ColumnCaption(AllSum));
        Clear(Q);
        Q.SetRange(TwoCount, 1);
        Observer.Observe('Two Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(TwoCount));
        Clear(Q);
        Q.SetRange(TwoExist, true);
        Observer.Observe('Two Exist', Q.GetFilters() + ' / ' + Q.ColumnCaption(TwoExist));
        Clear(Q);
        Q.SetRange(DateSum, 1);
        Observer.Observe('Date Sum', Q.GetFilters() + ' / ' + Q.ColumnCaption(DateSum));
        Clear(Q);
        Q.SetRange(ExtLookup, 'X');
        Observer.Observe('Ext Lookup', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExtLookup));
        Observer.Expect('Capt Sum', 'A Amount: 1 / A Amount');
        Observer.Expect('All Count', 'A Key: 1 / A Key');
        Observer.Expect('All Exist', 'timestamp: Yes / timestamp');
        Observer.Expect('All Sum', 'A Amount: 1 / A Amount');
        Observer.Expect('Two Count', 'A Key: 1 / A Key');
        Observer.Expect('Two Exist', 'timestamp: Yes / timestamp');
        Observer.Expect('Date Sum', 'A Amount: 1 / A Amount');
        Observer.Expect('Ext Lookup', 'A Ext Field: X / A Ext Field');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_ChildWithoutJoinType_Columns()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Child Default Column";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(CountA, 1);
        Observer.Observe('Count A', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountA));
        Clear(Q);
        Q.SetRange(CountB, 1);
        Observer.Observe('Count B', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountB));
        Clear(Q);
        Q.SetRange(ExistA, true);
        Observer.Observe('Exist A', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistA));
        Clear(Q);
        Q.SetRange(LookupText, 'X');
        Observer.Observe('Lookup Text', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupText));
        Clear(Q);
        Q.SetRange(LookupCaptioned, 'X');
        Observer.Observe('Lookup Captioned', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupCaptioned));
        Clear(Q);
        Q.SetRange(SumDecimal, 1);
        Observer.Observe('Sum Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(SumDecimal));
        Clear(Q);
        Q.SetRange(MinDecimal, 1);
        Observer.Observe('Min Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinDecimal));
        Clear(Q);
        Q.SetRange(CaptCount, 1);
        Observer.Observe('Capt Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptCount));
        Clear(Q);
        Q.SetRange(CaptLookup, 'X');
        Observer.Observe('Capt Lookup', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptLookup));
        Observer.Expect('Count A', 'A Key: 1 / A Key');
        Observer.Expect('Count B', 'B Five: 1 / B Five');
        Observer.Expect('Exist A', 'timestamp: Yes / timestamp');
        Observer.Expect('Lookup Text', 'A Text: X / A Text');
        Observer.Expect('Lookup Captioned', 'A Field Caption: X / A Field Caption');
        Observer.Expect('Sum Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Min Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Capt Count', 'A Key: 1 / A Key');
        Observer.Expect('Capt Lookup', 'A Text: X / A Text');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_RightOuterJoinedChild_Columns()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Child Right Column";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(CountA, 1);
        Observer.Observe('Count A', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountA));
        Clear(Q);
        Q.SetRange(CountB, 1);
        Observer.Observe('Count B', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountB));
        Clear(Q);
        Q.SetRange(ExistA, true);
        Observer.Observe('Exist A', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistA));
        Clear(Q);
        Q.SetRange(LookupText, 'X');
        Observer.Observe('Lookup Text', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupText));
        Clear(Q);
        Q.SetRange(LookupCaptioned, 'X');
        Observer.Observe('Lookup Captioned', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupCaptioned));
        Clear(Q);
        Q.SetRange(SumDecimal, 1);
        Observer.Observe('Sum Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(SumDecimal));
        Clear(Q);
        Q.SetRange(MinDecimal, 1);
        Observer.Observe('Min Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinDecimal));
        Clear(Q);
        Q.SetRange(CaptCount, 1);
        Observer.Observe('Capt Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptCount));
        Clear(Q);
        Q.SetRange(CaptLookup, 'X');
        Observer.Observe('Capt Lookup', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptLookup));
        Observer.Expect('Count A', 'A Key: 1 / A Key');
        Observer.Expect('Count B', 'B Five: 1 / B Five');
        Observer.Expect('Exist A', 'timestamp: Yes / timestamp');
        Observer.Expect('Lookup Text', 'A Text: X / A Text');
        Observer.Expect('Lookup Captioned', 'A Field Caption: X / A Field Caption');
        Observer.Expect('Sum Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Min Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Capt Count', 'A Key: 1 / A Key');
        Observer.Expect('Capt Lookup', 'A Text: X / A Text');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_FullOuterJoinedChild_Columns()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Child Full Column";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(CountA, 1);
        Observer.Observe('Count A', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountA));
        Clear(Q);
        Q.SetRange(CountB, 1);
        Observer.Observe('Count B', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountB));
        Clear(Q);
        Q.SetRange(ExistA, true);
        Observer.Observe('Exist A', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistA));
        Clear(Q);
        Q.SetRange(LookupText, 'X');
        Observer.Observe('Lookup Text', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupText));
        Clear(Q);
        Q.SetRange(LookupCaptioned, 'X');
        Observer.Observe('Lookup Captioned', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupCaptioned));
        Clear(Q);
        Q.SetRange(SumDecimal, 1);
        Observer.Observe('Sum Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(SumDecimal));
        Clear(Q);
        Q.SetRange(MinDecimal, 1);
        Observer.Observe('Min Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinDecimal));
        Clear(Q);
        Q.SetRange(CaptCount, 1);
        Observer.Observe('Capt Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptCount));
        Clear(Q);
        Q.SetRange(CaptLookup, 'X');
        Observer.Observe('Capt Lookup', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptLookup));
        Observer.Expect('Count A', 'A Key: 1 / A Key');
        Observer.Expect('Count B', 'B Five: 1 / B Five');
        Observer.Expect('Exist A', 'timestamp: Yes / timestamp');
        Observer.Expect('Lookup Text', 'A Text: X / A Text');
        Observer.Expect('Lookup Captioned', 'A Field Caption: X / A Field Caption');
        Observer.Expect('Sum Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Min Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Capt Count', 'A Key: 1 / A Key');
        Observer.Expect('Capt Lookup', 'A Text: X / A Text');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_LeftOuterJoinedGrandchild_Columns()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Third Outer Column";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(CountA, 1);
        Observer.Observe('Count A', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountA));
        Clear(Q);
        Q.SetRange(CountB, 1);
        Observer.Observe('Count B', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountB));
        Clear(Q);
        Q.SetRange(CountC, 1);
        Observer.Observe('Count C', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountC));
        Clear(Q);
        Q.SetRange(CountD, 1);
        Observer.Observe('Count D', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountD));
        Clear(Q);
        Q.SetRange(CountE, 1);
        Observer.Observe('Count E', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountE));
        Clear(Q);
        Q.SetRange(ExistA, true);
        Observer.Observe('Exist A', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistA));
        Clear(Q);
        Q.SetRange(ExistD, true);
        Observer.Observe('Exist D', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistD));
        Clear(Q);
        Q.SetRange(LookupText, 'X');
        Observer.Observe('Lookup Text', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupText));
        Clear(Q);
        Q.SetRange(LookupCaptioned, 'X');
        Observer.Observe('Lookup Captioned', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupCaptioned));
        Clear(Q);
        Q.SetRange(CaptCount, 1);
        Observer.Observe('Capt Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptCount));
        Clear(Q);
        Q.SetRange(CaptExist, true);
        Observer.Observe('Capt Exist', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptExist));
        Clear(Q);
        Q.SetRange(CaptLookup, 'X');
        Observer.Observe('Capt Lookup', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptLookup));
        Clear(Q);
        Q.SetRange(CountLine, 1);
        Observer.Observe('Count Line', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountLine));
        Clear(Q);
        Q.SetRange(ExtText, 'X');
        Observer.Observe('Ext Text', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExtText));
        Clear(Q);
        Q.SetRange(ExtCount, 1);
        Observer.Observe('Ext Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExtCount));
        Observer.Expect('Count A', 'A Key: 1 / A Key');
        Observer.Expect('Count B', 'B Five: 1 / B Five');
        Observer.Expect('Count C', 'C Twenty: 1 / C Twenty');
        Observer.Expect('Count D', 'D Six Caption: 1 / D Six Caption');
        Observer.Expect('Count E', 'E Two: 1 / E Two');
        Observer.Expect('Exist A', 'timestamp: Yes / timestamp');
        Observer.Expect('Exist D', 'timestamp: Yes / timestamp');
        Observer.Expect('Lookup Text', 'A Text: X / A Text');
        Observer.Expect('Lookup Captioned', 'A Field Caption: X / A Field Caption');
        Observer.Expect('Capt Count', 'A Key: 1 / A Key');
        Observer.Expect('Capt Exist', 'timestamp: Yes / timestamp');
        Observer.Expect('Capt Lookup', 'A Text: X / A Text');
        Observer.Expect('Count Line', 'Line No.: 1 / Line No.');
        Observer.Expect('Ext Text', 'A Text: X / A Text');
        Observer.Expect('Ext Count', 'B Five: 1 / B Five');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_LeftOuterJoinedGrandchild_FilterElements()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Third Outer Filter";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(CountA, 1);
        Observer.Observe('Count A', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountA));
        Clear(Q);
        Q.SetRange(CountB, 1);
        Observer.Observe('Count B', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountB));
        Clear(Q);
        Q.SetRange(CountC, 1);
        Observer.Observe('Count C', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountC));
        Clear(Q);
        Q.SetRange(CountD, 1);
        Observer.Observe('Count D', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountD));
        Clear(Q);
        Q.SetRange(CountE, 1);
        Observer.Observe('Count E', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountE));
        Clear(Q);
        Q.SetRange(ExistA, true);
        Observer.Observe('Exist A', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistA));
        Clear(Q);
        Q.SetRange(ExistD, true);
        Observer.Observe('Exist D', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistD));
        Clear(Q);
        Q.SetRange(LookupText, 'X');
        Observer.Observe('Lookup Text', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupText));
        Clear(Q);
        Q.SetRange(LookupCaptioned, 'X');
        Observer.Observe('Lookup Captioned', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupCaptioned));
        Clear(Q);
        Q.SetRange(CaptCount, 1);
        Observer.Observe('Capt Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptCount));
        Clear(Q);
        Q.SetRange(CaptExist, true);
        Observer.Observe('Capt Exist', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptExist));
        Clear(Q);
        Q.SetRange(CaptLookup, 'X');
        Observer.Observe('Capt Lookup', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptLookup));
        Clear(Q);
        Q.SetRange(CountLine, 1);
        Observer.Observe('Count Line', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountLine));
        Clear(Q);
        Q.SetRange(ExtText, 'X');
        Observer.Observe('Ext Text', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExtText));
        Clear(Q);
        Q.SetRange(ExtCount, 1);
        Observer.Observe('Ext Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExtCount));
        Observer.Expect('Count A', 'A Key: 1 / A Key');
        Observer.Expect('Count B', 'B Five: 1 / B Five');
        Observer.Expect('Count C', 'C Twenty: 1 / C Twenty');
        Observer.Expect('Count D', 'D Six Caption: 1 / D Six Caption');
        Observer.Expect('Count E', 'E Two: 1 / E Two');
        Observer.Expect('Exist A', 'timestamp: Yes / timestamp');
        Observer.Expect('Exist D', 'timestamp: Yes / timestamp');
        Observer.Expect('Lookup Text', 'A Text: X / A Text');
        Observer.Expect('Lookup Captioned', 'A Field Caption: X / A Field Caption');
        Observer.Expect('Capt Count', 'A Key: 1 / A Key');
        Observer.Expect('Capt Exist', 'timestamp: Yes / timestamp');
        Observer.Expect('Capt Lookup', 'A Text: X / A Text');
        Observer.Expect('Count Line', 'Line No.: 1 / Line No.');
        Observer.Expect('Ext Text', 'A Text: X / A Text');
        Observer.Expect('Ext Count', 'B Five: 1 / B Five');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_LeftOuterJoinedGrandchild_MoreColumns_CountAndExist()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Third Outer Column 2";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(ExistB, true);
        Observer.Observe('Exist B', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistB));
        Clear(Q);
        Q.SetRange(ExistC, true);
        Observer.Observe('Exist C', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistC));
        Clear(Q);
        Q.SetRange(ExistE, true);
        Observer.Observe('Exist E', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistE));
        Clear(Q);
        Q.SetRange(NotExistA, true);
        Observer.Observe('Not Exist A', Q.GetFilters() + ' / ' + Q.ColumnCaption(NotExistA));
        Clear(Q);
        Q.SetRange(CountHost, 1);
        Observer.Observe('Count Host', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountHost));
        Observer.Expect('Exist B', 'timestamp: Yes / timestamp');
        Observer.Expect('Exist C', 'timestamp: Yes / timestamp');
        Observer.Expect('Exist E', 'timestamp: Yes / timestamp');
        Observer.Expect('Not Exist A', 'timestamp: Yes / timestamp');
        Observer.Expect('Count Host', 'No.: 1 / No.');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_LeftOuterJoinedGrandchild_MoreColumns_Totals()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Third Outer Column 2";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(SumDecimal, 1);
        Observer.Observe('Sum Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(SumDecimal));
        Clear(Q);
        Q.SetRange(MinusSum, 1);
        Observer.Observe('Minus Sum', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinusSum));
        Clear(Q);
        Q.SetRange(SumInteger, 1);
        Observer.Observe('Sum Integer', Q.GetFilters() + ' / ' + Q.ColumnCaption(SumInteger));
        Clear(Q);
        Q.SetRange(AverageDecimal, 1);
        Observer.Observe('Average Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(AverageDecimal));
        Clear(Q);
        Q.SetRange(MinDecimal, 1);
        Observer.Observe('Min Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinDecimal));
        Clear(Q);
        Q.SetRange(MaxDecimal, 1);
        Observer.Observe('Max Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(MaxDecimal));
        Clear(Q);
        Q.SetRange(MinDate, DMY2Date(2, 1, 2026));
        Observer.Observe('Min Date', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinDate));
        Clear(Q);
        Q.SetRange(MaxInteger, 1);
        Observer.Observe('Max Integer', Q.GetFilters() + ' / ' + Q.ColumnCaption(MaxInteger));
        Observer.Expect('Sum Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Minus Sum', 'A Amount: 1 / A Amount');
        Observer.Expect('Sum Integer', 'A Quantity: 1 / A Quantity');
        Observer.Expect('Average Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Min Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Max Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Min Date', 'A Date: 01/02/26 / A Date');
        Observer.Expect('Max Integer', 'A Quantity: 1 / A Quantity');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_LeftOuterJoinedGrandchild_MoreColumns_Lookup()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Third Outer Column 2";
        OneGuid: Guid;
    begin
        Initialize();
        Evaluate(OneGuid, '{00000000-0000-0000-0000-000000000001}');
        Clear(Q);
        Q.SetRange(LookupOne, 'X');
        Observer.Observe('Lookup One', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupOne));
        Clear(Q);
        Q.SetRange(LookupKey, 1);
        Observer.Observe('Lookup Key', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupKey));
        Clear(Q);
        Q.SetRange(LookupClass, 'X');
        Observer.Observe('Lookup Class', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClass));
        Clear(Q);
        Q.SetRange(LookupClassOnly, 'X');
        Observer.Observe('Lookup Class Only', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClassOnly));
        Clear(Q);
        Q.SetRange(LookupClassArea, 'X');
        Observer.Observe('Lookup Class Area', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClassArea));
        Clear(Q);
        Q.SetRange(LookupClassEvent, 'X');
        Observer.Observe('Lookup Class Event', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClassEvent));
        Clear(Q);
        Q.SetRange(LookupClassCode, 'X');
        Observer.Observe('Lookup Class Code', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClassCode));
        Clear(Q);
        Q.SetRange(LookupCode, 'X');
        Observer.Observe('Lookup Code', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupCode));
        Clear(Q);
        Q.SetRange(LookupInteger, 1);
        Observer.Observe('Lookup Integer', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupInteger));
        Clear(Q);
        Q.SetRange(LookupBigInteger, 1);
        Observer.Observe('Lookup BigInteger', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupBigInteger));
        Clear(Q);
        Q.SetRange(LookupDecimal, 1);
        Observer.Observe('Lookup Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupDecimal));
        Clear(Q);
        Q.SetRange(LookupBoolean, true);
        Observer.Observe('Lookup Boolean', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupBoolean));
        Clear(Q);
        Q.SetRange(LookupDate, DMY2Date(2, 1, 2026));
        Observer.Observe('Lookup Date', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupDate));
        Clear(Q);
        Q.SetRange(LookupTime, 100000T);
        Observer.Observe('Lookup Time', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupTime));
        Clear(Q);
        Q.SetRange(LookupDateTime, CreateDateTime(DMY2Date(2, 1, 2026), 100000T));
        Observer.Observe('Lookup DateTime', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupDateTime));
        Clear(Q);
        Q.SetRange(LookupDuration, 3600000);
        Observer.Observe('Lookup Duration', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupDuration));
        Clear(Q);
        Q.SetRange(LookupGuid, OneGuid);
        Observer.Observe('Lookup Guid', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupGuid));
        Clear(Q);
        Q.SetRange(LookupOption, 1);
        Observer.Observe('Lookup Option', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupOption));
        Clear(Q);
        Q.SetRange(LookupEnum, Enum::"ALT Color"::Red);
        Observer.Observe('Lookup Enum', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupEnum));
        Observer.Expect('Lookup One', 'A One: X / A One');
        Observer.Expect('Lookup Key', 'A Key: 1 / A Key');
        Observer.Expect('Lookup Class', 'A Class Caption: X / A Class Caption');
        Observer.Expect('Lookup Class Only', 'A Class Only: X / A Class Only');
        Observer.Expect('Lookup Class Area', 'A Area Caption: X / A Area Caption');
        Observer.Expect('Lookup Class Event', 'A Event Caption: X / A Event Caption');
        Observer.Expect('Lookup Class Code', 'A Code Caption: X / A Code Caption');
        Observer.Expect('Lookup Code', 'A Code: X / A Code');
        Observer.Expect('Lookup Integer', 'A Integer: 1 / A Integer');
        Observer.Expect('Lookup BigInteger', 'A BigInteger: 1 / A BigInteger');
        Observer.Expect('Lookup Decimal', 'A Decimal: 1 / A Decimal');
        Observer.Expect('Lookup Boolean', 'A Boolean: Yes / A Boolean');
        Observer.Expect('Lookup Date', 'A Date: 01/02/26 / A Date');
        Observer.Expect('Lookup Time', 'A Time: 10:00:00 AM / A Time');
        Observer.Expect('Lookup DateTime', 'A DateTime: 01/02/26 10:00 AM / A DateTime');
        Observer.Expect('Lookup Duration', 'A Duration: 1 hour / A Duration');
        Observer.Expect('Lookup Guid', 'A Guid: {00000000-0000-0000-0000-000000000001} / A Guid');
        Observer.Expect('Lookup Option', 'A Option: Y / A Option');
        Observer.Expect('Lookup Enum', 'A Enum: Red / A Enum');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_LeftOuterJoinedGrandchild_MoreColumns_CaptionsAndConditions()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Third Outer Column 2";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(CaptSum, 1);
        Observer.Observe('Capt Sum', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptSum));
        Clear(Q);
        Q.SetRange(AllCount, 1);
        Observer.Observe('All Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(AllCount));
        Clear(Q);
        Q.SetRange(AllExist, true);
        Observer.Observe('All Exist', Q.GetFilters() + ' / ' + Q.ColumnCaption(AllExist));
        Clear(Q);
        Q.SetRange(AllSum, 1);
        Observer.Observe('All Sum', Q.GetFilters() + ' / ' + Q.ColumnCaption(AllSum));
        Clear(Q);
        Q.SetRange(TwoCount, 1);
        Observer.Observe('Two Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(TwoCount));
        Clear(Q);
        Q.SetRange(TwoExist, true);
        Observer.Observe('Two Exist', Q.GetFilters() + ' / ' + Q.ColumnCaption(TwoExist));
        Clear(Q);
        Q.SetRange(DateSum, 1);
        Observer.Observe('Date Sum', Q.GetFilters() + ' / ' + Q.ColumnCaption(DateSum));
        Clear(Q);
        Q.SetRange(ExtLookup, 'X');
        Observer.Observe('Ext Lookup', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExtLookup));
        Observer.Expect('Capt Sum', 'A Amount: 1 / A Amount');
        Observer.Expect('All Count', 'A Key: 1 / A Key');
        Observer.Expect('All Exist', 'timestamp: Yes / timestamp');
        Observer.Expect('All Sum', 'A Amount: 1 / A Amount');
        Observer.Expect('Two Count', 'A Key: 1 / A Key');
        Observer.Expect('Two Exist', 'timestamp: Yes / timestamp');
        Observer.Expect('Date Sum', 'A Amount: 1 / A Amount');
        Observer.Expect('Ext Lookup', 'A Ext Field: X / A Ext Field');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_InnerJoinedGrandchild_Columns_CountAndExist()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Third Inner Column";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(CountA, 1);
        Observer.Observe('Count A', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountA));
        Clear(Q);
        Q.SetRange(ExistA, true);
        Observer.Observe('Exist A', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistA));
        Clear(Q);
        Q.SetRange(CountB, 1);
        Observer.Observe('Count B', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountB));
        Clear(Q);
        Q.SetRange(ExistB, true);
        Observer.Observe('Exist B', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistB));
        Clear(Q);
        Q.SetRange(CountC, 1);
        Observer.Observe('Count C', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountC));
        Clear(Q);
        Q.SetRange(ExistC, true);
        Observer.Observe('Exist C', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistC));
        Clear(Q);
        Q.SetRange(CountD, 1);
        Observer.Observe('Count D', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountD));
        Clear(Q);
        Q.SetRange(ExistD, true);
        Observer.Observe('Exist D', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistD));
        Clear(Q);
        Q.SetRange(CountE, 1);
        Observer.Observe('Count E', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountE));
        Clear(Q);
        Q.SetRange(ExistE, true);
        Observer.Observe('Exist E', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistE));
        Clear(Q);
        Q.SetRange(NotExistA, true);
        Observer.Observe('Not Exist A', Q.GetFilters() + ' / ' + Q.ColumnCaption(NotExistA));
        Clear(Q);
        Q.SetRange(CountHost, 1);
        Observer.Observe('Count Host', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountHost));
        Clear(Q);
        Q.SetRange(CountLine, 1);
        Observer.Observe('Count Line', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountLine));
        Observer.Expect('Count A', 'A Key: 1 / A Key');
        Observer.Expect('Exist A', 'timestamp: Yes / timestamp');
        Observer.Expect('Count B', 'B Five: 1 / B Five');
        Observer.Expect('Exist B', 'timestamp: Yes / timestamp');
        Observer.Expect('Count C', 'C Twenty: 1 / C Twenty');
        Observer.Expect('Exist C', 'timestamp: Yes / timestamp');
        Observer.Expect('Count D', 'D Six Caption: 1 / D Six Caption');
        Observer.Expect('Exist D', 'timestamp: Yes / timestamp');
        Observer.Expect('Count E', 'E Two: 1 / E Two');
        Observer.Expect('Exist E', 'timestamp: Yes / timestamp');
        Observer.Expect('Not Exist A', 'timestamp: Yes / timestamp');
        Observer.Expect('Count Host', 'No.: 1 / No.');
        Observer.Expect('Count Line', 'Line No.: 1 / Line No.');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_InnerJoinedGrandchild_Columns_Totals()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Third Inner Column";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(SumDecimal, 1);
        Observer.Observe('Sum Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(SumDecimal));
        Clear(Q);
        Q.SetRange(MinusSum, 1);
        Observer.Observe('Minus Sum', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinusSum));
        Clear(Q);
        Q.SetRange(SumInteger, 1);
        Observer.Observe('Sum Integer', Q.GetFilters() + ' / ' + Q.ColumnCaption(SumInteger));
        Clear(Q);
        Q.SetRange(AverageDecimal, 1);
        Observer.Observe('Average Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(AverageDecimal));
        Clear(Q);
        Q.SetRange(MinDecimal, 1);
        Observer.Observe('Min Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinDecimal));
        Clear(Q);
        Q.SetRange(MaxDecimal, 1);
        Observer.Observe('Max Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(MaxDecimal));
        Clear(Q);
        Q.SetRange(MinDate, DMY2Date(2, 1, 2026));
        Observer.Observe('Min Date', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinDate));
        Clear(Q);
        Q.SetRange(MaxInteger, 1);
        Observer.Observe('Max Integer', Q.GetFilters() + ' / ' + Q.ColumnCaption(MaxInteger));
        Observer.Expect('Sum Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Minus Sum', 'A Amount: 1 / A Amount');
        Observer.Expect('Sum Integer', 'A Quantity: 1 / A Quantity');
        Observer.Expect('Average Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Min Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Max Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Min Date', 'A Date: 01/02/26 / A Date');
        Observer.Expect('Max Integer', 'A Quantity: 1 / A Quantity');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_InnerJoinedGrandchild_Columns_Lookup()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Third Inner Column";
        OneGuid: Guid;
    begin
        Initialize();
        Evaluate(OneGuid, '{00000000-0000-0000-0000-000000000001}');
        Clear(Q);
        Q.SetRange(LookupOne, 'X');
        Observer.Observe('Lookup One', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupOne));
        Clear(Q);
        Q.SetRange(LookupKey, 1);
        Observer.Observe('Lookup Key', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupKey));
        Clear(Q);
        Q.SetRange(LookupCaptioned, 'X');
        Observer.Observe('Lookup Captioned', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupCaptioned));
        Clear(Q);
        Q.SetRange(LookupClass, 'X');
        Observer.Observe('Lookup Class', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClass));
        Clear(Q);
        Q.SetRange(LookupClassOnly, 'X');
        Observer.Observe('Lookup Class Only', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClassOnly));
        Clear(Q);
        Q.SetRange(LookupClassArea, 'X');
        Observer.Observe('Lookup Class Area', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClassArea));
        Clear(Q);
        Q.SetRange(LookupClassEvent, 'X');
        Observer.Observe('Lookup Class Event', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClassEvent));
        Clear(Q);
        Q.SetRange(LookupClassCode, 'X');
        Observer.Observe('Lookup Class Code', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClassCode));
        Clear(Q);
        Q.SetRange(LookupCode, 'X');
        Observer.Observe('Lookup Code', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupCode));
        Clear(Q);
        Q.SetRange(LookupText, 'X');
        Observer.Observe('Lookup Text', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupText));
        Clear(Q);
        Q.SetRange(LookupInteger, 1);
        Observer.Observe('Lookup Integer', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupInteger));
        Clear(Q);
        Q.SetRange(LookupBigInteger, 1);
        Observer.Observe('Lookup BigInteger', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupBigInteger));
        Clear(Q);
        Q.SetRange(LookupDecimal, 1);
        Observer.Observe('Lookup Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupDecimal));
        Clear(Q);
        Q.SetRange(LookupBoolean, true);
        Observer.Observe('Lookup Boolean', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupBoolean));
        Clear(Q);
        Q.SetRange(LookupDate, DMY2Date(2, 1, 2026));
        Observer.Observe('Lookup Date', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupDate));
        Clear(Q);
        Q.SetRange(LookupTime, 100000T);
        Observer.Observe('Lookup Time', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupTime));
        Clear(Q);
        Q.SetRange(LookupDateTime, CreateDateTime(DMY2Date(2, 1, 2026), 100000T));
        Observer.Observe('Lookup DateTime', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupDateTime));
        Clear(Q);
        Q.SetRange(LookupDuration, 3600000);
        Observer.Observe('Lookup Duration', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupDuration));
        Clear(Q);
        Q.SetRange(LookupGuid, OneGuid);
        Observer.Observe('Lookup Guid', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupGuid));
        Clear(Q);
        Q.SetRange(LookupOption, 1);
        Observer.Observe('Lookup Option', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupOption));
        Clear(Q);
        Q.SetRange(LookupEnum, Enum::"ALT Color"::Red);
        Observer.Observe('Lookup Enum', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupEnum));
        Observer.Expect('Lookup One', 'A One: X / A One');
        Observer.Expect('Lookup Key', 'A Key: 1 / A Key');
        Observer.Expect('Lookup Captioned', 'A Field Caption: X / A Field Caption');
        Observer.Expect('Lookup Class', 'A Class Caption: X / A Class Caption');
        Observer.Expect('Lookup Class Only', 'A Class Only: X / A Class Only');
        Observer.Expect('Lookup Class Area', 'A Area Caption: X / A Area Caption');
        Observer.Expect('Lookup Class Event', 'A Event Caption: X / A Event Caption');
        Observer.Expect('Lookup Class Code', 'A Code Caption: X / A Code Caption');
        Observer.Expect('Lookup Code', 'A Code: X / A Code');
        Observer.Expect('Lookup Text', 'A Text: X / A Text');
        Observer.Expect('Lookup Integer', 'A Integer: 1 / A Integer');
        Observer.Expect('Lookup BigInteger', 'A BigInteger: 1 / A BigInteger');
        Observer.Expect('Lookup Decimal', 'A Decimal: 1 / A Decimal');
        Observer.Expect('Lookup Boolean', 'A Boolean: Yes / A Boolean');
        Observer.Expect('Lookup Date', 'A Date: 01/02/26 / A Date');
        Observer.Expect('Lookup Time', 'A Time: 10:00:00 AM / A Time');
        Observer.Expect('Lookup DateTime', 'A DateTime: 01/02/26 10:00 AM / A DateTime');
        Observer.Expect('Lookup Duration', 'A Duration: 1 hour / A Duration');
        Observer.Expect('Lookup Guid', 'A Guid: {00000000-0000-0000-0000-000000000001} / A Guid');
        Observer.Expect('Lookup Option', 'A Option: Y / A Option');
        Observer.Expect('Lookup Enum', 'A Enum: Red / A Enum');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_InnerJoinedGrandchild_Columns_CaptionsAndConditions()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Third Inner Column";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(CaptCount, 1);
        Observer.Observe('Capt Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptCount));
        Clear(Q);
        Q.SetRange(CaptExist, true);
        Observer.Observe('Capt Exist', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptExist));
        Clear(Q);
        Q.SetRange(CaptSum, 1);
        Observer.Observe('Capt Sum', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptSum));
        Clear(Q);
        Q.SetRange(CaptLookup, 'X');
        Observer.Observe('Capt Lookup', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptLookup));
        Clear(Q);
        Q.SetRange(AllCount, 1);
        Observer.Observe('All Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(AllCount));
        Clear(Q);
        Q.SetRange(AllExist, true);
        Observer.Observe('All Exist', Q.GetFilters() + ' / ' + Q.ColumnCaption(AllExist));
        Clear(Q);
        Q.SetRange(AllSum, 1);
        Observer.Observe('All Sum', Q.GetFilters() + ' / ' + Q.ColumnCaption(AllSum));
        Clear(Q);
        Q.SetRange(TwoCount, 1);
        Observer.Observe('Two Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(TwoCount));
        Clear(Q);
        Q.SetRange(TwoExist, true);
        Observer.Observe('Two Exist', Q.GetFilters() + ' / ' + Q.ColumnCaption(TwoExist));
        Clear(Q);
        Q.SetRange(DateSum, 1);
        Observer.Observe('Date Sum', Q.GetFilters() + ' / ' + Q.ColumnCaption(DateSum));
        Clear(Q);
        Q.SetRange(ExtLookup, 'X');
        Observer.Observe('Ext Lookup', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExtLookup));
        Clear(Q);
        Q.SetRange(ExtCount, 1);
        Observer.Observe('Ext Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExtCount));
        Clear(Q);
        Q.SetRange(ExtText, 'X');
        Observer.Observe('Ext Text', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExtText));
        Observer.Expect('Capt Count', 'A Key: 1 / A Key');
        Observer.Expect('Capt Exist', 'timestamp: Yes / timestamp');
        Observer.Expect('Capt Sum', 'A Amount: 1 / A Amount');
        Observer.Expect('Capt Lookup', 'A Text: X / A Text');
        Observer.Expect('All Count', 'A Key: 1 / A Key');
        Observer.Expect('All Exist', 'timestamp: Yes / timestamp');
        Observer.Expect('All Sum', 'A Amount: 1 / A Amount');
        Observer.Expect('Two Count', 'A Key: 1 / A Key');
        Observer.Expect('Two Exist', 'timestamp: Yes / timestamp');
        Observer.Expect('Date Sum', 'A Amount: 1 / A Amount');
        Observer.Expect('Ext Lookup', 'A Ext Field: X / A Ext Field');
        Observer.Expect('Ext Count', 'B Five: 1 / B Five');
        Observer.Expect('Ext Text', 'A Text: X / A Text');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_InnerJoinedGrandchild_FilterElements_CountAndExist()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Third Inner Filter";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(CountA, 1);
        Observer.Observe('Count A', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountA));
        Clear(Q);
        Q.SetRange(ExistA, true);
        Observer.Observe('Exist A', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistA));
        Clear(Q);
        Q.SetRange(CountB, 1);
        Observer.Observe('Count B', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountB));
        Clear(Q);
        Q.SetRange(ExistB, true);
        Observer.Observe('Exist B', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistB));
        Clear(Q);
        Q.SetRange(CountC, 1);
        Observer.Observe('Count C', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountC));
        Clear(Q);
        Q.SetRange(ExistC, true);
        Observer.Observe('Exist C', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistC));
        Clear(Q);
        Q.SetRange(CountD, 1);
        Observer.Observe('Count D', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountD));
        Clear(Q);
        Q.SetRange(ExistD, true);
        Observer.Observe('Exist D', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistD));
        Clear(Q);
        Q.SetRange(CountE, 1);
        Observer.Observe('Count E', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountE));
        Clear(Q);
        Q.SetRange(ExistE, true);
        Observer.Observe('Exist E', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistE));
        Clear(Q);
        Q.SetRange(NotExistA, true);
        Observer.Observe('Not Exist A', Q.GetFilters() + ' / ' + Q.ColumnCaption(NotExistA));
        Clear(Q);
        Q.SetRange(CountHost, 1);
        Observer.Observe('Count Host', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountHost));
        Clear(Q);
        Q.SetRange(CountLine, 1);
        Observer.Observe('Count Line', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountLine));
        Observer.Expect('Count A', 'A Key: 1 / A Key');
        Observer.Expect('Exist A', 'timestamp: Yes / timestamp');
        Observer.Expect('Count B', 'B Five: 1 / B Five');
        Observer.Expect('Exist B', 'timestamp: Yes / timestamp');
        Observer.Expect('Count C', 'C Twenty: 1 / C Twenty');
        Observer.Expect('Exist C', 'timestamp: Yes / timestamp');
        Observer.Expect('Count D', 'D Six Caption: 1 / D Six Caption');
        Observer.Expect('Exist D', 'timestamp: Yes / timestamp');
        Observer.Expect('Count E', 'E Two: 1 / E Two');
        Observer.Expect('Exist E', 'timestamp: Yes / timestamp');
        Observer.Expect('Not Exist A', 'timestamp: Yes / timestamp');
        Observer.Expect('Count Host', 'No.: 1 / No.');
        Observer.Expect('Count Line', 'Line No.: 1 / Line No.');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_InnerJoinedGrandchild_FilterElements_Totals()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Third Inner Filter";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(SumDecimal, 1);
        Observer.Observe('Sum Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(SumDecimal));
        Clear(Q);
        Q.SetRange(MinusSum, 1);
        Observer.Observe('Minus Sum', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinusSum));
        Clear(Q);
        Q.SetRange(SumInteger, 1);
        Observer.Observe('Sum Integer', Q.GetFilters() + ' / ' + Q.ColumnCaption(SumInteger));
        Clear(Q);
        Q.SetRange(AverageDecimal, 1);
        Observer.Observe('Average Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(AverageDecimal));
        Clear(Q);
        Q.SetRange(MinDecimal, 1);
        Observer.Observe('Min Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinDecimal));
        Clear(Q);
        Q.SetRange(MaxDecimal, 1);
        Observer.Observe('Max Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(MaxDecimal));
        Clear(Q);
        Q.SetRange(MinDate, DMY2Date(2, 1, 2026));
        Observer.Observe('Min Date', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinDate));
        Clear(Q);
        Q.SetRange(MaxInteger, 1);
        Observer.Observe('Max Integer', Q.GetFilters() + ' / ' + Q.ColumnCaption(MaxInteger));
        Observer.Expect('Sum Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Minus Sum', 'A Amount: 1 / A Amount');
        Observer.Expect('Sum Integer', 'A Quantity: 1 / A Quantity');
        Observer.Expect('Average Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Min Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Max Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Min Date', 'A Date: 01/02/26 / A Date');
        Observer.Expect('Max Integer', 'A Quantity: 1 / A Quantity');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_InnerJoinedGrandchild_FilterElements_Lookup()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Third Inner Filter";
        OneGuid: Guid;
    begin
        Initialize();
        Evaluate(OneGuid, '{00000000-0000-0000-0000-000000000001}');
        Clear(Q);
        Q.SetRange(LookupOne, 'X');
        Observer.Observe('Lookup One', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupOne));
        Clear(Q);
        Q.SetRange(LookupKey, 1);
        Observer.Observe('Lookup Key', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupKey));
        Clear(Q);
        Q.SetRange(LookupCaptioned, 'X');
        Observer.Observe('Lookup Captioned', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupCaptioned));
        Clear(Q);
        Q.SetRange(LookupClass, 'X');
        Observer.Observe('Lookup Class', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClass));
        Clear(Q);
        Q.SetRange(LookupClassOnly, 'X');
        Observer.Observe('Lookup Class Only', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClassOnly));
        Clear(Q);
        Q.SetRange(LookupClassArea, 'X');
        Observer.Observe('Lookup Class Area', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClassArea));
        Clear(Q);
        Q.SetRange(LookupClassEvent, 'X');
        Observer.Observe('Lookup Class Event', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClassEvent));
        Clear(Q);
        Q.SetRange(LookupClassCode, 'X');
        Observer.Observe('Lookup Class Code', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupClassCode));
        Clear(Q);
        Q.SetRange(LookupCode, 'X');
        Observer.Observe('Lookup Code', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupCode));
        Clear(Q);
        Q.SetRange(LookupText, 'X');
        Observer.Observe('Lookup Text', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupText));
        Clear(Q);
        Q.SetRange(LookupInteger, 1);
        Observer.Observe('Lookup Integer', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupInteger));
        Clear(Q);
        Q.SetRange(LookupBigInteger, 1);
        Observer.Observe('Lookup BigInteger', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupBigInteger));
        Clear(Q);
        Q.SetRange(LookupDecimal, 1);
        Observer.Observe('Lookup Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupDecimal));
        Clear(Q);
        Q.SetRange(LookupBoolean, true);
        Observer.Observe('Lookup Boolean', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupBoolean));
        Clear(Q);
        Q.SetRange(LookupDate, DMY2Date(2, 1, 2026));
        Observer.Observe('Lookup Date', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupDate));
        Clear(Q);
        Q.SetRange(LookupTime, 100000T);
        Observer.Observe('Lookup Time', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupTime));
        Clear(Q);
        Q.SetRange(LookupDateTime, CreateDateTime(DMY2Date(2, 1, 2026), 100000T));
        Observer.Observe('Lookup DateTime', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupDateTime));
        Clear(Q);
        Q.SetRange(LookupDuration, 3600000);
        Observer.Observe('Lookup Duration', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupDuration));
        Clear(Q);
        Q.SetRange(LookupGuid, OneGuid);
        Observer.Observe('Lookup Guid', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupGuid));
        Clear(Q);
        Q.SetRange(LookupOption, 1);
        Observer.Observe('Lookup Option', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupOption));
        Clear(Q);
        Q.SetRange(LookupEnum, Enum::"ALT Color"::Red);
        Observer.Observe('Lookup Enum', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupEnum));
        Observer.Expect('Lookup One', 'A One: X / A One');
        Observer.Expect('Lookup Key', 'A Key: 1 / A Key');
        Observer.Expect('Lookup Captioned', 'A Field Caption: X / A Field Caption');
        Observer.Expect('Lookup Class', 'A Class Caption: X / A Class Caption');
        Observer.Expect('Lookup Class Only', 'A Class Only: X / A Class Only');
        Observer.Expect('Lookup Class Area', 'A Area Caption: X / A Area Caption');
        Observer.Expect('Lookup Class Event', 'A Event Caption: X / A Event Caption');
        Observer.Expect('Lookup Class Code', 'A Code Caption: X / A Code Caption');
        Observer.Expect('Lookup Code', 'A Code: X / A Code');
        Observer.Expect('Lookup Text', 'A Text: X / A Text');
        Observer.Expect('Lookup Integer', 'A Integer: 1 / A Integer');
        Observer.Expect('Lookup BigInteger', 'A BigInteger: 1 / A BigInteger');
        Observer.Expect('Lookup Decimal', 'A Decimal: 1 / A Decimal');
        Observer.Expect('Lookup Boolean', 'A Boolean: Yes / A Boolean');
        Observer.Expect('Lookup Date', 'A Date: 01/02/26 / A Date');
        Observer.Expect('Lookup Time', 'A Time: 10:00:00 AM / A Time');
        Observer.Expect('Lookup DateTime', 'A DateTime: 01/02/26 10:00 AM / A DateTime');
        Observer.Expect('Lookup Duration', 'A Duration: 1 hour / A Duration');
        Observer.Expect('Lookup Guid', 'A Guid: {00000000-0000-0000-0000-000000000001} / A Guid');
        Observer.Expect('Lookup Option', 'A Option: Y / A Option');
        Observer.Expect('Lookup Enum', 'A Enum: Red / A Enum');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_InnerJoinedGrandchild_FilterElements_CaptionsAndConditions()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Third Inner Filter";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(CaptCount, 1);
        Observer.Observe('Capt Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptCount));
        Clear(Q);
        Q.SetRange(CaptExist, true);
        Observer.Observe('Capt Exist', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptExist));
        Clear(Q);
        Q.SetRange(CaptSum, 1);
        Observer.Observe('Capt Sum', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptSum));
        Clear(Q);
        Q.SetRange(CaptLookup, 'X');
        Observer.Observe('Capt Lookup', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptLookup));
        Clear(Q);
        Q.SetRange(AllCount, 1);
        Observer.Observe('All Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(AllCount));
        Clear(Q);
        Q.SetRange(AllExist, true);
        Observer.Observe('All Exist', Q.GetFilters() + ' / ' + Q.ColumnCaption(AllExist));
        Clear(Q);
        Q.SetRange(AllSum, 1);
        Observer.Observe('All Sum', Q.GetFilters() + ' / ' + Q.ColumnCaption(AllSum));
        Clear(Q);
        Q.SetRange(TwoCount, 1);
        Observer.Observe('Two Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(TwoCount));
        Clear(Q);
        Q.SetRange(TwoExist, true);
        Observer.Observe('Two Exist', Q.GetFilters() + ' / ' + Q.ColumnCaption(TwoExist));
        Clear(Q);
        Q.SetRange(DateSum, 1);
        Observer.Observe('Date Sum', Q.GetFilters() + ' / ' + Q.ColumnCaption(DateSum));
        Clear(Q);
        Q.SetRange(ExtLookup, 'X');
        Observer.Observe('Ext Lookup', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExtLookup));
        Clear(Q);
        Q.SetRange(ExtCount, 1);
        Observer.Observe('Ext Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExtCount));
        Clear(Q);
        Q.SetRange(ExtText, 'X');
        Observer.Observe('Ext Text', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExtText));
        Observer.Expect('Capt Count', 'A Key: 1 / A Key');
        Observer.Expect('Capt Exist', 'timestamp: Yes / timestamp');
        Observer.Expect('Capt Sum', 'A Amount: 1 / A Amount');
        Observer.Expect('Capt Lookup', 'A Text: X / A Text');
        Observer.Expect('All Count', 'A Key: 1 / A Key');
        Observer.Expect('All Exist', 'timestamp: Yes / timestamp');
        Observer.Expect('All Sum', 'A Amount: 1 / A Amount');
        Observer.Expect('Two Count', 'A Key: 1 / A Key');
        Observer.Expect('Two Exist', 'timestamp: Yes / timestamp');
        Observer.Expect('Date Sum', 'A Amount: 1 / A Amount');
        Observer.Expect('Ext Lookup', 'A Ext Field: X / A Ext Field');
        Observer.Expect('Ext Count', 'B Five: 1 / B Five');
        Observer.Expect('Ext Text', 'A Text: X / A Text');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_RightOuterJoinedGrandchild_Columns()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Third Right Column";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(CountA, 1);
        Observer.Observe('Count A', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountA));
        Clear(Q);
        Q.SetRange(CountB, 1);
        Observer.Observe('Count B', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountB));
        Clear(Q);
        Q.SetRange(ExistA, true);
        Observer.Observe('Exist A', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistA));
        Clear(Q);
        Q.SetRange(LookupText, 'X');
        Observer.Observe('Lookup Text', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupText));
        Clear(Q);
        Q.SetRange(LookupCaptioned, 'X');
        Observer.Observe('Lookup Captioned', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupCaptioned));
        Clear(Q);
        Q.SetRange(SumDecimal, 1);
        Observer.Observe('Sum Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(SumDecimal));
        Clear(Q);
        Q.SetRange(MinDecimal, 1);
        Observer.Observe('Min Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinDecimal));
        Clear(Q);
        Q.SetRange(CaptCount, 1);
        Observer.Observe('Capt Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptCount));
        Clear(Q);
        Q.SetRange(CaptLookup, 'X');
        Observer.Observe('Capt Lookup', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptLookup));
        Observer.Expect('Count A', 'A Key: 1 / A Key');
        Observer.Expect('Count B', 'B Five: 1 / B Five');
        Observer.Expect('Exist A', 'timestamp: Yes / timestamp');
        Observer.Expect('Lookup Text', 'A Text: X / A Text');
        Observer.Expect('Lookup Captioned', 'A Field Caption: X / A Field Caption');
        Observer.Expect('Sum Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Min Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Capt Count', 'A Key: 1 / A Key');
        Observer.Expect('Capt Lookup', 'A Text: X / A Text');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_InnerJoinedFourthLevel_Columns()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Fourth Inner Column";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(CountA, 1);
        Observer.Observe('Count A', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountA));
        Clear(Q);
        Q.SetRange(CountB, 1);
        Observer.Observe('Count B', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountB));
        Clear(Q);
        Q.SetRange(ExistA, true);
        Observer.Observe('Exist A', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistA));
        Clear(Q);
        Q.SetRange(LookupText, 'X');
        Observer.Observe('Lookup Text', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupText));
        Clear(Q);
        Q.SetRange(LookupCaptioned, 'X');
        Observer.Observe('Lookup Captioned', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupCaptioned));
        Clear(Q);
        Q.SetRange(SumDecimal, 1);
        Observer.Observe('Sum Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(SumDecimal));
        Clear(Q);
        Q.SetRange(MinDecimal, 1);
        Observer.Observe('Min Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinDecimal));
        Clear(Q);
        Q.SetRange(CaptCount, 1);
        Observer.Observe('Capt Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptCount));
        Clear(Q);
        Q.SetRange(CaptLookup, 'X');
        Observer.Observe('Capt Lookup', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptLookup));
        Observer.Expect('Count A', 'A Key: 1 / A Key');
        Observer.Expect('Count B', 'B Five: 1 / B Five');
        Observer.Expect('Exist A', 'timestamp: Yes / timestamp');
        Observer.Expect('Lookup Text', 'A Text: X / A Text');
        Observer.Expect('Lookup Captioned', 'A Field Caption: X / A Field Caption');
        Observer.Expect('Sum Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Min Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Capt Count', 'A Key: 1 / A Key');
        Observer.Expect('Capt Lookup', 'A Text: X / A Text');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_LeftOuterJoinedFourthLevel_Columns()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Fourth Outer Column";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(CountA, 1);
        Observer.Observe('Count A', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountA));
        Clear(Q);
        Q.SetRange(CountB, 1);
        Observer.Observe('Count B', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountB));
        Clear(Q);
        Q.SetRange(ExistA, true);
        Observer.Observe('Exist A', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistA));
        Clear(Q);
        Q.SetRange(LookupText, 'X');
        Observer.Observe('Lookup Text', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupText));
        Clear(Q);
        Q.SetRange(LookupCaptioned, 'X');
        Observer.Observe('Lookup Captioned', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupCaptioned));
        Clear(Q);
        Q.SetRange(SumDecimal, 1);
        Observer.Observe('Sum Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(SumDecimal));
        Clear(Q);
        Q.SetRange(MinDecimal, 1);
        Observer.Observe('Min Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinDecimal));
        Clear(Q);
        Q.SetRange(CaptCount, 1);
        Observer.Observe('Capt Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptCount));
        Clear(Q);
        Q.SetRange(CaptLookup, 'X');
        Observer.Observe('Capt Lookup', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptLookup));
        Observer.Expect('Count A', 'A Key: 1 / A Key');
        Observer.Expect('Count B', 'B Five: 1 / B Five');
        Observer.Expect('Exist A', 'timestamp: Yes / timestamp');
        Observer.Expect('Lookup Text', 'A Text: X / A Text');
        Observer.Expect('Lookup Captioned', 'A Field Caption: X / A Field Caption');
        Observer.Expect('Sum Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Min Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Capt Count', 'A Key: 1 / A Key');
        Observer.Expect('Capt Lookup', 'A Text: X / A Text');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_DataItemAboveAJoin_Columns()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Host Above";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(CountA, 1);
        Observer.Observe('Count A', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountA));
        Clear(Q);
        Q.SetRange(CountB, 1);
        Observer.Observe('Count B', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountB));
        Clear(Q);
        Q.SetRange(ExistA, true);
        Observer.Observe('Exist A', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistA));
        Clear(Q);
        Q.SetRange(LookupText, 'X');
        Observer.Observe('Lookup Text', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupText));
        Clear(Q);
        Q.SetRange(LookupCaptioned, 'X');
        Observer.Observe('Lookup Captioned', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupCaptioned));
        Clear(Q);
        Q.SetRange(SumDecimal, 1);
        Observer.Observe('Sum Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(SumDecimal));
        Clear(Q);
        Q.SetRange(MinDecimal, 1);
        Observer.Observe('Min Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinDecimal));
        Clear(Q);
        Q.SetRange(CaptCount, 1);
        Observer.Observe('Capt Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptCount));
        Clear(Q);
        Q.SetRange(CaptLookup, 'X');
        Observer.Observe('Capt Lookup', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptLookup));
        Observer.Expect('Count A', 'A Key: 1 / A Key');
        Observer.Expect('Count B', 'B Five: 1 / B Five');
        Observer.Expect('Exist A', 'timestamp: Yes / timestamp');
        Observer.Expect('Lookup Text', 'A Text: X / A Text');
        Observer.Expect('Lookup Captioned', 'A Field Caption: X / A Field Caption');
        Observer.Expect('Sum Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Min Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Capt Count', 'A Key: 1 / A Key');
        Observer.Expect('Capt Lookup', 'A Text: X / A Text');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_ColumnsWithCaption()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Column Caption";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(CountA, 1);
        Observer.Observe('Count A', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountA));
        Clear(Q);
        Q.SetRange(CountB, 1);
        Observer.Observe('Count B', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountB));
        Clear(Q);
        Q.SetRange(ExistA, true);
        Observer.Observe('Exist A', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistA));
        Clear(Q);
        Q.SetRange(LookupText, 'X');
        Observer.Observe('Lookup Text', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupText));
        Clear(Q);
        Q.SetRange(LookupCaptioned, 'X');
        Observer.Observe('Lookup Captioned', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupCaptioned));
        Clear(Q);
        Q.SetRange(SumDecimal, 1);
        Observer.Observe('Sum Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(SumDecimal));
        Clear(Q);
        Q.SetRange(MinDecimal, 1);
        Observer.Observe('Min Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinDecimal));
        Clear(Q);
        Q.SetRange(CaptCount, 1);
        Observer.Observe('Capt Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptCount));
        Clear(Q);
        Q.SetRange(CaptLookup, 'X');
        Observer.Observe('Capt Lookup', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptLookup));
        Observer.Expect('Count A', 'A Key: 1 / A Key');
        Observer.Expect('Count B', 'B Five: 1 / B Five');
        Observer.Expect('Exist A', 'timestamp: Yes / timestamp');
        Observer.Expect('Lookup Text', 'A Text: X / A Text');
        Observer.Expect('Lookup Captioned', 'A Field Caption: X / A Field Caption');
        Observer.Expect('Sum Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Min Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Capt Count', 'A Key: 1 / A Key');
        Observer.Expect('Capt Lookup', 'A Text: X / A Text');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_GrandchildColumnsWithCaption()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Third Column Caption";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(CountA, 1);
        Observer.Observe('Count A', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountA));
        Clear(Q);
        Q.SetRange(CountB, 1);
        Observer.Observe('Count B', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountB));
        Clear(Q);
        Q.SetRange(CountC, 1);
        Observer.Observe('Count C', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountC));
        Clear(Q);
        Q.SetRange(CountD, 1);
        Observer.Observe('Count D', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountD));
        Clear(Q);
        Q.SetRange(CountE, 1);
        Observer.Observe('Count E', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountE));
        Clear(Q);
        Q.SetRange(ExistA, true);
        Observer.Observe('Exist A', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistA));
        Clear(Q);
        Q.SetRange(ExistD, true);
        Observer.Observe('Exist D', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistD));
        Clear(Q);
        Q.SetRange(LookupText, 'X');
        Observer.Observe('Lookup Text', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupText));
        Clear(Q);
        Q.SetRange(LookupCaptioned, 'X');
        Observer.Observe('Lookup Captioned', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupCaptioned));
        Clear(Q);
        Q.SetRange(CaptCount, 1);
        Observer.Observe('Capt Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptCount));
        Clear(Q);
        Q.SetRange(CaptExist, true);
        Observer.Observe('Capt Exist', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptExist));
        Clear(Q);
        Q.SetRange(CaptLookup, 'X');
        Observer.Observe('Capt Lookup', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptLookup));
        Clear(Q);
        Q.SetRange(CountLine, 1);
        Observer.Observe('Count Line', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountLine));
        Clear(Q);
        Q.SetRange(ExtText, 'X');
        Observer.Observe('Ext Text', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExtText));
        Clear(Q);
        Q.SetRange(ExtCount, 1);
        Observer.Observe('Ext Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExtCount));
        Observer.Expect('Count A', 'A Key: 1 / A Key');
        Observer.Expect('Count B', 'B Five: 1 / B Five');
        Observer.Expect('Count C', 'C Twenty: 1 / C Twenty');
        Observer.Expect('Count D', 'D Six Caption: 1 / D Six Caption');
        Observer.Expect('Count E', 'E Two: 1 / E Two');
        Observer.Expect('Exist A', 'timestamp: Yes / timestamp');
        Observer.Expect('Exist D', 'timestamp: Yes / timestamp');
        Observer.Expect('Lookup Text', 'A Text: X / A Text');
        Observer.Expect('Lookup Captioned', 'A Field Caption: X / A Field Caption');
        Observer.Expect('Capt Count', 'A Key: 1 / A Key');
        Observer.Expect('Capt Exist', 'timestamp: Yes / timestamp');
        Observer.Expect('Capt Lookup', 'A Text: X / A Text');
        Observer.Expect('Count Line', 'Line No.: 1 / Line No.');
        Observer.Expect('Ext Text', 'A Text: X / A Text');
        Observer.Expect('Ext Count', 'B Five: 1 / B Five');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_ReverseSignColumns()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Reverse Sign";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(CountA, 1);
        Observer.Observe('Count A', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountA));
        Clear(Q);
        Q.SetRange(CountB, 1);
        Observer.Observe('Count B', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountB));
        Clear(Q);
        Q.SetRange(SumDecimal, 1);
        Observer.Observe('Sum Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(SumDecimal));
        Clear(Q);
        Q.SetRange(AverageDecimal, 1);
        Observer.Observe('Average Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(AverageDecimal));
        Clear(Q);
        Q.SetRange(MinDecimal, 1);
        Observer.Observe('Min Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinDecimal));
        Clear(Q);
        Q.SetRange(MaxDecimal, 1);
        Observer.Observe('Max Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(MaxDecimal));
        Clear(Q);
        Q.SetRange(CaptCount, 1);
        Observer.Observe('Capt Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptCount));
        Clear(Q);
        Q.SetRange(CaptSum, 1);
        Observer.Observe('Capt Sum', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptSum));
        Observer.Expect('Count A', 'A Key: 1 / A Key');
        Observer.Expect('Count B', 'B Five: 1 / B Five');
        Observer.Expect('Sum Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Average Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Min Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Max Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Capt Count', 'A Key: 1 / A Key');
        Observer.Expect('Capt Sum', 'A Amount: 1 / A Amount');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_MethodColumns()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Method";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(CountA, 1);
        Observer.Observe('Count A', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountA));
        Clear(Q);
        Q.SetRange(CountB, 1);
        Observer.Observe('Count B', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountB));
        Clear(Q);
        Q.SetRange(SumDecimal, 1);
        Observer.Observe('Sum Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(SumDecimal));
        Clear(Q);
        Q.SetRange(AverageDecimal, 1);
        Observer.Observe('Average Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(AverageDecimal));
        Clear(Q);
        Q.SetRange(MinDecimal, 1);
        Observer.Observe('Min Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinDecimal));
        Clear(Q);
        Q.SetRange(MaxDecimal, 1);
        Observer.Observe('Max Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(MaxDecimal));
        Clear(Q);
        Q.SetRange(CaptCount, 1);
        Observer.Observe('Capt Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptCount));
        Clear(Q);
        Q.SetRange(CaptSum, 1);
        Observer.Observe('Capt Sum', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptSum));
        Clear(Q);
        Q.SetRange(MinDate, 2026);
        Observer.Observe('Min Date', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinDate));
        Observer.Expect('Count A', 'CountA: 1 / CountA');
        Observer.Expect('Count B', 'CountB: 1 / CountB');
        Observer.Expect('Sum Decimal', 'SumDecimal: 1 / SumDecimal');
        Observer.Expect('Average Decimal', 'AverageDecimal: 1 / AverageDecimal');
        Observer.Expect('Min Decimal', 'MinDecimal: 1 / MinDecimal');
        Observer.Expect('Max Decimal', 'MaxDecimal: 1 / MaxDecimal');
        Observer.Expect('Capt Count', 'CaptCount: 1 / CaptCount');
        Observer.Expect('Capt Sum', 'CaptSum: 1 / CaptSum');
        Observer.Expect('Min Date', 'MinDate: 2026 / MinDate');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_MethodColumnsWithCaption()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Method Caption";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(CountA, 1);
        Observer.Observe('Count A', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountA));
        Clear(Q);
        Q.SetRange(CountB, 1);
        Observer.Observe('Count B', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountB));
        Clear(Q);
        Q.SetRange(SumDecimal, 1);
        Observer.Observe('Sum Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(SumDecimal));
        Clear(Q);
        Q.SetRange(AverageDecimal, 1);
        Observer.Observe('Average Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(AverageDecimal));
        Clear(Q);
        Q.SetRange(MinDecimal, 1);
        Observer.Observe('Min Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinDecimal));
        Clear(Q);
        Q.SetRange(MaxDecimal, 1);
        Observer.Observe('Max Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(MaxDecimal));
        Clear(Q);
        Q.SetRange(CaptCount, 1);
        Observer.Observe('Capt Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptCount));
        Clear(Q);
        Q.SetRange(CaptSum, 1);
        Observer.Observe('Capt Sum', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptSum));
        Clear(Q);
        Q.SetRange(MinDate, 2026);
        Observer.Observe('Min Date', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinDate));
        Observer.Expect('Count A', 'CountA: 1 / CountA');
        Observer.Expect('Count B', 'CountB: 1 / CountB');
        Observer.Expect('Sum Decimal', 'SumDecimal: 1 / SumDecimal');
        Observer.Expect('Average Decimal', 'AverageDecimal: 1 / AverageDecimal');
        Observer.Expect('Min Decimal', 'MinDecimal: 1 / MinDecimal');
        Observer.Expect('Max Decimal', 'MaxDecimal: 1 / MaxDecimal');
        Observer.Expect('Capt Count', 'CaptCount: 1 / CaptCount');
        Observer.Expect('Capt Sum', 'CaptSum: 1 / CaptSum');
        Observer.Expect('Min Date', 'MinDate: 2026 / MinDate');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_ColumnsWithColumnFilter()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Column Filter";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(CountA, 1);
        Observer.Observe('Count A', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountA));
        Clear(Q);
        Q.SetRange(LookupInteger, 1);
        Observer.Observe('Lookup Integer', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupInteger));
        Observer.Expect('Count A', 'A Key: 1, A Integer: >0 / A Key');
        Observer.Expect('Lookup Integer', 'A Key: >0, A Integer: 1 / A Integer');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_ColumnsBesideDataItemTableFilter()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Table Filter";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(CountA, 1);
        Observer.Observe('Count A', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountA));
        Clear(Q);
        Q.SetRange(CountB, 1);
        Observer.Observe('Count B', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountB));
        Clear(Q);
        Q.SetRange(ExistA, true);
        Observer.Observe('Exist A', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistA));
        Clear(Q);
        Q.SetRange(LookupText, 'X');
        Observer.Observe('Lookup Text', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupText));
        Clear(Q);
        Q.SetRange(LookupCaptioned, 'X');
        Observer.Observe('Lookup Captioned', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupCaptioned));
        Clear(Q);
        Q.SetRange(SumDecimal, 1);
        Observer.Observe('Sum Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(SumDecimal));
        Clear(Q);
        Q.SetRange(MinDecimal, 1);
        Observer.Observe('Min Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinDecimal));
        Clear(Q);
        Q.SetRange(CaptCount, 1);
        Observer.Observe('Capt Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptCount));
        Clear(Q);
        Q.SetRange(CaptLookup, 'X');
        Observer.Observe('Capt Lookup', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptLookup));
        Observer.Expect('Count A', 'A Key: 1 / A Key');
        Observer.Expect('Count B', 'B Five: 1 / B Five');
        Observer.Expect('Exist A', 'timestamp: Yes / timestamp');
        Observer.Expect('Lookup Text', 'A Text: X / A Text');
        Observer.Expect('Lookup Captioned', 'A Field Caption: X / A Field Caption');
        Observer.Expect('Sum Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Min Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Capt Count', 'A Key: 1 / A Key');
        Observer.Expect('Capt Lookup', 'A Text: X / A Text');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_CrossJoinedChild_Columns()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Child Cross Column";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(CountA, 1);
        Observer.Observe('Count A', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountA));
        Clear(Q);
        Q.SetRange(CountB, 1);
        Observer.Observe('Count B', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountB));
        Clear(Q);
        Q.SetRange(ExistA, true);
        Observer.Observe('Exist A', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistA));
        Clear(Q);
        Q.SetRange(LookupText, 'X');
        Observer.Observe('Lookup Text', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupText));
        Clear(Q);
        Q.SetRange(LookupCaptioned, 'X');
        Observer.Observe('Lookup Captioned', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupCaptioned));
        Clear(Q);
        Q.SetRange(SumDecimal, 1);
        Observer.Observe('Sum Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(SumDecimal));
        Clear(Q);
        Q.SetRange(MinDecimal, 1);
        Observer.Observe('Min Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinDecimal));
        Clear(Q);
        Q.SetRange(CaptCount, 1);
        Observer.Observe('Capt Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptCount));
        Clear(Q);
        Q.SetRange(CaptLookup, 'X');
        Observer.Observe('Capt Lookup', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptLookup));
        Observer.Expect('Count A', 'A Key: 1 / A Key');
        Observer.Expect('Count B', 'B Five: 1 / B Five');
        Observer.Expect('Exist A', 'timestamp: Yes / timestamp');
        Observer.Expect('Lookup Text', 'A Text: X / A Text');
        Observer.Expect('Lookup Captioned', 'A Field Caption: X / A Field Caption');
        Observer.Expect('Sum Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Min Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Capt Count', 'A Key: 1 / A Key');
        Observer.Expect('Capt Lookup', 'A Text: X / A Text');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_FullOuterJoinedGrandchild_Columns()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Third Full Column";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(CountA, 1);
        Observer.Observe('Count A', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountA));
        Clear(Q);
        Q.SetRange(CountB, 1);
        Observer.Observe('Count B', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountB));
        Clear(Q);
        Q.SetRange(ExistA, true);
        Observer.Observe('Exist A', Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistA));
        Clear(Q);
        Q.SetRange(LookupText, 'X');
        Observer.Observe('Lookup Text', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupText));
        Clear(Q);
        Q.SetRange(LookupCaptioned, 'X');
        Observer.Observe('Lookup Captioned', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupCaptioned));
        Clear(Q);
        Q.SetRange(SumDecimal, 1);
        Observer.Observe('Sum Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(SumDecimal));
        Clear(Q);
        Q.SetRange(MinDecimal, 1);
        Observer.Observe('Min Decimal', Q.GetFilters() + ' / ' + Q.ColumnCaption(MinDecimal));
        Clear(Q);
        Q.SetRange(CaptCount, 1);
        Observer.Observe('Capt Count', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptCount));
        Clear(Q);
        Q.SetRange(CaptLookup, 'X');
        Observer.Observe('Capt Lookup', Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptLookup));
        Observer.Expect('Count A', 'A Key: 1 / A Key');
        Observer.Expect('Count B', 'B Five: 1 / B Five');
        Observer.Expect('Exist A', 'timestamp: Yes / timestamp');
        Observer.Expect('Lookup Text', 'A Text: X / A Text');
        Observer.Expect('Lookup Captioned', 'A Field Caption: X / A Field Caption');
        Observer.Expect('Sum Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Min Decimal', 'A Amount: 1 / A Amount');
        Observer.Expect('Capt Count', 'A Key: 1 / A Key');
        Observer.Expect('Capt Lookup', 'A Text: X / A Text');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_CaptionForms()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Caption Texts";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(LookupEmptyCaption, 'X');
        Observer.Observe('Lookup Empty Caption', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupEmptyCaption));
        Clear(Q);
        Q.SetRange(LookupTwoCaptions, 'X');
        Observer.Observe('Lookup Two Captions', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupTwoCaptions));
        Clear(Q);
        Q.SetRange(LookupModified, 'X');
        Observer.Observe('Lookup Modified', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupModified));
        Clear(Q);
        Q.SetRange(LookupFlow, 1);
        Observer.Observe('Lookup Flow', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupFlow));
        Observer.Expect('Lookup Empty Caption', ': X / ');
        Observer.Expect('Lookup Two Captions', 'A English Caption: X / A English Caption');
        Observer.Expect('Lookup Modified', 'A After Modify: X / A After Modify');
        Observer.Expect('Lookup Flow', 'A Flow: 1 / A Flow');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_SystemFieldSources()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN System Fields";
        OneGuid: Guid;
    begin
        Initialize();
        Evaluate(OneGuid, '{00000000-0000-0000-0000-000000000001}');
        Clear(Q);
        Q.SetRange(SysSystemId, OneGuid);
        Observer.Observe('Sys System Id', Q.GetFilters() + ' / ' + Q.ColumnCaption(SysSystemId));
        Clear(Q);
        Q.SetRange(SysCreatedAt, CreateDateTime(DMY2Date(2, 1, 2026), 100000T));
        Observer.Observe('Sys Created At', Q.GetFilters() + ' / ' + Q.ColumnCaption(SysCreatedAt));
        Clear(Q);
        Q.SetRange(SysCreatedBy, OneGuid);
        Observer.Observe('Sys Created By', Q.GetFilters() + ' / ' + Q.ColumnCaption(SysCreatedBy));
        Clear(Q);
        Q.SetRange(SysModifiedAt, CreateDateTime(DMY2Date(2, 1, 2026), 100000T));
        Observer.Observe('Sys Modified At', Q.GetFilters() + ' / ' + Q.ColumnCaption(SysModifiedAt));
        Clear(Q);
        Q.SetRange(SysModifiedBy, OneGuid);
        Observer.Observe('Sys Modified By', Q.GetFilters() + ' / ' + Q.ColumnCaption(SysModifiedBy));
        Clear(Q);
        Q.SetRange(SysRowVersion, 1);
        Observer.Observe('Sys Row Version', Q.GetFilters() + ' / ' + Q.ColumnCaption(SysRowVersion));
        Observer.Expect('Sys System Id', 'System ID: {00000000-0000-0000-0000-000000000001} / System ID');
        Observer.Expect('Sys Created At', 'Created At: 01/02/26 10:00 AM / Created At');
        Observer.Expect('Sys Created By', 'Created By: {00000000-0000-0000-0000-000000000001} / Created By');
        Observer.Expect('Sys Modified At', 'Modified At: 01/02/26 10:00 AM / Modified At');
        Observer.Expect('Sys Modified By', 'Modified By: {00000000-0000-0000-0000-000000000001} / Modified By');
        Observer.Expect('Sys Row Version', 'timestamp: 1 / timestamp');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_MicrosoftTableSources()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Microsoft Tables";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(CountSalesLine, 1);
        Observer.Observe('Count Sales Line', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountSalesLine));
        Clear(Q);
        Q.SetRange(LookupCustomer, 'X');
        Observer.Observe('Lookup Customer', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupCustomer));
        Clear(Q);
        Q.SetRange(CountUser, 1);
        Observer.Observe('Count User', Q.GetFilters() + ' / ' + Q.ColumnCaption(CountUser));
        Clear(Q);
        Q.SetRange(LookupUser, 'X');
        Observer.Observe('Lookup User', Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupUser));
        Observer.Expect('Count Sales Line', 'Document Type: 1 / Document Type');
        Observer.Expect('Lookup Customer', 'Name: X / Name');
        Observer.Expect('Count User', 'User Security ID: 1 / User Security ID');
        Observer.Expect('Lookup User', 'User Name: X / User Name');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_NormalField_CaptionAndMethodColumns_Control()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Control";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(KeyField, 1);
        Observer.Observe('KeyField', Q.GetFilters() + ' / ' + Q.ColumnCaption(KeyField));
        Clear(Q);
        Q.SetRange(Captioned, 'X');
        Observer.Observe('Captioned', Q.GetFilters() + ' / ' + Q.ColumnCaption(Captioned));
        Clear(Q);
        Q.SetRange(ClassField, 'X');
        Observer.Observe('ClassField', Q.GetFilters() + ' / ' + Q.ColumnCaption(ClassField));
        Clear(Q);
        Q.SetRange(ClassOnly, 'X');
        Observer.Observe('ClassOnly', Q.GetFilters() + ' / ' + Q.ColumnCaption(ClassOnly));
        Clear(Q);
        Q.SetRange(ClassArea, 'X');
        Observer.Observe('ClassArea', Q.GetFilters() + ' / ' + Q.ColumnCaption(ClassArea));
        Clear(Q);
        Q.SetRange(ClassEvent, 'X');
        Observer.Observe('ClassEvent', Q.GetFilters() + ' / ' + Q.ColumnCaption(ClassEvent));
        Clear(Q);
        Q.SetRange(ClassCode, 'X');
        Observer.Observe('ClassCode', Q.GetFilters() + ' / ' + Q.ColumnCaption(ClassCode));
        Clear(Q);
        Q.SetRange(OneCaption, 'X');
        Observer.Observe('OneCaption', Q.GetFilters() + ' / ' + Q.ColumnCaption(OneCaption));
        Clear(Q);
        Q.SetRange(TextCaption, 'X');
        Observer.Observe('TextCaption', Q.GetFilters() + ' / ' + Q.ColumnCaption(TextCaption));
        Clear(Q);
        Q.SetRange(Amount, 1);
        Observer.Observe('Amount', Q.GetFilters() + ' / ' + Q.ColumnCaption(Amount));
        Clear(Q);
        Q.SetRange(AmountCaption, 1);
        Observer.Observe('AmountCaption', Q.GetFilters() + ' / ' + Q.ColumnCaption(AmountCaption));
        Clear(Q);
        Q.SetRange(Number, 1);
        Observer.Observe('Number', Q.GetFilters() + ' / ' + Q.ColumnCaption(Number));
        Observer.Expect('KeyField', 'A Key: 1 / A Key');
        Observer.Expect('Captioned', 'A Field Caption: X / A Field Caption');
        Observer.Expect('ClassField', 'A Class Caption: X / A Class Caption');
        Observer.Expect('ClassOnly', 'A Class Only: X / A Class Only');
        Observer.Expect('ClassArea', 'A Area Caption: X / A Area Caption');
        Observer.Expect('ClassEvent', 'A Event Caption: X / A Event Caption');
        Observer.Expect('ClassCode', 'A Code Caption: X / A Code Caption');
        Observer.Expect('OneCaption', 'Column Caption: X / Column Caption');
        Observer.Expect('TextCaption', 'Filter Caption: X / Filter Caption');
        Observer.Expect('Amount', 'Amount: 1 / Amount');
        Observer.Expect('AmountCaption', 'Sum Caption: 1 / Sum Caption');
        Observer.Expect('Number', 'Count Caption: 1 / Count Caption');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_SeveralColumns_ListsInDeclarationOrder()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN One Item Column";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(HostNo, 'X');
        Q.SetRange(CountA, 1);
        Q.SetRange(ExistA, true);
        Q.SetRange(LookupText, 'X');
        Observer.Observe('declaration order', Q.GetFilters());
        Clear(Q);
        Q.SetRange(LookupText, 'X');
        Q.SetRange(ExistA, true);
        Q.SetRange(CountA, 1);
        Q.SetRange(HostNo, 'X');
        Observer.Observe('reverse order', Q.GetFilters());
        Clear(Q);
        Q.SetRange(CaptCount, 2);
        Q.SetRange(CountA, 1);
        Observer.Observe('two over one table', Q.GetFilters());
        Clear(Q);
        Q.SetRange(CountA, 1);
        Q.SetRange(LookupText, 'X');
        Q.SetRange(CountA, 3);
        Observer.Observe('set again', Q.GetFilters());
        Clear(Q);
        Q.SetRange(CountA, 1, 5);
        Q.SetRange(HostNo, 'X');
        Observer.Observe('two values', Q.GetFilters());
        Observer.Expect('declaration order', 'No.: X, A Key: 1, timestamp: Yes, A Text: X');
        Observer.Expect('reverse order', 'No.: X, A Key: 1, timestamp: Yes, A Text: X');
        Observer.Expect('two over one table', 'A Key: 1, A Key: 2');
        Observer.Expect('set again', 'A Key: 3, A Text: X');
        Observer.Expect('two values', 'No.: X, A Key: 1..5');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_SeveralGrandchildColumns_ListsInDeclarationOrder()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Third Outer Column";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(HostNo, 'X');
        Q.SetRange(CountA, 1);
        Q.SetRange(ExistA, true);
        Q.SetRange(LookupText, 'X');
        Observer.Observe('declaration order', Q.GetFilters());
        Clear(Q);
        Q.SetRange(LookupText, 'X');
        Q.SetRange(ExistA, true);
        Q.SetRange(CountA, 1);
        Q.SetRange(HostNo, 'X');
        Observer.Observe('reverse order', Q.GetFilters());
        Clear(Q);
        Q.SetRange(CaptCount, 2);
        Q.SetRange(CountA, 1);
        Observer.Observe('two over one table', Q.GetFilters());
        Clear(Q);
        Q.SetRange(CountA, 1);
        Q.SetRange(LookupText, 'X');
        Q.SetRange(CountA, 3);
        Observer.Observe('set again', Q.GetFilters());
        Clear(Q);
        Q.SetRange(CountA, 1, 5);
        Q.SetRange(HostNo, 'X');
        Observer.Observe('two values', Q.GetFilters());
        Observer.Expect('declaration order', 'No.: X, A Key: 1, timestamp: Yes, A Text: X');
        Observer.Expect('reverse order', 'No.: X, A Key: 1, timestamp: Yes, A Text: X');
        Observer.Expect('two over one table', 'A Key: 1, A Key: 2');
        Observer.Expect('set again', 'A Key: 3, A Text: X');
        Observer.Expect('two values', 'No.: X, A Key: 1..5');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_SeveralFilterElements_Order()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN One Item Filter";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(CountA, 1);
        Q.SetRange(HostNo, 'X');
        Observer.Observe('element, first column', Q.GetFilters());
        Clear(Q);
        Q.SetRange(HostNo, 'X');
        Q.SetRange(CountA, 1);
        Observer.Observe('first column, element', Q.GetFilters());
        Clear(Q);
        Q.SetRange(CountA, 1);
        Q.SetRange(LookupText, 'X');
        Observer.Observe('two elements', Q.GetFilters());
        Clear(Q);
        Q.SetRange(LookupText, 'X');
        Q.SetRange(CountA, 1);
        Observer.Observe('two elements reversed', Q.GetFilters());
        Clear(Q);
        Q.SetRange(CountA, 1);
        Q.SetRange(CaptCount, 2);
        Observer.Observe('two elements over one table', Q.GetFilters());
        Clear(Q);
        Q.SetRange(CaptCount, 2);
        Q.SetRange(CountA, 1);
        Observer.Observe('the same two reversed', Q.GetFilters());
        Observer.Expect('element, first column', 'A Key: 1, No.: X');
        Observer.Expect('first column, element', 'No.: X, A Key: 1');
        Observer.Expect('two elements', 'A Key: 1, A Text: X');
        Observer.Expect('two elements reversed', 'A Text: X, A Key: 1');
        Observer.Expect('two elements over one table', 'A Key: 1, A Key: 2');
        Observer.Expect('the same two reversed', 'A Key: 2, A Key: 1');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_SeveralGrandchildFilterElements_Order()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Third Outer Filter";
    begin
        Initialize();
        Clear(Q);
        Q.SetRange(CountA, 1);
        Q.SetRange(HostNo, 'X');
        Observer.Observe('element, first column', Q.GetFilters());
        Clear(Q);
        Q.SetRange(HostNo, 'X');
        Q.SetRange(CountA, 1);
        Observer.Observe('first column, element', Q.GetFilters());
        Clear(Q);
        Q.SetRange(CountA, 1);
        Q.SetRange(LookupText, 'X');
        Observer.Observe('two elements', Q.GetFilters());
        Clear(Q);
        Q.SetRange(LookupText, 'X');
        Q.SetRange(CountA, 1);
        Observer.Observe('two elements reversed', Q.GetFilters());
        Clear(Q);
        Q.SetRange(CountA, 1);
        Q.SetRange(CaptCount, 2);
        Observer.Observe('two elements over one table', Q.GetFilters());
        Clear(Q);
        Q.SetRange(CaptCount, 2);
        Q.SetRange(CountA, 1);
        Observer.Observe('the same two reversed', Q.GetFilters());
        Observer.Expect('element, first column', 'A Key: 1, No.: X');
        Observer.Expect('first column, element', 'A Key: 1, No.: X');
        Observer.Expect('two elements', 'A Key: 1, A Text: X');
        Observer.Expect('two elements reversed', 'A Text: X, A Key: 1');
        Observer.Expect('two elements over one table', 'A Key: 1, A Key: 2');
        Observer.Expect('the same two reversed', 'A Key: 2, A Key: 1');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_OpenReadClose_KeepsTheName()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Child Outer Column";
    begin
        Initialize();
        SeedNames();
        Q.SetRange(CountB, 2);
        Q.SetRange(LookupCaptioned, 'Found');
        Q.Open();
        Observer.Observe('after Open', Q.GetFilters());
        while Q.Read() do
            Observer.Observe('row', Format(Q.LineNo) + '/' + Q.HostNo + '/' + Format(Q.CountB) + '/' + Q.LookupCaptioned + ' ' + Q.GetFilters() + ' / ' + Q.ColumnCaption(CountB));
        Q.Close();
        Observer.Observe('after Close', Q.GetFilters());
        Q.SetRange(CountB);
        Observer.Observe('one filter removed', Q.GetFilters());
        Clear(Q);
        Observer.Observe('after Clear', Q.GetFilters() + '/ ' + Q.ColumnCaption(CountB));
        Observer.Expect('after Open', 'B Five: 2, A Field Caption: Found');
        Observer.Expect('row', '1/H1/2/Found B Five: 2, A Field Caption: Found / B Five');
        Observer.Expect('after Close', 'B Five: 2, A Field Caption: Found');
        Observer.Expect('one filter removed', 'A Field Caption: Found');
        Observer.Expect('after Clear', '/ B Five');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_GermanLanguage_KeepsTheName()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN One Item Column";
        Language: Integer;
        Names: Text;
    begin
        Initialize();
        Language := GlobalLanguage();
        GlobalLanguage(1031);
        Q.SetRange(CountA, 1);
        Q.SetRange(ExistA, true);
        Q.SetRange(LookupCaptioned, 'X');
        Names := Q.GetFilters() + ' / ' + Q.ColumnCaption(ExistA);
        GlobalLanguage(Language);
        Observer.Observe('1031', Names);
        Observer.Expect('1031', 'A Key: 1, timestamp: Ja, A Field Caption: X / timestamp');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_TranslatedSourceField_DanishLanguage()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Danish Source";
        Control: Query "LT QFN Danish Control";
        Language: Integer;
        Names: array[4] of Text;
    begin
        Initialize();
        Language := GlobalLanguage();
        Q.SetRange(DanishLookup, 1);
        Observer.Observe('1033', Q.GetFilters() + ' / ' + Q.ColumnCaption(DanishLookup) + ' / ' + Q.ColumnCaption(DanishCount) + ' / ' + Q.ColumnCaption(DanishExist));
        Control.SetRange(KeyField, 1);
        GlobalLanguage(1030);
        Names[1] := Q.GetFilters() + ' / ' + Q.ColumnCaption(DanishLookup);
        Names[4] := Control.GetFilters() + ' / ' + Control.ColumnCaption(KeyField);
        Clear(Q);
        Q.SetRange(DanishCount, 1);
        Names[2] := Q.GetFilters() + ' / ' + Q.ColumnCaption(DanishCount);
        Clear(Q);
        Q.SetRange(DanishExist, true);
        Names[3] := Q.GetFilters() + ' / ' + Q.ColumnCaption(DanishExist);
        GlobalLanguage(Language);
        Observer.Observe('1030 lookup', Names[1]);
        Observer.Observe('1030 count', Names[2]);
        Observer.Observe('1030 exist', Names[3]);
        Observer.Observe('1030 normal field (control)', Names[4]);
        Observer.Expect('1033', 'TC Key Cap: 1 / TC Key Cap / TC Key Cap / timestamp');
        Observer.Expect('1030 lookup', 'Nøgle: 1 / Nøgle');
        Observer.Expect('1030 count', 'Nøgle: 1 / Nøgle');
        Observer.Expect('1030 exist', 'timestamp: Ja / timestamp');
        Observer.Expect('1030 normal field (control)', 'Nøgle: 1 / Nøgle');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_SystemFieldSources_GermanLanguage()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN System Fields";
        Language: Integer;
        Names: array[2, 6] of Text;
        i: Integer;
    begin
        Initialize();
        Language := GlobalLanguage();
        for i := 1 to 2 do begin
            if i = 2 then
                GlobalLanguage(1031);
            Clear(Q);
            Q.SetFilter(SysSystemId, '{00000000-0000-0000-0000-000000000001}');
            Names[i, 1] := Q.GetFilters() + ' / ' + Q.ColumnCaption(SysSystemId);
            Clear(Q);
            Q.SetFilter(SysCreatedAt, '''''');
            Names[i, 2] := Q.GetFilters() + ' / ' + Q.ColumnCaption(SysCreatedAt);
            Clear(Q);
            Q.SetFilter(SysCreatedBy, '{00000000-0000-0000-0000-000000000001}');
            Names[i, 3] := Q.GetFilters() + ' / ' + Q.ColumnCaption(SysCreatedBy);
            Clear(Q);
            Q.SetFilter(SysModifiedAt, '''''');
            Names[i, 4] := Q.GetFilters() + ' / ' + Q.ColumnCaption(SysModifiedAt);
            Clear(Q);
            Q.SetFilter(SysModifiedBy, '{00000000-0000-0000-0000-000000000001}');
            Names[i, 5] := Q.GetFilters() + ' / ' + Q.ColumnCaption(SysModifiedBy);
            Clear(Q);
            Q.SetFilter(SysRowVersion, '5');
            Names[i, 6] := Q.GetFilters() + ' / ' + Q.ColumnCaption(SysRowVersion);
            GlobalLanguage(Language);
        end;
        Observer.Observe('1033 SystemId', Names[1, 1]);
        Observer.Observe('1033 SystemCreatedAt', Names[1, 2]);
        Observer.Observe('1033 SystemCreatedBy', Names[1, 3]);
        Observer.Observe('1033 SystemModifiedAt', Names[1, 4]);
        Observer.Observe('1033 SystemModifiedBy', Names[1, 5]);
        Observer.Observe('1033 SystemRowVersion', Names[1, 6]);
        Observer.Observe('1031 SystemId', Names[2, 1]);
        Observer.Observe('1031 SystemCreatedAt', Names[2, 2]);
        Observer.Observe('1031 SystemCreatedBy', Names[2, 3]);
        Observer.Observe('1031 SystemModifiedAt', Names[2, 4]);
        Observer.Observe('1031 SystemModifiedBy', Names[2, 5]);
        Observer.Observe('1031 SystemRowVersion', Names[2, 6]);
        Observer.Expect('1033 SystemId', 'System ID: {00000000-0000-0000-0000-000000000001} / System ID');
        Observer.Expect('1033 SystemCreatedAt', 'Created At: ''''..'''' / Created At');
        Observer.Expect('1033 SystemCreatedBy', 'Created By: {00000000-0000-0000-0000-000000000001} / Created By');
        Observer.Expect('1033 SystemModifiedAt', 'Modified At: ''''..'''' / Modified At');
        Observer.Expect('1033 SystemModifiedBy', 'Modified By: {00000000-0000-0000-0000-000000000001} / Modified By');
        Observer.Expect('1033 SystemRowVersion', 'timestamp: 5 / timestamp');
        Observer.Expect('1031 SystemId', 'System-ID: {00000000-0000-0000-0000-000000000001} / System-ID');
        Observer.Expect('1031 SystemCreatedAt', 'Erstellt am: ''''..'''' / Erstellt am');
        Observer.Expect('1031 SystemCreatedBy', 'Erstellt von: {00000000-0000-0000-0000-000000000001} / Erstellt von');
        Observer.Expect('1031 SystemModifiedAt', 'Geändert am: ''''..'''' / Geändert am');
        Observer.Expect('1031 SystemModifiedBy', 'Geändert von: {00000000-0000-0000-0000-000000000001} / Geändert von');
        Observer.Expect('1031 SystemRowVersion', 'timestamp: 5 / timestamp');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_NormalField_SystemFields_GermanLanguage_Control()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Text Control";
        Language: Integer;
        Names: array[2, 6] of Text;
        i: Integer;
    begin
        Initialize();
        Language := GlobalLanguage();
        for i := 1 to 2 do begin
            if i = 2 then
                GlobalLanguage(1031);
            Clear(Q);
            Q.SetFilter(SysId, '{00000000-0000-0000-0000-000000000001}');
            Names[i, 1] := Q.GetFilters() + ' / ' + Q.ColumnCaption(SysId);
            Clear(Q);
            Q.SetFilter(SysCreatedAt, '''''');
            Names[i, 2] := Q.GetFilters() + ' / ' + Q.ColumnCaption(SysCreatedAt);
            Clear(Q);
            Q.SetFilter(SysCreatedBy, '{00000000-0000-0000-0000-000000000001}');
            Names[i, 3] := Q.GetFilters() + ' / ' + Q.ColumnCaption(SysCreatedBy);
            Clear(Q);
            Q.SetFilter(SysModifiedAt, '''''');
            Names[i, 4] := Q.GetFilters() + ' / ' + Q.ColumnCaption(SysModifiedAt);
            Clear(Q);
            Q.SetFilter(SysModifiedBy, '{00000000-0000-0000-0000-000000000001}');
            Names[i, 5] := Q.GetFilters() + ' / ' + Q.ColumnCaption(SysModifiedBy);
            Clear(Q);
            Q.SetFilter(SysRowVersion, '5');
            Names[i, 6] := Q.GetFilters() + ' / ' + Q.ColumnCaption(SysRowVersion);
            GlobalLanguage(Language);
        end;
        Observer.Observe('1033 SystemId', Names[1, 1]);
        Observer.Observe('1033 SystemCreatedAt', Names[1, 2]);
        Observer.Observe('1033 SystemCreatedBy', Names[1, 3]);
        Observer.Observe('1033 SystemModifiedAt', Names[1, 4]);
        Observer.Observe('1033 SystemModifiedBy', Names[1, 5]);
        Observer.Observe('1033 SystemRowVersion', Names[1, 6]);
        Observer.Observe('1031 SystemId', Names[2, 1]);
        Observer.Observe('1031 SystemCreatedAt', Names[2, 2]);
        Observer.Observe('1031 SystemCreatedBy', Names[2, 3]);
        Observer.Observe('1031 SystemModifiedAt', Names[2, 4]);
        Observer.Observe('1031 SystemModifiedBy', Names[2, 5]);
        Observer.Observe('1031 SystemRowVersion', Names[2, 6]);
        Observer.Expect('1033 SystemId', 'System ID: {00000000-0000-0000-0000-000000000001} / System ID');
        Observer.Expect('1033 SystemCreatedAt', 'Created At: ''''..'''' / Created At');
        Observer.Expect('1033 SystemCreatedBy', 'Created By: {00000000-0000-0000-0000-000000000001} / Created By');
        Observer.Expect('1033 SystemModifiedAt', 'Modified At: ''''..'''' / Modified At');
        Observer.Expect('1033 SystemModifiedBy', 'Modified By: {00000000-0000-0000-0000-000000000001} / Modified By');
        Observer.Expect('1033 SystemRowVersion', 'timestamp: 5 / timestamp');
        Observer.Expect('1031 SystemId', 'System-ID: {00000000-0000-0000-0000-000000000001} / System-ID');
        Observer.Expect('1031 SystemCreatedAt', 'Erstellt am: ''''..'''' / Erstellt am');
        Observer.Expect('1031 SystemCreatedBy', 'Erstellt von: {00000000-0000-0000-0000-000000000001} / Erstellt von');
        Observer.Expect('1031 SystemModifiedAt', 'Geändert am: ''''..'''' / Geändert am');
        Observer.Expect('1031 SystemModifiedBy', 'Geändert von: {00000000-0000-0000-0000-000000000001} / Geändert von');
        Observer.Expect('1031 SystemRowVersion', 'timestamp: 5 / timestamp');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_CaptionForms_GermanLanguage()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Caption Texts";
        Language: Integer;
        Names: array[2, 3] of Text;
        i: Integer;
    begin
        Initialize();
        Language := GlobalLanguage();
        for i := 1 to 2 do begin
            if i = 2 then
                GlobalLanguage(1031);
            Clear(Q);
            Q.SetFilter(LookupEmptyCaption, 'X');
            Names[i, 1] := Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupEmptyCaption);
            Clear(Q);
            Q.SetFilter(LookupTwoCaptions, 'X');
            Names[i, 2] := Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupTwoCaptions);
            Clear(Q);
            Q.SetFilter(LookupModified, 'X');
            Names[i, 3] := Q.GetFilters() + ' / ' + Q.ColumnCaption(LookupModified);
            GlobalLanguage(Language);
        end;
        Observer.Observe('1033 empty caption', Names[1, 1]);
        Observer.Observe('1033 two captions', Names[1, 2]);
        Observer.Observe('1033 modified caption', Names[1, 3]);
        Observer.Observe('1031 empty caption', Names[2, 1]);
        Observer.Observe('1031 two captions', Names[2, 2]);
        Observer.Observe('1031 modified caption', Names[2, 3]);
        Observer.Expect('1033 empty caption', ': X / ');
        Observer.Expect('1033 two captions', 'A English Caption: X / A English Caption');
        Observer.Expect('1033 modified caption', 'A After Modify: X / A After Modify');
        Observer.Expect('1031 empty caption', ': X / ');
        Observer.Expect('1031 two captions', 'A German Caption: X / A German Caption');
        Observer.Expect('1031 modified caption', 'A After Modify: X / A After Modify');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_NormalField_CaptionForms_GermanLanguage_Control()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "LT QFN Text Control";
        Language: Integer;
        Names: array[2, 3] of Text;
        i: Integer;
    begin
        Initialize();
        Language := GlobalLanguage();
        for i := 1 to 2 do begin
            if i = 2 then
                GlobalLanguage(1031);
            Clear(Q);
            Q.SetFilter(EmptyCaption, 'X');
            Names[i, 1] := Q.GetFilters() + ' / ' + Q.ColumnCaption(EmptyCaption);
            Clear(Q);
            Q.SetFilter(TwoCaptions, 'X');
            Names[i, 2] := Q.GetFilters() + ' / ' + Q.ColumnCaption(TwoCaptions);
            Clear(Q);
            Q.SetFilter(Modified, 'X');
            Names[i, 3] := Q.GetFilters() + ' / ' + Q.ColumnCaption(Modified);
            GlobalLanguage(Language);
        end;
        Observer.Observe('1033 empty caption', Names[1, 1]);
        Observer.Observe('1033 two captions', Names[1, 2]);
        Observer.Observe('1033 modified caption', Names[1, 3]);
        Observer.Observe('1031 empty caption', Names[2, 1]);
        Observer.Observe('1031 two captions', Names[2, 2]);
        Observer.Observe('1031 modified caption', Names[2, 3]);
        Observer.Expect('1033 empty caption', ': X / ');
        Observer.Expect('1033 two captions', 'A English Caption: X / A English Caption');
        Observer.Expect('1033 modified caption', 'A After Modify: X / A After Modify');
        Observer.Expect('1031 empty caption', ': X / ');
        Observer.Expect('1031 two captions', 'A German Caption: X / A German Caption');
        Observer.Expect('1031 modified caption', 'A After Modify: X / A After Modify');
        Observer.Verify();
    end;

    local procedure FlowClassNames(): Text
    var
        Q: Query "LT QFN Cap Flow";
    begin
        Q.SetFilter(NoComma, 'X');
        Q.SetFilter(ClassEmpty, 'X');
        Q.SetFilter(ClassNoCap, 'X');
        Q.SetFilter(ClassBoth, 'X');
        Q.SetFilter(ClassExprExt, 'X');
        Q.SetFilter(ClassExprBase, 'X');
        Q.SetFilter(ClassExt, 'X');
        exit(Q.GetFilters() + ' / ' + Q.ColumnCaption(NoComma) +
            ' | ' + Q.ColumnCaption(ClassEmpty) +
            ' | ' + Q.ColumnCaption(ClassNoCap) +
            ' | ' + Q.ColumnCaption(ClassBoth) +
            ' | ' + Q.ColumnCaption(ClassExprExt) +
            ' | ' + Q.ColumnCaption(ClassExprBase) +
            ' | ' + Q.ColumnCaption(ClassExt));
    end;

    local procedure NormalClassNames(): Text
    var
        Q: Query "LT QFN Cap Normal";
    begin
        Q.SetFilter(NoComma, 'X');
        Q.SetFilter(ClassEmpty, 'X');
        Q.SetFilter(ClassNoCap, 'X');
        Q.SetFilter(ClassBoth, 'X');
        Q.SetFilter(ClassExprExt, 'X');
        Q.SetFilter(ClassExprBase, 'X');
        Q.SetFilter(ClassExt, 'X');
        exit(Q.GetFilters() + ' / ' + Q.ColumnCaption(NoComma) +
            ' | ' + Q.ColumnCaption(ClassEmpty) +
            ' | ' + Q.ColumnCaption(ClassNoCap) +
            ' | ' + Q.ColumnCaption(ClassBoth) +
            ' | ' + Q.ColumnCaption(ClassExprExt) +
            ' | ' + Q.ColumnCaption(ClassExprBase) +
            ' | ' + Q.ColumnCaption(ClassExt));
    end;

    local procedure FlowMLNames(): Text
    var
        Q: Query "LT QFN Cap Flow";
    begin
        Q.SetFilter(Three, 'X');
        Q.SetFilter(Eng, 'X');
        Q.SetFilter(Two, 'X');
        Q.SetFilter(All, 'X');
        Q.SetFilter(Own, 'X');
        Q.SetFilter(NoEng, 'X');
        exit(Q.GetFilters() + ' / ' + Q.ColumnCaption(Three) +
            ' | ' + Q.ColumnCaption(Eng) +
            ' | ' + Q.ColumnCaption(Two) +
            ' | ' + Q.ColumnCaption(All) +
            ' | ' + Q.ColumnCaption(Own) +
            ' | ' + Q.ColumnCaption(NoEng));
    end;

    local procedure NormalMLNames(): Text
    var
        Q: Query "LT QFN Cap Normal";
    begin
        Q.SetFilter(Three, 'X');
        Q.SetFilter(Eng, 'X');
        Q.SetFilter(Two, 'X');
        Q.SetFilter(All, 'X');
        Q.SetFilter(Own, 'X');
        Q.SetFilter(NoEng, 'X');
        exit(Q.GetFilters() + ' / ' + Q.ColumnCaption(Three) +
            ' | ' + Q.ColumnCaption(Eng) +
            ' | ' + Q.ColumnCaption(Two) +
            ' | ' + Q.ColumnCaption(All) +
            ' | ' + Q.ColumnCaption(Own) +
            ' | ' + Q.ColumnCaption(NoEng));
    end;

    local procedure FlowMergedNames(): Text
    var
        Q: Query "LT QFN Cap Flow";
    begin
        Q.SetFilter(CaptML, 'X');
        Q.SetFilter(MLCapt, 'X');
        exit(Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptML) +
            ' | ' + Q.ColumnCaption(MLCapt));
    end;

    local procedure NormalMergedNames(): Text
    var
        Q: Query "LT QFN Cap Normal";
    begin
        Q.SetFilter(CaptML, 'X');
        Q.SetFilter(MLCapt, 'X');
        exit(Q.GetFilters() + ' / ' + Q.ColumnCaption(CaptML) +
            ' | ' + Q.ColumnCaption(MLCapt));
    end;

    local procedure FlowDanishNames(): Text
    var
        Q: Query "LT QFN Cap Flow";
    begin
        Q.SetFilter(DanClass, 'X');
        Q.SetFilter(DanML, 'X');
        Q.SetFilter(DanEng, 'X');
        Q.SetFilter(DanNone, 'X');
        Q.SetFilter(DanMod, 'X');
        Q.SetFilter(DanModBase, 'X');
        Q.SetFilter(DanFree, 'X');
        exit(Q.GetFilters() + ' / ' + Q.ColumnCaption(DanClass) +
            ' | ' + Q.ColumnCaption(DanML) +
            ' | ' + Q.ColumnCaption(DanEng) +
            ' | ' + Q.ColumnCaption(DanNone) +
            ' | ' + Q.ColumnCaption(DanMod) +
            ' | ' + Q.ColumnCaption(DanModBase) +
            ' | ' + Q.ColumnCaption(DanFree));
    end;

    local procedure NormalDanishNames(): Text
    var
        Q: Query "LT QFN Cap Normal";
    begin
        Q.SetFilter(DanClass, 'X');
        Q.SetFilter(DanML, 'X');
        Q.SetFilter(DanEng, 'X');
        Q.SetFilter(DanNone, 'X');
        Q.SetFilter(DanMod, 'X');
        Q.SetFilter(DanModBase, 'X');
        Q.SetFilter(DanFree, 'X');
        exit(Q.GetFilters() + ' / ' + Q.ColumnCaption(DanClass) +
            ' | ' + Q.ColumnCaption(DanML) +
            ' | ' + Q.ColumnCaption(DanEng) +
            ' | ' + Q.ColumnCaption(DanNone) +
            ' | ' + Q.ColumnCaption(DanMod) +
            ' | ' + Q.ColumnCaption(DanModBase) +
            ' | ' + Q.ColumnCaption(DanFree));
    end;

    local procedure FlowSystemNames(): Text
    var
        Q: Query "LT QFN System Fields";
    begin
        Q.SetFilter(SysSystemId, '{00000000-0000-0000-0000-000000000001}');
        Q.SetFilter(SysCreatedAt, '''''');
        Q.SetFilter(SysCreatedBy, '{00000000-0000-0000-0000-000000000001}');
        Q.SetFilter(SysModifiedAt, '''''');
        Q.SetFilter(SysModifiedBy, '{00000000-0000-0000-0000-000000000001}');
        Q.SetFilter(SysRowVersion, '5');
        exit(Q.GetFilters() + ' / ' + Q.ColumnCaption(SysSystemId) +
            ' | ' + Q.ColumnCaption(SysCreatedAt) +
            ' | ' + Q.ColumnCaption(SysCreatedBy) +
            ' | ' + Q.ColumnCaption(SysModifiedAt) +
            ' | ' + Q.ColumnCaption(SysModifiedBy) +
            ' | ' + Q.ColumnCaption(SysRowVersion));
    end;

    local procedure NormalSystemNames(): Text
    var
        Q: Query "LT QFN Text Control";
    begin
        Q.SetFilter(SysId, '{00000000-0000-0000-0000-000000000001}');
        Q.SetFilter(SysCreatedAt, '''''');
        Q.SetFilter(SysCreatedBy, '{00000000-0000-0000-0000-000000000001}');
        Q.SetFilter(SysModifiedAt, '''''');
        Q.SetFilter(SysModifiedBy, '{00000000-0000-0000-0000-000000000001}');
        Q.SetFilter(SysRowVersion, '5');
        exit(Q.GetFilters() + ' / ' + Q.ColumnCaption(SysId) +
            ' | ' + Q.ColumnCaption(SysCreatedAt) +
            ' | ' + Q.ColumnCaption(SysCreatedBy) +
            ' | ' + Q.ColumnCaption(SysModifiedAt) +
            ' | ' + Q.ColumnCaption(SysModifiedBy) +
            ' | ' + Q.ColumnCaption(SysRowVersion));
    end;

    local procedure FlowFilterFieldNames(): Text
    var
        Q: Query "LT QFN Cap Flow Filter";
        Filters: Text;
    begin
        Q.SetFilter(FFPlain, 'X');
        Q.SetFilter(FFCaption, 'X');
        Filters += Q.GetFilters();
        Clear(Q);
        Q.SetFilter(FFClass, 'X');
        Q.SetFilter(FFNoComma, 'X');
        Filters += '; ' + Q.GetFilters();
        Clear(Q);
        Q.SetFilter(FFML, 'X');
        Q.SetFilter(FFWithCaption, 'X');
        Filters += '; ' + Q.GetFilters();
        exit(Filters + ' / ' + Q.ColumnCaption(FFPlain) +
            ' | ' + Q.ColumnCaption(FFCaption) +
            ' | ' + Q.ColumnCaption(FFClass) +
            ' | ' + Q.ColumnCaption(FFNoComma) +
            ' | ' + Q.ColumnCaption(FFML) +
            ' | ' + Q.ColumnCaption(FFWithCaption));
    end;

    local procedure NegatedNames(): Text
    var
        Q: Query "LT QFN Negated";
    begin
        Q.SetFilter(NegCount, '1');
        Q.SetFilter(NegAverage, '1');
        Q.SetFilter(NegMin, '1');
        Q.SetFilter(NegMax, '1');
        Q.SetFilter(NegLookup, '1');
        exit(Q.GetFilters() + ' / ' + Q.ColumnCaption(NegCount) +
            ' | ' + Q.ColumnCaption(NegAverage) +
            ' | ' + Q.ColumnCaption(NegMin) +
            ' | ' + Q.ColumnCaption(NegMax) +
            ' | ' + Q.ColumnCaption(NegLookup));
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
                'FlowClass':
                    Names := FlowClassNames();
                'NormalClass':
                    Names := NormalClassNames();
                'FlowML':
                    Names := FlowMLNames();
                'NormalML':
                    Names := NormalMLNames();
                'FlowMerged':
                    Names := FlowMergedNames();
                'NormalMerged':
                    Names := NormalMergedNames();
                'FlowDanish':
                    Names := FlowDanishNames();
                'NormalDanish':
                    Names := NormalDanishNames();
                'FlowSystem':
                    Names := FlowSystemNames();
                'NormalSystem':
                    Names := NormalSystemNames();
                'FlowFilterField':
                    Names := FlowFilterFieldNames();
                'Negated':
                    Names := NegatedNames();
            end;
            GlobalLanguage(SessionLanguage);
            Observer.Observe(Language, Names);
        end;
    end;

    [Test]
    procedure GetFilters_FlowFilterField_FilterElements_CaptionsByLanguage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveLanguages(Observer, 'FlowFilterField', '1033,1031,1036');
        Observer.Expect('1033', 'FF Plain: X, FF Caption Cap: X; FF Class Cap: X, FF No Comma Cap: X; FF ML ENU: X, Element Caption: X / FF Plain | FF Caption Cap | FF Class Cap | FF No Comma Cap | FF ML ENU | Element Caption');
        Observer.Expect('1031', 'FF Plain: X, FF Caption Cap: X; FF Class Cap: X, FF No Comma Cap: X; FF ML DEU: X, Element Caption: X / FF Plain | FF Caption Cap | FF Class Cap | FF No Comma Cap | FF ML DEU | Element Caption');
        Observer.Expect('1036', 'FF Plain: X, FF Caption Cap: X; FF Class Cap: X, FF No Comma Cap: X; FF ML FRA: X, Element Caption: X / FF Plain | FF Caption Cap | FF Class Cap | FF No Comma Cap | FF ML FRA | Element Caption');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_NegatedFormulas()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveLanguages(Observer, 'Negated', '1033,1031');
        Observer.Expect('1033', 'S Key: 1, S Amount Cap: 1, S Amount Cap: 1, S Amount Cap: 1, S Amount Cap: 1 / S Key | S Amount Cap | S Amount Cap | S Amount Cap | S Amount Cap');
        Observer.Expect('1031', 'S Key: 1, S Amount Cap: 1, S Amount Cap: 1, S Amount Cap: 1, S Amount Cap: 1 / S Key | S Amount Cap | S Amount Cap | S Amount Cap | S Amount Cap');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_CaptionClassFormsAndExtension()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveLanguages(Observer, 'FlowClass', '1033,1031');
        Observer.Expect('1033', 'S No Comma Cap: X, S Class Empty Cap: X, S Class No Cap: X, S Class Both Cap: X, S Class Expr Ext Cap: X, S Class Expr Base Cap: X, S Class Ext Cap: X / S No Comma Cap | S Class Empty Cap | S Class No Cap | S Class Both Cap | S Class Expr Ext Cap | S Class Expr Base Cap | S Class Ext Cap');
        Observer.Expect('1031', 'S No Comma Cap: X, S Class Empty Cap: X, S Class No Cap: X, S Class Both Cap: X, S Class Expr Ext Cap: X, S Class Expr Base Cap: X, S Class Ext Cap: X / S No Comma Cap | S Class Empty Cap | S Class No Cap | S Class Both Cap | S Class Expr Ext Cap | S Class Expr Base Cap | S Class Ext Cap');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_NormalField_CaptionClassFormsAndExtension_Control()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveLanguages(Observer, 'NormalClass', '1033,1031');
        Observer.Expect('1033', 'S No Comma Cap: X, S Class Empty Cap: X, S Class No Cap: X, S Class Both Cap: X, S Class Expr Ext Cap: X, S Class Expr Base Cap: X, S Class Ext Cap: X / S No Comma Cap | S Class Empty Cap | S Class No Cap | S Class Both Cap | S Class Expr Ext Cap | S Class Expr Base Cap | S Class Ext Cap');
        Observer.Expect('1031', 'S No Comma Cap: X, S Class Empty Cap: X, S Class No Cap: X, S Class Both Cap: X, S Class Expr Ext Cap: X, S Class Expr Base Cap: X, S Class Ext Cap: X / S No Comma Cap | S Class Empty Cap | S Class No Cap | S Class Both Cap | S Class Expr Ext Cap | S Class Expr Base Cap | S Class Ext Cap');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_CaptionML_EnglishAndGerman()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveLanguages(Observer, 'FlowML', '1033,2057,3081,4105,1031,2055,3079,4103');
        Observer.Expect('1033', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All ENU: X, S Own ENU: X, S No Eng: X / S Three ENU | S Eng ENU | S Two ENU | S All ENU | S Own ENU | S No Eng');
        Observer.Expect('2057', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All ENG: X, S Own ENU: X, S No Eng ENG: X / S Three ENU | S Eng ENU | S Two ENU | S All ENG | S Own ENU | S No Eng ENG');
        Observer.Expect('3081', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All ENU: X, S Own ENA: X, S No Eng ENA: X / S Three ENU | S Eng ENU | S Two ENU | S All ENU | S Own ENA | S No Eng ENA');
        Observer.Expect('4105', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All ENU: X, S Own ENU: X, S No Eng: X / S Three ENU | S Eng ENU | S Two ENU | S All ENU | S Own ENU | S No Eng');
        Observer.Expect('1031', 'S Three DEU: X, S Eng ENU: X, S Two DEU: X, S All DEU: X, S Own ENU: X, S No Eng: X / S Three DEU | S Eng ENU | S Two DEU | S All DEU | S Own ENU | S No Eng');
        Observer.Expect('2055', 'S Three DEU: X, S Eng ENU: X, S Two DEU: X, S All DEU: X, S Own DES: X, S No Eng: X / S Three DEU | S Eng ENU | S Two DEU | S All DEU | S Own DES | S No Eng');
        Observer.Expect('3079', 'S Three DEU: X, S Eng ENU: X, S Two DEU: X, S All DEU: X, S Own ENU: X, S No Eng: X / S Three DEU | S Eng ENU | S Two DEU | S All DEU | S Own ENU | S No Eng');
        Observer.Expect('4103', 'S Three DEU: X, S Eng ENU: X, S Two DEU: X, S All DEU: X, S Own ENU: X, S No Eng: X / S Three DEU | S Eng ENU | S Two DEU | S All DEU | S Own ENU | S No Eng');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_CaptionML_FrenchDanishSpanishFinnishItalian()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveLanguages(Observer, 'FlowML', '1036,2060,3084,5132,1030,1034,3082,2058,1035,1040,2064');
        Observer.Expect('1036', 'S Three FRA: X, S Eng ENU: X, S Two ENU: X, S All FRA: X, S Own ENU: X, S No Eng: X / S Three FRA | S Eng ENU | S Two ENU | S All FRA | S Own ENU | S No Eng');
        Observer.Expect('2060', 'S Three FRA: X, S Eng ENU: X, S Two ENU: X, S All FRA: X, S Own FRB: X, S No Eng: X / S Three FRA | S Eng ENU | S Two ENU | S All FRA | S Own FRB | S No Eng');
        Observer.Expect('3084', 'S Three FRA: X, S Eng ENU: X, S Two ENU: X, S All FRA: X, S Own ENU: X, S No Eng: X / S Three FRA | S Eng ENU | S Two ENU | S All FRA | S Own ENU | S No Eng');
        Observer.Expect('5132', 'S Three FRA: X, S Eng ENU: X, S Two ENU: X, S All FRA: X, S Own ENU: X, S No Eng: X / S Three FRA | S Eng ENU | S Two ENU | S All FRA | S Own ENU | S No Eng');
        Observer.Expect('1030', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All DAN: X, S Own ENU: X, S No Eng: X / S Three ENU | S Eng ENU | S Two ENU | S All DAN | S Own ENU | S No Eng');
        Observer.Expect('1034', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All ESP: X, S Own ENU: X, S No Eng: X / S Three ENU | S Eng ENU | S Two ENU | S All ESP | S Own ENU | S No Eng');
        Observer.Expect('3082', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All ESP: X, S Own ESN: X, S No Eng: X / S Three ENU | S Eng ENU | S Two ENU | S All ESP | S Own ESN | S No Eng');
        Observer.Expect('2058', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All ESP: X, S Own ESM: X, S No Eng: X / S Three ENU | S Eng ENU | S Two ENU | S All ESP | S Own ESM | S No Eng');
        Observer.Expect('1035', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All FIN: X, S Own ENU: X, S No Eng: X / S Three ENU | S Eng ENU | S Two ENU | S All FIN | S Own ENU | S No Eng');
        Observer.Expect('1040', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All ITA: X, S Own ENU: X, S No Eng: X / S Three ENU | S Eng ENU | S Two ENU | S All ITA | S Own ENU | S No Eng');
        Observer.Expect('2064', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All ITA: X, S Own ENU: X, S No Eng: X / S Three ENU | S Eng ENU | S Two ENU | S All ITA | S Own ENU | S No Eng');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_CaptionML_OtherLanguages()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveLanguages(Observer, 'FlowML', '1043,2067,1044,2068,1053,1046,2070,1045,1049,1050,9242');
        Observer.Expect('1043', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All NLD: X, S Own ENU: X, S No Eng: X / S Three ENU | S Eng ENU | S Two ENU | S All NLD | S Own ENU | S No Eng');
        Observer.Expect('2067', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All NLD: X, S Own NLB: X, S No Eng: X / S Three ENU | S Eng ENU | S Two ENU | S All NLD | S Own NLB | S No Eng');
        Observer.Expect('1044', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All NOR: X, S Own ENU: X, S No Eng: X / S Three ENU | S Eng ENU | S Two ENU | S All NOR | S Own ENU | S No Eng');
        Observer.Expect('2068', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All NOR: X, S Own NON: X, S No Eng: X / S Three ENU | S Eng ENU | S Two ENU | S All NOR | S Own NON | S No Eng');
        Observer.Expect('1053', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All SVE: X, S Own ENU: X, S No Eng: X / S Three ENU | S Eng ENU | S Two ENU | S All SVE | S Own ENU | S No Eng');
        Observer.Expect('1046', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All PTB: X, S Own ENU: X, S No Eng: X / S Three ENU | S Eng ENU | S Two ENU | S All PTB | S Own ENU | S No Eng');
        Observer.Expect('2070', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All PTB: X, S Own PTG: X, S No Eng: X / S Three ENU | S Eng ENU | S Two ENU | S All PTB | S Own PTG | S No Eng');
        Observer.Expect('1045', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All ENU: X, S Own ENU: X, S No Eng: X / S Three ENU | S Eng ENU | S Two ENU | S All ENU | S Own ENU | S No Eng');
        Observer.Expect('1049', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All ENU: X, S Own ENU: X, S No Eng: X / S Three ENU | S Eng ENU | S Two ENU | S All ENU | S Own ENU | S No Eng');
        Observer.Expect('1050', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All ENU: X, S Own ENU: X, S No Eng: X / S Three ENU | S Eng ENU | S Two ENU | S All ENU | S Own ENU | S No Eng');
        Observer.Expect('9242', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All ENU: X, S Own ENU: X, S No Eng: X / S Three ENU | S Eng ENU | S Two ENU | S All ENU | S Own ENU | S No Eng');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_CaptionChangedByExtension_ByLanguage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveLanguages(Observer, 'FlowMerged', '1033,1031,1036,1030,2057');
        Observer.Expect('1033', 'S Capt ML Base: X, S ML Capt Ext: X / S Capt ML Base | S ML Capt Ext');
        Observer.Expect('1031', 'S Capt ML Ext DEU: X, S ML Capt DEU: X / S Capt ML Ext DEU | S ML Capt DEU');
        Observer.Expect('1036', 'S Capt ML Base: X, S ML Capt Ext: X / S Capt ML Base | S ML Capt Ext');
        Observer.Expect('1030', 'S Capt ML Base: X, S ML Capt DAN: X / S Capt ML Base | S ML Capt DAN');
        Observer.Expect('2057', 'S Capt ML Base: X, S ML Capt Ext: X / S Capt ML Base | S ML Capt Ext');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_TranslationFile_DanishLanguage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveLanguages(Observer, 'FlowDanish', '1033,1030');
        Observer.Expect('1033', 'S Dan Class Cap: X, S Dan ML ENU: X, S Dan Eng ENU: X, S Dan None: X, S Dan Mod Ext: X, S Dan Mod Base Ext: X, S Dan Free Cap: X / S Dan Class Cap | S Dan ML ENU | S Dan Eng ENU | S Dan None | S Dan Mod Ext | S Dan Mod Base Ext | S Dan Free Cap');
        Observer.Expect('1030', 'S Dansk Klasse: X, S Dan ML DAN: X, S Dan Eng ENU: X, S Dansk Uden: X, S Dansk Udvidelse: X, S Dansk Kun Basis: X, S Dan Free Cap: X / S Dansk Klasse | S Dan ML DAN | S Dan Eng ENU | S Dansk Uden | S Dansk Udvidelse | S Dansk Kun Basis | S Dan Free Cap');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_SystemFieldCaptions_EnglishAndGerman()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveLanguages(Observer, 'FlowSystem', '1033,2057,3081,4105,1078,2068,4103,5132,1031,2055,3079');
        Observer.Expect('1033', 'System ID: {00000000-0000-0000-0000-000000000001}, Created At: ''''..'''', Created By: {00000000-0000-0000-0000-000000000001}, Modified At: ''''..'''', Modified By: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / System ID | Created At | Created By | Modified At | Modified By | timestamp');
        Observer.Expect('2057', 'System ID: {00000000-0000-0000-0000-000000000001}, Created At: ''''..'''', Created By: {00000000-0000-0000-0000-000000000001}, Modified At: ''''..'''', Modified By: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / System ID | Created At | Created By | Modified At | Modified By | timestamp');
        Observer.Expect('3081', 'System ID: {00000000-0000-0000-0000-000000000001}, Created At: ''''..'''', Created By: {00000000-0000-0000-0000-000000000001}, Modified At: ''''..'''', Modified By: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / System ID | Created At | Created By | Modified At | Modified By | timestamp');
        Observer.Expect('4105', 'System ID: {00000000-0000-0000-0000-000000000001}, Created At: ''''..'''', Created By: {00000000-0000-0000-0000-000000000001}, Modified At: ''''..'''', Modified By: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / System ID | Created At | Created By | Modified At | Modified By | timestamp');
        Observer.Expect('1078', 'System ID: {00000000-0000-0000-0000-000000000001}, Created At: ''''..'''', Created By: {00000000-0000-0000-0000-000000000001}, Modified At: ''''..'''', Modified By: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / System ID | Created At | Created By | Modified At | Modified By | timestamp');
        Observer.Expect('2068', 'System ID: {00000000-0000-0000-0000-000000000001}, Created At: ''''..'''', Created By: {00000000-0000-0000-0000-000000000001}, Modified At: ''''..'''', Modified By: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / System ID | Created At | Created By | Modified At | Modified By | timestamp');
        Observer.Expect('4103', 'System ID: {00000000-0000-0000-0000-000000000001}, Created At: ''''..'''', Created By: {00000000-0000-0000-0000-000000000001}, Modified At: ''''..'''', Modified By: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / System ID | Created At | Created By | Modified At | Modified By | timestamp');
        Observer.Expect('5132', 'System ID: {00000000-0000-0000-0000-000000000001}, Created At: ''''..'''', Created By: {00000000-0000-0000-0000-000000000001}, Modified At: ''''..'''', Modified By: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / System ID | Created At | Created By | Modified At | Modified By | timestamp');
        Observer.Expect('1031', 'System-ID: {00000000-0000-0000-0000-000000000001}, Erstellt am: ''''..'''', Erstellt von: {00000000-0000-0000-0000-000000000001}, Geändert am: ''''..'''', Geändert von: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / System-ID | Erstellt am | Erstellt von | Geändert am | Geändert von | timestamp');
        Observer.Expect('2055', 'System-ID: {00000000-0000-0000-0000-000000000001}, Erstellt am: ''''..'''', Erstellt von: {00000000-0000-0000-0000-000000000001}, Geändert am: ''''..'''', Geändert von: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / System-ID | Erstellt am | Erstellt von | Geändert am | Geändert von | timestamp');
        Observer.Expect('3079', 'System-ID: {00000000-0000-0000-0000-000000000001}, Erstellt am: ''''..'''', Erstellt von: {00000000-0000-0000-0000-000000000001}, Geändert am: ''''..'''', Geändert von: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / System-ID | Erstellt am | Erstellt von | Geändert am | Geändert von | timestamp');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_SystemFieldCaptions_WesternEurope()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveLanguages(Observer, 'FlowSystem', '1036,2060,3084,1030,1034,3082,2058,1035,1040,2064,1043,2067,1044,1053');
        Observer.Expect('1036', 'ID système: {00000000-0000-0000-0000-000000000001}, Créé à: ''''..'''', Créé par: {00000000-0000-0000-0000-000000000001}, Modifié à: ''''..'''', Modifié par: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / ID système | Créé à | Créé par | Modifié à | Modifié par | timestamp');
        Observer.Expect('2060', 'ID système: {00000000-0000-0000-0000-000000000001}, Créé à: ''''..'''', Créé par: {00000000-0000-0000-0000-000000000001}, Modifié à: ''''..'''', Modifié par: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / ID système | Créé à | Créé par | Modifié à | Modifié par | timestamp');
        Observer.Expect('3084', 'Code système: {00000000-0000-0000-0000-000000000001}, Créé à: ''''..'''', Créé par: {00000000-0000-0000-0000-000000000001}, Modifié à: ''''..'''', Modifié par: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / Code système | Créé à | Créé par | Modifié à | Modifié par | timestamp');
        Observer.Expect('1030', 'System-id: {00000000-0000-0000-0000-000000000001}, Oprettet kl.: ''''..'''', Oprettet af: {00000000-0000-0000-0000-000000000001}, Redigeret kl.: ''''..'''', Redigeret af: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / System-id | Oprettet kl. | Oprettet af | Redigeret kl. | Redigeret af | timestamp');
        Observer.Expect('1034', 'Id. de sistema: {00000000-0000-0000-0000-000000000001}, Hora de creación: ''''..'''', Autor: {00000000-0000-0000-0000-000000000001}, Hora de modificación: ''''..'''', Autor de la modificación: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / Id. de sistema | Hora de creación | Autor | Hora de modificación | Autor de la modificación | timestamp');
        Observer.Expect('3082', 'Id. de sistema: {00000000-0000-0000-0000-000000000001}, Hora de creación: ''''..'''', Autor: {00000000-0000-0000-0000-000000000001}, Hora de modificación: ''''..'''', Autor de la modificación: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / Id. de sistema | Hora de creación | Autor | Hora de modificación | Autor de la modificación | timestamp');
        Observer.Expect('2058', 'Id. de sistema: {00000000-0000-0000-0000-000000000001}, Hora de creación: ''''..'''', Autor: {00000000-0000-0000-0000-000000000001}, Hora de modificación: ''''..'''', Autor de la modificación: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / Id. de sistema | Hora de creación | Autor | Hora de modificación | Autor de la modificación | timestamp');
        Observer.Expect('1035', 'Järjestelmän tunnus: {00000000-0000-0000-0000-000000000001}, Luotu: ''''..'''', Luonut: {00000000-0000-0000-0000-000000000001}, Muokattu: ''''..'''', Muokannut: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / Järjestelmän tunnus | Luotu | Luonut | Muokattu | Muokannut | timestamp');
        Observer.Expect('1040', 'ID sistema: {00000000-0000-0000-0000-000000000001}, Ora creazione: ''''..'''', Autore creazione: {00000000-0000-0000-0000-000000000001}, Ora modifica: ''''..'''', Autore modifica: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / ID sistema | Ora creazione | Autore creazione | Ora modifica | Autore modifica | timestamp');
        Observer.Expect('2064', 'ID sistema: {00000000-0000-0000-0000-000000000001}, Ora creazione: ''''..'''', Autore creazione: {00000000-0000-0000-0000-000000000001}, Ora modifica: ''''..'''', Autore modifica: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / ID sistema | Ora creazione | Autore creazione | Ora modifica | Autore modifica | timestamp');
        Observer.Expect('1043', 'Systeem-id: {00000000-0000-0000-0000-000000000001}, Gemaakt om: ''''..'''', Gemaakt door: {00000000-0000-0000-0000-000000000001}, Gewijzigd op: ''''..'''', Gewijzigd door: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / Systeem-id | Gemaakt om | Gemaakt door | Gewijzigd op | Gewijzigd door | timestamp');
        Observer.Expect('2067', 'Systeem-id: {00000000-0000-0000-0000-000000000001}, Gemaakt om: ''''..'''', Gemaakt door: {00000000-0000-0000-0000-000000000001}, Gewijzigd op: ''''..'''', Gewijzigd door: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / Systeem-id | Gemaakt om | Gemaakt door | Gewijzigd op | Gewijzigd door | timestamp');
        Observer.Expect('1044', 'System-ID: {00000000-0000-0000-0000-000000000001}, Opprettet: ''''..'''', Opprettet av: {00000000-0000-0000-0000-000000000001}, Endret: ''''..'''', Endret av: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / System-ID | Opprettet | Opprettet av | Endret | Endret av | timestamp');
        Observer.Expect('1053', 'System-ID: {00000000-0000-0000-0000-000000000001}, Skapades vid: ''''..'''', Skapades av: {00000000-0000-0000-0000-000000000001}, Ändrades vid: ''''..'''', Ändrades av: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / System-ID | Skapades vid | Skapades av | Ändrades vid | Ändrades av | timestamp');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_SystemFieldCaptions_OtherLanguages()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveLanguages(Observer, 'FlowSystem', '1046,2070,1045,1041,1049,1050,9242,2052,1028,3076');
        Observer.Expect('1046', 'ID do Sistema: {00000000-0000-0000-0000-000000000001}, Criação em: ''''..'''', Criação de: {00000000-0000-0000-0000-000000000001}, Modificação em: ''''..'''', Modificação de: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / ID do Sistema | Criação em | Criação de | Modificação em | Modificação de | timestamp');
        Observer.Expect('2070', 'ID do Sistema: {00000000-0000-0000-0000-000000000001}, Criado Em: ''''..'''', Criado Por: {00000000-0000-0000-0000-000000000001}, Modificado Em: ''''..'''', Modificado Por: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / ID do Sistema | Criado Em | Criado Por | Modificado Em | Modificado Por | timestamp');
        Observer.Expect('1045', 'Identyfikator systemu: {00000000-0000-0000-0000-000000000001}, Utworzono o: ''''..'''', Utworzone przez: {00000000-0000-0000-0000-000000000001}, Zmodyfikowano o: ''''..'''', Zmodyfikowane przez: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / Identyfikator systemu | Utworzono o | Utworzone przez | Zmodyfikowano o | Zmodyfikowane przez | timestamp');
        Observer.Expect('1041', 'システム ID: {00000000-0000-0000-0000-000000000001}, 作成日時: ''''..'''', 作成者: {00000000-0000-0000-0000-000000000001}, 変更日時: ''''..'''', 更新者: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / システム ID | 作成日時 | 作成者 | 変更日時 | 更新者 | timestamp');
        Observer.Expect('1049', 'ИД системы: {00000000-0000-0000-0000-000000000001}, Когда создано: ''''..'''', Кем создано: {00000000-0000-0000-0000-000000000001}, Когда изменено: ''''..'''', Кем изменено: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / ИД системы | Когда создано | Кем создано | Когда изменено | Кем изменено | timestamp');
        Observer.Expect('1050', 'ID sustava: {00000000-0000-0000-0000-000000000001}, Izrađeno u: ''''..'''', Autor izrade: {00000000-0000-0000-0000-000000000001}, Izmijenjeno na: ''''..'''', Autor izmjene: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / ID sustava | Izrađeno u | Autor izrade | Izmijenjeno na | Autor izmjene | timestamp');
        Observer.Expect('9242', 'ID sistema: {00000000-0000-0000-0000-000000000001}, Vreme kreiranja: ''''..'''', Autor: {00000000-0000-0000-0000-000000000001}, Vreme izmene: ''''..'''', Autor izmene: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / ID sistema | Vreme kreiranja | Autor | Vreme izmene | Autor izmene | timestamp');
        Observer.Expect('2052', '系统 ID: {00000000-0000-0000-0000-000000000001}, 创建时间: ''''..'''', 创建者: {00000000-0000-0000-0000-000000000001}, 修改时间: ''''..'''', 修改者: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / 系统 ID | 创建时间 | 创建者 | 修改时间 | 修改者 | timestamp');
        Observer.Expect('1028', '系統識別碼: {00000000-0000-0000-0000-000000000001}, 建立時間: ''''..'''', 建立者: {00000000-0000-0000-0000-000000000001}, 修改時間: ''''..'''', 修改者: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / 系統識別碼 | 建立時間 | 建立者 | 修改時間 | 修改者 | timestamp');
        Observer.Expect('3076', '系統識別碼: {00000000-0000-0000-0000-000000000001}, 建立時間: ''''..'''', 建立者: {00000000-0000-0000-0000-000000000001}, 修改時間: ''''..'''', 修改者: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / 系統識別碼 | 建立時間 | 建立者 | 修改時間 | 修改者 | timestamp');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_NormalField_CaptionML_EnglishAndGerman_Control()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveLanguages(Observer, 'NormalML', '1033,2057,3081,4105,1031,2055,3079,4103');
        Observer.Expect('1033', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All ENU: X, S Own ENU: X, S No Eng: X / S Three ENU | S Eng ENU | S Two ENU | S All ENU | S Own ENU | S No Eng');
        Observer.Expect('2057', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All ENG: X, S Own ENU: X, S No Eng ENG: X / S Three ENU | S Eng ENU | S Two ENU | S All ENG | S Own ENU | S No Eng ENG');
        Observer.Expect('3081', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All ENU: X, S Own ENA: X, S No Eng ENA: X / S Three ENU | S Eng ENU | S Two ENU | S All ENU | S Own ENA | S No Eng ENA');
        Observer.Expect('4105', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All ENU: X, S Own ENU: X, S No Eng: X / S Three ENU | S Eng ENU | S Two ENU | S All ENU | S Own ENU | S No Eng');
        Observer.Expect('1031', 'S Three DEU: X, S Eng ENU: X, S Two DEU: X, S All DEU: X, S Own ENU: X, S No Eng: X / S Three DEU | S Eng ENU | S Two DEU | S All DEU | S Own ENU | S No Eng');
        Observer.Expect('2055', 'S Three DEU: X, S Eng ENU: X, S Two DEU: X, S All DEU: X, S Own DES: X, S No Eng: X / S Three DEU | S Eng ENU | S Two DEU | S All DEU | S Own DES | S No Eng');
        Observer.Expect('3079', 'S Three DEU: X, S Eng ENU: X, S Two DEU: X, S All DEU: X, S Own ENU: X, S No Eng: X / S Three DEU | S Eng ENU | S Two DEU | S All DEU | S Own ENU | S No Eng');
        Observer.Expect('4103', 'S Three DEU: X, S Eng ENU: X, S Two DEU: X, S All DEU: X, S Own ENU: X, S No Eng: X / S Three DEU | S Eng ENU | S Two DEU | S All DEU | S Own ENU | S No Eng');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_NormalField_CaptionML_FrenchDanishSpanishFinnishItalian_Control()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveLanguages(Observer, 'NormalML', '1036,2060,3084,5132,1030,1034,3082,2058,1035,1040,2064');
        Observer.Expect('1036', 'S Three FRA: X, S Eng ENU: X, S Two ENU: X, S All FRA: X, S Own ENU: X, S No Eng: X / S Three FRA | S Eng ENU | S Two ENU | S All FRA | S Own ENU | S No Eng');
        Observer.Expect('2060', 'S Three FRA: X, S Eng ENU: X, S Two ENU: X, S All FRA: X, S Own FRB: X, S No Eng: X / S Three FRA | S Eng ENU | S Two ENU | S All FRA | S Own FRB | S No Eng');
        Observer.Expect('3084', 'S Three FRA: X, S Eng ENU: X, S Two ENU: X, S All FRA: X, S Own ENU: X, S No Eng: X / S Three FRA | S Eng ENU | S Two ENU | S All FRA | S Own ENU | S No Eng');
        Observer.Expect('5132', 'S Three FRA: X, S Eng ENU: X, S Two ENU: X, S All FRA: X, S Own ENU: X, S No Eng: X / S Three FRA | S Eng ENU | S Two ENU | S All FRA | S Own ENU | S No Eng');
        Observer.Expect('1030', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All DAN: X, S Own ENU: X, S No Eng: X / S Three ENU | S Eng ENU | S Two ENU | S All DAN | S Own ENU | S No Eng');
        Observer.Expect('1034', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All ESP: X, S Own ENU: X, S No Eng: X / S Three ENU | S Eng ENU | S Two ENU | S All ESP | S Own ENU | S No Eng');
        Observer.Expect('3082', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All ESP: X, S Own ESN: X, S No Eng: X / S Three ENU | S Eng ENU | S Two ENU | S All ESP | S Own ESN | S No Eng');
        Observer.Expect('2058', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All ESP: X, S Own ESM: X, S No Eng: X / S Three ENU | S Eng ENU | S Two ENU | S All ESP | S Own ESM | S No Eng');
        Observer.Expect('1035', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All FIN: X, S Own ENU: X, S No Eng: X / S Three ENU | S Eng ENU | S Two ENU | S All FIN | S Own ENU | S No Eng');
        Observer.Expect('1040', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All ITA: X, S Own ENU: X, S No Eng: X / S Three ENU | S Eng ENU | S Two ENU | S All ITA | S Own ENU | S No Eng');
        Observer.Expect('2064', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All ITA: X, S Own ENU: X, S No Eng: X / S Three ENU | S Eng ENU | S Two ENU | S All ITA | S Own ENU | S No Eng');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_NormalField_CaptionML_OtherLanguages_Control()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveLanguages(Observer, 'NormalML', '1043,2067,1044,2068,1053,1046,2070,1045,1049,1050,9242');
        Observer.Expect('1043', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All NLD: X, S Own ENU: X, S No Eng: X / S Three ENU | S Eng ENU | S Two ENU | S All NLD | S Own ENU | S No Eng');
        Observer.Expect('2067', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All NLD: X, S Own NLB: X, S No Eng: X / S Three ENU | S Eng ENU | S Two ENU | S All NLD | S Own NLB | S No Eng');
        Observer.Expect('1044', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All NOR: X, S Own ENU: X, S No Eng: X / S Three ENU | S Eng ENU | S Two ENU | S All NOR | S Own ENU | S No Eng');
        Observer.Expect('2068', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All NOR: X, S Own NON: X, S No Eng: X / S Three ENU | S Eng ENU | S Two ENU | S All NOR | S Own NON | S No Eng');
        Observer.Expect('1053', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All SVE: X, S Own ENU: X, S No Eng: X / S Three ENU | S Eng ENU | S Two ENU | S All SVE | S Own ENU | S No Eng');
        Observer.Expect('1046', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All PTB: X, S Own ENU: X, S No Eng: X / S Three ENU | S Eng ENU | S Two ENU | S All PTB | S Own ENU | S No Eng');
        Observer.Expect('2070', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All PTB: X, S Own PTG: X, S No Eng: X / S Three ENU | S Eng ENU | S Two ENU | S All PTB | S Own PTG | S No Eng');
        Observer.Expect('1045', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All ENU: X, S Own ENU: X, S No Eng: X / S Three ENU | S Eng ENU | S Two ENU | S All ENU | S Own ENU | S No Eng');
        Observer.Expect('1049', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All ENU: X, S Own ENU: X, S No Eng: X / S Three ENU | S Eng ENU | S Two ENU | S All ENU | S Own ENU | S No Eng');
        Observer.Expect('1050', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All ENU: X, S Own ENU: X, S No Eng: X / S Three ENU | S Eng ENU | S Two ENU | S All ENU | S Own ENU | S No Eng');
        Observer.Expect('9242', 'S Three ENU: X, S Eng ENU: X, S Two ENU: X, S All ENU: X, S Own ENU: X, S No Eng: X / S Three ENU | S Eng ENU | S Two ENU | S All ENU | S Own ENU | S No Eng');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_NormalField_CaptionChangedByExtension_ByLanguage_Control()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveLanguages(Observer, 'NormalMerged', '1033,1031,1036,1030,2057');
        Observer.Expect('1033', 'S Capt ML Base: X, S ML Capt Ext: X / S Capt ML Base | S ML Capt Ext');
        Observer.Expect('1031', 'S Capt ML Ext DEU: X, S ML Capt DEU: X / S Capt ML Ext DEU | S ML Capt DEU');
        Observer.Expect('1036', 'S Capt ML Base: X, S ML Capt Ext: X / S Capt ML Base | S ML Capt Ext');
        Observer.Expect('1030', 'S Capt ML Base: X, S ML Capt DAN: X / S Capt ML Base | S ML Capt DAN');
        Observer.Expect('2057', 'S Capt ML Base: X, S ML Capt Ext: X / S Capt ML Base | S ML Capt Ext');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_NormalField_TranslationFile_DanishLanguage_Control()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveLanguages(Observer, 'NormalDanish', '1033,1030');
        Observer.Expect('1033', 'S Dan Class Cap: X, S Dan ML ENU: X, S Dan Eng ENU: X, S Dan None: X, S Dan Mod Ext: X, S Dan Mod Base Ext: X, S Dan Free Cap: X / S Dan Class Cap | S Dan ML ENU | S Dan Eng ENU | S Dan None | S Dan Mod Ext | S Dan Mod Base Ext | S Dan Free Cap');
        Observer.Expect('1030', 'S Dansk Klasse: X, S Dan ML DAN: X, S Dan Eng ENU: X, S Dansk Uden: X, S Dansk Udvidelse: X, S Dansk Kun Basis: X, S Dan Free Cap: X / S Dansk Klasse | S Dan ML DAN | S Dan Eng ENU | S Dansk Uden | S Dansk Udvidelse | S Dansk Kun Basis | S Dan Free Cap');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_NormalField_SystemFieldCaptions_EnglishAndGerman_Control()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveLanguages(Observer, 'NormalSystem', '1033,2057,3081,4105,1078,2068,4103,5132,1031,2055,3079');
        Observer.Expect('1033', 'System ID: {00000000-0000-0000-0000-000000000001}, Created At: ''''..'''', Created By: {00000000-0000-0000-0000-000000000001}, Modified At: ''''..'''', Modified By: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / System ID | Created At | Created By | Modified At | Modified By | timestamp');
        Observer.Expect('2057', 'System ID: {00000000-0000-0000-0000-000000000001}, Created At: ''''..'''', Created By: {00000000-0000-0000-0000-000000000001}, Modified At: ''''..'''', Modified By: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / System ID | Created At | Created By | Modified At | Modified By | timestamp');
        Observer.Expect('3081', 'System ID: {00000000-0000-0000-0000-000000000001}, Created At: ''''..'''', Created By: {00000000-0000-0000-0000-000000000001}, Modified At: ''''..'''', Modified By: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / System ID | Created At | Created By | Modified At | Modified By | timestamp');
        Observer.Expect('4105', 'System ID: {00000000-0000-0000-0000-000000000001}, Created At: ''''..'''', Created By: {00000000-0000-0000-0000-000000000001}, Modified At: ''''..'''', Modified By: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / System ID | Created At | Created By | Modified At | Modified By | timestamp');
        Observer.Expect('1078', 'System ID: {00000000-0000-0000-0000-000000000001}, Created At: ''''..'''', Created By: {00000000-0000-0000-0000-000000000001}, Modified At: ''''..'''', Modified By: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / System ID | Created At | Created By | Modified At | Modified By | timestamp');
        Observer.Expect('2068', 'System ID: {00000000-0000-0000-0000-000000000001}, Created At: ''''..'''', Created By: {00000000-0000-0000-0000-000000000001}, Modified At: ''''..'''', Modified By: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / System ID | Created At | Created By | Modified At | Modified By | timestamp');
        Observer.Expect('4103', 'System ID: {00000000-0000-0000-0000-000000000001}, Created At: ''''..'''', Created By: {00000000-0000-0000-0000-000000000001}, Modified At: ''''..'''', Modified By: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / System ID | Created At | Created By | Modified At | Modified By | timestamp');
        Observer.Expect('5132', 'System ID: {00000000-0000-0000-0000-000000000001}, Created At: ''''..'''', Created By: {00000000-0000-0000-0000-000000000001}, Modified At: ''''..'''', Modified By: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / System ID | Created At | Created By | Modified At | Modified By | timestamp');
        Observer.Expect('1031', 'System-ID: {00000000-0000-0000-0000-000000000001}, Erstellt am: ''''..'''', Erstellt von: {00000000-0000-0000-0000-000000000001}, Geändert am: ''''..'''', Geändert von: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / System-ID | Erstellt am | Erstellt von | Geändert am | Geändert von | timestamp');
        Observer.Expect('2055', 'System-ID: {00000000-0000-0000-0000-000000000001}, Erstellt am: ''''..'''', Erstellt von: {00000000-0000-0000-0000-000000000001}, Geändert am: ''''..'''', Geändert von: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / System-ID | Erstellt am | Erstellt von | Geändert am | Geändert von | timestamp');
        Observer.Expect('3079', 'System-ID: {00000000-0000-0000-0000-000000000001}, Erstellt am: ''''..'''', Erstellt von: {00000000-0000-0000-0000-000000000001}, Geändert am: ''''..'''', Geändert von: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / System-ID | Erstellt am | Erstellt von | Geändert am | Geändert von | timestamp');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_NormalField_SystemFieldCaptions_WesternEurope_Control()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveLanguages(Observer, 'NormalSystem', '1036,2060,3084,1030,1034,3082,2058,1035,1040,2064,1043,2067,1044,1053');
        Observer.Expect('1036', 'ID système: {00000000-0000-0000-0000-000000000001}, Créé à: ''''..'''', Créé par: {00000000-0000-0000-0000-000000000001}, Modifié à: ''''..'''', Modifié par: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / ID système | Créé à | Créé par | Modifié à | Modifié par | timestamp');
        Observer.Expect('2060', 'ID système: {00000000-0000-0000-0000-000000000001}, Créé à: ''''..'''', Créé par: {00000000-0000-0000-0000-000000000001}, Modifié à: ''''..'''', Modifié par: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / ID système | Créé à | Créé par | Modifié à | Modifié par | timestamp');
        Observer.Expect('3084', 'Code système: {00000000-0000-0000-0000-000000000001}, Créé à: ''''..'''', Créé par: {00000000-0000-0000-0000-000000000001}, Modifié à: ''''..'''', Modifié par: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / Code système | Créé à | Créé par | Modifié à | Modifié par | timestamp');
        Observer.Expect('1030', 'System-id: {00000000-0000-0000-0000-000000000001}, Oprettet kl.: ''''..'''', Oprettet af: {00000000-0000-0000-0000-000000000001}, Redigeret kl.: ''''..'''', Redigeret af: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / System-id | Oprettet kl. | Oprettet af | Redigeret kl. | Redigeret af | timestamp');
        Observer.Expect('1034', 'Id. de sistema: {00000000-0000-0000-0000-000000000001}, Hora de creación: ''''..'''', Autor: {00000000-0000-0000-0000-000000000001}, Hora de modificación: ''''..'''', Autor de la modificación: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / Id. de sistema | Hora de creación | Autor | Hora de modificación | Autor de la modificación | timestamp');
        Observer.Expect('3082', 'Id. de sistema: {00000000-0000-0000-0000-000000000001}, Hora de creación: ''''..'''', Autor: {00000000-0000-0000-0000-000000000001}, Hora de modificación: ''''..'''', Autor de la modificación: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / Id. de sistema | Hora de creación | Autor | Hora de modificación | Autor de la modificación | timestamp');
        Observer.Expect('2058', 'Id. de sistema: {00000000-0000-0000-0000-000000000001}, Hora de creación: ''''..'''', Autor: {00000000-0000-0000-0000-000000000001}, Hora de modificación: ''''..'''', Autor de la modificación: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / Id. de sistema | Hora de creación | Autor | Hora de modificación | Autor de la modificación | timestamp');
        Observer.Expect('1035', 'Järjestelmän tunnus: {00000000-0000-0000-0000-000000000001}, Luotu: ''''..'''', Luonut: {00000000-0000-0000-0000-000000000001}, Muokattu: ''''..'''', Muokannut: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / Järjestelmän tunnus | Luotu | Luonut | Muokattu | Muokannut | timestamp');
        Observer.Expect('1040', 'ID sistema: {00000000-0000-0000-0000-000000000001}, Ora creazione: ''''..'''', Autore creazione: {00000000-0000-0000-0000-000000000001}, Ora modifica: ''''..'''', Autore modifica: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / ID sistema | Ora creazione | Autore creazione | Ora modifica | Autore modifica | timestamp');
        Observer.Expect('2064', 'ID sistema: {00000000-0000-0000-0000-000000000001}, Ora creazione: ''''..'''', Autore creazione: {00000000-0000-0000-0000-000000000001}, Ora modifica: ''''..'''', Autore modifica: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / ID sistema | Ora creazione | Autore creazione | Ora modifica | Autore modifica | timestamp');
        Observer.Expect('1043', 'Systeem-id: {00000000-0000-0000-0000-000000000001}, Gemaakt om: ''''..'''', Gemaakt door: {00000000-0000-0000-0000-000000000001}, Gewijzigd op: ''''..'''', Gewijzigd door: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / Systeem-id | Gemaakt om | Gemaakt door | Gewijzigd op | Gewijzigd door | timestamp');
        Observer.Expect('2067', 'Systeem-id: {00000000-0000-0000-0000-000000000001}, Gemaakt om: ''''..'''', Gemaakt door: {00000000-0000-0000-0000-000000000001}, Gewijzigd op: ''''..'''', Gewijzigd door: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / Systeem-id | Gemaakt om | Gemaakt door | Gewijzigd op | Gewijzigd door | timestamp');
        Observer.Expect('1044', 'System-ID: {00000000-0000-0000-0000-000000000001}, Opprettet: ''''..'''', Opprettet av: {00000000-0000-0000-0000-000000000001}, Endret: ''''..'''', Endret av: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / System-ID | Opprettet | Opprettet av | Endret | Endret av | timestamp');
        Observer.Expect('1053', 'System-ID: {00000000-0000-0000-0000-000000000001}, Skapades vid: ''''..'''', Skapades av: {00000000-0000-0000-0000-000000000001}, Ändrades vid: ''''..'''', Ändrades av: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / System-ID | Skapades vid | Skapades av | Ändrades vid | Ändrades av | timestamp');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_NormalField_SystemFieldCaptions_OtherLanguages_Control()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveLanguages(Observer, 'NormalSystem', '1046,2070,1045,1041,1049,1050,9242,2052,1028,3076');
        Observer.Expect('1046', 'ID do Sistema: {00000000-0000-0000-0000-000000000001}, Criação em: ''''..'''', Criação de: {00000000-0000-0000-0000-000000000001}, Modificação em: ''''..'''', Modificação de: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / ID do Sistema | Criação em | Criação de | Modificação em | Modificação de | timestamp');
        Observer.Expect('2070', 'ID do Sistema: {00000000-0000-0000-0000-000000000001}, Criado Em: ''''..'''', Criado Por: {00000000-0000-0000-0000-000000000001}, Modificado Em: ''''..'''', Modificado Por: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / ID do Sistema | Criado Em | Criado Por | Modificado Em | Modificado Por | timestamp');
        Observer.Expect('1045', 'Identyfikator systemu: {00000000-0000-0000-0000-000000000001}, Utworzono o: ''''..'''', Utworzone przez: {00000000-0000-0000-0000-000000000001}, Zmodyfikowano o: ''''..'''', Zmodyfikowane przez: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / Identyfikator systemu | Utworzono o | Utworzone przez | Zmodyfikowano o | Zmodyfikowane przez | timestamp');
        Observer.Expect('1041', 'システム ID: {00000000-0000-0000-0000-000000000001}, 作成日時: ''''..'''', 作成者: {00000000-0000-0000-0000-000000000001}, 変更日時: ''''..'''', 更新者: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / システム ID | 作成日時 | 作成者 | 変更日時 | 更新者 | timestamp');
        Observer.Expect('1049', 'ИД системы: {00000000-0000-0000-0000-000000000001}, Когда создано: ''''..'''', Кем создано: {00000000-0000-0000-0000-000000000001}, Когда изменено: ''''..'''', Кем изменено: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / ИД системы | Когда создано | Кем создано | Когда изменено | Кем изменено | timestamp');
        Observer.Expect('1050', 'ID sustava: {00000000-0000-0000-0000-000000000001}, Izrađeno u: ''''..'''', Autor izrade: {00000000-0000-0000-0000-000000000001}, Izmijenjeno na: ''''..'''', Autor izmjene: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / ID sustava | Izrađeno u | Autor izrade | Izmijenjeno na | Autor izmjene | timestamp');
        Observer.Expect('9242', 'ID sistema: {00000000-0000-0000-0000-000000000001}, Vreme kreiranja: ''''..'''', Autor: {00000000-0000-0000-0000-000000000001}, Vreme izmene: ''''..'''', Autor izmene: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / ID sistema | Vreme kreiranja | Autor | Vreme izmene | Autor izmene | timestamp');
        Observer.Expect('2052', '系统 ID: {00000000-0000-0000-0000-000000000001}, 创建时间: ''''..'''', 创建者: {00000000-0000-0000-0000-000000000001}, 修改时间: ''''..'''', 修改者: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / 系统 ID | 创建时间 | 创建者 | 修改时间 | 修改者 | timestamp');
        Observer.Expect('1028', '系統識別碼: {00000000-0000-0000-0000-000000000001}, 建立時間: ''''..'''', 建立者: {00000000-0000-0000-0000-000000000001}, 修改時間: ''''..'''', 修改者: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / 系統識別碼 | 建立時間 | 建立者 | 修改時間 | 修改者 | timestamp');
        Observer.Expect('3076', '系統識別碼: {00000000-0000-0000-0000-000000000001}, 建立時間: ''''..'''', 建立者: {00000000-0000-0000-0000-000000000001}, 修改時間: ''''..'''', 修改者: {00000000-0000-0000-0000-000000000001}, timestamp: 5 / 系統識別碼 | 建立時間 | 建立者 | 修改時間 | 修改者 | timestamp');
        Observer.Verify();
    end;

    // The names in OnPreReport and in OnAfterGetRecord of a report that sets `CurrReport.Language` (`Inside`) or whose variable sets
    // `Language` (`Outside`), run under `Session`. Zero: not set.
    local procedure ReportNames(Session: Integer; Inside: Integer; Outside: Integer; Flow: Boolean): Text
    var
        LanguageReport: Report "LT QFN Language Report";
        Names: List of [Text];
        SessionLanguage: Integer;
    begin
        SessionLanguage := GlobalLanguage();
        GlobalLanguage(Session);
        LanguageReport.SetUp(Inside, Flow, Names);
        if Outside <> 0 then
            LanguageReport.Language(Outside);
        LanguageReport.Run();
        GlobalLanguage(SessionLanguage);
        exit(Names.Get(1) + ' ; ' + Names.Get(2));
    end;

    local procedure SetLanguage(LanguageId: Integer)
    begin
        GlobalLanguage(LanguageId);
    end;

    local procedure SetLanguageAndName(LanguageId: Integer): Text
    begin
        SetLanguage(1033);
        GlobalLanguage(LanguageId);
        exit(LanguageAndNames());
    end;

    // GlobalLanguage, the caption of SystemCreatedBy (FlowField, field itself) and of a field with CaptionML ENU and DEU (the same).
    local procedure LanguageAndNames(): Text
    var
        FlowSystem: Query "LT QFN System Fields";
        NormalSystem: Query "LT QFN Text Control";
        FlowQuery: Query "LT QFN Cap Flow";
        NormalQuery: Query "LT QFN Cap Normal";
    begin
        exit(Format(GlobalLanguage()) + ': ' + FlowSystem.ColumnCaption(SysCreatedBy) + ' | ' + NormalSystem.ColumnCaption(SysCreatedBy) + ' | ' +
            FlowQuery.ColumnCaption(Two) + ' | ' + NormalQuery.ColumnCaption(Two));
    end;

    [Test]
    procedure GetFilters_FlowField_LanguageOfTheReport()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('1033 report 1031', ReportNames(1033, 1031, 0, true));
        Observer.Observe('1031 report 1033', ReportNames(1031, 1033, 0, true));
        Observer.Observe('1031 report 1036', ReportNames(1031, 1036, 0, true));
        Observer.Observe('1036 report 1031', ReportNames(1036, 1031, 0, true));
        Observer.Observe('1031 report 1045', ReportNames(1031, 1045, 0, true));
        Observer.Expect('1033 report 1031', 'Created By | S Two DEU: X | S Three DEU | S All DEU | S ML Capt DEU ; Created By | S Two DEU: X | S Three DEU | S All DEU | S ML Capt DEU');
        Observer.Expect('1031 report 1033', 'Erstellt von | S Two ENU: X | S Three ENU | S All ENU | S ML Capt Ext ; Erstellt von | S Two ENU: X | S Three ENU | S All ENU | S ML Capt Ext');
        Observer.Expect('1031 report 1036', 'Erstellt von | S Two DEU: X | S Three FRA | S All FRA | S ML Capt DEU ; Erstellt von | S Two DEU: X | S Three FRA | S All FRA | S ML Capt DEU');
        Observer.Expect('1036 report 1031', 'Créé par | S Two DEU: X | S Three DEU | S All DEU | S ML Capt DEU ; Créé par | S Two DEU: X | S Three DEU | S All DEU | S ML Capt DEU');
        Observer.Expect('1031 report 1045', 'Erstellt von | S Two DEU: X | S Three DEU | S All DEU | S ML Capt DEU ; Erstellt von | S Two DEU: X | S Three DEU | S All DEU | S ML Capt DEU');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_NormalField_LanguageOfTheReport_Control()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('1033 report 1031', ReportNames(1033, 1031, 0, false));
        Observer.Observe('1031 report 1033', ReportNames(1031, 1033, 0, false));
        Observer.Observe('1031 report 1036', ReportNames(1031, 1036, 0, false));
        Observer.Observe('1036 report 1031', ReportNames(1036, 1031, 0, false));
        Observer.Observe('1031 report 1045', ReportNames(1031, 1045, 0, false));
        Observer.Expect('1033 report 1031', 'Created By | S Two DEU: X | S Three DEU | S All DEU | S ML Capt DEU ; Created By | S Two DEU: X | S Three DEU | S All DEU | S ML Capt DEU');
        Observer.Expect('1031 report 1033', 'Erstellt von | S Two ENU: X | S Three ENU | S All ENU | S ML Capt Ext ; Erstellt von | S Two ENU: X | S Three ENU | S All ENU | S ML Capt Ext');
        Observer.Expect('1031 report 1036', 'Erstellt von | S Two DEU: X | S Three FRA | S All FRA | S ML Capt DEU ; Erstellt von | S Two DEU: X | S Three FRA | S All FRA | S ML Capt DEU');
        Observer.Expect('1036 report 1031', 'Créé par | S Two DEU: X | S Three DEU | S All DEU | S ML Capt DEU ; Créé par | S Two DEU: X | S Three DEU | S All DEU | S ML Capt DEU');
        Observer.Expect('1031 report 1045', 'Erstellt von | S Two DEU: X | S Three DEU | S All DEU | S ML Capt DEU ; Erstellt von | S Two DEU: X | S Three DEU | S All DEU | S ML Capt DEU');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_FlowField_LanguageOfTheReportVariable()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('1033 variable 1031', ReportNames(1033, 0, 1031, true));
        Observer.Observe('1031 variable 1036', ReportNames(1031, 0, 1036, true));
        Observer.Expect('1033 variable 1031', 'Created By | S Two DEU: X | S Three DEU | S All DEU | S ML Capt DEU ; Created By | S Two DEU: X | S Three DEU | S All DEU | S ML Capt DEU');
        Observer.Expect('1031 variable 1036', 'Erstellt von | S Two DEU: X | S Three FRA | S All FRA | S ML Capt DEU ; Erstellt von | S Two DEU: X | S Three FRA | S All FRA | S ML Capt DEU');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_NormalField_LanguageOfTheReportVariable_Control()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('1033 variable 1031', ReportNames(1033, 0, 1031, false));
        Observer.Observe('1031 variable 1036', ReportNames(1031, 0, 1036, false));
        Observer.Expect('1033 variable 1031', 'Created By | S Two DEU: X | S Three DEU | S All DEU | S ML Capt DEU ; Created By | S Two DEU: X | S Three DEU | S All DEU | S ML Capt DEU');
        Observer.Expect('1031 variable 1036', 'Erstellt von | S Two DEU: X | S Three FRA | S All FRA | S ML Capt DEU ; Erstellt von | S Two DEU: X | S Three FRA | S All FRA | S ML Capt DEU');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_SystemFieldCaptions_LanguageSetInACalledProcedure()
    var
        Observer: Codeunit "Probe Observer";
        SessionLanguage: Integer;
        Names: array[3] of Text;
    begin
        Initialize();
        SessionLanguage := GlobalLanguage();
        SetLanguage(1031);
        Names[1] := LanguageAndNames();
        Names[2] := SetLanguageAndName(1036);
        GlobalLanguage(1031);
        SetLanguage(1033);
        Names[3] := LanguageAndNames();
        GlobalLanguage(SessionLanguage);
        Observer.Observe('1031 in the called procedure', Names[1]);
        Observer.Observe('1036 inside it', Names[2]);
        Observer.Observe('1031 here, then 1033 in the called procedure', Names[3]);
        Observer.Expect('1031 in the called procedure', '1031: Created By | Created By | S Two DEU | S Two DEU');
        Observer.Expect('1036 inside it', '1036: Créé par | Créé par | S Two ENU | S Two ENU');
        Observer.Expect('1031 here, then 1033 in the called procedure', '1033: Erstellt von | Erstellt von | S Two ENU | S Two ENU');
        Observer.Verify();
    end;

    // An error that is caught ends what the failed code set for the platform's own texts, although GlobalLanguage() keeps the value.
    [Test]
    procedure GetFilters_SystemFieldCaptions_LanguageSetBeforeAnError()
    var
        Observer: Codeunit "Probe Observer";
        SessionLanguage: Integer;
        Names: array[9] of Text;
    begin
        Initialize();
        SessionLanguage := GlobalLanguage();
        GlobalLanguage(1033);
        asserterror SetLanguageAndFail(1031);
        Names[1] := LanguageAndNames();
        GlobalLanguage(1036);
        asserterror SetLanguageAndFail(1031);
        Names[2] := LanguageAndNames();
        GlobalLanguage(1033);
        if TrySetLanguageAndFail(1031) then;
        Names[3] := LanguageAndNames();
        GlobalLanguage(1036);
        if TrySetLanguageAndFail(1031) then;
        Names[4] := LanguageAndNames();
        GlobalLanguage(1036);
        if TrySetLanguage(1031) then;
        Names[5] := LanguageAndNames();
        GlobalLanguage(1036);
        asserterror Codeunit.Run(Codeunit::"LT QFN Language And Fail");
        Names[6] := LanguageAndNames();
        GlobalLanguage(1036);
        asserterror begin
            GlobalLanguage(1031);
            Error('x');
        end;
        Names[7] := LanguageAndNames();
        GlobalLanguage(1036);
        asserterror begin
            GlobalLanguage(1031);
            asserterror begin
                GlobalLanguage(1033);
                Error('x');
            end;
            Names[8] := LanguageAndNames();
            Error('x');
        end;
        GlobalLanguage(1036);
        asserterror begin
            GlobalLanguage(1033);
            Error('x');
        end;
        GlobalLanguage(1031);
        Names[9] := LanguageAndNames();
        GlobalLanguage(SessionLanguage);
        Observer.Observe('asserterror on a procedure', Names[1]);
        Observer.Observe('1036 here, then asserterror on a procedure', Names[2]);
        Observer.Observe('TryFunction that fails', Names[3]);
        Observer.Observe('1036 here, then a TryFunction that fails', Names[4]);
        Observer.Observe('TryFunction that ends', Names[5]);
        Observer.Observe('Codeunit.Run that fails', Names[6]);
        Observer.Observe('1036 here, then an asserterror block', Names[7]);
        Observer.Observe('inside an asserterror block', Names[8]);
        Observer.Observe('set again after the block', Names[9]);
        Observer.Expect('asserterror on a procedure', '1031: Created By | Created By | S Two DEU | S Two DEU');
        Observer.Expect('1036 here, then asserterror on a procedure', '1031: Créé par | Créé par | S Two DEU | S Two DEU');
        Observer.Expect('TryFunction that fails', '1031: Created By | Created By | S Two DEU | S Two DEU');
        Observer.Expect('1036 here, then a TryFunction that fails', '1031: Créé par | Créé par | S Two DEU | S Two DEU');
        Observer.Expect('TryFunction that ends', '1031: Créé par | Créé par | S Two DEU | S Two DEU');
        Observer.Expect('Codeunit.Run that fails', '1031: Créé par | Créé par | S Two DEU | S Two DEU');
        Observer.Expect('1036 here, then an asserterror block', '1031: Créé par | Créé par | S Two DEU | S Two DEU');
        Observer.Expect('inside an asserterror block', '1033: Erstellt von | Erstellt von | S Two ENU | S Two ENU');
        Observer.Expect('set again after the block', '1031: Erstellt von | Erstellt von | S Two DEU | S Two DEU');
        Observer.Verify();
    end;

    // This test leaves the session in German for the next one.
    [Test]
    procedure GetFilters_SystemFieldCaptions_LanguageSetForTheNextTest()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        GlobalLanguage(1031);
        Observer.Observe('1031 set here', LanguageAndNames());
        Observer.Expect('1031 set here', '1031: Erstellt von | Erstellt von | S Two DEU | S Two DEU');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilters_SystemFieldCaptions_LanguageSetInThePreviousTest()
    var
        Observer: Codeunit "Probe Observer";
        Names: Text;
    begin
        Initialize();
        Names := LanguageAndNames();
        GlobalLanguage(1033);
        Observer.Observe('1031 set in the previous test', Names);
        Observer.Expect('1031 set in the previous test', '1031: Created By | Created By | S Two DEU | S Two DEU');
        Observer.Verify();
    end;

    local procedure SetLanguageAndFail(LanguageId: Integer)
    begin
        GlobalLanguage(LanguageId);
        Error('x');
    end;

    [TryFunction]
    local procedure TrySetLanguageAndFail(LanguageId: Integer)
    begin
        SetLanguageAndFail(LanguageId);
    end;

    [TryFunction]
    local procedure TrySetLanguage(LanguageId: Integer)
    begin
        GlobalLanguage(LanguageId);
    end;
}

codeunit 66966 "LT QFN Language And Fail"
{
    trigger OnRun()
    begin
        GlobalLanguage(1031);
        Error('x');
    end;
}
