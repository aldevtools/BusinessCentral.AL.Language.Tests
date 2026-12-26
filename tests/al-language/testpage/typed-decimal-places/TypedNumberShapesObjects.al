table 94342 "TPTS Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; T02; Decimal) { DecimalPlaces = 0 : 2; }
        field(3; T22; Decimal) { DecimalPlaces = 2 : 2; }
        field(4; T33; Decimal) { DecimalPlaces = 3 : 3; }
        field(5; T05; Decimal) { DecimalPlaces = 0 : 5; }
        field(6; TNone; Decimal) { }
        field(7; A10; Decimal) { AutoFormatType = 10; AutoFormatExpression = '<Precision,4:4><Standard Format,0>'; }
        field(8; A2; Decimal) { AutoFormatType = 2; AutoFormatExpression = ''; }
        field(9; T018; Decimal) { DecimalPlaces = 0 : 18; }
        field(10; T017; Decimal) { DecimalPlaces = 0 : 17; }
        field(11; Whole; Integer) { }
        field(12; Big; BigInteger) { }
        field(13; Bound04; Decimal) { DecimalPlaces = 0 : 4; MinValue = 1; MaxValue = 10; }
        field(14; T06; Decimal) { DecimalPlaces = 0 : 6; }
        field(15; A4Dp; Decimal) { AutoFormatType = 4; AutoFormatExpression = ''; DecimalPlaces = 3 : 3; }
        field(16; A5Dp; Decimal) { AutoFormatType = 5; AutoFormatExpression = ''; DecimalPlaces = 3 : 3; }
        field(17; A4; Decimal) { AutoFormatType = 4; AutoFormatExpression = ''; }
        field(18; A5; Decimal) { AutoFormatType = 5; AutoFormatExpression = ''; }
        field(19; Cur; Code[10]) { }
        field(20; A10Cur; Decimal) { AutoFormatType = 10; AutoFormatExpression = Rec.Cur; DecimalPlaces = 0 : 3; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 94341 "TPTS None_Navigate"
{
    PageType = NavigatePage;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field(G33; Global.T33) { ApplicationArea = All;  }
            field(G04; Global.T02) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
            field(GA10; Global.A10) { ApplicationArea = All;  }
            field(G22; Global.T22) { ApplicationArea = All;  }
            field(G05; Global.T05) { ApplicationArea = All;  }
            field(GNone; Global.TNone) { ApplicationArea = All;  }
            field(GA2; Global.A2) { ApplicationArea = All;  }
            field(G35; Global.T33) { ApplicationArea = All; DecimalPlaces = 0 : 5; }
            field(V04; VDec) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
        }
    }
    var
        Global: Record "TPTS Row";
        VDec: Decimal;
        VInt: Integer;
}

page 94342 "TPTS None_Worksheet"
{
    PageType = Worksheet;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field(G33; Global.T33) { ApplicationArea = All;  }
            field(G04; Global.T02) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
            field(GA10; Global.A10) { ApplicationArea = All;  }
            field(G22; Global.T22) { ApplicationArea = All;  }
            field(G05; Global.T05) { ApplicationArea = All;  }
            field(GNone; Global.TNone) { ApplicationArea = All;  }
            field(GA2; Global.A2) { ApplicationArea = All;  }
            field(G35; Global.T33) { ApplicationArea = All; DecimalPlaces = 0 : 5; }
            field(V04; VDec) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
        }
    }
    var
        Global: Record "TPTS Row";
        VDec: Decimal;
        VInt: Integer;
}

page 94343 "TPTS None_Document"
{
    PageType = Document;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field(G33; Global.T33) { ApplicationArea = All;  }
            field(G04; Global.T02) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
            field(GA10; Global.A10) { ApplicationArea = All;  }
            field(G22; Global.T22) { ApplicationArea = All;  }
            field(G05; Global.T05) { ApplicationArea = All;  }
            field(GNone; Global.TNone) { ApplicationArea = All;  }
            field(GA2; Global.A2) { ApplicationArea = All;  }
            field(G35; Global.T33) { ApplicationArea = All; DecimalPlaces = 0 : 5; }
            field(V04; VDec) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
        }
    }
    var
        Global: Record "TPTS Row";
        VDec: Decimal;
        VInt: Integer;
}

