// Objects of the tests in this folder: what limits the decimal places of a number typed into a test page.
// local object: the DecimalPlaces and AutoFormat properties of these fields and controls are under test
table 63135 "TP Typed Places Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; T02; Decimal) { DecimalPlaces = 0 : 2; }
        field(3; T33; Decimal)
        {
            DecimalPlaces = 3 : 3;

            trigger OnValidate()
            begin
                Seen := T33;
                Runs += 1;
            end;
        }
        field(4; T25; Decimal) { DecimalPlaces = 2 : 5; }
        field(5; T00; Decimal) { DecimalPlaces = 0 : 0; }
        field(6; T05; Decimal) { DecimalPlaces = 0 : 5; }
        field(7; TOne; Decimal) { DecimalPlaces = 3; }
        field(8; TMinOnly; Decimal) { DecimalPlaces = 3 :; }
        field(9; T018; Decimal) { DecimalPlaces = 0 : 18; }
        field(10; TNone; Decimal) { }
        field(11; A1; Decimal) { AutoFormatType = 1; AutoFormatExpression = ''; }
        field(12; A1Cur; Decimal) { AutoFormatType = 1; AutoFormatExpression = Rec."Currency Code"; }
        field(13; A2; Decimal) { AutoFormatType = 2; AutoFormatExpression = ''; }
        field(14; A2Cur; Decimal) { AutoFormatType = 2; AutoFormatExpression = Rec."Currency Code"; }
        field(15; A10; Decimal) { AutoFormatType = 10; AutoFormatExpression = '<Precision,4:4><Standard Format,0>'; }
        field(16; A11; Decimal) { AutoFormatType = 11; AutoFormatExpression = '<Precision,0:3><Standard Format,0>'; }
        field(17; A1Dp; Decimal) { AutoFormatType = 1; AutoFormatExpression = ''; DecimalPlaces = 3 : 3; }
        field(18; A10Dp; Decimal) { AutoFormatType = 10; AutoFormatExpression = '<Precision,1:1><Standard Format,0>'; DecimalPlaces = 3 : 3; }
        field(40; Named; Decimal) { Caption = 'Unit Price'; DecimalPlaces = 0 : 2; }
        field(41; Bounded; Decimal) { DecimalPlaces = 0 : 2; MinValue = 1; MaxValue = 10; }
        field(42; Flow; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("TP Typed Places Line".Amount where("Row Id" = field(Id)));
            DecimalPlaces = 0 : 3;
        }
        field(50; "Currency Code"; Code[10]) { }
        field(51; Seen; Decimal) { DecimalPlaces = 0 : 18; }
        field(52; Runs; Integer) { }
        field(53; "Page Runs"; Integer) { }
        field(60; Whole; Integer) { }
        field(61; Big; BigInteger) { }
        field(62; Dur; Duration) { }
        field(63; Dat; Date) { }
        field(64; Txt; Text[50]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 63136 "TP Typed Places Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Row Id"; Integer) { }
        field(2; "Line No."; Integer) { }
        field(3; Amount; Decimal) { DecimalPlaces = 0 : 3; }
    }

    keys
    {
        key(PK; "Row Id", "Line No.") { Clustered = true; }
    }
}

tableextension 63000 "TP Typed Places Row Ext" extends "TP Typed Places Row"
{
    fields
    {
        field(63000; X04; Decimal) { DataClassification = SystemMetadata; DecimalPlaces = 0 : 4; }
        field(63001; XNone; Decimal) { DataClassification = SystemMetadata; }
    }
}

