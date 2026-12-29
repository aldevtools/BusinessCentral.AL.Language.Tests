// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-permissions-on-database-objects
// Scope: in-scope
// Fixtures used: none (own objects).
// local object: the page triggers that read a table the set cannot read, and the close triggers that record whether the page closed, are the test.
// Objects for PageOpenReadDenial.al (ids 89126-89140; the ids of different object types do not collide).

table 89126 "PERM PageOpen Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

table 89129 "PERM PageOpen FlowRow"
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

table 89130 "PERM PageOpen Flow2Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; "Extra Count"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("PERM PageOpen Extra2" where("Code" = field("Code")));
        }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

table 89131 "PERM PageOpen Extra2"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

table 89127 "PERM PageOpen Extra"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

codeunit 89126 "PERM PageOpen Log"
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

codeunit 89127 "PERM PageOpen Reader"
{
    procedure ReadExtra(RowCode: Code[20])
    var
        Extra: Record "PERM PageOpen Extra";
    begin
        if Extra.Get(RowCode) then;
    end;
}

page 89126 "PERM PageOpen List"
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

page 89127 "PERM PageOpen Card"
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

page 89128 "PERM PageOpen Caption"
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

page 89129 "PERM PageOpen Stmt"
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

page 89130 "PERM PageOpen Unit"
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

page 89131 "PERM PageOpen Calc"
{
    PageType = List;
    SourceTable = "PERM PageOpen FlowRow";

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

page 89132 "PERM PageOpen FindSet"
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

page 89133 "PERM PageOpen IsEmpty"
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

page 89134 "PERM PageOpen Plain"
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
    begin
        if Extra.Get(Rec."Code") then;
    end;
}

page 89135 "PERM PageOpen PlainCard"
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
    begin
        if Extra.Get(Rec."Code") then;
    end;
}

page 89136 "PERM PageOpen Logged"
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
}

page 89137 "PERM PageOpen Closers"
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
    begin
        if Extra.Get(Rec."Code") then;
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

page 89139 "PERM PageOpen FlowUnshown"
{
    PageType = List;
    SourceTable = "PERM PageOpen FlowRow";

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
    begin
        if Extra.Get(Rec."Code") then;
    end;
}

page 89140 "PERM PageOpen FlowOther"
{
    PageType = List;
    SourceTable = "PERM PageOpen Flow2Row";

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
    begin
        if Extra.Get(Rec."Code") then;
    end;
}

permissionset 89126 "PERM PO DENY"
{
    Assignable = true;
    Permissions =
        tabledata "PERM PageOpen Row" = RIMD,
        tabledata "PERM PageOpen FlowRow" = RIMD,
        tabledata "PERM PageOpen Flow2Row" = RIMD,
        page "PERM PageOpen List" = X,
        page "PERM PageOpen Card" = X,
        page "PERM PageOpen Caption" = X,
        page "PERM PageOpen Stmt" = X,
        page "PERM PageOpen Unit" = X,
        page "PERM PageOpen Calc" = X,
        page "PERM PageOpen FindSet" = X,
        page "PERM PageOpen IsEmpty" = X,
        page "PERM PageOpen Plain" = X,
        page "PERM PageOpen PlainCard" = X,
        page "PERM PageOpen Logged" = X,
        page "PERM PageOpen Closers" = X,
        page "PERM PageOpen FlowUnshown" = X,
        page "PERM PageOpen FlowOther" = X;
}

