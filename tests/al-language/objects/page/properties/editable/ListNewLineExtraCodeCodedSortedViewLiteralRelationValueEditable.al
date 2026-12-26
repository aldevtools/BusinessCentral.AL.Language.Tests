// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-editable-property
// Scope: in-scope
// local object: List pages with page code and three CardPart FactBoxes whose third enqueues a page background task,
//   whose table field's OnValidate inserts the page's new line, with a sorted SourceTableView, a TableRelation and a
//   field control with Editable = true and Style = None as literals, with the Editable variable of the Value control set
//   in another way, are what is under test
// Fixtures used: own tables, pages and codeunits 96582 to 96598, test codeunits 96599; the fixtures are local copies of
//   the pages they are taken from, so that this file does not depend on another pull request's fixture changes
// Probe (al-runner issue 10348): the later-relation page with the page properties of
//   ListNewLineExtraCodeCodedSortedViewLiteralRelation.al (pull request 1901), LT NH8.
// Fact: The Value control's Editable variable, which 1901 sets true once in OnOpenPage, is set: false there; true and
//   then false on the empty view in OnOpenPage; true after an exit on the empty view; true in OnOpenPage and cleared by
//   ClearAll in OnAfterGetRecord; true in OnOpenPage and set false by a var parameter in OnAfterGetRecord; true in
//   OnAfterGetRecord only. Each form: all six cells of the section, which set the Value control, and one test that only
//   sets Name and saves (NoValueCall).
// Result: Business Central shows and saves the row in every test; a test without the Value call
//   saves it without a Value. The same on BC 27.5, 28.5 and 29.0.
// Not measured: these forms on the other three pages (on LT NT9 the variable is itself a change); the forms beside
//   another change (the ActionForms file of this probe measures the Editable variable set true in OnAfterGetRecord
//   beside a third action on LT NH8); another kind of Editable value; a view on two fields or descending.
// BC versions: 27.5+
// The fixtures of the LT NH8 section of 1901 once more.
table 96582 "LT HE1 Line"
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
        field(11; Remark; Text[30]) { }
    }

    keys
    {
        key(PK; "Group Code", "Entry No.") { Clustered = true; }
        key(BySort; "Group Code", "Sort No.") { }
    }

    // Numbers a new line after the last line of its group.
    trigger OnInsert()
    var
        Last: Record "LT HE1 Line";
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
        Detail: Record "LT HE1 Detail";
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

table 96583 "LT HE1 Detail"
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

table 96584 "LT HE1 Stamp"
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

// The values a line may choose from; the page's Value control looks them up.
table 96585 "LT HE1 Choice"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Group Code"; Code[10]) { }
        field(2; "Line Entry No."; Integer) { }
        field(3; Value; Text[30]) { }
        field(4; Active; Boolean) { }
    }

    keys
    {
        key(PK; "Group Code", "Line Entry No.", Value) { Clustered = true; }
    }
}

// Marks a line as applied, through the record it is given.
codeunit 96586 "LT HE1 Applier"
{
    procedure Apply(var Line: Record "LT HE1 Line")
    begin
        Line.Status := 'Applied';
        Line.Modify();
    end;
}

// Writes a stamp row for the line into another table.
codeunit 96587 "LT HE1 Stamper"
{
    procedure Stamp(Line: Record "LT HE1 Line")
    var
        Stamp: Record "LT HE1 Stamp";
    begin
        Stamp.Init();
        Stamp."Line Entry No." := Line."Entry No.";
        Stamp.Text := Line.Shown;
        Stamp.Insert();
    end;
}

