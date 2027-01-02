// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/
//   dev-itpro/developer/methods-auto/testfield/testfield-assertequals-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: none, the definitions below are what TestPageOptionBlankMember.al measures; BC versions: 27.5+
// local object: an enum whose first value has an empty caption
enum 87887 "TP Option None First"
{
    Extensible = true;

    value(0; Zero) { Caption = ''; }
    value(1; One) { }
    value(2; Two) { Caption = ''; }
}

// local object: options whose first or middle member has no name, with and without a caption for it
table 87887 "TP Option Blank Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; First; Option) { OptionMembers = ,A,B; }
        field(3; FirstCap; Option) { OptionMembers = ,A,B; OptionCaption = 'None,A,B'; }
        field(4; FirstSpace; Option) { OptionMembers = ,A,B; OptionCaption = ' ,A,B'; }
        field(5; MidCap; Option) { OptionMembers = A,,B; OptionCaption = 'A,Mid,B'; }
        field(6; ZeroCap; Option) { OptionMembers = Zero,A,B; OptionCaption = ',A,B'; }
        field(7; FieldZero; Option) { OptionMembers = Zero,A,B; BlankZero = true; }
        field(8; EnumBlank; Enum "TP Option None First") { }
        field(9; EnumGap; Enum "TP Option Gap") { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// local object: each control shows one of these options or enums
page 87887 "TP Option Blank Card"
{
    PageType = Card;
    SourceTable = "TP Option Blank Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(First; Rec.First) { }
                field(FirstCap; Rec.FirstCap) { }
                field(FirstSpace; Rec.FirstSpace) { }
                field(MidCap; Rec.MidCap) { }
                field(ZeroCap; Rec.ZeroCap) { }
                field(FirstCtl; Rec.First) { OptionCaption = 'None,X,Y'; }
                field(FirstCtlSpace; Rec.First) { OptionCaption = ' ,X,Y'; }
                field(MidCtl; Rec.MidCap) { OptionCaption = 'X,Ctl,Y'; }
                field(FirstZero; Rec.First) { BlankZero = true; }
                field(FieldZero; Rec.FieldZero) { }
                field(FirstVar; OptGlobal) { }
                field(EnumCall; EnumOf()) { }
                field(EnumBlankCall; EnumBlankOf()) { }
                field(EnumBlank; Rec.EnumBlank) { }
                field(OtherOpt; Other.First) { }
                field(OtherCap; Other.ZeroCap) { }
                field(OtherEnum; Other.EnumGap) { }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        OptGlobal := Rec.First;
        Other := Rec;
    end;

    local procedure EnumOf(): Enum "TP Option Gap"
    begin
        exit(Rec.EnumGap);
    end;

    local procedure EnumBlankOf(): Enum "TP Option None First"
    begin
        exit(Rec.EnumBlank);
    end;

    var
        Other: Record "TP Option Blank Row";
        OptGlobal: Option ,A,B;
}

// local object: the same field on another kind of page
page 87895 "TP Option Blank Doc"
{
    PageType = Document;
    SourceTable = "TP Option Blank Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(First; Rec.First) { }
            }
            part(Lines; "TP Option Blank Lines") { }
            part(Box; "TP Option Blank Box") { }
        }
    }
}

// local object: the same field on another kind of page
page 87896 "TP Option Blank Plus"
{
    PageType = ListPlus;
    SourceTable = "TP Option Blank Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(First; Rec.First) { }
            }
        }
    }
}

// local object: the same field on another kind of page
page 87897 "TP Option Blank Sheet"
{
    PageType = Worksheet;
    SourceTable = "TP Option Blank Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(First; Rec.First) { }
            }
        }
    }
}

// local object: the same field on another kind of page
page 87898 "TP Option Blank Lst"
{
    PageType = List;
    SourceTable = "TP Option Blank Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(First; Rec.First) { }
            }
        }
    }
}

// local object: the same field on another kind of page
page 87899 "TP Option Blank Lines"
{
    PageType = ListPart;
    SourceTable = "TP Option Blank Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(First; Rec.First) { }
            }
        }
    }
}

// local object: the same field on another kind of page
page 87900 "TP Option Blank Box"
{
    PageType = CardPart;
    SourceTable = "TP Option Blank Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(First; Rec.First) { }
            }
        }
    }
}

// local object: the same option as a variable of a card without a source table
page 87901 "TP Option Blank Bare"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(First; OptGlobal) { }
        }
    }

    trigger OnOpenPage()
    var
        Row: Record "TP Option Blank Row";
    begin
        Row.FindFirst();
        OptGlobal := Row.First;
    end;

    var
        OptGlobal: Option ,A,B;
}

// local object: the field of a record variable on a request page
report 87887 "TP Option Blank Report"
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
                field(FirstReq; Other.First) { }
                field(CapReq; Other.ZeroCap) { }
            }
        }
    }

    procedure SetNumber(Number: Integer)
    begin
        Other.First := Number;
        Other.ZeroCap := Number;
    end;

    var
        Other: Record "TP Option Blank Row";
}
