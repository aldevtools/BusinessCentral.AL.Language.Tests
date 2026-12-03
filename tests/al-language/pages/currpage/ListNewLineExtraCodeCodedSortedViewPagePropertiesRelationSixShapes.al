// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/properties/devenv-tablerelation-property
// Scope: in-scope
// local object: List pages with page code and three CardPart FactBoxes whose third enqueues a page background task, whose
//   table field's OnValidate inserts the page's new line, with a sorted SourceTableView and page and control properties, and
//   whose Value control's TableRelation, over a table field with an OnValidate of its own, has field and const conditions,
//   are what is under test
// Fixtures used: own tables, pages and codeunits 65600 to 65708, test codeunit 65709
// Probe (al-runner issue 10022, review of al-runner pull request 10037): the objects of
//   ListNewLineExtraCodeCodedSortedViewPagePropertiesRelationSix.al (pull request 1845, prefix LT NU7 here), line for line,
//   with the Bin No. field of ListNewLineExtraCodeCodedLaterRelationSixConditions.al (pull request 1722, :52 and :130) added to
//   the line and choice tables, and copies of 1845's page (:296) that change one fact each, as the comment above each page
//   says:
//   - Condition counts: the page with the TableRelation of each other page of 1722: no where part (:739), one field and one
//     const condition (:881), two field (:1023), two field and two const (:1165), two field and three const (:597), three field
//     and one const (:455), four field and three const (:1307). Each runs 1845's six value classes: no choice row (:458), the
//     line's row (:472), the line's row inactive (:488), another line's row (:503), the line's row in another case (:519), a
//     row that starts with the typed value (:535); and the line's row in another slot (:551) where the relation has the Slot
//     No. field condition, and the line's row blocked (:567) where it has the Blocked const condition. Each choice row matches
//     every condition of 1845's relation unless its class says otherwise, as in 1845; on a page without that condition, the
//     row is one the relation holds.
//   - Page shapes: 36 pages with 1845's three field and three const conditions and one other fact added or changed: a style,
//     an action group, a promoted action, an array element control, captions, a read-only Rec field, a third control with code,
//     the Value control in the last slot, a ninth field, a compared Editable, a ToolTip, an Integer field, an action without
//     code, a field without ApplicationArea, other variable types, and FactBox pages with one fact changed. Each runs 1845's
//     cell :472 (the line's row).
//   The readings and the expected values are those of 1845. Business Central's readings differ on eight shapes, which the
//   expected values hold: an Integer Status control shows 0, an unset array element shows nothing, a Code variable shows its
//   value in capitals, Kind bound to Note shows Resolved, Checked bound to Value shows V; and the FactBox shows Info's name in
//   Note, the Integer Sort No. in Mark, or nothing over the other table. A FactBox field without ApplicationArea on a part
//   page without one shows like the others when the session has no application area set, as on the corpus legs; a session with
//   application areas set (a BC OnPrem w1 container with its demo company) answers instead that the field is not found on the
//   page. Measured on a local BC 29.1 OnPrem w1 container (29.1.57326.57497, 3 runs of 3; the FactBox field shape with the
//   session's application areas cleared first) and on the legs of the corpus CI with bc-linux.
// Not measured: two of these facts on one page; the page shapes with a condition count other than three field and three const;
//   no cell for the FactBox field without ApplicationArea in a session with application areas set; the counts and shapes on the
//   sorted page without the page properties, or with the page properties and no sorted view; a filter condition, a field
//   condition to a field of another type, a Code field, more than four field or three const conditions.
// BC versions: 27, 28, 29
table 65600 "LT NU7 Line"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Group Code"; Code[10]) { }
        field(2; "Entry No."; Integer) { AutoIncrement = true; }
        field(3; Name; Text[30])
        {
            trigger OnValidate()
            begin
                if "Entry No." = 0 then
                    Insert(true);
                CopyDefaults();
            end;
        }
        field(4; Note; Text[30]) { }
        field(5; Mark; Text[30]) { }
        field(6; Value; Text[30])
        {
            trigger OnValidate()
            begin
                Shown := '';
                Checked := 'Checked';
            end;
        }
        field(7; Shown; Text[30]) { }
        field(8; Status; Text[10]) { }
        // Written only by the OnValidate of Value.
        field(9; Checked; Text[10]) { }
        field(10; "Sort No."; Integer) { }
        field(11; "Slot No."; Integer) { }
        field(12; "Bin No."; Integer) { }
    }

    keys
    {
        key(PK; "Group Code", "Entry No.") { Clustered = true; }
        key(BySort; "Group Code", "Sort No.") { }
    }

    // Numbers a new line after the last line of its group.
    trigger OnInsert()
    var
        Last: Record "LT NU7 Line";
    begin
        Last.SetCurrentKey("Sort No.");
        Last.SetRange("Group Code", "Group Code");
        if Last.FindLast() then
            "Sort No." := Last."Sort No." + 10;
    end;

    // Sets the field that shows the value, as the page's Value control asks.
    procedure ApplyValue()
    begin
        Shown := 'Value ' + Value;
    end;

    // Writes the default detail rows of the line into another table.
    local procedure CopyDefaults()
    var
        Detail: Record "LT NU7 Detail";
        Index: Integer;
    begin
        for Index := 1 to 2 do begin
            Detail.Init();
            Detail."Entry No." := 0;
            Detail."Line Entry No." := "Entry No.";
            Detail.Text := Name + Format(Index);
            Detail.Insert();
        end;
    end;
}

table 65601 "LT NU7 Detail"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; "Line Entry No."; Integer) { }
        field(3; Text; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

table 65602 "LT NU7 Stamp"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; "Line Entry No."; Integer) { }
        field(3; Text; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

// The values a line may choose from; the page's Value control looks them up. Each cell but the no-row cells adds one row.
table 65603 "LT NU7 Choice"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Group Code"; Code[10]) { }
        field(2; "Line Entry No."; Integer) { }
        field(3; Value; Text[30]) { }
        field(4; Active; Boolean) { }
        field(5; "Slot No."; Integer) { }
        field(6; Blocked; Boolean) { }
        field(7; "Choice Type"; Option) { OptionMembers = Free,Listed; }
        field(8; "Bin No."; Integer) { }
    }

    keys
    {
        key(PK; "Group Code", "Line Entry No.", Value) { Clustered = true; }
    }
}

// Marks a line as applied, through the record it is given.
codeunit 65604 "LT NU7 Applier"
{
    procedure Apply(var Line: Record "LT NU7 Line")
    begin
        Line.Status := 'Applied';
        Line.Modify();
    end;
}

// Writes a stamp row for the line into another table.
codeunit 65605 "LT NU7 Stamper"
{
    procedure Stamp(Line: Record "LT NU7 Line")
    var
        Stamp: Record "LT NU7 Stamp";
    begin
        Stamp.Init();
        Stamp."Line Entry No." := Line."Entry No.";
        Stamp.Text := Line.Shown;
        Stamp.Insert();
    end;
}

// FactBox 1: shows the line's fields and a variable its OnAfterGetRecord sets.
page 65606 "LT NU7 Info"
{
    PageType = CardPart;
    SourceTable = "LT NU7 Line";

    layout
    {
        area(Content)
        {
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Mark; Rec.Mark) { ApplicationArea = All; }
            field(Info; Info) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Info := Rec.Name;
    end;

    var
        Info: Text;
}

// FactBox 2: a field and an action.
page 65607 "LT NU7 Picture"
{
    PageType = CardPart;
    SourceTable = "LT NU7 Line";

    layout
    {
        area(Content)
        {
            field(Value; Rec.Value) { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ClearValue)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Value := '';
                    Rec.Modify();
                end;
            }
        }
    }
}

