// Scope: in-scope
// Fixtures used: none (objects of HTShownTextTests.Codeunit.al)
// local object: pages whose fields differ in one property, value source or page type each, used by one test codeunit ("HT Shown Text Tests").
// The page types of "HT Shown Group *", "HT Shown Rep *" and "HT Shown Host *" carry the same six controls.
// BC versions: 27 - 29

table 85700 "HT Shown Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer)
        {
        }
        field(2; Txt; Text[250])
        {
        }
        field(3; Cod; Code[100])
        {
        }
        field(4; Url; Text[250])
        {
            ExtendedDatatype = URL;
        }
    }

    keys
    {
        key(PK; Id)
        {
            Clustered = true;
        }
    }
}

codeunit 85701 "HT Shown Text"
{
    SingleInstance = true;

    var
        Current: Text;
        Written: Text;

    procedure SetText(NewText: Text)
    begin
        Current := NewText;
    end;

    procedure GetText(): Text
    begin
        exit(Current);
    end;

    procedure SetWritten(NewText: Text)
    begin
        Written := NewText;
    end;

    procedure GetWritten(): Text
    begin
        exit(Written);
    end;

    procedure Fill(var BodyTxt: Text; var Sized: Text[100]; var Cod: Code[100]; var Arr: array[2] of Text)
    begin
        BodyTxt := Current;
        Sized := CopyStr(Current, 1, 100);
        Cod := CopyStr(Current, 1, 100);
        Arr[1] := Current;
    end;
}

table 85701 "HT Size Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer)
        {
        }
        field(2; Amount; Integer)
        {
        }
        field(3; Txt; Text[30])
        {
        }
    }

    keys
    {
        key(PK; Id)
        {
            Clustered = true;
        }
    }
}

