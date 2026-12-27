// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope
// Fixtures of "TPG LGK Tests" (al-runner 11547). The table is "TPG CAM Row" (testpage/close-after-move).
// local object: the page's OnAfterGetRecord trigger is what the tests measure.

page 62859 "TPG LGK List"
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
            action(UpdateTrue)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    CurrPage.Update(true);
                    Log.Add('done');
                end;
            }
            action(SaveRecord)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    CurrPage.SaveRecord();
                    Log.Add('done');
                end;
            }
            action(AssignUpdateTrue)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'u';
                    CurrPage.Update(true);
                    Log.Add('done');
                end;
            }
            action(AssignSaveRecord)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'u';
                    CurrPage.SaveRecord();
                    Log.Add('done');
                end;
            }
            action(AssignUpdateFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ')');
                    Rec.Name := 'u';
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