// FactBox 3: counts the line's detail rows in a page background task.
page 65608 "LT NU7 Usage"
{
    PageType = CardPart;
    SourceTable = "LT NU7 Line";

    layout
    {
        area(Content)
        {
            field(Usage; Usage) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Parameters: Dictionary of [Text, Text];
    begin
        Usage := '';
        if Rec."Entry No." = 0 then
            exit;
        Parameters.Add('Entry', Format(Rec."Entry No."));
        CurrPage.EnqueueBackgroundTask(TaskId, Codeunit::"LT NU7 Usage Task", Parameters);
    end;

    trigger OnPageBackgroundTaskCompleted(CompletedTaskId: Integer; Results: Dictionary of [Text, Text])
    begin
        if CompletedTaskId = TaskId then
            Usage := Results.Get('Count');
    end;

    // Clears the count, which the next refresh recomputes.
    procedure ClearUsage()
    begin
        Usage := '';
    end;

    var
        TaskId: Integer;
        Usage: Text;
}

codeunit 65609 "LT NU7 Usage Task"
{
    trigger OnRun()
    var
        Detail: Record "LT NU7 Detail";
        EntryNo: Integer;
        Results: Dictionary of [Text, Text];
    begin
        Evaluate(EntryNo, Page.GetBackgroundParameters().Get('Entry'));
        Detail.SetRange("Line Entry No.", EntryNo);
        Results.Add('Count', Format(Detail.Count()));
        Page.SetBackgroundTaskResult(Results);
    end;
}

// The part pages and the table the page shapes below use, each a copy of the part or table above with one fact changed.
page 65610 "LT NU7 Captioned Info"
{
    PageType = CardPart;
    SourceTable = "LT NU7 Line";
    Caption = 'Info';

    layout
    {
        area(Content)
        {
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Mark; Rec.Mark) { ApplicationArea = All; }
            field(Info; Info) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Info := Rec.Name;
    end;

    var
        Info: Text;
}

page 65611 "LT NU7 Wider Usage"
{
    PageType = CardPart;
    SourceTable = "LT NU7 Line";

    layout
    {
        area(Content)
        {
            field(Usage; Usage) { ApplicationArea = All; }
            field(UsageAgain; Usage) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Parameters: Dictionary of [Text, Text];
    begin
        Usage := '';
        if Rec."Entry No." = 0 then
            exit;
        Parameters.Add('Entry', Format(Rec."Entry No."));
        CurrPage.EnqueueBackgroundTask(TaskId, Codeunit::"LT NU7 Usage Task", Parameters);
    end;

    trigger OnPageBackgroundTaskCompleted(CompletedTaskId: Integer; Results: Dictionary of [Text, Text])
    begin
        if CompletedTaskId = TaskId then
            Usage := Results.Get('Count');
    end;

    // Clears the count, which the next refresh recomputes.
    procedure ClearUsage()
    begin
        Usage := '';
    end;

    var
        TaskId: Integer;
        Usage: Text;
}

page 65612 "LT NU7 Failing Usage"
{
    PageType = CardPart;
    SourceTable = "LT NU7 Line";

    layout
    {
        area(Content)
        {
            field(Usage; Usage) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Parameters: Dictionary of [Text, Text];
    begin
        Usage := '';
        if Rec."Entry No." = 0 then
            exit;
        Parameters.Add('Entry', Format(Rec."Entry No."));
        CurrPage.EnqueueBackgroundTask(TaskId, Codeunit::"LT NU7 Usage Task", Parameters);
    end;

    trigger OnPageBackgroundTaskCompleted(CompletedTaskId: Integer; Results: Dictionary of [Text, Text])
    begin
        if CompletedTaskId = TaskId then
            Usage := Results.Get('Count');
    end;

    trigger OnPageBackgroundTaskError(ErroredTaskId: Integer; ErrorCode: Text; ErrorText: Text; ErrorCallStack: Text; var IsHandled: Boolean)
    begin
        Usage := 'Failed';
        IsHandled := true;
    end;

    // Clears the count, which the next refresh recomputes.
    procedure ClearUsage()
    begin
        Usage := '';
    end;

    var
        TaskId: Integer;
        Usage: Text;
}

page 65613 "LT NU7 Relayed Usage"
{
    PageType = CardPart;
    SourceTable = "LT NU7 Line";

    layout
    {
        area(Content)
        {
            field(Usage; Usage) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        StartCount();
    end;

    local procedure StartCount()
    var
        Parameters: Dictionary of [Text, Text];
    begin
        Usage := '';
        if Rec."Entry No." = 0 then
            exit;
        Parameters.Add('Entry', Format(Rec."Entry No."));
        CurrPage.EnqueueBackgroundTask(TaskId, Codeunit::"LT NU7 Usage Task", Parameters);
    end;

    trigger OnPageBackgroundTaskCompleted(CompletedTaskId: Integer; Results: Dictionary of [Text, Text])
    begin
        if CompletedTaskId = TaskId then
            Usage := Results.Get('Count');
    end;

    // Clears the count, which the next refresh recomputes.
    procedure ClearUsage()
    begin
        Usage := '';
    end;

    var
        TaskId: Integer;
        Usage: Text;
}

page 65614 "LT NU7 Swapped Info"
{
    PageType = CardPart;
    SourceTable = "LT NU7 Line";

    layout
    {
        area(Content)
        {
            field(Note; Info) { ApplicationArea = All; }
            field(Mark; Rec.Mark) { ApplicationArea = All; }
            field(Info; Info) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Info := Rec.Name;
    end;

    var
        Info: Text;
}

page 65615 "LT NU7 Bare Info"
{
    PageType = CardPart;
    SourceTable = "LT NU7 Line";

    layout
    {
        area(Content)
        {
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Mark; Rec.Mark) { }
            field(Info; Info) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Info := Rec.Name;
    end;

    var
        Info: Text;
}

page 65616 "LT NU7 Counted Info"
{
    PageType = CardPart;
    SourceTable = "LT NU7 Line";

    layout
    {
        area(Content)
        {
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Mark; Rec."Sort No.") { ApplicationArea = All; }
            field(Info; Info) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Info := Rec.Name;
    end;

    var
        Info: Text;
}

table 65617 "LT NU7 Mirror Line"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Group Code"; Code[10]) { }
        field(2; "Entry No."; Integer) { AutoIncrement = true; }
        field(3; Name; Text[30])
        {
            trigger OnValidate()
            begin
                if "Entry No." = 0 then
                    Insert(true);
                CopyDefaults();
            end;
        }
        field(4; Note; Text[30]) { }
        field(5; Mark; Text[30]) { }
        field(6; Value; Text[30])
        {
            trigger OnValidate()
            begin
                Shown := '';
                Checked := 'Checked';
            end;
        }
        field(7; Shown; Text[30]) { }
        field(8; Status; Text[10]) { }
        // Written only by the OnValidate of Value.
        field(9; Checked; Text[10]) { }
        field(10; "Sort No."; Integer) { }
        field(11; "Slot No."; Integer) { }
        field(12; "Bin No."; Integer) { }
    }

    keys
    {
        key(PK; "Group Code", "Entry No.") { Clustered = true; }
        key(BySort; "Group Code", "Sort No.") { }
    }

    // Numbers a new line after the last line of its group.
    trigger OnInsert()
    var
        Last: Record "LT NU7 Line";
    begin
        Last.SetCurrentKey("Sort No.");
        Last.SetRange("Group Code", "Group Code");
        if Last.FindLast() then
            "Sort No." := Last."Sort No." + 10;
    end;

    // Sets the field that shows the value, as the page's Value control asks.
    procedure ApplyValue()
    begin
        Shown := 'Value ' + Value;
    end;

    // Writes the default detail rows of the line into another table.
    local procedure CopyDefaults()
    var
        Detail: Record "LT NU7 Detail";
        Index: Integer;
    begin
        for Index := 1 to 2 do begin
            Detail.Init();
            Detail."Entry No." := 0;
            Detail."Line Entry No." := "Entry No.";
            Detail.Text := Name + Format(Index);
            Detail.Insert();
        end;
    end;
}

page 65618 "LT NU7 Mirrored Info"
{
    PageType = CardPart;
    SourceTable = "LT NU7 Mirror Line";

    layout
    {
        area(Content)
        {
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Mark; Rec.Mark) { ApplicationArea = All; }
            field(Info; Info) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Info := Rec.Name;
    end;

    var
        Info: Text;
}

page 65619 "LT NU7 Idle Picture"
{
    PageType = CardPart;
    SourceTable = "LT NU7 Line";

    layout
    {
        area(Content)
        {
            field(Value; Rec.Value) { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ClearValue)
            {
                ApplicationArea = All;
            }
        }
    }
}

page 65620 "LT NU7 Coded Usage"
{
    PageType = CardPart;
    SourceTable = "LT NU7 Line";

    layout
    {
        area(Content)
        {
            field(Usage; Usage) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Parameters: Dictionary of [Text, Text];
    begin
        Usage := '';
        if Rec."Entry No." = 0 then
            exit;
        Parameters.Add('Entry', Format(Rec."Entry No."));
        CurrPage.EnqueueBackgroundTask(TaskId, Codeunit::"LT NU7 Usage Task", Parameters);
    end;

    trigger OnPageBackgroundTaskCompleted(CompletedTaskId: Integer; Results: Dictionary of [Text, Text])
    begin
        if CompletedTaskId = TaskId then
            Usage := Results.Get('Count');
    end;

    // Clears the count, which the next refresh recomputes.
    procedure ClearUsage()
    begin
        Usage := '';
    end;

    var
        TaskId: Integer;
        Usage: Code[20];
}

page 65621 "LT NU7 Tipped Info"
{
    PageType = CardPart;
    SourceTable = "LT NU7 Line";

    layout
    {
        area(Content)
        {
            field(Note; Rec.Note) { ApplicationArea = All; ToolTip = 'Specifies the note.'; }
            field(Mark; Rec.Mark) { ApplicationArea = All; }
            field(Info; Info) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Info := Rec.Name;
    end;

    var
        Info: Text;
}

page 65622 "LT NU7 Bounded Info"
{
    PageType = CardPart;
    SourceTable = "LT NU7 Line";

    layout
    {
        area(Content)
        {
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Mark; Rec.Mark) { ApplicationArea = All; }
            field(Info; Info) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Info := Rec.Name;
    end;

    var
        Info: Text[30];
}

// The pages below are copies of the page of ListNewLineExtraCodeCodedSortedViewPagePropertiesRelationSix.al (:296), a List page
// with OnOpenPage, OnAfterGetRecord and OnDeleteRecord, actions and three FactBoxes: the Name control's OnValidate sets another
// field of Rec, saves the new line, modifies the row through another record and updates the page; the Value control, which
// carries a TableRelation filtered on the line, shows a table field with an OnValidate of its own; its OnValidate sets a field
// through a table procedure, saves the row, reads it again, writes another table, passes Rec to a codeunit that sets Status and
// modifies it, calls a procedure of a FactBox and updates the page.

// The page with the TableRelation of ListNewLineExtraCodeCodedLaterRelationSixConditions.al :739 (its page :708).
page 65623 "LT NU7 None Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value;

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
                field(Shown; Rec.Shown) { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Usage")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := '';
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Text;
}

codeunit 65624 "LT NU7 None Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 None Lines", Line);
    end;
}

// The page with the TableRelation of ListNewLineExtraCodeCodedLaterRelationSixConditions.al :881 (its page :850).
page 65625 "LT NU7 One Field Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value where("Group Code" = field("Group Code"), Active = const(true));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
                field(Shown; Rec.Shown) { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Usage")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := '';
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Text;
}

codeunit 65626 "LT NU7 One Field Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 One Field Lines", Line);
    end;
}

// The page with the TableRelation of ListNewLineExtraCodeCodedLaterRelationSixConditions.al :1023 (its page :992).
page 65627 "LT NU7 No Const Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
                field(Shown; Rec.Shown) { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Usage")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := '';
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Text;
}

codeunit 65628 "LT NU7 No Const Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 No Const Lines", Line);
    end;
}

// The page with the TableRelation of ListNewLineExtraCodeCodedLaterRelationSixConditions.al :1165 (its page :1134).
page 65629 "LT NU7 Two Const Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), Active = const(true), Blocked = const(false));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
                field(Shown; Rec.Shown) { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Usage")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := '';
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Text;
}

codeunit 65630 "LT NU7 Two Const Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 Two Const Lines", Line);
    end;
}

// The page with the TableRelation of ListNewLineExtraCodeCodedLaterRelationSixConditions.al :597 (its page :566).
page 65631 "LT NU7 Const Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), Active = const(true), Blocked = const(false), "Choice Type" = const(Listed));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
                field(Shown; Rec.Shown) { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Usage")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := '';
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Text;
}

codeunit 65632 "LT NU7 Const Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 Const Lines", Line);
    end;
}

// The page with the TableRelation of ListNewLineExtraCodeCodedLaterRelationSixConditions.al :455 (its page :424).
page 65633 "LT NU7 Field Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), "Slot No." = field("Slot No."), Active = const(true));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
                field(Shown; Rec.Shown) { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Usage")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := '';
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Text;
}

codeunit 65634 "LT NU7 Field Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 Field Lines", Line);
    end;
}

// The page with the TableRelation of ListNewLineExtraCodeCodedLaterRelationSixConditions.al :1307 (its page :1276).
page 65635 "LT NU7 Four Field Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), "Slot No." = field("Slot No."), "Bin No." = field("Bin No."), Active = const(true), Blocked = const(false), "Choice Type" = const(Listed));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
                field(Shown; Rec.Shown) { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Usage")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := '';
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Text;
}

codeunit 65636 "LT NU7 Four Field Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 Four Field Lines", Line);
    end;
}

// The page with the three field and three const conditions and Style = Strong on the Shown control, a control property of
//   ListNewLineExtraCodeCodedPageProperties.al.
page 65637 "LT NU7 Strong Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), "Slot No." = field("Slot No."), Active = const(true), Blocked = const(false), "Choice Type" = const(Listed));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
                field(Shown; Rec.Shown) { ApplicationArea = All; Style = Strong; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Usage")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := '';
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Text;
}

codeunit 65638 "LT NU7 Strong Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 Strong Lines", Line);
    end;
}

// The page with the three field and three const conditions and the actions in an action group without properties.
page 65639 "LT NU7 Group Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), "Slot No." = field("Slot No."), Active = const(true), Blocked = const(false), "Choice Type" = const(Listed));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
                field(Shown; Rec.Shown) { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Usage")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            group(Process)
            {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := '';
                    CurrPage.Update(true);
                end;
            }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Text;
}

codeunit 65640 "LT NU7 Group Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 Group Lines", Line);
    end;
}

