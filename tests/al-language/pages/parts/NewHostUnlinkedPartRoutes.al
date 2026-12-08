// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// local object: the host tables' OnInsert, the host pages' parts and the page triggers are under test (tables 78171, 78172,
//   78182 and 78183, log codeunit 78173, pages 78174-78181 and 78184-78192, test codeunit 78193).
// Probe: a TestPage host whose part has NO link (no SubPageLink), on a new, unsaved host row, and the first Visible() (or
//   another first call) on the part. NewHostUnlinkedPartRead.al (corpus PR 2042) and NewHostUnlinkedPartShapes.al (corpus PR
//   2048) measure that BC inserts a host OpenNew opened, when the insert succeeds. This file measures what an al-runner fix
//   (issue 10488, review of PR 10508) still needs:
//   - routes other than OpenNew to a new host row: OpenEdit then New() with a stored host and on an empty table, OpenNew
//     then New(), OpenEdit on an empty table, then Visible() of the part, on a ListPlus, a Card and a Document host;
//   - inserts that do not simply succeed: the host page's OnInsertRecord answers false (ListPlus, Document), the host
//     table's OnInsert raises an error, the host table's OnInsert inserts a row of the part's table (ListPlus, Card,
//     Document);
//   - AsInteger() of a column on the three hosts;
//   - on the traced ListPlus host the other first calls (Editable(), First(), Last() of the part, Visible(), Value(),
//     Editable() of a column), a host with two parts without a link, a host with OnModifyRecord, a host with
//     OnQueryClosePage.
//   Observed per cell: the call's answer, the log and the host rows right after it, and again after Close.
// Skipped: a field-linked part (pinned by PartLineBeforeHostKey.al R6920_*; its failing OnInsert by R7031_*).
// BC versions: 27-29

table 78171 "LT NHR Host"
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
        Log: Codeunit "LT NHR Log";
    begin
        Log.Add('H.OnInsert:' + "No." + '/' + Name);
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT NHR Log";
    begin
        Log.Add('H.OnModify:' + "No." + '/' + Name);
    end;
}

table 78172 "LT NHR Line"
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

codeunit 78173 "LT NHR Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Entries;
        Entries := '';
        exit('[' + Result + ']');
    end;
}

page 78174 "LT NHR Lines"
{
    PageType = ListPart;
    SourceTable = "LT NHR Line";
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

page 78175 "LT NHR Traced Lines"
{
    PageType = ListPart;
    SourceTable = "LT NHR Line";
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
        Log: Codeunit "LT NHR Log";
}

page 78176 "LT NHR ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NHR Host";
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
            part(Lines; "LT NHR Lines") { ApplicationArea = All; }
        }
    }
}

page 78177 "LT NHR Card"
{
    PageType = Card;
    SourceTable = "LT NHR Host";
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
            part(Lines; "LT NHR Lines") { ApplicationArea = All; }
        }
    }
}

page 78178 "LT NHR Document"
{
    PageType = Document;
    SourceTable = "LT NHR Host";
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
            part(Lines; "LT NHR Lines") { ApplicationArea = All; }
        }
    }
}

page 78179 "LT NHR Traced ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NHR Host";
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
            part(Lines; "LT NHR Traced Lines") { ApplicationArea = All; }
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
        Log: Codeunit "LT NHR Log";
}

page 78180 "LT NHR Veto ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NHR Host";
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
            part(Lines; "LT NHR Lines") { ApplicationArea = All; }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('P.OnInsertRecord');
        exit(false);
    end;
    var
        Log: Codeunit "LT NHR Log";
}

page 78181 "LT NHR Veto Document"
{
    PageType = Document;
    SourceTable = "LT NHR Host";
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
            part(Lines; "LT NHR Lines") { ApplicationArea = All; }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('P.OnInsertRecord');
        exit(false);
    end;
    var
        Log: Codeunit "LT NHR Log";
}

table 78182 "LT NHR Error Host"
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
        Log: Codeunit "LT NHR Log";
    begin
        Log.Add('H.OnInsert:' + "No." + '/' + Name);
        Error('LT NHR host insert failed');
    end;
}

table 78183 "LT NHR Seed Host"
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
        Log: Codeunit "LT NHR Log";
        Line: Record "LT NHR Line";
    begin
        Log.Add('H.OnInsert:' + "No." + '/' + Name);
        Line."Line No." := 10000;
        Line.Note := 'S';
        Line.Insert();
    end;
}

page 78184 "LT NHR Error ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NHR Error Host";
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
            part(Lines; "LT NHR Lines") { ApplicationArea = All; }
        }
    }
}

page 78185 "LT NHR Error Card"
{
    PageType = Card;
    SourceTable = "LT NHR Error Host";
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
            part(Lines; "LT NHR Lines") { ApplicationArea = All; }
        }
    }
}

page 78186 "LT NHR Error Document"
{
    PageType = Document;
    SourceTable = "LT NHR Error Host";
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
            part(Lines; "LT NHR Lines") { ApplicationArea = All; }
        }
    }
}

