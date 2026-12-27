// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope
// Fixtures of "TPG LGK Tests" (al-runner 11547). The table is "TPG CAM Row" (testpage/close-after-move).
// local object: each test's page is its own, so no test reads what another one left.

page 64304 "TPG LGK Peek"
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

page 64305 "TPG LGK Fail"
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

page 64306 "TPG LGK PeekFail"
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

page 64307 "TPG LGK FailPeek"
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

page 64308 "TPG LGK ModifyOwn"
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

page 64309 "TPG LGK ModifyOther"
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

page 64310 "TPG LGK AssignOnly"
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

page 64311 "TPG LGK UpdateFalse"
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

page 64312 "TPG LGK PeekWriteOwn"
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

page 64313 "TPG LGK PeekWriteOther"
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

page 64314 "TPG LGK WriteOwn"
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

page 64315 "TPG LGK WritePeek"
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

page 64316 "TPG LGK PeekFilter"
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

page 64317 "TPG LGK PeekSort"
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

page 64318 "TPG LGK PeekDesc"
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

page 64319 "TPG LGK PeekValue"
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

page 64320 "TPG LGK PeekTwice"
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

page 64321 "TPG LGK PeekGoToAway"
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

page 64322 "TPG LGK NoAction"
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

page 64323 "TPG LGK PeekOnC"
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

page 64324 "TPG LGK WriteOther"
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

page 64325 "TPG LGK ModifyThenPeek"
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

page 64326 "TPG LGK PeekSetValue"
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
