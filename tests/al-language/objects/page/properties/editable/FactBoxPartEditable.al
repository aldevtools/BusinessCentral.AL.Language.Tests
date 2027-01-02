// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-editable-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 80330 and 80331, pages 80330 to 80333, test codeunit 80334
// local object: the area the part control is declared in (Content or FactBoxes), the part page type, the part control's
//   Editable, the host's page type, its rows and the route that opens it are what the tests measure.
// Probe (found by corpus objects/page/properties/editable/CardPartNoRowNeighbours.al, al-runner issue 10745): a CardPart with a source table
//   declared in the FactBoxes area of a Card read Editable() No for every field, a page variable too, and TestPart.Editable()
//   No, after OpenEdit and Page.Run, with a row or not. This file isolates that from the no-row matrix: one CardPart page
//   in the Content area (Main, the control) and in the FactBoxes area (FbCard), a ListPart there (FbList), and the CardPart
//   there behind a part control that says Editable = true (FbCardTrue); on a Card with a source table on a row with a line
//   and on a row without, opened with OpenEdit, OpenView, OpenNew and Page.Run (through TestPage.Trap), and on a List host.
//   Each read writes per part control its name and one letter per value (Y or N), each read in its own TryFunction (an
//   error is observed as <part>-err): <Quantity Editable()><Quantity Enabled()><NoteField Editable()><TestPart Editable()>.
//   NoteField is bound to a page variable. The host row writes <host Editable()><"No." Editable()>.
// Result (BC 27.5, 28.5 and 29.0 the same, observe run 49040366755; no read raised): a part declared in the FactBoxes area
//   reads Editable() No for a field of its record and TestPart.Editable() No, on every route measured and on both hosts,
//   a CardPart and a ListPart, on a row or not, also behind a part control that says Editable = true. Enabled() of the field
//   reads Yes. A page-variable field reads No after OpenEdit and Page.Run; after OpenView and OpenNew it reads Yes on the
//   CardPart and No on the ListPart. The same CardPart in the Content area reads as a part does there: Yes for both fields
//   and TestPart.Editable() on a row after OpenEdit and Page.Run, the record field No on no row and after OpenNew, and
//   the record field and TestPart.Editable() No after OpenView.
// Not measured: a ListPlus or Document host; a part page without a source table (corpus pages/parts/
//   NewHostNoSourcePartCalls.al); a part control with Enabled or Visible; a group around the FactBox part; RunModal;
//   Enabled() of a page-variable field; reads after the host moves to another row or after New.
// BC versions: 27, 28, 29

table 80330 "LT PFB Head"
{
    Caption = 'LT PFB Head';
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

table 80331 "LT PFB Line"
{
    Caption = 'LT PFB Line';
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
page 80330 "LT PFB Line Card"
{
    Caption = 'LT PFB Line Card';
    PageType = CardPart;
    SourceTable = "LT PFB Line";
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
page 80331 "LT PFB Lines"
{
    Caption = 'LT PFB Lines';
    PageType = ListPart;
    SourceTable = "LT PFB Line";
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

// A Card with a source table: the CardPart in the Content area, the parts in the FactBoxes area.
page 80332 "LT PFB Card"
{
    Caption = 'LT PFB Card';
    PageType = Card;
    SourceTable = "LT PFB Head";
    ApplicationArea = All;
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
            part(Main; "LT PFB Line Card")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
        }
        area(FactBoxes)
        {
            part(FbCard; "LT PFB Line Card")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
            part(FbList; "LT PFB Lines")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
            part(FbCardTrue; "LT PFB Line Card")
            {
                ApplicationArea = All;
                Editable = true;
                SubPageLink = Head = field("No.");
            }
        }
    }
}

// A List host with the same FactBoxes.
page 80333 "LT PFB List"
{
    Caption = 'LT PFB List';
    PageType = List;
    SourceTable = "LT PFB Head";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
            }
        }
        area(FactBoxes)
        {
            part(FbCard; "LT PFB Line Card")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
            part(FbList; "LT PFB Lines")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
        }
    }
}

