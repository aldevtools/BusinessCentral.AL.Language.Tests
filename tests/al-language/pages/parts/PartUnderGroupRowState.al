// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-editable-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); tables 80474 and 80475 and part pages 80474 and 80475 of
//   PartUnderGroupNeighbours.al; own pages 81126 to 81131, page extensions 81126 and 81127, test codeunit 81132
// local object: the host's groups around its part controls, the part controls' links, views and properties, the host's
//   page type, source table and route, and the rows are what the tests measure.
// Probe (al-runner issue 11189, the review of its pull request 11260): the shapes PartUnderGroupNeighbours.al leaves open.
//     views: a SubPageView with where(..) alone and with sorting(..), keeping the row ("1") or none ("0"), on a ListPart
//       (W, S) and a CardPart (CW, CS), linked by field;
//     row state: parts linked by field (Fld), const (Cst), a const filter with no row (CstN), and the views; the host on
//       no record (NoHost: the head table empty, the line stays); the part on a blank new line (New); an empty part on a
//       page without a source table that says Editable = false (EdF, Empty);
//     others: a Document host, a const-linked CardPart, a const link behind the part's own Editable = true or
//       Enabled = true, OpenNew and a trapped Page.Run host, a host without a source table (const and expression parts),
//       and on the pages without a source table that say Editable = false: const links, a CardPart behind Editable =
//       true, a part behind Enabled = true and a part a page extension adds. "Ctl" is the same page without the property.
//   Group prefixes: Plain (no property, the control), Off (group Editable = false), En (group Enabled = false).
//   Each part is read in its own TryFunction, one letter per value (Y or N):
//     <Quantity Editable()><Quantity Enabled()><"No." Editable()><NoteField Editable()><QtyTrue Editable()>
//     <QtyEnTrue Enabled()><Mark Enabled()><TestPart Editable()><TestPart Enabled()><NoteField Enabled()>
//   (NoteField is a page variable). "<part>.row" is <First() result> and the "No." value, read after all letters.
// Result (BC 27.5, 28.5 and 29.0 the same, observe run of this branch's commit 8602034; no read and no row read raised):
//     Off: each part reads as its Plain counterpart, except that Quantity.Editable(), NoteField.Editable() and
//       QtyTrue.Editable() read No ("No." Editable() reads No in both). En: each part reads as its Plain counterpart,
//       except that Quantity.Enabled(), QtyEnTrue.Enabled(), TestPart.Enabled() and NoteField.Enabled() read No. The rows
//       are the same under all three groups. A part with its own Editable = true or Enabled = true reads as the same
//       const-linked part without it. The same holds on the Card, the Document and the host without a source table.
//     EdF: each part reads as on "Ctl", except that Quantity.Editable(), NoteField.Editable(), QtyTrue.Editable() and
//       TestPart.Editable() read No; the rows are the same.
//     Without any of these properties (Plain, Ctl), after OpenEdit and Page.Run the fields read Yes (not "No."), except
//       that a CardPart that shows no row reads Quantity, "No." and QtyTrue Editable() No. After OpenView Quantity,
//       "No." and QtyTrue Editable() and TestPart.Editable() read No on the Card and the Document; on the hosts without a
//       source table only TestPart.Editable() (and, on a CardPart that shows no row, those record fields) read No.
//     Rows: a where(..) view that excludes the line and a const link with no line show no row. With the host on no record
//       no part shows a row, a const-linked one too. After OpenNew the field-linked parts show none and a const-linked
//       one whose value matches a line shows it.
//     New(): after OpenView it raises DB:ClientInsertDenied on every part and the reads stay; after OpenEdit it raises
//       on none, and a CardPart that showed no row then reads its record fields as one with a row.
// Not measured: RunModal, a List host, a ListPlus with these links; New() on a Document host and on the hosts without a
//   source table; a view with a filter other than const (filter(..) or field(..)); a group with an expression; nested
//   groups with these links (PartUnderGroupNeighbours.al measures nesting with a field link); an event subscriber;
//   reads after the host moves to another row or after CurrPage.Editable(..).
// BC versions: 27, 28, 29

page 81126 "LT PGR View Card"
{
    ApplicationArea = All;
    Caption = 'LT PGR View Card';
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
            group(Plain)
            {
                Caption = 'Plain';
                part(PlainW1; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = const(8));
                }
                part(PlainW0; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = const(99));
                }
                part(PlainS1; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = sorting("No.") where(Quantity = const(8));
                }
                part(PlainS0; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = sorting("No.") where(Quantity = const(99));
                }
                part(PlainCW1; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = const(8));
                }
                part(PlainCW0; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = const(99));
                }
                part(PlainCS1; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = sorting("No.") where(Quantity = const(8));
                }
                part(PlainCS0; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = sorting("No.") where(Quantity = const(99));
                }
            }
            group(OffGrp)
            {
                Caption = 'OffGrp';
                Editable = false;
                part(OffW1; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = const(8));
                }
                part(OffW0; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = const(99));
                }
                part(OffS1; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = sorting("No.") where(Quantity = const(8));
                }
                part(OffS0; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = sorting("No.") where(Quantity = const(99));
                }
                part(OffCW1; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = const(8));
                }
                part(OffCW0; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = const(99));
                }
                part(OffCS1; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = sorting("No.") where(Quantity = const(8));
                }
                part(OffCS0; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = sorting("No.") where(Quantity = const(99));
                }
            }
            group(EnGrp)
            {
                Caption = 'EnGrp';
                Enabled = false;
                part(EnW1; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = const(8));
                }
                part(EnW0; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = const(99));
                }
                part(EnS1; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = sorting("No.") where(Quantity = const(8));
                }
                part(EnS0; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = sorting("No.") where(Quantity = const(99));
                }
                part(EnCW1; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = const(8));
                }
                part(EnCW0; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = const(99));
                }
                part(EnCS1; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = sorting("No.") where(Quantity = const(8));
                }
                part(EnCS0; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = sorting("No.") where(Quantity = const(99));
                }
            }
        }
    }
}

page 81127 "LT PGR Link Card"
{
    ApplicationArea = All;
    Caption = 'LT PGR Link Card';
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
            group(Plain)
            {
                Caption = 'Plain';
                part(PlainFld; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                }
                part(PlainCst; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                }
                part(PlainCstN; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('ZZ');
                }
                part(PlainCFld; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                }
                part(PlainCCst; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                }
                part(PlainCCstN; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('ZZ');
                }
            }
            group(OffGrp)
            {
                Caption = 'OffGrp';
                Editable = false;
                part(OffFld; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                }
                part(OffCst; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                }
                part(OffCstN; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('ZZ');
                }
                part(OffCFld; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                }
                part(OffCCst; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                }
                part(OffCCstN; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('ZZ');
                }
                part(OffCstTrue; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                    Editable = true;
                }
                part(OffCCstTrue; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                    Editable = true;
                }
            }
            group(EnGrp)
            {
                Caption = 'EnGrp';
                Enabled = false;
                part(EnFld; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                }
                part(EnCst; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                }
                part(EnCstN; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('ZZ');
                }
                part(EnCFld; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                }
                part(EnCCst; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                }
                part(EnCCstN; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('ZZ');
                }
                part(EnCstTrue; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                    Enabled = true;
                }
                part(EnCCstTrue; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                    Enabled = true;
                }
            }
        }
    }
}

page 81128 "LT PGR Doc"
{
    ApplicationArea = All;
    Caption = 'LT PGR Doc';
    PageType = Document;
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
            group(Plain)
            {
                Caption = 'Plain';
                part(PlainFld; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                }
                part(PlainCst; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                }
                part(PlainCCst; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                }
                part(PlainVw; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = sorting("No.");
                }
                part(PlainCVw; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = sorting("No.");
                }
                part(PlainWhr; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = const(8));
                }
            }
            group(OffGrp)
            {
                Caption = 'OffGrp';
                Editable = false;
                part(OffFld; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                }
                part(OffCst; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                }
                part(OffCCst; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                }
                part(OffVw; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = sorting("No.");
                }
                part(OffCVw; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = sorting("No.");
                }
                part(OffWhr; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = const(8));
                }
                part(OffCstTrue; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                    Editable = true;
                }
            }
            group(EnGrp)
            {
                Caption = 'EnGrp';
                Enabled = false;
                part(EnFld; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                }
                part(EnCst; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                }
                part(EnCCst; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                }
                part(EnVw; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = sorting("No.");
                }
                part(EnCVw; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = sorting("No.");
                }
                part(EnWhr; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = const(8));
                }
            }
        }
    }
}

