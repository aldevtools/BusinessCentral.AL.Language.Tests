// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-openview-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 80358 and 80359, pages 80358 to 80367, test codeunit 80368
// local object: the host's page type, source table, Editable property and OnOpenPage, the part page's properties,
//   bindings and rows, and the route that opens the host are what the tests measure.
// Probe (al-runner issue 10745, the item from 10744): corpus datatypes/testpage/openview/PartFieldOpenViewHostShapes.al measured that a
//   field of a part reads Editable() Yes on a host without a source table opened with OpenView, and No on a host with a
//   source table; corpus objects/page/properties/editable/PartEditableFlips.al measured No after OpenEdit and the View action on the same
//   hosts. This file varies the facts those files keep fixed, one at a time from the Card of PartFieldOpenViewHostShapes.al:
//     the part page: a page-variable field and a field with an Editable expression that is true (Lines), a part page
//       with Editable = false (Locked), a part page over a temporary table (Temp), a CardPart (CardP), a link
//       SubPageLink = Head = const('H1') (Const), the part inside a group with Editable = false (GrpOff) or true (GrpOn);
//     the rows: no rows in the line table (Card_OpenView_NoLines);
//     the route: OpenEdit, Page.Run, Page.Run after Editable(false) on the page variable (through TestPage.Trap);
//     the host: OnOpenPage calls CurrPage.Editable(false), a ListPlus, a Card over a temporary source table, a Card with a
//       source table on no row, a Card whose property says Editable = false.
//   Each read writes per part control its name and one letter per value (Y or N), each read in its own TryFunction
//   (an error is observed as <part>-err): Lines, Const, GrpOff, GrpOn: <Quantity Editable()><Quantity Enabled()>
//   <"No." Editable()><NoteField Editable()><QtyExpr Editable()><TestPart Editable()>; Locked, Temp, CardP:
//   <Quantity Editable()><Quantity Enabled()><"No." Editable()><TestPart Editable()>. "No." says Editable = false itself.
//   The host row writes <host Editable()><host NoteField Editable()> where the host has NoteField.
// Result (BC 27.5, 28.5 and 29.0 the same, observe run 49028149973; no read raised): on a host without a source table
//   opened for view, by OpenView or by Page.Run after Editable(false) on the page variable, a field of a part reads
//   Editable() as it reads after OpenEdit: Yes for a field of the part's record, a page variable and an Editable
//   expression that is true, No for a field that says Editable = false; on a ListPart, a ListPart over a temporary table, a
//   CardPart that shows a row, a part linked by const, a part inside a group with Editable = true, and on a ListPlus.
//   TestPart.Editable() reads No there (Yes after OpenEdit and Page.Run). The same host keeps No for a part page with
//   Editable = false, a CardPart that shows no row, and every field of a part inside a group with Editable = false (also
//   after OpenEdit). CurrPage.Editable(false) in the host's OnOpenPage leaves the OpenView answer as it is; after OpenEdit
//   it makes the part's record field and expression field read No and leaves the page variable Yes. A host with a source
//   table opened with OpenView, over a temporary table it fills or on no row, reads that same way (record field and
//   expression No, page variable Yes). A host without a source table whose Editable property is false reads every part
//   field No under OpenView, the page variable too. The host's own Editable() reads No after OpenView, after Editable(false)
//   before Page.Run, with the property and after CurrPage.Editable(false); its page-variable field reads Yes after OpenView
//   (also with CurrPage.Editable(false)) and No with the property, after Editable(false) before Page.Run and after
//   CurrPage.Editable(false) and OpenEdit.
// Not measured: OpenNew, RunModal and a List or Document host; a host with a source table opened by Page.Run after
//   Editable(false); a part control with its own Editable or Enabled; an Editable expression that is false; a group with an
//   Editable expression; Enabled() of a field other than Quantity; a page extension or an event subscriber; reads after
//   the host or the part moves to another row.
// BC versions: 27, 28, 29

