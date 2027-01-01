// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-work-with-translation-files
// Scope: in-scope
// Fixture of tests/al-language/localization/app-xliff/LOCXlfSourceMarkup.Codeunit.al: which file of this app gives a text when BC does not
// read the file of the language. The name of an object, field, value or control says which files have a unit for it: D the file that BC
// does not read (nl-BE, it-CH, de-DE), S a second file of the language (nl-BE), P the file of the primary language (nl-NL, it-IT), E the
// en-US file. The target is the source and that letter. `Repeated` has two units in a file, with and without `translate`.
// `Ordinary` has one unit with a target in the ru-RU and the tr-TR file.
// local object: the captions of the fields, tables, enum values, pages, controls and labels are what the translation files change.
table 62045 "LOC XlfOrd Row"
{
    fields
    {
        field(1; K; Integer) { }
        field(10; "DSPE"; Integer) { Caption = 'DSPE C'; }
        field(11; "DPE"; Integer) { Caption = 'DPE C'; }
        field(12; "DE"; Integer) { Caption = 'DE C'; }
        field(13; "D"; Integer) { Caption = 'D C'; }
        field(14; "PE"; Integer) { Caption = 'PE C'; }
        field(15; "None"; Integer) { Caption = 'None C'; }
        field(16; "Repeated"; Integer) { Caption = 'Repeated C'; }
        field(17; "Ordinary"; Integer) { Caption = 'Ordinary C'; }
        field(20; "O DSPE"; Option)
        {
            OptionMembers = a,b;
            OptionCaption = 'DSPE O,b';
        }
        field(21; "O DPE"; Option)
        {
            OptionMembers = a,b;
            OptionCaption = 'DPE O,b';
        }
        field(22; "O DE"; Option)
        {
            OptionMembers = a,b;
            OptionCaption = 'DE O,b';
        }
        field(23; "O D"; Option)
        {
            OptionMembers = a,b;
            OptionCaption = 'D O,b';
        }
        field(24; "O PE"; Option)
        {
            OptionMembers = a,b;
            OptionCaption = 'PE O,b';
        }
        field(25; "O None"; Option)
        {
            OptionMembers = a,b;
            OptionCaption = 'None O,b';
        }
    }
    keys
    {
        key(PK; K) { }
    }
}

table 62046 "LOC XlfOrd Host"
{
    fields
    {
        field(1; K; Integer) { }
        field(10; "H DSPE"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LOC XlfOrd Row"."DSPE");
        }
        field(11; "H DPE"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LOC XlfOrd Row"."DPE");
        }
        field(12; "H DE"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LOC XlfOrd Row"."DE");
        }
        field(13; "H D"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LOC XlfOrd Row"."D");
        }
        field(14; "H PE"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LOC XlfOrd Row"."PE");
        }
        field(15; "H None"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LOC XlfOrd Row"."None");
        }
        field(16; "H Repeated"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LOC XlfOrd Row"."Repeated");
        }
    }
    keys
    {
        key(PK; K) { }
    }
}

enum 62047 "LOC XlfOrd Enum"
{
    Extensible = true;

    value(0; "DSPE") { Caption = 'DSPE E'; }
    value(1; "DPE") { Caption = 'DPE E'; }
    value(2; "DE") { Caption = 'DE E'; }
    value(3; "D") { Caption = 'D E'; }
    value(4; "PE") { Caption = 'PE E'; }
    value(5; "None") { Caption = 'None E'; }
    value(6; "Repeated") { Caption = 'Repeated E'; }
}

query 62048 "LOC XlfOrd Flow"
{
    elements
    {
        dataitem(D; "LOC XlfOrd Host")
        {
            column(cDSPE; "H DSPE") { }
            column(cDPE; "H DPE") { }
            column(cDE; "H DE") { }
            column(cD; "H D") { }
            column(cPE; "H PE") { }
            column(cNone; "H None") { }
            column(cRepeated; "H Repeated") { }
        }
    }
}

query 62049 "LOC XlfOrd Normal"
{
    elements
    {
        dataitem(D; "LOC XlfOrd Row")
        {
            column(cDSPE; "DSPE") { }
            column(cDPE; "DPE") { }
            column(cDE; "DE") { }
            column(cD; "D") { }
            column(cPE; "PE") { }
            column(cNone; "None") { }
            column(cRepeated; "Repeated") { }
        }
    }
}

