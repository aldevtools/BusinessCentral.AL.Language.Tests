// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-editable-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 80481 and 80482, pages 80481 to 80494, page extension 80481, test
//   codeunit 80481
// local object: the area the part control is declared in, the part control's link and properties, the part page's type,
//   fields and triggers, the host's page type, source table and Editable, the route and the mode actions are what the
//   tests measure.
// Probe (al-runner issue 10797): corpus objects/page/properties/editable/FactBoxPartEditable.al measures that a CardPart or a ListPart with a
//   source table, linked by SubPageLink = Head = field("No.") and declared in the FactBoxes area of a Card or a List with a
//   source table, reads Editable() No for a field of its record and TestPart.Editable() No, after OpenEdit, OpenView,
//   OpenNew and Page.Run; a page-variable field reads No after OpenEdit and Page.Run, and after OpenView and OpenNew Yes on
//   the CardPart and No on the ListPart. This file varies the facts that file keeps fixed, one at a time:
//     the part control: no link (FbCardU, FbListU), a link through Provider = MainList (FbProv), Editable = false
//       (FbCardFalse, on a Card of its own beside the base FactBox), added by a page extension (FbExt);
//     the part page: fields with their own Editable = true and fields of type Code and Boolean (FbCardFields,
//       FbListFields), an OnOpenPage and an OnAfterGetRecord trigger that set the page variable (FbCardCode);
//     the host: a Document, a ListPlus, a Card with Editable = false, a Card without a source table;
//     the route: RunModal read in a ModalPageHandler, OpenView then the Edit action, OpenEdit then the View action.
//   (corpus objects/page/properties/editable/CardPartNoRowNeighbours.al measures a FactBox CardPart's fields with their own Editable; the
//   Fields pages add the ListPart and the Code and Boolean types.) A ListPart in the content area of the Card (MainList)
//   is the control for the ListPart's page variable.
//   Each read writes per part control its name and one letter per value (Y or N), each read in its own TryFunction (an
//   error is observed as <part>-err): <Quantity Editable()><Quantity Enabled()><NoteField Editable()><TestPart Editable()>;
//   on the Fields pages <Quantity Editable()><Ref Editable()><Flag Editable()><NoteField Editable()><TestPart Editable()>,
//   where Quantity and NoteField say Editable = true themselves. NoteField is bound to a page variable. The host row
//   writes <host Editable()>.
// Result (BC 27.5, 28.5 and 29.0 the same, observe run 49153405793; no read raised): every FactBox part reads Editable() No
//   for every field of its record, also one with its own Editable = true and the Code and Boolean fields, and
//   TestPart.Editable() No, Enabled() Yes, in every test: unlinked, through Provider, behind Editable = false, added by a
//   page extension, with part-page triggers, on a Document, a ListPlus, a Card with Editable = false and a Card without a
//   source table, after RunModal and after either action. A page-variable field (also one with its own Editable = true)
//   reads as the host's open mode says, not its mode after an action: No when the host opened with OpenEdit, Page.Run or
//   RunModal (also after the View action); after OpenView or OpenNew (also after the Edit action) Yes on a CardPart and
//   No on a ListPart; No behind a part control that says Editable = false. The ListPart in the content area reads its
//   page variable Yes after OpenView, so the ListPart's No is the FactBoxes area's.
// Not measured: a part control with Enabled, Visible, UpdatePropagation or a SubPageView; a link with const or filter
//   entries; a Worksheet or another host type; a List, Document or ListPlus host without a source table; part code that
//   calls CurrPage.Editable; a part page that says Editable = false; Page.Run(Id, Rec) or RunModal without a record; the
//   Edit or View action after OpenNew, Page.Run or RunModal; Enabled() of a page-variable field.
// BC versions: 27, 28, 29

table 80481 "LT PFN Head"
{
    Caption = 'LT PFN Head';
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

table 80482 "LT PFN Line"
{
    Caption = 'LT PFN Line';
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[10])
        {
            Caption = 'No.';
        }
        field(2; Head; Code[10])
        {
            Caption = 'Head';
        }
        field(3; Quantity; Decimal)
        {
            Caption = 'Quantity';
        }
        field(4; Ref; Code[20])
        {
            Caption = 'Ref';
        }
        field(5; Flag; Boolean)
        {
            Caption = 'Flag';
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

// The CardPart: a field of its record and a page variable.
page 80481 "LT PFN Line Card"
{
    Caption = 'LT PFN Line Card';
    PageType = CardPart;
    SourceTable = "LT PFN Line";
    layout
    {
        area(Content)
        {
            field(Quantity; Rec.Quantity)
            {
                ApplicationArea = All;
            }
            field(NoteField; Note)
            {
                ApplicationArea = All;
                Caption = 'Note';
            }
        }
    }
    var
        Note: Text[30];
}

// The ListPart: the same fields in a repeater.
page 80482 "LT PFN Lines"
{
    Caption = 'LT PFN Lines';
    PageType = ListPart;
    SourceTable = "LT PFN Line";
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Quantity; Rec.Quantity)
                {
                    ApplicationArea = All;
                }
                field(NoteField; Note)
                {
                    ApplicationArea = All;
                    Caption = 'Note';
                }
            }
        }
    }
    var
        Note: Text[30];
}

