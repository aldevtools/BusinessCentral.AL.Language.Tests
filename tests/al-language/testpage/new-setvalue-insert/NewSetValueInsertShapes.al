// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-new-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// local object: the host table's OnInsert and OnModify, the host pages (their type, their part, its link and area, their triggers and
//   DelayedInsert) and their part are under test (tables 62904, 62905, log codeunit 62906, pages 62907-62927 and 62929-62931, test codeunit 62928: one test
//   codeunit, as the log codeunit is SingleInstance).
// Probe (al-runtime-rs issue 10822): a TestPage New() on a ListPlus, Card or Document host, then SetValue of a host field outside the
//   primary key while the key is blank. NewHostTypedPartCallShapes.al (corpus PR 2213) measures that on a host with one part that has
//   no link the SetValue inserts the new host with the typed field still blank, and the part's first Visible() saves the edit. This
//   file measures the neighbourhood of that insert, one fact at a time on each of the three host types:
//   - the part: none, one linked by SubPageLink on the host key, one with no link in the FactBoxes (a part with no link in the
//     content area is NewHostTypedPartCallShapes.al's Save_{ListPlus,Card,Document}_{OpenNew_New,OpenEdit_HostRow_New,
//     OpenEdit_Empty_New}, with the same values; this file adds only *_Unlinked_*, page Editable() before the part read);
//   - the route: OpenNew + New(), OpenEdit on a stored host + New(), OpenEdit on an empty table + New();
//   - the typed field: a Text field (Name), a Code field, an Integer field, the key;
//   - what came before New(): an edit of the stored row in the control typed after New(), or in another control; a second New();
//   - after the first SetValue: a SetValue of another field; the part's first Visible() (linked part, FactBox part); a read of
//     a part field (linked part, FactBox part), on OpenNew + New() and OpenEdit on a stored host + New() (*_PartValue);
//   - between that SetValue and the read, on the linked part: a host AssertEquals, Caption, filter read,
//     ValidationErrorCount, Activate, a second SetValue of Name, a SetValue of Code2 or an assignment to Code2.Value
//     (*_{AssertEquals,...}_PartValue), and the read after OpenEdit on an empty table: none of those calls stores
//     anything, and the read saves the edit, the same on 27.5, 28.5 and 29.0 (asserted on head d21c75f);
//   - the page: OnNewRecord, OnInsertRecord and OnModifyRecord declared (they log); DelayedInsert = true;
//   - controls: the same steps without New() (OpenNew, SetValue, Close), and a List and a Worksheet page (a repeater, no part).
//   Each cell records the log of the host table's and page's triggers and the host rows after each step, and Close.
// Result: asserted; the values of the observe round (head 5a6f356f6), the same on 27.5, 28.5 and 29.0; no call raised but
//   OpenNew of the Worksheet ("The view mode 'Create' is not supported by the page ID ..."), whose cell is dropped.
//   The {ListPlus,Card,Document}_{Linked,FactBox}_{OpenNew_New,OpenEdit_HostRow_New}_PartValue cells came after that
//   round: asserted on head 277f0080f, the same on 27.5, 28.5 and 29.0.
//   - On a ListPlus, Card or Document page, a SetValue after New() of a field outside the blank key inserts the new row with the field
//     still blank (`typed_log` = `[H.OnInsert:///0;]`) and keeps the typed value as an edit that the next save stores (Close:
//     `[H.OnModify:/N1//0;]`). The same with no part, a part linked by SubPageLink and a part in the FactBoxes;
//     on all three routes; for a Code and an Integer field; with OnNewRecord, OnInsertRecord and OnModifyRecord declared
//     (`[P.OnInsertRecord:///0;H.OnInsert:///0;]`, Close `[P.OnModifyRecord:/N1//0;H.OnModify:/N1//0;]`); after a second New(); and
//     after an edit of the stored row in another control than the one typed next (*_Code2ThenNew: New() saves the edit first,
//     `open` = `[H.OnModify:H1/Stored/E/0;]`). The same steps without New() (*_NoPart_OpenNew, *_Linked_OpenNew) insert the same way.
//   - No insert at the SetValue (`typed_log` = `[]`, Close inserts `[H.OnInsert:/N1//0;]`): when the control typed after New() is the
//     one the test typed into on the stored row before New() (*_NameThenNew); when the key is typed (*_KeyTyped, Close inserts
//     `K1///0`); on a DelayedInsert page; on a List and a Worksheet page (repeater, no part).
//   - A second SetValue (another field) after the insert runs nothing (`second_log` = `[]`); Close stores both values.
//   - The part's first Visible() after the insert saves the edit when the part is linked by SubPageLink (`read_log` =
//     `[H.OnModify:/N1//0;]`, Close `[]`); a part in the FactBoxes saves nothing at the call, and Close saves the edit.
//   - A read of a part field (`Lines.Note.Value()`) after the insert does the same: a SubPageLink part saves the edit, a
//     FactBox part saves nothing (*_PartValue, ListPlus, Card and Document, OpenNew and OpenEdit on a stored host).
//   - More steps between that SetValue and the read, OpenNew + New() on a SubPageLink part (head d25d071df): page
//     Editable(), Filter.CurrentKey, Filter.Ascending, GetValidationError, a control's Caption, Visible()
//     and Editable(), AssertEquals on the key, and SetValue of '' or zero to Name, Code2 or Qty: nothing is stored at the
//     step and the read saves (a blank Name is saved blank). The same for page Editable() with a part that has no link.
//     A refused SetValue of a non-number to Qty after a Commit() (*_QtyRefusedCommitted): the read and Close store
//     nothing and Name stays blank, on all three page types; the Card and Document error text ends "(Select Refresh to
//     discard errors)", the ListPlus one does not. Without the Commit() the rows right after the refused SetValue differed
//     between two runs of the same cells, so those cells are not kept. A too long text to Name raises no error, and the
//     read and Close store nothing (*_NameTooLong). The same on 27.5, 28.5 and 29.0 (head d25d071df).
//   - Measured on 27.5, 28.5 and 29.0, 12 cells on a SubPageLink part after OpenNew + New(): an
//     AsInteger() of a part field, also behind Editable(), saves the new host row (OnModify with Name N1) and reads 0.
//     A Code or Integer field typed first and set back to blank or zero does not keep the part's Value() from saving:
//     OnModify runs with the row still blank and the part reads blank.
//   The {host}_{part}_New_{call}_PartValue cells (round 7 of the review) put one more page, field or part call, or one more
//     write, between that SetValue and the part read. Page and field reads and writes keep the edit pending and the read saves it.
//     A record move, a filter or sort write and a call on a content part save it at the call. A refused write stops every save.
//     A part in the FactBoxes never saves. Values observed on 28.5 in a standalone app; CI asserts them on every version.
// Not measured: more than one part; a part with a Provider; host page types other than ListPlus, Card and Document; a host opened in
//   another way (OpenView, Page.Run under Trap, RunModal); a host page whose first field is not the key; page extensions and
//   subscribers; a host table with another key or with field triggers; OpenEdit + New() then a SetValue of the first field.
// BC versions: 27-29

table 62904 "NSI Host"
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
        Log: Codeunit "NSI Log";
    begin
        Log.Add('H.OnInsert:' + Show());
    end;

    trigger OnModify()
    var
        Log: Codeunit "NSI Log";
    begin
        Log.Add('H.OnModify:' + Show());
    end;

    trigger OnRename()
    var
        Log: Codeunit "NSI Log";
    begin
        Log.Add('H.OnRename:' + xRec."No." + '>' + "No.");
    end;

    procedure Show(): Text
    begin
        exit("No." + '/' + Name + '/' + Code2 + '/' + Format(Qty));
    end;
}

table 62905 "NSI Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Doc No."; Code[20]) { DataClassification = SystemMetadata; }
        field(2; "Line No."; Integer) { DataClassification = SystemMetadata; }
        field(3; Note; Text[30]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Doc No.", "Line No.") { Clustered = true; }
    }
}

codeunit 62906 "NSI Log"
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

page 62907 "NSI Lines"
{
    PageType = ListPart;
    SourceTable = "NSI Line";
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

page 62908 "NSI NoPart ListPlus"
{
    PageType = ListPlus;
    SourceTable = "NSI Host";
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
    }
}

page 62910 "NSI Linked ListPlus"
{
    PageType = ListPlus;
    SourceTable = "NSI Host";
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
            part(Lines; "NSI Lines") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }
}

page 62911 "NSI FactBox ListPlus"
{
    PageType = ListPlus;
    SourceTable = "NSI Host";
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
            part(Lines; "NSI Lines") { ApplicationArea = All; }
        }
    }
}

page 62912 "NSI Traced ListPlus"
{
    PageType = ListPlus;
    SourceTable = "NSI Host";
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
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "NSI Log";
    begin
        Log.Add('P.OnNewRecord:' + Rec.Show());
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "NSI Log";
    begin
        Log.Add('P.OnInsertRecord:' + Rec.Show());
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "NSI Log";
    begin
        Log.Add('P.OnModifyRecord:' + Rec.Show());
        exit(true);
    end;
}

page 62913 "NSI Delayed ListPlus"
{
    PageType = ListPlus;
    SourceTable = "NSI Host";
    UsageCategory = None;
    DelayedInsert = true;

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
    }
}

page 62914 "NSI NoPart Card"
{
    PageType = Card;
    SourceTable = "NSI Host";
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
    }
}

page 62916 "NSI Linked Card"
{
    PageType = Card;
    SourceTable = "NSI Host";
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
            part(Lines; "NSI Lines") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }
}

page 62917 "NSI FactBox Card"
{
    PageType = Card;
    SourceTable = "NSI Host";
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
            part(Lines; "NSI Lines") { ApplicationArea = All; }
        }
    }
}

page 62918 "NSI Traced Card"
{
    PageType = Card;
    SourceTable = "NSI Host";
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
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "NSI Log";
    begin
        Log.Add('P.OnNewRecord:' + Rec.Show());
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "NSI Log";
    begin
        Log.Add('P.OnInsertRecord:' + Rec.Show());
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "NSI Log";
    begin
        Log.Add('P.OnModifyRecord:' + Rec.Show());
        exit(true);
    end;
}

page 62919 "NSI Delayed Card"
{
    PageType = Card;
    SourceTable = "NSI Host";
    UsageCategory = None;
    DelayedInsert = true;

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
    }
}

page 62920 "NSI NoPart Document"
{
    PageType = Document;
    SourceTable = "NSI Host";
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
    }
}

page 62922 "NSI Linked Document"
{
    PageType = Document;
    SourceTable = "NSI Host";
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
            part(Lines; "NSI Lines") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }
}

