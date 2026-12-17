// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); SH Trace (codeunit 53001)
// local object: the host tables' OnInsert, OnModify and OnRename and the host pages' part are under test (tables 78373,
//   78374 and 78380, log codeunit 78375, pages 78376-78379 and 78381-78383, test codeunit 78384).
// Probe: a TestPage host whose part has NO link (no SubPageLink), on a new, unsaved host row. NewHostUnlinkedPartRead.al
//   (corpus PR 2042), NewHostUnlinkedPartShapes.al (corpus PR 2048) and NewHostUnlinkedPartRoutes.al (corpus PR 2062)
//   measure that the first Visible() of the part inserts the host; TypedHostPartReadSaves.al (corpus PR 2053) measures
//   that it saves a typed edit when a SetValue inserted the host before it. This file measures, for al-runtime-rs issues
//   10488 and 10511 (al-runner PRs 10508 and 10514):
//   - Typed_*: on a row New() started after OpenNew, after OpenEdit with a stored host and after OpenEdit on an empty
//     table, on a ListPlus, a Card and a Document host: Visible() of the part, then the key ('A1') or a field outside the
//     key ('N1') typed, then Close. (After OpenView then New() the part's Visible() inserts nothing, corpus PR 2062, so a
//     typed value there follows the plain new-row path; not repeated here.)
//   - TypedFail_*: the host table's OnModify raises an Error(), then OpenNew, Name.SetValue('N1') (it inserts the host)
//     and Visible() of the part, on a ListPlus, a Card and a Document host; once without Close, once with it, so a
//     failing Close does not hide what Visible() did. TypedSave_Card_PartVisible: the plain host of corpus PR 2053 on a
//     Card host.
//   Asserted per cell: the call's answer, the log, the host rows and the shown key and name after each step. Measured in
//   round 1 (run 48756050264), the same on 27.5, 28.5 and 29.0:
//   - Typed_*: on every route and host, Visible() of the part inserts the row with its blank key (`[H.OnInsert:/;]`, one
//     more host row, the page shows `/`). A typed key is not kept: no trigger runs, the page still shows the blank key,
//     the rows stay as they were and Close stores nothing (`[]`). A typed name is shown and runs no trigger; Close saves
//     it (`[H.OnModify:/N1;]`, the row `/N1`).
//   - TypedFail_*: the SetValue inserts the host (`[H.OnInsert:/;]`, row `/`); Visible() of the part runs the save, whose
//     OnModify raises: the error is swallowed (Visible() answers true, no error reaches the test), the log shows
//     `[H.OnModify:/N1;]`, the stored row keeps its blank name, the page shows `/N1`; Close then runs nothing (`[]`) and
//     stores nothing (the row stays `/`). The same on the three hosts.
//   - TypedSave_Card_PartVisible: as corpus PR 2053 on ListPlus and Document: `[H.OnModify:/N1;]` and the row `/N1` at
//     Visible(), nothing at Close.
// Result: asserted; the values of run 48756050264, the same on 27.5, 28.5 and 29.0 (no call raised an error).
// Skipped: a field-linked part (PartLineBeforeHostKey.al), the calls other than Visible() on the part.
// BC versions: 27-29

table 78373 "LT NTS Host"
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

    trigger OnRename()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('H.OnRename:' + xRec."No." + '>' + "No.");
    end;
}

table 78374 "LT NTS Line"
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

page 78376 "LT NTS Lines"
{
    PageType = ListPart;
    SourceTable = "LT NTS Line";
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

page 78377 "LT NTS ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NTS Host";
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
            part(Lines; "LT NTS Lines") { ApplicationArea = All; }
        }
    }
}

page 78378 "LT NTS Card"
{
    PageType = Card;
    SourceTable = "LT NTS Host";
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
            part(Lines; "LT NTS Lines") { ApplicationArea = All; }
        }
    }
}

page 78379 "LT NTS Document"
{
    PageType = Document;
    SourceTable = "LT NTS Host";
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
            part(Lines; "LT NTS Lines") { ApplicationArea = All; }
        }
    }
}

table 78380 "LT NTS Fail Host"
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
        Error('LT NTS OnModify failed');
    end;
}

page 78381 "LT NTS Fail ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NTS Fail Host";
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
            part(Lines; "LT NTS Lines") { ApplicationArea = All; }
        }
    }
}

page 78382 "LT NTS Fail Card"
{
    PageType = Card;
    SourceTable = "LT NTS Fail Host";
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
            part(Lines; "LT NTS Lines") { ApplicationArea = All; }
        }
    }
}

