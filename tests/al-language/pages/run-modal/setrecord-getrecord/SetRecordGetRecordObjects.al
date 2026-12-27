// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-setrecord-method
// Scope: in-scope (Cloud). Fixtures of the SetRecord / GetRecord cells in this folder.
// local object: the page shapes are what the tests check
// BC versions: 27.5, 28.5, 29.0

table 94700 "SGR Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
        field(4; Num; Integer) { InitValue = 7; }
    }
    keys
    {
        key(PK; "Code") { Clustered = true; }
        key(ByName; Name) { }
    }
}

codeunit 94702 "SGR Data"
{
    // All rows are in group C; R is row A with a filter on the group.
    procedure Rows(var R: Record "SGR Row"; Codes: Text)
    var
        I: Integer;
    begin
        R.Reset();
        R.DeleteAll();
        for I := 1 to StrLen(Codes) do
            Add(CopyStr(Codes, I, 1), 'stored' + CopyStr(Codes, I, 1), 'C');
        Commit();
        R.Get('A');
        R.SetRange(Grp, 'C');
    end;

    // Rows A and B in group C, row Z in group Z; R is row A without a filter.
    procedure TwoGroups(var R: Record "SGR Row")
    begin
        R.Reset();
        R.DeleteAll();
        Add('A', 'storedA', 'C');
        Add('B', 'storedB', 'C');
        Add('Z', 'storedZ', 'Z');
        Commit();
        R.Get('A');
    end;

    // The order by name is B, C, A.
    procedure NamedOutOfOrder(var R: Record "SGR Row")
    begin
        R.Reset();
        R.DeleteAll();
        Add('A', 'n3', 'C');
        Add('B', 'n1', 'C');
        Add('C', 'n2', 'C');
        Commit();
        R.Get('C');
    end;

    local procedure Add(C: Text; N: Text; G: Text)
    var
        Row: Record "SGR Row";
    begin
        Row.Init();
        Row."Code" := CopyStr(C, 1, 10);
        Row.Name := CopyStr(N, 1, 30);
        Row.Grp := CopyStr(G, 1, 10);
        Row.Num := 3;
        Row.Insert();
    end;

    procedure LeaveView(Which: Code[10])
    var
        Row: Record "SGR Row";
    begin
        Row.Get(Which);
        Row.Grp := 'X';
        Row.Modify();
    end;

    procedure Show(R: Record "SGR Row"): Text
    begin
        exit(R."Code" + '/' + R.Name + '/' + R.Grp + '/' + Format(R.Num));
    end;

    procedure Filters(var R: Record "SGR Row") Result: Text
    begin
        R.FilterGroup(0);
        Result := 'g0=[' + R.GetFilters() + ']';
        R.FilterGroup(2);
        Result += 'g2=[' + R.GetFilters() + ']';
        R.FilterGroup(0);
    end;
}

page 94700 "SGR Card"
{
    PageType = Card;
    SourceTable = "SGR Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Grp; Rec.Grp) { ApplicationArea = All; }
        }
    }
}

page 94701 "SGR List"
{
    PageType = List;
    SourceTable = "SGR Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
            }
            field(OpenFilters; OpenTxt) { ApplicationArea = All; }
            field(ActionFilters; ActionTxt) { ApplicationArea = All; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(ReadFilters)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    ActionTxt := Data.Filters(Rec);
                end;
            }
            action(MarkOnly)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    if Rec.FindSet() then
                        repeat
                            Rec.Mark(true);
                        until Rec.Next() = 0;
                    if Rec.FindFirst() then;
                    Rec.MarkedOnly(true);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        OpenTxt := Data.Filters(Rec);
    end;

    var
        Data: Codeunit "SGR Data";
        OpenTxt: Text;
        ActionTxt: Text;
}

page 94702 "SGR Worksheet"
{
    PageType = Worksheet;
    SourceTable = "SGR Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
            }
            field(OpenFilters; OpenTxt) { ApplicationArea = All; }
            field(ActionFilters; ActionTxt) { ApplicationArea = All; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(ReadFilters)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    ActionTxt := Data.Filters(Rec);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        OpenTxt := Data.Filters(Rec);
    end;

    var
        Data: Codeunit "SGR Data";
        OpenTxt: Text;
        ActionTxt: Text;
}

page 94703 "SGR Document"
{
    PageType = Document;
    SourceTable = "SGR Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
                field(OpenFilters; OpenTxt) { ApplicationArea = All; }
                field(ActionFilters; ActionTxt) { ApplicationArea = All; }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(ReadFilters)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    ActionTxt := Data.Filters(Rec);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        OpenTxt := Data.Filters(Rec);
    end;

    var
        Data: Codeunit "SGR Data";
        OpenTxt: Text;
        ActionTxt: Text;
}

page 94704 "SGR ListPlus"
{
    PageType = ListPlus;
    SourceTable = "SGR Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
            }
            field(OpenFilters; OpenTxt) { ApplicationArea = All; }
            field(ActionFilters; ActionTxt) { ApplicationArea = All; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(ReadFilters)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    ActionTxt := Data.Filters(Rec);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        OpenTxt := Data.Filters(Rec);
    end;

    var
        Data: Codeunit "SGR Data";
        OpenTxt: Text;
        ActionTxt: Text;
}
