// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal--method
// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Fixtures used: own tables, pages and codeunits, Library Assert.
// Probe (values observed on BC 28.5; not observed on BC 27 or 29). Area: the record where the caller's view also filters
//   the primary key, and after an action on the page of a TableRelation lookup.
// local object: the page shapes are what the tests check
// BC versions: 27, 28, 29

table 96407 "RCE Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
        field(4; Num; Integer) { InitValue = 7; }
        field(5; Rank; Integer) { }
        field(6; Total; Integer) { FieldClass = FlowField; CalcFormula = count("RCE Line" where("Row Code" = field("Code"))); }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

table 96408 "RCE Line"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Integer) { } field(2; "Row Code"; Code[10]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}


page 96424 "RCE CQ Page"
{
    PageType = Card;
    SourceTable = "RCE Row";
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
        Data.Note('C:' + Rec."Code" + '/' + Rec.Grp + ';');
    end;

    var
        Data: Codeunit "RCE Data CQ";
}

page 96425 "RCE CN Page"
{
    PageType = Card;
    SourceTable = "RCE Row";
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

page 96426 "RCE DO Page"
{
    PageType = Document;
    SourceTable = "RCE Row";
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

page 96427 "RCE LG Page"
{
    PageType = ListPlus;
    SourceTable = "RCE Row";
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

page 96428 "RCE PG Page"
{
    
    SourceTable = "RCE Row";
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

table 96409 "RCE RL Row"
{
    DataClassification = SystemMetadata;
    LookupPageId = "RCE RL Page";
    fields { field(1; "Code"; Code[10]) { } field(2; Name; Text[30]) { } field(3; Grp; Code[10]) { } }
    keys { key(PK; "Code") { Clustered = true; } }
}

table 96410 "RCE RL Host"
{
    DataClassification = SystemMetadata;
    fields { field(1; "Code"; Code[10]) { } field(2; Ref; Code[10]) { TableRelation = "RCE RL Row"; } }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 96429 "RCE RL Page"
{
    PageType = List;
    SourceTable = "RCE RL Row";
    SourceTableView = where(Grp = const('C'));
    layout { area(Content) { repeater(Rows) { field("Code"; Rec."Code") { } field(Name; Rec.Name) { } field(Grp; Rec.Grp) { } } } }
    actions
    {
        area(Processing)
        {
            action(Nop) { trigger OnAction() begin  end; }
            action(Out) { trigger OnAction() begin Rec.Grp := 'X'; Rec.Modify(); end; }
            action(DelRow) { trigger OnAction() begin Rec.Delete(); end; }
        }
    }
}

page 96430 "RCE RL Host Page"
{
    PageType = Card;
    SourceTable = "RCE RL Host";
    layout { area(Content) { field("Code"; Rec."Code") { } field(Ref; Rec.Ref) { } } }
}

table 96411 "RCE RM Row"
{
    DataClassification = SystemMetadata;
    LookupPageId = "RCE RM Page";
    fields { field(1; "Code"; Code[10]) { } field(2; Name; Text[30]) { } field(3; Grp; Code[10]) { } }
    keys { key(PK; "Code") { Clustered = true; } }
}

table 96412 "RCE RM Host"
{
    DataClassification = SystemMetadata;
    fields { field(1; "Code"; Code[10]) { } field(2; Ref; Code[10]) { TableRelation = "RCE RM Row" where(Grp = const('C')); } }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 96435 "RCE RM Page"
{
    PageType = List;
    SourceTable = "RCE RM Row";
    
    layout { area(Content) { repeater(Rows) { field("Code"; Rec."Code") { } field(Name; Rec.Name) { } field(Grp; Rec.Grp) { } } } }
    actions
    {
        area(Processing)
        {
            action(Nop) { trigger OnAction() begin  end; }
            action(Out) { trigger OnAction() begin Rec.Grp := 'X'; Rec.Modify(); end; }
            action(DelRow) { trigger OnAction() begin Rec.Delete(); end; }
        }
    }
}

page 96436 "RCE RM Host Page"
{
    PageType = Card;
    SourceTable = "RCE RM Host";
    layout { area(Content) { field("Code"; Rec."Code") { } field(Ref; Rec.Ref) { } } }
}

table 96413 "RCE RN Row"
{
    DataClassification = SystemMetadata;
    LookupPageId = "RCE RN Page";
    fields { field(1; "Code"; Code[10]) { } field(2; Name; Text[30]) { } field(3; Grp; Code[10]) { } }
    keys { key(PK; "Code") { Clustered = true; } }
}

table 96414 "RCE RN Host"
{
    DataClassification = SystemMetadata;
    fields { field(1; "Code"; Code[10]) { } field(2; Ref; Code[10]) { TableRelation = "RCE RN Row" where(Grp = const('C')); } }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 96437 "RCE RN Page"
{
    PageType = Card;
    SourceTable = "RCE RN Row";
    
    layout { area(Content) { group(Fields) { field("Code"; Rec."Code") { } field(Name; Rec.Name) { } field(Grp; Rec.Grp) { } } } }
    actions
    {
        area(Processing)
        {
            action(Nop) { trigger OnAction() begin  end; }
            action(Out) { trigger OnAction() begin Rec.Grp := 'X'; Rec.Modify(); end; }
            action(DelRow) { trigger OnAction() begin Rec.Delete(); end; }
        }
    }
}

page 96438 "RCE RN Host Page"
{
    PageType = Card;
    SourceTable = "RCE RN Host";
    layout { area(Content) { field("Code"; Rec."Code") { } field(Ref; Rec.Ref) { } } }
}

codeunit 96459 "RCE Data CN"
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
        Row: Record "RCE Row";
        Line: Record "RCE Line";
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
        Row: Record "RCE Row";
    begin
        Row."Code" := C;
        Row.Name := 'st' + C;
        Row.Grp := G;
        Row.Num := 3;
        Row.Insert();
    end;

    procedure Outside(State: Text)
    var
        Row: Record "RCE Row";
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

    procedure Show(R: Record "RCE Row"): Text
    begin
        exit(R."Code" + '/' + R.Name + '/' + R.Grp + '/' + Format(R.Num) + '/' + Format(R.Rank) + '/' + Format(R.Total));
    end;

    procedure Db(): Text
    var
        Row: Record "RCE Row";
    begin
        if Row.Get('A') then
            exit(Show(Row));
        exit('gone');
    end;
}

codeunit 96461 "RCE Data CQ"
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
        Row: Record "RCE Row";
        Line: Record "RCE Line";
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
        Row: Record "RCE Row";
    begin
        Row."Code" := C;
        Row.Name := 'st' + C;
        Row.Grp := G;
        Row.Num := 3;
        Row.Insert();
    end;

    procedure Outside(State: Text)
    var
        Row: Record "RCE Row";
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

    procedure Show(R: Record "RCE Row"): Text
    begin
        exit(R."Code" + '/' + R.Name + '/' + R.Grp + '/' + Format(R.Num) + '/' + Format(R.Rank) + '/' + Format(R.Total));
    end;

    procedure Db(): Text
    var
        Row: Record "RCE Row";
    begin
        if Row.Get('A') then
            exit(Show(Row));
        exit('gone');
    end;
}

codeunit 96462 "RCE Data DO"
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
        Row: Record "RCE Row";
        Line: Record "RCE Line";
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
        Row: Record "RCE Row";
    begin
        Row."Code" := C;
        Row.Name := 'st' + C;
        Row.Grp := G;
        Row.Num := 3;
        Row.Insert();
    end;

    procedure Outside(State: Text)
    var
        Row: Record "RCE Row";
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

    procedure Show(R: Record "RCE Row"): Text
    begin
        exit(R."Code" + '/' + R.Name + '/' + R.Grp + '/' + Format(R.Num) + '/' + Format(R.Rank) + '/' + Format(R.Total));
    end;

    procedure Db(): Text
    var
        Row: Record "RCE Row";
    begin
        if Row.Get('A') then
            exit(Show(Row));
        exit('gone');
    end;
}

codeunit 96463 "RCE Data LG"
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
        Row: Record "RCE Row";
        Line: Record "RCE Line";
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
        Row: Record "RCE Row";
    begin
        Row."Code" := C;
        Row.Name := 'st' + C;
        Row.Grp := G;
        Row.Num := 3;
        Row.Insert();
    end;

    procedure Outside(State: Text)
    var
        Row: Record "RCE Row";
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

    procedure Show(R: Record "RCE Row"): Text
    begin
        exit(R."Code" + '/' + R.Name + '/' + R.Grp + '/' + Format(R.Num) + '/' + Format(R.Rank) + '/' + Format(R.Total));
    end;

    procedure Db(): Text
    var
        Row: Record "RCE Row";
    begin
        if Row.Get('A') then
            exit(Show(Row));
        exit('gone');
    end;
}

codeunit 96464 "RCE Data PG"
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
        Row: Record "RCE Row";
        Line: Record "RCE Line";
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
        Row: Record "RCE Row";
    begin
        Row."Code" := C;
        Row.Name := 'st' + C;
        Row.Grp := G;
        Row.Num := 3;
        Row.Insert();
    end;

    procedure Outside(State: Text)
    var
        Row: Record "RCE Row";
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

    procedure Show(R: Record "RCE Row"): Text
    begin
        exit(R."Code" + '/' + R.Name + '/' + R.Grp + '/' + Format(R.Num) + '/' + Format(R.Rank) + '/' + Format(R.Total));
    end;

    procedure Db(): Text
    var
        Row: Record "RCE Row";
    begin
        if Row.Get('A') then
            exit(Show(Row));
        exit('gone');
    end;
}

codeunit 96465 "RCE Data RL"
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
        Row: Record "RCE Row";
        Line: Record "RCE Line";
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
        Row: Record "RCE Row";
    begin
        Row."Code" := C;
        Row.Name := 'st' + C;
        Row.Grp := G;
        Row.Num := 3;
        Row.Insert();
    end;

    procedure Outside(State: Text)
    var
        Row: Record "RCE Row";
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

    procedure Show(R: Record "RCE Row"): Text
    begin
        exit(R."Code" + '/' + R.Name + '/' + R.Grp + '/' + Format(R.Num) + '/' + Format(R.Rank) + '/' + Format(R.Total));
    end;

    procedure Db(): Text
    var
        Row: Record "RCE Row";
    begin
        if Row.Get('A') then
            exit(Show(Row));
        exit('gone');
    end;
}

codeunit 96466 "RCE Data RM"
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
        Row: Record "RCE Row";
        Line: Record "RCE Line";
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
        Row: Record "RCE Row";
    begin
        Row."Code" := C;
        Row.Name := 'st' + C;
        Row.Grp := G;
        Row.Num := 3;
        Row.Insert();
    end;

    procedure Outside(State: Text)
    var
        Row: Record "RCE Row";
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

    procedure Show(R: Record "RCE Row"): Text
    begin
        exit(R."Code" + '/' + R.Name + '/' + R.Grp + '/' + Format(R.Num) + '/' + Format(R.Rank) + '/' + Format(R.Total));
    end;

    procedure Db(): Text
    var
        Row: Record "RCE Row";
    begin
        if Row.Get('A') then
            exit(Show(Row));
        exit('gone');
    end;
}

codeunit 96467 "RCE Data RN"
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
        Row: Record "RCE Row";
        Line: Record "RCE Line";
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
        Row: Record "RCE Row";
    begin
        Row."Code" := C;
        Row.Name := 'st' + C;
        Row.Grp := G;
        Row.Num := 3;
        Row.Insert();
    end;

    procedure Outside(State: Text)
    var
        Row: Record "RCE Row";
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

    procedure Show(R: Record "RCE Row"): Text
    begin
        exit(R."Code" + '/' + R.Name + '/' + R.Grp + '/' + Format(R.Num) + '/' + Format(R.Rank) + '/' + Format(R.Total));
    end;

    procedure Db(): Text
    var
        Row: Record "RCE Row";
    begin
        if Row.Get('A') then
            exit(Show(Row));
        exit('gone');
    end;
}
