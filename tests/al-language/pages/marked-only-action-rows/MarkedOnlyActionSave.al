// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/
//   dev-itpro/developer/methods-auto/record/record-markedonly-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Assert (60021), the table, log codeunit and part of MarkedOnlyActionRows.al
// BC versions: 27.5+
// local object: the page actions, variables, parts and triggers are what the tests check.
//
// A save by a page action and what follows it in the same or a second action (AL Runner issue 10550).
// The action "Run" executes the steps of the script the test sets: move = Rec.FindLast, chg/chg2 = Rec.Val assignment,
// on/off = Rec.MarkedOnly, save = CurrPage.SaveRecord, upd = CurrPage.Update(true).
// The tests are in MarkedOnlyActionRows.al: the SingleInstance log codeunit has one test codeunit as its owner.

page 76407 "REC MarkedSave Run"
{
    PageType = List;
    SourceTable = "REC MarkedMoves Row";
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Mark; Marked)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Mark(Marked);
                        Log.Add('val' + Format(Rec.No) + Format(Marked, 0, 2));
                    end;
                }
                field(No; Rec.No)
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field(Val; Rec.Val)
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Run)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Step: Text;
                begin
                    foreach Step in Log.Script().Split(',') do
                        case Step of
                            'move':
                                Rec.FindLast();
                            'chg':
                                Rec.Val := 999;
                            'chg2':
                                Rec.Val := 555;
                            'on':
                                Rec.MarkedOnly(true);
                            'off':
                                Rec.MarkedOnly(false);
                            'save':
                                CurrPage.SaveRecord();
                            'upd':
                                CurrPage.Update(true);
                            'keep':
                                Rec.MarkedOnly(true);
                        end;
                    Log.Add('act:' + Format(Rec.No) + '/' + Format(Rec.Val) + '/' + Format(Rec.MarkedOnly(), 0, 2));
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        i: Integer;
        Part: Text;
    begin
        Log.Add('open');
        if Log.PresetMarks() <> '' then
            foreach Part in Log.PresetMarks().Split(',') do begin
                Evaluate(i, Part);
                Rec.Get(i);
                Rec.Mark(true);
            end;
        if Rec.FindFirst() then;
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr' + Format(Rec.No));
        Marked := Rec.Mark();
    end;

    var
        Log: Codeunit "REC MarkedMoves Log";
        Marked: Boolean;
        ShowMarkedOnly: Boolean;
        PageVar: Text;
}

page 76408 "REC MarkedSave Full"
{
    PageType = List;
    SourceTable = "REC MarkedMoves Row";
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Mark; Marked)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Mark(Marked);
                        Log.Add('val' + Format(Rec.No) + Format(Marked, 0, 2));
                    end;
                }
                field(No; Rec.No)
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field(Val; Rec.Val)
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Run)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Step: Text;
                begin
                    foreach Step in Log.Script().Split(',') do
                        case Step of
                            'move':
                                Rec.FindLast();
                            'chg':
                                Rec.Val := 999;
                            'chg2':
                                Rec.Val := 555;
                            'on':
                                Rec.MarkedOnly(true);
                            'off':
                                Rec.MarkedOnly(false);
                            'save':
                                CurrPage.SaveRecord();
                            'upd':
                                CurrPage.Update(true);
                            'keep':
                                Rec.MarkedOnly(true);
                        end;
                    Log.Add('act:' + Format(Rec.No) + '/' + Format(Rec.Val) + '/' + Format(Rec.MarkedOnly(), 0, 2));
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        i: Integer;
        Part: Text;
    begin
        Log.Add('open');
        if Log.PresetMarks() <> '' then
            foreach Part in Log.PresetMarks().Split(',') do begin
                Evaluate(i, Part);
                Rec.Get(i);
                Rec.Mark(true);
            end;
        if Rec.FindFirst() then;
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr' + Format(Rec.No));
        Marked := Rec.Mark();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('agcr' + Format(Rec.No));
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('pom' + Format(Rec.No) + ':' + Format(xRec.Val) + '>' + Format(Rec.Val));
        exit(true);
    end;

    var
        Log: Codeunit "REC MarkedMoves Log";
        Marked: Boolean;
        ShowMarkedOnly: Boolean;
        PageVar: Text;
}

