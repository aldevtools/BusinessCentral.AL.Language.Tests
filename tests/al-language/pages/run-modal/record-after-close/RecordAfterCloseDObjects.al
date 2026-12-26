// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal--method
// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Fixtures used: own tables, pages and codeunits, Library Assert.
// Probe (values observed on BC 28.5; not observed on BC 27 or 29). Area: Page.RunModal(Id, Rec) called as a statement, after an action left the row.
// local object: the page shapes are what the tests check
// BC versions: 27, 28, 29

table 96405 "RCD Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
        field(4; Num; Integer) { InitValue = 7; }
        field(5; Rank; Integer) { }
        field(6; Total; Integer) { FieldClass = FlowField; CalcFormula = count("RCD Line" where("Row Code" = field("Code"))); }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

table 96406 "RCD Line"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Integer) { } field(2; "Row Code"; Code[10]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}


page 96420 "RCD L Page"
{
    PageType = List;
    SourceTable = "RCD Row";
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

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Data.Note('Q:' + Format(CloseAction) + ';');
    end;

    trigger OnClosePage()
    begin
        Data.Note('C:' + Rec."Code" + ';');
    end;

    var
        Data: Codeunit "RCD Data L";
}

page 96422 "RCD C Page"
{
    PageType = Card;
    SourceTable = "RCD Row";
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

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Data.Note('Q:' + Format(CloseAction) + ';');
    end;

    trigger OnClosePage()
    begin
        Data.Note('C:' + Rec."Code" + ';');
    end;

    var
        Data: Codeunit "RCD Data C";
}

page 96423 "RCD P Page"
{
    PageType = Card;
    SourceTable = "RCD Row";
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

codeunit 96452 "RCD Data C"
{
    SingleInstance = true;

    var
        Log: Text;

    procedure Note(T: Text)
    begin
        Log += T;
    end;

    procedure Noted(): Text
    begin
        exit(Log);
    end;

    procedure Seed(State: Text)
    var
        Row: Record "RCD Row";
        Line: Record "RCD Line";
    begin
        Log := '';
        Row.DeleteAll();
        Line.DeleteAll();
        Line."No." := 1;
        Line."Row Code" := 'A';
        Line.Insert();
        Line."No." := 2;
        Line.Insert();
        Add('A', 'C');
        if State.EndsWith('2') then
            Add('B', 'C');
        Add('Z', 'Z');
        Commit();
    end;

    local procedure Add(C: Code[10]; G: Code[10])
    var
        Row: Record "RCD Row";
    begin
        Row."Code" := C;
        Row.Name := 'st' + C;
        Row.Grp := G;
        Row.Num := 3;
        Row.Insert();
    end;

    procedure Outside(State: Text)
    var
        Row: Record "RCD Row";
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

    procedure Show(R: Record "RCD Row"): Text
    begin
        exit(R."Code" + '/' + R.Name + '/' + R.Grp + '/' + Format(R.Num) + '/' + Format(R.Rank) + '/' + Format(R.Total));
    end;

    procedure Db(): Text
    var
        Row: Record "RCD Row";
    begin
        if Row.Get('A') then
            exit(Show(Row));
        exit('gone');
    end;
}

codeunit 96453 "RCD Data L"
{
    SingleInstance = true;

    var
        Log: Text;

    procedure Note(T: Text)
    begin
        Log += T;
    end;

    procedure Noted(): Text
    begin
        exit(Log);
    end;

    procedure Seed(State: Text)
    var
        Row: Record "RCD Row";
        Line: Record "RCD Line";
    begin
        Log := '';
        Row.DeleteAll();
        Line.DeleteAll();
        Line."No." := 1;
        Line."Row Code" := 'A';
        Line.Insert();
        Line."No." := 2;
        Line.Insert();
        Add('A', 'C');
        if State.EndsWith('2') then
            Add('B', 'C');
        Add('Z', 'Z');
        Commit();
    end;

    local procedure Add(C: Code[10]; G: Code[10])
    var
        Row: Record "RCD Row";
    begin
        Row."Code" := C;
        Row.Name := 'st' + C;
        Row.Grp := G;
        Row.Num := 3;
        Row.Insert();
    end;

    procedure Outside(State: Text)
    var
        Row: Record "RCD Row";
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

    procedure Show(R: Record "RCD Row"): Text
    begin
        exit(R."Code" + '/' + R.Name + '/' + R.Grp + '/' + Format(R.Num) + '/' + Format(R.Rank) + '/' + Format(R.Total));
    end;

    procedure Db(): Text
    var
        Row: Record "RCD Row";
    begin
        if Row.Get('A') then
            exit(Show(Row));
        exit('gone');
    end;
}

codeunit 96454 "RCD Data P"
{
    SingleInstance = true;

    var
        Log: Text;

    procedure Note(T: Text)
    begin
        Log += T;
    end;

    procedure Noted(): Text
    begin
        exit(Log);
    end;

    procedure Seed(State: Text)
    var
        Row: Record "RCD Row";
        Line: Record "RCD Line";
    begin
        Log := '';
        Row.DeleteAll();
        Line.DeleteAll();
        Line."No." := 1;
        Line."Row Code" := 'A';
        Line.Insert();
        Line."No." := 2;
        Line.Insert();
        Add('A', 'C');
        if State.EndsWith('2') then
            Add('B', 'C');
        Add('Z', 'Z');
        Commit();
    end;

    local procedure Add(C: Code[10]; G: Code[10])
    var
        Row: Record "RCD Row";
    begin
        Row."Code" := C;
        Row.Name := 'st' + C;
        Row.Grp := G;
        Row.Num := 3;
        Row.Insert();
    end;

    procedure Outside(State: Text)
    var
        Row: Record "RCD Row";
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

    procedure Show(R: Record "RCD Row"): Text
    begin
        exit(R."Code" + '/' + R.Name + '/' + R.Grp + '/' + Format(R.Num) + '/' + Format(R.Rank) + '/' + Format(R.Total));
    end;

    procedure Db(): Text
    var
        Row: Record "RCD Row";
    begin
        if Row.Get('A') then
            exit(Show(Row));
        exit('gone');
    end;
}