page 78383 "LT NTS Fail Document"
{
    PageType = Document;
    SourceTable = "LT NTS Fail Host";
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
            part(Lines; "LT NTS Lines") { ApplicationArea = All; }
        }
    }
}

codeunit 78384 "LT NTS Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";

    local procedure Initialize()
    var
        Host: Record "LT NTS Host";
        FailHost: Record "LT NTS Fail Host";
        Line: Record "LT NTS Line";
    begin
        Host.DeleteAll();
        FailHost.DeleteAll();
        Line.DeleteAll();
        Log.Take();
        Clear(Observer);
    end;

    local procedure AddHost()
    var
        Host: Record "LT NTS Host";
    begin
        Host."No." := 'H1';
        Host.Name := 'Stored';
        Host.Insert();
        Log.Take();
    end;

    local procedure Rows(): Text
    var
        Host: Record "LT NTS Host";
        Result: Text;
    begin
        Result := Format(Host.Count());
        if Host.FindSet() then
            repeat
                Result += '|' + Host."No." + '/' + Host.Name;
            until Host.Next() = 0;
        exit(Result);
    end;

    local procedure FailRows(): Text
    var
        Host: Record "LT NTS Fail Host";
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
    procedure Typed_ListPlus_OpenNew_New_PartVisible_ThenKeyTyped()
    var
        P: TestPage "LT NTS ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value());
        P."No.".SetValue('A1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('typed_shown', P."No.".Value() + '/' + P.Name.Value());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('read_shown', '/');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('typed_shown', '/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_ListPlus_OpenNew_New_PartVisible_ThenNameTyped()
    var
        P: TestPage "LT NTS ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('typed_shown', P."No.".Value() + '/' + P.Name.Value());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('read_shown', '/');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('typed_shown', '/N1');
        Observer.Expect('close_log', '[H.OnModify:/N1;]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_ListPlus_OpenEdit_HostRow_New_PartVisible_ThenKeyTyped()
    var
        P: TestPage "LT NTS ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value());
        P."No.".SetValue('A1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('typed_shown', P."No.".Value() + '/' + P.Name.Value());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '2|/|H1/Stored');
        Observer.Expect('read_shown', '/');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '2|/|H1/Stored');
        Observer.Expect('typed_shown', '/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '2|/|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_ListPlus_OpenEdit_HostRow_New_PartVisible_ThenNameTyped()
    var
        P: TestPage "LT NTS ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('typed_shown', P."No.".Value() + '/' + P.Name.Value());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '2|/|H1/Stored');
        Observer.Expect('read_shown', '/');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '2|/|H1/Stored');
        Observer.Expect('typed_shown', '/N1');
        Observer.Expect('close_log', '[H.OnModify:/N1;]');
        Observer.Expect('close_rows', '2|/N1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_ListPlus_OpenEdit_Empty_New_PartVisible_ThenKeyTyped()
    var
        P: TestPage "LT NTS ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value());
        P."No.".SetValue('A1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('typed_shown', P."No.".Value() + '/' + P.Name.Value());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('read_shown', '/');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('typed_shown', '/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_ListPlus_OpenEdit_Empty_New_PartVisible_ThenNameTyped()
    var
        P: TestPage "LT NTS ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('typed_shown', P."No.".Value() + '/' + P.Name.Value());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('read_shown', '/');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('typed_shown', '/N1');
        Observer.Expect('close_log', '[H.OnModify:/N1;]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Card_OpenNew_New_PartVisible_ThenKeyTyped()
    var
        P: TestPage "LT NTS Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value());
        P."No.".SetValue('A1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('typed_shown', P."No.".Value() + '/' + P.Name.Value());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('read_shown', '/');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('typed_shown', '/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Card_OpenNew_New_PartVisible_ThenNameTyped()
    var
        P: TestPage "LT NTS Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('typed_shown', P."No.".Value() + '/' + P.Name.Value());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('read_shown', '/');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('typed_shown', '/N1');
        Observer.Expect('close_log', '[H.OnModify:/N1;]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Card_OpenEdit_HostRow_New_PartVisible_ThenKeyTyped()
    var
        P: TestPage "LT NTS Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value());
        P."No.".SetValue('A1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('typed_shown', P."No.".Value() + '/' + P.Name.Value());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '2|/|H1/Stored');
        Observer.Expect('read_shown', '/');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '2|/|H1/Stored');
        Observer.Expect('typed_shown', '/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '2|/|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Card_OpenEdit_HostRow_New_PartVisible_ThenNameTyped()
    var
        P: TestPage "LT NTS Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('typed_shown', P."No.".Value() + '/' + P.Name.Value());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '2|/|H1/Stored');
        Observer.Expect('read_shown', '/');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '2|/|H1/Stored');
        Observer.Expect('typed_shown', '/N1');
        Observer.Expect('close_log', '[H.OnModify:/N1;]');
        Observer.Expect('close_rows', '2|/N1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Card_OpenEdit_Empty_New_PartVisible_ThenKeyTyped()
    var
        P: TestPage "LT NTS Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value());
        P."No.".SetValue('A1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('typed_shown', P."No.".Value() + '/' + P.Name.Value());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('read_shown', '/');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('typed_shown', '/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Card_OpenEdit_Empty_New_PartVisible_ThenNameTyped()
    var
        P: TestPage "LT NTS Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('typed_shown', P."No.".Value() + '/' + P.Name.Value());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('read_shown', '/');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('typed_shown', '/N1');
        Observer.Expect('close_log', '[H.OnModify:/N1;]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Document_OpenNew_New_PartVisible_ThenKeyTyped()
    var
        P: TestPage "LT NTS Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value());
        P."No.".SetValue('A1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('typed_shown', P."No.".Value() + '/' + P.Name.Value());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('read_shown', '/');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('typed_shown', '/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Document_OpenNew_New_PartVisible_ThenNameTyped()
    var
        P: TestPage "LT NTS Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('typed_shown', P."No.".Value() + '/' + P.Name.Value());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('read_shown', '/');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('typed_shown', '/N1');
        Observer.Expect('close_log', '[H.OnModify:/N1;]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Document_OpenEdit_HostRow_New_PartVisible_ThenKeyTyped()
    var
        P: TestPage "LT NTS Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value());
        P."No.".SetValue('A1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('typed_shown', P."No.".Value() + '/' + P.Name.Value());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '2|/|H1/Stored');
        Observer.Expect('read_shown', '/');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '2|/|H1/Stored');
        Observer.Expect('typed_shown', '/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '2|/|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Document_OpenEdit_HostRow_New_PartVisible_ThenNameTyped()
    var
        P: TestPage "LT NTS Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('typed_shown', P."No.".Value() + '/' + P.Name.Value());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '2|/|H1/Stored');
        Observer.Expect('read_shown', '/');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '2|/|H1/Stored');
        Observer.Expect('typed_shown', '/N1');
        Observer.Expect('close_log', '[H.OnModify:/N1;]');
        Observer.Expect('close_rows', '2|/N1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Document_OpenEdit_Empty_New_PartVisible_ThenKeyTyped()
    var
        P: TestPage "LT NTS Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value());
        P."No.".SetValue('A1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('typed_shown', P."No.".Value() + '/' + P.Name.Value());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('read_shown', '/');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('typed_shown', '/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Document_OpenEdit_Empty_New_PartVisible_ThenNameTyped()
    var
        P: TestPage "LT NTS Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.New();
        Observer.Observe('new_log', '[' + Log.Take() + ']');
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('typed_shown', P."No.".Value() + '/' + P.Name.Value());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('read_shown', '/');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('typed_shown', '/N1');
        Observer.Expect('close_log', '[H.OnModify:/N1;]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure TypedFail_ListPlus_PartVisible()
    var
        P: TestPage "LT NTS Fail ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', FailRows());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', FailRows());
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('read_shown', '/N1');
        Observer.Verify();
    end;

    [Test]
    procedure TypedFail_ListPlus_PartVisible_ThenClose()
    var
        P: TestPage "LT NTS Fail ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', FailRows());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', FailRows());
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', FailRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('read_shown', '/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure TypedFail_Card_PartVisible()
    var
        P: TestPage "LT NTS Fail Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', FailRows());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', FailRows());
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('read_shown', '/N1');
        Observer.Verify();
    end;

    [Test]
    procedure TypedFail_Card_PartVisible_ThenClose()
    var
        P: TestPage "LT NTS Fail Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', FailRows());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', FailRows());
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', FailRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('read_shown', '/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure TypedFail_Document_PartVisible()
    var
        P: TestPage "LT NTS Fail Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', FailRows());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', FailRows());
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('read_shown', '/N1');
        Observer.Verify();
    end;

    [Test]
    procedure TypedFail_Document_PartVisible_ThenClose()
    var
        P: TestPage "LT NTS Fail Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', FailRows());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', FailRows());
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', FailRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('read_shown', '/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure TypedSave_Card_PartVisible()
    var
        P: TestPage "LT NTS Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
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
}
