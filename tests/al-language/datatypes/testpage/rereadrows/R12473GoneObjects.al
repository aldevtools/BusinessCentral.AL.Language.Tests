table 87509 "RVQ G Row"
{
    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Txt; Text[30]) { }
    }
    keys { key(PK; "No.") { } }
}

codeunit 87509 "RVQ G Log"
{
    SingleInstance = true;

    var
        Trace: Text;

    procedure Add(Value: Text)
    begin
        Trace += Value + ' ';
    end;

    procedure Take() Result: Text
    begin
        Result := Trace.TrimEnd();
        Trace := '';
    end;
}

page 87509 "RVQ G List"
{
    PageType = List;
    SourceTable = "RVQ G Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Txt; Rec.Txt) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "RVQ G Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('G' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Rec."No.");
    end;
}

page 87510 "RVQ G Find List"
{
    PageType = List;
    SourceTable = "RVQ G Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Txt; Rec.Txt) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "RVQ G Log";

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Log.Add('F(' + Which + ')');
        exit(Rec.Find(Which));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('G' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Rec."No.");
    end;
}

page 87511 "RVQ G Temp List"
{
    PageType = List;
    SourceTable = "RVQ G Row";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Txt; Rec.Txt) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Chg)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Txt := 'changed';
                    Rec.Modify();
                end;
            }
        }
    }

    var
        Log: Codeunit "RVQ G Log";

    trigger OnOpenPage()
    var
        Stored: Record "RVQ G Row";
    begin
        if Stored.FindSet() then
            repeat
                Rec := Stored;
                Rec.Insert();
            until Stored.Next() = 0;
        if Rec.FindFirst() then;
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('G' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Rec."No.");
    end;
}

page 87512 "RVQ G Part 1"
{
    PageType = ListPart;
    SourceTable = "RVQ G Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "RVQ G Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('1G' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('1C' + Rec."No.");
    end;
}

page 87513 "RVQ G Part 2"
{
    PageType = ListPart;
    SourceTable = "RVQ G Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "RVQ G Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('2G' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('2C' + Rec."No.");
    end;
}

page 87514 "RVQ G Part 3"
{
    PageType = ListPart;
    SourceTable = "RVQ G Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "RVQ G Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('3G' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('3C' + Rec."No.");
    end;
}

page 87515 "RVQ G One Part List"
{
    PageType = List;
    SourceTable = "RVQ G Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
            part(P1; "RVQ G Part 1") { ApplicationArea = All; SubPageLink = "No." = field("No."); }
        }
    }

    var
        Log: Codeunit "RVQ G Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('G' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Rec."No.");
    end;
}

page 87516 "RVQ G Two Part List"
{
    PageType = List;
    SourceTable = "RVQ G Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
            part(P1; "RVQ G Part 1") { ApplicationArea = All; SubPageLink = "No." = field("No."); }
            part(P2; "RVQ G Part 2") { ApplicationArea = All; SubPageLink = "No." = field("No."); }
        }
    }

    var
        Log: Codeunit "RVQ G Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('G' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Rec."No.");
    end;
}

page 87517 "RVQ G Three Part List"
{
    PageType = List;
    SourceTable = "RVQ G Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
            // layout order differs from the part numbers: Part 3, Part 1, Part 2
            part(P3; "RVQ G Part 3") { ApplicationArea = All; SubPageLink = "No." = field("No."); }
            part(P1; "RVQ G Part 1") { ApplicationArea = All; SubPageLink = "No." = field("No."); }
            part(P2; "RVQ G Part 2") { ApplicationArea = All; SubPageLink = "No." = field("No."); }
        }
    }

    var
        Log: Codeunit "RVQ G Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('G' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Rec."No.");
    end;
}
