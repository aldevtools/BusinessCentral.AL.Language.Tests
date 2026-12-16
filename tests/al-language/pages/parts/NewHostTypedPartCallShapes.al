// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// local object: the host tables' OnInsert, OnModify and OnRename, the host pages and their part are under test (tables
//   59300, 59301, 59303-59308 and 59370-59375, log codeunits 59302, 59355-59358 and 59399-59403, pages 59310, 59311,
//   59320-59349 and 59376-59393, test codeunits 59350-59354 and 59394-59398).
// Probe: a TestPage host opened with OpenNew whose part has NO link (no SubPageLink, no Provider); a SetValue of a host field
//   outside the key inserts the host with that field blank and keeps the typed value as an edit. TypedHostPartReadSaves.al
//   (corpus PR 2053) and NewHostTypedAfterPartRead.al (corpus PR 2142) measure that the part's first Visible() then saves
//   the edit (the host table's OnModify runs), on a ListPlus, a Card and a Document host, and that a failing save there is
//   swallowed. This file measures the neighbourhood of that save, for al-runtime-rs issue 10725, one fact at a time on each
//   of the three hosts:
//   - Save_*: the first call on the part (Visible(), Editable(), First(), Last(), New(), a column's Visible(), Editable() and
//     Value()); the typed field (a Code field, an Integer field, two fields, the key and then a field); a second Visible();
//     a host field read or a database write between the SetValue and the call; a part that shows a row; the part in the
//     FactBoxes, a CardPart, a part with a SubPageView; a host page with OnModifyRecord; a Name field with OnValidate; the
//     routes OpenNew + New(), OpenEdit with a stored host + New(), OpenEdit on an empty table + New(), and OpenEdit on a
//     stored host (an edit of a stored row, not a new host).
//   - Fail_*: the host table's OnModify raises: what GetLastErrorText reads after the swallowed error; a second Visible(),
//     Editable() and a new SetValue after it; Editable() as the first call; a TestField error, an Error() after the trigger
//     inserted a row of another table, and an Error() after the trigger changed a field of the record.
//   - Round 4: after the swallowed save, a host Next(), Previous(), First(), Last() and New(); after a TestField error, the
//     page left open (Fail_*_TestField_Open); the save's error raised by a division by zero, FieldError, Get of a missing
//     row and Error(ErrorInfo), each in a codeunit of its own.
//   - Round 5: a SetValue of a field with OnValidate after the swallowed save, through a TryFunction that records the
//     error (Observer.ObserveError), so the cell goes on to its Close.
//   - A second Visible() after a TestField error is held (Held_Fail_*_TestField_ThenPartVisible, below).
// Held (no [Test]): Held_Fail_*_TestField, the TestField cells that call Close() after the swallowed TestField error. On
//   28.5 and 29.0 (TestRunnerHub) their codeunit ended the BC session after every cell passed (runs 49150900964 and
//   49157166844): NavCSideException 18022407 at TransactionManager.ThrowIfNoTransaction, from TestRunnerHub.RunTests, at
//   the end of the codeunit; not on 27.5. Without that Close the same cells run clean (run 49159463991). A [Test] there
//   would leave every run red, so they carry none; Close after a TestField error is not measured.
// Held (no [Test]): Held_Fail_*_Exists, the Insert of an existing row in OnModify. Observed, not asserted: the Insert raises
//   nothing at the part call and the save stores the edit (run 49159463991); the error "The record in table LT NTC Mark
//   already exists. Identification fields and values: Id='2'" surfaces uncaught at the next read of that table (Marks(),
//   run 49165098811). That deferral is not measured.
// Held (no [Test]): Held_Fail_*_TestField_ThenPartVisible, a second Visible() of the part after the swallowed TestField
//   error. Observed: the Visible() itself raises nothing (in asserterror it gave "An error was expected inside an
//   ASSERTERROR statement.", run 49170831927), but each run failed the cell with the TestField error "Code2 must have a
//   value in LT NTC TestField Host: No.=. It cannot be zero or empty." after the log and row reads: when the cell called
//   Visible() directly (run 49159463991), in a TryFunction (run 49165098811), and with the page's field reads in a
//   TryFunction (run 49172400312). Where BC raises it is not known; not measured. Fail_*_TestField_Open (the page left
//   open, no second call) passes.
//   Asserted per cell: the call's answer, the log and the host rows after each step, and in Fail_* the page's values.
// Result: asserted; the values of run 49141564975 (observe round), the same on 27.5, 28.5 and 29.0; no call raised. Run
//   49150900964 asserted them all on 27.5, 28.5 and 29.0, but on 28.5 and 29.0 (hub runner) codeunit 59350, then holding every
//   cell, ended its session after its last test (twice, `TransactionManager.ThrowIfNoTransaction` at the end of the codeunit);
//   the Fail_* kinds that NewHostTypedAfterPartRead.al does not measure then ran in codeunits of their own. Run 49157166844:
//   only the TestField codeunit 59352 ended the session on 28.5 and 29.0 (every cell passed; 27.5 green); its cells with
//   Close are held (Held_Fail_*_TestField), and the same steps without Close are asserted (Fail_*_TestField_Open).
//   Round 4, run 49159463991, the same on 27.5, 28.5 and 29.0, no session ended: after the swallowed save a host Next(),
//   Previous() and Last() answer false and First() true; they and New() run nothing (log `[]`, the row unchanged, the page
//   shows the typed value, Close runs nothing). A division by zero (`AL:DivideByZero`), FieldError
//   (`NCLCSRTS:TableErrorStr`), Get of a missing row (`DB:RecordNotFound`) and Error(ErrorInfo) (`Dialog`) are swallowed
//   like Error(). Round 5 and 6 (runs 49165098811 and 49170831927, the same on 27.5, 28.5 and 29.0): a SetValue of a field
//   with OnValidate after the swallowed save fails with `TestValidation` ("...cannot be validated since the key fields are
//   not valid."), runs nothing, and Close stores nothing. The Insert of an existing row and a second Visible() after a
//   TestField error are held (below).
//   - Save_*: on each host, every first call on the part saves the typed edit at that call (`read_log` =
//     `[H.OnModify:/N1//0;]`, the row stored with the typed value, `close_log` = `[]`): Visible(), Editable(), First()
//     and Last() (both answer false), New(), and a column's Visible(), Editable() and Value() (`<>`). The same for a Code
//     field, an Integer field, two fields and the key then a field; after a host field read (the read saves nothing) or a
//     database write between; when the part shows a row; for a CardPart and a part with a SubPageView; with OnModifyRecord
//     on the host page (`[P.OnModifyRecord:N1;H.OnModify:/N1//0;]`); with OnValidate on the typed field; and on every
//     route measured, OpenEdit on a stored host among them (`[H.OnModify:H1/N1//0;]`). A second Visible() saves nothing.
//     A part in the FactBoxes saves nothing at the call (`read_log` = `[]`); Close saves the edit.
//   - Fail_*: the save's error is swallowed (the call answers true) and GetLastErrorText and GetLastErrorCode read it
//     (`LT NTC OnModify failed`, `Dialog`; for TestField its text and `TestField`). The stored row keeps its blank name, the
//     page shows the typed value. A second Visible(), an Editable() and a new SetValue (the page shows it) then run nothing,
//     and Close runs nothing and stores nothing, except after a TestField error: Close runs OnModify again, which fails
//     again without an error reaching the test, and stores nothing. Editable() as the first call does the same as Visible().
//     A row the trigger inserted before its Error() is still stored after the call (`marks` = `1|1`); a field the trigger set before its Error() is
//     not shown (`read_shown` = `/N1//0`).
// Skipped: a field-linked part (PartLineBeforeHostKey.al); a part with a Provider.
// Not measured: host page types other than ListPlus, Card and Document; OpenView; a host table with another key or a field
//   type other than Code, Text and Integer typed; more than one part; an error raised in another way than those above; Close
//   after a TestField error (held: Held_Fail_*_TestField); a second call on the part after a TestField error (held:
//   Held_Fail_*_TestField_ThenPartVisible); an Insert of an existing row in the save (held: Held_Fail_*_Exists).
// BC versions: 27-29

table 59300 "LT NTC Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30]) { DataClassification = SystemMetadata; }
        field(3; Code2; Code[20]) { DataClassification = SystemMetadata; }
        field(4; Qty; Integer) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT NTC Log";
    begin
        Log.Add('H.OnInsert:' + Show());
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT NTC Log";
    begin
        Log.Add('H.OnModify:' + Show());
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT NTC Log";
    begin
        Log.Add('H.OnRename:' + xRec."No." + '>' + "No.");
    end;

    local procedure Show(): Text
    begin
        exit("No." + '/' + Name + '/' + Code2 + '/' + Format(Qty));
    end;
}

table 59304 "LT NTC Fail Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30]) { DataClassification = SystemMetadata; }
        field(3; Code2; Code[20]) { DataClassification = SystemMetadata; }
        field(4; Qty; Integer) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT NTC Fail Log";
    begin
        Log.Add('H.OnInsert:' + Show());
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT NTC Fail Log";
    begin
        Log.Add('H.OnModify:' + Show());
        Error('LT NTC OnModify failed');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT NTC Fail Log";
    begin
        Log.Add('H.OnRename:' + xRec."No." + '>' + "No.");
    end;

    local procedure Show(): Text
    begin
        exit("No." + '/' + Name + '/' + Code2 + '/' + Format(Qty));
    end;
}

table 59305 "LT NTC TestField Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30]) { DataClassification = SystemMetadata; }
        field(3; Code2; Code[20]) { DataClassification = SystemMetadata; }
        field(4; Qty; Integer) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT NTC TestField Log";
    begin
        Log.Add('H.OnInsert:' + Show());
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT NTC TestField Log";
    begin
        Log.Add('H.OnModify:' + Show());
        TestField(Code2);
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT NTC TestField Log";
    begin
        Log.Add('H.OnRename:' + xRec."No." + '>' + "No.");
    end;

    local procedure Show(): Text
    begin
        exit("No." + '/' + Name + '/' + Code2 + '/' + Format(Qty));
    end;
}

table 59306 "LT NTC Writing Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30]) { DataClassification = SystemMetadata; }
        field(3; Code2; Code[20]) { DataClassification = SystemMetadata; }
        field(4; Qty; Integer) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT NTC Writing Log";
    begin
        Log.Add('H.OnInsert:' + Show());
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT NTC Writing Log";
        Mark: Record "LT NTC Mark";
    begin
        Log.Add('H.OnModify:' + Show());
        Mark.Id := 1;
        Mark.Insert();
        Error('LT NTC OnModify failed');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT NTC Writing Log";
    begin
        Log.Add('H.OnRename:' + xRec."No." + '>' + "No.");
    end;

    local procedure Show(): Text
    begin
        exit("No." + '/' + Name + '/' + Code2 + '/' + Format(Qty));
    end;
}

table 59307 "LT NTC Changing Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30]) { DataClassification = SystemMetadata; }
        field(3; Code2; Code[20]) { DataClassification = SystemMetadata; }
        field(4; Qty; Integer) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT NTC Changing Log";
    begin
        Log.Add('H.OnInsert:' + Show());
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT NTC Changing Log";
    begin
        Log.Add('H.OnModify:' + Show());
        Code2 := 'M';
        Error('LT NTC OnModify failed');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT NTC Changing Log";
    begin
        Log.Add('H.OnRename:' + xRec."No." + '>' + "No.");
    end;

    local procedure Show(): Text
    begin
        exit("No." + '/' + Name + '/' + Code2 + '/' + Format(Qty));
    end;
}

