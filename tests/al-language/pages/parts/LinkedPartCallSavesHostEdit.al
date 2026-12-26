// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-subpagelink-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); SH Trace (codeunit 53001)
// local object: the host table's OnInsert and OnModify, the host pages (their type, the area of their part) and their part are under
//   test (tables 62940, 62941, log codeunit 53001, pages 62943-62949, test codeunit 62950: one test codeunit, as the log codeunit is
//   SingleInstance).
// Probe: a TestPage host (ListPlus, Card or Document) holds an unsaved edit of its stored row, and the test makes the first call on
//   its one part, which is linked to the host's key by SubPageLink. Is the edit saved at that call (the host table's OnModify) or only
//   at Close? NewSetValueInsertShapes.al (testpage/new-setvalue-insert, corpus PR 2241) measures that the part's first Visible() saves
//   the edit after OpenNew + New() and a SetValue that inserted the row. NewHostTypedPartCallShapes.al (corpus PR 2213) measures the
//   same save for a part with no link. This file varies one fact at a time on each of the three host types:
//   - the route: OpenNew then a SetValue of a field outside the blank key (the SetValue inserts the row with the field blank);
//     OpenNew + New() and the same SetValue; OpenEdit on a stored host and a SetValue of a field outside the key (no insert);
//   - the first call on the part: Visible(), Editable(), First(), Last(), New() of the part, Value() of a part field; or none
//     (Close only);
//   - the part's area: the content area, or the FactBoxes (with the same SubPageLink);
//   - the rows of the part table: none (the cells without a rows name); *_OtherRows_*: two rows (10000, 20000) of another
//     document, none matching the link; *_MatchRow_*: one row (30000) that matches the link (Doc No. = the host's "No.":
//     blank on OpenNew, H1 on OpenEdit); *_OtherAndMatchRow_*: that row and two rows (10000, 20000) of document A, which sorts
//     before the linked value (the *_OtherRows_* document, OTHER, sorts after it); *_Match2_*: two matching rows (30000, 40000);
//     *_MatchMany_*: 60 matching rows (10000, 20000, ... 600000) and two rows of document OTHER (9000001, 9000002); on OpenEdit
//     also two rows of document A (1, 2) (no Code sorts before the blank value of OpenNew). *_RowsBefore_*: two rows (10000,
//     20000) of document A, none matching; *_RowsAround_*: those two and the two OTHER rows, none matching. Both after OpenEdit.
//   Each cell records the log of the host table's triggers and the host rows after the SetValue, after the call and after Close;
//   a cell with rows in the part table also records that table's rows after Close (*_MatchMany_*: their count, first row, last row
//   and the sum of "Line No."). Some cells then read which row the part shows after the call (`shown`) and the log after that
//   read (`shown_log`).
// Result: asserted; the values of four observe runs, each the same on 27.5, 28.5 and 29.0; no call raised.
//   Empty part table (run 49207483073, head 3e861f50b); rows in the part table (observe rounds of corpus PR 2508, head 07f33f4ee,
//   and of corpus PR 2723, head 962a2f9d5); *_RowsBefore_* and *_RowsAround_* (observe round of corpus PR 2858, head aa25e064d).
//   - A part linked by SubPageLink in the content area: its first call saves the host's edit at the call: `read_log` =
//     `[H.OnModify:/N1;]` after OpenNew and after OpenNew + New(), `[H.OnModify:H1/N1;]` after OpenEdit on the stored host, and
//     Close saves nothing more (`close_log` = `[]`). The same on ListPlus, Card and Document hosts.
//     Empty table, OtherRows, MatchRow, Match2 and MatchMany: Visible(), Editable(), First(), Last(), New() of the part and
//     Value() of a part field, on all three routes. OtherAndMatchRow: Value() after OpenEdit. RowsBefore and RowsAround (no
//     matching row, rows sorting before the linked value): the same six calls after OpenEdit, on all three host types.
//   - The same part in the FactBoxes, empty table or OtherRows (OtherRows: after OpenNew and OpenEdit): its first Visible() saves
//     nothing (`read_log` = `[]`), and Close saves the edit.
//   - Empty table with no call on the part: Close saves the edit (`close_log` = `[H.OnModify:/N1;]`, `[H.OnModify:H1/N1;]` after
//     OpenEdit).
//   - The SetValue of Name inserts the new row with Name blank after OpenNew and after OpenNew + New() (`typed_log` =
//     `[H.OnInsert:/;]`); after OpenEdit on the stored host it runs nothing (`[]`).
//   - The answers: Visible() and Editable() true. Empty table, OtherRows, RowsBefore and RowsAround: First() and Last() false
//     and the field Value() `0`
//     (no row shown). MatchRow: First() and Last() true, Value() `30000`; the row is `30000` after Last() (all routes) and after
//     First() on OpenNew + New(). Match2: First() on `30000`, Last() on `40000`, Value() `30000`. MatchMany: First() on `10000`,
//     Last() on `600000` (the linked rows only), Value() `10000`. OtherAndMatchRow: Value() `30000`. After New(), where read
//     (Match2 and MatchMany on all routes, MatchRow on OpenNew + New()), the part stands on a row with "Line No." `0`, and reading
//     it logs nothing (`shown_log` = `[]`).
//   - With rows in the part table, it holds the same rows after Close; New() of the part with no SetValue in it adds none.
// Not measured: more than one part; a part with a Provider, a SubPageView or other link fields; other row counts or keys (of
//   matching rows, other than 1, 2 and 60; 2 matching rows only without non-matching ones; 60 only together with them; with no matching row,
//   non-matching rows other than two on one side or two on each side); with rows in the part table, Close with no part call; with other rows
//   and one matching row, anything but Value() after OpenEdit; in the FactBoxes, calls other than Visible(), and with rows in the
//   table a matching row, rows sorting before the linked value and the OpenNew + New() route; host or part page triggers; a host opened in another way (OpenView,
//   Page.Run under Trap, RunModal); host page types other than ListPlus, Card and Document; a second call on the part (other than the `shown` read); a failing
//   save at the call; page extensions and subscribers.
// BC versions: 27-29

