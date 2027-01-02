// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/
//   dev-itpro/developer/methods-auto/testfield/testfield-asinteger-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: none, the definitions below are what TestPageOptionWithoutMember.al measures; BC versions: 27.5+
// local object: an enum whose numbers have gaps
enum 87884 "TP Option Gap"
{
    Extensible = true;

    value(0; Zero) { }
    value(1; One) { }
    value(2; Two) { }
    value(5; Five) { }
    value(737; Many) { }
    value(1000; Thousand) { }
}

// local object: an enum whose numbers have gaps
enum 87885 "TP Option Gap Fixed"
{
    Extensible = false;

    value(0; Zero) { }
    value(1; One) { }
    value(2; Two) { }
    value(5; Five) { }
    value(737; Many) { }
    value(1000; Thousand) { }
}

// local object: an enum with blank names and captions
enum 87886 "TP Option Blank"
{
    Extensible = true;

    value(0; " ") { }
    value(1; One) { Caption = ' '; }
    value(2; Two) { Caption = ''; }
    value(3; Three) { Caption = 'Drei'; }
    value(4; "  ") { Caption = 'Quattro'; }
}

// local object: options with a blank member, with and without a caption of their own
table 87884 "TP Option Member Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Opt; Option) { OptionMembers = Zero,One,Two,,Four; }
        field(3; OptCap; Option) { OptionMembers = Zero,One,Two,,Four; OptionCaption = 'Nil,Uno,Due,,Quattro'; }
        field(4; EnumGap; Enum "TP Option Gap") { }
        field(5; EnumFixed; Enum "TP Option Gap Fixed") { }
        field(6; OptSpace; Option) { OptionMembers = " ",One,Two,"  ",Four; }
        field(7; OptCapSpace; Option) { OptionMembers = Zero,One,Two,Three,Four; OptionCaption = ' ,Uno,,  ,Quattro'; }
        field(8; EnumSpace; Enum "TP Option Blank") { }
        field(9; OptNewest; Option) { OptionMembers = Zero,One,Two,,Four; FieldClass = FlowField; CalcFormula = max("TP Option Member Row".Opt); }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// local object: each control shows an option or an enum from another source
page 87884 "TP Option Member Card"
{
    PageType = Card;
    SourceTable = "TP Option Member Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(OptField; Rec.Opt) { }
                field(OptFieldCap; Rec.OptCap) { }
                field(OptCtlLong; Rec.Opt) { OptionCaption = 'A,B,C,D,E,F,G'; }
                field(OptCtlShort; Rec.Opt) { OptionCaption = 'A,B'; }
                field(OptVar; OptGlobal) { }
                field(OptVarCap; OptGlobal) { OptionCaption = 'A,B,C,D,E,F,G'; }
                field(OptCall; OptOf()) { }
                field(EnumField; Rec.EnumGap) { }
                field(EnumFixed; Rec.EnumFixed) { }
                field(EnumVar; EnumGlobal) { }
                field(OptSpace; Rec.OptSpace) { }
                field(OptCapSpace; Rec.OptCapSpace) { }
                field(OptCtlSpace; Rec.Opt) { OptionCaption = 'A, ,,D,E'; }
                field(EnumSpace; Rec.EnumSpace) { }
                field(EnumCtlCap; Rec.EnumGap) { OptionCaption = 'A,B'; }
                field(OptHide; Rec.Opt) { HideValue = true; }
                field(OptZero; Rec.Opt) { BlankZero = true; }
                field(OptZeroCap; Rec.Opt) { BlankZero = true; OptionCaption = 'A,B'; }
                field(EnumZero; Rec.EnumGap) { BlankZero = true; }
                field(OptFlow; Rec.OptNewest) { }
                field(OptClass; Rec.Opt) { CaptionClass = '3,Opt'; }
                field(OptCtlNone; Rec.Opt) { OptionCaption = ',,,,,'; }
            }
            cuegroup(Cues)
            {
                field(OptCue; Rec.Opt) { }
                field(EnumCue; Rec.EnumGap) { }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        OptGlobal := Rec.Opt;
        EnumGlobal := Rec.EnumGap;
    end;

    local procedure OptOf(): Option Zero,One,Two,,Four
    begin
        exit(Rec.Opt);
    end;

    var
        OptGlobal: Option Zero,One,Two,,Four;
        EnumGlobal: Enum "TP Option Gap";
}

// local object: the same table on a list
page 87885 "TP Option Member List"
{
    PageType = List;
    SourceTable = "TP Option Member Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(OptField; Rec.Opt) { }
                field(EnumField; Rec.EnumGap) { }
            }
        }
    }
}

// local object: a control of an extension
pageextension 87884 "TP Option Member Ext" extends "TP Option Member Card"
{
    layout
    {
        addlast(General)
        {
            field(OptExt; Rec.Opt) { }
        }
    }
}

// local object: the same on a request page
report 87884 "TP Option Member Report"
{
    ProcessingOnly = true;
    ApplicationArea = All;
    UsageCategory = None;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(OptReq; OptGlobal) { }
                field(EnumReq; EnumGlobal) { }
            }
        }
    }

    procedure SetNumber(Number: Integer)
    begin
        OptGlobal := Number;
        EnumGlobal := Number;
    end;

    var
        OptGlobal: Option Zero,One,Two,,Four;
        EnumGlobal: Enum "TP Option Gap";
}