table 80358 "LT PON Line"
{
    Caption = 'LT PON Line';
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

table 80359 "LT PON Head"
{
    Caption = 'LT PON Head';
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

// The base part page: a field with its own Editable = false, a plain field, a page-variable field and a second control
// on Quantity whose Editable is an expression that is true.
page 80358 "LT PON Lines"
{
    ApplicationArea = All;
    Caption = 'LT PON Lines';
    PageType = ListPart;
    SourceTable = "LT PON Line";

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
                field(NoteField; LineNote)
                {
                    ApplicationArea = All;
                    Caption = 'Line Note';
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
        LineNote: Text[30];
        Locked: Boolean;
}

// A part page whose property says Editable = false.
page 80359 "LT PON Lines Locked"
{
    ApplicationArea = All;
    Caption = 'LT PON Lines Locked';
    PageType = ListPart;
    SourceTable = "LT PON Line";
    Editable = false;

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
            }
        }
    }
}

// A part page over a temporary table that its OnOpenPage fills with one row.
page 80360 "LT PON Lines Temp"
{
    ApplicationArea = All;
    Caption = 'LT PON Lines Temp';
    PageType = ListPart;
    SourceTable = "LT PON Line";
    SourceTableTemporary = true;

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
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec."No." := 'T1';
        Rec.Quantity := 3;
        Rec.Insert();
    end;
}

// A CardPart.
page 80361 "LT PON Line Card"
{
    ApplicationArea = All;
    Caption = 'LT PON Line Card';
    PageType = CardPart;
    SourceTable = "LT PON Line";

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
        }
    }
}

// The Card of PartFieldOpenViewHostShapes.al (no source table) with one part control per part-page fact.
page 80362 "LT PON Card"
{
    ApplicationArea = All;
    Caption = 'LT PON Card';
    PageType = Card;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoteField; Note)
                {
                    ApplicationArea = All;
                    Caption = 'Note';
                }
            }
            part(Lines; "LT PON Lines")
            {
                ApplicationArea = All;
            }
            part(Locked; "LT PON Lines Locked")
            {
                ApplicationArea = All;
            }
            part(Temp; "LT PON Lines Temp")
            {
                ApplicationArea = All;
            }
            part(CardP; "LT PON Line Card")
            {
                ApplicationArea = All;
            }
            part(Const; "LT PON Lines")
            {
                ApplicationArea = All;
                SubPageLink = Head = const('H1');
            }
            group(GrpOffGroup)
            {
                Editable = false;
                part(GrpOff; "LT PON Lines")
                {
                    ApplicationArea = All;
                }
            }
            group(GrpOnGroup)
            {
                Editable = true;
                part(GrpOn; "LT PON Lines")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    var
        Note: Text[100];
}

// A Card without a source table whose OnOpenPage calls CurrPage.Editable(false).
page 80363 "LT PON Card Locked"
{
    ApplicationArea = All;
    Caption = 'LT PON Card Locked';
    PageType = Card;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoteField; Note)
                {
                    ApplicationArea = All;
                    Caption = 'Note';
                }
            }
            part(Lines; "LT PON Lines")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.Editable(false);
    end;

    var
        Note: Text[100];
}

// A ListPlus without a source table.
page 80364 "LT PON ListPlus"
{
    ApplicationArea = All;
    Caption = 'LT PON ListPlus';
    PageType = ListPlus;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoteField; Note)
                {
                    ApplicationArea = All;
                    Caption = 'Note';
                }
            }
            part(Lines; "LT PON Lines")
            {
                ApplicationArea = All;
            }
            part(CardP; "LT PON Line Card")
            {
                ApplicationArea = All;
            }
        }
    }

    var
        Note: Text[100];
}