page 78187 "LT NHR Seed ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NHR Seed Host";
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
            part(Lines; "LT NHR Lines") { ApplicationArea = All; }
        }
    }
}

page 78188 "LT NHR Seed Card"
{
    PageType = Card;
    SourceTable = "LT NHR Seed Host";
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
            part(Lines; "LT NHR Lines") { ApplicationArea = All; }
        }
    }
}

page 78189 "LT NHR Seed Document"
{
    PageType = Document;
    SourceTable = "LT NHR Seed Host";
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
            part(Lines; "LT NHR Lines") { ApplicationArea = All; }
        }
    }
}

page 78190 "LT NHR Two Parts ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NHR Host";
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
            part(Lines; "LT NHR Lines") { ApplicationArea = All; }
            part(Lines2; "LT NHR Lines") { ApplicationArea = All; }
        }
    }
}

page 78191 "LT NHR Modify Trigger ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NHR Host";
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
            part(Lines; "LT NHR Lines") { ApplicationArea = All; }
        }
    }

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('P.OnModifyRecord');
        exit(true);
    end;
    var
        Log: Codeunit "LT NHR Log";
}

page 78192 "LT NHR Close Trigger ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NHR Host";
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
            part(Lines; "LT NHR Lines") { ApplicationArea = All; }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('P.OnQueryClosePage');
        exit(true);
    end;
    var
        Log: Codeunit "LT NHR Log";
}