// The CardPart with fields that say Editable = true themselves, and a Code and a Boolean field.
page 80483 "LT PFN Line Card Fields"
{
    Caption = 'LT PFN Line Card Fields';
    PageType = CardPart;
    SourceTable = "LT PFN Line";
    layout
    {
        area(Content)
        {
            field(Quantity; Rec.Quantity)
            {
                ApplicationArea = All;
                Editable = true;
            }
            field(Ref; Rec.Ref)
            {
                ApplicationArea = All;
            }
            field(Flag; Rec.Flag)
            {
                ApplicationArea = All;
            }
            field(NoteField; Note)
            {
                ApplicationArea = All;
                Caption = 'Note';
                Editable = true;
            }
        }
    }
    var
        Note: Text[30];
}

// The ListPart with the same fields in a repeater.
page 80484 "LT PFN Lines Fields"
{
    Caption = 'LT PFN Lines Fields';
    PageType = ListPart;
    SourceTable = "LT PFN Line";
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Quantity; Rec.Quantity)
                {
                    ApplicationArea = All;
                    Editable = true;
                }
                field(Ref; Rec.Ref)
                {
                    ApplicationArea = All;
                }
                field(Flag; Rec.Flag)
                {
                    ApplicationArea = All;
                }
                field(NoteField; Note)
                {
                    ApplicationArea = All;
                    Caption = 'Note';
                    Editable = true;
                }
            }
        }
    }
    var
        Note: Text[30];
}

// The CardPart with an OnOpenPage and an OnAfterGetRecord trigger that set the page variable.
page 80485 "LT PFN Line Card Code"
{
    Caption = 'LT PFN Line Card Code';
    PageType = CardPart;
    SourceTable = "LT PFN Line";
    layout
    {
        area(Content)
        {
            field(Quantity; Rec.Quantity)
            {
                ApplicationArea = All;
            }
            field(NoteField; Note)
            {
                ApplicationArea = All;
                Caption = 'Note';
            }
        }
    }
    var
        Note: Text[30];

    trigger OnOpenPage()
    begin
        Note := 'open';
    end;

    trigger OnAfterGetRecord()
    begin
        Note := Format(Rec.Quantity);
    end;
}

// A Card with a source table: a ListPart in the content area, the varied parts in the FactBoxes area.
page 80486 "LT PFN Card"
{
    Caption = 'LT PFN Card';
    PageType = Card;
    SourceTable = "LT PFN Head";
    ApplicationArea = All;
    UsageCategory = None;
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
            part(MainList; "LT PFN Lines")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
        }
        area(FactBoxes)
        {
            part(FbCard; "LT PFN Line Card")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
            part(FbList; "LT PFN Lines")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
            part(FbCardFields; "LT PFN Line Card Fields")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
            part(FbListFields; "LT PFN Lines Fields")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
            part(FbCardCode; "LT PFN Line Card Code")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
        }
    }
}

// A Card whose FactBox follows the content ListPart through Provider.
page 80487 "LT PFN Prov Card"
{
    Caption = 'LT PFN Prov Card';
    PageType = Card;
    SourceTable = "LT PFN Head";
    ApplicationArea = All;
    UsageCategory = None;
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
            part(MainList; "LT PFN Lines")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
        }
        area(FactBoxes)
        {
            part(FbProv; "LT PFN Line Card")
            {
                ApplicationArea = All;
                Provider = MainList;
                SubPageLink = "No." = field("No.");
            }
        }
    }
}

// A Card whose FactBoxes have no link.
page 80488 "LT PFN Unl Card"
{
    Caption = 'LT PFN Unl Card';
    PageType = Card;
    SourceTable = "LT PFN Head";
    ApplicationArea = All;
    UsageCategory = None;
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
        }
        area(FactBoxes)
        {
            part(FbCardU; "LT PFN Line Card")
            {
                ApplicationArea = All;
            }
            part(FbListU; "LT PFN Lines")
            {
                ApplicationArea = All;
            }
        }
    }
}

// A Card whose page extension adds a FactBox (page extension 80481).
page 80489 "LT PFN Ext Card"
{
    Caption = 'LT PFN Ext Card';
    PageType = Card;
    SourceTable = "LT PFN Head";
    ApplicationArea = All;
    UsageCategory = None;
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
        }
        area(FactBoxes)
        {
            part(FbCard; "LT PFN Line Card")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
        }
    }
}

pageextension 80481 "LT PFN Ext Card Ext" extends "LT PFN Ext Card"
{
    layout
    {
        addlast(FactBoxes)
        {
            part(FbExt; "LT PFN Line Card")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
        }
    }
}

// A Document with the FactBoxes of the base.
page 80490 "LT PFN Doc"
{
    Caption = 'LT PFN Doc';
    PageType = Document;
    SourceTable = "LT PFN Head";
    ApplicationArea = All;
    UsageCategory = None;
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
        }
        area(FactBoxes)
        {
            part(FbCard; "LT PFN Line Card")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
            part(FbList; "LT PFN Lines")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
        }
    }
}

// A ListPlus with the FactBoxes of the base.
page 80491 "LT PFN ListPlus"
{
    Caption = 'LT PFN ListPlus';
    PageType = ListPlus;
    SourceTable = "LT PFN Head";
    ApplicationArea = All;
    UsageCategory = None;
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
        }
        area(FactBoxes)
        {
            part(FbCard; "LT PFN Line Card")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
            part(FbList; "LT PFN Lines")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
        }
    }
}

