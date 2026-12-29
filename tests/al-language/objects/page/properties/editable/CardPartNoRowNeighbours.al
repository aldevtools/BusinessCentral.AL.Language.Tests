// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-editable-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 80371 and 80372, pages 80371 to 80380, test codeunit 80381
// local object: the part page's type and properties, its triggers, its source table and the bindings of its fields, the
//   link, the area and the host's page type and route are what the tests measure.
// Probe (al-runner issue 10745, the item from 10737): corpus objects/page/properties/editable/CardPartNoRowEditable.al measured that the
//   fields of a CardPart that shows no row read Editable() No (a ListPart's Yes), on a Card with a source table and a
//   linked part and on a Card without a source table over an empty table. This file varies the facts that file keeps
//   fixed, one at a time from its Card:
//     the CardPart page: InsertAllowed = false (NoIns), DelayedInsert = true (Delay), an OnNewRecord trigger (OnNew), the
//       fields inside a group (Grp), a SubPageView that filters every row out (Filtered), no link over the line table
//       (Unlinked), a temporary source table with no rows (Temp), the part in the FactBoxes area (FactBox);
//     the fields: a page-variable field (NoteField), a field with its own Editable = true (QtyTrue), a field with an
//       Editable expression that is true (QtyExpr);
//     the host: a Document and a ListPlus with a source table; the route: OpenNew, OpenView and Page.Run.
//   A ListPart (List) is the control. Each read writes per part control its name and one letter per value (Y or N),
//   each part in its own TryFunction (an error is observed as <part>-err): <Quantity Editable()><Quantity Enabled()>
//   <"No." Editable()><NoteField Editable()><QtyTrue Editable()><QtyExpr Editable()><TestPart Editable()>. "No." says
//   Editable = false itself. The row 'at' is the host's "No." and the part's "No." where it shows one.
// Result (BC 27.5, 28.5 and 29.0 the same, observe run 49028197515; no read raised): a CardPart in the content area that
//   shows no row reads Editable() No for every field bound to its record, a field with its own Editable = true and one
//   with an Editable expression that is true among them; a page-variable field reads Yes, Enabled() Yes, and
//   TestPart.Editable() Yes. The same with InsertAllowed = false, DelayedInsert = true, an OnNewRecord trigger, the fields in
//   a group, a SubPageView that filters every row out, a temporary table with no rows, no link over an empty table, after
//   OpenNew and Page.Run, and on a Document and a ListPlus. A CardPart that shows a row reads Yes, and a ListPart that
//   shows no row reads Yes. Opened with OpenView, every part reads its record fields No, the page variable Yes and
//   TestPart.Editable() No. A CardPart in the FactBoxes area reads every field's Editable() No, the page variable too, and
//   TestPart.Editable() No, whether it shows a row or not; on the host opened with OpenNew or OpenView its page variable
//   reads Yes.
// Not measured: a CardPart's own Editable = false or ModifyAllowed = false; a part control with its own Editable or Enabled
//   (corpus objects/page/properties/editable/PartEditableFlips.al measures the CardPart on no row behind those); a host without a source table
//   (corpus objects/page/properties/editable/CardPartNoRowEditable.al NoSrc_Empty); reads after the host moves to another row (CardLnk_Moves
//   there); Enabled() of a field other than Quantity; RunModal.
// BC versions: 27, 28, 29

table 80371 "LT PCX Line"
{
    Caption = 'LT PCX Line';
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

table 80372 "LT PCX Head"
{
    Caption = 'LT PCX Head';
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

// The CardPart of CardPartNoRowEditable.al, with a page-variable field and two more controls on Quantity.
page 80371 "LT PCX Line Card"
{
    ApplicationArea = All;
    Caption = 'LT PCX Line Card';
    PageType = CardPart;
    SourceTable = "LT PCX Line";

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
                Caption = 'Quantity (true)';
                Editable = true;
            }
            field(QtyExpr; Rec.Quantity)
            {
                ApplicationArea = All;
                Caption = 'Quantity (expression)';
                Editable = not Locked;
            }
        }
    }

    var
        Note: Text[30];
        Locked: Boolean;
}

