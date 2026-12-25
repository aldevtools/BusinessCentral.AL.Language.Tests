// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tablerelation-property
// Scope: in-scope (Cloud). Objects only, no tests: what the LookupActions*.al files share.
// Fixtures used: none.
// The row table of the cells that need no table of their own, its part page, and the table and page whose
//   TableRelation fields start the lookups of the TR cells.
// local object: the page shapes are what the tests check
// BC versions: 27, 28, 29

table 76384 "BA Row"
{
    DataClassification = SystemMetadata;
    LookupPageId = "BA P1";
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 76533 "BA Part0"
{
    PageType = ListPart;
    SourceTable = "BA Row";
    ApplicationArea = All;
    layout { area(Content) { repeater(Rows) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } } }
}

table 76386 "BA Host"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; PK; Code[10]) { }
        field(7; R6; Code[10]) { TableRelation = "BA T6"; }
        field(11; R10; Code[10]) { TableRelation = "BA T10"; }
        field(13; R12; Code[10]) { TableRelation = "BA T12"; }
        field(22; R21; Code[10]) { TableRelation = "BA T21"; }
        field(23; R22; Code[10]) { TableRelation = "BA T22"; }
        field(31; R30; Code[10]) { TableRelation = "BA T30"; }
        field(34; R33; Code[10]) { TableRelation = "BA T33"; }
        field(42; R41; Code[10]) { TableRelation = "BA T41"; }
        field(46; R45; Code[10]) { TableRelation = "BA T45"; }
        field(53; R52; Code[10]) { TableRelation = "BA T52"; }
        field(56; R55; Code[10]) { TableRelation = "BA T55"; }
        field(61; R60; Code[10]) { TableRelation = "BA T60"; }
        field(64; R63; Code[10]) { TableRelation = "BA T63"; }
        field(70; R69; Code[10]) { TableRelation = "BA T69"; }
        field(76; R75; Code[10]) { TableRelation = "BA T75"; }
        field(78; R77; Code[10]) { TableRelation = "BA T77"; }
        field(85; R84; Code[10]) { TableRelation = "BA T84"; }
        field(94; R93; Code[10]) { TableRelation = "BA T93"; }
        field(97; R96; Code[10]) { TableRelation = "BA T96"; }
        field(108; R107; Code[10]) { TableRelation = "BA T107"; }
        field(109; R108; Code[10]) { TableRelation = "BA T108"; }
        field(117; R116; Code[10]) { TableRelation = "BA T116"; }
        field(121; R120; Code[10]) { TableRelation = "BA T120"; }
        field(132; R131; Code[10]) { TableRelation = "BA T131"; }
        field(133; R132; Code[10]) { TableRelation = "BA T132"; }
        field(141; R140; Code[10]) { TableRelation = "BA T140"; }
        field(145; R144; Code[10]) { TableRelation = "BA T144"; }
        field(156; R155; Code[10]) { TableRelation = "BA T155"; }
        field(157; R156; Code[10]) { TableRelation = "BA T156"; }
        field(165; R164; Code[10]) { TableRelation = "BA T164"; }
        field(177; R176; Code[10]) { TableRelation = "BA T176"; }
        field(180; R179; Code[10]) { TableRelation = "BA T179"; }
        field(189; R188; Code[10]) { TableRelation = "BA T188"; }
        field(200; R199; Code[10]) { TableRelation = "BA T199"; }
        field(201; R200; Code[10]) { TableRelation = "BA T200"; }
        field(204; R203; Code[10]) { TableRelation = "BA T203"; }
        field(213; R212; Code[10]) { TableRelation = "BA T212"; }
        field(224; R223; Code[10]) { TableRelation = "BA T223"; }
        field(225; R224; Code[10]) { TableRelation = "BA T224"; }
        field(234; R233; Code[10]) { TableRelation = "BA T233"; }
        field(237; R236; Code[10]) { TableRelation = "BA T236"; }
    }
    keys { key(Key1; PK) { Clustered = true; } }
}

page 76535 "BA Host Page"
{
    PageType = Card;
    SourceTable = "BA Host";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            field(R6; Rec.R6) { ApplicationArea = All; }
            field(R10; Rec.R10) { ApplicationArea = All; }
            field(R12; Rec.R12) { ApplicationArea = All; }
            field(R21; Rec.R21) { ApplicationArea = All; }
            field(R22; Rec.R22) { ApplicationArea = All; }
            field(R30; Rec.R30) { ApplicationArea = All; }
            field(R33; Rec.R33) { ApplicationArea = All; }
            field(R41; Rec.R41) { ApplicationArea = All; }
            field(R45; Rec.R45) { ApplicationArea = All; }
            field(R52; Rec.R52) { ApplicationArea = All; }
            field(R55; Rec.R55) { ApplicationArea = All; }
            field(R60; Rec.R60) { ApplicationArea = All; }
            field(R63; Rec.R63) { ApplicationArea = All; }
            field(R69; Rec.R69) { ApplicationArea = All; }
            field(R75; Rec.R75) { ApplicationArea = All; }
            field(R77; Rec.R77) { ApplicationArea = All; }
            field(R84; Rec.R84) { ApplicationArea = All; }
            field(R93; Rec.R93) { ApplicationArea = All; }
            field(R96; Rec.R96) { ApplicationArea = All; }
            field(R107; Rec.R107) { ApplicationArea = All; }
            field(R108; Rec.R108) { ApplicationArea = All; }
            field(R116; Rec.R116) { ApplicationArea = All; }
            field(R120; Rec.R120) { ApplicationArea = All; }
            field(R131; Rec.R131) { ApplicationArea = All; }
            field(R132; Rec.R132) { ApplicationArea = All; }
            field(R140; Rec.R140) { ApplicationArea = All; }
            field(R144; Rec.R144) { ApplicationArea = All; }
            field(R155; Rec.R155) { ApplicationArea = All; }
            field(R156; Rec.R156) { ApplicationArea = All; }
            field(R164; Rec.R164) { ApplicationArea = All; }
            field(R176; Rec.R176) { ApplicationArea = All; }
            field(R179; Rec.R179) { ApplicationArea = All; }
            field(R188; Rec.R188) { ApplicationArea = All; }
            field(R199; Rec.R199) { ApplicationArea = All; }
            field(R200; Rec.R200) { ApplicationArea = All; }
            field(R203; Rec.R203) { ApplicationArea = All; }
            field(R212; Rec.R212) { ApplicationArea = All; }
            field(R223; Rec.R223) { ApplicationArea = All; }
            field(R224; Rec.R224) { ApplicationArea = All; }
            field(R233; Rec.R233) { ApplicationArea = All; }
            field(R236; Rec.R236) { ApplicationArea = All; }
        }
    }
}
