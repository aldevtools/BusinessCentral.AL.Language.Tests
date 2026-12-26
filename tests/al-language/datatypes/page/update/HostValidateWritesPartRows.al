// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-designing-parts
// Scope: in-scope. A TestPage Card host whose field's OnValidate writes the rows of the table its ListPart shows, with no CurrPage.Update and
//   no SaveRecord anywhere: what the part shows at the next read.
// Fixtures used: Probe Observer (codeunit 69160); SH Trace (codeunit 53001); own objects 96220 to 96229 (LT PVW *)
// Probe: al-runner issue 11038, found by Microsoft's "ERM Fixed Asset Card" test. Pinned nearby, not this shape: the same write followed by the
//   host's own CurrPage.Update (lt-th-part-update-cursor/WfHostUpdatePartRow.al, issue 7194); a card action that writes the part's rows without
//   CurrPage.Update (datatypes/testpart/data-type/Y17ExprRefresh.al, RF_CardAction_CallsPartProcedure); a FactBox fed from the host's OnAfterGetCurrRecord,
//   which stays on the old value without CurrPage.Update (datatypes/page/update/TestPageUpdate.al).
// Rows: heads H1 (OLD1) and H2 (OLD2). Lines H1/B (OLD1, 1), H1/E (NEW2, 5), H2/B (OLD2, 2), H2/D (OLD2, 3). Each cell opens the card, filters it
//   to H2, reads the part (except P2), resets the trace, sets one host field, and then observes:
//   part: Book/Group Code/Qty of the part's row at the first read after the edit; rows: every row of the part from First() on;
//   setvalue log and read log: the part's OnAfterGetRecord (agr) and OnAfterGetCurrRecord (agcr) during the SetValue and during that first read;
//   stored: every stored line.
// Cells (one test each):
//   P1 ModifyAll: "Group Code" validates Line.ModifyAll("Group Code") over the head's lines (the issue's shape, part read first).
//   P2 ModifyAll, no part read before the edit.
//   P3 Modify of one row: "Qty One" validates Get(H2, B), Qty := the value, Modify.
//   P4 Insert: "Add Line" validates the insert of H2/C (OLD2, 9).
//   P5 Delete of the part's row: "Drop Line" validates the delete of H2/B.
//   P6 Control: "Other Code" validates ModifyAll over H1's lines, not the part's.
//   P7 Control: "Note" validates nothing that writes a line.
//   P8 The part is linked on the edited field: card "LT PVW Link Card", SubPageLink "Group Code" = field("Link Code"); "Link Code" has no trigger.
//   P9 A part with no link: card "LT PVW Free Card"; "All Code" validates ModifyAll("Group Code") over every line.
//   Host page type and visibility, each with the P1 edit ("Group Code", ModifyAll over the head's lines):
//   D1 Document host ("LT PVW Doc"), part read first. D2 Document host, no part read before the edit.
//   L1 ListPlus host ("LT PVW ListPlus"), part read first.
//   V1 Card host ("LT PVW Later Card") whose part has Visible = Multi; a field's OnDrillDown sets Multi and calls CurrPage.Update(false),
//     then the part is read and the edit made (the issue's D shape).
//   Controls from the maintainer's plan on issue 11038 (the part's own write; both are reported to pass on the runner and on BC: the part
//     shows the new value):
//   E  The part's own action: "Set group" on the part page ("LT PVW Lines") sets the row's Group Code to ACT and modifies the row; the Card
//     host "LT PVW Card", part read first, then Card.Lines.SetGroupAction.Invoke().
//   F  A validate on a part field: the part page's Group Code field validates by writing the Group Code of the head's other lines
//     (ModifyAll); the Card host, part read first, then Card.Lines."Group Code".SetValue('F1').
//   E and F read the part row, every row of the part, and the stored lines (no trigger log).
// Readings, the same on 27.5, 28.5 and 29.0 (all 15 tests pass on each: run 50842706866, the green run of the commit before this one):
//   in every cell the part shows the stored rows after the host's write (P1 to P5, P9, D1, D2, L1, V1, E and F), the old row where
//   nothing it shows was written (P6, P7), and the rows of the new link in P8.
// Trigger log (setvalue log): any statement that writes to the part's table reloads the part, whichever rows it wrote, and nothing
//   runs when no statement wrote to that table. P6 writes H1's rows and its log is a pass over H2's rows (agr B;agr D;agr B;agr B;agcr
//   B;); P7 writes no line and its log is empty. P4 inserts C and its log ends in agcr C, while the part reads B afterwards.
// P3, P4 and P5 differ in the log: Modify of the shown row gives agr B;agcr B;, Insert of C gives agr C;agr C;agcr C;, and Delete of
//   the shown row gives agr D;agr D;agcr D;. For the delete, BC read the first remaining row (D) because no row came before the shown
//   one.
// A part's rows loop (First, Next) ends with one more empty row, the row after the last one: it is the final '//0;' in each rows
//   value.
// Not measured: CurrPage.Update(true), a Commit inside the validate, a second part on the host, a part page extension, another
//   company, a part with its own filter (SetTableView or SetRange on the part).
// BC versions: 27, 28, 29 by CI

