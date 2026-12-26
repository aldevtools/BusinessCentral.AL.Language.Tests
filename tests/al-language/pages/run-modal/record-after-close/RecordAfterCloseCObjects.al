// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal--method
// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Fixtures used: own tables, pages and codeunits, Library Assert.
// Probe (values observed on BC 28.5; not observed on BC 27 or 29). Area: pages with FlowFields, with close triggers, of type Document, ListPlus and without PageType, after an action.
// local object: the page shapes are what the tests check
// BC versions: 27, 28, 29

table 96402 "RCC Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
        field(4; Num; Integer) { InitValue = 7; }
        field(5; Rank; Integer) { }
        field(6; Total; Integer) { FieldClass = FlowField; CalcFormula = count("RCC Line" where("Row Code" = field("Code"))); }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

table 96404 "RCC Line"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Integer) { } field(2; "Row Code"; Code[10]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}


page 96411 "RCC LF Page"
{
    PageType = List;
    SourceTable = "RCC Row";
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { }
                field(Name; Rec.Name) { }
                field(Grp; Rec.Grp) { }
                field(Total; Rec.Total) { }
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

page 96412 "RCC CF Page"
{
    PageType = Card;
    SourceTable = "RCC Row";
    layout
    {
        area(Content)
        {
            group(Fields)
            {
                field("Code"; Rec."Code") { }
                field(Name; Rec.Name) { }
                field(Grp; Rec.Grp) { }
                field(Total; Rec.Total) { }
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

page 96413 "RCC WF Page"
{
    PageType = Worksheet;
    SourceTable = "RCC Row";
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { }
                field(Name; Rec.Name) { }
                field(Grp; Rec.Grp) { }
                field(Total; Rec.Total) { }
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

page 96414 "RCC CQ Page"
{
    PageType = Card;
    SourceTable = "RCC Row";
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
        Data: Codeunit "RCC Data CQ";
}

page 96415 "RCC DO Page"
{
    PageType = Document;
    SourceTable = "RCC Row";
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

page 96416 "RCC LG Page"
{
    PageType = ListPlus;
    SourceTable = "RCC Row";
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

page 96417 "RCC LR Page"
{
    PageType = ListPlus;
    SourceTable = "RCC Row";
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

page 96418 "RCC PG Page"
{
    
    SourceTable = "RCC Row";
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

page 96419 "RCC PR Page"
{
    
    SourceTable = "RCC Row";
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

codeunit 96429 "RCC Data CF"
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
        Row: Record "RCC Row";
        Line: Record "RCC Line";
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
        Row: Record "RCC Row";
    begin
        Row."Code" := C;
        Row.Name := 'st' + C;
        Row.Grp := G;
        Row.Num := 3;
        Row.Insert();
    end;

    procedure Outside(State: Text)
    var
        Row: Record "RCC Row";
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

    procedure Show(R: Record "RCC Row"): Text
    begin
        exit(R."Code" + '/' + R.Name + '/' + R.Grp + '/' + Format(R.Num) + '/' + Format(R.Rank) + '/' + Format(R.Total));
    end;

    procedure Db(): Text
    var
        Row: Record "RCC Row";
    begin
        if Row.Get('A') then
            exit(Show(Row));
        exit('gone');
    end;
}

codeunit 96430 "RCC Data CQ"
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
        Row: Record "RCC Row";
        Line: Record "RCC Line";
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
        Row: Record "RCC Row";
    begin
        Row."Code" := C;
        Row.Name := 'st' + C;
        Row.Grp := G;
        Row.Num := 3;
        Row.Insert();
    end;

    procedure Outside(State: Text)
    var
        Row: Record "RCC Row";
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

    procedure Show(R: Record "RCC Row"): Text
    begin
        exit(R."Code" + '/' + R.Name + '/' + R.Grp + '/' + Format(R.Num) + '/' + Format(R.Rank) + '/' + Format(R.Total));
    end;

    procedure Db(): Text
    var
        Row: Record "RCC Row";
    begin
        if Row.Get('A') then
            exit(Show(Row));
        exit('gone');
    end;
}

codeunit 96431 "RCC Data DO"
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
        Row: Record "RCC Row";
        Line: Record "RCC Line";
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
        Row: Record "RCC Row";
    begin
        Row."Code" := C;
        Row.Name := 'st' + C;
        Row.Grp := G;
        Row.Num := 3;
        Row.Insert();
    end;

    procedure Outside(State: Text)
    var
        Row: Record "RCC Row";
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

    procedure Show(R: Record "RCC Row"): Text
    begin
        exit(R."Code" + '/' + R.Name + '/' + R.Grp + '/' + Format(R.Num) + '/' + Format(R.Rank) + '/' + Format(R.Total));
    end;

    procedure Db(): Text
    var
        Row: Record "RCC Row";
    begin
        if Row.Get('A') then
            exit(Show(Row));
        exit('gone');
    end;
}

codeunit 96432 "RCC Data LF"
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
        Row: Record "RCC Row";
        Line: Record "RCC Line";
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
        Row: Record "RCC Row";
    begin
        Row."Code" := C;
        Row.Name := 'st' + C;
        Row.Grp := G;
        Row.Num := 3;
        Row.Insert();
    end;

    procedure Outside(State: Text)
    var
        Row: Record "RCC Row";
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

    procedure Show(R: Record "RCC Row"): Text
    begin
        exit(R."Code" + '/' + R.Name + '/' + R.Grp + '/' + Format(R.Num) + '/' + Format(R.Rank) + '/' + Format(R.Total));
    end;

    procedure Db(): Text
    var
        Row: Record "RCC Row";
    begin
        if Row.Get('A') then
            exit(Show(Row));
        exit('gone');
    end;
}

codeunit 96433 "RCC Data LG"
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
        Row: Record "RCC Row";
        Line: Record "RCC Line";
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
        Row: Record "RCC Row";
    begin
        Row."Code" := C;
        Row.Name := 'st' + C;
        Row.Grp := G;
        Row.Num := 3;
        Row.Insert();
    end;

    procedure Outside(State: Text)
    var
        Row: Record "RCC Row";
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

    procedure Show(R: Record "RCC Row"): Text
    begin
        exit(R."Code" + '/' + R.Name + '/' + R.Grp + '/' + Format(R.Num) + '/' + Format(R.Rank) + '/' + Format(R.Total));
    end;

    procedure Db(): Text
    var
        Row: Record "RCC Row";
    begin
        if Row.Get('A') then
            exit(Show(Row));
        exit('gone');
    end;
}

codeunit 96434 "RCC Data LR"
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
        Row: Record "RCC Row";
        Line: Record "RCC Line";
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
        Row: Record "RCC Row";
    begin
        Row."Code" := C;
        Row.Name := 'st' + C;
        Row.Grp := G;
        Row.Num := 3;
        Row.Insert();
    end;

    procedure Outside(State: Text)
    var
        Row: Record "RCC Row";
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

    procedure Show(R: Record "RCC Row"): Text
    begin
        exit(R."Code" + '/' + R.Name + '/' + R.Grp + '/' + Format(R.Num) + '/' + Format(R.Rank) + '/' + Format(R.Total));
    end;

    procedure Db(): Text
    var
        Row: Record "RCC Row";
    begin
        if Row.Get('A') then
            exit(Show(Row));
        exit('gone');
    end;
}

codeunit 96437 "RCC Data PG"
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
        Row: Record "RCC Row";
        Line: Record "RCC Line";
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
        Row: Record "RCC Row";
    begin
        Row."Code" := C;
        Row.Name := 'st' + C;
        Row.Grp := G;
        Row.Num := 3;
        Row.Insert();
    end;

    procedure Outside(State: Text)
    var
        Row: Record "RCC Row";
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

    procedure Show(R: Record "RCC Row"): Text
    begin
        exit(R."Code" + '/' + R.Name + '/' + R.Grp + '/' + Format(R.Num) + '/' + Format(R.Rank) + '/' + Format(R.Total));
    end;

    procedure Db(): Text
    var
        Row: Record "RCC Row";
    begin
        if Row.Get('A') then
            exit(Show(Row));
        exit('gone');
    end;
}

codeunit 96439 "RCC Data PR"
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
        Row: Record "RCC Row";
        Line: Record "RCC Line";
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
        Row: Record "RCC Row";
    begin
        Row."Code" := C;
        Row.Name := 'st' + C;
        Row.Grp := G;
        Row.Num := 3;
        Row.Insert();
    end;

    procedure Outside(State: Text)
    var
        Row: Record "RCC Row";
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

    procedure Show(R: Record "RCC Row"): Text
    begin
        exit(R."Code" + '/' + R.Name + '/' + R.Grp + '/' + Format(R.Num) + '/' + Format(R.Rank) + '/' + Format(R.Total));
    end;

    procedure Db(): Text
    var
        Row: Record "RCC Row";
    begin
        if Row.Get('A') then
            exit(Show(Row));
        exit('gone');
    end;
}

codeunit 96440 "RCC Data WF"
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
        Row: Record "RCC Row";
        Line: Record "RCC Line";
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
        Row: Record "RCC Row";
    begin
        Row."Code" := C;
        Row.Name := 'st' + C;
        Row.Grp := G;
        Row.Num := 3;
        Row.Insert();
    end;

    procedure Outside(State: Text)
    var
        Row: Record "RCC Row";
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

    procedure Show(R: Record "RCC Row"): Text
    begin
        exit(R."Code" + '/' + R.Name + '/' + R.Grp + '/' + Format(R.Num) + '/' + Format(R.Rank) + '/' + Format(R.Total));
    end;

    procedure Db(): Text
    var
        Row: Record "RCC Row";
    begin
        if Row.Get('A') then
            exit(Show(Row));
        exit('gone');
    end;
}
