// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope
// Fixtures of "TPG LGK Tests" (al-runner 11547). The table is "TPG CAM Row" (testpage/close-after-move).
// local object: each test's page is its own, so no test reads what another one left.

page 62859 "TPG LGK Peek"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                end;
            }
            action(Fail)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Error('TPG LGK stop');
                end;
            }
            action(ModifyOwn)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'm';
                    Rec.Modify();
                    Log.Add('done');
                end;
            }
            action(ModifyOther)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "TPG CAM Row";
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Row.Get('C');
                    Row.Name := 'm';
                    Row.Modify();
                    Log.Add('done');
                end;
            }
            action(AssignOnly)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'u';
                    Log.Add('done');
                end;
            }
            action(UpdateFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    CurrPage.Update(false);
                    Log.Add('done');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnClosePage()
    begin
        Log.Add('closed');
    end;
}

page 62860 "TPG LGK Fail"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                end;
            }
            action(Fail)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Error('TPG LGK stop');
                end;
            }
            action(ModifyOwn)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'm';
                    Rec.Modify();
                    Log.Add('done');
                end;
            }
            action(ModifyOther)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "TPG CAM Row";
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Row.Get('C');
                    Row.Name := 'm';
                    Row.Modify();
                    Log.Add('done');
                end;
            }
            action(AssignOnly)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'u';
                    Log.Add('done');
                end;
            }
            action(UpdateFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    CurrPage.Update(false);
                    Log.Add('done');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnClosePage()
    begin
        Log.Add('closed');
    end;
}

page 62861 "TPG LGK PeekFail"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                end;
            }
            action(Fail)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Error('TPG LGK stop');
                end;
            }
            action(ModifyOwn)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'm';
                    Rec.Modify();
                    Log.Add('done');
                end;
            }
            action(ModifyOther)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "TPG CAM Row";
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Row.Get('C');
                    Row.Name := 'm';
                    Row.Modify();
                    Log.Add('done');
                end;
            }
            action(AssignOnly)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'u';
                    Log.Add('done');
                end;
            }
            action(UpdateFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    CurrPage.Update(false);
                    Log.Add('done');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnClosePage()
    begin
        Log.Add('closed');
    end;
}

page 62862 "TPG LGK FailPeek"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                end;
            }
            action(Fail)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Error('TPG LGK stop');
                end;
            }
            action(ModifyOwn)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'm';
                    Rec.Modify();
                    Log.Add('done');
                end;
            }
            action(ModifyOther)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "TPG CAM Row";
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Row.Get('C');
                    Row.Name := 'm';
                    Row.Modify();
                    Log.Add('done');
                end;
            }
            action(AssignOnly)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'u';
                    Log.Add('done');
                end;
            }
            action(UpdateFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    CurrPage.Update(false);
                    Log.Add('done');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnClosePage()
    begin
        Log.Add('closed');
    end;
}

page 62863 "TPG LGK ModifyOwn"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                end;
            }
            action(Fail)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Error('TPG LGK stop');
                end;
            }
            action(ModifyOwn)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'm';
                    Rec.Modify();
                    Log.Add('done');
                end;
            }
            action(ModifyOther)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "TPG CAM Row";
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Row.Get('C');
                    Row.Name := 'm';
                    Row.Modify();
                    Log.Add('done');
                end;
            }
            action(AssignOnly)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'u';
                    Log.Add('done');
                end;
            }
            action(UpdateFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    CurrPage.Update(false);
                    Log.Add('done');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnClosePage()
    begin
        Log.Add('closed');
    end;
}

page 62864 "TPG LGK ModifyOther"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                end;
            }
            action(Fail)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Error('TPG LGK stop');
                end;
            }
            action(ModifyOwn)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'm';
                    Rec.Modify();
                    Log.Add('done');
                end;
            }
            action(ModifyOther)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "TPG CAM Row";
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Row.Get('C');
                    Row.Name := 'm';
                    Row.Modify();
                    Log.Add('done');
                end;
            }
            action(AssignOnly)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'u';
                    Log.Add('done');
                end;
            }
            action(UpdateFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    CurrPage.Update(false);
                    Log.Add('done');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnClosePage()
    begin
        Log.Add('closed');
    end;
}

