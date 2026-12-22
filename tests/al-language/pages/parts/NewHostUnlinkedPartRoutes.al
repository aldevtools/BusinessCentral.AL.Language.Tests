// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// local object: the host tables' OnInsert, the host pages' parts and the page triggers are under test (tables 78171, 78172,
//   78182, 78183, 78194 and 78203, log codeunit 78173, subscriber codeunit 78195, pages 78174-78181, 78184-78192,
//   78196-78199, 78202 and 78204-78206, test codeunit 78193).
// Probe: a TestPage host whose part has NO link (no SubPageLink), on a new, unsaved host row, and the first Visible() (or
//   another first call) on the part. NewHostUnlinkedPartRead.al (corpus PR 2042) and NewHostUnlinkedPartShapes.al (corpus PR
//   2048) measure that BC inserts a host OpenNew opened, when the insert succeeds. This file measures, for al-runner issue
//   10488 (review of PR 10508), the same values on 27.5, 28.5 and 29.0:
//   - routes to a new host row other than OpenNew alone: OpenEdit then New() with a stored host and on an empty table, and
//     OpenNew then New(), then Visible() of the part, insert the new row on a ListPlus, a Card and a Document host
//     (`read_log` = `[H.OnInsert:/;]`, one more host row, nothing at Close); OpenEdit on an empty table without New()
//     inserts nothing (`[]`, 0 rows);
//   - the host page's OnInsertRecord answers false (ListPlus, Document): `[P.OnInsertRecord;]`, nothing stored, nothing at
//     Close; the host table's OnInsert raises an error: Visible() still answers true, `[H.OnInsert:/;]`, nothing stored, no
//     error reaches the test, nothing at Close; the host table's OnInsert inserts a row of the part's table: the part shows
//     it right after Visible() (`shown_note` = `S`);
//   - AsInteger() of a column reads 0 and inserts the host on the three hosts;
//   - on the traced ListPlus host, Editable(), First(), Last() of the part and Visible(), Value(), Editable() of a column
//     give `[P.OnInsertRecord:;H.OnInsert:/;]` (Last() then also runs the part's OnNewRecord and OnAfterGetCurrRecord
//     twice); the trace and Editable() of the part are the new claim, the insert at the other calls is pinned by
//     NewHostUnlinkedPartShapes.al (corpus PR 2048); with two parts without a link the first Visible() inserts and the second runs nothing; a host with
//     OnModifyRecord or OnQueryClosePage inserts the same way (OnQueryClosePage runs at Close).
//   - a row New() started after OpenView, with a stored host and on an empty table, on the three hosts: Visible() of the
//     part inserts nothing (`[]`, the host rows as before, nothing at Close);
//   - an Error() raised by the host page's OnInsertRecord (ListPlus, Document) or by an OnBeforeInsertEvent subscriber of
//     the host table (ListPlus, Card, Document), at Visible() of the part: swallowed as the table OnInsert's error is
//     (`read` = true, the log up to the error, nothing stored, nothing at Close). Measured on 27.5 and 28.5 in round 6
//     (the CI of commit fcafef48, whose 29.0 legs timed out while publishing the app).
//   Asserted per cell: the call's answer, the log and the host rows right after it, and again after Close.
//   Round 8, asserted in round 9 (asked by the third review of al-runner PR 10508; the values the CI of commit 454661ae
//   gave on 29.0, whose 27.5 and 28.5 legs were cancelled before this codeunit ran; round 9's CI asserts them on all three):
//   - RouteCall_*: on the ListPlus host, the first call other than Visible() of the part (Editable(), First(), Last() of
//     the part; Visible(), Value(), Editable(), AsInteger() of a column) on a row New() started after OpenNew, after
//     OpenEdit (with a stored host and on an empty table) and after OpenView (the same two). After OpenNew and OpenEdit
//     every call inserts the new row (`[H.OnInsert:/;]`, one more host row, nothing at Close): Editable() and the column's
//     Visible() and Editable() answer true, First() and Last() false, Value() `<>` and AsInteger() 0. After OpenView no
//     call inserts (`[]`, the host rows as before, nothing at Close): the column's Visible() answers true, Editable() of
//     the part and of the column, First() and Last() false, Value() `<>` and AsInteger() 0;
//   - KeyAssigned_*: a host table whose OnInsert assigns the key 'K1' to a row with a blank key; Visible() of the part on
//     the row OpenNew opened, then the key ('A1') or a field outside the key ('N1') typed, then Close, on a ListPlus, a
//     Card and a Document host. Visible() inserts the row with the key 'K1' (`[H.OnInsert:/;]`) and the page shows K1; a
//     typed key is not kept (no trigger, the row and the page keep K1, nothing at Close); a typed name is shown, and Close
//     saves it (`[H.OnModify:K1/N1;]`).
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
        SubHost: Record "LT NHR Sub Host";
        KeyHost: Record "LT NHR Key Host";
        Line: Record "LT NHR Line";
    begin
        Host.DeleteAll();
        ErrorHost.DeleteAll();
        SeedHost.DeleteAll();
        SubHost.DeleteAll();
        KeyHost.DeleteAll();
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

    local procedure SubRows(): Text
    var
        Host: Record "LT NHR Sub Host";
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

    // CLAIM: on a ListPlus, a Card and a Document host, the first Visible() of a part without a link inserts the row
    //  New() started after OpenEdit (with a stored host or on an empty table) or after OpenNew ([H.OnInsert:/;], one
    //  more host row), and Close stores nothing more; OpenEdit on an empty table without New() inserts nothing.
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
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '2|/|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '2|/|H1/Stored');
        Observer.Verify();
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
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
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
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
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
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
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
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '2|/|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '2|/|H1/Stored');
        Observer.Verify();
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
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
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
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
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
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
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
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '2|/|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '2|/|H1/Stored');
        Observer.Verify();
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
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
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
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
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
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    // ---- the host page's OnInsertRecord answers false ----

    // CLAIM: when the host page's OnInsertRecord answers false, Visible() of the part runs only it
    //  ([P.OnInsertRecord;]), stores nothing, and Close stores nothing.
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
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[P.OnInsertRecord;]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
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
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[P.OnInsertRecord;]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    // ---- the host table's OnInsert raises an error ----

    // CLAIM: when the host table's OnInsert raises an error at Visible() of the part, Visible() answers true, no error
    //  reaches the test, nothing is stored, and Close stores nothing.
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
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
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
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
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
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    // ---- the host table's OnInsert inserts a row of the part's table ----

    // CLAIM: when the host table's OnInsert inserts a row of the part's table, the part shows that row right after
    //  Visible().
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
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1 hosts, 1 lines');
        Observer.Expect('shown_note', 'S');
        Observer.Expect('first', 'true');
        Observer.Expect('first_note', 'S');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1 hosts, 1 lines');
        Observer.Verify();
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
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1 hosts, 1 lines');
        Observer.Expect('shown_note', 'S');
        Observer.Expect('first', 'true');
        Observer.Expect('first_note', 'S');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1 hosts, 1 lines');
        Observer.Verify();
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
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1 hosts, 1 lines');
        Observer.Expect('shown_note', 'S');
        Observer.Expect('first', 'true');
        Observer.Expect('first_note', 'S');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1 hosts, 1 lines');
        Observer.Verify();
    end;

    // ---- AsInteger() of a column ----

    // CLAIM: AsInteger() of a part column as the first call reads 0 and inserts the host, on a ListPlus, a Card and a
    //  Document host.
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
        Observer.Expect('open', '[]');
        Observer.Expect('read', '0');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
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
        Observer.Expect('open', '[]');
        Observer.Expect('read', '0');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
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
        Observer.Expect('open', '[]');
        Observer.Expect('read', '0');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    // ---- the traced ListPlus host: the other first calls ----

    // CLAIM: the new claim of these cells is the trace of the page triggers ([P.OnInsertRecord:;H.OnInsert:/;], and
    //  after Last() the part's OnNewRecord and OnAfterGetCurrRecord twice) and Editable() of the part; that First(),
    //  Last() and the column's Visible(), Value() and Editable() insert the host is pinned by NewHostUnlinkedPartShapes.al
    //  NewHostUnlinkedPart_ListPlus_PartFirst, _PartLast, _ColumnVisible, _ColumnValue and _ColumnEditable.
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
        Observer.Expect('open', '[P.OnOpenPage;L.OnOpenPage;P.OnNewRecord;P.OnAfterGetCurrRecord:;L.OnNewRecord;L.OnAfterGetCurrRecord:0;L.OnNewRecord;L.OnAfterGetCurrRecord:0;L.OnNewRecord;L.OnAfterGetCurrRecord:0;]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[P.OnInsertRecord:;H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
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
        Observer.Expect('open', '[P.OnOpenPage;L.OnOpenPage;P.OnNewRecord;P.OnAfterGetCurrRecord:;L.OnNewRecord;L.OnAfterGetCurrRecord:0;L.OnNewRecord;L.OnAfterGetCurrRecord:0;L.OnNewRecord;L.OnAfterGetCurrRecord:0;]');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[P.OnInsertRecord:;H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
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
        Observer.Expect('open', '[P.OnOpenPage;L.OnOpenPage;P.OnNewRecord;P.OnAfterGetCurrRecord:;L.OnNewRecord;L.OnAfterGetCurrRecord:0;L.OnNewRecord;L.OnAfterGetCurrRecord:0;L.OnNewRecord;L.OnAfterGetCurrRecord:0;]');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[P.OnInsertRecord:;H.OnInsert:/;L.OnNewRecord;L.OnAfterGetCurrRecord:0;L.OnNewRecord;L.OnAfterGetCurrRecord:0;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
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
        Observer.Expect('open', '[P.OnOpenPage;L.OnOpenPage;P.OnNewRecord;P.OnAfterGetCurrRecord:;L.OnNewRecord;L.OnAfterGetCurrRecord:0;L.OnNewRecord;L.OnAfterGetCurrRecord:0;L.OnNewRecord;L.OnAfterGetCurrRecord:0;]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[P.OnInsertRecord:;H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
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
        Observer.Expect('open', '[P.OnOpenPage;L.OnOpenPage;P.OnNewRecord;P.OnAfterGetCurrRecord:;L.OnNewRecord;L.OnAfterGetCurrRecord:0;L.OnNewRecord;L.OnAfterGetCurrRecord:0;L.OnNewRecord;L.OnAfterGetCurrRecord:0;]');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[P.OnInsertRecord:;H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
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
        Observer.Expect('open', '[P.OnOpenPage;L.OnOpenPage;P.OnNewRecord;P.OnAfterGetCurrRecord:;L.OnNewRecord;L.OnAfterGetCurrRecord:0;L.OnNewRecord;L.OnAfterGetCurrRecord:0;L.OnNewRecord;L.OnAfterGetCurrRecord:0;]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[P.OnInsertRecord:;H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    // ---- more host shapes ----

    // CLAIM: with two parts without a link the first Visible() inserts the host and the second runs nothing; a host
    //  page with OnModifyRecord or OnQueryClosePage inserts the same way (OnQueryClosePage runs at Close).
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
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('read2', 'true');
        Observer.Expect('read2_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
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
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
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
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('close_log', '[P.OnQueryClosePage;]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    // ---- a row New() started after OpenView ----

    // CLAIM: on a row New() started after OpenView, with a stored host or on an empty table, Visible() of the part
    //  inserts nothing ([], the host rows as before, nothing at Close), on a ListPlus, a Card and a Document host.
    [Test]
    procedure Route_ListPlus_OpenView_HostRow_New_PartVisible()
    var
        P: TestPage "LT NHR ListPlus";
    begin
        Initialize();
        AddHost();
        P.OpenView();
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
    procedure Route_ListPlus_OpenView_Empty_New_PartVisible()
    var
        P: TestPage "LT NHR ListPlus";
    begin
        Initialize();
        P.OpenView();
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
    procedure Route_Card_OpenView_HostRow_New_PartVisible()
    var
        P: TestPage "LT NHR Card";
    begin
        Initialize();
        AddHost();
        P.OpenView();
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
    procedure Route_Card_OpenView_Empty_New_PartVisible()
    var
        P: TestPage "LT NHR Card";
    begin
        Initialize();
        P.OpenView();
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
    procedure Route_Document_OpenView_HostRow_New_PartVisible()
    var
        P: TestPage "LT NHR Document";
    begin
        Initialize();
        AddHost();
        P.OpenView();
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
    procedure Route_Document_OpenView_Empty_New_PartVisible()
    var
        P: TestPage "LT NHR Document";
    begin
        Initialize();
        P.OpenView();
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

    // ---- an Error() raised by the host page's OnInsertRecord ----

    // CLAIM: an Error() raised by the host page's OnInsertRecord or by an OnBeforeInsertEvent subscriber of the host
    //  table at Visible() of the part is swallowed as the table OnInsert's error is (read = true, the log up to the
    //  error, nothing stored, nothing at Close).
    [Test]
    procedure PageError_ListPlus_PartVisible()
    var
        P: TestPage "LT NHR Page Error ListPlus";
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
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[P.OnInsertRecord;]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure PageError_Document_PartVisible()
    var
        P: TestPage "LT NHR Page Error Document";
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
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[P.OnInsertRecord;]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    // ---- an Error() raised by an OnBeforeInsertEvent subscriber of the host table ----

    [Test]
    procedure SubscriberError_ListPlus_PartVisible()
    var
        P: TestPage "LT NHR Sub ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', SubRows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', SubRows());
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[S.OnBeforeInsertEvent;]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure SubscriberError_Card_PartVisible()
    var
        P: TestPage "LT NHR Sub Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', SubRows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', SubRows());
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[S.OnBeforeInsertEvent;]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure SubscriberError_Document_PartVisible()
    var
        P: TestPage "LT NHR Sub Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', SubRows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', SubRows());
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[S.OnBeforeInsertEvent;]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    // ---- round 8: the other first calls on the routes to a new host row (ListPlus host, plain part) ----

    local procedure RouteCall(Open: Text; StoredHost: Boolean; Call: Text)
    var
        P: TestPage "LT NHR ListPlus";
    begin
        Initialize();
        if StoredHost then
            AddHost();
        case Open of
            'OpenNew':
                P.OpenNew();
            'OpenEdit':
                P.OpenEdit();
            'OpenView':
                P.OpenView();
            else
                Error('LT NHR unknown open %1', Open);
        end;
        Observer.Observe('open', Log.Take());
        P.New();
        Observer.Observe('new_log', Log.Take());
        Observer.Observe('new_rows', Rows());
        Observer.Observe('read', CallPart(P, Call));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
    end;

    local procedure CallPart(var P: TestPage "LT NHR ListPlus"; Call: Text): Text
    begin
        case Call of
            'PartEditable':
                exit(Answer(P.Lines.Editable()));
            'PartFirst':
                exit(Answer(P.Lines.First()));
            'PartLast':
                exit(Answer(P.Lines.Last()));
            'ColumnVisible':
                exit(Answer(P.Lines.Note.Visible()));
            'ColumnValue':
                exit('<' + P.Lines.Note.Value() + '>');
            'ColumnEditable':
                exit(Answer(P.Lines.Note.Editable()));
            'ColumnAsInteger':
                exit(Format(P.Lines."Line No.".AsInteger()));
        end;
        Error('LT NHR unknown call %1', Call);
    end;

    // CLAIM: on the ListPlus host, every first call other than Visible() of the part inserts the row New() started
    //  after OpenNew or OpenEdit ([H.OnInsert:/;], nothing at Close), and none inserts after OpenView; the answers are
    //  as each cell expects.
    [Test]
    procedure RouteCall_ListPlus_OpenNew_New_PartEditable()
    begin
        RouteCall('OpenNew', false, 'PartEditable');
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure RouteCall_ListPlus_OpenNew_New_PartFirst()
    begin
        RouteCall('OpenNew', false, 'PartFirst');
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure RouteCall_ListPlus_OpenNew_New_PartLast()
    begin
        RouteCall('OpenNew', false, 'PartLast');
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure RouteCall_ListPlus_OpenNew_New_ColumnVisible()
    begin
        RouteCall('OpenNew', false, 'ColumnVisible');
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure RouteCall_ListPlus_OpenNew_New_ColumnValue()
    begin
        RouteCall('OpenNew', false, 'ColumnValue');
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure RouteCall_ListPlus_OpenNew_New_ColumnEditable()
    begin
        RouteCall('OpenNew', false, 'ColumnEditable');
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure RouteCall_ListPlus_OpenNew_New_ColumnAsInteger()
    begin
        RouteCall('OpenNew', false, 'ColumnAsInteger');
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '0');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure RouteCall_ListPlus_OpenEdit_HostRow_New_PartEditable()
    begin
        RouteCall('OpenEdit', true, 'PartEditable');
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '2|/|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '2|/|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure RouteCall_ListPlus_OpenEdit_HostRow_New_PartFirst()
    begin
        RouteCall('OpenEdit', true, 'PartFirst');
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '2|/|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '2|/|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure RouteCall_ListPlus_OpenEdit_HostRow_New_PartLast()
    begin
        RouteCall('OpenEdit', true, 'PartLast');
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '2|/|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '2|/|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure RouteCall_ListPlus_OpenEdit_HostRow_New_ColumnVisible()
    begin
        RouteCall('OpenEdit', true, 'ColumnVisible');
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '2|/|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '2|/|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure RouteCall_ListPlus_OpenEdit_HostRow_New_ColumnValue()
    begin
        RouteCall('OpenEdit', true, 'ColumnValue');
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '2|/|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '2|/|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure RouteCall_ListPlus_OpenEdit_HostRow_New_ColumnEditable()
    begin
        RouteCall('OpenEdit', true, 'ColumnEditable');
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '2|/|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '2|/|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure RouteCall_ListPlus_OpenEdit_HostRow_New_ColumnAsInteger()
    begin
        RouteCall('OpenEdit', true, 'ColumnAsInteger');
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '0');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '2|/|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '2|/|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure RouteCall_ListPlus_OpenEdit_Empty_New_PartEditable()
    begin
        RouteCall('OpenEdit', false, 'PartEditable');
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure RouteCall_ListPlus_OpenEdit_Empty_New_PartFirst()
    begin
        RouteCall('OpenEdit', false, 'PartFirst');
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure RouteCall_ListPlus_OpenEdit_Empty_New_PartLast()
    begin
        RouteCall('OpenEdit', false, 'PartLast');
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure RouteCall_ListPlus_OpenEdit_Empty_New_ColumnVisible()
    begin
        RouteCall('OpenEdit', false, 'ColumnVisible');
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure RouteCall_ListPlus_OpenEdit_Empty_New_ColumnValue()
    begin
        RouteCall('OpenEdit', false, 'ColumnValue');
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure RouteCall_ListPlus_OpenEdit_Empty_New_ColumnEditable()
    begin
        RouteCall('OpenEdit', false, 'ColumnEditable');
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure RouteCall_ListPlus_OpenEdit_Empty_New_ColumnAsInteger()
    begin
        RouteCall('OpenEdit', false, 'ColumnAsInteger');
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '0');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure RouteCall_ListPlus_OpenView_HostRow_New_PartEditable()
    begin
        RouteCall('OpenView', true, 'PartEditable');
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure RouteCall_ListPlus_OpenView_HostRow_New_PartFirst()
    begin
        RouteCall('OpenView', true, 'PartFirst');
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure RouteCall_ListPlus_OpenView_HostRow_New_PartLast()
    begin
        RouteCall('OpenView', true, 'PartLast');
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure RouteCall_ListPlus_OpenView_HostRow_New_ColumnVisible()
    begin
        RouteCall('OpenView', true, 'ColumnVisible');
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
    procedure RouteCall_ListPlus_OpenView_HostRow_New_ColumnValue()
    begin
        RouteCall('OpenView', true, 'ColumnValue');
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
    procedure RouteCall_ListPlus_OpenView_HostRow_New_ColumnEditable()
    begin
        RouteCall('OpenView', true, 'ColumnEditable');
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure RouteCall_ListPlus_OpenView_HostRow_New_ColumnAsInteger()
    begin
        RouteCall('OpenView', true, 'ColumnAsInteger');
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', '0');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure RouteCall_ListPlus_OpenView_Empty_New_PartEditable()
    begin
        RouteCall('OpenView', false, 'PartEditable');
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure RouteCall_ListPlus_OpenView_Empty_New_PartFirst()
    begin
        RouteCall('OpenView', false, 'PartFirst');
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure RouteCall_ListPlus_OpenView_Empty_New_PartLast()
    begin
        RouteCall('OpenView', false, 'PartLast');
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure RouteCall_ListPlus_OpenView_Empty_New_ColumnVisible()
    begin
        RouteCall('OpenView', false, 'ColumnVisible');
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
    procedure RouteCall_ListPlus_OpenView_Empty_New_ColumnValue()
    begin
        RouteCall('OpenView', false, 'ColumnValue');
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
    procedure RouteCall_ListPlus_OpenView_Empty_New_ColumnEditable()
    begin
        RouteCall('OpenView', false, 'ColumnEditable');
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure RouteCall_ListPlus_OpenView_Empty_New_ColumnAsInteger()
    begin
        RouteCall('OpenView', false, 'ColumnAsInteger');
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', '0');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    // ---- round 8: a host table whose OnInsert assigns the key, then a key or a name typed after Visible() ----

    local procedure KeyRows(): Text
    var
        Host: Record "LT NHR Key Host";
        Result: Text;
    begin
        Result := Format(Host.Count());
        if Host.FindSet() then
            repeat
                Result += '|' + Host."No." + '/' + Host.Name;
            until Host.Next() = 0;
        exit(Result);
    end;

    // CLAIM: when the host table's OnInsert assigns the key 'K1', Visible() inserts the row with K1 and the page shows
    //  K1; a key typed afterwards is not kept, and a name typed afterwards is shown and saved at Close
    //  ([H.OnModify:K1/N1;]).
    [Test]
    procedure KeyAssigned_ListPlus_PartVisible_ThenKeyTyped()
    var
        P: TestPage "LT NHR Key ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', KeyRows());
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value());
        P."No.".SetValue('A1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', KeyRows());
        Observer.Observe('typed_shown', P."No.".Value() + '/' + P.Name.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', KeyRows());
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|K1/');
        Observer.Expect('read_shown', 'K1/');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|K1/');
        Observer.Expect('typed_shown', 'K1/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|K1/');
        Observer.Verify();
    end;

    [Test]
    procedure KeyAssigned_ListPlus_PartVisible_ThenNameTyped()
    var
        P: TestPage "LT NHR Key ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', KeyRows());
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', KeyRows());
        Observer.Observe('typed_shown', P."No.".Value() + '/' + P.Name.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', KeyRows());
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|K1/');
        Observer.Expect('read_shown', 'K1/');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|K1/');
        Observer.Expect('typed_shown', 'K1/N1');
        Observer.Expect('close_log', '[H.OnModify:K1/N1;]');
        Observer.Expect('close_rows', '1|K1/N1');
        Observer.Verify();
    end;

    [Test]
    procedure KeyAssigned_Card_PartVisible_ThenKeyTyped()
    var
        P: TestPage "LT NHR Key Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', KeyRows());
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value());
        P."No.".SetValue('A1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', KeyRows());
        Observer.Observe('typed_shown', P."No.".Value() + '/' + P.Name.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', KeyRows());
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|K1/');
        Observer.Expect('read_shown', 'K1/');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|K1/');
        Observer.Expect('typed_shown', 'K1/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|K1/');
        Observer.Verify();
    end;

    [Test]
    procedure KeyAssigned_Card_PartVisible_ThenNameTyped()
    var
        P: TestPage "LT NHR Key Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', KeyRows());
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', KeyRows());
        Observer.Observe('typed_shown', P."No.".Value() + '/' + P.Name.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', KeyRows());
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|K1/');
        Observer.Expect('read_shown', 'K1/');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|K1/');
        Observer.Expect('typed_shown', 'K1/N1');
        Observer.Expect('close_log', '[H.OnModify:K1/N1;]');
        Observer.Expect('close_rows', '1|K1/N1');
        Observer.Verify();
    end;

    [Test]
    procedure KeyAssigned_Document_PartVisible_ThenKeyTyped()
    var
        P: TestPage "LT NHR Key Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', KeyRows());
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value());
        P."No.".SetValue('A1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', KeyRows());
        Observer.Observe('typed_shown', P."No.".Value() + '/' + P.Name.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', KeyRows());
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|K1/');
        Observer.Expect('read_shown', 'K1/');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|K1/');
        Observer.Expect('typed_shown', 'K1/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|K1/');
        Observer.Verify();
    end;

    [Test]
    procedure KeyAssigned_Document_PartVisible_ThenNameTyped()
    var
        P: TestPage "LT NHR Key Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', KeyRows());
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', KeyRows());
        Observer.Observe('typed_shown', P."No.".Value() + '/' + P.Name.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', KeyRows());
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnInsert:/;]');
        Observer.Expect('read_rows', '1|K1/');
        Observer.Expect('read_shown', 'K1/');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|K1/');
        Observer.Expect('typed_shown', 'K1/N1');
        Observer.Expect('close_log', '[H.OnModify:K1/N1;]');
        Observer.Expect('close_rows', '1|K1/N1');
        Observer.Verify();
    end;
}

table 78194 "LT NHR Sub Host"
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
}

codeunit 78195 "LT NHR Sub Host Subscriber"
{
    [EventSubscriber(ObjectType::Table, Database::"LT NHR Sub Host", 'OnBeforeInsertEvent', '', false, false)]
    local procedure FailBeforeInsert(var Rec: Record "LT NHR Sub Host"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT NHR Log";
    begin
        Log.Add('S.OnBeforeInsertEvent');
        Error('LT NHR subscriber insert failed');
    end;
}

page 78196 "LT NHR Sub ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NHR Sub Host";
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

page 78197 "LT NHR Sub Card"
{
    PageType = Card;
    SourceTable = "LT NHR Sub Host";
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

page 78198 "LT NHR Sub Document"
{
    PageType = Document;
    SourceTable = "LT NHR Sub Host";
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

page 78199 "LT NHR Page Error ListPlus"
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
        Error('LT NHR page insert failed');
    end;

    var
        Log: Codeunit "LT NHR Log";
}

page 78202 "LT NHR Page Error Document"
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
        Error('LT NHR page insert failed');
    end;

    var
        Log: Codeunit "LT NHR Log";
}

table 78203 "LT NHR Key Host"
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
        if "No." = '' then
            "No." := 'K1';
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT NHR Log";
    begin
        Log.Add('H.OnModify:' + "No." + '/' + Name);
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT NHR Log";
    begin
        Log.Add('H.OnRename:' + xRec."No." + '>' + "No.");
    end;
}

page 78204 "LT NHR Key ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NHR Key Host";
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

page 78205 "LT NHR Key Card"
{
    PageType = Card;
    SourceTable = "LT NHR Key Host";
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

page 78206 "LT NHR Key Document"
{
    PageType = Document;
    SourceTable = "LT NHR Key Host";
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