// A Card over a temporary source table that its OnOpenPage fills with H1; the part unlinked.
page 80365 "LT PON Card Temp Src"
{
    ApplicationArea = All;
    Caption = 'LT PON Card Temp Src';
    PageType = Card;
    SourceTable = "LT PON Head";
    SourceTableTemporary = true;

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
                field(NoteField; Note)
                {
                    ApplicationArea = All;
                    Caption = 'Note';
                }
            }
            part(Lines; "LT PON Lines")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec."No." := 'H1';
        Rec.Insert();
    end;

    var
        Note: Text[100];
}

// A Card with a source table; the part unlinked.
page 80366 "LT PON Card Src"
{
    ApplicationArea = All;
    Caption = 'LT PON Card Src';
    PageType = Card;
    SourceTable = "LT PON Head";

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
                field(NoteField; Note)
                {
                    ApplicationArea = All;
                    Caption = 'Note';
                }
            }
            part(Lines; "LT PON Lines")
            {
                ApplicationArea = All;
            }
        }
    }

    var
        Note: Text[100];
}

// A Card without a source table whose property says Editable = false.
page 80367 "LT PON Card Ed False"
{
    ApplicationArea = All;
    Caption = 'LT PON Card Ed False';
    PageType = Card;
    Editable = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoteField; Note)
                {
                    ApplicationArea = All;
                    Caption = 'Note';
                }
            }
            part(Lines; "LT PON Lines")
            {
                ApplicationArea = All;
            }
        }
    }

    var
        Note: Text[100];
}

