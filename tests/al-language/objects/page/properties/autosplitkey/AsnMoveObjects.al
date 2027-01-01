// Objects of the "ASN R3 Tests" and "ASN R3 Tests 2" codeunits: moves after an action, the xRec of OnInsertRecord, table
// triggers on another order.
// singleinstance-shared-on-purpose: one test set in two codeunits (the CI reads at most 500 results of one codeunit). Every
// test calls a Seed procedure of "ASN R3 Hook", which sets all its state again, so the run order does not matter.
table 95400 "ASN R3 Row"
{
    fields
    {
        field(1; "Head Code"; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; Tag; Code[10]) {  }
        field(4; Other; Code[10]) { }
    }
    keys { key(PK; "Head Code", "Line No.") { Clustered = true; }  }
}

table 95401 "ASN R3 TRow"
{
    fields
    {
        field(1; "Head Code"; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; Tag; Code[10]) { 
            trigger OnValidate()
            var
                Hook: Codeunit "ASN R3 Hook";
            begin
                Hook.Point('V', Rec);
            end;
         }
        field(4; Other; Code[10]) { }
    }
    keys { key(PK; "Head Code", "Line No.") { Clustered = true; } key(ByTag; "Head Code", Tag) { } }
    trigger OnInsert()
    var
        Hook: Codeunit "ASN R3 Hook";
    begin
        Hook.Point('I', Rec);
    end;
    trigger OnModify()
    var
        Hook: Codeunit "ASN R3 Hook";
    begin
        Hook.Point('M', Rec);
    end;
}

table 95402 "ASN R3 Head"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Code; Code[10]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 95400 "ASN R3 Hook"
{
    SingleInstance = true;

    var
        Mode: Text;
        LogText: Text;
        Done: Boolean;
        Head: Code[10];

    local procedure Reset(NewHead: Code[10]; NewMode: Text)
    var
        Header: Record "ASN R3 Head";
    begin
        Header.DeleteAll();
        Head := NewHead;
        Header.Id := 1;
        Header.Code := 'H';
        Header.Insert();
        Mode := '';
        LogText := '';
        Done := false;
    end;

    procedure Seed(NewHead: Code[10]; Count: Integer; NewMode: Text)
    var
        Row: Record "ASN R3 Row";
        I: Integer;
    begin
        Row.DeleteAll();
        Reset(NewHead, NewMode);
        for I := 1 to Count do
            Put(I * 20000 - 10000, 'R' + Format(I * 2 - 1));
        Mode := NewMode;
        Commit();
    end;

    procedure SeedOnInsert(NewHead: Code[10])
    var
        Row: Record "ASN R3 Row";
    begin
        Row.DeleteAll();
        Reset(NewHead, '');
        Put(10000, 'R1');
        Put(20000, 'R2');
        Put(30000, 'R3');
        Commit();
    end;

    procedure SeedEmpty(NewHead: Code[10])
    var
        Row: Record "ASN R3 Row";
    begin
        Row.DeleteAll();
        Reset(NewHead, '');
        Commit();
    end;

    procedure Put(No: Integer; Tag: Code[10])
    var
        Row: Record "ASN R3 Row";
    begin
        Row."Head Code" := Head;
        Row."Line No." := No;
        Row.Tag := Tag;
        Row.Insert();
    end;

    procedure SeedT(NewHead: Code[10]; NewMode: Text)
    var
        Row: Record "ASN R3 TRow";
    begin
        Row.DeleteAll();
        Reset(NewHead, '');
        PutT(10000, 'C');
        PutT(20000, 'A');
        PutT(30000, 'B');
        Mode := NewMode;
        Commit();
    end;

    local procedure PutT(No: Integer; Tag: Code[10])
    var
        Row: Record "ASN R3 TRow";
    begin
        Row."Head Code" := Head;
        Row."Line No." := No;
        Row.Tag := Tag;
        Row.Insert();
    end;

    // Mode = point letter (I, M, V) + effect (N, Sm, St, Dm, Dt); the effect runs once.
    procedure Point(Letter: Text; var Rec: Record "ASN R3 TRow")
    var
        Row: Record "ASN R3 TRow";
    begin
        LogText += ' ' + Letter + Num(Rec."Line No.");
        if Done or (CopyStr(Mode, 1, 1) <> Letter) then
            exit;
        Done := true;
        case CopyStr(Mode, 2) of
            'Sm':
                PutT(25000, 'S');
            'St':
                PutT(90000, 'S');
            'Dm':
                if Row.Get(Head, 20000) then
                    Row.Delete();
            'Dt':
                if Row.Get(Head, 30000) then
                    Row.Delete();
        end;
    end;

    procedure OnInsert(var Rec: Record "ASN R3 Row"; xRec: Record "ASN R3 Row"; BelowxRec: Boolean)
    begin
        LogText += StrSubstNo(' I%1x%2%3', Num(Rec."Line No."), Num(xRec."Line No."), CopyStr(Format(BelowxRec, 0, 9), 1, 1));
        LogText += '{' + xRec."Head Code" + ',' + xRec.Tag + ',' + xRec.Other + '}';
    end;

    procedure Change(What: Text)
    var
        Row: Record "ASN R3 Row";
    begin
        case What of
            'CodeMod':
                if Row.Get(Head, 10000) or Row.Get(Head, 20000) then;
        end;
        case What of
            'ModA':
                begin
                    Row.Get(Head, 10000);
                    Row.Other := 'mod';
                    Row.Modify();
                end;
            'ModE':
                begin
                    Row.Get(Head, 30000);
                    Row.Other := 'mod';
                    Row.Modify();
                end;
            'RenA':
                begin
                    Row.Get(Head, 10000);
                    Row.Rename('H', 11000);
                end;
            'RenE':
                begin
                    Row.Get(Head, 30000);
                    Row.Rename('H', 31000);
                end;
            'DelA':
                begin
                    Row.Get(Head, 10000);
                    Row.Delete();
                end;
            'DelE':
                begin
                    Row.Get(Head, 30000);
                    Row.Delete();
                end;
        end;
    end;

    procedure Act(var Rec: Record "ASN R3 Row") Update: Boolean
    var
        What: Text;
    begin
        What := Mode;
        LogText += StrSubstNo(' A%1', Num(Rec."Line No."));
        if CopyStr(What, 1, 1) = 'U' then begin
            Update := true;
            What := CopyStr(What, 2);
        end;
        case What of
            'Get3':
                if Rec.Get(Head, 30000) then;
            'First':
                if Rec.FindFirst() then;
            'Last':
                if Rec.FindLast() then;
            'Next':
                if Rec.Next() <> 0 then;
        end;
        LogText += StrSubstNo('to%1', Num(Rec."Line No."));
    end;

    procedure Rows() Result: Text
    var
        Row: Record "ASN R3 Row";
    begin
        if Row.FindSet() then
            repeat
                Result += StrSubstNo('%1:%2%3 ', Row.Tag, Num(Row."Line No."), Row.Other);
            until Row.Next() = 0;
    end;

    procedure TRows() Result: Text
    var
        Row: Record "ASN R3 TRow";
    begin
        if Row.FindSet() then
            repeat
                Result += StrSubstNo('%1:%2%3 ', Row.Tag, Num(Row."Line No."), Row.Other);
            until Row.Next() = 0;
    end;

    procedure Log(): Text
    begin
        exit(LogText);
    end;

    procedure Num(No: Integer): Text
    begin
        exit(Format(No, 0, 9));
    end;
}