// The same with InsertAllowed = false.
page 80372 "LT PCX Line Card NoIns"
{
    ApplicationArea = All;
    Caption = 'LT PCX Line Card NoIns';
    PageType = CardPart;
    SourceTable = "LT PCX Line";
    InsertAllowed = false;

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
                Caption = 'Quantity (true)';
                Editable = true;
            }
            field(QtyExpr; Rec.Quantity)
            {
                ApplicationArea = All;
                Caption = 'Quantity (expression)';
                Editable = not Locked;
            }
        }
    }

    var
        Note: Text[30];
        Locked: Boolean;
}

// The same with DelayedInsert = true.
page 80373 "LT PCX Line Card Delay"
{
    ApplicationArea = All;
    Caption = 'LT PCX Line Card Delay';
    PageType = CardPart;
    SourceTable = "LT PCX Line";
    DelayedInsert = true;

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
                Caption = 'Quantity (true)';
                Editable = true;
            }
            field(QtyExpr; Rec.Quantity)
            {
                ApplicationArea = All;
                Caption = 'Quantity (expression)';
                Editable = not Locked;
            }
        }
    }

    var
        Note: Text[30];
        Locked: Boolean;
}

// The same over a temporary source table with no rows.
page 80374 "LT PCX Line Card Temp"
{
    ApplicationArea = All;
    Caption = 'LT PCX Line Card Temp';
    PageType = CardPart;
    SourceTable = "LT PCX Line";
    SourceTableTemporary = true;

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
                Caption = 'Quantity (true)';
                Editable = true;
            }
            field(QtyExpr; Rec.Quantity)
            {
                ApplicationArea = All;
                Caption = 'Quantity (expression)';
                Editable = not Locked;
            }
        }
    }

    var
        Note: Text[30];
        Locked: Boolean;
}

// The same with an OnNewRecord trigger.
page 80375 "LT PCX Line Card OnNew"
{
    ApplicationArea = All;
    Caption = 'LT PCX Line Card OnNew';
    PageType = CardPart;
    SourceTable = "LT PCX Line";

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
                Caption = 'Quantity (true)';
                Editable = true;
            }
            field(QtyExpr; Rec.Quantity)
            {
                ApplicationArea = All;
                Caption = 'Quantity (expression)';
                Editable = not Locked;
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Quantity := 5;
    end;

    var
        Note: Text[30];
        Locked: Boolean;
}

// The same with its fields inside a group.
page 80376 "LT PCX Line Card Grp"
{
    ApplicationArea = All;
    Caption = 'LT PCX Line Card Grp';
    PageType = CardPart;
    SourceTable = "LT PCX Line";

    layout
    {
        area(Content)
        {
            group(Fields)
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
                    Caption = 'Quantity (true)';
                    Editable = true;
                }
                field(QtyExpr; Rec.Quantity)
                {
                    ApplicationArea = All;
                    Caption = 'Quantity (expression)';
                    Editable = not Locked;
                }
            }
        }
    }

    var
        Note: Text[30];
        Locked: Boolean;
}

// A ListPart with the same fields (the control).
page 80377 "LT PCX Lines"
{
    ApplicationArea = All;
    Caption = 'LT PCX Lines';
    PageType = ListPart;
    SourceTable = "LT PCX Line";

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
                    Caption = 'Quantity (true)';
                    Editable = true;
                }
                field(QtyExpr; Rec.Quantity)
                {
                    ApplicationArea = All;
                    Caption = 'Quantity (expression)';
                    Editable = not Locked;
                }
            }
        }
    }

    var
        Note: Text[30];
        Locked: Boolean;
}

// A Card with a source table: the CardPart of corpus PR 2169 (Base) beside one part control per part-page fact.
page 80378 "LT PCX Card"
{
    ApplicationArea = All;
    Caption = 'LT PCX Card';
    PageType = Card;
    SourceTable = "LT PCX Head";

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
            part(Base; "LT PCX Line Card")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
            part(NoIns; "LT PCX Line Card NoIns")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
            part(Delay; "LT PCX Line Card Delay")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
            part(OnNew; "LT PCX Line Card OnNew")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
            part(Grp; "LT PCX Line Card Grp")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
            part(Filtered; "LT PCX Line Card")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
                SubPageView = where(Quantity = const(99));
            }
            part(Unlinked; "LT PCX Line Card")
            {
                ApplicationArea = All;
            }
            part(Temp; "LT PCX Line Card Temp")
            {
                ApplicationArea = All;
            }
            part(List; "LT PCX Lines")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
        }
        area(FactBoxes)
        {
            part(FactBox; "LT PCX Line Card")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
        }
    }
}