page 63000 "TP Typed Places Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "TP Typed Places Row";

    layout
    {
        area(Content)
        {
            field(T02; Rec.T02) { ApplicationArea = All; }
            field(T33; Rec.T33)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Rec."Page Runs" += 1;
                end;
            }
            field(T25; Rec.T25) { ApplicationArea = All; }
            field(T00; Rec.T00) { ApplicationArea = All; }
            field(T05; Rec.T05) { ApplicationArea = All; }
            field(TOne; Rec.TOne) { ApplicationArea = All; }
            field(TMinOnly; Rec.TMinOnly) { ApplicationArea = All; }
            field(T018; Rec.T018) { ApplicationArea = All; }
            field(TNone; Rec.TNone) { ApplicationArea = All; }
            field(A1; Rec.A1) { ApplicationArea = All; }
            field(A1Cur; Rec.A1Cur) { ApplicationArea = All; }
            field(A2; Rec.A2) { ApplicationArea = All; }
            field(A2Cur; Rec.A2Cur) { ApplicationArea = All; }
            field(A10; Rec.A10) { ApplicationArea = All; }
            field(A11; Rec.A11) { ApplicationArea = All; }
            field(A1Dp; Rec.A1Dp) { ApplicationArea = All; }
            field(A10Dp; Rec.A10Dp) { ApplicationArea = All; }
            field(PTight; Rec.T05) { ApplicationArea = All; DecimalPlaces = 1 : 1; }
            field(PWide; Rec.T02) { ApplicationArea = All; DecimalPlaces = 0 : 5; }
            field(PDp; Rec.TNone) { ApplicationArea = All; DecimalPlaces = 0 : 3; }
            field(PMinOnly; Rec.TNone) { ApplicationArea = All; DecimalPlaces = 3 :; }
            field(PMinOverMax; Rec.T02) { ApplicationArea = All; DecimalPlaces = 4 :; }
            field(PA1; Rec.TNone) { ApplicationArea = All; AutoFormatType = 1; AutoFormatExpression = ''; }
            field(PA1Cur; Rec.TNone) { ApplicationArea = All; AutoFormatType = 1; AutoFormatExpression = Rec."Currency Code"; }
            field(PA2; Rec.TNone) { ApplicationArea = All; AutoFormatType = 2; AutoFormatExpression = ''; }
            field(PA2Cur; Rec.TNone) { ApplicationArea = All; AutoFormatType = 2; AutoFormatExpression = Rec."Currency Code"; }
            field(PA10; Rec.TNone) { ApplicationArea = All; AutoFormatType = 10; AutoFormatExpression = '<Precision,1:1><Standard Format,0>'; }
            field(PA10Var; Rec.TNone) { ApplicationArea = All; AutoFormatType = 10; AutoFormatExpression = FormatText; }
            field(PA10Plain; Rec.TNone) { ApplicationArea = All; AutoFormatType = 10; AutoFormatExpression = '<Standard Format,0>'; }
            field(PA10Digits; Rec.TNone) { ApplicationArea = All; AutoFormatType = 10; AutoFormatExpression = '<Sign><Integer><Decimals,4>'; }
            field(PA1OverDp; Rec.T33) { ApplicationArea = All; AutoFormatType = 1; AutoFormatExpression = ''; }
            field(PA10OverDp; Rec.T33) { ApplicationArea = All; AutoFormatType = 10; AutoFormatExpression = '<Precision,1:1><Standard Format,0>'; }
            field(PDpOverA1; Rec.A1) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
            field(PDpOverA10; Rec.A10) { ApplicationArea = All; DecimalPlaces = 0 : 1; }
            field(PDpAndA1; Rec.TNone) { ApplicationArea = All; AutoFormatType = 1; AutoFormatExpression = ''; DecimalPlaces = 0 : 4; }
            field(PBlankZero; Rec.TNone) { ApplicationArea = All; BlankZero = true; }
            field(PA10OverA1; Rec.A1) { ApplicationArea = All; AutoFormatType = 10; AutoFormatExpression = '<Precision,1:1><Standard Format,0>'; }
            field(PA10WideOverA1; Rec.A1) { ApplicationArea = All; AutoFormatType = 10; AutoFormatExpression = '<Precision,4:4><Standard Format,0>'; }
            field(PA10WideOverDp; Rec.T02) { ApplicationArea = All; AutoFormatType = 10; AutoFormatExpression = '<Precision,4:4><Standard Format,0>'; }
            field(PA1OverA10; Rec.A10) { ApplicationArea = All; AutoFormatType = 1; AutoFormatExpression = ''; }
            field(PA2OverA1; Rec.A1) { ApplicationArea = All; AutoFormatType = 2; AutoFormatExpression = ''; }
            field(VNone; VarNone) { ApplicationArea = All; }
            field(V03; Var03) { ApplicationArea = All; DecimalPlaces = 0 : 3; }
            field(VA1; VarA1) { ApplicationArea = All; AutoFormatType = 1; AutoFormatExpression = ''; }
            field(VA1Cur; VarA1Cur) { ApplicationArea = All; AutoFormatType = 1; AutoFormatExpression = Rec."Currency Code"; }
            field(VA10; VarA10) { ApplicationArea = All; AutoFormatType = 10; AutoFormatExpression = '<Precision,1:1><Standard Format,0>'; }
            field(VOther; Other.T33) { ApplicationArea = All; }
            field(VOtherDp; Other.T05) { ApplicationArea = All; DecimalPlaces = 0 : 1; }
            field(VLine; OtherLine.Amount) { ApplicationArea = All; }
            field(VSum; Rec.T33 + 0) { ApplicationArea = All; }
            field(VProc; ReadT33()) { ApplicationArea = All; }
            field(Id; Rec.Id) { ApplicationArea = All; }
            field(NamedCtl; Rec.Named) { ApplicationArea = All; }
            field(BoundedCtl; Rec.Bounded) { ApplicationArea = All; }
            field(FlowCtl; Rec.Flow) { ApplicationArea = All; }
            field(WholeCtl; Rec.Whole) { ApplicationArea = All; }
            field(BigCtl; Rec.Big) { ApplicationArea = All; }
            field(DurCtl; Rec.Dur) { ApplicationArea = All; }
            field(DatCtl; Rec.Dat) { ApplicationArea = All; }
            field(TxtCtl; Rec.Txt) { ApplicationArea = All; }
            field(VBound; VarBound) { ApplicationArea = All; MinValue = 1; MaxValue = 10; }
            field(Locked; Rec.T05) { ApplicationArea = All; Editable = false; DecimalPlaces = 0 : 2; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Touch)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Txt := 'touched ' + Format(Rec.T33, 0, 9);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        FormatText := '<Precision,3:3><Standard Format,0>';
    end;

    trigger OnOpenPage()
    begin
        FormatText := '<Precision,3:3><Standard Format,0>';
    end;

    var
        Other: Record "TP Typed Places Row";
        OtherLine: Record "TP Typed Places Line";
        VarNone: Decimal;
        Var03: Decimal;
        VarA1: Decimal;
        VarA1Cur: Decimal;
        VarA10: Decimal;
        VarBound: Decimal;
        FormatText: Text;

    local procedure ReadT33(): Decimal
    begin
        exit(Rec.T33);
    end;
}