page 85700 "HT Shown Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(G)
            {
                field(PBare; BodyTxt)
                {
                    ApplicationArea = All;
                }
                field(PAbTxt; BodyTxt)
                {
                    ApplicationArea = All;
                    AboutTitle = 'a';
                    AboutText = 'b';
                }
                field(PAssistY; BodyTxt)
                {
                    ApplicationArea = All;
                    AssistEdit = true;
                }
                field(PAssistN; BodyTxt)
                {
                    ApplicationArea = All;
                    AssistEdit = false;
                }
                field(PCapt; BodyTxt)
                {
                    ApplicationArea = All;
                    Caption = 'x';
                }
                field(PCapCls; BodyTxt)
                {
                    ApplicationArea = All;
                    CaptionClass = 'x';
                }
                field(PColSp; BodyTxt)
                {
                    ApplicationArea = All;
                    ColumnSpan = 2;
                }
                field(PRowSp; BodyTxt)
                {
                    ApplicationArea = All;
                    RowSpan = 2;
                }
                field(PDescr; BodyTxt)
                {
                    ApplicationArea = All;
                    Description = 'x';
                }
                field(PDrillY; BodyTxt)
                {
                    ApplicationArea = All;
                    DrillDown = true;
                }
                field(PDrillN; BodyTxt)
                {
                    ApplicationArea = All;
                    DrillDown = false;
                }
                field(PEditN; BodyTxt)
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field(PEditY; BodyTxt)
                {
                    ApplicationArea = All;
                    Editable = true;
                }
                field(PEditXN; BodyTxt)
                {
                    ApplicationArea = All;
                    Editable = Flag;
                }
                field(PEditXY; BodyTxt)
                {
                    ApplicationArea = All;
                    Editable = not Flag;
                }
                field(PEnabN; BodyTxt)
                {
                    ApplicationArea = All;
                    Enabled = false;
                }
                field(PEnabY; BodyTxt)
                {
                    ApplicationArea = All;
                    Enabled = true;
                }
                field(PEnabXN; BodyTxt)
                {
                    ApplicationArea = All;
                    Enabled = Flag;
                }
                field(PHideN; BodyTxt)
                {
                    ApplicationArea = All;
                    HideValue = false;
                }
                field(PHideXN; BodyTxt)
                {
                    ApplicationArea = All;
                    HideValue = Flag;
                }
                field(PImpP; BodyTxt)
                {
                    ApplicationArea = All;
                    Importance = Promoted;
                }
                field(PImpA; BodyTxt)
                {
                    ApplicationArea = All;
                    Importance = Additional;
                }
                field(PImpS; BodyTxt)
                {
                    ApplicationArea = All;
                    Importance = Standard;
                }
                field(PInstr; BodyTxt)
                {
                    ApplicationArea = All;
                    InstructionalText = 'x';
                }
                field(PLookY; BodyTxt)
                {
                    ApplicationArea = All;
                    Lookup = true;
                }
                field(PLookN; BodyTxt)
                {
                    ApplicationArea = All;
                    Lookup = false;
                }
                field(PMultiN; BodyTxt)
                {
                    ApplicationArea = All;
                    MultiLine = false;
                }
                field(PNotBl; BodyTxt)
                {
                    ApplicationArea = All;
                    NotBlank = true;
                }
                field(PQuickN; BodyTxt)
                {
                    ApplicationArea = All;
                    QuickEntry = false;
                }
                field(PNoCap; BodyTxt)
                {
                    ApplicationArea = All;
                    ShowCaption = false;
                }
                field(PMand; BodyTxt)
                {
                    ApplicationArea = All;
                    ShowMandatory = true;
                }
                field(PTip; BodyTxt)
                {
                    ApplicationArea = All;
                    ToolTip = 'x';
                }
                field(PVisY; BodyTxt)
                {
                    ApplicationArea = All;
                    Visible = true;
                }
                field(PVisXY; BodyTxt)
                {
                    ApplicationArea = All;
                    Visible = not Flag;
                }
                field(PVisXN; BodyTxt)
                {
                    ApplicationArea = All;
                    Visible = Flag;
                }
                field(PXNone; BodyTxt)
                {
                    ApplicationArea = All;
                    ExtendedDatatype = None;
                }
                field(PXUrl; BodyTxt)
                {
                    ApplicationArea = All;
                    ExtendedDatatype = Url;
                }
                field(PXMail; BodyTxt)
                {
                    ApplicationArea = All;
                    ExtendedDatatype = EMail;
                }
                field(PStyS; BodyTxt)
                {
                    ApplicationArea = All;
                    Style = Strong;
                }
                field(PStyA; BodyTxt)
                {
                    ApplicationArea = All;
                    Style = Attention;
                    StyleExpr = true;
                }
                field(PStyXF; BodyTxt)
                {
                    ApplicationArea = All;
                    Style = Attention;
                    StyleExpr = Flag;
                }
                field(PStyV; BodyTxt)
                {
                    ApplicationArea = All;
                    StyleExpr = StyleTxt;
                }
                field(PWid; BodyTxt)
                {
                    ApplicationArea = All;
                    Width = 10;
                }
                field(PWid1; BodyTxt)
                {
                    ApplicationArea = All;
                    Width = 1;
                }
                field(PXPhone; BodyTxt)
                {
                    ApplicationArea = All;
                    ExtendedDatatype = PhoneNo;
                }
                field(POnVal; BodyTxt)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Hits += 1;
                    end;
                }
                field(MBare; BodyTxt)
                {
                    ApplicationArea = All;
                    MultiLine = true;
                }
                field(MEditN; BodyTxt)
                {
                    ApplicationArea = All;
                    MultiLine = true;
                    Editable = false;
                }
                field(MEnabN; BodyTxt)
                {
                    ApplicationArea = All;
                    MultiLine = true;
                    Enabled = false;
                }
                field(MImpA; BodyTxt)
                {
                    ApplicationArea = All;
                    MultiLine = true;
                    Importance = Additional;
                }
                field(MNoCap; BodyTxt)
                {
                    ApplicationArea = All;
                    MultiLine = true;
                    ShowCaption = false;
                }
                field(MXNone; BodyTxt)
                {
                    ApplicationArea = All;
                    MultiLine = true;
                    ExtendedDatatype = None;
                }
                field(MXUrl; BodyTxt)
                {
                    ApplicationArea = All;
                    MultiLine = true;
                    ExtendedDatatype = Url;
                }
                field(MXMail; BodyTxt)
                {
                    ApplicationArea = All;
                    MultiLine = true;
                    ExtendedDatatype = EMail;
                }
                field(MXRich; BodyTxt)
                {
                    ApplicationArea = All;
                    MultiLine = true;
                    ExtendedDatatype = RichContent;
                }
                field(MStyS; BodyTxt)
                {
                    ApplicationArea = All;
                    MultiLine = true;
                    Style = Strong;
                }
                field(MStyV; BodyTxt)
                {
                    ApplicationArea = All;
                    MultiLine = true;
                    StyleExpr = StyleTxt;
                }
                field(MWid; BodyTxt)
                {
                    ApplicationArea = All;
                    MultiLine = true;
                    Width = 10;
                }
                field(PHideY; BodyTxt)
                {
                    ApplicationArea = All;
                    HideValue = true;
                }
                field(MHideY; BodyTxt)
                {
                    ApplicationArea = All;
                    MultiLine = true;
                    HideValue = true;
                }
                field(PXMask; BodyTxt)
                {
                    ApplicationArea = All;
                    ExtendedDatatype = Masked;
                }
                field(MXMask; BodyTxt)
                {
                    ApplicationArea = All;
                    MultiLine = true;
                    ExtendedDatatype = Masked;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Held.Fill(BodyTxt, Sized, Cod, Arr);
        StyleTxt := 'Strong';
    end;

    var
        Held: Codeunit "HT Shown Text";
        BodyTxt: Text;
        StyleTxt: Text;
        Sized: Text[100];
        Cod: Code[100];
        Arr: array[2] of Text;
        Flag: Boolean;
        Hits: Integer;

    local procedure Func(): Text
    begin
        exit(BodyTxt);
    end;
}

