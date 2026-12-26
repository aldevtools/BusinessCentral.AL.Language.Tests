// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// local object: a page that binds controls with value-shaping properties.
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
                field(IntegerTop; IntegerTop) { ApplicationArea = All; }
                field(IntegerBottom; IntegerBottom) { ApplicationArea = All; }
                field(BigAboveInteger; BigAboveInteger) { ApplicationArea = All; }
                field(BigBelowInteger; BigBelowInteger) { ApplicationArea = All; }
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
        IntegerTop: Integer;
        IntegerBottom: Integer;
        BigAboveInteger: BigInteger;
        BigBelowInteger: BigInteger;

    trigger OnOpenPage()
    begin
        IntegerTop := 2147483647;
        IntegerBottom := -2147483647 - 1;
        BigAboveInteger := 2147483648L;
        BigBelowInteger := -2147483649L;
        Places2 := 2.5;
        Places0 := 2.5;
        AutoAmount := 1234.567;
        CaptionSecond := 1;
        BelowDay := 86399999;
        WholeDay := 86400000;
        PastDay := 86400001;
    end;
}
