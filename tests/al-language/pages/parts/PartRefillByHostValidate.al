// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 52760..52765 (PAG RF Header, PAG RF Line, PAG RF Lines,
//   PAG RF Card, PAG RF Read Card, PAG RF Linked Card, PAG RF LinkRead Card, PAG RF Tests)
// local object: the host page shapes (with or without a host OnAfterGetRecord and a SubPageLink) over a ListPart on a
//   temporary table are what is under test.
// Probe (follow-up of PartReadAfterHostVariableRebuild.al; al-runner issue 13065): a Card host's control over a page variable fills the
//   temporary rows of its ListPart again, from OnValidate or after its OnLookup, with no CurrPage.Update. Which rows does
//   the part show next, and has the part's OnAfterGetRecord run for them (column Computed = Qty * 10, set only there)?
// Cells: four hosts (bare; with an OnAfterGetRecord that fills the part; with a SubPageLink; with both) times four changes
//   (same rows with new values; fewer rows; fewer rows and then all again; a lookup instead of SetValue).
// Not measured: CurrPage.Update, a stored part, a part with other read triggers, a host that is not a Card, a fill from an
//   action, InsertAllowed = false or DeleteAllowed = false on the part, the part's trigger call counts and order, a part
//   standing on another row than the first when it is filled.
// BC versions: measured by the pull request's CI on 27.5, 28.5 and 29.0, with the same values on each.

table 52760 "PAG RF Header"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 52761 "PAG RF Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Header No."; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; Grp; Code[10]) { }
        field(4; Qty; Integer) { }
        field(5; Computed; Integer) { }
    }

    keys
    {
        key(PK; "Header No.", "Line No.") { Clustered = true; }
    }
}

page 52760 "PAG RF Lines"
{
    PageType = ListPart;
    SourceTable = "PAG RF Line";
    SourceTableTemporary = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Grp; Rec.Grp) { ApplicationArea = All; }
                field(Computed; Rec.Computed) { ApplicationArea = All; }
            }
        }
    }

    // Computed is never stored: only the page's read of a row sets it.
    trigger OnAfterGetRecord()
    begin
        Rec.Computed := Rec.Qty * 10;
    end;

    // Groups A (4), B (6), C (8). Blank keeps all, a group keeps that one, HIGH keeps all with 100 more.
    // Line numbers count the rows kept, so the first row always has line number 10000.
    procedure Fill(Pick: Text)
    var
        LineNo: Integer;
    begin
        Rec.Reset();
        Rec.DeleteAll(false);
        AddRow('A', 4, Pick, LineNo);
        AddRow('B', 6, Pick, LineNo);
        AddRow('C', 8, Pick, LineNo);
        if Rec.FindSet() then;
    end;

    local procedure AddRow(Grp: Code[10]; Qty: Integer; Pick: Text; var LineNo: Integer)
    begin
        if Pick = 'HIGH' then
            Qty += 100
        else
            if (Pick <> '') and (Pick <> Grp) then
                exit;
        LineNo += 10000;
        Rec.Init();
        Rec."Header No." := 'H';
        Rec."Line No." := LineNo;
        Rec.Grp := Grp;
        Rec.Qty := Qty;
        Rec.Insert(false);
    end;
}

page 52761 "PAG RF Card"
{
    PageType = Card;
    SourceTable = "PAG RF Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(PickText; PickText)
                {
                    ApplicationArea = All;

                    trigger OnLookup(var Text: Text): Boolean
                    begin
                        Text := 'B';
                        exit(true);
                    end;

                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Fill(PickText);
                    end;
                }
            }
            part(Lines; "PAG RF Lines")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.Lines.Page.Fill(PickText);
    end;

    var
        PickText: Text[50];
}

page 52762 "PAG RF Read Card"
{
    PageType = Card;
    SourceTable = "PAG RF Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(PickText; PickText)
                {
                    ApplicationArea = All;

                    trigger OnLookup(var Text: Text): Boolean
                    begin
                        Text := 'B';
                        exit(true);
                    end;

                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Fill(PickText);
                    end;
                }
            }
            part(Lines; "PAG RF Lines")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Fill(PickText);
    end;

    var
        PickText: Text[50];
}

page 52763 "PAG RF Linked Card"
{
    PageType = Card;
    SourceTable = "PAG RF Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(PickText; PickText)
                {
                    ApplicationArea = All;

                    trigger OnLookup(var Text: Text): Boolean
                    begin
                        Text := 'B';
                        exit(true);
                    end;

                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Fill(PickText);
                    end;
                }
            }
            part(Lines; "PAG RF Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Header No." = field("No.");
            }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.Lines.Page.Fill(PickText);
    end;

    var
        PickText: Text[50];
}

page 52764 "PAG RF LinkRead Card"
{
    PageType = Card;
    SourceTable = "PAG RF Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(PickText; PickText)
                {
                    ApplicationArea = All;

                    trigger OnLookup(var Text: Text): Boolean
                    begin
                        Text := 'B';
                        exit(true);
                    end;

                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Fill(PickText);
                    end;
                }
            }
            part(Lines; "PAG RF Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Header No." = field("No.");
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Fill(PickText);
    end;

    var
        PickText: Text[50];
}

