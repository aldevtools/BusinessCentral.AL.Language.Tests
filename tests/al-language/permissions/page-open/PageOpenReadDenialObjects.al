// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-permissions-on-database-objects
// Scope: in-scope
// Fixtures used: none (own objects).
// local object: the page triggers that read a table the set cannot read, and the close triggers that record whether the page closed, are the test.
// Objects for PageOpenReadDenial.al (ids 71412-71419; the ids of different object types do not collide).

table 71412 "PERM PageOpen Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; "Extra Count"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("PERM PageOpen Extra" where("Code" = field("Code")));
        }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

table 71413 "PERM PageOpen Extra"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

codeunit 71412 "PERM PageOpen Log"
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

codeunit 71413 "PERM PageOpen Reader"
{
    procedure ReadExtra(RowCode: Code[20])
    var
        Extra: Record "PERM PageOpen Extra";
    begin
        if Extra.Get(RowCode) then;
    end;
}

page 71412 "PERM PageOpen List"
{
    PageType = List;
    SourceTable = "PERM PageOpen Row";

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
        Extra: Record "PERM PageOpen Extra";
        Log: Codeunit "PERM PageOpen Log";
    begin
        Log.Add('get');
        if Extra.Get(Rec."Code") then;
        Log.Add('got');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PERM PageOpen Log";
    begin
        Log.Add('query close');
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "PERM PageOpen Log";
    begin
        Log.Add('close');
    end;
}

page 71413 "PERM PageOpen Card"
{
    PageType = Card;
    SourceTable = "PERM PageOpen Row";

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    var
        Extra: Record "PERM PageOpen Extra";
        Log: Codeunit "PERM PageOpen Log";
    begin
        Log.Add('get');
        if Extra.Get(Rec."Code") then;
        Log.Add('got');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PERM PageOpen Log";
    begin
        Log.Add('query close');
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "PERM PageOpen Log";
    begin
        Log.Add('close');
    end;
}

page 71414 "PERM PageOpen Caption"
{
    PageType = List;
    SourceTable = "PERM PageOpen Row";
    Caption = 'PERM PageOpen Shown Caption';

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
        Extra: Record "PERM PageOpen Extra";
        Log: Codeunit "PERM PageOpen Log";
    begin
        Log.Add('get');
        if Extra.Get(Rec."Code") then;
        Log.Add('got');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PERM PageOpen Log";
    begin
        Log.Add('query close');
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "PERM PageOpen Log";
    begin
        Log.Add('close');
    end;
}

page 71415 "PERM PageOpen Stmt"
{
    PageType = List;
    SourceTable = "PERM PageOpen Row";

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
        Extra: Record "PERM PageOpen Extra";
        Log: Codeunit "PERM PageOpen Log";
    begin
        Log.Add('get');
        Extra.Get(Rec."Code");
        Log.Add('got');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PERM PageOpen Log";
    begin
        Log.Add('query close');
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "PERM PageOpen Log";
    begin
        Log.Add('close');
    end;
}

page 71416 "PERM PageOpen Unit"
{
    PageType = List;
    SourceTable = "PERM PageOpen Row";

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
        Reader: Codeunit "PERM PageOpen Reader";
        Log: Codeunit "PERM PageOpen Log";
    begin
        Log.Add('get');
        Reader.ReadExtra(Rec."Code");
        Log.Add('got');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PERM PageOpen Log";
    begin
        Log.Add('query close');
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "PERM PageOpen Log";
    begin
        Log.Add('close');
    end;
}

page 71417 "PERM PageOpen Calc"
{
    PageType = List;
    SourceTable = "PERM PageOpen Row";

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
        Log: Codeunit "PERM PageOpen Log";
    begin
        Log.Add('get');
        Rec.CalcFields("Extra Count");
        Log.Add('got');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PERM PageOpen Log";
    begin
        Log.Add('query close');
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "PERM PageOpen Log";
    begin
        Log.Add('close');
    end;
}

page 71418 "PERM PageOpen FindSet"
{
    PageType = List;
    SourceTable = "PERM PageOpen Row";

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
        Extra: Record "PERM PageOpen Extra";
        Log: Codeunit "PERM PageOpen Log";
    begin
        Log.Add('get');
        if Extra.FindSet() then;
        Log.Add('got');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PERM PageOpen Log";
    begin
        Log.Add('query close');
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "PERM PageOpen Log";
    begin
        Log.Add('close');
    end;
}

page 71419 "PERM PageOpen IsEmpty"
{
    PageType = List;
    SourceTable = "PERM PageOpen Row";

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
        Extra: Record "PERM PageOpen Extra";
        Log: Codeunit "PERM PageOpen Log";
    begin
        Log.Add('get');
        if Extra.IsEmpty() then;
        Log.Add('got');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PERM PageOpen Log";
    begin
        Log.Add('query close');
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "PERM PageOpen Log";
    begin
        Log.Add('close');
    end;
}

permissionset 71412 "PERM PO DENY"
{
    Assignable = true;
    Permissions =
        tabledata "PERM PageOpen Row" = RIMD,
        page "PERM PageOpen List" = X,
        page "PERM PageOpen Card" = X,
        page "PERM PageOpen Caption" = X,
        page "PERM PageOpen Stmt" = X,
        page "PERM PageOpen Unit" = X,
        page "PERM PageOpen Calc" = X,
        page "PERM PageOpen FindSet" = X,
        page "PERM PageOpen IsEmpty" = X;
}

permissionset 71413 "PERM PO GRANT"
{
    Assignable = true;
    Permissions =
        tabledata "PERM PageOpen Row" = RIMD,
        tabledata "PERM PageOpen Extra" = R,
        page "PERM PageOpen List" = X,
        page "PERM PageOpen Card" = X,
        page "PERM PageOpen Caption" = X,
        page "PERM PageOpen Stmt" = X,
        page "PERM PageOpen Unit" = X,
        page "PERM PageOpen Calc" = X,
        page "PERM PageOpen FindSet" = X,
        page "PERM PageOpen IsEmpty" = X;
}