// local object: the host table's field triggers write the part's rows, which is what this file measures.
table 96220 "LT PVW Head"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "Group Code"; Code[20])
        {
            trigger OnValidate()
            var
                Line: Record "LT PVW Line";
            begin
                Line.SetRange("Head No.", "No.");
                Line.ModifyAll("Group Code", "Group Code");
            end;
        }
        field(3; "Qty One"; Integer)
        {
            trigger OnValidate()
            var
                Line: Record "LT PVW Line";
            begin
                Line.Get("No.", 'B');
                Line.Qty := "Qty One";
                Line.Modify();
            end;
        }
        field(4; "Add Line"; Boolean)
        {
            trigger OnValidate()
            var
                Line: Record "LT PVW Line";
            begin
                Line."Head No." := "No.";
                Line.Book := 'C';
                Line."Group Code" := 'OLD2';
                Line.Qty := 9;
                Line.Insert();
            end;
        }
        field(5; "Drop Line"; Boolean)
        {
            trigger OnValidate()
            var
                Line: Record "LT PVW Line";
            begin
                Line.Get("No.", 'B');
                Line.Delete();
            end;
        }
        field(6; "Other Code"; Code[20])
        {
            trigger OnValidate()
            var
                Line: Record "LT PVW Line";
            begin
                Line.SetRange("Head No.", 'H1');
                Line.ModifyAll("Group Code", "Other Code");
            end;
        }
        field(7; Note; Text[30])
        {
            trigger OnValidate()
            begin
                Note := UpperCase(Note);
            end;
        }
        field(8; "Link Code"; Code[20]) { }
        field(9; "All Code"; Code[20])
        {
            trigger OnValidate()
            var
                Line: Record "LT PVW Line";
            begin
                Line.ModifyAll("Group Code", "All Code");
            end;
        }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// local object: the table the part shows; its rows are what the host's triggers write and the part reads.
table 96221 "LT PVW Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Head No."; Code[20]) { }
        field(2; Book; Code[10]) { }
        field(3; "Group Code"; Code[20]) { }
        field(4; Qty; Integer) { }
    }

    keys
    {
        key(PK; "Head No.", Book) { Clustered = true; }
    }
}

// local object: the part page: its OnAfterGetRecord and OnAfterGetCurrRecord triggers, its field validate and its action are what the file measures.
page 96222 "LT PVW Lines"
{
    PageType = ListPart;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PVW Line";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Book; Rec.Book) { }
                field("Group Code"; Rec."Group Code")
                {
                    trigger OnValidate()
                    var
                        Sibling: Record "LT PVW Line";
                    begin
                        Sibling.SetRange("Head No.", Rec."Head No.");
                        Sibling.SetFilter(Book, '<>%1', Rec.Book);
                        Sibling.ModifyAll("Group Code", Rec."Group Code");
                    end;
                }
                field(Qty; Rec.Qty) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(SetGroupAction)
            {
                Caption = 'Set group';
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec."Group Code" := 'ACT';
                    Rec.Modify();
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('agr ' + Rec.Book);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('agcr ' + Rec.Book);
    end;
}

// local object: a Card host whose part is read at the edit.
page 96223 "LT PVW Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PVW Head";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Group Code"; Rec."Group Code") { }
                field("Qty One"; Rec."Qty One") { }
                field("Add Line"; Rec."Add Line") { }
                field("Drop Line"; Rec."Drop Line") { }
                field("Other Code"; Rec."Other Code") { }
                field(Note; Rec.Note) { }
            }
            part(Lines; "LT PVW Lines")
            {
                SubPageLink = "Head No." = field("No.");
            }
        }
    }
}

