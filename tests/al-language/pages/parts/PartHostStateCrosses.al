// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-editable-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); tables 80474 and 80475 and part pages 80474 and 80475 of
//   PartUnderGroupNeighbours.al; own pages 81146 to 81149, test codeunit 81146
// local object: the host's page type and properties, its groups' properties and nesting, and the part controls' links and
//   properties are what the tests measure.
// Probe (al-runner pull request 11646, review round 1).
// Result (BC 27.5, 28.5 and 29.0 the same):
//     Letters per part: <Quantity Editable()><Quantity Enabled()><"No." Editable()><NoteField Editable()>
//     <QtyTrue Editable()><QtyEnTrue Enabled()><Mark Enabled()><TestPart Editable()><TestPart Enabled()><NoteField Enabled()>;
//     "<part>.row" is <First() result> and "No.", read after all letters.
//     Under a group of the host that says Editable = false (a literal, an expression that is false, Editable = true inside
//     false, false inside or around a group without the property, false inside false), every part link measured (const,
//     field, sorting view), after OpenEdit, OpenView and, for the literal group, Page.Run without SetRecord: Quantity,
//     "No.", NoteField and QtyTrue Editable() read No. The same forms with Enabled: Quantity, QtyEnTrue, TestPart and
//     NoteField Enabled() read No, Mark Enabled() reads Yes, and Editable() reads as the field and route give it.
//     A part control whose Enabled expression is false under an Editable = false group reads Enabled() No as well. Under an
//     Enabled = false group, the fields of a part control whose Editable expression is false read Editable() No; the part's
//     own Editable() reads Yes after OpenEdit and No after OpenView.
//     On a Card without a source table that says Editable = false the fields read Editable() No, on a row and on no row,
//     and a part control whose Enabled expression is false also reads Enabled() No. On a ListPlus without a source table
//     that says Editable = false, with the line table empty, the fields read Editable() No. On a Card with a source table
//     that says it, on a row, after OpenView and a Caption(), Visible() or Enabled() read or a Filter set on the host, the
//     fields read Editable() No.
// Repeated on purpose: Card_EdL_OpenEdit, Card_EdL_OpenView, Card_EnL_OpenEdit and Card_EnL_OpenView read the first nine
//     letters that Lnk_OpenEdit and Lnk_OpenView of PartUnderGroupNeighbours.al read for a const link (field links under
//     such groups are also in PartUnderGroupState.al). They are the base the other group forms here compare with, and add
//     NoteField.Enabled() and the First() row read; the Card_*_Run tests add Page.Run.
// Not measured: three or more nested groups; a group expression that is true; groups on a Document, a ListPlus or a host
//   without a source table; OpenNew, New() and Page.RunModal; a part control with Editable or Enabled = false literal.
// BC versions: 27, 28, 29

page 81146 "LT PGC Card"
{
    ApplicationArea = All;
    Caption = 'LT PGC Card';
    PageType = Card;
    SourceTable = "LT PGX Head";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
            }
            group(EdL)
            {
                Caption = 'EdL';
                Editable = false;
                part(EdLCL; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                }
                part(EdLFL; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                }
            }
            group(EdX)
            {
                Caption = 'EdX';
                Editable = EdFlag;
                part(EdXCL; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                }
                part(EdXCC; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                }
                part(EdXSL; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = sorting("No.");
                }
                part(EdXFL; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                }
            }
            group(EdN)
            {
                Caption = 'EdN';
                Editable = false;
                group(EdNIn)
                {
                    Caption = 'EdNIn';
                    Editable = true;
                    part(EdNCL; "LT PGX Lines")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = const('H1');
                    }
                    part(EdNCC; "LT PGX Line Card")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = const('H1');
                    }
                    part(EdNSL; "LT PGX Lines")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = field("No.");
                        SubPageView = sorting("No.");
                    }
                    part(EdNFL; "LT PGX Lines")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = field("No.");
                    }
                }
            }
            group(EdW)
            {
                Caption = 'EdW';
                group(EdWIn)
                {
                    Caption = 'EdWIn';
                    Editable = false;
                    part(EdWCL; "LT PGX Lines")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = const('H1');
                    }
                    part(EdWCC; "LT PGX Line Card")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = const('H1');
                    }
                    part(EdWSL; "LT PGX Lines")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = field("No.");
                        SubPageView = sorting("No.");
                    }
                    part(EdWFL; "LT PGX Lines")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = field("No.");
                    }
                }
            }
            group(EdWI)
            {
                Caption = 'EdWI';
                Editable = false;
                group(EdWIIn)
                {
                    Caption = 'EdWIIn';
                    part(EdWICL; "LT PGX Lines")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = const('H1');
                    }
                    part(EdWICC; "LT PGX Line Card")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = const('H1');
                    }
                    part(EdWISL; "LT PGX Lines")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = field("No.");
                        SubPageView = sorting("No.");
                    }
                    part(EdWIFL; "LT PGX Lines")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = field("No.");
                    }
                }
            }
            group(EdK)
            {
                Caption = 'EdK';
                Editable = false;
                group(EdKIn)
                {
                    Caption = 'EdKIn';
                    Editable = false;
                    part(EdKCL; "LT PGX Lines")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = const('H1');
                    }
                    part(EdKCC; "LT PGX Line Card")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = const('H1');
                    }
                    part(EdKSL; "LT PGX Lines")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = field("No.");
                        SubPageView = sorting("No.");
                    }
                    part(EdKFL; "LT PGX Lines")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = field("No.");
                    }
                }
            }
            group(EdWX)
            {
                Caption = 'EdWX';
                group(EdWXIn)
                {
                    Caption = 'EdWXIn';
                    Editable = EdFlag;
                    part(EdWXCL; "LT PGX Lines")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = const('H1');
                    }
                    part(EdWXCC; "LT PGX Line Card")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = const('H1');
                    }
                    part(EdWXSL; "LT PGX Lines")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = field("No.");
                        SubPageView = sorting("No.");
                    }
                    part(EdWXFL; "LT PGX Lines")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = field("No.");
                    }
                }
            }
            group(EdP)
            {
                Caption = 'EdP';
                Editable = false;
                part(EdPCLT; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                    Enabled = true;
                }
                part(EdPCCT; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                    Enabled = true;
                }
                part(EdPCLE1; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                    Enabled = OnFlag;
                }
                part(EdPCLE0; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                    Enabled = OffFlag;
                }
                part(EdPCLD1; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                    Editable = OnFlag;
                }
                part(EdPCLD0; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                    Editable = OffFlag;
                }
                part(EdPSLT; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = sorting("No.");
                    Enabled = true;
                }
                part(EdPFLE1; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    Enabled = OnFlag;
                }
                part(EdPFLE0; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    Enabled = OffFlag;
                }
                part(EdPFLT; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    Enabled = true;
                }
                part(EdPSLE1; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = sorting("No.");
                    Enabled = OnFlag;
                }
                part(EdPSLE0; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = sorting("No.");
                    Enabled = OffFlag;
                }
            }
            group(EnL)
            {
                Caption = 'EnL';
                Enabled = false;
                part(EnLCL; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                }
                part(EnLFL; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                }
            }
            group(EnX)
            {
                Caption = 'EnX';
                Enabled = EnFlag;
                part(EnXCL; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                }
                part(EnXCC; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                }
                part(EnXSL; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = sorting("No.");
                }
                part(EnXFL; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                }
            }
            group(EnN)
            {
                Caption = 'EnN';
                Enabled = false;
                group(EnNIn)
                {
                    Caption = 'EnNIn';
                    Enabled = true;
                    part(EnNCL; "LT PGX Lines")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = const('H1');
                    }
                    part(EnNCC; "LT PGX Line Card")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = const('H1');
                    }
                    part(EnNSL; "LT PGX Lines")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = field("No.");
                        SubPageView = sorting("No.");
                    }
                    part(EnNFL; "LT PGX Lines")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = field("No.");
                    }
                }
            }
            group(EnW)
            {
                Caption = 'EnW';
                group(EnWIn)
                {
                    Caption = 'EnWIn';
                    Enabled = false;
                    part(EnWCL; "LT PGX Lines")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = const('H1');
                    }
                    part(EnWCC; "LT PGX Line Card")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = const('H1');
                    }
                    part(EnWSL; "LT PGX Lines")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = field("No.");
                        SubPageView = sorting("No.");
                    }
                    part(EnWFL; "LT PGX Lines")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = field("No.");
                    }
                }
            }
            group(EnWI)
            {
                Caption = 'EnWI';
                Enabled = false;
                group(EnWIIn)
                {
                    Caption = 'EnWIIn';
                    part(EnWICL; "LT PGX Lines")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = const('H1');
                    }
                    part(EnWICC; "LT PGX Line Card")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = const('H1');
                    }
                    part(EnWISL; "LT PGX Lines")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = field("No.");
                        SubPageView = sorting("No.");
                    }
                    part(EnWIFL; "LT PGX Lines")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = field("No.");
                    }
                }
            }
            group(EnK)
            {
                Caption = 'EnK';
                Enabled = false;
                group(EnKIn)
                {
                    Caption = 'EnKIn';
                    Enabled = false;
                    part(EnKCL; "LT PGX Lines")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = const('H1');
                    }
                    part(EnKCC; "LT PGX Line Card")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = const('H1');
                    }
                    part(EnKSL; "LT PGX Lines")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = field("No.");
                        SubPageView = sorting("No.");
                    }
                    part(EnKFL; "LT PGX Lines")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = field("No.");
                    }
                }
            }
            group(EnWX)
            {
                Caption = 'EnWX';
                group(EnWXIn)
                {
                    Caption = 'EnWXIn';
                    Enabled = EnFlag;
                    part(EnWXCL; "LT PGX Lines")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = const('H1');
                    }
                    part(EnWXCC; "LT PGX Line Card")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = const('H1');
                    }
                    part(EnWXSL; "LT PGX Lines")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = field("No.");
                        SubPageView = sorting("No.");
                    }
                    part(EnWXFL; "LT PGX Lines")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = field("No.");
                    }
                }
            }
            group(EnP)
            {
                Caption = 'EnP';
                Enabled = false;
                part(EnPCLT; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                    Enabled = true;
                }
                part(EnPCCT; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                    Enabled = true;
                }
                part(EnPCLE1; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                    Enabled = OnFlag;
                }
                part(EnPCLE0; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                    Enabled = OffFlag;
                }
                part(EnPCLD1; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                    Editable = OnFlag;
                }
                part(EnPCLD0; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                    Editable = OffFlag;
                }
                part(EnPSLT; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = sorting("No.");
                    Enabled = true;
                }
                part(EnPFLE1; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    Enabled = OnFlag;
                }
                part(EnPFLE0; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    Enabled = OffFlag;
                }
                part(EnPFLT; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    Enabled = true;
                }
                part(EnPSLE1; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = sorting("No.");
                    Enabled = OnFlag;
                }
                part(EnPSLE0; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = sorting("No.");
                    Enabled = OffFlag;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        OnFlag := true;
    end;

    var
        EdFlag: Boolean;
        EnFlag: Boolean;
        OnFlag: Boolean;
        OffFlag: Boolean;
}

page 81147 "LT PGC Off"
{
    ApplicationArea = All;
    Caption = 'LT PGC Off';
    PageType = Card;
    Editable = false;

    layout
    {
        area(Content)
        {
            part(CstEdL; "LT PGX Lines")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('H1');
                Editable = true;
            }
            part(CstEdC; "LT PGX Line Card")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('H1');
                Editable = true;
            }
            part(CardEn; "LT PGX Line Card")
            {
                ApplicationArea = All;
                Enabled = true;
            }
            part(LinesEd; "LT PGX Lines")
            {
                ApplicationArea = All;
                Editable = true;
            }
            part(XL1; "LT PGX Lines")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('H1');
                Editable = OnFlag;
            }
            part(XL0; "LT PGX Lines")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('H1');
                Editable = OffFlag;
            }
            part(XC1; "LT PGX Line Card")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('H1');
                Editable = OnFlag;
            }
            part(EnL1; "LT PGX Lines")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('H1');
                Enabled = OnFlag;
            }
            part(EnL0; "LT PGX Lines")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('H1');
                Enabled = OffFlag;
            }
            part(ZEdL; "LT PGX Lines")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('ZZ');
                Editable = true;
            }
            part(ZEdC; "LT PGX Line Card")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('ZZ');
                Editable = true;
            }
            part(ZXL1; "LT PGX Lines")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('ZZ');
                Editable = OnFlag;
            }
        }
    }

    trigger OnOpenPage()
    begin
        OnFlag := true;
    end;

    var
        EdFlag: Boolean;
        EnFlag: Boolean;
        OnFlag: Boolean;
        OffFlag: Boolean;
}

page 81148 "LT PGC Off Plus"
{
    ApplicationArea = All;
    Caption = 'LT PGC Off Plus';
    PageType = ListPlus;
    Editable = false;

    layout
    {
        area(Content)
        {
            part(Lines; "LT PGX Lines")
            {
                ApplicationArea = All;
            }
            part(CardP; "LT PGX Line Card")
            {
                ApplicationArea = All;
            }
            part(LinesEd; "LT PGX Lines")
            {
                ApplicationArea = All;
                Editable = true;
            }
        }
    }
}

page 81149 "LT PGC Ro"
{
    ApplicationArea = All;
    Caption = 'LT PGC Ro';
    PageType = Card;
    SourceTable = "LT PGX Head";
    Editable = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
            }
            part(Lines; "LT PGX Lines")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
        }
    }
}

