// Cross-app fixture of the probe of al-runner issue 10400 (test: AL Language Coverage Tests app,
// pages/extensions/ModifyVariableControlPartReads.al).
// - "XA ModVarPR ListPlus": a ListPlus page with a source table, two controls bound to page variables of an enum type, each with
//   its own OnValidate, and a ListPart, as page 99000887 "Work Center Load" of Base Application is; the dependent app extends
//   it with modify(ViewBy) and a CardPart of its own.
// - "XA ModVarPR Lines" and "XA ModVarPR Line": the ListPart and its table, one row per line with a Capacity column, as page
//   99000888 "Work Center Load Lines" is the part MachineCenterLoadLines of Work Center Load.
// The page's source table, the member list and the log are those of the probe of issue 9956 (ModVarPTXaObjects.al).

table 77676 "XA ModVarPR Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Line No."; Integer) { }
        field(2; Capacity; Decimal) { }
    }

    keys
    {
        key(PK; "Line No.") { Clustered = true; }
    }
}

page 77677 "XA ModVarPR Lines"
{
    PageType = ListPart;
    SourceTable = "XA ModVarPR Line";
    UsageCategory = None;
    Caption = 'XA ModVarPR Lines';

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.")
                {
                    ApplicationArea = All;
                }
                field(Capacity; Rec.Capacity)
                {
                    ApplicationArea = All;
                }
            }
        }
    }
}

page 77678 "XA ModVarPR ListPlus"
{
    PageType = ListPlus;
    SourceTable = "XA ModVarPT Row";
    UsageCategory = None;
    Caption = 'XA ModVarPR ListPlus';

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(ViewBy; ViewBy)
                {
                    ApplicationArea = All;
                    Caption = 'View by';

                    trigger OnValidate()
                    begin
                        Log.Add('xa.ViewBy(' + Format(ViewBy) + ')');
                    end;
                }
                field(ViewAs; ViewAs)
                {
                    ApplicationArea = All;
                    Caption = 'View as';

                    trigger OnValidate()
                    begin
                        Log.Add('xa.ViewAs(' + Format(ViewAs) + ')');
                    end;
                }
            }
            part(Lines; "XA ModVarPR Lines")
            {
                ApplicationArea = All;
            }
        }
    }

    var
        Log: Codeunit "XA ModVarPT Log";
        ViewBy: Enum "XA ModVarPT Period";
        ViewAs: Enum "XA ModVarPT Period";
}