table 62940 "LPS Host"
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
        Log.Add('H.OnInsert:' + Show());
    end;

    trigger OnModify()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('H.OnModify:' + Show());
    end;

    procedure Show(): Text
    begin
        exit("No." + '/' + Name);
    end;
}

table 62941 "LPS Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Doc No."; Code[20]) { DataClassification = SystemMetadata; }
        field(2; "Line No."; Integer) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Doc No.", "Line No.") { Clustered = true; }
    }
}

page 62943 "LPS Lines"
{
    PageType = ListPart;
    SourceTable = "LPS Line";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }
}

page 62944 "LPS Linked ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LPS Host";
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
            part(Lines; "LPS Lines") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }
}

page 62945 "LPS FactBoxLinked ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LPS Host";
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
            part(Lines; "LPS Lines") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }
}

page 62946 "LPS Linked Card"
{
    PageType = Card;
    SourceTable = "LPS Host";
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
            part(Lines; "LPS Lines") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }
}

page 62947 "LPS FactBoxLinked Card"
{
    PageType = Card;
    SourceTable = "LPS Host";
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
            part(Lines; "LPS Lines") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }
}

page 62948 "LPS Linked Document"
{
    PageType = Document;
    SourceTable = "LPS Host";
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
            part(Lines; "LPS Lines") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }
}

page 62949 "LPS FactBoxLinked Document"
{
    PageType = Document;
    SourceTable = "LPS Host";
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
            part(Lines; "LPS Lines") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }
}

