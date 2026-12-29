// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-permissions-on-database-objects
// Scope: in-scope
// Fixtures used: none (own objects).
// local object: the page triggers that read a table the set cannot read, and the close triggers that record whether the page closed, are the test.
// Objects for PageOpenReadDenial.al (ids 71412-71419; the ids of different object types do not collide).

table 71412 "LT PO Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; "Extra Count"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT PO Extra" where("Code" = field("Code")));
        }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

table 71413 "LT PO Extra"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

codeunit 71412 "LT PO Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;
}

codeunit 71413 "LT PO Reader"
{
    procedure ReadExtra(RowCode: Code[20])
    var
        Extra: Record "LT PO Extra";
    begin
        if Extra.Get(RowCode) then;
    end;
}

page 71412 "LT PO List"
{
    PageType = List;
    SourceTable = "LT PO Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Extra: Record "LT PO Extra";
    begin
        if Extra.Get(Rec."Code") then;
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT PO Log";
    begin
        Log.Add('query close');
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT PO Log";
    begin
        Log.Add('close');
    end;
}

page 71413 "LT PO Card"
{
    PageType = Card;
    SourceTable = "LT PO Row";

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    var
        Extra: Record "LT PO Extra";
    begin
        if Extra.Get(Rec."Code") then;
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT PO Log";
    begin
        Log.Add('query close');
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT PO Log";
    begin
        Log.Add('close');
    end;
}

page 71414 "LT PO Caption"
{
    PageType = List;
    SourceTable = "LT PO Row";
    Caption = 'LT PO Shown Caption';

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Extra: Record "LT PO Extra";
    begin
        if Extra.Get(Rec."Code") then;
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT PO Log";
    begin
        Log.Add('query close');
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT PO Log";
    begin
        Log.Add('close');
    end;
}

page 71415 "LT PO Stmt"
{
    PageType = List;
    SourceTable = "LT PO Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Extra: Record "LT PO Extra";
    begin
        Extra.Get(Rec."Code");
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT PO Log";
    begin
        Log.Add('query close');
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT PO Log";
    begin
        Log.Add('close');
    end;
}

page 71416 "LT PO Unit"
{
    PageType = List;
    SourceTable = "LT PO Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Reader: Codeunit "LT PO Reader";
    begin
        Reader.ReadExtra(Rec."Code");
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT PO Log";
    begin
        Log.Add('query close');
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT PO Log";
    begin
        Log.Add('close');
    end;
}

page 71417 "LT PO Calc"
{
    PageType = List;
    SourceTable = "LT PO Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Rec.CalcFields("Extra Count");
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT PO Log";
    begin
        Log.Add('query close');
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT PO Log";
    begin
        Log.Add('close');
    end;
}

page 71418 "LT PO FindSet"
{
    PageType = List;
    SourceTable = "LT PO Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Extra: Record "LT PO Extra";
    begin
        if Extra.FindSet() then;
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT PO Log";
    begin
        Log.Add('query close');
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT PO Log";
    begin
        Log.Add('close');
    end;
}

page 71419 "LT PO IsEmpty"
{
    PageType = List;
    SourceTable = "LT PO Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Extra: Record "LT PO Extra";
    begin
        if Extra.IsEmpty() then;
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT PO Log";
    begin
        Log.Add('query close');
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT PO Log";
    begin
        Log.Add('close');
    end;
}

permissionset 71412 "LT PO DENY"
{
    Assignable = true;
    Permissions =
        tabledata "LT PO Row" = RIMD,
        page "LT PO List" = X,
        page "LT PO Card" = X,
        page "LT PO Caption" = X,
        page "LT PO Stmt" = X,
        page "LT PO Unit" = X,
        page "LT PO Calc" = X,
        page "LT PO FindSet" = X,
        page "LT PO IsEmpty" = X;
}

permissionset 71413 "LT PO GRANT"
{
    Assignable = true;
    Permissions =
        tabledata "LT PO Row" = RIMD,
        tabledata "LT PO Extra" = R,
        page "LT PO List" = X,
        page "LT PO Card" = X,
        page "LT PO Caption" = X,
        page "LT PO Stmt" = X,
        page "LT PO Unit" = X,
        page "LT PO Calc" = X,
        page "LT PO FindSet" = X,
        page "LT PO IsEmpty" = X;
}