codeunit 52765 "PAG RF Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure Bare_NewValues_PartRows()
    var
        Card: TestPage "PAG RF Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.PickText.SetValue('HIGH');
        Check(RowsBare(Card), 'A=1040 B=1060 C=1080 ');
    end;

    [Test]
    procedure Bare_FewerRows_PartRows()
    var
        Card: TestPage "PAG RF Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.PickText.SetValue('B');
        Check(RowsBare(Card), 'B=60 ');
    end;

    [Test]
    procedure Bare_AllRowsAgain_PartRows()
    var
        Card: TestPage "PAG RF Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.PickText.SetValue('B');
        Card.PickText.SetValue('');
        Check(RowsBare(Card), 'A=40 B=60 C=80 ');
    end;

    [Test]
    procedure Bare_Lookup_PartRows()
    var
        Card: TestPage "PAG RF Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.PickText.Lookup();
        Check(RowsBare(Card), 'B=60 ');
    end;

    [Test]
    procedure HostRead_NewValues_PartRows()
    var
        Card: TestPage "PAG RF Read Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.PickText.SetValue('HIGH');
        Check(RowsHostRead(Card), 'A=1040 B=1060 C=1080 ');
    end;

    [Test]
    procedure HostRead_FewerRows_PartRows()
    var
        Card: TestPage "PAG RF Read Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.PickText.SetValue('B');
        Check(RowsHostRead(Card), 'B=60 ');
    end;

    [Test]
    procedure HostRead_AllRowsAgain_PartRows()
    var
        Card: TestPage "PAG RF Read Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.PickText.SetValue('B');
        Card.PickText.SetValue('');
        Check(RowsHostRead(Card), 'A=40 B=60 C=80 ');
    end;

    [Test]
    procedure HostRead_Lookup_PartRows()
    var
        Card: TestPage "PAG RF Read Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.PickText.Lookup();
        Check(RowsHostRead(Card), 'B=60 ');
    end;

    [Test]
    procedure Linked_NewValues_PartRows()
    var
        Card: TestPage "PAG RF Linked Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.PickText.SetValue('HIGH');
        Check(RowsLinked(Card), 'A=1040 B=1060 C=1080 ');
    end;

    [Test]
    procedure Linked_FewerRows_PartRows()
    var
        Card: TestPage "PAG RF Linked Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.PickText.SetValue('B');
        Check(RowsLinked(Card), 'B=60 ');
    end;

    [Test]
    procedure Linked_AllRowsAgain_PartRows()
    var
        Card: TestPage "PAG RF Linked Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.PickText.SetValue('B');
        Card.PickText.SetValue('');
        Check(RowsLinked(Card), 'A=40 B=60 C=80 ');
    end;

    [Test]
    procedure Linked_Lookup_PartRows()
    var
        Card: TestPage "PAG RF Linked Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.PickText.Lookup();
        Check(RowsLinked(Card), 'B=60 ');
    end;

    [Test]
    procedure LinkedRead_NewValues_PartRows()
    var
        Card: TestPage "PAG RF LinkRead Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.PickText.SetValue('HIGH');
        Check(RowsLinkedRead(Card), 'A=1040 B=1060 C=1080 ');
    end;

    [Test]
    procedure LinkedRead_FewerRows_PartRows()
    var
        Card: TestPage "PAG RF LinkRead Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.PickText.SetValue('B');
        Check(RowsLinkedRead(Card), 'B=60 ');
    end;

    [Test]
    procedure LinkedRead_AllRowsAgain_PartRows()
    var
        Card: TestPage "PAG RF LinkRead Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.PickText.SetValue('B');
        Card.PickText.SetValue('');
        Check(RowsLinkedRead(Card), 'A=40 B=60 C=80 ');
    end;

    [Test]
    procedure LinkedRead_Lookup_PartRows()
    var
        Card: TestPage "PAG RF LinkRead Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.PickText.Lookup();
        Check(RowsLinkedRead(Card), 'B=60 ');
    end;

    local procedure Initialize()
    var
        Header: Record "PAG RF Header";
    begin
        Header.DeleteAll();
        Header."No." := 'H';
        Header.Insert();
        // The pages of one test run in transactions of their own.
        Commit();
    end;

    local procedure Check(Actual: Text; Expected: Text)
    begin
        Observer.Observe('rows', Actual);
        Observer.Expect('rows', Expected);
        Observer.Verify();
    end;

    // Skips the blank new line an editable part offers after its last row.
    local procedure RowsBare(var Card: TestPage "PAG RF Card") Result: Text
    begin
        if not Card.Lines.First() then
            exit;
        repeat
            if Card.Lines.Grp.Value() <> '' then
                Result += Card.Lines.Grp.Value() + '=' + Card.Lines.Computed.Value() + ' ';
        until not Card.Lines.Next();
    end;

    // Skips the blank new line an editable part offers after its last row.
    local procedure RowsHostRead(var Card: TestPage "PAG RF Read Card") Result: Text
    begin
        if not Card.Lines.First() then
            exit;
        repeat
            if Card.Lines.Grp.Value() <> '' then
                Result += Card.Lines.Grp.Value() + '=' + Card.Lines.Computed.Value() + ' ';
        until not Card.Lines.Next();
    end;

    // Skips the blank new line an editable part offers after its last row.
    local procedure RowsLinked(var Card: TestPage "PAG RF Linked Card") Result: Text
    begin
        if not Card.Lines.First() then
            exit;
        repeat
            if Card.Lines.Grp.Value() <> '' then
                Result += Card.Lines.Grp.Value() + '=' + Card.Lines.Computed.Value() + ' ';
        until not Card.Lines.Next();
    end;

    // Skips the blank new line an editable part offers after its last row.
    local procedure RowsLinkedRead(var Card: TestPage "PAG RF LinkRead Card") Result: Text
    begin
        if not Card.Lines.First() then
            exit;
        repeat
            if Card.Lines.Grp.Value() <> '' then
                Result += Card.Lines.Grp.Value() + '=' + Card.Lines.Computed.Value() + ' ';
        until not Card.Lines.Next();
    end;
}