codeunit 78193 "LT NHR Route Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT NHR Log";

    local procedure Initialize()
    var
        Host: Record "LT NHR Host";
        ErrorHost: Record "LT NHR Error Host";
        SeedHost: Record "LT NHR Seed Host";
        Line: Record "LT NHR Line";
    begin
        Host.DeleteAll();
        ErrorHost.DeleteAll();
        SeedHost.DeleteAll();
        Line.DeleteAll();
        Log.Take();
        Clear(Observer);
    end;

    local procedure AddHost()
    var
        Host: Record "LT NHR Host";
    begin
        Host."No." := 'H1';
        Host.Name := 'Stored';
        Host.Insert();
        Log.Take();
    end;

    local procedure Rows(): Text
    var
        Host: Record "LT NHR Host";
        Result: Text;
    begin
        Result := Format(Host.Count());
        if Host.FindSet() then
            repeat
                Result += '|' + Host."No." + '/' + Host.Name;
            until Host.Next() = 0;
        exit(Result);
    end;

    local procedure ErrorRows(): Text
    var
        Host: Record "LT NHR Error Host";
    begin
        exit(Format(Host.Count()));
    end;

    local procedure SeedRows(): Text
    var
        Host: Record "LT NHR Seed Host";
        Line: Record "LT NHR Line";
    begin
        exit(Format(Host.Count()) + ' hosts, ' + Format(Line.Count()) + ' lines');
    end;

    local procedure Answer(Value: Boolean): Text
    begin
        if Value then
            exit('true');
        exit('false');
    end;

    // ---- routes other than OpenNew to a new host row ----

    [Test]
    procedure Route_ListPlus_OpenEdit_HostRow_New_PartVisible()
    var
        P: TestPage "LT NHR ListPlus";
    begin
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        P.New();
        Observer.Observe('new_log', Log.Take());
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Finish();
    end;

    [Test]
    procedure Route_ListPlus_OpenEdit_Empty_New_PartVisible()
    var
        P: TestPage "LT NHR ListPlus";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        P.New();
        Observer.Observe('new_log', Log.Take());
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Finish();
    end;

    [Test]
    procedure Route_ListPlus_OpenNew_New_PartVisible()
    var
        P: TestPage "LT NHR ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.New();
        Observer.Observe('new_log', Log.Take());
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Finish();
    end;

    [Test]
    procedure Route_ListPlus_OpenEdit_Empty_PartVisible()
    var
        P: TestPage "LT NHR ListPlus";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Finish();
    end;

    [Test]
    procedure Route_Card_OpenEdit_HostRow_New_PartVisible()
    var
        P: TestPage "LT NHR Card";
    begin
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        P.New();
        Observer.Observe('new_log', Log.Take());
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Finish();
    end;

    [Test]
    procedure Route_Card_OpenEdit_Empty_New_PartVisible()
    var
        P: TestPage "LT NHR Card";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        P.New();
        Observer.Observe('new_log', Log.Take());
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Finish();
    end;

    [Test]
    procedure Route_Card_OpenNew_New_PartVisible()
    var
        P: TestPage "LT NHR Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.New();
        Observer.Observe('new_log', Log.Take());
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Finish();
    end;

    [Test]
    procedure Route_Card_OpenEdit_Empty_PartVisible()
    var
        P: TestPage "LT NHR Card";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Finish();
    end;

    [Test]
    procedure Route_Document_OpenEdit_HostRow_New_PartVisible()
    var
        P: TestPage "LT NHR Document";
    begin
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        P.New();
        Observer.Observe('new_log', Log.Take());
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Finish();
    end;

    [Test]
    procedure Route_Document_OpenEdit_Empty_New_PartVisible()
    var
        P: TestPage "LT NHR Document";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        P.New();
        Observer.Observe('new_log', Log.Take());
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Finish();
    end;

    [Test]
    procedure Route_Document_OpenNew_New_PartVisible()
    var
        P: TestPage "LT NHR Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.New();
        Observer.Observe('new_log', Log.Take());
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Finish();
    end;

    [Test]
    procedure Route_Document_OpenEdit_Empty_PartVisible()
    var
        P: TestPage "LT NHR Document";
    begin
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Finish();
    end;

    // ---- the host page's OnInsertRecord answers false ----

    [Test]
    procedure Veto_ListPlus_PartVisible()
    var
        P: TestPage "LT NHR Veto ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Finish();
    end;

    [Test]
    procedure Veto_Document_PartVisible()
    var
        P: TestPage "LT NHR Veto Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Finish();
    end;

    // ---- the host table's OnInsert raises an error ----

    [Test]
    procedure Error_ListPlus_PartVisible()
    var
        P: TestPage "LT NHR Error ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', ErrorRows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', ErrorRows());
        Observer.Finish();
    end;

    [Test]
    procedure Error_Card_PartVisible()
    var
        P: TestPage "LT NHR Error Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', ErrorRows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', ErrorRows());
        Observer.Finish();
    end;

    [Test]
    procedure Error_Document_PartVisible()
    var
        P: TestPage "LT NHR Error Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', ErrorRows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', ErrorRows());
        Observer.Finish();
    end;

    // ---- the host table's OnInsert inserts a row of the part's table ----

    [Test]
    procedure Seed_ListPlus_PartVisible()
    var
        P: TestPage "LT NHR Seed ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', SeedRows());
        Observer.Observe('shown_note', P.Lines.Note.Value());
        Observer.Observe('first', Answer(P.Lines.First()));
        Observer.Observe('first_note', P.Lines.Note.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', SeedRows());
        Observer.Finish();
    end;

    [Test]
    procedure Seed_Card_PartVisible()
    var
        P: TestPage "LT NHR Seed Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', SeedRows());
        Observer.Observe('shown_note', P.Lines.Note.Value());
        Observer.Observe('first', Answer(P.Lines.First()));
        Observer.Observe('first_note', P.Lines.Note.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', SeedRows());
        Observer.Finish();
    end;

    [Test]
    procedure Seed_Document_PartVisible()
    var
        P: TestPage "LT NHR Seed Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', SeedRows());
        Observer.Observe('shown_note', P.Lines.Note.Value());
        Observer.Observe('first', Answer(P.Lines.First()));
        Observer.Observe('first_note', P.Lines.Note.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', SeedRows());
        Observer.Finish();
    end;

    // ---- AsInteger() of a column ----

    [Test]
    procedure AsInteger_ListPlus_Column()
    var
        P: TestPage "LT NHR ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', Format(P.Lines."Line No.".AsInteger()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Finish();
    end;

    [Test]
    procedure AsInteger_Card_Column()
    var
        P: TestPage "LT NHR Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', Format(P.Lines."Line No.".AsInteger()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Finish();
    end;

    [Test]
    procedure AsInteger_Document_Column()
    var
        P: TestPage "LT NHR Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', Format(P.Lines."Line No.".AsInteger()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Finish();
    end;

    // ---- the traced ListPlus host: the other first calls ----

    [Test]
    procedure Traced_ListPlus_PartEditable()
    var
        P: TestPage "LT NHR Traced ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Finish();
    end;

    [Test]
    procedure Traced_ListPlus_PartFirst()
    var
        P: TestPage "LT NHR Traced ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Finish();
    end;

    [Test]
    procedure Traced_ListPlus_PartLast()
    var
        P: TestPage "LT NHR Traced ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Finish();
    end;

    [Test]
    procedure Traced_ListPlus_ColumnVisible()
    var
        P: TestPage "LT NHR Traced ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', Answer(P.Lines.Note.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Finish();
    end;

    [Test]
    procedure Traced_ListPlus_ColumnValue()
    var
        P: TestPage "LT NHR Traced ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Finish();
    end;

    [Test]
    procedure Traced_ListPlus_ColumnEditable()
    var
        P: TestPage "LT NHR Traced ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', Answer(P.Lines.Note.Editable()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Finish();
    end;

    // ---- more host shapes ----

    [Test]
    procedure TwoParts_ListPlus_PartVisible()
    var
        P: TestPage "LT NHR Two Parts ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        Observer.Observe('read2', Answer(P.Lines2.Visible()));
        Observer.Observe('read2_log', Log.Take());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Finish();
    end;

    [Test]
    procedure ModifyTrigger_ListPlus_PartVisible()
    var
        P: TestPage "LT NHR Modify Trigger ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Finish();
    end;

    [Test]
    procedure CloseTrigger_ListPlus_PartVisible()
    var
        P: TestPage "LT NHR Close Trigger ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Finish();
    end;
}