codeunit 62050 "LOC XlfOrd Labels"
{
    var
        DSPELbl: Label 'DSPE L';
        DPELbl: Label 'DPE L';
        DELbl: Label 'DE L';
        DLbl: Label 'D L';
        PELbl: Label 'PE L';
        NoneLbl: Label 'None L';
        RepeatedLbl: Label 'Repeated L';

    procedure Texts(): Text
    begin
        exit(DSPELbl + ' | ' + DPELbl + ' | ' + DELbl + ' | ' + DLbl + ' | ' + PELbl + ' | ' + NoneLbl);
    end;

    procedure Repeated(): Text
    begin
        exit(RepeatedLbl);
    end;
}

table 62051 "LOC XlfOrd DSPE"
{
    Caption = 'DSPE Table';

    fields
    {
        field(1; K; Integer) { }
    }
    keys
    {
        key(PK; K) { }
    }
}

page 62265 "LOC XlfOrd DSPE"
{
    Caption = 'DSPE Page';
    PageType = Card;
    SourceTable = "LOC XlfOrd Row";
}

table 62052 "LOC XlfOrd DPE"
{
    Caption = 'DPE Table';

    fields
    {
        field(1; K; Integer) { }
    }
    keys
    {
        key(PK; K) { }
    }
}

page 62266 "LOC XlfOrd DPE"
{
    Caption = 'DPE Page';
    PageType = Card;
    SourceTable = "LOC XlfOrd Row";
}

table 62053 "LOC XlfOrd DE"
{
    Caption = 'DE Table';

    fields
    {
        field(1; K; Integer) { }
    }
    keys
    {
        key(PK; K) { }
    }
}

page 62267 "LOC XlfOrd DE"
{
    Caption = 'DE Page';
    PageType = Card;
    SourceTable = "LOC XlfOrd Row";
}

table 62054 "LOC XlfOrd D"
{
    Caption = 'D Table';

    fields
    {
        field(1; K; Integer) { }
    }
    keys
    {
        key(PK; K) { }
    }
}

page 62268 "LOC XlfOrd D"
{
    Caption = 'D Page';
    PageType = Card;
    SourceTable = "LOC XlfOrd Row";
}

page 62269 "LOC XlfOrd Part DSPE"
{
    Caption = 'DSPE Part';
    PageType = CardPart;
    SourceTable = "LOC XlfOrd Row";
}

page 62270 "LOC XlfOrd Part DPE"
{
    Caption = 'DPE Part';
    PageType = CardPart;
    SourceTable = "LOC XlfOrd Row";
}

page 62271 "LOC XlfOrd Part DE"
{
    Caption = 'DE Part';
    PageType = CardPart;
    SourceTable = "LOC XlfOrd Row";
}

page 62272 "LOC XlfOrd Part D"
{
    Caption = 'D Part';
    PageType = CardPart;
    SourceTable = "LOC XlfOrd Row";
}

page 62273 "LOC XlfOrd Card"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LOC XlfOrd Row";

    layout
    {
        area(Content)
        {
            field("Own DSPE"; Rec.K) { Caption = 'DSPE Control'; }
            field("Bound DSPE"; Rec."DSPE") { }
            field("Own DPE"; Rec.K) { Caption = 'DPE Control'; }
            field("Bound DPE"; Rec."DPE") { }
            field("Own DE"; Rec.K) { Caption = 'DE Control'; }
            field("Bound DE"; Rec."DE") { }
            field("Own D"; Rec.K) { Caption = 'D Control'; }
            field("Bound D"; Rec."D") { }
            field("Own PE"; Rec.K) { Caption = 'PE Control'; }
            field("Bound PE"; Rec."PE") { }
            field("Own None"; Rec.K) { Caption = 'None Control'; }
            field("Bound None"; Rec."None") { }
            part("Part DSPE"; "LOC XlfOrd Part DSPE") { }
            part("Part DPE"; "LOC XlfOrd Part DPE") { }
            part("Part DE"; "LOC XlfOrd Part DE") { }
            part("Part D"; "LOC XlfOrd Part D") { }
        }
    }
}

page 62274 "LOC XlfOrd Ext DPE"
{
    PageType = Card;
    SourceTable = "LOC XlfOrd Row";
}

page 62275 "LOC XlfOrd Ext D"
{
    PageType = Card;
    SourceTable = "LOC XlfOrd Row";
}