table 59370 "LT NTC DivZero Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30]) { DataClassification = SystemMetadata; }
        field(3; Code2; Code[20]) { DataClassification = SystemMetadata; }
        field(4; Qty; Integer) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT NTC DivZero Log";
    begin
        Log.Add('H.OnInsert:' + Show());
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT NTC DivZero Log";
        Zero: Integer;
    begin
        Log.Add('H.OnModify:' + Show());
        Qty := 1 div Zero;
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT NTC DivZero Log";
    begin
        Log.Add('H.OnRename:' + xRec."No." + '>' + "No.");
    end;

    local procedure Show(): Text
    begin
        exit("No." + '/' + Name + '/' + Code2 + '/' + Format(Qty));
    end;
}

table 59371 "LT NTC FieldError Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30]) { DataClassification = SystemMetadata; }
        field(3; Code2; Code[20]) { DataClassification = SystemMetadata; }
        field(4; Qty; Integer) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT NTC FieldError Log";
    begin
        Log.Add('H.OnInsert:' + Show());
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT NTC FieldError Log";
    begin
        Log.Add('H.OnModify:' + Show());
        FieldError(Code2);
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT NTC FieldError Log";
    begin
        Log.Add('H.OnRename:' + xRec."No." + '>' + "No.");
    end;

    local procedure Show(): Text
    begin
        exit("No." + '/' + Name + '/' + Code2 + '/' + Format(Qty));
    end;
}

table 59372 "LT NTC NotFound Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30]) { DataClassification = SystemMetadata; }
        field(3; Code2; Code[20]) { DataClassification = SystemMetadata; }
        field(4; Qty; Integer) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT NTC NotFound Log";
    begin
        Log.Add('H.OnInsert:' + Show());
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT NTC NotFound Log";
        Mark: Record "LT NTC Mark";
    begin
        Log.Add('H.OnModify:' + Show());
        Mark.Get(99);
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT NTC NotFound Log";
    begin
        Log.Add('H.OnRename:' + xRec."No." + '>' + "No.");
    end;

    local procedure Show(): Text
    begin
        exit("No." + '/' + Name + '/' + Code2 + '/' + Format(Qty));
    end;
}

table 59373 "LT NTC Exists Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30]) { DataClassification = SystemMetadata; }
        field(3; Code2; Code[20]) { DataClassification = SystemMetadata; }
        field(4; Qty; Integer) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT NTC Exists Log";
    begin
        Log.Add('H.OnInsert:' + Show());
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT NTC Exists Log";
        Mark: Record "LT NTC Mark";
    begin
        Log.Add('H.OnModify:' + Show());
        Mark.Id := 2;
        Mark.Insert();
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT NTC Exists Log";
    begin
        Log.Add('H.OnRename:' + xRec."No." + '>' + "No.");
    end;

    local procedure Show(): Text
    begin
        exit("No." + '/' + Name + '/' + Code2 + '/' + Format(Qty));
    end;
}

table 59374 "LT NTC ErrorInfo Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30]) { DataClassification = SystemMetadata; }
        field(3; Code2; Code[20]) { DataClassification = SystemMetadata; }
        field(4; Qty; Integer) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT NTC ErrorInfo Log";
    begin
        Log.Add('H.OnInsert:' + Show());
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT NTC ErrorInfo Log";
    begin
        Log.Add('H.OnModify:' + Show());
        Error(ErrorInfo.Create('LT NTC OnModify failed'));
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT NTC ErrorInfo Log";
    begin
        Log.Add('H.OnRename:' + xRec."No." + '>' + "No.");
    end;

    local procedure Show(): Text
    begin
        exit("No." + '/' + Name + '/' + Code2 + '/' + Format(Qty));
    end;
}

table 59375 "LT NTC Fail Validated Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30])
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            var
                Log: Codeunit "LT NTC Fail Log";
            begin
                Log.Add('H.Name.OnValidate:' + Name);
            end;
        }
        field(3; Code2; Code[20]) { DataClassification = SystemMetadata; }
        field(4; Qty; Integer) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT NTC Fail Log";
    begin
        Log.Add('H.OnInsert:' + Show());
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT NTC Fail Log";
    begin
        Log.Add('H.OnModify:' + Show());
        Error('LT NTC OnModify failed');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT NTC Fail Log";
    begin
        Log.Add('H.OnRename:' + xRec."No." + '>' + "No.");
    end;

    local procedure Show(): Text
    begin
        exit("No." + '/' + Name + '/' + Code2 + '/' + Format(Qty));
    end;
}

table 59303 "LT NTC Validated Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30])
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            var
                Log: Codeunit "LT NTC Log";
            begin
                Log.Add('H.Name.OnValidate:' + Name);
            end;
        }
        field(3; Code2; Code[20]) { DataClassification = SystemMetadata; }
        field(4; Qty; Integer) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT NTC Log";
    begin
        Log.Add('H.OnInsert:' + "No." + '/' + Name + '/' + Code2 + '/' + Format(Qty));
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT NTC Log";
    begin
        Log.Add('H.OnModify:' + "No." + '/' + Name + '/' + Code2 + '/' + Format(Qty));
    end;
}

table 59301 "LT NTC Line"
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

codeunit 59302 "LT NTC Log"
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

table 59308 "LT NTC Mark"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

page 59310 "LT NTC Lines"
{
    PageType = ListPart;
    SourceTable = "LT NTC Line";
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

page 59311 "LT NTC Line Card"
{
    PageType = CardPart;
    SourceTable = "LT NTC Line";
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

page 59320 "LT NTC Plain ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NTC Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }
}

page 59321 "LT NTC Plain Card"
{
    PageType = Card;
    SourceTable = "LT NTC Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }
}

page 59322 "LT NTC Plain Document"
{
    PageType = Document;
    SourceTable = "LT NTC Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }
}

page 59323 "LT NTC FactBox ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NTC Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }
}

page 59324 "LT NTC FactBox Card"
{
    PageType = Card;
    SourceTable = "LT NTC Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }
}

page 59325 "LT NTC FactBox Document"
{
    PageType = Document;
    SourceTable = "LT NTC Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }
}

page 59326 "LT NTC CardPart ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NTC Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Line Card") { ApplicationArea = All; }
        }
    }
}

page 59327 "LT NTC CardPart Card"
{
    PageType = Card;
    SourceTable = "LT NTC Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Line Card") { ApplicationArea = All; }
        }
    }
}

page 59328 "LT NTC CardPart Document"
{
    PageType = Document;
    SourceTable = "LT NTC Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Line Card") { ApplicationArea = All; }
        }
    }
}

page 59329 "LT NTC View ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NTC Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; SubPageView = where("Line No." = const(1)); }
        }
    }
}

page 59330 "LT NTC View Card"
{
    PageType = Card;
    SourceTable = "LT NTC Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; SubPageView = where("Line No." = const(1)); }
        }
    }
}

page 59331 "LT NTC View Document"
{
    PageType = Document;
    SourceTable = "LT NTC Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; SubPageView = where("Line No." = const(1)); }
        }
    }
}

page 59332 "LT NTC Trigger ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NTC Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT NTC Log";
    begin
        Log.Add('P.OnModifyRecord:' + Rec.Name);
        exit(true);
    end;
}

page 59333 "LT NTC Trigger Card"
{
    PageType = Card;
    SourceTable = "LT NTC Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT NTC Log";
    begin
        Log.Add('P.OnModifyRecord:' + Rec.Name);
        exit(true);
    end;
}

page 59334 "LT NTC Trigger Document"
{
    PageType = Document;
    SourceTable = "LT NTC Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT NTC Log";
    begin
        Log.Add('P.OnModifyRecord:' + Rec.Name);
        exit(true);
    end;
}

page 59335 "LT NTC Validated ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NTC Validated Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }
}

page 59336 "LT NTC Validated Card"
{
    PageType = Card;
    SourceTable = "LT NTC Validated Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }
}

page 59337 "LT NTC Validated Document"
{
    PageType = Document;
    SourceTable = "LT NTC Validated Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }
}

page 59338 "LT NTC Fail ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NTC Fail Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }
}

page 59339 "LT NTC Fail Card"
{
    PageType = Card;
    SourceTable = "LT NTC Fail Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }
}

page 59340 "LT NTC Fail Document"
{
    PageType = Document;
    SourceTable = "LT NTC Fail Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }
}

page 59341 "LT NTC TestField ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NTC TestField Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }
}

page 59342 "LT NTC TestField Card"
{
    PageType = Card;
    SourceTable = "LT NTC TestField Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }
}

page 59343 "LT NTC TestField Document"
{
    PageType = Document;
    SourceTable = "LT NTC TestField Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }
}

page 59344 "LT NTC Writing ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NTC Writing Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }
}

page 59345 "LT NTC Writing Card"
{
    PageType = Card;
    SourceTable = "LT NTC Writing Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }
}

page 59346 "LT NTC Writing Document"
{
    PageType = Document;
    SourceTable = "LT NTC Writing Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }
}

page 59347 "LT NTC Changing ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NTC Changing Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }
}

page 59348 "LT NTC Changing Card"
{
    PageType = Card;
    SourceTable = "LT NTC Changing Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }
}

page 59349 "LT NTC Changing Document"
{
    PageType = Document;
    SourceTable = "LT NTC Changing Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }
}

page 59376 "LT NTC DivZero ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NTC DivZero Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }
}

page 59377 "LT NTC DivZero Card"
{
    PageType = Card;
    SourceTable = "LT NTC DivZero Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }
}

page 59378 "LT NTC DivZero Document"
{
    PageType = Document;
    SourceTable = "LT NTC DivZero Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }
}

page 59379 "LT NTC FieldError ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NTC FieldError Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }
}

page 59380 "LT NTC FieldError Card"
{
    PageType = Card;
    SourceTable = "LT NTC FieldError Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }
}

page 59381 "LT NTC FieldError Document"
{
    PageType = Document;
    SourceTable = "LT NTC FieldError Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }
}

page 59382 "LT NTC NotFound ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NTC NotFound Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }
}

page 59383 "LT NTC NotFound Card"
{
    PageType = Card;
    SourceTable = "LT NTC NotFound Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }
}

page 59384 "LT NTC NotFound Document"
{
    PageType = Document;
    SourceTable = "LT NTC NotFound Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }
}

page 59385 "LT NTC Exists ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NTC Exists Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }
}

page 59386 "LT NTC Exists Card"
{
    PageType = Card;
    SourceTable = "LT NTC Exists Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }
}

page 59387 "LT NTC Exists Document"
{
    PageType = Document;
    SourceTable = "LT NTC Exists Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }
}

page 59388 "LT NTC ErrorInfo ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NTC ErrorInfo Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }
}

page 59389 "LT NTC ErrorInfo Card"
{
    PageType = Card;
    SourceTable = "LT NTC ErrorInfo Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }
}

page 59390 "LT NTC ErrorInfo Document"
{
    PageType = Document;
    SourceTable = "LT NTC ErrorInfo Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }
}

page 59391 "LT NTC FailValidated ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NTC Fail Validated Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }
}

page 59392 "LT NTC FailValidated Card"
{
    PageType = Card;
    SourceTable = "LT NTC Fail Validated Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }
}

page 59393 "LT NTC FailValidated Document"
{
    PageType = Document;
    SourceTable = "LT NTC Fail Validated Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }
}

