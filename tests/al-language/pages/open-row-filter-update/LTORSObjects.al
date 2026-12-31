// Fixtures of "LT ORS Tests" (79902): Lists whose header control sets a filter and calls CurrPage.Update(false).
// "LT ORS Rows" filters Batch to 1 in OnOpenPage and has fixed filters per value. The other Lists take the filter from
// the log codeunit and differ only in their record triggers. The log is this test codeunit's own.
// `R4` = OnAfterGetRecord of row 4, `N0` = OnNewRecord, `C4` = OnAfterGetCurrRecord, `V1`/`v1` = the header control's
// OnValidate before and after, with Rec."No.", `A4` = the action, followed by Rec.GetFilters().

table 79917 "LT ORS Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { DataClassification = SystemMetadata; }
        field(2; Batch; Integer) { DataClassification = SystemMetadata; }
        field(3; Note; Integer) { DataClassification = SystemMetadata; }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

codeunit 79903 "LT ORS Log"
{
    SingleInstance = true;

    var
        Trace: Text;
        Expr: Text;

    procedure Reset()
    begin
        Trace := '';
        Expr := '';
    end;

    procedure Add(T: Text)
    begin
        Trace += T + ';';
    end;

    procedure Get(): Text
    begin
        exit(Trace);
    end;

    procedure SetExpr(T: Text)
    begin
        Expr := T;
    end;

    procedure GetExpr(): Text
    begin
        exit(Expr);
    end;
}

page 79911 "LT ORS Rows"
{
    PageType = List;
    SourceTable = "LT ORS Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(SelCtl; Sel)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Log.Add('V' + Format(Rec."No."));
                    case Sel of
                        1:
                            Rec.SetRange(Batch, 1);
                        2:
                            Rec.SetFilter(Batch, '1|3');
                        3:
                            Rec.SetRange(Batch, 3);
                        4:
                            Rec.SetRange(Batch, 3, 4);
                        5:
                            Rec.SetRange(Batch, 0, 1);
                    end;
                    CurrPage.Update(false);
                    Log.Add('v' + Format(Rec."No."));
                end;
            }
            repeater(Lines)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A' + Format(Rec."No.") + ' ' + Rec.GetFilters());
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        Rec.SetRange(Batch, 1);
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N' + Format(Rec."No."));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."No."));
    end;

    var
        Log: Codeunit "LT ORS Log";
        Sel: Integer;
}

page 79912 "LT ORS All"
{
    PageType = List;
    SourceTable = "LT ORS Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(SelCtl; Sel)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Log.Add('V' + Format(Rec."No."));
                    Rec.SetFilter(Batch, Log.GetExpr());
                    CurrPage.Update(false);
                    Log.Add('v' + Format(Rec."No."));
                end;
            }
            repeater(Lines)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A' + Format(Rec."No.") + ' ' + Rec.GetFilters());
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N' + Format(Rec."No."));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec."No."));
    end;

    var
        Log: Codeunit "LT ORS Log";
        Sel: Integer;
}

page 79913 "LT ORS Get"
{
    PageType = List;
    SourceTable = "LT ORS Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(SelCtl; Sel)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Log.Add('V' + Format(Rec."No."));
                    Rec.SetFilter(Batch, Log.GetExpr());
                    CurrPage.Update(false);
                    Log.Add('v' + Format(Rec."No."));
                end;
            }
            repeater(Lines)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A' + Format(Rec."No.") + ' ' + Rec.GetFilters());
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."No."));
    end;

    var
        Log: Codeunit "LT ORS Log";
        Sel: Integer;
}

page 79914 "LT ORS Curr"
{
    PageType = List;
    SourceTable = "LT ORS Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(SelCtl; Sel)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Log.Add('V' + Format(Rec."No."));
                    Rec.SetFilter(Batch, Log.GetExpr());
                    CurrPage.Update(false);
                    Log.Add('v' + Format(Rec."No."));
                end;
            }
            repeater(Lines)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A' + Format(Rec."No.") + ' ' + Rec.GetFilters());
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec."No."));
    end;

    var
        Log: Codeunit "LT ORS Log";
        Sel: Integer;
}

page 79915 "LT ORS New"
{
    PageType = List;
    SourceTable = "LT ORS Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(SelCtl; Sel)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Log.Add('V' + Format(Rec."No."));
                    Rec.SetFilter(Batch, Log.GetExpr());
                    CurrPage.Update(false);
                    Log.Add('v' + Format(Rec."No."));
                end;
            }
            repeater(Lines)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A' + Format(Rec."No.") + ' ' + Rec.GetFilters());
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N' + Format(Rec."No."));
    end;

    var
        Log: Codeunit "LT ORS Log";
        Sel: Integer;
}

page 79916 "LT ORS None"
{
    PageType = List;
    SourceTable = "LT ORS Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(SelCtl; Sel)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Log.Add('V' + Format(Rec."No."));
                    Rec.SetFilter(Batch, Log.GetExpr());
                    CurrPage.Update(false);
                    Log.Add('v' + Format(Rec."No."));
                end;
            }
            repeater(Lines)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A' + Format(Rec."No.") + ' ' + Rec.GetFilters());
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
    end;

    var
        Log: Codeunit "LT ORS Log";
        Sel: Integer;
}