codeunit 80334 "LT PFB FactBox Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Row: Text;

    local procedure Initialize()
    var
        Line: Record "LT PFB Line";
        Head: Record "LT PFB Head";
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
        Line.Insert();
    end;

    local procedure L(Value: Boolean): Text
    begin
        if Value then
            exit('Y');
        exit('N');
    end;

    [TryFunction]
    local procedure TryCardHost(var TP: TestPage "LT PFB Card")
    begin
        Row := L(TP.Editable()) + L(TP."No.".Editable());
    end;

    [TryFunction]
    local procedure TryCardMain(var TP: TestPage "LT PFB Card")
    begin
        Row := L(TP.Main.Quantity.Editable()) +
            L(TP.Main.Quantity.Enabled()) +
            L(TP.Main.NoteField.Editable()) +
            L(TP.Main.Editable());
    end;

    [TryFunction]
    local procedure TryCardFbCard(var TP: TestPage "LT PFB Card")
    begin
        Row := L(TP.FbCard.Quantity.Editable()) +
            L(TP.FbCard.Quantity.Enabled()) +
            L(TP.FbCard.NoteField.Editable()) +
            L(TP.FbCard.Editable());
    end;

    [TryFunction]
    local procedure TryCardFbList(var TP: TestPage "LT PFB Card")
    begin
        Row := L(TP.FbList.Quantity.Editable()) +
            L(TP.FbList.Quantity.Enabled()) +
            L(TP.FbList.NoteField.Editable()) +
            L(TP.FbList.Editable());
    end;

    [TryFunction]
    local procedure TryCardFbCardTrue(var TP: TestPage "LT PFB Card")
    begin
        Row := L(TP.FbCardTrue.Quantity.Editable()) +
            L(TP.FbCardTrue.Quantity.Enabled()) +
            L(TP.FbCardTrue.NoteField.Editable()) +
            L(TP.FbCardTrue.Editable());
    end;

    [TryFunction]
    local procedure TryCloseCard(var TP: TestPage "LT PFB Card")
    begin
        TP.Close();
    end;

    local procedure ReadCard(var Observer: Codeunit "Probe Observer"; var TP: TestPage "LT PFB Card")
    begin
        if TryCardHost(TP) then
            Observer.Observe('host', Row)
        else
            Observer.ObserveError('host-err');
        if TryCardMain(TP) then
            Observer.Observe('Main', Row)
        else
            Observer.ObserveError('Main-err');
        if TryCardFbCard(TP) then
            Observer.Observe('FbCard', Row)
        else
            Observer.ObserveError('FbCard-err');
        if TryCardFbList(TP) then
            Observer.Observe('FbList', Row)
        else
            Observer.ObserveError('FbList-err');
        if TryCardFbCardTrue(TP) then
            Observer.Observe('FbCardTrue', Row)
        else
            Observer.ObserveError('FbCardTrue-err');
        if not TryCloseCard(TP) then
            Observer.ObserveError('close-err');
    end;

    [TryFunction]
    local procedure TryListHost(var TP: TestPage "LT PFB List")
    begin
        Row := L(TP.Editable()) + L(TP."No.".Editable());
    end;

    [TryFunction]
    local procedure TryListFbCard(var TP: TestPage "LT PFB List")
    begin
        Row := L(TP.FbCard.Quantity.Editable()) +
            L(TP.FbCard.Quantity.Enabled()) +
            L(TP.FbCard.NoteField.Editable()) +
            L(TP.FbCard.Editable());
    end;

    [TryFunction]
    local procedure TryListFbList(var TP: TestPage "LT PFB List")
    begin
        Row := L(TP.FbList.Quantity.Editable()) +
            L(TP.FbList.Quantity.Enabled()) +
            L(TP.FbList.NoteField.Editable()) +
            L(TP.FbList.Editable());
    end;

    [TryFunction]
    local procedure TryCloseList(var TP: TestPage "LT PFB List")
    begin
        TP.Close();
    end;

    local procedure ReadList(var Observer: Codeunit "Probe Observer"; var TP: TestPage "LT PFB List")
    begin
        if TryListHost(TP) then
            Observer.Observe('host', Row)
        else
            Observer.ObserveError('host-err');
        if TryListFbCard(TP) then
            Observer.Observe('FbCard', Row)
        else
            Observer.ObserveError('FbCard-err');
        if TryListFbList(TP) then
            Observer.Observe('FbList', Row)
        else
            Observer.ObserveError('FbList-err');
        if not TryCloseList(TP) then
            Observer.ObserveError('close-err');
    end;

    // A Card with a source table on a row with a line, opened with OpenEdit (the base).
    [Test]
    procedure Card_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PFB Card";
    begin
        Initialize();
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadCard(Observer, TP);
        Observer.Expect('host', 'YY');
        Observer.Expect('Main', 'YYYY');
        Observer.Expect('FbCard', 'NYNN');
        Observer.Expect('FbList', 'NYNN');
        Observer.Expect('FbCardTrue', 'NYNN');
        Observer.Verify();
    end;

    // The same on a row without lines: every part shows no row.
    [Test]
    procedure Card_OpenEdit_NoLines()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PFB Card";
    begin
        Initialize();
        TP.OpenEdit();
        TP.GoToKey('H2');
        ReadCard(Observer, TP);
        Observer.Expect('host', 'YY');
        Observer.Expect('Main', 'NYYY');
        Observer.Expect('FbCard', 'NYNN');
        Observer.Expect('FbList', 'NYNN');
        Observer.Expect('FbCardTrue', 'NYNN');
        Observer.Verify();
    end;

    // The same opened with OpenView.
    [Test]
    procedure Card_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PFB Card";
    begin
        Initialize();
        TP.OpenView();
        TP.GoToKey('H1');
        ReadCard(Observer, TP);
        Observer.Expect('host', 'NN');
        Observer.Expect('Main', 'NYYN');
        Observer.Expect('FbCard', 'NYYN');
        Observer.Expect('FbList', 'NYNN');
        Observer.Expect('FbCardTrue', 'NYYN');
        Observer.Verify();
    end;

    // The same opened with OpenNew: a new host row, every part shows no row.
    [Test]
    procedure Card_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PFB Card";
    begin
        Initialize();
        TP.OpenNew();
        ReadCard(Observer, TP);
        Observer.Expect('host', 'YY');
        Observer.Expect('Main', 'NYYY');
        Observer.Expect('FbCard', 'NYYN');
        Observer.Expect('FbList', 'NYNN');
        Observer.Expect('FbCardTrue', 'NYYN');
        Observer.Verify();
    end;

    // The same run by Page.Run after SetRecord, read through TestPage.Trap.
    [Test]
    procedure Card_PageRun()
    var
        Observer: Codeunit "Probe Observer";
        Head: Record "LT PFB Head";
        CardPage: Page "LT PFB Card";
        TP: TestPage "LT PFB Card";
    begin
        Initialize();
        Head.Get('H1');
        TP.Trap();
        CardPage.SetRecord(Head);
        CardPage.Run();
        ReadCard(Observer, TP);
        Observer.Expect('host', 'YY');
        Observer.Expect('Main', 'YYYY');
        Observer.Expect('FbCard', 'NYNN');
        Observer.Expect('FbList', 'NYNN');
        Observer.Expect('FbCardTrue', 'NYNN');
        Observer.Verify();
    end;

    // A List host on the row with a line, opened with OpenEdit.
    [Test]
    procedure List_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PFB List";
    begin
        Initialize();
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadList(Observer, TP);
        Observer.Expect('host', 'YY');
        Observer.Expect('FbCard', 'NYNN');
        Observer.Expect('FbList', 'NYNN');
        Observer.Verify();
    end;

    // The same opened with OpenView.
    [Test]
    procedure List_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PFB List";
    begin
        Initialize();
        TP.OpenView();
        TP.GoToKey('H1');
        ReadList(Observer, TP);
        Observer.Expect('host', 'NN');
        Observer.Expect('FbCard', 'NYYN');
        Observer.Expect('FbList', 'NYNN');
        Observer.Verify();
    end;
}