page 94344 "TPTS None_ListPlus"
{
    PageType = ListPlus;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field(G33; Global.T33) { ApplicationArea = All;  }
            field(G04; Global.T02) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
            field(GA10; Global.A10) { ApplicationArea = All;  }
            field(G22; Global.T22) { ApplicationArea = All;  }
            field(G05; Global.T05) { ApplicationArea = All;  }
            field(GNone; Global.TNone) { ApplicationArea = All;  }
            field(GA2; Global.A2) { ApplicationArea = All;  }
            field(G35; Global.T33) { ApplicationArea = All; DecimalPlaces = 0 : 5; }
            field(V04; VDec) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
        }
    }
    var
        Global: Record "TPTS Row";
        VDec: Decimal;
        VInt: Integer;
}

page 94345 "TPTS None_NoType"
{
    
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field(G33; Global.T33) { ApplicationArea = All;  }
            field(G04; Global.T02) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
            field(GA10; Global.A10) { ApplicationArea = All;  }
            field(G22; Global.T22) { ApplicationArea = All;  }
            field(G05; Global.T05) { ApplicationArea = All;  }
            field(GNone; Global.TNone) { ApplicationArea = All;  }
            field(GA2; Global.A2) { ApplicationArea = All;  }
            field(G35; Global.T33) { ApplicationArea = All; DecimalPlaces = 0 : 5; }
            field(V04; VDec) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
        }
    }
    var
        Global: Record "TPTS Row";
        VDec: Decimal;
        VInt: Integer;
}

page 94346 "TPTS None_Card"
{
    PageType = Card;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field(G33; Global.T33) { ApplicationArea = All;  }
            field(G04; Global.T02) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
            field(GA10; Global.A10) { ApplicationArea = All;  }
            field(G22; Global.T22) { ApplicationArea = All;  }
            field(G05; Global.T05) { ApplicationArea = All;  }
            field(GNone; Global.TNone) { ApplicationArea = All;  }
            field(GA2; Global.A2) { ApplicationArea = All;  }
            field(G35; Global.T33) { ApplicationArea = All; DecimalPlaces = 0 : 5; }
            field(V04; VDec) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
        }
    }
    var
        Global: Record "TPTS Row";
        VDec: Decimal;
        VInt: Integer;
}

page 94347 "TPTS None_StdDialog"
{
    PageType = StandardDialog;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field(G33; Global.T33) { ApplicationArea = All;  }
            field(G04; Global.T02) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
            field(GA10; Global.A10) { ApplicationArea = All;  }
            field(G22; Global.T22) { ApplicationArea = All;  }
            field(G05; Global.T05) { ApplicationArea = All;  }
            field(GNone; Global.TNone) { ApplicationArea = All;  }
            field(GA2; Global.A2) { ApplicationArea = All;  }
            field(G35; Global.T33) { ApplicationArea = All; DecimalPlaces = 0 : 5; }
            field(V04; VDec) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
        }
    }
    var
        Global: Record "TPTS Row";
        VDec: Decimal;
        VInt: Integer;
}

page 94348 "TPTS None_Confirm"
{
    PageType = ConfirmationDialog;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field(G33; Global.T33) { ApplicationArea = All;  }
            field(G04; Global.T02) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
            field(GA10; Global.A10) { ApplicationArea = All;  }
            field(G22; Global.T22) { ApplicationArea = All;  }
            field(G05; Global.T05) { ApplicationArea = All;  }
            field(GNone; Global.TNone) { ApplicationArea = All;  }
            field(GA2; Global.A2) { ApplicationArea = All;  }
            field(G35; Global.T33) { ApplicationArea = All; DecimalPlaces = 0 : 5; }
            field(V04; VDec) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
        }
    }
    var
        Global: Record "TPTS Row";
        VDec: Decimal;
        VInt: Integer;
}

