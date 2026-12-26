// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal--method
// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Fixtures used: own tables, pages and codeunits, Library Assert.
// Probe (values observed on BC 28.5; not observed on BC 27 or 29). Area: the same record where an action of the page saved the row or set the marked view.
// local object: the page shapes are what the tests check
// BC versions: 27, 28, 29

table 96401 "RCB Row"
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

codeunit 96422 "RCB Data"
{
    procedure Seed(State: Text)
    var
        Row: Record "RCB Row";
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
        Row: Record "RCB Row";
    begin
        Row."Code" := C;
        Row.Name := 'st' + C;
        Row.Grp := G;
        Row.Num := 3;
        Row.Insert();
    end;

    procedure Outside(State: Text)
    var
        Row: Record "RCB Row";
    begin
        case State of
            'ModIn':
                begin
                    Row.Get('A');
                    Row.Name := 'db';
                    Row.Modify();
                end;
            'ModOut', 'ModOut2', 'ModOutNop', 'ModOutNop2', 'ModOutUpd', 'ModOutUpd2':
                begin
                    Row.Get('A');
                    Row.Grp := 'X';
                    Row.Modify();
                end;
            'Del', 'Del2', 'DelNop', 'DelNop2':
                begin
                    Row.Get('A');
                    Row.Delete();
                end;
        end;
    end;

    procedure Show(R: Record "RCB Row"): Text
    begin
        exit(R."Code" + '/' + R.Name + '/' + R.Grp + '/' + Format(R.Num) + '/' + Format(R.Rank));
    end;

    procedure Db(): Text
    var
        Row: Record "RCB Row";
    begin
        if Row.Get('A') then
            exit(Show(Row));
        exit('gone');
    end;
}

page 96406 "RCB L Page"
{
    PageType = List;
    SourceTable = "RCB Row";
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
            action(Nop)
            {
                trigger OnAction()
                begin
                end;
            }
            action(Upd)
            {
                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(Out)
            {
                trigger OnAction()
                begin
                    Rec.Grp := 'X';
                    Rec.Modify();
                end;
            }
            action(DelRow)
            {
                trigger OnAction()
                begin
                    Rec.Delete();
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

page 96407 "RCB C Page"
{
    PageType = Card;
    SourceTable = "RCB Row";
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
            action(Nop)
            {
                trigger OnAction()
                begin
                end;
            }
            action(Upd)
            {
                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(Out)
            {
                trigger OnAction()
                begin
                    Rec.Grp := 'X';
                    Rec.Modify();
                end;
            }
            action(DelRow)
            {
                trigger OnAction()
                begin
                    Rec.Delete();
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

page 96410 "RCB W Page"
{
    PageType = Worksheet;
    SourceTable = "RCB Row";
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
            action(Nop)
            {
                trigger OnAction()
                begin
                end;
            }
            action(Upd)
            {
                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(Out)
            {
                trigger OnAction()
                begin
                    Rec.Grp := 'X';
                    Rec.Modify();
                end;
            }
            action(DelRow)
            {
                trigger OnAction()
                begin
                    Rec.Delete();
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
