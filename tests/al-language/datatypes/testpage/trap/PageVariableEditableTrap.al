// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-editable-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own table 80321, pages 80321 and 80322, test codeunit 80323
// local object: the route that opens the page (TestPage.Trap and Page.Run, or a PageHandler), Editable(false) on the Page
//   variable before Run, and the page's source table are what the tests measure.
// Probe (found by corpus datatypes/testpage/openview/PartFieldOpenViewNeighbours.al Card_PageRun_EditableFalse, al-runner issue 10745):
//   corpus datatypes/page/editable/TestPageVariableEditableContracts.al measured that Editable(false) on a Page variable before Run
//   opens a page whose TestPage reads Editable() No for the page and its fields, through a PageHandler, on a List. This file
//   measures the same through TestPage.Trap: a Card with a source table (Src_*) and one without (NoSrc_*), with
//   Editable(false) before Run and without it (the control), and the Card with a source table through a PageHandler (the
//   control of the route). Each read writes <TestPage Editable()><"No." Editable()><NoteField Editable()>; NoSrc_* has no
//   "No.". NoteField is bound to a page variable.
// Result (BC 27.5, 28.5 and 29.0 the same): through TestPage.Trap, Editable(false) on the Page variable before Run opens the
//   page read-only: the page and both fields read Editable() No, with a source table (NNN) and without (NN), as through a
//   PageHandler (NNN). Without Editable(false) all read Yes (YYY).
// BC versions: 27, 28, 29

table 80321 "LT PTR Head"
{
    Caption = 'LT PTR Head';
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

// A Card with a source table.
page 80321 "LT PTR Card Src"
{
    Caption = 'LT PTR Card Src';
    PageType = Card;
    SourceTable = "LT PTR Head";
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

// A Card without a source table.
page 80322 "LT PTR Card NoSrc"
{
    Caption = 'LT PTR Card NoSrc';
    PageType = Card;
    ApplicationArea = All;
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
        }
    }
    var
        Note: Text[30];
}

codeunit 80323 "LT PTR Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Row: Text;

    local procedure Initialize()
    var
        Head: Record "LT PTR Head";
    begin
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

    // The Card with a source table run through TestPage.Trap after Editable(false) on the Page variable.
    [Test]
    procedure Src_Trap()
    var
        Observer: Codeunit "Probe Observer";
        Head: Record "LT PTR Head";
        CardPage: Page "LT PTR Card Src";
        TP: TestPage "LT PTR Card Src";
    begin
        Initialize();
        Head.Get('H1');
        TP.Trap();
        CardPage.SetRecord(Head);
        CardPage.Editable(false);
        CardPage.Run();
        Observer.Observe('src', L(TP.Editable()) + L(TP."No.".Editable()) + L(TP.NoteField.Editable()));
        Observer.Expect('src', 'NNN');
        Observer.Verify();
    end;

    // The Card without a source table run through TestPage.Trap after Editable(false) on the Page variable.
    [Test]
    procedure NoSrc_Trap()
    var
        Observer: Codeunit "Probe Observer";
        CardPage: Page "LT PTR Card NoSrc";
        TP: TestPage "LT PTR Card NoSrc";
    begin
        Initialize();
        TP.Trap();
        CardPage.Editable(false);
        CardPage.Run();
        Observer.Observe('nosrc', L(TP.Editable()) + L(TP.NoteField.Editable()));
        Observer.Expect('nosrc', 'NN');
        Observer.Verify();
    end;

    // The Card with a source table run through TestPage.Trap without Editable(false) (control).
    [Test]
    procedure Src_Trap_NoEditableCall()
    var
        Observer: Codeunit "Probe Observer";
        Head: Record "LT PTR Head";
        CardPage: Page "LT PTR Card Src";
        TP: TestPage "LT PTR Card Src";
    begin
        Initialize();
        Head.Get('H1');
        TP.Trap();
        CardPage.SetRecord(Head);
        CardPage.Run();
        Observer.Observe('src', L(TP.Editable()) + L(TP."No.".Editable()) + L(TP.NoteField.Editable()));
        Observer.Expect('src', 'YYY');
        Observer.Verify();
    end;

    // The Card with a source table run with Editable(false) and read in a PageHandler (control of the route).
    [Test]
    [HandlerFunctions('SrcHandler')]
    procedure Src_Handler()
    var
        Observer: Codeunit "Probe Observer";
        Head: Record "LT PTR Head";
        CardPage: Page "LT PTR Card Src";
    begin
        Initialize();
        Head.Get('H1');
        CardPage.SetRecord(Head);
        CardPage.Editable(false);
        CardPage.Run();
        Observer.Observe('src', Row);
        Observer.Expect('src', 'NNN');
        Observer.Verify();
    end;

    [PageHandler]
    procedure SrcHandler(var TP: TestPage "LT PTR Card Src")
    begin
        Row := L(TP.Editable()) + L(TP."No.".Editable()) + L(TP.NoteField.Editable());
    end;
}
