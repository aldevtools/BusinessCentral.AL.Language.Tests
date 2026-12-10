// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// local object: the List pages, their triggers and controls, the table field that inserts the page's new line and the log are what is
//   under test; the test codeunit is "NRU Update No Row Tests" (63130) in ListNoRowUpdate.al, which describes the cells and results.
// Objects: enum 63100, tables 63101 and 63114, log codeunit 63102 (SingleInstance, used only by codeunit 63130), pages 63103 to 63113
//   (List pages) and 63120 (CardPart FactBox), codeunit 63121 (page background task).
// BC versions: 27, 28, 29
enum 63100 "NRU Source"
{
    Extensible = false;

    value(0; None) { }
    value(1; Manual) { }
    value(2; Copied) { }
}

// The page's lines: a group and an AutoIncrement entry number as key, a sort number for the sorted pages. The table field Name
// inserts the line itself when it is not stored yet.
table 63101 "NRU Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Group Code"; Code[10]) { }
        field(2; "Entry No."; Integer) { AutoIncrement = true; }
        field(3; Name; Text[30])
        {
            trigger OnValidate()
            var
                Log: Codeunit "NRU Log";
            begin
                Log.Add('T.V(' + Name + ')');
                if "Entry No." = 0 then
                    Insert(true);
            end;
        }
        field(4; Value; Text[30]) { }
        field(5; "Sort No."; Integer) { }
        field(6; Remark; Text[30]) { }
        field(7; Comment; Text[30]) { }
        field(8; Hint; Text[30]) { }
        field(9; Source; Enum "NRU Source") { }
        field(10; Status; Text[10]) { }
    }

    keys
    {
        key(PK; "Group Code", "Entry No.") { Clustered = true; }
        key(BySort; "Group Code", "Sort No.") { }
    }

    trigger OnInsert()
    var
        Log: Codeunit "NRU Log";
    begin
        if "Sort No." = 0 then
            "Sort No." := Log.InsertSort();
        Log.Add('T.I(' + Name + ')');
    end;

    trigger OnModify()
    var
        Log: Codeunit "NRU Log";
    begin
        Log.Add('T.M(' + Name + '/' + Value + ')');
    end;
}

table 63114 "NRU Tag"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[10]) { }
        field(2; Blocked; Boolean) { }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}

codeunit 63102 "NRU Log"
{
    SingleInstance = true;

    var
        Buffer: Text;
        UpdateMode: Integer;
        SortNo: Integer;
        GroupCode: Code[10];
        RowCount: Integer;

    procedure Reset(NewMode: Integer; NewSortNo: Integer; NewGroup: Code[10]; NewRowCount: Integer)
    begin
        Buffer := '';
        UpdateMode := NewMode;
        SortNo := NewSortNo;
        GroupCode := NewGroup;
        RowCount := NewRowCount;
    end;

    procedure Add(Entry: Text)
    begin
        Buffer += Entry + ';';
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Buffer;
        Buffer := '';
        exit(Result);
    end;

    procedure Mode(): Integer
    begin
        exit(UpdateMode);
    end;

    procedure InsertSort(): Integer
    begin
        exit(SortNo);
    end;

    procedure Group(): Code[10]
    begin
        exit(GroupCode);
    end;

    procedure InsertCount(): Integer
    begin
        exit(RowCount);
    end;

    procedure Bool(Value: Boolean): Text
    begin
        if Value then
            exit('T');
        exit('F');
    end;
}