// FactBox 1: shows the line's fields and a variable its OnAfterGetRecord sets.
page 96588 "LT HE1 Info"
{
    PageType = CardPart;
    SourceTable = "LT HE1 Line";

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
page 96589 "LT HE1 Picture"
{
    PageType = CardPart;
    SourceTable = "LT HE1 Line";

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
page 96590 "LT HE1 Usage"
{
    PageType = CardPart;
    SourceTable = "LT HE1 Line";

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
        CurrPage.EnqueueBackgroundTask(TaskId, Codeunit::"LT HE1 Usage Task", Parameters);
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

codeunit 96591 "LT HE1 Usage Task"
{
    trigger OnRun()
    var
        Detail: Record "LT HE1 Detail";
        EntryNo: Integer;
        Results: Dictionary of [Text, Text];
    begin
        Evaluate(EntryNo, Page.GetBackgroundParameters().Get('Entry'));
        Detail.SetRange("Line Entry No.", EntryNo);
        Results.Add('Count', Format(Detail.Count()));
        Page.SetBackgroundTaskResult(Results);
    end;
}

page 96592 "LT HE1 EF Lines"
{
    PageType = List;
    SourceTable = "LT HE1 Line";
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
                field(Remark; Rec.Remark) { ApplicationArea = All; Editable = true; Style = None; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT HE1 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), Active = const(true));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT HE1 Stamper";
                        Applier: Codeunit "LT HE1 Applier";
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
            part(Info; "LT HE1 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT HE1 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT HE1 Usage")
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
        ValueEditable := false;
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

    local procedure StampMark(Line: Record "LT HE1 Line")
    var
        Other: Record "LT HE1 Line";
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

page 96593 "LT HE1 TF Lines"
{
    PageType = List;
    SourceTable = "LT HE1 Line";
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
                field(Remark; Rec.Remark) { ApplicationArea = All; Editable = true; Style = None; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT HE1 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), Active = const(true));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT HE1 Stamper";
                        Applier: Codeunit "LT HE1 Applier";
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
            part(Info; "LT HE1 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT HE1 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT HE1 Usage")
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
        if Rec.IsEmpty() then
            ValueEditable := false;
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

    local procedure StampMark(Line: Record "LT HE1 Line")
    var
        Other: Record "LT HE1 Line";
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

page 96594 "LT HE1 AX Lines"
{
    PageType = List;
    SourceTable = "LT HE1 Line";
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
                field(Remark; Rec.Remark) { ApplicationArea = All; Editable = true; Style = None; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT HE1 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), Active = const(true));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT HE1 Stamper";
                        Applier: Codeunit "LT HE1 Applier";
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
            part(Info; "LT HE1 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT HE1 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT HE1 Usage")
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
        if Rec.IsEmpty() then
            exit;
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

    local procedure StampMark(Line: Record "LT HE1 Line")
    var
        Other: Record "LT HE1 Line";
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

page 96595 "LT HE1 CA Lines"
{
    PageType = List;
    SourceTable = "LT HE1 Line";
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
                field(Remark; Rec.Remark) { ApplicationArea = All; Editable = true; Style = None; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT HE1 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), Active = const(true));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT HE1 Stamper";
                        Applier: Codeunit "LT HE1 Applier";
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
            part(Info; "LT HE1 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT HE1 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT HE1 Usage")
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
        ClearAll();
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT HE1 Line")
    var
        Other: Record "LT HE1 Line";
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

page 96596 "LT HE1 BV Lines"
{
    PageType = List;
    SourceTable = "LT HE1 Line";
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
                field(Remark; Rec.Remark) { ApplicationArea = All; Editable = true; Style = None; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT HE1 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), Active = const(true));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT HE1 Stamper";
                        Applier: Codeunit "LT HE1 Applier";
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
            part(Info; "LT HE1 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT HE1 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT HE1 Usage")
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
        Lock(ValueEditable);
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure Lock(var Editable: Boolean)
    begin
        Editable := false;
    end;

    local procedure StampMark(Line: Record "LT HE1 Line")
    var
        Other: Record "LT HE1 Line";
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

page 96597 "LT HE1 AG Lines"
{
    PageType = List;
    SourceTable = "LT HE1 Line";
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
                field(Remark; Rec.Remark) { ApplicationArea = All; Editable = true; Style = None; }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT HE1 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), Active = const(true));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT HE1 Stamper";
                        Applier: Codeunit "LT HE1 Applier";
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
            part(Info; "LT HE1 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT HE1 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT HE1 Usage")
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
    end;

    trigger OnAfterGetRecord()
    begin
        ValueEditable := true;
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT HE1 Line")
    var
        Other: Record "LT HE1 Line";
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

codeunit 96598 "LT HE1 Opener"
{
    procedure OpenEF(GroupCode: Code[10])
    var
        Line: Record "LT HE1 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT HE1 EF Lines", Line);
    end;

    procedure OpenTF(GroupCode: Code[10])
    var
        Line: Record "LT HE1 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT HE1 TF Lines", Line);
    end;

    procedure OpenAX(GroupCode: Code[10])
    var
        Line: Record "LT HE1 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT HE1 AX Lines", Line);
    end;

    procedure OpenCA(GroupCode: Code[10])
    var
        Line: Record "LT HE1 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT HE1 CA Lines", Line);
    end;

    procedure OpenBV(GroupCode: Code[10])
    var
        Line: Record "LT HE1 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT HE1 BV Lines", Line);
    end;

    procedure OpenAG(GroupCode: Code[10])
    var
        Line: Record "LT HE1 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT HE1 AG Lines", Line);
    end;
}

