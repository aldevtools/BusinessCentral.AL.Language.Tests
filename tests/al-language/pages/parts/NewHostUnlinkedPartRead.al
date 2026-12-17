// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); SH Trace (codeunit 53001)
// local object: the host table's OnInsert and the host pages' parts are under test (tables 78010 and 78011, log codeunit 78012,
//   pages 78013-78016, test codeunit 78017).
// Probe: a TestPage opened with OpenNew on a host whose part has NO link (no SubPageLink, no SubPageView): does the first
//   Visible() or Editable() of the part insert the new, unsaved host, as it does for a field-linked part on a Card or Document
//   host (PartLineBeforeHostKey.al R6920_*_OpenNew_*: `visible_log = [H.OnInsert:]`)? Found while measuring al-runner issue
//   10400 (pages/extensions/ModifyVariableControlPartReads.al, ModifyVariableControl_AfterPartReads_ListPlus_OpenNew_*: a
//   ListPlus host whose parts have no link holds one more row right after a single part read).
//   Cells, each on an empty host table and an empty lines table, then Close: a ListPlus, a Card and a Document host, each with
//   one ListPart over the lines table that has no link: Visible() of the part, Editable() of the part (ListPlus only), and, as
//   controls, no read at all and Visible() of the host's own field.
//   Observed per cell: the host table's OnInsert log and the host rows right after the read, and again after Close.
// Skipped: a field-linked part (pinned by PartLineBeforeHostKey.al R6920_*); a host with typed values; a part whose page has
//   code; a host whose OnInsert raises (pinned for the field-linked part by R7031_*).
// BC versions: 27-29

table 78010 "LT NU Host"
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
        Log.Add('H.OnInsert:' + "No.");
    end;
}

table 78011 "LT NU Line"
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

page 78013 "LT NU Lines"
{
    PageType = ListPart;
    SourceTable = "LT NU Line";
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

page 78014 "LT NU ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NU Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
            part(Lines; "LT NU Lines") { ApplicationArea = All; }
        }
    }
}

page 78015 "LT NU Card"
{
    PageType = Card;
    SourceTable = "LT NU Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
            part(Lines; "LT NU Lines") { ApplicationArea = All; }
        }
    }
}

page 78016 "LT NU Document"
{
    PageType = Document;
    SourceTable = "LT NU Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
            part(Lines; "LT NU Lines") { ApplicationArea = All; }
        }
    }
}

codeunit 78017 "LT NU Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";

    local procedure Initialize()
    var
        Host: Record "LT NU Host";
        Line: Record "LT NU Line";
    begin
        Host.DeleteAll();
        Line.DeleteAll();
        Log.Take();
        Clear(Observer);
    end;

    local procedure Rows(): Text
    var
        Host: Record "LT NU Host";
    begin
        exit(Format(Host.Count()));
    end;

    local procedure Answer(Value: Boolean): Text
    begin
        if Value then
            exit('true');
        exit('false');
    end;

    local procedure Expect(Read: Text; ReadLog: Text; ReadRows: Text; CloseLog: Text; CloseRows: Text)
    begin
        Observer.Expect('open', '[]');
        Observer.Expect('read', Read);
        Observer.Expect('read_log', ReadLog);
        Observer.Expect('read_rows', ReadRows);
        Observer.Expect('close_log', CloseLog);
        Observer.Expect('close_rows', CloseRows);
        Observer.Verify();
    end;

    // ---- ListPlus host, unlinked ListPart ----

    [Test]
    procedure NewHostUnlinkedPart_ListPlus_PartVisible()
    var
        P: TestPage "LT NU ListPlus";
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
        Expect('true', '[H.OnInsert:;]', '1', '[]', '1');
    end;

    [Test]
    procedure NewHostUnlinkedPart_ListPlus_PartEditable()
    var
        P: TestPage "LT NU ListPlus";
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
        Expect('true', '[H.OnInsert:;]', '1', '[]', '1');
    end;

    [Test]
    procedure NewHostUnlinkedPart_ListPlus_NoRead()
    var
        P: TestPage "LT NU ListPlus";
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
        Expect('', '[]', '0', '[]', '0');
    end;

    [Test]
    procedure NewHostUnlinkedPart_ListPlus_HostFieldVisible()
    var
        P: TestPage "LT NU ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        Observer.Observe('read', Answer(P."No.".Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Expect('true', '[]', '0', '[]', '0');
    end;

    // ---- Card host, unlinked ListPart ----

    [Test]
    procedure NewHostUnlinkedPart_Card_PartVisible()
    var
        P: TestPage "LT NU Card";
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
        Expect('true', '[H.OnInsert:;]', '1', '[]', '1');
    end;

    [Test]
    procedure NewHostUnlinkedPart_Card_NoRead()
    var
        P: TestPage "LT NU Card";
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
        Expect('', '[]', '0', '[]', '0');
    end;

    // ---- Document host, unlinked ListPart ----

    [Test]
    procedure NewHostUnlinkedPart_Document_PartVisible()
    var
        P: TestPage "LT NU Document";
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
        Expect('true', '[H.OnInsert:;]', '1', '[]', '1');
    end;

    [Test]
    procedure NewHostUnlinkedPart_Document_NoRead()
    var
        P: TestPage "LT NU Document";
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
        Expect('', '[]', '0', '[]', '0');
    end;
}
