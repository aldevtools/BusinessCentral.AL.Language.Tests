// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// local object: pages that bind controls with value-shaping properties, and an empty list with one field of each type.
// Probe: TestPage field As*() for those controls (al-runner 10736, runner PR 11307).
// Result: asserted in TestPageAsConversionMore.al.
// BC versions: 27-29

page 84440 "LT ASC Prop"
{
    PageType = Card;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Places2; Places2) { ApplicationArea = All; DecimalPlaces = 2 : 2; }
                field(Places0; Places0) { ApplicationArea = All; DecimalPlaces = 0 : 0; }
                field(AutoAmount; AutoAmount) { ApplicationArea = All; AutoFormatType = 1; }
                field(CaptionFirst; CaptionFirst) { ApplicationArea = All; OptionCaption = 'Nil,Uno,Dos'; }
                field(CaptionSecond; CaptionSecond) { ApplicationArea = All; OptionCaption = 'Nil,Uno,Dos'; }
                field(BelowDay; BelowDay) { ApplicationArea = All; }
                field(WholeDay; WholeDay) { ApplicationArea = All; }
                field(PastDay; PastDay) { ApplicationArea = All; }
            }
        }
    }

    var
        Places2: Decimal;
        Places0: Decimal;
        AutoAmount: Decimal;
        CaptionFirst: Option Zero,One,Two;
        CaptionSecond: Option Zero,One,Two;
        BelowDay: Integer;
        WholeDay: Integer;
        PastDay: Integer;

    trigger OnOpenPage()
    begin
        Places2 := 2.5;
        Places0 := 2.5;
        AutoAmount := 1234.567;
        CaptionSecond := 1;
        BelowDay := 86399999;
        WholeDay := 86400000;
        PastDay := 86400001;
    end;
}

page 84441 "LT ASC Empty"
{
    PageType = List;
    SourceTable = "LT ASC Row";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(CodeEmpty; Rec.CodeEmpty) { ApplicationArea = All; }
                field(Dec0; Rec.Dec0) { ApplicationArea = All; }
                field(BoolFalse; Rec.BoolFalse) { ApplicationArea = All; }
                field(Opt0; Rec.Opt0) { ApplicationArea = All; }
                field(Enum0; Rec.Enum0) { ApplicationArea = All; }
                field(BigInt5; Rec.BigInt5) { ApplicationArea = All; }
                field(DateBlank; Rec.DateBlank) { ApplicationArea = All; }
                field(TimeBlank; Rec.TimeBlank) { ApplicationArea = All; }
                field(Dur0; Rec.Dur0) { ApplicationArea = All; }
                field(GuidNull; Rec.GuidNull) { ApplicationArea = All; }
                field(FormulaEmpty; Rec.FormulaEmpty) { ApplicationArea = All; }
            }
        }
    }
}