page 85704 "HT Shown Src"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "HT Shown Row";

    layout
    {
        area(Content)
        {
            group(G)
            {
                field(SVar; BodyTxt)
                {
                    ApplicationArea = All;
                }
                field(SSized; Sized)
                {
                    ApplicationArea = All;
                }
                field(SCode; Cod)
                {
                    ApplicationArea = All;
                }
                field(SField; Rec.Txt)
                {
                    ApplicationArea = All;
                }
                field(SFldCode; Rec.Cod)
                {
                    ApplicationArea = All;
                }
                field(SFunc; Func())
                {
                    ApplicationArea = All;
                }
                field(SArr; Arr[1])
                {
                    ApplicationArea = All;
                }
                field(SExpr; BodyTxt + '')
                {
                    ApplicationArea = All;
                }
                field(SCopy; CopyStr(BodyTxt, 1, 50))
                {
                    ApplicationArea = All;
                }
                field(SSizedM; Sized)
                {
                    ApplicationArea = All;
                    MultiLine = true;
                }
                field(SFieldM; Rec.Txt)
                {
                    ApplicationArea = All;
                    MultiLine = true;
                }
                field(SFuncM; Func())
                {
                    ApplicationArea = All;
                    MultiLine = true;
                }
                field(SCodeM; Cod)
                {
                    ApplicationArea = All;
                    MultiLine = true;
                }
                field(SFldUrl; Rec.Url)
                {
                    ApplicationArea = All;
                }
                field(SFldEditN; Rec.Txt)
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field(SFldMultiN; Rec.Txt)
                {
                    ApplicationArea = All;
                    MultiLine = false;
                }
                field(SFldStyS; Rec.Txt)
                {
                    ApplicationArea = All;
                    Style = Strong;
                }
                field(SFldWid; Rec.Txt)
                {
                    ApplicationArea = All;
                    Width = 10;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Held.Fill(BodyTxt, Sized, Cod, Arr);
        StyleTxt := 'Strong';
    end;

    trigger OnAfterGetRecord()
    begin
        Held.Fill(BodyTxt, Sized, Cod, Arr);
        StyleTxt := 'Strong';
    end;

    var
        Held: Codeunit "HT Shown Text";
        BodyTxt: Text;
        StyleTxt: Text;
        Sized: Text[100];
        Cod: Code[100];
        Arr: array[2] of Text;
        Flag: Boolean;
        Hits: Integer;

    local procedure Func(): Text
    begin
        exit(BodyTxt);
    end;
}

pageextension 85700 "HT Shown Card Ext" extends "HT Shown Card"
{
    layout
    {
        addlast(Content)
        {
            field(ExtP; ExtTxt)
            {
                ApplicationArea = All;
            }
            field(ExtM; ExtTxt)
            {
                ApplicationArea = All;
                MultiLine = true;
            }
            field(ExtEditN; ExtTxt)
            {
                ApplicationArea = All;
                Editable = false;
            }
        }
    }

    trigger OnOpenPage()
    begin
        ExtTxt := ExtHeld.GetText();
    end;

    var
        ExtHeld: Codeunit "HT Shown Text";
        ExtTxt: Text;
}

// No PageType property: the page is a Card.
page 85724 "HT Shown No Page Type"
{
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "HT Shown Row";

    layout
    {
        area(Content)
        {
            field(P; BodyTxt)
            {
                ApplicationArea = All;
            }
            field(T; Rec.Txt)
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Held.Fill(BodyTxt, Sized, Cod, Arr);
    end;

    trigger OnAfterGetRecord()
    begin
        Held.Fill(BodyTxt, Sized, Cod, Arr);
    end;

    var
        Held: Codeunit "HT Shown Text";
        BodyTxt: Text;
        Sized: Text[100];
        Cod: Code[100];
        Arr: array[2] of Text;
}

page 85706 "HT Shown Group Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "HT Shown Row";

    layout
    {
        area(Content)
        {
            group(G)
            {
                field(P; BodyTxt)
                {
                    ApplicationArea = All;
                }
                field(M; BodyTxt)
                {
                    ApplicationArea = All;
                    MultiLine = true;
                }
                field(T; Rec.Txt)
                {
                    ApplicationArea = All;
                }
                field(C; Cod)
                {
                    ApplicationArea = All;
                }
                field(A; Arr[1])
                {
                    ApplicationArea = All;
                }
                field(X; CopyStr(BodyTxt, 1, 50))
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Held.Fill(BodyTxt, Sized, Cod, Arr);
        StyleTxt := 'Strong';
    end;

    trigger OnAfterGetRecord()
    begin
        Held.Fill(BodyTxt, Sized, Cod, Arr);
        StyleTxt := 'Strong';
    end;

    var
        Held: Codeunit "HT Shown Text";
        BodyTxt: Text;
        StyleTxt: Text;
        Sized: Text[100];
        Cod: Code[100];
        Arr: array[2] of Text;
        Flag: Boolean;
        Hits: Integer;

    local procedure Func(): Text
    begin
        exit(BodyTxt);
    end;
}

page 85707 "HT Shown Group Document"
{
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "HT Shown Row";

    layout
    {
        area(Content)
        {
            group(G)
            {
                field(P; BodyTxt)
                {
                    ApplicationArea = All;
                }
                field(M; BodyTxt)
                {
                    ApplicationArea = All;
                    MultiLine = true;
                }
                field(T; Rec.Txt)
                {
                    ApplicationArea = All;
                }
                field(C; Cod)
                {
                    ApplicationArea = All;
                }
                field(A; Arr[1])
                {
                    ApplicationArea = All;
                }
                field(X; CopyStr(BodyTxt, 1, 50))
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Held.Fill(BodyTxt, Sized, Cod, Arr);
        StyleTxt := 'Strong';
    end;

    trigger OnAfterGetRecord()
    begin
        Held.Fill(BodyTxt, Sized, Cod, Arr);
        StyleTxt := 'Strong';
    end;

    var
        Held: Codeunit "HT Shown Text";
        BodyTxt: Text;
        StyleTxt: Text;
        Sized: Text[100];
        Cod: Code[100];
        Arr: array[2] of Text;
        Flag: Boolean;
        Hits: Integer;

    local procedure Func(): Text
    begin
        exit(BodyTxt);
    end;
}

page 85708 "HT Shown Group ListPlus"
{
    PageType = ListPlus;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "HT Shown Row";

    layout
    {
        area(Content)
        {
            group(G)
            {
                field(P; BodyTxt)
                {
                    ApplicationArea = All;
                }
                field(M; BodyTxt)
                {
                    ApplicationArea = All;
                    MultiLine = true;
                }
                field(T; Rec.Txt)
                {
                    ApplicationArea = All;
                }
                field(C; Cod)
                {
                    ApplicationArea = All;
                }
                field(A; Arr[1])
                {
                    ApplicationArea = All;
                }
                field(X; CopyStr(BodyTxt, 1, 50))
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Held.Fill(BodyTxt, Sized, Cod, Arr);
        StyleTxt := 'Strong';
    end;

    trigger OnAfterGetRecord()
    begin
        Held.Fill(BodyTxt, Sized, Cod, Arr);
        StyleTxt := 'Strong';
    end;

    var
        Held: Codeunit "HT Shown Text";
        BodyTxt: Text;
        StyleTxt: Text;
        Sized: Text[100];
        Cod: Code[100];
        Arr: array[2] of Text;
        Flag: Boolean;
        Hits: Integer;

    local procedure Func(): Text
    begin
        exit(BodyTxt);
    end;
}

page 85709 "HT Shown Group StandardDialog"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "HT Shown Row";

    layout
    {
        area(Content)
        {
            group(G)
            {
                field(P; BodyTxt)
                {
                    ApplicationArea = All;
                }
                field(M; BodyTxt)
                {
                    ApplicationArea = All;
                    MultiLine = true;
                }
                field(T; Rec.Txt)
                {
                    ApplicationArea = All;
                }
                field(C; Cod)
                {
                    ApplicationArea = All;
                }
                field(A; Arr[1])
                {
                    ApplicationArea = All;
                }
                field(X; CopyStr(BodyTxt, 1, 50))
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Held.Fill(BodyTxt, Sized, Cod, Arr);
        StyleTxt := 'Strong';
    end;

    trigger OnAfterGetRecord()
    begin
        Held.Fill(BodyTxt, Sized, Cod, Arr);
        StyleTxt := 'Strong';
    end;

    var
        Held: Codeunit "HT Shown Text";
        BodyTxt: Text;
        StyleTxt: Text;
        Sized: Text[100];
        Cod: Code[100];
        Arr: array[2] of Text;
        Flag: Boolean;
        Hits: Integer;

    local procedure Func(): Text
    begin
        exit(BodyTxt);
    end;
}

page 85710 "HT Shown Group ConfirmationDia"
{
    PageType = ConfirmationDialog;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "HT Shown Row";

    layout
    {
        area(Content)
        {
            group(G)
            {
                field(P; BodyTxt)
                {
                    ApplicationArea = All;
                }
                field(M; BodyTxt)
                {
                    ApplicationArea = All;
                    MultiLine = true;
                }
                field(T; Rec.Txt)
                {
                    ApplicationArea = All;
                }
                field(C; Cod)
                {
                    ApplicationArea = All;
                }
                field(A; Arr[1])
                {
                    ApplicationArea = All;
                }
                field(X; CopyStr(BodyTxt, 1, 50))
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Held.Fill(BodyTxt, Sized, Cod, Arr);
        StyleTxt := 'Strong';
    end;

    trigger OnAfterGetRecord()
    begin
        Held.Fill(BodyTxt, Sized, Cod, Arr);
        StyleTxt := 'Strong';
    end;

    var
        Held: Codeunit "HT Shown Text";
        BodyTxt: Text;
        StyleTxt: Text;
        Sized: Text[100];
        Cod: Code[100];
        Arr: array[2] of Text;
        Flag: Boolean;
        Hits: Integer;

    local procedure Func(): Text
    begin
        exit(BodyTxt);
    end;
}

page 85711 "HT Shown Group NavigatePage"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "HT Shown Row";

    layout
    {
        area(Content)
        {
            group(G)
            {
                field(P; BodyTxt)
                {
                    ApplicationArea = All;
                }
                field(M; BodyTxt)
                {
                    ApplicationArea = All;
                    MultiLine = true;
                }
                field(T; Rec.Txt)
                {
                    ApplicationArea = All;
                }
                field(C; Cod)
                {
                    ApplicationArea = All;
                }
                field(A; Arr[1])
                {
                    ApplicationArea = All;
                }
                field(X; CopyStr(BodyTxt, 1, 50))
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Held.Fill(BodyTxt, Sized, Cod, Arr);
        StyleTxt := 'Strong';
    end;

    trigger OnAfterGetRecord()
    begin
        Held.Fill(BodyTxt, Sized, Cod, Arr);
        StyleTxt := 'Strong';
    end;

    var
        Held: Codeunit "HT Shown Text";
        BodyTxt: Text;
        StyleTxt: Text;
        Sized: Text[100];
        Cod: Code[100];
        Arr: array[2] of Text;
        Flag: Boolean;
        Hits: Integer;

    local procedure Func(): Text
    begin
        exit(BodyTxt);
    end;
}

page 85712 "HT Shown Group Worksheet"
{
    PageType = Worksheet;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "HT Shown Row";

    layout
    {
        area(Content)
        {
            group(G)
            {
                field(P; BodyTxt)
                {
                    ApplicationArea = All;
                }
                field(M; BodyTxt)
                {
                    ApplicationArea = All;
                    MultiLine = true;
                }
                field(T; Rec.Txt)
                {
                    ApplicationArea = All;
                }
                field(C; Cod)
                {
                    ApplicationArea = All;
                }
                field(A; Arr[1])
                {
                    ApplicationArea = All;
                }
                field(X; CopyStr(BodyTxt, 1, 50))
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Held.Fill(BodyTxt, Sized, Cod, Arr);
        StyleTxt := 'Strong';
    end;

    trigger OnAfterGetRecord()
    begin
        Held.Fill(BodyTxt, Sized, Cod, Arr);
        StyleTxt := 'Strong';
    end;

    var
        Held: Codeunit "HT Shown Text";
        BodyTxt: Text;
        StyleTxt: Text;
        Sized: Text[100];
        Cod: Code[100];
        Arr: array[2] of Text;
        Flag: Boolean;
        Hits: Integer;

    local procedure Func(): Text
    begin
        exit(BodyTxt);
    end;
}

page 85713 "HT Shown Group List"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "HT Shown Row";

    layout
    {
        area(Content)
        {
            group(G)
            {
                field(P; BodyTxt)
                {
                    ApplicationArea = All;
                }
                field(M; BodyTxt)
                {
                    ApplicationArea = All;
                    MultiLine = true;
                }
                field(T; Rec.Txt)
                {
                    ApplicationArea = All;
                }
                field(C; Cod)
                {
                    ApplicationArea = All;
                }
                field(A; Arr[1])
                {
                    ApplicationArea = All;
                }
                field(X; CopyStr(BodyTxt, 1, 50))
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Held.Fill(BodyTxt, Sized, Cod, Arr);
        StyleTxt := 'Strong';
    end;

    trigger OnAfterGetRecord()
    begin
        Held.Fill(BodyTxt, Sized, Cod, Arr);
        StyleTxt := 'Strong';
    end;

    var
        Held: Codeunit "HT Shown Text";
        BodyTxt: Text;
        StyleTxt: Text;
        Sized: Text[100];
        Cod: Code[100];
        Arr: array[2] of Text;
        Flag: Boolean;
        Hits: Integer;

    local procedure Func(): Text
    begin
        exit(BodyTxt);
    end;
}

page 85714 "HT Shown Rep Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "HT Shown Row";

    layout
    {
        area(Content)
        {
            repeater(G)
            {
                field(P; BodyTxt)
                {
                    ApplicationArea = All;
                }
                field(M; BodyTxt)
                {
                    ApplicationArea = All;
                    MultiLine = true;
                }
                field(T; Rec.Txt)
                {
                    ApplicationArea = All;
                }
                field(C; Cod)
                {
                    ApplicationArea = All;
                }
                field(A; Arr[1])
                {
                    ApplicationArea = All;
                }
                field(X; CopyStr(BodyTxt, 1, 50))
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Held.Fill(BodyTxt, Sized, Cod, Arr);
        StyleTxt := 'Strong';
    end;

    trigger OnAfterGetRecord()
    begin
        Held.Fill(BodyTxt, Sized, Cod, Arr);
        StyleTxt := 'Strong';
    end;

    var
        Held: Codeunit "HT Shown Text";
        BodyTxt: Text;
        StyleTxt: Text;
        Sized: Text[100];
        Cod: Code[100];
        Arr: array[2] of Text;
        Flag: Boolean;
        Hits: Integer;

    local procedure Func(): Text
    begin
        exit(BodyTxt);
    end;
}

page 85715 "HT Shown Rep Document"
{
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "HT Shown Row";

    layout
    {
        area(Content)
        {
            repeater(G)
            {
                field(P; BodyTxt)
                {
                    ApplicationArea = All;
                }
                field(M; BodyTxt)
                {
                    ApplicationArea = All;
                    MultiLine = true;
                }
                field(T; Rec.Txt)
                {
                    ApplicationArea = All;
                }
                field(C; Cod)
                {
                    ApplicationArea = All;
                }
                field(A; Arr[1])
                {
                    ApplicationArea = All;
                }
                field(X; CopyStr(BodyTxt, 1, 50))
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Held.Fill(BodyTxt, Sized, Cod, Arr);
        StyleTxt := 'Strong';
    end;

    trigger OnAfterGetRecord()
    begin
        Held.Fill(BodyTxt, Sized, Cod, Arr);
        StyleTxt := 'Strong';
    end;

    var
        Held: Codeunit "HT Shown Text";
        BodyTxt: Text;
        StyleTxt: Text;
        Sized: Text[100];
        Cod: Code[100];
        Arr: array[2] of Text;
        Flag: Boolean;
        Hits: Integer;

    local procedure Func(): Text
    begin
        exit(BodyTxt);
    end;
}

page 85716 "HT Shown Rep ListPlus"
{
    PageType = ListPlus;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "HT Shown Row";

    layout
    {
        area(Content)
        {
            repeater(G)
            {
                field(P; BodyTxt)
                {
                    ApplicationArea = All;
                }
                field(M; BodyTxt)
                {
                    ApplicationArea = All;
                    MultiLine = true;
                }
                field(T; Rec.Txt)
                {
                    ApplicationArea = All;
                }
                field(C; Cod)
                {
                    ApplicationArea = All;
                }
                field(A; Arr[1])
                {
                    ApplicationArea = All;
                }
                field(X; CopyStr(BodyTxt, 1, 50))
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Held.Fill(BodyTxt, Sized, Cod, Arr);
        StyleTxt := 'Strong';
    end;

    trigger OnAfterGetRecord()
    begin
        Held.Fill(BodyTxt, Sized, Cod, Arr);
        StyleTxt := 'Strong';
    end;

    var
        Held: Codeunit "HT Shown Text";
        BodyTxt: Text;
        StyleTxt: Text;
        Sized: Text[100];
        Cod: Code[100];
        Arr: array[2] of Text;
        Flag: Boolean;
        Hits: Integer;

    local procedure Func(): Text
    begin
        exit(BodyTxt);
    end;
}

page 85717 "HT Shown Rep Worksheet"
{
    PageType = Worksheet;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "HT Shown Row";

    layout
    {
        area(Content)
        {
            repeater(G)
            {
                field(P; BodyTxt)
                {
                    ApplicationArea = All;
                }
                field(M; BodyTxt)
                {
                    ApplicationArea = All;
                    MultiLine = true;
                }
                field(T; Rec.Txt)
                {
                    ApplicationArea = All;
                }
                field(C; Cod)
                {
                    ApplicationArea = All;
                }
                field(A; Arr[1])
                {
                    ApplicationArea = All;
                }
                field(X; CopyStr(BodyTxt, 1, 50))
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Held.Fill(BodyTxt, Sized, Cod, Arr);
        StyleTxt := 'Strong';
    end;

    trigger OnAfterGetRecord()
    begin
        Held.Fill(BodyTxt, Sized, Cod, Arr);
        StyleTxt := 'Strong';
    end;

    var
        Held: Codeunit "HT Shown Text";
        BodyTxt: Text;
        StyleTxt: Text;
        Sized: Text[100];
        Cod: Code[100];
        Arr: array[2] of Text;
        Flag: Boolean;
        Hits: Integer;

    local procedure Func(): Text
    begin
        exit(BodyTxt);
    end;
}

page 85718 "HT Shown Rep List"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "HT Shown Row";

    layout
    {
        area(Content)
        {
            repeater(G)
            {
                field(P; BodyTxt)
                {
                    ApplicationArea = All;
                }
                field(M; BodyTxt)
                {
                    ApplicationArea = All;
                    MultiLine = true;
                }
                field(T; Rec.Txt)
                {
                    ApplicationArea = All;
                }
                field(C; Cod)
                {
                    ApplicationArea = All;
                }
                field(A; Arr[1])
                {
                    ApplicationArea = All;
                }
                field(X; CopyStr(BodyTxt, 1, 50))
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Held.Fill(BodyTxt, Sized, Cod, Arr);
        StyleTxt := 'Strong';
    end;

    trigger OnAfterGetRecord()
    begin
        Held.Fill(BodyTxt, Sized, Cod, Arr);
        StyleTxt := 'Strong';
    end;

    var
        Held: Codeunit "HT Shown Text";
        BodyTxt: Text;
        StyleTxt: Text;
        Sized: Text[100];
        Cod: Code[100];
        Arr: array[2] of Text;
        Flag: Boolean;
        Hits: Integer;

    local procedure Func(): Text
    begin
        exit(BodyTxt);
    end;
}

page 85719 "HT Shown Sub CardPart"
{
    PageType = CardPart;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "HT Shown Row";

    layout
    {
        area(Content)
        {
            group(G)
            {
                field(P; BodyTxt)
                {
                    ApplicationArea = All;
                }
                field(M; BodyTxt)
                {
                    ApplicationArea = All;
                    MultiLine = true;
                }
                field(T; Rec.Txt)
                {
                    ApplicationArea = All;
                }
                field(C; Cod)
                {
                    ApplicationArea = All;
                }
                field(A; Arr[1])
                {
                    ApplicationArea = All;
                }
                field(X; CopyStr(BodyTxt, 1, 50))
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Held.Fill(BodyTxt, Sized, Cod, Arr);
        StyleTxt := 'Strong';
    end;

    trigger OnAfterGetRecord()
    begin
        Held.Fill(BodyTxt, Sized, Cod, Arr);
        StyleTxt := 'Strong';
    end;

    var
        Held: Codeunit "HT Shown Text";
        BodyTxt: Text;
        StyleTxt: Text;
        Sized: Text[100];
        Cod: Code[100];
        Arr: array[2] of Text;
        Flag: Boolean;
        Hits: Integer;

    local procedure Func(): Text
    begin
        exit(BodyTxt);
    end;
}

page 85720 "HT Shown Host CardPart"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            part(Sub; "HT Shown Sub CardPart")
            {
                ApplicationArea = All;
            }
        }
    }

}

page 85721 "HT Shown Sub ListPart"
{
    PageType = ListPart;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "HT Shown Row";

    layout
    {
        area(Content)
        {
            repeater(G)
            {
                field(P; BodyTxt)
                {
                    ApplicationArea = All;
                }
                field(M; BodyTxt)
                {
                    ApplicationArea = All;
                    MultiLine = true;
                }
                field(T; Rec.Txt)
                {
                    ApplicationArea = All;
                }
                field(C; Cod)
                {
                    ApplicationArea = All;
                }
                field(A; Arr[1])
                {
                    ApplicationArea = All;
                }
                field(X; CopyStr(BodyTxt, 1, 50))
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Held.Fill(BodyTxt, Sized, Cod, Arr);
        StyleTxt := 'Strong';
    end;

    trigger OnAfterGetRecord()
    begin
        Held.Fill(BodyTxt, Sized, Cod, Arr);
        StyleTxt := 'Strong';
    end;

    var
        Held: Codeunit "HT Shown Text";
        BodyTxt: Text;
        StyleTxt: Text;
        Sized: Text[100];
        Cod: Code[100];
        Arr: array[2] of Text;
        Flag: Boolean;
        Hits: Integer;

    local procedure Func(): Text
    begin
        exit(BodyTxt);
    end;
}

page 85722 "HT Shown Host ListPart"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            part(Sub; "HT Shown Sub ListPart")
            {
                ApplicationArea = All;
            }
        }
    }

}

pageextension 85701 "HT Shown List Ext" extends "HT Shown Rep List"
{
    layout
    {
        addlast(G)
        {
            field(ExtP; ExtTxt)
            {
                ApplicationArea = All;
            }
            field(ExtM; ExtTxt)
            {
                ApplicationArea = All;
                MultiLine = true;
            }
        }
    }

    trigger OnOpenPage()
    begin
        ExtTxt := ExtHeld.GetText();
    end;

    var
        ExtHeld: Codeunit "HT Shown Text";
        ExtTxt: Text;
}

report 85700 "HT Shown Request"
{
    UsageCategory = None;
    ProcessingOnly = true;

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(G)
                {
                    field(PBare; BodyTxt)
                    {
                        ApplicationArea = All;
                    }
                    field(PCapt; BodyTxt)
                    {
                        ApplicationArea = All;
                        Caption = 'x';
                    }
                    field(PEditN; BodyTxt)
                    {
                        ApplicationArea = All;
                        Editable = false;
                    }
                    field(PMultiN; BodyTxt)
                    {
                        ApplicationArea = All;
                        MultiLine = false;
                    }
                    field(PXUrl; BodyTxt)
                    {
                        ApplicationArea = All;
                        ExtendedDatatype = Url;
                    }
                    field(PStyS; BodyTxt)
                    {
                        ApplicationArea = All;
                        Style = Strong;
                    }
                    field(PWid; BodyTxt)
                    {
                        ApplicationArea = All;
                        Width = 10;
                    }
                    field(PHideY; BodyTxt)
                    {
                        ApplicationArea = All;
                        HideValue = true;
                    }
                    field(MHideY; BodyTxt)
                    {
                        ApplicationArea = All;
                        MultiLine = true;
                        HideValue = true;
                    }
                    field(PXMask; BodyTxt)
                    {
                        ApplicationArea = All;
                        ExtendedDatatype = Masked;
                    }
                    field(MXMask; BodyTxt)
                    {
                        ApplicationArea = All;
                        MultiLine = true;
                        ExtendedDatatype = Masked;
                    }
                    field(MBare; BodyTxt)
                    {
                        ApplicationArea = All;
                        MultiLine = true;
                    }
                    field(MEditN; BodyTxt)
                    {
                        ApplicationArea = All;
                        MultiLine = true;
                        Editable = false;
                    }
                    field(MXRich; BodyTxt)
                    {
                        ApplicationArea = All;
                        MultiLine = true;
                        ExtendedDatatype = RichContent;
                    }
                    field(SSized; Sized)
                    {
                        ApplicationArea = All;
                    }
                    field(SFunc; Func())
                    {
                        ApplicationArea = All;
                    }
                }
            }
        }

        trigger OnOpenPage()
        begin
            BodyTxt := Held.GetText();
            Sized := CopyStr(BodyTxt, 1, 100);
        end;
    }

    var
        Held: Codeunit "HT Shown Text";
        BodyTxt: Text;
        Sized: Text[100];

    local procedure Func(): Text
    begin
        exit(BodyTxt);
    end;
}

page 85723 "HT Shown Set"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(G)
            {
                field(SetPlain; BodyTxt)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Held.SetWritten(BodyTxt);
                    end;
                }
                field(SetMulti; MultiTxt)
                {
                    ApplicationArea = All;
                    MultiLine = true;

                    trigger OnValidate()
                    begin
                        Held.SetWritten(MultiTxt);
                    end;
                }
                field(SetSized; Sized)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Held.SetWritten(Sized);
                    end;
                }
            }
        }
    }

    var
        Held: Codeunit "HT Shown Text";
        BodyTxt: Text;
        MultiTxt: Text;
        Sized: Text[100];
}