codeunit 59350 "LT NTC Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT NTC Log";

    local procedure Initialize()
    var
        Host: Record "LT NTC Host";
        Validated: Record "LT NTC Validated Host";
        FailHost: Record "LT NTC Fail Host";
        TestFieldHost: Record "LT NTC TestField Host";
        WritingHost: Record "LT NTC Writing Host";
        ChangingHost: Record "LT NTC Changing Host";
        DivZeroHost: Record "LT NTC DivZero Host";
        FieldErrorHost: Record "LT NTC FieldError Host";
        NotFoundHost: Record "LT NTC NotFound Host";
        ExistsHost: Record "LT NTC Exists Host";
        ErrorInfoHost: Record "LT NTC ErrorInfo Host";
        FailValidatedHost: Record "LT NTC Fail Validated Host";
        Line: Record "LT NTC Line";
        Mark: Record "LT NTC Mark";
    begin
        Host.DeleteAll();
        Validated.DeleteAll();
        FailHost.DeleteAll();
        TestFieldHost.DeleteAll();
        WritingHost.DeleteAll();
        ChangingHost.DeleteAll();
        DivZeroHost.DeleteAll();
        FieldErrorHost.DeleteAll();
        NotFoundHost.DeleteAll();
        ExistsHost.DeleteAll();
        ErrorInfoHost.DeleteAll();
        FailValidatedHost.DeleteAll();
        Line.DeleteAll();
        Mark.DeleteAll();
        Log.Take();
        Clear(Observer);
    end;

    local procedure AddHost()
    var
        Host: Record "LT NTC Host";
    begin
        Host."No." := 'H1';
        Host.Name := 'Stored';
        Host.Insert();
        Log.Take();
    end;

    local procedure AddLine()
    var
        Line: Record "LT NTC Line";
    begin
        Line."Line No." := 1;
        Line.Note := 'L1';
        Line.Insert();
    end;

    local procedure AddMark()
    var
        Mark: Record "LT NTC Mark";
    begin
        Mark.Id := 2;
        Mark.Insert();
    end;

    local procedure Marks(): Text
    var
        Mark: Record "LT NTC Mark";
        Result: Text;
    begin
        Result := Format(Mark.Count());
        if Mark.FindSet() then
            repeat
                Result += '|' + Format(Mark.Id);
            until Mark.Next() = 0;
        exit(Result);
    end;

    // The rows of host table TableNo, as count|No./Name/Code2/Qty|...
    local procedure Rows(TableNo: Integer): Text
    var
        Ref: RecordRef;
        Result: Text;
    begin
        Ref.Open(TableNo);
        Result := Format(Ref.Count());
        if Ref.FindSet() then
            repeat
                Result += '|' + Format(Ref.Field(1).Value) + '/' + Format(Ref.Field(2).Value) + '/' +
                    Format(Ref.Field(3).Value) + '/' + Format(Ref.Field(4).Value);
            until Ref.Next() = 0;
        Ref.Close();
        exit(Result);
    end;

    local procedure Answer(Value: Boolean): Text
    begin
        if Value then
            exit('true');
        exit('false');
    end;

    local procedure NewLine(var P: TestPage "LT NTC Plain ListPlus"): Text
    begin
        P.Lines.New();
        exit('new');
    end;

    local procedure NewLine(var P: TestPage "LT NTC Plain Card"): Text
    begin
        P.Lines.New();
        exit('new');
    end;

    local procedure NewLine(var P: TestPage "LT NTC Plain Document"): Text
    begin
        P.Lines.New();
        exit('new');
    end;

    [Test]
    procedure Save_ListPlus_PartVisible()
    var
        P: TestPage "LT NTC Plain ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_ListPlus_PartEditable()
    var
        P: TestPage "LT NTC Plain ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_ListPlus_PartFirst()
    var
        P: TestPage "LT NTC Plain ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_ListPlus_PartLast()
    var
        P: TestPage "LT NTC Plain ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_ListPlus_ColumnVisible()
    var
        P: TestPage "LT NTC Plain ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Note.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_ListPlus_ColumnEditable()
    var
        P: TestPage "LT NTC Plain ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Note.Editable()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_ListPlus_ColumnValue()
    var
        P: TestPage "LT NTC Plain ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_ListPlus_PartNew()
    var
        P: TestPage "LT NTC Plain ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', NewLine(P));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'new');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_ListPlus_CodeTyped()
    var
        P: TestPage "LT NTC Plain ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Code2.SetValue('C1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify://C1/0;]');
        Observer.Expect('read_rows', '1|//C1/0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|//C1/0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_ListPlus_IntegerTyped()
    var
        P: TestPage "LT NTC Plain ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Qty.SetValue(5);
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:///5;]');
        Observer.Expect('read_rows', '1|///5');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///5');
        Observer.Verify();
    end;

    [Test]
    procedure Save_ListPlus_TwoTyped()
    var
        P: TestPage "LT NTC Plain ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        P.Code2.SetValue('C1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1/C1/0;]');
        Observer.Expect('read_rows', '1|/N1/C1/0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1/C1/0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_ListPlus_KeyThenName()
    var
        P: TestPage "LT NTC Plain ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P."No.".SetValue('A1');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:A1///0;]');
        Observer.Expect('typed_rows', '1|A1///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:A1/N1//0;]');
        Observer.Expect('read_rows', '1|A1/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|A1/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_ListPlus_PartVisibleTwice()
    var
        P: TestPage "LT NTC Plain ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        Observer.Observe('again', Answer(P.Lines.Visible()));
        Observer.Observe('again_log', Log.Take());
        Observer.Observe('again_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('again', 'true');
        Observer.Expect('again_log', '[]');
        Observer.Expect('again_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_ListPlus_HostReadFirst()
    var
        P: TestPage "LT NTC Plain ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('host_read', P.Name.Value());
        Observer.Observe('host_read_log', Log.Take());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('host_read', 'N1');
        Observer.Expect('host_read_log', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_ListPlus_WriteBetween()
    var
        P: TestPage "LT NTC Plain ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        AddMark();
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_ListPlus_PartShowsRow()
    var
        P: TestPage "LT NTC Plain ListPlus";
    begin
        Initialize();
        AddLine();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_ListPlus_FactBox()
    var
        P: TestPage "LT NTC FactBox ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_ListPlus_CardPart()
    var
        P: TestPage "LT NTC CardPart ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_ListPlus_View()
    var
        P: TestPage "LT NTC View ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_ListPlus_Trigger()
    var
        P: TestPage "LT NTC Trigger ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[P.OnModifyRecord:N1;H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_ListPlus_Validated()
    var
        P: TestPage "LT NTC Validated ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59303));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59303));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59303));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;H.Name.OnValidate:N1;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_ListPlus_OpenNew_New()
    var
        P: TestPage "LT NTC Plain ListPlus";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_ListPlus_OpenEdit_HostRow_New()
    var
        P: TestPage "LT NTC Plain ListPlus";
    begin
        Initialize();
        AddHost();
        P.OpenEdit();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '2|///0|H1/Stored//0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '2|/N1//0|H1/Stored//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '2|/N1//0|H1/Stored//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_ListPlus_OpenEdit_Empty_New()
    var
        P: TestPage "LT NTC Plain ListPlus";
    begin
        Initialize();
        P.OpenEdit();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_ListPlus_OpenEdit_Stored()
    var
        P: TestPage "LT NTC Plain ListPlus";
    begin
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored//0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1//0;]');
        Observer.Expect('read_rows', '1|H1/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Card_PartVisible()
    var
        P: TestPage "LT NTC Plain Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Card_PartEditable()
    var
        P: TestPage "LT NTC Plain Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Card_PartFirst()
    var
        P: TestPage "LT NTC Plain Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Card_PartLast()
    var
        P: TestPage "LT NTC Plain Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Card_ColumnVisible()
    var
        P: TestPage "LT NTC Plain Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Note.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Card_ColumnEditable()
    var
        P: TestPage "LT NTC Plain Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Note.Editable()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Card_ColumnValue()
    var
        P: TestPage "LT NTC Plain Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Card_PartNew()
    var
        P: TestPage "LT NTC Plain Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', NewLine(P));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'new');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Card_CodeTyped()
    var
        P: TestPage "LT NTC Plain Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Code2.SetValue('C1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify://C1/0;]');
        Observer.Expect('read_rows', '1|//C1/0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|//C1/0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Card_IntegerTyped()
    var
        P: TestPage "LT NTC Plain Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Qty.SetValue(5);
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:///5;]');
        Observer.Expect('read_rows', '1|///5');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///5');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Card_TwoTyped()
    var
        P: TestPage "LT NTC Plain Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        P.Code2.SetValue('C1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1/C1/0;]');
        Observer.Expect('read_rows', '1|/N1/C1/0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1/C1/0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Card_KeyThenName()
    var
        P: TestPage "LT NTC Plain Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P."No.".SetValue('A1');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:A1///0;]');
        Observer.Expect('typed_rows', '1|A1///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:A1/N1//0;]');
        Observer.Expect('read_rows', '1|A1/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|A1/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Card_PartVisibleTwice()
    var
        P: TestPage "LT NTC Plain Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        Observer.Observe('again', Answer(P.Lines.Visible()));
        Observer.Observe('again_log', Log.Take());
        Observer.Observe('again_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('again', 'true');
        Observer.Expect('again_log', '[]');
        Observer.Expect('again_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Card_HostReadFirst()
    var
        P: TestPage "LT NTC Plain Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('host_read', P.Name.Value());
        Observer.Observe('host_read_log', Log.Take());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('host_read', 'N1');
        Observer.Expect('host_read_log', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Card_WriteBetween()
    var
        P: TestPage "LT NTC Plain Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        AddMark();
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Card_PartShowsRow()
    var
        P: TestPage "LT NTC Plain Card";
    begin
        Initialize();
        AddLine();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Card_FactBox()
    var
        P: TestPage "LT NTC FactBox Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Card_CardPart()
    var
        P: TestPage "LT NTC CardPart Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Card_View()
    var
        P: TestPage "LT NTC View Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Card_Trigger()
    var
        P: TestPage "LT NTC Trigger Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[P.OnModifyRecord:N1;H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Card_Validated()
    var
        P: TestPage "LT NTC Validated Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59303));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59303));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59303));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;H.Name.OnValidate:N1;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Card_OpenNew_New()
    var
        P: TestPage "LT NTC Plain Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Card_OpenEdit_HostRow_New()
    var
        P: TestPage "LT NTC Plain Card";
    begin
        Initialize();
        AddHost();
        P.OpenEdit();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '2|///0|H1/Stored//0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '2|/N1//0|H1/Stored//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '2|/N1//0|H1/Stored//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Card_OpenEdit_Empty_New()
    var
        P: TestPage "LT NTC Plain Card";
    begin
        Initialize();
        P.OpenEdit();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Card_OpenEdit_Stored()
    var
        P: TestPage "LT NTC Plain Card";
    begin
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored//0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1//0;]');
        Observer.Expect('read_rows', '1|H1/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Document_PartVisible()
    var
        P: TestPage "LT NTC Plain Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Document_PartEditable()
    var
        P: TestPage "LT NTC Plain Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Document_PartFirst()
    var
        P: TestPage "LT NTC Plain Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.First()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Document_PartLast()
    var
        P: TestPage "LT NTC Plain Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Last()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'false');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Document_ColumnVisible()
    var
        P: TestPage "LT NTC Plain Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Note.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Document_ColumnEditable()
    var
        P: TestPage "LT NTC Plain Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Note.Editable()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Document_ColumnValue()
    var
        P: TestPage "LT NTC Plain Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Document_PartNew()
    var
        P: TestPage "LT NTC Plain Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', NewLine(P));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'new');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Document_CodeTyped()
    var
        P: TestPage "LT NTC Plain Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Code2.SetValue('C1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify://C1/0;]');
        Observer.Expect('read_rows', '1|//C1/0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|//C1/0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Document_IntegerTyped()
    var
        P: TestPage "LT NTC Plain Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Qty.SetValue(5);
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:///5;]');
        Observer.Expect('read_rows', '1|///5');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///5');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Document_TwoTyped()
    var
        P: TestPage "LT NTC Plain Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        P.Code2.SetValue('C1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1/C1/0;]');
        Observer.Expect('read_rows', '1|/N1/C1/0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1/C1/0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Document_KeyThenName()
    var
        P: TestPage "LT NTC Plain Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P."No.".SetValue('A1');
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:A1///0;]');
        Observer.Expect('typed_rows', '1|A1///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:A1/N1//0;]');
        Observer.Expect('read_rows', '1|A1/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|A1/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Document_PartVisibleTwice()
    var
        P: TestPage "LT NTC Plain Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        Observer.Observe('again', Answer(P.Lines.Visible()));
        Observer.Observe('again_log', Log.Take());
        Observer.Observe('again_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('again', 'true');
        Observer.Expect('again_log', '[]');
        Observer.Expect('again_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Document_HostReadFirst()
    var
        P: TestPage "LT NTC Plain Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('host_read', P.Name.Value());
        Observer.Observe('host_read_log', Log.Take());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('host_read', 'N1');
        Observer.Expect('host_read_log', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Document_WriteBetween()
    var
        P: TestPage "LT NTC Plain Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        AddMark();
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Document_PartShowsRow()
    var
        P: TestPage "LT NTC Plain Document";
    begin
        Initialize();
        AddLine();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Document_FactBox()
    var
        P: TestPage "LT NTC FactBox Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Document_CardPart()
    var
        P: TestPage "LT NTC CardPart Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Document_View()
    var
        P: TestPage "LT NTC View Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Document_Trigger()
    var
        P: TestPage "LT NTC Trigger Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[P.OnModifyRecord:N1;H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Document_Validated()
    var
        P: TestPage "LT NTC Validated Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59303));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59303));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59303));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;H.Name.OnValidate:N1;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Document_OpenNew_New()
    var
        P: TestPage "LT NTC Plain Document";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Document_OpenEdit_HostRow_New()
    var
        P: TestPage "LT NTC Plain Document";
    begin
        Initialize();
        AddHost();
        P.OpenEdit();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '2|///0|H1/Stored//0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '2|/N1//0|H1/Stored//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '2|/N1//0|H1/Stored//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Document_OpenEdit_Empty_New()
    var
        P: TestPage "LT NTC Plain Document";
    begin
        Initialize();
        P.OpenEdit();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Save_Document_OpenEdit_Stored()
    var
        P: TestPage "LT NTC Plain Document";
    begin
        Initialize();
        AddHost();
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59300));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59300));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59300));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored//0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:H1/N1//0;]');
        Observer.Expect('read_rows', '1|H1/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/N1//0');
        Observer.Verify();
    end;
}

codeunit 59351 "LT NTC Fail Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT NTC Fail Log";

    local procedure Initialize()
    var
        Host: Record "LT NTC Host";
        Validated: Record "LT NTC Validated Host";
        FailHost: Record "LT NTC Fail Host";
        TestFieldHost: Record "LT NTC TestField Host";
        WritingHost: Record "LT NTC Writing Host";
        ChangingHost: Record "LT NTC Changing Host";
        DivZeroHost: Record "LT NTC DivZero Host";
        FieldErrorHost: Record "LT NTC FieldError Host";
        NotFoundHost: Record "LT NTC NotFound Host";
        ExistsHost: Record "LT NTC Exists Host";
        ErrorInfoHost: Record "LT NTC ErrorInfo Host";
        FailValidatedHost: Record "LT NTC Fail Validated Host";
        Line: Record "LT NTC Line";
        Mark: Record "LT NTC Mark";
    begin
        Host.DeleteAll();
        Validated.DeleteAll();
        FailHost.DeleteAll();
        TestFieldHost.DeleteAll();
        WritingHost.DeleteAll();
        ChangingHost.DeleteAll();
        DivZeroHost.DeleteAll();
        FieldErrorHost.DeleteAll();
        NotFoundHost.DeleteAll();
        ExistsHost.DeleteAll();
        ErrorInfoHost.DeleteAll();
        FailValidatedHost.DeleteAll();
        Line.DeleteAll();
        Mark.DeleteAll();
        Log.Take();
        Clear(Observer);
    end;

    local procedure AddHost()
    var
        Host: Record "LT NTC Host";
    begin
        Host."No." := 'H1';
        Host.Name := 'Stored';
        Host.Insert();
        Log.Take();
    end;

    local procedure AddLine()
    var
        Line: Record "LT NTC Line";
    begin
        Line."Line No." := 1;
        Line.Note := 'L1';
        Line.Insert();
    end;

    local procedure AddMark()
    var
        Mark: Record "LT NTC Mark";
    begin
        Mark.Id := 2;
        Mark.Insert();
    end;

    local procedure Marks(): Text
    var
        Mark: Record "LT NTC Mark";
        Result: Text;
    begin
        Result := Format(Mark.Count());
        if Mark.FindSet() then
            repeat
                Result += '|' + Format(Mark.Id);
            until Mark.Next() = 0;
        exit(Result);
    end;

    // The rows of host table TableNo, as count|No./Name/Code2/Qty|...
    local procedure Rows(TableNo: Integer): Text
    var
        Ref: RecordRef;
        Result: Text;
    begin
        Ref.Open(TableNo);
        Result := Format(Ref.Count());
        if Ref.FindSet() then
            repeat
                Result += '|' + Format(Ref.Field(1).Value) + '/' + Format(Ref.Field(2).Value) + '/' +
                    Format(Ref.Field(3).Value) + '/' + Format(Ref.Field(4).Value);
            until Ref.Next() = 0;
        Ref.Close();
        exit(Result);
    end;

    local procedure Answer(Value: Boolean): Text
    begin
        if Value then
            exit('true');
        exit('false');
    end;

    [TryFunction]
    local procedure TrySetName(var P: TestPage "LT NTC FailValidated ListPlus"; Value: Text)
    begin
        P.Name.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetName(var P: TestPage "LT NTC FailValidated Card"; Value: Text)
    begin
        P.Name.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetName(var P: TestPage "LT NTC FailValidated Document"; Value: Text)
    begin
        P.Name.SetValue(Value);
    end;

    [Test]
    procedure Fail_ListPlus_PartVisible_LastError()
    var
        P: TestPage "LT NTC Fail ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59304));
        ClearLastError();
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59304));
        Observer.ObserveError('read_error');
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('read_error|text', 'LT NTC OnModify failed');
        Observer.Expect('read_error|code', 'Dialog');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_ListPlus_PartVisibleTwice()
    var
        P: TestPage "LT NTC Fail ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59304));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59304));
        Observer.Observe('again', Answer(P.Lines.Visible()));
        Observer.Observe('again_log', Log.Take());
        Observer.Observe('again_rows', Rows(59304));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59304));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('again', 'true');
        Observer.Expect('again_log', '[]');
        Observer.Expect('again_rows', '1|///0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_ListPlus_PartEditable()
    var
        P: TestPage "LT NTC Fail ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59304));
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59304));
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59304));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_ListPlus_ThenPartEditable()
    var
        P: TestPage "LT NTC Fail ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59304));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59304));
        Observer.Observe('again', Answer(P.Lines.Editable()));
        Observer.Observe('again_log', Log.Take());
        Observer.Observe('again_rows', Rows(59304));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59304));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('again', 'true');
        Observer.Expect('again_log', '[]');
        Observer.Expect('again_rows', '1|///0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_ListPlus_ThenTypedAgain()
    var
        P: TestPage "LT NTC Fail ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59304));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59304));
        P.Name.SetValue('N2');
        Observer.Observe('again_log', Log.Take());
        Observer.Observe('again_rows', Rows(59304));
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59304));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('again_log', '[]');
        Observer.Expect('again_rows', '1|///0');
        Observer.Expect('read_shown', '/N2//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_ListPlus_ThenNext()
    var
        P: TestPage "LT NTC Fail ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59304));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59304));
        Observer.Observe('again', Answer(P.Next()));
        Observer.Observe('again_log', Log.Take());
        Observer.Observe('again_rows', Rows(59304));
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59304));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('again', 'false');
        Observer.Expect('again_log', '[]');
        Observer.Expect('again_rows', '1|///0');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_ListPlus_ThenPrevious()
    var
        P: TestPage "LT NTC Fail ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59304));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59304));
        Observer.Observe('again', Answer(P.Previous()));
        Observer.Observe('again_log', Log.Take());
        Observer.Observe('again_rows', Rows(59304));
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59304));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('again', 'false');
        Observer.Expect('again_log', '[]');
        Observer.Expect('again_rows', '1|///0');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_ListPlus_ThenFirst()
    var
        P: TestPage "LT NTC Fail ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59304));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59304));
        Observer.Observe('again', Answer(P.First()));
        Observer.Observe('again_log', Log.Take());
        Observer.Observe('again_rows', Rows(59304));
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59304));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('again', 'true');
        Observer.Expect('again_log', '[]');
        Observer.Expect('again_rows', '1|///0');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_ListPlus_ThenLast()
    var
        P: TestPage "LT NTC Fail ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59304));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59304));
        Observer.Observe('again', Answer(P.Last()));
        Observer.Observe('again_log', Log.Take());
        Observer.Observe('again_rows', Rows(59304));
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59304));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('again', 'false');
        Observer.Expect('again_log', '[]');
        Observer.Expect('again_rows', '1|///0');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_ListPlus_ThenNew()
    var
        P: TestPage "LT NTC Fail ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59304));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59304));
        P.New();
        Observer.Observe('again_log', Log.Take());
        Observer.Observe('again_rows', Rows(59304));
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59304));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('again_log', '[]');
        Observer.Expect('again_rows', '1|///0');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_ListPlus_ThenTypedValidated()
    var
        P: TestPage "LT NTC FailValidated ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59375));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59375));
        ClearLastError();
        if TrySetName(P, 'N2') then;
        Observer.ObserveError('again_error');
        Observer.Observe('again_log', Log.Take());
        Observer.Observe('again_rows', Rows(59375));
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59375));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;H.Name.OnValidate:N1;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('again_error|text', 'Validation error for Field: Name,  Message = ''This field cannot be validated since the key fields are not valid.''');
        Observer.Expect('again_error|code', 'TestValidation');
        Observer.Expect('again_log', '[]');
        Observer.Expect('again_rows', '1|///0');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_Card_PartVisible_LastError()
    var
        P: TestPage "LT NTC Fail Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59304));
        ClearLastError();
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59304));
        Observer.ObserveError('read_error');
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('read_error|text', 'LT NTC OnModify failed');
        Observer.Expect('read_error|code', 'Dialog');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_Card_PartVisibleTwice()
    var
        P: TestPage "LT NTC Fail Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59304));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59304));
        Observer.Observe('again', Answer(P.Lines.Visible()));
        Observer.Observe('again_log', Log.Take());
        Observer.Observe('again_rows', Rows(59304));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59304));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('again', 'true');
        Observer.Expect('again_log', '[]');
        Observer.Expect('again_rows', '1|///0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_Card_PartEditable()
    var
        P: TestPage "LT NTC Fail Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59304));
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59304));
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59304));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_Card_ThenPartEditable()
    var
        P: TestPage "LT NTC Fail Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59304));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59304));
        Observer.Observe('again', Answer(P.Lines.Editable()));
        Observer.Observe('again_log', Log.Take());
        Observer.Observe('again_rows', Rows(59304));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59304));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('again', 'true');
        Observer.Expect('again_log', '[]');
        Observer.Expect('again_rows', '1|///0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_Card_ThenTypedAgain()
    var
        P: TestPage "LT NTC Fail Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59304));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59304));
        P.Name.SetValue('N2');
        Observer.Observe('again_log', Log.Take());
        Observer.Observe('again_rows', Rows(59304));
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59304));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('again_log', '[]');
        Observer.Expect('again_rows', '1|///0');
        Observer.Expect('read_shown', '/N2//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_Card_ThenNext()
    var
        P: TestPage "LT NTC Fail Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59304));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59304));
        Observer.Observe('again', Answer(P.Next()));
        Observer.Observe('again_log', Log.Take());
        Observer.Observe('again_rows', Rows(59304));
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59304));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('again', 'false');
        Observer.Expect('again_log', '[]');
        Observer.Expect('again_rows', '1|///0');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_Card_ThenPrevious()
    var
        P: TestPage "LT NTC Fail Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59304));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59304));
        Observer.Observe('again', Answer(P.Previous()));
        Observer.Observe('again_log', Log.Take());
        Observer.Observe('again_rows', Rows(59304));
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59304));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('again', 'false');
        Observer.Expect('again_log', '[]');
        Observer.Expect('again_rows', '1|///0');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_Card_ThenFirst()
    var
        P: TestPage "LT NTC Fail Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59304));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59304));
        Observer.Observe('again', Answer(P.First()));
        Observer.Observe('again_log', Log.Take());
        Observer.Observe('again_rows', Rows(59304));
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59304));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('again', 'true');
        Observer.Expect('again_log', '[]');
        Observer.Expect('again_rows', '1|///0');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_Card_ThenLast()
    var
        P: TestPage "LT NTC Fail Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59304));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59304));
        Observer.Observe('again', Answer(P.Last()));
        Observer.Observe('again_log', Log.Take());
        Observer.Observe('again_rows', Rows(59304));
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59304));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('again', 'false');
        Observer.Expect('again_log', '[]');
        Observer.Expect('again_rows', '1|///0');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_Card_ThenNew()
    var
        P: TestPage "LT NTC Fail Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59304));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59304));
        P.New();
        Observer.Observe('again_log', Log.Take());
        Observer.Observe('again_rows', Rows(59304));
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59304));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('again_log', '[]');
        Observer.Expect('again_rows', '1|///0');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_Card_ThenTypedValidated()
    var
        P: TestPage "LT NTC FailValidated Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59375));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59375));
        ClearLastError();
        if TrySetName(P, 'N2') then;
        Observer.ObserveError('again_error');
        Observer.Observe('again_log', Log.Take());
        Observer.Observe('again_rows', Rows(59375));
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59375));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;H.Name.OnValidate:N1;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('again_error|text', 'Validation error for Field: Name,  Message = ''This field cannot be validated since the key fields are not valid. (Select Refresh to discard errors)''');
        Observer.Expect('again_error|code', 'TestValidation');
        Observer.Expect('again_log', '[]');
        Observer.Expect('again_rows', '1|///0');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_Document_PartVisible_LastError()
    var
        P: TestPage "LT NTC Fail Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59304));
        ClearLastError();
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59304));
        Observer.ObserveError('read_error');
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('read_error|text', 'LT NTC OnModify failed');
        Observer.Expect('read_error|code', 'Dialog');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_Document_PartVisibleTwice()
    var
        P: TestPage "LT NTC Fail Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59304));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59304));
        Observer.Observe('again', Answer(P.Lines.Visible()));
        Observer.Observe('again_log', Log.Take());
        Observer.Observe('again_rows', Rows(59304));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59304));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('again', 'true');
        Observer.Expect('again_log', '[]');
        Observer.Expect('again_rows', '1|///0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_Document_PartEditable()
    var
        P: TestPage "LT NTC Fail Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59304));
        Observer.Observe('read', Answer(P.Lines.Editable()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59304));
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59304));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_Document_ThenPartEditable()
    var
        P: TestPage "LT NTC Fail Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59304));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59304));
        Observer.Observe('again', Answer(P.Lines.Editable()));
        Observer.Observe('again_log', Log.Take());
        Observer.Observe('again_rows', Rows(59304));
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59304));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('again', 'true');
        Observer.Expect('again_log', '[]');
        Observer.Expect('again_rows', '1|///0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_Document_ThenTypedAgain()
    var
        P: TestPage "LT NTC Fail Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59304));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59304));
        P.Name.SetValue('N2');
        Observer.Observe('again_log', Log.Take());
        Observer.Observe('again_rows', Rows(59304));
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59304));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('again_log', '[]');
        Observer.Expect('again_rows', '1|///0');
        Observer.Expect('read_shown', '/N2//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_Document_ThenNext()
    var
        P: TestPage "LT NTC Fail Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59304));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59304));
        Observer.Observe('again', Answer(P.Next()));
        Observer.Observe('again_log', Log.Take());
        Observer.Observe('again_rows', Rows(59304));
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59304));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('again', 'false');
        Observer.Expect('again_log', '[]');
        Observer.Expect('again_rows', '1|///0');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_Document_ThenPrevious()
    var
        P: TestPage "LT NTC Fail Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59304));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59304));
        Observer.Observe('again', Answer(P.Previous()));
        Observer.Observe('again_log', Log.Take());
        Observer.Observe('again_rows', Rows(59304));
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59304));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('again', 'false');
        Observer.Expect('again_log', '[]');
        Observer.Expect('again_rows', '1|///0');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_Document_ThenFirst()
    var
        P: TestPage "LT NTC Fail Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59304));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59304));
        Observer.Observe('again', Answer(P.First()));
        Observer.Observe('again_log', Log.Take());
        Observer.Observe('again_rows', Rows(59304));
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59304));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('again', 'true');
        Observer.Expect('again_log', '[]');
        Observer.Expect('again_rows', '1|///0');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_Document_ThenLast()
    var
        P: TestPage "LT NTC Fail Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59304));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59304));
        Observer.Observe('again', Answer(P.Last()));
        Observer.Observe('again_log', Log.Take());
        Observer.Observe('again_rows', Rows(59304));
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59304));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('again', 'false');
        Observer.Expect('again_log', '[]');
        Observer.Expect('again_rows', '1|///0');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_Document_ThenNew()
    var
        P: TestPage "LT NTC Fail Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59304));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59304));
        P.New();
        Observer.Observe('again_log', Log.Take());
        Observer.Observe('again_rows', Rows(59304));
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59304));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('again_log', '[]');
        Observer.Expect('again_rows', '1|///0');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_Document_ThenTypedValidated()
    var
        P: TestPage "LT NTC FailValidated Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59375));
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59375));
        ClearLastError();
        if TrySetName(P, 'N2') then;
        Observer.ObserveError('again_error');
        Observer.Observe('again_log', Log.Take());
        Observer.Observe('again_rows', Rows(59375));
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59375));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;H.Name.OnValidate:N1;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('again_error|text', 'Validation error for Field: Name,  Message = ''This field cannot be validated since the key fields are not valid. (Select Refresh to discard errors)''');
        Observer.Expect('again_error|code', 'TestValidation');
        Observer.Expect('again_log', '[]');
        Observer.Expect('again_rows', '1|///0');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;
}

