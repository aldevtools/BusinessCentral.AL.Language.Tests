// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// local object: the host table's OnInsert and OnModify and the host pages' part are under test (tables 78092 and 78093,
//   log codeunit 78094, pages 78095-78097, test codeunit 78098).
// Probe: a TestPage opened with OpenNew on a ListPlus or a Document host whose part has no link (no SubPageLink). A host field
//   is typed (the SetValue inserts the host, `[H.OnInsert:/;]`), then the first call on the part is Visible(). BC saves the
//   typed edit at that call: the host table's OnModify runs and the stored host holds the typed name right after it; Close
//   saves nothing more. al-runner issue 10488 measured it (corpus PR 2048 round 2, the same values on 27.5, 28.5 and 29.0).
//   Asserted per cell: the log and the host rows after the SetValue, after the part's Visible() and after Close.
// Skipped: a part linked by a field, a Card host, and calls other than Visible() on the part.
// BC versions: 27-29

table 78092 "LT HPS Host"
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
        Log: Codeunit "LT HPS Log";
    begin
        Log.Add('H.OnInsert:' + "No." + '/' + Name);
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT HPS Log";
    begin
        Log.Add('H.OnModify:' + "No." + '/' + Name);
    end;
}

table 78093 "LT HPS Line"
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

codeunit 78094 "LT HPS Log"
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

page 78095 "LT HPS Lines"
{
    PageType = ListPart;
    SourceTable = "LT HPS Line";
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

page 78096 "LT HPS ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT HPS Host";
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
            part(Lines; "LT HPS Lines") { ApplicationArea = All; }
        }
    }
}

page 78097 "LT HPS Document"
{
    PageType = Document;
    SourceTable = "LT HPS Host";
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
            part(Lines; "LT HPS Lines") { ApplicationArea = All; }
        }
    }
}

codeunit 78098 "LT HPS Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT HPS Log";

    local procedure Initialize()
    var
        Host: Record "LT HPS Host";
        Line: Record "LT HPS Line";
    begin
        Host.DeleteAll();
        Line.DeleteAll();
        Log.Take();
        Clear(Observer);
    end;

    local procedure Rows(): Text
    var
        Host: Record "LT HPS Host";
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

    local procedure Expect()
    begin
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure TypedHost_ListPlus_PartVisible_SavesTheEdit()
    var
        P: TestPage "LT HPS ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Expect();
    end;

    [Test]
    procedure TypedHost_Document_PartVisible_SavesTheEdit()
    var
        P: TestPage "LT HPS Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Expect();
    end;
}