codeunit 81146 "LT PGC Cross Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Row: Text;

    local procedure Initialize()
    var
        Line: Record "LT PGX Line";
    begin
        InitializeEmpty();
        Line."No." := 'L1';
        Line.Quantity := 8;
        Line.Head := 'H1';
        Line.Insert();
    end;

    local procedure InitializeTwo()
    var
        Line: Record "LT PGX Line";
        Head: Record "LT PGX Head";
    begin
        Initialize();
        Head."No." := 'H2';
        Head.Insert();
        Line."No." := 'L2';
        Line.Quantity := 3;
        Line.Head := 'H2';
        Line.Insert();
    end;

    local procedure InitializeEmpty()
    var
        Line: Record "LT PGX Line";
        Head: Record "LT PGX Head";
    begin
        Line.DeleteAll();
        Head.DeleteAll();
        Head."No." := 'H1';
        Head.Insert();
    end;

    local procedure L(Value: Boolean): Text
    begin
        if Value then
            exit('Y');
        exit('N');
    end;

    [TryFunction]
    local procedure TryReadCEdLCL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdLCL.Quantity.Editable()) +
            L(TP.EdLCL.Quantity.Enabled()) +
            L(TP.EdLCL."No.".Editable()) +
            L(TP.EdLCL.NoteField.Editable()) +
            L(TP.EdLCL.QtyTrue.Editable()) +
            L(TP.EdLCL.QtyEnTrue.Enabled()) +
            L(TP.EdLCL.Mark.Enabled()) +
            L(TP.EdLCL.Editable()) +
            L(TP.EdLCL.Enabled()) +
            L(TP.EdLCL.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEdLCL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdLCL.First()) + ' ' + TP.EdLCL."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEdLFL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdLFL.Quantity.Editable()) +
            L(TP.EdLFL.Quantity.Enabled()) +
            L(TP.EdLFL."No.".Editable()) +
            L(TP.EdLFL.NoteField.Editable()) +
            L(TP.EdLFL.QtyTrue.Editable()) +
            L(TP.EdLFL.QtyEnTrue.Enabled()) +
            L(TP.EdLFL.Mark.Enabled()) +
            L(TP.EdLFL.Editable()) +
            L(TP.EdLFL.Enabled()) +
            L(TP.EdLFL.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEdLFL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdLFL.First()) + ' ' + TP.EdLFL."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEdXCL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdXCL.Quantity.Editable()) +
            L(TP.EdXCL.Quantity.Enabled()) +
            L(TP.EdXCL."No.".Editable()) +
            L(TP.EdXCL.NoteField.Editable()) +
            L(TP.EdXCL.QtyTrue.Editable()) +
            L(TP.EdXCL.QtyEnTrue.Enabled()) +
            L(TP.EdXCL.Mark.Enabled()) +
            L(TP.EdXCL.Editable()) +
            L(TP.EdXCL.Enabled()) +
            L(TP.EdXCL.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEdXCL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdXCL.First()) + ' ' + TP.EdXCL."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEdXCC(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdXCC.Quantity.Editable()) +
            L(TP.EdXCC.Quantity.Enabled()) +
            L(TP.EdXCC."No.".Editable()) +
            L(TP.EdXCC.NoteField.Editable()) +
            L(TP.EdXCC.QtyTrue.Editable()) +
            L(TP.EdXCC.QtyEnTrue.Enabled()) +
            L(TP.EdXCC.Mark.Enabled()) +
            L(TP.EdXCC.Editable()) +
            L(TP.EdXCC.Enabled()) +
            L(TP.EdXCC.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEdXCC(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdXCC.First()) + ' ' + TP.EdXCC."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEdXSL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdXSL.Quantity.Editable()) +
            L(TP.EdXSL.Quantity.Enabled()) +
            L(TP.EdXSL."No.".Editable()) +
            L(TP.EdXSL.NoteField.Editable()) +
            L(TP.EdXSL.QtyTrue.Editable()) +
            L(TP.EdXSL.QtyEnTrue.Enabled()) +
            L(TP.EdXSL.Mark.Enabled()) +
            L(TP.EdXSL.Editable()) +
            L(TP.EdXSL.Enabled()) +
            L(TP.EdXSL.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEdXSL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdXSL.First()) + ' ' + TP.EdXSL."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEdXFL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdXFL.Quantity.Editable()) +
            L(TP.EdXFL.Quantity.Enabled()) +
            L(TP.EdXFL."No.".Editable()) +
            L(TP.EdXFL.NoteField.Editable()) +
            L(TP.EdXFL.QtyTrue.Editable()) +
            L(TP.EdXFL.QtyEnTrue.Enabled()) +
            L(TP.EdXFL.Mark.Enabled()) +
            L(TP.EdXFL.Editable()) +
            L(TP.EdXFL.Enabled()) +
            L(TP.EdXFL.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEdXFL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdXFL.First()) + ' ' + TP.EdXFL."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEdNCL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdNCL.Quantity.Editable()) +
            L(TP.EdNCL.Quantity.Enabled()) +
            L(TP.EdNCL."No.".Editable()) +
            L(TP.EdNCL.NoteField.Editable()) +
            L(TP.EdNCL.QtyTrue.Editable()) +
            L(TP.EdNCL.QtyEnTrue.Enabled()) +
            L(TP.EdNCL.Mark.Enabled()) +
            L(TP.EdNCL.Editable()) +
            L(TP.EdNCL.Enabled()) +
            L(TP.EdNCL.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEdNCL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdNCL.First()) + ' ' + TP.EdNCL."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEdNCC(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdNCC.Quantity.Editable()) +
            L(TP.EdNCC.Quantity.Enabled()) +
            L(TP.EdNCC."No.".Editable()) +
            L(TP.EdNCC.NoteField.Editable()) +
            L(TP.EdNCC.QtyTrue.Editable()) +
            L(TP.EdNCC.QtyEnTrue.Enabled()) +
            L(TP.EdNCC.Mark.Enabled()) +
            L(TP.EdNCC.Editable()) +
            L(TP.EdNCC.Enabled()) +
            L(TP.EdNCC.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEdNCC(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdNCC.First()) + ' ' + TP.EdNCC."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEdNSL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdNSL.Quantity.Editable()) +
            L(TP.EdNSL.Quantity.Enabled()) +
            L(TP.EdNSL."No.".Editable()) +
            L(TP.EdNSL.NoteField.Editable()) +
            L(TP.EdNSL.QtyTrue.Editable()) +
            L(TP.EdNSL.QtyEnTrue.Enabled()) +
            L(TP.EdNSL.Mark.Enabled()) +
            L(TP.EdNSL.Editable()) +
            L(TP.EdNSL.Enabled()) +
            L(TP.EdNSL.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEdNSL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdNSL.First()) + ' ' + TP.EdNSL."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEdNFL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdNFL.Quantity.Editable()) +
            L(TP.EdNFL.Quantity.Enabled()) +
            L(TP.EdNFL."No.".Editable()) +
            L(TP.EdNFL.NoteField.Editable()) +
            L(TP.EdNFL.QtyTrue.Editable()) +
            L(TP.EdNFL.QtyEnTrue.Enabled()) +
            L(TP.EdNFL.Mark.Enabled()) +
            L(TP.EdNFL.Editable()) +
            L(TP.EdNFL.Enabled()) +
            L(TP.EdNFL.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEdNFL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdNFL.First()) + ' ' + TP.EdNFL."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEdWCL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdWCL.Quantity.Editable()) +
            L(TP.EdWCL.Quantity.Enabled()) +
            L(TP.EdWCL."No.".Editable()) +
            L(TP.EdWCL.NoteField.Editable()) +
            L(TP.EdWCL.QtyTrue.Editable()) +
            L(TP.EdWCL.QtyEnTrue.Enabled()) +
            L(TP.EdWCL.Mark.Enabled()) +
            L(TP.EdWCL.Editable()) +
            L(TP.EdWCL.Enabled()) +
            L(TP.EdWCL.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEdWCL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdWCL.First()) + ' ' + TP.EdWCL."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEdWCC(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdWCC.Quantity.Editable()) +
            L(TP.EdWCC.Quantity.Enabled()) +
            L(TP.EdWCC."No.".Editable()) +
            L(TP.EdWCC.NoteField.Editable()) +
            L(TP.EdWCC.QtyTrue.Editable()) +
            L(TP.EdWCC.QtyEnTrue.Enabled()) +
            L(TP.EdWCC.Mark.Enabled()) +
            L(TP.EdWCC.Editable()) +
            L(TP.EdWCC.Enabled()) +
            L(TP.EdWCC.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEdWCC(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdWCC.First()) + ' ' + TP.EdWCC."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEdWSL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdWSL.Quantity.Editable()) +
            L(TP.EdWSL.Quantity.Enabled()) +
            L(TP.EdWSL."No.".Editable()) +
            L(TP.EdWSL.NoteField.Editable()) +
            L(TP.EdWSL.QtyTrue.Editable()) +
            L(TP.EdWSL.QtyEnTrue.Enabled()) +
            L(TP.EdWSL.Mark.Enabled()) +
            L(TP.EdWSL.Editable()) +
            L(TP.EdWSL.Enabled()) +
            L(TP.EdWSL.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEdWSL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdWSL.First()) + ' ' + TP.EdWSL."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEdWFL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdWFL.Quantity.Editable()) +
            L(TP.EdWFL.Quantity.Enabled()) +
            L(TP.EdWFL."No.".Editable()) +
            L(TP.EdWFL.NoteField.Editable()) +
            L(TP.EdWFL.QtyTrue.Editable()) +
            L(TP.EdWFL.QtyEnTrue.Enabled()) +
            L(TP.EdWFL.Mark.Enabled()) +
            L(TP.EdWFL.Editable()) +
            L(TP.EdWFL.Enabled()) +
            L(TP.EdWFL.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEdWFL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdWFL.First()) + ' ' + TP.EdWFL."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEdWICL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdWICL.Quantity.Editable()) +
            L(TP.EdWICL.Quantity.Enabled()) +
            L(TP.EdWICL."No.".Editable()) +
            L(TP.EdWICL.NoteField.Editable()) +
            L(TP.EdWICL.QtyTrue.Editable()) +
            L(TP.EdWICL.QtyEnTrue.Enabled()) +
            L(TP.EdWICL.Mark.Enabled()) +
            L(TP.EdWICL.Editable()) +
            L(TP.EdWICL.Enabled()) +
            L(TP.EdWICL.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEdWICL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdWICL.First()) + ' ' + TP.EdWICL."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEdWICC(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdWICC.Quantity.Editable()) +
            L(TP.EdWICC.Quantity.Enabled()) +
            L(TP.EdWICC."No.".Editable()) +
            L(TP.EdWICC.NoteField.Editable()) +
            L(TP.EdWICC.QtyTrue.Editable()) +
            L(TP.EdWICC.QtyEnTrue.Enabled()) +
            L(TP.EdWICC.Mark.Enabled()) +
            L(TP.EdWICC.Editable()) +
            L(TP.EdWICC.Enabled()) +
            L(TP.EdWICC.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEdWICC(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdWICC.First()) + ' ' + TP.EdWICC."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEdWISL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdWISL.Quantity.Editable()) +
            L(TP.EdWISL.Quantity.Enabled()) +
            L(TP.EdWISL."No.".Editable()) +
            L(TP.EdWISL.NoteField.Editable()) +
            L(TP.EdWISL.QtyTrue.Editable()) +
            L(TP.EdWISL.QtyEnTrue.Enabled()) +
            L(TP.EdWISL.Mark.Enabled()) +
            L(TP.EdWISL.Editable()) +
            L(TP.EdWISL.Enabled()) +
            L(TP.EdWISL.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEdWISL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdWISL.First()) + ' ' + TP.EdWISL."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEdWIFL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdWIFL.Quantity.Editable()) +
            L(TP.EdWIFL.Quantity.Enabled()) +
            L(TP.EdWIFL."No.".Editable()) +
            L(TP.EdWIFL.NoteField.Editable()) +
            L(TP.EdWIFL.QtyTrue.Editable()) +
            L(TP.EdWIFL.QtyEnTrue.Enabled()) +
            L(TP.EdWIFL.Mark.Enabled()) +
            L(TP.EdWIFL.Editable()) +
            L(TP.EdWIFL.Enabled()) +
            L(TP.EdWIFL.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEdWIFL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdWIFL.First()) + ' ' + TP.EdWIFL."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEdKCL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdKCL.Quantity.Editable()) +
            L(TP.EdKCL.Quantity.Enabled()) +
            L(TP.EdKCL."No.".Editable()) +
            L(TP.EdKCL.NoteField.Editable()) +
            L(TP.EdKCL.QtyTrue.Editable()) +
            L(TP.EdKCL.QtyEnTrue.Enabled()) +
            L(TP.EdKCL.Mark.Enabled()) +
            L(TP.EdKCL.Editable()) +
            L(TP.EdKCL.Enabled()) +
            L(TP.EdKCL.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEdKCL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdKCL.First()) + ' ' + TP.EdKCL."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEdKCC(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdKCC.Quantity.Editable()) +
            L(TP.EdKCC.Quantity.Enabled()) +
            L(TP.EdKCC."No.".Editable()) +
            L(TP.EdKCC.NoteField.Editable()) +
            L(TP.EdKCC.QtyTrue.Editable()) +
            L(TP.EdKCC.QtyEnTrue.Enabled()) +
            L(TP.EdKCC.Mark.Enabled()) +
            L(TP.EdKCC.Editable()) +
            L(TP.EdKCC.Enabled()) +
            L(TP.EdKCC.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEdKCC(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdKCC.First()) + ' ' + TP.EdKCC."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEdKSL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdKSL.Quantity.Editable()) +
            L(TP.EdKSL.Quantity.Enabled()) +
            L(TP.EdKSL."No.".Editable()) +
            L(TP.EdKSL.NoteField.Editable()) +
            L(TP.EdKSL.QtyTrue.Editable()) +
            L(TP.EdKSL.QtyEnTrue.Enabled()) +
            L(TP.EdKSL.Mark.Enabled()) +
            L(TP.EdKSL.Editable()) +
            L(TP.EdKSL.Enabled()) +
            L(TP.EdKSL.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEdKSL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdKSL.First()) + ' ' + TP.EdKSL."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEdKFL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdKFL.Quantity.Editable()) +
            L(TP.EdKFL.Quantity.Enabled()) +
            L(TP.EdKFL."No.".Editable()) +
            L(TP.EdKFL.NoteField.Editable()) +
            L(TP.EdKFL.QtyTrue.Editable()) +
            L(TP.EdKFL.QtyEnTrue.Enabled()) +
            L(TP.EdKFL.Mark.Enabled()) +
            L(TP.EdKFL.Editable()) +
            L(TP.EdKFL.Enabled()) +
            L(TP.EdKFL.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEdKFL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdKFL.First()) + ' ' + TP.EdKFL."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEdWXCL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdWXCL.Quantity.Editable()) +
            L(TP.EdWXCL.Quantity.Enabled()) +
            L(TP.EdWXCL."No.".Editable()) +
            L(TP.EdWXCL.NoteField.Editable()) +
            L(TP.EdWXCL.QtyTrue.Editable()) +
            L(TP.EdWXCL.QtyEnTrue.Enabled()) +
            L(TP.EdWXCL.Mark.Enabled()) +
            L(TP.EdWXCL.Editable()) +
            L(TP.EdWXCL.Enabled()) +
            L(TP.EdWXCL.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEdWXCL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdWXCL.First()) + ' ' + TP.EdWXCL."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEdWXCC(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdWXCC.Quantity.Editable()) +
            L(TP.EdWXCC.Quantity.Enabled()) +
            L(TP.EdWXCC."No.".Editable()) +
            L(TP.EdWXCC.NoteField.Editable()) +
            L(TP.EdWXCC.QtyTrue.Editable()) +
            L(TP.EdWXCC.QtyEnTrue.Enabled()) +
            L(TP.EdWXCC.Mark.Enabled()) +
            L(TP.EdWXCC.Editable()) +
            L(TP.EdWXCC.Enabled()) +
            L(TP.EdWXCC.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEdWXCC(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdWXCC.First()) + ' ' + TP.EdWXCC."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEdWXSL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdWXSL.Quantity.Editable()) +
            L(TP.EdWXSL.Quantity.Enabled()) +
            L(TP.EdWXSL."No.".Editable()) +
            L(TP.EdWXSL.NoteField.Editable()) +
            L(TP.EdWXSL.QtyTrue.Editable()) +
            L(TP.EdWXSL.QtyEnTrue.Enabled()) +
            L(TP.EdWXSL.Mark.Enabled()) +
            L(TP.EdWXSL.Editable()) +
            L(TP.EdWXSL.Enabled()) +
            L(TP.EdWXSL.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEdWXSL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdWXSL.First()) + ' ' + TP.EdWXSL."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEdWXFL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdWXFL.Quantity.Editable()) +
            L(TP.EdWXFL.Quantity.Enabled()) +
            L(TP.EdWXFL."No.".Editable()) +
            L(TP.EdWXFL.NoteField.Editable()) +
            L(TP.EdWXFL.QtyTrue.Editable()) +
            L(TP.EdWXFL.QtyEnTrue.Enabled()) +
            L(TP.EdWXFL.Mark.Enabled()) +
            L(TP.EdWXFL.Editable()) +
            L(TP.EdWXFL.Enabled()) +
            L(TP.EdWXFL.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEdWXFL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdWXFL.First()) + ' ' + TP.EdWXFL."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEdPCLT(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdPCLT.Quantity.Editable()) +
            L(TP.EdPCLT.Quantity.Enabled()) +
            L(TP.EdPCLT."No.".Editable()) +
            L(TP.EdPCLT.NoteField.Editable()) +
            L(TP.EdPCLT.QtyTrue.Editable()) +
            L(TP.EdPCLT.QtyEnTrue.Enabled()) +
            L(TP.EdPCLT.Mark.Enabled()) +
            L(TP.EdPCLT.Editable()) +
            L(TP.EdPCLT.Enabled()) +
            L(TP.EdPCLT.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEdPCLT(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdPCLT.First()) + ' ' + TP.EdPCLT."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEdPCCT(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdPCCT.Quantity.Editable()) +
            L(TP.EdPCCT.Quantity.Enabled()) +
            L(TP.EdPCCT."No.".Editable()) +
            L(TP.EdPCCT.NoteField.Editable()) +
            L(TP.EdPCCT.QtyTrue.Editable()) +
            L(TP.EdPCCT.QtyEnTrue.Enabled()) +
            L(TP.EdPCCT.Mark.Enabled()) +
            L(TP.EdPCCT.Editable()) +
            L(TP.EdPCCT.Enabled()) +
            L(TP.EdPCCT.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEdPCCT(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdPCCT.First()) + ' ' + TP.EdPCCT."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEdPCLE1(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdPCLE1.Quantity.Editable()) +
            L(TP.EdPCLE1.Quantity.Enabled()) +
            L(TP.EdPCLE1."No.".Editable()) +
            L(TP.EdPCLE1.NoteField.Editable()) +
            L(TP.EdPCLE1.QtyTrue.Editable()) +
            L(TP.EdPCLE1.QtyEnTrue.Enabled()) +
            L(TP.EdPCLE1.Mark.Enabled()) +
            L(TP.EdPCLE1.Editable()) +
            L(TP.EdPCLE1.Enabled()) +
            L(TP.EdPCLE1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEdPCLE1(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdPCLE1.First()) + ' ' + TP.EdPCLE1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEdPCLE0(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdPCLE0.Quantity.Editable()) +
            L(TP.EdPCLE0.Quantity.Enabled()) +
            L(TP.EdPCLE0."No.".Editable()) +
            L(TP.EdPCLE0.NoteField.Editable()) +
            L(TP.EdPCLE0.QtyTrue.Editable()) +
            L(TP.EdPCLE0.QtyEnTrue.Enabled()) +
            L(TP.EdPCLE0.Mark.Enabled()) +
            L(TP.EdPCLE0.Editable()) +
            L(TP.EdPCLE0.Enabled()) +
            L(TP.EdPCLE0.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEdPCLE0(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdPCLE0.First()) + ' ' + TP.EdPCLE0."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEdPCLD1(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdPCLD1.Quantity.Editable()) +
            L(TP.EdPCLD1.Quantity.Enabled()) +
            L(TP.EdPCLD1."No.".Editable()) +
            L(TP.EdPCLD1.NoteField.Editable()) +
            L(TP.EdPCLD1.QtyTrue.Editable()) +
            L(TP.EdPCLD1.QtyEnTrue.Enabled()) +
            L(TP.EdPCLD1.Mark.Enabled()) +
            L(TP.EdPCLD1.Editable()) +
            L(TP.EdPCLD1.Enabled()) +
            L(TP.EdPCLD1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEdPCLD1(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdPCLD1.First()) + ' ' + TP.EdPCLD1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEdPCLD0(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdPCLD0.Quantity.Editable()) +
            L(TP.EdPCLD0.Quantity.Enabled()) +
            L(TP.EdPCLD0."No.".Editable()) +
            L(TP.EdPCLD0.NoteField.Editable()) +
            L(TP.EdPCLD0.QtyTrue.Editable()) +
            L(TP.EdPCLD0.QtyEnTrue.Enabled()) +
            L(TP.EdPCLD0.Mark.Enabled()) +
            L(TP.EdPCLD0.Editable()) +
            L(TP.EdPCLD0.Enabled()) +
            L(TP.EdPCLD0.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEdPCLD0(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdPCLD0.First()) + ' ' + TP.EdPCLD0."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEdPSLT(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdPSLT.Quantity.Editable()) +
            L(TP.EdPSLT.Quantity.Enabled()) +
            L(TP.EdPSLT."No.".Editable()) +
            L(TP.EdPSLT.NoteField.Editable()) +
            L(TP.EdPSLT.QtyTrue.Editable()) +
            L(TP.EdPSLT.QtyEnTrue.Enabled()) +
            L(TP.EdPSLT.Mark.Enabled()) +
            L(TP.EdPSLT.Editable()) +
            L(TP.EdPSLT.Enabled()) +
            L(TP.EdPSLT.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEdPSLT(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdPSLT.First()) + ' ' + TP.EdPSLT."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEdPFLE1(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdPFLE1.Quantity.Editable()) +
            L(TP.EdPFLE1.Quantity.Enabled()) +
            L(TP.EdPFLE1."No.".Editable()) +
            L(TP.EdPFLE1.NoteField.Editable()) +
            L(TP.EdPFLE1.QtyTrue.Editable()) +
            L(TP.EdPFLE1.QtyEnTrue.Enabled()) +
            L(TP.EdPFLE1.Mark.Enabled()) +
            L(TP.EdPFLE1.Editable()) +
            L(TP.EdPFLE1.Enabled()) +
            L(TP.EdPFLE1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEdPFLE1(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdPFLE1.First()) + ' ' + TP.EdPFLE1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEdPFLE0(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdPFLE0.Quantity.Editable()) +
            L(TP.EdPFLE0.Quantity.Enabled()) +
            L(TP.EdPFLE0."No.".Editable()) +
            L(TP.EdPFLE0.NoteField.Editable()) +
            L(TP.EdPFLE0.QtyTrue.Editable()) +
            L(TP.EdPFLE0.QtyEnTrue.Enabled()) +
            L(TP.EdPFLE0.Mark.Enabled()) +
            L(TP.EdPFLE0.Editable()) +
            L(TP.EdPFLE0.Enabled()) +
            L(TP.EdPFLE0.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEdPFLE0(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdPFLE0.First()) + ' ' + TP.EdPFLE0."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEdPFLT(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdPFLT.Quantity.Editable()) +
            L(TP.EdPFLT.Quantity.Enabled()) +
            L(TP.EdPFLT."No.".Editable()) +
            L(TP.EdPFLT.NoteField.Editable()) +
            L(TP.EdPFLT.QtyTrue.Editable()) +
            L(TP.EdPFLT.QtyEnTrue.Enabled()) +
            L(TP.EdPFLT.Mark.Enabled()) +
            L(TP.EdPFLT.Editable()) +
            L(TP.EdPFLT.Enabled()) +
            L(TP.EdPFLT.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEdPFLT(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdPFLT.First()) + ' ' + TP.EdPFLT."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEdPSLE1(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdPSLE1.Quantity.Editable()) +
            L(TP.EdPSLE1.Quantity.Enabled()) +
            L(TP.EdPSLE1."No.".Editable()) +
            L(TP.EdPSLE1.NoteField.Editable()) +
            L(TP.EdPSLE1.QtyTrue.Editable()) +
            L(TP.EdPSLE1.QtyEnTrue.Enabled()) +
            L(TP.EdPSLE1.Mark.Enabled()) +
            L(TP.EdPSLE1.Editable()) +
            L(TP.EdPSLE1.Enabled()) +
            L(TP.EdPSLE1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEdPSLE1(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdPSLE1.First()) + ' ' + TP.EdPSLE1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEdPSLE0(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdPSLE0.Quantity.Editable()) +
            L(TP.EdPSLE0.Quantity.Enabled()) +
            L(TP.EdPSLE0."No.".Editable()) +
            L(TP.EdPSLE0.NoteField.Editable()) +
            L(TP.EdPSLE0.QtyTrue.Editable()) +
            L(TP.EdPSLE0.QtyEnTrue.Enabled()) +
            L(TP.EdPSLE0.Mark.Enabled()) +
            L(TP.EdPSLE0.Editable()) +
            L(TP.EdPSLE0.Enabled()) +
            L(TP.EdPSLE0.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEdPSLE0(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EdPSLE0.First()) + ' ' + TP.EdPSLE0."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEnLCL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnLCL.Quantity.Editable()) +
            L(TP.EnLCL.Quantity.Enabled()) +
            L(TP.EnLCL."No.".Editable()) +
            L(TP.EnLCL.NoteField.Editable()) +
            L(TP.EnLCL.QtyTrue.Editable()) +
            L(TP.EnLCL.QtyEnTrue.Enabled()) +
            L(TP.EnLCL.Mark.Enabled()) +
            L(TP.EnLCL.Editable()) +
            L(TP.EnLCL.Enabled()) +
            L(TP.EnLCL.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEnLCL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnLCL.First()) + ' ' + TP.EnLCL."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEnLFL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnLFL.Quantity.Editable()) +
            L(TP.EnLFL.Quantity.Enabled()) +
            L(TP.EnLFL."No.".Editable()) +
            L(TP.EnLFL.NoteField.Editable()) +
            L(TP.EnLFL.QtyTrue.Editable()) +
            L(TP.EnLFL.QtyEnTrue.Enabled()) +
            L(TP.EnLFL.Mark.Enabled()) +
            L(TP.EnLFL.Editable()) +
            L(TP.EnLFL.Enabled()) +
            L(TP.EnLFL.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEnLFL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnLFL.First()) + ' ' + TP.EnLFL."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEnXCL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnXCL.Quantity.Editable()) +
            L(TP.EnXCL.Quantity.Enabled()) +
            L(TP.EnXCL."No.".Editable()) +
            L(TP.EnXCL.NoteField.Editable()) +
            L(TP.EnXCL.QtyTrue.Editable()) +
            L(TP.EnXCL.QtyEnTrue.Enabled()) +
            L(TP.EnXCL.Mark.Enabled()) +
            L(TP.EnXCL.Editable()) +
            L(TP.EnXCL.Enabled()) +
            L(TP.EnXCL.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEnXCL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnXCL.First()) + ' ' + TP.EnXCL."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEnXCC(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnXCC.Quantity.Editable()) +
            L(TP.EnXCC.Quantity.Enabled()) +
            L(TP.EnXCC."No.".Editable()) +
            L(TP.EnXCC.NoteField.Editable()) +
            L(TP.EnXCC.QtyTrue.Editable()) +
            L(TP.EnXCC.QtyEnTrue.Enabled()) +
            L(TP.EnXCC.Mark.Enabled()) +
            L(TP.EnXCC.Editable()) +
            L(TP.EnXCC.Enabled()) +
            L(TP.EnXCC.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEnXCC(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnXCC.First()) + ' ' + TP.EnXCC."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEnXSL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnXSL.Quantity.Editable()) +
            L(TP.EnXSL.Quantity.Enabled()) +
            L(TP.EnXSL."No.".Editable()) +
            L(TP.EnXSL.NoteField.Editable()) +
            L(TP.EnXSL.QtyTrue.Editable()) +
            L(TP.EnXSL.QtyEnTrue.Enabled()) +
            L(TP.EnXSL.Mark.Enabled()) +
            L(TP.EnXSL.Editable()) +
            L(TP.EnXSL.Enabled()) +
            L(TP.EnXSL.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEnXSL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnXSL.First()) + ' ' + TP.EnXSL."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEnXFL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnXFL.Quantity.Editable()) +
            L(TP.EnXFL.Quantity.Enabled()) +
            L(TP.EnXFL."No.".Editable()) +
            L(TP.EnXFL.NoteField.Editable()) +
            L(TP.EnXFL.QtyTrue.Editable()) +
            L(TP.EnXFL.QtyEnTrue.Enabled()) +
            L(TP.EnXFL.Mark.Enabled()) +
            L(TP.EnXFL.Editable()) +
            L(TP.EnXFL.Enabled()) +
            L(TP.EnXFL.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEnXFL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnXFL.First()) + ' ' + TP.EnXFL."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEnNCL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnNCL.Quantity.Editable()) +
            L(TP.EnNCL.Quantity.Enabled()) +
            L(TP.EnNCL."No.".Editable()) +
            L(TP.EnNCL.NoteField.Editable()) +
            L(TP.EnNCL.QtyTrue.Editable()) +
            L(TP.EnNCL.QtyEnTrue.Enabled()) +
            L(TP.EnNCL.Mark.Enabled()) +
            L(TP.EnNCL.Editable()) +
            L(TP.EnNCL.Enabled()) +
            L(TP.EnNCL.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEnNCL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnNCL.First()) + ' ' + TP.EnNCL."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEnNCC(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnNCC.Quantity.Editable()) +
            L(TP.EnNCC.Quantity.Enabled()) +
            L(TP.EnNCC."No.".Editable()) +
            L(TP.EnNCC.NoteField.Editable()) +
            L(TP.EnNCC.QtyTrue.Editable()) +
            L(TP.EnNCC.QtyEnTrue.Enabled()) +
            L(TP.EnNCC.Mark.Enabled()) +
            L(TP.EnNCC.Editable()) +
            L(TP.EnNCC.Enabled()) +
            L(TP.EnNCC.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEnNCC(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnNCC.First()) + ' ' + TP.EnNCC."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEnNSL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnNSL.Quantity.Editable()) +
            L(TP.EnNSL.Quantity.Enabled()) +
            L(TP.EnNSL."No.".Editable()) +
            L(TP.EnNSL.NoteField.Editable()) +
            L(TP.EnNSL.QtyTrue.Editable()) +
            L(TP.EnNSL.QtyEnTrue.Enabled()) +
            L(TP.EnNSL.Mark.Enabled()) +
            L(TP.EnNSL.Editable()) +
            L(TP.EnNSL.Enabled()) +
            L(TP.EnNSL.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEnNSL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnNSL.First()) + ' ' + TP.EnNSL."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEnNFL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnNFL.Quantity.Editable()) +
            L(TP.EnNFL.Quantity.Enabled()) +
            L(TP.EnNFL."No.".Editable()) +
            L(TP.EnNFL.NoteField.Editable()) +
            L(TP.EnNFL.QtyTrue.Editable()) +
            L(TP.EnNFL.QtyEnTrue.Enabled()) +
            L(TP.EnNFL.Mark.Enabled()) +
            L(TP.EnNFL.Editable()) +
            L(TP.EnNFL.Enabled()) +
            L(TP.EnNFL.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEnNFL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnNFL.First()) + ' ' + TP.EnNFL."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEnWCL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnWCL.Quantity.Editable()) +
            L(TP.EnWCL.Quantity.Enabled()) +
            L(TP.EnWCL."No.".Editable()) +
            L(TP.EnWCL.NoteField.Editable()) +
            L(TP.EnWCL.QtyTrue.Editable()) +
            L(TP.EnWCL.QtyEnTrue.Enabled()) +
            L(TP.EnWCL.Mark.Enabled()) +
            L(TP.EnWCL.Editable()) +
            L(TP.EnWCL.Enabled()) +
            L(TP.EnWCL.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEnWCL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnWCL.First()) + ' ' + TP.EnWCL."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEnWCC(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnWCC.Quantity.Editable()) +
            L(TP.EnWCC.Quantity.Enabled()) +
            L(TP.EnWCC."No.".Editable()) +
            L(TP.EnWCC.NoteField.Editable()) +
            L(TP.EnWCC.QtyTrue.Editable()) +
            L(TP.EnWCC.QtyEnTrue.Enabled()) +
            L(TP.EnWCC.Mark.Enabled()) +
            L(TP.EnWCC.Editable()) +
            L(TP.EnWCC.Enabled()) +
            L(TP.EnWCC.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEnWCC(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnWCC.First()) + ' ' + TP.EnWCC."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEnWSL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnWSL.Quantity.Editable()) +
            L(TP.EnWSL.Quantity.Enabled()) +
            L(TP.EnWSL."No.".Editable()) +
            L(TP.EnWSL.NoteField.Editable()) +
            L(TP.EnWSL.QtyTrue.Editable()) +
            L(TP.EnWSL.QtyEnTrue.Enabled()) +
            L(TP.EnWSL.Mark.Enabled()) +
            L(TP.EnWSL.Editable()) +
            L(TP.EnWSL.Enabled()) +
            L(TP.EnWSL.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEnWSL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnWSL.First()) + ' ' + TP.EnWSL."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEnWFL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnWFL.Quantity.Editable()) +
            L(TP.EnWFL.Quantity.Enabled()) +
            L(TP.EnWFL."No.".Editable()) +
            L(TP.EnWFL.NoteField.Editable()) +
            L(TP.EnWFL.QtyTrue.Editable()) +
            L(TP.EnWFL.QtyEnTrue.Enabled()) +
            L(TP.EnWFL.Mark.Enabled()) +
            L(TP.EnWFL.Editable()) +
            L(TP.EnWFL.Enabled()) +
            L(TP.EnWFL.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEnWFL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnWFL.First()) + ' ' + TP.EnWFL."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEnWICL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnWICL.Quantity.Editable()) +
            L(TP.EnWICL.Quantity.Enabled()) +
            L(TP.EnWICL."No.".Editable()) +
            L(TP.EnWICL.NoteField.Editable()) +
            L(TP.EnWICL.QtyTrue.Editable()) +
            L(TP.EnWICL.QtyEnTrue.Enabled()) +
            L(TP.EnWICL.Mark.Enabled()) +
            L(TP.EnWICL.Editable()) +
            L(TP.EnWICL.Enabled()) +
            L(TP.EnWICL.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEnWICL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnWICL.First()) + ' ' + TP.EnWICL."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEnWICC(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnWICC.Quantity.Editable()) +
            L(TP.EnWICC.Quantity.Enabled()) +
            L(TP.EnWICC."No.".Editable()) +
            L(TP.EnWICC.NoteField.Editable()) +
            L(TP.EnWICC.QtyTrue.Editable()) +
            L(TP.EnWICC.QtyEnTrue.Enabled()) +
            L(TP.EnWICC.Mark.Enabled()) +
            L(TP.EnWICC.Editable()) +
            L(TP.EnWICC.Enabled()) +
            L(TP.EnWICC.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEnWICC(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnWICC.First()) + ' ' + TP.EnWICC."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEnWISL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnWISL.Quantity.Editable()) +
            L(TP.EnWISL.Quantity.Enabled()) +
            L(TP.EnWISL."No.".Editable()) +
            L(TP.EnWISL.NoteField.Editable()) +
            L(TP.EnWISL.QtyTrue.Editable()) +
            L(TP.EnWISL.QtyEnTrue.Enabled()) +
            L(TP.EnWISL.Mark.Enabled()) +
            L(TP.EnWISL.Editable()) +
            L(TP.EnWISL.Enabled()) +
            L(TP.EnWISL.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEnWISL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnWISL.First()) + ' ' + TP.EnWISL."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEnWIFL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnWIFL.Quantity.Editable()) +
            L(TP.EnWIFL.Quantity.Enabled()) +
            L(TP.EnWIFL."No.".Editable()) +
            L(TP.EnWIFL.NoteField.Editable()) +
            L(TP.EnWIFL.QtyTrue.Editable()) +
            L(TP.EnWIFL.QtyEnTrue.Enabled()) +
            L(TP.EnWIFL.Mark.Enabled()) +
            L(TP.EnWIFL.Editable()) +
            L(TP.EnWIFL.Enabled()) +
            L(TP.EnWIFL.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEnWIFL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnWIFL.First()) + ' ' + TP.EnWIFL."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEnKCL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnKCL.Quantity.Editable()) +
            L(TP.EnKCL.Quantity.Enabled()) +
            L(TP.EnKCL."No.".Editable()) +
            L(TP.EnKCL.NoteField.Editable()) +
            L(TP.EnKCL.QtyTrue.Editable()) +
            L(TP.EnKCL.QtyEnTrue.Enabled()) +
            L(TP.EnKCL.Mark.Enabled()) +
            L(TP.EnKCL.Editable()) +
            L(TP.EnKCL.Enabled()) +
            L(TP.EnKCL.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEnKCL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnKCL.First()) + ' ' + TP.EnKCL."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEnKCC(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnKCC.Quantity.Editable()) +
            L(TP.EnKCC.Quantity.Enabled()) +
            L(TP.EnKCC."No.".Editable()) +
            L(TP.EnKCC.NoteField.Editable()) +
            L(TP.EnKCC.QtyTrue.Editable()) +
            L(TP.EnKCC.QtyEnTrue.Enabled()) +
            L(TP.EnKCC.Mark.Enabled()) +
            L(TP.EnKCC.Editable()) +
            L(TP.EnKCC.Enabled()) +
            L(TP.EnKCC.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEnKCC(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnKCC.First()) + ' ' + TP.EnKCC."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEnKSL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnKSL.Quantity.Editable()) +
            L(TP.EnKSL.Quantity.Enabled()) +
            L(TP.EnKSL."No.".Editable()) +
            L(TP.EnKSL.NoteField.Editable()) +
            L(TP.EnKSL.QtyTrue.Editable()) +
            L(TP.EnKSL.QtyEnTrue.Enabled()) +
            L(TP.EnKSL.Mark.Enabled()) +
            L(TP.EnKSL.Editable()) +
            L(TP.EnKSL.Enabled()) +
            L(TP.EnKSL.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEnKSL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnKSL.First()) + ' ' + TP.EnKSL."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEnKFL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnKFL.Quantity.Editable()) +
            L(TP.EnKFL.Quantity.Enabled()) +
            L(TP.EnKFL."No.".Editable()) +
            L(TP.EnKFL.NoteField.Editable()) +
            L(TP.EnKFL.QtyTrue.Editable()) +
            L(TP.EnKFL.QtyEnTrue.Enabled()) +
            L(TP.EnKFL.Mark.Enabled()) +
            L(TP.EnKFL.Editable()) +
            L(TP.EnKFL.Enabled()) +
            L(TP.EnKFL.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEnKFL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnKFL.First()) + ' ' + TP.EnKFL."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEnWXCL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnWXCL.Quantity.Editable()) +
            L(TP.EnWXCL.Quantity.Enabled()) +
            L(TP.EnWXCL."No.".Editable()) +
            L(TP.EnWXCL.NoteField.Editable()) +
            L(TP.EnWXCL.QtyTrue.Editable()) +
            L(TP.EnWXCL.QtyEnTrue.Enabled()) +
            L(TP.EnWXCL.Mark.Enabled()) +
            L(TP.EnWXCL.Editable()) +
            L(TP.EnWXCL.Enabled()) +
            L(TP.EnWXCL.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEnWXCL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnWXCL.First()) + ' ' + TP.EnWXCL."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEnWXCC(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnWXCC.Quantity.Editable()) +
            L(TP.EnWXCC.Quantity.Enabled()) +
            L(TP.EnWXCC."No.".Editable()) +
            L(TP.EnWXCC.NoteField.Editable()) +
            L(TP.EnWXCC.QtyTrue.Editable()) +
            L(TP.EnWXCC.QtyEnTrue.Enabled()) +
            L(TP.EnWXCC.Mark.Enabled()) +
            L(TP.EnWXCC.Editable()) +
            L(TP.EnWXCC.Enabled()) +
            L(TP.EnWXCC.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEnWXCC(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnWXCC.First()) + ' ' + TP.EnWXCC."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEnWXSL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnWXSL.Quantity.Editable()) +
            L(TP.EnWXSL.Quantity.Enabled()) +
            L(TP.EnWXSL."No.".Editable()) +
            L(TP.EnWXSL.NoteField.Editable()) +
            L(TP.EnWXSL.QtyTrue.Editable()) +
            L(TP.EnWXSL.QtyEnTrue.Enabled()) +
            L(TP.EnWXSL.Mark.Enabled()) +
            L(TP.EnWXSL.Editable()) +
            L(TP.EnWXSL.Enabled()) +
            L(TP.EnWXSL.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEnWXSL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnWXSL.First()) + ' ' + TP.EnWXSL."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEnWXFL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnWXFL.Quantity.Editable()) +
            L(TP.EnWXFL.Quantity.Enabled()) +
            L(TP.EnWXFL."No.".Editable()) +
            L(TP.EnWXFL.NoteField.Editable()) +
            L(TP.EnWXFL.QtyTrue.Editable()) +
            L(TP.EnWXFL.QtyEnTrue.Enabled()) +
            L(TP.EnWXFL.Mark.Enabled()) +
            L(TP.EnWXFL.Editable()) +
            L(TP.EnWXFL.Enabled()) +
            L(TP.EnWXFL.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEnWXFL(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnWXFL.First()) + ' ' + TP.EnWXFL."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEnPCLT(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnPCLT.Quantity.Editable()) +
            L(TP.EnPCLT.Quantity.Enabled()) +
            L(TP.EnPCLT."No.".Editable()) +
            L(TP.EnPCLT.NoteField.Editable()) +
            L(TP.EnPCLT.QtyTrue.Editable()) +
            L(TP.EnPCLT.QtyEnTrue.Enabled()) +
            L(TP.EnPCLT.Mark.Enabled()) +
            L(TP.EnPCLT.Editable()) +
            L(TP.EnPCLT.Enabled()) +
            L(TP.EnPCLT.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEnPCLT(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnPCLT.First()) + ' ' + TP.EnPCLT."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEnPCCT(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnPCCT.Quantity.Editable()) +
            L(TP.EnPCCT.Quantity.Enabled()) +
            L(TP.EnPCCT."No.".Editable()) +
            L(TP.EnPCCT.NoteField.Editable()) +
            L(TP.EnPCCT.QtyTrue.Editable()) +
            L(TP.EnPCCT.QtyEnTrue.Enabled()) +
            L(TP.EnPCCT.Mark.Enabled()) +
            L(TP.EnPCCT.Editable()) +
            L(TP.EnPCCT.Enabled()) +
            L(TP.EnPCCT.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEnPCCT(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnPCCT.First()) + ' ' + TP.EnPCCT."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEnPCLE1(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnPCLE1.Quantity.Editable()) +
            L(TP.EnPCLE1.Quantity.Enabled()) +
            L(TP.EnPCLE1."No.".Editable()) +
            L(TP.EnPCLE1.NoteField.Editable()) +
            L(TP.EnPCLE1.QtyTrue.Editable()) +
            L(TP.EnPCLE1.QtyEnTrue.Enabled()) +
            L(TP.EnPCLE1.Mark.Enabled()) +
            L(TP.EnPCLE1.Editable()) +
            L(TP.EnPCLE1.Enabled()) +
            L(TP.EnPCLE1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEnPCLE1(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnPCLE1.First()) + ' ' + TP.EnPCLE1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEnPCLE0(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnPCLE0.Quantity.Editable()) +
            L(TP.EnPCLE0.Quantity.Enabled()) +
            L(TP.EnPCLE0."No.".Editable()) +
            L(TP.EnPCLE0.NoteField.Editable()) +
            L(TP.EnPCLE0.QtyTrue.Editable()) +
            L(TP.EnPCLE0.QtyEnTrue.Enabled()) +
            L(TP.EnPCLE0.Mark.Enabled()) +
            L(TP.EnPCLE0.Editable()) +
            L(TP.EnPCLE0.Enabled()) +
            L(TP.EnPCLE0.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEnPCLE0(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnPCLE0.First()) + ' ' + TP.EnPCLE0."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEnPCLD1(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnPCLD1.Quantity.Editable()) +
            L(TP.EnPCLD1.Quantity.Enabled()) +
            L(TP.EnPCLD1."No.".Editable()) +
            L(TP.EnPCLD1.NoteField.Editable()) +
            L(TP.EnPCLD1.QtyTrue.Editable()) +
            L(TP.EnPCLD1.QtyEnTrue.Enabled()) +
            L(TP.EnPCLD1.Mark.Enabled()) +
            L(TP.EnPCLD1.Editable()) +
            L(TP.EnPCLD1.Enabled()) +
            L(TP.EnPCLD1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEnPCLD1(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnPCLD1.First()) + ' ' + TP.EnPCLD1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEnPCLD0(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnPCLD0.Quantity.Editable()) +
            L(TP.EnPCLD0.Quantity.Enabled()) +
            L(TP.EnPCLD0."No.".Editable()) +
            L(TP.EnPCLD0.NoteField.Editable()) +
            L(TP.EnPCLD0.QtyTrue.Editable()) +
            L(TP.EnPCLD0.QtyEnTrue.Enabled()) +
            L(TP.EnPCLD0.Mark.Enabled()) +
            L(TP.EnPCLD0.Editable()) +
            L(TP.EnPCLD0.Enabled()) +
            L(TP.EnPCLD0.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEnPCLD0(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnPCLD0.First()) + ' ' + TP.EnPCLD0."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEnPSLT(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnPSLT.Quantity.Editable()) +
            L(TP.EnPSLT.Quantity.Enabled()) +
            L(TP.EnPSLT."No.".Editable()) +
            L(TP.EnPSLT.NoteField.Editable()) +
            L(TP.EnPSLT.QtyTrue.Editable()) +
            L(TP.EnPSLT.QtyEnTrue.Enabled()) +
            L(TP.EnPSLT.Mark.Enabled()) +
            L(TP.EnPSLT.Editable()) +
            L(TP.EnPSLT.Enabled()) +
            L(TP.EnPSLT.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEnPSLT(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnPSLT.First()) + ' ' + TP.EnPSLT."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEnPFLE1(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnPFLE1.Quantity.Editable()) +
            L(TP.EnPFLE1.Quantity.Enabled()) +
            L(TP.EnPFLE1."No.".Editable()) +
            L(TP.EnPFLE1.NoteField.Editable()) +
            L(TP.EnPFLE1.QtyTrue.Editable()) +
            L(TP.EnPFLE1.QtyEnTrue.Enabled()) +
            L(TP.EnPFLE1.Mark.Enabled()) +
            L(TP.EnPFLE1.Editable()) +
            L(TP.EnPFLE1.Enabled()) +
            L(TP.EnPFLE1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEnPFLE1(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnPFLE1.First()) + ' ' + TP.EnPFLE1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEnPFLE0(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnPFLE0.Quantity.Editable()) +
            L(TP.EnPFLE0.Quantity.Enabled()) +
            L(TP.EnPFLE0."No.".Editable()) +
            L(TP.EnPFLE0.NoteField.Editable()) +
            L(TP.EnPFLE0.QtyTrue.Editable()) +
            L(TP.EnPFLE0.QtyEnTrue.Enabled()) +
            L(TP.EnPFLE0.Mark.Enabled()) +
            L(TP.EnPFLE0.Editable()) +
            L(TP.EnPFLE0.Enabled()) +
            L(TP.EnPFLE0.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEnPFLE0(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnPFLE0.First()) + ' ' + TP.EnPFLE0."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEnPFLT(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnPFLT.Quantity.Editable()) +
            L(TP.EnPFLT.Quantity.Enabled()) +
            L(TP.EnPFLT."No.".Editable()) +
            L(TP.EnPFLT.NoteField.Editable()) +
            L(TP.EnPFLT.QtyTrue.Editable()) +
            L(TP.EnPFLT.QtyEnTrue.Enabled()) +
            L(TP.EnPFLT.Mark.Enabled()) +
            L(TP.EnPFLT.Editable()) +
            L(TP.EnPFLT.Enabled()) +
            L(TP.EnPFLT.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEnPFLT(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnPFLT.First()) + ' ' + TP.EnPFLT."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEnPSLE1(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnPSLE1.Quantity.Editable()) +
            L(TP.EnPSLE1.Quantity.Enabled()) +
            L(TP.EnPSLE1."No.".Editable()) +
            L(TP.EnPSLE1.NoteField.Editable()) +
            L(TP.EnPSLE1.QtyTrue.Editable()) +
            L(TP.EnPSLE1.QtyEnTrue.Enabled()) +
            L(TP.EnPSLE1.Mark.Enabled()) +
            L(TP.EnPSLE1.Editable()) +
            L(TP.EnPSLE1.Enabled()) +
            L(TP.EnPSLE1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEnPSLE1(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnPSLE1.First()) + ' ' + TP.EnPSLE1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCEnPSLE0(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnPSLE0.Quantity.Editable()) +
            L(TP.EnPSLE0.Quantity.Enabled()) +
            L(TP.EnPSLE0."No.".Editable()) +
            L(TP.EnPSLE0.NoteField.Editable()) +
            L(TP.EnPSLE0.QtyTrue.Editable()) +
            L(TP.EnPSLE0.QtyEnTrue.Enabled()) +
            L(TP.EnPSLE0.Mark.Enabled()) +
            L(TP.EnPSLE0.Editable()) +
            L(TP.EnPSLE0.Enabled()) +
            L(TP.EnPSLE0.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCEnPSLE0(var TP: TestPage "LT PGC Card")
    begin
        Row := L(TP.EnPSLE0.First()) + ' ' + TP.EnPSLE0."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadOCstEdL(var TP: TestPage "LT PGC Off")
    begin
        Row := L(TP.CstEdL.Quantity.Editable()) +
            L(TP.CstEdL.Quantity.Enabled()) +
            L(TP.CstEdL."No.".Editable()) +
            L(TP.CstEdL.NoteField.Editable()) +
            L(TP.CstEdL.QtyTrue.Editable()) +
            L(TP.CstEdL.QtyEnTrue.Enabled()) +
            L(TP.CstEdL.Mark.Enabled()) +
            L(TP.CstEdL.Editable()) +
            L(TP.CstEdL.Enabled()) +
            L(TP.CstEdL.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowOCstEdL(var TP: TestPage "LT PGC Off")
    begin
        Row := L(TP.CstEdL.First()) + ' ' + TP.CstEdL."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadOCstEdC(var TP: TestPage "LT PGC Off")
    begin
        Row := L(TP.CstEdC.Quantity.Editable()) +
            L(TP.CstEdC.Quantity.Enabled()) +
            L(TP.CstEdC."No.".Editable()) +
            L(TP.CstEdC.NoteField.Editable()) +
            L(TP.CstEdC.QtyTrue.Editable()) +
            L(TP.CstEdC.QtyEnTrue.Enabled()) +
            L(TP.CstEdC.Mark.Enabled()) +
            L(TP.CstEdC.Editable()) +
            L(TP.CstEdC.Enabled()) +
            L(TP.CstEdC.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowOCstEdC(var TP: TestPage "LT PGC Off")
    begin
        Row := L(TP.CstEdC.First()) + ' ' + TP.CstEdC."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadOCardEn(var TP: TestPage "LT PGC Off")
    begin
        Row := L(TP.CardEn.Quantity.Editable()) +
            L(TP.CardEn.Quantity.Enabled()) +
            L(TP.CardEn."No.".Editable()) +
            L(TP.CardEn.NoteField.Editable()) +
            L(TP.CardEn.QtyTrue.Editable()) +
            L(TP.CardEn.QtyEnTrue.Enabled()) +
            L(TP.CardEn.Mark.Enabled()) +
            L(TP.CardEn.Editable()) +
            L(TP.CardEn.Enabled()) +
            L(TP.CardEn.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowOCardEn(var TP: TestPage "LT PGC Off")
    begin
        Row := L(TP.CardEn.First()) + ' ' + TP.CardEn."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadOLinesEd(var TP: TestPage "LT PGC Off")
    begin
        Row := L(TP.LinesEd.Quantity.Editable()) +
            L(TP.LinesEd.Quantity.Enabled()) +
            L(TP.LinesEd."No.".Editable()) +
            L(TP.LinesEd.NoteField.Editable()) +
            L(TP.LinesEd.QtyTrue.Editable()) +
            L(TP.LinesEd.QtyEnTrue.Enabled()) +
            L(TP.LinesEd.Mark.Enabled()) +
            L(TP.LinesEd.Editable()) +
            L(TP.LinesEd.Enabled()) +
            L(TP.LinesEd.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowOLinesEd(var TP: TestPage "LT PGC Off")
    begin
        Row := L(TP.LinesEd.First()) + ' ' + TP.LinesEd."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadOXL1(var TP: TestPage "LT PGC Off")
    begin
        Row := L(TP.XL1.Quantity.Editable()) +
            L(TP.XL1.Quantity.Enabled()) +
            L(TP.XL1."No.".Editable()) +
            L(TP.XL1.NoteField.Editable()) +
            L(TP.XL1.QtyTrue.Editable()) +
            L(TP.XL1.QtyEnTrue.Enabled()) +
            L(TP.XL1.Mark.Enabled()) +
            L(TP.XL1.Editable()) +
            L(TP.XL1.Enabled()) +
            L(TP.XL1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowOXL1(var TP: TestPage "LT PGC Off")
    begin
        Row := L(TP.XL1.First()) + ' ' + TP.XL1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadOXL0(var TP: TestPage "LT PGC Off")
    begin
        Row := L(TP.XL0.Quantity.Editable()) +
            L(TP.XL0.Quantity.Enabled()) +
            L(TP.XL0."No.".Editable()) +
            L(TP.XL0.NoteField.Editable()) +
            L(TP.XL0.QtyTrue.Editable()) +
            L(TP.XL0.QtyEnTrue.Enabled()) +
            L(TP.XL0.Mark.Enabled()) +
            L(TP.XL0.Editable()) +
            L(TP.XL0.Enabled()) +
            L(TP.XL0.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowOXL0(var TP: TestPage "LT PGC Off")
    begin
        Row := L(TP.XL0.First()) + ' ' + TP.XL0."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadOXC1(var TP: TestPage "LT PGC Off")
    begin
        Row := L(TP.XC1.Quantity.Editable()) +
            L(TP.XC1.Quantity.Enabled()) +
            L(TP.XC1."No.".Editable()) +
            L(TP.XC1.NoteField.Editable()) +
            L(TP.XC1.QtyTrue.Editable()) +
            L(TP.XC1.QtyEnTrue.Enabled()) +
            L(TP.XC1.Mark.Enabled()) +
            L(TP.XC1.Editable()) +
            L(TP.XC1.Enabled()) +
            L(TP.XC1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowOXC1(var TP: TestPage "LT PGC Off")
    begin
        Row := L(TP.XC1.First()) + ' ' + TP.XC1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadOEnL1(var TP: TestPage "LT PGC Off")
    begin
        Row := L(TP.EnL1.Quantity.Editable()) +
            L(TP.EnL1.Quantity.Enabled()) +
            L(TP.EnL1."No.".Editable()) +
            L(TP.EnL1.NoteField.Editable()) +
            L(TP.EnL1.QtyTrue.Editable()) +
            L(TP.EnL1.QtyEnTrue.Enabled()) +
            L(TP.EnL1.Mark.Enabled()) +
            L(TP.EnL1.Editable()) +
            L(TP.EnL1.Enabled()) +
            L(TP.EnL1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowOEnL1(var TP: TestPage "LT PGC Off")
    begin
        Row := L(TP.EnL1.First()) + ' ' + TP.EnL1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadOEnL0(var TP: TestPage "LT PGC Off")
    begin
        Row := L(TP.EnL0.Quantity.Editable()) +
            L(TP.EnL0.Quantity.Enabled()) +
            L(TP.EnL0."No.".Editable()) +
            L(TP.EnL0.NoteField.Editable()) +
            L(TP.EnL0.QtyTrue.Editable()) +
            L(TP.EnL0.QtyEnTrue.Enabled()) +
            L(TP.EnL0.Mark.Enabled()) +
            L(TP.EnL0.Editable()) +
            L(TP.EnL0.Enabled()) +
            L(TP.EnL0.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowOEnL0(var TP: TestPage "LT PGC Off")
    begin
        Row := L(TP.EnL0.First()) + ' ' + TP.EnL0."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadOZEdL(var TP: TestPage "LT PGC Off")
    begin
        Row := L(TP.ZEdL.Quantity.Editable()) +
            L(TP.ZEdL.Quantity.Enabled()) +
            L(TP.ZEdL."No.".Editable()) +
            L(TP.ZEdL.NoteField.Editable()) +
            L(TP.ZEdL.QtyTrue.Editable()) +
            L(TP.ZEdL.QtyEnTrue.Enabled()) +
            L(TP.ZEdL.Mark.Enabled()) +
            L(TP.ZEdL.Editable()) +
            L(TP.ZEdL.Enabled()) +
            L(TP.ZEdL.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowOZEdL(var TP: TestPage "LT PGC Off")
    begin
        Row := L(TP.ZEdL.First()) + ' ' + TP.ZEdL."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadOZEdC(var TP: TestPage "LT PGC Off")
    begin
        Row := L(TP.ZEdC.Quantity.Editable()) +
            L(TP.ZEdC.Quantity.Enabled()) +
            L(TP.ZEdC."No.".Editable()) +
            L(TP.ZEdC.NoteField.Editable()) +
            L(TP.ZEdC.QtyTrue.Editable()) +
            L(TP.ZEdC.QtyEnTrue.Enabled()) +
            L(TP.ZEdC.Mark.Enabled()) +
            L(TP.ZEdC.Editable()) +
            L(TP.ZEdC.Enabled()) +
            L(TP.ZEdC.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowOZEdC(var TP: TestPage "LT PGC Off")
    begin
        Row := L(TP.ZEdC.First()) + ' ' + TP.ZEdC."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadOZXL1(var TP: TestPage "LT PGC Off")
    begin
        Row := L(TP.ZXL1.Quantity.Editable()) +
            L(TP.ZXL1.Quantity.Enabled()) +
            L(TP.ZXL1."No.".Editable()) +
            L(TP.ZXL1.NoteField.Editable()) +
            L(TP.ZXL1.QtyTrue.Editable()) +
            L(TP.ZXL1.QtyEnTrue.Enabled()) +
            L(TP.ZXL1.Mark.Enabled()) +
            L(TP.ZXL1.Editable()) +
            L(TP.ZXL1.Enabled()) +
            L(TP.ZXL1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowOZXL1(var TP: TestPage "LT PGC Off")
    begin
        Row := L(TP.ZXL1.First()) + ' ' + TP.ZXL1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadPLines(var TP: TestPage "LT PGC Off Plus")
    begin
        Row := L(TP.Lines.Quantity.Editable()) +
            L(TP.Lines.Quantity.Enabled()) +
            L(TP.Lines."No.".Editable()) +
            L(TP.Lines.NoteField.Editable()) +
            L(TP.Lines.QtyTrue.Editable()) +
            L(TP.Lines.QtyEnTrue.Enabled()) +
            L(TP.Lines.Mark.Enabled()) +
            L(TP.Lines.Editable()) +
            L(TP.Lines.Enabled()) +
            L(TP.Lines.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowPLines(var TP: TestPage "LT PGC Off Plus")
    begin
        Row := L(TP.Lines.First()) + ' ' + TP.Lines."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadPCardP(var TP: TestPage "LT PGC Off Plus")
    begin
        Row := L(TP.CardP.Quantity.Editable()) +
            L(TP.CardP.Quantity.Enabled()) +
            L(TP.CardP."No.".Editable()) +
            L(TP.CardP.NoteField.Editable()) +
            L(TP.CardP.QtyTrue.Editable()) +
            L(TP.CardP.QtyEnTrue.Enabled()) +
            L(TP.CardP.Mark.Enabled()) +
            L(TP.CardP.Editable()) +
            L(TP.CardP.Enabled()) +
            L(TP.CardP.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowPCardP(var TP: TestPage "LT PGC Off Plus")
    begin
        Row := L(TP.CardP.First()) + ' ' + TP.CardP."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadPLinesEd(var TP: TestPage "LT PGC Off Plus")
    begin
        Row := L(TP.LinesEd.Quantity.Editable()) +
            L(TP.LinesEd.Quantity.Enabled()) +
            L(TP.LinesEd."No.".Editable()) +
            L(TP.LinesEd.NoteField.Editable()) +
            L(TP.LinesEd.QtyTrue.Editable()) +
            L(TP.LinesEd.QtyEnTrue.Enabled()) +
            L(TP.LinesEd.Mark.Enabled()) +
            L(TP.LinesEd.Editable()) +
            L(TP.LinesEd.Enabled()) +
            L(TP.LinesEd.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowPLinesEd(var TP: TestPage "LT PGC Off Plus")
    begin
        Row := L(TP.LinesEd.First()) + ' ' + TP.LinesEd."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadRLines(var TP: TestPage "LT PGC Ro")
    begin
        Row := L(TP.Lines.Quantity.Editable()) +
            L(TP.Lines.Quantity.Enabled()) +
            L(TP.Lines."No.".Editable()) +
            L(TP.Lines.NoteField.Editable()) +
            L(TP.Lines.QtyTrue.Editable()) +
            L(TP.Lines.QtyEnTrue.Enabled()) +
            L(TP.Lines.Mark.Enabled()) +
            L(TP.Lines.Editable()) +
            L(TP.Lines.Enabled()) +
            L(TP.Lines.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowRLines(var TP: TestPage "LT PGC Ro")
    begin
        Row := L(TP.Lines.First()) + ' ' + TP.Lines."No.".Value();
    end;

    [Test]
    procedure Card_EdL_OpenEdit()
    // CLAIM: Editable() and Enabled() of the fields of parts under a group with a literal false (Editable) on a Card with a source table, after OpenEdit: EdLCL, EdLFL read NYNNNYYYYY. First() and No.: all parts 'Y L1'.
    var
        TP: TestPage "LT PGC Card";
    begin
        Initialize();
        TP.OpenEdit();
        if TryReadCEdLCL(TP) then
            Observer.Observe('EdLCL', Row)
        else
            Observer.ObserveError('EdLCL');
        if TryReadCEdLFL(TP) then
            Observer.Observe('EdLFL', Row)
        else
            Observer.ObserveError('EdLFL');
        if TryRowCEdLCL(TP) then
            Observer.Observe('EdLCL.row', Row)
        else
            Observer.ObserveError('EdLCL.row');
        if TryRowCEdLFL(TP) then
            Observer.Observe('EdLFL.row', Row)
        else
            Observer.ObserveError('EdLFL.row');
        TP.Close();
        Observer.Expect('EdLCL', 'NYNNNYYYYY');
        Observer.Expect('EdLFL', 'NYNNNYYYYY');
        Observer.Expect('EdLCL.row', 'Y L1');
        Observer.Expect('EdLFL.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_EdL_OpenView()
    // CLAIM: Editable() and Enabled() of the fields of parts under a group with a literal false (Editable) on a Card with a source table, after OpenView: EdLCL, EdLFL read NYNNNYYNYY. First() and No.: all parts 'Y L1'.
    var
        TP: TestPage "LT PGC Card";
    begin
        Initialize();
        TP.OpenView();
        if TryReadCEdLCL(TP) then
            Observer.Observe('EdLCL', Row)
        else
            Observer.ObserveError('EdLCL');
        if TryReadCEdLFL(TP) then
            Observer.Observe('EdLFL', Row)
        else
            Observer.ObserveError('EdLFL');
        if TryRowCEdLCL(TP) then
            Observer.Observe('EdLCL.row', Row)
        else
            Observer.ObserveError('EdLCL.row');
        if TryRowCEdLFL(TP) then
            Observer.Observe('EdLFL.row', Row)
        else
            Observer.ObserveError('EdLFL.row');
        TP.Close();
        Observer.Expect('EdLCL', 'NYNNNYYNYY');
        Observer.Expect('EdLFL', 'NYNNNYYNYY');
        Observer.Expect('EdLCL.row', 'Y L1');
        Observer.Expect('EdLFL.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_EdL_Run()
    // CLAIM: Editable() and Enabled() of the fields of parts under a group with a literal false (Editable) on a Card with a source table, after Page.Run without SetRecord: EdLCL, EdLFL read NYNNNYYYYY. First() and No.: all parts 'Y L1'.
    var
        TP: TestPage "LT PGC Card";
        HostPage: Page "LT PGC Card";
    begin
        Initialize();
        TP.Trap();
        HostPage.Run();
        if TryReadCEdLCL(TP) then
            Observer.Observe('EdLCL', Row)
        else
            Observer.ObserveError('EdLCL');
        if TryReadCEdLFL(TP) then
            Observer.Observe('EdLFL', Row)
        else
            Observer.ObserveError('EdLFL');
        if TryRowCEdLCL(TP) then
            Observer.Observe('EdLCL.row', Row)
        else
            Observer.ObserveError('EdLCL.row');
        if TryRowCEdLFL(TP) then
            Observer.Observe('EdLFL.row', Row)
        else
            Observer.ObserveError('EdLFL.row');
        TP.Close();
        Observer.Expect('EdLCL', 'NYNNNYYYYY');
        Observer.Expect('EdLFL', 'NYNNNYYYYY');
        Observer.Expect('EdLCL.row', 'Y L1');
        Observer.Expect('EdLFL.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_EdX_OpenEdit()
    // CLAIM: Editable() and Enabled() of the fields of parts under a group whose expression is false (Editable) on a Card with a source table, after OpenEdit: EdXCL, EdXCC, EdXSL, EdXFL read NYNNNYYYYY. First() and No.: all parts 'Y L1'.
    var
        TP: TestPage "LT PGC Card";
    begin
        Initialize();
        TP.OpenEdit();
        if TryReadCEdXCL(TP) then
            Observer.Observe('EdXCL', Row)
        else
            Observer.ObserveError('EdXCL');
        if TryReadCEdXCC(TP) then
            Observer.Observe('EdXCC', Row)
        else
            Observer.ObserveError('EdXCC');
        if TryReadCEdXSL(TP) then
            Observer.Observe('EdXSL', Row)
        else
            Observer.ObserveError('EdXSL');
        if TryReadCEdXFL(TP) then
            Observer.Observe('EdXFL', Row)
        else
            Observer.ObserveError('EdXFL');
        if TryRowCEdXCL(TP) then
            Observer.Observe('EdXCL.row', Row)
        else
            Observer.ObserveError('EdXCL.row');
        if TryRowCEdXCC(TP) then
            Observer.Observe('EdXCC.row', Row)
        else
            Observer.ObserveError('EdXCC.row');
        if TryRowCEdXSL(TP) then
            Observer.Observe('EdXSL.row', Row)
        else
            Observer.ObserveError('EdXSL.row');
        if TryRowCEdXFL(TP) then
            Observer.Observe('EdXFL.row', Row)
        else
            Observer.ObserveError('EdXFL.row');
        TP.Close();
        Observer.Expect('EdXCL', 'NYNNNYYYYY');
        Observer.Expect('EdXCC', 'NYNNNYYYYY');
        Observer.Expect('EdXSL', 'NYNNNYYYYY');
        Observer.Expect('EdXFL', 'NYNNNYYYYY');
        Observer.Expect('EdXCL.row', 'Y L1');
        Observer.Expect('EdXCC.row', 'Y L1');
        Observer.Expect('EdXSL.row', 'Y L1');
        Observer.Expect('EdXFL.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_EdX_OpenView()
    // CLAIM: Editable() and Enabled() of the fields of parts under a group whose expression is false (Editable) on a Card with a source table, after OpenView: EdXCL, EdXCC, EdXSL, EdXFL read NYNNNYYNYY. First() and No.: all parts 'Y L1'.
    var
        TP: TestPage "LT PGC Card";
    begin
        Initialize();
        TP.OpenView();
        if TryReadCEdXCL(TP) then
            Observer.Observe('EdXCL', Row)
        else
            Observer.ObserveError('EdXCL');
        if TryReadCEdXCC(TP) then
            Observer.Observe('EdXCC', Row)
        else
            Observer.ObserveError('EdXCC');
        if TryReadCEdXSL(TP) then
            Observer.Observe('EdXSL', Row)
        else
            Observer.ObserveError('EdXSL');
        if TryReadCEdXFL(TP) then
            Observer.Observe('EdXFL', Row)
        else
            Observer.ObserveError('EdXFL');
        if TryRowCEdXCL(TP) then
            Observer.Observe('EdXCL.row', Row)
        else
            Observer.ObserveError('EdXCL.row');
        if TryRowCEdXCC(TP) then
            Observer.Observe('EdXCC.row', Row)
        else
            Observer.ObserveError('EdXCC.row');
        if TryRowCEdXSL(TP) then
            Observer.Observe('EdXSL.row', Row)
        else
            Observer.ObserveError('EdXSL.row');
        if TryRowCEdXFL(TP) then
            Observer.Observe('EdXFL.row', Row)
        else
            Observer.ObserveError('EdXFL.row');
        TP.Close();
        Observer.Expect('EdXCL', 'NYNNNYYNYY');
        Observer.Expect('EdXCC', 'NYNNNYYNYY');
        Observer.Expect('EdXSL', 'NYNNNYYNYY');
        Observer.Expect('EdXFL', 'NYNNNYYNYY');
        Observer.Expect('EdXCL.row', 'Y L1');
        Observer.Expect('EdXCC.row', 'Y L1');
        Observer.Expect('EdXSL.row', 'Y L1');
        Observer.Expect('EdXFL.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_EdN_OpenEdit()
    // CLAIM: Editable() and Enabled() of the fields of parts in a group that says true inside one that says false (Editable) on a Card with a source table, after OpenEdit: EdNCL, EdNCC, EdNSL, EdNFL read NYNNNYYYYY. First() and No.: all parts 'Y L1'.
    var
        TP: TestPage "LT PGC Card";
    begin
        Initialize();
        TP.OpenEdit();
        if TryReadCEdNCL(TP) then
            Observer.Observe('EdNCL', Row)
        else
            Observer.ObserveError('EdNCL');
        if TryReadCEdNCC(TP) then
            Observer.Observe('EdNCC', Row)
        else
            Observer.ObserveError('EdNCC');
        if TryReadCEdNSL(TP) then
            Observer.Observe('EdNSL', Row)
        else
            Observer.ObserveError('EdNSL');
        if TryReadCEdNFL(TP) then
            Observer.Observe('EdNFL', Row)
        else
            Observer.ObserveError('EdNFL');
        if TryRowCEdNCL(TP) then
            Observer.Observe('EdNCL.row', Row)
        else
            Observer.ObserveError('EdNCL.row');
        if TryRowCEdNCC(TP) then
            Observer.Observe('EdNCC.row', Row)
        else
            Observer.ObserveError('EdNCC.row');
        if TryRowCEdNSL(TP) then
            Observer.Observe('EdNSL.row', Row)
        else
            Observer.ObserveError('EdNSL.row');
        if TryRowCEdNFL(TP) then
            Observer.Observe('EdNFL.row', Row)
        else
            Observer.ObserveError('EdNFL.row');
        TP.Close();
        Observer.Expect('EdNCL', 'NYNNNYYYYY');
        Observer.Expect('EdNCC', 'NYNNNYYYYY');
        Observer.Expect('EdNSL', 'NYNNNYYYYY');
        Observer.Expect('EdNFL', 'NYNNNYYYYY');
        Observer.Expect('EdNCL.row', 'Y L1');
        Observer.Expect('EdNCC.row', 'Y L1');
        Observer.Expect('EdNSL.row', 'Y L1');
        Observer.Expect('EdNFL.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_EdN_OpenView()
    // CLAIM: Editable() and Enabled() of the fields of parts in a group that says true inside one that says false (Editable) on a Card with a source table, after OpenView: EdNCL, EdNCC, EdNSL, EdNFL read NYNNNYYNYY. First() and No.: all parts 'Y L1'.
    var
        TP: TestPage "LT PGC Card";
    begin
        Initialize();
        TP.OpenView();
        if TryReadCEdNCL(TP) then
            Observer.Observe('EdNCL', Row)
        else
            Observer.ObserveError('EdNCL');
        if TryReadCEdNCC(TP) then
            Observer.Observe('EdNCC', Row)
        else
            Observer.ObserveError('EdNCC');
        if TryReadCEdNSL(TP) then
            Observer.Observe('EdNSL', Row)
        else
            Observer.ObserveError('EdNSL');
        if TryReadCEdNFL(TP) then
            Observer.Observe('EdNFL', Row)
        else
            Observer.ObserveError('EdNFL');
        if TryRowCEdNCL(TP) then
            Observer.Observe('EdNCL.row', Row)
        else
            Observer.ObserveError('EdNCL.row');
        if TryRowCEdNCC(TP) then
            Observer.Observe('EdNCC.row', Row)
        else
            Observer.ObserveError('EdNCC.row');
        if TryRowCEdNSL(TP) then
            Observer.Observe('EdNSL.row', Row)
        else
            Observer.ObserveError('EdNSL.row');
        if TryRowCEdNFL(TP) then
            Observer.Observe('EdNFL.row', Row)
        else
            Observer.ObserveError('EdNFL.row');
        TP.Close();
        Observer.Expect('EdNCL', 'NYNNNYYNYY');
        Observer.Expect('EdNCC', 'NYNNNYYNYY');
        Observer.Expect('EdNSL', 'NYNNNYYNYY');
        Observer.Expect('EdNFL', 'NYNNNYYNYY');
        Observer.Expect('EdNCL.row', 'Y L1');
        Observer.Expect('EdNCC.row', 'Y L1');
        Observer.Expect('EdNSL.row', 'Y L1');
        Observer.Expect('EdNFL.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_EdW_OpenEdit()
    // CLAIM: Editable() and Enabled() of the fields of parts in a group that says false inside a group without the property (Editable) on a Card with a source table, after OpenEdit: EdWCL, EdWCC, EdWSL, EdWFL read NYNNNYYYYY. First() and No.: all parts 'Y L1'.
    var
        TP: TestPage "LT PGC Card";
    begin
        Initialize();
        TP.OpenEdit();
        if TryReadCEdWCL(TP) then
            Observer.Observe('EdWCL', Row)
        else
            Observer.ObserveError('EdWCL');
        if TryReadCEdWCC(TP) then
            Observer.Observe('EdWCC', Row)
        else
            Observer.ObserveError('EdWCC');
        if TryReadCEdWSL(TP) then
            Observer.Observe('EdWSL', Row)
        else
            Observer.ObserveError('EdWSL');
        if TryReadCEdWFL(TP) then
            Observer.Observe('EdWFL', Row)
        else
            Observer.ObserveError('EdWFL');
        if TryRowCEdWCL(TP) then
            Observer.Observe('EdWCL.row', Row)
        else
            Observer.ObserveError('EdWCL.row');
        if TryRowCEdWCC(TP) then
            Observer.Observe('EdWCC.row', Row)
        else
            Observer.ObserveError('EdWCC.row');
        if TryRowCEdWSL(TP) then
            Observer.Observe('EdWSL.row', Row)
        else
            Observer.ObserveError('EdWSL.row');
        if TryRowCEdWFL(TP) then
            Observer.Observe('EdWFL.row', Row)
        else
            Observer.ObserveError('EdWFL.row');
        TP.Close();
        Observer.Expect('EdWCL', 'NYNNNYYYYY');
        Observer.Expect('EdWCC', 'NYNNNYYYYY');
        Observer.Expect('EdWSL', 'NYNNNYYYYY');
        Observer.Expect('EdWFL', 'NYNNNYYYYY');
        Observer.Expect('EdWCL.row', 'Y L1');
        Observer.Expect('EdWCC.row', 'Y L1');
        Observer.Expect('EdWSL.row', 'Y L1');
        Observer.Expect('EdWFL.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_EdW_OpenView()
    // CLAIM: Editable() and Enabled() of the fields of parts in a group that says false inside a group without the property (Editable) on a Card with a source table, after OpenView: EdWCL, EdWCC, EdWSL, EdWFL read NYNNNYYNYY. First() and No.: all parts 'Y L1'.
    var
        TP: TestPage "LT PGC Card";
    begin
        Initialize();
        TP.OpenView();
        if TryReadCEdWCL(TP) then
            Observer.Observe('EdWCL', Row)
        else
            Observer.ObserveError('EdWCL');
        if TryReadCEdWCC(TP) then
            Observer.Observe('EdWCC', Row)
        else
            Observer.ObserveError('EdWCC');
        if TryReadCEdWSL(TP) then
            Observer.Observe('EdWSL', Row)
        else
            Observer.ObserveError('EdWSL');
        if TryReadCEdWFL(TP) then
            Observer.Observe('EdWFL', Row)
        else
            Observer.ObserveError('EdWFL');
        if TryRowCEdWCL(TP) then
            Observer.Observe('EdWCL.row', Row)
        else
            Observer.ObserveError('EdWCL.row');
        if TryRowCEdWCC(TP) then
            Observer.Observe('EdWCC.row', Row)
        else
            Observer.ObserveError('EdWCC.row');
        if TryRowCEdWSL(TP) then
            Observer.Observe('EdWSL.row', Row)
        else
            Observer.ObserveError('EdWSL.row');
        if TryRowCEdWFL(TP) then
            Observer.Observe('EdWFL.row', Row)
        else
            Observer.ObserveError('EdWFL.row');
        TP.Close();
        Observer.Expect('EdWCL', 'NYNNNYYNYY');
        Observer.Expect('EdWCC', 'NYNNNYYNYY');
        Observer.Expect('EdWSL', 'NYNNNYYNYY');
        Observer.Expect('EdWFL', 'NYNNNYYNYY');
        Observer.Expect('EdWCL.row', 'Y L1');
        Observer.Expect('EdWCC.row', 'Y L1');
        Observer.Expect('EdWSL.row', 'Y L1');
        Observer.Expect('EdWFL.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_EdWI_OpenEdit()
    // CLAIM: Editable() and Enabled() of the fields of parts in a group without the property inside one that says false (Editable) on a Card with a source table, after OpenEdit: EdWICL, EdWICC, EdWISL, EdWIFL read NYNNNYYYYY. First() and No.: all parts 'Y L1'.
    var
        TP: TestPage "LT PGC Card";
    begin
        Initialize();
        TP.OpenEdit();
        if TryReadCEdWICL(TP) then
            Observer.Observe('EdWICL', Row)
        else
            Observer.ObserveError('EdWICL');
        if TryReadCEdWICC(TP) then
            Observer.Observe('EdWICC', Row)
        else
            Observer.ObserveError('EdWICC');
        if TryReadCEdWISL(TP) then
            Observer.Observe('EdWISL', Row)
        else
            Observer.ObserveError('EdWISL');
        if TryReadCEdWIFL(TP) then
            Observer.Observe('EdWIFL', Row)
        else
            Observer.ObserveError('EdWIFL');
        if TryRowCEdWICL(TP) then
            Observer.Observe('EdWICL.row', Row)
        else
            Observer.ObserveError('EdWICL.row');
        if TryRowCEdWICC(TP) then
            Observer.Observe('EdWICC.row', Row)
        else
            Observer.ObserveError('EdWICC.row');
        if TryRowCEdWISL(TP) then
            Observer.Observe('EdWISL.row', Row)
        else
            Observer.ObserveError('EdWISL.row');
        if TryRowCEdWIFL(TP) then
            Observer.Observe('EdWIFL.row', Row)
        else
            Observer.ObserveError('EdWIFL.row');
        TP.Close();
        Observer.Expect('EdWICL', 'NYNNNYYYYY');
        Observer.Expect('EdWICC', 'NYNNNYYYYY');
        Observer.Expect('EdWISL', 'NYNNNYYYYY');
        Observer.Expect('EdWIFL', 'NYNNNYYYYY');
        Observer.Expect('EdWICL.row', 'Y L1');
        Observer.Expect('EdWICC.row', 'Y L1');
        Observer.Expect('EdWISL.row', 'Y L1');
        Observer.Expect('EdWIFL.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_EdWI_OpenView()
    // CLAIM: Editable() and Enabled() of the fields of parts in a group without the property inside one that says false (Editable) on a Card with a source table, after OpenView: EdWICL, EdWICC, EdWISL, EdWIFL read NYNNNYYNYY. First() and No.: all parts 'Y L1'.
    var
        TP: TestPage "LT PGC Card";
    begin
        Initialize();
        TP.OpenView();
        if TryReadCEdWICL(TP) then
            Observer.Observe('EdWICL', Row)
        else
            Observer.ObserveError('EdWICL');
        if TryReadCEdWICC(TP) then
            Observer.Observe('EdWICC', Row)
        else
            Observer.ObserveError('EdWICC');
        if TryReadCEdWISL(TP) then
            Observer.Observe('EdWISL', Row)
        else
            Observer.ObserveError('EdWISL');
        if TryReadCEdWIFL(TP) then
            Observer.Observe('EdWIFL', Row)
        else
            Observer.ObserveError('EdWIFL');
        if TryRowCEdWICL(TP) then
            Observer.Observe('EdWICL.row', Row)
        else
            Observer.ObserveError('EdWICL.row');
        if TryRowCEdWICC(TP) then
            Observer.Observe('EdWICC.row', Row)
        else
            Observer.ObserveError('EdWICC.row');
        if TryRowCEdWISL(TP) then
            Observer.Observe('EdWISL.row', Row)
        else
            Observer.ObserveError('EdWISL.row');
        if TryRowCEdWIFL(TP) then
            Observer.Observe('EdWIFL.row', Row)
        else
            Observer.ObserveError('EdWIFL.row');
        TP.Close();
        Observer.Expect('EdWICL', 'NYNNNYYNYY');
        Observer.Expect('EdWICC', 'NYNNNYYNYY');
        Observer.Expect('EdWISL', 'NYNNNYYNYY');
        Observer.Expect('EdWIFL', 'NYNNNYYNYY');
        Observer.Expect('EdWICL.row', 'Y L1');
        Observer.Expect('EdWICC.row', 'Y L1');
        Observer.Expect('EdWISL.row', 'Y L1');
        Observer.Expect('EdWIFL.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_EdK_OpenEdit()
    // CLAIM: Editable() and Enabled() of the fields of parts in two groups that both say false (Editable) on a Card with a source table, after OpenEdit: EdKCL, EdKCC, EdKSL, EdKFL read NYNNNYYYYY. First() and No.: all parts 'Y L1'.
    var
        TP: TestPage "LT PGC Card";
    begin
        Initialize();
        TP.OpenEdit();
        if TryReadCEdKCL(TP) then
            Observer.Observe('EdKCL', Row)
        else
            Observer.ObserveError('EdKCL');
        if TryReadCEdKCC(TP) then
            Observer.Observe('EdKCC', Row)
        else
            Observer.ObserveError('EdKCC');
        if TryReadCEdKSL(TP) then
            Observer.Observe('EdKSL', Row)
        else
            Observer.ObserveError('EdKSL');
        if TryReadCEdKFL(TP) then
            Observer.Observe('EdKFL', Row)
        else
            Observer.ObserveError('EdKFL');
        if TryRowCEdKCL(TP) then
            Observer.Observe('EdKCL.row', Row)
        else
            Observer.ObserveError('EdKCL.row');
        if TryRowCEdKCC(TP) then
            Observer.Observe('EdKCC.row', Row)
        else
            Observer.ObserveError('EdKCC.row');
        if TryRowCEdKSL(TP) then
            Observer.Observe('EdKSL.row', Row)
        else
            Observer.ObserveError('EdKSL.row');
        if TryRowCEdKFL(TP) then
            Observer.Observe('EdKFL.row', Row)
        else
            Observer.ObserveError('EdKFL.row');
        TP.Close();
        Observer.Expect('EdKCL', 'NYNNNYYYYY');
        Observer.Expect('EdKCC', 'NYNNNYYYYY');
        Observer.Expect('EdKSL', 'NYNNNYYYYY');
        Observer.Expect('EdKFL', 'NYNNNYYYYY');
        Observer.Expect('EdKCL.row', 'Y L1');
        Observer.Expect('EdKCC.row', 'Y L1');
        Observer.Expect('EdKSL.row', 'Y L1');
        Observer.Expect('EdKFL.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_EdK_OpenView()
    // CLAIM: Editable() and Enabled() of the fields of parts in two groups that both say false (Editable) on a Card with a source table, after OpenView: EdKCL, EdKCC, EdKSL, EdKFL read NYNNNYYNYY. First() and No.: all parts 'Y L1'.
    var
        TP: TestPage "LT PGC Card";
    begin
        Initialize();
        TP.OpenView();
        if TryReadCEdKCL(TP) then
            Observer.Observe('EdKCL', Row)
        else
            Observer.ObserveError('EdKCL');
        if TryReadCEdKCC(TP) then
            Observer.Observe('EdKCC', Row)
        else
            Observer.ObserveError('EdKCC');
        if TryReadCEdKSL(TP) then
            Observer.Observe('EdKSL', Row)
        else
            Observer.ObserveError('EdKSL');
        if TryReadCEdKFL(TP) then
            Observer.Observe('EdKFL', Row)
        else
            Observer.ObserveError('EdKFL');
        if TryRowCEdKCL(TP) then
            Observer.Observe('EdKCL.row', Row)
        else
            Observer.ObserveError('EdKCL.row');
        if TryRowCEdKCC(TP) then
            Observer.Observe('EdKCC.row', Row)
        else
            Observer.ObserveError('EdKCC.row');
        if TryRowCEdKSL(TP) then
            Observer.Observe('EdKSL.row', Row)
        else
            Observer.ObserveError('EdKSL.row');
        if TryRowCEdKFL(TP) then
            Observer.Observe('EdKFL.row', Row)
        else
            Observer.ObserveError('EdKFL.row');
        TP.Close();
        Observer.Expect('EdKCL', 'NYNNNYYNYY');
        Observer.Expect('EdKCC', 'NYNNNYYNYY');
        Observer.Expect('EdKSL', 'NYNNNYYNYY');
        Observer.Expect('EdKFL', 'NYNNNYYNYY');
        Observer.Expect('EdKCL.row', 'Y L1');
        Observer.Expect('EdKCC.row', 'Y L1');
        Observer.Expect('EdKSL.row', 'Y L1');
        Observer.Expect('EdKFL.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_EdWX_OpenEdit()
    // CLAIM: Editable() and Enabled() of the fields of parts in a group whose expression is false inside a group without the property (Editable) on a Card with a source table, after OpenEdit: EdWXCL, EdWXCC, EdWXSL, EdWXFL read NYNNNYYYYY. First() and No.: all parts 'Y L1'.
    var
        TP: TestPage "LT PGC Card";
    begin
        Initialize();
        TP.OpenEdit();
        if TryReadCEdWXCL(TP) then
            Observer.Observe('EdWXCL', Row)
        else
            Observer.ObserveError('EdWXCL');
        if TryReadCEdWXCC(TP) then
            Observer.Observe('EdWXCC', Row)
        else
            Observer.ObserveError('EdWXCC');
        if TryReadCEdWXSL(TP) then
            Observer.Observe('EdWXSL', Row)
        else
            Observer.ObserveError('EdWXSL');
        if TryReadCEdWXFL(TP) then
            Observer.Observe('EdWXFL', Row)
        else
            Observer.ObserveError('EdWXFL');
        if TryRowCEdWXCL(TP) then
            Observer.Observe('EdWXCL.row', Row)
        else
            Observer.ObserveError('EdWXCL.row');
        if TryRowCEdWXCC(TP) then
            Observer.Observe('EdWXCC.row', Row)
        else
            Observer.ObserveError('EdWXCC.row');
        if TryRowCEdWXSL(TP) then
            Observer.Observe('EdWXSL.row', Row)
        else
            Observer.ObserveError('EdWXSL.row');
        if TryRowCEdWXFL(TP) then
            Observer.Observe('EdWXFL.row', Row)
        else
            Observer.ObserveError('EdWXFL.row');
        TP.Close();
        Observer.Expect('EdWXCL', 'NYNNNYYYYY');
        Observer.Expect('EdWXCC', 'NYNNNYYYYY');
        Observer.Expect('EdWXSL', 'NYNNNYYYYY');
        Observer.Expect('EdWXFL', 'NYNNNYYYYY');
        Observer.Expect('EdWXCL.row', 'Y L1');
        Observer.Expect('EdWXCC.row', 'Y L1');
        Observer.Expect('EdWXSL.row', 'Y L1');
        Observer.Expect('EdWXFL.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_EdWX_OpenView()
    // CLAIM: Editable() and Enabled() of the fields of parts in a group whose expression is false inside a group without the property (Editable) on a Card with a source table, after OpenView: EdWXCL, EdWXCC, EdWXSL, EdWXFL read NYNNNYYNYY. First() and No.: all parts 'Y L1'.
    var
        TP: TestPage "LT PGC Card";
    begin
        Initialize();
        TP.OpenView();
        if TryReadCEdWXCL(TP) then
            Observer.Observe('EdWXCL', Row)
        else
            Observer.ObserveError('EdWXCL');
        if TryReadCEdWXCC(TP) then
            Observer.Observe('EdWXCC', Row)
        else
            Observer.ObserveError('EdWXCC');
        if TryReadCEdWXSL(TP) then
            Observer.Observe('EdWXSL', Row)
        else
            Observer.ObserveError('EdWXSL');
        if TryReadCEdWXFL(TP) then
            Observer.Observe('EdWXFL', Row)
        else
            Observer.ObserveError('EdWXFL');
        if TryRowCEdWXCL(TP) then
            Observer.Observe('EdWXCL.row', Row)
        else
            Observer.ObserveError('EdWXCL.row');
        if TryRowCEdWXCC(TP) then
            Observer.Observe('EdWXCC.row', Row)
        else
            Observer.ObserveError('EdWXCC.row');
        if TryRowCEdWXSL(TP) then
            Observer.Observe('EdWXSL.row', Row)
        else
            Observer.ObserveError('EdWXSL.row');
        if TryRowCEdWXFL(TP) then
            Observer.Observe('EdWXFL.row', Row)
        else
            Observer.ObserveError('EdWXFL.row');
        TP.Close();
        Observer.Expect('EdWXCL', 'NYNNNYYNYY');
        Observer.Expect('EdWXCC', 'NYNNNYYNYY');
        Observer.Expect('EdWXSL', 'NYNNNYYNYY');
        Observer.Expect('EdWXFL', 'NYNNNYYNYY');
        Observer.Expect('EdWXCL.row', 'Y L1');
        Observer.Expect('EdWXCC.row', 'Y L1');
        Observer.Expect('EdWXSL.row', 'Y L1');
        Observer.Expect('EdWXFL.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_EdP_OpenEdit()
    // CLAIM: Editable() and Enabled() of the fields of parts whose part controls say Editable or Enabled, under a group with a literal false (Editable) on a Card with a source table, after OpenEdit: EdPCLT, EdPCCT, EdPCLE1, EdPCLD1, EdPCLD0, EdPSLT, EdPFLE1, EdPFLT, EdPSLE1 read NYNNNYYYYY; EdPCLE0, EdPFLE0, EdPSLE0 read NNNNNNYYNN. First() and No.: all parts 'Y L1'.
    var
        TP: TestPage "LT PGC Card";
    begin
        Initialize();
        TP.OpenEdit();
        if TryReadCEdPCLT(TP) then
            Observer.Observe('EdPCLT', Row)
        else
            Observer.ObserveError('EdPCLT');
        if TryReadCEdPCCT(TP) then
            Observer.Observe('EdPCCT', Row)
        else
            Observer.ObserveError('EdPCCT');
        if TryReadCEdPCLE1(TP) then
            Observer.Observe('EdPCLE1', Row)
        else
            Observer.ObserveError('EdPCLE1');
        if TryReadCEdPCLE0(TP) then
            Observer.Observe('EdPCLE0', Row)
        else
            Observer.ObserveError('EdPCLE0');
        if TryReadCEdPCLD1(TP) then
            Observer.Observe('EdPCLD1', Row)
        else
            Observer.ObserveError('EdPCLD1');
        if TryReadCEdPCLD0(TP) then
            Observer.Observe('EdPCLD0', Row)
        else
            Observer.ObserveError('EdPCLD0');
        if TryReadCEdPSLT(TP) then
            Observer.Observe('EdPSLT', Row)
        else
            Observer.ObserveError('EdPSLT');
        if TryReadCEdPFLE1(TP) then
            Observer.Observe('EdPFLE1', Row)
        else
            Observer.ObserveError('EdPFLE1');
        if TryReadCEdPFLE0(TP) then
            Observer.Observe('EdPFLE0', Row)
        else
            Observer.ObserveError('EdPFLE0');
        if TryReadCEdPFLT(TP) then
            Observer.Observe('EdPFLT', Row)
        else
            Observer.ObserveError('EdPFLT');
        if TryReadCEdPSLE1(TP) then
            Observer.Observe('EdPSLE1', Row)
        else
            Observer.ObserveError('EdPSLE1');
        if TryReadCEdPSLE0(TP) then
            Observer.Observe('EdPSLE0', Row)
        else
            Observer.ObserveError('EdPSLE0');
        if TryRowCEdPCLT(TP) then
            Observer.Observe('EdPCLT.row', Row)
        else
            Observer.ObserveError('EdPCLT.row');
        if TryRowCEdPCCT(TP) then
            Observer.Observe('EdPCCT.row', Row)
        else
            Observer.ObserveError('EdPCCT.row');
        if TryRowCEdPCLE1(TP) then
            Observer.Observe('EdPCLE1.row', Row)
        else
            Observer.ObserveError('EdPCLE1.row');
        if TryRowCEdPCLE0(TP) then
            Observer.Observe('EdPCLE0.row', Row)
        else
            Observer.ObserveError('EdPCLE0.row');
        if TryRowCEdPCLD1(TP) then
            Observer.Observe('EdPCLD1.row', Row)
        else
            Observer.ObserveError('EdPCLD1.row');
        if TryRowCEdPCLD0(TP) then
            Observer.Observe('EdPCLD0.row', Row)
        else
            Observer.ObserveError('EdPCLD0.row');
        if TryRowCEdPSLT(TP) then
            Observer.Observe('EdPSLT.row', Row)
        else
            Observer.ObserveError('EdPSLT.row');
        if TryRowCEdPFLE1(TP) then
            Observer.Observe('EdPFLE1.row', Row)
        else
            Observer.ObserveError('EdPFLE1.row');
        if TryRowCEdPFLE0(TP) then
            Observer.Observe('EdPFLE0.row', Row)
        else
            Observer.ObserveError('EdPFLE0.row');
        if TryRowCEdPFLT(TP) then
            Observer.Observe('EdPFLT.row', Row)
        else
            Observer.ObserveError('EdPFLT.row');
        if TryRowCEdPSLE1(TP) then
            Observer.Observe('EdPSLE1.row', Row)
        else
            Observer.ObserveError('EdPSLE1.row');
        if TryRowCEdPSLE0(TP) then
            Observer.Observe('EdPSLE0.row', Row)
        else
            Observer.ObserveError('EdPSLE0.row');
        TP.Close();
        Observer.Expect('EdPCLT', 'NYNNNYYYYY');
        Observer.Expect('EdPCCT', 'NYNNNYYYYY');
        Observer.Expect('EdPCLE1', 'NYNNNYYYYY');
        Observer.Expect('EdPCLE0', 'NNNNNNYYNN');
        Observer.Expect('EdPCLD1', 'NYNNNYYYYY');
        Observer.Expect('EdPCLD0', 'NYNNNYYYYY');
        Observer.Expect('EdPSLT', 'NYNNNYYYYY');
        Observer.Expect('EdPFLE1', 'NYNNNYYYYY');
        Observer.Expect('EdPFLE0', 'NNNNNNYYNN');
        Observer.Expect('EdPFLT', 'NYNNNYYYYY');
        Observer.Expect('EdPSLE1', 'NYNNNYYYYY');
        Observer.Expect('EdPSLE0', 'NNNNNNYYNN');
        Observer.Expect('EdPCLT.row', 'Y L1');
        Observer.Expect('EdPCCT.row', 'Y L1');
        Observer.Expect('EdPCLE1.row', 'Y L1');
        Observer.Expect('EdPCLE0.row', 'Y L1');
        Observer.Expect('EdPCLD1.row', 'Y L1');
        Observer.Expect('EdPCLD0.row', 'Y L1');
        Observer.Expect('EdPSLT.row', 'Y L1');
        Observer.Expect('EdPFLE1.row', 'Y L1');
        Observer.Expect('EdPFLE0.row', 'Y L1');
        Observer.Expect('EdPFLT.row', 'Y L1');
        Observer.Expect('EdPSLE1.row', 'Y L1');
        Observer.Expect('EdPSLE0.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_EdP_OpenView()
    // CLAIM: Editable() and Enabled() of the fields of parts whose part controls say Editable or Enabled, under a group with a literal false (Editable) on a Card with a source table, after OpenView: EdPCLT, EdPCCT, EdPCLE1, EdPCLD1, EdPCLD0, EdPSLT, EdPFLE1, EdPFLT, EdPSLE1 read NYNNNYYNYY; EdPCLE0, EdPFLE0, EdPSLE0 read NNNNNNYNNN. First() and No.: all parts 'Y L1'.
    var
        TP: TestPage "LT PGC Card";
    begin
        Initialize();
        TP.OpenView();
        if TryReadCEdPCLT(TP) then
            Observer.Observe('EdPCLT', Row)
        else
            Observer.ObserveError('EdPCLT');
        if TryReadCEdPCCT(TP) then
            Observer.Observe('EdPCCT', Row)
        else
            Observer.ObserveError('EdPCCT');
        if TryReadCEdPCLE1(TP) then
            Observer.Observe('EdPCLE1', Row)
        else
            Observer.ObserveError('EdPCLE1');
        if TryReadCEdPCLE0(TP) then
            Observer.Observe('EdPCLE0', Row)
        else
            Observer.ObserveError('EdPCLE0');
        if TryReadCEdPCLD1(TP) then
            Observer.Observe('EdPCLD1', Row)
        else
            Observer.ObserveError('EdPCLD1');
        if TryReadCEdPCLD0(TP) then
            Observer.Observe('EdPCLD0', Row)
        else
            Observer.ObserveError('EdPCLD0');
        if TryReadCEdPSLT(TP) then
            Observer.Observe('EdPSLT', Row)
        else
            Observer.ObserveError('EdPSLT');
        if TryReadCEdPFLE1(TP) then
            Observer.Observe('EdPFLE1', Row)
        else
            Observer.ObserveError('EdPFLE1');
        if TryReadCEdPFLE0(TP) then
            Observer.Observe('EdPFLE0', Row)
        else
            Observer.ObserveError('EdPFLE0');
        if TryReadCEdPFLT(TP) then
            Observer.Observe('EdPFLT', Row)
        else
            Observer.ObserveError('EdPFLT');
        if TryReadCEdPSLE1(TP) then
            Observer.Observe('EdPSLE1', Row)
        else
            Observer.ObserveError('EdPSLE1');
        if TryReadCEdPSLE0(TP) then
            Observer.Observe('EdPSLE0', Row)
        else
            Observer.ObserveError('EdPSLE0');
        if TryRowCEdPCLT(TP) then
            Observer.Observe('EdPCLT.row', Row)
        else
            Observer.ObserveError('EdPCLT.row');
        if TryRowCEdPCCT(TP) then
            Observer.Observe('EdPCCT.row', Row)
        else
            Observer.ObserveError('EdPCCT.row');
        if TryRowCEdPCLE1(TP) then
            Observer.Observe('EdPCLE1.row', Row)
        else
            Observer.ObserveError('EdPCLE1.row');
        if TryRowCEdPCLE0(TP) then
            Observer.Observe('EdPCLE0.row', Row)
        else
            Observer.ObserveError('EdPCLE0.row');
        if TryRowCEdPCLD1(TP) then
            Observer.Observe('EdPCLD1.row', Row)
        else
            Observer.ObserveError('EdPCLD1.row');
        if TryRowCEdPCLD0(TP) then
            Observer.Observe('EdPCLD0.row', Row)
        else
            Observer.ObserveError('EdPCLD0.row');
        if TryRowCEdPSLT(TP) then
            Observer.Observe('EdPSLT.row', Row)
        else
            Observer.ObserveError('EdPSLT.row');
        if TryRowCEdPFLE1(TP) then
            Observer.Observe('EdPFLE1.row', Row)
        else
            Observer.ObserveError('EdPFLE1.row');
        if TryRowCEdPFLE0(TP) then
            Observer.Observe('EdPFLE0.row', Row)
        else
            Observer.ObserveError('EdPFLE0.row');
        if TryRowCEdPFLT(TP) then
            Observer.Observe('EdPFLT.row', Row)
        else
            Observer.ObserveError('EdPFLT.row');
        if TryRowCEdPSLE1(TP) then
            Observer.Observe('EdPSLE1.row', Row)
        else
            Observer.ObserveError('EdPSLE1.row');
        if TryRowCEdPSLE0(TP) then
            Observer.Observe('EdPSLE0.row', Row)
        else
            Observer.ObserveError('EdPSLE0.row');
        TP.Close();
        Observer.Expect('EdPCLT', 'NYNNNYYNYY');
        Observer.Expect('EdPCCT', 'NYNNNYYNYY');
        Observer.Expect('EdPCLE1', 'NYNNNYYNYY');
        Observer.Expect('EdPCLE0', 'NNNNNNYNNN');
        Observer.Expect('EdPCLD1', 'NYNNNYYNYY');
        Observer.Expect('EdPCLD0', 'NYNNNYYNYY');
        Observer.Expect('EdPSLT', 'NYNNNYYNYY');
        Observer.Expect('EdPFLE1', 'NYNNNYYNYY');
        Observer.Expect('EdPFLE0', 'NNNNNNYNNN');
        Observer.Expect('EdPFLT', 'NYNNNYYNYY');
        Observer.Expect('EdPSLE1', 'NYNNNYYNYY');
        Observer.Expect('EdPSLE0', 'NNNNNNYNNN');
        Observer.Expect('EdPCLT.row', 'Y L1');
        Observer.Expect('EdPCCT.row', 'Y L1');
        Observer.Expect('EdPCLE1.row', 'Y L1');
        Observer.Expect('EdPCLE0.row', 'Y L1');
        Observer.Expect('EdPCLD1.row', 'Y L1');
        Observer.Expect('EdPCLD0.row', 'Y L1');
        Observer.Expect('EdPSLT.row', 'Y L1');
        Observer.Expect('EdPFLE1.row', 'Y L1');
        Observer.Expect('EdPFLE0.row', 'Y L1');
        Observer.Expect('EdPFLT.row', 'Y L1');
        Observer.Expect('EdPSLE1.row', 'Y L1');
        Observer.Expect('EdPSLE0.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_EnL_OpenEdit()
    // CLAIM: Editable() and Enabled() of the fields of parts under a group with a literal false (Enabled) on a Card with a source table, after OpenEdit: EnLCL, EnLFL read YNNYYNYYNN. First() and No.: all parts 'Y L1'.
    var
        TP: TestPage "LT PGC Card";
    begin
        Initialize();
        TP.OpenEdit();
        if TryReadCEnLCL(TP) then
            Observer.Observe('EnLCL', Row)
        else
            Observer.ObserveError('EnLCL');
        if TryReadCEnLFL(TP) then
            Observer.Observe('EnLFL', Row)
        else
            Observer.ObserveError('EnLFL');
        if TryRowCEnLCL(TP) then
            Observer.Observe('EnLCL.row', Row)
        else
            Observer.ObserveError('EnLCL.row');
        if TryRowCEnLFL(TP) then
            Observer.Observe('EnLFL.row', Row)
        else
            Observer.ObserveError('EnLFL.row');
        TP.Close();
        Observer.Expect('EnLCL', 'YNNYYNYYNN');
        Observer.Expect('EnLFL', 'YNNYYNYYNN');
        Observer.Expect('EnLCL.row', 'Y L1');
        Observer.Expect('EnLFL.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_EnL_OpenView()
    // CLAIM: Editable() and Enabled() of the fields of parts under a group with a literal false (Enabled) on a Card with a source table, after OpenView: EnLCL, EnLFL read NNNYNNYNNN. First() and No.: all parts 'Y L1'.
    var
        TP: TestPage "LT PGC Card";
    begin
        Initialize();
        TP.OpenView();
        if TryReadCEnLCL(TP) then
            Observer.Observe('EnLCL', Row)
        else
            Observer.ObserveError('EnLCL');
        if TryReadCEnLFL(TP) then
            Observer.Observe('EnLFL', Row)
        else
            Observer.ObserveError('EnLFL');
        if TryRowCEnLCL(TP) then
            Observer.Observe('EnLCL.row', Row)
        else
            Observer.ObserveError('EnLCL.row');
        if TryRowCEnLFL(TP) then
            Observer.Observe('EnLFL.row', Row)
        else
            Observer.ObserveError('EnLFL.row');
        TP.Close();
        Observer.Expect('EnLCL', 'NNNYNNYNNN');
        Observer.Expect('EnLFL', 'NNNYNNYNNN');
        Observer.Expect('EnLCL.row', 'Y L1');
        Observer.Expect('EnLFL.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_EnL_Run()
    // CLAIM: Editable() and Enabled() of the fields of parts under a group with a literal false (Enabled) on a Card with a source table, after Page.Run without SetRecord: EnLCL, EnLFL read YNNYYNYYNN. First() and No.: all parts 'Y L1'.
    var
        TP: TestPage "LT PGC Card";
        HostPage: Page "LT PGC Card";
    begin
        Initialize();
        TP.Trap();
        HostPage.Run();
        if TryReadCEnLCL(TP) then
            Observer.Observe('EnLCL', Row)
        else
            Observer.ObserveError('EnLCL');
        if TryReadCEnLFL(TP) then
            Observer.Observe('EnLFL', Row)
        else
            Observer.ObserveError('EnLFL');
        if TryRowCEnLCL(TP) then
            Observer.Observe('EnLCL.row', Row)
        else
            Observer.ObserveError('EnLCL.row');
        if TryRowCEnLFL(TP) then
            Observer.Observe('EnLFL.row', Row)
        else
            Observer.ObserveError('EnLFL.row');
        TP.Close();
        Observer.Expect('EnLCL', 'YNNYYNYYNN');
        Observer.Expect('EnLFL', 'YNNYYNYYNN');
        Observer.Expect('EnLCL.row', 'Y L1');
        Observer.Expect('EnLFL.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_EnX_OpenEdit()
    // CLAIM: Editable() and Enabled() of the fields of parts under a group whose expression is false (Enabled) on a Card with a source table, after OpenEdit: EnXCL, EnXCC, EnXSL, EnXFL read YNNYYNYYNN. First() and No.: all parts 'Y L1'.
    var
        TP: TestPage "LT PGC Card";
    begin
        Initialize();
        TP.OpenEdit();
        if TryReadCEnXCL(TP) then
            Observer.Observe('EnXCL', Row)
        else
            Observer.ObserveError('EnXCL');
        if TryReadCEnXCC(TP) then
            Observer.Observe('EnXCC', Row)
        else
            Observer.ObserveError('EnXCC');
        if TryReadCEnXSL(TP) then
            Observer.Observe('EnXSL', Row)
        else
            Observer.ObserveError('EnXSL');
        if TryReadCEnXFL(TP) then
            Observer.Observe('EnXFL', Row)
        else
            Observer.ObserveError('EnXFL');
        if TryRowCEnXCL(TP) then
            Observer.Observe('EnXCL.row', Row)
        else
            Observer.ObserveError('EnXCL.row');
        if TryRowCEnXCC(TP) then
            Observer.Observe('EnXCC.row', Row)
        else
            Observer.ObserveError('EnXCC.row');
        if TryRowCEnXSL(TP) then
            Observer.Observe('EnXSL.row', Row)
        else
            Observer.ObserveError('EnXSL.row');
        if TryRowCEnXFL(TP) then
            Observer.Observe('EnXFL.row', Row)
        else
            Observer.ObserveError('EnXFL.row');
        TP.Close();
        Observer.Expect('EnXCL', 'YNNYYNYYNN');
        Observer.Expect('EnXCC', 'YNNYYNYYNN');
        Observer.Expect('EnXSL', 'YNNYYNYYNN');
        Observer.Expect('EnXFL', 'YNNYYNYYNN');
        Observer.Expect('EnXCL.row', 'Y L1');
        Observer.Expect('EnXCC.row', 'Y L1');
        Observer.Expect('EnXSL.row', 'Y L1');
        Observer.Expect('EnXFL.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_EnX_OpenView()
    // CLAIM: Editable() and Enabled() of the fields of parts under a group whose expression is false (Enabled) on a Card with a source table, after OpenView: EnXCL, EnXCC, EnXSL, EnXFL read NNNYNNYNNN. First() and No.: all parts 'Y L1'.
    var
        TP: TestPage "LT PGC Card";
    begin
        Initialize();
        TP.OpenView();
        if TryReadCEnXCL(TP) then
            Observer.Observe('EnXCL', Row)
        else
            Observer.ObserveError('EnXCL');
        if TryReadCEnXCC(TP) then
            Observer.Observe('EnXCC', Row)
        else
            Observer.ObserveError('EnXCC');
        if TryReadCEnXSL(TP) then
            Observer.Observe('EnXSL', Row)
        else
            Observer.ObserveError('EnXSL');
        if TryReadCEnXFL(TP) then
            Observer.Observe('EnXFL', Row)
        else
            Observer.ObserveError('EnXFL');
        if TryRowCEnXCL(TP) then
            Observer.Observe('EnXCL.row', Row)
        else
            Observer.ObserveError('EnXCL.row');
        if TryRowCEnXCC(TP) then
            Observer.Observe('EnXCC.row', Row)
        else
            Observer.ObserveError('EnXCC.row');
        if TryRowCEnXSL(TP) then
            Observer.Observe('EnXSL.row', Row)
        else
            Observer.ObserveError('EnXSL.row');
        if TryRowCEnXFL(TP) then
            Observer.Observe('EnXFL.row', Row)
        else
            Observer.ObserveError('EnXFL.row');
        TP.Close();
        Observer.Expect('EnXCL', 'NNNYNNYNNN');
        Observer.Expect('EnXCC', 'NNNYNNYNNN');
        Observer.Expect('EnXSL', 'NNNYNNYNNN');
        Observer.Expect('EnXFL', 'NNNYNNYNNN');
        Observer.Expect('EnXCL.row', 'Y L1');
        Observer.Expect('EnXCC.row', 'Y L1');
        Observer.Expect('EnXSL.row', 'Y L1');
        Observer.Expect('EnXFL.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_EnN_OpenEdit()
    // CLAIM: Editable() and Enabled() of the fields of parts in a group that says true inside one that says false (Enabled) on a Card with a source table, after OpenEdit: EnNCL, EnNCC, EnNSL, EnNFL read YNNYYNYYNN. First() and No.: all parts 'Y L1'.
    var
        TP: TestPage "LT PGC Card";
    begin
        Initialize();
        TP.OpenEdit();
        if TryReadCEnNCL(TP) then
            Observer.Observe('EnNCL', Row)
        else
            Observer.ObserveError('EnNCL');
        if TryReadCEnNCC(TP) then
            Observer.Observe('EnNCC', Row)
        else
            Observer.ObserveError('EnNCC');
        if TryReadCEnNSL(TP) then
            Observer.Observe('EnNSL', Row)
        else
            Observer.ObserveError('EnNSL');
        if TryReadCEnNFL(TP) then
            Observer.Observe('EnNFL', Row)
        else
            Observer.ObserveError('EnNFL');
        if TryRowCEnNCL(TP) then
            Observer.Observe('EnNCL.row', Row)
        else
            Observer.ObserveError('EnNCL.row');
        if TryRowCEnNCC(TP) then
            Observer.Observe('EnNCC.row', Row)
        else
            Observer.ObserveError('EnNCC.row');
        if TryRowCEnNSL(TP) then
            Observer.Observe('EnNSL.row', Row)
        else
            Observer.ObserveError('EnNSL.row');
        if TryRowCEnNFL(TP) then
            Observer.Observe('EnNFL.row', Row)
        else
            Observer.ObserveError('EnNFL.row');
        TP.Close();
        Observer.Expect('EnNCL', 'YNNYYNYYNN');
        Observer.Expect('EnNCC', 'YNNYYNYYNN');
        Observer.Expect('EnNSL', 'YNNYYNYYNN');
        Observer.Expect('EnNFL', 'YNNYYNYYNN');
        Observer.Expect('EnNCL.row', 'Y L1');
        Observer.Expect('EnNCC.row', 'Y L1');
        Observer.Expect('EnNSL.row', 'Y L1');
        Observer.Expect('EnNFL.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_EnN_OpenView()
    // CLAIM: Editable() and Enabled() of the fields of parts in a group that says true inside one that says false (Enabled) on a Card with a source table, after OpenView: EnNCL, EnNCC, EnNSL, EnNFL read NNNYNNYNNN. First() and No.: all parts 'Y L1'.
    var
        TP: TestPage "LT PGC Card";
    begin
        Initialize();
        TP.OpenView();
        if TryReadCEnNCL(TP) then
            Observer.Observe('EnNCL', Row)
        else
            Observer.ObserveError('EnNCL');
        if TryReadCEnNCC(TP) then
            Observer.Observe('EnNCC', Row)
        else
            Observer.ObserveError('EnNCC');
        if TryReadCEnNSL(TP) then
            Observer.Observe('EnNSL', Row)
        else
            Observer.ObserveError('EnNSL');
        if TryReadCEnNFL(TP) then
            Observer.Observe('EnNFL', Row)
        else
            Observer.ObserveError('EnNFL');
        if TryRowCEnNCL(TP) then
            Observer.Observe('EnNCL.row', Row)
        else
            Observer.ObserveError('EnNCL.row');
        if TryRowCEnNCC(TP) then
            Observer.Observe('EnNCC.row', Row)
        else
            Observer.ObserveError('EnNCC.row');
        if TryRowCEnNSL(TP) then
            Observer.Observe('EnNSL.row', Row)
        else
            Observer.ObserveError('EnNSL.row');
        if TryRowCEnNFL(TP) then
            Observer.Observe('EnNFL.row', Row)
        else
            Observer.ObserveError('EnNFL.row');
        TP.Close();
        Observer.Expect('EnNCL', 'NNNYNNYNNN');
        Observer.Expect('EnNCC', 'NNNYNNYNNN');
        Observer.Expect('EnNSL', 'NNNYNNYNNN');
        Observer.Expect('EnNFL', 'NNNYNNYNNN');
        Observer.Expect('EnNCL.row', 'Y L1');
        Observer.Expect('EnNCC.row', 'Y L1');
        Observer.Expect('EnNSL.row', 'Y L1');
        Observer.Expect('EnNFL.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_EnW_OpenEdit()
    // CLAIM: Editable() and Enabled() of the fields of parts in a group that says false inside a group without the property (Enabled) on a Card with a source table, after OpenEdit: EnWCL, EnWCC, EnWSL, EnWFL read YNNYYNYYNN. First() and No.: all parts 'Y L1'.
    var
        TP: TestPage "LT PGC Card";
    begin
        Initialize();
        TP.OpenEdit();
        if TryReadCEnWCL(TP) then
            Observer.Observe('EnWCL', Row)
        else
            Observer.ObserveError('EnWCL');
        if TryReadCEnWCC(TP) then
            Observer.Observe('EnWCC', Row)
        else
            Observer.ObserveError('EnWCC');
        if TryReadCEnWSL(TP) then
            Observer.Observe('EnWSL', Row)
        else
            Observer.ObserveError('EnWSL');
        if TryReadCEnWFL(TP) then
            Observer.Observe('EnWFL', Row)
        else
            Observer.ObserveError('EnWFL');
        if TryRowCEnWCL(TP) then
            Observer.Observe('EnWCL.row', Row)
        else
            Observer.ObserveError('EnWCL.row');
        if TryRowCEnWCC(TP) then
            Observer.Observe('EnWCC.row', Row)
        else
            Observer.ObserveError('EnWCC.row');
        if TryRowCEnWSL(TP) then
            Observer.Observe('EnWSL.row', Row)
        else
            Observer.ObserveError('EnWSL.row');
        if TryRowCEnWFL(TP) then
            Observer.Observe('EnWFL.row', Row)
        else
            Observer.ObserveError('EnWFL.row');
        TP.Close();
        Observer.Expect('EnWCL', 'YNNYYNYYNN');
        Observer.Expect('EnWCC', 'YNNYYNYYNN');
        Observer.Expect('EnWSL', 'YNNYYNYYNN');
        Observer.Expect('EnWFL', 'YNNYYNYYNN');
        Observer.Expect('EnWCL.row', 'Y L1');
        Observer.Expect('EnWCC.row', 'Y L1');
        Observer.Expect('EnWSL.row', 'Y L1');
        Observer.Expect('EnWFL.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_EnW_OpenView()
    // CLAIM: Editable() and Enabled() of the fields of parts in a group that says false inside a group without the property (Enabled) on a Card with a source table, after OpenView: EnWCL, EnWCC, EnWSL, EnWFL read NNNYNNYNNN. First() and No.: all parts 'Y L1'.
    var
        TP: TestPage "LT PGC Card";
    begin
        Initialize();
        TP.OpenView();
        if TryReadCEnWCL(TP) then
            Observer.Observe('EnWCL', Row)
        else
            Observer.ObserveError('EnWCL');
        if TryReadCEnWCC(TP) then
            Observer.Observe('EnWCC', Row)
        else
            Observer.ObserveError('EnWCC');
        if TryReadCEnWSL(TP) then
            Observer.Observe('EnWSL', Row)
        else
            Observer.ObserveError('EnWSL');
        if TryReadCEnWFL(TP) then
            Observer.Observe('EnWFL', Row)
        else
            Observer.ObserveError('EnWFL');
        if TryRowCEnWCL(TP) then
            Observer.Observe('EnWCL.row', Row)
        else
            Observer.ObserveError('EnWCL.row');
        if TryRowCEnWCC(TP) then
            Observer.Observe('EnWCC.row', Row)
        else
            Observer.ObserveError('EnWCC.row');
        if TryRowCEnWSL(TP) then
            Observer.Observe('EnWSL.row', Row)
        else
            Observer.ObserveError('EnWSL.row');
        if TryRowCEnWFL(TP) then
            Observer.Observe('EnWFL.row', Row)
        else
            Observer.ObserveError('EnWFL.row');
        TP.Close();
        Observer.Expect('EnWCL', 'NNNYNNYNNN');
        Observer.Expect('EnWCC', 'NNNYNNYNNN');
        Observer.Expect('EnWSL', 'NNNYNNYNNN');
        Observer.Expect('EnWFL', 'NNNYNNYNNN');
        Observer.Expect('EnWCL.row', 'Y L1');
        Observer.Expect('EnWCC.row', 'Y L1');
        Observer.Expect('EnWSL.row', 'Y L1');
        Observer.Expect('EnWFL.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_EnWI_OpenEdit()
    // CLAIM: Editable() and Enabled() of the fields of parts in a group without the property inside one that says false (Enabled) on a Card with a source table, after OpenEdit: EnWICL, EnWICC, EnWISL, EnWIFL read YNNYYNYYNN. First() and No.: all parts 'Y L1'.
    var
        TP: TestPage "LT PGC Card";
    begin
        Initialize();
        TP.OpenEdit();
        if TryReadCEnWICL(TP) then
            Observer.Observe('EnWICL', Row)
        else
            Observer.ObserveError('EnWICL');
        if TryReadCEnWICC(TP) then
            Observer.Observe('EnWICC', Row)
        else
            Observer.ObserveError('EnWICC');
        if TryReadCEnWISL(TP) then
            Observer.Observe('EnWISL', Row)
        else
            Observer.ObserveError('EnWISL');
        if TryReadCEnWIFL(TP) then
            Observer.Observe('EnWIFL', Row)
        else
            Observer.ObserveError('EnWIFL');
        if TryRowCEnWICL(TP) then
            Observer.Observe('EnWICL.row', Row)
        else
            Observer.ObserveError('EnWICL.row');
        if TryRowCEnWICC(TP) then
            Observer.Observe('EnWICC.row', Row)
        else
            Observer.ObserveError('EnWICC.row');
        if TryRowCEnWISL(TP) then
            Observer.Observe('EnWISL.row', Row)
        else
            Observer.ObserveError('EnWISL.row');
        if TryRowCEnWIFL(TP) then
            Observer.Observe('EnWIFL.row', Row)
        else
            Observer.ObserveError('EnWIFL.row');
        TP.Close();
        Observer.Expect('EnWICL', 'YNNYYNYYNN');
        Observer.Expect('EnWICC', 'YNNYYNYYNN');
        Observer.Expect('EnWISL', 'YNNYYNYYNN');
        Observer.Expect('EnWIFL', 'YNNYYNYYNN');
        Observer.Expect('EnWICL.row', 'Y L1');
        Observer.Expect('EnWICC.row', 'Y L1');
        Observer.Expect('EnWISL.row', 'Y L1');
        Observer.Expect('EnWIFL.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_EnWI_OpenView()
    // CLAIM: Editable() and Enabled() of the fields of parts in a group without the property inside one that says false (Enabled) on a Card with a source table, after OpenView: EnWICL, EnWICC, EnWISL, EnWIFL read NNNYNNYNNN. First() and No.: all parts 'Y L1'.
    var
        TP: TestPage "LT PGC Card";
    begin
        Initialize();
        TP.OpenView();
        if TryReadCEnWICL(TP) then
            Observer.Observe('EnWICL', Row)
        else
            Observer.ObserveError('EnWICL');
        if TryReadCEnWICC(TP) then
            Observer.Observe('EnWICC', Row)
        else
            Observer.ObserveError('EnWICC');
        if TryReadCEnWISL(TP) then
            Observer.Observe('EnWISL', Row)
        else
            Observer.ObserveError('EnWISL');
        if TryReadCEnWIFL(TP) then
            Observer.Observe('EnWIFL', Row)
        else
            Observer.ObserveError('EnWIFL');
        if TryRowCEnWICL(TP) then
            Observer.Observe('EnWICL.row', Row)
        else
            Observer.ObserveError('EnWICL.row');
        if TryRowCEnWICC(TP) then
            Observer.Observe('EnWICC.row', Row)
        else
            Observer.ObserveError('EnWICC.row');
        if TryRowCEnWISL(TP) then
            Observer.Observe('EnWISL.row', Row)
        else
            Observer.ObserveError('EnWISL.row');
        if TryRowCEnWIFL(TP) then
            Observer.Observe('EnWIFL.row', Row)
        else
            Observer.ObserveError('EnWIFL.row');
        TP.Close();
        Observer.Expect('EnWICL', 'NNNYNNYNNN');
        Observer.Expect('EnWICC', 'NNNYNNYNNN');
        Observer.Expect('EnWISL', 'NNNYNNYNNN');
        Observer.Expect('EnWIFL', 'NNNYNNYNNN');
        Observer.Expect('EnWICL.row', 'Y L1');
        Observer.Expect('EnWICC.row', 'Y L1');
        Observer.Expect('EnWISL.row', 'Y L1');
        Observer.Expect('EnWIFL.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_EnK_OpenEdit()
    // CLAIM: Editable() and Enabled() of the fields of parts in two groups that both say false (Enabled) on a Card with a source table, after OpenEdit: EnKCL, EnKCC, EnKSL, EnKFL read YNNYYNYYNN. First() and No.: all parts 'Y L1'.
    var
        TP: TestPage "LT PGC Card";
    begin
        Initialize();
        TP.OpenEdit();
        if TryReadCEnKCL(TP) then
            Observer.Observe('EnKCL', Row)
        else
            Observer.ObserveError('EnKCL');
        if TryReadCEnKCC(TP) then
            Observer.Observe('EnKCC', Row)
        else
            Observer.ObserveError('EnKCC');
        if TryReadCEnKSL(TP) then
            Observer.Observe('EnKSL', Row)
        else
            Observer.ObserveError('EnKSL');
        if TryReadCEnKFL(TP) then
            Observer.Observe('EnKFL', Row)
        else
            Observer.ObserveError('EnKFL');
        if TryRowCEnKCL(TP) then
            Observer.Observe('EnKCL.row', Row)
        else
            Observer.ObserveError('EnKCL.row');
        if TryRowCEnKCC(TP) then
            Observer.Observe('EnKCC.row', Row)
        else
            Observer.ObserveError('EnKCC.row');
        if TryRowCEnKSL(TP) then
            Observer.Observe('EnKSL.row', Row)
        else
            Observer.ObserveError('EnKSL.row');
        if TryRowCEnKFL(TP) then
            Observer.Observe('EnKFL.row', Row)
        else
            Observer.ObserveError('EnKFL.row');
        TP.Close();
        Observer.Expect('EnKCL', 'YNNYYNYYNN');
        Observer.Expect('EnKCC', 'YNNYYNYYNN');
        Observer.Expect('EnKSL', 'YNNYYNYYNN');
        Observer.Expect('EnKFL', 'YNNYYNYYNN');
        Observer.Expect('EnKCL.row', 'Y L1');
        Observer.Expect('EnKCC.row', 'Y L1');
        Observer.Expect('EnKSL.row', 'Y L1');
        Observer.Expect('EnKFL.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_EnK_OpenView()
    // CLAIM: Editable() and Enabled() of the fields of parts in two groups that both say false (Enabled) on a Card with a source table, after OpenView: EnKCL, EnKCC, EnKSL, EnKFL read NNNYNNYNNN. First() and No.: all parts 'Y L1'.
    var
        TP: TestPage "LT PGC Card";
    begin
        Initialize();
        TP.OpenView();
        if TryReadCEnKCL(TP) then
            Observer.Observe('EnKCL', Row)
        else
            Observer.ObserveError('EnKCL');
        if TryReadCEnKCC(TP) then
            Observer.Observe('EnKCC', Row)
        else
            Observer.ObserveError('EnKCC');
        if TryReadCEnKSL(TP) then
            Observer.Observe('EnKSL', Row)
        else
            Observer.ObserveError('EnKSL');
        if TryReadCEnKFL(TP) then
            Observer.Observe('EnKFL', Row)
        else
            Observer.ObserveError('EnKFL');
        if TryRowCEnKCL(TP) then
            Observer.Observe('EnKCL.row', Row)
        else
            Observer.ObserveError('EnKCL.row');
        if TryRowCEnKCC(TP) then
            Observer.Observe('EnKCC.row', Row)
        else
            Observer.ObserveError('EnKCC.row');
        if TryRowCEnKSL(TP) then
            Observer.Observe('EnKSL.row', Row)
        else
            Observer.ObserveError('EnKSL.row');
        if TryRowCEnKFL(TP) then
            Observer.Observe('EnKFL.row', Row)
        else
            Observer.ObserveError('EnKFL.row');
        TP.Close();
        Observer.Expect('EnKCL', 'NNNYNNYNNN');
        Observer.Expect('EnKCC', 'NNNYNNYNNN');
        Observer.Expect('EnKSL', 'NNNYNNYNNN');
        Observer.Expect('EnKFL', 'NNNYNNYNNN');
        Observer.Expect('EnKCL.row', 'Y L1');
        Observer.Expect('EnKCC.row', 'Y L1');
        Observer.Expect('EnKSL.row', 'Y L1');
        Observer.Expect('EnKFL.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_EnWX_OpenEdit()
    // CLAIM: Editable() and Enabled() of the fields of parts in a group whose expression is false inside a group without the property (Enabled) on a Card with a source table, after OpenEdit: EnWXCL, EnWXCC, EnWXSL, EnWXFL read YNNYYNYYNN. First() and No.: all parts 'Y L1'.
    var
        TP: TestPage "LT PGC Card";
    begin
        Initialize();
        TP.OpenEdit();
        if TryReadCEnWXCL(TP) then
            Observer.Observe('EnWXCL', Row)
        else
            Observer.ObserveError('EnWXCL');
        if TryReadCEnWXCC(TP) then
            Observer.Observe('EnWXCC', Row)
        else
            Observer.ObserveError('EnWXCC');
        if TryReadCEnWXSL(TP) then
            Observer.Observe('EnWXSL', Row)
        else
            Observer.ObserveError('EnWXSL');
        if TryReadCEnWXFL(TP) then
            Observer.Observe('EnWXFL', Row)
        else
            Observer.ObserveError('EnWXFL');
        if TryRowCEnWXCL(TP) then
            Observer.Observe('EnWXCL.row', Row)
        else
            Observer.ObserveError('EnWXCL.row');
        if TryRowCEnWXCC(TP) then
            Observer.Observe('EnWXCC.row', Row)
        else
            Observer.ObserveError('EnWXCC.row');
        if TryRowCEnWXSL(TP) then
            Observer.Observe('EnWXSL.row', Row)
        else
            Observer.ObserveError('EnWXSL.row');
        if TryRowCEnWXFL(TP) then
            Observer.Observe('EnWXFL.row', Row)
        else
            Observer.ObserveError('EnWXFL.row');
        TP.Close();
        Observer.Expect('EnWXCL', 'YNNYYNYYNN');
        Observer.Expect('EnWXCC', 'YNNYYNYYNN');
        Observer.Expect('EnWXSL', 'YNNYYNYYNN');
        Observer.Expect('EnWXFL', 'YNNYYNYYNN');
        Observer.Expect('EnWXCL.row', 'Y L1');
        Observer.Expect('EnWXCC.row', 'Y L1');
        Observer.Expect('EnWXSL.row', 'Y L1');
        Observer.Expect('EnWXFL.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_EnWX_OpenView()
    // CLAIM: Editable() and Enabled() of the fields of parts in a group whose expression is false inside a group without the property (Enabled) on a Card with a source table, after OpenView: EnWXCL, EnWXCC, EnWXSL, EnWXFL read NNNYNNYNNN. First() and No.: all parts 'Y L1'.
    var
        TP: TestPage "LT PGC Card";
    begin
        Initialize();
        TP.OpenView();
        if TryReadCEnWXCL(TP) then
            Observer.Observe('EnWXCL', Row)
        else
            Observer.ObserveError('EnWXCL');
        if TryReadCEnWXCC(TP) then
            Observer.Observe('EnWXCC', Row)
        else
            Observer.ObserveError('EnWXCC');
        if TryReadCEnWXSL(TP) then
            Observer.Observe('EnWXSL', Row)
        else
            Observer.ObserveError('EnWXSL');
        if TryReadCEnWXFL(TP) then
            Observer.Observe('EnWXFL', Row)
        else
            Observer.ObserveError('EnWXFL');
        if TryRowCEnWXCL(TP) then
            Observer.Observe('EnWXCL.row', Row)
        else
            Observer.ObserveError('EnWXCL.row');
        if TryRowCEnWXCC(TP) then
            Observer.Observe('EnWXCC.row', Row)
        else
            Observer.ObserveError('EnWXCC.row');
        if TryRowCEnWXSL(TP) then
            Observer.Observe('EnWXSL.row', Row)
        else
            Observer.ObserveError('EnWXSL.row');
        if TryRowCEnWXFL(TP) then
            Observer.Observe('EnWXFL.row', Row)
        else
            Observer.ObserveError('EnWXFL.row');
        TP.Close();
        Observer.Expect('EnWXCL', 'NNNYNNYNNN');
        Observer.Expect('EnWXCC', 'NNNYNNYNNN');
        Observer.Expect('EnWXSL', 'NNNYNNYNNN');
        Observer.Expect('EnWXFL', 'NNNYNNYNNN');
        Observer.Expect('EnWXCL.row', 'Y L1');
        Observer.Expect('EnWXCC.row', 'Y L1');
        Observer.Expect('EnWXSL.row', 'Y L1');
        Observer.Expect('EnWXFL.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_EnP_OpenEdit()
    // CLAIM: Editable() and Enabled() of the fields of parts whose part controls say Editable or Enabled, under a group with a literal false (Enabled) on a Card with a source table, after OpenEdit: EnPCLT, EnPCCT, EnPCLE1, EnPCLE0, EnPCLD1, EnPSLT, EnPFLE1, EnPFLE0, EnPFLT, EnPSLE1, EnPSLE0 read YNNYYNYYNN; EnPCLD0 read NNNNNNYYNN. First() and No.: all parts 'Y L1'.
    var
        TP: TestPage "LT PGC Card";
    begin
        Initialize();
        TP.OpenEdit();
        if TryReadCEnPCLT(TP) then
            Observer.Observe('EnPCLT', Row)
        else
            Observer.ObserveError('EnPCLT');
        if TryReadCEnPCCT(TP) then
            Observer.Observe('EnPCCT', Row)
        else
            Observer.ObserveError('EnPCCT');
        if TryReadCEnPCLE1(TP) then
            Observer.Observe('EnPCLE1', Row)
        else
            Observer.ObserveError('EnPCLE1');
        if TryReadCEnPCLE0(TP) then
            Observer.Observe('EnPCLE0', Row)
        else
            Observer.ObserveError('EnPCLE0');
        if TryReadCEnPCLD1(TP) then
            Observer.Observe('EnPCLD1', Row)
        else
            Observer.ObserveError('EnPCLD1');
        if TryReadCEnPCLD0(TP) then
            Observer.Observe('EnPCLD0', Row)
        else
            Observer.ObserveError('EnPCLD0');
        if TryReadCEnPSLT(TP) then
            Observer.Observe('EnPSLT', Row)
        else
            Observer.ObserveError('EnPSLT');
        if TryReadCEnPFLE1(TP) then
            Observer.Observe('EnPFLE1', Row)
        else
            Observer.ObserveError('EnPFLE1');
        if TryReadCEnPFLE0(TP) then
            Observer.Observe('EnPFLE0', Row)
        else
            Observer.ObserveError('EnPFLE0');
        if TryReadCEnPFLT(TP) then
            Observer.Observe('EnPFLT', Row)
        else
            Observer.ObserveError('EnPFLT');
        if TryReadCEnPSLE1(TP) then
            Observer.Observe('EnPSLE1', Row)
        else
            Observer.ObserveError('EnPSLE1');
        if TryReadCEnPSLE0(TP) then
            Observer.Observe('EnPSLE0', Row)
        else
            Observer.ObserveError('EnPSLE0');
        if TryRowCEnPCLT(TP) then
            Observer.Observe('EnPCLT.row', Row)
        else
            Observer.ObserveError('EnPCLT.row');
        if TryRowCEnPCCT(TP) then
            Observer.Observe('EnPCCT.row', Row)
        else
            Observer.ObserveError('EnPCCT.row');
        if TryRowCEnPCLE1(TP) then
            Observer.Observe('EnPCLE1.row', Row)
        else
            Observer.ObserveError('EnPCLE1.row');
        if TryRowCEnPCLE0(TP) then
            Observer.Observe('EnPCLE0.row', Row)
        else
            Observer.ObserveError('EnPCLE0.row');
        if TryRowCEnPCLD1(TP) then
            Observer.Observe('EnPCLD1.row', Row)
        else
            Observer.ObserveError('EnPCLD1.row');
        if TryRowCEnPCLD0(TP) then
            Observer.Observe('EnPCLD0.row', Row)
        else
            Observer.ObserveError('EnPCLD0.row');
        if TryRowCEnPSLT(TP) then
            Observer.Observe('EnPSLT.row', Row)
        else
            Observer.ObserveError('EnPSLT.row');
        if TryRowCEnPFLE1(TP) then
            Observer.Observe('EnPFLE1.row', Row)
        else
            Observer.ObserveError('EnPFLE1.row');
        if TryRowCEnPFLE0(TP) then
            Observer.Observe('EnPFLE0.row', Row)
        else
            Observer.ObserveError('EnPFLE0.row');
        if TryRowCEnPFLT(TP) then
            Observer.Observe('EnPFLT.row', Row)
        else
            Observer.ObserveError('EnPFLT.row');
        if TryRowCEnPSLE1(TP) then
            Observer.Observe('EnPSLE1.row', Row)
        else
            Observer.ObserveError('EnPSLE1.row');
        if TryRowCEnPSLE0(TP) then
            Observer.Observe('EnPSLE0.row', Row)
        else
            Observer.ObserveError('EnPSLE0.row');
        TP.Close();
        Observer.Expect('EnPCLT', 'YNNYYNYYNN');
        Observer.Expect('EnPCCT', 'YNNYYNYYNN');
        Observer.Expect('EnPCLE1', 'YNNYYNYYNN');
        Observer.Expect('EnPCLE0', 'YNNYYNYYNN');
        Observer.Expect('EnPCLD1', 'YNNYYNYYNN');
        Observer.Expect('EnPCLD0', 'NNNNNNYYNN');
        Observer.Expect('EnPSLT', 'YNNYYNYYNN');
        Observer.Expect('EnPFLE1', 'YNNYYNYYNN');
        Observer.Expect('EnPFLE0', 'YNNYYNYYNN');
        Observer.Expect('EnPFLT', 'YNNYYNYYNN');
        Observer.Expect('EnPSLE1', 'YNNYYNYYNN');
        Observer.Expect('EnPSLE0', 'YNNYYNYYNN');
        Observer.Expect('EnPCLT.row', 'Y L1');
        Observer.Expect('EnPCCT.row', 'Y L1');
        Observer.Expect('EnPCLE1.row', 'Y L1');
        Observer.Expect('EnPCLE0.row', 'Y L1');
        Observer.Expect('EnPCLD1.row', 'Y L1');
        Observer.Expect('EnPCLD0.row', 'Y L1');
        Observer.Expect('EnPSLT.row', 'Y L1');
        Observer.Expect('EnPFLE1.row', 'Y L1');
        Observer.Expect('EnPFLE0.row', 'Y L1');
        Observer.Expect('EnPFLT.row', 'Y L1');
        Observer.Expect('EnPSLE1.row', 'Y L1');
        Observer.Expect('EnPSLE0.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_EnP_OpenView()
    // CLAIM: Editable() and Enabled() of the fields of parts whose part controls say Editable or Enabled, under a group with a literal false (Enabled) on a Card with a source table, after OpenView: EnPCLT, EnPCCT, EnPCLE1, EnPCLE0, EnPCLD1, EnPSLT, EnPFLE1, EnPFLE0, EnPFLT, EnPSLE1, EnPSLE0 read NNNYNNYNNN; EnPCLD0 read NNNNNNYNNN. First() and No.: all parts 'Y L1'.
    var
        TP: TestPage "LT PGC Card";
    begin
        Initialize();
        TP.OpenView();
        if TryReadCEnPCLT(TP) then
            Observer.Observe('EnPCLT', Row)
        else
            Observer.ObserveError('EnPCLT');
        if TryReadCEnPCCT(TP) then
            Observer.Observe('EnPCCT', Row)
        else
            Observer.ObserveError('EnPCCT');
        if TryReadCEnPCLE1(TP) then
            Observer.Observe('EnPCLE1', Row)
        else
            Observer.ObserveError('EnPCLE1');
        if TryReadCEnPCLE0(TP) then
            Observer.Observe('EnPCLE0', Row)
        else
            Observer.ObserveError('EnPCLE0');
        if TryReadCEnPCLD1(TP) then
            Observer.Observe('EnPCLD1', Row)
        else
            Observer.ObserveError('EnPCLD1');
        if TryReadCEnPCLD0(TP) then
            Observer.Observe('EnPCLD0', Row)
        else
            Observer.ObserveError('EnPCLD0');
        if TryReadCEnPSLT(TP) then
            Observer.Observe('EnPSLT', Row)
        else
            Observer.ObserveError('EnPSLT');
        if TryReadCEnPFLE1(TP) then
            Observer.Observe('EnPFLE1', Row)
        else
            Observer.ObserveError('EnPFLE1');
        if TryReadCEnPFLE0(TP) then
            Observer.Observe('EnPFLE0', Row)
        else
            Observer.ObserveError('EnPFLE0');
        if TryReadCEnPFLT(TP) then
            Observer.Observe('EnPFLT', Row)
        else
            Observer.ObserveError('EnPFLT');
        if TryReadCEnPSLE1(TP) then
            Observer.Observe('EnPSLE1', Row)
        else
            Observer.ObserveError('EnPSLE1');
        if TryReadCEnPSLE0(TP) then
            Observer.Observe('EnPSLE0', Row)
        else
            Observer.ObserveError('EnPSLE0');
        if TryRowCEnPCLT(TP) then
            Observer.Observe('EnPCLT.row', Row)
        else
            Observer.ObserveError('EnPCLT.row');
        if TryRowCEnPCCT(TP) then
            Observer.Observe('EnPCCT.row', Row)
        else
            Observer.ObserveError('EnPCCT.row');
        if TryRowCEnPCLE1(TP) then
            Observer.Observe('EnPCLE1.row', Row)
        else
            Observer.ObserveError('EnPCLE1.row');
        if TryRowCEnPCLE0(TP) then
            Observer.Observe('EnPCLE0.row', Row)
        else
            Observer.ObserveError('EnPCLE0.row');
        if TryRowCEnPCLD1(TP) then
            Observer.Observe('EnPCLD1.row', Row)
        else
            Observer.ObserveError('EnPCLD1.row');
        if TryRowCEnPCLD0(TP) then
            Observer.Observe('EnPCLD0.row', Row)
        else
            Observer.ObserveError('EnPCLD0.row');
        if TryRowCEnPSLT(TP) then
            Observer.Observe('EnPSLT.row', Row)
        else
            Observer.ObserveError('EnPSLT.row');
        if TryRowCEnPFLE1(TP) then
            Observer.Observe('EnPFLE1.row', Row)
        else
            Observer.ObserveError('EnPFLE1.row');
        if TryRowCEnPFLE0(TP) then
            Observer.Observe('EnPFLE0.row', Row)
        else
            Observer.ObserveError('EnPFLE0.row');
        if TryRowCEnPFLT(TP) then
            Observer.Observe('EnPFLT.row', Row)
        else
            Observer.ObserveError('EnPFLT.row');
        if TryRowCEnPSLE1(TP) then
            Observer.Observe('EnPSLE1.row', Row)
        else
            Observer.ObserveError('EnPSLE1.row');
        if TryRowCEnPSLE0(TP) then
            Observer.Observe('EnPSLE0.row', Row)
        else
            Observer.ObserveError('EnPSLE0.row');
        TP.Close();
        Observer.Expect('EnPCLT', 'NNNYNNYNNN');
        Observer.Expect('EnPCCT', 'NNNYNNYNNN');
        Observer.Expect('EnPCLE1', 'NNNYNNYNNN');
        Observer.Expect('EnPCLE0', 'NNNYNNYNNN');
        Observer.Expect('EnPCLD1', 'NNNYNNYNNN');
        Observer.Expect('EnPCLD0', 'NNNNNNYNNN');
        Observer.Expect('EnPSLT', 'NNNYNNYNNN');
        Observer.Expect('EnPFLE1', 'NNNYNNYNNN');
        Observer.Expect('EnPFLE0', 'NNNYNNYNNN');
        Observer.Expect('EnPFLT', 'NNNYNNYNNN');
        Observer.Expect('EnPSLE1', 'NNNYNNYNNN');
        Observer.Expect('EnPSLE0', 'NNNYNNYNNN');
        Observer.Expect('EnPCLT.row', 'Y L1');
        Observer.Expect('EnPCCT.row', 'Y L1');
        Observer.Expect('EnPCLE1.row', 'Y L1');
        Observer.Expect('EnPCLE0.row', 'Y L1');
        Observer.Expect('EnPCLD1.row', 'Y L1');
        Observer.Expect('EnPCLD0.row', 'Y L1');
        Observer.Expect('EnPSLT.row', 'Y L1');
        Observer.Expect('EnPFLE1.row', 'Y L1');
        Observer.Expect('EnPFLE0.row', 'Y L1');
        Observer.Expect('EnPFLT.row', 'Y L1');
        Observer.Expect('EnPSLE1.row', 'Y L1');
        Observer.Expect('EnPSLE0.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Off_Rows_OpenEdit()
    // CLAIM: Editable() and Enabled() of the fields of parts on a Card without a source table that says Editable = false, the line table holding one row, after OpenEdit: CstEdL, CstEdC, CardEn, LinesEd, XL1, XL0, XC1, EnL1, ZEdL, ZEdC, ZXL1 read NYNNNYYNYY; EnL0 read NNNNNNYNNN. First() and No.: CstEdL, CstEdC, CardEn, LinesEd, XL1, XL0, XC1, EnL1, EnL0 'Y L1'; ZEdL, ZEdC, ZXL1 'N '.
    var
        TP: TestPage "LT PGC Off";
    begin
        Initialize();
        TP.OpenEdit();
        if TryReadOCstEdL(TP) then
            Observer.Observe('CstEdL', Row)
        else
            Observer.ObserveError('CstEdL');
        if TryReadOCstEdC(TP) then
            Observer.Observe('CstEdC', Row)
        else
            Observer.ObserveError('CstEdC');
        if TryReadOCardEn(TP) then
            Observer.Observe('CardEn', Row)
        else
            Observer.ObserveError('CardEn');
        if TryReadOLinesEd(TP) then
            Observer.Observe('LinesEd', Row)
        else
            Observer.ObserveError('LinesEd');
        if TryReadOXL1(TP) then
            Observer.Observe('XL1', Row)
        else
            Observer.ObserveError('XL1');
        if TryReadOXL0(TP) then
            Observer.Observe('XL0', Row)
        else
            Observer.ObserveError('XL0');
        if TryReadOXC1(TP) then
            Observer.Observe('XC1', Row)
        else
            Observer.ObserveError('XC1');
        if TryReadOEnL1(TP) then
            Observer.Observe('EnL1', Row)
        else
            Observer.ObserveError('EnL1');
        if TryReadOEnL0(TP) then
            Observer.Observe('EnL0', Row)
        else
            Observer.ObserveError('EnL0');
        if TryReadOZEdL(TP) then
            Observer.Observe('ZEdL', Row)
        else
            Observer.ObserveError('ZEdL');
        if TryReadOZEdC(TP) then
            Observer.Observe('ZEdC', Row)
        else
            Observer.ObserveError('ZEdC');
        if TryReadOZXL1(TP) then
            Observer.Observe('ZXL1', Row)
        else
            Observer.ObserveError('ZXL1');
        if TryRowOCstEdL(TP) then
            Observer.Observe('CstEdL.row', Row)
        else
            Observer.ObserveError('CstEdL.row');
        if TryRowOCstEdC(TP) then
            Observer.Observe('CstEdC.row', Row)
        else
            Observer.ObserveError('CstEdC.row');
        if TryRowOCardEn(TP) then
            Observer.Observe('CardEn.row', Row)
        else
            Observer.ObserveError('CardEn.row');
        if TryRowOLinesEd(TP) then
            Observer.Observe('LinesEd.row', Row)
        else
            Observer.ObserveError('LinesEd.row');
        if TryRowOXL1(TP) then
            Observer.Observe('XL1.row', Row)
        else
            Observer.ObserveError('XL1.row');
        if TryRowOXL0(TP) then
            Observer.Observe('XL0.row', Row)
        else
            Observer.ObserveError('XL0.row');
        if TryRowOXC1(TP) then
            Observer.Observe('XC1.row', Row)
        else
            Observer.ObserveError('XC1.row');
        if TryRowOEnL1(TP) then
            Observer.Observe('EnL1.row', Row)
        else
            Observer.ObserveError('EnL1.row');
        if TryRowOEnL0(TP) then
            Observer.Observe('EnL0.row', Row)
        else
            Observer.ObserveError('EnL0.row');
        if TryRowOZEdL(TP) then
            Observer.Observe('ZEdL.row', Row)
        else
            Observer.ObserveError('ZEdL.row');
        if TryRowOZEdC(TP) then
            Observer.Observe('ZEdC.row', Row)
        else
            Observer.ObserveError('ZEdC.row');
        if TryRowOZXL1(TP) then
            Observer.Observe('ZXL1.row', Row)
        else
            Observer.ObserveError('ZXL1.row');
        TP.Close();
        Observer.Expect('CstEdL', 'NYNNNYYNYY');
        Observer.Expect('CstEdC', 'NYNNNYYNYY');
        Observer.Expect('CardEn', 'NYNNNYYNYY');
        Observer.Expect('LinesEd', 'NYNNNYYNYY');
        Observer.Expect('XL1', 'NYNNNYYNYY');
        Observer.Expect('XL0', 'NYNNNYYNYY');
        Observer.Expect('XC1', 'NYNNNYYNYY');
        Observer.Expect('EnL1', 'NYNNNYYNYY');
        Observer.Expect('EnL0', 'NNNNNNYNNN');
        Observer.Expect('ZEdL', 'NYNNNYYNYY');
        Observer.Expect('ZEdC', 'NYNNNYYNYY');
        Observer.Expect('ZXL1', 'NYNNNYYNYY');
        Observer.Expect('CstEdL.row', 'Y L1');
        Observer.Expect('CstEdC.row', 'Y L1');
        Observer.Expect('CardEn.row', 'Y L1');
        Observer.Expect('LinesEd.row', 'Y L1');
        Observer.Expect('XL1.row', 'Y L1');
        Observer.Expect('XL0.row', 'Y L1');
        Observer.Expect('XC1.row', 'Y L1');
        Observer.Expect('EnL1.row', 'Y L1');
        Observer.Expect('EnL0.row', 'Y L1');
        Observer.Expect('ZEdL.row', 'N ');
        Observer.Expect('ZEdC.row', 'N ');
        Observer.Expect('ZXL1.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Off_Empty_OpenEdit()
    // CLAIM: Editable() and Enabled() of the fields of parts on a Card without a source table that says Editable = false, the line table empty, after OpenEdit: CstEdL, CstEdC, CardEn, LinesEd, XL1, XL0, XC1, EnL1, ZEdL, ZEdC, ZXL1 read NYNNNYYNYY; EnL0 read NNNNNNYNNN. First() and No.: all parts 'N '.
    var
        TP: TestPage "LT PGC Off";
    begin
        InitializeEmpty();
        TP.OpenEdit();
        if TryReadOCstEdL(TP) then
            Observer.Observe('CstEdL', Row)
        else
            Observer.ObserveError('CstEdL');
        if TryReadOCstEdC(TP) then
            Observer.Observe('CstEdC', Row)
        else
            Observer.ObserveError('CstEdC');
        if TryReadOCardEn(TP) then
            Observer.Observe('CardEn', Row)
        else
            Observer.ObserveError('CardEn');
        if TryReadOLinesEd(TP) then
            Observer.Observe('LinesEd', Row)
        else
            Observer.ObserveError('LinesEd');
        if TryReadOXL1(TP) then
            Observer.Observe('XL1', Row)
        else
            Observer.ObserveError('XL1');
        if TryReadOXL0(TP) then
            Observer.Observe('XL0', Row)
        else
            Observer.ObserveError('XL0');
        if TryReadOXC1(TP) then
            Observer.Observe('XC1', Row)
        else
            Observer.ObserveError('XC1');
        if TryReadOEnL1(TP) then
            Observer.Observe('EnL1', Row)
        else
            Observer.ObserveError('EnL1');
        if TryReadOEnL0(TP) then
            Observer.Observe('EnL0', Row)
        else
            Observer.ObserveError('EnL0');
        if TryReadOZEdL(TP) then
            Observer.Observe('ZEdL', Row)
        else
            Observer.ObserveError('ZEdL');
        if TryReadOZEdC(TP) then
            Observer.Observe('ZEdC', Row)
        else
            Observer.ObserveError('ZEdC');
        if TryReadOZXL1(TP) then
            Observer.Observe('ZXL1', Row)
        else
            Observer.ObserveError('ZXL1');
        if TryRowOCstEdL(TP) then
            Observer.Observe('CstEdL.row', Row)
        else
            Observer.ObserveError('CstEdL.row');
        if TryRowOCstEdC(TP) then
            Observer.Observe('CstEdC.row', Row)
        else
            Observer.ObserveError('CstEdC.row');
        if TryRowOCardEn(TP) then
            Observer.Observe('CardEn.row', Row)
        else
            Observer.ObserveError('CardEn.row');
        if TryRowOLinesEd(TP) then
            Observer.Observe('LinesEd.row', Row)
        else
            Observer.ObserveError('LinesEd.row');
        if TryRowOXL1(TP) then
            Observer.Observe('XL1.row', Row)
        else
            Observer.ObserveError('XL1.row');
        if TryRowOXL0(TP) then
            Observer.Observe('XL0.row', Row)
        else
            Observer.ObserveError('XL0.row');
        if TryRowOXC1(TP) then
            Observer.Observe('XC1.row', Row)
        else
            Observer.ObserveError('XC1.row');
        if TryRowOEnL1(TP) then
            Observer.Observe('EnL1.row', Row)
        else
            Observer.ObserveError('EnL1.row');
        if TryRowOEnL0(TP) then
            Observer.Observe('EnL0.row', Row)
        else
            Observer.ObserveError('EnL0.row');
        if TryRowOZEdL(TP) then
            Observer.Observe('ZEdL.row', Row)
        else
            Observer.ObserveError('ZEdL.row');
        if TryRowOZEdC(TP) then
            Observer.Observe('ZEdC.row', Row)
        else
            Observer.ObserveError('ZEdC.row');
        if TryRowOZXL1(TP) then
            Observer.Observe('ZXL1.row', Row)
        else
            Observer.ObserveError('ZXL1.row');
        TP.Close();
        Observer.Expect('CstEdL', 'NYNNNYYNYY');
        Observer.Expect('CstEdC', 'NYNNNYYNYY');
        Observer.Expect('CardEn', 'NYNNNYYNYY');
        Observer.Expect('LinesEd', 'NYNNNYYNYY');
        Observer.Expect('XL1', 'NYNNNYYNYY');
        Observer.Expect('XL0', 'NYNNNYYNYY');
        Observer.Expect('XC1', 'NYNNNYYNYY');
        Observer.Expect('EnL1', 'NYNNNYYNYY');
        Observer.Expect('EnL0', 'NNNNNNYNNN');
        Observer.Expect('ZEdL', 'NYNNNYYNYY');
        Observer.Expect('ZEdC', 'NYNNNYYNYY');
        Observer.Expect('ZXL1', 'NYNNNYYNYY');
        Observer.Expect('CstEdL.row', 'N ');
        Observer.Expect('CstEdC.row', 'N ');
        Observer.Expect('CardEn.row', 'N ');
        Observer.Expect('LinesEd.row', 'N ');
        Observer.Expect('XL1.row', 'N ');
        Observer.Expect('XL0.row', 'N ');
        Observer.Expect('XC1.row', 'N ');
        Observer.Expect('EnL1.row', 'N ');
        Observer.Expect('EnL0.row', 'N ');
        Observer.Expect('ZEdL.row', 'N ');
        Observer.Expect('ZEdC.row', 'N ');
        Observer.Expect('ZXL1.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Plus_Empty_OpenEdit()
    // CLAIM: Editable() and Enabled() of the fields of parts on a ListPlus without a source table that says Editable = false, the line table empty, after OpenEdit: Lines, CardP, LinesEd read NYNNNYYNYY. First() and No.: all parts 'N '.
    var
        TP: TestPage "LT PGC Off Plus";
    begin
        InitializeEmpty();
        TP.OpenEdit();
        if TryReadPLines(TP) then
            Observer.Observe('Lines', Row)
        else
            Observer.ObserveError('Lines');
        if TryReadPCardP(TP) then
            Observer.Observe('CardP', Row)
        else
            Observer.ObserveError('CardP');
        if TryReadPLinesEd(TP) then
            Observer.Observe('LinesEd', Row)
        else
            Observer.ObserveError('LinesEd');
        if TryRowPLines(TP) then
            Observer.Observe('Lines.row', Row)
        else
            Observer.ObserveError('Lines.row');
        if TryRowPCardP(TP) then
            Observer.Observe('CardP.row', Row)
        else
            Observer.ObserveError('CardP.row');
        if TryRowPLinesEd(TP) then
            Observer.Observe('LinesEd.row', Row)
        else
            Observer.ObserveError('LinesEd.row');
        TP.Close();
        Observer.Expect('Lines', 'NYNNNYYNYY');
        Observer.Expect('CardP', 'NYNNNYYNYY');
        Observer.Expect('LinesEd', 'NYNNNYYNYY');
        Observer.Expect('Lines.row', 'N ');
        Observer.Expect('CardP.row', 'N ');
        Observer.Expect('LinesEd.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Off_Rows_OpenView()
    // CLAIM: Editable() and Enabled() of the fields of parts on a Card without a source table that says Editable = false, the line table holding one row, after OpenView: CstEdL, CstEdC, CardEn, LinesEd, XL1, XL0, XC1, EnL1, ZEdL, ZEdC, ZXL1 read NYNNNYYNYY; EnL0 read NNNNNNYNNN. First() and No.: CstEdL, CstEdC, CardEn, LinesEd, XL1, XL0, XC1, EnL1, EnL0 'Y L1'; ZEdL, ZEdC, ZXL1 'N '.
    var
        TP: TestPage "LT PGC Off";
    begin
        Initialize();
        TP.OpenView();
        if TryReadOCstEdL(TP) then
            Observer.Observe('CstEdL', Row)
        else
            Observer.ObserveError('CstEdL');
        if TryReadOCstEdC(TP) then
            Observer.Observe('CstEdC', Row)
        else
            Observer.ObserveError('CstEdC');
        if TryReadOCardEn(TP) then
            Observer.Observe('CardEn', Row)
        else
            Observer.ObserveError('CardEn');
        if TryReadOLinesEd(TP) then
            Observer.Observe('LinesEd', Row)
        else
            Observer.ObserveError('LinesEd');
        if TryReadOXL1(TP) then
            Observer.Observe('XL1', Row)
        else
            Observer.ObserveError('XL1');
        if TryReadOXL0(TP) then
            Observer.Observe('XL0', Row)
        else
            Observer.ObserveError('XL0');
        if TryReadOXC1(TP) then
            Observer.Observe('XC1', Row)
        else
            Observer.ObserveError('XC1');
        if TryReadOEnL1(TP) then
            Observer.Observe('EnL1', Row)
        else
            Observer.ObserveError('EnL1');
        if TryReadOEnL0(TP) then
            Observer.Observe('EnL0', Row)
        else
            Observer.ObserveError('EnL0');
        if TryReadOZEdL(TP) then
            Observer.Observe('ZEdL', Row)
        else
            Observer.ObserveError('ZEdL');
        if TryReadOZEdC(TP) then
            Observer.Observe('ZEdC', Row)
        else
            Observer.ObserveError('ZEdC');
        if TryReadOZXL1(TP) then
            Observer.Observe('ZXL1', Row)
        else
            Observer.ObserveError('ZXL1');
        if TryRowOCstEdL(TP) then
            Observer.Observe('CstEdL.row', Row)
        else
            Observer.ObserveError('CstEdL.row');
        if TryRowOCstEdC(TP) then
            Observer.Observe('CstEdC.row', Row)
        else
            Observer.ObserveError('CstEdC.row');
        if TryRowOCardEn(TP) then
            Observer.Observe('CardEn.row', Row)
        else
            Observer.ObserveError('CardEn.row');
        if TryRowOLinesEd(TP) then
            Observer.Observe('LinesEd.row', Row)
        else
            Observer.ObserveError('LinesEd.row');
        if TryRowOXL1(TP) then
            Observer.Observe('XL1.row', Row)
        else
            Observer.ObserveError('XL1.row');
        if TryRowOXL0(TP) then
            Observer.Observe('XL0.row', Row)
        else
            Observer.ObserveError('XL0.row');
        if TryRowOXC1(TP) then
            Observer.Observe('XC1.row', Row)
        else
            Observer.ObserveError('XC1.row');
        if TryRowOEnL1(TP) then
            Observer.Observe('EnL1.row', Row)
        else
            Observer.ObserveError('EnL1.row');
        if TryRowOEnL0(TP) then
            Observer.Observe('EnL0.row', Row)
        else
            Observer.ObserveError('EnL0.row');
        if TryRowOZEdL(TP) then
            Observer.Observe('ZEdL.row', Row)
        else
            Observer.ObserveError('ZEdL.row');
        if TryRowOZEdC(TP) then
            Observer.Observe('ZEdC.row', Row)
        else
            Observer.ObserveError('ZEdC.row');
        if TryRowOZXL1(TP) then
            Observer.Observe('ZXL1.row', Row)
        else
            Observer.ObserveError('ZXL1.row');
        TP.Close();
        Observer.Expect('CstEdL', 'NYNNNYYNYY');
        Observer.Expect('CstEdC', 'NYNNNYYNYY');
        Observer.Expect('CardEn', 'NYNNNYYNYY');
        Observer.Expect('LinesEd', 'NYNNNYYNYY');
        Observer.Expect('XL1', 'NYNNNYYNYY');
        Observer.Expect('XL0', 'NYNNNYYNYY');
        Observer.Expect('XC1', 'NYNNNYYNYY');
        Observer.Expect('EnL1', 'NYNNNYYNYY');
        Observer.Expect('EnL0', 'NNNNNNYNNN');
        Observer.Expect('ZEdL', 'NYNNNYYNYY');
        Observer.Expect('ZEdC', 'NYNNNYYNYY');
        Observer.Expect('ZXL1', 'NYNNNYYNYY');
        Observer.Expect('CstEdL.row', 'Y L1');
        Observer.Expect('CstEdC.row', 'Y L1');
        Observer.Expect('CardEn.row', 'Y L1');
        Observer.Expect('LinesEd.row', 'Y L1');
        Observer.Expect('XL1.row', 'Y L1');
        Observer.Expect('XL0.row', 'Y L1');
        Observer.Expect('XC1.row', 'Y L1');
        Observer.Expect('EnL1.row', 'Y L1');
        Observer.Expect('EnL0.row', 'Y L1');
        Observer.Expect('ZEdL.row', 'N ');
        Observer.Expect('ZEdC.row', 'N ');
        Observer.Expect('ZXL1.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Off_Empty_OpenView()
    // CLAIM: Editable() and Enabled() of the fields of parts on a Card without a source table that says Editable = false, the line table empty, after OpenView: CstEdL, CstEdC, CardEn, LinesEd, XL1, XL0, XC1, EnL1, ZEdL, ZEdC, ZXL1 read NYNNNYYNYY; EnL0 read NNNNNNYNNN. First() and No.: all parts 'N '.
    var
        TP: TestPage "LT PGC Off";
    begin
        InitializeEmpty();
        TP.OpenView();
        if TryReadOCstEdL(TP) then
            Observer.Observe('CstEdL', Row)
        else
            Observer.ObserveError('CstEdL');
        if TryReadOCstEdC(TP) then
            Observer.Observe('CstEdC', Row)
        else
            Observer.ObserveError('CstEdC');
        if TryReadOCardEn(TP) then
            Observer.Observe('CardEn', Row)
        else
            Observer.ObserveError('CardEn');
        if TryReadOLinesEd(TP) then
            Observer.Observe('LinesEd', Row)
        else
            Observer.ObserveError('LinesEd');
        if TryReadOXL1(TP) then
            Observer.Observe('XL1', Row)
        else
            Observer.ObserveError('XL1');
        if TryReadOXL0(TP) then
            Observer.Observe('XL0', Row)
        else
            Observer.ObserveError('XL0');
        if TryReadOXC1(TP) then
            Observer.Observe('XC1', Row)
        else
            Observer.ObserveError('XC1');
        if TryReadOEnL1(TP) then
            Observer.Observe('EnL1', Row)
        else
            Observer.ObserveError('EnL1');
        if TryReadOEnL0(TP) then
            Observer.Observe('EnL0', Row)
        else
            Observer.ObserveError('EnL0');
        if TryReadOZEdL(TP) then
            Observer.Observe('ZEdL', Row)
        else
            Observer.ObserveError('ZEdL');
        if TryReadOZEdC(TP) then
            Observer.Observe('ZEdC', Row)
        else
            Observer.ObserveError('ZEdC');
        if TryReadOZXL1(TP) then
            Observer.Observe('ZXL1', Row)
        else
            Observer.ObserveError('ZXL1');
        if TryRowOCstEdL(TP) then
            Observer.Observe('CstEdL.row', Row)
        else
            Observer.ObserveError('CstEdL.row');
        if TryRowOCstEdC(TP) then
            Observer.Observe('CstEdC.row', Row)
        else
            Observer.ObserveError('CstEdC.row');
        if TryRowOCardEn(TP) then
            Observer.Observe('CardEn.row', Row)
        else
            Observer.ObserveError('CardEn.row');
        if TryRowOLinesEd(TP) then
            Observer.Observe('LinesEd.row', Row)
        else
            Observer.ObserveError('LinesEd.row');
        if TryRowOXL1(TP) then
            Observer.Observe('XL1.row', Row)
        else
            Observer.ObserveError('XL1.row');
        if TryRowOXL0(TP) then
            Observer.Observe('XL0.row', Row)
        else
            Observer.ObserveError('XL0.row');
        if TryRowOXC1(TP) then
            Observer.Observe('XC1.row', Row)
        else
            Observer.ObserveError('XC1.row');
        if TryRowOEnL1(TP) then
            Observer.Observe('EnL1.row', Row)
        else
            Observer.ObserveError('EnL1.row');
        if TryRowOEnL0(TP) then
            Observer.Observe('EnL0.row', Row)
        else
            Observer.ObserveError('EnL0.row');
        if TryRowOZEdL(TP) then
            Observer.Observe('ZEdL.row', Row)
        else
            Observer.ObserveError('ZEdL.row');
        if TryRowOZEdC(TP) then
            Observer.Observe('ZEdC.row', Row)
        else
            Observer.ObserveError('ZEdC.row');
        if TryRowOZXL1(TP) then
            Observer.Observe('ZXL1.row', Row)
        else
            Observer.ObserveError('ZXL1.row');
        TP.Close();
        Observer.Expect('CstEdL', 'NYNNNYYNYY');
        Observer.Expect('CstEdC', 'NYNNNYYNYY');
        Observer.Expect('CardEn', 'NYNNNYYNYY');
        Observer.Expect('LinesEd', 'NYNNNYYNYY');
        Observer.Expect('XL1', 'NYNNNYYNYY');
        Observer.Expect('XL0', 'NYNNNYYNYY');
        Observer.Expect('XC1', 'NYNNNYYNYY');
        Observer.Expect('EnL1', 'NYNNNYYNYY');
        Observer.Expect('EnL0', 'NNNNNNYNNN');
        Observer.Expect('ZEdL', 'NYNNNYYNYY');
        Observer.Expect('ZEdC', 'NYNNNYYNYY');
        Observer.Expect('ZXL1', 'NYNNNYYNYY');
        Observer.Expect('CstEdL.row', 'N ');
        Observer.Expect('CstEdC.row', 'N ');
        Observer.Expect('CardEn.row', 'N ');
        Observer.Expect('LinesEd.row', 'N ');
        Observer.Expect('XL1.row', 'N ');
        Observer.Expect('XL0.row', 'N ');
        Observer.Expect('XC1.row', 'N ');
        Observer.Expect('EnL1.row', 'N ');
        Observer.Expect('EnL0.row', 'N ');
        Observer.Expect('ZEdL.row', 'N ');
        Observer.Expect('ZEdC.row', 'N ');
        Observer.Expect('ZXL1.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Plus_Empty_OpenView()
    // CLAIM: Editable() and Enabled() of the fields of parts on a ListPlus without a source table that says Editable = false, the line table empty, after OpenView: Lines, CardP, LinesEd read NYNNNYYNYY. First() and No.: all parts 'N '.
    var
        TP: TestPage "LT PGC Off Plus";
    begin
        InitializeEmpty();
        TP.OpenView();
        if TryReadPLines(TP) then
            Observer.Observe('Lines', Row)
        else
            Observer.ObserveError('Lines');
        if TryReadPCardP(TP) then
            Observer.Observe('CardP', Row)
        else
            Observer.ObserveError('CardP');
        if TryReadPLinesEd(TP) then
            Observer.Observe('LinesEd', Row)
        else
            Observer.ObserveError('LinesEd');
        if TryRowPLines(TP) then
            Observer.Observe('Lines.row', Row)
        else
            Observer.ObserveError('Lines.row');
        if TryRowPCardP(TP) then
            Observer.Observe('CardP.row', Row)
        else
            Observer.ObserveError('CardP.row');
        if TryRowPLinesEd(TP) then
            Observer.Observe('LinesEd.row', Row)
        else
            Observer.ObserveError('LinesEd.row');
        TP.Close();
        Observer.Expect('Lines', 'NYNNNYYNYY');
        Observer.Expect('CardP', 'NYNNNYYNYY');
        Observer.Expect('LinesEd', 'NYNNNYYNYY');
        Observer.Expect('Lines.row', 'N ');
        Observer.Expect('CardP.row', 'N ');
        Observer.Expect('LinesEd.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Ro_Caption_OpenView()
    // CLAIM: Editable() and Enabled() of the fields of parts on a Card with a source table that says Editable = false, after OpenView and a Caption() read on the host: Lines read NYNNNYYNYY; the host reads No.. First() and No.: all parts 'Y L1'.
    var
        TP: TestPage "LT PGC Ro";
    begin
        InitializeTwo();
        TP.OpenView();
        Observer.Observe('host', TP."No.".Caption());
        if TryReadRLines(TP) then
            Observer.Observe('Lines', Row)
        else
            Observer.ObserveError('Lines');
        if TryRowRLines(TP) then
            Observer.Observe('Lines.row', Row)
        else
            Observer.ObserveError('Lines.row');
        TP.Close();
        Observer.Expect('host', 'No.');
        Observer.Expect('Lines', 'NYNNNYYNYY');
        Observer.Expect('Lines.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Ro_Visible_OpenView()
    // CLAIM: Editable() and Enabled() of the fields of parts on a Card with a source table that says Editable = false, after OpenView and a Visible() read on the host: Lines read NYNNNYYNYY; the host reads Y. First() and No.: all parts 'Y L1'.
    var
        TP: TestPage "LT PGC Ro";
    begin
        InitializeTwo();
        TP.OpenView();
        Observer.Observe('host', L(TP."No.".Visible()));
        if TryReadRLines(TP) then
            Observer.Observe('Lines', Row)
        else
            Observer.ObserveError('Lines');
        if TryRowRLines(TP) then
            Observer.Observe('Lines.row', Row)
        else
            Observer.ObserveError('Lines.row');
        TP.Close();
        Observer.Expect('host', 'Y');
        Observer.Expect('Lines', 'NYNNNYYNYY');
        Observer.Expect('Lines.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Ro_Enabled_OpenView()
    // CLAIM: Editable() and Enabled() of the fields of parts on a Card with a source table that says Editable = false, after OpenView and an Enabled() read on the host: Lines read NYNNNYYNYY; the host reads Y. First() and No.: all parts 'Y L1'.
    var
        TP: TestPage "LT PGC Ro";
    begin
        InitializeTwo();
        TP.OpenView();
        Observer.Observe('host', L(TP."No.".Enabled()));
        if TryReadRLines(TP) then
            Observer.Observe('Lines', Row)
        else
            Observer.ObserveError('Lines');
        if TryRowRLines(TP) then
            Observer.Observe('Lines.row', Row)
        else
            Observer.ObserveError('Lines.row');
        TP.Close();
        Observer.Expect('host', 'Y');
        Observer.Expect('Lines', 'NYNNNYYNYY');
        Observer.Expect('Lines.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Ro_Filter_OpenView()
    // CLAIM: Editable() and Enabled() of the fields of parts on a Card with a source table that says Editable = false, after OpenView and a Filter set on the host: Lines read NYNNNYYNYY. First() and No.: all parts 'Y L2'.
    var
        TP: TestPage "LT PGC Ro";
    begin
        InitializeTwo();
        TP.OpenView();
        TP.Filter.SetFilter("No.", 'H2');
        if TryReadRLines(TP) then
            Observer.Observe('Lines', Row)
        else
            Observer.ObserveError('Lines');
        if TryRowRLines(TP) then
            Observer.Observe('Lines.row', Row)
        else
            Observer.ObserveError('Lines.row');
        TP.Close();
        Observer.Expect('Lines', 'NYNNNYYNYY');
        Observer.Expect('Lines.row', 'Y L2');
        Observer.Verify();
    end;
}