// A Document with a source table and a linked CardPart.
page 80379 "LT PCX Doc"
{
    ApplicationArea = All;
    Caption = 'LT PCX Doc';
    PageType = Document;
    SourceTable = "LT PCX Head";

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
            part(Base; "LT PCX Line Card")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
            part(List; "LT PCX Lines")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
        }
    }
}

// A ListPlus with a source table and a linked CardPart.
page 80380 "LT PCX ListPlus"
{
    ApplicationArea = All;
    Caption = 'LT PCX ListPlus';
    PageType = ListPlus;
    SourceTable = "LT PCX Head";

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
            part(Base; "LT PCX Line Card")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
            part(List; "LT PCX Lines")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
        }
    }
}

codeunit 80381 "LT PCX CardPart No Row Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Row: Text;

    local procedure Initialize()
    var
        Line: Record "LT PCX Line";
        Head: Record "LT PCX Head";
    begin
        Line.DeleteAll();
        Head.DeleteAll();
        Head."No." := 'H1';
        Head.Insert();
        Head."No." := 'H2';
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
    local procedure TryCardBase(var TP: TestPage "LT PCX Card")
    begin
        Row := L(TP.Base.Quantity.Editable()) +
            L(TP.Base.Quantity.Enabled()) +
            L(TP.Base."No.".Editable()) +
            L(TP.Base.NoteField.Editable()) +
            L(TP.Base.QtyTrue.Editable()) +
            L(TP.Base.QtyExpr.Editable()) +
            L(TP.Base.Editable());
    end;

    [TryFunction]
    local procedure TryAtCardBase(var TP: TestPage "LT PCX Card")
    begin
        Row := TP.Base."No.".Value();
    end;

    [TryFunction]
    local procedure TryCardNoIns(var TP: TestPage "LT PCX Card")
    begin
        Row := L(TP.NoIns.Quantity.Editable()) +
            L(TP.NoIns.Quantity.Enabled()) +
            L(TP.NoIns."No.".Editable()) +
            L(TP.NoIns.NoteField.Editable()) +
            L(TP.NoIns.QtyTrue.Editable()) +
            L(TP.NoIns.QtyExpr.Editable()) +
            L(TP.NoIns.Editable());
    end;

    [TryFunction]
    local procedure TryAtCardNoIns(var TP: TestPage "LT PCX Card")
    begin
        Row := TP.NoIns."No.".Value();
    end;

    [TryFunction]
    local procedure TryCardDelay(var TP: TestPage "LT PCX Card")
    begin
        Row := L(TP.Delay.Quantity.Editable()) +
            L(TP.Delay.Quantity.Enabled()) +
            L(TP.Delay."No.".Editable()) +
            L(TP.Delay.NoteField.Editable()) +
            L(TP.Delay.QtyTrue.Editable()) +
            L(TP.Delay.QtyExpr.Editable()) +
            L(TP.Delay.Editable());
    end;

    [TryFunction]
    local procedure TryAtCardDelay(var TP: TestPage "LT PCX Card")
    begin
        Row := TP.Delay."No.".Value();
    end;

    [TryFunction]
    local procedure TryCardOnNew(var TP: TestPage "LT PCX Card")
    begin
        Row := L(TP.OnNew.Quantity.Editable()) +
            L(TP.OnNew.Quantity.Enabled()) +
            L(TP.OnNew."No.".Editable()) +
            L(TP.OnNew.NoteField.Editable()) +
            L(TP.OnNew.QtyTrue.Editable()) +
            L(TP.OnNew.QtyExpr.Editable()) +
            L(TP.OnNew.Editable());
    end;

    [TryFunction]
    local procedure TryAtCardOnNew(var TP: TestPage "LT PCX Card")
    begin
        Row := TP.OnNew."No.".Value();
    end;

    [TryFunction]
    local procedure TryCardGrp(var TP: TestPage "LT PCX Card")
    begin
        Row := L(TP.Grp.Quantity.Editable()) +
            L(TP.Grp.Quantity.Enabled()) +
            L(TP.Grp."No.".Editable()) +
            L(TP.Grp.NoteField.Editable()) +
            L(TP.Grp.QtyTrue.Editable()) +
            L(TP.Grp.QtyExpr.Editable()) +
            L(TP.Grp.Editable());
    end;

    [TryFunction]
    local procedure TryAtCardGrp(var TP: TestPage "LT PCX Card")
    begin
        Row := TP.Grp."No.".Value();
    end;

    [TryFunction]
    local procedure TryCardFiltered(var TP: TestPage "LT PCX Card")
    begin
        Row := L(TP.Filtered.Quantity.Editable()) +
            L(TP.Filtered.Quantity.Enabled()) +
            L(TP.Filtered."No.".Editable()) +
            L(TP.Filtered.NoteField.Editable()) +
            L(TP.Filtered.QtyTrue.Editable()) +
            L(TP.Filtered.QtyExpr.Editable()) +
            L(TP.Filtered.Editable());
    end;

    [TryFunction]
    local procedure TryAtCardFiltered(var TP: TestPage "LT PCX Card")
    begin
        Row := TP.Filtered."No.".Value();
    end;

    [TryFunction]
    local procedure TryCardUnlinked(var TP: TestPage "LT PCX Card")
    begin
        Row := L(TP.Unlinked.Quantity.Editable()) +
            L(TP.Unlinked.Quantity.Enabled()) +
            L(TP.Unlinked."No.".Editable()) +
            L(TP.Unlinked.NoteField.Editable()) +
            L(TP.Unlinked.QtyTrue.Editable()) +
            L(TP.Unlinked.QtyExpr.Editable()) +
            L(TP.Unlinked.Editable());
    end;

    [TryFunction]
    local procedure TryAtCardUnlinked(var TP: TestPage "LT PCX Card")
    begin
        Row := TP.Unlinked."No.".Value();
    end;

    [TryFunction]
    local procedure TryCardTemp(var TP: TestPage "LT PCX Card")
    begin
        Row := L(TP.Temp.Quantity.Editable()) +
            L(TP.Temp.Quantity.Enabled()) +
            L(TP.Temp."No.".Editable()) +
            L(TP.Temp.NoteField.Editable()) +
            L(TP.Temp.QtyTrue.Editable()) +
            L(TP.Temp.QtyExpr.Editable()) +
            L(TP.Temp.Editable());
    end;

    [TryFunction]
    local procedure TryAtCardTemp(var TP: TestPage "LT PCX Card")
    begin
        Row := TP.Temp."No.".Value();
    end;

    [TryFunction]
    local procedure TryCardFactBox(var TP: TestPage "LT PCX Card")
    begin
        Row := L(TP.FactBox.Quantity.Editable()) +
            L(TP.FactBox.Quantity.Enabled()) +
            L(TP.FactBox."No.".Editable()) +
            L(TP.FactBox.NoteField.Editable()) +
            L(TP.FactBox.QtyTrue.Editable()) +
            L(TP.FactBox.QtyExpr.Editable()) +
            L(TP.FactBox.Editable());
    end;

    [TryFunction]
    local procedure TryAtCardFactBox(var TP: TestPage "LT PCX Card")
    begin
        Row := TP.FactBox."No.".Value();
    end;

    [TryFunction]
    local procedure TryCardList(var TP: TestPage "LT PCX Card")
    begin
        Row := L(TP.List.Quantity.Editable()) +
            L(TP.List.Quantity.Enabled()) +
            L(TP.List."No.".Editable()) +
            L(TP.List.NoteField.Editable()) +
            L(TP.List.QtyTrue.Editable()) +
            L(TP.List.QtyExpr.Editable()) +
            L(TP.List.Editable());
    end;

    [TryFunction]
    local procedure TryAtCardList(var TP: TestPage "LT PCX Card")
    begin
        Row := TP.List."No.".Value();
    end;

    [TryFunction]
    local procedure TryCloseCard(var TP: TestPage "LT PCX Card")
    begin
        TP.Close();
    end;

    local procedure ReadCard(var Observer: Codeunit "Probe Observer"; var TP: TestPage "LT PCX Card")
    begin
        Observer.Observe('host', TP."No.".Value());
        if TryAtCardBase(TP) then
            Observer.Observe('Base-at', Row)
        else
            Observer.ObserveError('Base-at-err');
        if TryCardBase(TP) then
            Observer.Observe('Base', Row)
        else
            Observer.ObserveError('Base-err');
        if TryAtCardNoIns(TP) then
            Observer.Observe('NoIns-at', Row)
        else
            Observer.ObserveError('NoIns-at-err');
        if TryCardNoIns(TP) then
            Observer.Observe('NoIns', Row)
        else
            Observer.ObserveError('NoIns-err');
        if TryAtCardDelay(TP) then
            Observer.Observe('Delay-at', Row)
        else
            Observer.ObserveError('Delay-at-err');
        if TryCardDelay(TP) then
            Observer.Observe('Delay', Row)
        else
            Observer.ObserveError('Delay-err');
        if TryAtCardOnNew(TP) then
            Observer.Observe('OnNew-at', Row)
        else
            Observer.ObserveError('OnNew-at-err');
        if TryCardOnNew(TP) then
            Observer.Observe('OnNew', Row)
        else
            Observer.ObserveError('OnNew-err');
        if TryAtCardGrp(TP) then
            Observer.Observe('Grp-at', Row)
        else
            Observer.ObserveError('Grp-at-err');
        if TryCardGrp(TP) then
            Observer.Observe('Grp', Row)
        else
            Observer.ObserveError('Grp-err');
        if TryAtCardFiltered(TP) then
            Observer.Observe('Filtered-at', Row)
        else
            Observer.ObserveError('Filtered-at-err');
        if TryCardFiltered(TP) then
            Observer.Observe('Filtered', Row)
        else
            Observer.ObserveError('Filtered-err');
        if TryAtCardUnlinked(TP) then
            Observer.Observe('Unlinked-at', Row)
        else
            Observer.ObserveError('Unlinked-at-err');
        if TryCardUnlinked(TP) then
            Observer.Observe('Unlinked', Row)
        else
            Observer.ObserveError('Unlinked-err');
        if TryAtCardTemp(TP) then
            Observer.Observe('Temp-at', Row)
        else
            Observer.ObserveError('Temp-at-err');
        if TryCardTemp(TP) then
            Observer.Observe('Temp', Row)
        else
            Observer.ObserveError('Temp-err');
        if TryAtCardFactBox(TP) then
            Observer.Observe('FactBox-at', Row)
        else
            Observer.ObserveError('FactBox-at-err');
        if TryCardFactBox(TP) then
            Observer.Observe('FactBox', Row)
        else
            Observer.ObserveError('FactBox-err');
        if TryAtCardList(TP) then
            Observer.Observe('List-at', Row)
        else
            Observer.ObserveError('List-at-err');
        if TryCardList(TP) then
            Observer.Observe('List', Row)
        else
            Observer.ObserveError('List-err');
        if not TryCloseCard(TP) then
            Observer.ObserveError('close-err');
    end;

    [TryFunction]
    local procedure TryDocBase(var TP: TestPage "LT PCX Doc")
    begin
        Row := L(TP.Base.Quantity.Editable()) +
            L(TP.Base.Quantity.Enabled()) +
            L(TP.Base."No.".Editable()) +
            L(TP.Base.NoteField.Editable()) +
            L(TP.Base.QtyTrue.Editable()) +
            L(TP.Base.QtyExpr.Editable()) +
            L(TP.Base.Editable());
    end;

    [TryFunction]
    local procedure TryAtDocBase(var TP: TestPage "LT PCX Doc")
    begin
        Row := TP.Base."No.".Value();
    end;

    [TryFunction]
    local procedure TryDocList(var TP: TestPage "LT PCX Doc")
    begin
        Row := L(TP.List.Quantity.Editable()) +
            L(TP.List.Quantity.Enabled()) +
            L(TP.List."No.".Editable()) +
            L(TP.List.NoteField.Editable()) +
            L(TP.List.QtyTrue.Editable()) +
            L(TP.List.QtyExpr.Editable()) +
            L(TP.List.Editable());
    end;

    [TryFunction]
    local procedure TryAtDocList(var TP: TestPage "LT PCX Doc")
    begin
        Row := TP.List."No.".Value();
    end;

    [TryFunction]
    local procedure TryCloseDoc(var TP: TestPage "LT PCX Doc")
    begin
        TP.Close();
    end;

    local procedure ReadDoc(var Observer: Codeunit "Probe Observer"; var TP: TestPage "LT PCX Doc")
    begin
        Observer.Observe('host', TP."No.".Value());
        if TryAtDocBase(TP) then
            Observer.Observe('Base-at', Row)
        else
            Observer.ObserveError('Base-at-err');
        if TryDocBase(TP) then
            Observer.Observe('Base', Row)
        else
            Observer.ObserveError('Base-err');
        if TryAtDocList(TP) then
            Observer.Observe('List-at', Row)
        else
            Observer.ObserveError('List-at-err');
        if TryDocList(TP) then
            Observer.Observe('List', Row)
        else
            Observer.ObserveError('List-err');
        if not TryCloseDoc(TP) then
            Observer.ObserveError('close-err');
    end;

    [TryFunction]
    local procedure TryListPlusBase(var TP: TestPage "LT PCX ListPlus")
    begin
        Row := L(TP.Base.Quantity.Editable()) +
            L(TP.Base.Quantity.Enabled()) +
            L(TP.Base."No.".Editable()) +
            L(TP.Base.NoteField.Editable()) +
            L(TP.Base.QtyTrue.Editable()) +
            L(TP.Base.QtyExpr.Editable()) +
            L(TP.Base.Editable());
    end;

    [TryFunction]
    local procedure TryAtListPlusBase(var TP: TestPage "LT PCX ListPlus")
    begin
        Row := TP.Base."No.".Value();
    end;

    [TryFunction]
    local procedure TryListPlusList(var TP: TestPage "LT PCX ListPlus")
    begin
        Row := L(TP.List.Quantity.Editable()) +
            L(TP.List.Quantity.Enabled()) +
            L(TP.List."No.".Editable()) +
            L(TP.List.NoteField.Editable()) +
            L(TP.List.QtyTrue.Editable()) +
            L(TP.List.QtyExpr.Editable()) +
            L(TP.List.Editable());
    end;

    [TryFunction]
    local procedure TryAtListPlusList(var TP: TestPage "LT PCX ListPlus")
    begin
        Row := TP.List."No.".Value();
    end;

    [TryFunction]
    local procedure TryCloseListPlus(var TP: TestPage "LT PCX ListPlus")
    begin
        TP.Close();
    end;

    local procedure ReadListPlus(var Observer: Codeunit "Probe Observer"; var TP: TestPage "LT PCX ListPlus")
    begin
        Observer.Observe('host', TP."No.".Value());
        if TryAtListPlusBase(TP) then
            Observer.Observe('Base-at', Row)
        else
            Observer.ObserveError('Base-at-err');
        if TryListPlusBase(TP) then
            Observer.Observe('Base', Row)
        else
            Observer.ObserveError('Base-err');
        if TryAtListPlusList(TP) then
            Observer.Observe('List-at', Row)
        else
            Observer.ObserveError('List-at-err');
        if TryListPlusList(TP) then
            Observer.Observe('List', Row)
        else
            Observer.ObserveError('List-err');
        if not TryCloseListPlus(TP) then
            Observer.ObserveError('close-err');
    end;

    // The Card on the row whose line exists: every part shows a row but Unlinked, Temp and Filtered (control).
    [Test]
    procedure Card_RowWithLine()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PCX Card";
    begin
        Initialize();
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadCard(Observer, TP);
        Observer.Expect('host', 'H1');
        Observer.Expect('Base-at', 'L1');
        Observer.Expect('Base', 'YYNYYYY');
        Observer.Expect('NoIns-at', 'L1');
        Observer.Expect('NoIns', 'YYNYYYY');
        Observer.Expect('Delay-at', 'L1');
        Observer.Expect('Delay', 'YYNYYYY');
        Observer.Expect('OnNew-at', 'L1');
        Observer.Expect('OnNew', 'YYNYYYY');
        Observer.Expect('Grp-at', 'L1');
        Observer.Expect('Grp', 'YYNYYYY');
        Observer.Expect('Filtered-at', '');
        Observer.Expect('Filtered', 'NYNYNNY');
        Observer.Expect('Unlinked-at', 'L1');
        Observer.Expect('Unlinked', 'YYNYYYY');
        Observer.Expect('Temp-at', '');
        Observer.Expect('Temp', 'NYNYNNY');
        Observer.Expect('FactBox-at', 'L1');
        Observer.Expect('FactBox', 'NYNNNNN');
        Observer.Expect('List-at', 'L1');
        Observer.Expect('List', 'YYNYYYY');
        Observer.Verify();
    end;

    // The Card on a row without lines: every linked part on no row.
    [Test]
    procedure Card_RowWithoutLines()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PCX Card";
    begin
        Initialize();
        TP.OpenEdit();
        TP.GoToKey('H2');
        ReadCard(Observer, TP);
        Observer.Expect('host', 'H2');
        Observer.Expect('Base-at', '');
        Observer.Expect('Base', 'NYNYNNY');
        Observer.Expect('NoIns-at', '');
        Observer.Expect('NoIns', 'NYNYNNY');
        Observer.Expect('Delay-at', '');
        Observer.Expect('Delay', 'NYNYNNY');
        Observer.Expect('OnNew-at', '');
        Observer.Expect('OnNew', 'NYNYNNY');
        Observer.Expect('Grp-at', '');
        Observer.Expect('Grp', 'NYNYNNY');
        Observer.Expect('Filtered-at', '');
        Observer.Expect('Filtered', 'NYNYNNY');
        Observer.Expect('Unlinked-at', 'L1');
        Observer.Expect('Unlinked', 'YYNYYYY');
        Observer.Expect('Temp-at', '');
        Observer.Expect('Temp', 'NYNYNNY');
        Observer.Expect('FactBox-at', '');
        Observer.Expect('FactBox', 'NYNNNNN');
        Observer.Expect('List-at', '');
        Observer.Expect('List', 'YYNYYYY');
        Observer.Verify();
    end;

    // The Card on a row, no rows in the line table at all: the unlinked part on no row too.
    [Test]
    procedure Card_RowWithoutLines_Unlinked()
    var
        Observer: Codeunit "Probe Observer";
        Line: Record "LT PCX Line";
        TP: TestPage "LT PCX Card";
    begin
        Initialize();
        Line.DeleteAll();
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadCard(Observer, TP);
        Observer.Expect('host', 'H1');
        Observer.Expect('Base-at', '');
        Observer.Expect('Base', 'NYNYNNY');
        Observer.Expect('NoIns-at', '');
        Observer.Expect('NoIns', 'NYNYNNY');
        Observer.Expect('Delay-at', '');
        Observer.Expect('Delay', 'NYNYNNY');
        Observer.Expect('OnNew-at', '');
        Observer.Expect('OnNew', 'NYNYNNY');
        Observer.Expect('Grp-at', '');
        Observer.Expect('Grp', 'NYNYNNY');
        Observer.Expect('Filtered-at', '');
        Observer.Expect('Filtered', 'NYNYNNY');
        Observer.Expect('Unlinked-at', '');
        Observer.Expect('Unlinked', 'NYNYNNY');
        Observer.Expect('Temp-at', '');
        Observer.Expect('Temp', 'NYNYNNY');
        Observer.Expect('FactBox-at', '');
        Observer.Expect('FactBox', 'NYNNNNN');
        Observer.Expect('List-at', '');
        Observer.Expect('List', 'YYNYYYY');
        Observer.Verify();
    end;

    // The Card opened with OpenNew.
    [Test]
    procedure Card_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PCX Card";
    begin
        Initialize();
        TP.OpenNew();
        ReadCard(Observer, TP);
        Observer.Expect('host', '');
        Observer.Expect('Base-at', '');
        Observer.Expect('Base', 'NYNYNNY');
        Observer.Expect('NoIns-at', '');
        Observer.Expect('NoIns', 'NYNYNNY');
        Observer.Expect('Delay-at', '');
        Observer.Expect('Delay', 'NYNYNNY');
        Observer.Expect('OnNew-at', '');
        Observer.Expect('OnNew', 'NYNYNNY');
        Observer.Expect('Grp-at', '');
        Observer.Expect('Grp', 'NYNYNNY');
        Observer.Expect('Filtered-at', '');
        Observer.Expect('Filtered', 'NYNYNNY');
        Observer.Expect('Unlinked-at', 'L1');
        Observer.Expect('Unlinked', 'YYNYYYY');
        Observer.Expect('Temp-at', '');
        Observer.Expect('Temp', 'NYNYNNY');
        Observer.Expect('FactBox-at', '');
        Observer.Expect('FactBox', 'NYNYNNN');
        Observer.Expect('List-at', '');
        Observer.Expect('List', 'YYNYYYY');
        Observer.Verify();
    end;

    // The Card opened with OpenView on a row without lines (control).
    [Test]
    procedure Card_OpenView_RowWithoutLines()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PCX Card";
    begin
        Initialize();
        TP.OpenView();
        TP.GoToKey('H2');
        ReadCard(Observer, TP);
        Observer.Expect('host', 'H2');
        Observer.Expect('Base-at', '');
        Observer.Expect('Base', 'NYNYNNN');
        Observer.Expect('NoIns-at', '');
        Observer.Expect('NoIns', 'NYNYNNN');
        Observer.Expect('Delay-at', '');
        Observer.Expect('Delay', 'NYNYNNN');
        Observer.Expect('OnNew-at', '');
        Observer.Expect('OnNew', 'NYNYNNN');
        Observer.Expect('Grp-at', '');
        Observer.Expect('Grp', 'NYNYNNN');
        Observer.Expect('Filtered-at', '');
        Observer.Expect('Filtered', 'NYNYNNN');
        Observer.Expect('Unlinked-at', 'L1');
        Observer.Expect('Unlinked', 'NYNYNNN');
        Observer.Expect('Temp-at', '');
        Observer.Expect('Temp', 'NYNYNNN');
        Observer.Expect('FactBox-at', '');
        Observer.Expect('FactBox', 'NYNYNNN');
        Observer.Expect('List-at', '');
        Observer.Expect('List', 'NYNYNNN');
        Observer.Verify();
    end;

    // The Card run by Page.Run on a row without lines.
    [Test]
    procedure Card_PageRun_RowWithoutLines()
    var
        Observer: Codeunit "Probe Observer";
        Head: Record "LT PCX Head";
        CardPage: Page "LT PCX Card";
        TP: TestPage "LT PCX Card";
    begin
        Initialize();
        Head.Get('H2');
        TP.Trap();
        CardPage.SetRecord(Head);
        CardPage.Run();
        ReadCard(Observer, TP);
        Observer.Expect('host', 'H2');
        Observer.Expect('Base-at', '');
        Observer.Expect('Base', 'NYNYNNY');
        Observer.Expect('NoIns-at', '');
        Observer.Expect('NoIns', 'NYNYNNY');
        Observer.Expect('Delay-at', '');
        Observer.Expect('Delay', 'NYNYNNY');
        Observer.Expect('OnNew-at', '');
        Observer.Expect('OnNew', 'NYNYNNY');
        Observer.Expect('Grp-at', '');
        Observer.Expect('Grp', 'NYNYNNY');
        Observer.Expect('Filtered-at', '');
        Observer.Expect('Filtered', 'NYNYNNY');
        Observer.Expect('Unlinked-at', 'L1');
        Observer.Expect('Unlinked', 'YYNYYYY');
        Observer.Expect('Temp-at', '');
        Observer.Expect('Temp', 'NYNYNNY');
        Observer.Expect('FactBox-at', '');
        Observer.Expect('FactBox', 'NYNNNNN');
        Observer.Expect('List-at', '');
        Observer.Expect('List', 'YYNYYYY');
        Observer.Verify();
    end;

    // The Document on a row without lines.
    [Test]
    procedure Doc_RowWithoutLines()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PCX Doc";
    begin
        Initialize();
        TP.OpenEdit();
        TP.GoToKey('H2');
        ReadDoc(Observer, TP);
        Observer.Expect('host', 'H2');
        Observer.Expect('Base-at', '');
        Observer.Expect('Base', 'NYNYNNY');
        Observer.Expect('List-at', '');
        Observer.Expect('List', 'YYNYYYY');
        Observer.Verify();
    end;

    // The ListPlus on a row without lines.
    [Test]
    procedure ListPlus_RowWithoutLines()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PCX ListPlus";
    begin
        Initialize();
        TP.OpenEdit();
        TP.GoToKey('H2');
        ReadListPlus(Observer, TP);
        Observer.Expect('host', 'H2');
        Observer.Expect('Base-at', '');
        Observer.Expect('Base', 'NYNYNNY');
        Observer.Expect('List-at', '');
        Observer.Expect('List', 'YYNYYYY');
        Observer.Verify();
    end;

}
