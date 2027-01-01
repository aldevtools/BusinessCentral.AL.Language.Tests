// Tables, table extension and page for the Decimal format tests of this folder (DecimalFormat*.Codeunit.al).
// Generated from the probe app the cells were measured with; object ids are the only change.
table 95050 "FFD Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; PK; Integer) { }
        field(10; D3Min; Decimal) { DecimalPlaces = 3 :; }
        field(11; DMax5; Decimal) { DecimalPlaces = 5 :; }
        field(12; D3; Decimal) { DecimalPlaces = 3; }
        field(13; D33; Decimal) { DecimalPlaces = 3 : 3; }
        field(14; D1Min; Decimal) { DecimalPlaces = 1 :; }
        field(15; DMax0; Decimal) { DecimalPlaces = 0 :; }
        field(16; A1Cur; Decimal) { AutoFormatType = 1; AutoFormatExpression = 'FFD'; }
        field(17; A1No; Decimal) { AutoFormatType = 1; AutoFormatExpression = 'NOPE'; }
        field(18; A1CurDp; Decimal) { AutoFormatType = 1; AutoFormatExpression = 'FFD'; DecimalPlaces = 0 : 5; }
        field(19; A1Min; Decimal) { AutoFormatType = 1; DecimalPlaces = 3 :; }
        field(20; A2Cur; Decimal) { AutoFormatType = 2; AutoFormatExpression = 'FFD'; }
        field(21; A2Min; Decimal) { AutoFormatType = 2; DecimalPlaces = 3 :; }
        field(22; A10Min; Decimal) { AutoFormatType = 10; AutoFormatExpression = '<Precision,4:4><Standard Format,0>'; DecimalPlaces = 3 :; }
        field(23; A0Cur; Decimal) { AutoFormatType = 0; AutoFormatExpression = 'FFD'; }
        field(24; A0Min; Decimal) { AutoFormatType = 0; DecimalPlaces = 3 :; }
        field(25; Code1; Code[10]) { }
        field(26; A1Fld; Decimal) { AutoFormatType = 1; AutoFormatExpression = Rec.Code1; }
        field(27; A1Empty; Decimal) { AutoFormatType = 1; AutoFormatExpression = ''; DecimalPlaces = 3 :; }
    }
    keys { key(PK; PK) { Clustered = true; } }
}

tableextension 95050 "FFD Row Ext" extends "FFD Row"
{
    fields
    {
        field(95050; X3Min; Decimal) { DecimalPlaces = 3 :; }
        field(95051; XA1Cur; Decimal) { AutoFormatType = 1; AutoFormatExpression = 'FFD'; }
    }
}

page 95050 "FFD Card"
{
    PageType = Card;
    SourceTable = "FFD Row";
    layout
    {
        area(Content)
        {
            field(D3Min; Rec.D3Min) { ApplicationArea = All; }
            field(DMax5; Rec.DMax5) { ApplicationArea = All; }
            field(D3; Rec.D3) { ApplicationArea = All; }
            field(D33; Rec.D33) { ApplicationArea = All; }
            field(D1Min; Rec.D1Min) { ApplicationArea = All; }
            field(DMax0; Rec.DMax0) { ApplicationArea = All; }
            field(A1Cur; Rec.A1Cur) { ApplicationArea = All; }
            field(A1No; Rec.A1No) { ApplicationArea = All; }
            field(A1CurDp; Rec.A1CurDp) { ApplicationArea = All; }
            field(A1Min; Rec.A1Min) { ApplicationArea = All; }
            field(A2Cur; Rec.A2Cur) { ApplicationArea = All; }
            field(A2Min; Rec.A2Min) { ApplicationArea = All; }
            field(A10Min; Rec.A10Min) { ApplicationArea = All; }
            field(A0Cur; Rec.A0Cur) { ApplicationArea = All; }
            field(A0Min; Rec.A0Min) { ApplicationArea = All; }
            field(A1Fld; Rec.A1Fld) { ApplicationArea = All; }
            field(A1Empty; Rec.A1Empty) { ApplicationArea = All; }
            field(X3Min; Rec.X3Min) { ApplicationArea = All; }
            field(XA1Cur; Rec.XA1Cur) { ApplicationArea = All; }
        }
    }
}

table 95051 "FFE Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; PK; Integer) { }
        field(2; Code1; Code[10]) { }
        field(3; Blank1; Code[10]) { }
        field(10; D3Min; Decimal) { DecimalPlaces = 3 :; }
        field(11; A1Cur; Decimal) { AutoFormatType = 1; AutoFormatExpression = 'FFD'; }
        field(12; U1; Decimal) { AutoFormatType = 1; }
        field(13; U2; Decimal) { AutoFormatType = 2; }
        field(14; U2Dp; Decimal) { AutoFormatType = 2; DecimalPlaces = 0 : 5; }
        field(15; C2Dp; Decimal) { AutoFormatType = 2; AutoFormatExpression = 'FFD'; DecimalPlaces = 0 : 5; }
        field(16; C2Min; Decimal) { AutoFormatType = 2; AutoFormatExpression = 'FFD'; DecimalPlaces = 3 :; }
        field(17; C1Min; Decimal) { AutoFormatType = 1; AutoFormatExpression = 'FFD'; DecimalPlaces = 5 :; }
        field(18; T10Dp; Decimal) { AutoFormatType = 10; AutoFormatExpression = '<Precision,4:4><Standard Format,0>'; DecimalPlaces = 0 : 2; }
        field(19; P1; Decimal) { AutoFormatType = 1; AutoFormatExpression = GetCur(); }
        field(20; P2; Decimal) { AutoFormatType = 2; AutoFormatExpression = GetCur(); }
        field(21; P10; Decimal) { AutoFormatType = 10; AutoFormatExpression = GetPrecision(); }
        field(22; B1; Decimal) { AutoFormatType = 1; AutoFormatExpression = Rec.Blank1; }
        field(23; T4; Decimal) { AutoFormatType = 4; AutoFormatExpression = 'FFD'; }
        field(24; T5; Decimal) { AutoFormatType = 5; AutoFormatExpression = 'NOPE'; }
        field(25; F2; Decimal) { AutoFormatType = 2; AutoFormatExpression = Rec.Code1; }
    }
    keys { key(PK; PK) { Clustered = true; } }

    procedure GetCur(): Code[10]
    begin
        exit(Rec.Code1);
    end;

    procedure GetPrecision(): Text
    begin
        exit('<Precision,4:4><Standard Format,0>');
    end;
}