// The page with the three field and three const conditions and a promoted actionref of MarkLine.
page 65641 "LT NU7 Promoted Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), "Slot No." = field("Slot No."), Active = const(true), Blocked = const(false), "Choice Type" = const(Listed));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
                field(Shown; Rec.Shown) { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Usage")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := '';
                    CurrPage.Update(true);
                end;
            }
        }
        area(Promoted)
        {
            actionref(MarkLine_Promoted; MarkLine) { }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Text;
}

codeunit 65642 "LT NU7 Promoted Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 Promoted Lines", Line);
    end;
}

// The page with the three field and three const conditions and the Kind control bound to the first element of a two-element
//   Text array of the page, in place of the variable Kind.
page 65643 "LT NU7 Array Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), "Slot No." = field("Slot No."), Active = const(true), Blocked = const(false), "Choice Type" = const(Listed));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
                field(Shown; Rec.Shown) { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Extra[1]) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Usage")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := '';
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Text;
        Extra: array[2] of Text;
}

codeunit 65644 "LT NU7 Array Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 Array Lines", Line);
    end;
}

// The page with the three field and three const conditions and the first FactBox's page with a Caption.
page 65645 "LT NU7 Captioned Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), "Slot No." = field("Slot No."), Active = const(true), Blocked = const(false), "Choice Type" = const(Listed));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
                field(Shown; Rec.Shown) { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Captioned Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Usage")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := '';
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Text;
}

