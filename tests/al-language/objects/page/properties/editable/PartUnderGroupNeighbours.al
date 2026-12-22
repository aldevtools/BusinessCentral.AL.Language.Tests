// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-editable-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 80474 and 80475, pages 80474 to 80479, page extension 80474,
//   test codeunit 80480
// local object: the host's groups around its part controls, their properties, the part controls' own properties, the
//   part page's fields and type, the host's page type and route, the rows and a page extension are what the tests measure.
// Probe (al-runner issue 10745, the item from 10734): corpus pages/parts/PartUnderGroupState.al measured that a group of
//   the host with Editable = false makes Editable() of every field of a part inside it read No, and Enabled = false the
//   same for Enabled(), on three hosts opened with OpenEdit, and that every part field reads No under OpenView on a Card
//   with a source table. This file varies the facts that file keeps fixed, one at a time:
//     the fields: a page-variable field (NoteField), a field with its own Editable = true (QtyTrue), a field with its own
//       Enabled = true (QtyEnTrue);
//     the groups: Editable = false around a group with Editable = true (OffInnerOn) and the reverse (OnOuterOff), a part
//       control with its own Editable = true inside a group with Editable = false (OffCtlTrue), its own Enabled = true
//       inside a group with Enabled = false (EnOffCtlTrue), a CardPart on the Card (OffCardPart, EnOffCardPart), a part
//       outside any group (Plain0, the control);
//     the rows: the host on no row, the parts on no row; the route: OpenView (control), OpenNew, Page.Run;
//     the host: a Card without a source table opened with OpenView, a ListPlus, and parts a page extension adds into the
//       host's group (ExtInOff) and inside a group of its own (ExtGrpOff).
//   Each read writes per part control its name and one letter per value (Y or N), each part in its own TryFunction (an
//   error is observed as <part>-err): <Quantity Editable()><Quantity Enabled()><"No." Editable()><NoteField Editable()>
//   <QtyTrue Editable()><QtyEnTrue Enabled()><Mark Enabled()><TestPart Editable()><TestPart Enabled()>. "No." says
//   Editable = false itself; Mark is an action of the part page without properties.
// Result (BC 27.5, 28.5 and 29.0 the same, observe run 49028200335; no read raised): a group of the host with
//   Editable = false makes Editable() of every field of a part control inside it read No: a field of the part's record, a
//   page variable, a field with its own Editable = true; through a group with Editable = true inside it or around it, behind
//   a part control with its own Editable = true, on a ListPart and a CardPart, after OpenEdit, OpenView, OpenNew and
//   Page.Run, with the host or the parts on no row, on a Card with and without a source table and on a ListPlus, and for a
//   part a page extension adds into that group or inside a group with Editable = false of its own. A group with
//   Enabled = false makes Enabled() of a field of the part read No the same way (a field with its own Enabled = true too,
//   and behind a part control with its own Enabled = true), and TestPart.Enabled(); it leaves Editable() as it was. Neither group
//   changes Enabled() of the part's action (Mark reads Yes everywhere), and TestPart.Editable() does not follow the group
//   (Yes after OpenEdit, OpenNew and Page.Run, No after OpenView). Outside a group with Editable = false the fields read as elsewhere: after
//   OpenView on the Card with a source table its record fields and the field with its own Editable = true read No and the
//   page variable Yes; on the Card without a source table they read Yes; a CardPart that shows no row reads its record
//   fields and the field with its own Editable = true No.
// Not measured: a group with an Editable or Enabled expression (corpus pages/parts/PartUnderGroupState.al measures it on
//   the Card after OpenEdit); RunModal and a Document or List host; a part control with an Editable expression; a part
//   page whose own group says Editable = false; an event subscriber; reads after the host moves to another row.
// BC versions: 27, 28, 29

table 80474 "LT PGX Line"
{
    Caption = 'LT PGX Line';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20])
        {
            Caption = 'No.';
        }
        field(2; Quantity; Decimal)
        {
            Caption = 'Quantity';
        }
        field(3; Head; Code[10])
        {
            Caption = 'Head';
        }
    }

    keys
    {
        key(PK; "No.")
        {
            Clustered = true;
        }
    }
}

table 80475 "LT PGX Head"
{
    Caption = 'LT PGX Head';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10])
        {
            Caption = 'No.';
        }
    }

    keys
    {
        key(PK; "No.")
        {
            Clustered = true;
        }
    }
}