// A Card that says Editable = false, with the FactBoxes of the base.
page 80492 "LT PFN Card RO"
{
    Caption = 'LT PFN Card RO';
    PageType = Card;
    SourceTable = "LT PFN Head";
    ApplicationArea = All;
    UsageCategory = None;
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
        }
        area(FactBoxes)
        {
            part(FbCard; "LT PFN Line Card")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
            part(FbList; "LT PFN Lines")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
        }
    }
}

// A Card without a source table, with unlinked FactBoxes.
page 80493 "LT PFN NoSrc"
{
    Caption = 'LT PFN NoSrc';
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(HostNote; HostNote)
                {
                    ApplicationArea = All;
                    Caption = 'Host Note';
                }
            }
        }
        area(FactBoxes)
        {
            part(FbCardU; "LT PFN Line Card")
            {
                ApplicationArea = All;
            }
            part(FbListU; "LT PFN Lines")
            {
                ApplicationArea = All;
            }
        }
    }
    var
        HostNote: Text[30];
}

// A Card whose FactBox says Editable = false, beside the base FactBox.
page 80494 "LT PFN False Card"
{
    Caption = 'LT PFN False Card';
    PageType = Card;
    SourceTable = "LT PFN Head";
    ApplicationArea = All;
    UsageCategory = None;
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
        }
        area(FactBoxes)
        {
            part(FbCard; "LT PFN Line Card")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
            part(FbCardFalse; "LT PFN Line Card")
            {
                ApplicationArea = All;
                Editable = false;
                SubPageLink = Head = field("No.");
            }
        }
    }
}