page 94349 "TPTS None_List"
{
    PageType = List;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field(G33; Global.T33) { ApplicationArea = All;  }
            field(G04; Global.T02) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
            field(GA10; Global.A10) { ApplicationArea = All;  }
            field(G22; Global.T22) { ApplicationArea = All;  }
            field(G05; Global.T05) { ApplicationArea = All;  }
            field(GNone; Global.TNone) { ApplicationArea = All;  }
            field(GA2; Global.A2) { ApplicationArea = All;  }
            field(G35; Global.T33) { ApplicationArea = All; DecimalPlaces = 0 : 5; }
            field(V04; VDec) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
        }
    }
    var
        Global: Record "TPTS Row";
        VDec: Decimal;
        VInt: Integer;
}

page 94350 "TPTS None_CardPart"
{
    PageType = CardPart;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field(G33; Global.T33) { ApplicationArea = All;  }
            field(G04; Global.T02) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
            field(GA10; Global.A10) { ApplicationArea = All;  }
            field(G22; Global.T22) { ApplicationArea = All;  }
            field(G05; Global.T05) { ApplicationArea = All;  }
            field(GNone; Global.TNone) { ApplicationArea = All;  }
            field(GA2; Global.A2) { ApplicationArea = All;  }
            field(G35; Global.T33) { ApplicationArea = All; DecimalPlaces = 0 : 5; }
            field(V04; VDec) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
        }
    }
    var
        Global: Record "TPTS Row";
        VDec: Decimal;
        VInt: Integer;
}

page 94351 "TPTS Src_Card"
{
    PageType = Card;
    SourceTable = "TPTS Row";
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field(G33; Global.T33) { ApplicationArea = All;  }
            field(G04; Global.T02) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
            field(GA10; Global.A10) { ApplicationArea = All;  }
            field(G22; Global.T22) { ApplicationArea = All;  }
            field(G05; Global.T05) { ApplicationArea = All;  }
            field(GNone; Global.TNone) { ApplicationArea = All;  }
            field(GA2; Global.A2) { ApplicationArea = All;  }
            field(G35; Global.T33) { ApplicationArea = All; DecimalPlaces = 0 : 5; }
            field(V04; VDec) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
        }
    }
    var
        Global: Record "TPTS Row";
        VDec: Decimal;
        VInt: Integer;
}

page 94352 "TPTS Src_Worksheet"
{
    PageType = Worksheet;
    SourceTable = "TPTS Row";
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field(G33; Global.T33) { ApplicationArea = All;  }
            field(G04; Global.T02) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
            field(GA10; Global.A10) { ApplicationArea = All;  }
            field(G22; Global.T22) { ApplicationArea = All;  }
            field(G05; Global.T05) { ApplicationArea = All;  }
            field(GNone; Global.TNone) { ApplicationArea = All;  }
            field(GA2; Global.A2) { ApplicationArea = All;  }
            field(G35; Global.T33) { ApplicationArea = All; DecimalPlaces = 0 : 5; }
            field(V04; VDec) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
            repeater(R) { field(Id; Rec.Id) { ApplicationArea = All; } }
        }
    }
    var
        Global: Record "TPTS Row";
        VDec: Decimal;
        VInt: Integer;
}

page 94353 "TPTS Src_Navigate"
{
    PageType = NavigatePage;
    SourceTable = "TPTS Row";
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field(G33; Global.T33) { ApplicationArea = All;  }
            field(G04; Global.T02) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
            field(GA10; Global.A10) { ApplicationArea = All;  }
            field(G22; Global.T22) { ApplicationArea = All;  }
            field(G05; Global.T05) { ApplicationArea = All;  }
            field(GNone; Global.TNone) { ApplicationArea = All;  }
            field(GA2; Global.A2) { ApplicationArea = All;  }
            field(G35; Global.T33) { ApplicationArea = All; DecimalPlaces = 0 : 5; }
            field(V04; VDec) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
        }
    }
    var
        Global: Record "TPTS Row";
        VDec: Decimal;
        VInt: Integer;
}

page 94354 "TPTS Src_StdDialog"
{
    PageType = StandardDialog;
    SourceTable = "TPTS Row";
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field(G33; Global.T33) { ApplicationArea = All;  }
            field(G04; Global.T02) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
            field(GA10; Global.A10) { ApplicationArea = All;  }
            field(G22; Global.T22) { ApplicationArea = All;  }
            field(G05; Global.T05) { ApplicationArea = All;  }
            field(GNone; Global.TNone) { ApplicationArea = All;  }
            field(GA2; Global.A2) { ApplicationArea = All;  }
            field(G35; Global.T33) { ApplicationArea = All; DecimalPlaces = 0 : 5; }
            field(V04; VDec) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
        }
    }
    var
        Global: Record "TPTS Row";
        VDec: Decimal;
        VInt: Integer;
}

