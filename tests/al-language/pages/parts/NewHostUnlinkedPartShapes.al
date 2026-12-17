// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); SH Trace (codeunit 53001)
// local object: the host table's OnInsert, the host pages' parts and the page triggers are under test (tables 78018 and 78019,
//   log codeunit 78020, pages 78021-78029, 78033, 78035 and 78036, test codeunit 78034).
// Probe: a TestPage opened with OpenNew on a host whose part has NO link (no SubPageLink): which first calls on the part insert
//   the new, unsaved host, and what runs then. NewHostUnlinkedPartRead.al (codeunit 78017) measures Visible() of the part on a
//   ListPlus, a Card and a Document host and Editable() on a ListPlus host (`read_log = [H.OnInsert:;]`, 1 host row). This file
//   measures the neighbors an al-runner fix needs (al-runner issue 10488):
//   - Editable() of the part on a Card and a Document host;
//   - a second Visible() after the first;
//   - a lines table that already holds a row (the unlinked part shows it);
//   - Visible(), Value() and Editable() of a column of the part, and First() and Last() of the part;
//   - a part whose only property besides ApplicationArea is a SubPageView;
//   - a CardPart in area(FactBoxes) of a Card host, a CardPart in area(Content) and a ListPart in area(FactBoxes);
//   - host and part pages whose triggers log (OnOpenPage, OnNewRecord, OnInsertRecord, OnAfterGetRecord,
//     OnAfterGetCurrRecord), on a ListPlus and a Document host, with a no-read control;
//   - after the read that inserted the host, a host field and the host's key typed, then Close.
//   Asserted per cell: the read's answer, the log and the host rows right after the read, and again after Close.
// Skipped: a field-linked part (pinned by PartLineBeforeHostKey.al R6920_*); a host whose OnInsert raises (pinned for the
//   field-linked part by R7031_*).
// BC versions: 27-29

table 78018 "LT NX Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('H.OnInsert:' + "No." + '/' + Name);
    end;

    trigger OnModify()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('H.OnModify:' + "No." + '/' + Name);
    end;
}

table 78019 "LT NX Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Line No."; Integer) { DataClassification = SystemMetadata; }
        field(2; Note; Text[30]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Line No.") { Clustered = true; }
    }
}

page 78021 "LT NX Lines"
{
    PageType = ListPart;
    SourceTable = "LT NX Line";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }
}

page 78022 "LT NX Traced Lines"
{
    PageType = ListPart;
    SourceTable = "LT NX Line";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('L.OnOpenPage');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('L.OnNewRecord');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('L.OnAfterGetRecord:' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('L.OnAfterGetCurrRecord:' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
}

page 78023 "LT NX Info"
{
    PageType = CardPart;
    SourceTable = "LT NX Line";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Line No."; Rec."Line No.") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
        }
    }
}

page 78024 "LT NX ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NX Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "LT NX Lines") { ApplicationArea = All; }
        }
    }
}

page 78025 "LT NX Card"
{
    PageType = Card;
    SourceTable = "LT NX Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "LT NX Lines") { ApplicationArea = All; }
        }
    }
}

page 78026 "LT NX Document"
{
    PageType = Document;
    SourceTable = "LT NX Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "LT NX Lines") { ApplicationArea = All; }
        }
    }
}

page 78027 "LT NX View ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NX Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "LT NX Lines")
            {
                ApplicationArea = All;
                SubPageView = where(Note = const('A'));
            }
        }
    }
}

page 78028 "LT NX FactBox Card"
{
    PageType = Card;
    SourceTable = "LT NX Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NX Info") { ApplicationArea = All; }
        }
    }
}

page 78029 "LT NX Traced ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NX Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "LT NX Traced Lines") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('P.OnOpenPage');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('P.OnNewRecord');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('P.OnInsertRecord:' + Rec."No.");
        exit(true);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('P.OnAfterGetRecord:' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('P.OnAfterGetCurrRecord:' + Rec."No.");
    end;

    var
        Log: Codeunit "SH Trace";
}