codeunit 59352 "LT NTC TestField Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT NTC TestField Log";

    local procedure Initialize()
    var
        Host: Record "LT NTC Host";
        Validated: Record "LT NTC Validated Host";
        FailHost: Record "LT NTC Fail Host";
        TestFieldHost: Record "LT NTC TestField Host";
        WritingHost: Record "LT NTC Writing Host";
        ChangingHost: Record "LT NTC Changing Host";
        DivZeroHost: Record "LT NTC DivZero Host";
        FieldErrorHost: Record "LT NTC FieldError Host";
        NotFoundHost: Record "LT NTC NotFound Host";
        ExistsHost: Record "LT NTC Exists Host";
        ErrorInfoHost: Record "LT NTC ErrorInfo Host";
        FailValidatedHost: Record "LT NTC Fail Validated Host";
        Line: Record "LT NTC Line";
        Mark: Record "LT NTC Mark";
    begin
        Host.DeleteAll();
        Validated.DeleteAll();
        FailHost.DeleteAll();
        TestFieldHost.DeleteAll();
        WritingHost.DeleteAll();
        ChangingHost.DeleteAll();
        DivZeroHost.DeleteAll();
        FieldErrorHost.DeleteAll();
        NotFoundHost.DeleteAll();
        ExistsHost.DeleteAll();
        ErrorInfoHost.DeleteAll();
        FailValidatedHost.DeleteAll();
        Line.DeleteAll();
        Mark.DeleteAll();
        Log.Take();
        Clear(Observer);
    end;

    local procedure AddHost()
    var
        Host: Record "LT NTC Host";
    begin
        Host."No." := 'H1';
        Host.Name := 'Stored';
        Host.Insert();
        Log.Take();
    end;

    local procedure AddLine()
    var
        Line: Record "LT NTC Line";
    begin
        Line."Line No." := 1;
        Line.Note := 'L1';
        Line.Insert();
    end;

    local procedure AddMark()
    var
        Mark: Record "LT NTC Mark";
    begin
        Mark.Id := 2;
        Mark.Insert();
    end;

    local procedure Marks(): Text
    var
        Mark: Record "LT NTC Mark";
        Result: Text;
    begin
        Result := Format(Mark.Count());
        if Mark.FindSet() then
            repeat
                Result += '|' + Format(Mark.Id);
            until Mark.Next() = 0;
        exit(Result);
    end;

    // The rows of host table TableNo, as count|No./Name/Code2/Qty|...
    local procedure Rows(TableNo: Integer): Text
    var
        Ref: RecordRef;
        Result: Text;
    begin
        Ref.Open(TableNo);
        Result := Format(Ref.Count());
        if Ref.FindSet() then
            repeat
                Result += '|' + Format(Ref.Field(1).Value) + '/' + Format(Ref.Field(2).Value) + '/' +
                    Format(Ref.Field(3).Value) + '/' + Format(Ref.Field(4).Value);
            until Ref.Next() = 0;
        Ref.Close();
        exit(Result);
    end;

    local procedure Answer(Value: Boolean): Text
    begin
        if Value then
            exit('true');
        exit('false');
    end;

    [TryFunction]
    local procedure TryShown(var P: TestPage "LT NTC TestField ListPlus"; var Shown: Text)
    begin
        Shown := P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value();
    end;

    [TryFunction]
    local procedure TryShown(var P: TestPage "LT NTC TestField Card"; var Shown: Text)
    begin
        Shown := P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value();
    end;

    [TryFunction]
    local procedure TryShown(var P: TestPage "LT NTC TestField Document"; var Shown: Text)
    begin
        Shown := P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value();
    end;

    // Held (no [Test]): in run 49157166844 its codeunit (then 59352, holding the TestField cells) passed every cell and
    // then ended the BC session on 28.5 and 29.0 (hub runner), so the run is red.
    procedure Held_Fail_ListPlus_TestField()
    var
        P: TestPage "LT NTC TestField ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59305));
        ClearLastError();
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59305));
        Observer.ObserveError('read_error');
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59305));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('read_error|text', 'Code2 must have a value in LT NTC TestField Host: No.=. It cannot be zero or empty.');
        Observer.Expect('read_error|code', 'TestField');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_ListPlus_TestField_Open()
    var
        P: TestPage "LT NTC TestField ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59305));
        ClearLastError();
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59305));
        Observer.ObserveError('read_error');
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('read_error|text', 'Code2 must have a value in LT NTC TestField Host: No.=. It cannot be zero or empty.');
        Observer.Expect('read_error|code', 'TestField');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Verify();
    end;

    // Held (no [Test]): the TestField error ends this cell where no TryFunction catches it (runs 49159463991,
    // 49165098811, 49170831927 and 49172400312). Not measured: see the header.
    procedure Held_Fail_ListPlus_TestField_ThenPartVisible()
    var
        P: TestPage "LT NTC TestField ListPlus";
        T: Text;
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59305));
        ClearLastError();
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59305));
        Observer.ObserveError('read_error');
        Observer.Observe('again', Answer(P.Lines.Visible()));
        Observer.Observe('again_log', Log.Take());
        Observer.Observe('again_rows', Rows(59305));
        ClearLastError();
        if TryShown(P, T) then;
        Observer.Observe('read_shown', T);
        Observer.ObserveError('shown_error');
        Observer.Finish();
    end;

    // Held (no [Test]): in run 49157166844 its codeunit (then 59352, holding the TestField cells) passed every cell and
    // then ended the BC session on 28.5 and 29.0 (hub runner), so the run is red.
    procedure Held_Fail_Card_TestField()
    var
        P: TestPage "LT NTC TestField Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59305));
        ClearLastError();
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59305));
        Observer.ObserveError('read_error');
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59305));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('read_error|text', 'Code2 must have a value in LT NTC TestField Host: No.=. It cannot be zero or empty.');
        Observer.Expect('read_error|code', 'TestField');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_Card_TestField_Open()
    var
        P: TestPage "LT NTC TestField Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59305));
        ClearLastError();
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59305));
        Observer.ObserveError('read_error');
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('read_error|text', 'Code2 must have a value in LT NTC TestField Host: No.=. It cannot be zero or empty.');
        Observer.Expect('read_error|code', 'TestField');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Verify();
    end;

    // Held (no [Test]): the TestField error ends this cell where no TryFunction catches it (runs 49159463991,
    // 49165098811, 49170831927 and 49172400312). Not measured: see the header.
    procedure Held_Fail_Card_TestField_ThenPartVisible()
    var
        P: TestPage "LT NTC TestField Card";
        T: Text;
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59305));
        ClearLastError();
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59305));
        Observer.ObserveError('read_error');
        Observer.Observe('again', Answer(P.Lines.Visible()));
        Observer.Observe('again_log', Log.Take());
        Observer.Observe('again_rows', Rows(59305));
        ClearLastError();
        if TryShown(P, T) then;
        Observer.Observe('read_shown', T);
        Observer.ObserveError('shown_error');
        Observer.Finish();
    end;

    // Held (no [Test]): in run 49157166844 its codeunit (then 59352, holding the TestField cells) passed every cell and
    // then ended the BC session on 28.5 and 29.0 (hub runner), so the run is red.
    procedure Held_Fail_Document_TestField()
    var
        P: TestPage "LT NTC TestField Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59305));
        ClearLastError();
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59305));
        Observer.ObserveError('read_error');
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59305));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('read_error|text', 'Code2 must have a value in LT NTC TestField Host: No.=. It cannot be zero or empty.');
        Observer.Expect('read_error|code', 'TestField');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_Document_TestField_Open()
    var
        P: TestPage "LT NTC TestField Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59305));
        ClearLastError();
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59305));
        Observer.ObserveError('read_error');
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('read_error|text', 'Code2 must have a value in LT NTC TestField Host: No.=. It cannot be zero or empty.');
        Observer.Expect('read_error|code', 'TestField');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Verify();
    end;

    // Held (no [Test]): the TestField error ends this cell where no TryFunction catches it (runs 49159463991,
    // 49165098811, 49170831927 and 49172400312). Not measured: see the header.
    procedure Held_Fail_Document_TestField_ThenPartVisible()
    var
        P: TestPage "LT NTC TestField Document";
        T: Text;
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59305));
        ClearLastError();
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59305));
        Observer.ObserveError('read_error');
        Observer.Observe('again', Answer(P.Lines.Visible()));
        Observer.Observe('again_log', Log.Take());
        Observer.Observe('again_rows', Rows(59305));
        ClearLastError();
        if TryShown(P, T) then;
        Observer.Observe('read_shown', T);
        Observer.ObserveError('shown_error');
        Observer.Finish();
    end;
}