page 62865 "TPG LGK AssignOnly"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                end;
            }
            action(Fail)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Error('TPG LGK stop');
                end;
            }
            action(ModifyOwn)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'm';
                    Rec.Modify();
                    Log.Add('done');
                end;
            }
            action(ModifyOther)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "TPG CAM Row";
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Row.Get('C');
                    Row.Name := 'm';
                    Row.Modify();
                    Log.Add('done');
                end;
            }
            action(AssignOnly)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'u';
                    Log.Add('done');
                end;
            }
            action(UpdateFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    CurrPage.Update(false);
                    Log.Add('done');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnClosePage()
    begin
        Log.Add('closed');
    end;
}

page 62866 "TPG LGK UpdateFalse"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                end;
            }
            action(Fail)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Error('TPG LGK stop');
                end;
            }
            action(ModifyOwn)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'm';
                    Rec.Modify();
                    Log.Add('done');
                end;
            }
            action(ModifyOther)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "TPG CAM Row";
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Row.Get('C');
                    Row.Name := 'm';
                    Row.Modify();
                    Log.Add('done');
                end;
            }
            action(AssignOnly)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'u';
                    Log.Add('done');
                end;
            }
            action(UpdateFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    CurrPage.Update(false);
                    Log.Add('done');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnClosePage()
    begin
        Log.Add('closed');
    end;
}

page 62867 "TPG LGK PeekWriteOwn"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                end;
            }
            action(Fail)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Error('TPG LGK stop');
                end;
            }
            action(ModifyOwn)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'm';
                    Rec.Modify();
                    Log.Add('done');
                end;
            }
            action(ModifyOther)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "TPG CAM Row";
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Row.Get('C');
                    Row.Name := 'm';
                    Row.Modify();
                    Log.Add('done');
                end;
            }
            action(AssignOnly)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'u';
                    Log.Add('done');
                end;
            }
            action(UpdateFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    CurrPage.Update(false);
                    Log.Add('done');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnClosePage()
    begin
        Log.Add('closed');
    end;
}

page 62868 "TPG LGK PeekWriteOther"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                end;
            }
            action(Fail)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Error('TPG LGK stop');
                end;
            }
            action(ModifyOwn)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'm';
                    Rec.Modify();
                    Log.Add('done');
                end;
            }
            action(ModifyOther)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "TPG CAM Row";
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Row.Get('C');
                    Row.Name := 'm';
                    Row.Modify();
                    Log.Add('done');
                end;
            }
            action(AssignOnly)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'u';
                    Log.Add('done');
                end;
            }
            action(UpdateFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    CurrPage.Update(false);
                    Log.Add('done');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnClosePage()
    begin
        Log.Add('closed');
    end;
}

page 62869 "TPG LGK WriteOwn"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                end;
            }
            action(Fail)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Error('TPG LGK stop');
                end;
            }
            action(ModifyOwn)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'm';
                    Rec.Modify();
                    Log.Add('done');
                end;
            }
            action(ModifyOther)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "TPG CAM Row";
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Row.Get('C');
                    Row.Name := 'm';
                    Row.Modify();
                    Log.Add('done');
                end;
            }
            action(AssignOnly)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'u';
                    Log.Add('done');
                end;
            }
            action(UpdateFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    CurrPage.Update(false);
                    Log.Add('done');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnClosePage()
    begin
        Log.Add('closed');
    end;
}