page 78033 "LT NX Traced Document"
{
    PageType = Document;
    SourceTable = "LT NX Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "LT NX Traced Lines") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('P.OnOpenPage');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('P.OnNewRecord');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('P.OnInsertRecord:' + Rec."No.");
        exit(true);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('P.OnAfterGetRecord:' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('P.OnAfterGetCurrRecord:' + Rec."No.");
    end;

    var
        Log: Codeunit "SH Trace";
}

page 78035 "LT NX CardPart Card"
{
    PageType = Card;
    SourceTable = "LT NX Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Info; "LT NX Info") { ApplicationArea = All; }
        }
    }
}

page 78036 "LT NX ListFactBox Card"
{
    PageType = Card;
    SourceTable = "LT NX Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Lines; "LT NX Lines") { ApplicationArea = All; }
        }
    }
}

codeunit 78034 "LT NX Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";

    local procedure Initialize()
    var
        Host: Record "LT NX Host";
        Line: Record "LT NX Line";
    begin
        Host.DeleteAll();
        Line.DeleteAll();
        Log.Take();
        Clear(Observer);
    end;

    local procedure AddLine()
    var
        Line: Record "LT NX Line";
    begin
        Line."Line No." := 10000;
        Line.Note := 'A';
        Line.Insert();
    end;

    local procedure Rows(): Text
    var
        Host: Record "LT NX Host";
        Result: Text;
    begin
        Result := Format(Host.Count());
        if Host.FindSet() then
            repeat
                Result += '|' + Host."No." + '/' + Host.Name;
            until Host.Next() = 0;
        exit(Result);
    end;

    local procedure Answer(Value: Boolean): Text
    begin
        if Value then
            exit('true');
        exit('false');
    end;

    local procedure Expect(Open: Text; Read: Text; ReadLog: Text; ReadRows: Text; CloseLog: Text; CloseRows: Text)
    begin
        Observer.Expect('open', Open);
        Observer.Expect('read', Read);
        Observer.Expect('read_log', ReadLog);
        Observer.Expect('read_rows', ReadRows);
        Observer.Expect('close_log', CloseLog);
        Observer.Expect('close_rows', CloseRows);
        Observer.Verify();
    end;

    // ---- Editable() of the part on a Card and a Document host ----

    [Test]
    procedure NewHostUnlinkedPart_Card_PartEditable()
    var
        P: TestPage "LT NX Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Expect('[]', 'true', '[H.OnInsert:/;]', '1|/', '[]', '1|/');
    end;

    [Test]
    procedure NewHostUnlinkedPart_Document_PartEditable()
    var
        P: TestPage "LT NX Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Expect('[]', 'true', '[H.OnInsert:/;]', '1|/', '[]', '1|/');
    end;

    // ---- a second Visible() after the first ----

    [Test]
    procedure NewHostUnlinkedPart_ListPlus_PartVisibleTwice()
    var
        P: TestPage "LT NX ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('first', Answer(P.Lines.Visible()));
        Observer.Observe('first_log', '[' + Log.Take() + ']');
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('first', 'true');
        Observer.Expect('first_log', '[H.OnInsert:/;]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    // ---- the lines table holds a row ----

    [Test]
    procedure NewHostUnlinkedPart_ListPlus_LineExists_PartVisible()
    var
        P: TestPage "LT NX ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddLine();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read', Answer(P.Lines.Visible()) + ':' + P.Lines.Note.Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Expect('[]', 'true:A', '[H.OnInsert:/;]', '1|/', '[]', '1|/');
    end;

    [Test]
    procedure NewHostUnlinkedPart_Document_LineExists_PartVisible()
    var
        P: TestPage "LT NX Document";
    begin
        Log.Reset();
        Initialize();
        AddLine();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read', Answer(P.Lines.Visible()) + ':' + P.Lines.Note.Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Expect('[]', 'true:A', '[H.OnInsert:/;]', '1|/', '[]', '1|/');
    end;

    // ---- Visible() of a column of the part ----

    [Test]
    procedure NewHostUnlinkedPart_ListPlus_ColumnVisible()
    var
        P: TestPage "LT NX ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read', Answer(P.Lines.Note.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Expect('[]', 'true', '[H.OnInsert:/;]', '1|/', '[]', '1|/');
    end;

    [Test]
    procedure NewHostUnlinkedPart_Card_ColumnVisible()
    var
        P: TestPage "LT NX Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read', Answer(P.Lines.Note.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Expect('[]', 'true', '[H.OnInsert:/;]', '1|/', '[]', '1|/');
    end;

    [Test]
    procedure NewHostUnlinkedPart_Document_ColumnVisible()
    var
        P: TestPage "LT NX Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read', Answer(P.Lines.Note.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Expect('[]', 'true', '[H.OnInsert:/;]', '1|/', '[]', '1|/');
    end;

    // ---- Value() of a column of the part ----

    [Test]
    procedure NewHostUnlinkedPart_ListPlus_ColumnValue()
    var
        P: TestPage "LT NX ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Expect('[]', '<>', '[H.OnInsert:/;]', '1|/', '[]', '1|/');
    end;

    [Test]
    procedure NewHostUnlinkedPart_Card_ColumnValue()
    var
        P: TestPage "LT NX Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Expect('[]', '<>', '[H.OnInsert:/;]', '1|/', '[]', '1|/');
    end;

    [Test]
    procedure NewHostUnlinkedPart_Document_ColumnValue()
    var
        P: TestPage "LT NX Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Expect('[]', '<>', '[H.OnInsert:/;]', '1|/', '[]', '1|/');
    end;

    // ---- First() of the part ----

    [Test]
    procedure NewHostUnlinkedPart_ListPlus_PartFirst()
    var
        P: TestPage "LT NX ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Expect('[]', 'false', '[H.OnInsert:/;]', '1|/', '[]', '1|/');
    end;

    [Test]
    procedure NewHostUnlinkedPart_Card_PartFirst()
    var
        P: TestPage "LT NX Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Expect('[]', 'false', '[H.OnInsert:/;]', '1|/', '[]', '1|/');
    end;

    [Test]
    procedure NewHostUnlinkedPart_Document_PartFirst()
    var
        P: TestPage "LT NX Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Expect('[]', 'false', '[H.OnInsert:/;]', '1|/', '[]', '1|/');
    end;

    // ---- Last() of the part ----

    [Test]
    procedure NewHostUnlinkedPart_ListPlus_PartLast()
    var
        P: TestPage "LT NX ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Expect('[]', 'false', '[H.OnInsert:/;]', '1|/', '[]', '1|/');
    end;

    [Test]
    procedure NewHostUnlinkedPart_Card_PartLast()
    var
        P: TestPage "LT NX Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Expect('[]', 'false', '[H.OnInsert:/;]', '1|/', '[]', '1|/');
    end;

    [Test]
    procedure NewHostUnlinkedPart_Document_PartLast()
    var
        P: TestPage "LT NX Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Expect('[]', 'false', '[H.OnInsert:/;]', '1|/', '[]', '1|/');
    end;

    // ---- Editable() of a column of the part ----

    [Test]
    procedure NewHostUnlinkedPart_ListPlus_ColumnEditable()
    var
        P: TestPage "LT NX ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read', Answer(P.Lines.Note.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Expect('[]', 'true', '[H.OnInsert:/;]', '1|/', '[]', '1|/');
    end;

    [Test]
    procedure NewHostUnlinkedPart_Card_ColumnEditable()
    var
        P: TestPage "LT NX Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read', Answer(P.Lines.Note.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Expect('[]', 'true', '[H.OnInsert:/;]', '1|/', '[]', '1|/');
    end;

    [Test]
    procedure NewHostUnlinkedPart_Document_ColumnEditable()
    var
        P: TestPage "LT NX Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read', Answer(P.Lines.Note.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Expect('[]', 'true', '[H.OnInsert:/;]', '1|/', '[]', '1|/');
    end;

    // ---- a part with a SubPageView and no SubPageLink ----

    [Test]
    procedure NewHostViewOnlyPart_ListPlus_PartVisible()
    var
        P: TestPage "LT NX View ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Expect('[]', 'true', '[H.OnInsert:/;]', '1|/', '[]', '1|/');
    end;

    // ---- a CardPart in area(FactBoxes) ----

    [Test]
    procedure NewHostUnlinkedFactBox_Card_PartVisible()
    var
        P: TestPage "LT NX FactBox Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read', Answer(P.Info.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Expect('[]', 'true', '[]', '0', '[]', '0');
    end;

    // ---- host and part pages whose triggers log ----

    [Test]
    procedure NewHostUnlinkedPart_TracedListPlus_PartVisible()
    var
        P: TestPage "LT NX Traced ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Expect('[P.OnOpenPage;L.OnOpenPage;P.OnNewRecord;P.OnAfterGetCurrRecord:;L.OnNewRecord;L.OnAfterGetCurrRecord:0;L.OnNewRecord;L.OnAfterGetCurrRecord:0;L.OnNewRecord;L.OnAfterGetCurrRecord:0;]', 'true', '[P.OnInsertRecord:;H.OnInsert:/;]', '1|/', '[]', '1|/');
    end;

    [Test]
    procedure NewHostUnlinkedPart_TracedListPlus_NoRead()
    var
        P: TestPage "LT NX Traced ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read', '');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Expect('[P.OnOpenPage;L.OnOpenPage;P.OnNewRecord;P.OnAfterGetCurrRecord:;L.OnNewRecord;L.OnAfterGetCurrRecord:0;L.OnNewRecord;L.OnAfterGetCurrRecord:0;L.OnNewRecord;L.OnAfterGetCurrRecord:0;]', '', '[]', '0', '[]', '0');
    end;

    [Test]
    procedure NewHostUnlinkedPart_TracedDocument_PartVisible()
    var
        P: TestPage "LT NX Traced Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Expect('[P.OnOpenPage;L.OnOpenPage;P.OnNewRecord;P.OnAfterGetCurrRecord:;L.OnNewRecord;L.OnAfterGetCurrRecord:0;L.OnNewRecord;L.OnAfterGetCurrRecord:0;L.OnNewRecord;L.OnAfterGetCurrRecord:0;]', 'true', '[P.OnInsertRecord:;H.OnInsert:/;]', '1|/', '[]', '1|/');
    end;

    [Test]
    procedure NewHostUnlinkedPart_TracedDocument_NoRead()
    var
        P: TestPage "LT NX Traced Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read', '');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Expect('[P.OnOpenPage;L.OnOpenPage;P.OnNewRecord;P.OnAfterGetCurrRecord:;L.OnNewRecord;L.OnAfterGetCurrRecord:0;L.OnNewRecord;L.OnAfterGetCurrRecord:0;L.OnNewRecord;L.OnAfterGetCurrRecord:0;]', '', '[]', '0', '[]', '0');
    end;

    [Test]
    procedure NewHostUnlinkedPart_ListPlus_PartVisible_ThenNameTyped()
    var
        P: TestPage "LT NX ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('shown', P."No.".Value() + '/' + P.Name.Value());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('shown', '/N1');
        Observer.Expect('close_log', '[H.OnModify:/N1;]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure NewHostUnlinkedPart_ListPlus_PartVisible_ThenKeyTyped()
    var
        P: TestPage "LT NX ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P."No.".SetValue('A1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('shown', P."No.".Value() + '/' + P.Name.Value());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('shown', '/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure NewHostUnlinkedPart_Card_PartVisible_ThenNameTyped()
    var
        P: TestPage "LT NX Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('shown', P."No.".Value() + '/' + P.Name.Value());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('shown', '/N1');
        Observer.Expect('close_log', '[H.OnModify:/N1;]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure NewHostUnlinkedPart_Card_PartVisible_ThenKeyTyped()
    var
        P: TestPage "LT NX Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P."No.".SetValue('A1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('shown', P."No.".Value() + '/' + P.Name.Value());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('shown', '/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure NewHostUnlinkedPart_Document_PartVisible_ThenNameTyped()
    var
        P: TestPage "LT NX Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('shown', P."No.".Value() + '/' + P.Name.Value());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('shown', '/N1');
        Observer.Expect('close_log', '[H.OnModify:/N1;]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure NewHostUnlinkedPart_Document_PartVisible_ThenKeyTyped()
    var
        P: TestPage "LT NX Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P."No.".SetValue('A1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('shown', P."No.".Value() + '/' + P.Name.Value());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('shown', '/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure NewHostUnlinkedCardPart_Card_PartVisible()
    var
        P: TestPage "LT NX CardPart Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read', Answer(P.Info.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Expect('[]', 'true', '[H.OnInsert:/;]', '1|/', '[]', '1|/');
    end;

    [Test]
    procedure NewHostUnlinkedListFactBox_Card_PartVisible()
    var
        P: TestPage "LT NX ListFactBox Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Expect('[]', 'true', '[]', '0', '[]', '0');
    end;
}
