// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-editable-property
// Scope: in-scope
// local object: List pages with page code and three CardPart FactBoxes whose third enqueues a page background task,
//   whose table field's OnValidate inserts the page's new line, with a sorted SourceTableView, a TableRelation and a
//   field control with Editable = true and Style = None as literals, with a SetValue into another control than Value
//   after Name, are what is under test
// Fixtures used: own tables, pages and codeunits 65492 to 65500, 66252 to 66255, 66257 to 66269, 66271 to 66283, 66285
//   to 66297, test codeunits 66256, 66270, 66284, 66298; the fixtures are local copies of the pages they are taken from,
//   so that this file does not depend on another pull request's fixture changes
// Probe (al-runner issue 10348): the Shown control pages (SC: Shown before Value; CA: Shown after Value) of the sections
//   LT WF0, LT TF0, LT UF0 and LT VF0 of the files
//   ListNewLineExtraCodeCodedSortedViewLiteralRelation{Landing,Later,Wide,WideLater}Shapes.al (pull requests 1967, 1964,
//   1965, 1966).
// Fact: On each of the four pages, New, Name, then one SetValue into another control than Value, the readings and OK:
//   Shown, which has an OnValidate of its own, on the SC and the CA page; Note, which has no code, and Remark, which
//   carries the literals, on the SC page.
// Result: Business Central saves the row in every test: Shown as typed with Status 'Seen' and Value blank; Note as typed.
//   After typing into Remark, the Remark control shows 'R'. The same on BC 27.5, 28.5 and 29.0.
// Not measured: the saved Remark; typing into another control (Mark, Status, Checked, Kind); two such calls, or one of them beside a
//   SetValue into Value; Note or Remark on the CA pages; the five relation cells of each section; pages without Shown's
//   own OnValidate.
// BC versions: 27.5+
// The fixtures of the LT WF0 pages of ListNewLineExtraCodeCodedSortedViewLiteralRelationLandingShapes.al once more.
table 65492 "LT HG1 Line"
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
        field(6; Value; Text[30]) { }
        field(7; Shown; Text[30]) { }
        field(8; Status; Text[10]) { }
        field(9; "Sort No."; Integer) { }
        field(10; Remark; Text[30]) { }
    }

    keys
    {
        key(PK; "Group Code", "Entry No.") { Clustered = true; }
        key(BySort; "Group Code", "Sort No.") { }
    }

    // Numbers a new line after the last line of its group.
    trigger OnInsert()
    var
        Last: Record "LT HG1 Line";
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
        Detail: Record "LT HG1 Detail";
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

table 65493 "LT HG1 Detail"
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

table 65494 "LT HG1 Stamp"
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

table 65495 "LT HG1 Tag"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Blocked; Boolean) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

codeunit 65496 "LT HG1 Applier"
{
    procedure Apply(var Line: Record "LT HG1 Line")
    begin
        Line.Status := 'Applied';
        Line.Modify();
    end;
}

codeunit 65497 "LT HG1 Stamper"
{
    procedure Stamp(Line: Record "LT HG1 Line")
    var
        Stamp: Record "LT HG1 Stamp";
    begin
        Stamp.Init();
        Stamp."Line Entry No." := Line."Entry No.";
        Stamp.Text := Line.Shown;
        Stamp.Insert();
    end;
}