pageextension 63000 "TP Typed Places Card Ext" extends "TP Typed Places Card"
{
    layout
    {
        addlast(Content)
        {
            field(X04Ctl; Rec.X04) { ApplicationArea = All; }
            field(XNoneCtl; Rec.XNone) { ApplicationArea = All; }
            field(XTight; Rec.X04) { ApplicationArea = All; DecimalPlaces = 0 : 1; }
            field(XBase; Rec.T02) { ApplicationArea = All; DecimalPlaces = 0 : 3; }
            field(XVar; ExtVar) { ApplicationArea = All; DecimalPlaces = 0 : 3; }
        }
    }

    var
        ExtVar: Decimal;
}

page 63001 "TP Typed Places List"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "TP Typed Places Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(T02; Rec.T02) { ApplicationArea = All; }
                field(T33; Rec.T33) { ApplicationArea = All; }
                field(TNone; Rec.TNone) { ApplicationArea = All; }
            }
        }
    }
}

page 63002 "TP Typed Places Worksheet"
{
    PageType = Worksheet;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "TP Typed Places Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(T02; Rec.T02) { ApplicationArea = All; }
                field(T33; Rec.T33) { ApplicationArea = All; }
                field(TNone; Rec.TNone) { ApplicationArea = All; }
            }
            field(Head; Head) { ApplicationArea = All; DecimalPlaces = 0 : 2; }
        }
    }

    var
        Head: Decimal;
}

