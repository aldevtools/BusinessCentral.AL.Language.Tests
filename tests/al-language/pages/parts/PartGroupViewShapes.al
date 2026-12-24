// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-subpageview-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); tables 80474 and 80475 and part pages 80474 and 80475 of
//   PartUnderGroupNeighbours.al; own pages 81143 and 81144, test codeunit 81145
// local object: the host's page type, its groups' properties and nesting, and the part controls' links and views are
//   what the tests measure.
// Probe (al-runner pull request 11260, review round 3): group and view combinations PartFilterViewNoRow.al and
//   PartUnderGroupRowState.al leave open. Field-linked ListParts (W, K, S) and CardParts (C..) on a Card and a Document.
//     filter(..) views ("1" keeps the line, "0" does not) under: an Editable expression that is false (OffX), Editable =
//       true inside Editable = false (OffN), an Enabled expression that is false (EnX), Enabled = true inside Enabled =
//       false (EnN).
//     On the Document also where(.. = const(..)) views (K1, K0) and sorting("No.") (S1) under Editable = false (OffV)
//       and Enabled = false (EnV).
//   Letters per part, as in PartFilterViewNoRow.al:
//     <Quantity Editable()><Quantity Enabled()><"No." Editable()><NoteField Editable()><QtyTrue Editable()>
//     <QtyEnTrue Enabled()><Mark Enabled()><TestPart Editable()><TestPart Enabled()><NoteField Enabled()>
//   "<part>.row" is <First() result> and the "No." value, read after all letters.
// Result (BC 27.5 and 28.5 the same, observe run of this branch's commit 7d1ade6; no read raised):
//     A false group reads the same whether its property is a literal, an expression or an outer group around a true
//     inner one, over a filter(..), const(..) or sorting(..) view, on a Card and a Document, with a row and without:
//     Off*: Quantity, NoteField and QtyTrue Editable() read No. En*: Quantity, QtyEnTrue, TestPart and NoteField
//     Enabled() read No. The rest follows the row state and route, as in PartFilterViewNoRow.al.
// Not measured: a group expression that is true; three or more levels; ListPlus and hosts without a source table;
//   OpenNew, Page.Run, New() and a host on no record.
// BC versions: 27, 28, 29

page 81143 "LT PGQ Card"
{
    ApplicationArea = All;
    Caption = 'LT PGQ Card';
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
            group(OffX)
            {
                Caption = 'OffX';
                Editable = EdFlag;
                part(OffXW1; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = filter(1 .. 10));
                }
                part(OffXW0; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = filter(> 50));
                }
                part(OffXCW1; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = filter(1 .. 10));
                }
                part(OffXCW0; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = filter(> 50));
                }
            }
            group(OffN)
            {
                Caption = 'OffN';
                Editable = false;
                group(OffNIn)
                {
                    Caption = 'OffNIn';
                    Editable = true;
                    part(OffNW1; "LT PGX Lines")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = field("No.");
                        SubPageView = where(Quantity = filter(1 .. 10));
                    }
                    part(OffNW0; "LT PGX Lines")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = field("No.");
                        SubPageView = where(Quantity = filter(> 50));
                    }
                    part(OffNCW1; "LT PGX Line Card")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = field("No.");
                        SubPageView = where(Quantity = filter(1 .. 10));
                    }
                    part(OffNCW0; "LT PGX Line Card")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = field("No.");
                        SubPageView = where(Quantity = filter(> 50));
                    }
                }
            }
            group(EnX)
            {
                Caption = 'EnX';
                Enabled = EnFlag;
                part(EnXW1; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = filter(1 .. 10));
                }
                part(EnXW0; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = filter(> 50));
                }
                part(EnXCW1; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = filter(1 .. 10));
                }
                part(EnXCW0; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = filter(> 50));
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
                    part(EnNW1; "LT PGX Lines")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = field("No.");
                        SubPageView = where(Quantity = filter(1 .. 10));
                    }
                    part(EnNW0; "LT PGX Lines")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = field("No.");
                        SubPageView = where(Quantity = filter(> 50));
                    }
                    part(EnNCW1; "LT PGX Line Card")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = field("No.");
                        SubPageView = where(Quantity = filter(1 .. 10));
                    }
                    part(EnNCW0; "LT PGX Line Card")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = field("No.");
                        SubPageView = where(Quantity = filter(> 50));
                    }
                }
            }
        }
    }

    var
        EdFlag: Boolean;
        EnFlag: Boolean;
}

page 81144 "LT PGQ Doc"
{
    ApplicationArea = All;
    Caption = 'LT PGQ Doc';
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
            group(OffX)
            {
                Caption = 'OffX';
                Editable = EdFlag;
                part(OffXW1; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = filter(1 .. 10));
                }
                part(OffXW0; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = filter(> 50));
                }
                part(OffXCW1; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = filter(1 .. 10));
                }
                part(OffXCW0; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = filter(> 50));
                }
            }
            group(OffN)
            {
                Caption = 'OffN';
                Editable = false;
                group(OffNIn)
                {
                    Caption = 'OffNIn';
                    Editable = true;
                    part(OffNW1; "LT PGX Lines")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = field("No.");
                        SubPageView = where(Quantity = filter(1 .. 10));
                    }
                    part(OffNW0; "LT PGX Lines")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = field("No.");
                        SubPageView = where(Quantity = filter(> 50));
                    }
                    part(OffNCW1; "LT PGX Line Card")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = field("No.");
                        SubPageView = where(Quantity = filter(1 .. 10));
                    }
                    part(OffNCW0; "LT PGX Line Card")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = field("No.");
                        SubPageView = where(Quantity = filter(> 50));
                    }
                }
            }
            group(EnX)
            {
                Caption = 'EnX';
                Enabled = EnFlag;
                part(EnXW1; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = filter(1 .. 10));
                }
                part(EnXW0; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = filter(> 50));
                }
                part(EnXCW1; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = filter(1 .. 10));
                }
                part(EnXCW0; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = filter(> 50));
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
                    part(EnNW1; "LT PGX Lines")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = field("No.");
                        SubPageView = where(Quantity = filter(1 .. 10));
                    }
                    part(EnNW0; "LT PGX Lines")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = field("No.");
                        SubPageView = where(Quantity = filter(> 50));
                    }
                    part(EnNCW1; "LT PGX Line Card")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = field("No.");
                        SubPageView = where(Quantity = filter(1 .. 10));
                    }
                    part(EnNCW0; "LT PGX Line Card")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = field("No.");
                        SubPageView = where(Quantity = filter(> 50));
                    }
                }
            }
            group(OffV)
            {
                Caption = 'OffV';
                Editable = false;
                part(OffVK1; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = const(8));
                }
                part(OffVCK1; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = const(8));
                }
                part(OffVK0; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = const(99));
                }
                part(OffVCK0; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = const(99));
                }
                part(OffVS1; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = sorting("No.");
                }
                part(OffVCS1; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = sorting("No.");
                }
            }
            group(EnV)
            {
                Caption = 'EnV';
                Enabled = false;
                part(EnVK1; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = const(8));
                }
                part(EnVCK1; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = const(8));
                }
                part(EnVK0; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = const(99));
                }
                part(EnVCK0; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = const(99));
                }
                part(EnVS1; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = sorting("No.");
                }
                part(EnVCS1; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = sorting("No.");
                }
            }
        }
    }

    var
        EdFlag: Boolean;
        EnFlag: Boolean;
}