page 62870 "TPG LGK WritePeek"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                end;
            }
            action(Fail)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Error('TPG LGK stop');
                end;
            }
            action(ModifyOwn)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'm';
                    Rec.Modify();
                    Log.Add('done');
                end;
            }
            action(ModifyOther)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "TPG CAM Row";
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Row.Get('C');
                    Row.Name := 'm';
                    Row.Modify();
                    Log.Add('done');
                end;
            }
            action(AssignOnly)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'u';
                    Log.Add('done');
                end;
            }
            action(UpdateFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    CurrPage.Update(false);
                    Log.Add('done');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnClosePage()
    begin
        Log.Add('closed');
    end;
}

page 62871 "TPG LGK PeekFilter"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                end;
            }
            action(Fail)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Error('TPG LGK stop');
                end;
            }
            action(ModifyOwn)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'm';
                    Rec.Modify();
                    Log.Add('done');
                end;
            }
            action(ModifyOther)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "TPG CAM Row";
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Row.Get('C');
                    Row.Name := 'm';
                    Row.Modify();
                    Log.Add('done');
                end;
            }
            action(AssignOnly)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'u';
                    Log.Add('done');
                end;
            }
            action(UpdateFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    CurrPage.Update(false);
                    Log.Add('done');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnClosePage()
    begin
        Log.Add('closed');
    end;
}

page 62872 "TPG LGK PeekSort"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                end;
            }
            action(Fail)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Error('TPG LGK stop');
                end;
            }
            action(ModifyOwn)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'm';
                    Rec.Modify();
                    Log.Add('done');
                end;
            }
            action(ModifyOther)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "TPG CAM Row";
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Row.Get('C');
                    Row.Name := 'm';
                    Row.Modify();
                    Log.Add('done');
                end;
            }
            action(AssignOnly)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'u';
                    Log.Add('done');
                end;
            }
            action(UpdateFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    CurrPage.Update(false);
                    Log.Add('done');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnClosePage()
    begin
        Log.Add('closed');
    end;
}

page 62873 "TPG LGK PeekDesc"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                end;
            }
            action(Fail)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Error('TPG LGK stop');
                end;
            }
            action(ModifyOwn)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'm';
                    Rec.Modify();
                    Log.Add('done');
                end;
            }
            action(ModifyOther)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "TPG CAM Row";
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Row.Get('C');
                    Row.Name := 'm';
                    Row.Modify();
                    Log.Add('done');
                end;
            }
            action(AssignOnly)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'u';
                    Log.Add('done');
                end;
            }
            action(UpdateFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    CurrPage.Update(false);
                    Log.Add('done');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnClosePage()
    begin
        Log.Add('closed');
    end;
}

page 62874 "TPG LGK PeekValue"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                end;
            }
            action(Fail)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Error('TPG LGK stop');
                end;
            }
            action(ModifyOwn)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'm';
                    Rec.Modify();
                    Log.Add('done');
                end;
            }
            action(ModifyOther)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "TPG CAM Row";
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Row.Get('C');
                    Row.Name := 'm';
                    Row.Modify();
                    Log.Add('done');
                end;
            }
            action(AssignOnly)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'u';
                    Log.Add('done');
                end;
            }
            action(UpdateFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    CurrPage.Update(false);
                    Log.Add('done');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnClosePage()
    begin
        Log.Add('closed');
    end;
}

page 62875 "TPG LGK PeekTwice"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                end;
            }
            action(Fail)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Error('TPG LGK stop');
                end;
            }
            action(ModifyOwn)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'm';
                    Rec.Modify();
                    Log.Add('done');
                end;
            }
            action(ModifyOther)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "TPG CAM Row";
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Row.Get('C');
                    Row.Name := 'm';
                    Row.Modify();
                    Log.Add('done');
                end;
            }
            action(AssignOnly)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'u';
                    Log.Add('done');
                end;
            }
            action(UpdateFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    CurrPage.Update(false);
                    Log.Add('done');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnClosePage()
    begin
        Log.Add('closed');
    end;
}

