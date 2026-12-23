// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-subpageview-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); tables 80474 and 80475 and part pages 80474 and 80475 of
//   PartUnderGroupNeighbours.al; own pages 81133 to 81140, test codeunits 81141 and 81142
// local object: the host's page type, source table and route, its groups, the part controls' links, views and properties,
//   and the rows are what the tests measure.
// Probe (al-runner pull request 11260, review round 2): the shapes PartUnderGroupRowState.al leaves open.
//     A (81141): a SubPageView with where(<field> = filter(..)), one view that keeps the line ("1", filter(1 .. 10)) and
//       one that keeps none ("0", filter(> 50)), on a ListPart (W) and a CardPart (CW) linked by field, on a Card and a
//       Document with a source table, outside a group property (Plain, the control), under a group with Editable = false
//       (Off) and under a group with Enabled = false (En). OpenEdit and OpenView.
//     B (81142): a CardPart outside any group on a page without Editable = false: unlinked (U) and const-linked
//       (C, Head = const('ZZ')), the part control with no property, with Editable = true (Ed) alone and with
//       Enabled = true (En) alone. Hosts: Card, Document and ListPlus, each with and without a source table ("NS");
//       OpenEdit and OpenView, and OpenNew and a trapped Page.Run for the Card with a source table. Rows: "Empty" (no
//       line at all), "NoMatch" (the line has Head 'H1': no line matches the const, the unlinked part shows it) and
//       "Match" (the line has Head 'ZZ': every part shows it, the control twin).
//   Each part is read in its own TryFunction, one letter per value (Y or N), as in PartUnderGroupRowState.al:
//     <Quantity Editable()><Quantity Enabled()><"No." Editable()><NoteField Editable()><QtyTrue Editable()>
//     <QtyEnTrue Enabled()><Mark Enabled()><TestPart Editable()><TestPart Enabled()><NoteField Enabled()>
//   (NoteField is a page variable).
//   "<part>.row" is <First() result> and the "No." value, read after all letters.
// Result (BC 27.5, 28.5 and 29.0 the same, observe run of this branch's commit 6db6444a2; no read and no row read
//   raised):
//     A: a part with a filter(..) view reads by its row state alone. Outside a group property, after OpenEdit the fields
//       read Yes (not "No."), except that the CardPart the view leaves on no row reads Quantity, "No." and QtyTrue
//       Editable() No; after OpenView those three and TestPart.Editable() read No on every part. Off: Quantity,
//       NoteField and QtyTrue Editable() read No too. En: Quantity, QtyEnTrue, TestPart and NoteField Enabled() read No.
//     B: Editable = true and Enabled = true on the part control change no read. A CardPart on no row reads Quantity,
//       "No." and QtyTrue Editable() No on every host, with and without a source table (TestPart.Editable() too after
//       OpenView). A CardPart with a row reads Yes (not "No.") after OpenEdit, OpenNew and Page.Run; after OpenView it
//       reads Quantity, "No.", QtyTrue and TestPart Editable() No on a host with a source table, and only
//       TestPart.Editable() No on a host without one.
//     Rows: "Empty" shows no row; "NoMatch" shows one on the unlinked part only; "Match" on every part.
// Not measured: a view with field(..) (SubPageView takes const and filter only); a filter(..) view on a host without a
//   source table, on a ListPlus, together with sorting(..), under OpenNew, Page.Run, New() or with the host on no record;
//   nested groups; a group expression. B: RunModal, a List host, New(), OpenNew and Page.Run on the other hosts, both
//   Editable = true and Enabled = true on one control, a part inside a group.
// BC versions: 27, 28, 29

page 81133 "LT PGF View Card"
{
    ApplicationArea = All;
    Caption = 'LT PGF View Card';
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
                    SubPageView = where(Quantity = filter(1 .. 10));
                }
                part(PlainW0; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = filter(> 50));
                }
                part(PlainCW1; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = filter(1 .. 10));
                }
                part(PlainCW0; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = filter(> 50));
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
                    SubPageView = where(Quantity = filter(1 .. 10));
                }
                part(OffW0; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = filter(> 50));
                }
                part(OffCW1; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = filter(1 .. 10));
                }
                part(OffCW0; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = filter(> 50));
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
                    SubPageView = where(Quantity = filter(1 .. 10));
                }
                part(EnW0; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = filter(> 50));
                }
                part(EnCW1; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = filter(1 .. 10));
                }
                part(EnCW0; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = filter(> 50));
                }
            }
        }
    }
}

page 81134 "LT PGF View Doc"
{
    ApplicationArea = All;
    Caption = 'LT PGF View Doc';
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
                part(PlainW1; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = filter(1 .. 10));
                }
                part(PlainW0; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = filter(> 50));
                }
                part(PlainCW1; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = filter(1 .. 10));
                }
                part(PlainCW0; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = filter(> 50));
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
                    SubPageView = where(Quantity = filter(1 .. 10));
                }
                part(OffW0; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = filter(> 50));
                }
                part(OffCW1; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = filter(1 .. 10));
                }
                part(OffCW0; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = filter(> 50));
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
                    SubPageView = where(Quantity = filter(1 .. 10));
                }
                part(EnW0; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = filter(> 50));
                }
                part(EnCW1; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = filter(1 .. 10));
                }
                part(EnCW0; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    SubPageView = where(Quantity = filter(> 50));
                }
            }
        }
    }
}

page 81135 "LT PGF Row Card"
{
    ApplicationArea = All;
    Caption = 'LT PGF Row Card';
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
            part(U; "LT PGX Line Card")
            {
                ApplicationArea = All;
            }
            part(UEd; "LT PGX Line Card")
            {
                ApplicationArea = All;
                Editable = true;
            }
            part(UEn; "LT PGX Line Card")
            {
                ApplicationArea = All;
                Enabled = true;
            }
            part(C; "LT PGX Line Card")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('ZZ');
            }
            part(CEd; "LT PGX Line Card")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('ZZ');
                Editable = true;
            }
            part(CEn; "LT PGX Line Card")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('ZZ');
                Enabled = true;
            }
        }
    }
}

page 81136 "LT PGF Row Card NS"
{
    ApplicationArea = All;
    Caption = 'LT PGF Row Card NS';
    PageType = Card;

    layout
    {
        area(Content)
        {
            part(U; "LT PGX Line Card")
            {
                ApplicationArea = All;
            }
            part(UEd; "LT PGX Line Card")
            {
                ApplicationArea = All;
                Editable = true;
            }
            part(UEn; "LT PGX Line Card")
            {
                ApplicationArea = All;
                Enabled = true;
            }
            part(C; "LT PGX Line Card")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('ZZ');
            }
            part(CEd; "LT PGX Line Card")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('ZZ');
                Editable = true;
            }
            part(CEn; "LT PGX Line Card")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('ZZ');
                Enabled = true;
            }
        }
    }
}

page 81137 "LT PGF Row Doc"
{
    ApplicationArea = All;
    Caption = 'LT PGF Row Doc';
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
            part(U; "LT PGX Line Card")
            {
                ApplicationArea = All;
            }
            part(UEd; "LT PGX Line Card")
            {
                ApplicationArea = All;
                Editable = true;
            }
            part(UEn; "LT PGX Line Card")
            {
                ApplicationArea = All;
                Enabled = true;
            }
            part(C; "LT PGX Line Card")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('ZZ');
            }
            part(CEd; "LT PGX Line Card")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('ZZ');
                Editable = true;
            }
            part(CEn; "LT PGX Line Card")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('ZZ');
                Enabled = true;
            }
        }
    }
}

page 81138 "LT PGF Row Doc NS"
{
    ApplicationArea = All;
    Caption = 'LT PGF Row Doc NS';
    PageType = Document;

    layout
    {
        area(Content)
        {
            part(U; "LT PGX Line Card")
            {
                ApplicationArea = All;
            }
            part(UEd; "LT PGX Line Card")
            {
                ApplicationArea = All;
                Editable = true;
            }
            part(UEn; "LT PGX Line Card")
            {
                ApplicationArea = All;
                Enabled = true;
            }
            part(C; "LT PGX Line Card")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('ZZ');
            }
            part(CEd; "LT PGX Line Card")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('ZZ');
                Editable = true;
            }
            part(CEn; "LT PGX Line Card")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('ZZ');
                Enabled = true;
            }
        }
    }
}

page 81139 "LT PGF Row Plus"
{
    ApplicationArea = All;
    Caption = 'LT PGF Row Plus';
    PageType = ListPlus;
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
            part(U; "LT PGX Line Card")
            {
                ApplicationArea = All;
            }
            part(UEd; "LT PGX Line Card")
            {
                ApplicationArea = All;
                Editable = true;
            }
            part(UEn; "LT PGX Line Card")
            {
                ApplicationArea = All;
                Enabled = true;
            }
            part(C; "LT PGX Line Card")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('ZZ');
            }
            part(CEd; "LT PGX Line Card")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('ZZ');
                Editable = true;
            }
            part(CEn; "LT PGX Line Card")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('ZZ');
                Enabled = true;
            }
        }
    }
}

page 81140 "LT PGF Row Plus NS"
{
    ApplicationArea = All;
    Caption = 'LT PGF Row Plus NS';
    PageType = ListPlus;

    layout
    {
        area(Content)
        {
            part(U; "LT PGX Line Card")
            {
                ApplicationArea = All;
            }
            part(UEd; "LT PGX Line Card")
            {
                ApplicationArea = All;
                Editable = true;
            }
            part(UEn; "LT PGX Line Card")
            {
                ApplicationArea = All;
                Enabled = true;
            }
            part(C; "LT PGX Line Card")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('ZZ');
            }
            part(CEd; "LT PGX Line Card")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('ZZ');
                Editable = true;
            }
            part(CEn; "LT PGX Line Card")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('ZZ');
                Enabled = true;
            }
        }
    }
}