page 76409 "REC MarkedSave VarShown"
{
    PageType = List;
    SourceTable = "REC MarkedMoves Row";
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Mark; Marked)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Mark(Marked);
                        Log.Add('val' + Format(Rec.No) + Format(Marked, 0, 2));
                    end;
                }
                field(No; Rec.No)
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field(Val; Rec.Val)
                {
                    ApplicationArea = All;
                }
                field(PV; PageVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('pgv' + Format(Rec.No) + ':' + Format(Rec.Val) + ':' + PageVar);
                    end;
                }
            }
            part(Sub; "REC MarkedMoves Part")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Show)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    ShowMarkedOnly := not ShowMarkedOnly;
                    Rec.MarkedOnly(ShowMarkedOnly);
                    Log.Add('act:' + Format(Rec.No) + '/' + Format(Rec.MarkedOnly(), 0, 2));
                end;
            }
            action(Noop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('act:' + Format(Rec.No) + '/' + Format(Rec.Val) + '/' + PageVar);
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        i: Integer;
        Part: Text;
    begin
        Log.Add('open');
        if Log.PresetMarks() <> '' then
            foreach Part in Log.PresetMarks().Split(',') do begin
                Evaluate(i, Part);
                Rec.Get(i);
                Rec.Mark(true);
            end;
        if Rec.FindFirst() then;
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr' + Format(Rec.No));
        Marked := Rec.Mark();
    end;

    var
        Log: Codeunit "REC MarkedMoves Log";
        Marked: Boolean;
        ShowMarkedOnly: Boolean;
        PageVar: Text;
}

page 76410 "REC MarkedSave VarLinked"
{
    PageType = List;
    SourceTable = "REC MarkedMoves Row";
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Mark; Marked)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Mark(Marked);
                        Log.Add('val' + Format(Rec.No) + Format(Marked, 0, 2));
                    end;
                }
                field(No; Rec.No)
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field(Val; Rec.Val)
                {
                    ApplicationArea = All;
                }
                field(PV; PageVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('pgv' + Format(Rec.No) + ':' + Format(Rec.Val) + ':' + PageVar);
                    end;
                }
            }
            part(Sub; "REC MarkedMoves Part")
            {
                ApplicationArea = All;
                SubPageLink = No = field(No);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Show)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    ShowMarkedOnly := not ShowMarkedOnly;
                    Rec.MarkedOnly(ShowMarkedOnly);
                    Log.Add('act:' + Format(Rec.No) + '/' + Format(Rec.MarkedOnly(), 0, 2));
                end;
            }
            action(Noop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('act:' + Format(Rec.No) + '/' + Format(Rec.Val) + '/' + PageVar);
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        i: Integer;
        Part: Text;
    begin
        Log.Add('open');
        if Log.PresetMarks() <> '' then
            foreach Part in Log.PresetMarks().Split(',') do begin
                Evaluate(i, Part);
                Rec.Get(i);
                Rec.Mark(true);
            end;
        if Rec.FindFirst() then;
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr' + Format(Rec.No));
        Marked := Rec.Mark();
    end;

    var
        Log: Codeunit "REC MarkedMoves Log";
        Marked: Boolean;
        ShowMarkedOnly: Boolean;
        PageVar: Text;
}

page 76414 "REC MarkedSave VarNone"
{
    PageType = List;
    SourceTable = "REC MarkedMoves Row";
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Mark; Marked)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Mark(Marked);
                        Log.Add('val' + Format(Rec.No) + Format(Marked, 0, 2));
                    end;
                }
                field(No; Rec.No)
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field(Val; Rec.Val)
                {
                    ApplicationArea = All;
                }
                field(PV; PageVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('pgv' + Format(Rec.No) + ':' + Format(Rec.Val) + ':' + PageVar);
                    end;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Show)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    ShowMarkedOnly := not ShowMarkedOnly;
                    Rec.MarkedOnly(ShowMarkedOnly);
                    Log.Add('act:' + Format(Rec.No) + '/' + Format(Rec.MarkedOnly(), 0, 2));
                end;
            }
            action(Noop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('act:' + Format(Rec.No) + '/' + Format(Rec.Val) + '/' + PageVar);
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        i: Integer;
        Part: Text;
    begin
        Log.Add('open');
        if Log.PresetMarks() <> '' then
            foreach Part in Log.PresetMarks().Split(',') do begin
                Evaluate(i, Part);
                Rec.Get(i);
                Rec.Mark(true);
            end;
        if Rec.FindFirst() then;
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr' + Format(Rec.No));
        Marked := Rec.Mark();
    end;

    var
        Log: Codeunit "REC MarkedMoves Log";
        Marked: Boolean;
        ShowMarkedOnly: Boolean;
        PageVar: Text;
}