page 62876 "TPG LGK PeekGoToAway"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                end;
            }
            action(Fail)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Error('TPG LGK stop');
                end;
            }
            action(ModifyOwn)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'm';
                    Rec.Modify();
                    Log.Add('done');
                end;
            }
            action(ModifyOther)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "TPG CAM Row";
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Row.Get('C');
                    Row.Name := 'm';
                    Row.Modify();
                    Log.Add('done');
                end;
            }
            action(AssignOnly)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'u';
                    Log.Add('done');
                end;
            }
            action(UpdateFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    CurrPage.Update(false);
                    Log.Add('done');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnClosePage()
    begin
        Log.Add('closed');
    end;
}

page 62877 "TPG LGK NoAction"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                end;
            }
            action(Fail)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Error('TPG LGK stop');
                end;
            }
            action(ModifyOwn)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'm';
                    Rec.Modify();
                    Log.Add('done');
                end;
            }
            action(ModifyOther)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "TPG CAM Row";
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Row.Get('C');
                    Row.Name := 'm';
                    Row.Modify();
                    Log.Add('done');
                end;
            }
            action(AssignOnly)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'u';
                    Log.Add('done');
                end;
            }
            action(UpdateFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    CurrPage.Update(false);
                    Log.Add('done');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnClosePage()
    begin
        Log.Add('closed');
    end;
}

page 62878 "TPG LGK PeekOnC"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                end;
            }
            action(Fail)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Error('TPG LGK stop');
                end;
            }
            action(ModifyOwn)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'm';
                    Rec.Modify();
                    Log.Add('done');
                end;
            }
            action(ModifyOther)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "TPG CAM Row";
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Row.Get('C');
                    Row.Name := 'm';
                    Row.Modify();
                    Log.Add('done');
                end;
            }
            action(AssignOnly)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'u';
                    Log.Add('done');
                end;
            }
            action(UpdateFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    CurrPage.Update(false);
                    Log.Add('done');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnClosePage()
    begin
        Log.Add('closed');
    end;
}

page 62879 "TPG LGK WriteOther"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                end;
            }
            action(Fail)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Error('TPG LGK stop');
                end;
            }
            action(ModifyOwn)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'm';
                    Rec.Modify();
                    Log.Add('done');
                end;
            }
            action(ModifyOther)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "TPG CAM Row";
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Row.Get('C');
                    Row.Name := 'm';
                    Row.Modify();
                    Log.Add('done');
                end;
            }
            action(AssignOnly)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'u';
                    Log.Add('done');
                end;
            }
            action(UpdateFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    CurrPage.Update(false);
                    Log.Add('done');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnClosePage()
    begin
        Log.Add('closed');
    end;
}

page 62880 "TPG LGK ModifyThenPeek"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                end;
            }
            action(Fail)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Error('TPG LGK stop');
                end;
            }
            action(ModifyOwn)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'm';
                    Rec.Modify();
                    Log.Add('done');
                end;
            }
            action(ModifyOther)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "TPG CAM Row";
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Row.Get('C');
                    Row.Name := 'm';
                    Row.Modify();
                    Log.Add('done');
                end;
            }
            action(AssignOnly)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'u';
                    Log.Add('done');
                end;
            }
            action(UpdateFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    CurrPage.Update(false);
                    Log.Add('done');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnClosePage()
    begin
        Log.Add('closed');
    end;
}

page 62881 "TPG LGK PeekSetValue"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                end;
            }
            action(Fail)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Error('TPG LGK stop');
                end;
            }
            action(ModifyOwn)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'm';
                    Rec.Modify();
                    Log.Add('done');
                end;
            }
            action(ModifyOther)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "TPG CAM Row";
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Row.Get('C');
                    Row.Name := 'm';
                    Row.Modify();
                    Log.Add('done');
                end;
            }
            action(AssignOnly)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'u';
                    Log.Add('done');
                end;
            }
            action(UpdateFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    CurrPage.Update(false);
                    Log.Add('done');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnClosePage()
    begin
        Log.Add('closed');
    end;
}