// local object: a Card host whose part is linked on the edited field (SubPageLink).
page 96224 "LT PVW Link Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PVW Head";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Link Code"; Rec."Link Code") { }
            }
            part(Lines; "LT PVW Lines")
            {
                SubPageLink = "Group Code" = field("Link Code");
            }
        }
    }
}

// local object: a Card host whose part has no link.
page 96225 "LT PVW Free Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PVW Head";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("All Code"; Rec."All Code") { }
            }
            part(Lines; "LT PVW Lines") { }
        }
    }
}

// local object: a Document host for the same edit.
page 96227 "LT PVW Doc"
{
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PVW Head";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Group Code"; Rec."Group Code") { }
            }
            part(Lines; "LT PVW Lines")
            {
                SubPageLink = "Head No." = field("No.");
            }
        }
    }
}

// local object: a ListPlus host for the same edit.
page 96228 "LT PVW ListPlus"
{
    PageType = ListPlus;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PVW Head";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Group Code"; Rec."Group Code") { }
            }
            part(Lines; "LT PVW Lines")
            {
                SubPageLink = "Head No." = field("No.");
            }
        }
    }
}

// local object: a Card host whose part becomes visible later (Visible = Multi).
page 96229 "LT PVW Later Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PVW Head";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Group Code"; Rec."Group Code") { }
                field(ShowLines; ShowLinesTxt)
                {
                    Editable = false;

                    trigger OnDrillDown()
                    begin
                        Multi := true;
                        CurrPage.Update(false);
                    end;
                }
            }
            part(Lines; "LT PVW Lines")
            {
                SubPageLink = "Head No." = field("No.");
                Visible = Multi;
            }
        }
    }

    var
        Multi: Boolean;
        ShowLinesTxt: Label 'Lines';
}