codeunit 59353 "LT NTC Writing Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT NTC Writing Log";

    local procedure Initialize()
    var
        Host: Record "LT NTC Host";
        Validated: Record "LT NTC Validated Host";
        FailHost: Record "LT NTC Fail Host";
        TestFieldHost: Record "LT NTC TestField Host";
        WritingHost: Record "LT NTC Writing Host";
        ChangingHost: Record "LT NTC Changing Host";
        DivZeroHost: Record "LT NTC DivZero Host";
        FieldErrorHost: Record "LT NTC FieldError Host";
        NotFoundHost: Record "LT NTC NotFound Host";
        ExistsHost: Record "LT NTC Exists Host";
        ErrorInfoHost: Record "LT NTC ErrorInfo Host";
        FailValidatedHost: Record "LT NTC Fail Validated Host";
        Line: Record "LT NTC Line";
        Mark: Record "LT NTC Mark";
    begin
        Host.DeleteAll();
        Validated.DeleteAll();
        FailHost.DeleteAll();
        TestFieldHost.DeleteAll();
        WritingHost.DeleteAll();
        ChangingHost.DeleteAll();
        DivZeroHost.DeleteAll();
        FieldErrorHost.DeleteAll();
        NotFoundHost.DeleteAll();
        ExistsHost.DeleteAll();
        ErrorInfoHost.DeleteAll();
        FailValidatedHost.DeleteAll();
        Line.DeleteAll();
        Mark.DeleteAll();
        Log.Take();
        Clear(Observer);
    end;

    local procedure AddHost()
    var
        Host: Record "LT NTC Host";
    begin
        Host."No." := 'H1';
        Host.Name := 'Stored';
        Host.Insert();
        Log.Take();
    end;

    local procedure AddLine()
    var
        Line: Record "LT NTC Line";
    begin
        Line."Line No." := 1;
        Line.Note := 'L1';
        Line.Insert();
    end;

    local procedure AddMark()
    var
        Mark: Record "LT NTC Mark";
    begin
        Mark.Id := 2;
        Mark.Insert();
    end;

    local procedure Marks(): Text
    var
        Mark: Record "LT NTC Mark";
        Result: Text;
    begin
        Result := Format(Mark.Count());
        if Mark.FindSet() then
            repeat
                Result += '|' + Format(Mark.Id);
            until Mark.Next() = 0;
        exit(Result);
    end;

    // The rows of host table TableNo, as count|No./Name/Code2/Qty|...
    local procedure Rows(TableNo: Integer): Text
    var
        Ref: RecordRef;
        Result: Text;
    begin
        Ref.Open(TableNo);
        Result := Format(Ref.Count());
        if Ref.FindSet() then
            repeat
                Result += '|' + Format(Ref.Field(1).Value) + '/' + Format(Ref.Field(2).Value) + '/' +
                    Format(Ref.Field(3).Value) + '/' + Format(Ref.Field(4).Value);
            until Ref.Next() = 0;
        Ref.Close();
        exit(Result);
    end;

    local procedure Answer(Value: Boolean): Text
    begin
        if Value then
            exit('true');
        exit('false');
    end;

    [Test]
    procedure Fail_ListPlus_Writing()
    var
        P: TestPage "LT NTC Writing ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59306));
        ClearLastError();
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59306));
        Observer.ObserveError('read_error');
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        Observer.Observe('marks', Marks());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59306));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('read_error|text', 'LT NTC OnModify failed');
        Observer.Expect('read_error|code', 'Dialog');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Expect('marks', '1|1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_Card_Writing()
    var
        P: TestPage "LT NTC Writing Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59306));
        ClearLastError();
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59306));
        Observer.ObserveError('read_error');
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        Observer.Observe('marks', Marks());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59306));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('read_error|text', 'LT NTC OnModify failed');
        Observer.Expect('read_error|code', 'Dialog');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Expect('marks', '1|1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_Document_Writing()
    var
        P: TestPage "LT NTC Writing Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59306));
        ClearLastError();
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59306));
        Observer.ObserveError('read_error');
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        Observer.Observe('marks', Marks());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59306));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('read_error|text', 'LT NTC OnModify failed');
        Observer.Expect('read_error|code', 'Dialog');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Expect('marks', '1|1');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;
}