// FactBox with a cuegroup whose field declares DrillDown and Style, enqueuing its page background task through a local procedure.
page 63120 "NRU Cue Part"
{
    PageType = CardPart;
    SourceTable = "NRU Line";

    layout
    {
        area(Content)
        {
            cuegroup(Counts)
            {
                field(Hits; Hits)
                {
                    ApplicationArea = All;
                    DrillDown = true;
                    Style = Unfavorable;

                    trigger OnDrillDown()
                    begin
                        Hits := 0;
                    end;
                }
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        EnqueueCount();
    end;

    local procedure EnqueueCount()
    var
        Parameters: Dictionary of [Text, Text];
    begin
        if Rec."Entry No." = 0 then
            exit;
        Parameters.Add('Entry', Format(Rec."Entry No."));
        CurrPage.EnqueueBackgroundTask(TaskId, Codeunit::"NRU Count Task", Parameters);
    end;

    trigger OnPageBackgroundTaskCompleted(CompletedTaskId: Integer; Results: Dictionary of [Text, Text])
    begin
        if CompletedTaskId = TaskId then
            Evaluate(Hits, Results.Get('Count'));
    end;

    var
        TaskId: Integer;
        Hits: Integer;
}

codeunit 63121 "NRU Count Task"
{
    trigger OnRun()
    var
        Results: Dictionary of [Text, Text];
    begin
        Results.Add('Count', '1');
        Page.SetBackgroundTaskResult(Results);
    end;
}

page 63103 "NRU List"
{
    PageType = List;
    SourceTable = "NRU Line";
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
                        Log.Add('P.V(' + Log.Bool(Rec."Entry No." <> 0) + ')');
                        case Log.Mode() of
                            0:
                                CurrPage.Update();
                            1:
                                CurrPage.Update(false);
                            2:
                                CurrPage.Update(true);
                            3:
                                begin
                                    CurrPage.SaveRecord();
                                    CurrPage.Update(false);
                                end;
                            4:
                                begin
                                    CurrPage.SaveRecord();
                                    CurrPage.Update(true);
                                end;
                        end;
                        Log.Add('P.V.end(' + Rec.Name + ')');
                    end;
                }
                field(Value; Rec.Value) { ApplicationArea = All; }

            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(InsertRows)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Other: Record "NRU Line";
                    i: Integer;
                begin
                    Log.Add('A(' + Rec.Name + ')');
                    for i := 1 to Log.InsertCount() do begin
                        Other.Init();
                        Other."Group Code" := Log.Group();
                        Other."Entry No." := 0;
                        Other.Name := 'N' + Format(i);
                        Other."Sort No." := Log.InsertSort() + i;
                        Other.Insert();
                    end;
                    case Log.Mode() of
                        0:
                            CurrPage.Update();
                        1:
                            CurrPage.Update(false);
                        2:
                            CurrPage.Update(true);
                        3:
                            begin
                                CurrPage.SaveRecord();
                                CurrPage.Update(false);
                            end;
                        4:
                            begin
                                CurrPage.SaveRecord();
                                CurrPage.Update(true);
                            end;
                    end;
                    Log.Add('A.end(' + Rec.Name + ')');
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange("Group Code", Log.Group());
        Rec.FilterGroup(0);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('AGR(' + Rec.Name + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('AGCR(' + Rec.Name + ')');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('NEW');
    end;

    var
        Log: Codeunit "NRU Log";
}

page 63104 "NRU Sorted"
{
    PageType = List;
    SourceTable = "NRU Line";
    ApplicationArea = All;
    UsageCategory = None;
    SourceTableView = sorting("Sort No.") order(ascending);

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
                        Log.Add('P.V(' + Log.Bool(Rec."Entry No." <> 0) + ')');
                        case Log.Mode() of
                            0:
                                CurrPage.Update();
                            1:
                                CurrPage.Update(false);
                            2:
                                CurrPage.Update(true);
                            3:
                                begin
                                    CurrPage.SaveRecord();
                                    CurrPage.Update(false);
                                end;
                            4:
                                begin
                                    CurrPage.SaveRecord();
                                    CurrPage.Update(true);
                                end;
                        end;
                        Log.Add('P.V.end(' + Rec.Name + ')');
                    end;
                }
                field(Value; Rec.Value) { ApplicationArea = All; }

            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(InsertRows)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Other: Record "NRU Line";
                    i: Integer;
                begin
                    Log.Add('A(' + Rec.Name + ')');
                    for i := 1 to Log.InsertCount() do begin
                        Other.Init();
                        Other."Group Code" := Log.Group();
                        Other."Entry No." := 0;
                        Other.Name := 'N' + Format(i);
                        Other."Sort No." := Log.InsertSort() + i;
                        Other.Insert();
                    end;
                    case Log.Mode() of
                        0:
                            CurrPage.Update();
                        1:
                            CurrPage.Update(false);
                        2:
                            CurrPage.Update(true);
                        3:
                            begin
                                CurrPage.SaveRecord();
                                CurrPage.Update(false);
                            end;
                        4:
                            begin
                                CurrPage.SaveRecord();
                                CurrPage.Update(true);
                            end;
                    end;
                    Log.Add('A.end(' + Rec.Name + ')');
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange("Group Code", Log.Group());
        Rec.FilterGroup(0);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('AGR(' + Rec.Name + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('AGCR(' + Rec.Name + ')');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('NEW');
    end;

    var
        Log: Codeunit "NRU Log";
}

page 63105 "NRU Sorted Desc"
{
    PageType = List;
    SourceTable = "NRU Line";
    ApplicationArea = All;
    UsageCategory = None;
    SourceTableView = sorting("Sort No.") order(descending);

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
                        Log.Add('P.V(' + Log.Bool(Rec."Entry No." <> 0) + ')');
                        case Log.Mode() of
                            0:
                                CurrPage.Update();
                            1:
                                CurrPage.Update(false);
                            2:
                                CurrPage.Update(true);
                            3:
                                begin
                                    CurrPage.SaveRecord();
                                    CurrPage.Update(false);
                                end;
                            4:
                                begin
                                    CurrPage.SaveRecord();
                                    CurrPage.Update(true);
                                end;
                        end;
                        Log.Add('P.V.end(' + Rec.Name + ')');
                    end;
                }
                field(Value; Rec.Value) { ApplicationArea = All; }

            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(InsertRows)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Other: Record "NRU Line";
                    i: Integer;
                begin
                    Log.Add('A(' + Rec.Name + ')');
                    for i := 1 to Log.InsertCount() do begin
                        Other.Init();
                        Other."Group Code" := Log.Group();
                        Other."Entry No." := 0;
                        Other.Name := 'N' + Format(i);
                        Other."Sort No." := Log.InsertSort() + i;
                        Other.Insert();
                    end;
                    case Log.Mode() of
                        0:
                            CurrPage.Update();
                        1:
                            CurrPage.Update(false);
                        2:
                            CurrPage.Update(true);
                        3:
                            begin
                                CurrPage.SaveRecord();
                                CurrPage.Update(false);
                            end;
                        4:
                            begin
                                CurrPage.SaveRecord();
                                CurrPage.Update(true);
                            end;
                    end;
                    Log.Add('A.end(' + Rec.Name + ')');
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange("Group Code", Log.Group());
        Rec.FilterGroup(0);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('AGR(' + Rec.Name + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('AGCR(' + Rec.Name + ')');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('NEW');
    end;

    var
        Log: Codeunit "NRU Log";
}

page 63106 "NRU Sorted Quiet"
{
    PageType = List;
    SourceTable = "NRU Line";
    ApplicationArea = All;
    UsageCategory = None;
    SourceTableView = sorting("Sort No.") order(ascending);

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
                        Log.Add('P.V(' + Log.Bool(Rec."Entry No." <> 0) + ')');
                        case Log.Mode() of
                            0:
                                CurrPage.Update();
                            1:
                                CurrPage.Update(false);
                            2:
                                CurrPage.Update(true);
                            3:
                                begin
                                    CurrPage.SaveRecord();
                                    CurrPage.Update(false);
                                end;
                            4:
                                begin
                                    CurrPage.SaveRecord();
                                    CurrPage.Update(true);
                                end;
                        end;
                        Log.Add('P.V.end(' + Rec.Name + ')');
                    end;
                }
                field(Value; Rec.Value) { ApplicationArea = All; }

            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(InsertRows)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Other: Record "NRU Line";
                    i: Integer;
                begin
                    Log.Add('A(' + Rec.Name + ')');
                    for i := 1 to Log.InsertCount() do begin
                        Other.Init();
                        Other."Group Code" := Log.Group();
                        Other."Entry No." := 0;
                        Other.Name := 'N' + Format(i);
                        Other."Sort No." := Log.InsertSort() + i;
                        Other.Insert();
                    end;
                    case Log.Mode() of
                        0:
                            CurrPage.Update();
                        1:
                            CurrPage.Update(false);
                        2:
                            CurrPage.Update(true);
                        3:
                            begin
                                CurrPage.SaveRecord();
                                CurrPage.Update(false);
                            end;
                        4:
                            begin
                                CurrPage.SaveRecord();
                                CurrPage.Update(true);
                            end;
                    end;
                    Log.Add('A.end(' + Rec.Name + ')');
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange("Group Code", Log.Group());
        Rec.FilterGroup(0);
    end;

    var
        Log: Codeunit "NRU Log";
}

page 63107 "NRU Sorted Split"
{
    PageType = List;
    SourceTable = "NRU Line";
    ApplicationArea = All;
    UsageCategory = None;
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;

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
                        Log.Add('P.V(' + Log.Bool(Rec."Entry No." <> 0) + ')');
                        case Log.Mode() of
                            0:
                                CurrPage.Update();
                            1:
                                CurrPage.Update(false);
                            2:
                                CurrPage.Update(true);
                            3:
                                begin
                                    CurrPage.SaveRecord();
                                    CurrPage.Update(false);
                                end;
                            4:
                                begin
                                    CurrPage.SaveRecord();
                                    CurrPage.Update(true);
                                end;
                        end;
                        Log.Add('P.V.end(' + Rec.Name + ')');
                    end;
                }
                field(Value; Rec.Value) { ApplicationArea = All; }

            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(InsertRows)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Other: Record "NRU Line";
                    i: Integer;
                begin
                    Log.Add('A(' + Rec.Name + ')');
                    for i := 1 to Log.InsertCount() do begin
                        Other.Init();
                        Other."Group Code" := Log.Group();
                        Other."Entry No." := 0;
                        Other.Name := 'N' + Format(i);
                        Other."Sort No." := Log.InsertSort() + i;
                        Other.Insert();
                    end;
                    case Log.Mode() of
                        0:
                            CurrPage.Update();
                        1:
                            CurrPage.Update(false);
                        2:
                            CurrPage.Update(true);
                        3:
                            begin
                                CurrPage.SaveRecord();
                                CurrPage.Update(false);
                            end;
                        4:
                            begin
                                CurrPage.SaveRecord();
                                CurrPage.Update(true);
                            end;
                    end;
                    Log.Add('A.end(' + Rec.Name + ')');
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange("Group Code", Log.Group());
        Rec.FilterGroup(0);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('AGR(' + Rec.Name + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('AGCR(' + Rec.Name + ')');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('NEW');
    end;

    var
        Log: Codeunit "NRU Log";
}

page 63108 "NRU Fact Literal"
{
    PageType = List;
    SourceTable = "NRU Line";
    ApplicationArea = All;
    UsageCategory = None;
    SourceTableView = sorting("Sort No.") order(ascending);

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
                        Log.Add('P.V(' + Log.Bool(Rec."Entry No." <> 0) + ')');
                        case Log.Mode() of
                            0:
                                CurrPage.Update();
                            1:
                                CurrPage.Update(false);
                            2:
                                CurrPage.Update(true);
                            3:
                                begin
                                    CurrPage.SaveRecord();
                                    CurrPage.Update(false);
                                end;
                            4:
                                begin
                                    CurrPage.SaveRecord();
                                    CurrPage.Update(true);
                                end;
                        end;
                        Log.Add('P.V.end(' + Rec.Name + ')');
                    end;
                }
                field(Value; Rec.Value) { ApplicationArea = All; }
                field(Remark; Rec.Remark)
                {
                    ApplicationArea = All;
                    Caption = 'Remark';
                    Editable = true;
                    Style = None;
                    DrillDown = false;
                    Lookup = false;
                    Visible = (Rec.Status <> 'Hidden');
                    ObsoleteState = Pending;
                    ObsoleteTag = '1.0';
                    ObsoleteReason = 'Probe control.';
                }
                field(Comment; Rec.Comment) { ApplicationArea = All; Editable = true; }
                field(Hint; Rec.Hint) { ApplicationArea = All; Visible = false; Editable = true; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(InsertRows)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Other: Record "NRU Line";
                    i: Integer;
                begin
                    Log.Add('A(' + Rec.Name + ')');
                    for i := 1 to Log.InsertCount() do begin
                        Other.Init();
                        Other."Group Code" := Log.Group();
                        Other."Entry No." := 0;
                        Other.Name := 'N' + Format(i);
                        Other."Sort No." := Log.InsertSort() + i;
                        Other.Insert();
                    end;
                    case Log.Mode() of
                        0:
                            CurrPage.Update();
                        1:
                            CurrPage.Update(false);
                        2:
                            CurrPage.Update(true);
                        3:
                            begin
                                CurrPage.SaveRecord();
                                CurrPage.Update(false);
                            end;
                        4:
                            begin
                                CurrPage.SaveRecord();
                                CurrPage.Update(true);
                            end;
                    end;
                    Log.Add('A.end(' + Rec.Name + ')');
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange("Group Code", Log.Group());
        Rec.FilterGroup(0);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('AGR(' + Rec.Name + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('AGCR(' + Rec.Name + ')');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('NEW');
    end;

    var
        Log: Codeunit "NRU Log";
}

page 63109 "NRU Fact Array"
{
    PageType = List;
    SourceTable = "NRU Line";
    ApplicationArea = All;
    UsageCategory = None;
    SourceTableView = sorting("Sort No.") order(ascending);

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
                        Log.Add('P.V(' + Log.Bool(Rec."Entry No." <> 0) + ')');
                        case Log.Mode() of
                            0:
                                CurrPage.Update();
                            1:
                                CurrPage.Update(false);
                            2:
                                CurrPage.Update(true);
                            3:
                                begin
                                    CurrPage.SaveRecord();
                                    CurrPage.Update(false);
                                end;
                            4:
                                begin
                                    CurrPage.SaveRecord();
                                    CurrPage.Update(true);
                                end;
                        end;
                        Log.Add('P.V.end(' + Rec.Name + ')');
                    end;
                }
                field(Value; Rec.Value) { ApplicationArea = All; }
                field(Kind; Kind[1])
                {
                    ApplicationArea = All;
                    CaptionClass = KindHeader[1];
                    Editable = false;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(InsertRows)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Other: Record "NRU Line";
                    i: Integer;
                begin
                    Log.Add('A(' + Rec.Name + ')');
                    for i := 1 to Log.InsertCount() do begin
                        Other.Init();
                        Other."Group Code" := Log.Group();
                        Other."Entry No." := 0;
                        Other.Name := 'N' + Format(i);
                        Other."Sort No." := Log.InsertSort() + i;
                        Other.Insert();
                    end;
                    case Log.Mode() of
                        0:
                            CurrPage.Update();
                        1:
                            CurrPage.Update(false);
                        2:
                            CurrPage.Update(true);
                        3:
                            begin
                                CurrPage.SaveRecord();
                                CurrPage.Update(false);
                            end;
                        4:
                            begin
                                CurrPage.SaveRecord();
                                CurrPage.Update(true);
                            end;
                    end;
                    Log.Add('A.end(' + Rec.Name + ')');
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange("Group Code", Log.Group());
        Rec.FilterGroup(0);
        KindHeader[1] := '3,Kind';
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('AGR(' + Rec.Name + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('AGCR(' + Rec.Name + ')');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('NEW');
    end;

    var
        Log: Codeunit "NRU Log";
        Kind: array[2] of Text[30];
        KindHeader: array[2] of Text[30];
}

page 63110 "NRU Fact Cue"
{
    PageType = List;
    SourceTable = "NRU Line";
    ApplicationArea = All;
    UsageCategory = None;
    SourceTableView = sorting("Sort No.") order(ascending);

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
                        Log.Add('P.V(' + Log.Bool(Rec."Entry No." <> 0) + ')');
                        case Log.Mode() of
                            0:
                                CurrPage.Update();
                            1:
                                CurrPage.Update(false);
                            2:
                                CurrPage.Update(true);
                            3:
                                begin
                                    CurrPage.SaveRecord();
                                    CurrPage.Update(false);
                                end;
                            4:
                                begin
                                    CurrPage.SaveRecord();
                                    CurrPage.Update(true);
                                end;
                        end;
                        Log.Add('P.V.end(' + Rec.Name + ')');
                    end;
                }
                field(Value; Rec.Value) { ApplicationArea = All; }

            }
        }
        area(FactBoxes)
        {
            part(Counts; "NRU Cue Part")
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
            action(InsertRows)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Other: Record "NRU Line";
                    i: Integer;
                begin
                    Log.Add('A(' + Rec.Name + ')');
                    for i := 1 to Log.InsertCount() do begin
                        Other.Init();
                        Other."Group Code" := Log.Group();
                        Other."Entry No." := 0;
                        Other.Name := 'N' + Format(i);
                        Other."Sort No." := Log.InsertSort() + i;
                        Other.Insert();
                    end;
                    case Log.Mode() of
                        0:
                            CurrPage.Update();
                        1:
                            CurrPage.Update(false);
                        2:
                            CurrPage.Update(true);
                        3:
                            begin
                                CurrPage.SaveRecord();
                                CurrPage.Update(false);
                            end;
                        4:
                            begin
                                CurrPage.SaveRecord();
                                CurrPage.Update(true);
                            end;
                    end;
                    Log.Add('A.end(' + Rec.Name + ')');
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange("Group Code", Log.Group());
        Rec.FilterGroup(0);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('AGR(' + Rec.Name + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('AGCR(' + Rec.Name + ')');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('NEW');
    end;

    var
        Log: Codeunit "NRU Log";
}

page 63111 "NRU Fact Joined"
{
    PageType = List;
    SourceTable = "NRU Line";
    ApplicationArea = All;
    UsageCategory = None;
    SourceTableView = sorting("Sort No.") order(ascending);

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
                        Log.Add('P.V(' + Log.Bool(Rec."Entry No." <> 0) + ')');
                        case Log.Mode() of
                            0:
                                CurrPage.Update();
                            1:
                                CurrPage.Update(false);
                            2:
                                CurrPage.Update(true);
                            3:
                                begin
                                    CurrPage.SaveRecord();
                                    CurrPage.Update(false);
                                end;
                            4:
                                begin
                                    CurrPage.SaveRecord();
                                    CurrPage.Update(true);
                                end;
                        end;
                        Log.Add('P.V.end(' + Rec.Name + ')');
                    end;
                }
                field(Value; Rec.Value) { ApplicationArea = All; }

            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(InsertRows)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Other: Record "NRU Line";
                    i: Integer;
                begin
                    Log.Add('A(' + Rec.Name + ')');
                    for i := 1 to Log.InsertCount() do begin
                        Other.Init();
                        Other."Group Code" := Log.Group();
                        Other."Entry No." := 0;
                        Other.Name := 'N' + Format(i);
                        Other."Sort No." := Log.InsertSort() + i;
                        Other.Insert();
                    end;
                    case Log.Mode() of
                        0:
                            CurrPage.Update();
                        1:
                            CurrPage.Update(false);
                        2:
                            CurrPage.Update(true);
                        3:
                            begin
                                CurrPage.SaveRecord();
                                CurrPage.Update(false);
                            end;
                        4:
                            begin
                                CurrPage.SaveRecord();
                                CurrPage.Update(true);
                            end;
                    end;
                    Log.Add('A.end(' + Rec.Name + ')');
                end;
            }
            action(MarkLine)
            {
                ApplicationArea = All;
                Visible = (Rec.Source = Rec.Source::Manual) or (Rec.Source = Rec.Source::Copied);

                trigger OnAction()
                begin
                    Rec.Status := 'Marked';
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange("Group Code", Log.Group());
        Rec.FilterGroup(0);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('AGR(' + Rec.Name + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('AGCR(' + Rec.Name + ')');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('NEW');
    end;

    var
        Log: Codeunit "NRU Log";
}

page 63112 "NRU Fact Relation"
{
    PageType = List;
    SourceTable = "NRU Line";
    ApplicationArea = All;
    UsageCategory = None;
    SourceTableView = sorting("Sort No.") order(ascending);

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
                        Log.Add('P.V(' + Log.Bool(Rec."Entry No." <> 0) + ')');
                        case Log.Mode() of
                            0:
                                CurrPage.Update();
                            1:
                                CurrPage.Update(false);
                            2:
                                CurrPage.Update(true);
                            3:
                                begin
                                    CurrPage.SaveRecord();
                                    CurrPage.Update(false);
                                end;
                            4:
                                begin
                                    CurrPage.SaveRecord();
                                    CurrPage.Update(true);
                                end;
                        end;
                        Log.Add('P.V.end(' + Rec.Name + ')');
                    end;
                }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    TableRelation = "NRU Tag".Code where(Blocked = const(false));
                }

            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(InsertRows)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Other: Record "NRU Line";
                    i: Integer;
                begin
                    Log.Add('A(' + Rec.Name + ')');
                    for i := 1 to Log.InsertCount() do begin
                        Other.Init();
                        Other."Group Code" := Log.Group();
                        Other."Entry No." := 0;
                        Other.Name := 'N' + Format(i);
                        Other."Sort No." := Log.InsertSort() + i;
                        Other.Insert();
                    end;
                    case Log.Mode() of
                        0:
                            CurrPage.Update();
                        1:
                            CurrPage.Update(false);
                        2:
                            CurrPage.Update(true);
                        3:
                            begin
                                CurrPage.SaveRecord();
                                CurrPage.Update(false);
                            end;
                        4:
                            begin
                                CurrPage.SaveRecord();
                                CurrPage.Update(true);
                            end;
                    end;
                    Log.Add('A.end(' + Rec.Name + ')');
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange("Group Code", Log.Group());
        Rec.FilterGroup(0);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('AGR(' + Rec.Name + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('AGCR(' + Rec.Name + ')');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('NEW');
    end;

    var
        Log: Codeunit "NRU Log";
}

page 63113 "NRU Fact All"
{
    PageType = List;
    SourceTable = "NRU Line";
    ApplicationArea = All;
    UsageCategory = None;
    SourceTableView = sorting("Sort No.") order(ascending);
    AutoSplitKey = true;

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
                        Log.Add('P.V(' + Log.Bool(Rec."Entry No." <> 0) + ')');
                        case Log.Mode() of
                            0:
                                CurrPage.Update();
                            1:
                                CurrPage.Update(false);
                            2:
                                CurrPage.Update(true);
                            3:
                                begin
                                    CurrPage.SaveRecord();
                                    CurrPage.Update(false);
                                end;
                            4:
                                begin
                                    CurrPage.SaveRecord();
                                    CurrPage.Update(true);
                                end;
                        end;
                        Log.Add('P.V.end(' + Rec.Name + ')');
                    end;
                }
                field(Value; Rec.Value)
                {
                    ApplicationArea = All;
                    TableRelation = "NRU Tag".Code where(Blocked = const(false));
                }
                field(Remark; Rec.Remark)
                {
                    ApplicationArea = All;
                    Caption = 'Remark';
                    Editable = true;
                    Style = None;
                    DrillDown = false;
                    Lookup = false;
                    Visible = (Rec.Status <> 'Hidden');
                    ObsoleteState = Pending;
                    ObsoleteTag = '1.0';
                    ObsoleteReason = 'Probe control.';
                }
                field(Comment; Rec.Comment) { ApplicationArea = All; Editable = true; }
                field(Hint; Rec.Hint) { ApplicationArea = All; Visible = false; Editable = true; }
                field(Kind; Kind[1])
                {
                    ApplicationArea = All;
                    CaptionClass = KindHeader[1];
                    Editable = false;
                }
            }
        }
        area(FactBoxes)
        {
            part(Counts; "NRU Cue Part")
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
            action(InsertRows)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Other: Record "NRU Line";
                    i: Integer;
                begin
                    Log.Add('A(' + Rec.Name + ')');
                    for i := 1 to Log.InsertCount() do begin
                        Other.Init();
                        Other."Group Code" := Log.Group();
                        Other."Entry No." := 0;
                        Other.Name := 'N' + Format(i);
                        Other."Sort No." := Log.InsertSort() + i;
                        Other.Insert();
                    end;
                    case Log.Mode() of
                        0:
                            CurrPage.Update();
                        1:
                            CurrPage.Update(false);
                        2:
                            CurrPage.Update(true);
                        3:
                            begin
                                CurrPage.SaveRecord();
                                CurrPage.Update(false);
                            end;
                        4:
                            begin
                                CurrPage.SaveRecord();
                                CurrPage.Update(true);
                            end;
                    end;
                    Log.Add('A.end(' + Rec.Name + ')');
                end;
            }
            action(MarkLine)
            {
                ApplicationArea = All;
                Visible = (Rec.Source = Rec.Source::Manual) or (Rec.Source = Rec.Source::Copied);

                trigger OnAction()
                begin
                    Rec.Status := 'Marked';
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange("Group Code", Log.Group());
        Rec.FilterGroup(0);
        KindHeader[1] := '3,Kind';
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('AGR(' + Rec.Name + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('AGCR(' + Rec.Name + ')');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('NEW');
    end;

    var
        Log: Codeunit "NRU Log";
        Kind: array[2] of Text[30];
        KindHeader: array[2] of Text[30];
}