// The ListPart. Its fields: own Editable = false, none, a page variable, own Editable = true, own Enabled = true.
page 80474 "LT PGX Lines"
{
    ApplicationArea = All;
    Caption = 'LT PGX Lines';
    PageType = ListPart;
    SourceTable = "LT PGX Line";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field(Quantity; Rec.Quantity)
                {
                    ApplicationArea = All;
                }
                field(NoteField; Note)
                {
                    ApplicationArea = All;
                    Caption = 'Note';
                }
                field(QtyTrue; Rec.Quantity)
                {
                    ApplicationArea = All;
                    Caption = 'Quantity (Editable)';
                    Editable = true;
                }
                field(QtyEnTrue; Rec.Quantity)
                {
                    ApplicationArea = All;
                    Caption = 'Quantity (Enabled)';
                    Enabled = true;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Mark)
            {
                ApplicationArea = All;
                Caption = 'Mark';

                trigger OnAction()
                begin
                end;
            }
        }
    }

    var
        Note: Text[30];
}

// The CardPart. Its fields: own Editable = false, none, a page variable, own Editable = true, own Enabled = true.
page 80475 "LT PGX Line Card"
{
    ApplicationArea = All;
    Caption = 'LT PGX Line Card';
    PageType = CardPart;
    SourceTable = "LT PGX Line";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.")
            {
                ApplicationArea = All;
                Editable = false;
            }
            field(Quantity; Rec.Quantity)
            {
                ApplicationArea = All;
            }
            field(NoteField; Note)
            {
                ApplicationArea = All;
                Caption = 'Note';
            }
            field(QtyTrue; Rec.Quantity)
            {
                ApplicationArea = All;
                Caption = 'Quantity (Editable)';
                Editable = true;
            }
            field(QtyEnTrue; Rec.Quantity)
            {
                ApplicationArea = All;
                Caption = 'Quantity (Enabled)';
                Enabled = true;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Mark)
            {
                ApplicationArea = All;
                Caption = 'Mark';

                trigger OnAction()
                begin
                end;
            }
        }
    }

    var
        Note: Text[30];
}

// A Card with a source table and linked parts: one part control per group shape.
page 80476 "LT PGX Card"
{
    ApplicationArea = All;
    Caption = 'LT PGX Card';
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
            part(Plain0; "LT PGX Lines")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
            group(GrpOff)
            {
                Editable = false;
                part(Off; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                }
            }
            group(GrpEnOff)
            {
                Enabled = false;
                part(EnOff; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                }
            }
            group(GrpOffOuter)
            {
                Editable = false;
                group(GrpOnInner)
                {
                    Editable = true;
                    part(OffInnerOn; "LT PGX Lines")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = field("No.");
                    }
                }
            }
            group(GrpOnOuter)
            {
                Editable = true;
                group(GrpOffInner)
                {
                    Editable = false;
                    part(OnOuterOff; "LT PGX Lines")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = field("No.");
                    }
                }
            }
            group(GrpOffCtl)
            {
                Editable = false;
                part(OffCtlTrue; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    Editable = true;
                }
            }
            group(GrpEnOffCtl)
            {
                Enabled = false;
                part(EnOffCtlTrue; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                    Enabled = true;
                }
            }
            group(GrpOffCard)
            {
                Editable = false;
                part(OffCardPart; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                }
            }
            group(GrpEnOffCard)
            {
                Enabled = false;
                part(EnOffCardPart; "LT PGX Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                }
            }
        }
    }
}

// A Card without a source table with unlinked ListParts.
page 80477 "LT PGX Card NoSrc"
{
    ApplicationArea = All;
    Caption = 'LT PGX Card NoSrc';
    PageType = Card;

    layout
    {
        area(Content)
        {
            part(Plain0; "LT PGX Lines")
            {
                ApplicationArea = All;
            }
            group(GrpOff)
            {
                Editable = false;
                part(Off; "LT PGX Lines")
                {
                    ApplicationArea = All;
                }
            }
            group(GrpEnOff)
            {
                Enabled = false;
                part(EnOff; "LT PGX Lines")
                {
                    ApplicationArea = All;
                }
            }
        }
    }
}

// A ListPlus with a source table and linked ListParts.
page 80478 "LT PGX ListPlus"
{
    ApplicationArea = All;
    Caption = 'LT PGX ListPlus';
    PageType = ListPlus;
    SourceTable = "LT PGX Head";

    layout
    {
        area(Content)
        {
            repeater(Heads)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
            }
            part(Plain0; "LT PGX Lines")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
            group(GrpOff)
            {
                Editable = false;
                part(Off; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                }
            }
            group(GrpEnOff)
            {
                Enabled = false;
                part(EnOff; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                }
            }
        }
    }
}

