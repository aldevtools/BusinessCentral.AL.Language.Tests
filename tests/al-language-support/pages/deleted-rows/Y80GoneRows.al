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
