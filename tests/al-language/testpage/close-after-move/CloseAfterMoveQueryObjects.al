// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-close-method
// Scope: in-scope
// Fixtures of "TPG CAM Q Tests" (al-runner 11249): an OnQueryClosePage that raises once and then answers, on the page
// shapes "TPG CAM More Tests" asks only the error on. The table is "TPG CAM Row" (CloseAfterMoveObjects.al).
// local object: the pages' own trigger sets are under test, and the test commits.

page 65413 "TPG CAM Q EdYes"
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
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(WalkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Log.Add('W(' + Format(Walked) + ')');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";
        Raised: Boolean;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' a=' + Format(CloseAction) + ')');
        if not Raised then begin
            Raised := true;
            Error('query close');
        end;
        exit(true);
    end;
}

page 65414 "TPG CAM Q EdNo"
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
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(WalkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Log.Add('W(' + Format(Walked) + ')');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";
        Raised: Boolean;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' a=' + Format(CloseAction) + ')');
        if not Raised then begin
            Raised := true;
            Error('query close');
        end;
        exit(false);
    end;
}

page 65415 "TPG CAM Q SwYes"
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
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(WalkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Log.Add('W(' + Format(Walked) + ')');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";
        Raised: Boolean;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' a=' + Format(CloseAction) + ')');
        if not Raised then begin
            Raised := true;
            Error('query close');
        end;
        exit(true);
    end;
}

page 65416 "TPG CAM Q SwNo"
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
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(WalkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Log.Add('W(' + Format(Walked) + ')');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";
        Raised: Boolean;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' a=' + Format(CloseAction) + ')');
        if not Raised then begin
            Raised := true;
            Error('query close');
        end;
        exit(false);
    end;
}

page 65417 "TPG CAM Q MdYes"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    Editable = false;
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
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(WalkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Log.Add('W(' + Format(Walked) + ')');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";
        Raised: Boolean;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' a=' + Format(CloseAction) + ')');
        if not Raised then begin
            Raised := true;
            Error('query close');
        end;
        exit(true);
    end;
}

page 65418 "TPG CAM Q MdNo"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    Editable = false;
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
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(WalkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Log.Add('W(' + Format(Walked) + ')');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";
        Raised: Boolean;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' a=' + Format(CloseAction) + ')');
        if not Raised then begin
            Raised := true;
            Error('query close');
        end;
        exit(false);
    end;
}

page 65419 "TPG CAM Q TpYes"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    SourceTableTemporary = true;
    Editable = false;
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
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(WalkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Log.Add('W(' + Format(Walked) + ')');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";
        Raised: Boolean;

    trigger OnOpenPage()
    var
        Row: Record "TPG CAM Row";
    begin
        if Row.FindSet() then
            repeat
                Rec := Row;
                Rec.Insert();
            until Row.Next() = 0;
        Rec.FindFirst();
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' a=' + Format(CloseAction) + ')');
        if not Raised then begin
            Raised := true;
            Error('query close');
        end;
        exit(true);
    end;
}

page 65420 "TPG CAM Q TpNo"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    SourceTableTemporary = true;
    Editable = false;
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
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(WalkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Log.Add('W(' + Format(Walked) + ')');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";
        Raised: Boolean;

    trigger OnOpenPage()
    var
        Row: Record "TPG CAM Row";
    begin
        if Row.FindSet() then
            repeat
                Rec := Row;
                Rec.Insert();
            until Row.Next() = 0;
        Rec.FindFirst();
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' a=' + Format(CloseAction) + ')');
        if not Raised then begin
            Raised := true;
            Error('query close');
        end;
        exit(false);
    end;
}

page 65421 "TPG CAM Q WsYes"
{
    PageType = Worksheet;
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
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(WalkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Log.Add('W(' + Format(Walked) + ')');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";
        Raised: Boolean;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' a=' + Format(CloseAction) + ')');
        if not Raised then begin
            Raised := true;
            Error('query close');
        end;
        exit(true);
    end;
}

page 65422 "TPG CAM Q WsNo"
{
    PageType = Worksheet;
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
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(WalkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Log.Add('W(' + Format(Walked) + ')');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";
        Raised: Boolean;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' a=' + Format(CloseAction) + ')');
        if not Raised then begin
            Raised := true;
            Error('query close');
        end;
        exit(false);
    end;
}

page 65423 "TPG CAM Q CrYes"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    Editable = false;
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
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(WalkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Log.Add('W(' + Format(Walked) + ')');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";
        Raised: Boolean;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ')');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' a=' + Format(CloseAction) + ')');
        if not Raised then begin
            Raised := true;
            Error('query close');
        end;
        exit(true);
    end;
}

page 65424 "TPG CAM Q CrNo"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    Editable = false;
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
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(WalkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Log.Add('W(' + Format(Walked) + ')');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";
        Raised: Boolean;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ')');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' a=' + Format(CloseAction) + ')');
        if not Raised then begin
            Raised := true;
            Error('query close');
        end;
        exit(false);
    end;
}

page 65425 "TPG CAM Q CpYes"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    Editable = false;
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
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(WalkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Log.Add('W(' + Format(Walked) + ')');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";
        Raised: Boolean;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' a=' + Format(CloseAction) + ')');
        if not Raised then begin
            Raised := true;
            Error('query close');
        end;
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('X(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ')');
    end;
}

page 65426 "TPG CAM Q CpNo"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    Editable = false;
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
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(WalkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Log.Add('W(' + Format(Walked) + ')');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";
        Raised: Boolean;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' a=' + Format(CloseAction) + ')');
        if not Raised then begin
            Raised := true;
            Error('query close');
        end;
        exit(false);
    end;

    trigger OnClosePage()
    begin
        Log.Add('X(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ')');
    end;
}

page 65427 "TPG CAM Q NrYes"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    Editable = false;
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
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(WalkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Log.Add('W(' + Format(Walked) + ')');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";
        Raised: Boolean;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' a=' + Format(CloseAction) + ')');
        if not Raised then begin
            Raised := true;
            Error('query close');
        end;
        exit(true);
    end;
}

page 65428 "TPG CAM Q NrNo"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    Editable = false;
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
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(WalkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Log.Add('W(' + Format(Walked) + ')');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";
        Raised: Boolean;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' a=' + Format(CloseAction) + ')');
        if not Raised then begin
            Raised := true;
            Error('query close');
        end;
        exit(false);
    end;
}
