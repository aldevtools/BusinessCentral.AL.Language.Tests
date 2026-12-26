// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal--method
// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Fixtures used: own tables, pages and codeunits, Library Assert.
// Probe (values observed on BC 28.5; not observed on BC 27 or 29). Area: the built-in OK, Cancel and close of a modal page after the handler changed, marked, deleted or filtered out
//   the row, over page type, run form and a second run.
// local object: the page shapes are what the tests check
// BC versions: 27, 28, 29

table 96400 "RCA Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
        field(4; Num; Integer) { InitValue = 7; }
        field(5; Rank; Integer) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

codeunit 96400 "RCA Data"
{
    procedure Seed(State: Text)
    var
        Row: Record "RCA Row";
    begin
        Row.DeleteAll();
        Add('A', 'C');
        if State.EndsWith('2') then
            Add('B', 'C');
        Add('Z', 'Z');
        Commit();
    end;

    local procedure Add(C: Code[10]; G: Code[10])
    var
        Row: Record "RCA Row";
    begin
        Row."Code" := C;
        Row.Name := 'st' + C;
        Row.Grp := G;
        Row.Num := 3;
        Row.Insert();
    end;

    procedure Outside(State: Text)
    var
        Row: Record "RCA Row";
    begin
        case State of
            'ModIn':
                begin
                    Row.Get('A');
                    Row.Name := 'db';
                    Row.Modify();
                end;
            'ModOut', 'ModOut2':
                begin
                    Row.Get('A');
                    Row.Grp := 'X';
                    Row.Modify();
                end;
            'Del', 'Del2':
                begin
                    Row.Get('A');
                    Row.Delete();
                end;
        end;
    end;

    procedure Show(R: Record "RCA Row"): Text
    begin
        exit(R."Code" + '/' + R.Name + '/' + R.Grp + '/' + Format(R.Num) + '/' + Format(R.Rank));
    end;

    procedure Db(): Text
    var
        Row: Record "RCA Row";
    begin
        if Row.Get('A') then
            exit(Show(Row));
        exit('gone');
    end;
}

page 96400 "RCA L Page"
{
    PageType = List;
    SourceTable = "RCA Row";
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { }
                field(Name; Rec.Name) { }
                field(Grp; Rec.Grp) { }
                field(Num; Rec.Num)
                {
                    trigger OnValidate()
                    begin
                        Rec.Mark(false);
                    end;
                }
                field(Rank; Rec.Rank)
                {
                    trigger OnValidate()
                    begin
                        Rec.Mark(true);
                    end;
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Save)
            {
                trigger OnAction()
                begin
                    CurrPage.SaveRecord();
                end;
            }
            action(MarkOnly)
            {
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
}

page 96401 "RCA C Page"
{
    PageType = Card;
    SourceTable = "RCA Row";
    layout
    {
        area(Content)
        {
            group(Fields)
            {
                field("Code"; Rec."Code") { }
                field(Name; Rec.Name) { }
                field(Grp; Rec.Grp) { }
                field(Num; Rec.Num)
                {
                    trigger OnValidate()
                    begin
                        Rec.Mark(false);
                    end;
                }
                field(Rank; Rec.Rank)
                {
                    trigger OnValidate()
                    begin
                        Rec.Mark(true);
                    end;
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Save)
            {
                trigger OnAction()
                begin
                    CurrPage.SaveRecord();
                end;
            }
            action(MarkOnly)
            {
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
}

page 96402 "RCA D Page"
{
    PageType = StandardDialog;
    SourceTable = "RCA Row";
    layout
    {
        area(Content)
        {
            group(Fields)
            {
                field("Code"; Rec."Code") { }
                field(Name; Rec.Name) { }
                field(Grp; Rec.Grp) { }
                field(Num; Rec.Num)
                {
                    trigger OnValidate()
                    begin
                        Rec.Mark(false);
                    end;
                }
                field(Rank; Rec.Rank)
                {
                    trigger OnValidate()
                    begin
                        Rec.Mark(true);
                    end;
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Save)
            {
                trigger OnAction()
                begin
                    CurrPage.SaveRecord();
                end;
            }
            action(MarkOnly)
            {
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
}

page 96403 "RCA W Page"
{
    PageType = Worksheet;
    SourceTable = "RCA Row";
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { }
                field(Name; Rec.Name) { }
                field(Grp; Rec.Grp) { }
                field(Num; Rec.Num)
                {
                    trigger OnValidate()
                    begin
                        Rec.Mark(false);
                    end;
                }
                field(Rank; Rec.Rank)
                {
                    trigger OnValidate()
                    begin
                        Rec.Mark(true);
                    end;
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Save)
            {
                trigger OnAction()
                begin
                    CurrPage.SaveRecord();
                end;
            }
            action(MarkOnly)
            {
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
}

page 96404 "RCA G Page"
{
    PageType = List;
    SourceTable = "RCA Row";
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { }
                field(Name; Rec.Name) { }
                field(Grp; Rec.Grp) { }
                field(Num; Rec.Num)
                {
                    trigger OnValidate()
                    begin
                        Rec.Mark(false);
                    end;
                }
                field(Rank; Rec.Rank)
                {
                    trigger OnValidate()
                    begin
                        Rec.Mark(true);
                    end;
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Save)
            {
                trigger OnAction()
                begin
                    CurrPage.SaveRecord();
                end;
            }
            action(MarkOnly)
            {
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

    trigger OnAfterGetRecord()
    begin
        Reads += 1;
    end;

    var
        Reads: Integer;
}
