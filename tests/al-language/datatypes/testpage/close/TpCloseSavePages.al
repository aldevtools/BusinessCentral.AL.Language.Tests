// local object: the tests assert trigger order, commit, and need pages with their own triggers.
page 67145 "TP CloseSave Sub"
{
    PageType = ListPart;
    SourceTable = "TP CloseSave Other";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('part-qc');
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('part-cp');
    end;
}

page 67146 "TP CloseSave Api N"
{
    PageType = API;
    SourceTable = "TP CloseSave Row";
    ApplicationArea = All;
    APIPublisher = 'tpclosesave';
    APIGroup = 'tpclosesave';
    APIVersion = 'v1.0';
    EntityName = 'tpCloseSaveRowApiN';
    EntitySetName = 'tpCloseSaveRowsApiN';
    ODataKeyFields = SystemId;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(id; Rec.SystemId) { ApplicationArea = All; }
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pi');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pm');
        exit(true);
    end;

    trigger OnDeleteRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pd');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('cp');
    end;
}

page 67147 "TP CloseSave Api S"
{
    PageType = API;
    SourceTable = "TP CloseSave Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    APIPublisher = 'tpclosesave';
    APIGroup = 'tpclosesave';
    APIVersion = 'v1.0';
    EntityName = 'tpCloseSaveRowApiS';
    EntitySetName = 'tpCloseSaveRowsApiS';
    ODataKeyFields = SystemId;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(id; Rec.SystemId) { ApplicationArea = All; }
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Rec."Code" := 'R1';
        Rec.Name := 'start';
        Rec.Insert(false);
        Rec.FindFirst();
        Log.KeepS(Rec);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pi');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pm');
        exit(true);
    end;

    trigger OnDeleteRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pd');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('cp');
    end;
}

page 67148 "TP CloseSave Api T"
{
    PageType = API;
    SourceTable = "TP CloseSave Tmp Row";
    ApplicationArea = All;
    APIPublisher = 'tpclosesave';
    APIGroup = 'tpclosesave';
    APIVersion = 'v1.0';
    EntityName = 'tpCloseSaveRowApiT';
    EntitySetName = 'tpCloseSaveRowsApiT';
    ODataKeyFields = SystemId;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(id; Rec.SystemId) { ApplicationArea = All; }
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Rec."Code" := 'R1';
        Rec.Name := 'start';
        Rec.Insert(false);
        Rec.FindFirst();
        Log.KeepT(Rec);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pi');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pm');
        exit(true);
    end;

    trigger OnDeleteRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pd');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('cp');
    end;
}

page 67149 "TP CloseSave Card N"
{
    PageType = Card;
    SourceTable = "TP CloseSave Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(DoClose)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Close();
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pi');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pm');
        exit(true);
    end;

    trigger OnDeleteRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pd');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('cp');
    end;
}

page 67150 "TP CloseSave Card S"
{
    PageType = Card;
    SourceTable = "TP CloseSave Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(DoClose)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Close();
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Rec."Code" := 'R1';
        Rec.Name := 'start';
        Rec.Insert(false);
        Rec.FindFirst();
        Log.KeepS(Rec);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pi');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pm');
        exit(true);
    end;

    trigger OnDeleteRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pd');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('cp');
    end;
}

page 67151 "TP CloseSave Card T"
{
    PageType = Card;
    SourceTable = "TP CloseSave Tmp Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(DoClose)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Close();
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Rec."Code" := 'R1';
        Rec.Name := 'start';
        Rec.Insert(false);
        Rec.FindFirst();
        Log.KeepT(Rec);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pi');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pm');
        exit(true);
    end;

    trigger OnDeleteRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pd');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('cp');
    end;
}

page 67152 "TP CloseSave Dlg N"
{
    PageType = ConfirmationDialog;
    SourceTable = "TP CloseSave Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(DoClose)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Close();
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pi');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pm');
        exit(true);
    end;

    trigger OnDeleteRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pd');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('cp');
    end;
}

page 67153 "TP CloseSave Dlg S"
{
    PageType = ConfirmationDialog;
    SourceTable = "TP CloseSave Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(DoClose)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Close();
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Rec."Code" := 'R1';
        Rec.Name := 'start';
        Rec.Insert(false);
        Rec.FindFirst();
        Log.KeepS(Rec);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pi');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pm');
        exit(true);
    end;

    trigger OnDeleteRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pd');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('cp');
    end;
}