codeunit 59354 "LT NTC Changing Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT NTC Changing Log";

    local procedure Initialize()
    var
        Host: Record "LT NTC Host";
        Validated: Record "LT NTC Validated Host";
        FailHost: Record "LT NTC Fail Host";
        TestFieldHost: Record "LT NTC TestField Host";
        WritingHost: Record "LT NTC Writing Host";
        ChangingHost: Record "LT NTC Changing Host";
        DivZeroHost: Record "LT NTC DivZero Host";
        FieldErrorHost: Record "LT NTC FieldError Host";
        NotFoundHost: Record "LT NTC NotFound Host";
        ExistsHost: Record "LT NTC Exists Host";
        ErrorInfoHost: Record "LT NTC ErrorInfo Host";
        FailValidatedHost: Record "LT NTC Fail Validated Host";
        Line: Record "LT NTC Line";
        Mark: Record "LT NTC Mark";
    begin
        Host.DeleteAll();
        Validated.DeleteAll();
        FailHost.DeleteAll();
        TestFieldHost.DeleteAll();
        WritingHost.DeleteAll();
        ChangingHost.DeleteAll();
        DivZeroHost.DeleteAll();
        FieldErrorHost.DeleteAll();
        NotFoundHost.DeleteAll();
        ExistsHost.DeleteAll();
        ErrorInfoHost.DeleteAll();
        FailValidatedHost.DeleteAll();
        Line.DeleteAll();
        Mark.DeleteAll();
        Log.Take();
        Clear(Observer);
    end;

    local procedure AddHost()
    var
        Host: Record "LT NTC Host";
    begin
        Host."No." := 'H1';
        Host.Name := 'Stored';
        Host.Insert();
        Log.Take();
    end;

    local procedure AddLine()
    var
        Line: Record "LT NTC Line";
    begin
        Line."Line No." := 1;
        Line.Note := 'L1';
        Line.Insert();
    end;

    local procedure AddMark()
    var
        Mark: Record "LT NTC Mark";
    begin
        Mark.Id := 2;
        Mark.Insert();
    end;

    local procedure Marks(): Text
    var
        Mark: Record "LT NTC Mark";
        Result: Text;
    begin
        Result := Format(Mark.Count());
        if Mark.FindSet() then
            repeat
                Result += '|' + Format(Mark.Id);
            until Mark.Next() = 0;
        exit(Result);
    end;

    // The rows of host table TableNo, as count|No./Name/Code2/Qty|...
    local procedure Rows(TableNo: Integer): Text
    var
        Ref: RecordRef;
        Result: Text;
    begin
        Ref.Open(TableNo);
        Result := Format(Ref.Count());
        if Ref.FindSet() then
            repeat
                Result += '|' + Format(Ref.Field(1).Value) + '/' + Format(Ref.Field(2).Value) + '/' +
                    Format(Ref.Field(3).Value) + '/' + Format(Ref.Field(4).Value);
            until Ref.Next() = 0;
        Ref.Close();
        exit(Result);
    end;

    local procedure Answer(Value: Boolean): Text
    begin
        if Value then
            exit('true');
        exit('false');
    end;

    [Test]
    procedure Fail_ListPlus_Changing()
    var
        P: TestPage "LT NTC Changing ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59307));
        ClearLastError();
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59307));
        Observer.ObserveError('read_error');
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59307));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('read_error|text', 'LT NTC OnModify failed');
        Observer.Expect('read_error|code', 'Dialog');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_Card_Changing()
    var
        P: TestPage "LT NTC Changing Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59307));
        ClearLastError();
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59307));
        Observer.ObserveError('read_error');
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59307));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('read_error|text', 'LT NTC OnModify failed');
        Observer.Expect('read_error|code', 'Dialog');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_Document_Changing()
    var
        P: TestPage "LT NTC Changing Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59307));
        ClearLastError();
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59307));
        Observer.ObserveError('read_error');
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59307));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('read_error|text', 'LT NTC OnModify failed');
        Observer.Expect('read_error|code', 'Dialog');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;
}