page 94355 "TPTS Src_List"
{
    PageType = List;
    SourceTable = "TPTS Row";
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field(G33; Global.T33) { ApplicationArea = All;  }
            field(G04; Global.T02) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
            field(GA10; Global.A10) { ApplicationArea = All;  }
            field(G22; Global.T22) { ApplicationArea = All;  }
            field(G05; Global.T05) { ApplicationArea = All;  }
            field(GNone; Global.TNone) { ApplicationArea = All;  }
            field(GA2; Global.A2) { ApplicationArea = All;  }
            field(G35; Global.T33) { ApplicationArea = All; DecimalPlaces = 0 : 5; }
            field(V04; VDec) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
            repeater(R) { field(Id; Rec.Id) { ApplicationArea = All; } }
        }
    }
    var
        Global: Record "TPTS Row";
        VDec: Decimal;
        VInt: Integer;
}

page 94356 "TPTS Src_Document"
{
    PageType = Document;
    SourceTable = "TPTS Row";
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field(G33; Global.T33) { ApplicationArea = All;  }
            field(G04; Global.T02) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
            field(GA10; Global.A10) { ApplicationArea = All;  }
            field(G22; Global.T22) { ApplicationArea = All;  }
            field(G05; Global.T05) { ApplicationArea = All;  }
            field(GNone; Global.TNone) { ApplicationArea = All;  }
            field(GA2; Global.A2) { ApplicationArea = All;  }
            field(G35; Global.T33) { ApplicationArea = All; DecimalPlaces = 0 : 5; }
            field(V04; VDec) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
        }
    }
    var
        Global: Record "TPTS Row";
        VDec: Decimal;
        VInt: Integer;
}

page 94357 "TPTS Src_NoType"
{
    SourceTable = "TPTS Row";
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field(G33; Global.T33) { ApplicationArea = All;  }
            field(G04; Global.T02) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
            field(GA10; Global.A10) { ApplicationArea = All;  }
            field(G22; Global.T22) { ApplicationArea = All;  }
            field(G05; Global.T05) { ApplicationArea = All;  }
            field(GNone; Global.TNone) { ApplicationArea = All;  }
            field(GA2; Global.A2) { ApplicationArea = All;  }
            field(G35; Global.T33) { ApplicationArea = All; DecimalPlaces = 0 : 5; }
            field(V04; VDec) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
        }
    }
    var
        Global: Record "TPTS Row";
        VDec: Decimal;
        VInt: Integer;
}

page 94358 "TPTS Src_CardPart"
{
    PageType = CardPart;
    SourceTable = "TPTS Row";
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field(G33; Global.T33) { ApplicationArea = All;  }
            field(G04; Global.T02) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
            field(GA10; Global.A10) { ApplicationArea = All;  }
            field(G22; Global.T22) { ApplicationArea = All;  }
            field(G05; Global.T05) { ApplicationArea = All;  }
            field(GNone; Global.TNone) { ApplicationArea = All;  }
            field(GA2; Global.A2) { ApplicationArea = All;  }
            field(G35; Global.T33) { ApplicationArea = All; DecimalPlaces = 0 : 5; }
            field(V04; VDec) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
        }
    }
    var
        Global: Record "TPTS Row";
        VDec: Decimal;
        VInt: Integer;
}

page 94359 "TPTS Host None"
{
    PageType = Card;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            part(Part; "TPTS None_CardPart") { ApplicationArea = All; }
        }
    }
}

page 94360 "TPTS Host Src"
{
    PageType = Card;
    UsageCategory = None;
    SourceTable = "TPTS Row";
    layout
    {
        area(Content)
        {
            part(Part; "TPTS Src_CardPart") { ApplicationArea = All; }
        }
    }
}