codeunit 65646 "LT NU7 Captioned Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 Captioned Lines", Line);
    end;
}

// The page with the three field and three const conditions and Editable = false on the Note control, a field of Rec.
page 65647 "LT NU7 Fixed Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; Editable = false; }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), "Slot No." = field("Slot No."), Active = const(true), Blocked = const(false), "Choice Type" = const(Listed));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
                field(Shown; Rec.Shown) { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Usage")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := '';
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Text;
}

codeunit 65648 "LT NU7 Fixed Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 Fixed Lines", Line);
    end;
}

// The page with the three field and three const conditions and an OnValidate on the Shown control, a third control with code.
page 65649 "LT NU7 Coded Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), "Slot No." = field("Slot No."), Active = const(true), Blocked = const(false), "Choice Type" = const(Listed));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
                field(Shown; Rec.Shown)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Mark := 'Shown';
                    end;
                }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Usage")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := '';
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Text;
}

codeunit 65650 "LT NU7 Coded Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 Coded Lines", Line);
    end;
}

// The page with the three field and three const conditions and the Value control moved after Kind, the last field of the
//   repeater.
page 65651 "LT NU7 Moved Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Shown; Rec.Shown) { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), "Slot No." = field("Slot No."), Active = const(true), Blocked = const(false), "Choice Type" = const(Listed));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Usage")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := '';
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Text;
}

codeunit 65652 "LT NU7 Moved Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 Moved Lines", Line);
    end;
}

// The page with the three field and three const conditions and a ninth field, a second control of the Text field Note, after
//   Checked.
page 65653 "LT NU7 Nine Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), "Slot No." = field("Slot No."), Active = const(true), Blocked = const(false), "Choice Type" = const(Listed));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
                field(Shown; Rec.Shown) { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(NoteAgain; Rec.Note) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Usage")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := '';
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Text;
}

codeunit 65654 "LT NU7 Nine Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 Nine Lines", Line);
    end;
}

// The page with the three field and three const conditions and Editable = Rec.Checked <> 'Never' on the Value control in place
//   of the variable ValueEditable.
page 65655 "LT NU7 Compared Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = Rec.Checked <> 'Never';
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), "Slot No." = field("Slot No."), Active = const(true), Blocked = const(false), "Choice Type" = const(Listed));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
                field(Shown; Rec.Shown) { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Usage")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := '';
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Text;
}

codeunit 65656 "LT NU7 Compared Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 Compared Lines", Line);
    end;
}

// The page with the three field and three const conditions and a Caption on the repeater.
page 65657 "LT NU7 Titled Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                Caption = 'Lines';
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), "Slot No." = field("Slot No."), Active = const(true), Blocked = const(false), "Choice Type" = const(Listed));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
                field(Shown; Rec.Shown) { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Usage")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := '';
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Text;
}

codeunit 65658 "LT NU7 Titled Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 Titled Lines", Line);
    end;
}

// The page with the three field and three const conditions and a Caption on the ClearNote action.
page 65659 "LT NU7 Labeled Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), "Slot No." = field("Slot No."), Active = const(true), Blocked = const(false), "Choice Type" = const(Listed));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
                field(Shown; Rec.Shown) { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Usage")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;
                Caption = 'Clear Note';

                trigger OnAction()
                begin
                    Rec.Note := '';
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Text;
}

codeunit 65660 "LT NU7 Labeled Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 Labeled Lines", Line);
    end;
}

// The page with the three field and three const conditions and a ToolTip on the Kind control, the field bound to a variable of
//   the page.
page 65661 "LT NU7 Tipped Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), "Slot No." = field("Slot No."), Active = const(true), Blocked = const(false), "Choice Type" = const(Listed));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
                field(Shown; Rec.Shown) { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; ToolTip = 'Specifies the kind.'; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Usage")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := '';
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Text;
}

codeunit 65662 "LT NU7 Tipped Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 Tipped Lines", Line);
    end;
}

// The page with the three field and three const conditions and the Kind control without Editable = false.
page 65663 "LT NU7 Open Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), "Slot No." = field("Slot No."), Active = const(true), Blocked = const(false), "Choice Type" = const(Listed));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
                field(Shown; Rec.Shown) { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Usage")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := '';
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Text;
}

codeunit 65664 "LT NU7 Open Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 Open Lines", Line);
    end;
}

// The page with the three field and three const conditions and the Status control bound to Sort No., an Integer field, in place
//   of a Text field.
page 65665 "LT NU7 Numbered Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), "Slot No." = field("Slot No."), Active = const(true), Blocked = const(false), "Choice Type" = const(Listed));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
                field(Shown; Rec.Shown) { ApplicationArea = All; }
                field(Status; Rec."Sort No.") { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Usage")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := '';
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Text;
}

codeunit 65666 "LT NU7 Numbered Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 Numbered Lines", Line);
    end;
}

// The page with the three field and three const conditions and the ClearNote action without its OnAction.
page 65667 "LT NU7 Silent Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), "Slot No." = field("Slot No."), Active = const(true), Blocked = const(false), "Choice Type" = const(Listed));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
                field(Shown; Rec.Shown) { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Usage")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Text;
}

codeunit 65668 "LT NU7 Silent Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 Silent Lines", Line);
    end;
}

// The page with the three field and three const conditions and Editable = Opened, a variable of the page, on the Kind control
//   in place of Editable = false.
page 65669 "LT NU7 Toggled Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), "Slot No." = field("Slot No."), Active = const(true), Blocked = const(false), "Choice Type" = const(Listed));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
                field(Shown; Rec.Shown) { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = Opened; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Usage")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := '';
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Text;
}

codeunit 65670 "LT NU7 Toggled Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 Toggled Lines", Line);
    end;
}

// The page with the three field and three const conditions and the Note control without ApplicationArea.
page 65671 "LT NU7 Arealess Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), "Slot No." = field("Slot No."), Active = const(true), Blocked = const(false), "Choice Type" = const(Listed));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
                field(Shown; Rec.Shown) { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Usage")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := '';
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Text;
}

codeunit 65672 "LT NU7 Arealess Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 Arealess Lines", Line);
    end;
}

// The page with the three field and three const conditions and the variable Kind a Code[20] in place of a Text.
page 65673 "LT NU7 Capital Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), "Slot No." = field("Slot No."), Active = const(true), Blocked = const(false), "Choice Type" = const(Listed));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
                field(Shown; Rec.Shown) { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Usage")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := '';
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Code[20];
}

codeunit 65674 "LT NU7 Capital Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 Capital Lines", Line);
    end;
}