page 67154 "TP CloseSave Dlg T"
{
    PageType = ConfirmationDialog;
    SourceTable = "TP CloseSave Tmp Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(DoClose)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Close();
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Rec."Code" := 'R1';
        Rec.Name := 'start';
        Rec.Insert(false);
        Rec.FindFirst();
        Log.KeepT(Rec);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pi');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pm');
        exit(true);
    end;

    trigger OnDeleteRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pd');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('cp');
    end;
}

page 67155 "TP CloseSave List N"
{
    PageType = List;
    SourceTable = "TP CloseSave Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(DoClose)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Close();
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pi');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pm');
        exit(true);
    end;

    trigger OnDeleteRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pd');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('cp');
    end;
}

page 67156 "TP CloseSave List S"
{
    PageType = List;
    SourceTable = "TP CloseSave Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(DoClose)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Close();
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Rec."Code" := 'R1';
        Rec.Name := 'start';
        Rec.Insert(false);
        Rec.FindFirst();
        Log.KeepS(Rec);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pi');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pm');
        exit(true);
    end;

    trigger OnDeleteRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pd');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('cp');
    end;
}

page 67157 "TP CloseSave List T"
{
    PageType = List;
    SourceTable = "TP CloseSave Tmp Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(DoClose)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Close();
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Rec."Code" := 'R1';
        Rec.Name := 'start';
        Rec.Insert(false);
        Rec.FindFirst();
        Log.KeepT(Rec);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pi');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pm');
        exit(true);
    end;

    trigger OnDeleteRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pd');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('cp');
    end;
}

page 67158 "TP CloseSave None N"
{
    SourceTable = "TP CloseSave Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(DoClose)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Close();
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pi');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pm');
        exit(true);
    end;

    trigger OnDeleteRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pd');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('cp');
    end;
}

page 67159 "TP CloseSave PartHidden N"
{
    PageType = Card;
    SourceTable = "TP CloseSave Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Sub; "TP CloseSave Sub") { ApplicationArea = All; Visible = false; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(DoClose)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Close();
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pi');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pm');
        exit(true);
    end;

    trigger OnDeleteRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pd');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('cp');
    end;
}

page 67160 "TP CloseSave PartShown N"
{
    PageType = Card;
    SourceTable = "TP CloseSave Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Sub; "TP CloseSave Sub") { ApplicationArea = All; Visible = true; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(DoClose)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Close();
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pi');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pm');
        exit(true);
    end;

    trigger OnDeleteRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pd');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('cp');
    end;
}

page 67161 "TP CloseSave Prompt S"
{
    PageType = PromptDialog;
    SourceTable = "TP CloseSave Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Extensible = false;

    layout
    {
        area(Prompt)
        {
            field(Ask; Rec.Note) { ApplicationArea = All; }
        }
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                
            }
        }
    }

    actions
    {
        area(PromptGuide)
        {
            action(DoClose)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Close();
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Rec."Code" := 'R1';
        Rec.Name := 'start';
        Rec.Insert(false);
        Rec.FindFirst();
        Log.KeepS(Rec);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pi');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pm');
        exit(true);
    end;

    trigger OnDeleteRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pd');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('cp');
    end;
}

page 67162 "TP CloseSave Std N"
{
    PageType = StandardDialog;
    SourceTable = "TP CloseSave Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(DoClose)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Close();
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pi');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pm');
        exit(true);
    end;

    trigger OnDeleteRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pd');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('cp');
    end;
}

page 67163 "TP CloseSave ConfigDlg N"
{
    PageType = ConfigurationDialog;
    SourceTable = "TP CloseSave Row";
    ApplicationArea = All;
    UsageCategory = None;
    Extensible = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pi');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pm');
        exit(true);
    end;

    trigger OnDeleteRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pd');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('cp');
    end;
}

page 67164 "TP CloseSave Headline N"
{
    PageType = HeadlinePart;
    SourceTable = "TP CloseSave Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pi');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pm');
        exit(true);
    end;

    trigger OnDeleteRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pd');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('cp');
    end;
}
