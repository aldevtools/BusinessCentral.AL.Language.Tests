// Objects of codeunit "TP Typed Number Forms".
// local object: the DecimalPlaces, AutoFormat, MinValue and MaxValue properties of these fields and controls are under test
table 63137 "TP Typed Number Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; T02; Decimal) { DecimalPlaces = 0 : 2; }
        field(3; Bounded; Decimal) { DecimalPlaces = 0 : 2; MinValue = 1; MaxValue = 10; }
        field(4; Bound22; Decimal) { DecimalPlaces = 2 : 2; MinValue = 1; MaxValue = 10; }
        field(5; Bound04; Decimal) { DecimalPlaces = 0 : 4; MinValue = 1; MaxValue = 10; }
        field(6; A2Dp; Decimal) { AutoFormatType = 2; AutoFormatExpression = ''; DecimalPlaces = 0 : 3; }
        field(7; A11Dp; Decimal) { AutoFormatType = 11; AutoFormatExpression = '<Precision,0:3><Standard Format,0>'; DecimalPlaces = 0 : 1; }
        field(8; T06; Decimal) { DecimalPlaces = 0 : 6; }
        field(9; BoundInt; Integer) { MinValue = 1; MaxValue = 10; }
        field(10; Whole; Integer) { }
        field(11; Big; BigInteger) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

// local object: see the table
page 63009 "TP Typed Number Card"
{
    PageType = Card;
    SourceTable = "TP Typed Number Row";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field(T02; Rec.T02) { }
            field(Bounded; Rec.Bounded) { }
            field(Bound22; Rec.Bound22) { }
            field(Bound04; Rec.Bound04) { }
            field(PBound; Rec.T02) { MinValue = 1; MaxValue = 10; }
            field(BoundInt; Rec.BoundInt) { }
            field(Whole; Rec.Whole) { }
            field(Big; Rec.Big) { }
            field(VInt; VInt) { }
            field(VDec; VDec) { }
            field(VBound; VBound) { MinValue = 1; MaxValue = 10; }
            field(VBound04; VBound04) { MinValue = 1; MaxValue = 10; DecimalPlaces = 0 : 4; }
            field(A2Dp; Rec.A2Dp) { }
            field(A11Dp; Rec.A11Dp) { }
            field(PA2OverDp; Rec.T06) { AutoFormatType = 2; AutoFormatExpression = ''; }
            field(PA11OverDp; Rec.T06) { AutoFormatType = 11; AutoFormatExpression = '<Precision,0:3><Standard Format,0>'; }
            field(PA2AndDp; Rec.T06) { AutoFormatType = 2; AutoFormatExpression = ''; DecimalPlaces = 0 : 3; }
            field(PA11AndDp; Rec.T06) { AutoFormatType = 11; AutoFormatExpression = '<Precision,0:3><Standard Format,0>'; DecimalPlaces = 0 : 1; }
            field(PA0AndDp; Rec.T06) { AutoFormatType = 0; AutoFormatExpression = '<Precision,0:3>'; DecimalPlaces = 0 : 1; }
        }
    }
    var
        VInt: Integer;
        VDec: Decimal;
        VBound: Decimal;
        VBound04: Decimal;
}
