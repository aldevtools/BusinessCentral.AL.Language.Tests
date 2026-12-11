table 94228 "LT Y80 Log"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Line No."; Integer) { AutoIncrement = true; }
        field(2; Entry; Text[250]) { }
    }
    keys { key(PK; "Line No.") { Clustered = true; } }

    procedure Add(NewEntry: Text)
    var
        Line: Record "LT Y80 Log";
    begin
        Line.Entry := CopyStr(NewEntry, 1, 250);
        Line.Insert();
    end;

    procedure Take() Result: Text
    var
        Line: Record "LT Y80 Log";
    begin
        if Line.FindSet() then
            repeat
                if Result <> '' then
                    Result += ';';
                Result += Line.Entry;
            until Line.Next() = 0;
        Line.DeleteAll();
    end;
}

table 94229 "LT Y80 Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Txt; Text[30]) { }
        field(3; Num; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }

    trigger OnInsert()
    var
        Log: Record "LT Y80 Log";
    begin
        Log.Add('I:' + Format(Id));
    end;

    trigger OnModify()
    var
        Log: Record "LT Y80 Log";
    begin
        Log.Add('M:' + Format(Id));
    end;

    trigger OnDelete()
    var
        Log: Record "LT Y80 Log";
    begin
        Log.Add('D:' + Format(Id));
    end;
}

page 94231 "LT Y80 List All"
{
    PageType = List;
    SourceTable = "LT Y80 Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(TxtCtl; Rec.Txt) { ApplicationArea = All; }
                field(NumCtl; Rec.Num) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(DeleteAllAct)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Row: Record "LT Y80 Row";
                begin
                    Row.DeleteAll(true);
                end;
            }
            action(DeleteAllUpdateAct)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Row: Record "LT Y80 Row";
                begin
                    Row.DeleteAll(true);
                    CurrPage.Update(false);
                end;
            }
            action(DeleteCurrentAct)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Rec.Delete(true);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Record "LT Y80 Log";
    begin
        Log.Add('R:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Record "LT Y80 Log";
    begin
        Log.Add('C:' + Format(Rec.Id));
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Record "LT Y80 Log";
    begin
        Log.Add('N:' + Format(Rec.Id));
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Record "LT Y80 Log";
    begin
        Log.Add('Q');
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Record "LT Y80 Log";
    begin
        Log.Add('X');
    end;
}

page 94232 "LT Y80 List NoNew"
{
    PageType = List;
    SourceTable = "LT Y80 Row";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(TxtCtl; Rec.Txt) { ApplicationArea = All; }
                field(NumCtl; Rec.Num) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(DeleteAllAct)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Row: Record "LT Y80 Row";
                begin
                    Row.DeleteAll(true);
                end;
            }
            action(DeleteAllUpdateAct)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Row: Record "LT Y80 Row";
                begin
                    Row.DeleteAll(true);
                    CurrPage.Update(false);
                end;
            }
            action(DeleteCurrentAct)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Rec.Delete(true);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Record "LT Y80 Log";
    begin
        Log.Add('R:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Record "LT Y80 Log";
    begin
        Log.Add('C:' + Format(Rec.Id));
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Record "LT Y80 Log";
    begin
        Log.Add('N:' + Format(Rec.Id));
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Record "LT Y80 Log";
    begin
        Log.Add('Q');
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Record "LT Y80 Log";
    begin
        Log.Add('X');
    end;
}

page 94233 "LT Y80 List ReadOnly"
{
    PageType = List;
    SourceTable = "LT Y80 Row";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(TxtCtl; Rec.Txt) { ApplicationArea = All; }
                field(NumCtl; Rec.Num) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(DeleteAllAct)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Row: Record "LT Y80 Row";
                begin
                    Row.DeleteAll(true);
                end;
            }
            action(DeleteAllUpdateAct)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Row: Record "LT Y80 Row";
                begin
                    Row.DeleteAll(true);
                    CurrPage.Update(false);
                end;
            }
            action(DeleteCurrentAct)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Rec.Delete(true);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Record "LT Y80 Log";
    begin
        Log.Add('R:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Record "LT Y80 Log";
    begin
        Log.Add('C:' + Format(Rec.Id));
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Record "LT Y80 Log";
    begin
        Log.Add('N:' + Format(Rec.Id));
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Record "LT Y80 Log";
    begin
        Log.Add('Q');
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Record "LT Y80 Log";
    begin
        Log.Add('X');
    end;
}

page 94234 "LT Y80 List NoInsMod"
{
    PageType = List;
    SourceTable = "LT Y80 Row";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(TxtCtl; Rec.Txt) { ApplicationArea = All; }
                field(NumCtl; Rec.Num) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(DeleteAllAct)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Row: Record "LT Y80 Row";
                begin
                    Row.DeleteAll(true);
                end;
            }
            action(DeleteAllUpdateAct)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Row: Record "LT Y80 Row";
                begin
                    Row.DeleteAll(true);
                    CurrPage.Update(false);
                end;
            }
            action(DeleteCurrentAct)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Rec.Delete(true);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Record "LT Y80 Log";
    begin
        Log.Add('R:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Record "LT Y80 Log";
    begin
        Log.Add('C:' + Format(Rec.Id));
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Record "LT Y80 Log";
    begin
        Log.Add('N:' + Format(Rec.Id));
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Record "LT Y80 Log";
    begin
        Log.Add('Q');
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Record "LT Y80 Log";
    begin
        Log.Add('X');
    end;
}