// The page with the three field and three const conditions and the Checked control bound to Value, a field with an OnValidate
//   of its own, in place of Checked.
page 65675 "LT NU7 Doubled Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), "Slot No." = field("Slot No."), Active = const(true), Blocked = const(false), "Choice Type" = const(Listed));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
                field(Shown; Rec.Shown) { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Value) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Usage")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := '';
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Text;
}

codeunit 65676 "LT NU7 Doubled Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 Doubled Lines", Line);
    end;
}

// The page with the three field and three const conditions and the third FactBox's page with a second field.
page 65677 "LT NU7 Wider Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), "Slot No." = field("Slot No."), Active = const(true), Blocked = const(false), "Choice Type" = const(Listed));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
                field(Shown; Rec.Shown) { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Wider Usage")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := '';
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Text;
}

codeunit 65678 "LT NU7 Wider Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 Wider Lines", Line);
    end;
}

// The page with the three field and three const conditions and the third FactBox's page with an OnPageBackgroundTaskError.
page 65679 "LT NU7 Failing Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), "Slot No." = field("Slot No."), Active = const(true), Blocked = const(false), "Choice Type" = const(Listed));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
                field(Shown; Rec.Shown) { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Failing Usage")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := '';
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Text;
}

codeunit 65680 "LT NU7 Failing Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 Failing Lines", Line);
    end;
}

// The page with the three field and three const conditions and the third FactBox's page enqueuing its task through a local
//   procedure.
page 65681 "LT NU7 Relayed Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), "Slot No." = field("Slot No."), Active = const(true), Blocked = const(false), "Choice Type" = const(Listed));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
                field(Shown; Rec.Shown) { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Relayed Usage")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := '';
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Text;
}

codeunit 65682 "LT NU7 Relayed Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 Relayed Lines", Line);
    end;
}

// The page with the three field and three const conditions and the first FactBox's Note control bound to the part's variable
//   Info in place of Rec.Note.
page 65683 "LT NU7 Swapped Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), "Slot No." = field("Slot No."), Active = const(true), Blocked = const(false), "Choice Type" = const(Listed));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
                field(Shown; Rec.Shown) { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Swapped Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Usage")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := '';
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Text;
}

codeunit 65684 "LT NU7 Swapped Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 Swapped Lines", Line);
    end;
}

// The page with the three field and three const conditions and the first FactBox's Mark control without ApplicationArea.
page 65685 "LT NU7 Bare Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), "Slot No." = field("Slot No."), Active = const(true), Blocked = const(false), "Choice Type" = const(Listed));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
                field(Shown; Rec.Shown) { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Bare Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Usage")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := '';
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Text;
}

codeunit 65686 "LT NU7 Bare Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 Bare Lines", Line);
    end;
}

// The page with the three field and three const conditions and the first FactBox's Mark control bound to Sort No., an Integer
//   field.
page 65687 "LT NU7 Counted Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), "Slot No." = field("Slot No."), Active = const(true), Blocked = const(false), "Choice Type" = const(Listed));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
                field(Shown; Rec.Shown) { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Counted Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Usage")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := '';
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Text;
}

codeunit 65688 "LT NU7 Counted Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 Counted Lines", Line);
    end;
}

// The page with the three field and three const conditions and the first FactBox over a copy of the line table, with the same
//   fields and keys.
page 65689 "LT NU7 Mirrored Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), "Slot No." = field("Slot No."), Active = const(true), Blocked = const(false), "Choice Type" = const(Listed));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
                field(Shown; Rec.Shown) { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Mirrored Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Usage")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := '';
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Text;
}

codeunit 65690 "LT NU7 Mirrored Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 Mirrored Lines", Line);
    end;
}

// The page with the three field and three const conditions and the second FactBox's ClearValue action without its OnAction.
page 65691 "LT NU7 Idle Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), "Slot No." = field("Slot No."), Active = const(true), Blocked = const(false), "Choice Type" = const(Listed));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
                field(Shown; Rec.Shown) { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Idle Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Usage")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := '';
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Text;
}

codeunit 65692 "LT NU7 Idle Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 Idle Lines", Line);
    end;
}

// The page with the three field and three const conditions and the first FactBox's part control without ApplicationArea.
page 65693 "LT NU7 Unscoped Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), "Slot No." = field("Slot No."), Active = const(true), Blocked = const(false), "Choice Type" = const(Listed));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
                field(Shown; Rec.Shown) { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Info")
            {
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Usage")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := '';
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Text;
}

codeunit 65694 "LT NU7 Unscoped Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 Unscoped Lines", Line);
    end;
}

// The page with the three field and three const conditions and the third FactBox's variable Usage a Code[20] in place of a
//   Text.
page 65695 "LT NU7 Typed Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), "Slot No." = field("Slot No."), Active = const(true), Blocked = const(false), "Choice Type" = const(Listed));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
                field(Shown; Rec.Shown) { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Coded Usage")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := '';
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Text;
}

codeunit 65696 "LT NU7 Typed Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 Typed Lines", Line);
    end;
}

// The page with the three field and three const conditions and UpdatePropagation = SubPart on the third FactBox's part control.
page 65697 "LT NU7 Propagated Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), "Slot No." = field("Slot No."), Active = const(true), Blocked = const(false), "Choice Type" = const(Listed));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
                field(Shown; Rec.Shown) { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Usage")
            {
                ApplicationArea = All;
                UpdatePropagation = SubPart;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := '';
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Text;
}

codeunit 65698 "LT NU7 Propagated Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 Propagated Lines", Line);
    end;
}

// The page with the three field and three const conditions and a ToolTip on the first FactBox's Note field.
page 65699 "LT NU7 PartTip Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), "Slot No." = field("Slot No."), Active = const(true), Blocked = const(false), "Choice Type" = const(Listed));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
                field(Shown; Rec.Shown) { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Tipped Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Usage")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := '';
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Text;
}

codeunit 65700 "LT NU7 PartTip Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 PartTip Lines", Line);
    end;
}

// The page with the three field and three const conditions and the variable Kind a Text[30] in place of an unbounded Text.
page 65701 "LT NU7 Sized Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), "Slot No." = field("Slot No."), Active = const(true), Blocked = const(false), "Choice Type" = const(Listed));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
                field(Shown; Rec.Shown) { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Usage")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := '';
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Text[30];
}

codeunit 65702 "LT NU7 Sized Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 Sized Lines", Line);
    end;
}

// The page with the three field and three const conditions and the first FactBox's variable Info a Text[30] in place of an
//   unbounded Text.
page 65703 "LT NU7 SizedPart Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), "Slot No." = field("Slot No."), Active = const(true), Blocked = const(false), "Choice Type" = const(Listed));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
                field(Shown; Rec.Shown) { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Bounded Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Usage")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := '';
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Text;
}

codeunit 65704 "LT NU7 SizedPart Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 SizedPart Lines", Line);
    end;
}

// The page with the three field and three const conditions and the Kind control bound to Note, a Text field of Rec, read-only,
//   in place of the variable Kind.
page 65705 "LT NU7 Bound Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), "Slot No." = field("Slot No."), Active = const(true), Blocked = const(false), "Choice Type" = const(Listed));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
                field(Shown; Rec.Shown) { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Rec.Note) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Usage")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := '';
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Text;
}

codeunit 65706 "LT NU7 Bound Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 Bound Lines", Line);
    end;
}

