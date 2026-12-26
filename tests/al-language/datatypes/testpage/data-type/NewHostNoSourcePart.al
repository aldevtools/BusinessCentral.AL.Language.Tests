// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); SH Trace (codeunit 53001)
// local object: the host table's OnInsert and OnModify and the host pages' parts are under test (tables 78385 and 78386,
//   log codeunit 53001, pages 78388-78398, test codeunit 78399).
// Probe: a TestPage host whose part has NO link (no SubPageLink) and whose part page has NO SourceTable, on a new, unsaved
//   host row. NewHostUnlinkedPartRead.al (corpus PR 2042), NewHostUnlinkedPartShapes.al (corpus PR 2048) and
//   NewHostUnlinkedPartRoutes.al (corpus PR 2062) measure that the first Visible() of a part without a link, whose page
//   has a SourceTable, inserts the host. This file measures, for al-runtime-rs issue 10488 (review round 7 of al-runner
//   PR 10508), the same calls on a CardPart without a SourceTable (one field bound to a page variable):
//   - Content_*: the part in the content of a ListPlus, a Card and a Document host;
//   - FactBox_*: the part in the FactBoxes of the same three hosts;
//   each on the row OpenNew opened, and on a row New() started after OpenNew, after OpenEdit with a stored host and on an
//   empty table, and after OpenView with a stored host and on an empty table; the first call is Visible() of the part
//   (PartVisible) or Value() of its field (ControlValue);
//   - TwoParts_*: a ListPlus host on the row OpenNew opened, with a plain line part and a part without a SourceTable
//     (the CardPart above, or a ListPart with no control), Visible() of one part then of the other.
//   Asserted per cell: the call's answer, the log and the host rows right after it, and again after Close. Measured in
//   round 1 (run 48793689691), the same on 27.5, 28.5 and 29.0:
//   - Content_*, FactBox_*: on every host, place and route, Visible() of the part answers true and Value() of its field
//     `<>`; neither inserts the host (`read_log` `[]`, the host rows as before: `0` on the row OpenNew opened and after
//     OpenEdit or OpenView on an empty table, `1|H1/Stored` with a stored host), and Close runs and stores nothing
//     (`close_log` `[]`, the rows unchanged). New() itself runs nothing (`new_log` `[]`).
//   - TwoParts_*: the line part's Visible() inserts the host (`[H.OnInsert:/;]`, the row `/`), and the other part's
//     Visible() then runs nothing (`[]`); read first, the part without a SourceTable inserts nothing (`[]`, 0 rows), and
//     the line part's Visible() after it inserts the host. Close runs nothing; the row `/` stays.
// Result: asserted; the values of run 48793689691, the same on 27.5, 28.5 and 29.0 (no call raised an error).
// Skipped: a part without a SourceTable on a host without one; a field-linked part (PartLineBeforeHostKey.al).
// BC versions: 27-29

table 78385 "LT NNS Host"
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

table 78386 "LT NNS Line"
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

page 78388 "LT NNS Lines"
{
    PageType = ListPart;
    SourceTable = "LT NNS Line";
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

page 78389 "LT NNS Info"
{
    PageType = CardPart;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Note; InfoText) { ApplicationArea = All; }
        }
    }

    var
        InfoText: Text[30];
}

page 78390 "LT NNS Empty"
{
    PageType = ListPart;
    UsageCategory = None;
}

page 78391 "LT NNS ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NNS Host";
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
            part(Info; "LT NNS Info") { ApplicationArea = All; }
        }
    }
}

page 78392 "LT NNS Card"
{
    PageType = Card;
    SourceTable = "LT NNS Host";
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
            part(Info; "LT NNS Info") { ApplicationArea = All; }
        }
    }
}

page 78393 "LT NNS Document"
{
    PageType = Document;
    SourceTable = "LT NNS Host";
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
            part(Info; "LT NNS Info") { ApplicationArea = All; }
        }
    }
}

page 78394 "LT NNS FactBox ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NNS Host";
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
            part(Info; "LT NNS Info") { ApplicationArea = All; }
        }
    }
}

page 78395 "LT NNS FactBox Card"
{
    PageType = Card;
    SourceTable = "LT NNS Host";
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
            part(Info; "LT NNS Info") { ApplicationArea = All; }
        }
    }
}

page 78396 "LT NNS FactBox Document"
{
    PageType = Document;
    SourceTable = "LT NNS Host";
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
            part(Info; "LT NNS Info") { ApplicationArea = All; }
        }
    }
}