// A Card with a source table that the page extension below adds parts to.
page 80479 "LT PGX Card Ext"
{
    ApplicationArea = All;
    Caption = 'LT PGX Card Ext';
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
            part(Plain0; "LT PGX Lines")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
            group(GrpOff)
            {
                Editable = false;
                part(Off; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                }
            }
            group(GrpEnOff)
            {
                Enabled = false;
                part(EnOff; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                }
            }
        }
    }
}

// Adds a part into the host's group with Editable = false, and a group with Editable = false of its own around another.
pageextension 80474 "LT PGX Card Ext Parts" extends "LT PGX Card Ext"
{
    layout
    {
        addlast(GrpOff)
        {
            part(ExtInOff; "LT PGX Lines")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
        }
        addlast(Content)
        {
            group(ExtGrp)
            {
                Editable = false;
                part(ExtGrpOff; "LT PGX Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                }
            }
        }
    }
}

codeunit 80480 "LT PGX Group Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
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
    local procedure TryCardPlain0(var TP: TestPage "LT PGX Card")
    begin
        Row := L(TP.Plain0.Quantity.Editable()) +
            L(TP.Plain0.Quantity.Enabled()) +
            L(TP.Plain0."No.".Editable()) +
            L(TP.Plain0.NoteField.Editable()) +
            L(TP.Plain0.QtyTrue.Editable()) +
            L(TP.Plain0.QtyEnTrue.Enabled()) +
            L(TP.Plain0.Mark.Enabled()) +
            L(TP.Plain0.Editable()) +
            L(TP.Plain0.Enabled());
    end;

    [TryFunction]
    local procedure TryCardOff(var TP: TestPage "LT PGX Card")
    begin
        Row := L(TP.Off.Quantity.Editable()) +
            L(TP.Off.Quantity.Enabled()) +
            L(TP.Off."No.".Editable()) +
            L(TP.Off.NoteField.Editable()) +
            L(TP.Off.QtyTrue.Editable()) +
            L(TP.Off.QtyEnTrue.Enabled()) +
            L(TP.Off.Mark.Enabled()) +
            L(TP.Off.Editable()) +
            L(TP.Off.Enabled());
    end;

    [TryFunction]
    local procedure TryCardEnOff(var TP: TestPage "LT PGX Card")
    begin
        Row := L(TP.EnOff.Quantity.Editable()) +
            L(TP.EnOff.Quantity.Enabled()) +
            L(TP.EnOff."No.".Editable()) +
            L(TP.EnOff.NoteField.Editable()) +
            L(TP.EnOff.QtyTrue.Editable()) +
            L(TP.EnOff.QtyEnTrue.Enabled()) +
            L(TP.EnOff.Mark.Enabled()) +
            L(TP.EnOff.Editable()) +
            L(TP.EnOff.Enabled());
    end;

    [TryFunction]
    local procedure TryCardOffInnerOn(var TP: TestPage "LT PGX Card")
    begin
        Row := L(TP.OffInnerOn.Quantity.Editable()) +
            L(TP.OffInnerOn.Quantity.Enabled()) +
            L(TP.OffInnerOn."No.".Editable()) +
            L(TP.OffInnerOn.NoteField.Editable()) +
            L(TP.OffInnerOn.QtyTrue.Editable()) +
            L(TP.OffInnerOn.QtyEnTrue.Enabled()) +
            L(TP.OffInnerOn.Mark.Enabled()) +
            L(TP.OffInnerOn.Editable()) +
            L(TP.OffInnerOn.Enabled());
    end;

    [TryFunction]
    local procedure TryCardOnOuterOff(var TP: TestPage "LT PGX Card")
    begin
        Row := L(TP.OnOuterOff.Quantity.Editable()) +
            L(TP.OnOuterOff.Quantity.Enabled()) +
            L(TP.OnOuterOff."No.".Editable()) +
            L(TP.OnOuterOff.NoteField.Editable()) +
            L(TP.OnOuterOff.QtyTrue.Editable()) +
            L(TP.OnOuterOff.QtyEnTrue.Enabled()) +
            L(TP.OnOuterOff.Mark.Enabled()) +
            L(TP.OnOuterOff.Editable()) +
            L(TP.OnOuterOff.Enabled());
    end;

    [TryFunction]
    local procedure TryCardOffCtlTrue(var TP: TestPage "LT PGX Card")
    begin
        Row := L(TP.OffCtlTrue.Quantity.Editable()) +
            L(TP.OffCtlTrue.Quantity.Enabled()) +
            L(TP.OffCtlTrue."No.".Editable()) +
            L(TP.OffCtlTrue.NoteField.Editable()) +
            L(TP.OffCtlTrue.QtyTrue.Editable()) +
            L(TP.OffCtlTrue.QtyEnTrue.Enabled()) +
            L(TP.OffCtlTrue.Mark.Enabled()) +
            L(TP.OffCtlTrue.Editable()) +
            L(TP.OffCtlTrue.Enabled());
    end;

    [TryFunction]
    local procedure TryCardEnOffCtlTrue(var TP: TestPage "LT PGX Card")
    begin
        Row := L(TP.EnOffCtlTrue.Quantity.Editable()) +
            L(TP.EnOffCtlTrue.Quantity.Enabled()) +
            L(TP.EnOffCtlTrue."No.".Editable()) +
            L(TP.EnOffCtlTrue.NoteField.Editable()) +
            L(TP.EnOffCtlTrue.QtyTrue.Editable()) +
            L(TP.EnOffCtlTrue.QtyEnTrue.Enabled()) +
            L(TP.EnOffCtlTrue.Mark.Enabled()) +
            L(TP.EnOffCtlTrue.Editable()) +
            L(TP.EnOffCtlTrue.Enabled());
    end;

    [TryFunction]
    local procedure TryCardOffCardPart(var TP: TestPage "LT PGX Card")
    begin
        Row := L(TP.OffCardPart.Quantity.Editable()) +
            L(TP.OffCardPart.Quantity.Enabled()) +
            L(TP.OffCardPart."No.".Editable()) +
            L(TP.OffCardPart.NoteField.Editable()) +
            L(TP.OffCardPart.QtyTrue.Editable()) +
            L(TP.OffCardPart.QtyEnTrue.Enabled()) +
            L(TP.OffCardPart.Mark.Enabled()) +
            L(TP.OffCardPart.Editable()) +
            L(TP.OffCardPart.Enabled());
    end;

    [TryFunction]
    local procedure TryCardEnOffCardPart(var TP: TestPage "LT PGX Card")
    begin
        Row := L(TP.EnOffCardPart.Quantity.Editable()) +
            L(TP.EnOffCardPart.Quantity.Enabled()) +
            L(TP.EnOffCardPart."No.".Editable()) +
            L(TP.EnOffCardPart.NoteField.Editable()) +
            L(TP.EnOffCardPart.QtyTrue.Editable()) +
            L(TP.EnOffCardPart.QtyEnTrue.Enabled()) +
            L(TP.EnOffCardPart.Mark.Enabled()) +
            L(TP.EnOffCardPart.Editable()) +
            L(TP.EnOffCardPart.Enabled());
    end;

    [TryFunction]
    local procedure TryCloseCard(var TP: TestPage "LT PGX Card")
    begin
        TP.Close();
    end;

    local procedure ReadCard(var Observer: Codeunit "Probe Observer"; var TP: TestPage "LT PGX Card")
    begin
        if TryCardPlain0(TP) then
            Observer.Observe('Plain0', Row)
        else
            Observer.ObserveError('Plain0-err');
        if TryCardOff(TP) then
            Observer.Observe('Off', Row)
        else
            Observer.ObserveError('Off-err');
        if TryCardEnOff(TP) then
            Observer.Observe('EnOff', Row)
        else
            Observer.ObserveError('EnOff-err');
        if TryCardOffInnerOn(TP) then
            Observer.Observe('OffInnerOn', Row)
        else
            Observer.ObserveError('OffInnerOn-err');
        if TryCardOnOuterOff(TP) then
            Observer.Observe('OnOuterOff', Row)
        else
            Observer.ObserveError('OnOuterOff-err');
        if TryCardOffCtlTrue(TP) then
            Observer.Observe('OffCtlTrue', Row)
        else
            Observer.ObserveError('OffCtlTrue-err');
        if TryCardEnOffCtlTrue(TP) then
            Observer.Observe('EnOffCtlTrue', Row)
        else
            Observer.ObserveError('EnOffCtlTrue-err');
        if TryCardOffCardPart(TP) then
            Observer.Observe('OffCardPart', Row)
        else
            Observer.ObserveError('OffCardPart-err');
        if TryCardEnOffCardPart(TP) then
            Observer.Observe('EnOffCardPart', Row)
        else
            Observer.ObserveError('EnOffCardPart-err');
        if not TryCloseCard(TP) then
            Observer.ObserveError('close-err');
    end;

    [TryFunction]
    local procedure TryCardNoSrcPlain0(var TP: TestPage "LT PGX Card NoSrc")
    begin
        Row := L(TP.Plain0.Quantity.Editable()) +
            L(TP.Plain0.Quantity.Enabled()) +
            L(TP.Plain0."No.".Editable()) +
            L(TP.Plain0.NoteField.Editable()) +
            L(TP.Plain0.QtyTrue.Editable()) +
            L(TP.Plain0.QtyEnTrue.Enabled()) +
            L(TP.Plain0.Mark.Enabled()) +
            L(TP.Plain0.Editable()) +
            L(TP.Plain0.Enabled());
    end;

    [TryFunction]
    local procedure TryCardNoSrcOff(var TP: TestPage "LT PGX Card NoSrc")
    begin
        Row := L(TP.Off.Quantity.Editable()) +
            L(TP.Off.Quantity.Enabled()) +
            L(TP.Off."No.".Editable()) +
            L(TP.Off.NoteField.Editable()) +
            L(TP.Off.QtyTrue.Editable()) +
            L(TP.Off.QtyEnTrue.Enabled()) +
            L(TP.Off.Mark.Enabled()) +
            L(TP.Off.Editable()) +
            L(TP.Off.Enabled());
    end;

    [TryFunction]
    local procedure TryCardNoSrcEnOff(var TP: TestPage "LT PGX Card NoSrc")
    begin
        Row := L(TP.EnOff.Quantity.Editable()) +
            L(TP.EnOff.Quantity.Enabled()) +
            L(TP.EnOff."No.".Editable()) +
            L(TP.EnOff.NoteField.Editable()) +
            L(TP.EnOff.QtyTrue.Editable()) +
            L(TP.EnOff.QtyEnTrue.Enabled()) +
            L(TP.EnOff.Mark.Enabled()) +
            L(TP.EnOff.Editable()) +
            L(TP.EnOff.Enabled());
    end;

    [TryFunction]
    local procedure TryCloseCardNoSrc(var TP: TestPage "LT PGX Card NoSrc")
    begin
        TP.Close();
    end;

    local procedure ReadCardNoSrc(var Observer: Codeunit "Probe Observer"; var TP: TestPage "LT PGX Card NoSrc")
    begin
        if TryCardNoSrcPlain0(TP) then
            Observer.Observe('Plain0', Row)
        else
            Observer.ObserveError('Plain0-err');
        if TryCardNoSrcOff(TP) then
            Observer.Observe('Off', Row)
        else
            Observer.ObserveError('Off-err');
        if TryCardNoSrcEnOff(TP) then
            Observer.Observe('EnOff', Row)
        else
            Observer.ObserveError('EnOff-err');
        if not TryCloseCardNoSrc(TP) then
            Observer.ObserveError('close-err');
    end;

    [TryFunction]
    local procedure TryListPlusPlain0(var TP: TestPage "LT PGX ListPlus")
    begin
        Row := L(TP.Plain0.Quantity.Editable()) +
            L(TP.Plain0.Quantity.Enabled()) +
            L(TP.Plain0."No.".Editable()) +
            L(TP.Plain0.NoteField.Editable()) +
            L(TP.Plain0.QtyTrue.Editable()) +
            L(TP.Plain0.QtyEnTrue.Enabled()) +
            L(TP.Plain0.Mark.Enabled()) +
            L(TP.Plain0.Editable()) +
            L(TP.Plain0.Enabled());
    end;

    [TryFunction]
    local procedure TryListPlusOff(var TP: TestPage "LT PGX ListPlus")
    begin
        Row := L(TP.Off.Quantity.Editable()) +
            L(TP.Off.Quantity.Enabled()) +
            L(TP.Off."No.".Editable()) +
            L(TP.Off.NoteField.Editable()) +
            L(TP.Off.QtyTrue.Editable()) +
            L(TP.Off.QtyEnTrue.Enabled()) +
            L(TP.Off.Mark.Enabled()) +
            L(TP.Off.Editable()) +
            L(TP.Off.Enabled());
    end;

    [TryFunction]
    local procedure TryListPlusEnOff(var TP: TestPage "LT PGX ListPlus")
    begin
        Row := L(TP.EnOff.Quantity.Editable()) +
            L(TP.EnOff.Quantity.Enabled()) +
            L(TP.EnOff."No.".Editable()) +
            L(TP.EnOff.NoteField.Editable()) +
            L(TP.EnOff.QtyTrue.Editable()) +
            L(TP.EnOff.QtyEnTrue.Enabled()) +
            L(TP.EnOff.Mark.Enabled()) +
            L(TP.EnOff.Editable()) +
            L(TP.EnOff.Enabled());
    end;

    [TryFunction]
    local procedure TryCloseListPlus(var TP: TestPage "LT PGX ListPlus")
    begin
        TP.Close();
    end;

    local procedure ReadListPlus(var Observer: Codeunit "Probe Observer"; var TP: TestPage "LT PGX ListPlus")
    begin
        if TryListPlusPlain0(TP) then
            Observer.Observe('Plain0', Row)
        else
            Observer.ObserveError('Plain0-err');
        if TryListPlusOff(TP) then
            Observer.Observe('Off', Row)
        else
            Observer.ObserveError('Off-err');
        if TryListPlusEnOff(TP) then
            Observer.Observe('EnOff', Row)
        else
            Observer.ObserveError('EnOff-err');
        if not TryCloseListPlus(TP) then
            Observer.ObserveError('close-err');
    end;

    [TryFunction]
    local procedure TryCardExtPlain0(var TP: TestPage "LT PGX Card Ext")
    begin
        Row := L(TP.Plain0.Quantity.Editable()) +
            L(TP.Plain0.Quantity.Enabled()) +
            L(TP.Plain0."No.".Editable()) +
            L(TP.Plain0.NoteField.Editable()) +
            L(TP.Plain0.QtyTrue.Editable()) +
            L(TP.Plain0.QtyEnTrue.Enabled()) +
            L(TP.Plain0.Mark.Enabled()) +
            L(TP.Plain0.Editable()) +
            L(TP.Plain0.Enabled());
    end;

    [TryFunction]
    local procedure TryCardExtOff(var TP: TestPage "LT PGX Card Ext")
    begin
        Row := L(TP.Off.Quantity.Editable()) +
            L(TP.Off.Quantity.Enabled()) +
            L(TP.Off."No.".Editable()) +
            L(TP.Off.NoteField.Editable()) +
            L(TP.Off.QtyTrue.Editable()) +
            L(TP.Off.QtyEnTrue.Enabled()) +
            L(TP.Off.Mark.Enabled()) +
            L(TP.Off.Editable()) +
            L(TP.Off.Enabled());
    end;

    [TryFunction]
    local procedure TryCardExtEnOff(var TP: TestPage "LT PGX Card Ext")
    begin
        Row := L(TP.EnOff.Quantity.Editable()) +
            L(TP.EnOff.Quantity.Enabled()) +
            L(TP.EnOff."No.".Editable()) +
            L(TP.EnOff.NoteField.Editable()) +
            L(TP.EnOff.QtyTrue.Editable()) +
            L(TP.EnOff.QtyEnTrue.Enabled()) +
            L(TP.EnOff.Mark.Enabled()) +
            L(TP.EnOff.Editable()) +
            L(TP.EnOff.Enabled());
    end;

    [TryFunction]
    local procedure TryCardExtExtInOff(var TP: TestPage "LT PGX Card Ext")
    begin
        Row := L(TP.ExtInOff.Quantity.Editable()) +
            L(TP.ExtInOff.Quantity.Enabled()) +
            L(TP.ExtInOff."No.".Editable()) +
            L(TP.ExtInOff.NoteField.Editable()) +
            L(TP.ExtInOff.QtyTrue.Editable()) +
            L(TP.ExtInOff.QtyEnTrue.Enabled()) +
            L(TP.ExtInOff.Mark.Enabled()) +
            L(TP.ExtInOff.Editable()) +
            L(TP.ExtInOff.Enabled());
    end;

    [TryFunction]
    local procedure TryCardExtExtGrpOff(var TP: TestPage "LT PGX Card Ext")
    begin
        Row := L(TP.ExtGrpOff.Quantity.Editable()) +
            L(TP.ExtGrpOff.Quantity.Enabled()) +
            L(TP.ExtGrpOff."No.".Editable()) +
            L(TP.ExtGrpOff.NoteField.Editable()) +
            L(TP.ExtGrpOff.QtyTrue.Editable()) +
            L(TP.ExtGrpOff.QtyEnTrue.Enabled()) +
            L(TP.ExtGrpOff.Mark.Enabled()) +
            L(TP.ExtGrpOff.Editable()) +
            L(TP.ExtGrpOff.Enabled());
    end;

    [TryFunction]
    local procedure TryCloseCardExt(var TP: TestPage "LT PGX Card Ext")
    begin
        TP.Close();
    end;

    local procedure ReadCardExt(var Observer: Codeunit "Probe Observer"; var TP: TestPage "LT PGX Card Ext")
    begin
        if TryCardExtPlain0(TP) then
            Observer.Observe('Plain0', Row)
        else
            Observer.ObserveError('Plain0-err');
        if TryCardExtOff(TP) then
            Observer.Observe('Off', Row)
        else
            Observer.ObserveError('Off-err');
        if TryCardExtEnOff(TP) then
            Observer.Observe('EnOff', Row)
        else
            Observer.ObserveError('EnOff-err');
        if TryCardExtExtInOff(TP) then
            Observer.Observe('ExtInOff', Row)
        else
            Observer.ObserveError('ExtInOff-err');
        if TryCardExtExtGrpOff(TP) then
            Observer.Observe('ExtGrpOff', Row)
        else
            Observer.ObserveError('ExtGrpOff-err');
        if not TryCloseCardExt(TP) then
            Observer.ObserveError('close-err');
    end;

    // The Card opened with OpenEdit on the row with a line: every group shape.
    [Test]
    procedure Card_Edit()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PGX Card";
    begin
        Initialize();
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadCard(Observer, TP);
        Observer.Expect('Plain0', 'YYNYYYYYY');
        Observer.Expect('Off', 'NYNNNYYYY');
        Observer.Expect('EnOff', 'YNNYYNYYN');
        Observer.Expect('OffInnerOn', 'NYNNNYYYY');
        Observer.Expect('OnOuterOff', 'NYNNNYYYY');
        Observer.Expect('OffCtlTrue', 'NYNNNYYYY');
        Observer.Expect('EnOffCtlTrue', 'YNNYYNYYN');
        Observer.Expect('OffCardPart', 'NYNNNYYYY');
        Observer.Expect('EnOffCardPart', 'YNNYYNYYN');
        Observer.Verify();
    end;

    // The same opened with OpenView (control).
    [Test]
    procedure Card_View()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PGX Card";
    begin
        Initialize();
        TP.OpenView();
        TP.GoToKey('H1');
        ReadCard(Observer, TP);
        Observer.Expect('Plain0', 'NYNYNYYNY');
        Observer.Expect('Off', 'NYNNNYYNY');
        Observer.Expect('EnOff', 'NNNYNNYNN');
        Observer.Expect('OffInnerOn', 'NYNNNYYNY');
        Observer.Expect('OnOuterOff', 'NYNNNYYNY');
        Observer.Expect('OffCtlTrue', 'NYNNNYYNY');
        Observer.Expect('EnOffCtlTrue', 'NNNYNNYNN');
        Observer.Expect('OffCardPart', 'NYNNNYYNY');
        Observer.Expect('EnOffCardPart', 'NNNYNNYNN');
        Observer.Verify();
    end;

    // The Card opened on no row.
    [Test]
    procedure Card_HostOnNoRow()
    var
        Observer: Codeunit "Probe Observer";
        Head: Record "LT PGX Head";
        TP: TestPage "LT PGX Card";
    begin
        Initialize();
        Head.DeleteAll();
        TP.OpenEdit();
        ReadCard(Observer, TP);
        Observer.Expect('Plain0', 'YYNYYYYYY');
        Observer.Expect('Off', 'NYNNNYYYY');
        Observer.Expect('EnOff', 'YNNYYNYYN');
        Observer.Expect('OffInnerOn', 'NYNNNYYYY');
        Observer.Expect('OnOuterOff', 'NYNNNYYYY');
        Observer.Expect('OffCtlTrue', 'NYNNNYYYY');
        Observer.Expect('EnOffCtlTrue', 'YNNYYNYYN');
        Observer.Expect('OffCardPart', 'NYNNNYYYY');
        Observer.Expect('EnOffCardPart', 'NNNYNNYYN');
        Observer.Verify();
    end;

    // The Card on a row, no rows in the line table: every part on no row.
    [Test]
    procedure Card_PartsOnNoRow()
    var
        Observer: Codeunit "Probe Observer";
        Line: Record "LT PGX Line";
        TP: TestPage "LT PGX Card";
    begin
        Initialize();
        Line.DeleteAll();
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadCard(Observer, TP);
        Observer.Expect('Plain0', 'YYNYYYYYY');
        Observer.Expect('Off', 'NYNNNYYYY');
        Observer.Expect('EnOff', 'YNNYYNYYN');
        Observer.Expect('OffInnerOn', 'NYNNNYYYY');
        Observer.Expect('OnOuterOff', 'NYNNNYYYY');
        Observer.Expect('OffCtlTrue', 'NYNNNYYYY');
        Observer.Expect('EnOffCtlTrue', 'YNNYYNYYN');
        Observer.Expect('OffCardPart', 'NYNNNYYYY');
        Observer.Expect('EnOffCardPart', 'NNNYNNYYN');
        Observer.Verify();
    end;

    // The Card opened with OpenNew.
    [Test]
    procedure Card_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PGX Card";
    begin
        Initialize();
        TP.OpenNew();
        ReadCard(Observer, TP);
        Observer.Expect('Plain0', 'YYNYYYYYY');
        Observer.Expect('Off', 'NYNNNYYYY');
        Observer.Expect('EnOff', 'YNNYYNYYN');
        Observer.Expect('OffInnerOn', 'NYNNNYYYY');
        Observer.Expect('OnOuterOff', 'NYNNNYYYY');
        Observer.Expect('OffCtlTrue', 'NYNNNYYYY');
        Observer.Expect('EnOffCtlTrue', 'YNNYYNYYN');
        Observer.Expect('OffCardPart', 'NYNNNYYYY');
        Observer.Expect('EnOffCardPart', 'NNNYNNYYN');
        Observer.Verify();
    end;

    // The Card run by Page.Run.
    [Test]
    procedure Card_PageRun()
    var
        Observer: Codeunit "Probe Observer";
        Head: Record "LT PGX Head";
        CardPage: Page "LT PGX Card";
        TP: TestPage "LT PGX Card";
    begin
        Initialize();
        Head.Get('H1');
        TP.Trap();
        CardPage.SetRecord(Head);
        CardPage.Run();
        ReadCard(Observer, TP);
        Observer.Expect('Plain0', 'YYNYYYYYY');
        Observer.Expect('Off', 'NYNNNYYYY');
        Observer.Expect('EnOff', 'YNNYYNYYN');
        Observer.Expect('OffInnerOn', 'NYNNNYYYY');
        Observer.Expect('OnOuterOff', 'NYNNNYYYY');
        Observer.Expect('OffCtlTrue', 'NYNNNYYYY');
        Observer.Expect('EnOffCtlTrue', 'YNNYYNYYN');
        Observer.Expect('OffCardPart', 'NYNNNYYYY');
        Observer.Expect('EnOffCardPart', 'YNNYYNYYN');
        Observer.Verify();
    end;

    // The Card without a source table opened with OpenView.
    [Test]
    procedure NoSrc_View()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PGX Card NoSrc";
    begin
        Initialize();
        TP.OpenView();
        ReadCardNoSrc(Observer, TP);
        Observer.Expect('Plain0', 'YYNYYYYNY');
        Observer.Expect('Off', 'NYNNNYYNY');
        Observer.Expect('EnOff', 'YNNYYNYNN');
        Observer.Verify();
    end;

    // The same opened with OpenEdit (control, corpus PR 2163 NoSrc_Edit).
    [Test]
    procedure NoSrc_Edit()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PGX Card NoSrc";
    begin
        Initialize();
        TP.OpenEdit();
        ReadCardNoSrc(Observer, TP);
        Observer.Expect('Plain0', 'YYNYYYYYY');
        Observer.Expect('Off', 'NYNNNYYYY');
        Observer.Expect('EnOff', 'YNNYYNYYN');
        Observer.Verify();
    end;

    // The ListPlus opened with OpenEdit.
    [Test]
    procedure ListPlus_Edit()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PGX ListPlus";
    begin
        Initialize();
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadListPlus(Observer, TP);
        Observer.Expect('Plain0', 'YYNYYYYYY');
        Observer.Expect('Off', 'NYNNNYYYY');
        Observer.Expect('EnOff', 'YNNYYNYYN');
        Observer.Verify();
    end;

    // The Card with parts a page extension adds: one into the host's group with Editable = false, one inside a group with Editable = false of its own.
    [Test]
    procedure CardExt_Edit()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PGX Card Ext";
    begin
        Initialize();
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadCardExt(Observer, TP);
        Observer.Expect('Plain0', 'YYNYYYYYY');
        Observer.Expect('Off', 'NYNNNYYYY');
        Observer.Expect('EnOff', 'YNNYYNYYN');
        Observer.Expect('ExtInOff', 'NYNNNYYYY');
        Observer.Expect('ExtGrpOff', 'NYNNNYYYY');
        Observer.Verify();
    end;

}
