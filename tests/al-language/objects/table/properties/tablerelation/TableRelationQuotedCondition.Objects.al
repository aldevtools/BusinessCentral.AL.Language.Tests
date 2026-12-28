// Objects of the QC probes (tests QC_* in codeunit 74068 "LT Table Relation Quotes").
// local object: the if (...) condition of each TableRelation is what the tests check.
// Each condition is a filter() on the field's own value: written with a quoted value made of quote characters, except NeCode and
// Arms, which name ordinary codes.

table 67801 "REC QC Target"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
    }

    keys { key(PK; "Code") { Clustered = true; } }
}

table 67802 "REC QC Setup"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; NeQ0; Code[20]) { TableRelation = if (NeQ0 = filter(<> '''''')) "REC QC Target"."Code"; }
        field(3; NeQ1; Code[20]) { TableRelation = if (NeQ1 = filter(<> '''''''''')) "REC QC Target"."Code"; }
        field(4; NeQ2; Code[20]) { TableRelation = if (NeQ2 = filter(<> '''''''''''''')) "REC QC Target"."Code"; }
        field(5; NeQ3; Code[20]) { TableRelation = if (NeQ3 = filter(<> '''''''''''''''''')) "REC QC Target"."Code"; }
        field(6; EqQ2; Code[20]) { TableRelation = if (EqQ2 = filter('''''''''''''')) "REC QC Target"."Code"; }
        field(7; NeCode; Code[20]) { TableRelation = if (NeCode = filter(<> 'AAA')) "REC QC Target"."Code"; }
        field(8; Arms; Code[20])
        {
            TableRelation = if (Arms = filter('AAA|BBB')) "REC QC Target"."Code"
            else "REC QC Target"."Code" where("Code" = const('ZZZ'));
        }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}

page 67801 "REC QC Setup Card"
{
    PageType = Card;
    SourceTable = "REC QC Setup";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(NeQ2; Rec.NeQ2) { ApplicationArea = All; }
        }
    }
}