codeunit 59394 "LT NTC DivZero Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT NTC DivZero Log";

    local procedure Initialize()
    var
        Host: Record "LT NTC Host";
        Validated: Record "LT NTC Validated Host";
        FailHost: Record "LT NTC Fail Host";
        TestFieldHost: Record "LT NTC TestField Host";
        WritingHost: Record "LT NTC Writing Host";
        ChangingHost: Record "LT NTC Changing Host";
        DivZeroHost: Record "LT NTC DivZero Host";
        FieldErrorHost: Record "LT NTC FieldError Host";
        NotFoundHost: Record "LT NTC NotFound Host";
        ExistsHost: Record "LT NTC Exists Host";
        ErrorInfoHost: Record "LT NTC ErrorInfo Host";
        FailValidatedHost: Record "LT NTC Fail Validated Host";
        Line: Record "LT NTC Line";
        Mark: Record "LT NTC Mark";
    begin
        Host.DeleteAll();
        Validated.DeleteAll();
        FailHost.DeleteAll();
        TestFieldHost.DeleteAll();
        WritingHost.DeleteAll();
        ChangingHost.DeleteAll();
        DivZeroHost.DeleteAll();
        FieldErrorHost.DeleteAll();
        NotFoundHost.DeleteAll();
        ExistsHost.DeleteAll();
        ErrorInfoHost.DeleteAll();
        FailValidatedHost.DeleteAll();
        Line.DeleteAll();
        Mark.DeleteAll();
        Log.Take();
        Clear(Observer);
    end;

    local procedure AddHost()
    var
        Host: Record "LT NTC Host";
    begin
        Host."No." := 'H1';
        Host.Name := 'Stored';
        Host.Insert();
        Log.Take();
    end;

    local procedure AddLine()
    var
        Line: Record "LT NTC Line";
    begin
        Line."Line No." := 1;
        Line.Note := 'L1';
        Line.Insert();
    end;

    local procedure AddMark()
    var
        Mark: Record "LT NTC Mark";
    begin
        Mark.Id := 2;
        Mark.Insert();
    end;

    local procedure Marks(): Text
    var
        Mark: Record "LT NTC Mark";
        Result: Text;
    begin
        Result := Format(Mark.Count());
        if Mark.FindSet() then
            repeat
                Result += '|' + Format(Mark.Id);
            until Mark.Next() = 0;
        exit(Result);
    end;

    // The rows of host table TableNo, as count|No./Name/Code2/Qty|...
    local procedure Rows(TableNo: Integer): Text
    var
        Ref: RecordRef;
        Result: Text;
    begin
        Ref.Open(TableNo);
        Result := Format(Ref.Count());
        if Ref.FindSet() then
            repeat
                Result += '|' + Format(Ref.Field(1).Value) + '/' + Format(Ref.Field(2).Value) + '/' +
                    Format(Ref.Field(3).Value) + '/' + Format(Ref.Field(4).Value);
            until Ref.Next() = 0;
        Ref.Close();
        exit(Result);
    end;

    local procedure Answer(Value: Boolean): Text
    begin
        if Value then
            exit('true');
        exit('false');
    end;

    [Test]
    procedure Fail_ListPlus_DivZero()
    var
        P: TestPage "LT NTC DivZero ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59370));
        ClearLastError();
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59370));
        Observer.ObserveError('read_error');
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59370));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('read_error|text', 'Attempted to divide by zero.');
        Observer.Expect('read_error|code', 'AL:DivideByZero');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_Card_DivZero()
    var
        P: TestPage "LT NTC DivZero Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59370));
        ClearLastError();
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59370));
        Observer.ObserveError('read_error');
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59370));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('read_error|text', 'Attempted to divide by zero.');
        Observer.Expect('read_error|code', 'AL:DivideByZero');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_Document_DivZero()
    var
        P: TestPage "LT NTC DivZero Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59370));
        ClearLastError();
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59370));
        Observer.ObserveError('read_error');
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59370));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('read_error|text', 'Attempted to divide by zero.');
        Observer.Expect('read_error|code', 'AL:DivideByZero');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;
}

codeunit 59395 "LT NTC FieldError Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT NTC FieldError Log";

    local procedure Initialize()
    var
        Host: Record "LT NTC Host";
        Validated: Record "LT NTC Validated Host";
        FailHost: Record "LT NTC Fail Host";
        TestFieldHost: Record "LT NTC TestField Host";
        WritingHost: Record "LT NTC Writing Host";
        ChangingHost: Record "LT NTC Changing Host";
        DivZeroHost: Record "LT NTC DivZero Host";
        FieldErrorHost: Record "LT NTC FieldError Host";
        NotFoundHost: Record "LT NTC NotFound Host";
        ExistsHost: Record "LT NTC Exists Host";
        ErrorInfoHost: Record "LT NTC ErrorInfo Host";
        FailValidatedHost: Record "LT NTC Fail Validated Host";
        Line: Record "LT NTC Line";
        Mark: Record "LT NTC Mark";
    begin
        Host.DeleteAll();
        Validated.DeleteAll();
        FailHost.DeleteAll();
        TestFieldHost.DeleteAll();
        WritingHost.DeleteAll();
        ChangingHost.DeleteAll();
        DivZeroHost.DeleteAll();
        FieldErrorHost.DeleteAll();
        NotFoundHost.DeleteAll();
        ExistsHost.DeleteAll();
        ErrorInfoHost.DeleteAll();
        FailValidatedHost.DeleteAll();
        Line.DeleteAll();
        Mark.DeleteAll();
        Log.Take();
        Clear(Observer);
    end;

    local procedure AddHost()
    var
        Host: Record "LT NTC Host";
    begin
        Host."No." := 'H1';
        Host.Name := 'Stored';
        Host.Insert();
        Log.Take();
    end;

    local procedure AddLine()
    var
        Line: Record "LT NTC Line";
    begin
        Line."Line No." := 1;
        Line.Note := 'L1';
        Line.Insert();
    end;

    local procedure AddMark()
    var
        Mark: Record "LT NTC Mark";
    begin
        Mark.Id := 2;
        Mark.Insert();
    end;

    local procedure Marks(): Text
    var
        Mark: Record "LT NTC Mark";
        Result: Text;
    begin
        Result := Format(Mark.Count());
        if Mark.FindSet() then
            repeat
                Result += '|' + Format(Mark.Id);
            until Mark.Next() = 0;
        exit(Result);
    end;

    // The rows of host table TableNo, as count|No./Name/Code2/Qty|...
    local procedure Rows(TableNo: Integer): Text
    var
        Ref: RecordRef;
        Result: Text;
    begin
        Ref.Open(TableNo);
        Result := Format(Ref.Count());
        if Ref.FindSet() then
            repeat
                Result += '|' + Format(Ref.Field(1).Value) + '/' + Format(Ref.Field(2).Value) + '/' +
                    Format(Ref.Field(3).Value) + '/' + Format(Ref.Field(4).Value);
            until Ref.Next() = 0;
        Ref.Close();
        exit(Result);
    end;

    local procedure Answer(Value: Boolean): Text
    begin
        if Value then
            exit('true');
        exit('false');
    end;

    [Test]
    procedure Fail_ListPlus_FieldError()
    var
        P: TestPage "LT NTC FieldError ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59371));
        ClearLastError();
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59371));
        Observer.ObserveError('read_error');
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59371));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('read_error|text', 'You must specify Code2 in LT NTC FieldError Host No.=''''.');
        Observer.Expect('read_error|code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_Card_FieldError()
    var
        P: TestPage "LT NTC FieldError Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59371));
        ClearLastError();
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59371));
        Observer.ObserveError('read_error');
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59371));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('read_error|text', 'You must specify Code2 in LT NTC FieldError Host No.=''''.');
        Observer.Expect('read_error|code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_Document_FieldError()
    var
        P: TestPage "LT NTC FieldError Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59371));
        ClearLastError();
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59371));
        Observer.ObserveError('read_error');
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59371));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('read_error|text', 'You must specify Code2 in LT NTC FieldError Host No.=''''.');
        Observer.Expect('read_error|code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;
}

codeunit 59396 "LT NTC NotFound Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT NTC NotFound Log";

    local procedure Initialize()
    var
        Host: Record "LT NTC Host";
        Validated: Record "LT NTC Validated Host";
        FailHost: Record "LT NTC Fail Host";
        TestFieldHost: Record "LT NTC TestField Host";
        WritingHost: Record "LT NTC Writing Host";
        ChangingHost: Record "LT NTC Changing Host";
        DivZeroHost: Record "LT NTC DivZero Host";
        FieldErrorHost: Record "LT NTC FieldError Host";
        NotFoundHost: Record "LT NTC NotFound Host";
        ExistsHost: Record "LT NTC Exists Host";
        ErrorInfoHost: Record "LT NTC ErrorInfo Host";
        FailValidatedHost: Record "LT NTC Fail Validated Host";
        Line: Record "LT NTC Line";
        Mark: Record "LT NTC Mark";
    begin
        Host.DeleteAll();
        Validated.DeleteAll();
        FailHost.DeleteAll();
        TestFieldHost.DeleteAll();
        WritingHost.DeleteAll();
        ChangingHost.DeleteAll();
        DivZeroHost.DeleteAll();
        FieldErrorHost.DeleteAll();
        NotFoundHost.DeleteAll();
        ExistsHost.DeleteAll();
        ErrorInfoHost.DeleteAll();
        FailValidatedHost.DeleteAll();
        Line.DeleteAll();
        Mark.DeleteAll();
        Log.Take();
        Clear(Observer);
    end;

    local procedure AddHost()
    var
        Host: Record "LT NTC Host";
    begin
        Host."No." := 'H1';
        Host.Name := 'Stored';
        Host.Insert();
        Log.Take();
    end;

    local procedure AddLine()
    var
        Line: Record "LT NTC Line";
    begin
        Line."Line No." := 1;
        Line.Note := 'L1';
        Line.Insert();
    end;

    local procedure AddMark()
    var
        Mark: Record "LT NTC Mark";
    begin
        Mark.Id := 2;
        Mark.Insert();
    end;

    local procedure Marks(): Text
    var
        Mark: Record "LT NTC Mark";
        Result: Text;
    begin
        Result := Format(Mark.Count());
        if Mark.FindSet() then
            repeat
                Result += '|' + Format(Mark.Id);
            until Mark.Next() = 0;
        exit(Result);
    end;

    // The rows of host table TableNo, as count|No./Name/Code2/Qty|...
    local procedure Rows(TableNo: Integer): Text
    var
        Ref: RecordRef;
        Result: Text;
    begin
        Ref.Open(TableNo);
        Result := Format(Ref.Count());
        if Ref.FindSet() then
            repeat
                Result += '|' + Format(Ref.Field(1).Value) + '/' + Format(Ref.Field(2).Value) + '/' +
                    Format(Ref.Field(3).Value) + '/' + Format(Ref.Field(4).Value);
            until Ref.Next() = 0;
        Ref.Close();
        exit(Result);
    end;

    local procedure Answer(Value: Boolean): Text
    begin
        if Value then
            exit('true');
        exit('false');
    end;

    [Test]
    procedure Fail_ListPlus_NotFound()
    var
        P: TestPage "LT NTC NotFound ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59372));
        ClearLastError();
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59372));
        Observer.ObserveError('read_error');
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59372));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('read_error|text', 'The LT NTC Mark does not exist. Identification fields and values: Id=''99''');
        Observer.Expect('read_error|code', 'DB:RecordNotFound');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_Card_NotFound()
    var
        P: TestPage "LT NTC NotFound Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59372));
        ClearLastError();
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59372));
        Observer.ObserveError('read_error');
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59372));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('read_error|text', 'The LT NTC Mark does not exist. Identification fields and values: Id=''99''');
        Observer.Expect('read_error|code', 'DB:RecordNotFound');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_Document_NotFound()
    var
        P: TestPage "LT NTC NotFound Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59372));
        ClearLastError();
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59372));
        Observer.ObserveError('read_error');
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59372));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('read_error|text', 'The LT NTC Mark does not exist. Identification fields and values: Id=''99''');
        Observer.Expect('read_error|code', 'DB:RecordNotFound');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;
}