codeunit 62950 "LPS Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";

    local procedure Initialize()
    var
        Host: Record "LPS Host";
        Line: Record "LPS Line";
    begin
        Host.DeleteAll();
        Line.DeleteAll();
        Log.Take();
    end;

    local procedure AddHost()
    var
        Host: Record "LPS Host";
    begin
        Host."No." := 'H1';
        Host.Name := 'Stored';
        Host.Insert();
        Log.Take();
    end;

    local procedure Rows(): Text
    var
        Host: Record "LPS Host";
        Result: Text;
    begin
        Result := Format(Host.Count());
        if Host.FindSet() then
            repeat
                Result += '|' + Host.Show();
            until Host.Next() = 0;
        exit(Result);
    end;

    local procedure Answer(Value: Boolean): Text
    begin
        if Value then
            exit('true');
        exit('false');
    end;

    local procedure AddLine(DocNo: Code[20]; LineNo: Integer)
    var
        Line: Record "LPS Line";
    begin
        Line."Doc No." := DocNo;
        Line."Line No." := LineNo;
        Line.Insert();
    end;

    local procedure AddOtherLines()
    begin
        AddLine('OTHER', 10000);
        AddLine('OTHER', 20000);
    end;

    local procedure LineRows(): Text
    var
        Line: Record "LPS Line";
        Result: Text;
    begin
        Result := Format(Line.Count());
        if Line.FindSet() then
            repeat
                Result += '|' + Line."Doc No." + '/' + Format(Line."Line No.", 0, 9);
            until Line.Next() = 0;
        exit(Result);
    end;

    local procedure AddManyLines(DocNo: Code[20])
    var
        i: Integer;
    begin
        for i := 1 to 60 do
            AddLine(DocNo, i * 10000);
    end;

    // The part table's rows in short: their count, the first, the last and the sum of the line numbers.
    local procedure LineSummary(): Text
    var
        Line: Record "LPS Line";
        Result: Text;
        Total: BigInteger;
    begin
        Result := Format(Line.Count());
        if Line.FindSet() then begin
            Result += '|' + Line."Doc No." + '/' + Format(Line."Line No.", 0, 9);
            repeat
                Total += Line."Line No.";
            until Line.Next() = 0;
            Result += '|' + Line."Doc No." + '/' + Format(Line."Line No.", 0, 9) + '|' + Format(Total, 0, 9);
        end;
        exit(Result);
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_PartVisible()
    var
        P: TestPage "LPS Linked ListPlus";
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

    [Test]
    procedure ListPlus_Linked_OpenNew_PartEditable()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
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

    [Test]
    procedure ListPlus_Linked_OpenNew_PartFirst()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_PartLast()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_PartNew()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_ColumnValue()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', '0');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_CloseOnly()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('close_log', '[H.OnModify:/N1;]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_PartVisible()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        P.New();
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

    [Test]
    procedure ListPlus_Linked_OpenNew_New_PartEditable()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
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

    [Test]
    procedure ListPlus_Linked_OpenNew_New_PartFirst()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_PartLast()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_PartNew()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_ColumnValue()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', '0');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_CloseOnly()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('close_log', '[H.OnModify:/N1;]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_PartVisible()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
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
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_PartEditable()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_PartFirst()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_PartLast()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_PartNew()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_ColumnValue()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', '0');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_CloseOnly()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_FactBoxLinked_OpenNew_PartVisible()
    var
        P: TestPage "LPS FactBoxLinked ListPlus";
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
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('close_log', '[H.OnModify:/N1;]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_FactBoxLinked_OpenNew_CloseOnly()
    var
        P: TestPage "LPS FactBoxLinked ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('close_log', '[H.OnModify:/N1;]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_FactBoxLinked_OpenNew_New_PartVisible()
    var
        P: TestPage "LPS FactBoxLinked ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        P.New();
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
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('close_log', '[H.OnModify:/N1;]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_FactBoxLinked_OpenNew_New_CloseOnly()
    var
        P: TestPage "LPS FactBoxLinked ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('close_log', '[H.OnModify:/N1;]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_FactBoxLinked_OpenEdit_HostRow_PartVisible()
    var
        P: TestPage "LPS FactBoxLinked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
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
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_FactBoxLinked_OpenEdit_HostRow_CloseOnly()
    var
        P: TestPage "LPS FactBoxLinked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_PartVisible()
    var
        P: TestPage "LPS Linked Card";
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

    [Test]
    procedure Card_Linked_OpenNew_PartEditable()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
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

    [Test]
    procedure Card_Linked_OpenNew_PartFirst()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_PartLast()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_PartNew()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_ColumnValue()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', '0');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_CloseOnly()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('close_log', '[H.OnModify:/N1;]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_PartVisible()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        P.New();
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

    [Test]
    procedure Card_Linked_OpenNew_New_PartEditable()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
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

    [Test]
    procedure Card_Linked_OpenNew_New_PartFirst()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_PartLast()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_PartNew()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_ColumnValue()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', '0');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_CloseOnly()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('close_log', '[H.OnModify:/N1;]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_PartVisible()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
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
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_PartEditable()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_PartFirst()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_PartLast()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_PartNew()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_ColumnValue()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', '0');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_CloseOnly()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_FactBoxLinked_OpenNew_PartVisible()
    var
        P: TestPage "LPS FactBoxLinked Card";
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
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('close_log', '[H.OnModify:/N1;]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_FactBoxLinked_OpenNew_CloseOnly()
    var
        P: TestPage "LPS FactBoxLinked Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('close_log', '[H.OnModify:/N1;]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_FactBoxLinked_OpenNew_New_PartVisible()
    var
        P: TestPage "LPS FactBoxLinked Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        P.New();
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
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('close_log', '[H.OnModify:/N1;]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_FactBoxLinked_OpenNew_New_CloseOnly()
    var
        P: TestPage "LPS FactBoxLinked Card";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('close_log', '[H.OnModify:/N1;]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_FactBoxLinked_OpenEdit_HostRow_PartVisible()
    var
        P: TestPage "LPS FactBoxLinked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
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
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_FactBoxLinked_OpenEdit_HostRow_CloseOnly()
    var
        P: TestPage "LPS FactBoxLinked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_PartVisible()
    var
        P: TestPage "LPS Linked Document";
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

    [Test]
    procedure Document_Linked_OpenNew_PartEditable()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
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

    [Test]
    procedure Document_Linked_OpenNew_PartFirst()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_PartLast()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_PartNew()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_ColumnValue()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', '0');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_CloseOnly()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('close_log', '[H.OnModify:/N1;]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_PartVisible()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        P.New();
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

    [Test]
    procedure Document_Linked_OpenNew_New_PartEditable()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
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

    [Test]
    procedure Document_Linked_OpenNew_New_PartFirst()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_PartLast()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_PartNew()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_ColumnValue()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', '0');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_CloseOnly()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('close_log', '[H.OnModify:/N1;]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_PartVisible()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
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
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_PartEditable()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_PartFirst()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_PartLast()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_PartNew()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_ColumnValue()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', '0');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_CloseOnly()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_FactBoxLinked_OpenNew_PartVisible()
    var
        P: TestPage "LPS FactBoxLinked Document";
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
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('close_log', '[H.OnModify:/N1;]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_FactBoxLinked_OpenNew_CloseOnly()
    var
        P: TestPage "LPS FactBoxLinked Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('close_log', '[H.OnModify:/N1;]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_FactBoxLinked_OpenNew_New_PartVisible()
    var
        P: TestPage "LPS FactBoxLinked Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        P.New();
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
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('close_log', '[H.OnModify:/N1;]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_FactBoxLinked_OpenNew_New_CloseOnly()
    var
        P: TestPage "LPS FactBoxLinked Document";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('close_log', '[H.OnModify:/N1;]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_FactBoxLinked_OpenEdit_HostRow_PartVisible()
    var
        P: TestPage "LPS FactBoxLinked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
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
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_FactBoxLinked_OpenEdit_HostRow_CloseOnly()
    var
        P: TestPage "LPS FactBoxLinked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_OtherRows_PartVisible()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddOtherLines();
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
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_OtherRows_PartFirst()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddOtherLines();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_OtherRows_PartNew()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddOtherLines();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_OtherRows_ColumnValue()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddOtherLines();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', '0');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_OtherRows_PartVisible()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddOtherLines();
        P.OpenEdit();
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
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_OtherRows_PartFirst()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddOtherLines();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_OtherRows_PartNew()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddOtherLines();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_OtherRows_ColumnValue()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddOtherLines();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', '0');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_MatchRow_PartVisible()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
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
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '1|/30000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_MatchRow_PartFirst()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '1|/30000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_MatchRow_PartNew()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '1|/30000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_MatchRow_ColumnValue()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', '30000');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '1|/30000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_MatchRow_PartVisible()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('H1', 30000);
        P.OpenEdit();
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
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '1|H1/30000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_MatchRow_PartFirst()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('H1', 30000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '1|H1/30000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_MatchRow_PartNew()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('H1', 30000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '1|H1/30000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_MatchRow_ColumnValue()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('H1', 30000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', '30000');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '1|H1/30000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_OtherAndMatchRow_ColumnValue()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 10000);
        AddLine('A', 20000);
        AddLine('H1', 30000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', '30000');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '3|A/10000|A/20000|H1/30000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_FactBoxLinked_OpenNew_OtherRows_PartVisible()
    var
        P: TestPage "LPS FactBoxLinked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddOtherLines();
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
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('close_log', '[H.OnModify:/N1;]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_FactBoxLinked_OpenEdit_HostRow_OtherRows_PartVisible()
    var
        P: TestPage "LPS FactBoxLinked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddOtherLines();
        P.OpenEdit();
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
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_OtherRows_PartVisible()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddOtherLines();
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
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_OtherRows_PartFirst()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddOtherLines();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_OtherRows_PartNew()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddOtherLines();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_OtherRows_ColumnValue()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddOtherLines();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', '0');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_OtherRows_PartVisible()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddOtherLines();
        P.OpenEdit();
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
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_OtherRows_PartFirst()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddOtherLines();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_OtherRows_PartNew()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddOtherLines();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_OtherRows_ColumnValue()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddOtherLines();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', '0');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_MatchRow_PartVisible()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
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
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '1|/30000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_MatchRow_PartFirst()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '1|/30000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_MatchRow_PartNew()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '1|/30000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_MatchRow_ColumnValue()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', '30000');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '1|/30000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_MatchRow_PartVisible()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('H1', 30000);
        P.OpenEdit();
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
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '1|H1/30000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_MatchRow_PartFirst()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('H1', 30000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '1|H1/30000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_MatchRow_PartNew()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('H1', 30000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '1|H1/30000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_MatchRow_ColumnValue()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('H1', 30000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', '30000');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '1|H1/30000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_OtherAndMatchRow_ColumnValue()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 10000);
        AddLine('A', 20000);
        AddLine('H1', 30000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', '30000');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '3|A/10000|A/20000|H1/30000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_FactBoxLinked_OpenNew_OtherRows_PartVisible()
    var
        P: TestPage "LPS FactBoxLinked Card";
    begin
        Log.Reset();
        Initialize();
        AddOtherLines();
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
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('close_log', '[H.OnModify:/N1;]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_FactBoxLinked_OpenEdit_HostRow_OtherRows_PartVisible()
    var
        P: TestPage "LPS FactBoxLinked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddOtherLines();
        P.OpenEdit();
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
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_OtherRows_PartVisible()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddOtherLines();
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
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_OtherRows_PartFirst()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddOtherLines();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_OtherRows_PartNew()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddOtherLines();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_OtherRows_ColumnValue()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddOtherLines();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', '0');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_OtherRows_PartVisible()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddOtherLines();
        P.OpenEdit();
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
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_OtherRows_PartFirst()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddOtherLines();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_OtherRows_PartNew()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddOtherLines();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_OtherRows_ColumnValue()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddOtherLines();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', '0');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_MatchRow_PartVisible()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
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
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '1|/30000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_MatchRow_PartFirst()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '1|/30000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_MatchRow_PartNew()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '1|/30000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_MatchRow_ColumnValue()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', '30000');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '1|/30000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_MatchRow_PartVisible()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('H1', 30000);
        P.OpenEdit();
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
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '1|H1/30000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_MatchRow_PartFirst()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('H1', 30000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '1|H1/30000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_MatchRow_PartNew()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('H1', 30000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '1|H1/30000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_MatchRow_ColumnValue()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('H1', 30000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', '30000');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '1|H1/30000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_OtherAndMatchRow_ColumnValue()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 10000);
        AddLine('A', 20000);
        AddLine('H1', 30000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', '30000');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '3|A/10000|A/20000|H1/30000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_FactBoxLinked_OpenNew_OtherRows_PartVisible()
    var
        P: TestPage "LPS FactBoxLinked Document";
    begin
        Log.Reset();
        Initialize();
        AddOtherLines();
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
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|/');
        Observer.Expect('close_log', '[H.OnModify:/N1;]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_FactBoxLinked_OpenEdit_HostRow_OtherRows_PartVisible()
    var
        P: TestPage "LPS FactBoxLinked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddOtherLines();
        P.OpenEdit();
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
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_OtherRows_PartEditable()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddOtherLines();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_OtherRows_PartLast()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddOtherLines();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_OtherRows_PartEditable()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddOtherLines();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_OtherRows_PartLast()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddOtherLines();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_OtherRows_PartVisible()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddOtherLines();
        P.OpenNew();
        P.New();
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
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_OtherRows_PartEditable()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddOtherLines();
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_OtherRows_PartFirst()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddOtherLines();
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_OtherRows_PartLast()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddOtherLines();
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_OtherRows_PartNew()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddOtherLines();
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_OtherRows_ColumnValue()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddOtherLines();
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', '0');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_OtherRows_PartEditable()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddOtherLines();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_OtherRows_PartLast()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddOtherLines();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_OtherRows_PartEditable()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddOtherLines();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_OtherRows_PartLast()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddOtherLines();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_OtherRows_PartVisible()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddOtherLines();
        P.OpenNew();
        P.New();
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
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_OtherRows_PartEditable()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddOtherLines();
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_OtherRows_PartFirst()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddOtherLines();
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_OtherRows_PartLast()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddOtherLines();
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_OtherRows_PartNew()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddOtherLines();
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_OtherRows_ColumnValue()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddOtherLines();
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', '0');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_OtherRows_PartEditable()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddOtherLines();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_OtherRows_PartLast()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddOtherLines();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_OtherRows_PartEditable()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddOtherLines();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_OtherRows_PartLast()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddOtherLines();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_OtherRows_PartVisible()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddOtherLines();
        P.OpenNew();
        P.New();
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
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_OtherRows_PartEditable()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddOtherLines();
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_OtherRows_PartFirst()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddOtherLines();
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_OtherRows_PartLast()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddOtherLines();
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_OtherRows_PartNew()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddOtherLines();
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_OtherRows_ColumnValue()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddOtherLines();
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', '0');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_MatchRow_PartEditable()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '1|/30000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_MatchRow_PartLast()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '30000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '1|/30000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_MatchRow_PartVisible()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        P.OpenNew();
        P.New();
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
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '1|/30000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_MatchRow_PartEditable()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '1|/30000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_MatchRow_PartFirst()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '30000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '1|/30000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_MatchRow_PartLast()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '30000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '1|/30000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_MatchRow_PartNew()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '0');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '1|/30000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_MatchRow_ColumnValue()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', '30000');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '1|/30000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_MatchRow_PartEditable()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('H1', 30000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '1|H1/30000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_MatchRow_PartLast()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('H1', 30000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('shown', '30000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '1|H1/30000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_Match2_PartVisible()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        AddLine('', 40000);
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
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|/30000|/40000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_Match2_PartEditable()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        AddLine('', 40000);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|/30000|/40000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_Match2_PartFirst()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        AddLine('', 40000);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '30000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|/30000|/40000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_Match2_PartLast()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        AddLine('', 40000);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '40000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|/30000|/40000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_Match2_PartNew()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        AddLine('', 40000);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '0');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|/30000|/40000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_Match2_ColumnValue()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        AddLine('', 40000);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', '30000');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|/30000|/40000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_Match2_PartVisible()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        AddLine('', 40000);
        P.OpenNew();
        P.New();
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
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|/30000|/40000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_Match2_PartEditable()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        AddLine('', 40000);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|/30000|/40000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_Match2_PartFirst()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        AddLine('', 40000);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '30000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|/30000|/40000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_Match2_PartLast()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        AddLine('', 40000);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '40000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|/30000|/40000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_Match2_PartNew()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        AddLine('', 40000);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '0');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|/30000|/40000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_Match2_ColumnValue()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        AddLine('', 40000);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', '30000');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|/30000|/40000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_Match2_PartVisible()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('H1', 30000);
        AddLine('H1', 40000);
        P.OpenEdit();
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
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|H1/30000|H1/40000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_Match2_PartEditable()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('H1', 30000);
        AddLine('H1', 40000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|H1/30000|H1/40000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_Match2_PartFirst()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('H1', 30000);
        AddLine('H1', 40000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('shown', '30000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|H1/30000|H1/40000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_Match2_PartLast()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('H1', 30000);
        AddLine('H1', 40000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('shown', '40000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|H1/30000|H1/40000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_Match2_PartNew()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('H1', 30000);
        AddLine('H1', 40000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('shown', '0');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|H1/30000|H1/40000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_Match2_ColumnValue()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('H1', 30000);
        AddLine('H1', 40000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', '30000');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|H1/30000|H1/40000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_MatchMany_PartVisible()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddManyLines('');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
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
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '62|/10000|OTHER/9000002|36300003');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_MatchMany_PartEditable()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddManyLines('');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '62|/10000|OTHER/9000002|36300003');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_MatchMany_PartFirst()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddManyLines('');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '10000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '62|/10000|OTHER/9000002|36300003');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_MatchMany_PartLast()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddManyLines('');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '600000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '62|/10000|OTHER/9000002|36300003');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_MatchMany_PartNew()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddManyLines('');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '0');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '62|/10000|OTHER/9000002|36300003');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_MatchMany_ColumnValue()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddManyLines('');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', '10000');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '62|/10000|OTHER/9000002|36300003');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_MatchMany_PartVisible()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddManyLines('');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenNew();
        P.New();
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
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '62|/10000|OTHER/9000002|36300003');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_MatchMany_PartEditable()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddManyLines('');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '62|/10000|OTHER/9000002|36300003');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_MatchMany_PartFirst()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddManyLines('');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '10000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '62|/10000|OTHER/9000002|36300003');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_MatchMany_PartLast()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddManyLines('');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '600000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '62|/10000|OTHER/9000002|36300003');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_MatchMany_PartNew()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddManyLines('');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '0');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '62|/10000|OTHER/9000002|36300003');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_MatchMany_ColumnValue()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddManyLines('');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', '10000');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '62|/10000|OTHER/9000002|36300003');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_MatchMany_PartVisible()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 1);
        AddLine('A', 2);
        AddManyLines('H1');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenEdit();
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
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '64|A/1|OTHER/9000002|36300006');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_MatchMany_PartEditable()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 1);
        AddLine('A', 2);
        AddManyLines('H1');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '64|A/1|OTHER/9000002|36300006');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_MatchMany_PartFirst()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 1);
        AddLine('A', 2);
        AddManyLines('H1');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('shown', '10000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '64|A/1|OTHER/9000002|36300006');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_MatchMany_PartLast()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 1);
        AddLine('A', 2);
        AddManyLines('H1');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('shown', '600000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '64|A/1|OTHER/9000002|36300006');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_MatchMany_PartNew()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 1);
        AddLine('A', 2);
        AddManyLines('H1');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('shown', '0');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '64|A/1|OTHER/9000002|36300006');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_MatchMany_ColumnValue()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 1);
        AddLine('A', 2);
        AddManyLines('H1');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', '10000');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '64|A/1|OTHER/9000002|36300006');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_MatchRow_PartEditable()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '1|/30000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_MatchRow_PartLast()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '30000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '1|/30000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_MatchRow_PartVisible()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        P.OpenNew();
        P.New();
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
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '1|/30000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_MatchRow_PartEditable()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '1|/30000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_MatchRow_PartFirst()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '30000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '1|/30000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_MatchRow_PartLast()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '30000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '1|/30000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_MatchRow_PartNew()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '0');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '1|/30000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_MatchRow_ColumnValue()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', '30000');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '1|/30000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_MatchRow_PartEditable()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('H1', 30000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '1|H1/30000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_MatchRow_PartLast()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('H1', 30000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('shown', '30000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '1|H1/30000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_Match2_PartVisible()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        AddLine('', 40000);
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
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|/30000|/40000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_Match2_PartEditable()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        AddLine('', 40000);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|/30000|/40000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_Match2_PartFirst()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        AddLine('', 40000);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '30000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|/30000|/40000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_Match2_PartLast()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        AddLine('', 40000);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '40000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|/30000|/40000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_Match2_PartNew()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        AddLine('', 40000);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '0');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|/30000|/40000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_Match2_ColumnValue()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        AddLine('', 40000);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', '30000');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|/30000|/40000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_Match2_PartVisible()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        AddLine('', 40000);
        P.OpenNew();
        P.New();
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
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|/30000|/40000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_Match2_PartEditable()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        AddLine('', 40000);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|/30000|/40000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_Match2_PartFirst()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        AddLine('', 40000);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '30000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|/30000|/40000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_Match2_PartLast()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        AddLine('', 40000);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '40000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|/30000|/40000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_Match2_PartNew()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        AddLine('', 40000);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '0');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|/30000|/40000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_Match2_ColumnValue()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        AddLine('', 40000);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', '30000');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|/30000|/40000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_Match2_PartVisible()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('H1', 30000);
        AddLine('H1', 40000);
        P.OpenEdit();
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
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|H1/30000|H1/40000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_Match2_PartEditable()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('H1', 30000);
        AddLine('H1', 40000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|H1/30000|H1/40000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_Match2_PartFirst()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('H1', 30000);
        AddLine('H1', 40000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('shown', '30000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|H1/30000|H1/40000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_Match2_PartLast()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('H1', 30000);
        AddLine('H1', 40000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('shown', '40000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|H1/30000|H1/40000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_Match2_PartNew()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('H1', 30000);
        AddLine('H1', 40000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('shown', '0');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|H1/30000|H1/40000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_Match2_ColumnValue()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('H1', 30000);
        AddLine('H1', 40000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', '30000');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|H1/30000|H1/40000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_MatchMany_PartVisible()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddManyLines('');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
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
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '62|/10000|OTHER/9000002|36300003');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_MatchMany_PartEditable()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddManyLines('');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '62|/10000|OTHER/9000002|36300003');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_MatchMany_PartFirst()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddManyLines('');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '10000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '62|/10000|OTHER/9000002|36300003');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_MatchMany_PartLast()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddManyLines('');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '600000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '62|/10000|OTHER/9000002|36300003');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_MatchMany_PartNew()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddManyLines('');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '0');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '62|/10000|OTHER/9000002|36300003');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_MatchMany_ColumnValue()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddManyLines('');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', '10000');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '62|/10000|OTHER/9000002|36300003');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_MatchMany_PartVisible()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddManyLines('');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenNew();
        P.New();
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
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '62|/10000|OTHER/9000002|36300003');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_MatchMany_PartEditable()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddManyLines('');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '62|/10000|OTHER/9000002|36300003');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_MatchMany_PartFirst()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddManyLines('');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '10000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '62|/10000|OTHER/9000002|36300003');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_MatchMany_PartLast()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddManyLines('');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '600000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '62|/10000|OTHER/9000002|36300003');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_MatchMany_PartNew()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddManyLines('');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '0');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '62|/10000|OTHER/9000002|36300003');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_MatchMany_ColumnValue()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddManyLines('');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', '10000');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '62|/10000|OTHER/9000002|36300003');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_MatchMany_PartVisible()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 1);
        AddLine('A', 2);
        AddManyLines('H1');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenEdit();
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
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '64|A/1|OTHER/9000002|36300006');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_MatchMany_PartEditable()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 1);
        AddLine('A', 2);
        AddManyLines('H1');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '64|A/1|OTHER/9000002|36300006');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_MatchMany_PartFirst()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 1);
        AddLine('A', 2);
        AddManyLines('H1');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('shown', '10000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '64|A/1|OTHER/9000002|36300006');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_MatchMany_PartLast()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 1);
        AddLine('A', 2);
        AddManyLines('H1');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('shown', '600000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '64|A/1|OTHER/9000002|36300006');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_MatchMany_PartNew()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 1);
        AddLine('A', 2);
        AddManyLines('H1');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('shown', '0');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '64|A/1|OTHER/9000002|36300006');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_MatchMany_ColumnValue()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 1);
        AddLine('A', 2);
        AddManyLines('H1');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', '10000');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '64|A/1|OTHER/9000002|36300006');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_MatchRow_PartEditable()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '1|/30000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_MatchRow_PartLast()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '30000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '1|/30000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_MatchRow_PartVisible()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        P.OpenNew();
        P.New();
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
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '1|/30000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_MatchRow_PartEditable()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '1|/30000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_MatchRow_PartFirst()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '30000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '1|/30000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_MatchRow_PartLast()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '30000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '1|/30000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_MatchRow_PartNew()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '0');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '1|/30000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_MatchRow_ColumnValue()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', '30000');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '1|/30000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_MatchRow_PartEditable()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('H1', 30000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '1|H1/30000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_MatchRow_PartLast()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('H1', 30000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('shown', '30000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '1|H1/30000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_Match2_PartVisible()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        AddLine('', 40000);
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
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|/30000|/40000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_Match2_PartEditable()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        AddLine('', 40000);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|/30000|/40000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_Match2_PartFirst()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        AddLine('', 40000);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '30000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|/30000|/40000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_Match2_PartLast()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        AddLine('', 40000);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '40000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|/30000|/40000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_Match2_PartNew()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        AddLine('', 40000);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '0');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|/30000|/40000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_Match2_ColumnValue()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        AddLine('', 40000);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', '30000');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|/30000|/40000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_Match2_PartVisible()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        AddLine('', 40000);
        P.OpenNew();
        P.New();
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
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|/30000|/40000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_Match2_PartEditable()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        AddLine('', 40000);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|/30000|/40000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_Match2_PartFirst()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        AddLine('', 40000);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '30000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|/30000|/40000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_Match2_PartLast()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        AddLine('', 40000);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '40000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|/30000|/40000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_Match2_PartNew()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        AddLine('', 40000);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '0');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|/30000|/40000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_Match2_ColumnValue()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddLine('', 30000);
        AddLine('', 40000);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', '30000');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '2|/30000|/40000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_Match2_PartVisible()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('H1', 30000);
        AddLine('H1', 40000);
        P.OpenEdit();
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
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|H1/30000|H1/40000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_Match2_PartEditable()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('H1', 30000);
        AddLine('H1', 40000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|H1/30000|H1/40000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_Match2_PartFirst()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('H1', 30000);
        AddLine('H1', 40000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('shown', '30000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|H1/30000|H1/40000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_Match2_PartLast()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('H1', 30000);
        AddLine('H1', 40000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('shown', '40000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|H1/30000|H1/40000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_Match2_PartNew()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('H1', 30000);
        AddLine('H1', 40000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('shown', '0');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|H1/30000|H1/40000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_Match2_ColumnValue()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('H1', 30000);
        AddLine('H1', 40000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', '30000');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|H1/30000|H1/40000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_MatchMany_PartVisible()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddManyLines('');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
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
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '62|/10000|OTHER/9000002|36300003');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_MatchMany_PartEditable()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddManyLines('');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '62|/10000|OTHER/9000002|36300003');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_MatchMany_PartFirst()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddManyLines('');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '10000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '62|/10000|OTHER/9000002|36300003');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_MatchMany_PartLast()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddManyLines('');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '600000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '62|/10000|OTHER/9000002|36300003');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_MatchMany_PartNew()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddManyLines('');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '0');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '62|/10000|OTHER/9000002|36300003');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_MatchMany_ColumnValue()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddManyLines('');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', '10000');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '62|/10000|OTHER/9000002|36300003');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_MatchMany_PartVisible()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddManyLines('');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenNew();
        P.New();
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
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '62|/10000|OTHER/9000002|36300003');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_MatchMany_PartEditable()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddManyLines('');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '62|/10000|OTHER/9000002|36300003');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_MatchMany_PartFirst()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddManyLines('');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '10000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '62|/10000|OTHER/9000002|36300003');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_MatchMany_PartLast()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddManyLines('');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '600000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '62|/10000|OTHER/9000002|36300003');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_MatchMany_PartNew()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddManyLines('');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('shown', '0');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '62|/10000|OTHER/9000002|36300003');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_MatchMany_ColumnValue()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddManyLines('');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenNew();
        P.New();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:/;]');
        Observer.Expect('typed_rows', '1|/');
        Observer.Expect('read', '10000');
        Observer.Expect('read_log', '[H.OnModify:/N1;]');
        Observer.Expect('read_rows', '1|/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1');
        Observer.Expect('close_lines', '62|/10000|OTHER/9000002|36300003');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_MatchMany_PartVisible()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 1);
        AddLine('A', 2);
        AddManyLines('H1');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenEdit();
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
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '64|A/1|OTHER/9000002|36300006');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_MatchMany_PartEditable()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 1);
        AddLine('A', 2);
        AddManyLines('H1');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '64|A/1|OTHER/9000002|36300006');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_MatchMany_PartFirst()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 1);
        AddLine('A', 2);
        AddManyLines('H1');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('shown', '10000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '64|A/1|OTHER/9000002|36300006');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_MatchMany_PartLast()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 1);
        AddLine('A', 2);
        AddManyLines('H1');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('shown', '600000');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '64|A/1|OTHER/9000002|36300006');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_MatchMany_PartNew()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 1);
        AddLine('A', 2);
        AddManyLines('H1');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        Observer.Observe('shown', P.Lines."Line No.".Value());
        Observer.Observe('shown_log', '[' + Log.Take() + ']');
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('shown', '0');
        Observer.Expect('shown_log', '[]');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '64|A/1|OTHER/9000002|36300006');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_MatchMany_ColumnValue()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 1);
        AddLine('A', 2);
        AddManyLines('H1');
        AddLine('OTHER', 9000001);
        AddLine('OTHER', 9000002);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineSummary());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', '10000');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '64|A/1|OTHER/9000002|36300006');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_RowsBefore_PartVisible()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 10000);
        AddLine('A', 20000);
        P.OpenEdit();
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
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|A/10000|A/20000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_RowsBefore_PartEditable()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 10000);
        AddLine('A', 20000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|A/10000|A/20000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_RowsBefore_PartFirst()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 10000);
        AddLine('A', 20000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|A/10000|A/20000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_RowsBefore_PartLast()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 10000);
        AddLine('A', 20000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|A/10000|A/20000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_RowsBefore_PartNew()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 10000);
        AddLine('A', 20000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|A/10000|A/20000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_RowsBefore_ColumnValue()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 10000);
        AddLine('A', 20000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', '0');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|A/10000|A/20000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_RowsAround_PartVisible()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 10000);
        AddLine('A', 20000);
        AddOtherLines();
        P.OpenEdit();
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
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '4|A/10000|A/20000|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_RowsAround_PartEditable()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 10000);
        AddLine('A', 20000);
        AddOtherLines();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '4|A/10000|A/20000|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_RowsAround_PartFirst()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 10000);
        AddLine('A', 20000);
        AddOtherLines();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '4|A/10000|A/20000|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_RowsAround_PartLast()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 10000);
        AddLine('A', 20000);
        AddOtherLines();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '4|A/10000|A/20000|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_RowsAround_PartNew()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 10000);
        AddLine('A', 20000);
        AddOtherLines();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '4|A/10000|A/20000|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_RowsAround_ColumnValue()
    var
        P: TestPage "LPS Linked ListPlus";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 10000);
        AddLine('A', 20000);
        AddOtherLines();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', '0');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '4|A/10000|A/20000|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_RowsBefore_PartVisible()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 10000);
        AddLine('A', 20000);
        P.OpenEdit();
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
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|A/10000|A/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_RowsBefore_PartEditable()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 10000);
        AddLine('A', 20000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|A/10000|A/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_RowsBefore_PartFirst()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 10000);
        AddLine('A', 20000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|A/10000|A/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_RowsBefore_PartLast()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 10000);
        AddLine('A', 20000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|A/10000|A/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_RowsBefore_PartNew()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 10000);
        AddLine('A', 20000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|A/10000|A/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_RowsBefore_ColumnValue()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 10000);
        AddLine('A', 20000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', '0');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|A/10000|A/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_RowsAround_PartVisible()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 10000);
        AddLine('A', 20000);
        AddOtherLines();
        P.OpenEdit();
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
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '4|A/10000|A/20000|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_RowsAround_PartEditable()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 10000);
        AddLine('A', 20000);
        AddOtherLines();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '4|A/10000|A/20000|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_RowsAround_PartFirst()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 10000);
        AddLine('A', 20000);
        AddOtherLines();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '4|A/10000|A/20000|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_RowsAround_PartLast()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 10000);
        AddLine('A', 20000);
        AddOtherLines();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '4|A/10000|A/20000|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_RowsAround_PartNew()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 10000);
        AddLine('A', 20000);
        AddOtherLines();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '4|A/10000|A/20000|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_RowsAround_ColumnValue()
    var
        P: TestPage "LPS Linked Card";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 10000);
        AddLine('A', 20000);
        AddOtherLines();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', '0');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '4|A/10000|A/20000|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_RowsBefore_PartVisible()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 10000);
        AddLine('A', 20000);
        P.OpenEdit();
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
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|A/10000|A/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_RowsBefore_PartEditable()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 10000);
        AddLine('A', 20000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|A/10000|A/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_RowsBefore_PartFirst()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 10000);
        AddLine('A', 20000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|A/10000|A/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_RowsBefore_PartLast()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 10000);
        AddLine('A', 20000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|A/10000|A/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_RowsBefore_PartNew()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 10000);
        AddLine('A', 20000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|A/10000|A/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_RowsBefore_ColumnValue()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 10000);
        AddLine('A', 20000);
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', '0');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '2|A/10000|A/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_RowsAround_PartVisible()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 10000);
        AddLine('A', 20000);
        AddOtherLines();
        P.OpenEdit();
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
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '4|A/10000|A/20000|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_RowsAround_PartEditable()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 10000);
        AddLine('A', 20000);
        AddOtherLines();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '4|A/10000|A/20000|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_RowsAround_PartFirst()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 10000);
        AddLine('A', 20000);
        AddOtherLines();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '4|A/10000|A/20000|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_RowsAround_PartLast()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 10000);
        AddLine('A', 20000);
        AddOtherLines();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '4|A/10000|A/20000|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_RowsAround_PartNew()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 10000);
        AddLine('A', 20000);
        AddOtherLines();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        P.Lines.New();
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '4|A/10000|A/20000|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_RowsAround_ColumnValue()
    var
        P: TestPage "LPS Linked Document";
    begin
        Log.Reset();
        Initialize();
        AddHost();
        AddLine('A', 10000);
        AddLine('A', 20000);
        AddOtherLines();
        P.OpenEdit();
        Observer.Observe('open', '[' + Log.Take() + ']');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', '[' + Log.Take() + ']');
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', P.Lines."Line No.".Value());
        Observer.Observe('read_log', '[' + Log.Take() + ']');
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
        Observer.Observe('close_lines', LineRows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored');
        Observer.Expect('read', '0');
        Observer.Expect('read_log', '[H.OnModify:H1/N1;]');
        Observer.Expect('read_rows', '1|H1/N1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1');
        Observer.Expect('close_lines', '4|A/10000|A/20000|OTHER/10000|OTHER/20000');
        Observer.Verify();
    end;
}