page 95400 "ASN R3A List"
{
    PageType = List;
    SourceTable = "ASN R3 Row";
    AutoSplitKey = true;
    layout { area(Content) { repeater(R) {
        field("Line No."; Rec."Line No.") { ApplicationArea = All; }
        field(Tag; Rec.Tag) { ApplicationArea = All; }
        field(Other; Rec.Other) { ApplicationArea = All; }
    } } }
    actions { area(Processing) { action(DoIt) { ApplicationArea = All;
        trigger OnAction()
        begin
            if Hook.Act(Rec) then
                CurrPage.Update(false);
        end;
    } } }

    var
        Hook: Codeunit "ASN R3 Hook";
}

page 95401 "ASN R3A Part"
{
    PageType = ListPart;
    SourceTable = "ASN R3 Row";
    AutoSplitKey = true;
    layout { area(Content) { repeater(R) {
        field("Line No."; Rec."Line No.") { ApplicationArea = All; }
        field(Tag; Rec.Tag) { ApplicationArea = All; }
        field(Other; Rec.Other) { ApplicationArea = All; }
    } } }
    actions { area(Processing) { action(DoIt) { ApplicationArea = All;
        trigger OnAction()
        begin
            if Hook.Act(Rec) then
                CurrPage.Update(false);
        end;
    } } }

    var
        Hook: Codeunit "ASN R3 Hook";
}

page 95402 "ASN R3A Card"
{
    PageType = Card;
    SourceTable = "ASN R3 Head";
    layout { area(Content) {
        field(Id; Rec.Id) { ApplicationArea = All; }
        part(Lines; "ASN R3A Part") { ApplicationArea = All; SubPageLink = "Head Code" = field(Code); }
    } }
}

