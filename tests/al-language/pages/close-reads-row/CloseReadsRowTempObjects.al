page 78430 "CRR Temp Sheet Get"
{
    PageType = Worksheet;
    SourceTable = "CRR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(GroupFilter; GroupFilter)
                {
                    ApplicationArea = All;
                    Caption = 'Group Filter';

                    trigger OnValidate()
                    begin
                        Refill();
                    end;
                }
            }
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Recalculate)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Refill();
                end;
            }
        }
    }

    var
        Log: Codeunit "CRR Temp Log";
        GroupFilter: Code[10];

    local procedure Refill()
    var
        Stored: Record "CRR Row";
    begin
        Rec.Reset();
        Rec.DeleteAll();
        if GroupFilter <> '' then
            Stored.SetRange("Host No.", GroupFilter);
        if Stored.FindSet() then
            repeat
                Rec := Stored;
                Rec.Insert();
            until Stored.Next() = 0;
        if Rec.FindFirst() then;
    end;

    trigger OnOpenPage()
    begin
        Refill();
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('G' + Rec."No.");
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q' + Rec."No.");
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('X' + Rec."No.");
    end;
}

page 78431 "CRR Temp Sheet Curr"
{
    PageType = Worksheet;
    SourceTable = "CRR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(GroupFilter; GroupFilter)
                {
                    ApplicationArea = All;
                    Caption = 'Group Filter';

                    trigger OnValidate()
                    begin
                        Refill();
                    end;
                }
            }
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Recalculate)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Refill();
                end;
            }
        }
    }

    var
        Log: Codeunit "CRR Temp Log";
        GroupFilter: Code[10];

    local procedure Refill()
    var
        Stored: Record "CRR Row";
    begin
        Rec.Reset();
        Rec.DeleteAll();
        if GroupFilter <> '' then
            Stored.SetRange("Host No.", GroupFilter);
        if Stored.FindSet() then
            repeat
                Rec := Stored;
                Rec.Insert();
            until Stored.Next() = 0;
        if Rec.FindFirst() then;
    end;

    trigger OnOpenPage()
    begin
        Refill();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Rec."No.");
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q' + Rec."No.");
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('X' + Rec."No.");
    end;
}

page 78432 "CRR Temp Sheet Both"
{
    PageType = Worksheet;
    SourceTable = "CRR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(GroupFilter; GroupFilter)
                {
                    ApplicationArea = All;
                    Caption = 'Group Filter';

                    trigger OnValidate()
                    begin
                        Refill();
                    end;
                }
            }
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Recalculate)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Refill();
                end;
            }
        }
    }

    var
        Log: Codeunit "CRR Temp Log";
        GroupFilter: Code[10];

    local procedure Refill()
    var
        Stored: Record "CRR Row";
    begin
        Rec.Reset();
        Rec.DeleteAll();
        if GroupFilter <> '' then
            Stored.SetRange("Host No.", GroupFilter);
        if Stored.FindSet() then
            repeat
                Rec := Stored;
                Rec.Insert();
            until Stored.Next() = 0;
        if Rec.FindFirst() then;
    end;

    trigger OnOpenPage()
    begin
        Refill();
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('G' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Rec."No.");
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q' + Rec."No.");
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('X' + Rec."No.");
    end;
}
