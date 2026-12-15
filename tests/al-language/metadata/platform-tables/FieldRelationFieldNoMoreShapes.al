// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tablerelation-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160, support app); table 97045 "LT ERN Item" of ExtRelationEnumNamespace_Targets.al, named
//   with its namespace; "LT LM XA Setup" (XApp A), extended here. Own objects 84300..84339 without 84316: the related tables 84300..84318,
//   the source tables and table extensions 84319..84335 and the test codeunits 84338 and 84339. 84336 and 84337 are free.
// local object: the source fields, their TableRelation, and the type, key and properties of both tables are what the tests measure.
// Probe (AL Runner issue 10396): Field.RelationTableNo and Field.RelationFieldNo of the TableRelation shapes that had no cell yet. A
//   companion of the FieldRelationFieldNo*.al files in this folder and of corpus pull request 2274 (a related table of another app).
// Each test reads one field with Record.Get on the Field table and asserts three readings:
//     <cell>_reltable    Field.RelationTableNo
//     <cell>_relfield    Field.RelationFieldNo
//     <cell>_database    Database::<related table>: for a conditional relation the table of its first branch, for a relation set with
//                        modify() the table that RelationTableNo is expected to name
//   The comment of each test has the first two, as RelationTableNo/RelationFieldNo.
// EVERY ASSERTED VALUE IS A PREDICTION until this pull request's CI run is green: the related table and 0 for a relation that names no
//   field, the number of the field for one that names one, and 0/0 for a conditional relation.
// Cells, by the name of the test FieldTable_<Group>_<Cell>, and the ground of the prediction:
//   OwnTable     a relation onto the field's own table: plain, with where(), conditional, on a FlowFilter, onto a key of two fields; in a
//                table extension of this app's table and of Business Relation (Base Application), also onto the table it extends; and two
//                fields that Base Application declares. Ground: none, no field onto its own table was read before. The two NamedKey and
//                Named cells are controls.
//   Where        where() with two or three conditions (const, filter and field) and with a condition on a key field. Ground: one condition
//                was read before (FieldRelationFieldNo.al and corpus pull request 2274).
//   Type         a source field of type Guid, Option, Enum, Date, DateTime, Time, BigInteger, Decimal, Boolean, RecordId, Text[250] and
//                Code[7] onto a key of the same type and onto Vendor (key Code[20]); Duration, DateFormula and Media onto Vendor; six of the
//                types onto a Base Application table. Ground: for the two lengths the lengths read before; for the other types none.
//                GuidOntoUser is a control.
//   Modify       a table extension sets the TableRelation of an existing field with modify(). WEAK: before, only RelationTableNo was read,
//                for a field that already has a relation, and only for two tables of this app (TestTableExtFieldTableRelation.al: the table
//                of the first relation). For a field without a relation, and for a field of another app, there is no ground.
//   State        a related table that is obsolete (Pending), temporary or Internal, a source field that is obsolete (Pending or Removed) or
//                not enabled, and a temporary source table. WEAK: no ground but the general rule.
//   Namespace    the related table named with its namespace. Ground: the same tables without it; the form itself was not read before.
//   Combined     two shapes of pull request 2274 in one field, extensions of XApp A's and Business Foundation's tables, and fields that
//                Base Application declares onto tables of System Application and Business Foundation. Ground: each part alone; for the two
//                Base Application fields none.
//   Conditional  branches with a where(), three and four branches, and one of two branches that names a field; one branch and no else,
//                with a filter or two conditions in the if, plain and with a named field; a filter condition with an else; and
//                three fields that Base Application declares with one branch and a filter condition. Ground: every conditional relation
//                read before is 0/0: two branches, and one branch with a const condition. One branch with a filter condition was not read.
// The compiler rejects (AL 18.1; AL0844 tried with runtime 16.1 and 18.0, the others with 18.0):
//   - TableRelation on a Blob or TableFilter field: AL0844. It accepts every other pair of the types above, also two unlike types.
//   - a TableRelation that names a table of this app with ObsoleteState = Removed: AL0433.
//   - ValidateTableRelation next to TableRelation in modify(): AL0246.
//   - a field() condition in the if of a conditional relation: AL0489, it takes const() and filter() only.
// Nothing is written and no row is read but those of the Field table.
// Not measured:
//   - modify() with a where(), by two extensions at once, or on a field whose own relation is conditional;
//   - a FlowField onto a key of two fields; TestTableRelation = false or a FlowField in a table extension;
//   - NotBlank, ValidateTableRelation or TestTableRelation on a relation onto the own table;
//   - source fields of type MediaSet, Char or Byte; keys of type Duration, DateFormula, Char or Byte;
//   - external tables, Removed tables of another app, and tables that are Internal in another app;
//   - a where() with four or more conditions; a conditional relation with five or more branches, or with three or more conditions in an if;
//   - RecordRef, filter and page reads of these fields, and FieldRef.Relation().
// BC versions: 27, 28, 29 by CI
table 84300 "MD RelMore Code"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Kind; Option)
        {
            OptionMembers = A,B;
        }
        field(3; "Group Code"; Code[20]) { }
        field(4; Amount; Integer) { }
        field(5; "Vendor No."; Code[20]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 84301 "MD RelMore Two Keys"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; First; Code[20]) { }
        field(2; Second; Code[20]) { }
        field(3; Kind; Option)
        {
            OptionMembers = A,B;
        }
        field(4; "Group Code"; Code[20]) { }
    }

    keys
    {
        key(PK; First, Second) { Clustered = true; }
    }
}

enum 84302 "MD RelMore Kind"
{
    Extensible = false;

    value(0; A) { }
    value(1; B) { }
}

table 84303 "MD RelMore Key Guid"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key Value"; Guid) { }
    }

    keys
    {
        key(PK; "Key Value") { Clustered = true; }
    }
}

table 84304 "MD RelMore Key Option"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key Value"; Option)
        {
            OptionMembers = A,B;
        }
    }

    keys
    {
        key(PK; "Key Value") { Clustered = true; }
    }
}

table 84305 "MD RelMore Key Enum"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key Value"; Enum "MD RelMore Kind") { }
    }

    keys
    {
        key(PK; "Key Value") { Clustered = true; }
    }
}

table 84306 "MD RelMore Key Date"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key Value"; Date) { }
    }

    keys
    {
        key(PK; "Key Value") { Clustered = true; }
    }
}

table 84307 "MD RelMore Key DateTime"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key Value"; DateTime) { }
    }

    keys
    {
        key(PK; "Key Value") { Clustered = true; }
    }
}

table 84308 "MD RelMore Key Time"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key Value"; Time) { }
    }

    keys
    {
        key(PK; "Key Value") { Clustered = true; }
    }
}

table 84309 "MD RelMore Key BigInteger"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key Value"; BigInteger) { }
    }

    keys
    {
        key(PK; "Key Value") { Clustered = true; }
    }
}

table 84310 "MD RelMore Key Decimal"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key Value"; Decimal) { }
    }

    keys
    {
        key(PK; "Key Value") { Clustered = true; }
    }
}

table 84311 "MD RelMore Key Boolean"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key Value"; Boolean) { }
    }

    keys
    {
        key(PK; "Key Value") { Clustered = true; }
    }
}

table 84312 "MD RelMore Key RecordId"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key Value"; RecordId) { }
    }

    keys
    {
        key(PK; "Key Value") { Clustered = true; }
    }
}

table 84313 "MD RelMore Key Text250"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key Value"; Text[250]) { }
    }

    keys
    {
        key(PK; "Key Value") { Clustered = true; }
    }
}

table 84314 "MD RelMore Key Code7"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key Value"; Code[7]) { }
    }

    keys
    {
        key(PK; "Key Value") { Clustered = true; }
    }
}