page 65498 "LT HG1 Info"
{
    PageType = CardPart;
    SourceTable = "LT HG1 Line";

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

page 65499 "LT HG1 Picture"
{
    PageType = CardPart;
    SourceTable = "LT HG1 Line";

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

page 65500 "LT HG1 Usage"
{
    PageType = CardPart;
    SourceTable = "LT HG1 Line";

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
        CurrPage.EnqueueBackgroundTask(TaskId, Codeunit::"LT HG1 Usage Task", Parameters);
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

codeunit 66252 "LT HG1 Usage Task"
{
    trigger OnRun()
    var
        Detail: Record "LT HG1 Detail";
        EntryNo: Integer;
        Results: Dictionary of [Text, Text];
    begin
        Evaluate(EntryNo, Page.GetBackgroundParameters().Get('Entry'));
        Detail.SetRange("Line Entry No.", EntryNo);
        Results.Add('Count', Format(Detail.Count()));
        Page.SetBackgroundTaskResult(Results);
    end;
}

page 66253 "LT HG1 SC Lines"
{
    PageType = List;
    SourceTable = "LT HG1 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;
                    TableRelation = "LT HG1 Tag".Name where(Blocked = const(false));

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
                field(Shown; Rec.Shown)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Status := 'Seen';
                    end;
                }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT HG1 Stamper";
                        Applier: Codeunit "LT HG1 Applier";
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
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT HG1 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT HG1 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT HG1 Usage")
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
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT HG1 Line")
    var
        Other: Record "LT HG1 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        Kind: Text;
}

page 66254 "LT HG1 CA Lines"
{
    PageType = List;
    SourceTable = "LT HG1 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;
                    TableRelation = "LT HG1 Tag".Name where(Blocked = const(false));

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

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT HG1 Stamper";
                        Applier: Codeunit "LT HG1 Applier";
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
                        Rec.Status := 'Seen';
                    end;
                }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT HG1 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT HG1 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT HG1 Usage")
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
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT HG1 Line")
    var
        Other: Record "LT HG1 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        Kind: Text;
}

codeunit 66255 "LT HG1 Opener"
{
    procedure OpenSC(GroupCode: Code[10])
    var
        Line: Record "LT HG1 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT HG1 SC Lines", Line);
    end;

    procedure OpenCA(GroupCode: Code[10])
    var
        Line: Record "LT HG1 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT HG1 CA Lines", Line);
    end;
}