report 94376 "TPTS Report None"
{
    ProcessingOnly = true;
    UsageCategory = None;
    requestpage
    {
        layout
        {
            area(Content)
            {
            field(G33; Global.T33) { ApplicationArea = All;  }
            field(G04; Global.T02) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
            field(GA10; Global.A10) { ApplicationArea = All;  }
            field(G22; Global.T22) { ApplicationArea = All;  }
            field(G05; Global.T05) { ApplicationArea = All;  }
            field(GNone; Global.TNone) { ApplicationArea = All;  }
            field(GA2; Global.A2) { ApplicationArea = All;  }
            field(G35; Global.T33) { ApplicationArea = All; DecimalPlaces = 0 : 5; }
            field(V04; VDec) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
            }
        }
    }
    var
        Global: Record "TPTS Row";
        VDec: Decimal;
        VInt: Integer;
}

report 94377 "TPTS Report Src"
{
    ProcessingOnly = true;
    UsageCategory = None;
    requestpage
    {
        SourceTable = "TPTS Row";
        layout
        {
            area(Content)
            {
            field(G33; Global.T33) { ApplicationArea = All;  }
            field(G04; Global.T02) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
            field(GA10; Global.A10) { ApplicationArea = All;  }
            field(G22; Global.T22) { ApplicationArea = All;  }
            field(G05; Global.T05) { ApplicationArea = All;  }
            field(GNone; Global.TNone) { ApplicationArea = All;  }
            field(GA2; Global.A2) { ApplicationArea = All;  }
            field(G35; Global.T33) { ApplicationArea = All; DecimalPlaces = 0 : 5; }
            field(V04; VDec) { ApplicationArea = All; DecimalPlaces = 0 : 4; }
            }
        }
    }
    var
        Global: Record "TPTS Row";
        VDec: Decimal;
        VInt: Integer;
}

page 94363 "TPTS Card"
{
    PageType = Card;
    SourceTable = "TPTS Row";
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field(T02; Rec.T02) { ApplicationArea = All;  }
            field(T018; Rec.T018) { ApplicationArea = All;  }
            field(T017; Rec.T017) { ApplicationArea = All;  }
            field(Whole; Rec.Whole) { ApplicationArea = All;  }
            field(Big; Rec.Big) { ApplicationArea = All;  }
            field(Bound04; Rec.Bound04) { ApplicationArea = All;  }
            field(VDec; VDec) { ApplicationArea = All;  }
            field(VInt; VInt) { ApplicationArea = All;  }
            field(V018; V018) { ApplicationArea = All; DecimalPlaces = 0 : 18; }
            field(VBound; VBound) { ApplicationArea = All; MinValue = 1; MaxValue = 10; DecimalPlaces = 0 : 4; }
            field(IBound; VWhole) { ApplicationArea = All; MinValue = 1; MaxValue = 10; }
            field(Row22; Rec.T22) { ApplicationArea = All;  }
            field(A4Dp; Rec.A4Dp) { ApplicationArea = All;  }
            field(A5Dp; Rec.A5Dp) { ApplicationArea = All;  }
            field(A4; Rec.A4) { ApplicationArea = All;  }
            field(A5; Rec.A5) { ApplicationArea = All;  }
            field(P4Over; Rec.T06) { ApplicationArea = All; AutoFormatType = 4; AutoFormatExpression = ''; }
            field(P5Over; Rec.T06) { ApplicationArea = All; AutoFormatType = 5; AutoFormatExpression = ''; }
            field(P4And; Rec.T06) { ApplicationArea = All; AutoFormatType = 4; AutoFormatExpression = ''; DecimalPlaces = 0 : 3; }
            field(P5And; Rec.T06) { ApplicationArea = All; AutoFormatType = 5; AutoFormatExpression = ''; DecimalPlaces = 0 : 3; }
            field(PDp4; Rec.A4) { ApplicationArea = All; DecimalPlaces = 0 : 3; }
            field(PDp5; Rec.A5) { ApplicationArea = All; DecimalPlaces = 0 : 3; }
            field(A10Cur; Rec.A10Cur) { ApplicationArea = All;  }
        }
    }
    var
        VDec: Decimal;
        V018: Decimal;
        VBound: Decimal;
        VWhole: Integer;
        VInt: Integer;
}