codeunit 81141 "LT PGF View Tests"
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
    local procedure TryOpenCard(var TP: TestPage "LT PGF View Card"; Route: Text)
    begin
        case Route of
            'OpenEdit':
                TP.OpenEdit();
            'OpenView':
                TP.OpenView();
        end;
    end;

    [TryFunction]
    local procedure TryGoToCard(var TP: TestPage "LT PGF View Card")
    begin
        TP.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryCloseCard(var TP: TestPage "LT PGF View Card")
    begin
        TP.Close();
    end;

    [TryFunction]
    local procedure TryReadCardPlainW1(var TP: TestPage "LT PGF View Card")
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
    local procedure TryRowCardPlainW1(var TP: TestPage "LT PGF View Card")
    begin
        Row := L(TP.PlainW1.First()) + ' ' + TP.PlainW1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCardPlainW0(var TP: TestPage "LT PGF View Card")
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
    local procedure TryRowCardPlainW0(var TP: TestPage "LT PGF View Card")
    begin
        Row := L(TP.PlainW0.First()) + ' ' + TP.PlainW0."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCardPlainCW1(var TP: TestPage "LT PGF View Card")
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
    local procedure TryRowCardPlainCW1(var TP: TestPage "LT PGF View Card")
    begin
        Row := L(TP.PlainCW1.First()) + ' ' + TP.PlainCW1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCardPlainCW0(var TP: TestPage "LT PGF View Card")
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
    local procedure TryRowCardPlainCW0(var TP: TestPage "LT PGF View Card")
    begin
        Row := L(TP.PlainCW0.First()) + ' ' + TP.PlainCW0."No.".Value();
    end;

    local procedure ReadCardPlain(var TP: TestPage "LT PGF View Card")
    begin
        if TryReadCardPlainW1(TP) then
            Observer.Observe('PlainW1', Row)
        else
            Observer.ObserveError('PlainW1-err');
        if TryReadCardPlainW0(TP) then
            Observer.Observe('PlainW0', Row)
        else
            Observer.ObserveError('PlainW0-err');
        if TryReadCardPlainCW1(TP) then
            Observer.Observe('PlainCW1', Row)
        else
            Observer.ObserveError('PlainCW1-err');
        if TryReadCardPlainCW0(TP) then
            Observer.Observe('PlainCW0', Row)
        else
            Observer.ObserveError('PlainCW0-err');
        if TryRowCardPlainW1(TP) then
            Observer.Observe('PlainW1.row', Row)
        else
            Observer.ObserveError('PlainW1.row-err');
        if TryRowCardPlainW0(TP) then
            Observer.Observe('PlainW0.row', Row)
        else
            Observer.ObserveError('PlainW0.row-err');
        if TryRowCardPlainCW1(TP) then
            Observer.Observe('PlainCW1.row', Row)
        else
            Observer.ObserveError('PlainCW1.row-err');
        if TryRowCardPlainCW0(TP) then
            Observer.Observe('PlainCW0.row', Row)
        else
            Observer.ObserveError('PlainCW0.row-err');
    end;

    [Test]
    procedure Card_Plain_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of field-linked parts with a where(..filter(..)) SubPageView on a Card in a group without properties, after OpenEdit.
    var
        TP: TestPage "LT PGF View Card";
    begin
        Initialize();
        if not TryOpenCard(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        if not TryGoToCard(TP) then
            Observer.ObserveError('goto-err');
        ReadCardPlain(TP);
        if not TryCloseCard(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('PlainW1', 'YYNYYYYYYY');
        Observer.Expect('PlainW0', 'YYNYYYYYYY');
        Observer.Expect('PlainCW1', 'YYNYYYYYYY');
        Observer.Expect('PlainCW0', 'NYNYNYYYYY');
        Observer.Expect('PlainW1.row', 'Y L1');
        Observer.Expect('PlainW0.row', 'N ');
        Observer.Expect('PlainCW1.row', 'Y L1');
        Observer.Expect('PlainCW0.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Plain_OpenView()
    // CLAIM: Editable() and Enabled() of fields of field-linked parts with a where(..filter(..)) SubPageView on a Card in a group without properties, after OpenView.
    var
        TP: TestPage "LT PGF View Card";
    begin
        Initialize();
        if not TryOpenCard(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        if not TryGoToCard(TP) then
            Observer.ObserveError('goto-err');
        ReadCardPlain(TP);
        if not TryCloseCard(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('PlainW1', 'NYNYNYYNYY');
        Observer.Expect('PlainW0', 'NYNYNYYNYY');
        Observer.Expect('PlainCW1', 'NYNYNYYNYY');
        Observer.Expect('PlainCW0', 'NYNYNYYNYY');
        Observer.Expect('PlainW1.row', 'Y L1');
        Observer.Expect('PlainW0.row', 'N ');
        Observer.Expect('PlainCW1.row', 'Y L1');
        Observer.Expect('PlainCW0.row', 'N ');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryReadCardOffW1(var TP: TestPage "LT PGF View Card")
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
    local procedure TryRowCardOffW1(var TP: TestPage "LT PGF View Card")
    begin
        Row := L(TP.OffW1.First()) + ' ' + TP.OffW1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCardOffW0(var TP: TestPage "LT PGF View Card")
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
    local procedure TryRowCardOffW0(var TP: TestPage "LT PGF View Card")
    begin
        Row := L(TP.OffW0.First()) + ' ' + TP.OffW0."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCardOffCW1(var TP: TestPage "LT PGF View Card")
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
    local procedure TryRowCardOffCW1(var TP: TestPage "LT PGF View Card")
    begin
        Row := L(TP.OffCW1.First()) + ' ' + TP.OffCW1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCardOffCW0(var TP: TestPage "LT PGF View Card")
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
    local procedure TryRowCardOffCW0(var TP: TestPage "LT PGF View Card")
    begin
        Row := L(TP.OffCW0.First()) + ' ' + TP.OffCW0."No.".Value();
    end;

    local procedure ReadCardOff(var TP: TestPage "LT PGF View Card")
    begin
        if TryReadCardOffW1(TP) then
            Observer.Observe('OffW1', Row)
        else
            Observer.ObserveError('OffW1-err');
        if TryReadCardOffW0(TP) then
            Observer.Observe('OffW0', Row)
        else
            Observer.ObserveError('OffW0-err');
        if TryReadCardOffCW1(TP) then
            Observer.Observe('OffCW1', Row)
        else
            Observer.ObserveError('OffCW1-err');
        if TryReadCardOffCW0(TP) then
            Observer.Observe('OffCW0', Row)
        else
            Observer.ObserveError('OffCW0-err');
        if TryRowCardOffW1(TP) then
            Observer.Observe('OffW1.row', Row)
        else
            Observer.ObserveError('OffW1.row-err');
        if TryRowCardOffW0(TP) then
            Observer.Observe('OffW0.row', Row)
        else
            Observer.ObserveError('OffW0.row-err');
        if TryRowCardOffCW1(TP) then
            Observer.Observe('OffCW1.row', Row)
        else
            Observer.ObserveError('OffCW1.row-err');
        if TryRowCardOffCW0(TP) then
            Observer.Observe('OffCW0.row', Row)
        else
            Observer.ObserveError('OffCW0.row-err');
    end;

    [Test]
    procedure Card_Off_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of field-linked parts with a where(..filter(..)) SubPageView on a Card in a group with Editable = false, after OpenEdit.
    var
        TP: TestPage "LT PGF View Card";
    begin
        Initialize();
        if not TryOpenCard(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        if not TryGoToCard(TP) then
            Observer.ObserveError('goto-err');
        ReadCardOff(TP);
        if not TryCloseCard(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('OffW1', 'NYNNNYYYYY');
        Observer.Expect('OffW0', 'NYNNNYYYYY');
        Observer.Expect('OffCW1', 'NYNNNYYYYY');
        Observer.Expect('OffCW0', 'NYNNNYYYYY');
        Observer.Expect('OffW1.row', 'Y L1');
        Observer.Expect('OffW0.row', 'N ');
        Observer.Expect('OffCW1.row', 'Y L1');
        Observer.Expect('OffCW0.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Off_OpenView()
    // CLAIM: Editable() and Enabled() of fields of field-linked parts with a where(..filter(..)) SubPageView on a Card in a group with Editable = false, after OpenView.
    var
        TP: TestPage "LT PGF View Card";
    begin
        Initialize();
        if not TryOpenCard(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        if not TryGoToCard(TP) then
            Observer.ObserveError('goto-err');
        ReadCardOff(TP);
        if not TryCloseCard(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('OffW1', 'NYNNNYYNYY');
        Observer.Expect('OffW0', 'NYNNNYYNYY');
        Observer.Expect('OffCW1', 'NYNNNYYNYY');
        Observer.Expect('OffCW0', 'NYNNNYYNYY');
        Observer.Expect('OffW1.row', 'Y L1');
        Observer.Expect('OffW0.row', 'N ');
        Observer.Expect('OffCW1.row', 'Y L1');
        Observer.Expect('OffCW0.row', 'N ');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryReadCardEnW1(var TP: TestPage "LT PGF View Card")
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
    local procedure TryRowCardEnW1(var TP: TestPage "LT PGF View Card")
    begin
        Row := L(TP.EnW1.First()) + ' ' + TP.EnW1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCardEnW0(var TP: TestPage "LT PGF View Card")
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
    local procedure TryRowCardEnW0(var TP: TestPage "LT PGF View Card")
    begin
        Row := L(TP.EnW0.First()) + ' ' + TP.EnW0."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCardEnCW1(var TP: TestPage "LT PGF View Card")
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
    local procedure TryRowCardEnCW1(var TP: TestPage "LT PGF View Card")
    begin
        Row := L(TP.EnCW1.First()) + ' ' + TP.EnCW1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCardEnCW0(var TP: TestPage "LT PGF View Card")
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
    local procedure TryRowCardEnCW0(var TP: TestPage "LT PGF View Card")
    begin
        Row := L(TP.EnCW0.First()) + ' ' + TP.EnCW0."No.".Value();
    end;

    local procedure ReadCardEn(var TP: TestPage "LT PGF View Card")
    begin
        if TryReadCardEnW1(TP) then
            Observer.Observe('EnW1', Row)
        else
            Observer.ObserveError('EnW1-err');
        if TryReadCardEnW0(TP) then
            Observer.Observe('EnW0', Row)
        else
            Observer.ObserveError('EnW0-err');
        if TryReadCardEnCW1(TP) then
            Observer.Observe('EnCW1', Row)
        else
            Observer.ObserveError('EnCW1-err');
        if TryReadCardEnCW0(TP) then
            Observer.Observe('EnCW0', Row)
        else
            Observer.ObserveError('EnCW0-err');
        if TryRowCardEnW1(TP) then
            Observer.Observe('EnW1.row', Row)
        else
            Observer.ObserveError('EnW1.row-err');
        if TryRowCardEnW0(TP) then
            Observer.Observe('EnW0.row', Row)
        else
            Observer.ObserveError('EnW0.row-err');
        if TryRowCardEnCW1(TP) then
            Observer.Observe('EnCW1.row', Row)
        else
            Observer.ObserveError('EnCW1.row-err');
        if TryRowCardEnCW0(TP) then
            Observer.Observe('EnCW0.row', Row)
        else
            Observer.ObserveError('EnCW0.row-err');
    end;

    [Test]
    procedure Card_En_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of field-linked parts with a where(..filter(..)) SubPageView on a Card in a group with Enabled = false, after OpenEdit.
    var
        TP: TestPage "LT PGF View Card";
    begin
        Initialize();
        if not TryOpenCard(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        if not TryGoToCard(TP) then
            Observer.ObserveError('goto-err');
        ReadCardEn(TP);
        if not TryCloseCard(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('EnW1', 'YNNYYNYYNN');
        Observer.Expect('EnW0', 'YNNYYNYYNN');
        Observer.Expect('EnCW1', 'YNNYYNYYNN');
        Observer.Expect('EnCW0', 'NNNYNNYYNN');
        Observer.Expect('EnW1.row', 'Y L1');
        Observer.Expect('EnW0.row', 'N ');
        Observer.Expect('EnCW1.row', 'Y L1');
        Observer.Expect('EnCW0.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_En_OpenView()
    // CLAIM: Editable() and Enabled() of fields of field-linked parts with a where(..filter(..)) SubPageView on a Card in a group with Enabled = false, after OpenView.
    var
        TP: TestPage "LT PGF View Card";
    begin
        Initialize();
        if not TryOpenCard(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        if not TryGoToCard(TP) then
            Observer.ObserveError('goto-err');
        ReadCardEn(TP);
        if not TryCloseCard(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('EnW1', 'NNNYNNYNNN');
        Observer.Expect('EnW0', 'NNNYNNYNNN');
        Observer.Expect('EnCW1', 'NNNYNNYNNN');
        Observer.Expect('EnCW0', 'NNNYNNYNNN');
        Observer.Expect('EnW1.row', 'Y L1');
        Observer.Expect('EnW0.row', 'N ');
        Observer.Expect('EnCW1.row', 'Y L1');
        Observer.Expect('EnCW0.row', 'N ');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpenDoc(var TP: TestPage "LT PGF View Doc"; Route: Text)
    begin
        case Route of
            'OpenEdit':
                TP.OpenEdit();
            'OpenView':
                TP.OpenView();
        end;
    end;

    [TryFunction]
    local procedure TryGoToDoc(var TP: TestPage "LT PGF View Doc")
    begin
        TP.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryCloseDoc(var TP: TestPage "LT PGF View Doc")
    begin
        TP.Close();
    end;

    [TryFunction]
    local procedure TryReadDocPlainW1(var TP: TestPage "LT PGF View Doc")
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
    local procedure TryRowDocPlainW1(var TP: TestPage "LT PGF View Doc")
    begin
        Row := L(TP.PlainW1.First()) + ' ' + TP.PlainW1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadDocPlainW0(var TP: TestPage "LT PGF View Doc")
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
    local procedure TryRowDocPlainW0(var TP: TestPage "LT PGF View Doc")
    begin
        Row := L(TP.PlainW0.First()) + ' ' + TP.PlainW0."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadDocPlainCW1(var TP: TestPage "LT PGF View Doc")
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
    local procedure TryRowDocPlainCW1(var TP: TestPage "LT PGF View Doc")
    begin
        Row := L(TP.PlainCW1.First()) + ' ' + TP.PlainCW1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadDocPlainCW0(var TP: TestPage "LT PGF View Doc")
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
    local procedure TryRowDocPlainCW0(var TP: TestPage "LT PGF View Doc")
    begin
        Row := L(TP.PlainCW0.First()) + ' ' + TP.PlainCW0."No.".Value();
    end;

    local procedure ReadDocPlain(var TP: TestPage "LT PGF View Doc")
    begin
        if TryReadDocPlainW1(TP) then
            Observer.Observe('PlainW1', Row)
        else
            Observer.ObserveError('PlainW1-err');
        if TryReadDocPlainW0(TP) then
            Observer.Observe('PlainW0', Row)
        else
            Observer.ObserveError('PlainW0-err');
        if TryReadDocPlainCW1(TP) then
            Observer.Observe('PlainCW1', Row)
        else
            Observer.ObserveError('PlainCW1-err');
        if TryReadDocPlainCW0(TP) then
            Observer.Observe('PlainCW0', Row)
        else
            Observer.ObserveError('PlainCW0-err');
        if TryRowDocPlainW1(TP) then
            Observer.Observe('PlainW1.row', Row)
        else
            Observer.ObserveError('PlainW1.row-err');
        if TryRowDocPlainW0(TP) then
            Observer.Observe('PlainW0.row', Row)
        else
            Observer.ObserveError('PlainW0.row-err');
        if TryRowDocPlainCW1(TP) then
            Observer.Observe('PlainCW1.row', Row)
        else
            Observer.ObserveError('PlainCW1.row-err');
        if TryRowDocPlainCW0(TP) then
            Observer.Observe('PlainCW0.row', Row)
        else
            Observer.ObserveError('PlainCW0.row-err');
    end;

    [Test]
    procedure Doc_Plain_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of field-linked parts with a where(..filter(..)) SubPageView on a Document in a group without properties, after OpenEdit.
    var
        TP: TestPage "LT PGF View Doc";
    begin
        Initialize();
        if not TryOpenDoc(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        if not TryGoToDoc(TP) then
            Observer.ObserveError('goto-err');
        ReadDocPlain(TP);
        if not TryCloseDoc(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('PlainW1', 'YYNYYYYYYY');
        Observer.Expect('PlainW0', 'YYNYYYYYYY');
        Observer.Expect('PlainCW1', 'YYNYYYYYYY');
        Observer.Expect('PlainCW0', 'NYNYNYYYYY');
        Observer.Expect('PlainW1.row', 'Y L1');
        Observer.Expect('PlainW0.row', 'N ');
        Observer.Expect('PlainCW1.row', 'Y L1');
        Observer.Expect('PlainCW0.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_Plain_OpenView()
    // CLAIM: Editable() and Enabled() of fields of field-linked parts with a where(..filter(..)) SubPageView on a Document in a group without properties, after OpenView.
    var
        TP: TestPage "LT PGF View Doc";
    begin
        Initialize();
        if not TryOpenDoc(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        if not TryGoToDoc(TP) then
            Observer.ObserveError('goto-err');
        ReadDocPlain(TP);
        if not TryCloseDoc(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('PlainW1', 'NYNYNYYNYY');
        Observer.Expect('PlainW0', 'NYNYNYYNYY');
        Observer.Expect('PlainCW1', 'NYNYNYYNYY');
        Observer.Expect('PlainCW0', 'NYNYNYYNYY');
        Observer.Expect('PlainW1.row', 'Y L1');
        Observer.Expect('PlainW0.row', 'N ');
        Observer.Expect('PlainCW1.row', 'Y L1');
        Observer.Expect('PlainCW0.row', 'N ');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryReadDocOffW1(var TP: TestPage "LT PGF View Doc")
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
    local procedure TryRowDocOffW1(var TP: TestPage "LT PGF View Doc")
    begin
        Row := L(TP.OffW1.First()) + ' ' + TP.OffW1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadDocOffW0(var TP: TestPage "LT PGF View Doc")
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
    local procedure TryRowDocOffW0(var TP: TestPage "LT PGF View Doc")
    begin
        Row := L(TP.OffW0.First()) + ' ' + TP.OffW0."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadDocOffCW1(var TP: TestPage "LT PGF View Doc")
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
    local procedure TryRowDocOffCW1(var TP: TestPage "LT PGF View Doc")
    begin
        Row := L(TP.OffCW1.First()) + ' ' + TP.OffCW1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadDocOffCW0(var TP: TestPage "LT PGF View Doc")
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
    local procedure TryRowDocOffCW0(var TP: TestPage "LT PGF View Doc")
    begin
        Row := L(TP.OffCW0.First()) + ' ' + TP.OffCW0."No.".Value();
    end;

    local procedure ReadDocOff(var TP: TestPage "LT PGF View Doc")
    begin
        if TryReadDocOffW1(TP) then
            Observer.Observe('OffW1', Row)
        else
            Observer.ObserveError('OffW1-err');
        if TryReadDocOffW0(TP) then
            Observer.Observe('OffW0', Row)
        else
            Observer.ObserveError('OffW0-err');
        if TryReadDocOffCW1(TP) then
            Observer.Observe('OffCW1', Row)
        else
            Observer.ObserveError('OffCW1-err');
        if TryReadDocOffCW0(TP) then
            Observer.Observe('OffCW0', Row)
        else
            Observer.ObserveError('OffCW0-err');
        if TryRowDocOffW1(TP) then
            Observer.Observe('OffW1.row', Row)
        else
            Observer.ObserveError('OffW1.row-err');
        if TryRowDocOffW0(TP) then
            Observer.Observe('OffW0.row', Row)
        else
            Observer.ObserveError('OffW0.row-err');
        if TryRowDocOffCW1(TP) then
            Observer.Observe('OffCW1.row', Row)
        else
            Observer.ObserveError('OffCW1.row-err');
        if TryRowDocOffCW0(TP) then
            Observer.Observe('OffCW0.row', Row)
        else
            Observer.ObserveError('OffCW0.row-err');
    end;

    [Test]
    procedure Doc_Off_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of field-linked parts with a where(..filter(..)) SubPageView on a Document in a group with Editable = false, after OpenEdit.
    var
        TP: TestPage "LT PGF View Doc";
    begin
        Initialize();
        if not TryOpenDoc(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        if not TryGoToDoc(TP) then
            Observer.ObserveError('goto-err');
        ReadDocOff(TP);
        if not TryCloseDoc(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('OffW1', 'NYNNNYYYYY');
        Observer.Expect('OffW0', 'NYNNNYYYYY');
        Observer.Expect('OffCW1', 'NYNNNYYYYY');
        Observer.Expect('OffCW0', 'NYNNNYYYYY');
        Observer.Expect('OffW1.row', 'Y L1');
        Observer.Expect('OffW0.row', 'N ');
        Observer.Expect('OffCW1.row', 'Y L1');
        Observer.Expect('OffCW0.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_Off_OpenView()
    // CLAIM: Editable() and Enabled() of fields of field-linked parts with a where(..filter(..)) SubPageView on a Document in a group with Editable = false, after OpenView.
    var
        TP: TestPage "LT PGF View Doc";
    begin
        Initialize();
        if not TryOpenDoc(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        if not TryGoToDoc(TP) then
            Observer.ObserveError('goto-err');
        ReadDocOff(TP);
        if not TryCloseDoc(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('OffW1', 'NYNNNYYNYY');
        Observer.Expect('OffW0', 'NYNNNYYNYY');
        Observer.Expect('OffCW1', 'NYNNNYYNYY');
        Observer.Expect('OffCW0', 'NYNNNYYNYY');
        Observer.Expect('OffW1.row', 'Y L1');
        Observer.Expect('OffW0.row', 'N ');
        Observer.Expect('OffCW1.row', 'Y L1');
        Observer.Expect('OffCW0.row', 'N ');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryReadDocEnW1(var TP: TestPage "LT PGF View Doc")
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
    local procedure TryRowDocEnW1(var TP: TestPage "LT PGF View Doc")
    begin
        Row := L(TP.EnW1.First()) + ' ' + TP.EnW1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadDocEnW0(var TP: TestPage "LT PGF View Doc")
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
    local procedure TryRowDocEnW0(var TP: TestPage "LT PGF View Doc")
    begin
        Row := L(TP.EnW0.First()) + ' ' + TP.EnW0."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadDocEnCW1(var TP: TestPage "LT PGF View Doc")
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
    local procedure TryRowDocEnCW1(var TP: TestPage "LT PGF View Doc")
    begin
        Row := L(TP.EnCW1.First()) + ' ' + TP.EnCW1."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadDocEnCW0(var TP: TestPage "LT PGF View Doc")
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
    local procedure TryRowDocEnCW0(var TP: TestPage "LT PGF View Doc")
    begin
        Row := L(TP.EnCW0.First()) + ' ' + TP.EnCW0."No.".Value();
    end;

    local procedure ReadDocEn(var TP: TestPage "LT PGF View Doc")
    begin
        if TryReadDocEnW1(TP) then
            Observer.Observe('EnW1', Row)
        else
            Observer.ObserveError('EnW1-err');
        if TryReadDocEnW0(TP) then
            Observer.Observe('EnW0', Row)
        else
            Observer.ObserveError('EnW0-err');
        if TryReadDocEnCW1(TP) then
            Observer.Observe('EnCW1', Row)
        else
            Observer.ObserveError('EnCW1-err');
        if TryReadDocEnCW0(TP) then
            Observer.Observe('EnCW0', Row)
        else
            Observer.ObserveError('EnCW0-err');
        if TryRowDocEnW1(TP) then
            Observer.Observe('EnW1.row', Row)
        else
            Observer.ObserveError('EnW1.row-err');
        if TryRowDocEnW0(TP) then
            Observer.Observe('EnW0.row', Row)
        else
            Observer.ObserveError('EnW0.row-err');
        if TryRowDocEnCW1(TP) then
            Observer.Observe('EnCW1.row', Row)
        else
            Observer.ObserveError('EnCW1.row-err');
        if TryRowDocEnCW0(TP) then
            Observer.Observe('EnCW0.row', Row)
        else
            Observer.ObserveError('EnCW0.row-err');
    end;

    [Test]
    procedure Doc_En_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of field-linked parts with a where(..filter(..)) SubPageView on a Document in a group with Enabled = false, after OpenEdit.
    var
        TP: TestPage "LT PGF View Doc";
    begin
        Initialize();
        if not TryOpenDoc(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        if not TryGoToDoc(TP) then
            Observer.ObserveError('goto-err');
        ReadDocEn(TP);
        if not TryCloseDoc(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('EnW1', 'YNNYYNYYNN');
        Observer.Expect('EnW0', 'YNNYYNYYNN');
        Observer.Expect('EnCW1', 'YNNYYNYYNN');
        Observer.Expect('EnCW0', 'NNNYNNYYNN');
        Observer.Expect('EnW1.row', 'Y L1');
        Observer.Expect('EnW0.row', 'N ');
        Observer.Expect('EnCW1.row', 'Y L1');
        Observer.Expect('EnCW0.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_En_OpenView()
    // CLAIM: Editable() and Enabled() of fields of field-linked parts with a where(..filter(..)) SubPageView on a Document in a group with Enabled = false, after OpenView.
    var
        TP: TestPage "LT PGF View Doc";
    begin
        Initialize();
        if not TryOpenDoc(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        if not TryGoToDoc(TP) then
            Observer.ObserveError('goto-err');
        ReadDocEn(TP);
        if not TryCloseDoc(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('EnW1', 'NNNYNNYNNN');
        Observer.Expect('EnW0', 'NNNYNNYNNN');
        Observer.Expect('EnCW1', 'NNNYNNYNNN');
        Observer.Expect('EnCW0', 'NNNYNNYNNN');
        Observer.Expect('EnW1.row', 'Y L1');
        Observer.Expect('EnW0.row', 'N ');
        Observer.Expect('EnCW1.row', 'Y L1');
        Observer.Expect('EnCW0.row', 'N ');
        Observer.Verify();
    end;

}

codeunit 81142 "LT PGF Row Tests"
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

    local procedure NoLine()
    var
        Line: Record "LT PGX Line";
    begin
        Line.DeleteAll();
    end;

    local procedure MatchLine()
    var
        Line: Record "LT PGX Line";
    begin
        Line.Get('L1');
        Line.Head := 'ZZ';
        Line.Modify();
    end;

    [TryFunction]
    local procedure TryOpenCard(var TP: TestPage "LT PGF Row Card"; Route: Text)
    var
        Head: Record "LT PGX Head";
        HostPage: Page "LT PGF Row Card";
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
    local procedure TryGoToCard(var TP: TestPage "LT PGF Row Card")
    begin
        TP.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryCloseCard(var TP: TestPage "LT PGF Row Card")
    begin
        TP.Close();
    end;

    [TryFunction]
    local procedure TryReadCardU(var TP: TestPage "LT PGF Row Card")
    begin
        Row := L(TP.U.Quantity.Editable()) +
            L(TP.U.Quantity.Enabled()) +
            L(TP.U."No.".Editable()) +
            L(TP.U.NoteField.Editable()) +
            L(TP.U.QtyTrue.Editable()) +
            L(TP.U.QtyEnTrue.Enabled()) +
            L(TP.U.Mark.Enabled()) +
            L(TP.U.Editable()) +
            L(TP.U.Enabled()) +
            L(TP.U.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCardU(var TP: TestPage "LT PGF Row Card")
    begin
        Row := L(TP.U.First()) + ' ' + TP.U."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCardUEd(var TP: TestPage "LT PGF Row Card")
    begin
        Row := L(TP.UEd.Quantity.Editable()) +
            L(TP.UEd.Quantity.Enabled()) +
            L(TP.UEd."No.".Editable()) +
            L(TP.UEd.NoteField.Editable()) +
            L(TP.UEd.QtyTrue.Editable()) +
            L(TP.UEd.QtyEnTrue.Enabled()) +
            L(TP.UEd.Mark.Enabled()) +
            L(TP.UEd.Editable()) +
            L(TP.UEd.Enabled()) +
            L(TP.UEd.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCardUEd(var TP: TestPage "LT PGF Row Card")
    begin
        Row := L(TP.UEd.First()) + ' ' + TP.UEd."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCardUEn(var TP: TestPage "LT PGF Row Card")
    begin
        Row := L(TP.UEn.Quantity.Editable()) +
            L(TP.UEn.Quantity.Enabled()) +
            L(TP.UEn."No.".Editable()) +
            L(TP.UEn.NoteField.Editable()) +
            L(TP.UEn.QtyTrue.Editable()) +
            L(TP.UEn.QtyEnTrue.Enabled()) +
            L(TP.UEn.Mark.Enabled()) +
            L(TP.UEn.Editable()) +
            L(TP.UEn.Enabled()) +
            L(TP.UEn.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCardUEn(var TP: TestPage "LT PGF Row Card")
    begin
        Row := L(TP.UEn.First()) + ' ' + TP.UEn."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCardC(var TP: TestPage "LT PGF Row Card")
    begin
        Row := L(TP.C.Quantity.Editable()) +
            L(TP.C.Quantity.Enabled()) +
            L(TP.C."No.".Editable()) +
            L(TP.C.NoteField.Editable()) +
            L(TP.C.QtyTrue.Editable()) +
            L(TP.C.QtyEnTrue.Enabled()) +
            L(TP.C.Mark.Enabled()) +
            L(TP.C.Editable()) +
            L(TP.C.Enabled()) +
            L(TP.C.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCardC(var TP: TestPage "LT PGF Row Card")
    begin
        Row := L(TP.C.First()) + ' ' + TP.C."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCardCEd(var TP: TestPage "LT PGF Row Card")
    begin
        Row := L(TP.CEd.Quantity.Editable()) +
            L(TP.CEd.Quantity.Enabled()) +
            L(TP.CEd."No.".Editable()) +
            L(TP.CEd.NoteField.Editable()) +
            L(TP.CEd.QtyTrue.Editable()) +
            L(TP.CEd.QtyEnTrue.Enabled()) +
            L(TP.CEd.Mark.Enabled()) +
            L(TP.CEd.Editable()) +
            L(TP.CEd.Enabled()) +
            L(TP.CEd.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCardCEd(var TP: TestPage "LT PGF Row Card")
    begin
        Row := L(TP.CEd.First()) + ' ' + TP.CEd."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCardCEn(var TP: TestPage "LT PGF Row Card")
    begin
        Row := L(TP.CEn.Quantity.Editable()) +
            L(TP.CEn.Quantity.Enabled()) +
            L(TP.CEn."No.".Editable()) +
            L(TP.CEn.NoteField.Editable()) +
            L(TP.CEn.QtyTrue.Editable()) +
            L(TP.CEn.QtyEnTrue.Enabled()) +
            L(TP.CEn.Mark.Enabled()) +
            L(TP.CEn.Editable()) +
            L(TP.CEn.Enabled()) +
            L(TP.CEn.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCardCEn(var TP: TestPage "LT PGF Row Card")
    begin
        Row := L(TP.CEn.First()) + ' ' + TP.CEn."No.".Value();
    end;

    local procedure ReadCardAll(var TP: TestPage "LT PGF Row Card")
    begin
        if TryReadCardU(TP) then
            Observer.Observe('U', Row)
        else
            Observer.ObserveError('U-err');
        if TryReadCardUEd(TP) then
            Observer.Observe('UEd', Row)
        else
            Observer.ObserveError('UEd-err');
        if TryReadCardUEn(TP) then
            Observer.Observe('UEn', Row)
        else
            Observer.ObserveError('UEn-err');
        if TryReadCardC(TP) then
            Observer.Observe('C', Row)
        else
            Observer.ObserveError('C-err');
        if TryReadCardCEd(TP) then
            Observer.Observe('CEd', Row)
        else
            Observer.ObserveError('CEd-err');
        if TryReadCardCEn(TP) then
            Observer.Observe('CEn', Row)
        else
            Observer.ObserveError('CEn-err');
        if TryRowCardU(TP) then
            Observer.Observe('U.row', Row)
        else
            Observer.ObserveError('U.row-err');
        if TryRowCardUEd(TP) then
            Observer.Observe('UEd.row', Row)
        else
            Observer.ObserveError('UEd.row-err');
        if TryRowCardUEn(TP) then
            Observer.Observe('UEn.row', Row)
        else
            Observer.ObserveError('UEn.row-err');
        if TryRowCardC(TP) then
            Observer.Observe('C.row', Row)
        else
            Observer.ObserveError('C.row-err');
        if TryRowCardCEd(TP) then
            Observer.Observe('CEd.row', Row)
        else
            Observer.ObserveError('CEd.row-err');
        if TryRowCardCEn(TP) then
            Observer.Observe('CEn.row', Row)
        else
            Observer.ObserveError('CEn.row-err');
    end;

    [Test]
    procedure Card_Empty_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of unlinked and const-linked CardParts, with no property, Editable = true or Enabled = true, on a Card with a source table, with no line at all, after OpenEdit.
    var
        TP: TestPage "LT PGF Row Card";
    begin
        Initialize();
        NoLine();
        if not TryOpenCard(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        if not TryGoToCard(TP) then
            Observer.ObserveError('goto-err');
        ReadCardAll(TP);
        if not TryCloseCard(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('U', 'NYNYNYYYYY');
        Observer.Expect('UEd', 'NYNYNYYYYY');
        Observer.Expect('UEn', 'NYNYNYYYYY');
        Observer.Expect('C', 'NYNYNYYYYY');
        Observer.Expect('CEd', 'NYNYNYYYYY');
        Observer.Expect('CEn', 'NYNYNYYYYY');
        Observer.Expect('U.row', 'N ');
        Observer.Expect('UEd.row', 'N ');
        Observer.Expect('UEn.row', 'N ');
        Observer.Expect('C.row', 'N ');
        Observer.Expect('CEd.row', 'N ');
        Observer.Expect('CEn.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NoMatch_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of unlinked and const-linked CardParts, with no property, Editable = true or Enabled = true, on a Card with a source table, with a line that does not match the const, after OpenEdit.
    var
        TP: TestPage "LT PGF Row Card";
    begin
        Initialize();
        if not TryOpenCard(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        if not TryGoToCard(TP) then
            Observer.ObserveError('goto-err');
        ReadCardAll(TP);
        if not TryCloseCard(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('U', 'YYNYYYYYYY');
        Observer.Expect('UEd', 'YYNYYYYYYY');
        Observer.Expect('UEn', 'YYNYYYYYYY');
        Observer.Expect('C', 'NYNYNYYYYY');
        Observer.Expect('CEd', 'NYNYNYYYYY');
        Observer.Expect('CEn', 'NYNYNYYYYY');
        Observer.Expect('U.row', 'Y L1');
        Observer.Expect('UEd.row', 'Y L1');
        Observer.Expect('UEn.row', 'Y L1');
        Observer.Expect('C.row', 'N ');
        Observer.Expect('CEd.row', 'N ');
        Observer.Expect('CEn.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Match_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of unlinked and const-linked CardParts, with no property, Editable = true or Enabled = true, on a Card with a source table, with a line that matches the const, after OpenEdit.
    var
        TP: TestPage "LT PGF Row Card";
    begin
        Initialize();
        MatchLine();
        if not TryOpenCard(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        if not TryGoToCard(TP) then
            Observer.ObserveError('goto-err');
        ReadCardAll(TP);
        if not TryCloseCard(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('U', 'YYNYYYYYYY');
        Observer.Expect('UEd', 'YYNYYYYYYY');
        Observer.Expect('UEn', 'YYNYYYYYYY');
        Observer.Expect('C', 'YYNYYYYYYY');
        Observer.Expect('CEd', 'YYNYYYYYYY');
        Observer.Expect('CEn', 'YYNYYYYYYY');
        Observer.Expect('U.row', 'Y L1');
        Observer.Expect('UEd.row', 'Y L1');
        Observer.Expect('UEn.row', 'Y L1');
        Observer.Expect('C.row', 'Y L1');
        Observer.Expect('CEd.row', 'Y L1');
        Observer.Expect('CEn.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Empty_OpenView()
    // CLAIM: Editable() and Enabled() of fields of unlinked and const-linked CardParts, with no property, Editable = true or Enabled = true, on a Card with a source table, with no line at all, after OpenView.
    var
        TP: TestPage "LT PGF Row Card";
    begin
        Initialize();
        NoLine();
        if not TryOpenCard(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        if not TryGoToCard(TP) then
            Observer.ObserveError('goto-err');
        ReadCardAll(TP);
        if not TryCloseCard(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('U', 'NYNYNYYNYY');
        Observer.Expect('UEd', 'NYNYNYYNYY');
        Observer.Expect('UEn', 'NYNYNYYNYY');
        Observer.Expect('C', 'NYNYNYYNYY');
        Observer.Expect('CEd', 'NYNYNYYNYY');
        Observer.Expect('CEn', 'NYNYNYYNYY');
        Observer.Expect('U.row', 'N ');
        Observer.Expect('UEd.row', 'N ');
        Observer.Expect('UEn.row', 'N ');
        Observer.Expect('C.row', 'N ');
        Observer.Expect('CEd.row', 'N ');
        Observer.Expect('CEn.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NoMatch_OpenView()
    // CLAIM: Editable() and Enabled() of fields of unlinked and const-linked CardParts, with no property, Editable = true or Enabled = true, on a Card with a source table, with a line that does not match the const, after OpenView.
    var
        TP: TestPage "LT PGF Row Card";
    begin
        Initialize();
        if not TryOpenCard(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        if not TryGoToCard(TP) then
            Observer.ObserveError('goto-err');
        ReadCardAll(TP);
        if not TryCloseCard(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('U', 'NYNYNYYNYY');
        Observer.Expect('UEd', 'NYNYNYYNYY');
        Observer.Expect('UEn', 'NYNYNYYNYY');
        Observer.Expect('C', 'NYNYNYYNYY');
        Observer.Expect('CEd', 'NYNYNYYNYY');
        Observer.Expect('CEn', 'NYNYNYYNYY');
        Observer.Expect('U.row', 'Y L1');
        Observer.Expect('UEd.row', 'Y L1');
        Observer.Expect('UEn.row', 'Y L1');
        Observer.Expect('C.row', 'N ');
        Observer.Expect('CEd.row', 'N ');
        Observer.Expect('CEn.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Match_OpenView()
    // CLAIM: Editable() and Enabled() of fields of unlinked and const-linked CardParts, with no property, Editable = true or Enabled = true, on a Card with a source table, with a line that matches the const, after OpenView.
    var
        TP: TestPage "LT PGF Row Card";
    begin
        Initialize();
        MatchLine();
        if not TryOpenCard(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        if not TryGoToCard(TP) then
            Observer.ObserveError('goto-err');
        ReadCardAll(TP);
        if not TryCloseCard(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('U', 'NYNYNYYNYY');
        Observer.Expect('UEd', 'NYNYNYYNYY');
        Observer.Expect('UEn', 'NYNYNYYNYY');
        Observer.Expect('C', 'NYNYNYYNYY');
        Observer.Expect('CEd', 'NYNYNYYNYY');
        Observer.Expect('CEn', 'NYNYNYYNYY');
        Observer.Expect('U.row', 'Y L1');
        Observer.Expect('UEd.row', 'Y L1');
        Observer.Expect('UEn.row', 'Y L1');
        Observer.Expect('C.row', 'Y L1');
        Observer.Expect('CEd.row', 'Y L1');
        Observer.Expect('CEn.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Empty_OpenNew()
    // CLAIM: Editable() and Enabled() of fields of unlinked and const-linked CardParts, with no property, Editable = true or Enabled = true, on a Card with a source table, with no line at all, after OpenNew.
    var
        TP: TestPage "LT PGF Row Card";
    begin
        Initialize();
        NoLine();
        if not TryOpenCard(TP, 'OpenNew') then
            Observer.ObserveError('open-err');
        ReadCardAll(TP);
        if not TryCloseCard(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('U', 'NYNYNYYYYY');
        Observer.Expect('UEd', 'NYNYNYYYYY');
        Observer.Expect('UEn', 'NYNYNYYYYY');
        Observer.Expect('C', 'NYNYNYYYYY');
        Observer.Expect('CEd', 'NYNYNYYYYY');
        Observer.Expect('CEn', 'NYNYNYYYYY');
        Observer.Expect('U.row', 'N ');
        Observer.Expect('UEd.row', 'N ');
        Observer.Expect('UEn.row', 'N ');
        Observer.Expect('C.row', 'N ');
        Observer.Expect('CEd.row', 'N ');
        Observer.Expect('CEn.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NoMatch_OpenNew()
    // CLAIM: Editable() and Enabled() of fields of unlinked and const-linked CardParts, with no property, Editable = true or Enabled = true, on a Card with a source table, with a line that does not match the const, after OpenNew.
    var
        TP: TestPage "LT PGF Row Card";
    begin
        Initialize();
        if not TryOpenCard(TP, 'OpenNew') then
            Observer.ObserveError('open-err');
        ReadCardAll(TP);
        if not TryCloseCard(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('U', 'YYNYYYYYYY');
        Observer.Expect('UEd', 'YYNYYYYYYY');
        Observer.Expect('UEn', 'YYNYYYYYYY');
        Observer.Expect('C', 'NYNYNYYYYY');
        Observer.Expect('CEd', 'NYNYNYYYYY');
        Observer.Expect('CEn', 'NYNYNYYYYY');
        Observer.Expect('U.row', 'Y L1');
        Observer.Expect('UEd.row', 'Y L1');
        Observer.Expect('UEn.row', 'Y L1');
        Observer.Expect('C.row', 'N ');
        Observer.Expect('CEd.row', 'N ');
        Observer.Expect('CEn.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Match_OpenNew()
    // CLAIM: Editable() and Enabled() of fields of unlinked and const-linked CardParts, with no property, Editable = true or Enabled = true, on a Card with a source table, with a line that matches the const, after OpenNew.
    var
        TP: TestPage "LT PGF Row Card";
    begin
        Initialize();
        MatchLine();
        if not TryOpenCard(TP, 'OpenNew') then
            Observer.ObserveError('open-err');
        ReadCardAll(TP);
        if not TryCloseCard(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('U', 'YYNYYYYYYY');
        Observer.Expect('UEd', 'YYNYYYYYYY');
        Observer.Expect('UEn', 'YYNYYYYYYY');
        Observer.Expect('C', 'YYNYYYYYYY');
        Observer.Expect('CEd', 'YYNYYYYYYY');
        Observer.Expect('CEn', 'YYNYYYYYYY');
        Observer.Expect('U.row', 'Y L1');
        Observer.Expect('UEd.row', 'Y L1');
        Observer.Expect('UEn.row', 'Y L1');
        Observer.Expect('C.row', 'Y L1');
        Observer.Expect('CEd.row', 'Y L1');
        Observer.Expect('CEn.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Empty_PageRun()
    // CLAIM: Editable() and Enabled() of fields of unlinked and const-linked CardParts, with no property, Editable = true or Enabled = true, on a Card with a source table, with no line at all, after PageRun.
    var
        TP: TestPage "LT PGF Row Card";
    begin
        Initialize();
        NoLine();
        if not TryOpenCard(TP, 'PageRun') then
            Observer.ObserveError('open-err');
        ReadCardAll(TP);
        if not TryCloseCard(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('U', 'NYNYNYYYYY');
        Observer.Expect('UEd', 'NYNYNYYYYY');
        Observer.Expect('UEn', 'NYNYNYYYYY');
        Observer.Expect('C', 'NYNYNYYYYY');
        Observer.Expect('CEd', 'NYNYNYYYYY');
        Observer.Expect('CEn', 'NYNYNYYYYY');
        Observer.Expect('U.row', 'N ');
        Observer.Expect('UEd.row', 'N ');
        Observer.Expect('UEn.row', 'N ');
        Observer.Expect('C.row', 'N ');
        Observer.Expect('CEd.row', 'N ');
        Observer.Expect('CEn.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NoMatch_PageRun()
    // CLAIM: Editable() and Enabled() of fields of unlinked and const-linked CardParts, with no property, Editable = true or Enabled = true, on a Card with a source table, with a line that does not match the const, after PageRun.
    var
        TP: TestPage "LT PGF Row Card";
    begin
        Initialize();
        if not TryOpenCard(TP, 'PageRun') then
            Observer.ObserveError('open-err');
        ReadCardAll(TP);
        if not TryCloseCard(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('U', 'YYNYYYYYYY');
        Observer.Expect('UEd', 'YYNYYYYYYY');
        Observer.Expect('UEn', 'YYNYYYYYYY');
        Observer.Expect('C', 'NYNYNYYYYY');
        Observer.Expect('CEd', 'NYNYNYYYYY');
        Observer.Expect('CEn', 'NYNYNYYYYY');
        Observer.Expect('U.row', 'Y L1');
        Observer.Expect('UEd.row', 'Y L1');
        Observer.Expect('UEn.row', 'Y L1');
        Observer.Expect('C.row', 'N ');
        Observer.Expect('CEd.row', 'N ');
        Observer.Expect('CEn.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Match_PageRun()
    // CLAIM: Editable() and Enabled() of fields of unlinked and const-linked CardParts, with no property, Editable = true or Enabled = true, on a Card with a source table, with a line that matches the const, after PageRun.
    var
        TP: TestPage "LT PGF Row Card";
    begin
        Initialize();
        MatchLine();
        if not TryOpenCard(TP, 'PageRun') then
            Observer.ObserveError('open-err');
        ReadCardAll(TP);
        if not TryCloseCard(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('U', 'YYNYYYYYYY');
        Observer.Expect('UEd', 'YYNYYYYYYY');
        Observer.Expect('UEn', 'YYNYYYYYYY');
        Observer.Expect('C', 'YYNYYYYYYY');
        Observer.Expect('CEd', 'YYNYYYYYYY');
        Observer.Expect('CEn', 'YYNYYYYYYY');
        Observer.Expect('U.row', 'Y L1');
        Observer.Expect('UEd.row', 'Y L1');
        Observer.Expect('UEn.row', 'Y L1');
        Observer.Expect('C.row', 'Y L1');
        Observer.Expect('CEd.row', 'Y L1');
        Observer.Expect('CEn.row', 'Y L1');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpenCardNS(var TP: TestPage "LT PGF Row Card NS"; Route: Text)
    begin
        case Route of
            'OpenEdit':
                TP.OpenEdit();
            'OpenView':
                TP.OpenView();
        end;
    end;

    [TryFunction]
    local procedure TryCloseCardNS(var TP: TestPage "LT PGF Row Card NS")
    begin
        TP.Close();
    end;

    [TryFunction]
    local procedure TryReadCardNSU(var TP: TestPage "LT PGF Row Card NS")
    begin
        Row := L(TP.U.Quantity.Editable()) +
            L(TP.U.Quantity.Enabled()) +
            L(TP.U."No.".Editable()) +
            L(TP.U.NoteField.Editable()) +
            L(TP.U.QtyTrue.Editable()) +
            L(TP.U.QtyEnTrue.Enabled()) +
            L(TP.U.Mark.Enabled()) +
            L(TP.U.Editable()) +
            L(TP.U.Enabled()) +
            L(TP.U.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCardNSU(var TP: TestPage "LT PGF Row Card NS")
    begin
        Row := L(TP.U.First()) + ' ' + TP.U."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCardNSUEd(var TP: TestPage "LT PGF Row Card NS")
    begin
        Row := L(TP.UEd.Quantity.Editable()) +
            L(TP.UEd.Quantity.Enabled()) +
            L(TP.UEd."No.".Editable()) +
            L(TP.UEd.NoteField.Editable()) +
            L(TP.UEd.QtyTrue.Editable()) +
            L(TP.UEd.QtyEnTrue.Enabled()) +
            L(TP.UEd.Mark.Enabled()) +
            L(TP.UEd.Editable()) +
            L(TP.UEd.Enabled()) +
            L(TP.UEd.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCardNSUEd(var TP: TestPage "LT PGF Row Card NS")
    begin
        Row := L(TP.UEd.First()) + ' ' + TP.UEd."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCardNSUEn(var TP: TestPage "LT PGF Row Card NS")
    begin
        Row := L(TP.UEn.Quantity.Editable()) +
            L(TP.UEn.Quantity.Enabled()) +
            L(TP.UEn."No.".Editable()) +
            L(TP.UEn.NoteField.Editable()) +
            L(TP.UEn.QtyTrue.Editable()) +
            L(TP.UEn.QtyEnTrue.Enabled()) +
            L(TP.UEn.Mark.Enabled()) +
            L(TP.UEn.Editable()) +
            L(TP.UEn.Enabled()) +
            L(TP.UEn.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCardNSUEn(var TP: TestPage "LT PGF Row Card NS")
    begin
        Row := L(TP.UEn.First()) + ' ' + TP.UEn."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCardNSC(var TP: TestPage "LT PGF Row Card NS")
    begin
        Row := L(TP.C.Quantity.Editable()) +
            L(TP.C.Quantity.Enabled()) +
            L(TP.C."No.".Editable()) +
            L(TP.C.NoteField.Editable()) +
            L(TP.C.QtyTrue.Editable()) +
            L(TP.C.QtyEnTrue.Enabled()) +
            L(TP.C.Mark.Enabled()) +
            L(TP.C.Editable()) +
            L(TP.C.Enabled()) +
            L(TP.C.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCardNSC(var TP: TestPage "LT PGF Row Card NS")
    begin
        Row := L(TP.C.First()) + ' ' + TP.C."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCardNSCEd(var TP: TestPage "LT PGF Row Card NS")
    begin
        Row := L(TP.CEd.Quantity.Editable()) +
            L(TP.CEd.Quantity.Enabled()) +
            L(TP.CEd."No.".Editable()) +
            L(TP.CEd.NoteField.Editable()) +
            L(TP.CEd.QtyTrue.Editable()) +
            L(TP.CEd.QtyEnTrue.Enabled()) +
            L(TP.CEd.Mark.Enabled()) +
            L(TP.CEd.Editable()) +
            L(TP.CEd.Enabled()) +
            L(TP.CEd.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCardNSCEd(var TP: TestPage "LT PGF Row Card NS")
    begin
        Row := L(TP.CEd.First()) + ' ' + TP.CEd."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadCardNSCEn(var TP: TestPage "LT PGF Row Card NS")
    begin
        Row := L(TP.CEn.Quantity.Editable()) +
            L(TP.CEn.Quantity.Enabled()) +
            L(TP.CEn."No.".Editable()) +
            L(TP.CEn.NoteField.Editable()) +
            L(TP.CEn.QtyTrue.Editable()) +
            L(TP.CEn.QtyEnTrue.Enabled()) +
            L(TP.CEn.Mark.Enabled()) +
            L(TP.CEn.Editable()) +
            L(TP.CEn.Enabled()) +
            L(TP.CEn.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowCardNSCEn(var TP: TestPage "LT PGF Row Card NS")
    begin
        Row := L(TP.CEn.First()) + ' ' + TP.CEn."No.".Value();
    end;

    local procedure ReadCardNSAll(var TP: TestPage "LT PGF Row Card NS")
    begin
        if TryReadCardNSU(TP) then
            Observer.Observe('U', Row)
        else
            Observer.ObserveError('U-err');
        if TryReadCardNSUEd(TP) then
            Observer.Observe('UEd', Row)
        else
            Observer.ObserveError('UEd-err');
        if TryReadCardNSUEn(TP) then
            Observer.Observe('UEn', Row)
        else
            Observer.ObserveError('UEn-err');
        if TryReadCardNSC(TP) then
            Observer.Observe('C', Row)
        else
            Observer.ObserveError('C-err');
        if TryReadCardNSCEd(TP) then
            Observer.Observe('CEd', Row)
        else
            Observer.ObserveError('CEd-err');
        if TryReadCardNSCEn(TP) then
            Observer.Observe('CEn', Row)
        else
            Observer.ObserveError('CEn-err');
        if TryRowCardNSU(TP) then
            Observer.Observe('U.row', Row)
        else
            Observer.ObserveError('U.row-err');
        if TryRowCardNSUEd(TP) then
            Observer.Observe('UEd.row', Row)
        else
            Observer.ObserveError('UEd.row-err');
        if TryRowCardNSUEn(TP) then
            Observer.Observe('UEn.row', Row)
        else
            Observer.ObserveError('UEn.row-err');
        if TryRowCardNSC(TP) then
            Observer.Observe('C.row', Row)
        else
            Observer.ObserveError('C.row-err');
        if TryRowCardNSCEd(TP) then
            Observer.Observe('CEd.row', Row)
        else
            Observer.ObserveError('CEd.row-err');
        if TryRowCardNSCEn(TP) then
            Observer.Observe('CEn.row', Row)
        else
            Observer.ObserveError('CEn.row-err');
    end;

    [Test]
    procedure CardNS_Empty_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of unlinked and const-linked CardParts, with no property, Editable = true or Enabled = true, on a Card without a source table, with no line at all, after OpenEdit.
    var
        TP: TestPage "LT PGF Row Card NS";
    begin
        Initialize();
        NoLine();
        if not TryOpenCardNS(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        ReadCardNSAll(TP);
        if not TryCloseCardNS(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('U', 'NYNYNYYYYY');
        Observer.Expect('UEd', 'NYNYNYYYYY');
        Observer.Expect('UEn', 'NYNYNYYYYY');
        Observer.Expect('C', 'NYNYNYYYYY');
        Observer.Expect('CEd', 'NYNYNYYYYY');
        Observer.Expect('CEn', 'NYNYNYYYYY');
        Observer.Expect('U.row', 'N ');
        Observer.Expect('UEd.row', 'N ');
        Observer.Expect('UEn.row', 'N ');
        Observer.Expect('C.row', 'N ');
        Observer.Expect('CEd.row', 'N ');
        Observer.Expect('CEn.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure CardNS_NoMatch_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of unlinked and const-linked CardParts, with no property, Editable = true or Enabled = true, on a Card without a source table, with a line that does not match the const, after OpenEdit.
    var
        TP: TestPage "LT PGF Row Card NS";
    begin
        Initialize();
        if not TryOpenCardNS(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        ReadCardNSAll(TP);
        if not TryCloseCardNS(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('U', 'YYNYYYYYYY');
        Observer.Expect('UEd', 'YYNYYYYYYY');
        Observer.Expect('UEn', 'YYNYYYYYYY');
        Observer.Expect('C', 'NYNYNYYYYY');
        Observer.Expect('CEd', 'NYNYNYYYYY');
        Observer.Expect('CEn', 'NYNYNYYYYY');
        Observer.Expect('U.row', 'Y L1');
        Observer.Expect('UEd.row', 'Y L1');
        Observer.Expect('UEn.row', 'Y L1');
        Observer.Expect('C.row', 'N ');
        Observer.Expect('CEd.row', 'N ');
        Observer.Expect('CEn.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure CardNS_Match_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of unlinked and const-linked CardParts, with no property, Editable = true or Enabled = true, on a Card without a source table, with a line that matches the const, after OpenEdit.
    var
        TP: TestPage "LT PGF Row Card NS";
    begin
        Initialize();
        MatchLine();
        if not TryOpenCardNS(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        ReadCardNSAll(TP);
        if not TryCloseCardNS(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('U', 'YYNYYYYYYY');
        Observer.Expect('UEd', 'YYNYYYYYYY');
        Observer.Expect('UEn', 'YYNYYYYYYY');
        Observer.Expect('C', 'YYNYYYYYYY');
        Observer.Expect('CEd', 'YYNYYYYYYY');
        Observer.Expect('CEn', 'YYNYYYYYYY');
        Observer.Expect('U.row', 'Y L1');
        Observer.Expect('UEd.row', 'Y L1');
        Observer.Expect('UEn.row', 'Y L1');
        Observer.Expect('C.row', 'Y L1');
        Observer.Expect('CEd.row', 'Y L1');
        Observer.Expect('CEn.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure CardNS_Empty_OpenView()
    // CLAIM: Editable() and Enabled() of fields of unlinked and const-linked CardParts, with no property, Editable = true or Enabled = true, on a Card without a source table, with no line at all, after OpenView.
    var
        TP: TestPage "LT PGF Row Card NS";
    begin
        Initialize();
        NoLine();
        if not TryOpenCardNS(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        ReadCardNSAll(TP);
        if not TryCloseCardNS(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('U', 'NYNYNYYNYY');
        Observer.Expect('UEd', 'NYNYNYYNYY');
        Observer.Expect('UEn', 'NYNYNYYNYY');
        Observer.Expect('C', 'NYNYNYYNYY');
        Observer.Expect('CEd', 'NYNYNYYNYY');
        Observer.Expect('CEn', 'NYNYNYYNYY');
        Observer.Expect('U.row', 'N ');
        Observer.Expect('UEd.row', 'N ');
        Observer.Expect('UEn.row', 'N ');
        Observer.Expect('C.row', 'N ');
        Observer.Expect('CEd.row', 'N ');
        Observer.Expect('CEn.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure CardNS_NoMatch_OpenView()
    // CLAIM: Editable() and Enabled() of fields of unlinked and const-linked CardParts, with no property, Editable = true or Enabled = true, on a Card without a source table, with a line that does not match the const, after OpenView.
    var
        TP: TestPage "LT PGF Row Card NS";
    begin
        Initialize();
        if not TryOpenCardNS(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        ReadCardNSAll(TP);
        if not TryCloseCardNS(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('U', 'YYNYYYYNYY');
        Observer.Expect('UEd', 'YYNYYYYNYY');
        Observer.Expect('UEn', 'YYNYYYYNYY');
        Observer.Expect('C', 'NYNYNYYNYY');
        Observer.Expect('CEd', 'NYNYNYYNYY');
        Observer.Expect('CEn', 'NYNYNYYNYY');
        Observer.Expect('U.row', 'Y L1');
        Observer.Expect('UEd.row', 'Y L1');
        Observer.Expect('UEn.row', 'Y L1');
        Observer.Expect('C.row', 'N ');
        Observer.Expect('CEd.row', 'N ');
        Observer.Expect('CEn.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure CardNS_Match_OpenView()
    // CLAIM: Editable() and Enabled() of fields of unlinked and const-linked CardParts, with no property, Editable = true or Enabled = true, on a Card without a source table, with a line that matches the const, after OpenView.
    var
        TP: TestPage "LT PGF Row Card NS";
    begin
        Initialize();
        MatchLine();
        if not TryOpenCardNS(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        ReadCardNSAll(TP);
        if not TryCloseCardNS(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('U', 'YYNYYYYNYY');
        Observer.Expect('UEd', 'YYNYYYYNYY');
        Observer.Expect('UEn', 'YYNYYYYNYY');
        Observer.Expect('C', 'YYNYYYYNYY');
        Observer.Expect('CEd', 'YYNYYYYNYY');
        Observer.Expect('CEn', 'YYNYYYYNYY');
        Observer.Expect('U.row', 'Y L1');
        Observer.Expect('UEd.row', 'Y L1');
        Observer.Expect('UEn.row', 'Y L1');
        Observer.Expect('C.row', 'Y L1');
        Observer.Expect('CEd.row', 'Y L1');
        Observer.Expect('CEn.row', 'Y L1');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpenDoc(var TP: TestPage "LT PGF Row Doc"; Route: Text)
    begin
        case Route of
            'OpenEdit':
                TP.OpenEdit();
            'OpenView':
                TP.OpenView();
        end;
    end;

    [TryFunction]
    local procedure TryGoToDoc(var TP: TestPage "LT PGF Row Doc")
    begin
        TP.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryCloseDoc(var TP: TestPage "LT PGF Row Doc")
    begin
        TP.Close();
    end;

    [TryFunction]
    local procedure TryReadDocU(var TP: TestPage "LT PGF Row Doc")
    begin
        Row := L(TP.U.Quantity.Editable()) +
            L(TP.U.Quantity.Enabled()) +
            L(TP.U."No.".Editable()) +
            L(TP.U.NoteField.Editable()) +
            L(TP.U.QtyTrue.Editable()) +
            L(TP.U.QtyEnTrue.Enabled()) +
            L(TP.U.Mark.Enabled()) +
            L(TP.U.Editable()) +
            L(TP.U.Enabled()) +
            L(TP.U.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDocU(var TP: TestPage "LT PGF Row Doc")
    begin
        Row := L(TP.U.First()) + ' ' + TP.U."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadDocUEd(var TP: TestPage "LT PGF Row Doc")
    begin
        Row := L(TP.UEd.Quantity.Editable()) +
            L(TP.UEd.Quantity.Enabled()) +
            L(TP.UEd."No.".Editable()) +
            L(TP.UEd.NoteField.Editable()) +
            L(TP.UEd.QtyTrue.Editable()) +
            L(TP.UEd.QtyEnTrue.Enabled()) +
            L(TP.UEd.Mark.Enabled()) +
            L(TP.UEd.Editable()) +
            L(TP.UEd.Enabled()) +
            L(TP.UEd.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDocUEd(var TP: TestPage "LT PGF Row Doc")
    begin
        Row := L(TP.UEd.First()) + ' ' + TP.UEd."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadDocUEn(var TP: TestPage "LT PGF Row Doc")
    begin
        Row := L(TP.UEn.Quantity.Editable()) +
            L(TP.UEn.Quantity.Enabled()) +
            L(TP.UEn."No.".Editable()) +
            L(TP.UEn.NoteField.Editable()) +
            L(TP.UEn.QtyTrue.Editable()) +
            L(TP.UEn.QtyEnTrue.Enabled()) +
            L(TP.UEn.Mark.Enabled()) +
            L(TP.UEn.Editable()) +
            L(TP.UEn.Enabled()) +
            L(TP.UEn.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDocUEn(var TP: TestPage "LT PGF Row Doc")
    begin
        Row := L(TP.UEn.First()) + ' ' + TP.UEn."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadDocC(var TP: TestPage "LT PGF Row Doc")
    begin
        Row := L(TP.C.Quantity.Editable()) +
            L(TP.C.Quantity.Enabled()) +
            L(TP.C."No.".Editable()) +
            L(TP.C.NoteField.Editable()) +
            L(TP.C.QtyTrue.Editable()) +
            L(TP.C.QtyEnTrue.Enabled()) +
            L(TP.C.Mark.Enabled()) +
            L(TP.C.Editable()) +
            L(TP.C.Enabled()) +
            L(TP.C.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDocC(var TP: TestPage "LT PGF Row Doc")
    begin
        Row := L(TP.C.First()) + ' ' + TP.C."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadDocCEd(var TP: TestPage "LT PGF Row Doc")
    begin
        Row := L(TP.CEd.Quantity.Editable()) +
            L(TP.CEd.Quantity.Enabled()) +
            L(TP.CEd."No.".Editable()) +
            L(TP.CEd.NoteField.Editable()) +
            L(TP.CEd.QtyTrue.Editable()) +
            L(TP.CEd.QtyEnTrue.Enabled()) +
            L(TP.CEd.Mark.Enabled()) +
            L(TP.CEd.Editable()) +
            L(TP.CEd.Enabled()) +
            L(TP.CEd.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDocCEd(var TP: TestPage "LT PGF Row Doc")
    begin
        Row := L(TP.CEd.First()) + ' ' + TP.CEd."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadDocCEn(var TP: TestPage "LT PGF Row Doc")
    begin
        Row := L(TP.CEn.Quantity.Editable()) +
            L(TP.CEn.Quantity.Enabled()) +
            L(TP.CEn."No.".Editable()) +
            L(TP.CEn.NoteField.Editable()) +
            L(TP.CEn.QtyTrue.Editable()) +
            L(TP.CEn.QtyEnTrue.Enabled()) +
            L(TP.CEn.Mark.Enabled()) +
            L(TP.CEn.Editable()) +
            L(TP.CEn.Enabled()) +
            L(TP.CEn.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDocCEn(var TP: TestPage "LT PGF Row Doc")
    begin
        Row := L(TP.CEn.First()) + ' ' + TP.CEn."No.".Value();
    end;

    local procedure ReadDocAll(var TP: TestPage "LT PGF Row Doc")
    begin
        if TryReadDocU(TP) then
            Observer.Observe('U', Row)
        else
            Observer.ObserveError('U-err');
        if TryReadDocUEd(TP) then
            Observer.Observe('UEd', Row)
        else
            Observer.ObserveError('UEd-err');
        if TryReadDocUEn(TP) then
            Observer.Observe('UEn', Row)
        else
            Observer.ObserveError('UEn-err');
        if TryReadDocC(TP) then
            Observer.Observe('C', Row)
        else
            Observer.ObserveError('C-err');
        if TryReadDocCEd(TP) then
            Observer.Observe('CEd', Row)
        else
            Observer.ObserveError('CEd-err');
        if TryReadDocCEn(TP) then
            Observer.Observe('CEn', Row)
        else
            Observer.ObserveError('CEn-err');
        if TryRowDocU(TP) then
            Observer.Observe('U.row', Row)
        else
            Observer.ObserveError('U.row-err');
        if TryRowDocUEd(TP) then
            Observer.Observe('UEd.row', Row)
        else
            Observer.ObserveError('UEd.row-err');
        if TryRowDocUEn(TP) then
            Observer.Observe('UEn.row', Row)
        else
            Observer.ObserveError('UEn.row-err');
        if TryRowDocC(TP) then
            Observer.Observe('C.row', Row)
        else
            Observer.ObserveError('C.row-err');
        if TryRowDocCEd(TP) then
            Observer.Observe('CEd.row', Row)
        else
            Observer.ObserveError('CEd.row-err');
        if TryRowDocCEn(TP) then
            Observer.Observe('CEn.row', Row)
        else
            Observer.ObserveError('CEn.row-err');
    end;

    [Test]
    procedure Doc_Empty_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of unlinked and const-linked CardParts, with no property, Editable = true or Enabled = true, on a Document with a source table, with no line at all, after OpenEdit.
    var
        TP: TestPage "LT PGF Row Doc";
    begin
        Initialize();
        NoLine();
        if not TryOpenDoc(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        if not TryGoToDoc(TP) then
            Observer.ObserveError('goto-err');
        ReadDocAll(TP);
        if not TryCloseDoc(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('U', 'NYNYNYYYYY');
        Observer.Expect('UEd', 'NYNYNYYYYY');
        Observer.Expect('UEn', 'NYNYNYYYYY');
        Observer.Expect('C', 'NYNYNYYYYY');
        Observer.Expect('CEd', 'NYNYNYYYYY');
        Observer.Expect('CEn', 'NYNYNYYYYY');
        Observer.Expect('U.row', 'N ');
        Observer.Expect('UEd.row', 'N ');
        Observer.Expect('UEn.row', 'N ');
        Observer.Expect('C.row', 'N ');
        Observer.Expect('CEd.row', 'N ');
        Observer.Expect('CEn.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_NoMatch_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of unlinked and const-linked CardParts, with no property, Editable = true or Enabled = true, on a Document with a source table, with a line that does not match the const, after OpenEdit.
    var
        TP: TestPage "LT PGF Row Doc";
    begin
        Initialize();
        if not TryOpenDoc(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        if not TryGoToDoc(TP) then
            Observer.ObserveError('goto-err');
        ReadDocAll(TP);
        if not TryCloseDoc(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('U', 'YYNYYYYYYY');
        Observer.Expect('UEd', 'YYNYYYYYYY');
        Observer.Expect('UEn', 'YYNYYYYYYY');
        Observer.Expect('C', 'NYNYNYYYYY');
        Observer.Expect('CEd', 'NYNYNYYYYY');
        Observer.Expect('CEn', 'NYNYNYYYYY');
        Observer.Expect('U.row', 'Y L1');
        Observer.Expect('UEd.row', 'Y L1');
        Observer.Expect('UEn.row', 'Y L1');
        Observer.Expect('C.row', 'N ');
        Observer.Expect('CEd.row', 'N ');
        Observer.Expect('CEn.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_Match_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of unlinked and const-linked CardParts, with no property, Editable = true or Enabled = true, on a Document with a source table, with a line that matches the const, after OpenEdit.
    var
        TP: TestPage "LT PGF Row Doc";
    begin
        Initialize();
        MatchLine();
        if not TryOpenDoc(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        if not TryGoToDoc(TP) then
            Observer.ObserveError('goto-err');
        ReadDocAll(TP);
        if not TryCloseDoc(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('U', 'YYNYYYYYYY');
        Observer.Expect('UEd', 'YYNYYYYYYY');
        Observer.Expect('UEn', 'YYNYYYYYYY');
        Observer.Expect('C', 'YYNYYYYYYY');
        Observer.Expect('CEd', 'YYNYYYYYYY');
        Observer.Expect('CEn', 'YYNYYYYYYY');
        Observer.Expect('U.row', 'Y L1');
        Observer.Expect('UEd.row', 'Y L1');
        Observer.Expect('UEn.row', 'Y L1');
        Observer.Expect('C.row', 'Y L1');
        Observer.Expect('CEd.row', 'Y L1');
        Observer.Expect('CEn.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_Empty_OpenView()
    // CLAIM: Editable() and Enabled() of fields of unlinked and const-linked CardParts, with no property, Editable = true or Enabled = true, on a Document with a source table, with no line at all, after OpenView.
    var
        TP: TestPage "LT PGF Row Doc";
    begin
        Initialize();
        NoLine();
        if not TryOpenDoc(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        if not TryGoToDoc(TP) then
            Observer.ObserveError('goto-err');
        ReadDocAll(TP);
        if not TryCloseDoc(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('U', 'NYNYNYYNYY');
        Observer.Expect('UEd', 'NYNYNYYNYY');
        Observer.Expect('UEn', 'NYNYNYYNYY');
        Observer.Expect('C', 'NYNYNYYNYY');
        Observer.Expect('CEd', 'NYNYNYYNYY');
        Observer.Expect('CEn', 'NYNYNYYNYY');
        Observer.Expect('U.row', 'N ');
        Observer.Expect('UEd.row', 'N ');
        Observer.Expect('UEn.row', 'N ');
        Observer.Expect('C.row', 'N ');
        Observer.Expect('CEd.row', 'N ');
        Observer.Expect('CEn.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_NoMatch_OpenView()
    // CLAIM: Editable() and Enabled() of fields of unlinked and const-linked CardParts, with no property, Editable = true or Enabled = true, on a Document with a source table, with a line that does not match the const, after OpenView.
    var
        TP: TestPage "LT PGF Row Doc";
    begin
        Initialize();
        if not TryOpenDoc(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        if not TryGoToDoc(TP) then
            Observer.ObserveError('goto-err');
        ReadDocAll(TP);
        if not TryCloseDoc(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('U', 'NYNYNYYNYY');
        Observer.Expect('UEd', 'NYNYNYYNYY');
        Observer.Expect('UEn', 'NYNYNYYNYY');
        Observer.Expect('C', 'NYNYNYYNYY');
        Observer.Expect('CEd', 'NYNYNYYNYY');
        Observer.Expect('CEn', 'NYNYNYYNYY');
        Observer.Expect('U.row', 'Y L1');
        Observer.Expect('UEd.row', 'Y L1');
        Observer.Expect('UEn.row', 'Y L1');
        Observer.Expect('C.row', 'N ');
        Observer.Expect('CEd.row', 'N ');
        Observer.Expect('CEn.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_Match_OpenView()
    // CLAIM: Editable() and Enabled() of fields of unlinked and const-linked CardParts, with no property, Editable = true or Enabled = true, on a Document with a source table, with a line that matches the const, after OpenView.
    var
        TP: TestPage "LT PGF Row Doc";
    begin
        Initialize();
        MatchLine();
        if not TryOpenDoc(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        if not TryGoToDoc(TP) then
            Observer.ObserveError('goto-err');
        ReadDocAll(TP);
        if not TryCloseDoc(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('U', 'NYNYNYYNYY');
        Observer.Expect('UEd', 'NYNYNYYNYY');
        Observer.Expect('UEn', 'NYNYNYYNYY');
        Observer.Expect('C', 'NYNYNYYNYY');
        Observer.Expect('CEd', 'NYNYNYYNYY');
        Observer.Expect('CEn', 'NYNYNYYNYY');
        Observer.Expect('U.row', 'Y L1');
        Observer.Expect('UEd.row', 'Y L1');
        Observer.Expect('UEn.row', 'Y L1');
        Observer.Expect('C.row', 'Y L1');
        Observer.Expect('CEd.row', 'Y L1');
        Observer.Expect('CEn.row', 'Y L1');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpenDocNS(var TP: TestPage "LT PGF Row Doc NS"; Route: Text)
    begin
        case Route of
            'OpenEdit':
                TP.OpenEdit();
            'OpenView':
                TP.OpenView();
        end;
    end;

    [TryFunction]
    local procedure TryCloseDocNS(var TP: TestPage "LT PGF Row Doc NS")
    begin
        TP.Close();
    end;

    [TryFunction]
    local procedure TryReadDocNSU(var TP: TestPage "LT PGF Row Doc NS")
    begin
        Row := L(TP.U.Quantity.Editable()) +
            L(TP.U.Quantity.Enabled()) +
            L(TP.U."No.".Editable()) +
            L(TP.U.NoteField.Editable()) +
            L(TP.U.QtyTrue.Editable()) +
            L(TP.U.QtyEnTrue.Enabled()) +
            L(TP.U.Mark.Enabled()) +
            L(TP.U.Editable()) +
            L(TP.U.Enabled()) +
            L(TP.U.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDocNSU(var TP: TestPage "LT PGF Row Doc NS")
    begin
        Row := L(TP.U.First()) + ' ' + TP.U."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadDocNSUEd(var TP: TestPage "LT PGF Row Doc NS")
    begin
        Row := L(TP.UEd.Quantity.Editable()) +
            L(TP.UEd.Quantity.Enabled()) +
            L(TP.UEd."No.".Editable()) +
            L(TP.UEd.NoteField.Editable()) +
            L(TP.UEd.QtyTrue.Editable()) +
            L(TP.UEd.QtyEnTrue.Enabled()) +
            L(TP.UEd.Mark.Enabled()) +
            L(TP.UEd.Editable()) +
            L(TP.UEd.Enabled()) +
            L(TP.UEd.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDocNSUEd(var TP: TestPage "LT PGF Row Doc NS")
    begin
        Row := L(TP.UEd.First()) + ' ' + TP.UEd."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadDocNSUEn(var TP: TestPage "LT PGF Row Doc NS")
    begin
        Row := L(TP.UEn.Quantity.Editable()) +
            L(TP.UEn.Quantity.Enabled()) +
            L(TP.UEn."No.".Editable()) +
            L(TP.UEn.NoteField.Editable()) +
            L(TP.UEn.QtyTrue.Editable()) +
            L(TP.UEn.QtyEnTrue.Enabled()) +
            L(TP.UEn.Mark.Enabled()) +
            L(TP.UEn.Editable()) +
            L(TP.UEn.Enabled()) +
            L(TP.UEn.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDocNSUEn(var TP: TestPage "LT PGF Row Doc NS")
    begin
        Row := L(TP.UEn.First()) + ' ' + TP.UEn."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadDocNSC(var TP: TestPage "LT PGF Row Doc NS")
    begin
        Row := L(TP.C.Quantity.Editable()) +
            L(TP.C.Quantity.Enabled()) +
            L(TP.C."No.".Editable()) +
            L(TP.C.NoteField.Editable()) +
            L(TP.C.QtyTrue.Editable()) +
            L(TP.C.QtyEnTrue.Enabled()) +
            L(TP.C.Mark.Enabled()) +
            L(TP.C.Editable()) +
            L(TP.C.Enabled()) +
            L(TP.C.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDocNSC(var TP: TestPage "LT PGF Row Doc NS")
    begin
        Row := L(TP.C.First()) + ' ' + TP.C."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadDocNSCEd(var TP: TestPage "LT PGF Row Doc NS")
    begin
        Row := L(TP.CEd.Quantity.Editable()) +
            L(TP.CEd.Quantity.Enabled()) +
            L(TP.CEd."No.".Editable()) +
            L(TP.CEd.NoteField.Editable()) +
            L(TP.CEd.QtyTrue.Editable()) +
            L(TP.CEd.QtyEnTrue.Enabled()) +
            L(TP.CEd.Mark.Enabled()) +
            L(TP.CEd.Editable()) +
            L(TP.CEd.Enabled()) +
            L(TP.CEd.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDocNSCEd(var TP: TestPage "LT PGF Row Doc NS")
    begin
        Row := L(TP.CEd.First()) + ' ' + TP.CEd."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadDocNSCEn(var TP: TestPage "LT PGF Row Doc NS")
    begin
        Row := L(TP.CEn.Quantity.Editable()) +
            L(TP.CEn.Quantity.Enabled()) +
            L(TP.CEn."No.".Editable()) +
            L(TP.CEn.NoteField.Editable()) +
            L(TP.CEn.QtyTrue.Editable()) +
            L(TP.CEn.QtyEnTrue.Enabled()) +
            L(TP.CEn.Mark.Enabled()) +
            L(TP.CEn.Editable()) +
            L(TP.CEn.Enabled()) +
            L(TP.CEn.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowDocNSCEn(var TP: TestPage "LT PGF Row Doc NS")
    begin
        Row := L(TP.CEn.First()) + ' ' + TP.CEn."No.".Value();
    end;

    local procedure ReadDocNSAll(var TP: TestPage "LT PGF Row Doc NS")
    begin
        if TryReadDocNSU(TP) then
            Observer.Observe('U', Row)
        else
            Observer.ObserveError('U-err');
        if TryReadDocNSUEd(TP) then
            Observer.Observe('UEd', Row)
        else
            Observer.ObserveError('UEd-err');
        if TryReadDocNSUEn(TP) then
            Observer.Observe('UEn', Row)
        else
            Observer.ObserveError('UEn-err');
        if TryReadDocNSC(TP) then
            Observer.Observe('C', Row)
        else
            Observer.ObserveError('C-err');
        if TryReadDocNSCEd(TP) then
            Observer.Observe('CEd', Row)
        else
            Observer.ObserveError('CEd-err');
        if TryReadDocNSCEn(TP) then
            Observer.Observe('CEn', Row)
        else
            Observer.ObserveError('CEn-err');
        if TryRowDocNSU(TP) then
            Observer.Observe('U.row', Row)
        else
            Observer.ObserveError('U.row-err');
        if TryRowDocNSUEd(TP) then
            Observer.Observe('UEd.row', Row)
        else
            Observer.ObserveError('UEd.row-err');
        if TryRowDocNSUEn(TP) then
            Observer.Observe('UEn.row', Row)
        else
            Observer.ObserveError('UEn.row-err');
        if TryRowDocNSC(TP) then
            Observer.Observe('C.row', Row)
        else
            Observer.ObserveError('C.row-err');
        if TryRowDocNSCEd(TP) then
            Observer.Observe('CEd.row', Row)
        else
            Observer.ObserveError('CEd.row-err');
        if TryRowDocNSCEn(TP) then
            Observer.Observe('CEn.row', Row)
        else
            Observer.ObserveError('CEn.row-err');
    end;

    [Test]
    procedure DocNS_Empty_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of unlinked and const-linked CardParts, with no property, Editable = true or Enabled = true, on a Document without a source table, with no line at all, after OpenEdit.
    var
        TP: TestPage "LT PGF Row Doc NS";
    begin
        Initialize();
        NoLine();
        if not TryOpenDocNS(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        ReadDocNSAll(TP);
        if not TryCloseDocNS(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('U', 'NYNYNYYYYY');
        Observer.Expect('UEd', 'NYNYNYYYYY');
        Observer.Expect('UEn', 'NYNYNYYYYY');
        Observer.Expect('C', 'NYNYNYYYYY');
        Observer.Expect('CEd', 'NYNYNYYYYY');
        Observer.Expect('CEn', 'NYNYNYYYYY');
        Observer.Expect('U.row', 'N ');
        Observer.Expect('UEd.row', 'N ');
        Observer.Expect('UEn.row', 'N ');
        Observer.Expect('C.row', 'N ');
        Observer.Expect('CEd.row', 'N ');
        Observer.Expect('CEn.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure DocNS_NoMatch_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of unlinked and const-linked CardParts, with no property, Editable = true or Enabled = true, on a Document without a source table, with a line that does not match the const, after OpenEdit.
    var
        TP: TestPage "LT PGF Row Doc NS";
    begin
        Initialize();
        if not TryOpenDocNS(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        ReadDocNSAll(TP);
        if not TryCloseDocNS(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('U', 'YYNYYYYYYY');
        Observer.Expect('UEd', 'YYNYYYYYYY');
        Observer.Expect('UEn', 'YYNYYYYYYY');
        Observer.Expect('C', 'NYNYNYYYYY');
        Observer.Expect('CEd', 'NYNYNYYYYY');
        Observer.Expect('CEn', 'NYNYNYYYYY');
        Observer.Expect('U.row', 'Y L1');
        Observer.Expect('UEd.row', 'Y L1');
        Observer.Expect('UEn.row', 'Y L1');
        Observer.Expect('C.row', 'N ');
        Observer.Expect('CEd.row', 'N ');
        Observer.Expect('CEn.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure DocNS_Match_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of unlinked and const-linked CardParts, with no property, Editable = true or Enabled = true, on a Document without a source table, with a line that matches the const, after OpenEdit.
    var
        TP: TestPage "LT PGF Row Doc NS";
    begin
        Initialize();
        MatchLine();
        if not TryOpenDocNS(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        ReadDocNSAll(TP);
        if not TryCloseDocNS(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('U', 'YYNYYYYYYY');
        Observer.Expect('UEd', 'YYNYYYYYYY');
        Observer.Expect('UEn', 'YYNYYYYYYY');
        Observer.Expect('C', 'YYNYYYYYYY');
        Observer.Expect('CEd', 'YYNYYYYYYY');
        Observer.Expect('CEn', 'YYNYYYYYYY');
        Observer.Expect('U.row', 'Y L1');
        Observer.Expect('UEd.row', 'Y L1');
        Observer.Expect('UEn.row', 'Y L1');
        Observer.Expect('C.row', 'Y L1');
        Observer.Expect('CEd.row', 'Y L1');
        Observer.Expect('CEn.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure DocNS_Empty_OpenView()
    // CLAIM: Editable() and Enabled() of fields of unlinked and const-linked CardParts, with no property, Editable = true or Enabled = true, on a Document without a source table, with no line at all, after OpenView.
    var
        TP: TestPage "LT PGF Row Doc NS";
    begin
        Initialize();
        NoLine();
        if not TryOpenDocNS(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        ReadDocNSAll(TP);
        if not TryCloseDocNS(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('U', 'NYNYNYYNYY');
        Observer.Expect('UEd', 'NYNYNYYNYY');
        Observer.Expect('UEn', 'NYNYNYYNYY');
        Observer.Expect('C', 'NYNYNYYNYY');
        Observer.Expect('CEd', 'NYNYNYYNYY');
        Observer.Expect('CEn', 'NYNYNYYNYY');
        Observer.Expect('U.row', 'N ');
        Observer.Expect('UEd.row', 'N ');
        Observer.Expect('UEn.row', 'N ');
        Observer.Expect('C.row', 'N ');
        Observer.Expect('CEd.row', 'N ');
        Observer.Expect('CEn.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure DocNS_NoMatch_OpenView()
    // CLAIM: Editable() and Enabled() of fields of unlinked and const-linked CardParts, with no property, Editable = true or Enabled = true, on a Document without a source table, with a line that does not match the const, after OpenView.
    var
        TP: TestPage "LT PGF Row Doc NS";
    begin
        Initialize();
        if not TryOpenDocNS(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        ReadDocNSAll(TP);
        if not TryCloseDocNS(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('U', 'YYNYYYYNYY');
        Observer.Expect('UEd', 'YYNYYYYNYY');
        Observer.Expect('UEn', 'YYNYYYYNYY');
        Observer.Expect('C', 'NYNYNYYNYY');
        Observer.Expect('CEd', 'NYNYNYYNYY');
        Observer.Expect('CEn', 'NYNYNYYNYY');
        Observer.Expect('U.row', 'Y L1');
        Observer.Expect('UEd.row', 'Y L1');
        Observer.Expect('UEn.row', 'Y L1');
        Observer.Expect('C.row', 'N ');
        Observer.Expect('CEd.row', 'N ');
        Observer.Expect('CEn.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure DocNS_Match_OpenView()
    // CLAIM: Editable() and Enabled() of fields of unlinked and const-linked CardParts, with no property, Editable = true or Enabled = true, on a Document without a source table, with a line that matches the const, after OpenView.
    var
        TP: TestPage "LT PGF Row Doc NS";
    begin
        Initialize();
        MatchLine();
        if not TryOpenDocNS(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        ReadDocNSAll(TP);
        if not TryCloseDocNS(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('U', 'YYNYYYYNYY');
        Observer.Expect('UEd', 'YYNYYYYNYY');
        Observer.Expect('UEn', 'YYNYYYYNYY');
        Observer.Expect('C', 'YYNYYYYNYY');
        Observer.Expect('CEd', 'YYNYYYYNYY');
        Observer.Expect('CEn', 'YYNYYYYNYY');
        Observer.Expect('U.row', 'Y L1');
        Observer.Expect('UEd.row', 'Y L1');
        Observer.Expect('UEn.row', 'Y L1');
        Observer.Expect('C.row', 'Y L1');
        Observer.Expect('CEd.row', 'Y L1');
        Observer.Expect('CEn.row', 'Y L1');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpenPlus(var TP: TestPage "LT PGF Row Plus"; Route: Text)
    begin
        case Route of
            'OpenEdit':
                TP.OpenEdit();
            'OpenView':
                TP.OpenView();
        end;
    end;

    [TryFunction]
    local procedure TryGoToPlus(var TP: TestPage "LT PGF Row Plus")
    begin
        TP.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryClosePlus(var TP: TestPage "LT PGF Row Plus")
    begin
        TP.Close();
    end;

    [TryFunction]
    local procedure TryReadPlusU(var TP: TestPage "LT PGF Row Plus")
    begin
        Row := L(TP.U.Quantity.Editable()) +
            L(TP.U.Quantity.Enabled()) +
            L(TP.U."No.".Editable()) +
            L(TP.U.NoteField.Editable()) +
            L(TP.U.QtyTrue.Editable()) +
            L(TP.U.QtyEnTrue.Enabled()) +
            L(TP.U.Mark.Enabled()) +
            L(TP.U.Editable()) +
            L(TP.U.Enabled()) +
            L(TP.U.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowPlusU(var TP: TestPage "LT PGF Row Plus")
    begin
        Row := L(TP.U.First()) + ' ' + TP.U."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadPlusUEd(var TP: TestPage "LT PGF Row Plus")
    begin
        Row := L(TP.UEd.Quantity.Editable()) +
            L(TP.UEd.Quantity.Enabled()) +
            L(TP.UEd."No.".Editable()) +
            L(TP.UEd.NoteField.Editable()) +
            L(TP.UEd.QtyTrue.Editable()) +
            L(TP.UEd.QtyEnTrue.Enabled()) +
            L(TP.UEd.Mark.Enabled()) +
            L(TP.UEd.Editable()) +
            L(TP.UEd.Enabled()) +
            L(TP.UEd.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowPlusUEd(var TP: TestPage "LT PGF Row Plus")
    begin
        Row := L(TP.UEd.First()) + ' ' + TP.UEd."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadPlusUEn(var TP: TestPage "LT PGF Row Plus")
    begin
        Row := L(TP.UEn.Quantity.Editable()) +
            L(TP.UEn.Quantity.Enabled()) +
            L(TP.UEn."No.".Editable()) +
            L(TP.UEn.NoteField.Editable()) +
            L(TP.UEn.QtyTrue.Editable()) +
            L(TP.UEn.QtyEnTrue.Enabled()) +
            L(TP.UEn.Mark.Enabled()) +
            L(TP.UEn.Editable()) +
            L(TP.UEn.Enabled()) +
            L(TP.UEn.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowPlusUEn(var TP: TestPage "LT PGF Row Plus")
    begin
        Row := L(TP.UEn.First()) + ' ' + TP.UEn."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadPlusC(var TP: TestPage "LT PGF Row Plus")
    begin
        Row := L(TP.C.Quantity.Editable()) +
            L(TP.C.Quantity.Enabled()) +
            L(TP.C."No.".Editable()) +
            L(TP.C.NoteField.Editable()) +
            L(TP.C.QtyTrue.Editable()) +
            L(TP.C.QtyEnTrue.Enabled()) +
            L(TP.C.Mark.Enabled()) +
            L(TP.C.Editable()) +
            L(TP.C.Enabled()) +
            L(TP.C.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowPlusC(var TP: TestPage "LT PGF Row Plus")
    begin
        Row := L(TP.C.First()) + ' ' + TP.C."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadPlusCEd(var TP: TestPage "LT PGF Row Plus")
    begin
        Row := L(TP.CEd.Quantity.Editable()) +
            L(TP.CEd.Quantity.Enabled()) +
            L(TP.CEd."No.".Editable()) +
            L(TP.CEd.NoteField.Editable()) +
            L(TP.CEd.QtyTrue.Editable()) +
            L(TP.CEd.QtyEnTrue.Enabled()) +
            L(TP.CEd.Mark.Enabled()) +
            L(TP.CEd.Editable()) +
            L(TP.CEd.Enabled()) +
            L(TP.CEd.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowPlusCEd(var TP: TestPage "LT PGF Row Plus")
    begin
        Row := L(TP.CEd.First()) + ' ' + TP.CEd."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadPlusCEn(var TP: TestPage "LT PGF Row Plus")
    begin
        Row := L(TP.CEn.Quantity.Editable()) +
            L(TP.CEn.Quantity.Enabled()) +
            L(TP.CEn."No.".Editable()) +
            L(TP.CEn.NoteField.Editable()) +
            L(TP.CEn.QtyTrue.Editable()) +
            L(TP.CEn.QtyEnTrue.Enabled()) +
            L(TP.CEn.Mark.Enabled()) +
            L(TP.CEn.Editable()) +
            L(TP.CEn.Enabled()) +
            L(TP.CEn.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowPlusCEn(var TP: TestPage "LT PGF Row Plus")
    begin
        Row := L(TP.CEn.First()) + ' ' + TP.CEn."No.".Value();
    end;

    local procedure ReadPlusAll(var TP: TestPage "LT PGF Row Plus")
    begin
        if TryReadPlusU(TP) then
            Observer.Observe('U', Row)
        else
            Observer.ObserveError('U-err');
        if TryReadPlusUEd(TP) then
            Observer.Observe('UEd', Row)
        else
            Observer.ObserveError('UEd-err');
        if TryReadPlusUEn(TP) then
            Observer.Observe('UEn', Row)
        else
            Observer.ObserveError('UEn-err');
        if TryReadPlusC(TP) then
            Observer.Observe('C', Row)
        else
            Observer.ObserveError('C-err');
        if TryReadPlusCEd(TP) then
            Observer.Observe('CEd', Row)
        else
            Observer.ObserveError('CEd-err');
        if TryReadPlusCEn(TP) then
            Observer.Observe('CEn', Row)
        else
            Observer.ObserveError('CEn-err');
        if TryRowPlusU(TP) then
            Observer.Observe('U.row', Row)
        else
            Observer.ObserveError('U.row-err');
        if TryRowPlusUEd(TP) then
            Observer.Observe('UEd.row', Row)
        else
            Observer.ObserveError('UEd.row-err');
        if TryRowPlusUEn(TP) then
            Observer.Observe('UEn.row', Row)
        else
            Observer.ObserveError('UEn.row-err');
        if TryRowPlusC(TP) then
            Observer.Observe('C.row', Row)
        else
            Observer.ObserveError('C.row-err');
        if TryRowPlusCEd(TP) then
            Observer.Observe('CEd.row', Row)
        else
            Observer.ObserveError('CEd.row-err');
        if TryRowPlusCEn(TP) then
            Observer.Observe('CEn.row', Row)
        else
            Observer.ObserveError('CEn.row-err');
    end;

    [Test]
    procedure Plus_Empty_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of unlinked and const-linked CardParts, with no property, Editable = true or Enabled = true, on a ListPlus with a source table, with no line at all, after OpenEdit.
    var
        TP: TestPage "LT PGF Row Plus";
    begin
        Initialize();
        NoLine();
        if not TryOpenPlus(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        if not TryGoToPlus(TP) then
            Observer.ObserveError('goto-err');
        ReadPlusAll(TP);
        if not TryClosePlus(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('U', 'NYNYNYYYYY');
        Observer.Expect('UEd', 'NYNYNYYYYY');
        Observer.Expect('UEn', 'NYNYNYYYYY');
        Observer.Expect('C', 'NYNYNYYYYY');
        Observer.Expect('CEd', 'NYNYNYYYYY');
        Observer.Expect('CEn', 'NYNYNYYYYY');
        Observer.Expect('U.row', 'N ');
        Observer.Expect('UEd.row', 'N ');
        Observer.Expect('UEn.row', 'N ');
        Observer.Expect('C.row', 'N ');
        Observer.Expect('CEd.row', 'N ');
        Observer.Expect('CEn.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Plus_NoMatch_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of unlinked and const-linked CardParts, with no property, Editable = true or Enabled = true, on a ListPlus with a source table, with a line that does not match the const, after OpenEdit.
    var
        TP: TestPage "LT PGF Row Plus";
    begin
        Initialize();
        if not TryOpenPlus(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        if not TryGoToPlus(TP) then
            Observer.ObserveError('goto-err');
        ReadPlusAll(TP);
        if not TryClosePlus(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('U', 'YYNYYYYYYY');
        Observer.Expect('UEd', 'YYNYYYYYYY');
        Observer.Expect('UEn', 'YYNYYYYYYY');
        Observer.Expect('C', 'NYNYNYYYYY');
        Observer.Expect('CEd', 'NYNYNYYYYY');
        Observer.Expect('CEn', 'NYNYNYYYYY');
        Observer.Expect('U.row', 'Y L1');
        Observer.Expect('UEd.row', 'Y L1');
        Observer.Expect('UEn.row', 'Y L1');
        Observer.Expect('C.row', 'N ');
        Observer.Expect('CEd.row', 'N ');
        Observer.Expect('CEn.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Plus_Match_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of unlinked and const-linked CardParts, with no property, Editable = true or Enabled = true, on a ListPlus with a source table, with a line that matches the const, after OpenEdit.
    var
        TP: TestPage "LT PGF Row Plus";
    begin
        Initialize();
        MatchLine();
        if not TryOpenPlus(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        if not TryGoToPlus(TP) then
            Observer.ObserveError('goto-err');
        ReadPlusAll(TP);
        if not TryClosePlus(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('U', 'YYNYYYYYYY');
        Observer.Expect('UEd', 'YYNYYYYYYY');
        Observer.Expect('UEn', 'YYNYYYYYYY');
        Observer.Expect('C', 'YYNYYYYYYY');
        Observer.Expect('CEd', 'YYNYYYYYYY');
        Observer.Expect('CEn', 'YYNYYYYYYY');
        Observer.Expect('U.row', 'Y L1');
        Observer.Expect('UEd.row', 'Y L1');
        Observer.Expect('UEn.row', 'Y L1');
        Observer.Expect('C.row', 'Y L1');
        Observer.Expect('CEd.row', 'Y L1');
        Observer.Expect('CEn.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure Plus_Empty_OpenView()
    // CLAIM: Editable() and Enabled() of fields of unlinked and const-linked CardParts, with no property, Editable = true or Enabled = true, on a ListPlus with a source table, with no line at all, after OpenView.
    var
        TP: TestPage "LT PGF Row Plus";
    begin
        Initialize();
        NoLine();
        if not TryOpenPlus(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        if not TryGoToPlus(TP) then
            Observer.ObserveError('goto-err');
        ReadPlusAll(TP);
        if not TryClosePlus(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('U', 'NYNYNYYNYY');
        Observer.Expect('UEd', 'NYNYNYYNYY');
        Observer.Expect('UEn', 'NYNYNYYNYY');
        Observer.Expect('C', 'NYNYNYYNYY');
        Observer.Expect('CEd', 'NYNYNYYNYY');
        Observer.Expect('CEn', 'NYNYNYYNYY');
        Observer.Expect('U.row', 'N ');
        Observer.Expect('UEd.row', 'N ');
        Observer.Expect('UEn.row', 'N ');
        Observer.Expect('C.row', 'N ');
        Observer.Expect('CEd.row', 'N ');
        Observer.Expect('CEn.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Plus_NoMatch_OpenView()
    // CLAIM: Editable() and Enabled() of fields of unlinked and const-linked CardParts, with no property, Editable = true or Enabled = true, on a ListPlus with a source table, with a line that does not match the const, after OpenView.
    var
        TP: TestPage "LT PGF Row Plus";
    begin
        Initialize();
        if not TryOpenPlus(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        if not TryGoToPlus(TP) then
            Observer.ObserveError('goto-err');
        ReadPlusAll(TP);
        if not TryClosePlus(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('U', 'NYNYNYYNYY');
        Observer.Expect('UEd', 'NYNYNYYNYY');
        Observer.Expect('UEn', 'NYNYNYYNYY');
        Observer.Expect('C', 'NYNYNYYNYY');
        Observer.Expect('CEd', 'NYNYNYYNYY');
        Observer.Expect('CEn', 'NYNYNYYNYY');
        Observer.Expect('U.row', 'Y L1');
        Observer.Expect('UEd.row', 'Y L1');
        Observer.Expect('UEn.row', 'Y L1');
        Observer.Expect('C.row', 'N ');
        Observer.Expect('CEd.row', 'N ');
        Observer.Expect('CEn.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure Plus_Match_OpenView()
    // CLAIM: Editable() and Enabled() of fields of unlinked and const-linked CardParts, with no property, Editable = true or Enabled = true, on a ListPlus with a source table, with a line that matches the const, after OpenView.
    var
        TP: TestPage "LT PGF Row Plus";
    begin
        Initialize();
        MatchLine();
        if not TryOpenPlus(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        if not TryGoToPlus(TP) then
            Observer.ObserveError('goto-err');
        ReadPlusAll(TP);
        if not TryClosePlus(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('U', 'NYNYNYYNYY');
        Observer.Expect('UEd', 'NYNYNYYNYY');
        Observer.Expect('UEn', 'NYNYNYYNYY');
        Observer.Expect('C', 'NYNYNYYNYY');
        Observer.Expect('CEd', 'NYNYNYYNYY');
        Observer.Expect('CEn', 'NYNYNYYNYY');
        Observer.Expect('U.row', 'Y L1');
        Observer.Expect('UEd.row', 'Y L1');
        Observer.Expect('UEn.row', 'Y L1');
        Observer.Expect('C.row', 'Y L1');
        Observer.Expect('CEd.row', 'Y L1');
        Observer.Expect('CEn.row', 'Y L1');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpenPlusNS(var TP: TestPage "LT PGF Row Plus NS"; Route: Text)
    begin
        case Route of
            'OpenEdit':
                TP.OpenEdit();
            'OpenView':
                TP.OpenView();
        end;
    end;

    [TryFunction]
    local procedure TryClosePlusNS(var TP: TestPage "LT PGF Row Plus NS")
    begin
        TP.Close();
    end;

    [TryFunction]
    local procedure TryReadPlusNSU(var TP: TestPage "LT PGF Row Plus NS")
    begin
        Row := L(TP.U.Quantity.Editable()) +
            L(TP.U.Quantity.Enabled()) +
            L(TP.U."No.".Editable()) +
            L(TP.U.NoteField.Editable()) +
            L(TP.U.QtyTrue.Editable()) +
            L(TP.U.QtyEnTrue.Enabled()) +
            L(TP.U.Mark.Enabled()) +
            L(TP.U.Editable()) +
            L(TP.U.Enabled()) +
            L(TP.U.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowPlusNSU(var TP: TestPage "LT PGF Row Plus NS")
    begin
        Row := L(TP.U.First()) + ' ' + TP.U."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadPlusNSUEd(var TP: TestPage "LT PGF Row Plus NS")
    begin
        Row := L(TP.UEd.Quantity.Editable()) +
            L(TP.UEd.Quantity.Enabled()) +
            L(TP.UEd."No.".Editable()) +
            L(TP.UEd.NoteField.Editable()) +
            L(TP.UEd.QtyTrue.Editable()) +
            L(TP.UEd.QtyEnTrue.Enabled()) +
            L(TP.UEd.Mark.Enabled()) +
            L(TP.UEd.Editable()) +
            L(TP.UEd.Enabled()) +
            L(TP.UEd.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowPlusNSUEd(var TP: TestPage "LT PGF Row Plus NS")
    begin
        Row := L(TP.UEd.First()) + ' ' + TP.UEd."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadPlusNSUEn(var TP: TestPage "LT PGF Row Plus NS")
    begin
        Row := L(TP.UEn.Quantity.Editable()) +
            L(TP.UEn.Quantity.Enabled()) +
            L(TP.UEn."No.".Editable()) +
            L(TP.UEn.NoteField.Editable()) +
            L(TP.UEn.QtyTrue.Editable()) +
            L(TP.UEn.QtyEnTrue.Enabled()) +
            L(TP.UEn.Mark.Enabled()) +
            L(TP.UEn.Editable()) +
            L(TP.UEn.Enabled()) +
            L(TP.UEn.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowPlusNSUEn(var TP: TestPage "LT PGF Row Plus NS")
    begin
        Row := L(TP.UEn.First()) + ' ' + TP.UEn."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadPlusNSC(var TP: TestPage "LT PGF Row Plus NS")
    begin
        Row := L(TP.C.Quantity.Editable()) +
            L(TP.C.Quantity.Enabled()) +
            L(TP.C."No.".Editable()) +
            L(TP.C.NoteField.Editable()) +
            L(TP.C.QtyTrue.Editable()) +
            L(TP.C.QtyEnTrue.Enabled()) +
            L(TP.C.Mark.Enabled()) +
            L(TP.C.Editable()) +
            L(TP.C.Enabled()) +
            L(TP.C.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowPlusNSC(var TP: TestPage "LT PGF Row Plus NS")
    begin
        Row := L(TP.C.First()) + ' ' + TP.C."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadPlusNSCEd(var TP: TestPage "LT PGF Row Plus NS")
    begin
        Row := L(TP.CEd.Quantity.Editable()) +
            L(TP.CEd.Quantity.Enabled()) +
            L(TP.CEd."No.".Editable()) +
            L(TP.CEd.NoteField.Editable()) +
            L(TP.CEd.QtyTrue.Editable()) +
            L(TP.CEd.QtyEnTrue.Enabled()) +
            L(TP.CEd.Mark.Enabled()) +
            L(TP.CEd.Editable()) +
            L(TP.CEd.Enabled()) +
            L(TP.CEd.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowPlusNSCEd(var TP: TestPage "LT PGF Row Plus NS")
    begin
        Row := L(TP.CEd.First()) + ' ' + TP.CEd."No.".Value();
    end;

    [TryFunction]
    local procedure TryReadPlusNSCEn(var TP: TestPage "LT PGF Row Plus NS")
    begin
        Row := L(TP.CEn.Quantity.Editable()) +
            L(TP.CEn.Quantity.Enabled()) +
            L(TP.CEn."No.".Editable()) +
            L(TP.CEn.NoteField.Editable()) +
            L(TP.CEn.QtyTrue.Editable()) +
            L(TP.CEn.QtyEnTrue.Enabled()) +
            L(TP.CEn.Mark.Enabled()) +
            L(TP.CEn.Editable()) +
            L(TP.CEn.Enabled()) +
            L(TP.CEn.NoteField.Enabled());
    end;

    [TryFunction]
    local procedure TryRowPlusNSCEn(var TP: TestPage "LT PGF Row Plus NS")
    begin
        Row := L(TP.CEn.First()) + ' ' + TP.CEn."No.".Value();
    end;

    local procedure ReadPlusNSAll(var TP: TestPage "LT PGF Row Plus NS")
    begin
        if TryReadPlusNSU(TP) then
            Observer.Observe('U', Row)
        else
            Observer.ObserveError('U-err');
        if TryReadPlusNSUEd(TP) then
            Observer.Observe('UEd', Row)
        else
            Observer.ObserveError('UEd-err');
        if TryReadPlusNSUEn(TP) then
            Observer.Observe('UEn', Row)
        else
            Observer.ObserveError('UEn-err');
        if TryReadPlusNSC(TP) then
            Observer.Observe('C', Row)
        else
            Observer.ObserveError('C-err');
        if TryReadPlusNSCEd(TP) then
            Observer.Observe('CEd', Row)
        else
            Observer.ObserveError('CEd-err');
        if TryReadPlusNSCEn(TP) then
            Observer.Observe('CEn', Row)
        else
            Observer.ObserveError('CEn-err');
        if TryRowPlusNSU(TP) then
            Observer.Observe('U.row', Row)
        else
            Observer.ObserveError('U.row-err');
        if TryRowPlusNSUEd(TP) then
            Observer.Observe('UEd.row', Row)
        else
            Observer.ObserveError('UEd.row-err');
        if TryRowPlusNSUEn(TP) then
            Observer.Observe('UEn.row', Row)
        else
            Observer.ObserveError('UEn.row-err');
        if TryRowPlusNSC(TP) then
            Observer.Observe('C.row', Row)
        else
            Observer.ObserveError('C.row-err');
        if TryRowPlusNSCEd(TP) then
            Observer.Observe('CEd.row', Row)
        else
            Observer.ObserveError('CEd.row-err');
        if TryRowPlusNSCEn(TP) then
            Observer.Observe('CEn.row', Row)
        else
            Observer.ObserveError('CEn.row-err');
    end;

    [Test]
    procedure PlusNS_Empty_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of unlinked and const-linked CardParts, with no property, Editable = true or Enabled = true, on a ListPlus without a source table, with no line at all, after OpenEdit.
    var
        TP: TestPage "LT PGF Row Plus NS";
    begin
        Initialize();
        NoLine();
        if not TryOpenPlusNS(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        ReadPlusNSAll(TP);
        if not TryClosePlusNS(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('U', 'NYNYNYYYYY');
        Observer.Expect('UEd', 'NYNYNYYYYY');
        Observer.Expect('UEn', 'NYNYNYYYYY');
        Observer.Expect('C', 'NYNYNYYYYY');
        Observer.Expect('CEd', 'NYNYNYYYYY');
        Observer.Expect('CEn', 'NYNYNYYYYY');
        Observer.Expect('U.row', 'N ');
        Observer.Expect('UEd.row', 'N ');
        Observer.Expect('UEn.row', 'N ');
        Observer.Expect('C.row', 'N ');
        Observer.Expect('CEd.row', 'N ');
        Observer.Expect('CEn.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure PlusNS_NoMatch_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of unlinked and const-linked CardParts, with no property, Editable = true or Enabled = true, on a ListPlus without a source table, with a line that does not match the const, after OpenEdit.
    var
        TP: TestPage "LT PGF Row Plus NS";
    begin
        Initialize();
        if not TryOpenPlusNS(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        ReadPlusNSAll(TP);
        if not TryClosePlusNS(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('U', 'YYNYYYYYYY');
        Observer.Expect('UEd', 'YYNYYYYYYY');
        Observer.Expect('UEn', 'YYNYYYYYYY');
        Observer.Expect('C', 'NYNYNYYYYY');
        Observer.Expect('CEd', 'NYNYNYYYYY');
        Observer.Expect('CEn', 'NYNYNYYYYY');
        Observer.Expect('U.row', 'Y L1');
        Observer.Expect('UEd.row', 'Y L1');
        Observer.Expect('UEn.row', 'Y L1');
        Observer.Expect('C.row', 'N ');
        Observer.Expect('CEd.row', 'N ');
        Observer.Expect('CEn.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure PlusNS_Match_OpenEdit()
    // CLAIM: Editable() and Enabled() of fields of unlinked and const-linked CardParts, with no property, Editable = true or Enabled = true, on a ListPlus without a source table, with a line that matches the const, after OpenEdit.
    var
        TP: TestPage "LT PGF Row Plus NS";
    begin
        Initialize();
        MatchLine();
        if not TryOpenPlusNS(TP, 'OpenEdit') then
            Observer.ObserveError('open-err');
        ReadPlusNSAll(TP);
        if not TryClosePlusNS(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('U', 'YYNYYYYYYY');
        Observer.Expect('UEd', 'YYNYYYYYYY');
        Observer.Expect('UEn', 'YYNYYYYYYY');
        Observer.Expect('C', 'YYNYYYYYYY');
        Observer.Expect('CEd', 'YYNYYYYYYY');
        Observer.Expect('CEn', 'YYNYYYYYYY');
        Observer.Expect('U.row', 'Y L1');
        Observer.Expect('UEd.row', 'Y L1');
        Observer.Expect('UEn.row', 'Y L1');
        Observer.Expect('C.row', 'Y L1');
        Observer.Expect('CEd.row', 'Y L1');
        Observer.Expect('CEn.row', 'Y L1');
        Observer.Verify();
    end;

    [Test]
    procedure PlusNS_Empty_OpenView()
    // CLAIM: Editable() and Enabled() of fields of unlinked and const-linked CardParts, with no property, Editable = true or Enabled = true, on a ListPlus without a source table, with no line at all, after OpenView.
    var
        TP: TestPage "LT PGF Row Plus NS";
    begin
        Initialize();
        NoLine();
        if not TryOpenPlusNS(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        ReadPlusNSAll(TP);
        if not TryClosePlusNS(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('U', 'NYNYNYYNYY');
        Observer.Expect('UEd', 'NYNYNYYNYY');
        Observer.Expect('UEn', 'NYNYNYYNYY');
        Observer.Expect('C', 'NYNYNYYNYY');
        Observer.Expect('CEd', 'NYNYNYYNYY');
        Observer.Expect('CEn', 'NYNYNYYNYY');
        Observer.Expect('U.row', 'N ');
        Observer.Expect('UEd.row', 'N ');
        Observer.Expect('UEn.row', 'N ');
        Observer.Expect('C.row', 'N ');
        Observer.Expect('CEd.row', 'N ');
        Observer.Expect('CEn.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure PlusNS_NoMatch_OpenView()
    // CLAIM: Editable() and Enabled() of fields of unlinked and const-linked CardParts, with no property, Editable = true or Enabled = true, on a ListPlus without a source table, with a line that does not match the const, after OpenView.
    var
        TP: TestPage "LT PGF Row Plus NS";
    begin
        Initialize();
        if not TryOpenPlusNS(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        ReadPlusNSAll(TP);
        if not TryClosePlusNS(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('U', 'YYNYYYYNYY');
        Observer.Expect('UEd', 'YYNYYYYNYY');
        Observer.Expect('UEn', 'YYNYYYYNYY');
        Observer.Expect('C', 'NYNYNYYNYY');
        Observer.Expect('CEd', 'NYNYNYYNYY');
        Observer.Expect('CEn', 'NYNYNYYNYY');
        Observer.Expect('U.row', 'Y L1');
        Observer.Expect('UEd.row', 'Y L1');
        Observer.Expect('UEn.row', 'Y L1');
        Observer.Expect('C.row', 'N ');
        Observer.Expect('CEd.row', 'N ');
        Observer.Expect('CEn.row', 'N ');
        Observer.Verify();
    end;

    [Test]
    procedure PlusNS_Match_OpenView()
    // CLAIM: Editable() and Enabled() of fields of unlinked and const-linked CardParts, with no property, Editable = true or Enabled = true, on a ListPlus without a source table, with a line that matches the const, after OpenView.
    var
        TP: TestPage "LT PGF Row Plus NS";
    begin
        Initialize();
        MatchLine();
        if not TryOpenPlusNS(TP, 'OpenView') then
            Observer.ObserveError('open-err');
        ReadPlusNSAll(TP);
        if not TryClosePlusNS(TP) then
            Observer.ObserveError('close-err');
        Observer.Expect('U', 'YYNYYYYNYY');
        Observer.Expect('UEd', 'YYNYYYYNYY');
        Observer.Expect('UEn', 'YYNYYYYNYY');
        Observer.Expect('C', 'YYNYYYYNYY');
        Observer.Expect('CEd', 'YYNYYYYNYY');
        Observer.Expect('CEn', 'YYNYYYYNYY');
        Observer.Expect('U.row', 'Y L1');
        Observer.Expect('UEd.row', 'Y L1');
        Observer.Expect('UEn.row', 'Y L1');
        Observer.Expect('C.row', 'Y L1');
        Observer.Expect('CEd.row', 'Y L1');
        Observer.Expect('CEn.row', 'Y L1');
        Observer.Verify();
    end;

}