page 78397 "LT NNS Two Parts ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NNS Host";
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
            part(Lines; "LT NNS Lines") { ApplicationArea = All; }
            part(Info; "LT NNS Info") { ApplicationArea = All; }
        }
    }
}

page 78398 "LT NNS Empty Parts ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NNS Host";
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
            part(Lines; "LT NNS Lines") { ApplicationArea = All; }
            part(Empty; "LT NNS Empty") { ApplicationArea = All; }
        }
    }
}

codeunit 78399 "LT NNS Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";

    local procedure Initialize()
    var
        Host: Record "LT NNS Host";
        Line: Record "LT NNS Line";
    begin
        Host.DeleteAll();
        Line.DeleteAll();
        Log.Take();
        Clear(Observer);
    end;

    local procedure AddHost()
    var
        Host: Record "LT NNS Host";
    begin
        Host."No." := 'H1';
        Host.Name := 'Stored';
        Host.Insert();
        Log.Take();
    end;

    local procedure Rows(): Text
    var
        Host: Record "LT NNS Host";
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

    [Test]
    procedure Content_ListPlus_OpenNew_PartVisible()
    var
        P: TestPage "LT NNS ListPlus";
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
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_ListPlus_OpenNew_ControlValue()
    var
        P: TestPage "LT NNS ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read', '<' + P.Info.Note.Value() + '>');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_ListPlus_OpenNew_New_PartVisible()
    var
        P: TestPage "LT NNS ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Info.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_ListPlus_OpenNew_New_ControlValue()
    var
        P: TestPage "LT NNS ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', '<' + P.Info.Note.Value() + '>');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_ListPlus_OpenEdit_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNS ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Info.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Content_ListPlus_OpenEdit_HostRow_New_ControlValue()
    var
        P: TestPage "LT NNS ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', '<' + P.Info.Note.Value() + '>');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Content_ListPlus_OpenEdit_Empty_New_PartVisible()
    var
        P: TestPage "LT NNS ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Info.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_ListPlus_OpenEdit_Empty_New_ControlValue()
    var
        P: TestPage "LT NNS ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', '<' + P.Info.Note.Value() + '>');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_ListPlus_OpenView_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNS ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenView();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Info.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Content_ListPlus_OpenView_HostRow_New_ControlValue()
    var
        P: TestPage "LT NNS ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenView();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', '<' + P.Info.Note.Value() + '>');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Content_ListPlus_OpenView_Empty_New_PartVisible()
    var
        P: TestPage "LT NNS ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenView();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Info.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_ListPlus_OpenView_Empty_New_ControlValue()
    var
        P: TestPage "LT NNS ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenView();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', '<' + P.Info.Note.Value() + '>');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Card_OpenNew_PartVisible()
    var
        P: TestPage "LT NNS Card";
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
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Card_OpenNew_ControlValue()
    var
        P: TestPage "LT NNS Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read', '<' + P.Info.Note.Value() + '>');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Card_OpenNew_New_PartVisible()
    var
        P: TestPage "LT NNS Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Info.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Card_OpenNew_New_ControlValue()
    var
        P: TestPage "LT NNS Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', '<' + P.Info.Note.Value() + '>');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Card_OpenEdit_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNS Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Info.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Card_OpenEdit_HostRow_New_ControlValue()
    var
        P: TestPage "LT NNS Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', '<' + P.Info.Note.Value() + '>');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Card_OpenEdit_Empty_New_PartVisible()
    var
        P: TestPage "LT NNS Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Info.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Card_OpenEdit_Empty_New_ControlValue()
    var
        P: TestPage "LT NNS Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', '<' + P.Info.Note.Value() + '>');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Card_OpenView_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNS Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenView();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Info.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Card_OpenView_HostRow_New_ControlValue()
    var
        P: TestPage "LT NNS Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenView();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', '<' + P.Info.Note.Value() + '>');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Card_OpenView_Empty_New_PartVisible()
    var
        P: TestPage "LT NNS Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenView();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Info.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Card_OpenView_Empty_New_ControlValue()
    var
        P: TestPage "LT NNS Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenView();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', '<' + P.Info.Note.Value() + '>');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Document_OpenNew_PartVisible()
    var
        P: TestPage "LT NNS Document";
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
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Document_OpenNew_ControlValue()
    var
        P: TestPage "LT NNS Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read', '<' + P.Info.Note.Value() + '>');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Document_OpenNew_New_PartVisible()
    var
        P: TestPage "LT NNS Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Info.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Document_OpenNew_New_ControlValue()
    var
        P: TestPage "LT NNS Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', '<' + P.Info.Note.Value() + '>');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Document_OpenEdit_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNS Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Info.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Document_OpenEdit_HostRow_New_ControlValue()
    var
        P: TestPage "LT NNS Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', '<' + P.Info.Note.Value() + '>');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Document_OpenEdit_Empty_New_PartVisible()
    var
        P: TestPage "LT NNS Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Info.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Document_OpenEdit_Empty_New_ControlValue()
    var
        P: TestPage "LT NNS Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', '<' + P.Info.Note.Value() + '>');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Document_OpenView_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNS Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenView();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Info.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Document_OpenView_HostRow_New_ControlValue()
    var
        P: TestPage "LT NNS Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenView();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', '<' + P.Info.Note.Value() + '>');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Document_OpenView_Empty_New_PartVisible()
    var
        P: TestPage "LT NNS Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenView();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Info.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_Document_OpenView_Empty_New_ControlValue()
    var
        P: TestPage "LT NNS Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenView();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', '<' + P.Info.Note.Value() + '>');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_ListPlus_OpenNew_PartVisible()
    var
        P: TestPage "LT NNS FactBox ListPlus";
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
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_ListPlus_OpenNew_ControlValue()
    var
        P: TestPage "LT NNS FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read', '<' + P.Info.Note.Value() + '>');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_ListPlus_OpenNew_New_PartVisible()
    var
        P: TestPage "LT NNS FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Info.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_ListPlus_OpenNew_New_ControlValue()
    var
        P: TestPage "LT NNS FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', '<' + P.Info.Note.Value() + '>');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_ListPlus_OpenEdit_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNS FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Info.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_ListPlus_OpenEdit_HostRow_New_ControlValue()
    var
        P: TestPage "LT NNS FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', '<' + P.Info.Note.Value() + '>');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_ListPlus_OpenEdit_Empty_New_PartVisible()
    var
        P: TestPage "LT NNS FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Info.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_ListPlus_OpenEdit_Empty_New_ControlValue()
    var
        P: TestPage "LT NNS FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', '<' + P.Info.Note.Value() + '>');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_ListPlus_OpenView_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNS FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenView();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Info.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_ListPlus_OpenView_HostRow_New_ControlValue()
    var
        P: TestPage "LT NNS FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenView();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', '<' + P.Info.Note.Value() + '>');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_ListPlus_OpenView_Empty_New_PartVisible()
    var
        P: TestPage "LT NNS FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenView();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Info.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_ListPlus_OpenView_Empty_New_ControlValue()
    var
        P: TestPage "LT NNS FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenView();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', '<' + P.Info.Note.Value() + '>');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Card_OpenNew_PartVisible()
    var
        P: TestPage "LT NNS FactBox Card";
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
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Card_OpenNew_ControlValue()
    var
        P: TestPage "LT NNS FactBox Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read', '<' + P.Info.Note.Value() + '>');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Card_OpenNew_New_PartVisible()
    var
        P: TestPage "LT NNS FactBox Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Info.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Card_OpenNew_New_ControlValue()
    var
        P: TestPage "LT NNS FactBox Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', '<' + P.Info.Note.Value() + '>');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Card_OpenEdit_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNS FactBox Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Info.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Card_OpenEdit_HostRow_New_ControlValue()
    var
        P: TestPage "LT NNS FactBox Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', '<' + P.Info.Note.Value() + '>');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Card_OpenEdit_Empty_New_PartVisible()
    var
        P: TestPage "LT NNS FactBox Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Info.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Card_OpenEdit_Empty_New_ControlValue()
    var
        P: TestPage "LT NNS FactBox Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', '<' + P.Info.Note.Value() + '>');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Card_OpenView_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNS FactBox Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenView();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Info.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Card_OpenView_HostRow_New_ControlValue()
    var
        P: TestPage "LT NNS FactBox Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenView();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', '<' + P.Info.Note.Value() + '>');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Card_OpenView_Empty_New_PartVisible()
    var
        P: TestPage "LT NNS FactBox Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenView();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Info.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Card_OpenView_Empty_New_ControlValue()
    var
        P: TestPage "LT NNS FactBox Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenView();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', '<' + P.Info.Note.Value() + '>');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Document_OpenNew_PartVisible()
    var
        P: TestPage "LT NNS FactBox Document";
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
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Document_OpenNew_ControlValue()
    var
        P: TestPage "LT NNS FactBox Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read', '<' + P.Info.Note.Value() + '>');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Document_OpenNew_New_PartVisible()
    var
        P: TestPage "LT NNS FactBox Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Info.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Document_OpenNew_New_ControlValue()
    var
        P: TestPage "LT NNS FactBox Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', '<' + P.Info.Note.Value() + '>');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Document_OpenEdit_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNS FactBox Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Info.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Document_OpenEdit_HostRow_New_ControlValue()
    var
        P: TestPage "LT NNS FactBox Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', '<' + P.Info.Note.Value() + '>');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Document_OpenEdit_Empty_New_PartVisible()
    var
        P: TestPage "LT NNS FactBox Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Info.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Document_OpenEdit_Empty_New_ControlValue()
    var
        P: TestPage "LT NNS FactBox Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', '<' + P.Info.Note.Value() + '>');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Document_OpenView_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNS FactBox Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenView();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Info.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Document_OpenView_HostRow_New_ControlValue()
    var
        P: TestPage "LT NNS FactBox Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenView();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', '<' + P.Info.Note.Value() + '>');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Document_OpenView_Empty_New_PartVisible()
    var
        P: TestPage "LT NNS FactBox Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenView();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Info.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FactBox_Document_OpenView_Empty_New_ControlValue()
    var
        P: TestPage "LT NNS FactBox Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenView();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', '<' + P.Info.Note.Value() + '>');
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure TwoParts_Info_ListPlus_LinesFirst_PartVisible()
    var
        P: TestPage "LT NNS Two Parts ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read1', Answer(P.Lines.Visible()));
        Observer.Observe('read1_log', '[' + Log.Take() + ']');
        Observer.Observe('read1_rows', Rows());
        Observer.Observe('read2', Answer(P.Info.Visible()));
        Observer.Observe('read2_log', '[' + Log.Take() + ']');
        Observer.Observe('read2_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('read1', 'true');
        Observer.Expect('read1_log', '[H.OnInsert:/;]');
        Observer.Expect('read1_rows', '1|/');
        Observer.Expect('read2', 'true');
        Observer.Expect('read2_log', '[]');
        Observer.Expect('read2_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure TwoParts_Info_ListPlus_InfoFirst_PartVisible()
    var
        P: TestPage "LT NNS Two Parts ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read1', Answer(P.Info.Visible()));
        Observer.Observe('read1_log', '[' + Log.Take() + ']');
        Observer.Observe('read1_rows', Rows());
        Observer.Observe('read2', Answer(P.Lines.Visible()));
        Observer.Observe('read2_log', '[' + Log.Take() + ']');
        Observer.Observe('read2_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('read1', 'true');
        Observer.Expect('read1_log', '[]');
        Observer.Expect('read1_rows', '0');
        Observer.Expect('read2', 'true');
        Observer.Expect('read2_log', '[H.OnInsert:/;]');
        Observer.Expect('read2_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure TwoParts_Empty_ListPlus_LinesFirst_PartVisible()
    var
        P: TestPage "LT NNS Empty Parts ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read1', Answer(P.Lines.Visible()));
        Observer.Observe('read1_log', '[' + Log.Take() + ']');
        Observer.Observe('read1_rows', Rows());
        Observer.Observe('read2', Answer(P.Empty.Visible()));
        Observer.Observe('read2_log', '[' + Log.Take() + ']');
        Observer.Observe('read2_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('read1', 'true');
        Observer.Expect('read1_log', '[H.OnInsert:/;]');
        Observer.Expect('read1_rows', '1|/');
        Observer.Expect('read2', 'true');
        Observer.Expect('read2_log', '[]');
        Observer.Expect('read2_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure TwoParts_Empty_ListPlus_EmptyFirst_PartVisible()
    var
        P: TestPage "LT NNS Empty Parts ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read1', Answer(P.Empty.Visible()));
        Observer.Observe('read1_log', '[' + Log.Take() + ']');
        Observer.Observe('read1_rows', Rows());
        Observer.Observe('read2', Answer(P.Lines.Visible()));
        Observer.Observe('read2_log', '[' + Log.Take() + ']');
        Observer.Observe('read2_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('read1', 'true');
        Observer.Expect('read1_log', '[]');
        Observer.Expect('read1_rows', '0');
        Observer.Expect('read2', 'true');
        Observer.Expect('read2_log', '[H.OnInsert:/;]');
        Observer.Expect('read2_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;
}