codeunit 80481 "LT PFN FactBox Neighbour Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        ModalObserver: Codeunit "Probe Observer";
        Row: Text;

    local procedure Initialize()
    var
        Line: Record "LT PFN Line";
        Head: Record "LT PFN Head";
    begin
        Line.DeleteAll();
        Head.DeleteAll();
        Head."No." := 'H1';
        Head.Insert();
        Head."No." := 'H2';
        Head.Insert();
        Line."No." := 'L1';
        Line.Head := 'H1';
        Line.Quantity := 8;
        Line.Ref := 'R1';
        Line.Insert();
    end;

    local procedure L(Value: Boolean): Text
    begin
        if Value then
            exit('Y');
        exit('N');
    end;

    // ---- LT PFN Card ----

    [TryFunction]
    local procedure TryCardHost(var TP: TestPage "LT PFN Card")
    begin
        Row := L(TP.Editable());
    end;

    [TryFunction]
    local procedure TryCardMainList(var TP: TestPage "LT PFN Card")
    begin
        Row := L(TP.MainList.Quantity.Editable()) +
            L(TP.MainList.Quantity.Enabled()) +
            L(TP.MainList.NoteField.Editable()) +
            L(TP.MainList.Editable());
    end;

    [TryFunction]
    local procedure TryCardFbCard(var TP: TestPage "LT PFN Card")
    begin
        Row := L(TP.FbCard.Quantity.Editable()) +
            L(TP.FbCard.Quantity.Enabled()) +
            L(TP.FbCard.NoteField.Editable()) +
            L(TP.FbCard.Editable());
    end;

    [TryFunction]
    local procedure TryCardFbList(var TP: TestPage "LT PFN Card")
    begin
        Row := L(TP.FbList.Quantity.Editable()) +
            L(TP.FbList.Quantity.Enabled()) +
            L(TP.FbList.NoteField.Editable()) +
            L(TP.FbList.Editable());
    end;

    [TryFunction]
    local procedure TryCardFbCardFields(var TP: TestPage "LT PFN Card")
    begin
        Row := L(TP.FbCardFields.Quantity.Editable()) +
            L(TP.FbCardFields.Ref.Editable()) +
            L(TP.FbCardFields.Flag.Editable()) +
            L(TP.FbCardFields.NoteField.Editable()) +
            L(TP.FbCardFields.Editable());
    end;

    [TryFunction]
    local procedure TryCardFbListFields(var TP: TestPage "LT PFN Card")
    begin
        Row := L(TP.FbListFields.Quantity.Editable()) +
            L(TP.FbListFields.Ref.Editable()) +
            L(TP.FbListFields.Flag.Editable()) +
            L(TP.FbListFields.NoteField.Editable()) +
            L(TP.FbListFields.Editable());
    end;

    [TryFunction]
    local procedure TryCardFbCardCode(var TP: TestPage "LT PFN Card")
    begin
        Row := L(TP.FbCardCode.Quantity.Editable()) +
            L(TP.FbCardCode.Quantity.Enabled()) +
            L(TP.FbCardCode.NoteField.Editable()) +
            L(TP.FbCardCode.Editable());
    end;

    [TryFunction]
    local procedure TryCloseCard(var TP: TestPage "LT PFN Card")
    begin
        TP.Close();
    end;

    local procedure ReadCardParts(var Observer: Codeunit "Probe Observer"; var TP: TestPage "LT PFN Card")
    begin
        if TryCardHost(TP) then
            Observer.Observe('host', Row)
        else
            Observer.ObserveError('host-err');
        if TryCardMainList(TP) then
            Observer.Observe('MainList', Row)
        else
            Observer.ObserveError('MainList-err');
        if TryCardFbCard(TP) then
            Observer.Observe('FbCard', Row)
        else
            Observer.ObserveError('FbCard-err');
        if TryCardFbList(TP) then
            Observer.Observe('FbList', Row)
        else
            Observer.ObserveError('FbList-err');
        if TryCardFbCardFields(TP) then
            Observer.Observe('FbCardFields', Row)
        else
            Observer.ObserveError('FbCardFields-err');
        if TryCardFbListFields(TP) then
            Observer.Observe('FbListFields', Row)
        else
            Observer.ObserveError('FbListFields-err');
        if TryCardFbCardCode(TP) then
            Observer.Observe('FbCardCode', Row)
        else
            Observer.ObserveError('FbCardCode-err');
    end;

    local procedure ReadCard(var Observer: Codeunit "Probe Observer"; var TP: TestPage "LT PFN Card")
    begin
        ReadCardParts(Observer, TP);
        if not TryCloseCard(TP) then
            Observer.ObserveError('close-err');
    end;

    // ---- LT PFN Prov Card ----

    [TryFunction]
    local procedure TryProvHost(var TP: TestPage "LT PFN Prov Card")
    begin
        Row := L(TP.Editable());
    end;

    [TryFunction]
    local procedure TryProvMainList(var TP: TestPage "LT PFN Prov Card")
    begin
        Row := L(TP.MainList.Quantity.Editable()) +
            L(TP.MainList.Quantity.Enabled()) +
            L(TP.MainList.NoteField.Editable()) +
            L(TP.MainList.Editable());
    end;

    [TryFunction]
    local procedure TryProvFbProv(var TP: TestPage "LT PFN Prov Card")
    begin
        Row := L(TP.FbProv.Quantity.Editable()) +
            L(TP.FbProv.Quantity.Enabled()) +
            L(TP.FbProv.NoteField.Editable()) +
            L(TP.FbProv.Editable());
    end;

    [TryFunction]
    local procedure TryCloseProv(var TP: TestPage "LT PFN Prov Card")
    begin
        TP.Close();
    end;

    local procedure ReadProv(var Observer: Codeunit "Probe Observer"; var TP: TestPage "LT PFN Prov Card")
    begin
        if TryProvHost(TP) then
            Observer.Observe('host', Row)
        else
            Observer.ObserveError('host-err');
        if TryProvMainList(TP) then
            Observer.Observe('MainList', Row)
        else
            Observer.ObserveError('MainList-err');
        if TryProvFbProv(TP) then
            Observer.Observe('FbProv', Row)
        else
            Observer.ObserveError('FbProv-err');
        if not TryCloseProv(TP) then
            Observer.ObserveError('close-err');
    end;

    // ---- LT PFN Unl Card ----

    [TryFunction]
    local procedure TryUnlHost(var TP: TestPage "LT PFN Unl Card")
    begin
        Row := L(TP.Editable());
    end;

    [TryFunction]
    local procedure TryUnlFbCardU(var TP: TestPage "LT PFN Unl Card")
    begin
        Row := L(TP.FbCardU.Quantity.Editable()) +
            L(TP.FbCardU.Quantity.Enabled()) +
            L(TP.FbCardU.NoteField.Editable()) +
            L(TP.FbCardU.Editable());
    end;

    [TryFunction]
    local procedure TryUnlFbListU(var TP: TestPage "LT PFN Unl Card")
    begin
        Row := L(TP.FbListU.Quantity.Editable()) +
            L(TP.FbListU.Quantity.Enabled()) +
            L(TP.FbListU.NoteField.Editable()) +
            L(TP.FbListU.Editable());
    end;

    [TryFunction]
    local procedure TryCloseUnl(var TP: TestPage "LT PFN Unl Card")
    begin
        TP.Close();
    end;

    local procedure ReadUnl(var Observer: Codeunit "Probe Observer"; var TP: TestPage "LT PFN Unl Card")
    begin
        if TryUnlHost(TP) then
            Observer.Observe('host', Row)
        else
            Observer.ObserveError('host-err');
        if TryUnlFbCardU(TP) then
            Observer.Observe('FbCardU', Row)
        else
            Observer.ObserveError('FbCardU-err');
        if TryUnlFbListU(TP) then
            Observer.Observe('FbListU', Row)
        else
            Observer.ObserveError('FbListU-err');
        if not TryCloseUnl(TP) then
            Observer.ObserveError('close-err');
    end;

    // ---- LT PFN Ext Card ----

    [TryFunction]
    local procedure TryExtHost(var TP: TestPage "LT PFN Ext Card")
    begin
        Row := L(TP.Editable());
    end;

    [TryFunction]
    local procedure TryExtFbCard(var TP: TestPage "LT PFN Ext Card")
    begin
        Row := L(TP.FbCard.Quantity.Editable()) +
            L(TP.FbCard.Quantity.Enabled()) +
            L(TP.FbCard.NoteField.Editable()) +
            L(TP.FbCard.Editable());
    end;

    [TryFunction]
    local procedure TryExtFbExt(var TP: TestPage "LT PFN Ext Card")
    begin
        Row := L(TP.FbExt.Quantity.Editable()) +
            L(TP.FbExt.Quantity.Enabled()) +
            L(TP.FbExt.NoteField.Editable()) +
            L(TP.FbExt.Editable());
    end;

    [TryFunction]
    local procedure TryCloseExt(var TP: TestPage "LT PFN Ext Card")
    begin
        TP.Close();
    end;

    local procedure ReadExt(var Observer: Codeunit "Probe Observer"; var TP: TestPage "LT PFN Ext Card")
    begin
        if TryExtHost(TP) then
            Observer.Observe('host', Row)
        else
            Observer.ObserveError('host-err');
        if TryExtFbCard(TP) then
            Observer.Observe('FbCard', Row)
        else
            Observer.ObserveError('FbCard-err');
        if TryExtFbExt(TP) then
            Observer.Observe('FbExt', Row)
        else
            Observer.ObserveError('FbExt-err');
        if not TryCloseExt(TP) then
            Observer.ObserveError('close-err');
    end;

    // ---- LT PFN Doc ----

    [TryFunction]
    local procedure TryDocHost(var TP: TestPage "LT PFN Doc")
    begin
        Row := L(TP.Editable());
    end;

    [TryFunction]
    local procedure TryDocFbCard(var TP: TestPage "LT PFN Doc")
    begin
        Row := L(TP.FbCard.Quantity.Editable()) +
            L(TP.FbCard.Quantity.Enabled()) +
            L(TP.FbCard.NoteField.Editable()) +
            L(TP.FbCard.Editable());
    end;

    [TryFunction]
    local procedure TryDocFbList(var TP: TestPage "LT PFN Doc")
    begin
        Row := L(TP.FbList.Quantity.Editable()) +
            L(TP.FbList.Quantity.Enabled()) +
            L(TP.FbList.NoteField.Editable()) +
            L(TP.FbList.Editable());
    end;

    [TryFunction]
    local procedure TryCloseDoc(var TP: TestPage "LT PFN Doc")
    begin
        TP.Close();
    end;

    local procedure ReadDoc(var Observer: Codeunit "Probe Observer"; var TP: TestPage "LT PFN Doc")
    begin
        if TryDocHost(TP) then
            Observer.Observe('host', Row)
        else
            Observer.ObserveError('host-err');
        if TryDocFbCard(TP) then
            Observer.Observe('FbCard', Row)
        else
            Observer.ObserveError('FbCard-err');
        if TryDocFbList(TP) then
            Observer.Observe('FbList', Row)
        else
            Observer.ObserveError('FbList-err');
        if not TryCloseDoc(TP) then
            Observer.ObserveError('close-err');
    end;

    // ---- LT PFN ListPlus ----

    [TryFunction]
    local procedure TryListPlusHost(var TP: TestPage "LT PFN ListPlus")
    begin
        Row := L(TP.Editable());
    end;

    [TryFunction]
    local procedure TryListPlusFbCard(var TP: TestPage "LT PFN ListPlus")
    begin
        Row := L(TP.FbCard.Quantity.Editable()) +
            L(TP.FbCard.Quantity.Enabled()) +
            L(TP.FbCard.NoteField.Editable()) +
            L(TP.FbCard.Editable());
    end;

    [TryFunction]
    local procedure TryListPlusFbList(var TP: TestPage "LT PFN ListPlus")
    begin
        Row := L(TP.FbList.Quantity.Editable()) +
            L(TP.FbList.Quantity.Enabled()) +
            L(TP.FbList.NoteField.Editable()) +
            L(TP.FbList.Editable());
    end;

    [TryFunction]
    local procedure TryCloseListPlus(var TP: TestPage "LT PFN ListPlus")
    begin
        TP.Close();
    end;

    local procedure ReadListPlus(var Observer: Codeunit "Probe Observer"; var TP: TestPage "LT PFN ListPlus")
    begin
        if TryListPlusHost(TP) then
            Observer.Observe('host', Row)
        else
            Observer.ObserveError('host-err');
        if TryListPlusFbCard(TP) then
            Observer.Observe('FbCard', Row)
        else
            Observer.ObserveError('FbCard-err');
        if TryListPlusFbList(TP) then
            Observer.Observe('FbList', Row)
        else
            Observer.ObserveError('FbList-err');
        if not TryCloseListPlus(TP) then
            Observer.ObserveError('close-err');
    end;

    // ---- LT PFN Card RO ----

    [TryFunction]
    local procedure TryRoHost(var TP: TestPage "LT PFN Card RO")
    begin
        Row := L(TP.Editable());
    end;

    [TryFunction]
    local procedure TryRoFbCard(var TP: TestPage "LT PFN Card RO")
    begin
        Row := L(TP.FbCard.Quantity.Editable()) +
            L(TP.FbCard.Quantity.Enabled()) +
            L(TP.FbCard.NoteField.Editable()) +
            L(TP.FbCard.Editable());
    end;

    [TryFunction]
    local procedure TryRoFbList(var TP: TestPage "LT PFN Card RO")
    begin
        Row := L(TP.FbList.Quantity.Editable()) +
            L(TP.FbList.Quantity.Enabled()) +
            L(TP.FbList.NoteField.Editable()) +
            L(TP.FbList.Editable());
    end;

    [TryFunction]
    local procedure TryCloseRo(var TP: TestPage "LT PFN Card RO")
    begin
        TP.Close();
    end;

    local procedure ReadRo(var Observer: Codeunit "Probe Observer"; var TP: TestPage "LT PFN Card RO")
    begin
        if TryRoHost(TP) then
            Observer.Observe('host', Row)
        else
            Observer.ObserveError('host-err');
        if TryRoFbCard(TP) then
            Observer.Observe('FbCard', Row)
        else
            Observer.ObserveError('FbCard-err');
        if TryRoFbList(TP) then
            Observer.Observe('FbList', Row)
        else
            Observer.ObserveError('FbList-err');
        if not TryCloseRo(TP) then
            Observer.ObserveError('close-err');
    end;

    // ---- LT PFN NoSrc ----

    [TryFunction]
    local procedure TryNoSrcHost(var TP: TestPage "LT PFN NoSrc")
    begin
        Row := L(TP.Editable());
    end;

    [TryFunction]
    local procedure TryNoSrcFbCardU(var TP: TestPage "LT PFN NoSrc")
    begin
        Row := L(TP.FbCardU.Quantity.Editable()) +
            L(TP.FbCardU.Quantity.Enabled()) +
            L(TP.FbCardU.NoteField.Editable()) +
            L(TP.FbCardU.Editable());
    end;

    [TryFunction]
    local procedure TryNoSrcFbListU(var TP: TestPage "LT PFN NoSrc")
    begin
        Row := L(TP.FbListU.Quantity.Editable()) +
            L(TP.FbListU.Quantity.Enabled()) +
            L(TP.FbListU.NoteField.Editable()) +
            L(TP.FbListU.Editable());
    end;

    [TryFunction]
    local procedure TryCloseNoSrc(var TP: TestPage "LT PFN NoSrc")
    begin
        TP.Close();
    end;

    local procedure ReadNoSrc(var Observer: Codeunit "Probe Observer"; var TP: TestPage "LT PFN NoSrc")
    begin
        if TryNoSrcHost(TP) then
            Observer.Observe('host', Row)
        else
            Observer.ObserveError('host-err');
        if TryNoSrcFbCardU(TP) then
            Observer.Observe('FbCardU', Row)
        else
            Observer.ObserveError('FbCardU-err');
        if TryNoSrcFbListU(TP) then
            Observer.Observe('FbListU', Row)
        else
            Observer.ObserveError('FbListU-err');
        if not TryCloseNoSrc(TP) then
            Observer.ObserveError('close-err');
    end;

    // ---- LT PFN False Card ----

    [TryFunction]
    local procedure TryFalseHost(var TP: TestPage "LT PFN False Card")
    begin
        Row := L(TP.Editable());
    end;

    [TryFunction]
    local procedure TryFalseFbCard(var TP: TestPage "LT PFN False Card")
    begin
        Row := L(TP.FbCard.Quantity.Editable()) +
            L(TP.FbCard.Quantity.Enabled()) +
            L(TP.FbCard.NoteField.Editable()) +
            L(TP.FbCard.Editable());
    end;

    [TryFunction]
    local procedure TryFalseFbCardFalse(var TP: TestPage "LT PFN False Card")
    begin
        Row := L(TP.FbCardFalse.Quantity.Editable()) +
            L(TP.FbCardFalse.Quantity.Enabled()) +
            L(TP.FbCardFalse.NoteField.Editable()) +
            L(TP.FbCardFalse.Editable());
    end;

    [TryFunction]
    local procedure TryCloseFalse(var TP: TestPage "LT PFN False Card")
    begin
        TP.Close();
    end;

    local procedure ReadFalse(var Observer: Codeunit "Probe Observer"; var TP: TestPage "LT PFN False Card")
    begin
        if TryFalseHost(TP) then
            Observer.Observe('host', Row)
        else
            Observer.ObserveError('host-err');
        if TryFalseFbCard(TP) then
            Observer.Observe('FbCard', Row)
        else
            Observer.ObserveError('FbCard-err');
        if TryFalseFbCardFalse(TP) then
            Observer.Observe('FbCardFalse', Row)
        else
            Observer.ObserveError('FbCardFalse-err');
        if not TryCloseFalse(TP) then
            Observer.ObserveError('close-err');
    end;

    [TryFunction]
    local procedure TryEditAction(var TP: TestPage "LT PFN Card")
    begin
        TP.Edit().Invoke();
    end;

    [TryFunction]
    local procedure TryViewAction(var TP: TestPage "LT PFN Card")
    begin
        TP.View().Invoke();
    end;

    // The Card on a row with a line, opened with OpenEdit (the base).
    [Test]
    procedure Card_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PFN Card";
    begin
        Initialize();
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadCard(Observer, TP);
        Observer.Expect('host', 'Y');
        Observer.Expect('MainList', 'YYYY');
        Observer.Expect('FbCard', 'NYNN');
        Observer.Expect('FbList', 'NYNN');
        Observer.Expect('FbCardFields', 'NNNNN');
        Observer.Expect('FbListFields', 'NNNNN');
        Observer.Expect('FbCardCode', 'NYNN');
        Observer.Verify();
    end;

    // The same on a row without lines: every part shows no row.
    [Test]
    procedure Card_OpenEdit_NoLines()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PFN Card";
    begin
        Initialize();
        TP.OpenEdit();
        TP.GoToKey('H2');
        ReadCard(Observer, TP);
        Observer.Expect('host', 'Y');
        Observer.Expect('MainList', 'YYYY');
        Observer.Expect('FbCard', 'NYNN');
        Observer.Expect('FbList', 'NYNN');
        Observer.Expect('FbCardFields', 'NNNNN');
        Observer.Expect('FbListFields', 'NNNNN');
        Observer.Expect('FbCardCode', 'NYNN');
        Observer.Verify();
    end;

    // The same opened with OpenView.
    [Test]
    procedure Card_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PFN Card";
    begin
        Initialize();
        TP.OpenView();
        TP.GoToKey('H1');
        ReadCard(Observer, TP);
        Observer.Expect('host', 'N');
        Observer.Expect('MainList', 'NYYN');
        Observer.Expect('FbCard', 'NYYN');
        Observer.Expect('FbList', 'NYNN');
        Observer.Expect('FbCardFields', 'NNNYN');
        Observer.Expect('FbListFields', 'NNNNN');
        Observer.Expect('FbCardCode', 'NYYN');
        Observer.Verify();
    end;

    // The same opened with OpenNew: a new host row, every part shows no row.
    [Test]
    procedure Card_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PFN Card";
    begin
        Initialize();
        TP.OpenNew();
        ReadCard(Observer, TP);
        Observer.Expect('host', 'Y');
        Observer.Expect('MainList', 'YYYY');
        Observer.Expect('FbCard', 'NYYN');
        Observer.Expect('FbList', 'NYNN');
        Observer.Expect('FbCardFields', 'NNNYN');
        Observer.Expect('FbListFields', 'NNNNN');
        Observer.Expect('FbCardCode', 'NYYN');
        Observer.Verify();
    end;

    // The same run by Page.Run after SetRecord, read through TestPage.Trap.
    [Test]
    procedure Card_PageRun()
    var
        Observer: Codeunit "Probe Observer";
        Head: Record "LT PFN Head";
        CardPage: Page "LT PFN Card";
        TP: TestPage "LT PFN Card";
    begin
        Initialize();
        Head.Get('H1');
        TP.Trap();
        CardPage.SetRecord(Head);
        CardPage.Run();
        ReadCard(Observer, TP);
        Observer.Expect('host', 'Y');
        Observer.Expect('MainList', 'YYYY');
        Observer.Expect('FbCard', 'NYNN');
        Observer.Expect('FbList', 'NYNN');
        Observer.Expect('FbCardFields', 'NNNNN');
        Observer.Expect('FbListFields', 'NNNNN');
        Observer.Expect('FbCardCode', 'NYNN');
        Observer.Verify();
    end;

    // The same run by Page.RunModal with the record, read in a ModalPageHandler.
    [Test]
    [HandlerFunctions('CardModalHandler')]
    procedure Card_RunModal()
    var
        Head: Record "LT PFN Head";
    begin
        Initialize();
        Clear(ModalObserver);
        Head.Get('H1');
        Page.RunModal(Page::"LT PFN Card", Head);
        ModalObserver.Expect('host', 'Y');
        ModalObserver.Expect('MainList', 'YYYY');
        ModalObserver.Expect('FbCard', 'NYNN');
        ModalObserver.Expect('FbList', 'NYNN');
        ModalObserver.Expect('FbCardFields', 'NNNNN');
        ModalObserver.Expect('FbListFields', 'NNNNN');
        ModalObserver.Expect('FbCardCode', 'NYNN');
        ModalObserver.Verify();
    end;

    [ModalPageHandler]
    procedure CardModalHandler(var TP: TestPage "LT PFN Card")
    begin
        ReadCardParts(ModalObserver, TP);
    end;

    // Opened with OpenView, then the Edit action.
    [Test]
    procedure Card_OpenView_EditAction()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PFN Card";
    begin
        Initialize();
        TP.OpenView();
        TP.GoToKey('H1');
        if not TryEditAction(TP) then
            Observer.ObserveError('edit-err');
        ReadCard(Observer, TP);
        Observer.Expect('host', 'Y');
        Observer.Expect('MainList', 'YYYY');
        Observer.Expect('FbCard', 'NYYN');
        Observer.Expect('FbList', 'NYNN');
        Observer.Expect('FbCardFields', 'NNNYN');
        Observer.Expect('FbListFields', 'NNNNN');
        Observer.Expect('FbCardCode', 'NYYN');
        Observer.Verify();
    end;

    // Opened with OpenEdit, then the View action.
    [Test]
    procedure Card_OpenEdit_ViewAction()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PFN Card";
    begin
        Initialize();
        TP.OpenEdit();
        TP.GoToKey('H1');
        if not TryViewAction(TP) then
            Observer.ObserveError('view-err');
        ReadCard(Observer, TP);
        Observer.Expect('host', 'N');
        Observer.Expect('MainList', 'NYYN');
        Observer.Expect('FbCard', 'NYNN');
        Observer.Expect('FbList', 'NYNN');
        Observer.Expect('FbCardFields', 'NNNNN');
        Observer.Expect('FbListFields', 'NNNNN');
        Observer.Expect('FbCardCode', 'NYNN');
        Observer.Verify();
    end;

    // A FactBox that follows the content ListPart through Provider, opened with OpenEdit.
    [Test]
    procedure Prov_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PFN Prov Card";
    begin
        Initialize();
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadProv(Observer, TP);
        Observer.Expect('host', 'Y');
        Observer.Expect('MainList', 'YYYY');
        Observer.Expect('FbProv', 'NYNN');
        Observer.Verify();
    end;

    // The same opened with OpenView.
    [Test]
    procedure Prov_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PFN Prov Card";
    begin
        Initialize();
        TP.OpenView();
        TP.GoToKey('H1');
        ReadProv(Observer, TP);
        Observer.Expect('host', 'N');
        Observer.Expect('MainList', 'NYYN');
        Observer.Expect('FbProv', 'NYYN');
        Observer.Verify();
    end;

    // FactBoxes without a link, opened with OpenEdit.
    [Test]
    procedure Unl_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PFN Unl Card";
    begin
        Initialize();
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadUnl(Observer, TP);
        Observer.Expect('host', 'Y');
        Observer.Expect('FbCardU', 'NYNN');
        Observer.Expect('FbListU', 'NYNN');
        Observer.Verify();
    end;

    // The same opened with OpenView.
    [Test]
    procedure Unl_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PFN Unl Card";
    begin
        Initialize();
        TP.OpenView();
        TP.GoToKey('H1');
        ReadUnl(Observer, TP);
        Observer.Expect('host', 'N');
        Observer.Expect('FbCardU', 'NYYN');
        Observer.Expect('FbListU', 'NYNN');
        Observer.Verify();
    end;

    // A FactBox a page extension adds, beside one of the page, opened with OpenEdit.
    [Test]
    procedure Ext_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PFN Ext Card";
    begin
        Initialize();
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadExt(Observer, TP);
        Observer.Expect('host', 'Y');
        Observer.Expect('FbCard', 'NYNN');
        Observer.Expect('FbExt', 'NYNN');
        Observer.Verify();
    end;

    // The same opened with OpenView.
    [Test]
    procedure Ext_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PFN Ext Card";
    begin
        Initialize();
        TP.OpenView();
        TP.GoToKey('H1');
        ReadExt(Observer, TP);
        Observer.Expect('host', 'N');
        Observer.Expect('FbCard', 'NYYN');
        Observer.Expect('FbExt', 'NYYN');
        Observer.Verify();
    end;

    // A Document host, opened with OpenEdit.
    [Test]
    procedure Doc_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PFN Doc";
    begin
        Initialize();
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadDoc(Observer, TP);
        Observer.Expect('host', 'Y');
        Observer.Expect('FbCard', 'NYNN');
        Observer.Expect('FbList', 'NYNN');
        Observer.Verify();
    end;

    // The same opened with OpenView.
    [Test]
    procedure Doc_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PFN Doc";
    begin
        Initialize();
        TP.OpenView();
        TP.GoToKey('H1');
        ReadDoc(Observer, TP);
        Observer.Expect('host', 'N');
        Observer.Expect('FbCard', 'NYYN');
        Observer.Expect('FbList', 'NYNN');
        Observer.Verify();
    end;

    // A ListPlus host, opened with OpenEdit.
    [Test]
    procedure ListPlus_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PFN ListPlus";
    begin
        Initialize();
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadListPlus(Observer, TP);
        Observer.Expect('host', 'Y');
        Observer.Expect('FbCard', 'NYNN');
        Observer.Expect('FbList', 'NYNN');
        Observer.Verify();
    end;

    // The same opened with OpenView.
    [Test]
    procedure ListPlus_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PFN ListPlus";
    begin
        Initialize();
        TP.OpenView();
        TP.GoToKey('H1');
        ReadListPlus(Observer, TP);
        Observer.Expect('host', 'N');
        Observer.Expect('FbCard', 'NYYN');
        Observer.Expect('FbList', 'NYNN');
        Observer.Verify();
    end;

    // A Card that says Editable = false, opened with OpenEdit.
    [Test]
    procedure CardRO_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PFN Card RO";
    begin
        Initialize();
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadRo(Observer, TP);
        Observer.Expect('host', 'N');
        Observer.Expect('FbCard', 'NYNN');
        Observer.Expect('FbList', 'NYNN');
        Observer.Verify();
    end;

    // A Card without a source table, opened with OpenEdit.
    [Test]
    procedure NoSrc_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PFN NoSrc";
    begin
        Initialize();
        TP.OpenEdit();
        ReadNoSrc(Observer, TP);
        Observer.Expect('host', 'Y');
        Observer.Expect('FbCardU', 'NYNN');
        Observer.Expect('FbListU', 'NYNN');
        Observer.Verify();
    end;

    // The same opened with OpenView.
    [Test]
    procedure NoSrc_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PFN NoSrc";
    begin
        Initialize();
        TP.OpenView();
        ReadNoSrc(Observer, TP);
        Observer.Expect('host', 'N');
        Observer.Expect('FbCardU', 'NYYN');
        Observer.Expect('FbListU', 'NYNN');
        Observer.Verify();
    end;

    // A FactBox whose part control says Editable = false, opened with OpenEdit.
    [Test]
    procedure False_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PFN False Card";
    begin
        Initialize();
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadFalse(Observer, TP);
        Observer.Expect('host', 'Y');
        Observer.Expect('FbCard', 'NYNN');
        Observer.Expect('FbCardFalse', 'NYNN');
        Observer.Verify();
    end;

    // The same opened with OpenView.
    [Test]
    procedure False_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PFN False Card";
    begin
        Initialize();
        TP.OpenView();
        TP.GoToKey('H1');
        ReadFalse(Observer, TP);
        Observer.Expect('host', 'N');
        Observer.Expect('FbCard', 'NYYN');
        Observer.Expect('FbCardFalse', 'NYNN');
        Observer.Verify();
    end;

    // The same opened with OpenNew.
    [Test]
    procedure False_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PFN False Card";
    begin
        Initialize();
        TP.OpenNew();
        ReadFalse(Observer, TP);
        Observer.Expect('host', 'Y');
        Observer.Expect('FbCard', 'NYYN');
        Observer.Expect('FbCardFalse', 'NYNN');
        Observer.Verify();
    end;
}