codeunit 81145 "LT PGQ Group View Tests"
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

    local procedure L(Value: Boolean): Text
    begin
        if Value then
            exit('Y');
        exit('N');
    end;

    [TryFunction]
    local procedure TryOpenCard(var TP: TestPage "LT PGQ Card"; Route: Text)
    begin
        case Route of
            'OpenEdit':
                TP.OpenEdit();
            'OpenView':
                TP.OpenView();
        end;
    end;

    [TryFunction]
    local procedure TryGoToCard(var TP: TestPage "LT PGQ Card")
    begin
        TP.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryCloseCard(var TP: TestPage "LT PGQ Card")
    begin
        TP.Close();
    end;

    [TryFunction]
    local procedure TryReadCardOffXW1(var TP: TestPage "LT PGQ Card")
    begin
        Row := L(TP.OffXW1.Quantity.Editable()) +
            L(TP.OffXW1.Quantity.Enabled()) +
            L(TP.OffXW1."No.".Editable()) +
            L(TP.OffXW1.NoteField.Editable()) +
            L(TP.OffXW1.QtyTrue.Editable()) +
            L(TP.OffXW1.QtyEnTrue.Enabled()) +
            L(TP.OffXW1.Mark.Enabled()) +
            L(TP.OffXW1.Editable()) +
            L(TP.OffXW1.Enabled()) +
            L(TP.OffXW1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCardOffXW1(var TP: TestPage "LT PGQ Card")
    begin
        Row := L(TP.OffXW1.First()) + ' ' + TP.OffXW1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCardOffXW0(var TP: TestPage "LT PGQ Card")
    begin
        Row := L(TP.OffXW0.Quantity.Editable()) +
            L(TP.OffXW0.Quantity.Enabled()) +
            L(TP.OffXW0."No.".Editable()) +
            L(TP.OffXW0.NoteField.Editable()) +
            L(TP.OffXW0.QtyTrue.Editable()) +
            L(TP.OffXW0.QtyEnTrue.Enabled()) +
            L(TP.OffXW0.Mark.Enabled()) +
            L(TP.OffXW0.Editable()) +
            L(TP.OffXW0.Enabled()) +
            L(TP.OffXW0.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCardOffXW0(var TP: TestPage "LT PGQ Card")
    begin
        Row := L(TP.OffXW0.First()) + ' ' + TP.OffXW0."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCardOffXCW1(var TP: TestPage "LT PGQ Card")
    begin
        Row := L(TP.OffXCW1.Quantity.Editable()) +
            L(TP.OffXCW1.Quantity.Enabled()) +
            L(TP.OffXCW1."No.".Editable()) +
            L(TP.OffXCW1.NoteField.Editable()) +
            L(TP.OffXCW1.QtyTrue.Editable()) +
            L(TP.OffXCW1.QtyEnTrue.Enabled()) +
            L(TP.OffXCW1.Mark.Enabled()) +
            L(TP.OffXCW1.Editable()) +
            L(TP.OffXCW1.Enabled()) +
            L(TP.OffXCW1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCardOffXCW1(var TP: TestPage "LT PGQ Card")
    begin
        Row := L(TP.OffXCW1.First()) + ' ' + TP.OffXCW1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCardOffXCW0(var TP: TestPage "LT PGQ Card")
    begin
        Row := L(TP.OffXCW0.Quantity.Editable()) +
            L(TP.OffXCW0.Quantity.Enabled()) +
            L(TP.OffXCW0."No.".Editable()) +
            L(TP.OffXCW0.NoteField.Editable()) +
            L(TP.OffXCW0.QtyTrue.Editable()) +
            L(TP.OffXCW0.QtyEnTrue.Enabled()) +
            L(TP.OffXCW0.Mark.Enabled()) +
            L(TP.OffXCW0.Editable()) +
            L(TP.OffXCW0.Enabled()) +
            L(TP.OffXCW0.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCardOffXCW0(var TP: TestPage "LT PGQ Card")
    begin
        Row := L(TP.OffXCW0.First()) + ' ' + TP.OffXCW0."No.".Value();
    end;

    local procedure ReadCardOffX(var TP: TestPage "LT PGQ Card")
    begin
        if TryReadCardOffXW1(TP) then
            Observer.Observe('OffXW1', Row)
        else
            Observer.ObserveError('OffXW1-err');
        if TryReadCardOffXW0(TP) then
            Observer.Observe('OffXW0', Row)
        else
            Observer.ObserveError('OffXW0-err');
        if TryReadCardOffXCW1(TP) then
            Observer.Observe('OffXCW1', Row)
        else
            Observer.ObserveError('OffXCW1-err');
        if TryReadCardOffXCW0(TP) then
            Observer.Observe('OffXCW0', Row)
        else
            Observer.ObserveError('OffXCW0-err');
        if TryRowCardOffXW1(TP) then
            Observer.Observe('OffXW1.row', Row)
        else
            Observer.ObserveError('OffXW1.row-err');
        if TryRowCardOffXW0(TP) then
            Observer.Observe('OffXW0.row', Row)
        else
            Observer.ObserveError('OffXW0.row-err');
        if TryRowCardOffXCW1(TP) then
            Observer.Observe('OffXCW1.row', Row)
        else
            Observer.ObserveError('OffXCW1.row-err');
        if TryRowCardOffXCW0(TP) then
            Observer.Observe('OffXCW0.row', Row)
        else
            Observer.ObserveError('OffXCW0.row-err');
    end;

    [TryFunction]
    local procedure TryReadCardOffNW1(var TP: TestPage "LT PGQ Card")
    begin
        Row := L(TP.OffNW1.Quantity.Editable()) +
            L(TP.OffNW1.Quantity.Enabled()) +
            L(TP.OffNW1."No.".Editable()) +
            L(TP.OffNW1.NoteField.Editable()) +
            L(TP.OffNW1.QtyTrue.Editable()) +
            L(TP.OffNW1.QtyEnTrue.Enabled()) +
            L(TP.OffNW1.Mark.Enabled()) +
            L(TP.OffNW1.Editable()) +
            L(TP.OffNW1.Enabled()) +
            L(TP.OffNW1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCardOffNW1(var TP: TestPage "LT PGQ Card")
    begin
        Row := L(TP.OffNW1.First()) + ' ' + TP.OffNW1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCardOffNW0(var TP: TestPage "LT PGQ Card")
    begin
        Row := L(TP.OffNW0.Quantity.Editable()) +
            L(TP.OffNW0.Quantity.Enabled()) +
            L(TP.OffNW0."No.".Editable()) +
            L(TP.OffNW0.NoteField.Editable()) +
            L(TP.OffNW0.QtyTrue.Editable()) +
            L(TP.OffNW0.QtyEnTrue.Enabled()) +
            L(TP.OffNW0.Mark.Enabled()) +
            L(TP.OffNW0.Editable()) +
            L(TP.OffNW0.Enabled()) +
            L(TP.OffNW0.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCardOffNW0(var TP: TestPage "LT PGQ Card")
    begin
        Row := L(TP.OffNW0.First()) + ' ' + TP.OffNW0."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCardOffNCW1(var TP: TestPage "LT PGQ Card")
    begin
        Row := L(TP.OffNCW1.Quantity.Editable()) +
            L(TP.OffNCW1.Quantity.Enabled()) +
            L(TP.OffNCW1."No.".Editable()) +
            L(TP.OffNCW1.NoteField.Editable()) +
            L(TP.OffNCW1.QtyTrue.Editable()) +
            L(TP.OffNCW1.QtyEnTrue.Enabled()) +
            L(TP.OffNCW1.Mark.Enabled()) +
            L(TP.OffNCW1.Editable()) +
            L(TP.OffNCW1.Enabled()) +
            L(TP.OffNCW1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCardOffNCW1(var TP: TestPage "LT PGQ Card")
    begin
        Row := L(TP.OffNCW1.First()) + ' ' + TP.OffNCW1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCardOffNCW0(var TP: TestPage "LT PGQ Card")
    begin
        Row := L(TP.OffNCW0.Quantity.Editable()) +
            L(TP.OffNCW0.Quantity.Enabled()) +
            L(TP.OffNCW0."No.".Editable()) +
            L(TP.OffNCW0.NoteField.Editable()) +
            L(TP.OffNCW0.QtyTrue.Editable()) +
            L(TP.OffNCW0.QtyEnTrue.Enabled()) +
            L(TP.OffNCW0.Mark.Enabled()) +
            L(TP.OffNCW0.Editable()) +
            L(TP.OffNCW0.Enabled()) +
            L(TP.OffNCW0.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCardOffNCW0(var TP: TestPage "LT PGQ Card")
    begin
        Row := L(TP.OffNCW0.First()) + ' ' + TP.OffNCW0."No.".Value();
    end;

    local procedure ReadCardOffN(var TP: TestPage "LT PGQ Card")
    begin
        if TryReadCardOffNW1(TP) then
            Observer.Observe('OffNW1', Row)
        else
            Observer.ObserveError('OffNW1-err');
        if TryReadCardOffNW0(TP) then
            Observer.Observe('OffNW0', Row)
        else
            Observer.ObserveError('OffNW0-err');
        if TryReadCardOffNCW1(TP) then
            Observer.Observe('OffNCW1', Row)
        else
            Observer.ObserveError('OffNCW1-err');
        if TryReadCardOffNCW0(TP) then
            Observer.Observe('OffNCW0', Row)
        else
            Observer.ObserveError('OffNCW0-err');
        if TryRowCardOffNW1(TP) then
            Observer.Observe('OffNW1.row', Row)
        else
            Observer.ObserveError('OffNW1.row-err');
        if TryRowCardOffNW0(TP) then
            Observer.Observe('OffNW0.row', Row)
        else
            Observer.ObserveError('OffNW0.row-err');
        if TryRowCardOffNCW1(TP) then
            Observer.Observe('OffNCW1.row', Row)
        else
            Observer.ObserveError('OffNCW1.row-err');
        if TryRowCardOffNCW0(TP) then
            Observer.Observe('OffNCW0.row', Row)
        else
            Observer.ObserveError('OffNCW0.row-err');
    end;

    [TryFunction]
    local procedure TryReadCardEnXW1(var TP: TestPage "LT PGQ Card")
    begin
        Row := L(TP.EnXW1.Quantity.Editable()) +
            L(TP.EnXW1.Quantity.Enabled()) +
            L(TP.EnXW1."No.".Editable()) +
            L(TP.EnXW1.NoteField.Editable()) +
            L(TP.EnXW1.QtyTrue.Editable()) +
            L(TP.EnXW1.QtyEnTrue.Enabled()) +
            L(TP.EnXW1.Mark.Enabled()) +
            L(TP.EnXW1.Editable()) +
            L(TP.EnXW1.Enabled()) +
            L(TP.EnXW1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCardEnXW1(var TP: TestPage "LT PGQ Card")
    begin
        Row := L(TP.EnXW1.First()) + ' ' + TP.EnXW1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCardEnXW0(var TP: TestPage "LT PGQ Card")
    begin
        Row := L(TP.EnXW0.Quantity.Editable()) +
            L(TP.EnXW0.Quantity.Enabled()) +
            L(TP.EnXW0."No.".Editable()) +
            L(TP.EnXW0.NoteField.Editable()) +
            L(TP.EnXW0.QtyTrue.Editable()) +
            L(TP.EnXW0.QtyEnTrue.Enabled()) +
            L(TP.EnXW0.Mark.Enabled()) +
            L(TP.EnXW0.Editable()) +
            L(TP.EnXW0.Enabled()) +
            L(TP.EnXW0.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCardEnXW0(var TP: TestPage "LT PGQ Card")
    begin
        Row := L(TP.EnXW0.First()) + ' ' + TP.EnXW0."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCardEnXCW1(var TP: TestPage "LT PGQ Card")
    begin
        Row := L(TP.EnXCW1.Quantity.Editable()) +
            L(TP.EnXCW1.Quantity.Enabled()) +
            L(TP.EnXCW1."No.".Editable()) +
            L(TP.EnXCW1.NoteField.Editable()) +
            L(TP.EnXCW1.QtyTrue.Editable()) +
            L(TP.EnXCW1.QtyEnTrue.Enabled()) +
            L(TP.EnXCW1.Mark.Enabled()) +
            L(TP.EnXCW1.Editable()) +
            L(TP.EnXCW1.Enabled()) +
            L(TP.EnXCW1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCardEnXCW1(var TP: TestPage "LT PGQ Card")
    begin
        Row := L(TP.EnXCW1.First()) + ' ' + TP.EnXCW1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCardEnXCW0(var TP: TestPage "LT PGQ Card")
    begin
        Row := L(TP.EnXCW0.Quantity.Editable()) +
            L(TP.EnXCW0.Quantity.Enabled()) +
            L(TP.EnXCW0."No.".Editable()) +
            L(TP.EnXCW0.NoteField.Editable()) +
            L(TP.EnXCW0.QtyTrue.Editable()) +
            L(TP.EnXCW0.QtyEnTrue.Enabled()) +
            L(TP.EnXCW0.Mark.Enabled()) +
            L(TP.EnXCW0.Editable()) +
            L(TP.EnXCW0.Enabled()) +
            L(TP.EnXCW0.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCardEnXCW0(var TP: TestPage "LT PGQ Card")
    begin
        Row := L(TP.EnXCW0.First()) + ' ' + TP.EnXCW0."No.".Value();
    end;

    local procedure ReadCardEnX(var TP: TestPage "LT PGQ Card")
    begin
        if TryReadCardEnXW1(TP) then
            Observer.Observe('EnXW1', Row)
        else
            Observer.ObserveError('EnXW1-err');
        if TryReadCardEnXW0(TP) then
            Observer.Observe('EnXW0', Row)
        else
            Observer.ObserveError('EnXW0-err');
        if TryReadCardEnXCW1(TP) then
            Observer.Observe('EnXCW1', Row)
        else
            Observer.ObserveError('EnXCW1-err');
        if TryReadCardEnXCW0(TP) then
            Observer.Observe('EnXCW0', Row)
        else
            Observer.ObserveError('EnXCW0-err');
        if TryRowCardEnXW1(TP) then
            Observer.Observe('EnXW1.row', Row)
        else
            Observer.ObserveError('EnXW1.row-err');
        if TryRowCardEnXW0(TP) then
            Observer.Observe('EnXW0.row', Row)
        else
            Observer.ObserveError('EnXW0.row-err');
        if TryRowCardEnXCW1(TP) then
            Observer.Observe('EnXCW1.row', Row)
        else
            Observer.ObserveError('EnXCW1.row-err');
        if TryRowCardEnXCW0(TP) then
            Observer.Observe('EnXCW0.row', Row)
        else
            Observer.ObserveError('EnXCW0.row-err');
    end;

    [TryFunction]
    local procedure TryReadCardEnNW1(var TP: TestPage "LT PGQ Card")
    begin
        Row := L(TP.EnNW1.Quantity.Editable()) +
            L(TP.EnNW1.Quantity.Enabled()) +
            L(TP.EnNW1."No.".Editable()) +
            L(TP.EnNW1.NoteField.Editable()) +
            L(TP.EnNW1.QtyTrue.Editable()) +
            L(TP.EnNW1.QtyEnTrue.Enabled()) +
            L(TP.EnNW1.Mark.Enabled()) +
            L(TP.EnNW1.Editable()) +
            L(TP.EnNW1.Enabled()) +
            L(TP.EnNW1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCardEnNW1(var TP: TestPage "LT PGQ Card")
    begin
        Row := L(TP.EnNW1.First()) + ' ' + TP.EnNW1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCardEnNW0(var TP: TestPage "LT PGQ Card")
    begin
        Row := L(TP.EnNW0.Quantity.Editable()) +
            L(TP.EnNW0.Quantity.Enabled()) +
            L(TP.EnNW0."No.".Editable()) +
            L(TP.EnNW0.NoteField.Editable()) +
            L(TP.EnNW0.QtyTrue.Editable()) +
            L(TP.EnNW0.QtyEnTrue.Enabled()) +
            L(TP.EnNW0.Mark.Enabled()) +
            L(TP.EnNW0.Editable()) +
            L(TP.EnNW0.Enabled()) +
            L(TP.EnNW0.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCardEnNW0(var TP: TestPage "LT PGQ Card")
    begin
        Row := L(TP.EnNW0.First()) + ' ' + TP.EnNW0."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCardEnNCW1(var TP: TestPage "LT PGQ Card")
    begin
        Row := L(TP.EnNCW1.Quantity.Editable()) +
            L(TP.EnNCW1.Quantity.Enabled()) +
            L(TP.EnNCW1."No.".Editable()) +
            L(TP.EnNCW1.NoteField.Editable()) +
            L(TP.EnNCW1.QtyTrue.Editable()) +
            L(TP.EnNCW1.QtyEnTrue.Enabled()) +
            L(TP.EnNCW1.Mark.Enabled()) +
            L(TP.EnNCW1.Editable()) +
            L(TP.EnNCW1.Enabled()) +
            L(TP.EnNCW1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCardEnNCW1(var TP: TestPage "LT PGQ Card")
    begin
        Row := L(TP.EnNCW1.First()) + ' ' + TP.EnNCW1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCardEnNCW0(var TP: TestPage "LT PGQ Card")
    begin
        Row := L(TP.EnNCW0.Quantity.Editable()) +
            L(TP.EnNCW0.Quantity.Enabled()) +
            L(TP.EnNCW0."No.".Editable()) +
            L(TP.EnNCW0.NoteField.Editable()) +
            L(TP.EnNCW0.QtyTrue.Editable()) +
            L(TP.EnNCW0.QtyEnTrue.Enabled()) +
            L(TP.EnNCW0.Mark.Enabled()) +
            L(TP.EnNCW0.Editable()) +
            L(TP.EnNCW0.Enabled()) +
            L(TP.EnNCW0.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCardEnNCW0(var TP: TestPage "LT PGQ Card")
    begin
        Row := L(TP.EnNCW0.First()) + ' ' + TP.EnNCW0."No.".Value();
    end;

    local procedure ReadCardEnN(var TP: TestPage "LT PGQ Card")
    begin
        if TryReadCardEnNW1(TP) then
            Observer.Observe('EnNW1', Row)
        else
            Observer.ObserveError('EnNW1-err');
        if TryReadCardEnNW0(TP) then
            Observer.Observe('EnNW0', Row)
        else
            Observer.ObserveError('EnNW0-err');
        if TryReadCardEnNCW1(TP) then
            Observer.Observe('EnNCW1', Row)
        else
            Observer.ObserveError('EnNCW1-err');
        if TryReadCardEnNCW0(TP) then
            Observer.Observe('EnNCW0', Row)
        else
            Observer.ObserveError('EnNCW0-err');
        if TryRowCardEnNW1(TP) then
            Observer.Observe('EnNW1.row', Row)
        else
            Observer.ObserveError('EnNW1.row-err');
        if TryRowCardEnNW0(TP) then
            Observer.Observe('EnNW0.row', Row)
        else
            Observer.ObserveError('EnNW0.row-err');
        if TryRowCardEnNCW1(TP) then
            Observer.Observe('EnNCW1.row', Row)
        else
            Observer.ObserveError('EnNCW1.row-err');
        if TryRowCardEnNCW0(TP) then
            Observer.Observe('EnNCW0.row', Row)
        else
            Observer.ObserveError('EnNCW0.row-err');
    end;

    [TryFunction]
    local procedure TryOpenDoc(var TP: TestPage "LT PGQ Doc"; Route: Text)
    begin
        case Route of
            'OpenEdit':
                TP.OpenEdit();
            'OpenView':
                TP.OpenView();
        end;
    end;

    [TryFunction]
    local procedure TryGoToDoc(var TP: TestPage "LT PGQ Doc")
    begin
        TP.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryCloseDoc(var TP: TestPage "LT PGQ Doc")
    begin
        TP.Close();
    end;

    [TryFunction]
    local procedure TryReadDocOffXW1(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.OffXW1.Quantity.Editable()) +
            L(TP.OffXW1.Quantity.Enabled()) +
            L(TP.OffXW1."No.".Editable()) +
            L(TP.OffXW1.NoteField.Editable()) +
            L(TP.OffXW1.QtyTrue.Editable()) +
            L(TP.OffXW1.QtyEnTrue.Enabled()) +
            L(TP.OffXW1.Mark.Enabled()) +
            L(TP.OffXW1.Editable()) +
            L(TP.OffXW1.Enabled()) +
            L(TP.OffXW1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDocOffXW1(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.OffXW1.First()) + ' ' + TP.OffXW1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadDocOffXW0(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.OffXW0.Quantity.Editable()) +
            L(TP.OffXW0.Quantity.Enabled()) +
            L(TP.OffXW0."No.".Editable()) +
            L(TP.OffXW0.NoteField.Editable()) +
            L(TP.OffXW0.QtyTrue.Editable()) +
            L(TP.OffXW0.QtyEnTrue.Enabled()) +
            L(TP.OffXW0.Mark.Enabled()) +
            L(TP.OffXW0.Editable()) +
            L(TP.OffXW0.Enabled()) +
            L(TP.OffXW0.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDocOffXW0(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.OffXW0.First()) + ' ' + TP.OffXW0."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadDocOffXCW1(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.OffXCW1.Quantity.Editable()) +
            L(TP.OffXCW1.Quantity.Enabled()) +
            L(TP.OffXCW1."No.".Editable()) +
            L(TP.OffXCW1.NoteField.Editable()) +
            L(TP.OffXCW1.QtyTrue.Editable()) +
            L(TP.OffXCW1.QtyEnTrue.Enabled()) +
            L(TP.OffXCW1.Mark.Enabled()) +
            L(TP.OffXCW1.Editable()) +
            L(TP.OffXCW1.Enabled()) +
            L(TP.OffXCW1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDocOffXCW1(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.OffXCW1.First()) + ' ' + TP.OffXCW1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadDocOffXCW0(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.OffXCW0.Quantity.Editable()) +
            L(TP.OffXCW0.Quantity.Enabled()) +
            L(TP.OffXCW0."No.".Editable()) +
            L(TP.OffXCW0.NoteField.Editable()) +
            L(TP.OffXCW0.QtyTrue.Editable()) +
            L(TP.OffXCW0.QtyEnTrue.Enabled()) +
            L(TP.OffXCW0.Mark.Enabled()) +
            L(TP.OffXCW0.Editable()) +
            L(TP.OffXCW0.Enabled()) +
            L(TP.OffXCW0.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDocOffXCW0(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.OffXCW0.First()) + ' ' + TP.OffXCW0."No.".Value();
    end;

    local procedure ReadDocOffX(var TP: TestPage "LT PGQ Doc")
    begin
        if TryReadDocOffXW1(TP) then
            Observer.Observe('OffXW1', Row)
        else
            Observer.ObserveError('OffXW1-err');
        if TryReadDocOffXW0(TP) then
            Observer.Observe('OffXW0', Row)
        else
            Observer.ObserveError('OffXW0-err');
        if TryReadDocOffXCW1(TP) then
            Observer.Observe('OffXCW1', Row)
        else
            Observer.ObserveError('OffXCW1-err');
        if TryReadDocOffXCW0(TP) then
            Observer.Observe('OffXCW0', Row)
        else
            Observer.ObserveError('OffXCW0-err');
        if TryRowDocOffXW1(TP) then
            Observer.Observe('OffXW1.row', Row)
        else
            Observer.ObserveError('OffXW1.row-err');
        if TryRowDocOffXW0(TP) then
            Observer.Observe('OffXW0.row', Row)
        else
            Observer.ObserveError('OffXW0.row-err');
        if TryRowDocOffXCW1(TP) then
            Observer.Observe('OffXCW1.row', Row)
        else
            Observer.ObserveError('OffXCW1.row-err');
        if TryRowDocOffXCW0(TP) then
            Observer.Observe('OffXCW0.row', Row)
        else
            Observer.ObserveError('OffXCW0.row-err');
    end;

    [TryFunction]
    local procedure TryReadDocOffNW1(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.OffNW1.Quantity.Editable()) +
            L(TP.OffNW1.Quantity.Enabled()) +
            L(TP.OffNW1."No.".Editable()) +
            L(TP.OffNW1.NoteField.Editable()) +
            L(TP.OffNW1.QtyTrue.Editable()) +
            L(TP.OffNW1.QtyEnTrue.Enabled()) +
            L(TP.OffNW1.Mark.Enabled()) +
            L(TP.OffNW1.Editable()) +
            L(TP.OffNW1.Enabled()) +
            L(TP.OffNW1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDocOffNW1(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.OffNW1.First()) + ' ' + TP.OffNW1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadDocOffNW0(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.OffNW0.Quantity.Editable()) +
            L(TP.OffNW0.Quantity.Enabled()) +
            L(TP.OffNW0."No.".Editable()) +
            L(TP.OffNW0.NoteField.Editable()) +
            L(TP.OffNW0.QtyTrue.Editable()) +
            L(TP.OffNW0.QtyEnTrue.Enabled()) +
            L(TP.OffNW0.Mark.Enabled()) +
            L(TP.OffNW0.Editable()) +
            L(TP.OffNW0.Enabled()) +
            L(TP.OffNW0.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDocOffNW0(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.OffNW0.First()) + ' ' + TP.OffNW0."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadDocOffNCW1(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.OffNCW1.Quantity.Editable()) +
            L(TP.OffNCW1.Quantity.Enabled()) +
            L(TP.OffNCW1."No.".Editable()) +
            L(TP.OffNCW1.NoteField.Editable()) +
            L(TP.OffNCW1.QtyTrue.Editable()) +
            L(TP.OffNCW1.QtyEnTrue.Enabled()) +
            L(TP.OffNCW1.Mark.Enabled()) +
            L(TP.OffNCW1.Editable()) +
            L(TP.OffNCW1.Enabled()) +
            L(TP.OffNCW1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDocOffNCW1(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.OffNCW1.First()) + ' ' + TP.OffNCW1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadDocOffNCW0(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.OffNCW0.Quantity.Editable()) +
            L(TP.OffNCW0.Quantity.Enabled()) +
            L(TP.OffNCW0."No.".Editable()) +
            L(TP.OffNCW0.NoteField.Editable()) +
            L(TP.OffNCW0.QtyTrue.Editable()) +
            L(TP.OffNCW0.QtyEnTrue.Enabled()) +
            L(TP.OffNCW0.Mark.Enabled()) +
            L(TP.OffNCW0.Editable()) +
            L(TP.OffNCW0.Enabled()) +
            L(TP.OffNCW0.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDocOffNCW0(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.OffNCW0.First()) + ' ' + TP.OffNCW0."No.".Value();
    end;

    local procedure ReadDocOffN(var TP: TestPage "LT PGQ Doc")
    begin
        if TryReadDocOffNW1(TP) then
            Observer.Observe('OffNW1', Row)
        else
            Observer.ObserveError('OffNW1-err');
        if TryReadDocOffNW0(TP) then
            Observer.Observe('OffNW0', Row)
        else
            Observer.ObserveError('OffNW0-err');
        if TryReadDocOffNCW1(TP) then
            Observer.Observe('OffNCW1', Row)
        else
            Observer.ObserveError('OffNCW1-err');
        if TryReadDocOffNCW0(TP) then
            Observer.Observe('OffNCW0', Row)
        else
            Observer.ObserveError('OffNCW0-err');
        if TryRowDocOffNW1(TP) then
            Observer.Observe('OffNW1.row', Row)
        else
            Observer.ObserveError('OffNW1.row-err');
        if TryRowDocOffNW0(TP) then
            Observer.Observe('OffNW0.row', Row)
        else
            Observer.ObserveError('OffNW0.row-err');
        if TryRowDocOffNCW1(TP) then
            Observer.Observe('OffNCW1.row', Row)
        else
            Observer.ObserveError('OffNCW1.row-err');
        if TryRowDocOffNCW0(TP) then
            Observer.Observe('OffNCW0.row', Row)
        else
            Observer.ObserveError('OffNCW0.row-err');
    end;

    [TryFunction]
    local procedure TryReadDocEnXW1(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.EnXW1.Quantity.Editable()) +
            L(TP.EnXW1.Quantity.Enabled()) +
            L(TP.EnXW1."No.".Editable()) +
            L(TP.EnXW1.NoteField.Editable()) +
            L(TP.EnXW1.QtyTrue.Editable()) +
            L(TP.EnXW1.QtyEnTrue.Enabled()) +
            L(TP.EnXW1.Mark.Enabled()) +
            L(TP.EnXW1.Editable()) +
            L(TP.EnXW1.Enabled()) +
            L(TP.EnXW1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDocEnXW1(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.EnXW1.First()) + ' ' + TP.EnXW1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadDocEnXW0(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.EnXW0.Quantity.Editable()) +
            L(TP.EnXW0.Quantity.Enabled()) +
            L(TP.EnXW0."No.".Editable()) +
            L(TP.EnXW0.NoteField.Editable()) +
            L(TP.EnXW0.QtyTrue.Editable()) +
            L(TP.EnXW0.QtyEnTrue.Enabled()) +
            L(TP.EnXW0.Mark.Enabled()) +
            L(TP.EnXW0.Editable()) +
            L(TP.EnXW0.Enabled()) +
            L(TP.EnXW0.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDocEnXW0(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.EnXW0.First()) + ' ' + TP.EnXW0."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadDocEnXCW1(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.EnXCW1.Quantity.Editable()) +
            L(TP.EnXCW1.Quantity.Enabled()) +
            L(TP.EnXCW1."No.".Editable()) +
            L(TP.EnXCW1.NoteField.Editable()) +
            L(TP.EnXCW1.QtyTrue.Editable()) +
            L(TP.EnXCW1.QtyEnTrue.Enabled()) +
            L(TP.EnXCW1.Mark.Enabled()) +
            L(TP.EnXCW1.Editable()) +
            L(TP.EnXCW1.Enabled()) +
            L(TP.EnXCW1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDocEnXCW1(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.EnXCW1.First()) + ' ' + TP.EnXCW1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadDocEnXCW0(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.EnXCW0.Quantity.Editable()) +
            L(TP.EnXCW0.Quantity.Enabled()) +
            L(TP.EnXCW0."No.".Editable()) +
            L(TP.EnXCW0.NoteField.Editable()) +
            L(TP.EnXCW0.QtyTrue.Editable()) +
            L(TP.EnXCW0.QtyEnTrue.Enabled()) +
            L(TP.EnXCW0.Mark.Enabled()) +
            L(TP.EnXCW0.Editable()) +
            L(TP.EnXCW0.Enabled()) +
            L(TP.EnXCW0.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDocEnXCW0(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.EnXCW0.First()) + ' ' + TP.EnXCW0."No.".Value();
    end;

    local procedure ReadDocEnX(var TP: TestPage "LT PGQ Doc")
    begin
        if TryReadDocEnXW1(TP) then
            Observer.Observe('EnXW1', Row)
        else
            Observer.ObserveError('EnXW1-err');
        if TryReadDocEnXW0(TP) then
            Observer.Observe('EnXW0', Row)
        else
            Observer.ObserveError('EnXW0-err');
        if TryReadDocEnXCW1(TP) then
            Observer.Observe('EnXCW1', Row)
        else
            Observer.ObserveError('EnXCW1-err');
        if TryReadDocEnXCW0(TP) then
            Observer.Observe('EnXCW0', Row)
        else
            Observer.ObserveError('EnXCW0-err');
        if TryRowDocEnXW1(TP) then
            Observer.Observe('EnXW1.row', Row)
        else
            Observer.ObserveError('EnXW1.row-err');
        if TryRowDocEnXW0(TP) then
            Observer.Observe('EnXW0.row', Row)
        else
            Observer.ObserveError('EnXW0.row-err');
        if TryRowDocEnXCW1(TP) then
            Observer.Observe('EnXCW1.row', Row)
        else
            Observer.ObserveError('EnXCW1.row-err');
        if TryRowDocEnXCW0(TP) then
            Observer.Observe('EnXCW0.row', Row)
        else
            Observer.ObserveError('EnXCW0.row-err');
    end;

    [TryFunction]
    local procedure TryReadDocEnNW1(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.EnNW1.Quantity.Editable()) +
            L(TP.EnNW1.Quantity.Enabled()) +
            L(TP.EnNW1."No.".Editable()) +
            L(TP.EnNW1.NoteField.Editable()) +
            L(TP.EnNW1.QtyTrue.Editable()) +
            L(TP.EnNW1.QtyEnTrue.Enabled()) +
            L(TP.EnNW1.Mark.Enabled()) +
            L(TP.EnNW1.Editable()) +
            L(TP.EnNW1.Enabled()) +
            L(TP.EnNW1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDocEnNW1(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.EnNW1.First()) + ' ' + TP.EnNW1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadDocEnNW0(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.EnNW0.Quantity.Editable()) +
            L(TP.EnNW0.Quantity.Enabled()) +
            L(TP.EnNW0."No.".Editable()) +
            L(TP.EnNW0.NoteField.Editable()) +
            L(TP.EnNW0.QtyTrue.Editable()) +
            L(TP.EnNW0.QtyEnTrue.Enabled()) +
            L(TP.EnNW0.Mark.Enabled()) +
            L(TP.EnNW0.Editable()) +
            L(TP.EnNW0.Enabled()) +
            L(TP.EnNW0.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDocEnNW0(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.EnNW0.First()) + ' ' + TP.EnNW0."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadDocEnNCW1(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.EnNCW1.Quantity.Editable()) +
            L(TP.EnNCW1.Quantity.Enabled()) +
            L(TP.EnNCW1."No.".Editable()) +
            L(TP.EnNCW1.NoteField.Editable()) +
            L(TP.EnNCW1.QtyTrue.Editable()) +
            L(TP.EnNCW1.QtyEnTrue.Enabled()) +
            L(TP.EnNCW1.Mark.Enabled()) +
            L(TP.EnNCW1.Editable()) +
            L(TP.EnNCW1.Enabled()) +
            L(TP.EnNCW1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDocEnNCW1(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.EnNCW1.First()) + ' ' + TP.EnNCW1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadDocEnNCW0(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.EnNCW0.Quantity.Editable()) +
            L(TP.EnNCW0.Quantity.Enabled()) +
            L(TP.EnNCW0."No.".Editable()) +
            L(TP.EnNCW0.NoteField.Editable()) +
            L(TP.EnNCW0.QtyTrue.Editable()) +
            L(TP.EnNCW0.QtyEnTrue.Enabled()) +
            L(TP.EnNCW0.Mark.Enabled()) +
            L(TP.EnNCW0.Editable()) +
            L(TP.EnNCW0.Enabled()) +
            L(TP.EnNCW0.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDocEnNCW0(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.EnNCW0.First()) + ' ' + TP.EnNCW0."No.".Value();
    end;

    local procedure ReadDocEnN(var TP: TestPage "LT PGQ Doc")
    begin
        if TryReadDocEnNW1(TP) then
            Observer.Observe('EnNW1', Row)
        else
            Observer.ObserveError('EnNW1-err');
        if TryReadDocEnNW0(TP) then
            Observer.Observe('EnNW0', Row)
        else
            Observer.ObserveError('EnNW0-err');
        if TryReadDocEnNCW1(TP) then
            Observer.Observe('EnNCW1', Row)
        else
            Observer.ObserveError('EnNCW1-err');
        if TryReadDocEnNCW0(TP) then
            Observer.Observe('EnNCW0', Row)
        else
            Observer.ObserveError('EnNCW0-err');
        if TryRowDocEnNW1(TP) then
            Observer.Observe('EnNW1.row', Row)
        else
            Observer.ObserveError('EnNW1.row-err');
        if TryRowDocEnNW0(TP) then
            Observer.Observe('EnNW0.row', Row)
        else
            Observer.ObserveError('EnNW0.row-err');
        if TryRowDocEnNCW1(TP) then
            Observer.Observe('EnNCW1.row', Row)
        else
            Observer.ObserveError('EnNCW1.row-err');
        if TryRowDocEnNCW0(TP) then
            Observer.Observe('EnNCW0.row', Row)
        else
            Observer.ObserveError('EnNCW0.row-err');
    end;

    [TryFunction]
    local procedure TryReadDocOffVK1(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.OffVK1.Quantity.Editable()) +
            L(TP.OffVK1.Quantity.Enabled()) +
            L(TP.OffVK1."No.".Editable()) +
            L(TP.OffVK1.NoteField.Editable()) +
            L(TP.OffVK1.QtyTrue.Editable()) +
            L(TP.OffVK1.QtyEnTrue.Enabled()) +
            L(TP.OffVK1.Mark.Enabled()) +
            L(TP.OffVK1.Editable()) +
            L(TP.OffVK1.Enabled()) +
            L(TP.OffVK1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDocOffVK1(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.OffVK1.First()) + ' ' + TP.OffVK1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadDocOffVCK1(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.OffVCK1.Quantity.Editable()) +
            L(TP.OffVCK1.Quantity.Enabled()) +
            L(TP.OffVCK1."No.".Editable()) +
            L(TP.OffVCK1.NoteField.Editable()) +
            L(TP.OffVCK1.QtyTrue.Editable()) +
            L(TP.OffVCK1.QtyEnTrue.Enabled()) +
            L(TP.OffVCK1.Mark.Enabled()) +
            L(TP.OffVCK1.Editable()) +
            L(TP.OffVCK1.Enabled()) +
            L(TP.OffVCK1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDocOffVCK1(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.OffVCK1.First()) + ' ' + TP.OffVCK1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadDocOffVK0(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.OffVK0.Quantity.Editable()) +
            L(TP.OffVK0.Quantity.Enabled()) +
            L(TP.OffVK0."No.".Editable()) +
            L(TP.OffVK0.NoteField.Editable()) +
            L(TP.OffVK0.QtyTrue.Editable()) +
            L(TP.OffVK0.QtyEnTrue.Enabled()) +
            L(TP.OffVK0.Mark.Enabled()) +
            L(TP.OffVK0.Editable()) +
            L(TP.OffVK0.Enabled()) +
            L(TP.OffVK0.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDocOffVK0(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.OffVK0.First()) + ' ' + TP.OffVK0."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadDocOffVCK0(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.OffVCK0.Quantity.Editable()) +
            L(TP.OffVCK0.Quantity.Enabled()) +
            L(TP.OffVCK0."No.".Editable()) +
            L(TP.OffVCK0.NoteField.Editable()) +
            L(TP.OffVCK0.QtyTrue.Editable()) +
            L(TP.OffVCK0.QtyEnTrue.Enabled()) +
            L(TP.OffVCK0.Mark.Enabled()) +
            L(TP.OffVCK0.Editable()) +
            L(TP.OffVCK0.Enabled()) +
            L(TP.OffVCK0.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDocOffVCK0(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.OffVCK0.First()) + ' ' + TP.OffVCK0."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadDocOffVS1(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.OffVS1.Quantity.Editable()) +
            L(TP.OffVS1.Quantity.Enabled()) +
            L(TP.OffVS1."No.".Editable()) +
            L(TP.OffVS1.NoteField.Editable()) +
            L(TP.OffVS1.QtyTrue.Editable()) +
            L(TP.OffVS1.QtyEnTrue.Enabled()) +
            L(TP.OffVS1.Mark.Enabled()) +
            L(TP.OffVS1.Editable()) +
            L(TP.OffVS1.Enabled()) +
            L(TP.OffVS1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDocOffVS1(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.OffVS1.First()) + ' ' + TP.OffVS1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadDocOffVCS1(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.OffVCS1.Quantity.Editable()) +
            L(TP.OffVCS1.Quantity.Enabled()) +
            L(TP.OffVCS1."No.".Editable()) +
            L(TP.OffVCS1.NoteField.Editable()) +
            L(TP.OffVCS1.QtyTrue.Editable()) +
            L(TP.OffVCS1.QtyEnTrue.Enabled()) +
            L(TP.OffVCS1.Mark.Enabled()) +
            L(TP.OffVCS1.Editable()) +
            L(TP.OffVCS1.Enabled()) +
            L(TP.OffVCS1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDocOffVCS1(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.OffVCS1.First()) + ' ' + TP.OffVCS1."No.".Value();
    end;

    local procedure ReadDocOffV(var TP: TestPage "LT PGQ Doc")
    begin
        if TryReadDocOffVK1(TP) then
            Observer.Observe('OffVK1', Row)
        else
            Observer.ObserveError('OffVK1-err');
        if TryReadDocOffVCK1(TP) then
            Observer.Observe('OffVCK1', Row)
        else
            Observer.ObserveError('OffVCK1-err');
        if TryReadDocOffVK0(TP) then
            Observer.Observe('OffVK0', Row)
        else
            Observer.ObserveError('OffVK0-err');
        if TryReadDocOffVCK0(TP) then
            Observer.Observe('OffVCK0', Row)
        else
            Observer.ObserveError('OffVCK0-err');
        if TryReadDocOffVS1(TP) then
            Observer.Observe('OffVS1', Row)
        else
            Observer.ObserveError('OffVS1-err');
        if TryReadDocOffVCS1(TP) then
            Observer.Observe('OffVCS1', Row)
        else
            Observer.ObserveError('OffVCS1-err');
        if TryRowDocOffVK1(TP) then
            Observer.Observe('OffVK1.row', Row)
        else
            Observer.ObserveError('OffVK1.row-err');
        if TryRowDocOffVCK1(TP) then
            Observer.Observe('OffVCK1.row', Row)
        else
            Observer.ObserveError('OffVCK1.row-err');
        if TryRowDocOffVK0(TP) then
            Observer.Observe('OffVK0.row', Row)
        else
            Observer.ObserveError('OffVK0.row-err');
        if TryRowDocOffVCK0(TP) then
            Observer.Observe('OffVCK0.row', Row)
        else
            Observer.ObserveError('OffVCK0.row-err');
        if TryRowDocOffVS1(TP) then
            Observer.Observe('OffVS1.row', Row)
        else
            Observer.ObserveError('OffVS1.row-err');
        if TryRowDocOffVCS1(TP) then
            Observer.Observe('OffVCS1.row', Row)
        else
            Observer.ObserveError('OffVCS1.row-err');
    end;

    [TryFunction]
    local procedure TryReadDocEnVK1(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.EnVK1.Quantity.Editable()) +
            L(TP.EnVK1.Quantity.Enabled()) +
            L(TP.EnVK1."No.".Editable()) +
            L(TP.EnVK1.NoteField.Editable()) +
            L(TP.EnVK1.QtyTrue.Editable()) +
            L(TP.EnVK1.QtyEnTrue.Enabled()) +
            L(TP.EnVK1.Mark.Enabled()) +
            L(TP.EnVK1.Editable()) +
            L(TP.EnVK1.Enabled()) +
            L(TP.EnVK1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDocEnVK1(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.EnVK1.First()) + ' ' + TP.EnVK1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadDocEnVCK1(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.EnVCK1.Quantity.Editable()) +
            L(TP.EnVCK1.Quantity.Enabled()) +
            L(TP.EnVCK1."No.".Editable()) +
            L(TP.EnVCK1.NoteField.Editable()) +
            L(TP.EnVCK1.QtyTrue.Editable()) +
            L(TP.EnVCK1.QtyEnTrue.Enabled()) +
            L(TP.EnVCK1.Mark.Enabled()) +
            L(TP.EnVCK1.Editable()) +
            L(TP.EnVCK1.Enabled()) +
            L(TP.EnVCK1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDocEnVCK1(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.EnVCK1.First()) + ' ' + TP.EnVCK1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadDocEnVK0(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.EnVK0.Quantity.Editable()) +
            L(TP.EnVK0.Quantity.Enabled()) +
            L(TP.EnVK0."No.".Editable()) +
            L(TP.EnVK0.NoteField.Editable()) +
            L(TP.EnVK0.QtyTrue.Editable()) +
            L(TP.EnVK0.QtyEnTrue.Enabled()) +
            L(TP.EnVK0.Mark.Enabled()) +
            L(TP.EnVK0.Editable()) +
            L(TP.EnVK0.Enabled()) +
            L(TP.EnVK0.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDocEnVK0(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.EnVK0.First()) + ' ' + TP.EnVK0."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadDocEnVCK0(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.EnVCK0.Quantity.Editable()) +
            L(TP.EnVCK0.Quantity.Enabled()) +
            L(TP.EnVCK0."No.".Editable()) +
            L(TP.EnVCK0.NoteField.Editable()) +
            L(TP.EnVCK0.QtyTrue.Editable()) +
            L(TP.EnVCK0.QtyEnTrue.Enabled()) +
            L(TP.EnVCK0.Mark.Enabled()) +
            L(TP.EnVCK0.Editable()) +
            L(TP.EnVCK0.Enabled()) +
            L(TP.EnVCK0.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDocEnVCK0(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.EnVCK0.First()) + ' ' + TP.EnVCK0."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadDocEnVS1(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.EnVS1.Quantity.Editable()) +
            L(TP.EnVS1.Quantity.Enabled()) +
            L(TP.EnVS1."No.".Editable()) +
            L(TP.EnVS1.NoteField.Editable()) +
            L(TP.EnVS1.QtyTrue.Editable()) +
            L(TP.EnVS1.QtyEnTrue.Enabled()) +
            L(TP.EnVS1.Mark.Enabled()) +
            L(TP.EnVS1.Editable()) +
            L(TP.EnVS1.Enabled()) +
            L(TP.EnVS1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDocEnVS1(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.EnVS1.First()) + ' ' + TP.EnVS1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadDocEnVCS1(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.EnVCS1.Quantity.Editable()) +
            L(TP.EnVCS1.Quantity.Enabled()) +
            L(TP.EnVCS1."No.".Editable()) +
            L(TP.EnVCS1.NoteField.Editable()) +
            L(TP.EnVCS1.QtyTrue.Editable()) +
            L(TP.EnVCS1.QtyEnTrue.Enabled()) +
            L(TP.EnVCS1.Mark.Enabled()) +
            L(TP.EnVCS1.Editable()) +
            L(TP.EnVCS1.Enabled()) +
            L(TP.EnVCS1.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDocEnVCS1(var TP: TestPage "LT PGQ Doc")
    begin
        Row := L(TP.EnVCS1.First()) + ' ' + TP.EnVCS1."No.".Value();
    end;

    local procedure ReadDocEnV(var TP: TestPage "LT PGQ Doc")
    begin
        if TryReadDocEnVK1(TP) then
            Observer.Observe('EnVK1', Row)
        else
            Observer.ObserveError('EnVK1-err');
        if TryReadDocEnVCK1(TP) then
            Observer.Observe('EnVCK1', Row)
        else
            Observer.ObserveError('EnVCK1-err');
        if TryReadDocEnVK0(TP) then
            Observer.Observe('EnVK0', Row)
        else
            Observer.ObserveError('EnVK0-err');
        if TryReadDocEnVCK0(TP) then
            Observer.Observe('EnVCK0', Row)
        else
            Observer.ObserveError('EnVCK0-err');
        if TryReadDocEnVS1(TP) then
            Observer.Observe('EnVS1', Row)
        else
            Observer.ObserveError('EnVS1-err');
        if TryReadDocEnVCS1(TP) then
            Observer.Observe('EnVCS1', Row)
        else
            Observer.ObserveError('EnVCS1-err');
        if TryRowDocEnVK1(TP) then
            Observer.Observe('EnVK1.row', Row)
        else
            Observer.ObserveError('EnVK1.row-err');
        if TryRowDocEnVCK1(TP) then
            Observer.Observe('EnVCK1.row', Row)
        else
            Observer.ObserveError('EnVCK1.row-err');
        if TryRowDocEnVK0(TP) then
            Observer.Observe('EnVK0.row', Row)
        else
            Observer.ObserveError('EnVK0.row-err');
        if TryRowDocEnVCK0(TP) then
            Observer.Observe('EnVCK0.row', Row)
        else
            Observer.ObserveError('EnVCK0.row-err');
        if TryRowDocEnVS1(TP) then
            Observer.Observe('EnVS1.row', Row)
        else
            Observer.ObserveError('EnVS1.row-err');
        if TryRowDocEnVCS1(TP) then
            Observer.Observe('EnVCS1.row', Row)
        else
            Observer.ObserveError('EnVCS1.row-err');
    end;

    [Test]
    procedure Card_OffX_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of field-linked parts with a filter(..) view under a group whose Editable expression is false, on a Card with a source table, after OpenEdit.
    var
        TP: TestPage "LT PGQ Card";
    begin
        Initialize();
        if not TryOpenCard(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        if not TryGoToCard(TP) then
            Observer.ObserveError('goto-err');
        ReadCardOffX(TP);
        if not TryCloseCard(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('OffXW1', 'NYNNNYYYYY');
        Observer.Expect('OffXW0', 'NYNNNYYYYY');
        Observer.Expect('OffXCW1', 'NYNNNYYYYY');
        Observer.Expect('OffXCW0', 'NYNNNYYYYY');
        Observer.Expect('OffXW1.row', 'Y L1');
        Observer.Expect('OffXW0.row', 'N ');
        Observer.Expect('OffXCW1.row', 'Y L1');
        Observer.Expect('OffXCW0.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_OffX_OpenView()
    // CLAIM: Editable() and Enabled() of fields of field-linked parts with a filter(..) view under a group whose Editable expression is false, on a Card with a source table, after OpenView.
    var
        TP: TestPage "LT PGQ Card";
    begin
        Initialize();
        if not TryOpenCard(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        if not TryGoToCard(TP) then
            Observer.ObserveError('goto-err');
        ReadCardOffX(TP);
        if not TryCloseCard(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('OffXW1', 'NYNNNYYNYY');
        Observer.Expect('OffXW0', 'NYNNNYYNYY');
        Observer.Expect('OffXCW1', 'NYNNNYYNYY');
        Observer.Expect('OffXCW0', 'NYNNNYYNYY');
        Observer.Expect('OffXW1.row', 'Y L1');
        Observer.Expect('OffXW0.row', 'N ');
        Observer.Expect('OffXCW1.row', 'Y L1');
        Observer.Expect('OffXCW0.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_OffN_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of field-linked parts with a filter(..) view in a group with Editable = true inside one with Editable = false, on a Card with a source table, after OpenEdit.
    var
        TP: TestPage "LT PGQ Card";
    begin
        Initialize();
        if not TryOpenCard(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        if not TryGoToCard(TP) then
            Observer.ObserveError('goto-err');
        ReadCardOffN(TP);
        if not TryCloseCard(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('OffNW1', 'NYNNNYYYYY');
        Observer.Expect('OffNW0', 'NYNNNYYYYY');
        Observer.Expect('OffNCW1', 'NYNNNYYYYY');
        Observer.Expect('OffNCW0', 'NYNNNYYYYY');
        Observer.Expect('OffNW1.row', 'Y L1');
        Observer.Expect('OffNW0.row', 'N ');
        Observer.Expect('OffNCW1.row', 'Y L1');
        Observer.Expect('OffNCW0.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_OffN_OpenView()
    // CLAIM: Editable() and Enabled() of fields of field-linked parts with a filter(..) view in a group with Editable = true inside one with Editable = false, on a Card with a source table, after OpenView.
    var
        TP: TestPage "LT PGQ Card";
    begin
        Initialize();
        if not TryOpenCard(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        if not TryGoToCard(TP) then
            Observer.ObserveError('goto-err');
        ReadCardOffN(TP);
        if not TryCloseCard(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('OffNW1', 'NYNNNYYNYY');
        Observer.Expect('OffNW0', 'NYNNNYYNYY');
        Observer.Expect('OffNCW1', 'NYNNNYYNYY');
        Observer.Expect('OffNCW0', 'NYNNNYYNYY');
        Observer.Expect('OffNW1.row', 'Y L1');
        Observer.Expect('OffNW0.row', 'N ');
        Observer.Expect('OffNCW1.row', 'Y L1');
        Observer.Expect('OffNCW0.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_EnX_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of field-linked parts with a filter(..) view under a group whose Enabled expression is false, on a Card with a source table, after OpenEdit.
    var
        TP: TestPage "LT PGQ Card";
    begin
        Initialize();
        if not TryOpenCard(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        if not TryGoToCard(TP) then
            Observer.ObserveError('goto-err');
        ReadCardEnX(TP);
        if not TryCloseCard(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('EnXW1', 'YNNYYNYYNN');
        Observer.Expect('EnXW0', 'YNNYYNYYNN');
        Observer.Expect('EnXCW1', 'YNNYYNYYNN');
        Observer.Expect('EnXCW0', 'NNNYNNYYNN');
        Observer.Expect('EnXW1.row', 'Y L1');
        Observer.Expect('EnXW0.row', 'N ');
        Observer.Expect('EnXCW1.row', 'Y L1');
        Observer.Expect('EnXCW0.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_EnX_OpenView()
    // CLAIM: Editable() and Enabled() of fields of field-linked parts with a filter(..) view under a group whose Enabled expression is false, on a Card with a source table, after OpenView.
    var
        TP: TestPage "LT PGQ Card";
    begin
        Initialize();
        if not TryOpenCard(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        if not TryGoToCard(TP) then
            Observer.ObserveError('goto-err');
        ReadCardEnX(TP);
        if not TryCloseCard(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('EnXW1', 'NNNYNNYNNN');
        Observer.Expect('EnXW0', 'NNNYNNYNNN');
        Observer.Expect('EnXCW1', 'NNNYNNYNNN');
        Observer.Expect('EnXCW0', 'NNNYNNYNNN');
        Observer.Expect('EnXW1.row', 'Y L1');
        Observer.Expect('EnXW0.row', 'N ');
        Observer.Expect('EnXCW1.row', 'Y L1');
        Observer.Expect('EnXCW0.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_EnN_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of field-linked parts with a filter(..) view in a group with Enabled = true inside one with Enabled = false, on a Card with a source table, after OpenEdit.
    var
        TP: TestPage "LT PGQ Card";
    begin
        Initialize();
        if not TryOpenCard(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        if not TryGoToCard(TP) then
            Observer.ObserveError('goto-err');
        ReadCardEnN(TP);
        if not TryCloseCard(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('EnNW1', 'YNNYYNYYNN');
        Observer.Expect('EnNW0', 'YNNYYNYYNN');
        Observer.Expect('EnNCW1', 'YNNYYNYYNN');
        Observer.Expect('EnNCW0', 'NNNYNNYYNN');
        Observer.Expect('EnNW1.row', 'Y L1');
        Observer.Expect('EnNW0.row', 'N ');
        Observer.Expect('EnNCW1.row', 'Y L1');
        Observer.Expect('EnNCW0.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_EnN_OpenView()
    // CLAIM: Editable() and Enabled() of fields of field-linked parts with a filter(..) view in a group with Enabled = true inside one with Enabled = false, on a Card with a source table, after OpenView.
    var
        TP: TestPage "LT PGQ Card";
    begin
        Initialize();
        if not TryOpenCard(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        if not TryGoToCard(TP) then
            Observer.ObserveError('goto-err');
        ReadCardEnN(TP);
        if not TryCloseCard(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('EnNW1', 'NNNYNNYNNN');
        Observer.Expect('EnNW0', 'NNNYNNYNNN');
        Observer.Expect('EnNCW1', 'NNNYNNYNNN');
        Observer.Expect('EnNCW0', 'NNNYNNYNNN');
        Observer.Expect('EnNW1.row', 'Y L1');
        Observer.Expect('EnNW0.row', 'N ');
        Observer.Expect('EnNCW1.row', 'Y L1');
        Observer.Expect('EnNCW0.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_OffX_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of field-linked parts with a filter(..) view under a group whose Editable expression is false, on a Document with a source table, after OpenEdit.
    var
        TP: TestPage "LT PGQ Doc";
    begin
        Initialize();
        if not TryOpenDoc(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        if not TryGoToDoc(TP) then
            Observer.ObserveError('goto-err');
        ReadDocOffX(TP);
        if not TryCloseDoc(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('OffXW1', 'NYNNNYYYYY');
        Observer.Expect('OffXW0', 'NYNNNYYYYY');
        Observer.Expect('OffXCW1', 'NYNNNYYYYY');
        Observer.Expect('OffXCW0', 'NYNNNYYYYY');
        Observer.Expect('OffXW1.row', 'Y L1');
        Observer.Expect('OffXW0.row', 'N ');
        Observer.Expect('OffXCW1.row', 'Y L1');
        Observer.Expect('OffXCW0.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_OffX_OpenView()
    // CLAIM: Editable() and Enabled() of fields of field-linked parts with a filter(..) view under a group whose Editable expression is false, on a Document with a source table, after OpenView.
    var
        TP: TestPage "LT PGQ Doc";
    begin
        Initialize();
        if not TryOpenDoc(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        if not TryGoToDoc(TP) then
            Observer.ObserveError('goto-err');
        ReadDocOffX(TP);
        if not TryCloseDoc(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('OffXW1', 'NYNNNYYNYY');
        Observer.Expect('OffXW0', 'NYNNNYYNYY');
        Observer.Expect('OffXCW1', 'NYNNNYYNYY');
        Observer.Expect('OffXCW0', 'NYNNNYYNYY');
        Observer.Expect('OffXW1.row', 'Y L1');
        Observer.Expect('OffXW0.row', 'N ');
        Observer.Expect('OffXCW1.row', 'Y L1');
        Observer.Expect('OffXCW0.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_OffN_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of field-linked parts with a filter(..) view in a group with Editable = true inside one with Editable = false, on a Document with a source table, after OpenEdit.
    var
        TP: TestPage "LT PGQ Doc";
    begin
        Initialize();
        if not TryOpenDoc(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        if not TryGoToDoc(TP) then
            Observer.ObserveError('goto-err');
        ReadDocOffN(TP);
        if not TryCloseDoc(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('OffNW1', 'NYNNNYYYYY');
        Observer.Expect('OffNW0', 'NYNNNYYYYY');
        Observer.Expect('OffNCW1', 'NYNNNYYYYY');
        Observer.Expect('OffNCW0', 'NYNNNYYYYY');
        Observer.Expect('OffNW1.row', 'Y L1');
        Observer.Expect('OffNW0.row', 'N ');
        Observer.Expect('OffNCW1.row', 'Y L1');
        Observer.Expect('OffNCW0.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_OffN_OpenView()
    // CLAIM: Editable() and Enabled() of fields of field-linked parts with a filter(..) view in a group with Editable = true inside one with Editable = false, on a Document with a source table, after OpenView.
    var
        TP: TestPage "LT PGQ Doc";
    begin
        Initialize();
        if not TryOpenDoc(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        if not TryGoToDoc(TP) then
            Observer.ObserveError('goto-err');
        ReadDocOffN(TP);
        if not TryCloseDoc(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('OffNW1', 'NYNNNYYNYY');
        Observer.Expect('OffNW0', 'NYNNNYYNYY');
        Observer.Expect('OffNCW1', 'NYNNNYYNYY');
        Observer.Expect('OffNCW0', 'NYNNNYYNYY');
        Observer.Expect('OffNW1.row', 'Y L1');
        Observer.Expect('OffNW0.row', 'N ');
        Observer.Expect('OffNCW1.row', 'Y L1');
        Observer.Expect('OffNCW0.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_EnX_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of field-linked parts with a filter(..) view under a group whose Enabled expression is false, on a Document with a source table, after OpenEdit.
    var
        TP: TestPage "LT PGQ Doc";
    begin
        Initialize();
        if not TryOpenDoc(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        if not TryGoToDoc(TP) then
            Observer.ObserveError('goto-err');
        ReadDocEnX(TP);
        if not TryCloseDoc(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('EnXW1', 'YNNYYNYYNN');
        Observer.Expect('EnXW0', 'YNNYYNYYNN');
        Observer.Expect('EnXCW1', 'YNNYYNYYNN');
        Observer.Expect('EnXCW0', 'NNNYNNYYNN');
        Observer.Expect('EnXW1.row', 'Y L1');
        Observer.Expect('EnXW0.row', 'N ');
        Observer.Expect('EnXCW1.row', 'Y L1');
        Observer.Expect('EnXCW0.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_EnX_OpenView()
    // CLAIM: Editable() and Enabled() of fields of field-linked parts with a filter(..) view under a group whose Enabled expression is false, on a Document with a source table, after OpenView.
    var
        TP: TestPage "LT PGQ Doc";
    begin
        Initialize();
        if not TryOpenDoc(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        if not TryGoToDoc(TP) then
            Observer.ObserveError('goto-err');
        ReadDocEnX(TP);
        if not TryCloseDoc(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('EnXW1', 'NNNYNNYNNN');
        Observer.Expect('EnXW0', 'NNNYNNYNNN');
        Observer.Expect('EnXCW1', 'NNNYNNYNNN');
        Observer.Expect('EnXCW0', 'NNNYNNYNNN');
        Observer.Expect('EnXW1.row', 'Y L1');
        Observer.Expect('EnXW0.row', 'N ');
        Observer.Expect('EnXCW1.row', 'Y L1');
        Observer.Expect('EnXCW0.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_EnN_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of field-linked parts with a filter(..) view in a group with Enabled = true inside one with Enabled = false, on a Document with a source table, after OpenEdit.
    var
        TP: TestPage "LT PGQ Doc";
    begin
        Initialize();
        if not TryOpenDoc(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        if not TryGoToDoc(TP) then
            Observer.ObserveError('goto-err');
        ReadDocEnN(TP);
        if not TryCloseDoc(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('EnNW1', 'YNNYYNYYNN');
        Observer.Expect('EnNW0', 'YNNYYNYYNN');
        Observer.Expect('EnNCW1', 'YNNYYNYYNN');
        Observer.Expect('EnNCW0', 'NNNYNNYYNN');
        Observer.Expect('EnNW1.row', 'Y L1');
        Observer.Expect('EnNW0.row', 'N ');
        Observer.Expect('EnNCW1.row', 'Y L1');
        Observer.Expect('EnNCW0.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_EnN_OpenView()
    // CLAIM: Editable() and Enabled() of fields of field-linked parts with a filter(..) view in a group with Enabled = true inside one with Enabled = false, on a Document with a source table, after OpenView.
    var
        TP: TestPage "LT PGQ Doc";
    begin
        Initialize();
        if not TryOpenDoc(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        if not TryGoToDoc(TP) then
            Observer.ObserveError('goto-err');
        ReadDocEnN(TP);
        if not TryCloseDoc(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('EnNW1', 'NNNYNNYNNN');
        Observer.Expect('EnNW0', 'NNNYNNYNNN');
        Observer.Expect('EnNCW1', 'NNNYNNYNNN');
        Observer.Expect('EnNCW0', 'NNNYNNYNNN');
        Observer.Expect('EnNW1.row', 'Y L1');
        Observer.Expect('EnNW0.row', 'N ');
        Observer.Expect('EnNCW1.row', 'Y L1');
        Observer.Expect('EnNCW0.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_OffV_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of field-linked parts with a const(..) or sorting(..) view under a group with Editable = false, on a Document with a source table, after OpenEdit.
    var
        TP: TestPage "LT PGQ Doc";
    begin
        Initialize();
        if not TryOpenDoc(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        if not TryGoToDoc(TP) then
            Observer.ObserveError('goto-err');
        ReadDocOffV(TP);
        if not TryCloseDoc(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('OffVK1', 'NYNNNYYYYY');
        Observer.Expect('OffVCK1', 'NYNNNYYYYY');
        Observer.Expect('OffVK0', 'NYNNNYYYYY');
        Observer.Expect('OffVCK0', 'NYNNNYYYYY');
        Observer.Expect('OffVS1', 'NYNNNYYYYY');
        Observer.Expect('OffVCS1', 'NYNNNYYYYY');
        Observer.Expect('OffVK1.row', 'Y L1');
        Observer.Expect('OffVCK1.row', 'Y L1');
        Observer.Expect('OffVK0.row', 'N ');
        Observer.Expect('OffVCK0.row', 'N ');
        Observer.Expect('OffVS1.row', 'Y L1');
        Observer.Expect('OffVCS1.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_OffV_OpenView()
    // CLAIM: Editable() and Enabled() of fields of field-linked parts with a const(..) or sorting(..) view under a group with Editable = false, on a Document with a source table, after OpenView.
    var
        TP: TestPage "LT PGQ Doc";
    begin
        Initialize();
        if not TryOpenDoc(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        if not TryGoToDoc(TP) then
            Observer.ObserveError('goto-err');
        ReadDocOffV(TP);
        if not TryCloseDoc(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('OffVK1', 'NYNNNYYNYY');
        Observer.Expect('OffVCK1', 'NYNNNYYNYY');
        Observer.Expect('OffVK0', 'NYNNNYYNYY');
        Observer.Expect('OffVCK0', 'NYNNNYYNYY');
        Observer.Expect('OffVS1', 'NYNNNYYNYY');
        Observer.Expect('OffVCS1', 'NYNNNYYNYY');
        Observer.Expect('OffVK1.row', 'Y L1');
        Observer.Expect('OffVCK1.row', 'Y L1');
        Observer.Expect('OffVK0.row', 'N ');
        Observer.Expect('OffVCK0.row', 'N ');
        Observer.Expect('OffVS1.row', 'Y L1');
        Observer.Expect('OffVCS1.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_EnV_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of field-linked parts with a const(..) or sorting(..) view under a group with Enabled = false, on a Document with a source table, after OpenEdit.
    var
        TP: TestPage "LT PGQ Doc";
    begin
        Initialize();
        if not TryOpenDoc(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        if not TryGoToDoc(TP) then
            Observer.ObserveError('goto-err');
        ReadDocEnV(TP);
        if not TryCloseDoc(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('EnVK1', 'YNNYYNYYNN');
        Observer.Expect('EnVCK1', 'YNNYYNYYNN');
        Observer.Expect('EnVK0', 'YNNYYNYYNN');
        Observer.Expect('EnVCK0', 'NNNYNNYYNN');
        Observer.Expect('EnVS1', 'YNNYYNYYNN');
        Observer.Expect('EnVCS1', 'YNNYYNYYNN');
        Observer.Expect('EnVK1.row', 'Y L1');
        Observer.Expect('EnVCK1.row', 'Y L1');
        Observer.Expect('EnVK0.row', 'N ');
        Observer.Expect('EnVCK0.row', 'N ');
        Observer.Expect('EnVS1.row', 'Y L1');
        Observer.Expect('EnVCS1.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_EnV_OpenView()
    // CLAIM: Editable() and Enabled() of fields of field-linked parts with a const(..) or sorting(..) view under a group with Enabled = false, on a Document with a source table, after OpenView.
    var
        TP: TestPage "LT PGQ Doc";
    begin
        Initialize();
        if not TryOpenDoc(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        if not TryGoToDoc(TP) then
            Observer.ObserveError('goto-err');
        ReadDocEnV(TP);
        if not TryCloseDoc(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('EnVK1', 'NNNYNNYNNN');
        Observer.Expect('EnVCK1', 'NNNYNNYNNN');
        Observer.Expect('EnVK0', 'NNNYNNYNNN');
        Observer.Expect('EnVCK0', 'NNNYNNYNNN');
        Observer.Expect('EnVS1', 'NNNYNNYNNN');
        Observer.Expect('EnVCS1', 'NNNYNNYNNN');
        Observer.Expect('EnVK1.row', 'Y L1');
        Observer.Expect('EnVCK1.row', 'Y L1');
        Observer.Expect('EnVK0.row', 'N ');
        Observer.Expect('EnVCK0.row', 'N ');
        Observer.Expect('EnVS1.row', 'Y L1');
        Observer.Expect('EnVCS1.row', 'Y L1');
        Observer.Verify();
    end;
}