// The page with the three field and three const conditions and an OnValidate on the Kind control, the field bound to a variable
//   of the page.
page 65707 "LT NU7 Triggered Lines"
{
    PageType = List;
    SourceTable = "LT NU7 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'Lines';
    Editable = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'Resolved';
                        CurrPage.SaveRecord();
                        StampMark(Rec);
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Mark; Rec.Mark) { ApplicationArea = All; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT NU7 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), "Slot No." = field("Slot No."), Active = const(true), Blocked = const(false), "Choice Type" = const(Listed));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT NU7 Stamper";
                        Applier: Codeunit "LT NU7 Applier";
                    begin
                        Rec.ApplyValue();
                        CurrPage.SaveRecord();
                        Rec.GetBySystemId(Rec.SystemId);
                        Stamper.Stamp(Rec);
                        Applier.Apply(Rec);
                        CurrPage.Usage.Page.ClearUsage();
                        CurrPage.Update(false);
                    end;
                }
                field(Shown; Rec.Shown) { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind)
                {
                    ApplicationArea = All;
                    Editable = false;

                    trigger OnValidate()
                    begin
                        Rec.Mark := 'Kind';
                    end;
                }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NU7 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT NU7 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT NU7 Usage")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkLine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    StampMark(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ClearNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := '';
                    CurrPage.Update(true);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
        ValueEditable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT NU7 Line")
    var
        Other: Record "LT NU7 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        ValueEditable: Boolean;
        Kind: Text;
}

codeunit 65708 "LT NU7 Triggered Opener"
{
    procedure Open(GroupCode: Code[10])
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT NU7 Triggered Lines", Line);
    end;
}