page 62923 "NSI FactBox Document"
{
    PageType = Document;
    SourceTable = "NSI Host";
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
            part(Lines; "NSI Lines") { ApplicationArea = All; }
        }
    }
}

page 62924 "NSI Traced Document"
{
    PageType = Document;
    SourceTable = "NSI Host";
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
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "NSI Log";
    begin
        Log.Add('P.OnNewRecord:' + Rec.Show());
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "NSI Log";
    begin
        Log.Add('P.OnInsertRecord:' + Rec.Show());
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "NSI Log";
    begin
        Log.Add('P.OnModifyRecord:' + Rec.Show());
        exit(true);
    end;
}

page 62925 "NSI Delayed Document"
{
    PageType = Document;
    SourceTable = "NSI Host";
    UsageCategory = None;
    DelayedInsert = true;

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
    }
}

page 62926 "NSI Plain List"
{
    PageType = List;
    SourceTable = "NSI Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
        }
    }
}

page 62927 "NSI Plain Worksheet"
{
    PageType = Worksheet;
    SourceTable = "NSI Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
        }
    }
}

page 62929 "NSI Unlinked ListPlus"
{
    PageType = ListPlus;
    SourceTable = "NSI Host";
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
            part(Lines; "NSI Lines") { ApplicationArea = All; }
        }
    }
}

page 62930 "NSI Unlinked Card"
{
    PageType = Card;
    SourceTable = "NSI Host";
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
            part(Lines; "NSI Lines") { ApplicationArea = All; }
        }
    }
}

page 62931 "NSI Unlinked Document"
{
    PageType = Document;
    SourceTable = "NSI Host";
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
            part(Lines; "NSI Lines") { ApplicationArea = All; }
        }
    }
}

page 62921 "NSI NoLink Card"
{
    PageType = Card;
    SourceTable = "NSI Host";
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
            part(Lines; "NSI Lines") { ApplicationArea = All; }
        }
    }
}