codeunit 59397 "LT NTC Exists Tests"
{
    // Not a test codeunit: every procedure here is held (issue 2269), and the full suite expects results
    // from every Subtype=Test codeunit. Restore Subtype = Test when a held procedure becomes a [Test].

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT NTC Exists Log";

    local procedure Initialize()
    var
        Host: Record "LT NTC Host";
        Validated: Record "LT NTC Validated Host";
        FailHost: Record "LT NTC Fail Host";
        TestFieldHost: Record "LT NTC TestField Host";
        WritingHost: Record "LT NTC Writing Host";
        ChangingHost: Record "LT NTC Changing Host";
        DivZeroHost: Record "LT NTC DivZero Host";
        FieldErrorHost: Record "LT NTC FieldError Host";
        NotFoundHost: Record "LT NTC NotFound Host";
        ExistsHost: Record "LT NTC Exists Host";
        ErrorInfoHost: Record "LT NTC ErrorInfo Host";
        FailValidatedHost: Record "LT NTC Fail Validated Host";
        Line: Record "LT NTC Line";
        Mark: Record "LT NTC Mark";
    begin
        Host.DeleteAll();
        Validated.DeleteAll();
        FailHost.DeleteAll();
        TestFieldHost.DeleteAll();
        WritingHost.DeleteAll();
        ChangingHost.DeleteAll();
        DivZeroHost.DeleteAll();
        FieldErrorHost.DeleteAll();
        NotFoundHost.DeleteAll();
        ExistsHost.DeleteAll();
        ErrorInfoHost.DeleteAll();
        FailValidatedHost.DeleteAll();
        Line.DeleteAll();
        Mark.DeleteAll();
        Log.Take();
        Clear(Observer);
    end;

    local procedure AddHost()
    var
        Host: Record "LT NTC Host";
    begin
        Host."No." := 'H1';
        Host.Name := 'Stored';
        Host.Insert();
        Log.Take();
    end;

    local procedure AddLine()
    var
        Line: Record "LT NTC Line";
    begin
        Line."Line No." := 1;
        Line.Note := 'L1';
        Line.Insert();
    end;

    local procedure AddMark()
    var
        Mark: Record "LT NTC Mark";
    begin
        Mark.Id := 2;
        Mark.Insert();
    end;

    local procedure Marks(): Text
    var
        Mark: Record "LT NTC Mark";
        Result: Text;
    begin
        Result := Format(Mark.Count());
        if Mark.FindSet() then
            repeat
                Result += '|' + Format(Mark.Id);
            until Mark.Next() = 0;
        exit(Result);
    end;

    // The rows of host table TableNo, as count|No./Name/Code2/Qty|...
    local procedure Rows(TableNo: Integer): Text
    var
        Ref: RecordRef;
        Result: Text;
    begin
        Ref.Open(TableNo);
        Result := Format(Ref.Count());
        if Ref.FindSet() then
            repeat
                Result += '|' + Format(Ref.Field(1).Value) + '/' + Format(Ref.Field(2).Value) + '/' +
                    Format(Ref.Field(3).Value) + '/' + Format(Ref.Field(4).Value);
            until Ref.Next() = 0;
        Ref.Close();
        exit(Result);
    end;

    local procedure Answer(Value: Boolean): Text
    begin
        if Value then
            exit('true');
        exit('false');
    end;

    // Held (no [Test]): the Insert of an existing row raises nothing at the part call; the error surfaces uncaught at
    // the next read of that table (run 49165098811). Not measured: see the header.
    procedure Held_Fail_ListPlus_Exists()
    var
        P: TestPage "LT NTC Exists ListPlus";
    begin
        Initialize();
        AddMark();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59373));
        ClearLastError();
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59373));
        Observer.ObserveError('read_error');
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        Observer.Observe('marks', Marks());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59373));
        Observer.Finish();
    end;

    // Held (no [Test]): the Insert of an existing row raises nothing at the part call; the error surfaces uncaught at
    // the next read of that table (run 49165098811). Not measured: see the header.
    procedure Held_Fail_Card_Exists()
    var
        P: TestPage "LT NTC Exists Card";
    begin
        Initialize();
        AddMark();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59373));
        ClearLastError();
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59373));
        Observer.ObserveError('read_error');
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        Observer.Observe('marks', Marks());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59373));
        Observer.Finish();
    end;

    // Held (no [Test]): the Insert of an existing row raises nothing at the part call; the error surfaces uncaught at
    // the next read of that table (run 49165098811). Not measured: see the header.
    procedure Held_Fail_Document_Exists()
    var
        P: TestPage "LT NTC Exists Document";
    begin
        Initialize();
        AddMark();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59373));
        ClearLastError();
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59373));
        Observer.ObserveError('read_error');
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        Observer.Observe('marks', Marks());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59373));
        Observer.Finish();
    end;
}

codeunit 59398 "LT NTC ErrorInfo Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT NTC ErrorInfo Log";

    local procedure Initialize()
    var
        Host: Record "LT NTC Host";
        Validated: Record "LT NTC Validated Host";
        FailHost: Record "LT NTC Fail Host";
        TestFieldHost: Record "LT NTC TestField Host";
        WritingHost: Record "LT NTC Writing Host";
        ChangingHost: Record "LT NTC Changing Host";
        DivZeroHost: Record "LT NTC DivZero Host";
        FieldErrorHost: Record "LT NTC FieldError Host";
        NotFoundHost: Record "LT NTC NotFound Host";
        ExistsHost: Record "LT NTC Exists Host";
        ErrorInfoHost: Record "LT NTC ErrorInfo Host";
        FailValidatedHost: Record "LT NTC Fail Validated Host";
        Line: Record "LT NTC Line";
        Mark: Record "LT NTC Mark";
    begin
        Host.DeleteAll();
        Validated.DeleteAll();
        FailHost.DeleteAll();
        TestFieldHost.DeleteAll();
        WritingHost.DeleteAll();
        ChangingHost.DeleteAll();
        DivZeroHost.DeleteAll();
        FieldErrorHost.DeleteAll();
        NotFoundHost.DeleteAll();
        ExistsHost.DeleteAll();
        ErrorInfoHost.DeleteAll();
        FailValidatedHost.DeleteAll();
        Line.DeleteAll();
        Mark.DeleteAll();
        Log.Take();
        Clear(Observer);
    end;

    local procedure AddHost()
    var
        Host: Record "LT NTC Host";
    begin
        Host."No." := 'H1';
        Host.Name := 'Stored';
        Host.Insert();
        Log.Take();
    end;

    local procedure AddLine()
    var
        Line: Record "LT NTC Line";
    begin
        Line."Line No." := 1;
        Line.Note := 'L1';
        Line.Insert();
    end;

    local procedure AddMark()
    var
        Mark: Record "LT NTC Mark";
    begin
        Mark.Id := 2;
        Mark.Insert();
    end;

    local procedure Marks(): Text
    var
        Mark: Record "LT NTC Mark";
        Result: Text;
    begin
        Result := Format(Mark.Count());
        if Mark.FindSet() then
            repeat
                Result += '|' + Format(Mark.Id);
            until Mark.Next() = 0;
        exit(Result);
    end;

    // The rows of host table TableNo, as count|No./Name/Code2/Qty|...
    local procedure Rows(TableNo: Integer): Text
    var
        Ref: RecordRef;
        Result: Text;
    begin
        Ref.Open(TableNo);
        Result := Format(Ref.Count());
        if Ref.FindSet() then
            repeat
                Result += '|' + Format(Ref.Field(1).Value) + '/' + Format(Ref.Field(2).Value) + '/' +
                    Format(Ref.Field(3).Value) + '/' + Format(Ref.Field(4).Value);
            until Ref.Next() = 0;
        Ref.Close();
        exit(Result);
    end;

    local procedure Answer(Value: Boolean): Text
    begin
        if Value then
            exit('true');
        exit('false');
    end;

    [Test]
    procedure Fail_ListPlus_ErrorInfo()
    var
        P: TestPage "LT NTC ErrorInfo ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59374));
        ClearLastError();
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59374));
        Observer.ObserveError('read_error');
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59374));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('read_error|text', 'LT NTC OnModify failed');
        Observer.Expect('read_error|code', 'Dialog');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_Card_ErrorInfo()
    var
        P: TestPage "LT NTC ErrorInfo Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59374));
        ClearLastError();
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59374));
        Observer.ObserveError('read_error');
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59374));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('read_error|text', 'LT NTC OnModify failed');
        Observer.Expect('read_error|code', 'Dialog');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Fail_Document_ErrorInfo()
    var
        P: TestPage "LT NTC ErrorInfo Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows(59374));
        ClearLastError();
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows(59374));
        Observer.ObserveError('read_error');
        Observer.Observe('read_shown', P."No.".Value() + '/' + P.Name.Value() + '/' + P.Code2.Value() + '/' + P.Qty.Value());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows(59374));
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('read_error|text', 'LT NTC OnModify failed');
        Observer.Expect('read_error|code', 'Dialog');
        Observer.Expect('read_shown', '/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;
}

codeunit 59355 "LT NTC Fail Log"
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

codeunit 59356 "LT NTC TestField Log"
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

codeunit 59357 "LT NTC Writing Log"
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

codeunit 59358 "LT NTC Changing Log"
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

codeunit 59399 "LT NTC DivZero Log"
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

codeunit 59400 "LT NTC FieldError Log"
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

codeunit 59401 "LT NTC NotFound Log"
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

codeunit 59402 "LT NTC Exists Log"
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

codeunit 59403 "LT NTC ErrorInfo Log"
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