codeunit 66256 "LT HG1 Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Shown: Text;
        TypedValue: Text;

    [Test]
    [HandlerFunctions('HandleSCShown')]
    procedure NewLine_SortedLiteralRelationTypingIntoShownWithItsOnValidateShownBeforeValue_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation typing into shown with its on validate shown before value: BC saves the row as A/Resolved/Stamped//S/Seen.
    var
        Opener: Codeunit "LT HG1 Opener";
    begin
        Initialize();
        Opener.OpenSC('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A typed=A/Resolved/Stamped//S/Seen/Noted part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped//S/Seen;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', '', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleCAShown')]
    procedure NewLine_SortedLiteralRelationTypingIntoShownWithItsOnValidateShownAfterValue_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation typing into shown with its on validate shown after value: BC saves the row as A/Resolved/Stamped//S/Seen.
    var
        Opener: Codeunit "LT HG1 Opener";
    begin
        Initialize();
        Opener.OpenCA('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A typed=A/Resolved/Stamped//S/Seen/Noted part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped//S/Seen;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', '', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleSCNote')]
    procedure NewLine_SortedLiteralRelationTypingIntoNoteAfterName_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation typing into note after name: BC saves the row as A/N/Stamped///.
    var
        Opener: Codeunit "LT HG1 Opener";
    begin
        Initialize();
        Opener.OpenSC('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A typed=A/N/Stamped////Noted part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/N/Stamped///;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', '', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleSCRemark')]
    procedure NewLine_SortedLiteralRelationTypingIntoRemarkWithItsLiteralsAfterName_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation typing into remark with its literals after name: BC saves the row as A/Resolved/Stamped///.
    var
        Opener: Codeunit "LT HG1 Opener";
    begin
        Initialize();
        Opener.OpenSC('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A typed=A/Resolved/Stamped////Noted part=Resolved/Stamped/A usage=2 remark=R ', Shown);
        Check('rows', 'A/Resolved/Stamped///;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', '', Stamps());
    end;

    [ModalPageHandler]
    procedure HandleSCShown(var Lines: TestPage "LT HG1 SC Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Shown.SetValue('S');
        Shown += 'typed=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Shown += 'remark=' + Lines.Remark.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HandleCAShown(var Lines: TestPage "LT HG1 CA Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Shown.SetValue('S');
        Shown += 'typed=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Shown += 'remark=' + Lines.Remark.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HandleSCNote(var Lines: TestPage "LT HG1 SC Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Note.SetValue('N');
        Shown += 'typed=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Shown += 'remark=' + Lines.Remark.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HandleSCRemark(var Lines: TestPage "LT HG1 SC Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Remark.SetValue('R');
        Shown += 'typed=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Shown += 'remark=' + Lines.Remark.Value() + ' ';
        Lines.OK().Invoke();
    end;

    local procedure Initialize()
    var
        Line: Record "LT HG1 Line";
        Detail: Record "LT HG1 Detail";
        Stamp: Record "LT HG1 Stamp";
        Tag: Record "LT HG1 Tag";
    begin
        Line.DeleteAll();
        Detail.DeleteAll();
        Stamp.DeleteAll();
        Tag.DeleteAll();
        Commit();
        Shown := '';
        TypedValue := 'V';
    end;

    local procedure Rows() Result: Text
    var
        Line: Record "LT HG1 Line";
    begin
        Line.SetRange("Group Code", 'G1');
        if Line.FindSet() then
            repeat
                Result += Line.Name + '/' + Line.Note + '/' + Line.Mark + '/' + Line.Value + '/' + Line.Shown + '/' + Line.Status + ';';
            until Line.Next() = 0;
    end;

    local procedure Details() Result: Text
    var
        Detail: Record "LT HG1 Detail";
    begin
        if Detail.FindSet() then
            repeat
                Result += Detail.Text + ';';
            until Detail.Next() = 0;
    end;

    local procedure Stamps() Result: Text
    var
        Stamp: Record "LT HG1 Stamp";
    begin
        if Stamp.FindSet() then
            repeat
                Result += Stamp.Text + ';';
            until Stamp.Next() = 0;
    end;

    local procedure AddTag(EntryNo: Integer; Name: Text[30]; Blocked: Boolean)
    var
        Tag: Record "LT HG1 Tag";
    begin
        Tag."Entry No." := EntryNo;
        Tag.Name := Name;
        Tag.Blocked := Blocked;
        Tag.Insert();
        Commit();
    end;

    local procedure Check(What: Text; Expected: Text; Actual: Text)
    begin
        if Expected <> Actual then
            Error('%1: expected <%2>, found <%3>.', What, Expected, Actual);
    end;
}

// The fixtures of the LT TF0 pages of ListNewLineExtraCodeCodedSortedViewLiteralRelationLaterShapes.al once more.
table 66257 "LT HG2 Line"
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
        Last: Record "LT HG2 Line";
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
        Detail: Record "LT HG2 Detail";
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

table 66258 "LT HG2 Detail"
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

table 66259 "LT HG2 Stamp"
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

table 66260 "LT HG2 Choice"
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

codeunit 66261 "LT HG2 Applier"
{
    procedure Apply(var Line: Record "LT HG2 Line")
    begin
        Line.Status := 'Applied';
        Line.Modify();
    end;
}

codeunit 66262 "LT HG2 Stamper"
{
    procedure Stamp(Line: Record "LT HG2 Line")
    var
        Stamp: Record "LT HG2 Stamp";
    begin
        Stamp.Init();
        Stamp."Line Entry No." := Line."Entry No.";
        Stamp.Text := Line.Shown;
        Stamp.Insert();
    end;
}

page 66263 "LT HG2 Info"
{
    PageType = CardPart;
    SourceTable = "LT HG2 Line";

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

page 66264 "LT HG2 Picture"
{
    PageType = CardPart;
    SourceTable = "LT HG2 Line";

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

page 66265 "LT HG2 Usage"
{
    PageType = CardPart;
    SourceTable = "LT HG2 Line";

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
        CurrPage.EnqueueBackgroundTask(TaskId, Codeunit::"LT HG2 Usage Task", Parameters);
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

codeunit 66266 "LT HG2 Usage Task"
{
    trigger OnRun()
    var
        Detail: Record "LT HG2 Detail";
        EntryNo: Integer;
        Results: Dictionary of [Text, Text];
    begin
        Evaluate(EntryNo, Page.GetBackgroundParameters().Get('Entry'));
        Detail.SetRange("Line Entry No.", EntryNo);
        Results.Add('Count', Format(Detail.Count()));
        Page.SetBackgroundTaskResult(Results);
    end;
}

page 66267 "LT HG2 SC Lines"
{
    PageType = List;
    SourceTable = "LT HG2 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;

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
                field(Shown; Rec.Shown)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Status := 'Seen';
                    end;
                }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    TableRelation = "LT HG2 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), Active = const(true));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT HG2 Stamper";
                        Applier: Codeunit "LT HG2 Applier";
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
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT HG2 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT HG2 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT HG2 Usage")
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
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT HG2 Line")
    var
        Other: Record "LT HG2 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        Kind: Text;
}

page 66268 "LT HG2 CA Lines"
{
    PageType = List;
    SourceTable = "LT HG2 Line";
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;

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
                    TableRelation = "LT HG2 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), Active = const(true));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT HG2 Stamper";
                        Applier: Codeunit "LT HG2 Applier";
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
                        Rec.Status := 'Seen';
                    end;
                }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT HG2 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT HG2 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT HG2 Usage")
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
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT HG2 Line")
    var
        Other: Record "LT HG2 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        Kind: Text;
}

codeunit 66269 "LT HG2 Opener"
{
    procedure OpenSC(GroupCode: Code[10])
    var
        Line: Record "LT HG2 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT HG2 SC Lines", Line);
    end;

    procedure OpenCA(GroupCode: Code[10])
    var
        Line: Record "LT HG2 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT HG2 CA Lines", Line);
    end;
}

codeunit 66270 "LT HG2 Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Shown: Text;
        TypedValue: Text;

    [Test]
    [HandlerFunctions('HandleSCShown')]
    procedure NewLine_SortedLiteralRelationLaterTypingIntoShownWithItsOnValidateShownBeforeValue_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation later typing into shown with its on validate shown before value: BC saves the row as A/Resolved/Stamped//S/Seen/.
    var
        Opener: Codeunit "LT HG2 Opener";
    begin
        Initialize();
        Opener.OpenSC('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A typed=A/Resolved/Stamped//S/Seen//Noted part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped//S/Seen/;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', '', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleCAShown')]
    procedure NewLine_SortedLiteralRelationLaterTypingIntoShownWithItsOnValidateShownAfterValue_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation later typing into shown with its on validate shown after value: BC saves the row as A/Resolved/Stamped//S/Seen/.
    var
        Opener: Codeunit "LT HG2 Opener";
    begin
        Initialize();
        Opener.OpenCA('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A typed=A/Resolved/Stamped//S/Seen//Noted part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped//S/Seen/;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', '', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleSCNote')]
    procedure NewLine_SortedLiteralRelationLaterTypingIntoNoteAfterName_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation later typing into note after name: BC saves the row as A/N/Stamped////.
    var
        Opener: Codeunit "LT HG2 Opener";
    begin
        Initialize();
        Opener.OpenSC('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A typed=A/N/Stamped/////Noted part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/N/Stamped////;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', '', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleSCRemark')]
    procedure NewLine_SortedLiteralRelationLaterTypingIntoRemarkWithItsLiteralsAfterName_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation later typing into remark with its literals after name: BC saves the row as A/Resolved/Stamped////.
    var
        Opener: Codeunit "LT HG2 Opener";
    begin
        Initialize();
        Opener.OpenSC('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A typed=A/Resolved/Stamped/////Noted part=Resolved/Stamped/A usage=2 remark=R ', Shown);
        Check('rows', 'A/Resolved/Stamped////;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', '', Stamps());
    end;

    [ModalPageHandler]
    procedure HandleSCShown(var Lines: TestPage "LT HG2 SC Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Shown.SetValue('S');
        Shown += 'typed=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Shown += 'remark=' + Lines.Remark.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HandleCAShown(var Lines: TestPage "LT HG2 CA Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Shown.SetValue('S');
        Shown += 'typed=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Shown += 'remark=' + Lines.Remark.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HandleSCNote(var Lines: TestPage "LT HG2 SC Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Note.SetValue('N');
        Shown += 'typed=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Shown += 'remark=' + Lines.Remark.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HandleSCRemark(var Lines: TestPage "LT HG2 SC Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Remark.SetValue('R');
        Shown += 'typed=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Shown += 'remark=' + Lines.Remark.Value() + ' ';
        Lines.OK().Invoke();
    end;

    local procedure Initialize()
    var
        Line: Record "LT HG2 Line";
        Detail: Record "LT HG2 Detail";
        Stamp: Record "LT HG2 Stamp";
        Choice: Record "LT HG2 Choice";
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
        Line: Record "LT HG2 Line";
    begin
        Line.SetRange("Group Code", 'G1');
        if Line.FindSet() then
            repeat
                Result += Line.Name + '/' + Line.Note + '/' + Line.Mark + '/' + Line.Value + '/' + Line.Shown + '/' + Line.Status + '/' + Line.Checked + ';';
            until Line.Next() = 0;
    end;

    local procedure Details() Result: Text
    var
        Detail: Record "LT HG2 Detail";
    begin
        if Detail.FindSet() then
            repeat
                Result += Detail.Text + ';';
            until Detail.Next() = 0;
    end;

    local procedure Stamps() Result: Text
    var
        Stamp: Record "LT HG2 Stamp";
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
        Line: Record "LT HG2 Line";
        Choice: Record "LT HG2 Choice";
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
        Line: Record "LT HG2 Line";
        Choice: Record "LT HG2 Choice";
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

// The fixtures of the LT UF0 pages of ListNewLineExtraCodeCodedSortedViewLiteralRelationWideShapes.al once more.
table 66271 "LT HG3 Line"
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
        field(6; Value; Text[30]) { }
        field(7; Shown; Text[30]) { }
        field(8; Status; Text[10]) { }
        field(9; "Sort No."; Integer) { }
        field(10; Remark; Text[30]) { }
    }

    keys
    {
        key(PK; "Group Code", "Entry No.") { Clustered = true; }
        key(BySort; "Group Code", "Sort No.") { }
    }

    // Numbers a new line after the last line of its group.
    trigger OnInsert()
    var
        Last: Record "LT HG3 Line";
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
        Detail: Record "LT HG3 Detail";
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

table 66272 "LT HG3 Detail"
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

table 66273 "LT HG3 Stamp"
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

table 66274 "LT HG3 Tag"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Blocked; Boolean) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

codeunit 66275 "LT HG3 Applier"
{
    procedure Apply(var Line: Record "LT HG3 Line")
    begin
        Line.Status := 'Applied';
        Line.Modify();
    end;
}

codeunit 66276 "LT HG3 Stamper"
{
    procedure Stamp(Line: Record "LT HG3 Line")
    var
        Stamp: Record "LT HG3 Stamp";
    begin
        Stamp.Init();
        Stamp."Line Entry No." := Line."Entry No.";
        Stamp.Text := Line.Shown;
        Stamp.Insert();
    end;
}

page 66277 "LT HG3 Info"
{
    PageType = CardPart;
    SourceTable = "LT HG3 Line";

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

page 66278 "LT HG3 Picture"
{
    PageType = CardPart;
    SourceTable = "LT HG3 Line";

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

page 66279 "LT HG3 Usage"
{
    PageType = CardPart;
    SourceTable = "LT HG3 Line";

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
        CurrPage.EnqueueBackgroundTask(TaskId, Codeunit::"LT HG3 Usage Task", Parameters);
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

codeunit 66280 "LT HG3 Usage Task"
{
    trigger OnRun()
    var
        Detail: Record "LT HG3 Detail";
        EntryNo: Integer;
        Results: Dictionary of [Text, Text];
    begin
        Evaluate(EntryNo, Page.GetBackgroundParameters().Get('Entry'));
        Detail.SetRange("Line Entry No.", EntryNo);
        Results.Add('Count', Format(Detail.Count()));
        Page.SetBackgroundTaskResult(Results);
    end;
}

page 66281 "LT HG3 SC Lines"
{
    PageType = List;
    SourceTable = "LT HG3 Line";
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
                    StyleExpr = Rec.Status;
                    ToolTip = 'Specifies the name.';
                    TableRelation = "LT HG3 Tag".Name where(Blocked = const(false));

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
                field(Shown; Rec.Shown)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Status := 'Seen';
                    end;
                }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT HG3 Stamper";
                        Applier: Codeunit "LT HG3 Applier";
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
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT HG3 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT HG3 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT HG3 Usage")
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
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT HG3 Line")
    var
        Other: Record "LT HG3 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        Kind: Text;
}

page 66282 "LT HG3 CA Lines"
{
    PageType = List;
    SourceTable = "LT HG3 Line";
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
                    StyleExpr = Rec.Status;
                    ToolTip = 'Specifies the name.';
                    TableRelation = "LT HG3 Tag".Name where(Blocked = const(false));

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

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT HG3 Stamper";
                        Applier: Codeunit "LT HG3 Applier";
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
                        Rec.Status := 'Seen';
                    end;
                }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT HG3 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT HG3 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT HG3 Usage")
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
        Kind := '';
        if Opened and (Rec.Note <> '') then
            Kind := 'Noted';
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    local procedure StampMark(Line: Record "LT HG3 Line")
    var
        Other: Record "LT HG3 Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Mark := 'Stamped';
        Other.Modify();
    end;

    var
        Opened: Boolean;
        Kind: Text;
}

codeunit 66283 "LT HG3 Opener"
{
    procedure OpenSC(GroupCode: Code[10])
    var
        Line: Record "LT HG3 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT HG3 SC Lines", Line);
    end;

    procedure OpenCA(GroupCode: Code[10])
    var
        Line: Record "LT HG3 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT HG3 CA Lines", Line);
    end;
}

codeunit 66284 "LT HG3 Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Shown: Text;
        TypedValue: Text;

    [Test]
    [HandlerFunctions('HandleSCShown')]
    procedure NewLine_SortedLiteralRelationWideTypingIntoShownWithItsOnValidateShownBeforeValue_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation wide typing into shown with its on validate shown before value: BC saves the row as A/Resolved/Stamped//S/Seen.
    var
        Opener: Codeunit "LT HG3 Opener";
    begin
        Initialize();
        AddTag(1, 'A', false);
        Opener.OpenSC('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A typed=A/Resolved/Stamped//S/Seen/Noted part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped//S/Seen;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', '', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleCAShown')]
    procedure NewLine_SortedLiteralRelationWideTypingIntoShownWithItsOnValidateShownAfterValue_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation wide typing into shown with its on validate shown after value: BC saves the row as A/Resolved/Stamped//S/Seen.
    var
        Opener: Codeunit "LT HG3 Opener";
    begin
        Initialize();
        AddTag(1, 'A', false);
        Opener.OpenCA('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A typed=A/Resolved/Stamped//S/Seen/Noted part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped//S/Seen;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', '', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleSCNote')]
    procedure NewLine_SortedLiteralRelationWideTypingIntoNoteAfterName_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation wide typing into note after name: BC saves the row as A/N/Stamped///.
    var
        Opener: Codeunit "LT HG3 Opener";
    begin
        Initialize();
        AddTag(1, 'A', false);
        Opener.OpenSC('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A typed=A/N/Stamped////Noted part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/N/Stamped///;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', '', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleSCRemark')]
    procedure NewLine_SortedLiteralRelationWideTypingIntoRemarkWithItsLiteralsAfterName_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation wide typing into remark with its literals after name: BC saves the row as A/Resolved/Stamped///.
    var
        Opener: Codeunit "LT HG3 Opener";
    begin
        Initialize();
        AddTag(1, 'A', false);
        Opener.OpenSC('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A typed=A/Resolved/Stamped////Noted part=Resolved/Stamped/A usage=2 remark=R ', Shown);
        Check('rows', 'A/Resolved/Stamped///;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', '', Stamps());
    end;

    [ModalPageHandler]
    procedure HandleSCShown(var Lines: TestPage "LT HG3 SC Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Shown.SetValue('S');
        Shown += 'typed=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Shown += 'remark=' + Lines.Remark.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HandleCAShown(var Lines: TestPage "LT HG3 CA Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Shown.SetValue('S');
        Shown += 'typed=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Shown += 'remark=' + Lines.Remark.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HandleSCNote(var Lines: TestPage "LT HG3 SC Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Note.SetValue('N');
        Shown += 'typed=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Shown += 'remark=' + Lines.Remark.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HandleSCRemark(var Lines: TestPage "LT HG3 SC Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Remark.SetValue('R');
        Shown += 'typed=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Shown += 'remark=' + Lines.Remark.Value() + ' ';
        Lines.OK().Invoke();
    end;

    local procedure Initialize()
    var
        Line: Record "LT HG3 Line";
        Detail: Record "LT HG3 Detail";
        Stamp: Record "LT HG3 Stamp";
        Tag: Record "LT HG3 Tag";
    begin
        Line.DeleteAll();
        Detail.DeleteAll();
        Stamp.DeleteAll();
        Tag.DeleteAll();
        Commit();
        Shown := '';
        TypedValue := 'V';
    end;

    local procedure Rows() Result: Text
    var
        Line: Record "LT HG3 Line";
    begin
        Line.SetRange("Group Code", 'G1');
        if Line.FindSet() then
            repeat
                Result += Line.Name + '/' + Line.Note + '/' + Line.Mark + '/' + Line.Value + '/' + Line.Shown + '/' + Line.Status + ';';
            until Line.Next() = 0;
    end;

    local procedure Details() Result: Text
    var
        Detail: Record "LT HG3 Detail";
    begin
        if Detail.FindSet() then
            repeat
                Result += Detail.Text + ';';
            until Detail.Next() = 0;
    end;

    local procedure Stamps() Result: Text
    var
        Stamp: Record "LT HG3 Stamp";
    begin
        if Stamp.FindSet() then
            repeat
                Result += Stamp.Text + ';';
            until Stamp.Next() = 0;
    end;

    local procedure AddTag(EntryNo: Integer; Name: Text[30]; Blocked: Boolean)
    var
        Tag: Record "LT HG3 Tag";
    begin
        Tag."Entry No." := EntryNo;
        Tag.Name := Name;
        Tag.Blocked := Blocked;
        Tag.Insert();
        Commit();
    end;

    local procedure Check(What: Text; Expected: Text; Actual: Text)
    begin
        if Expected <> Actual then
            Error('%1: expected <%2>, found <%3>.', What, Expected, Actual);
    end;
}

// The fixtures of the LT VF0 pages of ListNewLineExtraCodeCodedSortedViewLiteralRelationWideLaterShapes.al once more.
table 66285 "LT HG4 Line"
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
        Last: Record "LT HG4 Line";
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
        Detail: Record "LT HG4 Detail";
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

table 66286 "LT HG4 Detail"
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

table 66287 "LT HG4 Stamp"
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

table 66288 "LT HG4 Choice"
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

codeunit 66289 "LT HG4 Applier"
{
    procedure Apply(var Line: Record "LT HG4 Line")
    begin
        Line.Status := 'Applied';
        Line.Modify();
    end;
}

codeunit 66290 "LT HG4 Stamper"
{
    procedure Stamp(Line: Record "LT HG4 Line")
    var
        Stamp: Record "LT HG4 Stamp";
    begin
        Stamp.Init();
        Stamp."Line Entry No." := Line."Entry No.";
        Stamp.Text := Line.Shown;
        Stamp.Insert();
    end;
}

page 66291 "LT HG4 Info"
{
    PageType = CardPart;
    SourceTable = "LT HG4 Line";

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

page 66292 "LT HG4 Picture"
{
    PageType = CardPart;
    SourceTable = "LT HG4 Line";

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

page 66293 "LT HG4 Usage"
{
    PageType = CardPart;
    SourceTable = "LT HG4 Line";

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
        CurrPage.EnqueueBackgroundTask(TaskId, Codeunit::"LT HG4 Usage Task", Parameters);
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

codeunit 66294 "LT HG4 Usage Task"
{
    trigger OnRun()
    var
        Detail: Record "LT HG4 Detail";
        EntryNo: Integer;
        Results: Dictionary of [Text, Text];
    begin
        Evaluate(EntryNo, Page.GetBackgroundParameters().Get('Entry'));
        Detail.SetRange("Line Entry No.", EntryNo);
        Results.Add('Count', Format(Detail.Count()));
        Page.SetBackgroundTaskResult(Results);
    end;
}

page 66295 "LT HG4 SC Lines"
{
    PageType = List;
    SourceTable = "LT HG4 Line";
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
                field(Shown; Rec.Shown)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Status := 'Seen';
                    end;
                }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    Editable = ValueEditable;
                    Lookup = false;
                    ToolTip = 'Specifies the value.';
                    TableRelation = "LT HG4 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), Active = const(true));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT HG4 Stamper";
                        Applier: Codeunit "LT HG4 Applier";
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
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT HG4 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT HG4 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT HG4 Usage")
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

    local procedure StampMark(Line: Record "LT HG4 Line")
    var
        Other: Record "LT HG4 Line";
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

page 66296 "LT HG4 CA Lines"
{
    PageType = List;
    SourceTable = "LT HG4 Line";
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
                    TableRelation = "LT HG4 Choice".Value where("Group Code" = field("Group Code"), "Line Entry No." = field("Entry No."), Active = const(true));

                    trigger OnValidate()
                    var
                        Stamper: Codeunit "LT HG4 Stamper";
                        Applier: Codeunit "LT HG4 Applier";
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
                        Rec.Status := 'Seen';
                    end;
                }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Checked; Rec.Checked) { ApplicationArea = All; }
                field(Kind; Kind) { ApplicationArea = All; Editable = false; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT HG4 Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Picture; "LT HG4 Picture")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
            part(Usage; "LT HG4 Usage")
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

    local procedure StampMark(Line: Record "LT HG4 Line")
    var
        Other: Record "LT HG4 Line";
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

codeunit 66297 "LT HG4 Opener"
{
    procedure OpenSC(GroupCode: Code[10])
    var
        Line: Record "LT HG4 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT HG4 SC Lines", Line);
    end;

    procedure OpenCA(GroupCode: Code[10])
    var
        Line: Record "LT HG4 Line";
    begin
        Line.SetRange("Group Code", GroupCode);
        Page.RunModal(Page::"LT HG4 CA Lines", Line);
    end;
}

codeunit 66298 "LT HG4 Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Shown: Text;
        TypedValue: Text;

    [Test]
    [HandlerFunctions('HandleSCShown')]
    procedure NewLine_SortedLiteralRelationWideLaterTypingIntoShownWithItsOnValidateShownBeforeValue_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation wide later typing into shown with its on validate shown before value: BC saves the row as A/Resolved/Stamped//S/Seen/.
    var
        Opener: Codeunit "LT HG4 Opener";
    begin
        Initialize();
        Opener.OpenSC('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A typed=A/Resolved/Stamped//S/Seen//Noted part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped//S/Seen/;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', '', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleCAShown')]
    procedure NewLine_SortedLiteralRelationWideLaterTypingIntoShownWithItsOnValidateShownAfterValue_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation wide later typing into shown with its on validate shown after value: BC saves the row as A/Resolved/Stamped//S/Seen/.
    var
        Opener: Codeunit "LT HG4 Opener";
    begin
        Initialize();
        Opener.OpenCA('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A typed=A/Resolved/Stamped//S/Seen//Noted part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/Resolved/Stamped//S/Seen/;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', '', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleSCNote')]
    procedure NewLine_SortedLiteralRelationWideLaterTypingIntoNoteAfterName_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation wide later typing into note after name: BC saves the row as A/N/Stamped////.
    var
        Opener: Codeunit "LT HG4 Opener";
    begin
        Initialize();
        Opener.OpenSC('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A typed=A/N/Stamped/////Noted part=Resolved/Stamped/A usage=2 remark= ', Shown);
        Check('rows', 'A/N/Stamped////;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', '', Stamps());
    end;

    [Test]
    [HandlerFunctions('HandleSCRemark')]
    procedure NewLine_SortedLiteralRelationWideLaterTypingIntoRemarkWithItsLiteralsAfterName_ShowsAndSavesTheRow()
    // CLAIM: sorted literal relation wide later typing into remark with its literals after name: BC saves the row as A/Resolved/Stamped////.
    var
        Opener: Codeunit "LT HG4 Opener";
    begin
        Initialize();
        Opener.OpenSC('G1');
        Check('shown', 'name=A/Resolved/Stamped//Noted part=Resolved/Stamped/A typed=A/Resolved/Stamped/////Noted part=Resolved/Stamped/A usage=2 remark=R ', Shown);
        Check('rows', 'A/Resolved/Stamped////;', Rows());
        Check('details', 'A1;A2;', Details());
        Check('stamps', '', Stamps());
    end;

    [ModalPageHandler]
    procedure HandleSCShown(var Lines: TestPage "LT HG4 SC Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Shown.SetValue('S');
        Shown += 'typed=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Shown += 'remark=' + Lines.Remark.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HandleCAShown(var Lines: TestPage "LT HG4 CA Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Shown.SetValue('S');
        Shown += 'typed=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Shown += 'remark=' + Lines.Remark.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HandleSCNote(var Lines: TestPage "LT HG4 SC Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Note.SetValue('N');
        Shown += 'typed=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Shown += 'remark=' + Lines.Remark.Value() + ' ';
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HandleSCRemark(var Lines: TestPage "LT HG4 SC Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        Shown += 'name=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' ';
        Lines.Remark.SetValue('R');
        Shown += 'typed=' + Lines.Name.Value() + '/' + Lines.Note.Value() + '/' + Lines.Mark.Value() + '/' + Lines.Value.Value() + '/' + Lines.Shown.Value() + '/' + Lines.Status.Value() + '/' + Lines.Checked.Value() + '/' + Lines.Kind.Value();
        Shown += ' part=' + Lines.Info.Note.Value() + '/' + Lines.Info.Mark.Value() + '/' + Lines.Info.Info.Value() + ' usage=' + Lines.Usage.Usage.Value() + ' ';
        Shown += 'remark=' + Lines.Remark.Value() + ' ';
        Lines.OK().Invoke();
    end;

    local procedure Initialize()
    var
        Line: Record "LT HG4 Line";
        Detail: Record "LT HG4 Detail";
        Stamp: Record "LT HG4 Stamp";
        Choice: Record "LT HG4 Choice";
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
        Line: Record "LT HG4 Line";
    begin
        Line.SetRange("Group Code", 'G1');
        if Line.FindSet() then
            repeat
                Result += Line.Name + '/' + Line.Note + '/' + Line.Mark + '/' + Line.Value + '/' + Line.Shown + '/' + Line.Status + '/' + Line.Checked + ';';
            until Line.Next() = 0;
    end;

    local procedure Details() Result: Text
    var
        Detail: Record "LT HG4 Detail";
    begin
        if Detail.FindSet() then
            repeat
                Result += Detail.Text + ';';
            until Detail.Next() = 0;
    end;

    local procedure Stamps() Result: Text
    var
        Stamp: Record "LT HG4 Stamp";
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
        Line: Record "LT HG4 Line";
        Choice: Record "LT HG4 Choice";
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
        Line: Record "LT HG4 Line";
        Choice: Record "LT HG4 Choice";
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