codeunit 62928 "NSI Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "NSI Log";

    local procedure Initialize()
    var
        Host: Record "NSI Host";
        Line: Record "NSI Line";
    begin
        Host.DeleteAll();
        Line.DeleteAll();
        Log.Take();
    end;

    local procedure AddHost()
    var
        Host: Record "NSI Host";
    begin
        Host."No." := 'H1';
        Host.Name := 'Stored';
        Host.Insert();
        Log.Take();
    end;

    local procedure Rows(): Text
    var
        Host: Record "NSI Host";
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

    [Test]
    procedure ListPlus_NoPart_OpenNew_New()
    // CLAIM: On a ListPlus host with no part, after OpenNew + New(): SetValue of Name inserts the row with Name blank; Close saves the edit.
    var
        P: TestPage "NSI NoPart ListPlus";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_NoPart_OpenEdit_HostRow_New()
    // CLAIM: On a ListPlus host with no part, after OpenEdit on a stored row + New(): SetValue of Name inserts the row with Name blank; Close saves the edit.
    var
        P: TestPage "NSI NoPart ListPlus";
    begin
        Initialize();
        AddHost();
        P.OpenEdit();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '1|H1/Stored//0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '2|///0|H1/Stored//0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '2|/N1//0|H1/Stored//0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_NoPart_OpenEdit_Empty_New()
    // CLAIM: On a ListPlus host with no part, after OpenEdit on an empty table + New(): SetValue of Name inserts the row with Name blank; Close saves the edit.
    var
        P: TestPage "NSI NoPart ListPlus";
    begin
        Initialize();
        P.OpenEdit();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New()
    // CLAIM: On a ListPlus host with a SubPageLink part, after OpenNew + New(): SetValue of Name inserts the row with Name blank; Close saves the edit.
    var
        P: TestPage "NSI Linked ListPlus";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_HostRow_New()
    // CLAIM: On a ListPlus host with a SubPageLink part, after OpenEdit on a stored row + New(): SetValue of Name inserts the row with Name blank; Close saves the edit.
    var
        P: TestPage "NSI Linked ListPlus";
    begin
        Initialize();
        AddHost();
        P.OpenEdit();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '1|H1/Stored//0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '2|///0|H1/Stored//0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '2|/N1//0|H1/Stored//0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_Empty_New()
    // CLAIM: On a ListPlus host with a SubPageLink part, after OpenEdit on an empty table + New(): SetValue of Name inserts the row with Name blank; Close saves the edit.
    var
        P: TestPage "NSI Linked ListPlus";
    begin
        Initialize();
        P.OpenEdit();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_FactBox_OpenNew_New()
    // CLAIM: On a ListPlus host with a FactBox part with no link, after OpenNew + New(): SetValue of Name inserts the row with Name blank; Close saves the edit.
    var
        P: TestPage "NSI FactBox ListPlus";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_FactBox_OpenEdit_HostRow_New()
    // CLAIM: On a ListPlus host with a FactBox part with no link, after OpenEdit on a stored row + New(): SetValue of Name inserts the row with Name blank; Close saves the edit.
    var
        P: TestPage "NSI FactBox ListPlus";
    begin
        Initialize();
        AddHost();
        P.OpenEdit();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '1|H1/Stored//0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '2|///0|H1/Stored//0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '2|/N1//0|H1/Stored//0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_FactBox_OpenEdit_Empty_New()
    // CLAIM: On a ListPlus host with a FactBox part with no link, after OpenEdit on an empty table + New(): SetValue of Name inserts the row with Name blank; Close saves the edit.
    var
        P: TestPage "NSI FactBox ListPlus";
    begin
        Initialize();
        P.OpenEdit();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_NoPart_OpenNew_New_Code2Typed()
    // CLAIM: On a ListPlus host with no part, after OpenNew + New(): SetValue of Code2 inserts the row with Code2 blank; Close saves the edit.
    var
        P: TestPage "NSI NoPart ListPlus";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Code2.SetValue('C1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify://C1/0;]');
        Observer.Expect('close_rows', '1|//C1/0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_NoPart_OpenNew_New_QtyTyped()
    // CLAIM: On a ListPlus host with no part, after OpenNew + New(): SetValue of Qty inserts the row with Qty blank; Close saves the edit.
    var
        P: TestPage "NSI NoPart ListPlus";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Qty.SetValue(7);
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify:///7;]');
        Observer.Expect('close_rows', '1|///7');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_NoPart_OpenNew_New_KeyTyped()
    // CLAIM: On a ListPlus host with no part, after OpenNew + New(): SetValue of No. inserts nothing; Close inserts the row.
    var
        P: TestPage "NSI NoPart ListPlus";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P."No.".SetValue('K1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '0');
        Observer.Expect('close_log', '[H.OnInsert:K1///0;]');
        Observer.Expect('close_rows', '1|K1///0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_NoPart_OpenEdit_HostRow_NameThenNew()
    // CLAIM: On a ListPlus host with no part, after OpenEdit on a stored row + New(), after an edit in Name before New(): SetValue of Name inserts nothing; New() first saves the stored row's edit; Close inserts the row.
    var
        P: TestPage "NSI NoPart ListPlus";
    begin
        Initialize();
        AddHost();
        P.OpenEdit();
        P.Name.SetValue('E');
        Observer.Observe('edit_log', Log.Take());
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('edit_log', '[]');
        Observer.Expect('open', '[H.OnModify:H1/E//0;]');
        Observer.Expect('open_rows', '1|H1/E//0');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/E//0');
        Observer.Expect('close_log', '[H.OnInsert:/N1//0;]');
        Observer.Expect('close_rows', '2|/N1//0|H1/E//0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_NoPart_OpenEdit_HostRow_Code2ThenNew()
    // CLAIM: On a ListPlus host with no part, after OpenEdit on a stored row + New(), after an edit in Code2 before New(): SetValue of Name inserts the row with Name blank; New() first saves the stored row's edit; Close saves the edit.
    var
        P: TestPage "NSI NoPart ListPlus";
    begin
        Initialize();
        AddHost();
        P.OpenEdit();
        P.Code2.SetValue('E');
        Observer.Observe('edit_log', Log.Take());
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('edit_log', '[]');
        Observer.Expect('open', '[H.OnModify:H1/Stored/E/0;]');
        Observer.Expect('open_rows', '1|H1/Stored/E/0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '2|///0|H1/Stored/E/0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '2|/N1//0|H1/Stored/E/0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_NoPart_OpenNew_NewTwice()
    // CLAIM: On a ListPlus host with no part, after OpenNew + New() twice: SetValue of Name inserts the row with Name blank; Close saves the edit.
    var
        P: TestPage "NSI NoPart ListPlus";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_NoPart_OpenNew_New_SecondSetValue()
    // CLAIM: On a ListPlus host with no part, after OpenNew + New(): SetValue of Name inserts the row with Name blank; a second SetValue runs nothing; Close saves the edit.
    var
        P: TestPage "NSI NoPart ListPlus";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Code2.SetValue('C1');
        Observer.Observe('second_log', Log.Take());
        Observer.Observe('second_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('second_log', '[]');
        Observer.Expect('second_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify:/N1/C1/0;]');
        Observer.Expect('close_rows', '1|/N1/C1/0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Traced_OpenNew_New()
    // CLAIM: On a ListPlus host with no part and logging page triggers, after OpenNew + New(): SetValue of Name inserts the row with Name blank; Close saves the edit.
    var
        P: TestPage "NSI Traced ListPlus";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[P.OnNewRecord:///0;P.OnNewRecord:///0;]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[P.OnInsertRecord:///0;H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('close_log', '[P.OnModifyRecord:/N1//0;H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Delayed_OpenNew_New()
    // CLAIM: On a ListPlus host with DelayedInsert, after OpenNew + New(): SetValue of Name inserts nothing; Close inserts the row.
    var
        P: TestPage "NSI Delayed ListPlus";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '0');
        Observer.Expect('close_log', '[H.OnInsert:/N1//0;]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_NoPart_OpenNew()
    // CLAIM: On a ListPlus host with no part, after OpenNew: SetValue of Name inserts the row with Name blank; Close saves the edit.
    var
        P: TestPage "NSI NoPart ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew()
    // CLAIM: On a ListPlus host with a SubPageLink part, after OpenNew: SetValue of Name inserts the row with Name blank; Close saves the edit.
    var
        P: TestPage "NSI Linked ListPlus";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_PartVisible()
    // CLAIM: On a ListPlus host with a SubPageLink part, after OpenNew + New(): SetValue of Name inserts the row with Name blank; the part's first Visible() saves the edit; Close saves nothing.
    var
        P: TestPage "NSI Linked ListPlus";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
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
    procedure ListPlus_FactBox_OpenNew_New_PartVisible()
    // CLAIM: On a ListPlus host with a FactBox part with no link, after OpenNew + New(): SetValue of Name inserts the row with Name blank; the part's first Visible() saves nothing; Close saves the edit.
    var
        P: TestPage "NSI FactBox ListPlus";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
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
    procedure Card_NoPart_OpenNew_New()
    // CLAIM: On a Card host with no part, after OpenNew + New(): SetValue of Name inserts the row with Name blank; Close saves the edit.
    var
        P: TestPage "NSI NoPart Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NoPart_OpenEdit_HostRow_New()
    // CLAIM: On a Card host with no part, after OpenEdit on a stored row + New(): SetValue of Name inserts the row with Name blank; Close saves the edit.
    var
        P: TestPage "NSI NoPart Card";
    begin
        Initialize();
        AddHost();
        P.OpenEdit();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '1|H1/Stored//0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '2|///0|H1/Stored//0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '2|/N1//0|H1/Stored//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NoPart_OpenEdit_Empty_New()
    // CLAIM: On a Card host with no part, after OpenEdit on an empty table + New(): SetValue of Name inserts the row with Name blank; Close saves the edit.
    var
        P: TestPage "NSI NoPart Card";
    begin
        Initialize();
        P.OpenEdit();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New(): SetValue of Name inserts the row with Name blank; Close saves the edit.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_HostRow_New()
    // CLAIM: On a Card host with a SubPageLink part, after OpenEdit on a stored row + New(): SetValue of Name inserts the row with Name blank; Close saves the edit.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        AddHost();
        P.OpenEdit();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '1|H1/Stored//0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '2|///0|H1/Stored//0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '2|/N1//0|H1/Stored//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_Empty_New()
    // CLAIM: On a Card host with a SubPageLink part, after OpenEdit on an empty table + New(): SetValue of Name inserts the row with Name blank; Close saves the edit.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenEdit();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_FactBox_OpenNew_New()
    // CLAIM: On a Card host with a FactBox part with no link, after OpenNew + New(): SetValue of Name inserts the row with Name blank; Close saves the edit.
    var
        P: TestPage "NSI FactBox Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_FactBox_OpenEdit_HostRow_New()
    // CLAIM: On a Card host with a FactBox part with no link, after OpenEdit on a stored row + New(): SetValue of Name inserts the row with Name blank; Close saves the edit.
    var
        P: TestPage "NSI FactBox Card";
    begin
        Initialize();
        AddHost();
        P.OpenEdit();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '1|H1/Stored//0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '2|///0|H1/Stored//0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '2|/N1//0|H1/Stored//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_FactBox_OpenEdit_Empty_New()
    // CLAIM: On a Card host with a FactBox part with no link, after OpenEdit on an empty table + New(): SetValue of Name inserts the row with Name blank; Close saves the edit.
    var
        P: TestPage "NSI FactBox Card";
    begin
        Initialize();
        P.OpenEdit();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NoPart_OpenNew_New_Code2Typed()
    // CLAIM: On a Card host with no part, after OpenNew + New(): SetValue of Code2 inserts the row with Code2 blank; Close saves the edit.
    var
        P: TestPage "NSI NoPart Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Code2.SetValue('C1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify://C1/0;]');
        Observer.Expect('close_rows', '1|//C1/0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NoPart_OpenNew_New_QtyTyped()
    // CLAIM: On a Card host with no part, after OpenNew + New(): SetValue of Qty inserts the row with Qty blank; Close saves the edit.
    var
        P: TestPage "NSI NoPart Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Qty.SetValue(7);
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify:///7;]');
        Observer.Expect('close_rows', '1|///7');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NoPart_OpenNew_New_KeyTyped()
    // CLAIM: On a Card host with no part, after OpenNew + New(): SetValue of No. inserts nothing; Close inserts the row.
    var
        P: TestPage "NSI NoPart Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P."No.".SetValue('K1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '0');
        Observer.Expect('close_log', '[H.OnInsert:K1///0;]');
        Observer.Expect('close_rows', '1|K1///0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NoPart_OpenEdit_HostRow_NameThenNew()
    // CLAIM: On a Card host with no part, after OpenEdit on a stored row + New(), after an edit in Name before New(): SetValue of Name inserts nothing; New() first saves the stored row's edit; Close inserts the row.
    var
        P: TestPage "NSI NoPart Card";
    begin
        Initialize();
        AddHost();
        P.OpenEdit();
        P.Name.SetValue('E');
        Observer.Observe('edit_log', Log.Take());
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('edit_log', '[]');
        Observer.Expect('open', '[H.OnModify:H1/E//0;]');
        Observer.Expect('open_rows', '1|H1/E//0');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/E//0');
        Observer.Expect('close_log', '[H.OnInsert:/N1//0;]');
        Observer.Expect('close_rows', '2|/N1//0|H1/E//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NoPart_OpenEdit_HostRow_Code2ThenNew()
    // CLAIM: On a Card host with no part, after OpenEdit on a stored row + New(), after an edit in Code2 before New(): SetValue of Name inserts the row with Name blank; New() first saves the stored row's edit; Close saves the edit.
    var
        P: TestPage "NSI NoPart Card";
    begin
        Initialize();
        AddHost();
        P.OpenEdit();
        P.Code2.SetValue('E');
        Observer.Observe('edit_log', Log.Take());
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('edit_log', '[]');
        Observer.Expect('open', '[H.OnModify:H1/Stored/E/0;]');
        Observer.Expect('open_rows', '1|H1/Stored/E/0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '2|///0|H1/Stored/E/0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '2|/N1//0|H1/Stored/E/0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NoPart_OpenNew_NewTwice()
    // CLAIM: On a Card host with no part, after OpenNew + New() twice: SetValue of Name inserts the row with Name blank; Close saves the edit.
    var
        P: TestPage "NSI NoPart Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NoPart_OpenNew_New_SecondSetValue()
    // CLAIM: On a Card host with no part, after OpenNew + New(): SetValue of Name inserts the row with Name blank; a second SetValue runs nothing; Close saves the edit.
    var
        P: TestPage "NSI NoPart Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Code2.SetValue('C1');
        Observer.Observe('second_log', Log.Take());
        Observer.Observe('second_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('second_log', '[]');
        Observer.Expect('second_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify:/N1/C1/0;]');
        Observer.Expect('close_rows', '1|/N1/C1/0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Traced_OpenNew_New()
    // CLAIM: On a Card host with no part and logging page triggers, after OpenNew + New(): SetValue of Name inserts the row with Name blank; Close saves the edit.
    var
        P: TestPage "NSI Traced Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[P.OnNewRecord:///0;P.OnNewRecord:///0;]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[P.OnInsertRecord:///0;H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('close_log', '[P.OnModifyRecord:/N1//0;H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Delayed_OpenNew_New()
    // CLAIM: On a Card host with DelayedInsert, after OpenNew + New(): SetValue of Name inserts nothing; Close inserts the row.
    var
        P: TestPage "NSI Delayed Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '0');
        Observer.Expect('close_log', '[H.OnInsert:/N1//0;]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NoPart_OpenNew()
    // CLAIM: On a Card host with no part, after OpenNew: SetValue of Name inserts the row with Name blank; Close saves the edit.
    var
        P: TestPage "NSI NoPart Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew: SetValue of Name inserts the row with Name blank; Close saves the edit.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_PartVisible()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New(): SetValue of Name inserts the row with Name blank; the part's first Visible() saves the edit; Close saves nothing.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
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
    procedure Card_FactBox_OpenNew_New_PartVisible()
    // CLAIM: On a Card host with a FactBox part with no link, after OpenNew + New(): SetValue of Name inserts the row with Name blank; the part's first Visible() saves nothing; Close saves the edit.
    var
        P: TestPage "NSI FactBox Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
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
    procedure Document_NoPart_OpenNew_New()
    // CLAIM: On a Document host with no part, after OpenNew + New(): SetValue of Name inserts the row with Name blank; Close saves the edit.
    var
        P: TestPage "NSI NoPart Document";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_NoPart_OpenEdit_HostRow_New()
    // CLAIM: On a Document host with no part, after OpenEdit on a stored row + New(): SetValue of Name inserts the row with Name blank; Close saves the edit.
    var
        P: TestPage "NSI NoPart Document";
    begin
        Initialize();
        AddHost();
        P.OpenEdit();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '1|H1/Stored//0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '2|///0|H1/Stored//0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '2|/N1//0|H1/Stored//0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_NoPart_OpenEdit_Empty_New()
    // CLAIM: On a Document host with no part, after OpenEdit on an empty table + New(): SetValue of Name inserts the row with Name blank; Close saves the edit.
    var
        P: TestPage "NSI NoPart Document";
    begin
        Initialize();
        P.OpenEdit();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New()
    // CLAIM: On a Document host with a SubPageLink part, after OpenNew + New(): SetValue of Name inserts the row with Name blank; Close saves the edit.
    var
        P: TestPage "NSI Linked Document";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_HostRow_New()
    // CLAIM: On a Document host with a SubPageLink part, after OpenEdit on a stored row + New(): SetValue of Name inserts the row with Name blank; Close saves the edit.
    var
        P: TestPage "NSI Linked Document";
    begin
        Initialize();
        AddHost();
        P.OpenEdit();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '1|H1/Stored//0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '2|///0|H1/Stored//0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '2|/N1//0|H1/Stored//0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_Empty_New()
    // CLAIM: On a Document host with a SubPageLink part, after OpenEdit on an empty table + New(): SetValue of Name inserts the row with Name blank; Close saves the edit.
    var
        P: TestPage "NSI Linked Document";
    begin
        Initialize();
        P.OpenEdit();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_FactBox_OpenNew_New()
    // CLAIM: On a Document host with a FactBox part with no link, after OpenNew + New(): SetValue of Name inserts the row with Name blank; Close saves the edit.
    var
        P: TestPage "NSI FactBox Document";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_FactBox_OpenEdit_HostRow_New()
    // CLAIM: On a Document host with a FactBox part with no link, after OpenEdit on a stored row + New(): SetValue of Name inserts the row with Name blank; Close saves the edit.
    var
        P: TestPage "NSI FactBox Document";
    begin
        Initialize();
        AddHost();
        P.OpenEdit();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '1|H1/Stored//0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '2|///0|H1/Stored//0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '2|/N1//0|H1/Stored//0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_FactBox_OpenEdit_Empty_New()
    // CLAIM: On a Document host with a FactBox part with no link, after OpenEdit on an empty table + New(): SetValue of Name inserts the row with Name blank; Close saves the edit.
    var
        P: TestPage "NSI FactBox Document";
    begin
        Initialize();
        P.OpenEdit();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_NoPart_OpenNew_New_Code2Typed()
    // CLAIM: On a Document host with no part, after OpenNew + New(): SetValue of Code2 inserts the row with Code2 blank; Close saves the edit.
    var
        P: TestPage "NSI NoPart Document";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Code2.SetValue('C1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify://C1/0;]');
        Observer.Expect('close_rows', '1|//C1/0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_NoPart_OpenNew_New_QtyTyped()
    // CLAIM: On a Document host with no part, after OpenNew + New(): SetValue of Qty inserts the row with Qty blank; Close saves the edit.
    var
        P: TestPage "NSI NoPart Document";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Qty.SetValue(7);
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify:///7;]');
        Observer.Expect('close_rows', '1|///7');
        Observer.Verify();
    end;

    [Test]
    procedure Document_NoPart_OpenNew_New_KeyTyped()
    // CLAIM: On a Document host with no part, after OpenNew + New(): SetValue of No. inserts nothing; Close inserts the row.
    var
        P: TestPage "NSI NoPart Document";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P."No.".SetValue('K1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '0');
        Observer.Expect('close_log', '[H.OnInsert:K1///0;]');
        Observer.Expect('close_rows', '1|K1///0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_NoPart_OpenEdit_HostRow_NameThenNew()
    // CLAIM: On a Document host with no part, after OpenEdit on a stored row + New(), after an edit in Name before New(): SetValue of Name inserts nothing; New() first saves the stored row's edit; Close inserts the row.
    var
        P: TestPage "NSI NoPart Document";
    begin
        Initialize();
        AddHost();
        P.OpenEdit();
        P.Name.SetValue('E');
        Observer.Observe('edit_log', Log.Take());
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('edit_log', '[]');
        Observer.Expect('open', '[H.OnModify:H1/E//0;]');
        Observer.Expect('open_rows', '1|H1/E//0');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/E//0');
        Observer.Expect('close_log', '[H.OnInsert:/N1//0;]');
        Observer.Expect('close_rows', '2|/N1//0|H1/E//0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_NoPart_OpenEdit_HostRow_Code2ThenNew()
    // CLAIM: On a Document host with no part, after OpenEdit on a stored row + New(), after an edit in Code2 before New(): SetValue of Name inserts the row with Name blank; New() first saves the stored row's edit; Close saves the edit.
    var
        P: TestPage "NSI NoPart Document";
    begin
        Initialize();
        AddHost();
        P.OpenEdit();
        P.Code2.SetValue('E');
        Observer.Observe('edit_log', Log.Take());
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('edit_log', '[]');
        Observer.Expect('open', '[H.OnModify:H1/Stored/E/0;]');
        Observer.Expect('open_rows', '1|H1/Stored/E/0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '2|///0|H1/Stored/E/0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '2|/N1//0|H1/Stored/E/0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_NoPart_OpenNew_NewTwice()
    // CLAIM: On a Document host with no part, after OpenNew + New() twice: SetValue of Name inserts the row with Name blank; Close saves the edit.
    var
        P: TestPage "NSI NoPart Document";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_NoPart_OpenNew_New_SecondSetValue()
    // CLAIM: On a Document host with no part, after OpenNew + New(): SetValue of Name inserts the row with Name blank; a second SetValue runs nothing; Close saves the edit.
    var
        P: TestPage "NSI NoPart Document";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Code2.SetValue('C1');
        Observer.Observe('second_log', Log.Take());
        Observer.Observe('second_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('second_log', '[]');
        Observer.Expect('second_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify:/N1/C1/0;]');
        Observer.Expect('close_rows', '1|/N1/C1/0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Traced_OpenNew_New()
    // CLAIM: On a Document host with no part and logging page triggers, after OpenNew + New(): SetValue of Name inserts the row with Name blank; Close saves the edit.
    var
        P: TestPage "NSI Traced Document";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[P.OnNewRecord:///0;P.OnNewRecord:///0;]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[P.OnInsertRecord:///0;H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('close_log', '[P.OnModifyRecord:/N1//0;H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Delayed_OpenNew_New()
    // CLAIM: On a Document host with DelayedInsert, after OpenNew + New(): SetValue of Name inserts nothing; Close inserts the row.
    var
        P: TestPage "NSI Delayed Document";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '0');
        Observer.Expect('close_log', '[H.OnInsert:/N1//0;]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_NoPart_OpenNew()
    // CLAIM: On a Document host with no part, after OpenNew: SetValue of Name inserts the row with Name blank; Close saves the edit.
    var
        P: TestPage "NSI NoPart Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew()
    // CLAIM: On a Document host with a SubPageLink part, after OpenNew: SetValue of Name inserts the row with Name blank; Close saves the edit.
    var
        P: TestPage "NSI Linked Document";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_PartVisible()
    // CLAIM: On a Document host with a SubPageLink part, after OpenNew + New(): SetValue of Name inserts the row with Name blank; the part's first Visible() saves the edit; Close saves nothing.
    var
        P: TestPage "NSI Linked Document";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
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
    procedure Document_FactBox_OpenNew_New_PartVisible()
    // CLAIM: On a Document host with a FactBox part with no link, after OpenNew + New(): SetValue of Name inserts the row with Name blank; the part's first Visible() saves nothing; Close saves the edit.
    var
        P: TestPage "NSI FactBox Document";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', Answer(P.Lines.Visible()));
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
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
    procedure List_OpenNew_New()
    // CLAIM: On a List page, after OpenNew + New(): SetValue of Name inserts nothing; Close inserts the row.
    var
        P: TestPage "NSI Plain List";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '0');
        Observer.Expect('close_log', '[H.OnInsert:/N1//0;]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenEdit_HostRow_New()
    // CLAIM: On a List page, after OpenEdit on a stored row + New(): SetValue of Name inserts nothing; Close inserts the row.
    var
        P: TestPage "NSI Plain List";
    begin
        Initialize();
        AddHost();
        P.OpenEdit();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '1|H1/Stored//0');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored//0');
        Observer.Expect('close_log', '[H.OnInsert:/N1//0;]');
        Observer.Expect('close_rows', '2|/N1//0|H1/Stored//0');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_OpenEdit_HostRow_New()
    // CLAIM: On a Worksheet page, after OpenEdit on a stored row + New(): SetValue of Name inserts nothing; Close inserts the row.
    var
        P: TestPage "NSI Plain Worksheet";
    begin
        Initialize();
        AddHost();
        P.OpenEdit();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '1|H1/Stored//0');
        Observer.Expect('typed_log', '[]');
        Observer.Expect('typed_rows', '1|H1/Stored//0');
        Observer.Expect('close_log', '[H.OnInsert:/N1//0;]');
        Observer.Expect('close_rows', '2|/N1//0|H1/Stored//0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_PartValue()
    // CLAIM: On a ListPlus host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a read of a part field saves the edit; Close saves nothing.
    var
        P: TestPage "NSI Linked ListPlus";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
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
    procedure ListPlus_Linked_OpenEdit_HostRow_New_PartValue()
    // CLAIM: On a ListPlus host with a SubPageLink part, after OpenEdit on a stored host + New() and SetValue of Name: a read of a part field saves the edit; Close saves nothing.
    var
        P: TestPage "NSI Linked ListPlus";
    begin
        Initialize();
        AddHost();
        P.OpenEdit();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '1|H1/Stored//0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '2|///0|H1/Stored//0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '2|/N1//0|H1/Stored//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '2|/N1//0|H1/Stored//0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_FactBox_OpenNew_New_PartValue()
    // CLAIM: On a ListPlus host with a FactBox part with no link, after OpenNew + New() and SetValue of Name: a read of a part field saves nothing; Close saves the edit.
    var
        P: TestPage "NSI FactBox ListPlus";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_FactBox_OpenEdit_HostRow_New_PartValue()
    // CLAIM: On a ListPlus host with a FactBox part with no link, after OpenEdit on a stored host + New() and SetValue of Name: a read of a part field saves nothing; Close saves the edit.
    var
        P: TestPage "NSI FactBox ListPlus";
    begin
        Initialize();
        AddHost();
        P.OpenEdit();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '1|H1/Stored//0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '2|///0|H1/Stored//0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '2|///0|H1/Stored//0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '2|/N1//0|H1/Stored//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a read of a part field saves the edit; Close saves nothing.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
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
    procedure Card_Linked_OpenEdit_HostRow_New_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenEdit on a stored host + New() and SetValue of Name: a read of a part field saves the edit; Close saves nothing.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        AddHost();
        P.OpenEdit();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '1|H1/Stored//0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '2|///0|H1/Stored//0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '2|/N1//0|H1/Stored//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '2|/N1//0|H1/Stored//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_FactBox_OpenNew_New_PartValue()
    // CLAIM: On a Card host with a FactBox part with no link, after OpenNew + New() and SetValue of Name: a read of a part field saves nothing; Close saves the edit.
    var
        P: TestPage "NSI FactBox Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_FactBox_OpenEdit_HostRow_New_PartValue()
    // CLAIM: On a Card host with a FactBox part with no link, after OpenEdit on a stored host + New() and SetValue of Name: a read of a part field saves nothing; Close saves the edit.
    var
        P: TestPage "NSI FactBox Card";
    begin
        Initialize();
        AddHost();
        P.OpenEdit();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '1|H1/Stored//0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '2|///0|H1/Stored//0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '2|///0|H1/Stored//0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '2|/N1//0|H1/Stored//0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_PartValue()
    // CLAIM: On a Document host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a read of a part field saves the edit; Close saves nothing.
    var
        P: TestPage "NSI Linked Document";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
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
    procedure Document_Linked_OpenEdit_HostRow_New_PartValue()
    // CLAIM: On a Document host with a SubPageLink part, after OpenEdit on a stored host + New() and SetValue of Name: a read of a part field saves the edit; Close saves nothing.
    var
        P: TestPage "NSI Linked Document";
    begin
        Initialize();
        AddHost();
        P.OpenEdit();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '1|H1/Stored//0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '2|///0|H1/Stored//0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '2|/N1//0|H1/Stored//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '2|/N1//0|H1/Stored//0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_FactBox_OpenNew_New_PartValue()
    // CLAIM: On a Document host with a FactBox part with no link, after OpenNew + New() and SetValue of Name: a read of a part field saves nothing; Close saves the edit.
    var
        P: TestPage "NSI FactBox Document";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_FactBox_OpenEdit_HostRow_New_PartValue()
    // CLAIM: On a Document host with a FactBox part with no link, after OpenEdit on a stored host + New() and SetValue of Name: a read of a part field saves nothing; Close saves the edit.
    var
        P: TestPage "NSI FactBox Document";
    begin
        Initialize();
        AddHost();
        P.OpenEdit();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '1|H1/Stored//0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '2|///0|H1/Stored//0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '2|///0|H1/Stored//0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '2|/N1//0|H1/Stored//0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_AssertEquals_PartValue()
    // CLAIM: On a ListPlus host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a host AssertEquals stores nothing; the read of a part field then saves the edit.
    var
        P: TestPage "NSI Linked ListPlus";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Name.AssertEquals('N1');
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_Caption_PartValue()
    // CLAIM: On a ListPlus host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a read of the host Caption stores nothing; the read of a part field then saves the edit.
    var
        P: TestPage "NSI Linked ListPlus";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('caption', Answer(P.Caption() <> ''));
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('caption', 'true');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_GetFilter_PartValue()
    // CLAIM: On a ListPlus host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a read of the host filter stores nothing; the read of a part field then saves the edit.
    var
        P: TestPage "NSI Linked ListPlus";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('filter', '<' + P.Filter.GetFilter("No.") + '>');
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('filter', '<>');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_ErrorCount_PartValue()
    // CLAIM: On a ListPlus host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a host ValidationErrorCount stores nothing; the read of a part field then saves the edit.
    var
        P: TestPage "NSI Linked ListPlus";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('errors', Format(P.ValidationErrorCount()));
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('errors', '0');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_Activate_PartValue()
    // CLAIM: On a ListPlus host with a SubPageLink part, after OpenNew + New() and SetValue of Name: Activate of Code2 stores nothing; the read of a part field then saves the edit.
    var
        P: TestPage "NSI Linked ListPlus";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Code2.Activate();
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_NameAgain_PartValue()
    // CLAIM: On a ListPlus host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a second SetValue of Name stores nothing; the read of a part field then saves the edit.
    var
        P: TestPage "NSI Linked ListPlus";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Name.SetValue('N2');
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N2//0;]');
        Observer.Expect('read_rows', '1|/N2//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N2//0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_Code2Typed_PartValue()
    // CLAIM: On a ListPlus host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a SetValue of Code2 stores nothing; the read of a part field then saves the edit.
    var
        P: TestPage "NSI Linked ListPlus";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Code2.SetValue('C1');
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1/C1/0;]');
        Observer.Expect('read_rows', '1|/N1/C1/0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1/C1/0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_Code2Value_PartValue()
    // CLAIM: On a ListPlus host with a SubPageLink part, after OpenNew + New() and SetValue of Name: an assignment to Code2.Value stores nothing; the read of a part field then saves the edit.
    var
        P: TestPage "NSI Linked ListPlus";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Code2.Value := 'C1';
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1/C1/0;]');
        Observer.Expect('read_rows', '1|/N1/C1/0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1/C1/0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenEdit_Empty_New_PartValue()
    // CLAIM: On a ListPlus host with a SubPageLink part, after OpenEdit on an empty table + New() and SetValue of Name: a read of a part field saves the edit; Close saves nothing.
    var
        P: TestPage "NSI Linked ListPlus";
    begin
        Initialize();
        P.OpenEdit();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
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
    procedure Card_Linked_OpenNew_New_AssertEquals_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a host AssertEquals stores nothing; the read of a part field then saves the edit.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Name.AssertEquals('N1');
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_Caption_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a read of the host Caption stores nothing; the read of a part field then saves the edit.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('caption', Answer(P.Caption() <> ''));
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('caption', 'true');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_GetFilter_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a read of the host filter stores nothing; the read of a part field then saves the edit.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('filter', '<' + P.Filter.GetFilter("No.") + '>');
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('filter', '<>');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_ErrorCount_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a host ValidationErrorCount stores nothing; the read of a part field then saves the edit.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('errors', Format(P.ValidationErrorCount()));
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('errors', '0');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_Activate_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name: Activate of Code2 stores nothing; the read of a part field then saves the edit.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Code2.Activate();
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_NameAgain_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a second SetValue of Name stores nothing; the read of a part field then saves the edit.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Name.SetValue('N2');
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N2//0;]');
        Observer.Expect('read_rows', '1|/N2//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N2//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_Code2Typed_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a SetValue of Code2 stores nothing; the read of a part field then saves the edit.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Code2.SetValue('C1');
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1/C1/0;]');
        Observer.Expect('read_rows', '1|/N1/C1/0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1/C1/0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_Code2Value_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name: an assignment to Code2.Value stores nothing; the read of a part field then saves the edit.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Code2.Value := 'C1';
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1/C1/0;]');
        Observer.Expect('read_rows', '1|/N1/C1/0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1/C1/0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenEdit_Empty_New_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenEdit on an empty table + New() and SetValue of Name: a read of a part field saves the edit; Close saves nothing.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenEdit();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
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
    procedure Document_Linked_OpenNew_New_AssertEquals_PartValue()
    // CLAIM: On a Document host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a host AssertEquals stores nothing; the read of a part field then saves the edit.
    var
        P: TestPage "NSI Linked Document";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Name.AssertEquals('N1');
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_Caption_PartValue()
    // CLAIM: On a Document host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a read of the host Caption stores nothing; the read of a part field then saves the edit.
    var
        P: TestPage "NSI Linked Document";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('caption', Answer(P.Caption() <> ''));
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('caption', 'true');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_GetFilter_PartValue()
    // CLAIM: On a Document host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a read of the host filter stores nothing; the read of a part field then saves the edit.
    var
        P: TestPage "NSI Linked Document";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('filter', '<' + P.Filter.GetFilter("No.") + '>');
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('filter', '<>');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_ErrorCount_PartValue()
    // CLAIM: On a Document host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a host ValidationErrorCount stores nothing; the read of a part field then saves the edit.
    var
        P: TestPage "NSI Linked Document";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('errors', Format(P.ValidationErrorCount()));
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('errors', '0');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_Activate_PartValue()
    // CLAIM: On a Document host with a SubPageLink part, after OpenNew + New() and SetValue of Name: Activate of Code2 stores nothing; the read of a part field then saves the edit.
    var
        P: TestPage "NSI Linked Document";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Code2.Activate();
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_NameAgain_PartValue()
    // CLAIM: On a Document host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a second SetValue of Name stores nothing; the read of a part field then saves the edit.
    var
        P: TestPage "NSI Linked Document";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Name.SetValue('N2');
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N2//0;]');
        Observer.Expect('read_rows', '1|/N2//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N2//0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_Code2Typed_PartValue()
    // CLAIM: On a Document host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a SetValue of Code2 stores nothing; the read of a part field then saves the edit.
    var
        P: TestPage "NSI Linked Document";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Code2.SetValue('C1');
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1/C1/0;]');
        Observer.Expect('read_rows', '1|/N1/C1/0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1/C1/0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_Code2Value_PartValue()
    // CLAIM: On a Document host with a SubPageLink part, after OpenNew + New() and SetValue of Name: an assignment to Code2.Value stores nothing; the read of a part field then saves the edit.
    var
        P: TestPage "NSI Linked Document";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Code2.Value := 'C1';
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1/C1/0;]');
        Observer.Expect('read_rows', '1|/N1/C1/0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1/C1/0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenEdit_Empty_New_PartValue()
    // CLAIM: On a Document host with a SubPageLink part, after OpenEdit on an empty table + New() and SetValue of Name: a read of a part field saves the edit; Close saves nothing.
    var
        P: TestPage "NSI Linked Document";
    begin
        Initialize();
        P.OpenEdit();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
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
    procedure ListPlus_Linked_OpenNew_New_PageEditable_PartValue()
    // CLAIM: On a ListPlus host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a read of the host Editable(), then a read of a part field: the step stores nothing; the read of a part field then saves the edit, and Close runs no trigger.
    var
        P: TestPage "NSI Linked ListPlus";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('editable', Answer(P.Editable()));
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('editable', 'true');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_CurrentKey_PartValue()
    // CLAIM: On a ListPlus host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a read of the host filter CurrentKey, then a read of a part field: the step stores nothing; the read of a part field then saves the edit, and Close runs no trigger.
    var
        P: TestPage "NSI Linked ListPlus";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('current_key', '<' + P.Filter.CurrentKey() + '>');
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('current_key', '<No.>');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_Ascending_PartValue()
    // CLAIM: On a ListPlus host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a read of the host filter Ascending, then a read of a part field: the step stores nothing; the read of a part field then saves the edit, and Close runs no trigger.
    var
        P: TestPage "NSI Linked ListPlus";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('ascending', Answer(P.Filter.Ascending()));
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('ascending', 'true');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_ValidationError_PartValue()
    // CLAIM: On a ListPlus host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a host GetValidationError, then a read of a part field: the step stores nothing; the read of a part field then saves the edit, and Close runs no trigger.
    var
        P: TestPage "NSI Linked ListPlus";
        ErrorText: Text;
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        if TryValidationErrorListPlus(P, ErrorText) then
            Observer.Observe('validation_error', '<' + ErrorText + '>')
        else
            Observer.ObserveError('validation_error');
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('validation_error', '<>');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_FieldCaption_PartValue()
    // CLAIM: On a ListPlus host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a read of the Caption of Name, then a read of a part field: the step stores nothing; the read of a part field then saves the edit, and Close runs no trigger.
    var
        P: TestPage "NSI Linked ListPlus";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('field_caption', '<' + P.Name.Caption() + '>');
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('field_caption', '<Name>');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_FieldVisible_PartValue()
    // CLAIM: On a ListPlus host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a read of the Visible() of Name, then a read of a part field: the step stores nothing; the read of a part field then saves the edit, and Close runs no trigger.
    var
        P: TestPage "NSI Linked ListPlus";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('field_visible', Answer(P.Name.Visible()));
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('field_visible', 'true');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_FieldEditable_PartValue()
    // CLAIM: On a ListPlus host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a read of the Editable() of Name, then a read of a part field: the step stores nothing; the read of a part field then saves the edit, and Close runs no trigger.
    var
        P: TestPage "NSI Linked ListPlus";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('field_editable', Answer(P.Name.Editable()));
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('field_editable', 'true');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_KeyAssertEquals_PartValue()
    // CLAIM: On a ListPlus host with a SubPageLink part, after OpenNew + New() and SetValue of Name: an AssertEquals on the key field, then a read of a part field: the step stores nothing; the read of a part field then saves the edit, and Close runs no trigger.
    var
        P: TestPage "NSI Linked ListPlus";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P."No.".AssertEquals('');
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_NameBlank_PartValue()
    // CLAIM: On a ListPlus host with a SubPageLink part, after OpenNew + New() and SetValue of Name: SetValue of a blank Text to Name, then a read of a part field: the step stores nothing; the read of a part field then saves the blank name (OnModify runs), and Close runs no trigger.
    var
        P: TestPage "NSI Linked ListPlus";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Name.SetValue('');
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:///0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_Code2Blank_PartValue()
    // CLAIM: On a ListPlus host with a SubPageLink part, after OpenNew + New() and SetValue of Name: SetValue of a blank Code to the blank Code2, then a read of a part field: the step stores nothing; the read of a part field then saves the edit, and Close runs no trigger.
    var
        P: TestPage "NSI Linked ListPlus";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Code2.SetValue('');
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_Code2Cleared_PartValue()
    // CLAIM: On a ListPlus host with a SubPageLink part, after OpenNew + New() and SetValue of Name: SetValue of Code2 and then of a blank Code to it, then a read of a part field: the step stores nothing; the read of a part field then saves the edit, and Close runs no trigger.
    var
        P: TestPage "NSI Linked ListPlus";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Code2.SetValue('C1');
        P.Code2.SetValue('');
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_QtyZero_PartValue()
    // CLAIM: On a ListPlus host with a SubPageLink part, after OpenNew + New() and SetValue of Name: SetValue of zero to Qty, then a read of a part field: the step stores nothing; the read of a part field then saves the edit, and Close runs no trigger.
    var
        P: TestPage "NSI Linked ListPlus";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Qty.SetValue(0);
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_QtyRefusedCommitted_PartValue()
    // CLAIM: On a ListPlus host with a SubPageLink part, after OpenNew + New() and SetValue of Name: Commit() and a refused SetValue of a non-number to Qty, then a read of a part field: the SetValue fails; neither the read of a part field nor Close stores anything, and Name stays blank.
    var
        P: TestPage "NSI Linked ListPlus";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Commit();
        asserterror P.Qty.SetValue('abc');
        Observer.ObserveError('refused');
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('refused|text', 'Validation error for Field: Qty,  Message = ''Your entry of ''abc'' is not an acceptable value for ''Qty''. The value "abc" can''t be evaluated into type Integer.''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_NameTooLong_PartValue()
    // CLAIM: On a ListPlus host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a SetValue of a too long text to Name, then a read of a part field: the SetValue raises no error; neither the read of a part field nor Close stores anything.
    var
        P: TestPage "NSI Linked ListPlus";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Name.SetValue(PadStr('', 31, 'x'));
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Unlinked_OpenNew_New_PageEditable_PartValue()
    // CLAIM: On a ListPlus host with a part with no link in the content area, after OpenNew + New() and SetValue of Name: a read of the host Editable(), then a read of a part field: the step stores nothing; the read of a part field then saves the edit, and Close runs no trigger.
    var
        P: TestPage "NSI Unlinked ListPlus";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('editable', Answer(P.Editable()));
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('editable', 'true');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryValidationErrorListPlus(var P: TestPage "NSI Linked ListPlus"; var ErrorText: Text)
    begin
        ErrorText := P.GetValidationError();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_PageEditable_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a read of the host Editable(), then a read of a part field: the step stores nothing; the read of a part field then saves the edit, and Close runs no trigger.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('editable', Answer(P.Editable()));
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('editable', 'true');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_CurrentKey_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a read of the host filter CurrentKey, then a read of a part field: the step stores nothing; the read of a part field then saves the edit, and Close runs no trigger.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('current_key', '<' + P.Filter.CurrentKey() + '>');
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('current_key', '<No.>');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_Ascending_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a read of the host filter Ascending, then a read of a part field: the step stores nothing; the read of a part field then saves the edit, and Close runs no trigger.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('ascending', Answer(P.Filter.Ascending()));
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('ascending', 'true');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_ValidationError_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a host GetValidationError, then a read of a part field: the step stores nothing; the read of a part field then saves the edit, and Close runs no trigger.
    var
        P: TestPage "NSI Linked Card";
        ErrorText: Text;
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        if TryValidationErrorCard(P, ErrorText) then
            Observer.Observe('validation_error', '<' + ErrorText + '>')
        else
            Observer.ObserveError('validation_error');
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('validation_error', '<>');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_FieldCaption_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a read of the Caption of Name, then a read of a part field: the step stores nothing; the read of a part field then saves the edit, and Close runs no trigger.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('field_caption', '<' + P.Name.Caption() + '>');
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('field_caption', '<Name>');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_FieldVisible_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a read of the Visible() of Name, then a read of a part field: the step stores nothing; the read of a part field then saves the edit, and Close runs no trigger.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('field_visible', Answer(P.Name.Visible()));
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('field_visible', 'true');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_FieldEditable_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a read of the Editable() of Name, then a read of a part field: the step stores nothing; the read of a part field then saves the edit, and Close runs no trigger.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('field_editable', Answer(P.Name.Editable()));
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('field_editable', 'true');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_KeyAssertEquals_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name: an AssertEquals on the key field, then a read of a part field: the step stores nothing; the read of a part field then saves the edit, and Close runs no trigger.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P."No.".AssertEquals('');
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_NameBlank_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name: SetValue of a blank Text to Name, then a read of a part field: the step stores nothing; the read of a part field then saves the blank name (OnModify runs), and Close runs no trigger.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Name.SetValue('');
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:///0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_Code2Blank_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name: SetValue of a blank Code to the blank Code2, then a read of a part field: the step stores nothing; the read of a part field then saves the edit, and Close runs no trigger.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Code2.SetValue('');
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_Code2Cleared_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name: SetValue of Code2 and then of a blank Code to it, then a read of a part field: the step stores nothing; the read of a part field then saves the edit, and Close runs no trigger.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Code2.SetValue('C1');
        P.Code2.SetValue('');
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_QtyZero_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name: SetValue of zero to Qty, then a read of a part field: the step stores nothing; the read of a part field then saves the edit, and Close runs no trigger.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Qty.SetValue(0);
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_QtyRefusedCommitted_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name: Commit() and a refused SetValue of a non-number to Qty, then a read of a part field: the SetValue fails; neither the read of a part field nor Close stores anything, and Name stays blank.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Commit();
        asserterror P.Qty.SetValue('abc');
        Observer.ObserveError('refused');
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('refused|text', 'Validation error for Field: Qty,  Message = ''Your entry of ''abc'' is not an acceptable value for ''Qty''. The value "abc" can''t be evaluated into type Integer. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_NameTooLong_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a SetValue of a too long text to Name, then a read of a part field: the SetValue raises no error; neither the read of a part field nor Close stores anything.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Name.SetValue(PadStr('', 31, 'x'));
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Unlinked_OpenNew_New_PageEditable_PartValue()
    // CLAIM: On a Card host with a part with no link in the content area, after OpenNew + New() and SetValue of Name: a read of the host Editable(), then a read of a part field: the step stores nothing; the read of a part field then saves the edit, and Close runs no trigger.
    var
        P: TestPage "NSI Unlinked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('editable', Answer(P.Editable()));
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('editable', 'true');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryValidationErrorCard(var P: TestPage "NSI Linked Card"; var ErrorText: Text)
    begin
        ErrorText := P.GetValidationError();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_PageEditable_PartValue()
    // CLAIM: On a Document host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a read of the host Editable(), then a read of a part field: the step stores nothing; the read of a part field then saves the edit, and Close runs no trigger.
    var
        P: TestPage "NSI Linked Document";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('editable', Answer(P.Editable()));
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('editable', 'true');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_CurrentKey_PartValue()
    // CLAIM: On a Document host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a read of the host filter CurrentKey, then a read of a part field: the step stores nothing; the read of a part field then saves the edit, and Close runs no trigger.
    var
        P: TestPage "NSI Linked Document";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('current_key', '<' + P.Filter.CurrentKey() + '>');
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('current_key', '<No.>');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_Ascending_PartValue()
    // CLAIM: On a Document host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a read of the host filter Ascending, then a read of a part field: the step stores nothing; the read of a part field then saves the edit, and Close runs no trigger.
    var
        P: TestPage "NSI Linked Document";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('ascending', Answer(P.Filter.Ascending()));
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('ascending', 'true');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_ValidationError_PartValue()
    // CLAIM: On a Document host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a host GetValidationError, then a read of a part field: the step stores nothing; the read of a part field then saves the edit, and Close runs no trigger.
    var
        P: TestPage "NSI Linked Document";
        ErrorText: Text;
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        if TryValidationErrorDocument(P, ErrorText) then
            Observer.Observe('validation_error', '<' + ErrorText + '>')
        else
            Observer.ObserveError('validation_error');
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('validation_error', '<>');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_FieldCaption_PartValue()
    // CLAIM: On a Document host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a read of the Caption of Name, then a read of a part field: the step stores nothing; the read of a part field then saves the edit, and Close runs no trigger.
    var
        P: TestPage "NSI Linked Document";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('field_caption', '<' + P.Name.Caption() + '>');
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('field_caption', '<Name>');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_FieldVisible_PartValue()
    // CLAIM: On a Document host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a read of the Visible() of Name, then a read of a part field: the step stores nothing; the read of a part field then saves the edit, and Close runs no trigger.
    var
        P: TestPage "NSI Linked Document";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('field_visible', Answer(P.Name.Visible()));
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('field_visible', 'true');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_FieldEditable_PartValue()
    // CLAIM: On a Document host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a read of the Editable() of Name, then a read of a part field: the step stores nothing; the read of a part field then saves the edit, and Close runs no trigger.
    var
        P: TestPage "NSI Linked Document";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('field_editable', Answer(P.Name.Editable()));
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('field_editable', 'true');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_KeyAssertEquals_PartValue()
    // CLAIM: On a Document host with a SubPageLink part, after OpenNew + New() and SetValue of Name: an AssertEquals on the key field, then a read of a part field: the step stores nothing; the read of a part field then saves the edit, and Close runs no trigger.
    var
        P: TestPage "NSI Linked Document";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P."No.".AssertEquals('');
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_NameBlank_PartValue()
    // CLAIM: On a Document host with a SubPageLink part, after OpenNew + New() and SetValue of Name: SetValue of a blank Text to Name, then a read of a part field: the step stores nothing; the read of a part field then saves the blank name (OnModify runs), and Close runs no trigger.
    var
        P: TestPage "NSI Linked Document";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Name.SetValue('');
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:///0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_Code2Blank_PartValue()
    // CLAIM: On a Document host with a SubPageLink part, after OpenNew + New() and SetValue of Name: SetValue of a blank Code to the blank Code2, then a read of a part field: the step stores nothing; the read of a part field then saves the edit, and Close runs no trigger.
    var
        P: TestPage "NSI Linked Document";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Code2.SetValue('');
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_Code2Cleared_PartValue()
    // CLAIM: On a Document host with a SubPageLink part, after OpenNew + New() and SetValue of Name: SetValue of Code2 and then of a blank Code to it, then a read of a part field: the step stores nothing; the read of a part field then saves the edit, and Close runs no trigger.
    var
        P: TestPage "NSI Linked Document";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Code2.SetValue('C1');
        P.Code2.SetValue('');
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_QtyZero_PartValue()
    // CLAIM: On a Document host with a SubPageLink part, after OpenNew + New() and SetValue of Name: SetValue of zero to Qty, then a read of a part field: the step stores nothing; the read of a part field then saves the edit, and Close runs no trigger.
    var
        P: TestPage "NSI Linked Document";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Qty.SetValue(0);
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_QtyRefusedCommitted_PartValue()
    // CLAIM: On a Document host with a SubPageLink part, after OpenNew + New() and SetValue of Name: Commit() and a refused SetValue of a non-number to Qty, then a read of a part field: the SetValue fails; neither the read of a part field nor Close stores anything, and Name stays blank.
    var
        P: TestPage "NSI Linked Document";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Commit();
        asserterror P.Qty.SetValue('abc');
        Observer.ObserveError('refused');
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('refused|text', 'Validation error for Field: Qty,  Message = ''Your entry of ''abc'' is not an acceptable value for ''Qty''. The value "abc" can''t be evaluated into type Integer. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_NameTooLong_PartValue()
    // CLAIM: On a Document host with a SubPageLink part, after OpenNew + New() and SetValue of Name: a SetValue of a too long text to Name, then a read of a part field: the SetValue raises no error; neither the read of a part field nor Close stores anything.
    var
        P: TestPage "NSI Linked Document";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Name.SetValue(PadStr('', 31, 'x'));
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Unlinked_OpenNew_New_PageEditable_PartValue()
    // CLAIM: On a Document host with a part with no link in the content area, after OpenNew + New() and SetValue of Name: a read of the host Editable(), then a read of a part field: the step stores nothing; the read of a part field then saves the edit, and Close runs no trigger.
    var
        P: TestPage "NSI Unlinked Document";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('editable', Answer(P.Editable()));
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('editable', 'true');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryValidationErrorDocument(var P: TestPage "NSI Linked Document"; var ErrorText: Text)
    begin
        ErrorText := P.GetValidationError();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_PartAsInteger_SavesEdit()
    // CLAIM: On a ListPlus host with a SubPageLink part, after OpenNew + New(): Name.SetValue of N1, then directly AsInteger() of the part field "Line No.". The read saves the edit (OnModify with Name N1) and reads 0; Close stores nothing more.
    var
        P: TestPage "NSI Linked ListPlus";
    begin
        Observer.Discard();
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', '<' + Format(P.Lines."Line No.".AsInteger()) + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', '<0>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_PartAsInteger_SavesEdit()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New(): Name.SetValue of N1, then directly AsInteger() of the part field "Line No.". The read saves the edit (OnModify with Name N1) and reads 0; Close stores nothing more.
    var
        P: TestPage "NSI Linked Card";
    begin
        Observer.Discard();
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', '<' + Format(P.Lines."Line No.".AsInteger()) + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', '<0>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_PartAsInteger_SavesEdit()
    // CLAIM: On a Document host with a SubPageLink part, after OpenNew + New(): Name.SetValue of N1, then directly AsInteger() of the part field "Line No.". The read saves the edit (OnModify with Name N1) and reads 0; Close stores nothing more.
    var
        P: TestPage "NSI Linked Document";
    begin
        Observer.Discard();
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('read', '<' + Format(P.Lines."Line No.".AsInteger()) + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('read', '<0>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_PageEditable_PartAsInteger_SavesEdit()
    // CLAIM: On a ListPlus host with a SubPageLink part, after OpenNew + New(): Name.SetValue of N1, then a read of the host Editable(), then AsInteger() of the part field "Line No.". Editable() stores nothing; the read then saves the edit (OnModify with Name N1) and reads 0.
    var
        P: TestPage "NSI Linked ListPlus";
    begin
        Observer.Discard();
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('editable', Answer(P.Editable()));
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + Format(P.Lines."Line No.".AsInteger()) + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('editable', 'true');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<0>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_PageEditable_PartAsInteger_SavesEdit()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New(): Name.SetValue of N1, then a read of the host Editable(), then AsInteger() of the part field "Line No.". Editable() stores nothing; the read then saves the edit (OnModify with Name N1) and reads 0.
    var
        P: TestPage "NSI Linked Card";
    begin
        Observer.Discard();
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('editable', Answer(P.Editable()));
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + Format(P.Lines."Line No.".AsInteger()) + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('editable', 'true');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<0>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_PageEditable_PartAsInteger_SavesEdit()
    // CLAIM: On a Document host with a SubPageLink part, after OpenNew + New(): Name.SetValue of N1, then a read of the host Editable(), then AsInteger() of the part field "Line No.". Editable() stores nothing; the read then saves the edit (OnModify with Name N1) and reads 0.
    var
        P: TestPage "NSI Linked Document";
    begin
        Observer.Discard();
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('editable', Answer(P.Editable()));
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + Format(P.Lines."Line No.".AsInteger()) + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('editable', 'true');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<0>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_Code2FirstBlanked_PartValue_SavesBlankRow()
    // CLAIM: On a ListPlus host with a SubPageLink part, after OpenNew + New(): Code2.SetValue of C1 as the first SetValue, then Code2.SetValue of '', then Value() of a part field. Blanking stores nothing; the read saves the row (OnModify) with Code2 blank and reads blank.
    var
        P: TestPage "NSI Linked ListPlus";
    begin
        Observer.Discard();
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Code2.SetValue('C1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Code2.SetValue('');
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:///0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_Code2FirstBlanked_PartValue_SavesBlankRow()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New(): Code2.SetValue of C1 as the first SetValue, then Code2.SetValue of '', then Value() of a part field. Blanking stores nothing; the read saves the row (OnModify) with Code2 blank and reads blank.
    var
        P: TestPage "NSI Linked Card";
    begin
        Observer.Discard();
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Code2.SetValue('C1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Code2.SetValue('');
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:///0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_Code2FirstBlanked_PartValue_SavesBlankRow()
    // CLAIM: On a Document host with a SubPageLink part, after OpenNew + New(): Code2.SetValue of C1 as the first SetValue, then Code2.SetValue of '', then Value() of a part field. Blanking stores nothing; the read saves the row (OnModify) with Code2 blank and reads blank.
    var
        P: TestPage "NSI Linked Document";
    begin
        Observer.Discard();
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Code2.SetValue('C1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Code2.SetValue('');
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:///0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_OpenNew_New_QtyFirstZeroed_PartValue_SavesBlankRow()
    // CLAIM: On a ListPlus host with a SubPageLink part, after OpenNew + New(): Qty.SetValue of 1 as the first SetValue, then Qty.SetValue of 0, then Value() of a part field. Zeroing stores nothing; the read saves the row (OnModify) with Qty 0 and reads blank.
    var
        P: TestPage "NSI Linked ListPlus";
    begin
        Observer.Discard();
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Qty.SetValue(1);
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Qty.SetValue(0);
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:///0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_OpenNew_New_QtyFirstZeroed_PartValue_SavesBlankRow()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New(): Qty.SetValue of 1 as the first SetValue, then Qty.SetValue of 0, then Value() of a part field. Zeroing stores nothing; the read saves the row (OnModify) with Qty 0 and reads blank.
    var
        P: TestPage "NSI Linked Card";
    begin
        Observer.Discard();
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Qty.SetValue(1);
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Qty.SetValue(0);
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:///0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_OpenNew_New_QtyFirstZeroed_PartValue_SavesBlankRow()
    // CLAIM: On a Document host with a SubPageLink part, after OpenNew + New(): Qty.SetValue of 1 as the first SetValue, then Qty.SetValue of 0, then Value() of a part field. Zeroing stores nothing; the read saves the row (OnModify) with Qty 0 and reads blank.
    var
        P: TestPage "NSI Linked Document";
    begin
        Observer.Discard();
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open_rows', Rows());
        P.Qty.SetValue(1);
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Qty.SetValue(0);
        Observer.Observe('between_log', Log.Take());
        Observer.Observe('between_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('open_rows', '0');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('between_log', '[]');
        Observer.Expect('between_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:///0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_New_PEditable_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name, then P.Editable(): the call saves nothing, and the part read saves the edit.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('call', Format(P.Editable()));
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('call_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '[]');
        Observer.Expect('call_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_New_PGetValErr_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name, then P.GetValidationError(): the call saves nothing, and the part read saves the edit.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('call', Format(P.GetValidationError()));
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('call_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('call', '');
        Observer.Expect('call_log', '[]');
        Observer.Expect('call_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_New_PExpand_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name, then P.Expand(true): the call saves nothing, and the part read saves the edit.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Expand(true);
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('call_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('call_log', '[]');
        Observer.Expect('call_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_New_PLast_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name, then P.Last(): the call saves nothing, and the part read saves the edit.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('call', Format(P.Last()));
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('call_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('call', 'No');
        Observer.Expect('call_log', '[]');
        Observer.Expect('call_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_New_FCurrentKey_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name, then P.Filter.CurrentKey(): the call saves nothing, and the part read saves the edit.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('call', Format(P.Filter.CurrentKey()));
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('call_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('call', 'No.');
        Observer.Expect('call_log', '[]');
        Observer.Expect('call_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_New_FAscending_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name, then P.Filter.Ascending(): the call saves nothing, and the part read saves the edit.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('call', Format(P.Filter.Ascending()));
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('call_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '[]');
        Observer.Expect('call_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_New_CKeyAssertEquals_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name, then P."No.".AssertEquals(''): the call saves nothing, and the part read saves the edit.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P."No.".AssertEquals('');
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('call_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('call_log', '[]');
        Observer.Expect('call_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_New_CTypedEditable_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name, then P.Name.Editable(): the call saves nothing, and the part read saves the edit.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('call', Format(P.Name.Editable()));
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('call_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '[]');
        Observer.Expect('call_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_New_CTypedVisible_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name, then P.Name.Visible(): the call saves nothing, and the part read saves the edit.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('call', Format(P.Name.Visible()));
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('call_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '[]');
        Observer.Expect('call_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_New_CTypedLookup_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name, then P.Name.Lookup(): the call saves nothing, and the part read saves the edit.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Name.Lookup();
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('call_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('call_log', '[]');
        Observer.Expect('call_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_New_COtherValue_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name, then P.Code2.Value(): the call saves nothing, and the part read saves the edit.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('call', Format(P.Code2.Value()));
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('call_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('call', '');
        Observer.Expect('call_log', '[]');
        Observer.Expect('call_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_New_CQtyAsInteger_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name, then P.Qty.AsInteger(): the call saves nothing, and the part read saves the edit.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('call', Format(P.Qty.AsInteger()));
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('call_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('call', '0');
        Observer.Expect('call_log', '[]');
        Observer.Expect('call_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_New_PFirst_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name, then P.First(): the call itself saves the edit, so the part read finds nothing to save.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('call', Format(P.First()));
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('call_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('call_rows', '1|/N1//0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_New_PNext_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name, then P.Next(): the call itself saves the edit, so the part read finds nothing to save.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('call', Format(P.Next()));
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('call_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('call', 'No');
        Observer.Expect('call_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('call_rows', '1|/N1//0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_New_PPrevious_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name, then P.Previous(): the call itself saves the edit, so the part read finds nothing to save.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('call', Format(P.Previous()));
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('call_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('call', 'No');
        Observer.Expect('call_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('call_rows', '1|/N1//0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_New_PGoToKeyMissing_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name, then P.GoToKey('ZZ'): the call itself saves the edit, so the part read finds nothing to save.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('call', Format(P.GoToKey('ZZ')));
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('call_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('call', 'No');
        Observer.Expect('call_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('call_rows', '1|/N1//0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_New_PFindFirst_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name, then P.FindFirstField(P.Name, 'N1'): the call itself saves the edit, so the part read finds nothing to save.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('call', Format(P.FindFirstField(P.Name, 'N1')));
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('call_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('call_rows', '1|/N1//0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_New_FSetFilter_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name, then P.Filter.SetFilter("No.", ''): the call itself saves the edit, so the part read finds nothing to save.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Filter.SetFilter("No.", '');
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('call_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('call_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('call_rows', '1|/N1//0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_New_FSetAscending_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name, then P.Filter.Ascending(false): the call itself saves the edit, so the part read finds nothing to save.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Filter.Ascending(false);
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('call_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('call_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('call_rows', '1|/N1//0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_New_LEditable_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name, then P.Lines.Editable(): the call itself saves the edit, so the part read finds nothing to save.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('call', Format(P.Lines.Editable()));
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('call_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('call_rows', '1|/N1//0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_New_LCaption_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name, then P.Lines.Caption(): the call itself saves the edit, so the part read finds nothing to save.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('call', Format(P.Lines.Caption()));
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('call_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('call', 'NSI Lines');
        Observer.Expect('call_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('call_rows', '1|/N1//0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_New_LNoteVisible_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name, then P.Lines.Note.Visible(): the call itself saves the edit, so the part read finds nothing to save.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('call', Format(P.Lines.Note.Visible()));
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('call_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('call_rows', '1|/N1//0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_New_WNameBlank_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name, then P.Name.SetValue(''): the read saves the blank value.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Name.SetValue('');
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('call_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('call_log', '[]');
        Observer.Expect('call_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:///0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_New_WCodeBlank_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name, then P.Code2.SetValue(''): the call saves nothing, and the part read saves the edit.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Code2.SetValue('');
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('call_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('call_log', '[]');
        Observer.Expect('call_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_New_WIntZero_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name, then P.Qty.SetValue(0): the call saves nothing, and the part read saves the edit.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Qty.SetValue(0);
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('call_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('call_log', '[]');
        Observer.Expect('call_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_New_WNameValueBlank_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name, then P.Name.Value := '': the read saves the blank value.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Name.Value := '';
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('call_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('call_log', '[]');
        Observer.Expect('call_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:///0;]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_New_WTooLong_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name, then P.Code2.SetValue('ABCDEFGHIJKLMNOPQRSTU'): the refused value stops every save: the part read and Close save nothing.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Code2.SetValue('ABCDEFGHIJKLMNOPQRSTU');
        Observer.Observe('val', P.Code2.Value());
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('call_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('val', 'ABCDEFGHIJKLMNOPQRSTU');
        Observer.Expect('call_log', '[]');
        Observer.Expect('call_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_New_WTypedTooLong_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name, then P.Name.SetValue(PadStr('', 31, 'A'): the refused value stops every save: the part read and Close save nothing.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        P.Name.SetValue(PadStr('', 31, 'A'));
        Observer.Observe('val', P.Name.Value());
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('call_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('val', 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA');
        Observer.Expect('call_log', '[]');
        Observer.Expect('call_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_New_XWrongTypeCommitted_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name, then P.Qty.SetValue('abc'): the refused value stops every save: the part read and Close save nothing.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Commit();
        asserterror P.Qty.SetValue('abc');
        Observer.Observe('err', CopyStr(GetLastErrorText(), 1, 30));
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('call_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('err', 'Validation error for Field: Qty,  Message = ''Your entry of ''');
        Observer.Expect('call_log', '[]');
        Observer.Expect('call_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|///0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Linked_New_ECTypedDrillDown_PartValue()
    // CLAIM: On a Card host with a SubPageLink part, after OpenNew + New() and SetValue of Name, then P.Name.Drilldown(): the call raises, and the part read still saves the edit.
    var
        P: TestPage "NSI Linked Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Commit();
        asserterror P.Name.Drilldown();
        Observer.Observe('err', CopyStr(GetLastErrorText(), 1, 30));
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('call_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('err', 'The NavDrilldownAction method is not sup');
        Observer.Expect('call_log', '[]');
        Observer.Expect('call_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_New_PEditable_PartValue()
    // CLAIM: On a Document host with a SubPageLink part, after OpenNew + New() and SetValue of Name, then P.Editable(): the call saves nothing, and the part read saves the edit.
    var
        P: TestPage "NSI Linked Document";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('call', Format(P.Editable()));
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('call_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '[]');
        Observer.Expect('call_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_New_PFirst_PartValue()
    // CLAIM: On a Document host with a SubPageLink part, after OpenNew + New() and SetValue of Name, then P.First(): the call itself saves the edit, so the part read finds nothing to save.
    var
        P: TestPage "NSI Linked Document";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('call', Format(P.First()));
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('call_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('call_rows', '1|/N1//0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Linked_New_LEditable_PartValue()
    // CLAIM: On a Document host with a SubPageLink part, after OpenNew + New() and SetValue of Name, then P.Lines.Editable(): the call itself saves the edit, so the part read finds nothing to save.
    var
        P: TestPage "NSI Linked Document";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('call', Format(P.Lines.Editable()));
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('call_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('call_rows', '1|/N1//0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_New_PEditable_PartValue()
    // CLAIM: On a ListPlus host with a SubPageLink part, after OpenNew + New() and SetValue of Name, then P.Editable(): the call saves nothing, and the part read saves the edit.
    var
        P: TestPage "NSI Linked ListPlus";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('call', Format(P.Editable()));
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('call_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '[]');
        Observer.Expect('call_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_New_PFirst_PartValue()
    // CLAIM: On a ListPlus host with a SubPageLink part, after OpenNew + New() and SetValue of Name, then P.First(): the call itself saves the edit, so the part read finds nothing to save.
    var
        P: TestPage "NSI Linked ListPlus";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('call', Format(P.First()));
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('call_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('call_rows', '1|/N1//0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Linked_New_LEditable_PartValue()
    // CLAIM: On a ListPlus host with a SubPageLink part, after OpenNew + New() and SetValue of Name, then P.Lines.Editable(): the call itself saves the edit, so the part read finds nothing to save.
    var
        P: TestPage "NSI Linked ListPlus";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('call', Format(P.Lines.Editable()));
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('call_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('call_rows', '1|/N1//0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NoLink_New_PEditable_PartValue()
    // CLAIM: On a Card host with a content part without a link, after OpenNew + New() and SetValue of Name, then P.Editable(): the call saves nothing, and the part read saves the edit.
    var
        P: TestPage "NSI NoLink Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('call', Format(P.Editable()));
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('call_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '[]');
        Observer.Expect('call_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NoLink_New_PFirst_PartValue()
    // CLAIM: On a Card host with a content part without a link, after OpenNew + New() and SetValue of Name, then P.First(): the call itself saves the edit, so the part read finds nothing to save.
    var
        P: TestPage "NSI NoLink Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('call', Format(P.First()));
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('call_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('call_rows', '1|/N1//0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NoLink_New_LEditable_PartValue()
    // CLAIM: On a Card host with a content part without a link, after OpenNew + New() and SetValue of Name, then P.Lines.Editable(): the call itself saves the edit, so the part read finds nothing to save.
    var
        P: TestPage "NSI NoLink Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('call', Format(P.Lines.Editable()));
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('call_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('call_rows', '1|/N1//0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_FactBox_New_PEditable_PartValue()
    // CLAIM: On a Card host with a FactBox part without a link, after OpenNew + New() and SetValue of Name, then P.Editable(): the call and the part read save nothing, and Close saves the edit.
    var
        P: TestPage "NSI FactBox Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('call', Format(P.Editable()));
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('call_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '[]');
        Observer.Expect('call_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_FactBox_New_LEditable_PartValue()
    // CLAIM: On a Card host with a FactBox part without a link, after OpenNew + New() and SetValue of Name, then P.Lines.Editable(): a call on the FactBox part saves nothing, and Close saves the edit.
    var
        P: TestPage "NSI FactBox Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('call', Format(P.Lines.Editable()));
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('call_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('call', 'No');
        Observer.Expect('call_log', '[]');
        Observer.Expect('call_rows', '1|///0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|///0');
        Observer.Expect('close_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;

    [Test]
    procedure Card_FactBox_New_PFirst_PartValue()
    // CLAIM: On a Card host with a FactBox part without a link, after OpenNew + New() and SetValue of Name, then P.First(): the call itself saves the edit.
    var
        P: TestPage "NSI FactBox Card";
    begin
        Initialize();
        P.OpenNew();
        P.New();
        Observer.Observe('open', Log.Take());
        P.Name.SetValue('N1');
        Observer.Observe('typed_log', Log.Take());
        Observer.Observe('typed_rows', Rows());
        Observer.Observe('call', Format(P.First()));
        Observer.Observe('call_log', Log.Take());
        Observer.Observe('call_rows', Rows());
        Observer.Observe('read', '<' + P.Lines.Note.Value() + '>');
        Observer.Observe('read_log', Log.Take());
        Observer.Observe('read_rows', Rows());
        P.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Observe('close_rows', Rows());
        Observer.Expect('open', '[]');
        Observer.Expect('typed_log', '[H.OnInsert:///0;]');
        Observer.Expect('typed_rows', '1|///0');
        Observer.Expect('call', 'Yes');
        Observer.Expect('call_log', '[H.OnModify:/N1//0;]');
        Observer.Expect('call_rows', '1|/N1//0');
        Observer.Expect('read', '<>');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|/N1//0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/N1//0');
        Observer.Verify();
    end;
}