codeunit 65709 "LT NU7 Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Shown: Text;
        TypedValue: Text;

    [Test]
    [HandlerFunctions('NoneHandler')]
    procedure NewLine_LaterSetValueNoConditionsNoRow_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 None Opener";
    begin
        Initialize();
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('NoneHandler')]
    procedure NewLine_LaterSetValueNoConditionsRowOfTheLine_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 None Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('NoneHandler')]
    procedure NewLine_LaterSetValueNoConditionsRowInactive_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 None Opener";
    begin
        Initialize();
        AddChoice(0, false, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('NoneHandler')]
    procedure NewLine_LaterSetValueNoConditionsRowOfOtherLine_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 None Opener";
    begin
        Initialize();
        AddChoice(1, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'other', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('NoneHandler')]
    procedure NewLine_LaterSetValueNoConditionsRowOfTheLineInOtherCase_KeepsTypedValue()
    var
        Opener: Codeunit "LT NU7 None Opener";
    begin
        Initialize();
        AddChoice(0, true, 'v');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('NoneHandler')]
    procedure NewLine_LaterSetValueNoConditionsRowOfTheLineStartsWithTyped_KeepsTypedValue()
    var
        Opener: Codeunit "LT NU7 None Opener";
    begin
        Initialize();
        AddChoice(0, true, 'VX');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('OneFieldHandler')]
    procedure NewLine_LaterSetValueOneFieldOneConstNoRow_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 One Field Opener";
    begin
        Initialize();
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('OneFieldHandler')]
    procedure NewLine_LaterSetValueOneFieldOneConstRowOfTheLine_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 One Field Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('OneFieldHandler')]
    procedure NewLine_LaterSetValueOneFieldOneConstRowInactive_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 One Field Opener";
    begin
        Initialize();
        AddChoice(0, false, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('OneFieldHandler')]
    procedure NewLine_LaterSetValueOneFieldOneConstRowOfOtherLine_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 One Field Opener";
    begin
        Initialize();
        AddChoice(1, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'other', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('OneFieldHandler')]
    procedure NewLine_LaterSetValueOneFieldOneConstRowOfTheLineInOtherCase_KeepsTypedValue()
    var
        Opener: Codeunit "LT NU7 One Field Opener";
    begin
        Initialize();
        AddChoice(0, true, 'v');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('OneFieldHandler')]
    procedure NewLine_LaterSetValueOneFieldOneConstRowOfTheLineStartsWithTyped_KeepsTypedValue()
    var
        Opener: Codeunit "LT NU7 One Field Opener";
    begin
        Initialize();
        AddChoice(0, true, 'VX');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('NoConstHandler')]
    procedure NewLine_LaterSetValueTwoFieldNoConstNoRow_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 No Const Opener";
    begin
        Initialize();
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('NoConstHandler')]
    procedure NewLine_LaterSetValueTwoFieldNoConstRowOfTheLine_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 No Const Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('NoConstHandler')]
    procedure NewLine_LaterSetValueTwoFieldNoConstRowInactive_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 No Const Opener";
    begin
        Initialize();
        AddChoice(0, false, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('NoConstHandler')]
    procedure NewLine_LaterSetValueTwoFieldNoConstRowOfOtherLine_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 No Const Opener";
    begin
        Initialize();
        AddChoice(1, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'other', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('NoConstHandler')]
    procedure NewLine_LaterSetValueTwoFieldNoConstRowOfTheLineInOtherCase_KeepsTypedValue()
    var
        Opener: Codeunit "LT NU7 No Const Opener";
    begin
        Initialize();
        AddChoice(0, true, 'v');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('NoConstHandler')]
    procedure NewLine_LaterSetValueTwoFieldNoConstRowOfTheLineStartsWithTyped_KeepsTypedValue()
    var
        Opener: Codeunit "LT NU7 No Const Opener";
    begin
        Initialize();
        AddChoice(0, true, 'VX');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('TwoConstHandler')]
    procedure NewLine_LaterSetValueTwoFieldTwoConstNoRow_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Two Const Opener";
    begin
        Initialize();
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('TwoConstHandler')]
    procedure NewLine_LaterSetValueTwoFieldTwoConstRowOfTheLine_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Two Const Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('TwoConstHandler')]
    procedure NewLine_LaterSetValueTwoFieldTwoConstRowInactive_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Two Const Opener";
    begin
        Initialize();
        AddChoice(0, false, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('TwoConstHandler')]
    procedure NewLine_LaterSetValueTwoFieldTwoConstRowOfOtherLine_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Two Const Opener";
    begin
        Initialize();
        AddChoice(1, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'other', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('TwoConstHandler')]
    procedure NewLine_LaterSetValueTwoFieldTwoConstRowOfTheLineInOtherCase_KeepsTypedValue()
    var
        Opener: Codeunit "LT NU7 Two Const Opener";
    begin
        Initialize();
        AddChoice(0, true, 'v');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('TwoConstHandler')]
    procedure NewLine_LaterSetValueTwoFieldTwoConstRowOfTheLineStartsWithTyped_KeepsTypedValue()
    var
        Opener: Codeunit "LT NU7 Two Const Opener";
    begin
        Initialize();
        AddChoice(0, true, 'VX');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('TwoConstHandler')]
    procedure NewLine_LaterSetValueTwoFieldTwoConstRowBlocked_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Two Const Opener";
    begin
        Initialize();
        AddSlotChoice(0, 0, true);
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('ConstHandler')]
    procedure NewLine_LaterSetValueTwoFieldThreeConstNoRow_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Const Opener";
    begin
        Initialize();
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('ConstHandler')]
    procedure NewLine_LaterSetValueTwoFieldThreeConstRowOfTheLine_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Const Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('ConstHandler')]
    procedure NewLine_LaterSetValueTwoFieldThreeConstRowInactive_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Const Opener";
    begin
        Initialize();
        AddChoice(0, false, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('ConstHandler')]
    procedure NewLine_LaterSetValueTwoFieldThreeConstRowOfOtherLine_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Const Opener";
    begin
        Initialize();
        AddChoice(1, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'other', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('ConstHandler')]
    procedure NewLine_LaterSetValueTwoFieldThreeConstRowOfTheLineInOtherCase_KeepsTypedValue()
    var
        Opener: Codeunit "LT NU7 Const Opener";
    begin
        Initialize();
        AddChoice(0, true, 'v');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('ConstHandler')]
    procedure NewLine_LaterSetValueTwoFieldThreeConstRowOfTheLineStartsWithTyped_KeepsTypedValue()
    var
        Opener: Codeunit "LT NU7 Const Opener";
    begin
        Initialize();
        AddChoice(0, true, 'VX');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('ConstHandler')]
    procedure NewLine_LaterSetValueTwoFieldThreeConstRowBlocked_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Const Opener";
    begin
        Initialize();
        AddSlotChoice(0, 0, true);
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('FieldHandler')]
    procedure NewLine_LaterSetValueThreeFieldOneConstNoRow_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Field Opener";
    begin
        Initialize();
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('FieldHandler')]
    procedure NewLine_LaterSetValueThreeFieldOneConstRowOfTheLine_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Field Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('FieldHandler')]
    procedure NewLine_LaterSetValueThreeFieldOneConstRowInactive_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Field Opener";
    begin
        Initialize();
        AddChoice(0, false, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('FieldHandler')]
    procedure NewLine_LaterSetValueThreeFieldOneConstRowOfOtherLine_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Field Opener";
    begin
        Initialize();
        AddChoice(1, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'other', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('FieldHandler')]
    procedure NewLine_LaterSetValueThreeFieldOneConstRowOfTheLineInOtherCase_KeepsTypedValue()
    var
        Opener: Codeunit "LT NU7 Field Opener";
    begin
        Initialize();
        AddChoice(0, true, 'v');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('FieldHandler')]
    procedure NewLine_LaterSetValueThreeFieldOneConstRowOfTheLineStartsWithTyped_KeepsTypedValue()
    var
        Opener: Codeunit "LT NU7 Field Opener";
    begin
        Initialize();
        AddChoice(0, true, 'VX');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('FieldHandler')]
    procedure NewLine_LaterSetValueThreeFieldOneConstRowInOtherSlot_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Field Opener";
    begin
        Initialize();
        AddSlotChoice(0, 1, false);
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('FourFieldHandler')]
    procedure NewLine_LaterSetValueFourFieldThreeConstNoRow_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Four Field Opener";
    begin
        Initialize();
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('FourFieldHandler')]
    procedure NewLine_LaterSetValueFourFieldThreeConstRowOfTheLine_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Four Field Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('FourFieldHandler')]
    procedure NewLine_LaterSetValueFourFieldThreeConstRowInactive_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Four Field Opener";
    begin
        Initialize();
        AddChoice(0, false, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('FourFieldHandler')]
    procedure NewLine_LaterSetValueFourFieldThreeConstRowOfOtherLine_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Four Field Opener";
    begin
        Initialize();
        AddChoice(1, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'other', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('FourFieldHandler')]
    procedure NewLine_LaterSetValueFourFieldThreeConstRowOfTheLineInOtherCase_KeepsTypedValue()
    var
        Opener: Codeunit "LT NU7 Four Field Opener";
    begin
        Initialize();
        AddChoice(0, true, 'v');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('FourFieldHandler')]
    procedure NewLine_LaterSetValueFourFieldThreeConstRowOfTheLineStartsWithTyped_KeepsTypedValue()
    var
        Opener: Codeunit "LT NU7 Four Field Opener";
    begin
        Initialize();
        AddChoice(0, true, 'VX');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('FourFieldHandler')]
    procedure NewLine_LaterSetValueFourFieldThreeConstRowInOtherSlot_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Four Field Opener";
    begin
        Initialize();
        AddSlotChoice(0, 1, false);
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('FourFieldHandler')]
    procedure NewLine_LaterSetValueFourFieldThreeConstRowBlocked_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Four Field Opener";
    begin
        Initialize();
        AddSlotChoice(0, 0, true);
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('StrongHandler')]
    procedure NewLine_LaterSetValueSixConditionsBesideAStrongStyle_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Strong Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('GroupHandler')]
    procedure NewLine_LaterSetValueSixConditionsBesideAnActionGroup_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Group Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('PromotedHandler')]
    procedure NewLine_LaterSetValueSixConditionsBesideAPromotedAction_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Promoted Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('ArrayHandler')]
    procedure NewLine_LaterSetValueSixConditionsBesideAnArrayElementControl_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Array Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped// part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/ part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('CaptionedHandler')]
    procedure NewLine_LaterSetValueSixConditionsBesideACaptionedPart_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Captioned Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('FixedHandler')]
    procedure NewLine_LaterSetValueSixConditionsBesideAReadOnlyRecField_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Fixed Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('CodedHandler')]
    procedure NewLine_LaterSetValueSixConditionsBesideAThirdCodedControl_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Coded Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('MovedHandler')]
    procedure NewLine_LaterSetValueSixConditionsInTheLastSlot_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Moved Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('NineHandler')]
    procedure NewLine_LaterSetValueSixConditionsBesideANinthField_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Nine Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('ComparedHandler')]
    procedure NewLine_LaterSetValueSixConditionsWithAComparedEditable_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Compared Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('TitledHandler')]
    procedure NewLine_LaterSetValueSixConditionsWithACaptionedRepeater_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Titled Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('LabeledHandler')]
    procedure NewLine_LaterSetValueSixConditionsBesideACaptionedAction_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Labeled Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('TippedHandler')]
    procedure NewLine_LaterSetValueSixConditionsBesideAToolTipOnTheVariableField_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Tipped Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('OpenHandler')]
    procedure NewLine_LaterSetValueSixConditionsBesideAnEditableVariableField_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Open Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('NumberedHandler')]
    procedure NewLine_LaterSetValueSixConditionsBesideAnIntegerField_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Numbered Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/0/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('SilentHandler')]
    procedure NewLine_LaterSetValueSixConditionsBesideAnActionWithoutCode_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Silent Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('ToggledHandler')]
    procedure NewLine_LaterSetValueSixConditionsWithAnEditableExpressionOnTheVariableField_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Toggled Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('ArealessHandler')]
    procedure NewLine_LaterSetValueSixConditionsBesideAFieldWithoutApplicationArea_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Arealess Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('CapitalHandler')]
    procedure NewLine_LaterSetValueSixConditionsWithACodeVariableInTheVariableSlot_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Capital Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//NOTED part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/NOTED part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('DoubledHandler')]
    procedure NewLine_LaterSetValueSixConditionsWithTheCheckedSlotOnTheValueField_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Doubled Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/V/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('WiderHandler')]
    procedure NewLine_LaterSetValueSixConditionsBesideAPartWithAnotherField_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Wider Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('FailingHandler')]
    procedure NewLine_LaterSetValueSixConditionsBesideAPartWithATaskErrorTrigger_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Failing Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('RelayedHandler')]
    procedure NewLine_LaterSetValueSixConditionsBesideAPartEnqueuingThroughAProcedure_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Relayed Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('SwappedHandler')]
    procedure NewLine_LaterSetValueSixConditionsBesideAPartFieldOnAVariable_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Swapped Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=A/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=A/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('BareHandler')]
    procedure NewLine_LaterSetValueSixConditionsBesideAPartFieldWithoutApplicationArea_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Bare Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('CountedHandler')]
    procedure NewLine_LaterSetValueSixConditionsBesideAnIntegerPartField_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Counted Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/0/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/0/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('MirroredHandler')]
    procedure NewLine_LaterSetValueSixConditionsBesideAPartOverAnotherTable_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Mirrored Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=// value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=// usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('IdleHandler')]
    procedure NewLine_LaterSetValueSixConditionsBesideAPartActionWithoutCode_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Idle Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('UnscopedHandler')]
    procedure NewLine_LaterSetValueSixConditionsBesideAPartWithoutApplicationArea_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Unscoped Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('TypedHandler')]
    procedure NewLine_LaterSetValueSixConditionsBesideAPartCodeVariable_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Typed Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('PropagatedHandler')]
    procedure NewLine_LaterSetValueSixConditionsBesideAPartWithUpdatePropagation_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Propagated Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('PartTipHandler')]
    procedure NewLine_LaterSetValueSixConditionsBesideAPartFieldWithAToolTip_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 PartTip Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('SizedHandler')]
    procedure NewLine_LaterSetValueSixConditionsWithABoundedTextVariableInTheVariableSlot_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Sized Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('SizedPartHandler')]
    procedure NewLine_LaterSetValueSixConditionsBesideAPartBoundedTextVariable_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 SizedPart Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('BoundHandler')]
    procedure NewLine_LaterSetValueSixConditionsWithTheVariableSlotOnARecField_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Bound Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Resolved part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Resolved part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [Test]
    [HandlerFunctions('TriggeredHandler')]
    procedure NewLine_LaterSetValueSixConditionsWithACodedVariableField_ShowsAndSavesTheRow()
    var
        Opener: Codeunit "LT NU7 Triggered Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.Open('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
        Check('choice', 'same', ChoiceLine());
    end;

    [ModalPageHandler]
    procedure NoneHandler(var Lines: TestPage "LT NU7 None Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure OneFieldHandler(var Lines: TestPage "LT NU7 One Field Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure NoConstHandler(var Lines: TestPage "LT NU7 No Const Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure TwoConstHandler(var Lines: TestPage "LT NU7 Two Const Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure ConstHandler(var Lines: TestPage "LT NU7 Const Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure FieldHandler(var Lines: TestPage "LT NU7 Field Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure FourFieldHandler(var Lines: TestPage "LT NU7 Four Field Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure StrongHandler(var Lines: TestPage "LT NU7 Strong Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure GroupHandler(var Lines: TestPage "LT NU7 Group Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure PromotedHandler(var Lines: TestPage "LT NU7 Promoted Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure ArrayHandler(var Lines: TestPage "LT NU7 Array Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure CaptionedHandler(var Lines: TestPage "LT NU7 Captioned Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure FixedHandler(var Lines: TestPage "LT NU7 Fixed Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure CodedHandler(var Lines: TestPage "LT NU7 Coded Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure MovedHandler(var Lines: TestPage "LT NU7 Moved Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure NineHandler(var Lines: TestPage "LT NU7 Nine Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure ComparedHandler(var Lines: TestPage "LT NU7 Compared Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure TitledHandler(var Lines: TestPage "LT NU7 Titled Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure LabeledHandler(var Lines: TestPage "LT NU7 Labeled Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure TippedHandler(var Lines: TestPage "LT NU7 Tipped Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure OpenHandler(var Lines: TestPage "LT NU7 Open Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure NumberedHandler(var Lines: TestPage "LT NU7 Numbered Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure SilentHandler(var Lines: TestPage "LT NU7 Silent Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure ToggledHandler(var Lines: TestPage "LT NU7 Toggled Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure ArealessHandler(var Lines: TestPage "LT NU7 Arealess Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure CapitalHandler(var Lines: TestPage "LT NU7 Capital Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure DoubledHandler(var Lines: TestPage "LT NU7 Doubled Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure WiderHandler(var Lines: TestPage "LT NU7 Wider Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure FailingHandler(var Lines: TestPage "LT NU7 Failing Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure RelayedHandler(var Lines: TestPage "LT NU7 Relayed Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure SwappedHandler(var Lines: TestPage "LT NU7 Swapped Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure BareHandler(var Lines: TestPage "LT NU7 Bare Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure CountedHandler(var Lines: TestPage "LT NU7 Counted Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure MirroredHandler(var Lines: TestPage "LT NU7 Mirrored Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure IdleHandler(var Lines: TestPage "LT NU7 Idle Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure UnscopedHandler(var Lines: TestPage "LT NU7 Unscoped Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure TypedHandler(var Lines: TestPage "LT NU7 Typed Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure PropagatedHandler(var Lines: TestPage "LT NU7 Propagated Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure PartTipHandler(var Lines: TestPage "LT NU7 PartTip Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure SizedHandler(var Lines: TestPage "LT NU7 Sized Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure SizedPartHandler(var Lines: TestPage "LT NU7 SizedPart Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure BoundHandler(var Lines: TestPage "LT NU7 Bound Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure TriggeredHandler(var Lines: TestPage "LT NU7 Triggered Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Lines.OK().Invoke();
    end;

    local procedure Initialize()
    var
        Line: Record "LT NU7 Line";
        Detail: Record "LT NU7 Detail";
        Stamp: Record "LT NU7 Stamp";
        Choice: Record "LT NU7 Choice";
        MirrorLine: Record "LT NU7 Mirror Line";
    begin
        Line.DeleteAll();
        Detail.DeleteAll();
        Stamp.DeleteAll();
        Choice.DeleteAll();
        MirrorLine.DeleteAll();
        Commit();
        Shown := '';
        TypedValue := 'V';
    end;

    local procedure Rows() Result: Text
    var
        Line: Record "LT NU7 Line";
    begin
        Line.SetRange("Group Code", 'G1');
        if Line.FindSet() then
            repeat
                Result += Line.Name + '/' + Line.Note + '/' + Line.Mark + '/' + Line.Value + '/' + Line.Shown + '/' + Line.Status + '/' + Line.Checked + ';';
            until Line.Next() = 0;
    end;

    local procedure Details() Result: Text
    var
        Detail: Record "LT NU7 Detail";
    begin
        if Detail.FindSet() then
            repeat
                Result += Detail.Text + ';';
            until Detail.Next() = 0;
    end;

    local procedure Stamps() Result: Text
    var
        Stamp: Record "LT NU7 Stamp";
    begin
        if Stamp.FindSet() then
            repeat
                Result += Stamp.Text + ';';
            until Stamp.Next() = 0;
    end;

    // Inserts the choice Value for group G1 and the line the next new line becomes plus Offset, active or not: the line's
    // AutoIncrement number is read from a row inserted and deleted in another group first.
    local procedure AddChoice(Offset: Integer; Active: Boolean; Value: Text[30])
    var
        Line: Record "LT NU7 Line";
        Choice: Record "LT NU7 Choice";
    begin
        Line."Group Code" := 'G0';
        Line.Insert();
        Choice."Group Code" := 'G1';
        Choice."Line Entry No." := Line."Entry No." + 1 + Offset;
        Choice.Value := Value;
        Choice.Active := Active;
        Choice."Choice Type" := Choice."Choice Type"::Listed;
        Choice.Insert();
        Line.Delete();
        Commit();
    end;

    // Whether the choice row's line is the line the page saved: same or other.
    local procedure AddSlotChoice(Offset: Integer; Slot: Integer; Blocked: Boolean)
    var
        Line: Record "LT NU7 Line";
        Choice: Record "LT NU7 Choice";
    begin
        Line."Group Code" := 'G0';
        Line.Insert();
        Choice."Group Code" := 'G1';
        Choice."Line Entry No." := Line."Entry No." + 1 + Offset;
        Choice.Value := 'V';
        Choice.Active := true;
        Choice."Slot No." := Slot;
        Choice.Blocked := Blocked;
        Choice."Choice Type" := Choice."Choice Type"::Listed;
        Choice.Insert();
        Line.Delete();
        Commit();
    end;

    local procedure ChoiceLine(): Text
    var
        Line: Record "LT NU7 Line";
        Choice: Record "LT NU7 Choice";
    begin
        Line.SetRange("Group Code", 'G1');
        if not (Line.FindFirst() and Choice.FindFirst()) then
            exit('none');
        if Choice."Line Entry No." = Line."Entry No." then
            exit('same');
        exit('other');
    end;

    local procedure Check(What: Text; Expected: Text; Actual: Text)
    begin
        if Expected <> Actual then
            Error('%1: expected <%2>, found <%3>.', What, Expected, Actual);
    end;
}