page 95403 "ASN R3A Doc"
{
    PageType = Document;
    SourceTable = "ASN R3 Head";
    layout { area(Content) {
        field(Id; Rec.Id) { ApplicationArea = All; }
        part(Lines; "ASN R3A Part") { ApplicationArea = All; SubPageLink = "Head Code" = field(Code); }
    } }
}

page 95404 "ASN R3I List"
{
    PageType = List;
    SourceTable = "ASN R3 Row";
    AutoSplitKey = true;
    layout { area(Content) { repeater(R) {
        field("Line No."; Rec."Line No.") { ApplicationArea = All; }
        field(Tag; Rec.Tag) { ApplicationArea = All; }
        field(Other; Rec.Other) { ApplicationArea = All; }
    } } }
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Hook: Codeunit "ASN R3 Hook";
    begin
        Hook.OnInsert(Rec, xRec, BelowxRec);
        exit(true);
    end;
}

page 95405 "ASN R3I Part"
{
    PageType = ListPart;
    SourceTable = "ASN R3 Row";
    AutoSplitKey = true;
    layout { area(Content) { repeater(R) {
        field("Line No."; Rec."Line No.") { ApplicationArea = All; }
        field(Tag; Rec.Tag) { ApplicationArea = All; }
        field(Other; Rec.Other) { ApplicationArea = All; }
    } } }
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Hook: Codeunit "ASN R3 Hook";
    begin
        Hook.OnInsert(Rec, xRec, BelowxRec);
        exit(true);
    end;
}

page 95406 "ASN R3I Card"
{
    PageType = Card;
    SourceTable = "ASN R3 Head";
    layout { area(Content) {
        field(Id; Rec.Id) { ApplicationArea = All; }
        part(Lines; "ASN R3I Part") { ApplicationArea = All; SubPageLink = "Head Code" = field(Code); }
    } }
}

page 95407 "ASN R3TD List"
{
    PageType = List;
    SourceTable = "ASN R3 TRow";
    AutoSplitKey = true;
    SourceTableView = sorting("Head Code", "Line No.") order(descending);
    layout { area(Content) { repeater(R) {
        field("Line No."; Rec."Line No.") { ApplicationArea = All; }
        field(Tag; Rec.Tag) { ApplicationArea = All; }
        field(Other; Rec.Other) { ApplicationArea = All; }
    } } }
}

page 95408 "ASN R3TD Part"
{
    PageType = ListPart;
    SourceTable = "ASN R3 TRow";
    AutoSplitKey = true;
    layout { area(Content) { repeater(R) {
        field("Line No."; Rec."Line No.") { ApplicationArea = All; }
        field(Tag; Rec.Tag) { ApplicationArea = All; }
        field(Other; Rec.Other) { ApplicationArea = All; }
    } } }
}

page 95409 "ASN R3TD Card"
{
    PageType = Card;
    SourceTable = "ASN R3 Head";
    layout { area(Content) {
        field(Id; Rec.Id) { ApplicationArea = All; }
        part(Lines; "ASN R3TD Part") { ApplicationArea = All; SubPageLink = "Head Code" = field(Code); SubPageView = sorting("Head Code", "Line No.") order(descending); }
    } }
}

page 95410 "ASN R3TK List"
{
    PageType = List;
    SourceTable = "ASN R3 TRow";
    AutoSplitKey = true;
    SourceTableView = sorting("Head Code", Tag);
    layout { area(Content) { repeater(R) {
        field("Line No."; Rec."Line No.") { ApplicationArea = All; }
        field(Tag; Rec.Tag) { ApplicationArea = All; }
        field(Other; Rec.Other) { ApplicationArea = All; }
    } } }
}

page 95411 "ASN R3TK Part"
{
    PageType = ListPart;
    SourceTable = "ASN R3 TRow";
    AutoSplitKey = true;
    layout { area(Content) { repeater(R) {
        field("Line No."; Rec."Line No.") { ApplicationArea = All; }
        field(Tag; Rec.Tag) { ApplicationArea = All; }
        field(Other; Rec.Other) { ApplicationArea = All; }
    } } }
}

page 95412 "ASN R3TK Card"
{
    PageType = Card;
    SourceTable = "ASN R3 Head";
    layout { area(Content) {
        field(Id; Rec.Id) { ApplicationArea = All; }
        part(Lines; "ASN R3TK Part") { ApplicationArea = All; SubPageLink = "Head Code" = field(Code); SubPageView = sorting("Head Code", Tag); }
    } }
}