codeunit 80368 "LT PON Part OpenView Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Row: Text;

    local procedure Initialize()
    var
        Line: Record "LT PON Line";
        Head: Record "LT PON Head";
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
    local procedure TryHostCard(var TP: TestPage "LT PON Card")
    begin
        Row := L(TP.Editable()) + L(TP.NoteField.Editable());
    end;

    [TryFunction]
    local procedure TryCardLines(var TP: TestPage "LT PON Card")
    begin
        Row := L(TP.Lines.Quantity.Editable()) +
            L(TP.Lines.Quantity.Enabled()) +
            L(TP.Lines."No.".Editable()) +
            L(TP.Lines.NoteField.Editable()) +
            L(TP.Lines.QtyExpr.Editable()) +
            L(TP.Lines.Editable());
    end;

    [TryFunction]
    local procedure TryCardLocked(var TP: TestPage "LT PON Card")
    begin
        Row := L(TP.Locked.Quantity.Editable()) +
            L(TP.Locked.Quantity.Enabled()) +
            L(TP.Locked."No.".Editable()) +
            L(TP.Locked.Editable());
    end;

    [TryFunction]
    local procedure TryCardTemp(var TP: TestPage "LT PON Card")
    begin
        Row := L(TP.Temp.Quantity.Editable()) +
            L(TP.Temp.Quantity.Enabled()) +
            L(TP.Temp."No.".Editable()) +
            L(TP.Temp.Editable());
    end;

    [TryFunction]
    local procedure TryCardCardP(var TP: TestPage "LT PON Card")
    begin
        Row := L(TP.CardP.Quantity.Editable()) +
            L(TP.CardP.Quantity.Enabled()) +
            L(TP.CardP."No.".Editable()) +
            L(TP.CardP.Editable());
    end;

    [TryFunction]
    local procedure TryCardConst(var TP: TestPage "LT PON Card")
    begin
        Row := L(TP.Const.Quantity.Editable()) +
            L(TP.Const.Quantity.Enabled()) +
            L(TP.Const."No.".Editable()) +
            L(TP.Const.NoteField.Editable()) +
            L(TP.Const.QtyExpr.Editable()) +
            L(TP.Const.Editable());
    end;

    [TryFunction]
    local procedure TryCardGrpOff(var TP: TestPage "LT PON Card")
    begin
        Row := L(TP.GrpOff.Quantity.Editable()) +
            L(TP.GrpOff.Quantity.Enabled()) +
            L(TP.GrpOff."No.".Editable()) +
            L(TP.GrpOff.NoteField.Editable()) +
            L(TP.GrpOff.QtyExpr.Editable()) +
            L(TP.GrpOff.Editable());
    end;

    [TryFunction]
    local procedure TryCardGrpOn(var TP: TestPage "LT PON Card")
    begin
        Row := L(TP.GrpOn.Quantity.Editable()) +
            L(TP.GrpOn.Quantity.Enabled()) +
            L(TP.GrpOn."No.".Editable()) +
            L(TP.GrpOn.NoteField.Editable()) +
            L(TP.GrpOn.QtyExpr.Editable()) +
            L(TP.GrpOn.Editable());
    end;

    [TryFunction]
    local procedure TryCloseCard(var TP: TestPage "LT PON Card")
    begin
        TP.Close();
    end;

    local procedure ReadCard(var Observer: Codeunit "Probe Observer"; var TP: TestPage "LT PON Card")
    begin
        if TryHostCard(TP) then
            Observer.Observe('host', Row)
        else
            Observer.ObserveError('host-err');
        if TryCardLines(TP) then
            Observer.Observe('Lines', Row)
        else
            Observer.ObserveError('Lines-err');
        if TryCardLocked(TP) then
            Observer.Observe('Locked', Row)
        else
            Observer.ObserveError('Locked-err');
        if TryCardTemp(TP) then
            Observer.Observe('Temp', Row)
        else
            Observer.ObserveError('Temp-err');
        if TryCardCardP(TP) then
            Observer.Observe('CardP', Row)
        else
            Observer.ObserveError('CardP-err');
        if TryCardConst(TP) then
            Observer.Observe('Const', Row)
        else
            Observer.ObserveError('Const-err');
        if TryCardGrpOff(TP) then
            Observer.Observe('GrpOff', Row)
        else
            Observer.ObserveError('GrpOff-err');
        if TryCardGrpOn(TP) then
            Observer.Observe('GrpOn', Row)
        else
            Observer.ObserveError('GrpOn-err');
        if not TryCloseCard(TP) then
            Observer.ObserveError('close-err');
    end;

    [TryFunction]
    local procedure TryHostCardLocked(var TP: TestPage "LT PON Card Locked")
    begin
        Row := L(TP.Editable()) + L(TP.NoteField.Editable());
    end;

    [TryFunction]
    local procedure TryCardLockedLines(var TP: TestPage "LT PON Card Locked")
    begin
        Row := L(TP.Lines.Quantity.Editable()) +
            L(TP.Lines.Quantity.Enabled()) +
            L(TP.Lines."No.".Editable()) +
            L(TP.Lines.NoteField.Editable()) +
            L(TP.Lines.QtyExpr.Editable()) +
            L(TP.Lines.Editable());
    end;

    [TryFunction]
    local procedure TryCloseCardLocked(var TP: TestPage "LT PON Card Locked")
    begin
        TP.Close();
    end;

    local procedure ReadCardLocked(var Observer: Codeunit "Probe Observer"; var TP: TestPage "LT PON Card Locked")
    begin
        if TryHostCardLocked(TP) then
            Observer.Observe('host', Row)
        else
            Observer.ObserveError('host-err');
        if TryCardLockedLines(TP) then
            Observer.Observe('Lines', Row)
        else
            Observer.ObserveError('Lines-err');
        if not TryCloseCardLocked(TP) then
            Observer.ObserveError('close-err');
    end;

    [TryFunction]
    local procedure TryHostListPlus(var TP: TestPage "LT PON ListPlus")
    begin
        Row := L(TP.Editable()) + L(TP.NoteField.Editable());
    end;

    [TryFunction]
    local procedure TryListPlusLines(var TP: TestPage "LT PON ListPlus")
    begin
        Row := L(TP.Lines.Quantity.Editable()) +
            L(TP.Lines.Quantity.Enabled()) +
            L(TP.Lines."No.".Editable()) +
            L(TP.Lines.NoteField.Editable()) +
            L(TP.Lines.QtyExpr.Editable()) +
            L(TP.Lines.Editable());
    end;

    [TryFunction]
    local procedure TryListPlusCardP(var TP: TestPage "LT PON ListPlus")
    begin
        Row := L(TP.CardP.Quantity.Editable()) +
            L(TP.CardP.Quantity.Enabled()) +
            L(TP.CardP."No.".Editable()) +
            L(TP.CardP.Editable());
    end;

    [TryFunction]
    local procedure TryCloseListPlus(var TP: TestPage "LT PON ListPlus")
    begin
        TP.Close();
    end;

    local procedure ReadListPlus(var Observer: Codeunit "Probe Observer"; var TP: TestPage "LT PON ListPlus")
    begin
        if TryHostListPlus(TP) then
            Observer.Observe('host', Row)
        else
            Observer.ObserveError('host-err');
        if TryListPlusLines(TP) then
            Observer.Observe('Lines', Row)
        else
            Observer.ObserveError('Lines-err');
        if TryListPlusCardP(TP) then
            Observer.Observe('CardP', Row)
        else
            Observer.ObserveError('CardP-err');
        if not TryCloseListPlus(TP) then
            Observer.ObserveError('close-err');
    end;

    [TryFunction]
    local procedure TryHostCardTempSrc(var TP: TestPage "LT PON Card Temp Src")
    begin
        Row := L(TP.Editable()) + L(TP.NoteField.Editable());
    end;

    [TryFunction]
    local procedure TryCardTempSrcLines(var TP: TestPage "LT PON Card Temp Src")
    begin
        Row := L(TP.Lines.Quantity.Editable()) +
            L(TP.Lines.Quantity.Enabled()) +
            L(TP.Lines."No.".Editable()) +
            L(TP.Lines.NoteField.Editable()) +
            L(TP.Lines.QtyExpr.Editable()) +
            L(TP.Lines.Editable());
    end;

    [TryFunction]
    local procedure TryCloseCardTempSrc(var TP: TestPage "LT PON Card Temp Src")
    begin
        TP.Close();
    end;

    local procedure ReadCardTempSrc(var Observer: Codeunit "Probe Observer"; var TP: TestPage "LT PON Card Temp Src")
    begin
        if TryHostCardTempSrc(TP) then
            Observer.Observe('host', Row)
        else
            Observer.ObserveError('host-err');
        if TryCardTempSrcLines(TP) then
            Observer.Observe('Lines', Row)
        else
            Observer.ObserveError('Lines-err');
        if not TryCloseCardTempSrc(TP) then
            Observer.ObserveError('close-err');
    end;

    [TryFunction]
    local procedure TryHostCardSrc(var TP: TestPage "LT PON Card Src")
    begin
        Row := L(TP.Editable()) + L(TP.NoteField.Editable());
    end;

    [TryFunction]
    local procedure TryCardSrcLines(var TP: TestPage "LT PON Card Src")
    begin
        Row := L(TP.Lines.Quantity.Editable()) +
            L(TP.Lines.Quantity.Enabled()) +
            L(TP.Lines."No.".Editable()) +
            L(TP.Lines.NoteField.Editable()) +
            L(TP.Lines.QtyExpr.Editable()) +
            L(TP.Lines.Editable());
    end;

    [TryFunction]
    local procedure TryCloseCardSrc(var TP: TestPage "LT PON Card Src")
    begin
        TP.Close();
    end;

    local procedure ReadCardSrc(var Observer: Codeunit "Probe Observer"; var TP: TestPage "LT PON Card Src")
    begin
        if TryHostCardSrc(TP) then
            Observer.Observe('host', Row)
        else
            Observer.ObserveError('host-err');
        if TryCardSrcLines(TP) then
            Observer.Observe('Lines', Row)
        else
            Observer.ObserveError('Lines-err');
        if not TryCloseCardSrc(TP) then
            Observer.ObserveError('close-err');
    end;

    [TryFunction]
    local procedure TryHostCardEdFalse(var TP: TestPage "LT PON Card Ed False")
    begin
        Row := L(TP.Editable()) + L(TP.NoteField.Editable());
    end;

    [TryFunction]
    local procedure TryCardEdFalseLines(var TP: TestPage "LT PON Card Ed False")
    begin
        Row := L(TP.Lines.Quantity.Editable()) +
            L(TP.Lines.Quantity.Enabled()) +
            L(TP.Lines."No.".Editable()) +
            L(TP.Lines.NoteField.Editable()) +
            L(TP.Lines.QtyExpr.Editable()) +
            L(TP.Lines.Editable());
    end;

    [TryFunction]
    local procedure TryCloseCardEdFalse(var TP: TestPage "LT PON Card Ed False")
    begin
        TP.Close();
    end;

    local procedure ReadCardEdFalse(var Observer: Codeunit "Probe Observer"; var TP: TestPage "LT PON Card Ed False")
    begin
        if TryHostCardEdFalse(TP) then
            Observer.Observe('host', Row)
        else
            Observer.ObserveError('host-err');
        if TryCardEdFalseLines(TP) then
            Observer.Observe('Lines', Row)
        else
            Observer.ObserveError('Lines-err');
        if not TryCloseCardEdFalse(TP) then
            Observer.ObserveError('close-err');
    end;

    // The base: a Card without a source table opened with OpenView (corpus PR 2153 Sourceless_OpenView), every part.
    [Test]
    procedure Card_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PON Card";
    begin
        Initialize();
        TP.OpenView();
        ReadCard(Observer, TP);
        Observer.Expect('host', 'NY');
        Observer.Expect('Lines', 'YYNYYN');
        Observer.Expect('Locked', 'NYNN');
        Observer.Expect('Temp', 'YYNN');
        Observer.Expect('CardP', 'YYNN');
        Observer.Expect('Const', 'YYNYYN');
        Observer.Expect('GrpOff', 'NYNNNN');
        Observer.Expect('GrpOn', 'YYNYYN');
        Observer.Verify();
    end;

    // The same opened with OpenEdit (control).
    [Test]
    procedure Card_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PON Card";
    begin
        Initialize();
        TP.OpenEdit();
        ReadCard(Observer, TP);
        Observer.Expect('host', 'YY');
        Observer.Expect('Lines', 'YYNYYY');
        Observer.Expect('Locked', 'NYNN');
        Observer.Expect('Temp', 'YYNY');
        Observer.Expect('CardP', 'YYNY');
        Observer.Expect('Const', 'YYNYYY');
        Observer.Expect('GrpOff', 'NYNNNY');
        Observer.Expect('GrpOn', 'YYNYYY');
        Observer.Verify();
    end;

    // The same with no rows in the line table: every part on no row but Temp.
    [Test]
    procedure Card_OpenView_NoLines()
    var
        Observer: Codeunit "Probe Observer";
        Line: Record "LT PON Line";
        TP: TestPage "LT PON Card";
    begin
        Initialize();
        Line.DeleteAll();
        TP.OpenView();
        ReadCard(Observer, TP);
        Observer.Expect('host', 'NY');
        Observer.Expect('Lines', 'YYNYYN');
        Observer.Expect('Locked', 'NYNN');
        Observer.Expect('Temp', 'YYNN');
        Observer.Expect('CardP', 'NYNN');
        Observer.Expect('Const', 'YYNYYN');
        Observer.Expect('GrpOff', 'NYNNNN');
        Observer.Expect('GrpOn', 'YYNYYN');
        Observer.Verify();
    end;

    // The same run by Page.Run (control).
    [Test]
    procedure Card_PageRun()
    var
        Observer: Codeunit "Probe Observer";
        CardPage: Page "LT PON Card";
        TP: TestPage "LT PON Card";
    begin
        Initialize();
        TP.Trap();
        CardPage.Run();
        ReadCard(Observer, TP);
        Observer.Expect('host', 'YY');
        Observer.Expect('Lines', 'YYNYYY');
        Observer.Expect('Locked', 'NYNN');
        Observer.Expect('Temp', 'YYNY');
        Observer.Expect('CardP', 'YYNY');
        Observer.Expect('Const', 'YYNYYY');
        Observer.Expect('GrpOff', 'NYNNNY');
        Observer.Expect('GrpOn', 'YYNYYY');
        Observer.Verify();
    end;

    // The same run by Page.Run after Editable(false) on the page variable.
    [Test]
    procedure Card_PageRun_EditableFalse()
    var
        Observer: Codeunit "Probe Observer";
        CardPage: Page "LT PON Card";
        TP: TestPage "LT PON Card";
    begin
        Initialize();
        TP.Trap();
        CardPage.Editable(false);
        CardPage.Run();
        ReadCard(Observer, TP);
        Observer.Expect('host', 'NN');
        Observer.Expect('Lines', 'YYNYYN');
        Observer.Expect('Locked', 'NYNN');
        Observer.Expect('Temp', 'YYNN');
        Observer.Expect('CardP', 'YYNN');
        Observer.Expect('Const', 'YYNYYN');
        Observer.Expect('GrpOff', 'NYNNNN');
        Observer.Expect('GrpOn', 'YYNYYN');
        Observer.Verify();
    end;

    // A Card whose OnOpenPage calls CurrPage.Editable(false), OpenView.
    [Test]
    procedure CardLocked_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PON Card Locked";
    begin
        Initialize();
        TP.OpenView();
        ReadCardLocked(Observer, TP);
        Observer.Expect('host', 'NY');
        Observer.Expect('Lines', 'YYNYYN');
        Observer.Verify();
    end;

    // The same opened with OpenEdit.
    [Test]
    procedure CardLocked_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PON Card Locked";
    begin
        Initialize();
        TP.OpenEdit();
        ReadCardLocked(Observer, TP);
        Observer.Expect('host', 'NN');
        Observer.Expect('Lines', 'NYNYNN');
        Observer.Verify();
    end;

    // A ListPlus without a source table, OpenView.
    [Test]
    procedure ListPlus_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PON ListPlus";
    begin
        Initialize();
        TP.OpenView();
        ReadListPlus(Observer, TP);
        Observer.Expect('host', 'NY');
        Observer.Expect('Lines', 'YYNYYN');
        Observer.Expect('CardP', 'YYNN');
        Observer.Verify();
    end;

    // The same opened with OpenEdit (control).
    [Test]
    procedure ListPlus_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PON ListPlus";
    begin
        Initialize();
        TP.OpenEdit();
        ReadListPlus(Observer, TP);
        Observer.Expect('host', 'YY');
        Observer.Expect('Lines', 'YYNYYY');
        Observer.Expect('CardP', 'YYNY');
        Observer.Verify();
    end;

    // A Card over a temporary source table that its OnOpenPage fills, OpenView.
    [Test]
    procedure CardTempSrc_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PON Card Temp Src";
    begin
        Initialize();
        TP.OpenView();
        ReadCardTempSrc(Observer, TP);
        Observer.Expect('host', 'NY');
        Observer.Expect('Lines', 'NYNYNN');
        Observer.Verify();
    end;

    // A Card with a source table on no row, OpenView.
    [Test]
    procedure CardSrc_NoRow_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Head: Record "LT PON Head";
        TP: TestPage "LT PON Card Src";
    begin
        Initialize();
        Head.DeleteAll();
        TP.OpenView();
        ReadCardSrc(Observer, TP);
        Observer.Expect('host', 'NY');
        Observer.Expect('Lines', 'NYNYNN');
        Observer.Verify();
    end;

    // A Card without a source table whose property says Editable = false, OpenView.
    [Test]
    procedure CardEdFalse_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PON Card Ed False";
    begin
        Initialize();
        TP.OpenView();
        ReadCardEdFalse(Observer, TP);
        Observer.Expect('host', 'NN');
        Observer.Expect('Lines', 'NYNNNN');
        Observer.Verify();
    end;

}