codeunit 96599 "LT HE1 Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Shown: Text;
        TypedValue: Text;

    [Test]
    [HandlerFunctions('HandleEF')]
    procedure NewLine_SortedLiteralRelationWideLaterEditableSetFalse_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation wide later editable set false: BC saves the row as A/Resolved/Stamped/V/Value V/Applied/Checked.
    var
        Opener: Codeunit "LT HE1 Opener";
    begin
        Initialize();
        Opener.OpenEF('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleEF')]
    procedure NewLine_SortedLiteralRelationWideLaterEditableSetFalseWithRelatedRowOfTheLine_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation wide later editable set false with related row of the line: BC saves the row as A/Resolved/Stamped/V/Value V/Applied/Checked.
    var
        Opener: Codeunit "LT HE1 Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.OpenEF('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleEF')]
    procedure NewLine_SortedLiteralRelationWideLaterEditableSetFalseWithRelatedRowInactive_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation wide later editable set false with related row inactive: BC saves the row as A/Resolved/Stamped/V/Value V/Applied/Checked.
    var
        Opener: Codeunit "LT HE1 Opener";
    begin
        Initialize();
        AddChoice(0, false, 'V');
        Opener.OpenEF('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleEF')]
    procedure NewLine_SortedLiteralRelationWideLaterEditableSetFalseWithRelatedRowOfOtherLine_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation wide later editable set false with related row of other line: BC saves the row as A/Resolved/Stamped/V/Value V/Applied/Checked.
    var
        Opener: Codeunit "LT HE1 Opener";
    begin
        Initialize();
        AddChoice(1, true, 'V');
        Opener.OpenEF('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleEF')]
    procedure NewLine_SortedLiteralRelationWideLaterEditableSetFalseWithRelatedRowOfTheLineInOtherCase_KeepsTypedValue()
    // CLAIM: sorted literal relation wide later editable set false with related row of the line in other case: BC saves the row as A/Resolved/Stamped/V/Value V/Applied/Checked.
    var
        Opener: Codeunit "LT HE1 Opener";
    begin
        Initialize();
        AddChoice(0, true, 'v');
        Opener.OpenEF('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleEF')]
    procedure NewLine_SortedLiteralRelationWideLaterEditableSetFalseWithRelatedRowOfTheLineStartsWithTyped_KeepsTypedValue()
    // CLAIM: sorted literal relation wide later editable set false with related row of the line starts with typed: BC saves the row as A/Resolved/Stamped/V/Value V/Applied/Checked.
    var
        Opener: Codeunit "LT HE1 Opener";
    begin
        Initialize();
        AddChoice(0, true, 'VX');
        Opener.OpenEF('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleEFNoCall')]
    procedure NewLine_SortedLiteralRelationWideLaterEditableSetFalseNoValueCall_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation wide later editable set false no value call: BC saves the row as A/Resolved/Stamped////.
    var
        Opener: Codeunit "LT HE1 Opener";
    begin
        Initialize();
        Opener.OpenEF('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped////;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', '', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleTF')]
    procedure NewLine_SortedLiteralRelationWideLaterEditableTrueThenFalse_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation wide later editable true then false: BC saves the row as A/Resolved/Stamped/V/Value V/Applied/Checked.
    var
        Opener: Codeunit "LT HE1 Opener";
    begin
        Initialize();
        Opener.OpenTF('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleTF')]
    procedure NewLine_SortedLiteralRelationWideLaterEditableTrueThenFalseWithRelatedRowOfTheLine_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation wide later editable true then false with related row of the line: BC saves the row as A/Resolved/Stamped/V/Value V/Applied/Checked.
    var
        Opener: Codeunit "LT HE1 Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.OpenTF('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleTF')]
    procedure NewLine_SortedLiteralRelationWideLaterEditableTrueThenFalseWithRelatedRowInactive_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation wide later editable true then false with related row inactive: BC saves the row as A/Resolved/Stamped/V/Value V/Applied/Checked.
    var
        Opener: Codeunit "LT HE1 Opener";
    begin
        Initialize();
        AddChoice(0, false, 'V');
        Opener.OpenTF('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleTF')]
    procedure NewLine_SortedLiteralRelationWideLaterEditableTrueThenFalseWithRelatedRowOfOtherLine_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation wide later editable true then false with related row of other line: BC saves the row as A/Resolved/Stamped/V/Value V/Applied/Checked.
    var
        Opener: Codeunit "LT HE1 Opener";
    begin
        Initialize();
        AddChoice(1, true, 'V');
        Opener.OpenTF('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleTF')]
    procedure NewLine_SortedLiteralRelationWideLaterEditableTrueThenFalseWithRelatedRowOfTheLineInOtherCase_KeepsTypedValue()
    // CLAIM: sorted literal relation wide later editable true then false with related row of the line in other case: BC saves the row as A/Resolved/Stamped/V/Value V/Applied/Checked.
    var
        Opener: Codeunit "LT HE1 Opener";
    begin
        Initialize();
        AddChoice(0, true, 'v');
        Opener.OpenTF('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleTF')]
    procedure NewLine_SortedLiteralRelationWideLaterEditableTrueThenFalseWithRelatedRowOfTheLineStartsWithTyped_KeepsTypedValue()
    // CLAIM: sorted literal relation wide later editable true then false with related row of the line starts with typed: BC saves the row as A/Resolved/Stamped/V/Value V/Applied/Checked.
    var
        Opener: Codeunit "LT HE1 Opener";
    begin
        Initialize();
        AddChoice(0, true, 'VX');
        Opener.OpenTF('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleTFNoCall')]
    procedure NewLine_SortedLiteralRelationWideLaterEditableTrueThenFalseNoValueCall_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation wide later editable true then false no value call: BC saves the row as A/Resolved/Stamped////.
    var
        Opener: Codeunit "LT HE1 Opener";
    begin
        Initialize();
        Opener.OpenTF('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped////;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', '', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleAX')]
    procedure NewLine_SortedLiteralRelationWideLaterEditableTrueAfterExit_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation wide later editable true after exit: BC saves the row as A/Resolved/Stamped/V/Value V/Applied/Checked.
    var
        Opener: Codeunit "LT HE1 Opener";
    begin
        Initialize();
        Opener.OpenAX('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleAX')]
    procedure NewLine_SortedLiteralRelationWideLaterEditableTrueAfterExitWithRelatedRowOfTheLine_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation wide later editable true after exit with related row of the line: BC saves the row as A/Resolved/Stamped/V/Value V/Applied/Checked.
    var
        Opener: Codeunit "LT HE1 Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.OpenAX('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleAX')]
    procedure NewLine_SortedLiteralRelationWideLaterEditableTrueAfterExitWithRelatedRowInactive_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation wide later editable true after exit with related row inactive: BC saves the row as A/Resolved/Stamped/V/Value V/Applied/Checked.
    var
        Opener: Codeunit "LT HE1 Opener";
    begin
        Initialize();
        AddChoice(0, false, 'V');
        Opener.OpenAX('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleAX')]
    procedure NewLine_SortedLiteralRelationWideLaterEditableTrueAfterExitWithRelatedRowOfOtherLine_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation wide later editable true after exit with related row of other line: BC saves the row as A/Resolved/Stamped/V/Value V/Applied/Checked.
    var
        Opener: Codeunit "LT HE1 Opener";
    begin
        Initialize();
        AddChoice(1, true, 'V');
        Opener.OpenAX('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleAX')]
    procedure NewLine_SortedLiteralRelationWideLaterEditableTrueAfterExitWithRelatedRowOfTheLineInOtherCase_KeepsTypedValue()
    // CLAIM: sorted literal relation wide later editable true after exit with related row of the line in other case: BC saves the row as A/Resolved/Stamped/V/Value V/Applied/Checked.
    var
        Opener: Codeunit "LT HE1 Opener";
    begin
        Initialize();
        AddChoice(0, true, 'v');
        Opener.OpenAX('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleAX')]
    procedure NewLine_SortedLiteralRelationWideLaterEditableTrueAfterExitWithRelatedRowOfTheLineStartsWithTyped_KeepsTypedValue()
    // CLAIM: sorted literal relation wide later editable true after exit with related row of the line starts with typed: BC saves the row as A/Resolved/Stamped/V/Value V/Applied/Checked.
    var
        Opener: Codeunit "LT HE1 Opener";
    begin
        Initialize();
        AddChoice(0, true, 'VX');
        Opener.OpenAX('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleAXNoCall')]
    procedure NewLine_SortedLiteralRelationWideLaterEditableTrueAfterExitNoValueCall_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation wide later editable true after exit no value call: BC saves the row as A/Resolved/Stamped////.
    var
        Opener: Codeunit "LT HE1 Opener";
    begin
        Initialize();
        Opener.OpenAX('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped////;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', '', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleCA')]
    procedure NewLine_SortedLiteralRelationWideLaterEditableClearedByClearAll_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation wide later editable cleared by clear all: BC saves the row as A/Resolved/Stamped/V/Value V/Applied/Checked.
    var
        Opener: Codeunit "LT HE1 Opener";
    begin
        Initialize();
        Opener.OpenCA('G1');
        Check('shown', 'name=A/Resolved/Stamped// part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/ part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleCA')]
    procedure NewLine_SortedLiteralRelationWideLaterEditableClearedByClearAllWithRelatedRowOfTheLine_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation wide later editable cleared by clear all with related row of the line: BC saves the row as A/Resolved/Stamped/V/Value V/Applied/Checked.
    var
        Opener: Codeunit "LT HE1 Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.OpenCA('G1');
        Check('shown', 'name=A/Resolved/Stamped// part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/ part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleCA')]
    procedure NewLine_SortedLiteralRelationWideLaterEditableClearedByClearAllWithRelatedRowInactive_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation wide later editable cleared by clear all with related row inactive: BC saves the row as A/Resolved/Stamped/V/Value V/Applied/Checked.
    var
        Opener: Codeunit "LT HE1 Opener";
    begin
        Initialize();
        AddChoice(0, false, 'V');
        Opener.OpenCA('G1');
        Check('shown', 'name=A/Resolved/Stamped// part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/ part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleCA')]
    procedure NewLine_SortedLiteralRelationWideLaterEditableClearedByClearAllWithRelatedRowOfOtherLine_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation wide later editable cleared by clear all with related row of other line: BC saves the row as A/Resolved/Stamped/V/Value V/Applied/Checked.
    var
        Opener: Codeunit "LT HE1 Opener";
    begin
        Initialize();
        AddChoice(1, true, 'V');
        Opener.OpenCA('G1');
        Check('shown', 'name=A/Resolved/Stamped// part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/ part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleCA')]
    procedure NewLine_SortedLiteralRelationWideLaterEditableClearedByClearAllWithRelatedRowOfTheLineInOtherCase_KeepsTypedValue()
    // CLAIM: sorted literal relation wide later editable cleared by clear all with related row of the line in other case: BC saves the row as A/Resolved/Stamped/V/Value V/Applied/Checked.
    var
        Opener: Codeunit "LT HE1 Opener";
    begin
        Initialize();
        AddChoice(0, true, 'v');
        Opener.OpenCA('G1');
        Check('shown', 'name=A/Resolved/Stamped// part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/ part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleCA')]
    procedure NewLine_SortedLiteralRelationWideLaterEditableClearedByClearAllWithRelatedRowOfTheLineStartsWithTyped_KeepsTypedValue()
    // CLAIM: sorted literal relation wide later editable cleared by clear all with related row of the line starts with typed: BC saves the row as A/Resolved/Stamped/V/Value V/Applied/Checked.
    var
        Opener: Codeunit "LT HE1 Opener";
    begin
        Initialize();
        AddChoice(0, true, 'VX');
        Opener.OpenCA('G1');
        Check('shown', 'name=A/Resolved/Stamped// part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/ part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleCANoCall')]
    procedure NewLine_SortedLiteralRelationWideLaterEditableClearedByClearAllNoValueCall_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation wide later editable cleared by clear all no value call: BC saves the row as A/Resolved/Stamped////.
    var
        Opener: Codeunit "LT HE1 Opener";
    begin
        Initialize();
        Opener.OpenCA('G1');
        Check('shown', 'name=A/Resolved/Stamped// part=Resolved/Stamped/A remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped////;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', '', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleBV')]
    procedure NewLine_SortedLiteralRelationWideLaterEditableSetFalseByVar_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation wide later editable set false by var: BC saves the row as A/Resolved/Stamped/V/Value V/Applied/Checked.
    var
        Opener: Codeunit "LT HE1 Opener";
    begin
        Initialize();
        Opener.OpenBV('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleBV')]
    procedure NewLine_SortedLiteralRelationWideLaterEditableSetFalseByVarWithRelatedRowOfTheLine_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation wide later editable set false by var with related row of the line: BC saves the row as A/Resolved/Stamped/V/Value V/Applied/Checked.
    var
        Opener: Codeunit "LT HE1 Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.OpenBV('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleBV')]
    procedure NewLine_SortedLiteralRelationWideLaterEditableSetFalseByVarWithRelatedRowInactive_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation wide later editable set false by var with related row inactive: BC saves the row as A/Resolved/Stamped/V/Value V/Applied/Checked.
    var
        Opener: Codeunit "LT HE1 Opener";
    begin
        Initialize();
        AddChoice(0, false, 'V');
        Opener.OpenBV('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleBV')]
    procedure NewLine_SortedLiteralRelationWideLaterEditableSetFalseByVarWithRelatedRowOfOtherLine_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation wide later editable set false by var with related row of other line: BC saves the row as A/Resolved/Stamped/V/Value V/Applied/Checked.
    var
        Opener: Codeunit "LT HE1 Opener";
    begin
        Initialize();
        AddChoice(1, true, 'V');
        Opener.OpenBV('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleBV')]
    procedure NewLine_SortedLiteralRelationWideLaterEditableSetFalseByVarWithRelatedRowOfTheLineInOtherCase_KeepsTypedValue()
    // CLAIM: sorted literal relation wide later editable set false by var with related row of the line in other case: BC saves the row as A/Resolved/Stamped/V/Value V/Applied/Checked.
    var
        Opener: Codeunit "LT HE1 Opener";
    begin
        Initialize();
        AddChoice(0, true, 'v');
        Opener.OpenBV('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleBV')]
    procedure NewLine_SortedLiteralRelationWideLaterEditableSetFalseByVarWithRelatedRowOfTheLineStartsWithTyped_KeepsTypedValue()
    // CLAIM: sorted literal relation wide later editable set false by var with related row of the line starts with typed: BC saves the row as A/Resolved/Stamped/V/Value V/Applied/Checked.
    var
        Opener: Codeunit "LT HE1 Opener";
    begin
        Initialize();
        AddChoice(0, true, 'VX');
        Opener.OpenBV('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleBVNoCall')]
    procedure NewLine_SortedLiteralRelationWideLaterEditableSetFalseByVarNoValueCall_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation wide later editable set false by var no value call: BC saves the row as A/Resolved/Stamped////.
    var
        Opener: Codeunit "LT HE1 Opener";
    begin
        Initialize();
        Opener.OpenBV('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped////;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', '', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleAG')]
    procedure NewLine_SortedLiteralRelationWideLaterEditableTrueInAGR_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation wide later editable true in agr: BC saves the row as A/Resolved/Stamped/V/Value V/Applied/Checked.
    var
        Opener: Codeunit "LT HE1 Opener";
    begin
        Initialize();
        Opener.OpenAG('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleAG')]
    procedure NewLine_SortedLiteralRelationWideLaterEditableTrueInAGRWithRelatedRowOfTheLine_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation wide later editable true in agr with related row of the line: BC saves the row as A/Resolved/Stamped/V/Value V/Applied/Checked.
    var
        Opener: Codeunit "LT HE1 Opener";
    begin
        Initialize();
        AddChoice(0, true, 'V');
        Opener.OpenAG('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleAG')]
    procedure NewLine_SortedLiteralRelationWideLaterEditableTrueInAGRWithRelatedRowInactive_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation wide later editable true in agr with related row inactive: BC saves the row as A/Resolved/Stamped/V/Value V/Applied/Checked.
    var
        Opener: Codeunit "LT HE1 Opener";
    begin
        Initialize();
        AddChoice(0, false, 'V');
        Opener.OpenAG('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleAG')]
    procedure NewLine_SortedLiteralRelationWideLaterEditableTrueInAGRWithRelatedRowOfOtherLine_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation wide later editable true in agr with related row of other line: BC saves the row as A/Resolved/Stamped/V/Value V/Applied/Checked.
    var
        Opener: Codeunit "LT HE1 Opener";
    begin
        Initialize();
        AddChoice(1, true, 'V');
        Opener.OpenAG('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleAG')]
    procedure NewLine_SortedLiteralRelationWideLaterEditableTrueInAGRWithRelatedRowOfTheLineInOtherCase_KeepsTypedValue()
    // CLAIM: sorted literal relation wide later editable true in agr with related row of the line in other case: BC saves the row as A/Resolved/Stamped/V/Value V/Applied/Checked.
    var
        Opener: Codeunit "LT HE1 Opener";
    begin
        Initialize();
        AddChoice(0, true, 'v');
        Opener.OpenAG('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleAG')]
    procedure NewLine_SortedLiteralRelationWideLaterEditableTrueInAGRWithRelatedRowOfTheLineStartsWithTyped_KeepsTypedValue()
    // CLAIM: sorted literal relation wide later editable true in agr with related row of the line starts with typed: BC saves the row as A/Resolved/Stamped/V/Value V/Applied/Checked.
    var
        Opener: Codeunit "LT HE1 Opener";
    begin
        Initialize();
        AddChoice(0, true, 'VX');
        Opener.OpenAG('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A value=A/Resolved/Stamped/V/Value V/Applied/Checked/Noted part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped/V/Value V/Applied/Checked;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', 'Value V;', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleAGNoCall')]
    procedure NewLine_SortedLiteralRelationWideLaterEditableTrueInAGRNoValueCall_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation wide later editable true in agr no value call: BC saves the row as A/Resolved/Stamped////.
    var
        Opener: Codeunit "LT HE1 Opener";
    begin
        Initialize();
        Opener.OpenAG('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped////;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', '', Stamps());
    end;

    [ModalPageHandler]
    procedure HandleEF(var Lines: TestPage "LT HE1 EF Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Shown += 'remark=' + Lines.Remark.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HandleEFNoCall(var Lines: TestPage "LT HE1 EF Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Shown += 'remark=' + Lines.Remark.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HandleTF(var Lines: TestPage "LT HE1 TF Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Shown += 'remark=' + Lines.Remark.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HandleTFNoCall(var Lines: TestPage "LT HE1 TF Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Shown += 'remark=' + Lines.Remark.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HandleAX(var Lines: TestPage "LT HE1 AX Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Shown += 'remark=' + Lines.Remark.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HandleAXNoCall(var Lines: TestPage "LT HE1 AX Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Shown += 'remark=' + Lines.Remark.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HandleCA(var Lines: TestPage "LT HE1 CA Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Shown += 'remark=' + Lines.Remark.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HandleCANoCall(var Lines: TestPage "LT HE1 CA Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Shown += 'remark=' + Lines.Remark.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HandleBV(var Lines: TestPage "LT HE1 BV Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Shown += 'remark=' + Lines.Remark.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HandleBVNoCall(var Lines: TestPage "LT HE1 BV Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Shown += 'remark=' + Lines.Remark.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HandleAG(var Lines: TestPage "LT HE1 AG Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Value.SetValue(TypedValue);
        Shown += 'value=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Shown += 'remark=' + Lines.Remark.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HandleAGNoCall(var Lines: TestPage "LT HE1 AG Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Shown += 'remark=' + Lines.Remark.Value() + ' ';
        Lines.OK().Invoke();
    end;

    local procedure Initialize()
    var
        Line: Record "LT HE1 Line";
        Detail: Record "LT HE1 Detail";
        Stamp: Record "LT HE1 Stamp";
        Choice: Record "LT HE1 Choice";
    begin
        Line.DeleteAll();
        Detail.DeleteAll();
        Stamp.DeleteAll();
        Choice.DeleteAll();
        Commit();
        Shown := '';
        TypedValue := 'V';
    end;

    local procedure Rows() Result: Text
    var
        Line: Record "LT HE1 Line";
    begin
        Line.SetRange("Group Code", 'G1');
        if Line.FindSet() then
            repeat
                Result += Line.Name + '/' + Line.Note + '/' + Line.Mark + '/' + Line.Value + '/' + Line.Shown + '/' + Line.Status + '/' + Line.Checked + ';';
            until Line.Next() = 0;
    end;

    local procedure Details() Result: Text
    var
        Detail: Record "LT HE1 Detail";
    begin
        if Detail.FindSet() then
            repeat
                Result += Detail.Text + ';';
            until Detail.Next() = 0;
    end;

    local procedure Stamps() Result: Text
    var
        Stamp: Record "LT HE1 Stamp";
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
        Line: Record "LT HE1 Line";
        Choice: Record "LT HE1 Choice";
    begin
        Line."Group Code" := 'G0';
        Line.Insert();
        Choice."Group Code" := 'G1';
        Choice."Line Entry No." := Line."Entry No." + 1 + Offset;
        Choice.Value := Value;
        Choice.Active := Active;
        Choice.Insert();
        Line.Delete();
        Commit();
    end;

    // Whether the choice row's line is the line the page saved: same or other.
    local procedure ChoiceLine(): Text
    var
        Line: Record "LT HE1 Line";
        Choice: Record "LT HE1 Choice";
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