page 63003 "TP Typed Places ListPart"
{
    PageType = ListPart;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "TP Typed Places Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(T02; Rec.T02) { ApplicationArea = All; }
                field(T33; Rec.T33) { ApplicationArea = All; }
                field(TNone; Rec.TNone) { ApplicationArea = All; }
            }
        }
    }
}

page 63004 "TP Typed Places CardPart"
{
    PageType = CardPart;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "TP Typed Places Row";

    layout
    {
        area(Content)
        {
            field(T02; Rec.T02) { ApplicationArea = All; }
            field(VPart; VPart) { ApplicationArea = All; DecimalPlaces = 0 : 3; }
        }
    }

    var
        VPart: Decimal;
}

page 63005 "TP Typed Places Host"
{
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "TP Typed Places Row";

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field(T33; Rec.T33) { ApplicationArea = All; }
            part(Lines; "TP Typed Places ListPart") { ApplicationArea = All; SubPageLink = Id = field(Id); }
            part(Facts; "TP Typed Places CardPart") { ApplicationArea = All; SubPageLink = Id = field(Id); }
        }
    }
}

page 63006 "TP Typed Places NoSource"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(VDp; VDp) { ApplicationArea = All; DecimalPlaces = 0 : 2; }
            field(VNone; VNone) { ApplicationArea = All; }
            field(GDp; Global.T33) { ApplicationArea = All; }
            field(GLine; GlobalLine.Amount) { ApplicationArea = All; }
            field(GCtl; Global.T02) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
            field(GA10; Global.A10) { ApplicationArea = All; }
        }
    }

    var
        Global: Record "TP Typed Places Row";
        GlobalLine: Record "TP Typed Places Line";
        VDp: Decimal;
        VNone: Decimal;
}

page 63007 "TP Typed Places Dialog"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(VDp; VDp) { ApplicationArea = All; DecimalPlaces = 0 : 2; }
            field(VNone; VNone) { ApplicationArea = All; }
            field(GDp; Global.T33) { ApplicationArea = All; }
            field(GLine; GlobalLine.Amount) { ApplicationArea = All; }
            field(GCtl; Global.T02) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
            field(GA10; Global.A10) { ApplicationArea = All; }
        }
    }

    var
        Global: Record "TP Typed Places Row";
        GlobalLine: Record "TP Typed Places Line";
        VDp: Decimal;
        VNone: Decimal;
}

page 63008 "TP Typed Places Temp"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "TP Typed Places Row";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            field(T02; Rec.T02) { ApplicationArea = All; }
            field(TNone; Rec.TNone) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Id := 1;
        Rec.Insert();
    end;
}

report 63000 "TP Typed Places Report"
{
    ProcessingOnly = true;
    ApplicationArea = All;
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "TP Typed Places Row")
        {
            RequestFilterFields = T02;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ReqDp; ReqDp) { ApplicationArea = All; DecimalPlaces = 0 : 2; }
                field(ReqNone; ReqNone) { ApplicationArea = All; }
                field(ReqA10; ReqA10) { ApplicationArea = All; AutoFormatType = 10; AutoFormatExpression = '<Precision,1:1><Standard Format,0>'; }
            }
        }
    }

    var
        ReqDp: Decimal;
        ReqNone: Decimal;
        ReqA10: Decimal;
}