table 84315 "MD RelMore Pending Key"
{
    DataClassification = SystemMetadata;
    ObsoleteState = Pending;
    ObsoleteReason = 'the property is under test';
    ObsoleteTag = '1.0';

    fields
    {
        field(1; "Code"; Code[20]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 84317 "MD RelMore Temporary Key"
{
    DataClassification = SystemMetadata;
    TableType = Temporary;

    fields
    {
        field(1; "Code"; Code[20]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 84318 "MD RelMore Internal Key"
{
    DataClassification = SystemMetadata;
    Access = Internal;

    fields
    {
        field(1; "Code"; Code[20]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 84319 "MD RelMore Self"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Kind; Option)
        {
            OptionMembers = A,B;
        }
        field(3; "Group Code"; Code[20]) { }
        field(4; Description; Text[30]) { }
        field(10; Plain; Code[20])
        {
            TableRelation = "MD RelMore Self";
        }
        field(11; WhereConst; Code[20])
        {
            TableRelation = "MD RelMore Self" where(Kind = const(A));
        }
        field(12; WhereField; Code[20])
        {
            TableRelation = "MD RelMore Self" where("Group Code" = field("Group Code"));
        }
        field(13; WhereFilter; Code[20])
        {
            TableRelation = "MD RelMore Self" where("No." = filter('A*'));
        }
        field(14; NamedKey; Code[20])
        {
            TableRelation = "MD RelMore Self"."No.";
        }
        field(16; FlowFilter; Code[20])
        {
            FieldClass = FlowFilter;
            TableRelation = "MD RelMore Self";
        }
        field(18; Conditional; Code[20])
        {
            TableRelation = if (Kind = const(A)) "MD RelMore Self" else Vendor;
        }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 84320 "MD RelMore Self Two Keys"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Parent Code"; Code[20])
        {
            TableRelation = "MD RelMore Self Two Keys";
        }
        field(2; "Code"; Code[20]) { }
        field(10; Plain; Code[20])
        {
            TableRelation = "MD RelMore Self Two Keys";
        }
        field(11; WhereKeyField; Code[20])
        {
            TableRelation = "MD RelMore Self Two Keys" where("Parent Code" = field("Parent Code"));
        }
    }

    keys
    {
        key(PK; "Parent Code", "Code") { Clustered = true; }
    }
}

tableextension 84321 "MD RelMore Self Ext" extends "MD RelMore Self"
{
    fields
    {
        field(84319; ExtPlain; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = "MD RelMore Self";
        }
    }
}

table 84323 "MD RelMore Where Source"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Kind; Option)
        {
            OptionMembers = A,B;
        }
        field(3; "Group Code"; Code[20]) { }
        field(4; "Vendor No."; Code[20]) { }
        field(10; VendorConstConst; Code[20])
        {
            TableRelation = Vendor where("Country/Region Code" = const('XX'), "Language Code" = const('YY'));
        }
        field(11; VendorConstFilter; Code[20])
        {
            TableRelation = Vendor where("Country/Region Code" = const('XX'), "Currency Code" = filter('A*|B*'));
        }
        field(12; VendorConstField; Code[20])
        {
            TableRelation = Vendor where("Country/Region Code" = const('XX'), "Vendor Posting Group" = field("Group Code"));
        }
        field(13; VendorFilterFilter; Code[20])
        {
            TableRelation = Vendor where("Currency Code" = filter('A*|B*'), City = filter('<>X'));
        }
        field(14; VendorFilterField; Code[20])
        {
            TableRelation = Vendor where("Currency Code" = filter('A*|B*'), "Vendor Posting Group" = field("Group Code"));
        }
        field(15; VendorFieldField; Code[20])
        {
            TableRelation = Vendor where("Vendor Posting Group" = field("Group Code"), "Pay-to Vendor No." = field("Vendor No."));
        }
        field(16; VendorConstConstConst; Code[20])
        {
            TableRelation = Vendor where("Country/Region Code" = const('XX'), "Language Code" = const('YY'), City = const('Z'));
        }
        field(17; VendorConstFilterField; Code[20])
        {
            TableRelation = Vendor where("Country/Region Code" = const('XX'), "Currency Code" = filter('A*|B*'), "Vendor Posting Group" = field("Group Code"));
        }
        field(18; VendorKeyConst; Code[20])
        {
            TableRelation = Vendor where("No." = const('X'));
        }
        field(19; VendorKeyFilter; Code[20])
        {
            TableRelation = Vendor where("No." = filter('A*'));
        }
        field(20; VendorKeyField; Code[20])
        {
            TableRelation = Vendor where("No." = field("Vendor No."));
        }
        field(21; DimValueKeyFilter; Code[20])
        {
            TableRelation = "Dimension Value" where("Dimension Code" = filter('A*'));
        }
        field(22; DimValueKeyField; Code[20])
        {
            TableRelation = "Dimension Value" where("Dimension Code" = field("Group Code"));
        }
        field(23; DimValueKeyConstAndConst; Code[20])
        {
            TableRelation = "Dimension Value" where("Dimension Code" = const('X'), Blocked = const(false));
        }
        field(24; DimValueKeyFieldAndConst; Code[20])
        {
            TableRelation = "Dimension Value" where("Dimension Code" = field("Group Code"), Blocked = const(false));
        }
        field(25; DimValueKeyFilterAndField; Code[20])
        {
            TableRelation = "Dimension Value" where("Dimension Code" = filter('A*'), Name = field("Group Code"));
        }
        field(26; DimValueKeyFieldConstFilter; Code[20])
        {
            TableRelation = "Dimension Value" where("Dimension Code" = field("Group Code"), Blocked = const(false), "Dimension Value Type" = filter(Standard | Total));
        }
        field(27; OwnConstConst; Code[20])
        {
            TableRelation = "MD RelMore Code" where(Kind = const(A), Amount = const(1));
        }
        field(28; OwnConstField; Code[20])
        {
            TableRelation = "MD RelMore Code" where(Kind = const(A), "Group Code" = field("Group Code"));
        }
        field(29; OwnConstFilterField; Code[20])
        {
            TableRelation = "MD RelMore Code" where(Kind = const(A), Amount = filter('1..5'), "Group Code" = field("Group Code"));
        }
        field(30; OwnKeyFieldAndConst; Code[20])
        {
            TableRelation = "MD RelMore Two Keys" where(First = field("Group Code"), Kind = const(A));
        }
        field(31; OwnBothKeyFields; Code[20])
        {
            TableRelation = "MD RelMore Two Keys" where(First = field("Group Code"), Second = field("Vendor No."));
        }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 84324 "MD RelMore Type Source"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(10; GuidOntoSameType; Guid)
        {
            TableRelation = "MD RelMore Key Guid";
        }
        field(11; OptionOntoSameType; Option)
        {
            OptionMembers = A,B;
            TableRelation = "MD RelMore Key Option";
        }
        field(12; EnumOntoSameType; Enum "MD RelMore Kind")
        {
            TableRelation = "MD RelMore Key Enum";
        }
        field(13; DateOntoSameType; Date)
        {
            TableRelation = "MD RelMore Key Date";
        }
        field(14; DateTimeOntoSameType; DateTime)
        {
            TableRelation = "MD RelMore Key DateTime";
        }
        field(15; TimeOntoSameType; Time)
        {
            TableRelation = "MD RelMore Key Time";
        }
        field(16; BigIntegerOntoSameType; BigInteger)
        {
            TableRelation = "MD RelMore Key BigInteger";
        }
        field(17; DecimalOntoSameType; Decimal)
        {
            TableRelation = "MD RelMore Key Decimal";
        }
        field(18; BooleanOntoSameType; Boolean)
        {
            TableRelation = "MD RelMore Key Boolean";
        }
        field(19; RecordIdOntoSameType; RecordId)
        {
            TableRelation = "MD RelMore Key RecordId";
        }
        field(20; Text250OntoSameType; Text[250])
        {
            TableRelation = "MD RelMore Key Text250";
        }
        field(21; Code7OntoSameType; Code[7])
        {
            TableRelation = "MD RelMore Key Code7";
        }
        field(22; GuidOntoCode20; Guid)
        {
            TableRelation = Vendor;
        }
        field(23; OptionOntoCode20; Option)
        {
            OptionMembers = A,B;
            TableRelation = Vendor;
        }
        field(24; EnumOntoCode20; Enum "MD RelMore Kind")
        {
            TableRelation = Vendor;
        }
        field(25; DateOntoCode20; Date)
        {
            TableRelation = Vendor;
        }
        field(26; DateTimeOntoCode20; DateTime)
        {
            TableRelation = Vendor;
        }
        field(27; TimeOntoCode20; Time)
        {
            TableRelation = Vendor;
        }
        field(28; BigIntegerOntoCode20; BigInteger)
        {
            TableRelation = Vendor;
        }
        field(29; DecimalOntoCode20; Decimal)
        {
            TableRelation = Vendor;
        }
        field(30; BooleanOntoCode20; Boolean)
        {
            TableRelation = Vendor;
        }
        field(31; RecordIdOntoCode20; RecordId)
        {
            TableRelation = Vendor;
        }
        field(32; Text250OntoCode20; Text[250])
        {
            TableRelation = Vendor;
        }
        field(33; Code7OntoCode20; Code[7])
        {
            TableRelation = Vendor;
        }
        field(34; DurationOntoCode20; Duration)
        {
            TableRelation = Vendor;
        }
        field(35; DateFormulaOntoCode20; DateFormula)
        {
            TableRelation = Vendor;
        }
        field(36; MediaOntoCode20; Media)
        {
            TableRelation = Vendor;
        }
        field(37; GuidOntoBaseApp; Guid)
        {
            TableRelation = "Interaction Merge Data";
        }
        field(38; EnumOntoBaseApp; Enum "Service Document Status")
        {
            TableRelation = "Service Status Priority Setup";
        }
        field(39; DateOntoBaseApp; Date)
        {
            TableRelation = "Accounting Period";
        }
        field(40; BigIntegerOntoBaseApp; BigInteger)
        {
            TableRelation = "Change Log Entry";
        }
        field(41; DecimalOntoBaseApp; Decimal)
        {
            TableRelation = "Memoized Result";
        }
        field(42; RecordIdOntoBaseApp; RecordId)
        {
            TableRelation = "Standard Address";
        }
        field(43; Code20OntoGuid; Code[20])
        {
            TableRelation = "MD RelMore Key Guid";
        }
        field(44; GuidOntoUser; Guid)
        {
            TableRelation = User;
        }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 84325 "MD RelMore Modify Base"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Kind; Option)
        {
            OptionMembers = A,B;
        }
        field(10; BareToVendor; Code[20]) { }
        field(11; BareToOwn; Code[20]) { }
        field(12; BareToTwoKeys; Code[20]) { }
        field(13; BareToConditional; Code[20]) { }
        field(20; OwnThenVendor; Code[20])
        {
            TableRelation = "MD RelMore Code";
        }
        field(21; VendorThenOwn; Code[20])
        {
            TableRelation = Vendor;
        }
        field(22; VendorThenVendor; Code[20])
        {
            TableRelation = Vendor;
        }
        field(23; VendorThenConditional; Code[20])
        {
            TableRelation = Vendor;
        }
        field(24; NamedThenVendor; Code[20])
        {
            TableRelation = "MD RelMore Two Keys".Second;
        }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

tableextension 84326 "MD RelMore Modify Ext" extends "MD RelMore Modify Base"
{
    fields
    {
        modify(BareToVendor)
        {
            TableRelation = Vendor;
        }
        modify(BareToOwn)
        {
            TableRelation = "MD RelMore Code";
        }
        modify(BareToTwoKeys)
        {
            TableRelation = "MD RelMore Two Keys";
        }
        modify(BareToConditional)
        {
            TableRelation = if (Kind = const(A)) Vendor;
        }
        modify(OwnThenVendor)
        {
            TableRelation = Vendor;
        }
        modify(VendorThenOwn)
        {
            TableRelation = "MD RelMore Code";
        }
        modify(VendorThenVendor)
        {
            TableRelation = Vendor;
        }
        modify(VendorThenConditional)
        {
            TableRelation = if (Kind = const(A)) "MD RelMore Code";
        }
        modify(NamedThenVendor)
        {
            TableRelation = Vendor;
        }
    }
}

tableextension 84322 "MD RelMore Business Rel. Ext" extends "Business Relation"
{
    fields
    {
        field(84322; "MD RelMore Plain"; Code[10])
        {
            DataClassification = SystemMetadata;
            TableRelation = "Business Relation";
        }
        field(84323; "MD RelMore Const"; Code[10])
        {
            DataClassification = SystemMetadata;
            TableRelation = "Business Relation" where(Description = const('X'));
        }
        field(84324; "MD RelMore Field"; Code[10])
        {
            DataClassification = SystemMetadata;
            TableRelation = "Business Relation" where(Description = field(Description));
        }
        field(84325; "MD RelMore Named"; Code[10])
        {
            DataClassification = SystemMetadata;
            TableRelation = "Business Relation"."Code";
        }
        modify(Description)
        {
            TableRelation = "MD RelMore Code";
        }
    }
}

tableextension 84327 "MD RelMore Cont. Rel. Ext" extends "Contact Business Relation"
{
    fields
    {
        modify("Business Relation Code")
        {
            TableRelation = "MD RelMore Code";
        }
    }
}

table 84328 "MD RelMore State Source"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(10; PendingTable; Code[20])
        {
#pragma warning disable AL0432 // the related table is obsolete; that is under test
            TableRelation = "MD RelMore Pending Key";
#pragma warning restore AL0432
        }
        field(12; TemporaryTable; Code[20])
        {
            TableRelation = "MD RelMore Temporary Key";
        }
        field(13; InternalTable; Code[20])
        {
            TableRelation = "MD RelMore Internal Key";
        }
        field(14; PendingField; Code[20])
        {
            TableRelation = Vendor;
            ObsoleteState = Pending;
            ObsoleteReason = 'the property is under test';
            ObsoleteTag = '1.0';
        }
        field(15; RemovedField; Code[20])
        {
            TableRelation = Vendor;
            ObsoleteState = Removed;
            ObsoleteReason = 'the property is under test';
            ObsoleteTag = '1.0';
        }
        field(16; DisabledField; Code[20])
        {
            TableRelation = Vendor;
            Enabled = false;
        }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 84329 "MD RelMore Temporary Source"
{
    DataClassification = SystemMetadata;
    TableType = Temporary;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(10; VendorNo; Code[20])
        {
            TableRelation = Vendor;
        }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 84330 "MD RelMore Mixed Source"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Kind; Option)
        {
            OptionMembers = A,B;
        }
        field(3; "Group Code"; Code[20]) { }
        field(4; Level; Integer) { }
        field(10; NsVendor; Code[20])
        {
            TableRelation = Microsoft.Purchases.Vendor.Vendor;
        }
        field(11; NsDimValueWhere; Code[20])
        {
            TableRelation = Microsoft.Finance.Dimension."Dimension Value" where("Dimension Code" = const('X'));
        }
        field(12; NsOwnTable; Code[20])
        {
            TableRelation = ALLanguage.Coverage.ErnTargets."LT ERN Item";
        }
        field(20; FilterWhere; Code[20])
        {
            FieldClass = FlowFilter;
            TableRelation = Vendor where("Country/Region Code" = const('XX'));
        }
        field(21; FilterTwoKeys; Code[20])
        {
            FieldClass = FlowFilter;
            TableRelation = "Dimension Value";
        }
        field(22; FlowWhere; Code[20])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("MD RelMore Code"."Vendor No." where("Code" = field("No.")));
            TableRelation = Vendor where("Country/Region Code" = const('XX'));
            Editable = false;
        }
        field(30; WhereInBranches; Code[20])
        {
            TableRelation = if (Kind = const(A)) Vendor where("Country/Region Code" = const('XX')) else Customer where("Country/Region Code" = field("Group Code"));
        }
        field(31; ThreeBranches; Code[20])
        {
            TableRelation = if (Kind = const(A)) Vendor else if (Kind = const(B)) Customer else "MD RelMore Code";
        }
        field(32; FourBranches; Code[20])
        {
            TableRelation = if (Level = const(1)) Vendor else if (Level = const(2)) Customer else if (Level = const(3)) "MD RelMore Code" else "MD RelMore Two Keys";
        }
        field(33; ElseNamesField; Code[20])
        {
            TableRelation = if (Kind = const(A)) Vendor else "MD RelMore Two Keys".Second;
        }
        field(34; FirstNamesField; Code[20])
        {
            TableRelation = if (Kind = const(A)) "MD RelMore Two Keys".Second else Vendor;
        }
        field(35; FilterOneBranch; Code[20])
        {
            TableRelation = if (Kind = filter(A | B)) Vendor;
        }
        field(36; FilterOneBranchNotBlank; Code[20])
        {
            TableRelation = if ("Group Code" = filter(<> '')) Vendor;
        }
        field(37; FilterOneBranchNamed; Code[20])
        {
            TableRelation = if (Kind = filter(A | B)) "MD RelMore Two Keys".Second;
        }
        field(38; FilterOneBranchNamedWhere; Code[20])
        {
            TableRelation = if ("Group Code" = filter(<> '')) "Dimension Value".Code where("Dimension Code" = field("Group Code"));
        }
        field(39; FilterElse; Code[20])
        {
            TableRelation = if (Kind = filter(A | B)) Vendor else Customer;
        }
        field(40; FilterNamedElse; Code[20])
        {
            TableRelation = if (Kind = filter(A | B)) "MD RelMore Two Keys".Second else Vendor;
        }
        field(41; ConstOneBranchNamed; Code[20])
        {
            TableRelation = if (Kind = const(A)) "MD RelMore Two Keys".Second;
        }
        field(42; ConstConstOneBranch; Code[20])
        {
            TableRelation = if (Kind = const(A), Level = const(1)) Vendor;
        }
        field(43; ConstFilterOneBranch; Code[20])
        {
            TableRelation = if (Kind = const(A), Level = filter(1 .. 5)) Vendor;
        }
        field(44; FilterFilterOneBranch; Code[20])
        {
            TableRelation = if (Kind = filter(A | B), "Group Code" = filter(<> '')) Vendor;
        }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 84331 "MD RelMore Key Source"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Vendor No."; Code[20])
        {
            TableRelation = Vendor;
            NotBlank = true;
        }
        field(2; "Dim. Value Code"; Code[20])
        {
            TableRelation = "Dimension Value";
        }
    }

    keys
    {
        key(PK; "Vendor No.", "Dim. Value Code") { Clustered = true; }
    }
}

table 84332 "MD RelMore Key No Test"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Vendor No."; Code[20])
        {
            TableRelation = Vendor;
#pragma warning disable AL0667 // the property is deprecated; it is under test
            TestTableRelation = false;
#pragma warning restore AL0667
        }
    }

    keys
    {
        key(PK; "Vendor No.") { Clustered = true; }
    }
}