codeunit 96226 "LT PVW Part Rows Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";

    local procedure Initialize()
    var
        Head: Record "LT PVW Head";
        Line: Record "LT PVW Line";
    begin
        Line.DeleteAll();
        Head.DeleteAll();
        AddHead('H1', 'OLD1');
        AddHead('H2', 'OLD2');
        AddLine('H1', 'B', 'OLD1', 1);
        AddLine('H1', 'E', 'NEW2', 5);
        AddLine('H2', 'B', 'OLD2', 2);
        AddLine('H2', 'D', 'OLD2', 3);
        Log.Reset();
    end;

    local procedure AddHead(No: Code[20]; GroupCode: Code[20])
    var
        Head: Record "LT PVW Head";
    begin
        Head."No." := No;
        Head."Group Code" := GroupCode;
        Head."Link Code" := GroupCode;
        Head.Insert();
    end;

    local procedure AddLine(HeadNo: Code[20]; Book: Code[10]; GroupCode: Code[20]; Qty: Integer)
    var
        Line: Record "LT PVW Line";
    begin
        Line."Head No." := HeadNo;
        Line.Book := Book;
        Line."Group Code" := GroupCode;
        Line.Qty := Qty;
        Line.Insert();
    end;

    local procedure Stored() Result: Text
    var
        Line: Record "LT PVW Line";
    begin
        if Line.FindSet() then
            repeat
                Result += Line."Head No." + '/' + Line.Book + '/' + Line."Group Code" + '/' + Format(Line.Qty) + ';';
            until Line.Next() = 0;
    end;

    local procedure OpenOnH2(var Card: TestPage "LT PVW Card"; ReadFirst: Boolean)
    begin
        Card.OpenEdit();
        Card.Filter.SetFilter("No.", 'H2');
        if ReadFirst then
            Observer.Observe('before', Card.Lines.Book.Value() + '/' + Card.Lines."Group Code".Value() + '/' + Card.Lines.Qty.Value());
        Log.Take();
    end;

    local procedure ObserveAfter(var Card: TestPage "LT PVW Card")
    var
        Rows: Text;
    begin
        Observer.Observe('setvalue log', Log.Take());
        Observer.Observe('part', Card.Lines.Book.Value() + '/' + Card.Lines."Group Code".Value() + '/' + Card.Lines.Qty.Value());
        Observer.Observe('read log', Log.Take());
        if Card.Lines.First() then
            repeat
                Rows += Card.Lines.Book.Value() + '/' + Card.Lines."Group Code".Value() + '/' + Card.Lines.Qty.Value() + ';';
            until not Card.Lines.Next();
        Observer.Observe('rows', Rows);
        Card.Close();
        Observer.Observe('stored', Stored());
    end;

    // CLAIM: after the host's OnValidate runs ModifyAll over the part's rows, the part shows NEW2 on its row.
    [Test]
    procedure PartRows_ModifyAll_PartReadFirst()
    var
        Card: TestPage "LT PVW Card";
    begin
        Initialize();
        OpenOnH2(Card, true);
        Card."Group Code".SetValue('NEW2');
        ObserveAfter(Card);
        Observer.Expect('before', 'B/OLD2/2');
        Observer.Expect('setvalue log', 'agr B;agr D;agr B;agr B;agcr B;');
        Observer.Expect('part', 'B/NEW2/2');
        Observer.Expect('read log', '');
        Observer.Expect('rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1/1;H1/E/NEW2/5;H2/B/NEW2/2;H2/D/NEW2/3;');
        Observer.Verify();
    end;

    // CLAIM: the same edit with no part read before it: the part shows NEW2.
    [Test]
    procedure PartRows_ModifyAll_NoReadBefore()
    var
        Card: TestPage "LT PVW Card";
    begin
        Initialize();
        OpenOnH2(Card, false);
        Card."Group Code".SetValue('NEW2');
        ObserveAfter(Card);
        Observer.Expect('setvalue log', 'agr B;agr D;agr B;agr B;agcr B;');
        Observer.Expect('part', 'B/NEW2/2');
        Observer.Expect('read log', '');
        Observer.Expect('rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1/1;H1/E/NEW2/5;H2/B/NEW2/2;H2/D/NEW2/3;');
        Observer.Verify();
    end;

    // CLAIM: after a Modify of the part's row in the host's OnValidate, the part shows the new Qty 7.
    [Test]
    procedure PartRows_ModifyOneRow()
    var
        Card: TestPage "LT PVW Card";
    begin
        Initialize();
        OpenOnH2(Card, true);
        Card."Qty One".SetValue(7);
        ObserveAfter(Card);
        Observer.Expect('before', 'B/OLD2/2');
        Observer.Expect('setvalue log', 'agr B;agcr B;');
        Observer.Expect('part', 'B/OLD2/7');
        Observer.Expect('read log', '');
        Observer.Expect('rows', 'B/OLD2/7;D/OLD2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1/1;H1/E/NEW2/5;H2/B/OLD2/7;H2/D/OLD2/3;');
        Observer.Verify();
    end;

    // CLAIM: after an Insert of H2/C in the host's OnValidate, the part stays on B and lists C.
    [Test]
    procedure PartRows_InsertRow()
    var
        Card: TestPage "LT PVW Card";
    begin
        Initialize();
        OpenOnH2(Card, true);
        Card."Add Line".SetValue(true);
        ObserveAfter(Card);
        Observer.Expect('before', 'B/OLD2/2');
        Observer.Expect('setvalue log', 'agr C;agr C;agcr C;');
        Observer.Expect('part', 'B/OLD2/2');
        Observer.Expect('read log', '');
        Observer.Expect('rows', 'B/OLD2/2;D/OLD2/3;C/OLD2/9;//0;');
        Observer.Expect('stored', 'H1/B/OLD1/1;H1/E/NEW2/5;H2/B/OLD2/2;H2/C/OLD2/9;H2/D/OLD2/3;');
        Observer.Verify();
    end;

    // CLAIM: after a Delete of the part's row B in the host's OnValidate, the part shows D.
    [Test]
    procedure PartRows_DeleteShownRow()
    var
        Card: TestPage "LT PVW Card";
    begin
        Initialize();
        OpenOnH2(Card, true);
        Card."Drop Line".SetValue(true);
        ObserveAfter(Card);
        Observer.Expect('before', 'B/OLD2/2');
        Observer.Expect('setvalue log', 'agr D;agr D;agcr D;');
        Observer.Expect('part', 'D/OLD2/3');
        Observer.Expect('read log', '');
        Observer.Expect('rows', 'D/OLD2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1/1;H1/E/NEW2/5;H2/D/OLD2/3;');
        Observer.Verify();
    end;

    // CLAIM: control: a ModifyAll over the other head's lines leaves the part on B/OLD2/2.
    [Test]
    procedure PartRows_OtherHeadRows_Control()
    var
        Card: TestPage "LT PVW Card";
    begin
        Initialize();
        OpenOnH2(Card, true);
        Card."Other Code".SetValue('X1');
        ObserveAfter(Card);
        Observer.Expect('before', 'B/OLD2/2');
        Observer.Expect('setvalue log', 'agr B;agr D;agr B;agr B;agcr B;');
        Observer.Expect('part', 'B/OLD2/2');
        Observer.Expect('read log', '');
        Observer.Expect('rows', 'B/OLD2/2;D/OLD2/3;//0;');
        Observer.Expect('stored', 'H1/B/X1/1;H1/E/X1/5;H2/B/OLD2/2;H2/D/OLD2/3;');
        Observer.Verify();
    end;

    // CLAIM: control: an OnValidate that writes no line leaves the part on B/OLD2/2.
    [Test]
    procedure PartRows_NoLineWrite_Control()
    var
        Card: TestPage "LT PVW Card";
    begin
        Initialize();
        OpenOnH2(Card, true);
        Card.Note.SetValue('abc');
        ObserveAfter(Card);
        Observer.Expect('before', 'B/OLD2/2');
        Observer.Expect('setvalue log', '');
        Observer.Expect('part', 'B/OLD2/2');
        Observer.Expect('read log', '');
        Observer.Expect('rows', 'B/OLD2/2;D/OLD2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1/1;H1/E/NEW2/5;H2/B/OLD2/2;H2/D/OLD2/3;');
        Observer.Verify();
    end;

    // CLAIM: a part linked on the edited field shows the rows of the new link value: H1/E, the only line of group NEW2.
    [Test]
    procedure PartRows_LinkedOnEditedField()
    var
        Card: TestPage "LT PVW Link Card";
        Rows: Text;
    begin
        Initialize();
        Card.OpenEdit();
        Card.Filter.SetFilter("No.", 'H2');
        Observer.Observe('before', Card.Lines.Book.Value() + '/' + Card.Lines."Group Code".Value() + '/' + Card.Lines.Qty.Value());
        Log.Take();
        Card."Link Code".SetValue('NEW2');
        Observer.Observe('part', Card.Lines.Book.Value() + '/' + Card.Lines."Group Code".Value() + '/' + Card.Lines.Qty.Value());
        if Card.Lines.First() then
            repeat
                Rows += Card.Lines.Book.Value() + '/' + Card.Lines."Group Code".Value() + '/' + Card.Lines.Qty.Value() + ';';
            until not Card.Lines.Next();
        Observer.Observe('rows', Rows);
        Card.Close();
        Observer.Expect('before', 'B/OLD2/2');
        Observer.Expect('part', 'E/NEW2/5');
        Observer.Expect('rows', 'E/NEW2/5;//0;');
        Observer.Verify();
    end;

    // CLAIM: a part with no link, on its first row H1/B, shows ALL after the host's ModifyAll over every line.
    [Test]
    procedure PartRows_UnlinkedPart_ModifyAll()
    var
        Card: TestPage "LT PVW Free Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.Filter.SetFilter("No.", 'H2');
        Observer.Observe('before', Card.Lines.Book.Value() + '/' + Card.Lines."Group Code".Value() + '/' + Card.Lines.Qty.Value());
        Card."All Code".SetValue('ALL');
        Observer.Observe('part', Card.Lines.Book.Value() + '/' + Card.Lines."Group Code".Value() + '/' + Card.Lines.Qty.Value());
        Card.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('before', 'B/OLD1/1');
        Observer.Expect('part', 'B/ALL/1');
        Observer.Expect('stored', 'H1/B/ALL/1;H1/E/ALL/5;H2/B/ALL/2;H2/D/ALL/3;');
        Observer.Verify();
    end;

    // CLAIM: E, control: the part's own action sets the Group Code of the row the part shows; the part shows ACT.
    [Test]
    procedure PartRows_PartAction_Control()
    var
        Card: TestPage "LT PVW Card";
        Rows: Text;
    begin
        Initialize();
        OpenOnH2(Card, true);
        Card.Lines.SetGroupAction.Invoke();
        Observer.Observe('part', Card.Lines.Book.Value() + '/' + Card.Lines."Group Code".Value() + '/' + Card.Lines.Qty.Value());
        if Card.Lines.First() then
            repeat
                Rows += Card.Lines.Book.Value() + '/' + Card.Lines."Group Code".Value() + '/' + Card.Lines.Qty.Value() + ';';
            until not Card.Lines.Next();
        Observer.Observe('rows', Rows);
        Card.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('before', 'B/OLD2/2');
        Observer.Expect('part', 'B/ACT/2');
        Observer.Expect('rows', 'B/ACT/2;D/OLD2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1/1;H1/E/NEW2/5;H2/B/ACT/2;H2/D/OLD2/3;');
        Observer.Verify();
    end;

    // CLAIM: F, control: a validate on the part's Group Code field writes the sibling rows; the part shows F1 on its row and on
    // the sibling.
    [Test]
    procedure PartRows_PartFieldValidateWritesSiblings_Control()
    var
        Card: TestPage "LT PVW Card";
        Rows: Text;
    begin
        Initialize();
        OpenOnH2(Card, true);
        Card.Lines."Group Code".SetValue('F1');
        Observer.Observe('part', Card.Lines.Book.Value() + '/' + Card.Lines."Group Code".Value() + '/' + Card.Lines.Qty.Value());
        if Card.Lines.First() then
            repeat
                Rows += Card.Lines.Book.Value() + '/' + Card.Lines."Group Code".Value() + '/' + Card.Lines.Qty.Value() + ';';
            until not Card.Lines.Next();
        Observer.Observe('rows', Rows);
        Card.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('before', 'B/OLD2/2');
        Observer.Expect('part', 'B/F1/2');
        Observer.Expect('rows', 'B/F1/2;D/F1/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1/1;H1/E/NEW2/5;H2/B/F1/2;H2/D/F1/3;');
        Observer.Verify();
    end;

    // CLAIM: on a Document host, after the P1 edit, the part shows NEW2 on its row.
    [Test]
    procedure PartRows_DocumentHost_PartReadFirst()
    var
        Card: TestPage "LT PVW Doc";
    begin
        Initialize();
        Card.OpenEdit();
        Card.Filter.SetFilter("No.", 'H2');
        Observer.Observe('before', Card.Lines.Book.Value() + '/' + Card.Lines."Group Code".Value() + '/' + Card.Lines.Qty.Value());
        Card."Group Code".SetValue('NEW2');
        Observer.Observe('part', Card.Lines.Book.Value() + '/' + Card.Lines."Group Code".Value() + '/' + Card.Lines.Qty.Value());
        Card.Close();
        Observer.Expect('before', 'B/OLD2/2');
        Observer.Expect('part', 'B/NEW2/2');
        Observer.Verify();
    end;

    // CLAIM: on a Document host with no part read before the edit, the part shows NEW2.
    [Test]
    procedure PartRows_DocumentHost_NoReadBefore()
    var
        Card: TestPage "LT PVW Doc";
    begin
        Initialize();
        Card.OpenEdit();
        Card.Filter.SetFilter("No.", 'H2');
        Card."Group Code".SetValue('NEW2');
        Observer.Observe('part', Card.Lines.Book.Value() + '/' + Card.Lines."Group Code".Value() + '/' + Card.Lines.Qty.Value());
        Card.Close();
        Observer.Expect('part', 'B/NEW2/2');
        Observer.Verify();
    end;

    // CLAIM: on a ListPlus host, after the P1 edit, the part shows NEW2 on its row.
    [Test]
    procedure PartRows_ListPlusHost_PartReadFirst()
    var
        Card: TestPage "LT PVW ListPlus";
    begin
        Initialize();
        Card.OpenEdit();
        Card.Filter.SetFilter("No.", 'H2');
        Observer.Observe('before', Card.Lines.Book.Value() + '/' + Card.Lines."Group Code".Value() + '/' + Card.Lines.Qty.Value());
        Card."Group Code".SetValue('NEW2');
        Observer.Observe('part', Card.Lines.Book.Value() + '/' + Card.Lines."Group Code".Value() + '/' + Card.Lines.Qty.Value());
        Card.Close();
        Observer.Expect('before', 'B/OLD2/2');
        Observer.Expect('part', 'B/NEW2/2');
        Observer.Verify();
    end;

    // CLAIM: a part made visible later (drilldown, CurrPage.Update(false)) and read before the P1 edit shows NEW2 after it.
    [Test]
    procedure PartRows_LaterVisiblePart_PartReadFirst()
    var
        Card: TestPage "LT PVW Later Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.Filter.SetFilter("No.", 'H2');
        Card.ShowLines.DrillDown();
        Observer.Observe('before', Card.Lines.Book.Value() + '/' + Card.Lines."Group Code".Value() + '/' + Card.Lines.Qty.Value());
        Card."Group Code".SetValue('NEW2');
        Observer.Observe('part', Card.Lines.Book.Value() + '/' + Card.Lines."Group Code".Value() + '/' + Card.Lines.Qty.Value());
        Card.Close();
        Observer.Expect('before', 'B/OLD2/2');
        Observer.Expect('part', 'B/NEW2/2');
        Observer.Verify();
    end;
}