permissionset 89127 "PERM PO GRANT"
{
    Assignable = true;
    Permissions =
        tabledata "PERM PageOpen Row" = RIMD,
        tabledata "PERM PageOpen FlowRow" = RIMD,
        tabledata "PERM PageOpen Flow2Row" = RIMD,
        tabledata "PERM PageOpen Extra" = R,
        page "PERM PageOpen List" = X,
        page "PERM PageOpen Card" = X,
        page "PERM PageOpen Caption" = X,
        page "PERM PageOpen Stmt" = X,
        page "PERM PageOpen Unit" = X,
        page "PERM PageOpen Calc" = X,
        page "PERM PageOpen FindSet" = X,
        page "PERM PageOpen IsEmpty" = X,
        page "PERM PageOpen Plain" = X,
        page "PERM PageOpen PlainCard" = X,
        page "PERM PageOpen Logged" = X,
        page "PERM PageOpen Closers" = X,
        page "PERM PageOpen FlowUnshown" = X,
        page "PERM PageOpen FlowOther" = X;
}

permissionset 89128 "PERM PO READ"
{
    Assignable = true;
    Permissions =
        tabledata "PERM PageOpen Row" = R,
        tabledata "PERM PageOpen FlowRow" = R,
        tabledata "PERM PageOpen Flow2Row" = R,
        page "PERM PageOpen List" = X,
        page "PERM PageOpen Card" = X,
        page "PERM PageOpen Caption" = X,
        page "PERM PageOpen Stmt" = X,
        page "PERM PageOpen Unit" = X,
        page "PERM PageOpen Calc" = X,
        page "PERM PageOpen FindSet" = X,
        page "PERM PageOpen IsEmpty" = X,
        page "PERM PageOpen Plain" = X,
        page "PERM PageOpen PlainCard" = X,
        page "PERM PageOpen Logged" = X,
        page "PERM PageOpen Closers" = X,
        page "PERM PageOpen FlowUnshown" = X,
        page "PERM PageOpen FlowOther" = X;
}

permissionset 89130 "PERM PO READ2"
{
    Assignable = true;
    Permissions =
        tabledata "PERM PageOpen Row" = R,
        tabledata "PERM PageOpen FlowRow" = R,
        tabledata "PERM PageOpen Flow2Row" = R,
        tabledata "PERM PageOpen Extra2" = R,
        page "PERM PageOpen List" = X,
        page "PERM PageOpen Card" = X,
        page "PERM PageOpen Caption" = X,
        page "PERM PageOpen Stmt" = X,
        page "PERM PageOpen Unit" = X,
        page "PERM PageOpen Calc" = X,
        page "PERM PageOpen FindSet" = X,
        page "PERM PageOpen IsEmpty" = X,
        page "PERM PageOpen Plain" = X,
        page "PERM PageOpen PlainCard" = X,
        page "PERM PageOpen Logged" = X,
        page "PERM PageOpen Closers" = X,
        page "PERM PageOpen FlowUnshown" = X,
        page "PERM PageOpen FlowOther" = X;
}

table 89128 "PERM PageOpen ExactRow"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 89138 "PERM PageOpen Exact"
{
    PageType = List;
    SourceTable = "PERM PageOpen ExactRow";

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
    begin
        if Extra.Get(Rec."Code") then;
    end;
}

permissionset 89129 "PERM PO EXACT"
{
    Assignable = true;
    Permissions =
        tabledata "PERM PageOpen ExactRow" = R,
        page "PERM PageOpen Exact" = X;
}

permissionset 89131 "PERM PO EXACT2"
{
    Assignable = true;
    Permissions =
        tabledata "PERM PageOpen ExactRow" = R,
        page "PERM PageOpen Exact" = X,
        page "PERM PageOpen Plain" = X;
}

permissionset 89132 "PERM PO EXACT3"
{
    Assignable = true;
    Permissions =
        tabledata "PERM PageOpen ExactRow" = R,
        tabledata "PERM PageOpen FlowRow" = R,
        page "PERM PageOpen Exact" = X;
}

codeunit 89129 "PERM PageOpen Opener"
{
    trigger OnRun()
    begin
        Page.Run(Page::"PERM PageOpen Plain");
    end;

    procedure RunPlain()
    begin
        Page.Run(Page::"PERM PageOpen Plain");
    end;
}