tableextension 84333 "MD RelMore Mixed Ext" extends "MD RelMore Mixed Source"
{
    fields
    {
        field(84333; ExtWhere; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = Vendor where("Country/Region Code" = const('XX'));
        }
        field(84335; ExtFilter; Code[20])
        {
            FieldClass = FlowFilter;
            TableRelation = Vendor;
        }
        field(84337; ExtTwoKeys; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = "Dimension Value";
        }
    }
}

tableextension 84334 "MD RelMore XApp A Ext" extends "LT LM XA Setup"
{
    fields
    {
        field(84338; "MD RelMore Vendor"; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = Vendor;
        }
    }
}

tableextension 84335 "MD RelMore No. Series Rel. Ext" extends "No. Series Relationship"
{
    fields
    {
        field(84339; "MD RelMore Vendor"; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = Vendor;
        }
    }
}

codeunit 84338 "MD RelMore Where Type Tests"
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

    // Code[20], TableRelation = "MD RelMore Self". Prediction: 84319/0.
    [Test]
    procedure FieldTable_OwnTable_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Self";
    begin
        ObserveRelation(Observer, 'owntable_plain', Database::"MD RelMore Self", Row.FieldNo(Plain), Database::"MD RelMore Self");
        Observer.Expect('owntable_plain_reltable', '84319');
        Observer.Expect('owntable_plain_relfield', '0');
        Observer.Expect('owntable_plain_database', '84319');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelMore Self" where(Kind = const(A)). Prediction: 84319/0.
    [Test]
    procedure FieldTable_OwnTable_WhereConst()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Self";
    begin
        ObserveRelation(Observer, 'owntable_whereconst', Database::"MD RelMore Self", Row.FieldNo(WhereConst), Database::"MD RelMore Self");
        Observer.Expect('owntable_whereconst_reltable', '84319');
        Observer.Expect('owntable_whereconst_relfield', '0');
        Observer.Expect('owntable_whereconst_database', '84319');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelMore Self" where("Group Code" = field("Group Code")). Prediction: 84319/0.
    [Test]
    procedure FieldTable_OwnTable_WhereField()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Self";
    begin
        ObserveRelation(Observer, 'owntable_wherefield', Database::"MD RelMore Self", Row.FieldNo(WhereField), Database::"MD RelMore Self");
        Observer.Expect('owntable_wherefield_reltable', '84319');
        Observer.Expect('owntable_wherefield_relfield', '0');
        Observer.Expect('owntable_wherefield_database', '84319');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelMore Self" where("No." = filter('A*')). Prediction: 84319/0.
    [Test]
    procedure FieldTable_OwnTable_WhereFilter()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Self";
    begin
        ObserveRelation(Observer, 'owntable_wherefilter', Database::"MD RelMore Self", Row.FieldNo(WhereFilter), Database::"MD RelMore Self");
        Observer.Expect('owntable_wherefilter_reltable', '84319');
        Observer.Expect('owntable_wherefilter_relfield', '0');
        Observer.Expect('owntable_wherefilter_database', '84319');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelMore Self"."No.". Prediction: 84319/1.
    [Test]
    procedure FieldTable_OwnTable_NamedKey()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Self";
    begin
        ObserveRelation(Observer, 'owntable_namedkey', Database::"MD RelMore Self", Row.FieldNo(NamedKey), Database::"MD RelMore Self");
        Observer.Expect('owntable_namedkey_reltable', '84319');
        Observer.Expect('owntable_namedkey_relfield', '1');
        Observer.Expect('owntable_namedkey_database', '84319');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelMore Self"; FieldClass = FlowFilter. Prediction: 84319/0.
    [Test]
    procedure FieldTable_OwnTable_FlowFilter()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Self";
    begin
        ObserveRelation(Observer, 'owntable_flowfilter', Database::"MD RelMore Self", Row.FieldNo(FlowFilter), Database::"MD RelMore Self");
        Observer.Expect('owntable_flowfilter_reltable', '84319');
        Observer.Expect('owntable_flowfilter_relfield', '0');
        Observer.Expect('owntable_flowfilter_database', '84319');
        Observer.Verify();
    end;

    // Code[20], TableRelation = if (Kind = const(A)) "MD RelMore Self" else Vendor. Prediction: 0/0.
    [Test]
    procedure FieldTable_OwnTable_Conditional()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Self";
    begin
        ObserveRelation(Observer, 'owntable_conditional', Database::"MD RelMore Self", Row.FieldNo(Conditional), Database::"MD RelMore Self");
        Observer.Expect('owntable_conditional_reltable', '0');
        Observer.Expect('owntable_conditional_relfield', '0');
        Observer.Expect('owntable_conditional_database', '84319');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelMore Self Two Keys"; the first field of the key. Prediction: 84320/0.
    [Test]
    procedure FieldTable_OwnTable_KeyFieldOntoTwoKeys()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Self Two Keys";
    begin
        ObserveRelation(Observer, 'owntable_keyfieldontotwokeys', Database::"MD RelMore Self Two Keys", Row.FieldNo("Parent Code"), Database::"MD RelMore Self Two Keys");
        Observer.Expect('owntable_keyfieldontotwokeys_reltable', '84320');
        Observer.Expect('owntable_keyfieldontotwokeys_relfield', '0');
        Observer.Expect('owntable_keyfieldontotwokeys_database', '84320');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelMore Self Two Keys". Prediction: 84320/0.
    [Test]
    procedure FieldTable_OwnTable_PlainOntoTwoKeys()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Self Two Keys";
    begin
        ObserveRelation(Observer, 'owntable_plainontotwokeys', Database::"MD RelMore Self Two Keys", Row.FieldNo(Plain), Database::"MD RelMore Self Two Keys");
        Observer.Expect('owntable_plainontotwokeys_reltable', '84320');
        Observer.Expect('owntable_plainontotwokeys_relfield', '0');
        Observer.Expect('owntable_plainontotwokeys_database', '84320');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelMore Self Two Keys" where("Parent Code" = field("Parent Code")). Prediction: 84320/0.
    [Test]
    procedure FieldTable_OwnTable_WhereKeyFieldOntoTwoKeys()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Self Two Keys";
    begin
        ObserveRelation(Observer, 'owntable_wherekeyfieldontotwokeys', Database::"MD RelMore Self Two Keys", Row.FieldNo(WhereKeyField), Database::"MD RelMore Self Two Keys");
        Observer.Expect('owntable_wherekeyfieldontotwokeys_reltable', '84320');
        Observer.Expect('owntable_wherekeyfieldontotwokeys_relfield', '0');
        Observer.Expect('owntable_wherekeyfieldontotwokeys_database', '84320');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelMore Self"; a field of table extension 84321. Prediction: 84319/0.
    [Test]
    procedure FieldTable_OwnTable_ExtensionOfOwnTable()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Self";
    begin
        ObserveRelation(Observer, 'owntable_extensionofowntable', Database::"MD RelMore Self", Row.FieldNo(ExtPlain), Database::"MD RelMore Self");
        Observer.Expect('owntable_extensionofowntable_reltable', '84319');
        Observer.Expect('owntable_extensionofowntable_relfield', '0');
        Observer.Expect('owntable_extensionofowntable_database', '84319');
        Observer.Verify();
    end;

    // Code[10], TableRelation = "Business Relation"; a field of table extension 84322. Prediction: 5053/0.
    [Test]
    procedure FieldTable_OwnTable_ExtensionOfBaseApp_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "Business Relation";
    begin
        ObserveRelation(Observer, 'owntable_extensionofbaseapp_plain', Database::"Business Relation", Row.FieldNo("MD RelMore Plain"), Database::"Business Relation");
        Observer.Expect('owntable_extensionofbaseapp_plain_reltable', '5053');
        Observer.Expect('owntable_extensionofbaseapp_plain_relfield', '0');
        Observer.Expect('owntable_extensionofbaseapp_plain_database', '5053');
        Observer.Verify();
    end;

    // Code[10], TableRelation = "Business Relation" where(Description = const('X')); a field of table extension 84322. Prediction: 5053/0.
    [Test]
    procedure FieldTable_OwnTable_ExtensionOfBaseApp_WhereConst()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "Business Relation";
    begin
        ObserveRelation(Observer, 'owntable_extensionofbaseapp_whereconst', Database::"Business Relation", Row.FieldNo("MD RelMore Const"), Database::"Business Relation");
        Observer.Expect('owntable_extensionofbaseapp_whereconst_reltable', '5053');
        Observer.Expect('owntable_extensionofbaseapp_whereconst_relfield', '0');
        Observer.Expect('owntable_extensionofbaseapp_whereconst_database', '5053');
        Observer.Verify();
    end;

    // Code[10], TableRelation = "Business Relation" where(Description = field(Description)); a field of table extension 84322. Prediction: 5053/0.
    [Test]
    procedure FieldTable_OwnTable_ExtensionOfBaseApp_WhereField()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "Business Relation";
    begin
        ObserveRelation(Observer, 'owntable_extensionofbaseapp_wherefield', Database::"Business Relation", Row.FieldNo("MD RelMore Field"), Database::"Business Relation");
        Observer.Expect('owntable_extensionofbaseapp_wherefield_reltable', '5053');
        Observer.Expect('owntable_extensionofbaseapp_wherefield_relfield', '0');
        Observer.Expect('owntable_extensionofbaseapp_wherefield_database', '5053');
        Observer.Verify();
    end;

    // Code[10], TableRelation = "Business Relation"."Code"; a field of table extension 84322. Prediction: 5053/1.
    [Test]
    procedure FieldTable_OwnTable_ExtensionOfBaseApp_Named()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "Business Relation";
    begin
        ObserveRelation(Observer, 'owntable_extensionofbaseapp_named', Database::"Business Relation", Row.FieldNo("MD RelMore Named"), Database::"Business Relation");
        Observer.Expect('owntable_extensionofbaseapp_named_reltable', '5053');
        Observer.Expect('owntable_extensionofbaseapp_named_relfield', '1');
        Observer.Expect('owntable_extensionofbaseapp_named_database', '5053');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor; a field Base Application declares. Prediction: 23/0.
    [Test]
    procedure FieldTable_OwnTable_BaseApp_VendorPayTo()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record Vendor;
    begin
        ObserveRelation(Observer, 'owntable_baseapp_vendorpayto', Database::Vendor, Row.FieldNo("Pay-to Vendor No."), Database::Vendor);
        Observer.Expect('owntable_baseapp_vendorpayto_reltable', '23');
        Observer.Expect('owntable_baseapp_vendorpayto_relfield', '0');
        Observer.Expect('owntable_baseapp_vendorpayto_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Contact where(Type = const(Company)); a field Base Application declares. Prediction: 5050/0.
    [Test]
    procedure FieldTable_OwnTable_BaseApp_ContactCompany()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record Contact;
    begin
        ObserveRelation(Observer, 'owntable_baseapp_contactcompany', Database::Contact, Row.FieldNo("Company No."), Database::Contact);
        Observer.Expect('owntable_baseapp_contactcompany_reltable', '5050');
        Observer.Expect('owntable_baseapp_contactcompany_relfield', '0');
        Observer.Expect('owntable_baseapp_contactcompany_database', '5050');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor where("Country/Region Code" = const('XX'), "Language Code" = const('YY')). Prediction: 23/0.
    [Test]
    procedure FieldTable_Where_VendorConstConst()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Where Source";
    begin
        ObserveRelation(Observer, 'where_vendorconstconst', Database::"MD RelMore Where Source", Row.FieldNo(VendorConstConst), Database::Vendor);
        Observer.Expect('where_vendorconstconst_reltable', '23');
        Observer.Expect('where_vendorconstconst_relfield', '0');
        Observer.Expect('where_vendorconstconst_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor where("Country/Region Code" = const('XX'), "Currency Code" = filter('A*|B*')). Prediction: 23/0.
    [Test]
    procedure FieldTable_Where_VendorConstFilter()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Where Source";
    begin
        ObserveRelation(Observer, 'where_vendorconstfilter', Database::"MD RelMore Where Source", Row.FieldNo(VendorConstFilter), Database::Vendor);
        Observer.Expect('where_vendorconstfilter_reltable', '23');
        Observer.Expect('where_vendorconstfilter_relfield', '0');
        Observer.Expect('where_vendorconstfilter_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor where("Country/Region Code" = const('XX'), "Vendor Posting Group" = field("Group Code")). Prediction: 23/0.
    [Test]
    procedure FieldTable_Where_VendorConstField()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Where Source";
    begin
        ObserveRelation(Observer, 'where_vendorconstfield', Database::"MD RelMore Where Source", Row.FieldNo(VendorConstField), Database::Vendor);
        Observer.Expect('where_vendorconstfield_reltable', '23');
        Observer.Expect('where_vendorconstfield_relfield', '0');
        Observer.Expect('where_vendorconstfield_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor where("Currency Code" = filter('A*|B*'), City = filter('<>X')). Prediction: 23/0.
    [Test]
    procedure FieldTable_Where_VendorFilterFilter()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Where Source";
    begin
        ObserveRelation(Observer, 'where_vendorfilterfilter', Database::"MD RelMore Where Source", Row.FieldNo(VendorFilterFilter), Database::Vendor);
        Observer.Expect('where_vendorfilterfilter_reltable', '23');
        Observer.Expect('where_vendorfilterfilter_relfield', '0');
        Observer.Expect('where_vendorfilterfilter_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor where("Currency Code" = filter('A*|B*'), "Vendor Posting Group" = field("Group Code")). Prediction: 23/0.
    [Test]
    procedure FieldTable_Where_VendorFilterField()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Where Source";
    begin
        ObserveRelation(Observer, 'where_vendorfilterfield', Database::"MD RelMore Where Source", Row.FieldNo(VendorFilterField), Database::Vendor);
        Observer.Expect('where_vendorfilterfield_reltable', '23');
        Observer.Expect('where_vendorfilterfield_relfield', '0');
        Observer.Expect('where_vendorfilterfield_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor where("Vendor Posting Group" = field("Group Code"), "Pay-to Vendor No." = field("Vendor No.")). Prediction: 23/0.
    [Test]
    procedure FieldTable_Where_VendorFieldField()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Where Source";
    begin
        ObserveRelation(Observer, 'where_vendorfieldfield', Database::"MD RelMore Where Source", Row.FieldNo(VendorFieldField), Database::Vendor);
        Observer.Expect('where_vendorfieldfield_reltable', '23');
        Observer.Expect('where_vendorfieldfield_relfield', '0');
        Observer.Expect('where_vendorfieldfield_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor where("Country/Region Code" = const('XX'), "Language Code" = const('YY'), City = const('Z')). Prediction: 23/0.
    [Test]
    procedure FieldTable_Where_VendorConstConstConst()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Where Source";
    begin
        ObserveRelation(Observer, 'where_vendorconstconstconst', Database::"MD RelMore Where Source", Row.FieldNo(VendorConstConstConst), Database::Vendor);
        Observer.Expect('where_vendorconstconstconst_reltable', '23');
        Observer.Expect('where_vendorconstconstconst_relfield', '0');
        Observer.Expect('where_vendorconstconstconst_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor where("Country/Region Code" = const('XX'), "Currency Code" = filter('A*|B*'), "Vendor Posting Group" = field("Group Code")). Prediction: 23/0.
    [Test]
    procedure FieldTable_Where_VendorConstFilterField()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Where Source";
    begin
        ObserveRelation(Observer, 'where_vendorconstfilterfield', Database::"MD RelMore Where Source", Row.FieldNo(VendorConstFilterField), Database::Vendor);
        Observer.Expect('where_vendorconstfilterfield_reltable', '23');
        Observer.Expect('where_vendorconstfilterfield_relfield', '0');
        Observer.Expect('where_vendorconstfilterfield_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor where("No." = const('X')). Prediction: 23/0.
    [Test]
    procedure FieldTable_Where_VendorKeyConst()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Where Source";
    begin
        ObserveRelation(Observer, 'where_vendorkeyconst', Database::"MD RelMore Where Source", Row.FieldNo(VendorKeyConst), Database::Vendor);
        Observer.Expect('where_vendorkeyconst_reltable', '23');
        Observer.Expect('where_vendorkeyconst_relfield', '0');
        Observer.Expect('where_vendorkeyconst_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor where("No." = filter('A*')). Prediction: 23/0.
    [Test]
    procedure FieldTable_Where_VendorKeyFilter()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Where Source";
    begin
        ObserveRelation(Observer, 'where_vendorkeyfilter', Database::"MD RelMore Where Source", Row.FieldNo(VendorKeyFilter), Database::Vendor);
        Observer.Expect('where_vendorkeyfilter_reltable', '23');
        Observer.Expect('where_vendorkeyfilter_relfield', '0');
        Observer.Expect('where_vendorkeyfilter_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor where("No." = field("Vendor No.")). Prediction: 23/0.
    [Test]
    procedure FieldTable_Where_VendorKeyField()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Where Source";
    begin
        ObserveRelation(Observer, 'where_vendorkeyfield', Database::"MD RelMore Where Source", Row.FieldNo(VendorKeyField), Database::Vendor);
        Observer.Expect('where_vendorkeyfield_reltable', '23');
        Observer.Expect('where_vendorkeyfield_relfield', '0');
        Observer.Expect('where_vendorkeyfield_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "Dimension Value" where("Dimension Code" = filter('A*')). Prediction: 349/0.
    [Test]
    procedure FieldTable_Where_DimValueKeyFilter()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Where Source";
    begin
        ObserveRelation(Observer, 'where_dimvaluekeyfilter', Database::"MD RelMore Where Source", Row.FieldNo(DimValueKeyFilter), Database::"Dimension Value");
        Observer.Expect('where_dimvaluekeyfilter_reltable', '349');
        Observer.Expect('where_dimvaluekeyfilter_relfield', '0');
        Observer.Expect('where_dimvaluekeyfilter_database', '349');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "Dimension Value" where("Dimension Code" = field("Group Code")). Prediction: 349/0.
    [Test]
    procedure FieldTable_Where_DimValueKeyField()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Where Source";
    begin
        ObserveRelation(Observer, 'where_dimvaluekeyfield', Database::"MD RelMore Where Source", Row.FieldNo(DimValueKeyField), Database::"Dimension Value");
        Observer.Expect('where_dimvaluekeyfield_reltable', '349');
        Observer.Expect('where_dimvaluekeyfield_relfield', '0');
        Observer.Expect('where_dimvaluekeyfield_database', '349');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "Dimension Value" where("Dimension Code" = const('X'), Blocked = const(false)). Prediction: 349/0.
    [Test]
    procedure FieldTable_Where_DimValueKeyConstAndConst()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Where Source";
    begin
        ObserveRelation(Observer, 'where_dimvaluekeyconstandconst', Database::"MD RelMore Where Source", Row.FieldNo(DimValueKeyConstAndConst), Database::"Dimension Value");
        Observer.Expect('where_dimvaluekeyconstandconst_reltable', '349');
        Observer.Expect('where_dimvaluekeyconstandconst_relfield', '0');
        Observer.Expect('where_dimvaluekeyconstandconst_database', '349');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "Dimension Value" where("Dimension Code" = field("Group Code"), Blocked = const(false)). Prediction: 349/0.
    [Test]
    procedure FieldTable_Where_DimValueKeyFieldAndConst()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Where Source";
    begin
        ObserveRelation(Observer, 'where_dimvaluekeyfieldandconst', Database::"MD RelMore Where Source", Row.FieldNo(DimValueKeyFieldAndConst), Database::"Dimension Value");
        Observer.Expect('where_dimvaluekeyfieldandconst_reltable', '349');
        Observer.Expect('where_dimvaluekeyfieldandconst_relfield', '0');
        Observer.Expect('where_dimvaluekeyfieldandconst_database', '349');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "Dimension Value" where("Dimension Code" = filter('A*'), Name = field("Group Code")). Prediction: 349/0.
    [Test]
    procedure FieldTable_Where_DimValueKeyFilterAndField()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Where Source";
    begin
        ObserveRelation(Observer, 'where_dimvaluekeyfilterandfield', Database::"MD RelMore Where Source", Row.FieldNo(DimValueKeyFilterAndField), Database::"Dimension Value");
        Observer.Expect('where_dimvaluekeyfilterandfield_reltable', '349');
        Observer.Expect('where_dimvaluekeyfilterandfield_relfield', '0');
        Observer.Expect('where_dimvaluekeyfilterandfield_database', '349');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "Dimension Value" where("Dimension Code" = field("Group Code"), Blocked = const(false), "Dimension Value Type" = filter(Standard | Total)). Prediction: 349/0.
    [Test]
    procedure FieldTable_Where_DimValueKeyFieldConstFilter()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Where Source";
    begin
        ObserveRelation(Observer, 'where_dimvaluekeyfieldconstfilter', Database::"MD RelMore Where Source", Row.FieldNo(DimValueKeyFieldConstFilter), Database::"Dimension Value");
        Observer.Expect('where_dimvaluekeyfieldconstfilter_reltable', '349');
        Observer.Expect('where_dimvaluekeyfieldconstfilter_relfield', '0');
        Observer.Expect('where_dimvaluekeyfieldconstfilter_database', '349');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelMore Code" where(Kind = const(A), Amount = const(1)). Prediction: 84300/0.
    [Test]
    procedure FieldTable_Where_OwnConstConst()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Where Source";
    begin
        ObserveRelation(Observer, 'where_ownconstconst', Database::"MD RelMore Where Source", Row.FieldNo(OwnConstConst), Database::"MD RelMore Code");
        Observer.Expect('where_ownconstconst_reltable', '84300');
        Observer.Expect('where_ownconstconst_relfield', '0');
        Observer.Expect('where_ownconstconst_database', '84300');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelMore Code" where(Kind = const(A), "Group Code" = field("Group Code")). Prediction: 84300/0.
    [Test]
    procedure FieldTable_Where_OwnConstField()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Where Source";
    begin
        ObserveRelation(Observer, 'where_ownconstfield', Database::"MD RelMore Where Source", Row.FieldNo(OwnConstField), Database::"MD RelMore Code");
        Observer.Expect('where_ownconstfield_reltable', '84300');
        Observer.Expect('where_ownconstfield_relfield', '0');
        Observer.Expect('where_ownconstfield_database', '84300');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelMore Code" where(Kind = const(A), Amount = filter('1..5'), "Group Code" = field("Group Code")). Prediction: 84300/0.
    [Test]
    procedure FieldTable_Where_OwnConstFilterField()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Where Source";
    begin
        ObserveRelation(Observer, 'where_ownconstfilterfield', Database::"MD RelMore Where Source", Row.FieldNo(OwnConstFilterField), Database::"MD RelMore Code");
        Observer.Expect('where_ownconstfilterfield_reltable', '84300');
        Observer.Expect('where_ownconstfilterfield_relfield', '0');
        Observer.Expect('where_ownconstfilterfield_database', '84300');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelMore Two Keys" where(First = field("Group Code"), Kind = const(A)). Prediction: 84301/0.
    [Test]
    procedure FieldTable_Where_OwnKeyFieldAndConst()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Where Source";
    begin
        ObserveRelation(Observer, 'where_ownkeyfieldandconst', Database::"MD RelMore Where Source", Row.FieldNo(OwnKeyFieldAndConst), Database::"MD RelMore Two Keys");
        Observer.Expect('where_ownkeyfieldandconst_reltable', '84301');
        Observer.Expect('where_ownkeyfieldandconst_relfield', '0');
        Observer.Expect('where_ownkeyfieldandconst_database', '84301');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelMore Two Keys" where(First = field("Group Code"), Second = field("Vendor No.")). Prediction: 84301/0.
    [Test]
    procedure FieldTable_Where_OwnBothKeyFields()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Where Source";
    begin
        ObserveRelation(Observer, 'where_ownbothkeyfields', Database::"MD RelMore Where Source", Row.FieldNo(OwnBothKeyFields), Database::"MD RelMore Two Keys");
        Observer.Expect('where_ownbothkeyfields_reltable', '84301');
        Observer.Expect('where_ownbothkeyfields_relfield', '0');
        Observer.Expect('where_ownbothkeyfields_database', '84301');
        Observer.Verify();
    end;

    // Guid, TableRelation = "MD RelMore Key Guid". Prediction: 84303/0.
    [Test]
    procedure FieldTable_Type_GuidOntoSameType()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Type Source";
    begin
        ObserveRelation(Observer, 'type_guidontosametype', Database::"MD RelMore Type Source", Row.FieldNo(GuidOntoSameType), Database::"MD RelMore Key Guid");
        Observer.Expect('type_guidontosametype_reltable', '84303');
        Observer.Expect('type_guidontosametype_relfield', '0');
        Observer.Expect('type_guidontosametype_database', '84303');
        Observer.Verify();
    end;

    // Option, TableRelation = "MD RelMore Key Option". Prediction: 84304/0.
    [Test]
    procedure FieldTable_Type_OptionOntoSameType()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Type Source";
    begin
        ObserveRelation(Observer, 'type_optionontosametype', Database::"MD RelMore Type Source", Row.FieldNo(OptionOntoSameType), Database::"MD RelMore Key Option");
        Observer.Expect('type_optionontosametype_reltable', '84304');
        Observer.Expect('type_optionontosametype_relfield', '0');
        Observer.Expect('type_optionontosametype_database', '84304');
        Observer.Verify();
    end;

    // Enum "MD RelMore Kind", TableRelation = "MD RelMore Key Enum". Prediction: 84305/0.
    [Test]
    procedure FieldTable_Type_EnumOntoSameType()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Type Source";
    begin
        ObserveRelation(Observer, 'type_enumontosametype', Database::"MD RelMore Type Source", Row.FieldNo(EnumOntoSameType), Database::"MD RelMore Key Enum");
        Observer.Expect('type_enumontosametype_reltable', '84305');
        Observer.Expect('type_enumontosametype_relfield', '0');
        Observer.Expect('type_enumontosametype_database', '84305');
        Observer.Verify();
    end;

    // Date, TableRelation = "MD RelMore Key Date". Prediction: 84306/0.
    [Test]
    procedure FieldTable_Type_DateOntoSameType()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Type Source";
    begin
        ObserveRelation(Observer, 'type_dateontosametype', Database::"MD RelMore Type Source", Row.FieldNo(DateOntoSameType), Database::"MD RelMore Key Date");
        Observer.Expect('type_dateontosametype_reltable', '84306');
        Observer.Expect('type_dateontosametype_relfield', '0');
        Observer.Expect('type_dateontosametype_database', '84306');
        Observer.Verify();
    end;

    // DateTime, TableRelation = "MD RelMore Key DateTime". Prediction: 84307/0.
    [Test]
    procedure FieldTable_Type_DateTimeOntoSameType()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Type Source";
    begin
        ObserveRelation(Observer, 'type_datetimeontosametype', Database::"MD RelMore Type Source", Row.FieldNo(DateTimeOntoSameType), Database::"MD RelMore Key DateTime");
        Observer.Expect('type_datetimeontosametype_reltable', '84307');
        Observer.Expect('type_datetimeontosametype_relfield', '0');
        Observer.Expect('type_datetimeontosametype_database', '84307');
        Observer.Verify();
    end;

    // Time, TableRelation = "MD RelMore Key Time". Prediction: 84308/0.
    [Test]
    procedure FieldTable_Type_TimeOntoSameType()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Type Source";
    begin
        ObserveRelation(Observer, 'type_timeontosametype', Database::"MD RelMore Type Source", Row.FieldNo(TimeOntoSameType), Database::"MD RelMore Key Time");
        Observer.Expect('type_timeontosametype_reltable', '84308');
        Observer.Expect('type_timeontosametype_relfield', '0');
        Observer.Expect('type_timeontosametype_database', '84308');
        Observer.Verify();
    end;

    // BigInteger, TableRelation = "MD RelMore Key BigInteger". Prediction: 84309/0.
    [Test]
    procedure FieldTable_Type_BigIntegerOntoSameType()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Type Source";
    begin
        ObserveRelation(Observer, 'type_bigintegerontosametype', Database::"MD RelMore Type Source", Row.FieldNo(BigIntegerOntoSameType), Database::"MD RelMore Key BigInteger");
        Observer.Expect('type_bigintegerontosametype_reltable', '84309');
        Observer.Expect('type_bigintegerontosametype_relfield', '0');
        Observer.Expect('type_bigintegerontosametype_database', '84309');
        Observer.Verify();
    end;

    // Decimal, TableRelation = "MD RelMore Key Decimal". Prediction: 84310/0.
    [Test]
    procedure FieldTable_Type_DecimalOntoSameType()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Type Source";
    begin
        ObserveRelation(Observer, 'type_decimalontosametype', Database::"MD RelMore Type Source", Row.FieldNo(DecimalOntoSameType), Database::"MD RelMore Key Decimal");
        Observer.Expect('type_decimalontosametype_reltable', '84310');
        Observer.Expect('type_decimalontosametype_relfield', '0');
        Observer.Expect('type_decimalontosametype_database', '84310');
        Observer.Verify();
    end;

    // Boolean, TableRelation = "MD RelMore Key Boolean". Prediction: 84311/0.
    [Test]
    procedure FieldTable_Type_BooleanOntoSameType()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Type Source";
    begin
        ObserveRelation(Observer, 'type_booleanontosametype', Database::"MD RelMore Type Source", Row.FieldNo(BooleanOntoSameType), Database::"MD RelMore Key Boolean");
        Observer.Expect('type_booleanontosametype_reltable', '84311');
        Observer.Expect('type_booleanontosametype_relfield', '0');
        Observer.Expect('type_booleanontosametype_database', '84311');
        Observer.Verify();
    end;

    // RecordId, TableRelation = "MD RelMore Key RecordId". Prediction: 84312/0.
    [Test]
    procedure FieldTable_Type_RecordIdOntoSameType()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Type Source";
    begin
        ObserveRelation(Observer, 'type_recordidontosametype', Database::"MD RelMore Type Source", Row.FieldNo(RecordIdOntoSameType), Database::"MD RelMore Key RecordId");
        Observer.Expect('type_recordidontosametype_reltable', '84312');
        Observer.Expect('type_recordidontosametype_relfield', '0');
        Observer.Expect('type_recordidontosametype_database', '84312');
        Observer.Verify();
    end;

    // Text[250], TableRelation = "MD RelMore Key Text250". Prediction: 84313/0.
    [Test]
    procedure FieldTable_Type_Text250OntoSameType()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Type Source";
    begin
        ObserveRelation(Observer, 'type_text250ontosametype', Database::"MD RelMore Type Source", Row.FieldNo(Text250OntoSameType), Database::"MD RelMore Key Text250");
        Observer.Expect('type_text250ontosametype_reltable', '84313');
        Observer.Expect('type_text250ontosametype_relfield', '0');
        Observer.Expect('type_text250ontosametype_database', '84313');
        Observer.Verify();
    end;

    // Code[7], TableRelation = "MD RelMore Key Code7". Prediction: 84314/0.
    [Test]
    procedure FieldTable_Type_Code7OntoSameType()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Type Source";
    begin
        ObserveRelation(Observer, 'type_code7ontosametype', Database::"MD RelMore Type Source", Row.FieldNo(Code7OntoSameType), Database::"MD RelMore Key Code7");
        Observer.Expect('type_code7ontosametype_reltable', '84314');
        Observer.Expect('type_code7ontosametype_relfield', '0');
        Observer.Expect('type_code7ontosametype_database', '84314');
        Observer.Verify();
    end;

    // Guid, TableRelation = Vendor. Prediction: 23/0.
    [Test]
    procedure FieldTable_Type_GuidOntoCode20()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Type Source";
    begin
        ObserveRelation(Observer, 'type_guidontocode20', Database::"MD RelMore Type Source", Row.FieldNo(GuidOntoCode20), Database::Vendor);
        Observer.Expect('type_guidontocode20_reltable', '23');
        Observer.Expect('type_guidontocode20_relfield', '0');
        Observer.Expect('type_guidontocode20_database', '23');
        Observer.Verify();
    end;

    // Option, TableRelation = Vendor. Prediction: 23/0.
    [Test]
    procedure FieldTable_Type_OptionOntoCode20()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Type Source";
    begin
        ObserveRelation(Observer, 'type_optionontocode20', Database::"MD RelMore Type Source", Row.FieldNo(OptionOntoCode20), Database::Vendor);
        Observer.Expect('type_optionontocode20_reltable', '23');
        Observer.Expect('type_optionontocode20_relfield', '0');
        Observer.Expect('type_optionontocode20_database', '23');
        Observer.Verify();
    end;

    // Enum "MD RelMore Kind", TableRelation = Vendor. Prediction: 23/0.
    [Test]
    procedure FieldTable_Type_EnumOntoCode20()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Type Source";
    begin
        ObserveRelation(Observer, 'type_enumontocode20', Database::"MD RelMore Type Source", Row.FieldNo(EnumOntoCode20), Database::Vendor);
        Observer.Expect('type_enumontocode20_reltable', '23');
        Observer.Expect('type_enumontocode20_relfield', '0');
        Observer.Expect('type_enumontocode20_database', '23');
        Observer.Verify();
    end;

    // Date, TableRelation = Vendor. Prediction: 23/0.
    [Test]
    procedure FieldTable_Type_DateOntoCode20()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Type Source";
    begin
        ObserveRelation(Observer, 'type_dateontocode20', Database::"MD RelMore Type Source", Row.FieldNo(DateOntoCode20), Database::Vendor);
        Observer.Expect('type_dateontocode20_reltable', '23');
        Observer.Expect('type_dateontocode20_relfield', '0');
        Observer.Expect('type_dateontocode20_database', '23');
        Observer.Verify();
    end;

    // DateTime, TableRelation = Vendor. Prediction: 23/0.
    [Test]
    procedure FieldTable_Type_DateTimeOntoCode20()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Type Source";
    begin
        ObserveRelation(Observer, 'type_datetimeontocode20', Database::"MD RelMore Type Source", Row.FieldNo(DateTimeOntoCode20), Database::Vendor);
        Observer.Expect('type_datetimeontocode20_reltable', '23');
        Observer.Expect('type_datetimeontocode20_relfield', '0');
        Observer.Expect('type_datetimeontocode20_database', '23');
        Observer.Verify();
    end;

    // Time, TableRelation = Vendor. Prediction: 23/0.
    [Test]
    procedure FieldTable_Type_TimeOntoCode20()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Type Source";
    begin
        ObserveRelation(Observer, 'type_timeontocode20', Database::"MD RelMore Type Source", Row.FieldNo(TimeOntoCode20), Database::Vendor);
        Observer.Expect('type_timeontocode20_reltable', '23');
        Observer.Expect('type_timeontocode20_relfield', '0');
        Observer.Expect('type_timeontocode20_database', '23');
        Observer.Verify();
    end;

    // BigInteger, TableRelation = Vendor. Prediction: 23/0.
    [Test]
    procedure FieldTable_Type_BigIntegerOntoCode20()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Type Source";
    begin
        ObserveRelation(Observer, 'type_bigintegerontocode20', Database::"MD RelMore Type Source", Row.FieldNo(BigIntegerOntoCode20), Database::Vendor);
        Observer.Expect('type_bigintegerontocode20_reltable', '23');
        Observer.Expect('type_bigintegerontocode20_relfield', '0');
        Observer.Expect('type_bigintegerontocode20_database', '23');
        Observer.Verify();
    end;

    // Decimal, TableRelation = Vendor. Prediction: 23/0.
    [Test]
    procedure FieldTable_Type_DecimalOntoCode20()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Type Source";
    begin
        ObserveRelation(Observer, 'type_decimalontocode20', Database::"MD RelMore Type Source", Row.FieldNo(DecimalOntoCode20), Database::Vendor);
        Observer.Expect('type_decimalontocode20_reltable', '23');
        Observer.Expect('type_decimalontocode20_relfield', '0');
        Observer.Expect('type_decimalontocode20_database', '23');
        Observer.Verify();
    end;

    // Boolean, TableRelation = Vendor. Prediction: 23/0.
    [Test]
    procedure FieldTable_Type_BooleanOntoCode20()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Type Source";
    begin
        ObserveRelation(Observer, 'type_booleanontocode20', Database::"MD RelMore Type Source", Row.FieldNo(BooleanOntoCode20), Database::Vendor);
        Observer.Expect('type_booleanontocode20_reltable', '23');
        Observer.Expect('type_booleanontocode20_relfield', '0');
        Observer.Expect('type_booleanontocode20_database', '23');
        Observer.Verify();
    end;

    // RecordId, TableRelation = Vendor. Prediction: 23/0.
    [Test]
    procedure FieldTable_Type_RecordIdOntoCode20()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Type Source";
    begin
        ObserveRelation(Observer, 'type_recordidontocode20', Database::"MD RelMore Type Source", Row.FieldNo(RecordIdOntoCode20), Database::Vendor);
        Observer.Expect('type_recordidontocode20_reltable', '23');
        Observer.Expect('type_recordidontocode20_relfield', '0');
        Observer.Expect('type_recordidontocode20_database', '23');
        Observer.Verify();
    end;

    // Text[250], TableRelation = Vendor. Prediction: 23/0.
    [Test]
    procedure FieldTable_Type_Text250OntoCode20()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Type Source";
    begin
        ObserveRelation(Observer, 'type_text250ontocode20', Database::"MD RelMore Type Source", Row.FieldNo(Text250OntoCode20), Database::Vendor);
        Observer.Expect('type_text250ontocode20_reltable', '23');
        Observer.Expect('type_text250ontocode20_relfield', '0');
        Observer.Expect('type_text250ontocode20_database', '23');
        Observer.Verify();
    end;

    // Code[7], TableRelation = Vendor. Prediction: 23/0.
    [Test]
    procedure FieldTable_Type_Code7OntoCode20()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Type Source";
    begin
        ObserveRelation(Observer, 'type_code7ontocode20', Database::"MD RelMore Type Source", Row.FieldNo(Code7OntoCode20), Database::Vendor);
        Observer.Expect('type_code7ontocode20_reltable', '23');
        Observer.Expect('type_code7ontocode20_relfield', '0');
        Observer.Expect('type_code7ontocode20_database', '23');
        Observer.Verify();
    end;

    // Duration, TableRelation = Vendor. Prediction: 23/0.
    [Test]
    procedure FieldTable_Type_DurationOntoCode20()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Type Source";
    begin
        ObserveRelation(Observer, 'type_durationontocode20', Database::"MD RelMore Type Source", Row.FieldNo(DurationOntoCode20), Database::Vendor);
        Observer.Expect('type_durationontocode20_reltable', '23');
        Observer.Expect('type_durationontocode20_relfield', '0');
        Observer.Expect('type_durationontocode20_database', '23');
        Observer.Verify();
    end;

    // DateFormula, TableRelation = Vendor. Prediction: 23/0.
    [Test]
    procedure FieldTable_Type_DateFormulaOntoCode20()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Type Source";
    begin
        ObserveRelation(Observer, 'type_dateformulaontocode20', Database::"MD RelMore Type Source", Row.FieldNo(DateFormulaOntoCode20), Database::Vendor);
        Observer.Expect('type_dateformulaontocode20_reltable', '23');
        Observer.Expect('type_dateformulaontocode20_relfield', '0');
        Observer.Expect('type_dateformulaontocode20_database', '23');
        Observer.Verify();
    end;

    // Media, TableRelation = Vendor. Prediction: 23/0.
    [Test]
    procedure FieldTable_Type_MediaOntoCode20()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Type Source";
    begin
        ObserveRelation(Observer, 'type_mediaontocode20', Database::"MD RelMore Type Source", Row.FieldNo(MediaOntoCode20), Database::Vendor);
        Observer.Expect('type_mediaontocode20_reltable', '23');
        Observer.Expect('type_mediaontocode20_relfield', '0');
        Observer.Expect('type_mediaontocode20_database', '23');
        Observer.Verify();
    end;

    // Guid, TableRelation = "Interaction Merge Data". Prediction: 5106/0.
    [Test]
    procedure FieldTable_Type_GuidOntoBaseApp()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Type Source";
    begin
        ObserveRelation(Observer, 'type_guidontobaseapp', Database::"MD RelMore Type Source", Row.FieldNo(GuidOntoBaseApp), Database::"Interaction Merge Data");
        Observer.Expect('type_guidontobaseapp_reltable', '5106');
        Observer.Expect('type_guidontobaseapp_relfield', '0');
        Observer.Expect('type_guidontobaseapp_database', '5106');
        Observer.Verify();
    end;

    // Enum "Service Document Status", TableRelation = "Service Status Priority Setup". Prediction: 5928/0.
    [Test]
    procedure FieldTable_Type_EnumOntoBaseApp()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Type Source";
    begin
        ObserveRelation(Observer, 'type_enumontobaseapp', Database::"MD RelMore Type Source", Row.FieldNo(EnumOntoBaseApp), Database::"Service Status Priority Setup");
        Observer.Expect('type_enumontobaseapp_reltable', '5928');
        Observer.Expect('type_enumontobaseapp_relfield', '0');
        Observer.Expect('type_enumontobaseapp_database', '5928');
        Observer.Verify();
    end;

    // Date, TableRelation = "Accounting Period". Prediction: 50/0.
    [Test]
    procedure FieldTable_Type_DateOntoBaseApp()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Type Source";
    begin
        ObserveRelation(Observer, 'type_dateontobaseapp', Database::"MD RelMore Type Source", Row.FieldNo(DateOntoBaseApp), Database::"Accounting Period");
        Observer.Expect('type_dateontobaseapp_reltable', '50');
        Observer.Expect('type_dateontobaseapp_relfield', '0');
        Observer.Expect('type_dateontobaseapp_database', '50');
        Observer.Verify();
    end;

    // BigInteger, TableRelation = "Change Log Entry". Prediction: 405/0.
    [Test]
    procedure FieldTable_Type_BigIntegerOntoBaseApp()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Type Source";
    begin
        ObserveRelation(Observer, 'type_bigintegerontobaseapp', Database::"MD RelMore Type Source", Row.FieldNo(BigIntegerOntoBaseApp), Database::"Change Log Entry");
        Observer.Expect('type_bigintegerontobaseapp_reltable', '405');
        Observer.Expect('type_bigintegerontobaseapp_relfield', '0');
        Observer.Expect('type_bigintegerontobaseapp_database', '405');
        Observer.Verify();
    end;

    // Decimal, TableRelation = "Memoized Result". Prediction: 5871/0.
    [Test]
    procedure FieldTable_Type_DecimalOntoBaseApp()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Type Source";
    begin
        ObserveRelation(Observer, 'type_decimalontobaseapp', Database::"MD RelMore Type Source", Row.FieldNo(DecimalOntoBaseApp), Database::"Memoized Result");
        Observer.Expect('type_decimalontobaseapp_reltable', '5871');
        Observer.Expect('type_decimalontobaseapp_relfield', '0');
        Observer.Expect('type_decimalontobaseapp_database', '5871');
        Observer.Verify();
    end;

    // RecordId, TableRelation = "Standard Address". Prediction: 730/0.
    [Test]
    procedure FieldTable_Type_RecordIdOntoBaseApp()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Type Source";
    begin
        ObserveRelation(Observer, 'type_recordidontobaseapp', Database::"MD RelMore Type Source", Row.FieldNo(RecordIdOntoBaseApp), Database::"Standard Address");
        Observer.Expect('type_recordidontobaseapp_reltable', '730');
        Observer.Expect('type_recordidontobaseapp_relfield', '0');
        Observer.Expect('type_recordidontobaseapp_database', '730');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelMore Key Guid". Prediction: 84303/0.
    [Test]
    procedure FieldTable_Type_Code20OntoGuid()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Type Source";
    begin
        ObserveRelation(Observer, 'type_code20ontoguid', Database::"MD RelMore Type Source", Row.FieldNo(Code20OntoGuid), Database::"MD RelMore Key Guid");
        Observer.Expect('type_code20ontoguid_reltable', '84303');
        Observer.Expect('type_code20ontoguid_relfield', '0');
        Observer.Expect('type_code20ontoguid_database', '84303');
        Observer.Verify();
    end;

    // Guid, TableRelation = User. Prediction: 2000000120/0.
    [Test]
    procedure FieldTable_Type_GuidOntoUser()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Type Source";
    begin
        ObserveRelation(Observer, 'type_guidontouser', Database::"MD RelMore Type Source", Row.FieldNo(GuidOntoUser), Database::User);
        Observer.Expect('type_guidontouser_reltable', '2000000120');
        Observer.Expect('type_guidontouser_relfield', '0');
        Observer.Expect('type_guidontouser_database', '2000000120');
        Observer.Verify();
    end;
}

codeunit 84339 "MD RelMore Shape Tests"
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

    // Code[20], TableRelation = Vendor; set with modify(); the table itself has no relation. Prediction: 23/0.
    [Test]
    procedure FieldTable_Modify_BareToVendor()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Modify Base";
    begin
        ObserveRelation(Observer, 'modify_baretovendor', Database::"MD RelMore Modify Base", Row.FieldNo(BareToVendor), Database::Vendor);
        Observer.Expect('modify_baretovendor_reltable', '23');
        Observer.Expect('modify_baretovendor_relfield', '0');
        Observer.Expect('modify_baretovendor_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelMore Code"; set with modify(); the table itself has no relation. Prediction: 84300/0.
    [Test]
    procedure FieldTable_Modify_BareToOwn()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Modify Base";
    begin
        ObserveRelation(Observer, 'modify_baretoown', Database::"MD RelMore Modify Base", Row.FieldNo(BareToOwn), Database::"MD RelMore Code");
        Observer.Expect('modify_baretoown_reltable', '84300');
        Observer.Expect('modify_baretoown_relfield', '0');
        Observer.Expect('modify_baretoown_database', '84300');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelMore Two Keys"; set with modify(); the table itself has no relation. Prediction: 84301/0.
    [Test]
    procedure FieldTable_Modify_BareToTwoKeys()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Modify Base";
    begin
        ObserveRelation(Observer, 'modify_baretotwokeys', Database::"MD RelMore Modify Base", Row.FieldNo(BareToTwoKeys), Database::"MD RelMore Two Keys");
        Observer.Expect('modify_baretotwokeys_reltable', '84301');
        Observer.Expect('modify_baretotwokeys_relfield', '0');
        Observer.Expect('modify_baretotwokeys_database', '84301');
        Observer.Verify();
    end;

    // Code[20], TableRelation = if (Kind = const(A)) Vendor; set with modify(); the table itself has no relation. Prediction: 0/0.
    [Test]
    procedure FieldTable_Modify_BareToConditional()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Modify Base";
    begin
        ObserveRelation(Observer, 'modify_baretoconditional', Database::"MD RelMore Modify Base", Row.FieldNo(BareToConditional), Database::Vendor);
        Observer.Expect('modify_baretoconditional_reltable', '0');
        Observer.Expect('modify_baretoconditional_relfield', '0');
        Observer.Expect('modify_baretoconditional_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor; set with modify(); the table itself has TableRelation = "MD RelMore Code". Prediction: 84300/0.
    [Test]
    procedure FieldTable_Modify_OwnThenVendor()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Modify Base";
    begin
        ObserveRelation(Observer, 'modify_ownthenvendor', Database::"MD RelMore Modify Base", Row.FieldNo(OwnThenVendor), Database::"MD RelMore Code");
        Observer.Expect('modify_ownthenvendor_reltable', '84300');
        Observer.Expect('modify_ownthenvendor_relfield', '0');
        Observer.Expect('modify_ownthenvendor_database', '84300');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelMore Code"; set with modify(); the table itself has TableRelation = Vendor. Prediction: 23/0.
    [Test]
    procedure FieldTable_Modify_VendorThenOwn()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Modify Base";
    begin
        ObserveRelation(Observer, 'modify_vendorthenown', Database::"MD RelMore Modify Base", Row.FieldNo(VendorThenOwn), Database::Vendor);
        Observer.Expect('modify_vendorthenown_reltable', '23');
        Observer.Expect('modify_vendorthenown_relfield', '0');
        Observer.Expect('modify_vendorthenown_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor; set with modify(); the table itself has TableRelation = Vendor. Prediction: 23/0.
    [Test]
    procedure FieldTable_Modify_VendorThenVendor()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Modify Base";
    begin
        ObserveRelation(Observer, 'modify_vendorthenvendor', Database::"MD RelMore Modify Base", Row.FieldNo(VendorThenVendor), Database::Vendor);
        Observer.Expect('modify_vendorthenvendor_reltable', '23');
        Observer.Expect('modify_vendorthenvendor_relfield', '0');
        Observer.Expect('modify_vendorthenvendor_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = if (Kind = const(A)) "MD RelMore Code"; set with modify(); the table itself has TableRelation = Vendor. Prediction: 23/0.
    [Test]
    procedure FieldTable_Modify_VendorThenConditional()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Modify Base";
    begin
        ObserveRelation(Observer, 'modify_vendorthenconditional', Database::"MD RelMore Modify Base", Row.FieldNo(VendorThenConditional), Database::Vendor);
        Observer.Expect('modify_vendorthenconditional_reltable', '23');
        Observer.Expect('modify_vendorthenconditional_relfield', '0');
        Observer.Expect('modify_vendorthenconditional_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor; set with modify(); the table itself has TableRelation = "MD RelMore Two Keys".Second. Prediction: 84301/2.
    [Test]
    procedure FieldTable_Modify_NamedThenVendor()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Modify Base";
    begin
        ObserveRelation(Observer, 'modify_namedthenvendor', Database::"MD RelMore Modify Base", Row.FieldNo(NamedThenVendor), Database::"MD RelMore Two Keys");
        Observer.Expect('modify_namedthenvendor_reltable', '84301');
        Observer.Expect('modify_namedthenvendor_relfield', '2');
        Observer.Expect('modify_namedthenvendor_database', '84301');
        Observer.Verify();
    end;

    // Text[100], TableRelation = "MD RelMore Code"; set with modify(); the table itself has no relation. Prediction: 84300/0.
    [Test]
    procedure FieldTable_Modify_BaseAppFieldWithoutRelation()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "Business Relation";
    begin
        ObserveRelation(Observer, 'modify_baseappfieldwithoutrelation', Database::"Business Relation", Row.FieldNo(Description), Database::"MD RelMore Code");
        Observer.Expect('modify_baseappfieldwithoutrelation_reltable', '84300');
        Observer.Expect('modify_baseappfieldwithoutrelation_relfield', '0');
        Observer.Expect('modify_baseappfieldwithoutrelation_database', '84300');
        Observer.Verify();
    end;

    // Code[10], TableRelation = "MD RelMore Code"; set with modify(); the table itself has TableRelation = "Business Relation". Prediction: 5053/0.
    [Test]
    procedure FieldTable_Modify_BaseAppFieldWithRelation()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "Contact Business Relation";
    begin
        ObserveRelation(Observer, 'modify_baseappfieldwithrelation', Database::"Contact Business Relation", Row.FieldNo("Business Relation Code"), Database::"Business Relation");
        Observer.Expect('modify_baseappfieldwithrelation_reltable', '5053');
        Observer.Expect('modify_baseappfieldwithrelation_relfield', '0');
        Observer.Expect('modify_baseappfieldwithrelation_database', '5053');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelMore Pending Key". Prediction: 84315/0.
    [Test]
    procedure FieldTable_State_PendingTable()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore State Source";
    begin
#pragma warning disable AL0432 // the related table is obsolete; that is under test
        ObserveRelation(Observer, 'state_pendingtable', Database::"MD RelMore State Source", Row.FieldNo(PendingTable), Database::"MD RelMore Pending Key");
#pragma warning restore AL0432
        Observer.Expect('state_pendingtable_reltable', '84315');
        Observer.Expect('state_pendingtable_relfield', '0');
        Observer.Expect('state_pendingtable_database', '84315');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelMore Temporary Key". Prediction: 84317/0.
    [Test]
    procedure FieldTable_State_TemporaryTable()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore State Source";
    begin
        ObserveRelation(Observer, 'state_temporarytable', Database::"MD RelMore State Source", Row.FieldNo(TemporaryTable), Database::"MD RelMore Temporary Key");
        Observer.Expect('state_temporarytable_reltable', '84317');
        Observer.Expect('state_temporarytable_relfield', '0');
        Observer.Expect('state_temporarytable_database', '84317');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelMore Internal Key". Prediction: 84318/0.
    [Test]
    procedure FieldTable_State_InternalTable()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore State Source";
    begin
        ObserveRelation(Observer, 'state_internaltable', Database::"MD RelMore State Source", Row.FieldNo(InternalTable), Database::"MD RelMore Internal Key");
        Observer.Expect('state_internaltable_reltable', '84318');
        Observer.Expect('state_internaltable_relfield', '0');
        Observer.Expect('state_internaltable_database', '84318');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor; ObsoleteState = Pending. Prediction: 23/0.
    [Test]
    procedure FieldTable_State_PendingField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'state_pendingfield', Database::"MD RelMore State Source", 14, Database::Vendor);
        Observer.Expect('state_pendingfield_reltable', '23');
        Observer.Expect('state_pendingfield_relfield', '0');
        Observer.Expect('state_pendingfield_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor; ObsoleteState = Removed. Prediction: 23/0.
    [Test]
    procedure FieldTable_State_RemovedField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'state_removedfield', Database::"MD RelMore State Source", 15, Database::Vendor);
        Observer.Expect('state_removedfield_reltable', '23');
        Observer.Expect('state_removedfield_relfield', '0');
        Observer.Expect('state_removedfield_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor; Enabled = false. Prediction: 23/0.
    [Test]
    procedure FieldTable_State_DisabledField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'state_disabledfield', Database::"MD RelMore State Source", 16, Database::Vendor);
        Observer.Expect('state_disabledfield_reltable', '23');
        Observer.Expect('state_disabledfield_relfield', '0');
        Observer.Expect('state_disabledfield_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor; the source table has TableType = Temporary. Prediction: 23/0.
    [Test]
    procedure FieldTable_State_TemporarySourceTable()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Temporary Source";
    begin
        ObserveRelation(Observer, 'state_temporarysourcetable', Database::"MD RelMore Temporary Source", Row.FieldNo(VendorNo), Database::Vendor);
        Observer.Expect('state_temporarysourcetable_reltable', '23');
        Observer.Expect('state_temporarysourcetable_relfield', '0');
        Observer.Expect('state_temporarysourcetable_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Microsoft.Purchases.Vendor.Vendor. Prediction: 23/0.
    [Test]
    procedure FieldTable_Namespace_NsVendor()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Mixed Source";
    begin
        ObserveRelation(Observer, 'namespace_nsvendor', Database::"MD RelMore Mixed Source", Row.FieldNo(NsVendor), Database::Microsoft.Purchases.Vendor.Vendor);
        Observer.Expect('namespace_nsvendor_reltable', '23');
        Observer.Expect('namespace_nsvendor_relfield', '0');
        Observer.Expect('namespace_nsvendor_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Microsoft.Finance.Dimension."Dimension Value" where("Dimension Code" = const('X')). Prediction: 349/0.
    [Test]
    procedure FieldTable_Namespace_NsDimValueWhere()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Mixed Source";
    begin
        ObserveRelation(Observer, 'namespace_nsdimvaluewhere', Database::"MD RelMore Mixed Source", Row.FieldNo(NsDimValueWhere), Database::Microsoft.Finance.Dimension."Dimension Value");
        Observer.Expect('namespace_nsdimvaluewhere_reltable', '349');
        Observer.Expect('namespace_nsdimvaluewhere_relfield', '0');
        Observer.Expect('namespace_nsdimvaluewhere_database', '349');
        Observer.Verify();
    end;

    // Code[20], TableRelation = ALLanguage.Coverage.ErnTargets."LT ERN Item"; table 97045 of this app. Prediction: 97045/0.
    [Test]
    procedure FieldTable_Namespace_NsOwnTable()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Mixed Source";
    begin
        ObserveRelation(Observer, 'namespace_nsowntable', Database::"MD RelMore Mixed Source", Row.FieldNo(NsOwnTable), Database::ALLanguage.Coverage.ErnTargets."LT ERN Item");
        Observer.Expect('namespace_nsowntable_reltable', '97045');
        Observer.Expect('namespace_nsowntable_relfield', '0');
        Observer.Expect('namespace_nsowntable_database', '97045');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor where("Country/Region Code" = const('XX')); FieldClass = FlowFilter. Prediction: 23/0.
    [Test]
    procedure FieldTable_Combined_FilterWhere()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Mixed Source";
    begin
        ObserveRelation(Observer, 'combined_filterwhere', Database::"MD RelMore Mixed Source", Row.FieldNo(FilterWhere), Database::Vendor);
        Observer.Expect('combined_filterwhere_reltable', '23');
        Observer.Expect('combined_filterwhere_relfield', '0');
        Observer.Expect('combined_filterwhere_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "Dimension Value"; FieldClass = FlowFilter. Prediction: 349/0.
    [Test]
    procedure FieldTable_Combined_FilterTwoKeys()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Mixed Source";
    begin
        ObserveRelation(Observer, 'combined_filtertwokeys', Database::"MD RelMore Mixed Source", Row.FieldNo(FilterTwoKeys), Database::"Dimension Value");
        Observer.Expect('combined_filtertwokeys_reltable', '349');
        Observer.Expect('combined_filtertwokeys_relfield', '0');
        Observer.Expect('combined_filtertwokeys_database', '349');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor where("Country/Region Code" = const('XX')); FieldClass = FlowField. Prediction: 23/0.
    [Test]
    procedure FieldTable_Combined_FlowWhere()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Mixed Source";
    begin
        ObserveRelation(Observer, 'combined_flowwhere', Database::"MD RelMore Mixed Source", Row.FieldNo(FlowWhere), Database::Vendor);
        Observer.Expect('combined_flowwhere_reltable', '23');
        Observer.Expect('combined_flowwhere_relfield', '0');
        Observer.Expect('combined_flowwhere_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = if (Kind = const(A)) Vendor where("Country/Region Code" = const('XX')) else Customer where("Country/Region Code" = field("Group Code")). Prediction: 0/0.
    [Test]
    procedure FieldTable_Conditional_WhereInBranches()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Mixed Source";
    begin
        ObserveRelation(Observer, 'conditional_whereinbranches', Database::"MD RelMore Mixed Source", Row.FieldNo(WhereInBranches), Database::Vendor);
        Observer.Expect('conditional_whereinbranches_reltable', '0');
        Observer.Expect('conditional_whereinbranches_relfield', '0');
        Observer.Expect('conditional_whereinbranches_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = if (Kind = const(A)) Vendor else if (Kind = const(B)) Customer else "MD RelMore Code". Prediction: 0/0.
    [Test]
    procedure FieldTable_Conditional_ThreeBranches()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Mixed Source";
    begin
        ObserveRelation(Observer, 'conditional_threebranches', Database::"MD RelMore Mixed Source", Row.FieldNo(ThreeBranches), Database::Vendor);
        Observer.Expect('conditional_threebranches_reltable', '0');
        Observer.Expect('conditional_threebranches_relfield', '0');
        Observer.Expect('conditional_threebranches_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = if (Level = const(1)) Vendor else if (Level = const(2)) Customer else if (Level = const(3)) "MD RelMore Code" else "MD RelMore Two Keys". Prediction: 0/0.
    [Test]
    procedure FieldTable_Conditional_FourBranches()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Mixed Source";
    begin
        ObserveRelation(Observer, 'conditional_fourbranches', Database::"MD RelMore Mixed Source", Row.FieldNo(FourBranches), Database::Vendor);
        Observer.Expect('conditional_fourbranches_reltable', '0');
        Observer.Expect('conditional_fourbranches_relfield', '0');
        Observer.Expect('conditional_fourbranches_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = if (Kind = const(A)) Vendor else "MD RelMore Two Keys".Second. Prediction: 0/0.
    [Test]
    procedure FieldTable_Conditional_ElseNamesField()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Mixed Source";
    begin
        ObserveRelation(Observer, 'conditional_elsenamesfield', Database::"MD RelMore Mixed Source", Row.FieldNo(ElseNamesField), Database::Vendor);
        Observer.Expect('conditional_elsenamesfield_reltable', '0');
        Observer.Expect('conditional_elsenamesfield_relfield', '0');
        Observer.Expect('conditional_elsenamesfield_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = if (Kind = const(A)) "MD RelMore Two Keys".Second else Vendor. Prediction: 0/0.
    [Test]
    procedure FieldTable_Conditional_FirstNamesField()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Mixed Source";
    begin
        ObserveRelation(Observer, 'conditional_firstnamesfield', Database::"MD RelMore Mixed Source", Row.FieldNo(FirstNamesField), Database::"MD RelMore Two Keys");
        Observer.Expect('conditional_firstnamesfield_reltable', '0');
        Observer.Expect('conditional_firstnamesfield_relfield', '0');
        Observer.Expect('conditional_firstnamesfield_database', '84301');
        Observer.Verify();
    end;

    // Code[20], TableRelation = if (Kind = filter(A | B)) Vendor. Prediction: 0/0.
    [Test]
    procedure FieldTable_Conditional_FilterOneBranch()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Mixed Source";
    begin
        ObserveRelation(Observer, 'conditional_filteronebranch', Database::"MD RelMore Mixed Source", Row.FieldNo(FilterOneBranch), Database::Vendor);
        Observer.Expect('conditional_filteronebranch_reltable', '0');
        Observer.Expect('conditional_filteronebranch_relfield', '0');
        Observer.Expect('conditional_filteronebranch_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = if ("Group Code" = filter(<> '')) Vendor. Prediction: 0/0.
    [Test]
    procedure FieldTable_Conditional_FilterOneBranchNotBlank()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Mixed Source";
    begin
        ObserveRelation(Observer, 'conditional_filteronebranchnotblank', Database::"MD RelMore Mixed Source", Row.FieldNo(FilterOneBranchNotBlank), Database::Vendor);
        Observer.Expect('conditional_filteronebranchnotblank_reltable', '0');
        Observer.Expect('conditional_filteronebranchnotblank_relfield', '0');
        Observer.Expect('conditional_filteronebranchnotblank_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = if (Kind = filter(A | B)) "MD RelMore Two Keys".Second. Prediction: 0/0.
    [Test]
    procedure FieldTable_Conditional_FilterOneBranchNamed()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Mixed Source";
    begin
        ObserveRelation(Observer, 'conditional_filteronebranchnamed', Database::"MD RelMore Mixed Source", Row.FieldNo(FilterOneBranchNamed), Database::"MD RelMore Two Keys");
        Observer.Expect('conditional_filteronebranchnamed_reltable', '0');
        Observer.Expect('conditional_filteronebranchnamed_relfield', '0');
        Observer.Expect('conditional_filteronebranchnamed_database', '84301');
        Observer.Verify();
    end;

    // Code[20], TableRelation = if ("Group Code" = filter(<> '')) "Dimension Value".Code where("Dimension Code" = field("Group Code")). Prediction: 0/0.
    [Test]
    procedure FieldTable_Conditional_FilterOneBranchNamedWhere()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Mixed Source";
    begin
        ObserveRelation(Observer, 'conditional_filteronebranchnamedwhere', Database::"MD RelMore Mixed Source", Row.FieldNo(FilterOneBranchNamedWhere), Database::"Dimension Value");
        Observer.Expect('conditional_filteronebranchnamedwhere_reltable', '0');
        Observer.Expect('conditional_filteronebranchnamedwhere_relfield', '0');
        Observer.Expect('conditional_filteronebranchnamedwhere_database', '349');
        Observer.Verify();
    end;

    // Code[20], TableRelation = if (Kind = filter(A | B)) Vendor else Customer. Prediction: 0/0.
    [Test]
    procedure FieldTable_Conditional_FilterElse()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Mixed Source";
    begin
        ObserveRelation(Observer, 'conditional_filterelse', Database::"MD RelMore Mixed Source", Row.FieldNo(FilterElse), Database::Vendor);
        Observer.Expect('conditional_filterelse_reltable', '0');
        Observer.Expect('conditional_filterelse_relfield', '0');
        Observer.Expect('conditional_filterelse_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = if (Kind = filter(A | B)) "MD RelMore Two Keys".Second else Vendor. Prediction: 0/0.
    [Test]
    procedure FieldTable_Conditional_FilterNamedElse()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Mixed Source";
    begin
        ObserveRelation(Observer, 'conditional_filternamedelse', Database::"MD RelMore Mixed Source", Row.FieldNo(FilterNamedElse), Database::"MD RelMore Two Keys");
        Observer.Expect('conditional_filternamedelse_reltable', '0');
        Observer.Expect('conditional_filternamedelse_relfield', '0');
        Observer.Expect('conditional_filternamedelse_database', '84301');
        Observer.Verify();
    end;

    // Code[20], TableRelation = if (Kind = const(A)) "MD RelMore Two Keys".Second. Prediction: 0/0.
    [Test]
    procedure FieldTable_Conditional_ConstOneBranchNamed()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Mixed Source";
    begin
        ObserveRelation(Observer, 'conditional_constonebranchnamed', Database::"MD RelMore Mixed Source", Row.FieldNo(ConstOneBranchNamed), Database::"MD RelMore Two Keys");
        Observer.Expect('conditional_constonebranchnamed_reltable', '0');
        Observer.Expect('conditional_constonebranchnamed_relfield', '0');
        Observer.Expect('conditional_constonebranchnamed_database', '84301');
        Observer.Verify();
    end;

    // Code[20], TableRelation = if (Kind = const(A), Level = const(1)) Vendor. Prediction: 0/0.
    [Test]
    procedure FieldTable_Conditional_ConstConstOneBranch()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Mixed Source";
    begin
        ObserveRelation(Observer, 'conditional_constconstonebranch', Database::"MD RelMore Mixed Source", Row.FieldNo(ConstConstOneBranch), Database::Vendor);
        Observer.Expect('conditional_constconstonebranch_reltable', '0');
        Observer.Expect('conditional_constconstonebranch_relfield', '0');
        Observer.Expect('conditional_constconstonebranch_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = if (Kind = const(A), Level = filter(1 .. 5)) Vendor. Prediction: 0/0.
    [Test]
    procedure FieldTable_Conditional_ConstFilterOneBranch()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Mixed Source";
    begin
        ObserveRelation(Observer, 'conditional_constfilteronebranch', Database::"MD RelMore Mixed Source", Row.FieldNo(ConstFilterOneBranch), Database::Vendor);
        Observer.Expect('conditional_constfilteronebranch_reltable', '0');
        Observer.Expect('conditional_constfilteronebranch_relfield', '0');
        Observer.Expect('conditional_constfilteronebranch_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = if (Kind = filter(A | B), "Group Code" = filter(<> '')) Vendor. Prediction: 0/0.
    [Test]
    procedure FieldTable_Conditional_FilterFilterOneBranch()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Mixed Source";
    begin
        ObserveRelation(Observer, 'conditional_filterfilteronebranch', Database::"MD RelMore Mixed Source", Row.FieldNo(FilterFilterOneBranch), Database::Vendor);
        Observer.Expect('conditional_filterfilteronebranch_reltable', '0');
        Observer.Expect('conditional_filterfilteronebranch_relfield', '0');
        Observer.Expect('conditional_filterfilteronebranch_database', '23');
        Observer.Verify();
    end;

    // Text[50], TableRelation = if (Type = filter(<> " ")) "Unit of Measure".Description; a field Base Application declares. Prediction: 0/0.
    [Test]
    procedure FieldTable_Conditional_BaseApp_FilterNamed()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "Sales Line";
    begin
        ObserveRelation(Observer, 'conditional_baseapp_filternamed', Database::"Sales Line", Row.FieldNo("Unit of Measure"), Database::"Unit of Measure");
        Observer.Expect('conditional_baseapp_filternamed_reltable', '0');
        Observer.Expect('conditional_baseapp_filternamed_relfield', '0');
        Observer.Expect('conditional_baseapp_filternamed_database', '204');
        Observer.Verify();
    end;

    // Code[10], TableRelation = if ("Apply Jnl. Template Name" = filter(<> '')) "Gen. Journal Batch".Name where("Journal Template Name" = field("Apply Jnl. Template Name")); a field Base Application declares. Prediction: 0/0.
    [Test]
    procedure FieldTable_Conditional_BaseApp_FilterNamedWhere()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "General Ledger Setup";
    begin
        ObserveRelation(Observer, 'conditional_baseapp_filternamedwhere', Database::"General Ledger Setup", Row.FieldNo("Apply Jnl. Batch Name"), Database::"Gen. Journal Batch");
        Observer.Expect('conditional_baseapp_filternamedwhere_reltable', '0');
        Observer.Expect('conditional_baseapp_filternamedwhere_relfield', '0');
        Observer.Expect('conditional_baseapp_filternamedwhere_database', '232');
        Observer.Verify();
    end;

    // Integer, TableRelation = if ("Object Type" = filter(> " ")) AllObj."Object ID" where("Object Type" = field("Object Type")); a field Base Application declares. Prediction: 0/0.
    [Test]
    procedure FieldTable_Conditional_BaseApp_FilterOntoPlatform()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "Object Translation";
    begin
        ObserveRelation(Observer, 'conditional_baseapp_filterontoplatform', Database::"Object Translation", Row.FieldNo("Object ID"), Database::AllObj);
        Observer.Expect('conditional_baseapp_filterontoplatform_reltable', '0');
        Observer.Expect('conditional_baseapp_filterontoplatform_relfield', '0');
        Observer.Expect('conditional_baseapp_filterontoplatform_database', '2000000038');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor; the first of two key fields; NotBlank = true. Prediction: 23/0.
    [Test]
    procedure FieldTable_Combined_KeyFirstNotBlank()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Key Source";
    begin
        ObserveRelation(Observer, 'combined_keyfirstnotblank', Database::"MD RelMore Key Source", Row.FieldNo("Vendor No."), Database::Vendor);
        Observer.Expect('combined_keyfirstnotblank_reltable', '23');
        Observer.Expect('combined_keyfirstnotblank_relfield', '0');
        Observer.Expect('combined_keyfirstnotblank_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "Dimension Value"; the second of two key fields. Prediction: 349/0.
    [Test]
    procedure FieldTable_Combined_KeySecondOntoTwoKeys()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Key Source";
    begin
        ObserveRelation(Observer, 'combined_keysecondontotwokeys', Database::"MD RelMore Key Source", Row.FieldNo("Dim. Value Code"), Database::"Dimension Value");
        Observer.Expect('combined_keysecondontotwokeys_reltable', '349');
        Observer.Expect('combined_keysecondontotwokeys_relfield', '0');
        Observer.Expect('combined_keysecondontotwokeys_database', '349');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor; the only key field; TestTableRelation = false. Prediction: 23/0.
    [Test]
    procedure FieldTable_Combined_WholeKeyNoTest()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Key No Test";
    begin
        ObserveRelation(Observer, 'combined_wholekeynotest', Database::"MD RelMore Key No Test", Row.FieldNo("Vendor No."), Database::Vendor);
        Observer.Expect('combined_wholekeynotest_reltable', '23');
        Observer.Expect('combined_wholekeynotest_relfield', '0');
        Observer.Expect('combined_wholekeynotest_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor where("Country/Region Code" = const('XX')); a field of table extension 84333. Prediction: 23/0.
    [Test]
    procedure FieldTable_Combined_ExtWhere()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Mixed Source";
    begin
        ObserveRelation(Observer, 'combined_extwhere', Database::"MD RelMore Mixed Source", Row.FieldNo(ExtWhere), Database::Vendor);
        Observer.Expect('combined_extwhere_reltable', '23');
        Observer.Expect('combined_extwhere_relfield', '0');
        Observer.Expect('combined_extwhere_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor; a field of table extension 84333; FieldClass = FlowFilter. Prediction: 23/0.
    [Test]
    procedure FieldTable_Combined_ExtFilter()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Mixed Source";
    begin
        ObserveRelation(Observer, 'combined_extfilter', Database::"MD RelMore Mixed Source", Row.FieldNo(ExtFilter), Database::Vendor);
        Observer.Expect('combined_extfilter_reltable', '23');
        Observer.Expect('combined_extfilter_relfield', '0');
        Observer.Expect('combined_extfilter_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "Dimension Value"; a field of table extension 84333. Prediction: 349/0.
    [Test]
    procedure FieldTable_Combined_ExtTwoKeys()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelMore Mixed Source";
    begin
        ObserveRelation(Observer, 'combined_exttwokeys', Database::"MD RelMore Mixed Source", Row.FieldNo(ExtTwoKeys), Database::"Dimension Value");
        Observer.Expect('combined_exttwokeys_reltable', '349');
        Observer.Expect('combined_exttwokeys_relfield', '0');
        Observer.Expect('combined_exttwokeys_database', '349');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor; a field of table extension 84334. Prediction: 23/0.
    [Test]
    procedure FieldTable_Combined_ExtensionOfXAppA()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT LM XA Setup";
    begin
        ObserveRelation(Observer, 'combined_extensionofxappa', Database::"LT LM XA Setup", Row.FieldNo("MD RelMore Vendor"), Database::Vendor);
        Observer.Expect('combined_extensionofxappa_reltable', '23');
        Observer.Expect('combined_extensionofxappa_relfield', '0');
        Observer.Expect('combined_extensionofxappa_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor; a field of table extension 84335. Prediction: 23/0.
    [Test]
    procedure FieldTable_Combined_ExtensionOfBusinessFoundation()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "No. Series Relationship";
    begin
        ObserveRelation(Observer, 'combined_extensionofbusinessfoundation', Database::"No. Series Relationship", Row.FieldNo("MD RelMore Vendor"), Database::Vendor);
        Observer.Expect('combined_extensionofbusinessfoundation_reltable', '23');
        Observer.Expect('combined_extensionofbusinessfoundation_relfield', '0');
        Observer.Expect('combined_extensionofbusinessfoundation_database', '23');
        Observer.Verify();
    end;

    // Code[10], TableRelation = Language; a field Base Application declares, onto a System Application table. Prediction: 8/0.
    [Test]
    procedure FieldTable_Combined_BaseAppFieldOntoSystemApp()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record Customer;
    begin
        ObserveRelation(Observer, 'combined_baseappfieldontosystemapp', Database::Customer, Row.FieldNo("Language Code"), Database::Language);
        Observer.Expect('combined_baseappfieldontosystemapp_reltable', '8');
        Observer.Expect('combined_baseappfieldontosystemapp_relfield', '0');
        Observer.Expect('combined_baseappfieldontosystemapp_database', '8');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "No. Series"; a field Base Application declares, onto a Business Foundation table. Prediction: 308/0.
    [Test]
    procedure FieldTable_Combined_BaseAppFieldOntoBusinessFoundation()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "Sales & Receivables Setup";
    begin
        ObserveRelation(Observer, 'combined_baseappfieldontobusinessfoundation', Database::"Sales & Receivables Setup", Row.FieldNo("Customer Nos."), Database::"No. Series");
        Observer.Expect('combined_baseappfieldontobusinessfoundation_reltable', '308');
        Observer.Expect('combined_baseappfieldontobusinessfoundation_relfield', '0');
        Observer.Expect('combined_baseappfieldontobusinessfoundation_database', '308');
        Observer.Verify();
    end;
}