page 81129 "LT PGR NoSrc"
{
    ApplicationArea = All;
    Caption = 'LT PGR NoSrc';
    PageType = Card;

    layout
    {
        area(Content)
        {
            group(Plain)
            {
                Caption = 'Plain';
                part(PlainCst; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                }
                part(PlainCCst; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                }
                part(PlainExpr; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    Editable = Flag;
                }
                part(PlainExprEn; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    Enabled = Flag;
                }
            }
            group(OffGrp)
            {
                Caption = 'OffGrp';
                Editable = false;
                part(OffCst; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                }
                part(OffCCst; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                }
                part(OffExpr; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    Editable = Flag;
                }
                part(OffExprEn; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    Enabled = Flag;
                }
            }
            group(EnGrp)
            {
                Caption = 'EnGrp';
                Enabled = false;
                part(EnCst; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                }
                part(EnCCst; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                }
                part(EnExpr; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    Editable = Flag;
                }
                part(EnExprEn; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    Enabled = Flag;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Flag := true;
    end;

    var
        Flag: Boolean;
}

page 81130 "LT PGR EdF"
{
    ApplicationArea = All;
    Caption = 'LT PGR EdF';
    PageType = Card;
    Editable = false;

    layout
    {
        area(Content)
        {
            group(Grp)
            {
                Caption = 'Grp';
                part(Lines; "LT PGX Lines")
                {
                    ApplicationArea = All;
                }
                part(CardP; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                }
                part(Cst; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                }
                part(CCst; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                }
                part(CstN; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('ZZ');
                }
                part(CCstN; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('ZZ');
                }
                part(CardTrue; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    Editable = true;
                }
                part(LinesEn; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    Enabled = true;
                }
            }
        }
    }
}

page 81131 "LT PGR Ctl"
{
    ApplicationArea = All;
    Caption = 'LT PGR Ctl';
    PageType = Card;

    layout
    {
        area(Content)
        {
            group(Grp)
            {
                Caption = 'Grp';
                part(Lines; "LT PGX Lines")
                {
                    ApplicationArea = All;
                }
                part(CardP; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                }
                part(Cst; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                }
                part(CCst; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('H1');
                }
                part(CstN; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('ZZ');
                }
                part(CCstN; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = const('ZZ');
                }
                part(CardTrue; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    Editable = true;
                }
                part(LinesEn; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    Enabled = true;
                }
            }
        }
    }
}

pageextension 81126 "LT PGR EdF Ext" extends "LT PGR EdF"
{
    layout
    {
        addlast(Grp)
        {
            part(ExtPart; "LT PGX Lines")
            {
                ApplicationArea = All;
            }
        }
    }
}

pageextension 81127 "LT PGR Ctl Ext" extends "LT PGR Ctl"
{
    layout
    {
        addlast(Grp)
        {
            part(ExtPart; "LT PGX Lines")
            {
                ApplicationArea = All;
            }
        }
    }
}

codeunit 81132 "LT PGR Row Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Row: Text;

    local procedure Initialize()
    var
        Line: Record "LT PGX Line";
        Head: Record "LT PGX Head";
    begin
        Line.DeleteAll();
        Head.DeleteAll();
        Head."No." := 'H1';
        Head.Insert();
        Line."No." := 'L1';
        Line.Quantity := 8;
        Line.Head := 'H1';
        Line.Insert();
    end;

    local procedure RemoveHead()
    var
        Head: Record "LT PGX Head";
    begin
        Head.DeleteAll();
    end;

    local procedure RemoveLines()
    var
        Line: Record "LT PGX Line";
    begin
        Line.DeleteAll();
    end;

    local procedure L(Value: Boolean): Text
    begin
        if Value then
            exit('Y');
        exit('N');
    end;

    [TryFunction]
    local procedure TryOpenV(var TP: TestPage "LT PGR View Card"; Route: Text)
    var
        Head: Record "LT PGX Head";
        HostPage: Page "LT PGR View Card";
    begin
        case Route of
            'OpenEdit':
                TP.OpenEdit();
            'OpenView':
                TP.OpenView();
            'OpenNew':
                TP.OpenNew();
            'PageRun':
                begin
                    Head.Get('H1');
                    TP.Trap();
                    HostPage.SetRecord(Head);
                    HostPage.Run();
                end;
        end;
    end;

    [TryFunction]
    local procedure TryGoToV(var TP: TestPage "LT PGR View Card")
    begin
        TP.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryCloseV(var TP: TestPage "LT PGR View Card")
    begin
        TP.Close();
    end;

    [TryFunction]
    local procedure TryVPlainW1(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.PlainW1.Quantity.Editable()) +
            L(TP.PlainW1.Quantity.Enabled()) +
            L(TP.PlainW1."No.".Editable()) +
            L(TP.PlainW1.NoteField.Editable()) +
            L(TP.PlainW1.QtyTrue.Editable()) +
            L(TP.PlainW1.QtyEnTrue.Enabled()) +
            L(TP.PlainW1.Mark.Enabled()) +
            L(TP.PlainW1.Editable()) +
            L(TP.PlainW1.Enabled()) +
            L(TP.PlainW1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowVPlainW1(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.PlainW1.First()) + ' ' + TP.PlainW1."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewVPlainW1(var TP: TestPage "LT PGR View Card")
    begin
        TP.PlainW1.New();
    end;

    [TryFunction]
    local procedure TryVPlainW0(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.PlainW0.Quantity.Editable()) +
            L(TP.PlainW0.Quantity.Enabled()) +
            L(TP.PlainW0."No.".Editable()) +
            L(TP.PlainW0.NoteField.Editable()) +
            L(TP.PlainW0.QtyTrue.Editable()) +
            L(TP.PlainW0.QtyEnTrue.Enabled()) +
            L(TP.PlainW0.Mark.Enabled()) +
            L(TP.PlainW0.Editable()) +
            L(TP.PlainW0.Enabled()) +
            L(TP.PlainW0.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowVPlainW0(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.PlainW0.First()) + ' ' + TP.PlainW0."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewVPlainW0(var TP: TestPage "LT PGR View Card")
    begin
        TP.PlainW0.New();
    end;

    [TryFunction]
    local procedure TryVPlainS1(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.PlainS1.Quantity.Editable()) +
            L(TP.PlainS1.Quantity.Enabled()) +
            L(TP.PlainS1."No.".Editable()) +
            L(TP.PlainS1.NoteField.Editable()) +
            L(TP.PlainS1.QtyTrue.Editable()) +
            L(TP.PlainS1.QtyEnTrue.Enabled()) +
            L(TP.PlainS1.Mark.Enabled()) +
            L(TP.PlainS1.Editable()) +
            L(TP.PlainS1.Enabled()) +
            L(TP.PlainS1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowVPlainS1(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.PlainS1.First()) + ' ' + TP.PlainS1."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewVPlainS1(var TP: TestPage "LT PGR View Card")
    begin
        TP.PlainS1.New();
    end;

    [TryFunction]
    local procedure TryVPlainS0(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.PlainS0.Quantity.Editable()) +
            L(TP.PlainS0.Quantity.Enabled()) +
            L(TP.PlainS0."No.".Editable()) +
            L(TP.PlainS0.NoteField.Editable()) +
            L(TP.PlainS0.QtyTrue.Editable()) +
            L(TP.PlainS0.QtyEnTrue.Enabled()) +
            L(TP.PlainS0.Mark.Enabled()) +
            L(TP.PlainS0.Editable()) +
            L(TP.PlainS0.Enabled()) +
            L(TP.PlainS0.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowVPlainS0(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.PlainS0.First()) + ' ' + TP.PlainS0."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewVPlainS0(var TP: TestPage "LT PGR View Card")
    begin
        TP.PlainS0.New();
    end;

    [TryFunction]
    local procedure TryVPlainCW1(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.PlainCW1.Quantity.Editable()) +
            L(TP.PlainCW1.Quantity.Enabled()) +
            L(TP.PlainCW1."No.".Editable()) +
            L(TP.PlainCW1.NoteField.Editable()) +
            L(TP.PlainCW1.QtyTrue.Editable()) +
            L(TP.PlainCW1.QtyEnTrue.Enabled()) +
            L(TP.PlainCW1.Mark.Enabled()) +
            L(TP.PlainCW1.Editable()) +
            L(TP.PlainCW1.Enabled()) +
            L(TP.PlainCW1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowVPlainCW1(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.PlainCW1.First()) + ' ' + TP.PlainCW1."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewVPlainCW1(var TP: TestPage "LT PGR View Card")
    begin
        TP.PlainCW1.New();
    end;

    [TryFunction]
    local procedure TryVPlainCW0(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.PlainCW0.Quantity.Editable()) +
            L(TP.PlainCW0.Quantity.Enabled()) +
            L(TP.PlainCW0."No.".Editable()) +
            L(TP.PlainCW0.NoteField.Editable()) +
            L(TP.PlainCW0.QtyTrue.Editable()) +
            L(TP.PlainCW0.QtyEnTrue.Enabled()) +
            L(TP.PlainCW0.Mark.Enabled()) +
            L(TP.PlainCW0.Editable()) +
            L(TP.PlainCW0.Enabled()) +
            L(TP.PlainCW0.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowVPlainCW0(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.PlainCW0.First()) + ' ' + TP.PlainCW0."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewVPlainCW0(var TP: TestPage "LT PGR View Card")
    begin
        TP.PlainCW0.New();
    end;

    [TryFunction]
    local procedure TryVPlainCS1(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.PlainCS1.Quantity.Editable()) +
            L(TP.PlainCS1.Quantity.Enabled()) +
            L(TP.PlainCS1."No.".Editable()) +
            L(TP.PlainCS1.NoteField.Editable()) +
            L(TP.PlainCS1.QtyTrue.Editable()) +
            L(TP.PlainCS1.QtyEnTrue.Enabled()) +
            L(TP.PlainCS1.Mark.Enabled()) +
            L(TP.PlainCS1.Editable()) +
            L(TP.PlainCS1.Enabled()) +
            L(TP.PlainCS1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowVPlainCS1(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.PlainCS1.First()) + ' ' + TP.PlainCS1."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewVPlainCS1(var TP: TestPage "LT PGR View Card")
    begin
        TP.PlainCS1.New();
    end;

    [TryFunction]
    local procedure TryVPlainCS0(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.PlainCS0.Quantity.Editable()) +
            L(TP.PlainCS0.Quantity.Enabled()) +
            L(TP.PlainCS0."No.".Editable()) +
            L(TP.PlainCS0.NoteField.Editable()) +
            L(TP.PlainCS0.QtyTrue.Editable()) +
            L(TP.PlainCS0.QtyEnTrue.Enabled()) +
            L(TP.PlainCS0.Mark.Enabled()) +
            L(TP.PlainCS0.Editable()) +
            L(TP.PlainCS0.Enabled()) +
            L(TP.PlainCS0.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowVPlainCS0(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.PlainCS0.First()) + ' ' + TP.PlainCS0."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewVPlainCS0(var TP: TestPage "LT PGR View Card")
    begin
        TP.PlainCS0.New();
    end;

    local procedure ReadVPlain(var TP: TestPage "LT PGR View Card")
    begin
        if TryVPlainW1(TP) then
            Observer.Observe('PlainW1', Row)
        else
            Observer.ObserveError('PlainW1-err');
        if TryVPlainW0(TP) then
            Observer.Observe('PlainW0', Row)
        else
            Observer.ObserveError('PlainW0-err');
        if TryVPlainS1(TP) then
            Observer.Observe('PlainS1', Row)
        else
            Observer.ObserveError('PlainS1-err');
        if TryVPlainS0(TP) then
            Observer.Observe('PlainS0', Row)
        else
            Observer.ObserveError('PlainS0-err');
        if TryVPlainCW1(TP) then
            Observer.Observe('PlainCW1', Row)
        else
            Observer.ObserveError('PlainCW1-err');
        if TryVPlainCW0(TP) then
            Observer.Observe('PlainCW0', Row)
        else
            Observer.ObserveError('PlainCW0-err');
        if TryVPlainCS1(TP) then
            Observer.Observe('PlainCS1', Row)
        else
            Observer.ObserveError('PlainCS1-err');
        if TryVPlainCS0(TP) then
            Observer.Observe('PlainCS0', Row)
        else
            Observer.ObserveError('PlainCS0-err');
        if TryRowVPlainW1(TP) then
            Observer.Observe('PlainW1.row', Row)
        else
            Observer.ObserveError('PlainW1.row-err');
        if TryRowVPlainW0(TP) then
            Observer.Observe('PlainW0.row', Row)
        else
            Observer.ObserveError('PlainW0.row-err');
        if TryRowVPlainS1(TP) then
            Observer.Observe('PlainS1.row', Row)
        else
            Observer.ObserveError('PlainS1.row-err');
        if TryRowVPlainS0(TP) then
            Observer.Observe('PlainS0.row', Row)
        else
            Observer.ObserveError('PlainS0.row-err');
        if TryRowVPlainCW1(TP) then
            Observer.Observe('PlainCW1.row', Row)
        else
            Observer.ObserveError('PlainCW1.row-err');
        if TryRowVPlainCW0(TP) then
            Observer.Observe('PlainCW0.row', Row)
        else
            Observer.ObserveError('PlainCW0.row-err');
        if TryRowVPlainCS1(TP) then
            Observer.Observe('PlainCS1.row', Row)
        else
            Observer.ObserveError('PlainCS1.row-err');
        if TryRowVPlainCS0(TP) then
            Observer.Observe('PlainCS0.row', Row)
        else
            Observer.ObserveError('PlainCS0.row-err');
    end;

    local procedure NewVPlain(var TP: TestPage "LT PGR View Card")
    begin
        if not TryNewVPlainW1(TP) then
            Observer.ObserveError('PlainW1.new-err');
        if TryVPlainW1(TP) then
            Observer.Observe('PlainW1', Row)
        else
            Observer.ObserveError('PlainW1-err');
        if not TryNewVPlainW0(TP) then
            Observer.ObserveError('PlainW0.new-err');
        if TryVPlainW0(TP) then
            Observer.Observe('PlainW0', Row)
        else
            Observer.ObserveError('PlainW0-err');
        if not TryNewVPlainS1(TP) then
            Observer.ObserveError('PlainS1.new-err');
        if TryVPlainS1(TP) then
            Observer.Observe('PlainS1', Row)
        else
            Observer.ObserveError('PlainS1-err');
        if not TryNewVPlainS0(TP) then
            Observer.ObserveError('PlainS0.new-err');
        if TryVPlainS0(TP) then
            Observer.Observe('PlainS0', Row)
        else
            Observer.ObserveError('PlainS0-err');
        if not TryNewVPlainCW1(TP) then
            Observer.ObserveError('PlainCW1.new-err');
        if TryVPlainCW1(TP) then
            Observer.Observe('PlainCW1', Row)
        else
            Observer.ObserveError('PlainCW1-err');
        if not TryNewVPlainCW0(TP) then
            Observer.ObserveError('PlainCW0.new-err');
        if TryVPlainCW0(TP) then
            Observer.Observe('PlainCW0', Row)
        else
            Observer.ObserveError('PlainCW0-err');
        if not TryNewVPlainCS1(TP) then
            Observer.ObserveError('PlainCS1.new-err');
        if TryVPlainCS1(TP) then
            Observer.Observe('PlainCS1', Row)
        else
            Observer.ObserveError('PlainCS1-err');
        if not TryNewVPlainCS0(TP) then
            Observer.ObserveError('PlainCS0.new-err');
        if TryVPlainCS0(TP) then
            Observer.Observe('PlainCS0', Row)
        else
            Observer.ObserveError('PlainCS0-err');
    end;

    [TryFunction]
    local procedure TryVOffW1(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.OffW1.Quantity.Editable()) +
            L(TP.OffW1.Quantity.Enabled()) +
            L(TP.OffW1."No.".Editable()) +
            L(TP.OffW1.NoteField.Editable()) +
            L(TP.OffW1.QtyTrue.Editable()) +
            L(TP.OffW1.QtyEnTrue.Enabled()) +
            L(TP.OffW1.Mark.Enabled()) +
            L(TP.OffW1.Editable()) +
            L(TP.OffW1.Enabled()) +
            L(TP.OffW1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowVOffW1(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.OffW1.First()) + ' ' + TP.OffW1."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewVOffW1(var TP: TestPage "LT PGR View Card")
    begin
        TP.OffW1.New();
    end;

    [TryFunction]
    local procedure TryVOffW0(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.OffW0.Quantity.Editable()) +
            L(TP.OffW0.Quantity.Enabled()) +
            L(TP.OffW0."No.".Editable()) +
            L(TP.OffW0.NoteField.Editable()) +
            L(TP.OffW0.QtyTrue.Editable()) +
            L(TP.OffW0.QtyEnTrue.Enabled()) +
            L(TP.OffW0.Mark.Enabled()) +
            L(TP.OffW0.Editable()) +
            L(TP.OffW0.Enabled()) +
            L(TP.OffW0.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowVOffW0(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.OffW0.First()) + ' ' + TP.OffW0."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewVOffW0(var TP: TestPage "LT PGR View Card")
    begin
        TP.OffW0.New();
    end;

    [TryFunction]
    local procedure TryVOffS1(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.OffS1.Quantity.Editable()) +
            L(TP.OffS1.Quantity.Enabled()) +
            L(TP.OffS1."No.".Editable()) +
            L(TP.OffS1.NoteField.Editable()) +
            L(TP.OffS1.QtyTrue.Editable()) +
            L(TP.OffS1.QtyEnTrue.Enabled()) +
            L(TP.OffS1.Mark.Enabled()) +
            L(TP.OffS1.Editable()) +
            L(TP.OffS1.Enabled()) +
            L(TP.OffS1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowVOffS1(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.OffS1.First()) + ' ' + TP.OffS1."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewVOffS1(var TP: TestPage "LT PGR View Card")
    begin
        TP.OffS1.New();
    end;

    [TryFunction]
    local procedure TryVOffS0(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.OffS0.Quantity.Editable()) +
            L(TP.OffS0.Quantity.Enabled()) +
            L(TP.OffS0."No.".Editable()) +
            L(TP.OffS0.NoteField.Editable()) +
            L(TP.OffS0.QtyTrue.Editable()) +
            L(TP.OffS0.QtyEnTrue.Enabled()) +
            L(TP.OffS0.Mark.Enabled()) +
            L(TP.OffS0.Editable()) +
            L(TP.OffS0.Enabled()) +
            L(TP.OffS0.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowVOffS0(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.OffS0.First()) + ' ' + TP.OffS0."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewVOffS0(var TP: TestPage "LT PGR View Card")
    begin
        TP.OffS0.New();
    end;

    [TryFunction]
    local procedure TryVOffCW1(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.OffCW1.Quantity.Editable()) +
            L(TP.OffCW1.Quantity.Enabled()) +
            L(TP.OffCW1."No.".Editable()) +
            L(TP.OffCW1.NoteField.Editable()) +
            L(TP.OffCW1.QtyTrue.Editable()) +
            L(TP.OffCW1.QtyEnTrue.Enabled()) +
            L(TP.OffCW1.Mark.Enabled()) +
            L(TP.OffCW1.Editable()) +
            L(TP.OffCW1.Enabled()) +
            L(TP.OffCW1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowVOffCW1(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.OffCW1.First()) + ' ' + TP.OffCW1."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewVOffCW1(var TP: TestPage "LT PGR View Card")
    begin
        TP.OffCW1.New();
    end;

    [TryFunction]
    local procedure TryVOffCW0(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.OffCW0.Quantity.Editable()) +
            L(TP.OffCW0.Quantity.Enabled()) +
            L(TP.OffCW0."No.".Editable()) +
            L(TP.OffCW0.NoteField.Editable()) +
            L(TP.OffCW0.QtyTrue.Editable()) +
            L(TP.OffCW0.QtyEnTrue.Enabled()) +
            L(TP.OffCW0.Mark.Enabled()) +
            L(TP.OffCW0.Editable()) +
            L(TP.OffCW0.Enabled()) +
            L(TP.OffCW0.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowVOffCW0(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.OffCW0.First()) + ' ' + TP.OffCW0."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewVOffCW0(var TP: TestPage "LT PGR View Card")
    begin
        TP.OffCW0.New();
    end;

    [TryFunction]
    local procedure TryVOffCS1(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.OffCS1.Quantity.Editable()) +
            L(TP.OffCS1.Quantity.Enabled()) +
            L(TP.OffCS1."No.".Editable()) +
            L(TP.OffCS1.NoteField.Editable()) +
            L(TP.OffCS1.QtyTrue.Editable()) +
            L(TP.OffCS1.QtyEnTrue.Enabled()) +
            L(TP.OffCS1.Mark.Enabled()) +
            L(TP.OffCS1.Editable()) +
            L(TP.OffCS1.Enabled()) +
            L(TP.OffCS1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowVOffCS1(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.OffCS1.First()) + ' ' + TP.OffCS1."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewVOffCS1(var TP: TestPage "LT PGR View Card")
    begin
        TP.OffCS1.New();
    end;

    [TryFunction]
    local procedure TryVOffCS0(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.OffCS0.Quantity.Editable()) +
            L(TP.OffCS0.Quantity.Enabled()) +
            L(TP.OffCS0."No.".Editable()) +
            L(TP.OffCS0.NoteField.Editable()) +
            L(TP.OffCS0.QtyTrue.Editable()) +
            L(TP.OffCS0.QtyEnTrue.Enabled()) +
            L(TP.OffCS0.Mark.Enabled()) +
            L(TP.OffCS0.Editable()) +
            L(TP.OffCS0.Enabled()) +
            L(TP.OffCS0.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowVOffCS0(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.OffCS0.First()) + ' ' + TP.OffCS0."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewVOffCS0(var TP: TestPage "LT PGR View Card")
    begin
        TP.OffCS0.New();
    end;

    local procedure ReadVOff(var TP: TestPage "LT PGR View Card")
    begin
        if TryVOffW1(TP) then
            Observer.Observe('OffW1', Row)
        else
            Observer.ObserveError('OffW1-err');
        if TryVOffW0(TP) then
            Observer.Observe('OffW0', Row)
        else
            Observer.ObserveError('OffW0-err');
        if TryVOffS1(TP) then
            Observer.Observe('OffS1', Row)
        else
            Observer.ObserveError('OffS1-err');
        if TryVOffS0(TP) then
            Observer.Observe('OffS0', Row)
        else
            Observer.ObserveError('OffS0-err');
        if TryVOffCW1(TP) then
            Observer.Observe('OffCW1', Row)
        else
            Observer.ObserveError('OffCW1-err');
        if TryVOffCW0(TP) then
            Observer.Observe('OffCW0', Row)
        else
            Observer.ObserveError('OffCW0-err');
        if TryVOffCS1(TP) then
            Observer.Observe('OffCS1', Row)
        else
            Observer.ObserveError('OffCS1-err');
        if TryVOffCS0(TP) then
            Observer.Observe('OffCS0', Row)
        else
            Observer.ObserveError('OffCS0-err');
        if TryRowVOffW1(TP) then
            Observer.Observe('OffW1.row', Row)
        else
            Observer.ObserveError('OffW1.row-err');
        if TryRowVOffW0(TP) then
            Observer.Observe('OffW0.row', Row)
        else
            Observer.ObserveError('OffW0.row-err');
        if TryRowVOffS1(TP) then
            Observer.Observe('OffS1.row', Row)
        else
            Observer.ObserveError('OffS1.row-err');
        if TryRowVOffS0(TP) then
            Observer.Observe('OffS0.row', Row)
        else
            Observer.ObserveError('OffS0.row-err');
        if TryRowVOffCW1(TP) then
            Observer.Observe('OffCW1.row', Row)
        else
            Observer.ObserveError('OffCW1.row-err');
        if TryRowVOffCW0(TP) then
            Observer.Observe('OffCW0.row', Row)
        else
            Observer.ObserveError('OffCW0.row-err');
        if TryRowVOffCS1(TP) then
            Observer.Observe('OffCS1.row', Row)
        else
            Observer.ObserveError('OffCS1.row-err');
        if TryRowVOffCS0(TP) then
            Observer.Observe('OffCS0.row', Row)
        else
            Observer.ObserveError('OffCS0.row-err');
    end;

    local procedure NewVOff(var TP: TestPage "LT PGR View Card")
    begin
        if not TryNewVOffW1(TP) then
            Observer.ObserveError('OffW1.new-err');
        if TryVOffW1(TP) then
            Observer.Observe('OffW1', Row)
        else
            Observer.ObserveError('OffW1-err');
        if not TryNewVOffW0(TP) then
            Observer.ObserveError('OffW0.new-err');
        if TryVOffW0(TP) then
            Observer.Observe('OffW0', Row)
        else
            Observer.ObserveError('OffW0-err');
        if not TryNewVOffS1(TP) then
            Observer.ObserveError('OffS1.new-err');
        if TryVOffS1(TP) then
            Observer.Observe('OffS1', Row)
        else
            Observer.ObserveError('OffS1-err');
        if not TryNewVOffS0(TP) then
            Observer.ObserveError('OffS0.new-err');
        if TryVOffS0(TP) then
            Observer.Observe('OffS0', Row)
        else
            Observer.ObserveError('OffS0-err');
        if not TryNewVOffCW1(TP) then
            Observer.ObserveError('OffCW1.new-err');
        if TryVOffCW1(TP) then
            Observer.Observe('OffCW1', Row)
        else
            Observer.ObserveError('OffCW1-err');
        if not TryNewVOffCW0(TP) then
            Observer.ObserveError('OffCW0.new-err');
        if TryVOffCW0(TP) then
            Observer.Observe('OffCW0', Row)
        else
            Observer.ObserveError('OffCW0-err');
        if not TryNewVOffCS1(TP) then
            Observer.ObserveError('OffCS1.new-err');
        if TryVOffCS1(TP) then
            Observer.Observe('OffCS1', Row)
        else
            Observer.ObserveError('OffCS1-err');
        if not TryNewVOffCS0(TP) then
            Observer.ObserveError('OffCS0.new-err');
        if TryVOffCS0(TP) then
            Observer.Observe('OffCS0', Row)
        else
            Observer.ObserveError('OffCS0-err');
    end;

    [TryFunction]
    local procedure TryVEnW1(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.EnW1.Quantity.Editable()) +
            L(TP.EnW1.Quantity.Enabled()) +
            L(TP.EnW1."No.".Editable()) +
            L(TP.EnW1.NoteField.Editable()) +
            L(TP.EnW1.QtyTrue.Editable()) +
            L(TP.EnW1.QtyEnTrue.Enabled()) +
            L(TP.EnW1.Mark.Enabled()) +
            L(TP.EnW1.Editable()) +
            L(TP.EnW1.Enabled()) +
            L(TP.EnW1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowVEnW1(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.EnW1.First()) + ' ' + TP.EnW1."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewVEnW1(var TP: TestPage "LT PGR View Card")
    begin
        TP.EnW1.New();
    end;

    [TryFunction]
    local procedure TryVEnW0(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.EnW0.Quantity.Editable()) +
            L(TP.EnW0.Quantity.Enabled()) +
            L(TP.EnW0."No.".Editable()) +
            L(TP.EnW0.NoteField.Editable()) +
            L(TP.EnW0.QtyTrue.Editable()) +
            L(TP.EnW0.QtyEnTrue.Enabled()) +
            L(TP.EnW0.Mark.Enabled()) +
            L(TP.EnW0.Editable()) +
            L(TP.EnW0.Enabled()) +
            L(TP.EnW0.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowVEnW0(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.EnW0.First()) + ' ' + TP.EnW0."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewVEnW0(var TP: TestPage "LT PGR View Card")
    begin
        TP.EnW0.New();
    end;

    [TryFunction]
    local procedure TryVEnS1(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.EnS1.Quantity.Editable()) +
            L(TP.EnS1.Quantity.Enabled()) +
            L(TP.EnS1."No.".Editable()) +
            L(TP.EnS1.NoteField.Editable()) +
            L(TP.EnS1.QtyTrue.Editable()) +
            L(TP.EnS1.QtyEnTrue.Enabled()) +
            L(TP.EnS1.Mark.Enabled()) +
            L(TP.EnS1.Editable()) +
            L(TP.EnS1.Enabled()) +
            L(TP.EnS1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowVEnS1(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.EnS1.First()) + ' ' + TP.EnS1."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewVEnS1(var TP: TestPage "LT PGR View Card")
    begin
        TP.EnS1.New();
    end;

    [TryFunction]
    local procedure TryVEnS0(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.EnS0.Quantity.Editable()) +
            L(TP.EnS0.Quantity.Enabled()) +
            L(TP.EnS0."No.".Editable()) +
            L(TP.EnS0.NoteField.Editable()) +
            L(TP.EnS0.QtyTrue.Editable()) +
            L(TP.EnS0.QtyEnTrue.Enabled()) +
            L(TP.EnS0.Mark.Enabled()) +
            L(TP.EnS0.Editable()) +
            L(TP.EnS0.Enabled()) +
            L(TP.EnS0.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowVEnS0(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.EnS0.First()) + ' ' + TP.EnS0."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewVEnS0(var TP: TestPage "LT PGR View Card")
    begin
        TP.EnS0.New();
    end;

    [TryFunction]
    local procedure TryVEnCW1(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.EnCW1.Quantity.Editable()) +
            L(TP.EnCW1.Quantity.Enabled()) +
            L(TP.EnCW1."No.".Editable()) +
            L(TP.EnCW1.NoteField.Editable()) +
            L(TP.EnCW1.QtyTrue.Editable()) +
            L(TP.EnCW1.QtyEnTrue.Enabled()) +
            L(TP.EnCW1.Mark.Enabled()) +
            L(TP.EnCW1.Editable()) +
            L(TP.EnCW1.Enabled()) +
            L(TP.EnCW1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowVEnCW1(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.EnCW1.First()) + ' ' + TP.EnCW1."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewVEnCW1(var TP: TestPage "LT PGR View Card")
    begin
        TP.EnCW1.New();
    end;

    [TryFunction]
    local procedure TryVEnCW0(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.EnCW0.Quantity.Editable()) +
            L(TP.EnCW0.Quantity.Enabled()) +
            L(TP.EnCW0."No.".Editable()) +
            L(TP.EnCW0.NoteField.Editable()) +
            L(TP.EnCW0.QtyTrue.Editable()) +
            L(TP.EnCW0.QtyEnTrue.Enabled()) +
            L(TP.EnCW0.Mark.Enabled()) +
            L(TP.EnCW0.Editable()) +
            L(TP.EnCW0.Enabled()) +
            L(TP.EnCW0.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowVEnCW0(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.EnCW0.First()) + ' ' + TP.EnCW0."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewVEnCW0(var TP: TestPage "LT PGR View Card")
    begin
        TP.EnCW0.New();
    end;

    [TryFunction]
    local procedure TryVEnCS1(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.EnCS1.Quantity.Editable()) +
            L(TP.EnCS1.Quantity.Enabled()) +
            L(TP.EnCS1."No.".Editable()) +
            L(TP.EnCS1.NoteField.Editable()) +
            L(TP.EnCS1.QtyTrue.Editable()) +
            L(TP.EnCS1.QtyEnTrue.Enabled()) +
            L(TP.EnCS1.Mark.Enabled()) +
            L(TP.EnCS1.Editable()) +
            L(TP.EnCS1.Enabled()) +
            L(TP.EnCS1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowVEnCS1(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.EnCS1.First()) + ' ' + TP.EnCS1."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewVEnCS1(var TP: TestPage "LT PGR View Card")
    begin
        TP.EnCS1.New();
    end;

    [TryFunction]
    local procedure TryVEnCS0(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.EnCS0.Quantity.Editable()) +
            L(TP.EnCS0.Quantity.Enabled()) +
            L(TP.EnCS0."No.".Editable()) +
            L(TP.EnCS0.NoteField.Editable()) +
            L(TP.EnCS0.QtyTrue.Editable()) +
            L(TP.EnCS0.QtyEnTrue.Enabled()) +
            L(TP.EnCS0.Mark.Enabled()) +
            L(TP.EnCS0.Editable()) +
            L(TP.EnCS0.Enabled()) +
            L(TP.EnCS0.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowVEnCS0(var TP: TestPage "LT PGR View Card")
    begin
        Row := L(TP.EnCS0.First()) + ' ' + TP.EnCS0."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewVEnCS0(var TP: TestPage "LT PGR View Card")
    begin
        TP.EnCS0.New();
    end;

    local procedure ReadVEn(var TP: TestPage "LT PGR View Card")
    begin
        if TryVEnW1(TP) then
            Observer.Observe('EnW1', Row)
        else
            Observer.ObserveError('EnW1-err');
        if TryVEnW0(TP) then
            Observer.Observe('EnW0', Row)
        else
            Observer.ObserveError('EnW0-err');
        if TryVEnS1(TP) then
            Observer.Observe('EnS1', Row)
        else
            Observer.ObserveError('EnS1-err');
        if TryVEnS0(TP) then
            Observer.Observe('EnS0', Row)
        else
            Observer.ObserveError('EnS0-err');
        if TryVEnCW1(TP) then
            Observer.Observe('EnCW1', Row)
        else
            Observer.ObserveError('EnCW1-err');
        if TryVEnCW0(TP) then
            Observer.Observe('EnCW0', Row)
        else
            Observer.ObserveError('EnCW0-err');
        if TryVEnCS1(TP) then
            Observer.Observe('EnCS1', Row)
        else
            Observer.ObserveError('EnCS1-err');
        if TryVEnCS0(TP) then
            Observer.Observe('EnCS0', Row)
        else
            Observer.ObserveError('EnCS0-err');
        if TryRowVEnW1(TP) then
            Observer.Observe('EnW1.row', Row)
        else
            Observer.ObserveError('EnW1.row-err');
        if TryRowVEnW0(TP) then
            Observer.Observe('EnW0.row', Row)
        else
            Observer.ObserveError('EnW0.row-err');
        if TryRowVEnS1(TP) then
            Observer.Observe('EnS1.row', Row)
        else
            Observer.ObserveError('EnS1.row-err');
        if TryRowVEnS0(TP) then
            Observer.Observe('EnS0.row', Row)
        else
            Observer.ObserveError('EnS0.row-err');
        if TryRowVEnCW1(TP) then
            Observer.Observe('EnCW1.row', Row)
        else
            Observer.ObserveError('EnCW1.row-err');
        if TryRowVEnCW0(TP) then
            Observer.Observe('EnCW0.row', Row)
        else
            Observer.ObserveError('EnCW0.row-err');
        if TryRowVEnCS1(TP) then
            Observer.Observe('EnCS1.row', Row)
        else
            Observer.ObserveError('EnCS1.row-err');
        if TryRowVEnCS0(TP) then
            Observer.Observe('EnCS0.row', Row)
        else
            Observer.ObserveError('EnCS0.row-err');
    end;

    local procedure NewVEn(var TP: TestPage "LT PGR View Card")
    begin
        if not TryNewVEnW1(TP) then
            Observer.ObserveError('EnW1.new-err');
        if TryVEnW1(TP) then
            Observer.Observe('EnW1', Row)
        else
            Observer.ObserveError('EnW1-err');
        if not TryNewVEnW0(TP) then
            Observer.ObserveError('EnW0.new-err');
        if TryVEnW0(TP) then
            Observer.Observe('EnW0', Row)
        else
            Observer.ObserveError('EnW0-err');
        if not TryNewVEnS1(TP) then
            Observer.ObserveError('EnS1.new-err');
        if TryVEnS1(TP) then
            Observer.Observe('EnS1', Row)
        else
            Observer.ObserveError('EnS1-err');
        if not TryNewVEnS0(TP) then
            Observer.ObserveError('EnS0.new-err');
        if TryVEnS0(TP) then
            Observer.Observe('EnS0', Row)
        else
            Observer.ObserveError('EnS0-err');
        if not TryNewVEnCW1(TP) then
            Observer.ObserveError('EnCW1.new-err');
        if TryVEnCW1(TP) then
            Observer.Observe('EnCW1', Row)
        else
            Observer.ObserveError('EnCW1-err');
        if not TryNewVEnCW0(TP) then
            Observer.ObserveError('EnCW0.new-err');
        if TryVEnCW0(TP) then
            Observer.Observe('EnCW0', Row)
        else
            Observer.ObserveError('EnCW0-err');
        if not TryNewVEnCS1(TP) then
            Observer.ObserveError('EnCS1.new-err');
        if TryVEnCS1(TP) then
            Observer.Observe('EnCS1', Row)
        else
            Observer.ObserveError('EnCS1-err');
        if not TryNewVEnCS0(TP) then
            Observer.ObserveError('EnCS0.new-err');
        if TryVEnCS0(TP) then
            Observer.Observe('EnCS0', Row)
        else
            Observer.ObserveError('EnCS0-err');
    end;

    [Test]
    procedure VPlain_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of parts with a where(..) SubPageView on a Card in a group without properties, after OpenEdit: PlainW1, PlainW0, PlainS1, PlainS0, PlainCW1, PlainCS1 read YYNYYYYYYY; PlainCW0, PlainCS0 read NYNYNYYYYY; PlainW1, PlainS1, PlainCW1, PlainCS1 show a row "L1"; PlainW0, PlainS0, PlainCW0, PlainCS0 show no row.
    var
        TP: TestPage "LT PGR View Card";
    begin
        Initialize();
        if not TryOpenV(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        if not TryGoToV(TP) then
            Observer.ObserveError('goto-err');
        ReadVPlain(TP);
        if not TryCloseV(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('PlainW1', 'YYNYYYYYYY');
        Observer.Expect('PlainW0', 'YYNYYYYYYY');
        Observer.Expect('PlainS1', 'YYNYYYYYYY');
        Observer.Expect('PlainS0', 'YYNYYYYYYY');
        Observer.Expect('PlainCW1', 'YYNYYYYYYY');
        Observer.Expect('PlainCW0', 'NYNYNYYYYY');
        Observer.Expect('PlainCS1', 'YYNYYYYYYY');
        Observer.Expect('PlainCS0', 'NYNYNYYYYY');
        Observer.Expect('PlainW1.row', 'Y L1');
        Observer.Expect('PlainW0.row', 'N ');
        Observer.Expect('PlainS1.row', 'Y L1');
        Observer.Expect('PlainS0.row', 'N ');
        Observer.Expect('PlainCW1.row', 'Y L1');
        Observer.Expect('PlainCW0.row', 'N ');
        Observer.Expect('PlainCS1.row', 'Y L1');
        Observer.Expect('PlainCS0.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure VPlain_NoHost_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of parts with a where(..) SubPageView on a Card in a group without properties, the host on no record, after OpenEdit: PlainW1, PlainW0, PlainS1, PlainS0 read YYNYYYYYYY; PlainCW1, PlainCW0, PlainCS1, PlainCS0 read NYNYNYYYYY; every part shows no row.
    var
        TP: TestPage "LT PGR View Card";
    begin
        Initialize();
        RemoveHead();
        if not TryOpenV(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        ReadVPlain(TP);
        if not TryCloseV(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('PlainW1', 'YYNYYYYYYY');
        Observer.Expect('PlainW0', 'YYNYYYYYYY');
        Observer.Expect('PlainS1', 'YYNYYYYYYY');
        Observer.Expect('PlainS0', 'YYNYYYYYYY');
        Observer.Expect('PlainCW1', 'NYNYNYYYYY');
        Observer.Expect('PlainCW0', 'NYNYNYYYYY');
        Observer.Expect('PlainCS1', 'NYNYNYYYYY');
        Observer.Expect('PlainCS0', 'NYNYNYYYYY');
        Observer.Expect('PlainW1.row', 'N ');
        Observer.Expect('PlainW0.row', 'N ');
        Observer.Expect('PlainS1.row', 'N ');
        Observer.Expect('PlainS0.row', 'N ');
        Observer.Expect('PlainCW1.row', 'N ');
        Observer.Expect('PlainCW0.row', 'N ');
        Observer.Expect('PlainCS1.row', 'N ');
        Observer.Expect('PlainCS0.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure VPlain_New_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of parts with a where(..) SubPageView on a Card in a group without properties, each part after New(), after OpenEdit: every part reads YYNYYYYYYY.
    var
        TP: TestPage "LT PGR View Card";
    begin
        Initialize();
        if not TryOpenV(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        if not TryGoToV(TP) then
            Observer.ObserveError('goto-err');
        NewVPlain(TP);
        if not TryCloseV(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('PlainW1', 'YYNYYYYYYY');
        Observer.Expect('PlainW0', 'YYNYYYYYYY');
        Observer.Expect('PlainS1', 'YYNYYYYYYY');
        Observer.Expect('PlainS0', 'YYNYYYYYYY');
        Observer.Expect('PlainCW1', 'YYNYYYYYYY');
        Observer.Expect('PlainCW0', 'YYNYYYYYYY');
        Observer.Expect('PlainCS1', 'YYNYYYYYYY');
        Observer.Expect('PlainCS0', 'YYNYYYYYYY');
        Observer.Verify();
    end;

    [Test]
    procedure VPlain_OpenView()
    // CLAIM: Editable() and Enabled() of fields of parts with a where(..) SubPageView on a Card in a group without properties, after OpenView: every part reads NYNYNYYNYY; PlainW1, PlainS1, PlainCW1, PlainCS1 show a row "L1"; PlainW0, PlainS0, PlainCW0, PlainCS0 show no row.
    var
        TP: TestPage "LT PGR View Card";
    begin
        Initialize();
        if not TryOpenV(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        if not TryGoToV(TP) then
            Observer.ObserveError('goto-err');
        ReadVPlain(TP);
        if not TryCloseV(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('PlainW1', 'NYNYNYYNYY');
        Observer.Expect('PlainW0', 'NYNYNYYNYY');
        Observer.Expect('PlainS1', 'NYNYNYYNYY');
        Observer.Expect('PlainS0', 'NYNYNYYNYY');
        Observer.Expect('PlainCW1', 'NYNYNYYNYY');
        Observer.Expect('PlainCW0', 'NYNYNYYNYY');
        Observer.Expect('PlainCS1', 'NYNYNYYNYY');
        Observer.Expect('PlainCS0', 'NYNYNYYNYY');
        Observer.Expect('PlainW1.row', 'Y L1');
        Observer.Expect('PlainW0.row', 'N ');
        Observer.Expect('PlainS1.row', 'Y L1');
        Observer.Expect('PlainS0.row', 'N ');
        Observer.Expect('PlainCW1.row', 'Y L1');
        Observer.Expect('PlainCW0.row', 'N ');
        Observer.Expect('PlainCS1.row', 'Y L1');
        Observer.Expect('PlainCS0.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure VPlain_NoHost_OpenView()
    // CLAIM: Editable() and Enabled() of fields of parts with a where(..) SubPageView on a Card in a group without properties, the host on no record, after OpenView: every part reads NYNYNYYNYY; every part shows no row.
    var
        TP: TestPage "LT PGR View Card";
    begin
        Initialize();
        RemoveHead();
        if not TryOpenV(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        ReadVPlain(TP);
        if not TryCloseV(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('PlainW1', 'NYNYNYYNYY');
        Observer.Expect('PlainW0', 'NYNYNYYNYY');
        Observer.Expect('PlainS1', 'NYNYNYYNYY');
        Observer.Expect('PlainS0', 'NYNYNYYNYY');
        Observer.Expect('PlainCW1', 'NYNYNYYNYY');
        Observer.Expect('PlainCW0', 'NYNYNYYNYY');
        Observer.Expect('PlainCS1', 'NYNYNYYNYY');
        Observer.Expect('PlainCS0', 'NYNYNYYNYY');
        Observer.Expect('PlainW1.row', 'N ');
        Observer.Expect('PlainW0.row', 'N ');
        Observer.Expect('PlainS1.row', 'N ');
        Observer.Expect('PlainS0.row', 'N ');
        Observer.Expect('PlainCW1.row', 'N ');
        Observer.Expect('PlainCW0.row', 'N ');
        Observer.Expect('PlainCS1.row', 'N ');
        Observer.Expect('PlainCS0.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure VPlain_New_OpenView()
    // CLAIM: Editable() and Enabled() of fields of parts with a where(..) SubPageView on a Card in a group without properties, each part after New(), after OpenView: New() raises DB:ClientInsertDenied ("Insert is not allowed") on 8 parts; every part reads NYNYNYYNYY.
    var
        TP: TestPage "LT PGR View Card";
    begin
        Initialize();
        if not TryOpenV(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        if not TryGoToV(TP) then
            Observer.ObserveError('goto-err');
        NewVPlain(TP);
        if not TryCloseV(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('PlainW1.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Lines, Id = 80474.');
        Observer.Expect('PlainW1.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('PlainW1', 'NYNYNYYNYY');
        Observer.Expect('PlainW0.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Lines, Id = 80474.');
        Observer.Expect('PlainW0.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('PlainW0', 'NYNYNYYNYY');
        Observer.Expect('PlainS1.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Lines, Id = 80474.');
        Observer.Expect('PlainS1.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('PlainS1', 'NYNYNYYNYY');
        Observer.Expect('PlainS0.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Lines, Id = 80474.');
        Observer.Expect('PlainS0.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('PlainS0', 'NYNYNYYNYY');
        Observer.Expect('PlainCW1.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Line Card, Id = 80475.');
        Observer.Expect('PlainCW1.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('PlainCW1', 'NYNYNYYNYY');
        Observer.Expect('PlainCW0.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Line Card, Id = 80475.');
        Observer.Expect('PlainCW0.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('PlainCW0', 'NYNYNYYNYY');
        Observer.Expect('PlainCS1.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Line Card, Id = 80475.');
        Observer.Expect('PlainCS1.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('PlainCS1', 'NYNYNYYNYY');
        Observer.Expect('PlainCS0.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Line Card, Id = 80475.');
        Observer.Expect('PlainCS0.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('PlainCS0', 'NYNYNYYNYY');
        Observer.Verify();
    end;

    [Test]
    procedure VPlain_OpenNew()
    // CLAIM: Editable() and Enabled() of fields of parts with a where(..) SubPageView on a Card in a group without properties, after OpenNew: PlainW1, PlainW0, PlainS1, PlainS0 read YYNYYYYYYY; PlainCW1, PlainCW0, PlainCS1, PlainCS0 read NYNYNYYYYY; every part shows no row.
    var
        TP: TestPage "LT PGR View Card";
    begin
        Initialize();
        if not TryOpenV(TP, 'OpenNew') then
            Observer.ObserveError('open-err');
        ReadVPlain(TP);
        if not TryCloseV(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('PlainW1', 'YYNYYYYYYY');
        Observer.Expect('PlainW0', 'YYNYYYYYYY');
        Observer.Expect('PlainS1', 'YYNYYYYYYY');
        Observer.Expect('PlainS0', 'YYNYYYYYYY');
        Observer.Expect('PlainCW1', 'NYNYNYYYYY');
        Observer.Expect('PlainCW0', 'NYNYNYYYYY');
        Observer.Expect('PlainCS1', 'NYNYNYYYYY');
        Observer.Expect('PlainCS0', 'NYNYNYYYYY');
        Observer.Expect('PlainW1.row', 'N ');
        Observer.Expect('PlainW0.row', 'N ');
        Observer.Expect('PlainS1.row', 'N ');
        Observer.Expect('PlainS0.row', 'N ');
        Observer.Expect('PlainCW1.row', 'N ');
        Observer.Expect('PlainCW0.row', 'N ');
        Observer.Expect('PlainCS1.row', 'N ');
        Observer.Expect('PlainCS0.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure VPlain_PageRun()
    // CLAIM: Editable() and Enabled() of fields of parts with a where(..) SubPageView on a Card in a group without properties, after PageRun: PlainW1, PlainW0, PlainS1, PlainS0, PlainCW1, PlainCS1 read YYNYYYYYYY; PlainCW0, PlainCS0 read NYNYNYYYYY; PlainW1, PlainS1, PlainCW1, PlainCS1 show a row "L1"; PlainW0, PlainS0, PlainCW0, PlainCS0 show no row.
    var
        TP: TestPage "LT PGR View Card";
    begin
        Initialize();
        if not TryOpenV(TP, 'PageRun') then
            Observer.ObserveError('open-err');
        ReadVPlain(TP);
        if not TryCloseV(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('PlainW1', 'YYNYYYYYYY');
        Observer.Expect('PlainW0', 'YYNYYYYYYY');
        Observer.Expect('PlainS1', 'YYNYYYYYYY');
        Observer.Expect('PlainS0', 'YYNYYYYYYY');
        Observer.Expect('PlainCW1', 'YYNYYYYYYY');
        Observer.Expect('PlainCW0', 'NYNYNYYYYY');
        Observer.Expect('PlainCS1', 'YYNYYYYYYY');
        Observer.Expect('PlainCS0', 'NYNYNYYYYY');
        Observer.Expect('PlainW1.row', 'Y L1');
        Observer.Expect('PlainW0.row', 'N ');
        Observer.Expect('PlainS1.row', 'Y L1');
        Observer.Expect('PlainS0.row', 'N ');
        Observer.Expect('PlainCW1.row', 'Y L1');
        Observer.Expect('PlainCW0.row', 'N ');
        Observer.Expect('PlainCS1.row', 'Y L1');
        Observer.Expect('PlainCS0.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure VOff_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of parts with a where(..) SubPageView on a Card in a group with Editable = false, after OpenEdit: every part reads NYNNNYYYYY; OffW1, OffS1, OffCW1, OffCS1 show a row "L1"; OffW0, OffS0, OffCW0, OffCS0 show no row.
    var
        TP: TestPage "LT PGR View Card";
    begin
        Initialize();
        if not TryOpenV(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        if not TryGoToV(TP) then
            Observer.ObserveError('goto-err');
        ReadVOff(TP);
        if not TryCloseV(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('OffW1', 'NYNNNYYYYY');
        Observer.Expect('OffW0', 'NYNNNYYYYY');
        Observer.Expect('OffS1', 'NYNNNYYYYY');
        Observer.Expect('OffS0', 'NYNNNYYYYY');
        Observer.Expect('OffCW1', 'NYNNNYYYYY');
        Observer.Expect('OffCW0', 'NYNNNYYYYY');
        Observer.Expect('OffCS1', 'NYNNNYYYYY');
        Observer.Expect('OffCS0', 'NYNNNYYYYY');
        Observer.Expect('OffW1.row', 'Y L1');
        Observer.Expect('OffW0.row', 'N ');
        Observer.Expect('OffS1.row', 'Y L1');
        Observer.Expect('OffS0.row', 'N ');
        Observer.Expect('OffCW1.row', 'Y L1');
        Observer.Expect('OffCW0.row', 'N ');
        Observer.Expect('OffCS1.row', 'Y L1');
        Observer.Expect('OffCS0.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure VOff_NoHost_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of parts with a where(..) SubPageView on a Card in a group with Editable = false, the host on no record, after OpenEdit: every part reads NYNNNYYYYY; every part shows no row.
    var
        TP: TestPage "LT PGR View Card";
    begin
        Initialize();
        RemoveHead();
        if not TryOpenV(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        ReadVOff(TP);
        if not TryCloseV(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('OffW1', 'NYNNNYYYYY');
        Observer.Expect('OffW0', 'NYNNNYYYYY');
        Observer.Expect('OffS1', 'NYNNNYYYYY');
        Observer.Expect('OffS0', 'NYNNNYYYYY');
        Observer.Expect('OffCW1', 'NYNNNYYYYY');
        Observer.Expect('OffCW0', 'NYNNNYYYYY');
        Observer.Expect('OffCS1', 'NYNNNYYYYY');
        Observer.Expect('OffCS0', 'NYNNNYYYYY');
        Observer.Expect('OffW1.row', 'N ');
        Observer.Expect('OffW0.row', 'N ');
        Observer.Expect('OffS1.row', 'N ');
        Observer.Expect('OffS0.row', 'N ');
        Observer.Expect('OffCW1.row', 'N ');
        Observer.Expect('OffCW0.row', 'N ');
        Observer.Expect('OffCS1.row', 'N ');
        Observer.Expect('OffCS0.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure VOff_New_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of parts with a where(..) SubPageView on a Card in a group with Editable = false, each part after New(), after OpenEdit: every part reads NYNNNYYYYY.
    var
        TP: TestPage "LT PGR View Card";
    begin
        Initialize();
        if not TryOpenV(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        if not TryGoToV(TP) then
            Observer.ObserveError('goto-err');
        NewVOff(TP);
        if not TryCloseV(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('OffW1', 'NYNNNYYYYY');
        Observer.Expect('OffW0', 'NYNNNYYYYY');
        Observer.Expect('OffS1', 'NYNNNYYYYY');
        Observer.Expect('OffS0', 'NYNNNYYYYY');
        Observer.Expect('OffCW1', 'NYNNNYYYYY');
        Observer.Expect('OffCW0', 'NYNNNYYYYY');
        Observer.Expect('OffCS1', 'NYNNNYYYYY');
        Observer.Expect('OffCS0', 'NYNNNYYYYY');
        Observer.Verify();
    end;

    [Test]
    procedure VOff_OpenView()
    // CLAIM: Editable() and Enabled() of fields of parts with a where(..) SubPageView on a Card in a group with Editable = false, after OpenView: every part reads NYNNNYYNYY; OffW1, OffS1, OffCW1, OffCS1 show a row "L1"; OffW0, OffS0, OffCW0, OffCS0 show no row.
    var
        TP: TestPage "LT PGR View Card";
    begin
        Initialize();
        if not TryOpenV(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        if not TryGoToV(TP) then
            Observer.ObserveError('goto-err');
        ReadVOff(TP);
        if not TryCloseV(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('OffW1', 'NYNNNYYNYY');
        Observer.Expect('OffW0', 'NYNNNYYNYY');
        Observer.Expect('OffS1', 'NYNNNYYNYY');
        Observer.Expect('OffS0', 'NYNNNYYNYY');
        Observer.Expect('OffCW1', 'NYNNNYYNYY');
        Observer.Expect('OffCW0', 'NYNNNYYNYY');
        Observer.Expect('OffCS1', 'NYNNNYYNYY');
        Observer.Expect('OffCS0', 'NYNNNYYNYY');
        Observer.Expect('OffW1.row', 'Y L1');
        Observer.Expect('OffW0.row', 'N ');
        Observer.Expect('OffS1.row', 'Y L1');
        Observer.Expect('OffS0.row', 'N ');
        Observer.Expect('OffCW1.row', 'Y L1');
        Observer.Expect('OffCW0.row', 'N ');
        Observer.Expect('OffCS1.row', 'Y L1');
        Observer.Expect('OffCS0.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure VOff_NoHost_OpenView()
    // CLAIM: Editable() and Enabled() of fields of parts with a where(..) SubPageView on a Card in a group with Editable = false, the host on no record, after OpenView: every part reads NYNNNYYNYY; every part shows no row.
    var
        TP: TestPage "LT PGR View Card";
    begin
        Initialize();
        RemoveHead();
        if not TryOpenV(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        ReadVOff(TP);
        if not TryCloseV(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('OffW1', 'NYNNNYYNYY');
        Observer.Expect('OffW0', 'NYNNNYYNYY');
        Observer.Expect('OffS1', 'NYNNNYYNYY');
        Observer.Expect('OffS0', 'NYNNNYYNYY');
        Observer.Expect('OffCW1', 'NYNNNYYNYY');
        Observer.Expect('OffCW0', 'NYNNNYYNYY');
        Observer.Expect('OffCS1', 'NYNNNYYNYY');
        Observer.Expect('OffCS0', 'NYNNNYYNYY');
        Observer.Expect('OffW1.row', 'N ');
        Observer.Expect('OffW0.row', 'N ');
        Observer.Expect('OffS1.row', 'N ');
        Observer.Expect('OffS0.row', 'N ');
        Observer.Expect('OffCW1.row', 'N ');
        Observer.Expect('OffCW0.row', 'N ');
        Observer.Expect('OffCS1.row', 'N ');
        Observer.Expect('OffCS0.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure VOff_New_OpenView()
    // CLAIM: Editable() and Enabled() of fields of parts with a where(..) SubPageView on a Card in a group with Editable = false, each part after New(), after OpenView: New() raises DB:ClientInsertDenied ("Insert is not allowed") on 8 parts; every part reads NYNNNYYNYY.
    var
        TP: TestPage "LT PGR View Card";
    begin
        Initialize();
        if not TryOpenV(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        if not TryGoToV(TP) then
            Observer.ObserveError('goto-err');
        NewVOff(TP);
        if not TryCloseV(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('OffW1.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Lines, Id = 80474.');
        Observer.Expect('OffW1.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('OffW1', 'NYNNNYYNYY');
        Observer.Expect('OffW0.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Lines, Id = 80474.');
        Observer.Expect('OffW0.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('OffW0', 'NYNNNYYNYY');
        Observer.Expect('OffS1.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Lines, Id = 80474.');
        Observer.Expect('OffS1.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('OffS1', 'NYNNNYYNYY');
        Observer.Expect('OffS0.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Lines, Id = 80474.');
        Observer.Expect('OffS0.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('OffS0', 'NYNNNYYNYY');
        Observer.Expect('OffCW1.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Line Card, Id = 80475.');
        Observer.Expect('OffCW1.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('OffCW1', 'NYNNNYYNYY');
        Observer.Expect('OffCW0.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Line Card, Id = 80475.');
        Observer.Expect('OffCW0.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('OffCW0', 'NYNNNYYNYY');
        Observer.Expect('OffCS1.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Line Card, Id = 80475.');
        Observer.Expect('OffCS1.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('OffCS1', 'NYNNNYYNYY');
        Observer.Expect('OffCS0.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Line Card, Id = 80475.');
        Observer.Expect('OffCS0.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('OffCS0', 'NYNNNYYNYY');
        Observer.Verify();
    end;

    [Test]
    procedure VOff_OpenNew()
    // CLAIM: Editable() and Enabled() of fields of parts with a where(..) SubPageView on a Card in a group with Editable = false, after OpenNew: every part reads NYNNNYYYYY; every part shows no row.
    var
        TP: TestPage "LT PGR View Card";
    begin
        Initialize();
        if not TryOpenV(TP, 'OpenNew') then
            Observer.ObserveError('open-err');
        ReadVOff(TP);
        if not TryCloseV(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('OffW1', 'NYNNNYYYYY');
        Observer.Expect('OffW0', 'NYNNNYYYYY');
        Observer.Expect('OffS1', 'NYNNNYYYYY');
        Observer.Expect('OffS0', 'NYNNNYYYYY');
        Observer.Expect('OffCW1', 'NYNNNYYYYY');
        Observer.Expect('OffCW0', 'NYNNNYYYYY');
        Observer.Expect('OffCS1', 'NYNNNYYYYY');
        Observer.Expect('OffCS0', 'NYNNNYYYYY');
        Observer.Expect('OffW1.row', 'N ');
        Observer.Expect('OffW0.row', 'N ');
        Observer.Expect('OffS1.row', 'N ');
        Observer.Expect('OffS0.row', 'N ');
        Observer.Expect('OffCW1.row', 'N ');
        Observer.Expect('OffCW0.row', 'N ');
        Observer.Expect('OffCS1.row', 'N ');
        Observer.Expect('OffCS0.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure VOff_PageRun()
    // CLAIM: Editable() and Enabled() of fields of parts with a where(..) SubPageView on a Card in a group with Editable = false, after PageRun: every part reads NYNNNYYYYY; OffW1, OffS1, OffCW1, OffCS1 show a row "L1"; OffW0, OffS0, OffCW0, OffCS0 show no row.
    var
        TP: TestPage "LT PGR View Card";
    begin
        Initialize();
        if not TryOpenV(TP, 'PageRun') then
            Observer.ObserveError('open-err');
        ReadVOff(TP);
        if not TryCloseV(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('OffW1', 'NYNNNYYYYY');
        Observer.Expect('OffW0', 'NYNNNYYYYY');
        Observer.Expect('OffS1', 'NYNNNYYYYY');
        Observer.Expect('OffS0', 'NYNNNYYYYY');
        Observer.Expect('OffCW1', 'NYNNNYYYYY');
        Observer.Expect('OffCW0', 'NYNNNYYYYY');
        Observer.Expect('OffCS1', 'NYNNNYYYYY');
        Observer.Expect('OffCS0', 'NYNNNYYYYY');
        Observer.Expect('OffW1.row', 'Y L1');
        Observer.Expect('OffW0.row', 'N ');
        Observer.Expect('OffS1.row', 'Y L1');
        Observer.Expect('OffS0.row', 'N ');
        Observer.Expect('OffCW1.row', 'Y L1');
        Observer.Expect('OffCW0.row', 'N ');
        Observer.Expect('OffCS1.row', 'Y L1');
        Observer.Expect('OffCS0.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure VEn_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of parts with a where(..) SubPageView on a Card in a group with Enabled = false, after OpenEdit: EnW1, EnW0, EnS1, EnS0, EnCW1, EnCS1 read YNNYYNYYNN; EnCW0, EnCS0 read NNNYNNYYNN; EnW1, EnS1, EnCW1, EnCS1 show a row "L1"; EnW0, EnS0, EnCW0, EnCS0 show no row.
    var
        TP: TestPage "LT PGR View Card";
    begin
        Initialize();
        if not TryOpenV(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        if not TryGoToV(TP) then
            Observer.ObserveError('goto-err');
        ReadVEn(TP);
        if not TryCloseV(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('EnW1', 'YNNYYNYYNN');
        Observer.Expect('EnW0', 'YNNYYNYYNN');
        Observer.Expect('EnS1', 'YNNYYNYYNN');
        Observer.Expect('EnS0', 'YNNYYNYYNN');
        Observer.Expect('EnCW1', 'YNNYYNYYNN');
        Observer.Expect('EnCW0', 'NNNYNNYYNN');
        Observer.Expect('EnCS1', 'YNNYYNYYNN');
        Observer.Expect('EnCS0', 'NNNYNNYYNN');
        Observer.Expect('EnW1.row', 'Y L1');
        Observer.Expect('EnW0.row', 'N ');
        Observer.Expect('EnS1.row', 'Y L1');
        Observer.Expect('EnS0.row', 'N ');
        Observer.Expect('EnCW1.row', 'Y L1');
        Observer.Expect('EnCW0.row', 'N ');
        Observer.Expect('EnCS1.row', 'Y L1');
        Observer.Expect('EnCS0.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure VEn_NoHost_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of parts with a where(..) SubPageView on a Card in a group with Enabled = false, the host on no record, after OpenEdit: EnW1, EnW0, EnS1, EnS0 read YNNYYNYYNN; EnCW1, EnCW0, EnCS1, EnCS0 read NNNYNNYYNN; every part shows no row.
    var
        TP: TestPage "LT PGR View Card";
    begin
        Initialize();
        RemoveHead();
        if not TryOpenV(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        ReadVEn(TP);
        if not TryCloseV(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('EnW1', 'YNNYYNYYNN');
        Observer.Expect('EnW0', 'YNNYYNYYNN');
        Observer.Expect('EnS1', 'YNNYYNYYNN');
        Observer.Expect('EnS0', 'YNNYYNYYNN');
        Observer.Expect('EnCW1', 'NNNYNNYYNN');
        Observer.Expect('EnCW0', 'NNNYNNYYNN');
        Observer.Expect('EnCS1', 'NNNYNNYYNN');
        Observer.Expect('EnCS0', 'NNNYNNYYNN');
        Observer.Expect('EnW1.row', 'N ');
        Observer.Expect('EnW0.row', 'N ');
        Observer.Expect('EnS1.row', 'N ');
        Observer.Expect('EnS0.row', 'N ');
        Observer.Expect('EnCW1.row', 'N ');
        Observer.Expect('EnCW0.row', 'N ');
        Observer.Expect('EnCS1.row', 'N ');
        Observer.Expect('EnCS0.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure VEn_New_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of parts with a where(..) SubPageView on a Card in a group with Enabled = false, each part after New(), after OpenEdit: every part reads YNNYYNYYNN.
    var
        TP: TestPage "LT PGR View Card";
    begin
        Initialize();
        if not TryOpenV(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        if not TryGoToV(TP) then
            Observer.ObserveError('goto-err');
        NewVEn(TP);
        if not TryCloseV(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('EnW1', 'YNNYYNYYNN');
        Observer.Expect('EnW0', 'YNNYYNYYNN');
        Observer.Expect('EnS1', 'YNNYYNYYNN');
        Observer.Expect('EnS0', 'YNNYYNYYNN');
        Observer.Expect('EnCW1', 'YNNYYNYYNN');
        Observer.Expect('EnCW0', 'YNNYYNYYNN');
        Observer.Expect('EnCS1', 'YNNYYNYYNN');
        Observer.Expect('EnCS0', 'YNNYYNYYNN');
        Observer.Verify();
    end;

    [Test]
    procedure VEn_OpenView()
    // CLAIM: Editable() and Enabled() of fields of parts with a where(..) SubPageView on a Card in a group with Enabled = false, after OpenView: every part reads NNNYNNYNNN; EnW1, EnS1, EnCW1, EnCS1 show a row "L1"; EnW0, EnS0, EnCW0, EnCS0 show no row.
    var
        TP: TestPage "LT PGR View Card";
    begin
        Initialize();
        if not TryOpenV(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        if not TryGoToV(TP) then
            Observer.ObserveError('goto-err');
        ReadVEn(TP);
        if not TryCloseV(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('EnW1', 'NNNYNNYNNN');
        Observer.Expect('EnW0', 'NNNYNNYNNN');
        Observer.Expect('EnS1', 'NNNYNNYNNN');
        Observer.Expect('EnS0', 'NNNYNNYNNN');
        Observer.Expect('EnCW1', 'NNNYNNYNNN');
        Observer.Expect('EnCW0', 'NNNYNNYNNN');
        Observer.Expect('EnCS1', 'NNNYNNYNNN');
        Observer.Expect('EnCS0', 'NNNYNNYNNN');
        Observer.Expect('EnW1.row', 'Y L1');
        Observer.Expect('EnW0.row', 'N ');
        Observer.Expect('EnS1.row', 'Y L1');
        Observer.Expect('EnS0.row', 'N ');
        Observer.Expect('EnCW1.row', 'Y L1');
        Observer.Expect('EnCW0.row', 'N ');
        Observer.Expect('EnCS1.row', 'Y L1');
        Observer.Expect('EnCS0.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure VEn_NoHost_OpenView()
    // CLAIM: Editable() and Enabled() of fields of parts with a where(..) SubPageView on a Card in a group with Enabled = false, the host on no record, after OpenView: every part reads NNNYNNYNNN; every part shows no row.
    var
        TP: TestPage "LT PGR View Card";
    begin
        Initialize();
        RemoveHead();
        if not TryOpenV(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        ReadVEn(TP);
        if not TryCloseV(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('EnW1', 'NNNYNNYNNN');
        Observer.Expect('EnW0', 'NNNYNNYNNN');
        Observer.Expect('EnS1', 'NNNYNNYNNN');
        Observer.Expect('EnS0', 'NNNYNNYNNN');
        Observer.Expect('EnCW1', 'NNNYNNYNNN');
        Observer.Expect('EnCW0', 'NNNYNNYNNN');
        Observer.Expect('EnCS1', 'NNNYNNYNNN');
        Observer.Expect('EnCS0', 'NNNYNNYNNN');
        Observer.Expect('EnW1.row', 'N ');
        Observer.Expect('EnW0.row', 'N ');
        Observer.Expect('EnS1.row', 'N ');
        Observer.Expect('EnS0.row', 'N ');
        Observer.Expect('EnCW1.row', 'N ');
        Observer.Expect('EnCW0.row', 'N ');
        Observer.Expect('EnCS1.row', 'N ');
        Observer.Expect('EnCS0.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure VEn_New_OpenView()
    // CLAIM: Editable() and Enabled() of fields of parts with a where(..) SubPageView on a Card in a group with Enabled = false, each part after New(), after OpenView: New() raises DB:ClientInsertDenied ("Insert is not allowed") on 8 parts; every part reads NNNYNNYNNN.
    var
        TP: TestPage "LT PGR View Card";
    begin
        Initialize();
        if not TryOpenV(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        if not TryGoToV(TP) then
            Observer.ObserveError('goto-err');
        NewVEn(TP);
        if not TryCloseV(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('EnW1.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Lines, Id = 80474.');
        Observer.Expect('EnW1.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('EnW1', 'NNNYNNYNNN');
        Observer.Expect('EnW0.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Lines, Id = 80474.');
        Observer.Expect('EnW0.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('EnW0', 'NNNYNNYNNN');
        Observer.Expect('EnS1.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Lines, Id = 80474.');
        Observer.Expect('EnS1.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('EnS1', 'NNNYNNYNNN');
        Observer.Expect('EnS0.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Lines, Id = 80474.');
        Observer.Expect('EnS0.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('EnS0', 'NNNYNNYNNN');
        Observer.Expect('EnCW1.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Line Card, Id = 80475.');
        Observer.Expect('EnCW1.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('EnCW1', 'NNNYNNYNNN');
        Observer.Expect('EnCW0.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Line Card, Id = 80475.');
        Observer.Expect('EnCW0.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('EnCW0', 'NNNYNNYNNN');
        Observer.Expect('EnCS1.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Line Card, Id = 80475.');
        Observer.Expect('EnCS1.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('EnCS1', 'NNNYNNYNNN');
        Observer.Expect('EnCS0.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Line Card, Id = 80475.');
        Observer.Expect('EnCS0.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('EnCS0', 'NNNYNNYNNN');
        Observer.Verify();
    end;

    [Test]
    procedure VEn_OpenNew()
    // CLAIM: Editable() and Enabled() of fields of parts with a where(..) SubPageView on a Card in a group with Enabled = false, after OpenNew: EnW1, EnW0, EnS1, EnS0 read YNNYYNYYNN; EnCW1, EnCW0, EnCS1, EnCS0 read NNNYNNYYNN; every part shows no row.
    var
        TP: TestPage "LT PGR View Card";
    begin
        Initialize();
        if not TryOpenV(TP, 'OpenNew') then
            Observer.ObserveError('open-err');
        ReadVEn(TP);
        if not TryCloseV(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('EnW1', 'YNNYYNYYNN');
        Observer.Expect('EnW0', 'YNNYYNYYNN');
        Observer.Expect('EnS1', 'YNNYYNYYNN');
        Observer.Expect('EnS0', 'YNNYYNYYNN');
        Observer.Expect('EnCW1', 'NNNYNNYYNN');
        Observer.Expect('EnCW0', 'NNNYNNYYNN');
        Observer.Expect('EnCS1', 'NNNYNNYYNN');
        Observer.Expect('EnCS0', 'NNNYNNYYNN');
        Observer.Expect('EnW1.row', 'N ');
        Observer.Expect('EnW0.row', 'N ');
        Observer.Expect('EnS1.row', 'N ');
        Observer.Expect('EnS0.row', 'N ');
        Observer.Expect('EnCW1.row', 'N ');
        Observer.Expect('EnCW0.row', 'N ');
        Observer.Expect('EnCS1.row', 'N ');
        Observer.Expect('EnCS0.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure VEn_PageRun()
    // CLAIM: Editable() and Enabled() of fields of parts with a where(..) SubPageView on a Card in a group with Enabled = false, after PageRun: EnW1, EnW0, EnS1, EnS0, EnCW1, EnCS1 read YNNYYNYYNN; EnCW0, EnCS0 read NNNYNNYYNN; EnW1, EnS1, EnCW1, EnCS1 show a row "L1"; EnW0, EnS0, EnCW0, EnCS0 show no row.
    var
        TP: TestPage "LT PGR View Card";
    begin
        Initialize();
        if not TryOpenV(TP, 'PageRun') then
            Observer.ObserveError('open-err');
        ReadVEn(TP);
        if not TryCloseV(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('EnW1', 'YNNYYNYYNN');
        Observer.Expect('EnW0', 'YNNYYNYYNN');
        Observer.Expect('EnS1', 'YNNYYNYYNN');
        Observer.Expect('EnS0', 'YNNYYNYYNN');
        Observer.Expect('EnCW1', 'YNNYYNYYNN');
        Observer.Expect('EnCW0', 'NNNYNNYYNN');
        Observer.Expect('EnCS1', 'YNNYYNYYNN');
        Observer.Expect('EnCS0', 'NNNYNNYYNN');
        Observer.Expect('EnW1.row', 'Y L1');
        Observer.Expect('EnW0.row', 'N ');
        Observer.Expect('EnS1.row', 'Y L1');
        Observer.Expect('EnS0.row', 'N ');
        Observer.Expect('EnCW1.row', 'Y L1');
        Observer.Expect('EnCW0.row', 'N ');
        Observer.Expect('EnCS1.row', 'Y L1');
        Observer.Expect('EnCS0.row', 'N ');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpenK(var TP: TestPage "LT PGR Link Card"; Route: Text)
    var
        Head: Record "LT PGX Head";
        HostPage: Page "LT PGR Link Card";
    begin
        case Route of
            'OpenEdit':
                TP.OpenEdit();
            'OpenView':
                TP.OpenView();
            'OpenNew':
                TP.OpenNew();
            'PageRun':
                begin
                    Head.Get('H1');
                    TP.Trap();
                    HostPage.SetRecord(Head);
                    HostPage.Run();
                end;
        end;
    end;

    [TryFunction]
    local procedure TryGoToK(var TP: TestPage "LT PGR Link Card")
    begin
        TP.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryCloseK(var TP: TestPage "LT PGR Link Card")
    begin
        TP.Close();
    end;

    [TryFunction]
    local procedure TryKPlainFld(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.PlainFld.Quantity.Editable()) +
            L(TP.PlainFld.Quantity.Enabled()) +
            L(TP.PlainFld."No.".Editable()) +
            L(TP.PlainFld.NoteField.Editable()) +
            L(TP.PlainFld.QtyTrue.Editable()) +
            L(TP.PlainFld.QtyEnTrue.Enabled()) +
            L(TP.PlainFld.Mark.Enabled()) +
            L(TP.PlainFld.Editable()) +
            L(TP.PlainFld.Enabled()) +
            L(TP.PlainFld.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowKPlainFld(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.PlainFld.First()) + ' ' + TP.PlainFld."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewKPlainFld(var TP: TestPage "LT PGR Link Card")
    begin
        TP.PlainFld.New();
    end;

    [TryFunction]
    local procedure TryKPlainCst(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.PlainCst.Quantity.Editable()) +
            L(TP.PlainCst.Quantity.Enabled()) +
            L(TP.PlainCst."No.".Editable()) +
            L(TP.PlainCst.NoteField.Editable()) +
            L(TP.PlainCst.QtyTrue.Editable()) +
            L(TP.PlainCst.QtyEnTrue.Enabled()) +
            L(TP.PlainCst.Mark.Enabled()) +
            L(TP.PlainCst.Editable()) +
            L(TP.PlainCst.Enabled()) +
            L(TP.PlainCst.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowKPlainCst(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.PlainCst.First()) + ' ' + TP.PlainCst."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewKPlainCst(var TP: TestPage "LT PGR Link Card")
    begin
        TP.PlainCst.New();
    end;

    [TryFunction]
    local procedure TryKPlainCstN(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.PlainCstN.Quantity.Editable()) +
            L(TP.PlainCstN.Quantity.Enabled()) +
            L(TP.PlainCstN."No.".Editable()) +
            L(TP.PlainCstN.NoteField.Editable()) +
            L(TP.PlainCstN.QtyTrue.Editable()) +
            L(TP.PlainCstN.QtyEnTrue.Enabled()) +
            L(TP.PlainCstN.Mark.Enabled()) +
            L(TP.PlainCstN.Editable()) +
            L(TP.PlainCstN.Enabled()) +
            L(TP.PlainCstN.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowKPlainCstN(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.PlainCstN.First()) + ' ' + TP.PlainCstN."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewKPlainCstN(var TP: TestPage "LT PGR Link Card")
    begin
        TP.PlainCstN.New();
    end;

    [TryFunction]
    local procedure TryKPlainCFld(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.PlainCFld.Quantity.Editable()) +
            L(TP.PlainCFld.Quantity.Enabled()) +
            L(TP.PlainCFld."No.".Editable()) +
            L(TP.PlainCFld.NoteField.Editable()) +
            L(TP.PlainCFld.QtyTrue.Editable()) +
            L(TP.PlainCFld.QtyEnTrue.Enabled()) +
            L(TP.PlainCFld.Mark.Enabled()) +
            L(TP.PlainCFld.Editable()) +
            L(TP.PlainCFld.Enabled()) +
            L(TP.PlainCFld.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowKPlainCFld(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.PlainCFld.First()) + ' ' + TP.PlainCFld."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewKPlainCFld(var TP: TestPage "LT PGR Link Card")
    begin
        TP.PlainCFld.New();
    end;

    [TryFunction]
    local procedure TryKPlainCCst(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.PlainCCst.Quantity.Editable()) +
            L(TP.PlainCCst.Quantity.Enabled()) +
            L(TP.PlainCCst."No.".Editable()) +
            L(TP.PlainCCst.NoteField.Editable()) +
            L(TP.PlainCCst.QtyTrue.Editable()) +
            L(TP.PlainCCst.QtyEnTrue.Enabled()) +
            L(TP.PlainCCst.Mark.Enabled()) +
            L(TP.PlainCCst.Editable()) +
            L(TP.PlainCCst.Enabled()) +
            L(TP.PlainCCst.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowKPlainCCst(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.PlainCCst.First()) + ' ' + TP.PlainCCst."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewKPlainCCst(var TP: TestPage "LT PGR Link Card")
    begin
        TP.PlainCCst.New();
    end;

    [TryFunction]
    local procedure TryKPlainCCstN(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.PlainCCstN.Quantity.Editable()) +
            L(TP.PlainCCstN.Quantity.Enabled()) +
            L(TP.PlainCCstN."No.".Editable()) +
            L(TP.PlainCCstN.NoteField.Editable()) +
            L(TP.PlainCCstN.QtyTrue.Editable()) +
            L(TP.PlainCCstN.QtyEnTrue.Enabled()) +
            L(TP.PlainCCstN.Mark.Enabled()) +
            L(TP.PlainCCstN.Editable()) +
            L(TP.PlainCCstN.Enabled()) +
            L(TP.PlainCCstN.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowKPlainCCstN(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.PlainCCstN.First()) + ' ' + TP.PlainCCstN."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewKPlainCCstN(var TP: TestPage "LT PGR Link Card")
    begin
        TP.PlainCCstN.New();
    end;

    local procedure ReadKPlain(var TP: TestPage "LT PGR Link Card")
    begin
        if TryKPlainFld(TP) then
            Observer.Observe('PlainFld', Row)
        else
            Observer.ObserveError('PlainFld-err');
        if TryKPlainCst(TP) then
            Observer.Observe('PlainCst', Row)
        else
            Observer.ObserveError('PlainCst-err');
        if TryKPlainCstN(TP) then
            Observer.Observe('PlainCstN', Row)
        else
            Observer.ObserveError('PlainCstN-err');
        if TryKPlainCFld(TP) then
            Observer.Observe('PlainCFld', Row)
        else
            Observer.ObserveError('PlainCFld-err');
        if TryKPlainCCst(TP) then
            Observer.Observe('PlainCCst', Row)
        else
            Observer.ObserveError('PlainCCst-err');
        if TryKPlainCCstN(TP) then
            Observer.Observe('PlainCCstN', Row)
        else
            Observer.ObserveError('PlainCCstN-err');
        if TryRowKPlainFld(TP) then
            Observer.Observe('PlainFld.row', Row)
        else
            Observer.ObserveError('PlainFld.row-err');
        if TryRowKPlainCst(TP) then
            Observer.Observe('PlainCst.row', Row)
        else
            Observer.ObserveError('PlainCst.row-err');
        if TryRowKPlainCstN(TP) then
            Observer.Observe('PlainCstN.row', Row)
        else
            Observer.ObserveError('PlainCstN.row-err');
        if TryRowKPlainCFld(TP) then
            Observer.Observe('PlainCFld.row', Row)
        else
            Observer.ObserveError('PlainCFld.row-err');
        if TryRowKPlainCCst(TP) then
            Observer.Observe('PlainCCst.row', Row)
        else
            Observer.ObserveError('PlainCCst.row-err');
        if TryRowKPlainCCstN(TP) then
            Observer.Observe('PlainCCstN.row', Row)
        else
            Observer.ObserveError('PlainCCstN.row-err');
    end;

    local procedure NewKPlain(var TP: TestPage "LT PGR Link Card")
    begin
        if not TryNewKPlainFld(TP) then
            Observer.ObserveError('PlainFld.new-err');
        if TryKPlainFld(TP) then
            Observer.Observe('PlainFld', Row)
        else
            Observer.ObserveError('PlainFld-err');
        if not TryNewKPlainCst(TP) then
            Observer.ObserveError('PlainCst.new-err');
        if TryKPlainCst(TP) then
            Observer.Observe('PlainCst', Row)
        else
            Observer.ObserveError('PlainCst-err');
        if not TryNewKPlainCstN(TP) then
            Observer.ObserveError('PlainCstN.new-err');
        if TryKPlainCstN(TP) then
            Observer.Observe('PlainCstN', Row)
        else
            Observer.ObserveError('PlainCstN-err');
        if not TryNewKPlainCFld(TP) then
            Observer.ObserveError('PlainCFld.new-err');
        if TryKPlainCFld(TP) then
            Observer.Observe('PlainCFld', Row)
        else
            Observer.ObserveError('PlainCFld-err');
        if not TryNewKPlainCCst(TP) then
            Observer.ObserveError('PlainCCst.new-err');
        if TryKPlainCCst(TP) then
            Observer.Observe('PlainCCst', Row)
        else
            Observer.ObserveError('PlainCCst-err');
        if not TryNewKPlainCCstN(TP) then
            Observer.ObserveError('PlainCCstN.new-err');
        if TryKPlainCCstN(TP) then
            Observer.Observe('PlainCCstN', Row)
        else
            Observer.ObserveError('PlainCCstN-err');
    end;

    [TryFunction]
    local procedure TryKOffFld(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.OffFld.Quantity.Editable()) +
            L(TP.OffFld.Quantity.Enabled()) +
            L(TP.OffFld."No.".Editable()) +
            L(TP.OffFld.NoteField.Editable()) +
            L(TP.OffFld.QtyTrue.Editable()) +
            L(TP.OffFld.QtyEnTrue.Enabled()) +
            L(TP.OffFld.Mark.Enabled()) +
            L(TP.OffFld.Editable()) +
            L(TP.OffFld.Enabled()) +
            L(TP.OffFld.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowKOffFld(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.OffFld.First()) + ' ' + TP.OffFld."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewKOffFld(var TP: TestPage "LT PGR Link Card")
    begin
        TP.OffFld.New();
    end;

    [TryFunction]
    local procedure TryKOffCst(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.OffCst.Quantity.Editable()) +
            L(TP.OffCst.Quantity.Enabled()) +
            L(TP.OffCst."No.".Editable()) +
            L(TP.OffCst.NoteField.Editable()) +
            L(TP.OffCst.QtyTrue.Editable()) +
            L(TP.OffCst.QtyEnTrue.Enabled()) +
            L(TP.OffCst.Mark.Enabled()) +
            L(TP.OffCst.Editable()) +
            L(TP.OffCst.Enabled()) +
            L(TP.OffCst.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowKOffCst(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.OffCst.First()) + ' ' + TP.OffCst."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewKOffCst(var TP: TestPage "LT PGR Link Card")
    begin
        TP.OffCst.New();
    end;

    [TryFunction]
    local procedure TryKOffCstN(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.OffCstN.Quantity.Editable()) +
            L(TP.OffCstN.Quantity.Enabled()) +
            L(TP.OffCstN."No.".Editable()) +
            L(TP.OffCstN.NoteField.Editable()) +
            L(TP.OffCstN.QtyTrue.Editable()) +
            L(TP.OffCstN.QtyEnTrue.Enabled()) +
            L(TP.OffCstN.Mark.Enabled()) +
            L(TP.OffCstN.Editable()) +
            L(TP.OffCstN.Enabled()) +
            L(TP.OffCstN.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowKOffCstN(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.OffCstN.First()) + ' ' + TP.OffCstN."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewKOffCstN(var TP: TestPage "LT PGR Link Card")
    begin
        TP.OffCstN.New();
    end;

    [TryFunction]
    local procedure TryKOffCFld(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.OffCFld.Quantity.Editable()) +
            L(TP.OffCFld.Quantity.Enabled()) +
            L(TP.OffCFld."No.".Editable()) +
            L(TP.OffCFld.NoteField.Editable()) +
            L(TP.OffCFld.QtyTrue.Editable()) +
            L(TP.OffCFld.QtyEnTrue.Enabled()) +
            L(TP.OffCFld.Mark.Enabled()) +
            L(TP.OffCFld.Editable()) +
            L(TP.OffCFld.Enabled()) +
            L(TP.OffCFld.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowKOffCFld(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.OffCFld.First()) + ' ' + TP.OffCFld."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewKOffCFld(var TP: TestPage "LT PGR Link Card")
    begin
        TP.OffCFld.New();
    end;

    [TryFunction]
    local procedure TryKOffCCst(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.OffCCst.Quantity.Editable()) +
            L(TP.OffCCst.Quantity.Enabled()) +
            L(TP.OffCCst."No.".Editable()) +
            L(TP.OffCCst.NoteField.Editable()) +
            L(TP.OffCCst.QtyTrue.Editable()) +
            L(TP.OffCCst.QtyEnTrue.Enabled()) +
            L(TP.OffCCst.Mark.Enabled()) +
            L(TP.OffCCst.Editable()) +
            L(TP.OffCCst.Enabled()) +
            L(TP.OffCCst.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowKOffCCst(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.OffCCst.First()) + ' ' + TP.OffCCst."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewKOffCCst(var TP: TestPage "LT PGR Link Card")
    begin
        TP.OffCCst.New();
    end;

    [TryFunction]
    local procedure TryKOffCCstN(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.OffCCstN.Quantity.Editable()) +
            L(TP.OffCCstN.Quantity.Enabled()) +
            L(TP.OffCCstN."No.".Editable()) +
            L(TP.OffCCstN.NoteField.Editable()) +
            L(TP.OffCCstN.QtyTrue.Editable()) +
            L(TP.OffCCstN.QtyEnTrue.Enabled()) +
            L(TP.OffCCstN.Mark.Enabled()) +
            L(TP.OffCCstN.Editable()) +
            L(TP.OffCCstN.Enabled()) +
            L(TP.OffCCstN.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowKOffCCstN(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.OffCCstN.First()) + ' ' + TP.OffCCstN."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewKOffCCstN(var TP: TestPage "LT PGR Link Card")
    begin
        TP.OffCCstN.New();
    end;

    [TryFunction]
    local procedure TryKOffCstTrue(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.OffCstTrue.Quantity.Editable()) +
            L(TP.OffCstTrue.Quantity.Enabled()) +
            L(TP.OffCstTrue."No.".Editable()) +
            L(TP.OffCstTrue.NoteField.Editable()) +
            L(TP.OffCstTrue.QtyTrue.Editable()) +
            L(TP.OffCstTrue.QtyEnTrue.Enabled()) +
            L(TP.OffCstTrue.Mark.Enabled()) +
            L(TP.OffCstTrue.Editable()) +
            L(TP.OffCstTrue.Enabled()) +
            L(TP.OffCstTrue.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowKOffCstTrue(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.OffCstTrue.First()) + ' ' + TP.OffCstTrue."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewKOffCstTrue(var TP: TestPage "LT PGR Link Card")
    begin
        TP.OffCstTrue.New();
    end;

    [TryFunction]
    local procedure TryKOffCCstTrue(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.OffCCstTrue.Quantity.Editable()) +
            L(TP.OffCCstTrue.Quantity.Enabled()) +
            L(TP.OffCCstTrue."No.".Editable()) +
            L(TP.OffCCstTrue.NoteField.Editable()) +
            L(TP.OffCCstTrue.QtyTrue.Editable()) +
            L(TP.OffCCstTrue.QtyEnTrue.Enabled()) +
            L(TP.OffCCstTrue.Mark.Enabled()) +
            L(TP.OffCCstTrue.Editable()) +
            L(TP.OffCCstTrue.Enabled()) +
            L(TP.OffCCstTrue.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowKOffCCstTrue(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.OffCCstTrue.First()) + ' ' + TP.OffCCstTrue."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewKOffCCstTrue(var TP: TestPage "LT PGR Link Card")
    begin
        TP.OffCCstTrue.New();
    end;

    local procedure ReadKOff(var TP: TestPage "LT PGR Link Card")
    begin
        if TryKOffFld(TP) then
            Observer.Observe('OffFld', Row)
        else
            Observer.ObserveError('OffFld-err');
        if TryKOffCst(TP) then
            Observer.Observe('OffCst', Row)
        else
            Observer.ObserveError('OffCst-err');
        if TryKOffCstN(TP) then
            Observer.Observe('OffCstN', Row)
        else
            Observer.ObserveError('OffCstN-err');
        if TryKOffCFld(TP) then
            Observer.Observe('OffCFld', Row)
        else
            Observer.ObserveError('OffCFld-err');
        if TryKOffCCst(TP) then
            Observer.Observe('OffCCst', Row)
        else
            Observer.ObserveError('OffCCst-err');
        if TryKOffCCstN(TP) then
            Observer.Observe('OffCCstN', Row)
        else
            Observer.ObserveError('OffCCstN-err');
        if TryKOffCstTrue(TP) then
            Observer.Observe('OffCstTrue', Row)
        else
            Observer.ObserveError('OffCstTrue-err');
        if TryKOffCCstTrue(TP) then
            Observer.Observe('OffCCstTrue', Row)
        else
            Observer.ObserveError('OffCCstTrue-err');
        if TryRowKOffFld(TP) then
            Observer.Observe('OffFld.row', Row)
        else
            Observer.ObserveError('OffFld.row-err');
        if TryRowKOffCst(TP) then
            Observer.Observe('OffCst.row', Row)
        else
            Observer.ObserveError('OffCst.row-err');
        if TryRowKOffCstN(TP) then
            Observer.Observe('OffCstN.row', Row)
        else
            Observer.ObserveError('OffCstN.row-err');
        if TryRowKOffCFld(TP) then
            Observer.Observe('OffCFld.row', Row)
        else
            Observer.ObserveError('OffCFld.row-err');
        if TryRowKOffCCst(TP) then
            Observer.Observe('OffCCst.row', Row)
        else
            Observer.ObserveError('OffCCst.row-err');
        if TryRowKOffCCstN(TP) then
            Observer.Observe('OffCCstN.row', Row)
        else
            Observer.ObserveError('OffCCstN.row-err');
        if TryRowKOffCstTrue(TP) then
            Observer.Observe('OffCstTrue.row', Row)
        else
            Observer.ObserveError('OffCstTrue.row-err');
        if TryRowKOffCCstTrue(TP) then
            Observer.Observe('OffCCstTrue.row', Row)
        else
            Observer.ObserveError('OffCCstTrue.row-err');
    end;

    local procedure NewKOff(var TP: TestPage "LT PGR Link Card")
    begin
        if not TryNewKOffFld(TP) then
            Observer.ObserveError('OffFld.new-err');
        if TryKOffFld(TP) then
            Observer.Observe('OffFld', Row)
        else
            Observer.ObserveError('OffFld-err');
        if not TryNewKOffCst(TP) then
            Observer.ObserveError('OffCst.new-err');
        if TryKOffCst(TP) then
            Observer.Observe('OffCst', Row)
        else
            Observer.ObserveError('OffCst-err');
        if not TryNewKOffCstN(TP) then
            Observer.ObserveError('OffCstN.new-err');
        if TryKOffCstN(TP) then
            Observer.Observe('OffCstN', Row)
        else
            Observer.ObserveError('OffCstN-err');
        if not TryNewKOffCFld(TP) then
            Observer.ObserveError('OffCFld.new-err');
        if TryKOffCFld(TP) then
            Observer.Observe('OffCFld', Row)
        else
            Observer.ObserveError('OffCFld-err');
        if not TryNewKOffCCst(TP) then
            Observer.ObserveError('OffCCst.new-err');
        if TryKOffCCst(TP) then
            Observer.Observe('OffCCst', Row)
        else
            Observer.ObserveError('OffCCst-err');
        if not TryNewKOffCCstN(TP) then
            Observer.ObserveError('OffCCstN.new-err');
        if TryKOffCCstN(TP) then
            Observer.Observe('OffCCstN', Row)
        else
            Observer.ObserveError('OffCCstN-err');
        if not TryNewKOffCstTrue(TP) then
            Observer.ObserveError('OffCstTrue.new-err');
        if TryKOffCstTrue(TP) then
            Observer.Observe('OffCstTrue', Row)
        else
            Observer.ObserveError('OffCstTrue-err');
        if not TryNewKOffCCstTrue(TP) then
            Observer.ObserveError('OffCCstTrue.new-err');
        if TryKOffCCstTrue(TP) then
            Observer.Observe('OffCCstTrue', Row)
        else
            Observer.ObserveError('OffCCstTrue-err');
    end;

    [TryFunction]
    local procedure TryKEnFld(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.EnFld.Quantity.Editable()) +
            L(TP.EnFld.Quantity.Enabled()) +
            L(TP.EnFld."No.".Editable()) +
            L(TP.EnFld.NoteField.Editable()) +
            L(TP.EnFld.QtyTrue.Editable()) +
            L(TP.EnFld.QtyEnTrue.Enabled()) +
            L(TP.EnFld.Mark.Enabled()) +
            L(TP.EnFld.Editable()) +
            L(TP.EnFld.Enabled()) +
            L(TP.EnFld.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowKEnFld(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.EnFld.First()) + ' ' + TP.EnFld."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewKEnFld(var TP: TestPage "LT PGR Link Card")
    begin
        TP.EnFld.New();
    end;

    [TryFunction]
    local procedure TryKEnCst(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.EnCst.Quantity.Editable()) +
            L(TP.EnCst.Quantity.Enabled()) +
            L(TP.EnCst."No.".Editable()) +
            L(TP.EnCst.NoteField.Editable()) +
            L(TP.EnCst.QtyTrue.Editable()) +
            L(TP.EnCst.QtyEnTrue.Enabled()) +
            L(TP.EnCst.Mark.Enabled()) +
            L(TP.EnCst.Editable()) +
            L(TP.EnCst.Enabled()) +
            L(TP.EnCst.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowKEnCst(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.EnCst.First()) + ' ' + TP.EnCst."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewKEnCst(var TP: TestPage "LT PGR Link Card")
    begin
        TP.EnCst.New();
    end;

    [TryFunction]
    local procedure TryKEnCstN(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.EnCstN.Quantity.Editable()) +
            L(TP.EnCstN.Quantity.Enabled()) +
            L(TP.EnCstN."No.".Editable()) +
            L(TP.EnCstN.NoteField.Editable()) +
            L(TP.EnCstN.QtyTrue.Editable()) +
            L(TP.EnCstN.QtyEnTrue.Enabled()) +
            L(TP.EnCstN.Mark.Enabled()) +
            L(TP.EnCstN.Editable()) +
            L(TP.EnCstN.Enabled()) +
            L(TP.EnCstN.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowKEnCstN(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.EnCstN.First()) + ' ' + TP.EnCstN."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewKEnCstN(var TP: TestPage "LT PGR Link Card")
    begin
        TP.EnCstN.New();
    end;

    [TryFunction]
    local procedure TryKEnCFld(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.EnCFld.Quantity.Editable()) +
            L(TP.EnCFld.Quantity.Enabled()) +
            L(TP.EnCFld."No.".Editable()) +
            L(TP.EnCFld.NoteField.Editable()) +
            L(TP.EnCFld.QtyTrue.Editable()) +
            L(TP.EnCFld.QtyEnTrue.Enabled()) +
            L(TP.EnCFld.Mark.Enabled()) +
            L(TP.EnCFld.Editable()) +
            L(TP.EnCFld.Enabled()) +
            L(TP.EnCFld.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowKEnCFld(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.EnCFld.First()) + ' ' + TP.EnCFld."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewKEnCFld(var TP: TestPage "LT PGR Link Card")
    begin
        TP.EnCFld.New();
    end;

    [TryFunction]
    local procedure TryKEnCCst(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.EnCCst.Quantity.Editable()) +
            L(TP.EnCCst.Quantity.Enabled()) +
            L(TP.EnCCst."No.".Editable()) +
            L(TP.EnCCst.NoteField.Editable()) +
            L(TP.EnCCst.QtyTrue.Editable()) +
            L(TP.EnCCst.QtyEnTrue.Enabled()) +
            L(TP.EnCCst.Mark.Enabled()) +
            L(TP.EnCCst.Editable()) +
            L(TP.EnCCst.Enabled()) +
            L(TP.EnCCst.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowKEnCCst(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.EnCCst.First()) + ' ' + TP.EnCCst."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewKEnCCst(var TP: TestPage "LT PGR Link Card")
    begin
        TP.EnCCst.New();
    end;

    [TryFunction]
    local procedure TryKEnCCstN(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.EnCCstN.Quantity.Editable()) +
            L(TP.EnCCstN.Quantity.Enabled()) +
            L(TP.EnCCstN."No.".Editable()) +
            L(TP.EnCCstN.NoteField.Editable()) +
            L(TP.EnCCstN.QtyTrue.Editable()) +
            L(TP.EnCCstN.QtyEnTrue.Enabled()) +
            L(TP.EnCCstN.Mark.Enabled()) +
            L(TP.EnCCstN.Editable()) +
            L(TP.EnCCstN.Enabled()) +
            L(TP.EnCCstN.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowKEnCCstN(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.EnCCstN.First()) + ' ' + TP.EnCCstN."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewKEnCCstN(var TP: TestPage "LT PGR Link Card")
    begin
        TP.EnCCstN.New();
    end;

    [TryFunction]
    local procedure TryKEnCstTrue(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.EnCstTrue.Quantity.Editable()) +
            L(TP.EnCstTrue.Quantity.Enabled()) +
            L(TP.EnCstTrue."No.".Editable()) +
            L(TP.EnCstTrue.NoteField.Editable()) +
            L(TP.EnCstTrue.QtyTrue.Editable()) +
            L(TP.EnCstTrue.QtyEnTrue.Enabled()) +
            L(TP.EnCstTrue.Mark.Enabled()) +
            L(TP.EnCstTrue.Editable()) +
            L(TP.EnCstTrue.Enabled()) +
            L(TP.EnCstTrue.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowKEnCstTrue(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.EnCstTrue.First()) + ' ' + TP.EnCstTrue."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewKEnCstTrue(var TP: TestPage "LT PGR Link Card")
    begin
        TP.EnCstTrue.New();
    end;

    [TryFunction]
    local procedure TryKEnCCstTrue(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.EnCCstTrue.Quantity.Editable()) +
            L(TP.EnCCstTrue.Quantity.Enabled()) +
            L(TP.EnCCstTrue."No.".Editable()) +
            L(TP.EnCCstTrue.NoteField.Editable()) +
            L(TP.EnCCstTrue.QtyTrue.Editable()) +
            L(TP.EnCCstTrue.QtyEnTrue.Enabled()) +
            L(TP.EnCCstTrue.Mark.Enabled()) +
            L(TP.EnCCstTrue.Editable()) +
            L(TP.EnCCstTrue.Enabled()) +
            L(TP.EnCCstTrue.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowKEnCCstTrue(var TP: TestPage "LT PGR Link Card")
    begin
        Row := L(TP.EnCCstTrue.First()) + ' ' + TP.EnCCstTrue."No.".Value();
    end;

    [TryFunction]
    local procedure TryNewKEnCCstTrue(var TP: TestPage "LT PGR Link Card")
    begin
        TP.EnCCstTrue.New();
    end;

    local procedure ReadKEn(var TP: TestPage "LT PGR Link Card")
    begin
        if TryKEnFld(TP) then
            Observer.Observe('EnFld', Row)
        else
            Observer.ObserveError('EnFld-err');
        if TryKEnCst(TP) then
            Observer.Observe('EnCst', Row)
        else
            Observer.ObserveError('EnCst-err');
        if TryKEnCstN(TP) then
            Observer.Observe('EnCstN', Row)
        else
            Observer.ObserveError('EnCstN-err');
        if TryKEnCFld(TP) then
            Observer.Observe('EnCFld', Row)
        else
            Observer.ObserveError('EnCFld-err');
        if TryKEnCCst(TP) then
            Observer.Observe('EnCCst', Row)
        else
            Observer.ObserveError('EnCCst-err');
        if TryKEnCCstN(TP) then
            Observer.Observe('EnCCstN', Row)
        else
            Observer.ObserveError('EnCCstN-err');
        if TryKEnCstTrue(TP) then
            Observer.Observe('EnCstTrue', Row)
        else
            Observer.ObserveError('EnCstTrue-err');
        if TryKEnCCstTrue(TP) then
            Observer.Observe('EnCCstTrue', Row)
        else
            Observer.ObserveError('EnCCstTrue-err');
        if TryRowKEnFld(TP) then
            Observer.Observe('EnFld.row', Row)
        else
            Observer.ObserveError('EnFld.row-err');
        if TryRowKEnCst(TP) then
            Observer.Observe('EnCst.row', Row)
        else
            Observer.ObserveError('EnCst.row-err');
        if TryRowKEnCstN(TP) then
            Observer.Observe('EnCstN.row', Row)
        else
            Observer.ObserveError('EnCstN.row-err');
        if TryRowKEnCFld(TP) then
            Observer.Observe('EnCFld.row', Row)
        else
            Observer.ObserveError('EnCFld.row-err');
        if TryRowKEnCCst(TP) then
            Observer.Observe('EnCCst.row', Row)
        else
            Observer.ObserveError('EnCCst.row-err');
        if TryRowKEnCCstN(TP) then
            Observer.Observe('EnCCstN.row', Row)
        else
            Observer.ObserveError('EnCCstN.row-err');
        if TryRowKEnCstTrue(TP) then
            Observer.Observe('EnCstTrue.row', Row)
        else
            Observer.ObserveError('EnCstTrue.row-err');
        if TryRowKEnCCstTrue(TP) then
            Observer.Observe('EnCCstTrue.row', Row)
        else
            Observer.ObserveError('EnCCstTrue.row-err');
    end;

    local procedure NewKEn(var TP: TestPage "LT PGR Link Card")
    begin
        if not TryNewKEnFld(TP) then
            Observer.ObserveError('EnFld.new-err');
        if TryKEnFld(TP) then
            Observer.Observe('EnFld', Row)
        else
            Observer.ObserveError('EnFld-err');
        if not TryNewKEnCst(TP) then
            Observer.ObserveError('EnCst.new-err');
        if TryKEnCst(TP) then
            Observer.Observe('EnCst', Row)
        else
            Observer.ObserveError('EnCst-err');
        if not TryNewKEnCstN(TP) then
            Observer.ObserveError('EnCstN.new-err');
        if TryKEnCstN(TP) then
            Observer.Observe('EnCstN', Row)
        else
            Observer.ObserveError('EnCstN-err');
        if not TryNewKEnCFld(TP) then
            Observer.ObserveError('EnCFld.new-err');
        if TryKEnCFld(TP) then
            Observer.Observe('EnCFld', Row)
        else
            Observer.ObserveError('EnCFld-err');
        if not TryNewKEnCCst(TP) then
            Observer.ObserveError('EnCCst.new-err');
        if TryKEnCCst(TP) then
            Observer.Observe('EnCCst', Row)
        else
            Observer.ObserveError('EnCCst-err');
        if not TryNewKEnCCstN(TP) then
            Observer.ObserveError('EnCCstN.new-err');
        if TryKEnCCstN(TP) then
            Observer.Observe('EnCCstN', Row)
        else
            Observer.ObserveError('EnCCstN-err');
        if not TryNewKEnCstTrue(TP) then
            Observer.ObserveError('EnCstTrue.new-err');
        if TryKEnCstTrue(TP) then
            Observer.Observe('EnCstTrue', Row)
        else
            Observer.ObserveError('EnCstTrue-err');
        if not TryNewKEnCCstTrue(TP) then
            Observer.ObserveError('EnCCstTrue.new-err');
        if TryKEnCCstTrue(TP) then
            Observer.Observe('EnCCstTrue', Row)
        else
            Observer.ObserveError('EnCCstTrue-err');
    end;

    [Test]
    procedure KPlain_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of field- and const-linked parts on a Card in a group without properties, after OpenEdit: PlainFld, PlainCst, PlainCstN, PlainCFld, PlainCCst read YYNYYYYYYY; PlainCCstN reads NYNYNYYYYY; PlainFld, PlainCst, PlainCFld, PlainCCst show a row "L1"; PlainCstN, PlainCCstN show no row.
    var
        TP: TestPage "LT PGR Link Card";
    begin
        Initialize();
        if not TryOpenK(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        if not TryGoToK(TP) then
            Observer.ObserveError('goto-err');
        ReadKPlain(TP);
        if not TryCloseK(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('PlainFld', 'YYNYYYYYYY');
        Observer.Expect('PlainCst', 'YYNYYYYYYY');
        Observer.Expect('PlainCstN', 'YYNYYYYYYY');
        Observer.Expect('PlainCFld', 'YYNYYYYYYY');
        Observer.Expect('PlainCCst', 'YYNYYYYYYY');
        Observer.Expect('PlainCCstN', 'NYNYNYYYYY');
        Observer.Expect('PlainFld.row', 'Y L1');
        Observer.Expect('PlainCst.row', 'Y L1');
        Observer.Expect('PlainCstN.row', 'N ');
        Observer.Expect('PlainCFld.row', 'Y L1');
        Observer.Expect('PlainCCst.row', 'Y L1');
        Observer.Expect('PlainCCstN.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure KPlain_NoHost_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of field- and const-linked parts on a Card in a group without properties, the host on no record, after OpenEdit: PlainFld, PlainCst, PlainCstN read YYNYYYYYYY; PlainCFld, PlainCCst, PlainCCstN read NYNYNYYYYY; every part shows no row.
    var
        TP: TestPage "LT PGR Link Card";
    begin
        Initialize();
        RemoveHead();
        if not TryOpenK(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        ReadKPlain(TP);
        if not TryCloseK(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('PlainFld', 'YYNYYYYYYY');
        Observer.Expect('PlainCst', 'YYNYYYYYYY');
        Observer.Expect('PlainCstN', 'YYNYYYYYYY');
        Observer.Expect('PlainCFld', 'NYNYNYYYYY');
        Observer.Expect('PlainCCst', 'NYNYNYYYYY');
        Observer.Expect('PlainCCstN', 'NYNYNYYYYY');
        Observer.Expect('PlainFld.row', 'N ');
        Observer.Expect('PlainCst.row', 'N ');
        Observer.Expect('PlainCstN.row', 'N ');
        Observer.Expect('PlainCFld.row', 'N ');
        Observer.Expect('PlainCCst.row', 'N ');
        Observer.Expect('PlainCCstN.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure KPlain_New_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of field- and const-linked parts on a Card in a group without properties, each part after New(), after OpenEdit: every part reads YYNYYYYYYY.
    var
        TP: TestPage "LT PGR Link Card";
    begin
        Initialize();
        if not TryOpenK(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        if not TryGoToK(TP) then
            Observer.ObserveError('goto-err');
        NewKPlain(TP);
        if not TryCloseK(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('PlainFld', 'YYNYYYYYYY');
        Observer.Expect('PlainCst', 'YYNYYYYYYY');
        Observer.Expect('PlainCstN', 'YYNYYYYYYY');
        Observer.Expect('PlainCFld', 'YYNYYYYYYY');
        Observer.Expect('PlainCCst', 'YYNYYYYYYY');
        Observer.Expect('PlainCCstN', 'YYNYYYYYYY');
        Observer.Verify();
    end;

    [Test]
    procedure KPlain_OpenView()
    // CLAIM: Editable() and Enabled() of fields of field- and const-linked parts on a Card in a group without properties, after OpenView: every part reads NYNYNYYNYY; PlainFld, PlainCst, PlainCFld, PlainCCst show a row "L1"; PlainCstN, PlainCCstN show no row.
    var
        TP: TestPage "LT PGR Link Card";
    begin
        Initialize();
        if not TryOpenK(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        if not TryGoToK(TP) then
            Observer.ObserveError('goto-err');
        ReadKPlain(TP);
        if not TryCloseK(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('PlainFld', 'NYNYNYYNYY');
        Observer.Expect('PlainCst', 'NYNYNYYNYY');
        Observer.Expect('PlainCstN', 'NYNYNYYNYY');
        Observer.Expect('PlainCFld', 'NYNYNYYNYY');
        Observer.Expect('PlainCCst', 'NYNYNYYNYY');
        Observer.Expect('PlainCCstN', 'NYNYNYYNYY');
        Observer.Expect('PlainFld.row', 'Y L1');
        Observer.Expect('PlainCst.row', 'Y L1');
        Observer.Expect('PlainCstN.row', 'N ');
        Observer.Expect('PlainCFld.row', 'Y L1');
        Observer.Expect('PlainCCst.row', 'Y L1');
        Observer.Expect('PlainCCstN.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure KPlain_NoHost_OpenView()
    // CLAIM: Editable() and Enabled() of fields of field- and const-linked parts on a Card in a group without properties, the host on no record, after OpenView: every part reads NYNYNYYNYY; every part shows no row.
    var
        TP: TestPage "LT PGR Link Card";
    begin
        Initialize();
        RemoveHead();
        if not TryOpenK(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        ReadKPlain(TP);
        if not TryCloseK(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('PlainFld', 'NYNYNYYNYY');
        Observer.Expect('PlainCst', 'NYNYNYYNYY');
        Observer.Expect('PlainCstN', 'NYNYNYYNYY');
        Observer.Expect('PlainCFld', 'NYNYNYYNYY');
        Observer.Expect('PlainCCst', 'NYNYNYYNYY');
        Observer.Expect('PlainCCstN', 'NYNYNYYNYY');
        Observer.Expect('PlainFld.row', 'N ');
        Observer.Expect('PlainCst.row', 'N ');
        Observer.Expect('PlainCstN.row', 'N ');
        Observer.Expect('PlainCFld.row', 'N ');
        Observer.Expect('PlainCCst.row', 'N ');
        Observer.Expect('PlainCCstN.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure KPlain_New_OpenView()
    // CLAIM: Editable() and Enabled() of fields of field- and const-linked parts on a Card in a group without properties, each part after New(), after OpenView: New() raises DB:ClientInsertDenied ("Insert is not allowed") on 6 parts; every part reads NYNYNYYNYY.
    var
        TP: TestPage "LT PGR Link Card";
    begin
        Initialize();
        if not TryOpenK(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        if not TryGoToK(TP) then
            Observer.ObserveError('goto-err');
        NewKPlain(TP);
        if not TryCloseK(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('PlainFld.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Lines, Id = 80474.');
        Observer.Expect('PlainFld.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('PlainFld', 'NYNYNYYNYY');
        Observer.Expect('PlainCst.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Lines, Id = 80474.');
        Observer.Expect('PlainCst.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('PlainCst', 'NYNYNYYNYY');
        Observer.Expect('PlainCstN.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Lines, Id = 80474.');
        Observer.Expect('PlainCstN.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('PlainCstN', 'NYNYNYYNYY');
        Observer.Expect('PlainCFld.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Line Card, Id = 80475.');
        Observer.Expect('PlainCFld.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('PlainCFld', 'NYNYNYYNYY');
        Observer.Expect('PlainCCst.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Line Card, Id = 80475.');
        Observer.Expect('PlainCCst.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('PlainCCst', 'NYNYNYYNYY');
        Observer.Expect('PlainCCstN.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Line Card, Id = 80475.');
        Observer.Expect('PlainCCstN.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('PlainCCstN', 'NYNYNYYNYY');
        Observer.Verify();
    end;

    [Test]
    procedure KPlain_OpenNew()
    // CLAIM: Editable() and Enabled() of fields of field- and const-linked parts on a Card in a group without properties, after OpenNew: PlainFld, PlainCst, PlainCstN, PlainCCst read YYNYYYYYYY; PlainCFld, PlainCCstN read NYNYNYYYYY; PlainFld, PlainCstN, PlainCFld, PlainCCstN show no row; PlainCst, PlainCCst show a row "L1".
    var
        TP: TestPage "LT PGR Link Card";
    begin
        Initialize();
        if not TryOpenK(TP, 'OpenNew') then
            Observer.ObserveError('open-err');
        ReadKPlain(TP);
        if not TryCloseK(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('PlainFld', 'YYNYYYYYYY');
        Observer.Expect('PlainCst', 'YYNYYYYYYY');
        Observer.Expect('PlainCstN', 'YYNYYYYYYY');
        Observer.Expect('PlainCFld', 'NYNYNYYYYY');
        Observer.Expect('PlainCCst', 'YYNYYYYYYY');
        Observer.Expect('PlainCCstN', 'NYNYNYYYYY');
        Observer.Expect('PlainFld.row', 'N ');
        Observer.Expect('PlainCst.row', 'Y L1');
        Observer.Expect('PlainCstN.row', 'N ');
        Observer.Expect('PlainCFld.row', 'N ');
        Observer.Expect('PlainCCst.row', 'Y L1');
        Observer.Expect('PlainCCstN.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure KPlain_PageRun()
    // CLAIM: Editable() and Enabled() of fields of field- and const-linked parts on a Card in a group without properties, after PageRun: PlainFld, PlainCst, PlainCstN, PlainCFld, PlainCCst read YYNYYYYYYY; PlainCCstN reads NYNYNYYYYY; PlainFld, PlainCst, PlainCFld, PlainCCst show a row "L1"; PlainCstN, PlainCCstN show no row.
    var
        TP: TestPage "LT PGR Link Card";
    begin
        Initialize();
        if not TryOpenK(TP, 'PageRun') then
            Observer.ObserveError('open-err');
        ReadKPlain(TP);
        if not TryCloseK(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('PlainFld', 'YYNYYYYYYY');
        Observer.Expect('PlainCst', 'YYNYYYYYYY');
        Observer.Expect('PlainCstN', 'YYNYYYYYYY');
        Observer.Expect('PlainCFld', 'YYNYYYYYYY');
        Observer.Expect('PlainCCst', 'YYNYYYYYYY');
        Observer.Expect('PlainCCstN', 'NYNYNYYYYY');
        Observer.Expect('PlainFld.row', 'Y L1');
        Observer.Expect('PlainCst.row', 'Y L1');
        Observer.Expect('PlainCstN.row', 'N ');
        Observer.Expect('PlainCFld.row', 'Y L1');
        Observer.Expect('PlainCCst.row', 'Y L1');
        Observer.Expect('PlainCCstN.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure KOff_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of field- and const-linked parts on a Card in a group with Editable = false, after OpenEdit: every part reads NYNNNYYYYY; OffFld, OffCst, OffCFld, OffCCst, OffCstTrue, OffCCstTrue show a row "L1"; OffCstN, OffCCstN show no row.
    var
        TP: TestPage "LT PGR Link Card";
    begin
        Initialize();
        if not TryOpenK(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        if not TryGoToK(TP) then
            Observer.ObserveError('goto-err');
        ReadKOff(TP);
        if not TryCloseK(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('OffFld', 'NYNNNYYYYY');
        Observer.Expect('OffCst', 'NYNNNYYYYY');
        Observer.Expect('OffCstN', 'NYNNNYYYYY');
        Observer.Expect('OffCFld', 'NYNNNYYYYY');
        Observer.Expect('OffCCst', 'NYNNNYYYYY');
        Observer.Expect('OffCCstN', 'NYNNNYYYYY');
        Observer.Expect('OffCstTrue', 'NYNNNYYYYY');
        Observer.Expect('OffCCstTrue', 'NYNNNYYYYY');
        Observer.Expect('OffFld.row', 'Y L1');
        Observer.Expect('OffCst.row', 'Y L1');
        Observer.Expect('OffCstN.row', 'N ');
        Observer.Expect('OffCFld.row', 'Y L1');
        Observer.Expect('OffCCst.row', 'Y L1');
        Observer.Expect('OffCCstN.row', 'N ');
        Observer.Expect('OffCstTrue.row', 'Y L1');
        Observer.Expect('OffCCstTrue.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure KOff_NoHost_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of field- and const-linked parts on a Card in a group with Editable = false, the host on no record, after OpenEdit: every part reads NYNNNYYYYY; every part shows no row.
    var
        TP: TestPage "LT PGR Link Card";
    begin
        Initialize();
        RemoveHead();
        if not TryOpenK(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        ReadKOff(TP);
        if not TryCloseK(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('OffFld', 'NYNNNYYYYY');
        Observer.Expect('OffCst', 'NYNNNYYYYY');
        Observer.Expect('OffCstN', 'NYNNNYYYYY');
        Observer.Expect('OffCFld', 'NYNNNYYYYY');
        Observer.Expect('OffCCst', 'NYNNNYYYYY');
        Observer.Expect('OffCCstN', 'NYNNNYYYYY');
        Observer.Expect('OffCstTrue', 'NYNNNYYYYY');
        Observer.Expect('OffCCstTrue', 'NYNNNYYYYY');
        Observer.Expect('OffFld.row', 'N ');
        Observer.Expect('OffCst.row', 'N ');
        Observer.Expect('OffCstN.row', 'N ');
        Observer.Expect('OffCFld.row', 'N ');
        Observer.Expect('OffCCst.row', 'N ');
        Observer.Expect('OffCCstN.row', 'N ');
        Observer.Expect('OffCstTrue.row', 'N ');
        Observer.Expect('OffCCstTrue.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure KOff_New_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of field- and const-linked parts on a Card in a group with Editable = false, each part after New(), after OpenEdit: every part reads NYNNNYYYYY.
    var
        TP: TestPage "LT PGR Link Card";
    begin
        Initialize();
        if not TryOpenK(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        if not TryGoToK(TP) then
            Observer.ObserveError('goto-err');
        NewKOff(TP);
        if not TryCloseK(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('OffFld', 'NYNNNYYYYY');
        Observer.Expect('OffCst', 'NYNNNYYYYY');
        Observer.Expect('OffCstN', 'NYNNNYYYYY');
        Observer.Expect('OffCFld', 'NYNNNYYYYY');
        Observer.Expect('OffCCst', 'NYNNNYYYYY');
        Observer.Expect('OffCCstN', 'NYNNNYYYYY');
        Observer.Expect('OffCstTrue', 'NYNNNYYYYY');
        Observer.Expect('OffCCstTrue', 'NYNNNYYYYY');
        Observer.Verify();
    end;

    [Test]
    procedure KOff_OpenView()
    // CLAIM: Editable() and Enabled() of fields of field- and const-linked parts on a Card in a group with Editable = false, after OpenView: every part reads NYNNNYYNYY; OffFld, OffCst, OffCFld, OffCCst, OffCstTrue, OffCCstTrue show a row "L1"; OffCstN, OffCCstN show no row.
    var
        TP: TestPage "LT PGR Link Card";
    begin
        Initialize();
        if not TryOpenK(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        if not TryGoToK(TP) then
            Observer.ObserveError('goto-err');
        ReadKOff(TP);
        if not TryCloseK(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('OffFld', 'NYNNNYYNYY');
        Observer.Expect('OffCst', 'NYNNNYYNYY');
        Observer.Expect('OffCstN', 'NYNNNYYNYY');
        Observer.Expect('OffCFld', 'NYNNNYYNYY');
        Observer.Expect('OffCCst', 'NYNNNYYNYY');
        Observer.Expect('OffCCstN', 'NYNNNYYNYY');
        Observer.Expect('OffCstTrue', 'NYNNNYYNYY');
        Observer.Expect('OffCCstTrue', 'NYNNNYYNYY');
        Observer.Expect('OffFld.row', 'Y L1');
        Observer.Expect('OffCst.row', 'Y L1');
        Observer.Expect('OffCstN.row', 'N ');
        Observer.Expect('OffCFld.row', 'Y L1');
        Observer.Expect('OffCCst.row', 'Y L1');
        Observer.Expect('OffCCstN.row', 'N ');
        Observer.Expect('OffCstTrue.row', 'Y L1');
        Observer.Expect('OffCCstTrue.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure KOff_NoHost_OpenView()
    // CLAIM: Editable() and Enabled() of fields of field- and const-linked parts on a Card in a group with Editable = false, the host on no record, after OpenView: every part reads NYNNNYYNYY; every part shows no row.
    var
        TP: TestPage "LT PGR Link Card";
    begin
        Initialize();
        RemoveHead();
        if not TryOpenK(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        ReadKOff(TP);
        if not TryCloseK(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('OffFld', 'NYNNNYYNYY');
        Observer.Expect('OffCst', 'NYNNNYYNYY');
        Observer.Expect('OffCstN', 'NYNNNYYNYY');
        Observer.Expect('OffCFld', 'NYNNNYYNYY');
        Observer.Expect('OffCCst', 'NYNNNYYNYY');
        Observer.Expect('OffCCstN', 'NYNNNYYNYY');
        Observer.Expect('OffCstTrue', 'NYNNNYYNYY');
        Observer.Expect('OffCCstTrue', 'NYNNNYYNYY');
        Observer.Expect('OffFld.row', 'N ');
        Observer.Expect('OffCst.row', 'N ');
        Observer.Expect('OffCstN.row', 'N ');
        Observer.Expect('OffCFld.row', 'N ');
        Observer.Expect('OffCCst.row', 'N ');
        Observer.Expect('OffCCstN.row', 'N ');
        Observer.Expect('OffCstTrue.row', 'N ');
        Observer.Expect('OffCCstTrue.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure KOff_New_OpenView()
    // CLAIM: Editable() and Enabled() of fields of field- and const-linked parts on a Card in a group with Editable = false, each part after New(), after OpenView: New() raises DB:ClientInsertDenied ("Insert is not allowed") on 8 parts; every part reads NYNNNYYNYY.
    var
        TP: TestPage "LT PGR Link Card";
    begin
        Initialize();
        if not TryOpenK(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        if not TryGoToK(TP) then
            Observer.ObserveError('goto-err');
        NewKOff(TP);
        if not TryCloseK(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('OffFld.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Lines, Id = 80474.');
        Observer.Expect('OffFld.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('OffFld', 'NYNNNYYNYY');
        Observer.Expect('OffCst.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Lines, Id = 80474.');
        Observer.Expect('OffCst.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('OffCst', 'NYNNNYYNYY');
        Observer.Expect('OffCstN.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Lines, Id = 80474.');
        Observer.Expect('OffCstN.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('OffCstN', 'NYNNNYYNYY');
        Observer.Expect('OffCFld.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Line Card, Id = 80475.');
        Observer.Expect('OffCFld.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('OffCFld', 'NYNNNYYNYY');
        Observer.Expect('OffCCst.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Line Card, Id = 80475.');
        Observer.Expect('OffCCst.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('OffCCst', 'NYNNNYYNYY');
        Observer.Expect('OffCCstN.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Line Card, Id = 80475.');
        Observer.Expect('OffCCstN.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('OffCCstN', 'NYNNNYYNYY');
        Observer.Expect('OffCstTrue.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Lines, Id = 80474.');
        Observer.Expect('OffCstTrue.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('OffCstTrue', 'NYNNNYYNYY');
        Observer.Expect('OffCCstTrue.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Line Card, Id = 80475.');
        Observer.Expect('OffCCstTrue.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('OffCCstTrue', 'NYNNNYYNYY');
        Observer.Verify();
    end;

    [Test]
    procedure KOff_OpenNew()
    // CLAIM: Editable() and Enabled() of fields of field- and const-linked parts on a Card in a group with Editable = false, after OpenNew: every part reads NYNNNYYYYY; OffFld, OffCstN, OffCFld, OffCCstN show no row; OffCst, OffCCst, OffCstTrue, OffCCstTrue show a row "L1".
    var
        TP: TestPage "LT PGR Link Card";
    begin
        Initialize();
        if not TryOpenK(TP, 'OpenNew') then
            Observer.ObserveError('open-err');
        ReadKOff(TP);
        if not TryCloseK(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('OffFld', 'NYNNNYYYYY');
        Observer.Expect('OffCst', 'NYNNNYYYYY');
        Observer.Expect('OffCstN', 'NYNNNYYYYY');
        Observer.Expect('OffCFld', 'NYNNNYYYYY');
        Observer.Expect('OffCCst', 'NYNNNYYYYY');
        Observer.Expect('OffCCstN', 'NYNNNYYYYY');
        Observer.Expect('OffCstTrue', 'NYNNNYYYYY');
        Observer.Expect('OffCCstTrue', 'NYNNNYYYYY');
        Observer.Expect('OffFld.row', 'N ');
        Observer.Expect('OffCst.row', 'Y L1');
        Observer.Expect('OffCstN.row', 'N ');
        Observer.Expect('OffCFld.row', 'N ');
        Observer.Expect('OffCCst.row', 'Y L1');
        Observer.Expect('OffCCstN.row', 'N ');
        Observer.Expect('OffCstTrue.row', 'Y L1');
        Observer.Expect('OffCCstTrue.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure KOff_PageRun()
    // CLAIM: Editable() and Enabled() of fields of field- and const-linked parts on a Card in a group with Editable = false, after PageRun: every part reads NYNNNYYYYY; OffFld, OffCst, OffCFld, OffCCst, OffCstTrue, OffCCstTrue show a row "L1"; OffCstN, OffCCstN show no row.
    var
        TP: TestPage "LT PGR Link Card";
    begin
        Initialize();
        if not TryOpenK(TP, 'PageRun') then
            Observer.ObserveError('open-err');
        ReadKOff(TP);
        if not TryCloseK(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('OffFld', 'NYNNNYYYYY');
        Observer.Expect('OffCst', 'NYNNNYYYYY');
        Observer.Expect('OffCstN', 'NYNNNYYYYY');
        Observer.Expect('OffCFld', 'NYNNNYYYYY');
        Observer.Expect('OffCCst', 'NYNNNYYYYY');
        Observer.Expect('OffCCstN', 'NYNNNYYYYY');
        Observer.Expect('OffCstTrue', 'NYNNNYYYYY');
        Observer.Expect('OffCCstTrue', 'NYNNNYYYYY');
        Observer.Expect('OffFld.row', 'Y L1');
        Observer.Expect('OffCst.row', 'Y L1');
        Observer.Expect('OffCstN.row', 'N ');
        Observer.Expect('OffCFld.row', 'Y L1');
        Observer.Expect('OffCCst.row', 'Y L1');
        Observer.Expect('OffCCstN.row', 'N ');
        Observer.Expect('OffCstTrue.row', 'Y L1');
        Observer.Expect('OffCCstTrue.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure KEn_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of field- and const-linked parts on a Card in a group with Enabled = false, after OpenEdit: EnFld, EnCst, EnCstN, EnCFld, EnCCst, EnCstTrue, EnCCstTrue read YNNYYNYYNN; EnCCstN reads NNNYNNYYNN; EnFld, EnCst, EnCFld, EnCCst, EnCstTrue, EnCCstTrue show a row "L1"; EnCstN, EnCCstN show no row.
    var
        TP: TestPage "LT PGR Link Card";
    begin
        Initialize();
        if not TryOpenK(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        if not TryGoToK(TP) then
            Observer.ObserveError('goto-err');
        ReadKEn(TP);
        if not TryCloseK(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('EnFld', 'YNNYYNYYNN');
        Observer.Expect('EnCst', 'YNNYYNYYNN');
        Observer.Expect('EnCstN', 'YNNYYNYYNN');
        Observer.Expect('EnCFld', 'YNNYYNYYNN');
        Observer.Expect('EnCCst', 'YNNYYNYYNN');
        Observer.Expect('EnCCstN', 'NNNYNNYYNN');
        Observer.Expect('EnCstTrue', 'YNNYYNYYNN');
        Observer.Expect('EnCCstTrue', 'YNNYYNYYNN');
        Observer.Expect('EnFld.row', 'Y L1');
        Observer.Expect('EnCst.row', 'Y L1');
        Observer.Expect('EnCstN.row', 'N ');
        Observer.Expect('EnCFld.row', 'Y L1');
        Observer.Expect('EnCCst.row', 'Y L1');
        Observer.Expect('EnCCstN.row', 'N ');
        Observer.Expect('EnCstTrue.row', 'Y L1');
        Observer.Expect('EnCCstTrue.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure KEn_NoHost_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of field- and const-linked parts on a Card in a group with Enabled = false, the host on no record, after OpenEdit: EnFld, EnCst, EnCstN, EnCstTrue read YNNYYNYYNN; EnCFld, EnCCst, EnCCstN, EnCCstTrue read NNNYNNYYNN; every part shows no row.
    var
        TP: TestPage "LT PGR Link Card";
    begin
        Initialize();
        RemoveHead();
        if not TryOpenK(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        ReadKEn(TP);
        if not TryCloseK(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('EnFld', 'YNNYYNYYNN');
        Observer.Expect('EnCst', 'YNNYYNYYNN');
        Observer.Expect('EnCstN', 'YNNYYNYYNN');
        Observer.Expect('EnCFld', 'NNNYNNYYNN');
        Observer.Expect('EnCCst', 'NNNYNNYYNN');
        Observer.Expect('EnCCstN', 'NNNYNNYYNN');
        Observer.Expect('EnCstTrue', 'YNNYYNYYNN');
        Observer.Expect('EnCCstTrue', 'NNNYNNYYNN');
        Observer.Expect('EnFld.row', 'N ');
        Observer.Expect('EnCst.row', 'N ');
        Observer.Expect('EnCstN.row', 'N ');
        Observer.Expect('EnCFld.row', 'N ');
        Observer.Expect('EnCCst.row', 'N ');
        Observer.Expect('EnCCstN.row', 'N ');
        Observer.Expect('EnCstTrue.row', 'N ');
        Observer.Expect('EnCCstTrue.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure KEn_New_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of field- and const-linked parts on a Card in a group with Enabled = false, each part after New(), after OpenEdit: every part reads YNNYYNYYNN.
    var
        TP: TestPage "LT PGR Link Card";
    begin
        Initialize();
        if not TryOpenK(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        if not TryGoToK(TP) then
            Observer.ObserveError('goto-err');
        NewKEn(TP);
        if not TryCloseK(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('EnFld', 'YNNYYNYYNN');
        Observer.Expect('EnCst', 'YNNYYNYYNN');
        Observer.Expect('EnCstN', 'YNNYYNYYNN');
        Observer.Expect('EnCFld', 'YNNYYNYYNN');
        Observer.Expect('EnCCst', 'YNNYYNYYNN');
        Observer.Expect('EnCCstN', 'YNNYYNYYNN');
        Observer.Expect('EnCstTrue', 'YNNYYNYYNN');
        Observer.Expect('EnCCstTrue', 'YNNYYNYYNN');
        Observer.Verify();
    end;

    [Test]
    procedure KEn_OpenView()
    // CLAIM: Editable() and Enabled() of fields of field- and const-linked parts on a Card in a group with Enabled = false, after OpenView: every part reads NNNYNNYNNN; EnFld, EnCst, EnCFld, EnCCst, EnCstTrue, EnCCstTrue show a row "L1"; EnCstN, EnCCstN show no row.
    var
        TP: TestPage "LT PGR Link Card";
    begin
        Initialize();
        if not TryOpenK(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        if not TryGoToK(TP) then
            Observer.ObserveError('goto-err');
        ReadKEn(TP);
        if not TryCloseK(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('EnFld', 'NNNYNNYNNN');
        Observer.Expect('EnCst', 'NNNYNNYNNN');
        Observer.Expect('EnCstN', 'NNNYNNYNNN');
        Observer.Expect('EnCFld', 'NNNYNNYNNN');
        Observer.Expect('EnCCst', 'NNNYNNYNNN');
        Observer.Expect('EnCCstN', 'NNNYNNYNNN');
        Observer.Expect('EnCstTrue', 'NNNYNNYNNN');
        Observer.Expect('EnCCstTrue', 'NNNYNNYNNN');
        Observer.Expect('EnFld.row', 'Y L1');
        Observer.Expect('EnCst.row', 'Y L1');
        Observer.Expect('EnCstN.row', 'N ');
        Observer.Expect('EnCFld.row', 'Y L1');
        Observer.Expect('EnCCst.row', 'Y L1');
        Observer.Expect('EnCCstN.row', 'N ');
        Observer.Expect('EnCstTrue.row', 'Y L1');
        Observer.Expect('EnCCstTrue.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure KEn_NoHost_OpenView()
    // CLAIM: Editable() and Enabled() of fields of field- and const-linked parts on a Card in a group with Enabled = false, the host on no record, after OpenView: every part reads NNNYNNYNNN; every part shows no row.
    var
        TP: TestPage "LT PGR Link Card";
    begin
        Initialize();
        RemoveHead();
        if not TryOpenK(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        ReadKEn(TP);
        if not TryCloseK(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('EnFld', 'NNNYNNYNNN');
        Observer.Expect('EnCst', 'NNNYNNYNNN');
        Observer.Expect('EnCstN', 'NNNYNNYNNN');
        Observer.Expect('EnCFld', 'NNNYNNYNNN');
        Observer.Expect('EnCCst', 'NNNYNNYNNN');
        Observer.Expect('EnCCstN', 'NNNYNNYNNN');
        Observer.Expect('EnCstTrue', 'NNNYNNYNNN');
        Observer.Expect('EnCCstTrue', 'NNNYNNYNNN');
        Observer.Expect('EnFld.row', 'N ');
        Observer.Expect('EnCst.row', 'N ');
        Observer.Expect('EnCstN.row', 'N ');
        Observer.Expect('EnCFld.row', 'N ');
        Observer.Expect('EnCCst.row', 'N ');
        Observer.Expect('EnCCstN.row', 'N ');
        Observer.Expect('EnCstTrue.row', 'N ');
        Observer.Expect('EnCCstTrue.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure KEn_New_OpenView()
    // CLAIM: Editable() and Enabled() of fields of field- and const-linked parts on a Card in a group with Enabled = false, each part after New(), after OpenView: New() raises DB:ClientInsertDenied ("Insert is not allowed") on 8 parts; every part reads NNNYNNYNNN.
    var
        TP: TestPage "LT PGR Link Card";
    begin
        Initialize();
        if not TryOpenK(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        if not TryGoToK(TP) then
            Observer.ObserveError('goto-err');
        NewKEn(TP);
        if not TryCloseK(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('EnFld.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Lines, Id = 80474.');
        Observer.Expect('EnFld.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('EnFld', 'NNNYNNYNNN');
        Observer.Expect('EnCst.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Lines, Id = 80474.');
        Observer.Expect('EnCst.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('EnCst', 'NNNYNNYNNN');
        Observer.Expect('EnCstN.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Lines, Id = 80474.');
        Observer.Expect('EnCstN.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('EnCstN', 'NNNYNNYNNN');
        Observer.Expect('EnCFld.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Line Card, Id = 80475.');
        Observer.Expect('EnCFld.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('EnCFld', 'NNNYNNYNNN');
        Observer.Expect('EnCCst.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Line Card, Id = 80475.');
        Observer.Expect('EnCCst.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('EnCCst', 'NNNYNNYNNN');
        Observer.Expect('EnCCstN.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Line Card, Id = 80475.');
        Observer.Expect('EnCCstN.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('EnCCstN', 'NNNYNNYNNN');
        Observer.Expect('EnCstTrue.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Lines, Id = 80474.');
        Observer.Expect('EnCstTrue.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('EnCstTrue', 'NNNYNNYNNN');
        Observer.Expect('EnCCstTrue.new-err|text', 'New method failed because Insert is not allowed. Page = LT PGX Line Card, Id = 80475.');
        Observer.Expect('EnCCstTrue.new-err|code', 'DB:ClientInsertDenied');
        Observer.Expect('EnCCstTrue', 'NNNYNNYNNN');
        Observer.Verify();
    end;

    [Test]
    procedure KEn_OpenNew()
    // CLAIM: Editable() and Enabled() of fields of field- and const-linked parts on a Card in a group with Enabled = false, after OpenNew: EnFld, EnCst, EnCstN, EnCCst, EnCstTrue, EnCCstTrue read YNNYYNYYNN; EnCFld, EnCCstN read NNNYNNYYNN; EnFld, EnCstN, EnCFld, EnCCstN show no row; EnCst, EnCCst, EnCstTrue, EnCCstTrue show a row "L1".
    var
        TP: TestPage "LT PGR Link Card";
    begin
        Initialize();
        if not TryOpenK(TP, 'OpenNew') then
            Observer.ObserveError('open-err');
        ReadKEn(TP);
        if not TryCloseK(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('EnFld', 'YNNYYNYYNN');
        Observer.Expect('EnCst', 'YNNYYNYYNN');
        Observer.Expect('EnCstN', 'YNNYYNYYNN');
        Observer.Expect('EnCFld', 'NNNYNNYYNN');
        Observer.Expect('EnCCst', 'YNNYYNYYNN');
        Observer.Expect('EnCCstN', 'NNNYNNYYNN');
        Observer.Expect('EnCstTrue', 'YNNYYNYYNN');
        Observer.Expect('EnCCstTrue', 'YNNYYNYYNN');
        Observer.Expect('EnFld.row', 'N ');
        Observer.Expect('EnCst.row', 'Y L1');
        Observer.Expect('EnCstN.row', 'N ');
        Observer.Expect('EnCFld.row', 'N ');
        Observer.Expect('EnCCst.row', 'Y L1');
        Observer.Expect('EnCCstN.row', 'N ');
        Observer.Expect('EnCstTrue.row', 'Y L1');
        Observer.Expect('EnCCstTrue.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure KEn_PageRun()
    // CLAIM: Editable() and Enabled() of fields of field- and const-linked parts on a Card in a group with Enabled = false, after PageRun: EnFld, EnCst, EnCstN, EnCFld, EnCCst, EnCstTrue, EnCCstTrue read YNNYYNYYNN; EnCCstN reads NNNYNNYYNN; EnFld, EnCst, EnCFld, EnCCst, EnCstTrue, EnCCstTrue show a row "L1"; EnCstN, EnCCstN show no row.
    var
        TP: TestPage "LT PGR Link Card";
    begin
        Initialize();
        if not TryOpenK(TP, 'PageRun') then
            Observer.ObserveError('open-err');
        ReadKEn(TP);
        if not TryCloseK(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('EnFld', 'YNNYYNYYNN');
        Observer.Expect('EnCst', 'YNNYYNYYNN');
        Observer.Expect('EnCstN', 'YNNYYNYYNN');
        Observer.Expect('EnCFld', 'YNNYYNYYNN');
        Observer.Expect('EnCCst', 'YNNYYNYYNN');
        Observer.Expect('EnCCstN', 'NNNYNNYYNN');
        Observer.Expect('EnCstTrue', 'YNNYYNYYNN');
        Observer.Expect('EnCCstTrue', 'YNNYYNYYNN');
        Observer.Expect('EnFld.row', 'Y L1');
        Observer.Expect('EnCst.row', 'Y L1');
        Observer.Expect('EnCstN.row', 'N ');
        Observer.Expect('EnCFld.row', 'Y L1');
        Observer.Expect('EnCCst.row', 'Y L1');
        Observer.Expect('EnCCstN.row', 'N ');
        Observer.Expect('EnCstTrue.row', 'Y L1');
        Observer.Expect('EnCCstTrue.row', 'Y L1');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpenD(var TP: TestPage "LT PGR Doc"; Route: Text)
    var
        Head: Record "LT PGX Head";
        HostPage: Page "LT PGR Doc";
    begin
        case Route of
            'OpenEdit':
                TP.OpenEdit();
            'OpenView':
                TP.OpenView();
            'OpenNew':
                TP.OpenNew();
            'PageRun':
                begin
                    Head.Get('H1');
                    TP.Trap();
                    HostPage.SetRecord(Head);
                    HostPage.Run();
                end;
        end;
    end;

    [TryFunction]
    local procedure TryGoToD(var TP: TestPage "LT PGR Doc")
    begin
        TP.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryCloseD(var TP: TestPage "LT PGR Doc")
    begin
        TP.Close();
    end;

    [TryFunction]
    local procedure TryDPlainFld(var TP: TestPage "LT PGR Doc")
    begin
        Row := L(TP.PlainFld.Quantity.Editable()) +
            L(TP.PlainFld.Quantity.Enabled()) +
            L(TP.PlainFld."No.".Editable()) +
            L(TP.PlainFld.NoteField.Editable()) +
            L(TP.PlainFld.QtyTrue.Editable()) +
            L(TP.PlainFld.QtyEnTrue.Enabled()) +
            L(TP.PlainFld.Mark.Enabled()) +
            L(TP.PlainFld.Editable()) +
            L(TP.PlainFld.Enabled()) +
            L(TP.PlainFld.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDPlainFld(var TP: TestPage "LT PGR Doc")
    begin
        Row := L(TP.PlainFld.First()) + ' ' + TP.PlainFld."No.".Value();
    end;

    [TryFunction]
    local procedure TryDPlainCst(var TP: TestPage "LT PGR Doc")
    begin
        Row := L(TP.PlainCst.Quantity.Editable()) +
            L(TP.PlainCst.Quantity.Enabled()) +
            L(TP.PlainCst."No.".Editable()) +
            L(TP.PlainCst.NoteField.Editable()) +
            L(TP.PlainCst.QtyTrue.Editable()) +
            L(TP.PlainCst.QtyEnTrue.Enabled()) +
            L(TP.PlainCst.Mark.Enabled()) +
            L(TP.PlainCst.Editable()) +
            L(TP.PlainCst.Enabled()) +
            L(TP.PlainCst.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDPlainCst(var TP: TestPage "LT PGR Doc")
    begin
        Row := L(TP.PlainCst.First()) + ' ' + TP.PlainCst."No.".Value();
    end;

    [TryFunction]
    local procedure TryDPlainCCst(var TP: TestPage "LT PGR Doc")
    begin
        Row := L(TP.PlainCCst.Quantity.Editable()) +
            L(TP.PlainCCst.Quantity.Enabled()) +
            L(TP.PlainCCst."No.".Editable()) +
            L(TP.PlainCCst.NoteField.Editable()) +
            L(TP.PlainCCst.QtyTrue.Editable()) +
            L(TP.PlainCCst.QtyEnTrue.Enabled()) +
            L(TP.PlainCCst.Mark.Enabled()) +
            L(TP.PlainCCst.Editable()) +
            L(TP.PlainCCst.Enabled()) +
            L(TP.PlainCCst.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDPlainCCst(var TP: TestPage "LT PGR Doc")
    begin
        Row := L(TP.PlainCCst.First()) + ' ' + TP.PlainCCst."No.".Value();
    end;

    [TryFunction]
    local procedure TryDPlainVw(var TP: TestPage "LT PGR Doc")
    begin
        Row := L(TP.PlainVw.Quantity.Editable()) +
            L(TP.PlainVw.Quantity.Enabled()) +
            L(TP.PlainVw."No.".Editable()) +
            L(TP.PlainVw.NoteField.Editable()) +
            L(TP.PlainVw.QtyTrue.Editable()) +
            L(TP.PlainVw.QtyEnTrue.Enabled()) +
            L(TP.PlainVw.Mark.Enabled()) +
            L(TP.PlainVw.Editable()) +
            L(TP.PlainVw.Enabled()) +
            L(TP.PlainVw.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDPlainVw(var TP: TestPage "LT PGR Doc")
    begin
        Row := L(TP.PlainVw.First()) + ' ' + TP.PlainVw."No.".Value();
    end;

    [TryFunction]
    local procedure TryDPlainCVw(var TP: TestPage "LT PGR Doc")
    begin
        Row := L(TP.PlainCVw.Quantity.Editable()) +
            L(TP.PlainCVw.Quantity.Enabled()) +
            L(TP.PlainCVw."No.".Editable()) +
            L(TP.PlainCVw.NoteField.Editable()) +
            L(TP.PlainCVw.QtyTrue.Editable()) +
            L(TP.PlainCVw.QtyEnTrue.Enabled()) +
            L(TP.PlainCVw.Mark.Enabled()) +
            L(TP.PlainCVw.Editable()) +
            L(TP.PlainCVw.Enabled()) +
            L(TP.PlainCVw.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDPlainCVw(var TP: TestPage "LT PGR Doc")
    begin
        Row := L(TP.PlainCVw.First()) + ' ' + TP.PlainCVw."No.".Value();
    end;

    [TryFunction]
    local procedure TryDPlainWhr(var TP: TestPage "LT PGR Doc")
    begin
        Row := L(TP.PlainWhr.Quantity.Editable()) +
            L(TP.PlainWhr.Quantity.Enabled()) +
            L(TP.PlainWhr."No.".Editable()) +
            L(TP.PlainWhr.NoteField.Editable()) +
            L(TP.PlainWhr.QtyTrue.Editable()) +
            L(TP.PlainWhr.QtyEnTrue.Enabled()) +
            L(TP.PlainWhr.Mark.Enabled()) +
            L(TP.PlainWhr.Editable()) +
            L(TP.PlainWhr.Enabled()) +
            L(TP.PlainWhr.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDPlainWhr(var TP: TestPage "LT PGR Doc")
    begin
        Row := L(TP.PlainWhr.First()) + ' ' + TP.PlainWhr."No.".Value();
    end;

    local procedure ReadDPlain(var TP: TestPage "LT PGR Doc")
    begin
        if TryDPlainFld(TP) then
            Observer.Observe('PlainFld', Row)
        else
            Observer.ObserveError('PlainFld-err');
        if TryDPlainCst(TP) then
            Observer.Observe('PlainCst', Row)
        else
            Observer.ObserveError('PlainCst-err');
        if TryDPlainCCst(TP) then
            Observer.Observe('PlainCCst', Row)
        else
            Observer.ObserveError('PlainCCst-err');
        if TryDPlainVw(TP) then
            Observer.Observe('PlainVw', Row)
        else
            Observer.ObserveError('PlainVw-err');
        if TryDPlainCVw(TP) then
            Observer.Observe('PlainCVw', Row)
        else
            Observer.ObserveError('PlainCVw-err');
        if TryDPlainWhr(TP) then
            Observer.Observe('PlainWhr', Row)
        else
            Observer.ObserveError('PlainWhr-err');
        if TryRowDPlainFld(TP) then
            Observer.Observe('PlainFld.row', Row)
        else
            Observer.ObserveError('PlainFld.row-err');
        if TryRowDPlainCst(TP) then
            Observer.Observe('PlainCst.row', Row)
        else
            Observer.ObserveError('PlainCst.row-err');
        if TryRowDPlainCCst(TP) then
            Observer.Observe('PlainCCst.row', Row)
        else
            Observer.ObserveError('PlainCCst.row-err');
        if TryRowDPlainVw(TP) then
            Observer.Observe('PlainVw.row', Row)
        else
            Observer.ObserveError('PlainVw.row-err');
        if TryRowDPlainCVw(TP) then
            Observer.Observe('PlainCVw.row', Row)
        else
            Observer.ObserveError('PlainCVw.row-err');
        if TryRowDPlainWhr(TP) then
            Observer.Observe('PlainWhr.row', Row)
        else
            Observer.ObserveError('PlainWhr.row-err');
    end;

    [TryFunction]
    local procedure TryDOffFld(var TP: TestPage "LT PGR Doc")
    begin
        Row := L(TP.OffFld.Quantity.Editable()) +
            L(TP.OffFld.Quantity.Enabled()) +
            L(TP.OffFld."No.".Editable()) +
            L(TP.OffFld.NoteField.Editable()) +
            L(TP.OffFld.QtyTrue.Editable()) +
            L(TP.OffFld.QtyEnTrue.Enabled()) +
            L(TP.OffFld.Mark.Enabled()) +
            L(TP.OffFld.Editable()) +
            L(TP.OffFld.Enabled()) +
            L(TP.OffFld.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDOffFld(var TP: TestPage "LT PGR Doc")
    begin
        Row := L(TP.OffFld.First()) + ' ' + TP.OffFld."No.".Value();
    end;

    [TryFunction]
    local procedure TryDOffCst(var TP: TestPage "LT PGR Doc")
    begin
        Row := L(TP.OffCst.Quantity.Editable()) +
            L(TP.OffCst.Quantity.Enabled()) +
            L(TP.OffCst."No.".Editable()) +
            L(TP.OffCst.NoteField.Editable()) +
            L(TP.OffCst.QtyTrue.Editable()) +
            L(TP.OffCst.QtyEnTrue.Enabled()) +
            L(TP.OffCst.Mark.Enabled()) +
            L(TP.OffCst.Editable()) +
            L(TP.OffCst.Enabled()) +
            L(TP.OffCst.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDOffCst(var TP: TestPage "LT PGR Doc")
    begin
        Row := L(TP.OffCst.First()) + ' ' + TP.OffCst."No.".Value();
    end;

    [TryFunction]
    local procedure TryDOffCCst(var TP: TestPage "LT PGR Doc")
    begin
        Row := L(TP.OffCCst.Quantity.Editable()) +
            L(TP.OffCCst.Quantity.Enabled()) +
            L(TP.OffCCst."No.".Editable()) +
            L(TP.OffCCst.NoteField.Editable()) +
            L(TP.OffCCst.QtyTrue.Editable()) +
            L(TP.OffCCst.QtyEnTrue.Enabled()) +
            L(TP.OffCCst.Mark.Enabled()) +
            L(TP.OffCCst.Editable()) +
            L(TP.OffCCst.Enabled()) +
            L(TP.OffCCst.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDOffCCst(var TP: TestPage "LT PGR Doc")
    begin
        Row := L(TP.OffCCst.First()) + ' ' + TP.OffCCst."No.".Value();
    end;

    [TryFunction]
    local procedure TryDOffVw(var TP: TestPage "LT PGR Doc")
    begin
        Row := L(TP.OffVw.Quantity.Editable()) +
            L(TP.OffVw.Quantity.Enabled()) +
            L(TP.OffVw."No.".Editable()) +
            L(TP.OffVw.NoteField.Editable()) +
            L(TP.OffVw.QtyTrue.Editable()) +
            L(TP.OffVw.QtyEnTrue.Enabled()) +
            L(TP.OffVw.Mark.Enabled()) +
            L(TP.OffVw.Editable()) +
            L(TP.OffVw.Enabled()) +
            L(TP.OffVw.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDOffVw(var TP: TestPage "LT PGR Doc")
    begin
        Row := L(TP.OffVw.First()) + ' ' + TP.OffVw."No.".Value();
    end;

    [TryFunction]
    local procedure TryDOffCVw(var TP: TestPage "LT PGR Doc")
    begin
        Row := L(TP.OffCVw.Quantity.Editable()) +
            L(TP.OffCVw.Quantity.Enabled()) +
            L(TP.OffCVw."No.".Editable()) +
            L(TP.OffCVw.NoteField.Editable()) +
            L(TP.OffCVw.QtyTrue.Editable()) +
            L(TP.OffCVw.QtyEnTrue.Enabled()) +
            L(TP.OffCVw.Mark.Enabled()) +
            L(TP.OffCVw.Editable()) +
            L(TP.OffCVw.Enabled()) +
            L(TP.OffCVw.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDOffCVw(var TP: TestPage "LT PGR Doc")
    begin
        Row := L(TP.OffCVw.First()) + ' ' + TP.OffCVw."No.".Value();
    end;

    [TryFunction]
    local procedure TryDOffWhr(var TP: TestPage "LT PGR Doc")
    begin
        Row := L(TP.OffWhr.Quantity.Editable()) +
            L(TP.OffWhr.Quantity.Enabled()) +
            L(TP.OffWhr."No.".Editable()) +
            L(TP.OffWhr.NoteField.Editable()) +
            L(TP.OffWhr.QtyTrue.Editable()) +
            L(TP.OffWhr.QtyEnTrue.Enabled()) +
            L(TP.OffWhr.Mark.Enabled()) +
            L(TP.OffWhr.Editable()) +
            L(TP.OffWhr.Enabled()) +
            L(TP.OffWhr.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDOffWhr(var TP: TestPage "LT PGR Doc")
    begin
        Row := L(TP.OffWhr.First()) + ' ' + TP.OffWhr."No.".Value();
    end;

    [TryFunction]
    local procedure TryDOffCstTrue(var TP: TestPage "LT PGR Doc")
    begin
        Row := L(TP.OffCstTrue.Quantity.Editable()) +
            L(TP.OffCstTrue.Quantity.Enabled()) +
            L(TP.OffCstTrue."No.".Editable()) +
            L(TP.OffCstTrue.NoteField.Editable()) +
            L(TP.OffCstTrue.QtyTrue.Editable()) +
            L(TP.OffCstTrue.QtyEnTrue.Enabled()) +
            L(TP.OffCstTrue.Mark.Enabled()) +
            L(TP.OffCstTrue.Editable()) +
            L(TP.OffCstTrue.Enabled()) +
            L(TP.OffCstTrue.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDOffCstTrue(var TP: TestPage "LT PGR Doc")
    begin
        Row := L(TP.OffCstTrue.First()) + ' ' + TP.OffCstTrue."No.".Value();
    end;

    local procedure ReadDOff(var TP: TestPage "LT PGR Doc")
    begin
        if TryDOffFld(TP) then
            Observer.Observe('OffFld', Row)
        else
            Observer.ObserveError('OffFld-err');
        if TryDOffCst(TP) then
            Observer.Observe('OffCst', Row)
        else
            Observer.ObserveError('OffCst-err');
        if TryDOffCCst(TP) then
            Observer.Observe('OffCCst', Row)
        else
            Observer.ObserveError('OffCCst-err');
        if TryDOffVw(TP) then
            Observer.Observe('OffVw', Row)
        else
            Observer.ObserveError('OffVw-err');
        if TryDOffCVw(TP) then
            Observer.Observe('OffCVw', Row)
        else
            Observer.ObserveError('OffCVw-err');
        if TryDOffWhr(TP) then
            Observer.Observe('OffWhr', Row)
        else
            Observer.ObserveError('OffWhr-err');
        if TryDOffCstTrue(TP) then
            Observer.Observe('OffCstTrue', Row)
        else
            Observer.ObserveError('OffCstTrue-err');
        if TryRowDOffFld(TP) then
            Observer.Observe('OffFld.row', Row)
        else
            Observer.ObserveError('OffFld.row-err');
        if TryRowDOffCst(TP) then
            Observer.Observe('OffCst.row', Row)
        else
            Observer.ObserveError('OffCst.row-err');
        if TryRowDOffCCst(TP) then
            Observer.Observe('OffCCst.row', Row)
        else
            Observer.ObserveError('OffCCst.row-err');
        if TryRowDOffVw(TP) then
            Observer.Observe('OffVw.row', Row)
        else
            Observer.ObserveError('OffVw.row-err');
        if TryRowDOffCVw(TP) then
            Observer.Observe('OffCVw.row', Row)
        else
            Observer.ObserveError('OffCVw.row-err');
        if TryRowDOffWhr(TP) then
            Observer.Observe('OffWhr.row', Row)
        else
            Observer.ObserveError('OffWhr.row-err');
        if TryRowDOffCstTrue(TP) then
            Observer.Observe('OffCstTrue.row', Row)
        else
            Observer.ObserveError('OffCstTrue.row-err');
    end;

    [TryFunction]
    local procedure TryDEnFld(var TP: TestPage "LT PGR Doc")
    begin
        Row := L(TP.EnFld.Quantity.Editable()) +
            L(TP.EnFld.Quantity.Enabled()) +
            L(TP.EnFld."No.".Editable()) +
            L(TP.EnFld.NoteField.Editable()) +
            L(TP.EnFld.QtyTrue.Editable()) +
            L(TP.EnFld.QtyEnTrue.Enabled()) +
            L(TP.EnFld.Mark.Enabled()) +
            L(TP.EnFld.Editable()) +
            L(TP.EnFld.Enabled()) +
            L(TP.EnFld.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDEnFld(var TP: TestPage "LT PGR Doc")
    begin
        Row := L(TP.EnFld.First()) + ' ' + TP.EnFld."No.".Value();
    end;

    [TryFunction]
    local procedure TryDEnCst(var TP: TestPage "LT PGR Doc")
    begin
        Row := L(TP.EnCst.Quantity.Editable()) +
            L(TP.EnCst.Quantity.Enabled()) +
            L(TP.EnCst."No.".Editable()) +
            L(TP.EnCst.NoteField.Editable()) +
            L(TP.EnCst.QtyTrue.Editable()) +
            L(TP.EnCst.QtyEnTrue.Enabled()) +
            L(TP.EnCst.Mark.Enabled()) +
            L(TP.EnCst.Editable()) +
            L(TP.EnCst.Enabled()) +
            L(TP.EnCst.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDEnCst(var TP: TestPage "LT PGR Doc")
    begin
        Row := L(TP.EnCst.First()) + ' ' + TP.EnCst."No.".Value();
    end;

    [TryFunction]
    local procedure TryDEnCCst(var TP: TestPage "LT PGR Doc")
    begin
        Row := L(TP.EnCCst.Quantity.Editable()) +
            L(TP.EnCCst.Quantity.Enabled()) +
            L(TP.EnCCst."No.".Editable()) +
            L(TP.EnCCst.NoteField.Editable()) +
            L(TP.EnCCst.QtyTrue.Editable()) +
            L(TP.EnCCst.QtyEnTrue.Enabled()) +
            L(TP.EnCCst.Mark.Enabled()) +
            L(TP.EnCCst.Editable()) +
            L(TP.EnCCst.Enabled()) +
            L(TP.EnCCst.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDEnCCst(var TP: TestPage "LT PGR Doc")
    begin
        Row := L(TP.EnCCst.First()) + ' ' + TP.EnCCst."No.".Value();
    end;

    [TryFunction]
    local procedure TryDEnVw(var TP: TestPage "LT PGR Doc")
    begin
        Row := L(TP.EnVw.Quantity.Editable()) +
            L(TP.EnVw.Quantity.Enabled()) +
            L(TP.EnVw."No.".Editable()) +
            L(TP.EnVw.NoteField.Editable()) +
            L(TP.EnVw.QtyTrue.Editable()) +
            L(TP.EnVw.QtyEnTrue.Enabled()) +
            L(TP.EnVw.Mark.Enabled()) +
            L(TP.EnVw.Editable()) +
            L(TP.EnVw.Enabled()) +
            L(TP.EnVw.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDEnVw(var TP: TestPage "LT PGR Doc")
    begin
        Row := L(TP.EnVw.First()) + ' ' + TP.EnVw."No.".Value();
    end;

    [TryFunction]
    local procedure TryDEnCVw(var TP: TestPage "LT PGR Doc")
    begin
        Row := L(TP.EnCVw.Quantity.Editable()) +
            L(TP.EnCVw.Quantity.Enabled()) +
            L(TP.EnCVw."No.".Editable()) +
            L(TP.EnCVw.NoteField.Editable()) +
            L(TP.EnCVw.QtyTrue.Editable()) +
            L(TP.EnCVw.QtyEnTrue.Enabled()) +
            L(TP.EnCVw.Mark.Enabled()) +
            L(TP.EnCVw.Editable()) +
            L(TP.EnCVw.Enabled()) +
            L(TP.EnCVw.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDEnCVw(var TP: TestPage "LT PGR Doc")
    begin
        Row := L(TP.EnCVw.First()) + ' ' + TP.EnCVw."No.".Value();
    end;

    [TryFunction]
    local procedure TryDEnWhr(var TP: TestPage "LT PGR Doc")
    begin
        Row := L(TP.EnWhr.Quantity.Editable()) +
            L(TP.EnWhr.Quantity.Enabled()) +
            L(TP.EnWhr."No.".Editable()) +
            L(TP.EnWhr.NoteField.Editable()) +
            L(TP.EnWhr.QtyTrue.Editable()) +
            L(TP.EnWhr.QtyEnTrue.Enabled()) +
            L(TP.EnWhr.Mark.Enabled()) +
            L(TP.EnWhr.Editable()) +
            L(TP.EnWhr.Enabled()) +
            L(TP.EnWhr.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDEnWhr(var TP: TestPage "LT PGR Doc")
    begin
        Row := L(TP.EnWhr.First()) + ' ' + TP.EnWhr."No.".Value();
    end;

    local procedure ReadDEn(var TP: TestPage "LT PGR Doc")
    begin
        if TryDEnFld(TP) then
            Observer.Observe('EnFld', Row)
        else
            Observer.ObserveError('EnFld-err');
        if TryDEnCst(TP) then
            Observer.Observe('EnCst', Row)
        else
            Observer.ObserveError('EnCst-err');
        if TryDEnCCst(TP) then
            Observer.Observe('EnCCst', Row)
        else
            Observer.ObserveError('EnCCst-err');
        if TryDEnVw(TP) then
            Observer.Observe('EnVw', Row)
        else
            Observer.ObserveError('EnVw-err');
        if TryDEnCVw(TP) then
            Observer.Observe('EnCVw', Row)
        else
            Observer.ObserveError('EnCVw-err');
        if TryDEnWhr(TP) then
            Observer.Observe('EnWhr', Row)
        else
            Observer.ObserveError('EnWhr-err');
        if TryRowDEnFld(TP) then
            Observer.Observe('EnFld.row', Row)
        else
            Observer.ObserveError('EnFld.row-err');
        if TryRowDEnCst(TP) then
            Observer.Observe('EnCst.row', Row)
        else
            Observer.ObserveError('EnCst.row-err');
        if TryRowDEnCCst(TP) then
            Observer.Observe('EnCCst.row', Row)
        else
            Observer.ObserveError('EnCCst.row-err');
        if TryRowDEnVw(TP) then
            Observer.Observe('EnVw.row', Row)
        else
            Observer.ObserveError('EnVw.row-err');
        if TryRowDEnCVw(TP) then
            Observer.Observe('EnCVw.row', Row)
        else
            Observer.ObserveError('EnCVw.row-err');
        if TryRowDEnWhr(TP) then
            Observer.Observe('EnWhr.row', Row)
        else
            Observer.ObserveError('EnWhr.row-err');
    end;

    [Test]
    procedure DPlain_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of field-, const- and view-linked parts on a Document in a group without properties, after OpenEdit: every part reads YYNYYYYYYY; every part shows a row "L1".
    var
        TP: TestPage "LT PGR Doc";
    begin
        Initialize();
        if not TryOpenD(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        if not TryGoToD(TP) then
            Observer.ObserveError('goto-err');
        ReadDPlain(TP);
        if not TryCloseD(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('PlainFld', 'YYNYYYYYYY');
        Observer.Expect('PlainCst', 'YYNYYYYYYY');
        Observer.Expect('PlainCCst', 'YYNYYYYYYY');
        Observer.Expect('PlainVw', 'YYNYYYYYYY');
        Observer.Expect('PlainCVw', 'YYNYYYYYYY');
        Observer.Expect('PlainWhr', 'YYNYYYYYYY');
        Observer.Expect('PlainFld.row', 'Y L1');
        Observer.Expect('PlainCst.row', 'Y L1');
        Observer.Expect('PlainCCst.row', 'Y L1');
        Observer.Expect('PlainVw.row', 'Y L1');
        Observer.Expect('PlainCVw.row', 'Y L1');
        Observer.Expect('PlainWhr.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure DPlain_NoHost_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of field-, const- and view-linked parts on a Document in a group without properties, the host on no record, after OpenEdit: PlainFld, PlainCst, PlainVw, PlainWhr read YYNYYYYYYY; PlainCCst, PlainCVw read NYNYNYYYYY; every part shows no row.
    var
        TP: TestPage "LT PGR Doc";
    begin
        Initialize();
        RemoveHead();
        if not TryOpenD(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        ReadDPlain(TP);
        if not TryCloseD(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('PlainFld', 'YYNYYYYYYY');
        Observer.Expect('PlainCst', 'YYNYYYYYYY');
        Observer.Expect('PlainCCst', 'NYNYNYYYYY');
        Observer.Expect('PlainVw', 'YYNYYYYYYY');
        Observer.Expect('PlainCVw', 'NYNYNYYYYY');
        Observer.Expect('PlainWhr', 'YYNYYYYYYY');
        Observer.Expect('PlainFld.row', 'N ');
        Observer.Expect('PlainCst.row', 'N ');
        Observer.Expect('PlainCCst.row', 'N ');
        Observer.Expect('PlainVw.row', 'N ');
        Observer.Expect('PlainCVw.row', 'N ');
        Observer.Expect('PlainWhr.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure DPlain_OpenView()
    // CLAIM: Editable() and Enabled() of fields of field-, const- and view-linked parts on a Document in a group without properties, after OpenView: every part reads NYNYNYYNYY; every part shows a row "L1".
    var
        TP: TestPage "LT PGR Doc";
    begin
        Initialize();
        if not TryOpenD(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        if not TryGoToD(TP) then
            Observer.ObserveError('goto-err');
        ReadDPlain(TP);
        if not TryCloseD(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('PlainFld', 'NYNYNYYNYY');
        Observer.Expect('PlainCst', 'NYNYNYYNYY');
        Observer.Expect('PlainCCst', 'NYNYNYYNYY');
        Observer.Expect('PlainVw', 'NYNYNYYNYY');
        Observer.Expect('PlainCVw', 'NYNYNYYNYY');
        Observer.Expect('PlainWhr', 'NYNYNYYNYY');
        Observer.Expect('PlainFld.row', 'Y L1');
        Observer.Expect('PlainCst.row', 'Y L1');
        Observer.Expect('PlainCCst.row', 'Y L1');
        Observer.Expect('PlainVw.row', 'Y L1');
        Observer.Expect('PlainCVw.row', 'Y L1');
        Observer.Expect('PlainWhr.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure DPlain_NoHost_OpenView()
    // CLAIM: Editable() and Enabled() of fields of field-, const- and view-linked parts on a Document in a group without properties, the host on no record, after OpenView: every part reads NYNYNYYNYY; every part shows no row.
    var
        TP: TestPage "LT PGR Doc";
    begin
        Initialize();
        RemoveHead();
        if not TryOpenD(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        ReadDPlain(TP);
        if not TryCloseD(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('PlainFld', 'NYNYNYYNYY');
        Observer.Expect('PlainCst', 'NYNYNYYNYY');
        Observer.Expect('PlainCCst', 'NYNYNYYNYY');
        Observer.Expect('PlainVw', 'NYNYNYYNYY');
        Observer.Expect('PlainCVw', 'NYNYNYYNYY');
        Observer.Expect('PlainWhr', 'NYNYNYYNYY');
        Observer.Expect('PlainFld.row', 'N ');
        Observer.Expect('PlainCst.row', 'N ');
        Observer.Expect('PlainCCst.row', 'N ');
        Observer.Expect('PlainVw.row', 'N ');
        Observer.Expect('PlainCVw.row', 'N ');
        Observer.Expect('PlainWhr.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure DOff_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of field-, const- and view-linked parts on a Document in a group with Editable = false, after OpenEdit: every part reads NYNNNYYYYY; every part shows a row "L1".
    var
        TP: TestPage "LT PGR Doc";
    begin
        Initialize();
        if not TryOpenD(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        if not TryGoToD(TP) then
            Observer.ObserveError('goto-err');
        ReadDOff(TP);
        if not TryCloseD(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('OffFld', 'NYNNNYYYYY');
        Observer.Expect('OffCst', 'NYNNNYYYYY');
        Observer.Expect('OffCCst', 'NYNNNYYYYY');
        Observer.Expect('OffVw', 'NYNNNYYYYY');
        Observer.Expect('OffCVw', 'NYNNNYYYYY');
        Observer.Expect('OffWhr', 'NYNNNYYYYY');
        Observer.Expect('OffCstTrue', 'NYNNNYYYYY');
        Observer.Expect('OffFld.row', 'Y L1');
        Observer.Expect('OffCst.row', 'Y L1');
        Observer.Expect('OffCCst.row', 'Y L1');
        Observer.Expect('OffVw.row', 'Y L1');
        Observer.Expect('OffCVw.row', 'Y L1');
        Observer.Expect('OffWhr.row', 'Y L1');
        Observer.Expect('OffCstTrue.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure DOff_NoHost_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of field-, const- and view-linked parts on a Document in a group with Editable = false, the host on no record, after OpenEdit: every part reads NYNNNYYYYY; every part shows no row.
    var
        TP: TestPage "LT PGR Doc";
    begin
        Initialize();
        RemoveHead();
        if not TryOpenD(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        ReadDOff(TP);
        if not TryCloseD(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('OffFld', 'NYNNNYYYYY');
        Observer.Expect('OffCst', 'NYNNNYYYYY');
        Observer.Expect('OffCCst', 'NYNNNYYYYY');
        Observer.Expect('OffVw', 'NYNNNYYYYY');
        Observer.Expect('OffCVw', 'NYNNNYYYYY');
        Observer.Expect('OffWhr', 'NYNNNYYYYY');
        Observer.Expect('OffCstTrue', 'NYNNNYYYYY');
        Observer.Expect('OffFld.row', 'N ');
        Observer.Expect('OffCst.row', 'N ');
        Observer.Expect('OffCCst.row', 'N ');
        Observer.Expect('OffVw.row', 'N ');
        Observer.Expect('OffCVw.row', 'N ');
        Observer.Expect('OffWhr.row', 'N ');
        Observer.Expect('OffCstTrue.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure DOff_OpenView()
    // CLAIM: Editable() and Enabled() of fields of field-, const- and view-linked parts on a Document in a group with Editable = false, after OpenView: every part reads NYNNNYYNYY; every part shows a row "L1".
    var
        TP: TestPage "LT PGR Doc";
    begin
        Initialize();
        if not TryOpenD(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        if not TryGoToD(TP) then
            Observer.ObserveError('goto-err');
        ReadDOff(TP);
        if not TryCloseD(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('OffFld', 'NYNNNYYNYY');
        Observer.Expect('OffCst', 'NYNNNYYNYY');
        Observer.Expect('OffCCst', 'NYNNNYYNYY');
        Observer.Expect('OffVw', 'NYNNNYYNYY');
        Observer.Expect('OffCVw', 'NYNNNYYNYY');
        Observer.Expect('OffWhr', 'NYNNNYYNYY');
        Observer.Expect('OffCstTrue', 'NYNNNYYNYY');
        Observer.Expect('OffFld.row', 'Y L1');
        Observer.Expect('OffCst.row', 'Y L1');
        Observer.Expect('OffCCst.row', 'Y L1');
        Observer.Expect('OffVw.row', 'Y L1');
        Observer.Expect('OffCVw.row', 'Y L1');
        Observer.Expect('OffWhr.row', 'Y L1');
        Observer.Expect('OffCstTrue.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure DOff_NoHost_OpenView()
    // CLAIM: Editable() and Enabled() of fields of field-, const- and view-linked parts on a Document in a group with Editable = false, the host on no record, after OpenView: every part reads NYNNNYYNYY; every part shows no row.
    var
        TP: TestPage "LT PGR Doc";
    begin
        Initialize();
        RemoveHead();
        if not TryOpenD(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        ReadDOff(TP);
        if not TryCloseD(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('OffFld', 'NYNNNYYNYY');
        Observer.Expect('OffCst', 'NYNNNYYNYY');
        Observer.Expect('OffCCst', 'NYNNNYYNYY');
        Observer.Expect('OffVw', 'NYNNNYYNYY');
        Observer.Expect('OffCVw', 'NYNNNYYNYY');
        Observer.Expect('OffWhr', 'NYNNNYYNYY');
        Observer.Expect('OffCstTrue', 'NYNNNYYNYY');
        Observer.Expect('OffFld.row', 'N ');
        Observer.Expect('OffCst.row', 'N ');
        Observer.Expect('OffCCst.row', 'N ');
        Observer.Expect('OffVw.row', 'N ');
        Observer.Expect('OffCVw.row', 'N ');
        Observer.Expect('OffWhr.row', 'N ');
        Observer.Expect('OffCstTrue.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure DEn_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of field-, const- and view-linked parts on a Document in a group with Enabled = false, after OpenEdit: every part reads YNNYYNYYNN; every part shows a row "L1".
    var
        TP: TestPage "LT PGR Doc";
    begin
        Initialize();
        if not TryOpenD(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        if not TryGoToD(TP) then
            Observer.ObserveError('goto-err');
        ReadDEn(TP);
        if not TryCloseD(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('EnFld', 'YNNYYNYYNN');
        Observer.Expect('EnCst', 'YNNYYNYYNN');
        Observer.Expect('EnCCst', 'YNNYYNYYNN');
        Observer.Expect('EnVw', 'YNNYYNYYNN');
        Observer.Expect('EnCVw', 'YNNYYNYYNN');
        Observer.Expect('EnWhr', 'YNNYYNYYNN');
        Observer.Expect('EnFld.row', 'Y L1');
        Observer.Expect('EnCst.row', 'Y L1');
        Observer.Expect('EnCCst.row', 'Y L1');
        Observer.Expect('EnVw.row', 'Y L1');
        Observer.Expect('EnCVw.row', 'Y L1');
        Observer.Expect('EnWhr.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure DEn_NoHost_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of field-, const- and view-linked parts on a Document in a group with Enabled = false, the host on no record, after OpenEdit: EnFld, EnCst, EnVw, EnWhr read YNNYYNYYNN; EnCCst, EnCVw read NNNYNNYYNN; every part shows no row.
    var
        TP: TestPage "LT PGR Doc";
    begin
        Initialize();
        RemoveHead();
        if not TryOpenD(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        ReadDEn(TP);
        if not TryCloseD(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('EnFld', 'YNNYYNYYNN');
        Observer.Expect('EnCst', 'YNNYYNYYNN');
        Observer.Expect('EnCCst', 'NNNYNNYYNN');
        Observer.Expect('EnVw', 'YNNYYNYYNN');
        Observer.Expect('EnCVw', 'NNNYNNYYNN');
        Observer.Expect('EnWhr', 'YNNYYNYYNN');
        Observer.Expect('EnFld.row', 'N ');
        Observer.Expect('EnCst.row', 'N ');
        Observer.Expect('EnCCst.row', 'N ');
        Observer.Expect('EnVw.row', 'N ');
        Observer.Expect('EnCVw.row', 'N ');
        Observer.Expect('EnWhr.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure DEn_OpenView()
    // CLAIM: Editable() and Enabled() of fields of field-, const- and view-linked parts on a Document in a group with Enabled = false, after OpenView: every part reads NNNYNNYNNN; every part shows a row "L1".
    var
        TP: TestPage "LT PGR Doc";
    begin
        Initialize();
        if not TryOpenD(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        if not TryGoToD(TP) then
            Observer.ObserveError('goto-err');
        ReadDEn(TP);
        if not TryCloseD(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('EnFld', 'NNNYNNYNNN');
        Observer.Expect('EnCst', 'NNNYNNYNNN');
        Observer.Expect('EnCCst', 'NNNYNNYNNN');
        Observer.Expect('EnVw', 'NNNYNNYNNN');
        Observer.Expect('EnCVw', 'NNNYNNYNNN');
        Observer.Expect('EnWhr', 'NNNYNNYNNN');
        Observer.Expect('EnFld.row', 'Y L1');
        Observer.Expect('EnCst.row', 'Y L1');
        Observer.Expect('EnCCst.row', 'Y L1');
        Observer.Expect('EnVw.row', 'Y L1');
        Observer.Expect('EnCVw.row', 'Y L1');
        Observer.Expect('EnWhr.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure DEn_NoHost_OpenView()
    // CLAIM: Editable() and Enabled() of fields of field-, const- and view-linked parts on a Document in a group with Enabled = false, the host on no record, after OpenView: every part reads NNNYNNYNNN; every part shows no row.
    var
        TP: TestPage "LT PGR Doc";
    begin
        Initialize();
        RemoveHead();
        if not TryOpenD(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        ReadDEn(TP);
        if not TryCloseD(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('EnFld', 'NNNYNNYNNN');
        Observer.Expect('EnCst', 'NNNYNNYNNN');
        Observer.Expect('EnCCst', 'NNNYNNYNNN');
        Observer.Expect('EnVw', 'NNNYNNYNNN');
        Observer.Expect('EnCVw', 'NNNYNNYNNN');
        Observer.Expect('EnWhr', 'NNNYNNYNNN');
        Observer.Expect('EnFld.row', 'N ');
        Observer.Expect('EnCst.row', 'N ');
        Observer.Expect('EnCCst.row', 'N ');
        Observer.Expect('EnVw.row', 'N ');
        Observer.Expect('EnCVw.row', 'N ');
        Observer.Expect('EnWhr.row', 'N ');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpenN(var TP: TestPage "LT PGR NoSrc"; Route: Text)
    begin
        case Route of
            'OpenEdit':
                TP.OpenEdit();
            'OpenView':
                TP.OpenView();
        end;
    end;

    [TryFunction]
    local procedure TryCloseN(var TP: TestPage "LT PGR NoSrc")
    begin
        TP.Close();
    end;

    [TryFunction]
    local procedure TryNPlainCst(var TP: TestPage "LT PGR NoSrc")
    begin
        Row := L(TP.PlainCst.Quantity.Editable()) +
            L(TP.PlainCst.Quantity.Enabled()) +
            L(TP.PlainCst."No.".Editable()) +
            L(TP.PlainCst.NoteField.Editable()) +
            L(TP.PlainCst.QtyTrue.Editable()) +
            L(TP.PlainCst.QtyEnTrue.Enabled()) +
            L(TP.PlainCst.Mark.Enabled()) +
            L(TP.PlainCst.Editable()) +
            L(TP.PlainCst.Enabled()) +
            L(TP.PlainCst.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowNPlainCst(var TP: TestPage "LT PGR NoSrc")
    begin
        Row := L(TP.PlainCst.First()) + ' ' + TP.PlainCst."No.".Value();
    end;

    [TryFunction]
    local procedure TryNPlainCCst(var TP: TestPage "LT PGR NoSrc")
    begin
        Row := L(TP.PlainCCst.Quantity.Editable()) +
            L(TP.PlainCCst.Quantity.Enabled()) +
            L(TP.PlainCCst."No.".Editable()) +
            L(TP.PlainCCst.NoteField.Editable()) +
            L(TP.PlainCCst.QtyTrue.Editable()) +
            L(TP.PlainCCst.QtyEnTrue.Enabled()) +
            L(TP.PlainCCst.Mark.Enabled()) +
            L(TP.PlainCCst.Editable()) +
            L(TP.PlainCCst.Enabled()) +
            L(TP.PlainCCst.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowNPlainCCst(var TP: TestPage "LT PGR NoSrc")
    begin
        Row := L(TP.PlainCCst.First()) + ' ' + TP.PlainCCst."No.".Value();
    end;

    [TryFunction]
    local procedure TryNPlainExpr(var TP: TestPage "LT PGR NoSrc")
    begin
        Row := L(TP.PlainExpr.Quantity.Editable()) +
            L(TP.PlainExpr.Quantity.Enabled()) +
            L(TP.PlainExpr."No.".Editable()) +
            L(TP.PlainExpr.NoteField.Editable()) +
            L(TP.PlainExpr.QtyTrue.Editable()) +
            L(TP.PlainExpr.QtyEnTrue.Enabled()) +
            L(TP.PlainExpr.Mark.Enabled()) +
            L(TP.PlainExpr.Editable()) +
            L(TP.PlainExpr.Enabled()) +
            L(TP.PlainExpr.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowNPlainExpr(var TP: TestPage "LT PGR NoSrc")
    begin
        Row := L(TP.PlainExpr.First()) + ' ' + TP.PlainExpr."No.".Value();
    end;

    [TryFunction]
    local procedure TryNPlainExprEn(var TP: TestPage "LT PGR NoSrc")
    begin
        Row := L(TP.PlainExprEn.Quantity.Editable()) +
            L(TP.PlainExprEn.Quantity.Enabled()) +
            L(TP.PlainExprEn."No.".Editable()) +
            L(TP.PlainExprEn.NoteField.Editable()) +
            L(TP.PlainExprEn.QtyTrue.Editable()) +
            L(TP.PlainExprEn.QtyEnTrue.Enabled()) +
            L(TP.PlainExprEn.Mark.Enabled()) +
            L(TP.PlainExprEn.Editable()) +
            L(TP.PlainExprEn.Enabled()) +
            L(TP.PlainExprEn.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowNPlainExprEn(var TP: TestPage "LT PGR NoSrc")
    begin
        Row := L(TP.PlainExprEn.First()) + ' ' + TP.PlainExprEn."No.".Value();
    end;

    local procedure ReadNPlain(var TP: TestPage "LT PGR NoSrc")
    begin
        if TryNPlainCst(TP) then
            Observer.Observe('PlainCst', Row)
        else
            Observer.ObserveError('PlainCst-err');
        if TryNPlainCCst(TP) then
            Observer.Observe('PlainCCst', Row)
        else
            Observer.ObserveError('PlainCCst-err');
        if TryNPlainExpr(TP) then
            Observer.Observe('PlainExpr', Row)
        else
            Observer.ObserveError('PlainExpr-err');
        if TryNPlainExprEn(TP) then
            Observer.Observe('PlainExprEn', Row)
        else
            Observer.ObserveError('PlainExprEn-err');
        if TryRowNPlainCst(TP) then
            Observer.Observe('PlainCst.row', Row)
        else
            Observer.ObserveError('PlainCst.row-err');
        if TryRowNPlainCCst(TP) then
            Observer.Observe('PlainCCst.row', Row)
        else
            Observer.ObserveError('PlainCCst.row-err');
        if TryRowNPlainExpr(TP) then
            Observer.Observe('PlainExpr.row', Row)
        else
            Observer.ObserveError('PlainExpr.row-err');
        if TryRowNPlainExprEn(TP) then
            Observer.Observe('PlainExprEn.row', Row)
        else
            Observer.ObserveError('PlainExprEn.row-err');
    end;

    [TryFunction]
    local procedure TryNOffCst(var TP: TestPage "LT PGR NoSrc")
    begin
        Row := L(TP.OffCst.Quantity.Editable()) +
            L(TP.OffCst.Quantity.Enabled()) +
            L(TP.OffCst."No.".Editable()) +
            L(TP.OffCst.NoteField.Editable()) +
            L(TP.OffCst.QtyTrue.Editable()) +
            L(TP.OffCst.QtyEnTrue.Enabled()) +
            L(TP.OffCst.Mark.Enabled()) +
            L(TP.OffCst.Editable()) +
            L(TP.OffCst.Enabled()) +
            L(TP.OffCst.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowNOffCst(var TP: TestPage "LT PGR NoSrc")
    begin
        Row := L(TP.OffCst.First()) + ' ' + TP.OffCst."No.".Value();
    end;

    [TryFunction]
    local procedure TryNOffCCst(var TP: TestPage "LT PGR NoSrc")
    begin
        Row := L(TP.OffCCst.Quantity.Editable()) +
            L(TP.OffCCst.Quantity.Enabled()) +
            L(TP.OffCCst."No.".Editable()) +
            L(TP.OffCCst.NoteField.Editable()) +
            L(TP.OffCCst.QtyTrue.Editable()) +
            L(TP.OffCCst.QtyEnTrue.Enabled()) +
            L(TP.OffCCst.Mark.Enabled()) +
            L(TP.OffCCst.Editable()) +
            L(TP.OffCCst.Enabled()) +
            L(TP.OffCCst.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowNOffCCst(var TP: TestPage "LT PGR NoSrc")
    begin
        Row := L(TP.OffCCst.First()) + ' ' + TP.OffCCst."No.".Value();
    end;

    [TryFunction]
    local procedure TryNOffExpr(var TP: TestPage "LT PGR NoSrc")
    begin
        Row := L(TP.OffExpr.Quantity.Editable()) +
            L(TP.OffExpr.Quantity.Enabled()) +
            L(TP.OffExpr."No.".Editable()) +
            L(TP.OffExpr.NoteField.Editable()) +
            L(TP.OffExpr.QtyTrue.Editable()) +
            L(TP.OffExpr.QtyEnTrue.Enabled()) +
            L(TP.OffExpr.Mark.Enabled()) +
            L(TP.OffExpr.Editable()) +
            L(TP.OffExpr.Enabled()) +
            L(TP.OffExpr.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowNOffExpr(var TP: TestPage "LT PGR NoSrc")
    begin
        Row := L(TP.OffExpr.First()) + ' ' + TP.OffExpr."No.".Value();
    end;

    [TryFunction]
    local procedure TryNOffExprEn(var TP: TestPage "LT PGR NoSrc")
    begin
        Row := L(TP.OffExprEn.Quantity.Editable()) +
            L(TP.OffExprEn.Quantity.Enabled()) +
            L(TP.OffExprEn."No.".Editable()) +
            L(TP.OffExprEn.NoteField.Editable()) +
            L(TP.OffExprEn.QtyTrue.Editable()) +
            L(TP.OffExprEn.QtyEnTrue.Enabled()) +
            L(TP.OffExprEn.Mark.Enabled()) +
            L(TP.OffExprEn.Editable()) +
            L(TP.OffExprEn.Enabled()) +
            L(TP.OffExprEn.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowNOffExprEn(var TP: TestPage "LT PGR NoSrc")
    begin
        Row := L(TP.OffExprEn.First()) + ' ' + TP.OffExprEn."No.".Value();
    end;

    local procedure ReadNOff(var TP: TestPage "LT PGR NoSrc")
    begin
        if TryNOffCst(TP) then
            Observer.Observe('OffCst', Row)
        else
            Observer.ObserveError('OffCst-err');
        if TryNOffCCst(TP) then
            Observer.Observe('OffCCst', Row)
        else
            Observer.ObserveError('OffCCst-err');
        if TryNOffExpr(TP) then
            Observer.Observe('OffExpr', Row)
        else
            Observer.ObserveError('OffExpr-err');
        if TryNOffExprEn(TP) then
            Observer.Observe('OffExprEn', Row)
        else
            Observer.ObserveError('OffExprEn-err');
        if TryRowNOffCst(TP) then
            Observer.Observe('OffCst.row', Row)
        else
            Observer.ObserveError('OffCst.row-err');
        if TryRowNOffCCst(TP) then
            Observer.Observe('OffCCst.row', Row)
        else
            Observer.ObserveError('OffCCst.row-err');
        if TryRowNOffExpr(TP) then
            Observer.Observe('OffExpr.row', Row)
        else
            Observer.ObserveError('OffExpr.row-err');
        if TryRowNOffExprEn(TP) then
            Observer.Observe('OffExprEn.row', Row)
        else
            Observer.ObserveError('OffExprEn.row-err');
    end;

    [TryFunction]
    local procedure TryNEnCst(var TP: TestPage "LT PGR NoSrc")
    begin
        Row := L(TP.EnCst.Quantity.Editable()) +
            L(TP.EnCst.Quantity.Enabled()) +
            L(TP.EnCst."No.".Editable()) +
            L(TP.EnCst.NoteField.Editable()) +
            L(TP.EnCst.QtyTrue.Editable()) +
            L(TP.EnCst.QtyEnTrue.Enabled()) +
            L(TP.EnCst.Mark.Enabled()) +
            L(TP.EnCst.Editable()) +
            L(TP.EnCst.Enabled()) +
            L(TP.EnCst.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowNEnCst(var TP: TestPage "LT PGR NoSrc")
    begin
        Row := L(TP.EnCst.First()) + ' ' + TP.EnCst."No.".Value();
    end;

    [TryFunction]
    local procedure TryNEnCCst(var TP: TestPage "LT PGR NoSrc")
    begin
        Row := L(TP.EnCCst.Quantity.Editable()) +
            L(TP.EnCCst.Quantity.Enabled()) +
            L(TP.EnCCst."No.".Editable()) +
            L(TP.EnCCst.NoteField.Editable()) +
            L(TP.EnCCst.QtyTrue.Editable()) +
            L(TP.EnCCst.QtyEnTrue.Enabled()) +
            L(TP.EnCCst.Mark.Enabled()) +
            L(TP.EnCCst.Editable()) +
            L(TP.EnCCst.Enabled()) +
            L(TP.EnCCst.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowNEnCCst(var TP: TestPage "LT PGR NoSrc")
    begin
        Row := L(TP.EnCCst.First()) + ' ' + TP.EnCCst."No.".Value();
    end;

    [TryFunction]
    local procedure TryNEnExpr(var TP: TestPage "LT PGR NoSrc")
    begin
        Row := L(TP.EnExpr.Quantity.Editable()) +
            L(TP.EnExpr.Quantity.Enabled()) +
            L(TP.EnExpr."No.".Editable()) +
            L(TP.EnExpr.NoteField.Editable()) +
            L(TP.EnExpr.QtyTrue.Editable()) +
            L(TP.EnExpr.QtyEnTrue.Enabled()) +
            L(TP.EnExpr.Mark.Enabled()) +
            L(TP.EnExpr.Editable()) +
            L(TP.EnExpr.Enabled()) +
            L(TP.EnExpr.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowNEnExpr(var TP: TestPage "LT PGR NoSrc")
    begin
        Row := L(TP.EnExpr.First()) + ' ' + TP.EnExpr."No.".Value();
    end;

    [TryFunction]
    local procedure TryNEnExprEn(var TP: TestPage "LT PGR NoSrc")
    begin
        Row := L(TP.EnExprEn.Quantity.Editable()) +
            L(TP.EnExprEn.Quantity.Enabled()) +
            L(TP.EnExprEn."No.".Editable()) +
            L(TP.EnExprEn.NoteField.Editable()) +
            L(TP.EnExprEn.QtyTrue.Editable()) +
            L(TP.EnExprEn.QtyEnTrue.Enabled()) +
            L(TP.EnExprEn.Mark.Enabled()) +
            L(TP.EnExprEn.Editable()) +
            L(TP.EnExprEn.Enabled()) +
            L(TP.EnExprEn.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowNEnExprEn(var TP: TestPage "LT PGR NoSrc")
    begin
        Row := L(TP.EnExprEn.First()) + ' ' + TP.EnExprEn."No.".Value();
    end;

    local procedure ReadNEn(var TP: TestPage "LT PGR NoSrc")
    begin
        if TryNEnCst(TP) then
            Observer.Observe('EnCst', Row)
        else
            Observer.ObserveError('EnCst-err');
        if TryNEnCCst(TP) then
            Observer.Observe('EnCCst', Row)
        else
            Observer.ObserveError('EnCCst-err');
        if TryNEnExpr(TP) then
            Observer.Observe('EnExpr', Row)
        else
            Observer.ObserveError('EnExpr-err');
        if TryNEnExprEn(TP) then
            Observer.Observe('EnExprEn', Row)
        else
            Observer.ObserveError('EnExprEn-err');
        if TryRowNEnCst(TP) then
            Observer.Observe('EnCst.row', Row)
        else
            Observer.ObserveError('EnCst.row-err');
        if TryRowNEnCCst(TP) then
            Observer.Observe('EnCCst.row', Row)
        else
            Observer.ObserveError('EnCCst.row-err');
        if TryRowNEnExpr(TP) then
            Observer.Observe('EnExpr.row', Row)
        else
            Observer.ObserveError('EnExpr.row-err');
        if TryRowNEnExprEn(TP) then
            Observer.Observe('EnExprEn.row', Row)
        else
            Observer.ObserveError('EnExprEn.row-err');
    end;

    [Test]
    procedure NPlain_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of const-linked and expression parts on a Card without a source table in a group without properties, after OpenEdit: every part reads YYNYYYYYYY; every part shows a row "L1".
    var
        TP: TestPage "LT PGR NoSrc";
    begin
        Initialize();
        if not TryOpenN(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        ReadNPlain(TP);
        if not TryCloseN(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('PlainCst', 'YYNYYYYYYY');
        Observer.Expect('PlainCCst', 'YYNYYYYYYY');
        Observer.Expect('PlainExpr', 'YYNYYYYYYY');
        Observer.Expect('PlainExprEn', 'YYNYYYYYYY');
        Observer.Expect('PlainCst.row', 'Y L1');
        Observer.Expect('PlainCCst.row', 'Y L1');
        Observer.Expect('PlainExpr.row', 'Y L1');
        Observer.Expect('PlainExprEn.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure NPlain_OpenView()
    // CLAIM: Editable() and Enabled() of fields of const-linked and expression parts on a Card without a source table in a group without properties, after OpenView: every part reads YYNYYYYNYY; every part shows a row "L1".
    var
        TP: TestPage "LT PGR NoSrc";
    begin
        Initialize();
        if not TryOpenN(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        ReadNPlain(TP);
        if not TryCloseN(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('PlainCst', 'YYNYYYYNYY');
        Observer.Expect('PlainCCst', 'YYNYYYYNYY');
        Observer.Expect('PlainExpr', 'YYNYYYYNYY');
        Observer.Expect('PlainExprEn', 'YYNYYYYNYY');
        Observer.Expect('PlainCst.row', 'Y L1');
        Observer.Expect('PlainCCst.row', 'Y L1');
        Observer.Expect('PlainExpr.row', 'Y L1');
        Observer.Expect('PlainExprEn.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure NOff_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of const-linked and expression parts on a Card without a source table in a group with Editable = false, after OpenEdit: every part reads NYNNNYYYYY; every part shows a row "L1".
    var
        TP: TestPage "LT PGR NoSrc";
    begin
        Initialize();
        if not TryOpenN(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        ReadNOff(TP);
        if not TryCloseN(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('OffCst', 'NYNNNYYYYY');
        Observer.Expect('OffCCst', 'NYNNNYYYYY');
        Observer.Expect('OffExpr', 'NYNNNYYYYY');
        Observer.Expect('OffExprEn', 'NYNNNYYYYY');
        Observer.Expect('OffCst.row', 'Y L1');
        Observer.Expect('OffCCst.row', 'Y L1');
        Observer.Expect('OffExpr.row', 'Y L1');
        Observer.Expect('OffExprEn.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure NOff_OpenView()
    // CLAIM: Editable() and Enabled() of fields of const-linked and expression parts on a Card without a source table in a group with Editable = false, after OpenView: every part reads NYNNNYYNYY; every part shows a row "L1".
    var
        TP: TestPage "LT PGR NoSrc";
    begin
        Initialize();
        if not TryOpenN(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        ReadNOff(TP);
        if not TryCloseN(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('OffCst', 'NYNNNYYNYY');
        Observer.Expect('OffCCst', 'NYNNNYYNYY');
        Observer.Expect('OffExpr', 'NYNNNYYNYY');
        Observer.Expect('OffExprEn', 'NYNNNYYNYY');
        Observer.Expect('OffCst.row', 'Y L1');
        Observer.Expect('OffCCst.row', 'Y L1');
        Observer.Expect('OffExpr.row', 'Y L1');
        Observer.Expect('OffExprEn.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure NEn_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of const-linked and expression parts on a Card without a source table in a group with Enabled = false, after OpenEdit: every part reads YNNYYNYYNN; every part shows a row "L1".
    var
        TP: TestPage "LT PGR NoSrc";
    begin
        Initialize();
        if not TryOpenN(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        ReadNEn(TP);
        if not TryCloseN(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('EnCst', 'YNNYYNYYNN');
        Observer.Expect('EnCCst', 'YNNYYNYYNN');
        Observer.Expect('EnExpr', 'YNNYYNYYNN');
        Observer.Expect('EnExprEn', 'YNNYYNYYNN');
        Observer.Expect('EnCst.row', 'Y L1');
        Observer.Expect('EnCCst.row', 'Y L1');
        Observer.Expect('EnExpr.row', 'Y L1');
        Observer.Expect('EnExprEn.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure NEn_OpenView()
    // CLAIM: Editable() and Enabled() of fields of const-linked and expression parts on a Card without a source table in a group with Enabled = false, after OpenView: every part reads YNNYYNYNNN; every part shows a row "L1".
    var
        TP: TestPage "LT PGR NoSrc";
    begin
        Initialize();
        if not TryOpenN(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        ReadNEn(TP);
        if not TryCloseN(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('EnCst', 'YNNYYNYNNN');
        Observer.Expect('EnCCst', 'YNNYYNYNNN');
        Observer.Expect('EnExpr', 'YNNYYNYNNN');
        Observer.Expect('EnExprEn', 'YNNYYNYNNN');
        Observer.Expect('EnCst.row', 'Y L1');
        Observer.Expect('EnCCst.row', 'Y L1');
        Observer.Expect('EnExpr.row', 'Y L1');
        Observer.Expect('EnExprEn.row', 'Y L1');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpenEdF(var TP: TestPage "LT PGR EdF"; Route: Text)
    begin
        case Route of
            'OpenEdit':
                TP.OpenEdit();
            'OpenView':
                TP.OpenView();
        end;
    end;

    [TryFunction]
    local procedure TryCloseEdF(var TP: TestPage "LT PGR EdF")
    begin
        TP.Close();
    end;

    [TryFunction]
    local procedure TryEdFLines(var TP: TestPage "LT PGR EdF")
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
    local procedure TryRowEdFLines(var TP: TestPage "LT PGR EdF")
    begin
        Row := L(TP.Lines.First()) + ' ' + TP.Lines."No.".Value();
    end;

    [TryFunction]
    local procedure TryEdFCardP(var TP: TestPage "LT PGR EdF")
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
    local procedure TryRowEdFCardP(var TP: TestPage "LT PGR EdF")
    begin
        Row := L(TP.CardP.First()) + ' ' + TP.CardP."No.".Value();
    end;

    [TryFunction]
    local procedure TryEdFCst(var TP: TestPage "LT PGR EdF")
    begin
        Row := L(TP.Cst.Quantity.Editable()) +
            L(TP.Cst.Quantity.Enabled()) +
            L(TP.Cst."No.".Editable()) +
            L(TP.Cst.NoteField.Editable()) +
            L(TP.Cst.QtyTrue.Editable()) +
            L(TP.Cst.QtyEnTrue.Enabled()) +
            L(TP.Cst.Mark.Enabled()) +
            L(TP.Cst.Editable()) +
            L(TP.Cst.Enabled()) +
            L(TP.Cst.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowEdFCst(var TP: TestPage "LT PGR EdF")
    begin
        Row := L(TP.Cst.First()) + ' ' + TP.Cst."No.".Value();
    end;

    [TryFunction]
    local procedure TryEdFCCst(var TP: TestPage "LT PGR EdF")
    begin
        Row := L(TP.CCst.Quantity.Editable()) +
            L(TP.CCst.Quantity.Enabled()) +
            L(TP.CCst."No.".Editable()) +
            L(TP.CCst.NoteField.Editable()) +
            L(TP.CCst.QtyTrue.Editable()) +
            L(TP.CCst.QtyEnTrue.Enabled()) +
            L(TP.CCst.Mark.Enabled()) +
            L(TP.CCst.Editable()) +
            L(TP.CCst.Enabled()) +
            L(TP.CCst.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowEdFCCst(var TP: TestPage "LT PGR EdF")
    begin
        Row := L(TP.CCst.First()) + ' ' + TP.CCst."No.".Value();
    end;

    [TryFunction]
    local procedure TryEdFCstN(var TP: TestPage "LT PGR EdF")
    begin
        Row := L(TP.CstN.Quantity.Editable()) +
            L(TP.CstN.Quantity.Enabled()) +
            L(TP.CstN."No.".Editable()) +
            L(TP.CstN.NoteField.Editable()) +
            L(TP.CstN.QtyTrue.Editable()) +
            L(TP.CstN.QtyEnTrue.Enabled()) +
            L(TP.CstN.Mark.Enabled()) +
            L(TP.CstN.Editable()) +
            L(TP.CstN.Enabled()) +
            L(TP.CstN.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowEdFCstN(var TP: TestPage "LT PGR EdF")
    begin
        Row := L(TP.CstN.First()) + ' ' + TP.CstN."No.".Value();
    end;

    [TryFunction]
    local procedure TryEdFCCstN(var TP: TestPage "LT PGR EdF")
    begin
        Row := L(TP.CCstN.Quantity.Editable()) +
            L(TP.CCstN.Quantity.Enabled()) +
            L(TP.CCstN."No.".Editable()) +
            L(TP.CCstN.NoteField.Editable()) +
            L(TP.CCstN.QtyTrue.Editable()) +
            L(TP.CCstN.QtyEnTrue.Enabled()) +
            L(TP.CCstN.Mark.Enabled()) +
            L(TP.CCstN.Editable()) +
            L(TP.CCstN.Enabled()) +
            L(TP.CCstN.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowEdFCCstN(var TP: TestPage "LT PGR EdF")
    begin
        Row := L(TP.CCstN.First()) + ' ' + TP.CCstN."No.".Value();
    end;

    [TryFunction]
    local procedure TryEdFCardTrue(var TP: TestPage "LT PGR EdF")
    begin
        Row := L(TP.CardTrue.Quantity.Editable()) +
            L(TP.CardTrue.Quantity.Enabled()) +
            L(TP.CardTrue."No.".Editable()) +
            L(TP.CardTrue.NoteField.Editable()) +
            L(TP.CardTrue.QtyTrue.Editable()) +
            L(TP.CardTrue.QtyEnTrue.Enabled()) +
            L(TP.CardTrue.Mark.Enabled()) +
            L(TP.CardTrue.Editable()) +
            L(TP.CardTrue.Enabled()) +
            L(TP.CardTrue.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowEdFCardTrue(var TP: TestPage "LT PGR EdF")
    begin
        Row := L(TP.CardTrue.First()) + ' ' + TP.CardTrue."No.".Value();
    end;

    [TryFunction]
    local procedure TryEdFLinesEn(var TP: TestPage "LT PGR EdF")
    begin
        Row := L(TP.LinesEn.Quantity.Editable()) +
            L(TP.LinesEn.Quantity.Enabled()) +
            L(TP.LinesEn."No.".Editable()) +
            L(TP.LinesEn.NoteField.Editable()) +
            L(TP.LinesEn.QtyTrue.Editable()) +
            L(TP.LinesEn.QtyEnTrue.Enabled()) +
            L(TP.LinesEn.Mark.Enabled()) +
            L(TP.LinesEn.Editable()) +
            L(TP.LinesEn.Enabled()) +
            L(TP.LinesEn.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowEdFLinesEn(var TP: TestPage "LT PGR EdF")
    begin
        Row := L(TP.LinesEn.First()) + ' ' + TP.LinesEn."No.".Value();
    end;

    [TryFunction]
    local procedure TryEdFExtPart(var TP: TestPage "LT PGR EdF")
    begin
        Row := L(TP.ExtPart.Quantity.Editable()) +
            L(TP.ExtPart.Quantity.Enabled()) +
            L(TP.ExtPart."No.".Editable()) +
            L(TP.ExtPart.NoteField.Editable()) +
            L(TP.ExtPart.QtyTrue.Editable()) +
            L(TP.ExtPart.QtyEnTrue.Enabled()) +
            L(TP.ExtPart.Mark.Enabled()) +
            L(TP.ExtPart.Editable()) +
            L(TP.ExtPart.Enabled()) +
            L(TP.ExtPart.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowEdFExtPart(var TP: TestPage "LT PGR EdF")
    begin
        Row := L(TP.ExtPart.First()) + ' ' + TP.ExtPart."No.".Value();
    end;

    local procedure ReadEdF(var TP: TestPage "LT PGR EdF")
    begin
        if TryEdFLines(TP) then
            Observer.Observe('Lines', Row)
        else
            Observer.ObserveError('Lines-err');
        if TryEdFCardP(TP) then
            Observer.Observe('CardP', Row)
        else
            Observer.ObserveError('CardP-err');
        if TryEdFCst(TP) then
            Observer.Observe('Cst', Row)
        else
            Observer.ObserveError('Cst-err');
        if TryEdFCCst(TP) then
            Observer.Observe('CCst', Row)
        else
            Observer.ObserveError('CCst-err');
        if TryEdFCstN(TP) then
            Observer.Observe('CstN', Row)
        else
            Observer.ObserveError('CstN-err');
        if TryEdFCCstN(TP) then
            Observer.Observe('CCstN', Row)
        else
            Observer.ObserveError('CCstN-err');
        if TryEdFCardTrue(TP) then
            Observer.Observe('CardTrue', Row)
        else
            Observer.ObserveError('CardTrue-err');
        if TryEdFLinesEn(TP) then
            Observer.Observe('LinesEn', Row)
        else
            Observer.ObserveError('LinesEn-err');
        if TryEdFExtPart(TP) then
            Observer.Observe('ExtPart', Row)
        else
            Observer.ObserveError('ExtPart-err');
        if TryRowEdFLines(TP) then
            Observer.Observe('Lines.row', Row)
        else
            Observer.ObserveError('Lines.row-err');
        if TryRowEdFCardP(TP) then
            Observer.Observe('CardP.row', Row)
        else
            Observer.ObserveError('CardP.row-err');
        if TryRowEdFCst(TP) then
            Observer.Observe('Cst.row', Row)
        else
            Observer.ObserveError('Cst.row-err');
        if TryRowEdFCCst(TP) then
            Observer.Observe('CCst.row', Row)
        else
            Observer.ObserveError('CCst.row-err');
        if TryRowEdFCstN(TP) then
            Observer.Observe('CstN.row', Row)
        else
            Observer.ObserveError('CstN.row-err');
        if TryRowEdFCCstN(TP) then
            Observer.Observe('CCstN.row', Row)
        else
            Observer.ObserveError('CCstN.row-err');
        if TryRowEdFCardTrue(TP) then
            Observer.Observe('CardTrue.row', Row)
        else
            Observer.ObserveError('CardTrue.row-err');
        if TryRowEdFLinesEn(TP) then
            Observer.Observe('LinesEn.row', Row)
        else
            Observer.ObserveError('LinesEn.row-err');
        if TryRowEdFExtPart(TP) then
            Observer.Observe('ExtPart.row', Row)
        else
            Observer.ObserveError('ExtPart.row-err');
    end;

    [Test]
    procedure EdF_OpenEdit()
    // CLAIM: Editable() and Enabled() of part fields on a Card without a source table that says Editable = false, after OpenEdit: every part reads NYNNNYYNYY; Lines, CardP, Cst, CCst, CardTrue, LinesEn, ExtPart show a row "L1"; CstN, CCstN show no row.
    var
        TP: TestPage "LT PGR EdF";
    begin
        Initialize();
        if not TryOpenEdF(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        ReadEdF(TP);
        if not TryCloseEdF(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('Lines', 'NYNNNYYNYY');
        Observer.Expect('CardP', 'NYNNNYYNYY');
        Observer.Expect('Cst', 'NYNNNYYNYY');
        Observer.Expect('CCst', 'NYNNNYYNYY');
        Observer.Expect('CstN', 'NYNNNYYNYY');
        Observer.Expect('CCstN', 'NYNNNYYNYY');
        Observer.Expect('CardTrue', 'NYNNNYYNYY');
        Observer.Expect('LinesEn', 'NYNNNYYNYY');
        Observer.Expect('ExtPart', 'NYNNNYYNYY');
        Observer.Expect('Lines.row', 'Y L1');
        Observer.Expect('CardP.row', 'Y L1');
        Observer.Expect('Cst.row', 'Y L1');
        Observer.Expect('CCst.row', 'Y L1');
        Observer.Expect('CstN.row', 'N ');
        Observer.Expect('CCstN.row', 'N ');
        Observer.Expect('CardTrue.row', 'Y L1');
        Observer.Expect('LinesEn.row', 'Y L1');
        Observer.Expect('ExtPart.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure EdF_Empty_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of empty parts on a Card without a source table that says Editable = false, after OpenEdit: every part reads NYNNNYYNYY; every part shows no row.
    var
        TP: TestPage "LT PGR EdF";
    begin
        Initialize();
        RemoveLines();
        if not TryOpenEdF(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        ReadEdF(TP);
        if not TryCloseEdF(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('Lines', 'NYNNNYYNYY');
        Observer.Expect('CardP', 'NYNNNYYNYY');
        Observer.Expect('Cst', 'NYNNNYYNYY');
        Observer.Expect('CCst', 'NYNNNYYNYY');
        Observer.Expect('CstN', 'NYNNNYYNYY');
        Observer.Expect('CCstN', 'NYNNNYYNYY');
        Observer.Expect('CardTrue', 'NYNNNYYNYY');
        Observer.Expect('LinesEn', 'NYNNNYYNYY');
        Observer.Expect('ExtPart', 'NYNNNYYNYY');
        Observer.Expect('Lines.row', 'N ');
        Observer.Expect('CardP.row', 'N ');
        Observer.Expect('Cst.row', 'N ');
        Observer.Expect('CCst.row', 'N ');
        Observer.Expect('CstN.row', 'N ');
        Observer.Expect('CCstN.row', 'N ');
        Observer.Expect('CardTrue.row', 'N ');
        Observer.Expect('LinesEn.row', 'N ');
        Observer.Expect('ExtPart.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure EdF_OpenView()
    // CLAIM: Editable() and Enabled() of part fields on a Card without a source table that says Editable = false, after OpenView: every part reads NYNNNYYNYY; Lines, CardP, Cst, CCst, CardTrue, LinesEn, ExtPart show a row "L1"; CstN, CCstN show no row.
    var
        TP: TestPage "LT PGR EdF";
    begin
        Initialize();
        if not TryOpenEdF(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        ReadEdF(TP);
        if not TryCloseEdF(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('Lines', 'NYNNNYYNYY');
        Observer.Expect('CardP', 'NYNNNYYNYY');
        Observer.Expect('Cst', 'NYNNNYYNYY');
        Observer.Expect('CCst', 'NYNNNYYNYY');
        Observer.Expect('CstN', 'NYNNNYYNYY');
        Observer.Expect('CCstN', 'NYNNNYYNYY');
        Observer.Expect('CardTrue', 'NYNNNYYNYY');
        Observer.Expect('LinesEn', 'NYNNNYYNYY');
        Observer.Expect('ExtPart', 'NYNNNYYNYY');
        Observer.Expect('Lines.row', 'Y L1');
        Observer.Expect('CardP.row', 'Y L1');
        Observer.Expect('Cst.row', 'Y L1');
        Observer.Expect('CCst.row', 'Y L1');
        Observer.Expect('CstN.row', 'N ');
        Observer.Expect('CCstN.row', 'N ');
        Observer.Expect('CardTrue.row', 'Y L1');
        Observer.Expect('LinesEn.row', 'Y L1');
        Observer.Expect('ExtPart.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure EdF_Empty_OpenView()
    // CLAIM: Editable() and Enabled() of fields of empty parts on a Card without a source table that says Editable = false, after OpenView: every part reads NYNNNYYNYY; every part shows no row.
    var
        TP: TestPage "LT PGR EdF";
    begin
        Initialize();
        RemoveLines();
        if not TryOpenEdF(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        ReadEdF(TP);
        if not TryCloseEdF(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('Lines', 'NYNNNYYNYY');
        Observer.Expect('CardP', 'NYNNNYYNYY');
        Observer.Expect('Cst', 'NYNNNYYNYY');
        Observer.Expect('CCst', 'NYNNNYYNYY');
        Observer.Expect('CstN', 'NYNNNYYNYY');
        Observer.Expect('CCstN', 'NYNNNYYNYY');
        Observer.Expect('CardTrue', 'NYNNNYYNYY');
        Observer.Expect('LinesEn', 'NYNNNYYNYY');
        Observer.Expect('ExtPart', 'NYNNNYYNYY');
        Observer.Expect('Lines.row', 'N ');
        Observer.Expect('CardP.row', 'N ');
        Observer.Expect('Cst.row', 'N ');
        Observer.Expect('CCst.row', 'N ');
        Observer.Expect('CstN.row', 'N ');
        Observer.Expect('CCstN.row', 'N ');
        Observer.Expect('CardTrue.row', 'N ');
        Observer.Expect('LinesEn.row', 'N ');
        Observer.Expect('ExtPart.row', 'N ');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpenCtl(var TP: TestPage "LT PGR Ctl"; Route: Text)
    begin
        case Route of
            'OpenEdit':
                TP.OpenEdit();
            'OpenView':
                TP.OpenView();
        end;
    end;

    [TryFunction]
    local procedure TryCloseCtl(var TP: TestPage "LT PGR Ctl")
    begin
        TP.Close();
    end;

    [TryFunction]
    local procedure TryCtlLines(var TP: TestPage "LT PGR Ctl")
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
    local procedure TryRowCtlLines(var TP: TestPage "LT PGR Ctl")
    begin
        Row := L(TP.Lines.First()) + ' ' + TP.Lines."No.".Value();
    end;

    [TryFunction]
    local procedure TryCtlCardP(var TP: TestPage "LT PGR Ctl")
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
    local procedure TryRowCtlCardP(var TP: TestPage "LT PGR Ctl")
    begin
        Row := L(TP.CardP.First()) + ' ' + TP.CardP."No.".Value();
    end;

    [TryFunction]
    local procedure TryCtlCst(var TP: TestPage "LT PGR Ctl")
    begin
        Row := L(TP.Cst.Quantity.Editable()) +
            L(TP.Cst.Quantity.Enabled()) +
            L(TP.Cst."No.".Editable()) +
            L(TP.Cst.NoteField.Editable()) +
            L(TP.Cst.QtyTrue.Editable()) +
            L(TP.Cst.QtyEnTrue.Enabled()) +
            L(TP.Cst.Mark.Enabled()) +
            L(TP.Cst.Editable()) +
            L(TP.Cst.Enabled()) +
            L(TP.Cst.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCtlCst(var TP: TestPage "LT PGR Ctl")
    begin
        Row := L(TP.Cst.First()) + ' ' + TP.Cst."No.".Value();
    end;

    [TryFunction]
    local procedure TryCtlCCst(var TP: TestPage "LT PGR Ctl")
    begin
        Row := L(TP.CCst.Quantity.Editable()) +
            L(TP.CCst.Quantity.Enabled()) +
            L(TP.CCst."No.".Editable()) +
            L(TP.CCst.NoteField.Editable()) +
            L(TP.CCst.QtyTrue.Editable()) +
            L(TP.CCst.QtyEnTrue.Enabled()) +
            L(TP.CCst.Mark.Enabled()) +
            L(TP.CCst.Editable()) +
            L(TP.CCst.Enabled()) +
            L(TP.CCst.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCtlCCst(var TP: TestPage "LT PGR Ctl")
    begin
        Row := L(TP.CCst.First()) + ' ' + TP.CCst."No.".Value();
    end;

    [TryFunction]
    local procedure TryCtlCstN(var TP: TestPage "LT PGR Ctl")
    begin
        Row := L(TP.CstN.Quantity.Editable()) +
            L(TP.CstN.Quantity.Enabled()) +
            L(TP.CstN."No.".Editable()) +
            L(TP.CstN.NoteField.Editable()) +
            L(TP.CstN.QtyTrue.Editable()) +
            L(TP.CstN.QtyEnTrue.Enabled()) +
            L(TP.CstN.Mark.Enabled()) +
            L(TP.CstN.Editable()) +
            L(TP.CstN.Enabled()) +
            L(TP.CstN.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCtlCstN(var TP: TestPage "LT PGR Ctl")
    begin
        Row := L(TP.CstN.First()) + ' ' + TP.CstN."No.".Value();
    end;

    [TryFunction]
    local procedure TryCtlCCstN(var TP: TestPage "LT PGR Ctl")
    begin
        Row := L(TP.CCstN.Quantity.Editable()) +
            L(TP.CCstN.Quantity.Enabled()) +
            L(TP.CCstN."No.".Editable()) +
            L(TP.CCstN.NoteField.Editable()) +
            L(TP.CCstN.QtyTrue.Editable()) +
            L(TP.CCstN.QtyEnTrue.Enabled()) +
            L(TP.CCstN.Mark.Enabled()) +
            L(TP.CCstN.Editable()) +
            L(TP.CCstN.Enabled()) +
            L(TP.CCstN.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCtlCCstN(var TP: TestPage "LT PGR Ctl")
    begin
        Row := L(TP.CCstN.First()) + ' ' + TP.CCstN."No.".Value();
    end;

    [TryFunction]
    local procedure TryCtlCardTrue(var TP: TestPage "LT PGR Ctl")
    begin
        Row := L(TP.CardTrue.Quantity.Editable()) +
            L(TP.CardTrue.Quantity.Enabled()) +
            L(TP.CardTrue."No.".Editable()) +
            L(TP.CardTrue.NoteField.Editable()) +
            L(TP.CardTrue.QtyTrue.Editable()) +
            L(TP.CardTrue.QtyEnTrue.Enabled()) +
            L(TP.CardTrue.Mark.Enabled()) +
            L(TP.CardTrue.Editable()) +
            L(TP.CardTrue.Enabled()) +
            L(TP.CardTrue.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCtlCardTrue(var TP: TestPage "LT PGR Ctl")
    begin
        Row := L(TP.CardTrue.First()) + ' ' + TP.CardTrue."No.".Value();
    end;

    [TryFunction]
    local procedure TryCtlLinesEn(var TP: TestPage "LT PGR Ctl")
    begin
        Row := L(TP.LinesEn.Quantity.Editable()) +
            L(TP.LinesEn.Quantity.Enabled()) +
            L(TP.LinesEn."No.".Editable()) +
            L(TP.LinesEn.NoteField.Editable()) +
            L(TP.LinesEn.QtyTrue.Editable()) +
            L(TP.LinesEn.QtyEnTrue.Enabled()) +
            L(TP.LinesEn.Mark.Enabled()) +
            L(TP.LinesEn.Editable()) +
            L(TP.LinesEn.Enabled()) +
            L(TP.LinesEn.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCtlLinesEn(var TP: TestPage "LT PGR Ctl")
    begin
        Row := L(TP.LinesEn.First()) + ' ' + TP.LinesEn."No.".Value();
    end;

    [TryFunction]
    local procedure TryCtlExtPart(var TP: TestPage "LT PGR Ctl")
    begin
        Row := L(TP.ExtPart.Quantity.Editable()) +
            L(TP.ExtPart.Quantity.Enabled()) +
            L(TP.ExtPart."No.".Editable()) +
            L(TP.ExtPart.NoteField.Editable()) +
            L(TP.ExtPart.QtyTrue.Editable()) +
            L(TP.ExtPart.QtyEnTrue.Enabled()) +
            L(TP.ExtPart.Mark.Enabled()) +
            L(TP.ExtPart.Editable()) +
            L(TP.ExtPart.Enabled()) +
            L(TP.ExtPart.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCtlExtPart(var TP: TestPage "LT PGR Ctl")
    begin
        Row := L(TP.ExtPart.First()) + ' ' + TP.ExtPart."No.".Value();
    end;

    local procedure ReadCtl(var TP: TestPage "LT PGR Ctl")
    begin
        if TryCtlLines(TP) then
            Observer.Observe('Lines', Row)
        else
            Observer.ObserveError('Lines-err');
        if TryCtlCardP(TP) then
            Observer.Observe('CardP', Row)
        else
            Observer.ObserveError('CardP-err');
        if TryCtlCst(TP) then
            Observer.Observe('Cst', Row)
        else
            Observer.ObserveError('Cst-err');
        if TryCtlCCst(TP) then
            Observer.Observe('CCst', Row)
        else
            Observer.ObserveError('CCst-err');
        if TryCtlCstN(TP) then
            Observer.Observe('CstN', Row)
        else
            Observer.ObserveError('CstN-err');
        if TryCtlCCstN(TP) then
            Observer.Observe('CCstN', Row)
        else
            Observer.ObserveError('CCstN-err');
        if TryCtlCardTrue(TP) then
            Observer.Observe('CardTrue', Row)
        else
            Observer.ObserveError('CardTrue-err');
        if TryCtlLinesEn(TP) then
            Observer.Observe('LinesEn', Row)
        else
            Observer.ObserveError('LinesEn-err');
        if TryCtlExtPart(TP) then
            Observer.Observe('ExtPart', Row)
        else
            Observer.ObserveError('ExtPart-err');
        if TryRowCtlLines(TP) then
            Observer.Observe('Lines.row', Row)
        else
            Observer.ObserveError('Lines.row-err');
        if TryRowCtlCardP(TP) then
            Observer.Observe('CardP.row', Row)
        else
            Observer.ObserveError('CardP.row-err');
        if TryRowCtlCst(TP) then
            Observer.Observe('Cst.row', Row)
        else
            Observer.ObserveError('Cst.row-err');
        if TryRowCtlCCst(TP) then
            Observer.Observe('CCst.row', Row)
        else
            Observer.ObserveError('CCst.row-err');
        if TryRowCtlCstN(TP) then
            Observer.Observe('CstN.row', Row)
        else
            Observer.ObserveError('CstN.row-err');
        if TryRowCtlCCstN(TP) then
            Observer.Observe('CCstN.row', Row)
        else
            Observer.ObserveError('CCstN.row-err');
        if TryRowCtlCardTrue(TP) then
            Observer.Observe('CardTrue.row', Row)
        else
            Observer.ObserveError('CardTrue.row-err');
        if TryRowCtlLinesEn(TP) then
            Observer.Observe('LinesEn.row', Row)
        else
            Observer.ObserveError('LinesEn.row-err');
        if TryRowCtlExtPart(TP) then
            Observer.Observe('ExtPart.row', Row)
        else
            Observer.ObserveError('ExtPart.row-err');
    end;

    [Test]
    procedure Ctl_OpenEdit()
    // CLAIM: Editable() and Enabled() of part fields on a Card without a source table without the property (control), after OpenEdit: Lines, CardP, Cst, CCst, CstN, CardTrue, LinesEn, ExtPart read YYNYYYYYYY; CCstN reads NYNYNYYYYY; Lines, CardP, Cst, CCst, CardTrue, LinesEn, ExtPart show a row "L1"; CstN, CCstN show no row.
    var
        TP: TestPage "LT PGR Ctl";
    begin
        Initialize();
        if not TryOpenCtl(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        ReadCtl(TP);
        if not TryCloseCtl(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('Lines', 'YYNYYYYYYY');
        Observer.Expect('CardP', 'YYNYYYYYYY');
        Observer.Expect('Cst', 'YYNYYYYYYY');
        Observer.Expect('CCst', 'YYNYYYYYYY');
        Observer.Expect('CstN', 'YYNYYYYYYY');
        Observer.Expect('CCstN', 'NYNYNYYYYY');
        Observer.Expect('CardTrue', 'YYNYYYYYYY');
        Observer.Expect('LinesEn', 'YYNYYYYYYY');
        Observer.Expect('ExtPart', 'YYNYYYYYYY');
        Observer.Expect('Lines.row', 'Y L1');
        Observer.Expect('CardP.row', 'Y L1');
        Observer.Expect('Cst.row', 'Y L1');
        Observer.Expect('CCst.row', 'Y L1');
        Observer.Expect('CstN.row', 'N ');
        Observer.Expect('CCstN.row', 'N ');
        Observer.Expect('CardTrue.row', 'Y L1');
        Observer.Expect('LinesEn.row', 'Y L1');
        Observer.Expect('ExtPart.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Ctl_Empty_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of empty parts on a Card without a source table without the property (control), after OpenEdit: Lines, Cst, CstN, LinesEn, ExtPart read YYNYYYYYYY; CardP, CCst, CCstN, CardTrue read NYNYNYYYYY; every part shows no row.
    var
        TP: TestPage "LT PGR Ctl";
    begin
        Initialize();
        RemoveLines();
        if not TryOpenCtl(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        ReadCtl(TP);
        if not TryCloseCtl(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('Lines', 'YYNYYYYYYY');
        Observer.Expect('CardP', 'NYNYNYYYYY');
        Observer.Expect('Cst', 'YYNYYYYYYY');
        Observer.Expect('CCst', 'NYNYNYYYYY');
        Observer.Expect('CstN', 'YYNYYYYYYY');
        Observer.Expect('CCstN', 'NYNYNYYYYY');
        Observer.Expect('CardTrue', 'NYNYNYYYYY');
        Observer.Expect('LinesEn', 'YYNYYYYYYY');
        Observer.Expect('ExtPart', 'YYNYYYYYYY');
        Observer.Expect('Lines.row', 'N ');
        Observer.Expect('CardP.row', 'N ');
        Observer.Expect('Cst.row', 'N ');
        Observer.Expect('CCst.row', 'N ');
        Observer.Expect('CstN.row', 'N ');
        Observer.Expect('CCstN.row', 'N ');
        Observer.Expect('CardTrue.row', 'N ');
        Observer.Expect('LinesEn.row', 'N ');
        Observer.Expect('ExtPart.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Ctl_OpenView()
    // CLAIM: Editable() and Enabled() of part fields on a Card without a source table without the property (control), after OpenView: Lines, CardP, Cst, CCst, CstN, CardTrue, LinesEn, ExtPart read YYNYYYYNYY; CCstN reads NYNYNYYNYY; Lines, CardP, Cst, CCst, CardTrue, LinesEn, ExtPart show a row "L1"; CstN, CCstN show no row.
    var
        TP: TestPage "LT PGR Ctl";
    begin
        Initialize();
        if not TryOpenCtl(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        ReadCtl(TP);
        if not TryCloseCtl(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('Lines', 'YYNYYYYNYY');
        Observer.Expect('CardP', 'YYNYYYYNYY');
        Observer.Expect('Cst', 'YYNYYYYNYY');
        Observer.Expect('CCst', 'YYNYYYYNYY');
        Observer.Expect('CstN', 'YYNYYYYNYY');
        Observer.Expect('CCstN', 'NYNYNYYNYY');
        Observer.Expect('CardTrue', 'YYNYYYYNYY');
        Observer.Expect('LinesEn', 'YYNYYYYNYY');
        Observer.Expect('ExtPart', 'YYNYYYYNYY');
        Observer.Expect('Lines.row', 'Y L1');
        Observer.Expect('CardP.row', 'Y L1');
        Observer.Expect('Cst.row', 'Y L1');
        Observer.Expect('CCst.row', 'Y L1');
        Observer.Expect('CstN.row', 'N ');
        Observer.Expect('CCstN.row', 'N ');
        Observer.Expect('CardTrue.row', 'Y L1');
        Observer.Expect('LinesEn.row', 'Y L1');
        Observer.Expect('ExtPart.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Ctl_Empty_OpenView()
    // CLAIM: Editable() and Enabled() of fields of empty parts on a Card without a source table without the property (control), after OpenView: Lines, Cst, CstN, LinesEn, ExtPart read YYNYYYYNYY; CardP, CCst, CCstN, CardTrue read NYNYNYYNYY; every part shows no row.
    var
        TP: TestPage "LT PGR Ctl";
    begin
        Initialize();
        RemoveLines();
        if not TryOpenCtl(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        ReadCtl(TP);
        if not TryCloseCtl(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('Lines', 'YYNYYYYNYY');
        Observer.Expect('CardP', 'NYNYNYYNYY');
        Observer.Expect('Cst', 'YYNYYYYNYY');
        Observer.Expect('CCst', 'NYNYNYYNYY');
        Observer.Expect('CstN', 'YYNYYYYNYY');
        Observer.Expect('CCstN', 'NYNYNYYNYY');
        Observer.Expect('CardTrue', 'NYNYNYYNYY');
        Observer.Expect('LinesEn', 'YYNYYYYNYY');
        Observer.Expect('ExtPart', 'YYNYYYYNYY');
        Observer.Expect('Lines.row', 'N ');
        Observer.Expect('CardP.row', 'N ');
        Observer.Expect('Cst.row', 'N ');
        Observer.Expect('CCst.row', 'N ');
        Observer.Expect('CstN.row', 'N ');
        Observer.Expect('CCstN.row', 'N ');
        Observer.Expect('CardTrue.row', 'N ');
        Observer.Expect('LinesEn.row', 'N ');
        Observer.Expect('ExtPart.row', 'N ');
        Observer.Verify();
    end;
}
