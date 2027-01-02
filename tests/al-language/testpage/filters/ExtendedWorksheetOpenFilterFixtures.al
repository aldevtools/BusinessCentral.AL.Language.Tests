// Objects of ExtendedWorksheetOpenFilterTests.al.
// A card part of a Worksheet over a temporary host table sets a filter in filter group 0. The part table has one Integer key,
// "Entry No.". Row n has "Group No." = n, FInt = 10 * n and Note = 'row'. The host rows are those of "XA HXB Host" (Id 1, 2, 3).

namespace AlLanguage.TestPage;

codeunit 93985 "XA HXO Log"
{
    SingleInstance = true;

    var
        Buffer: Text;
        Moments: Text;
        OpCode: Text;
        DataCode: Text;

    procedure Initialize(NewOp: Text; Data: Text)
    var
        Row: Record "XA HXO Row";
        Prov: Record "XA HXB Prov";
    begin
        Prov.DeleteAll();
        Prov.AddRows();
        Row.DeleteAll();
        OpCode := NewOp;
        DataCode := Data;
        Row.AddData(Data);
        Buffer := '';
        Moments := '';
    end;

    procedure Add(Entry: Text)
    begin
        Buffer += Entry;
    end;

    procedure Mark(Moment: Text)
    begin
        Moments += Moment + '[' + Buffer + ']';
        Buffer := '';
    end;

    procedure Taken(): Text
    begin
        exit(Moments);
    end;

    procedure Op(): Text
    begin
        exit(OpCode);
    end;

    procedure Data(): Text
    begin
        exit(DataCode);
    end;
}

table 93984 "XA HXO Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; "Group No."; Integer) { }
        field(3; FInt; Integer) { }
        field(4; Note; Text[10]) { InitValue = 'init'; }
    }

    keys { key(PK; "Entry No.") { Clustered = true; } }

    procedure AddData(Data: Text)
    begin
        case Data of
            'std':
                begin
                    AddRow(1);
                    AddRow(3);
                end;
            'all':
                begin
                    AddRow(1);
                    AddRow(2);
                    AddRow(3);
                end;
            'only3':
                AddRow(3);
        end;
    end;

    local procedure AddRow(No: Integer)
    begin
        Init();
        "Entry No." := No;
        "Group No." := No;
        FInt := 10 * No;
        Note := 'row';
        Insert();
    end;

    // NO = no row passes, OTH = a row that the link does not select, MAT = the linked row; KEY = "Entry No.", INT = FInt.
    procedure SetOpenFilter(Op: Text)
    begin
        case Op of
            'NOKEY':
                SetRange("Entry No.", 99);
            'NOINT':
                SetRange(FInt, 5);
            'OTHKEY':
                SetRange("Entry No.", 3);
            'OTHINT':
                SetRange(FInt, 30);
            'MATKEY':
                SetRange("Entry No.", 1);
            'MATINT':
                SetRange(FInt, 10);
        end;
    end;

    // Entry No., Group No., FInt, first letter of Note, filters of group 0.
    procedure Describe(): Text
    begin
        exit(StrSubstNo('%1,%2,%3,%4{%5};', "Entry No.", "Group No.", FInt, CopyStr(Note, 1, 1), GetFilters()));
    end;
}

page 97330 "XA HXO Part"
{
    ApplicationArea = All;
    PageType = CardPart;
    SourceTable = "XA HXO Row";

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    actions
    {
        area(Processing)
        {
            action(Dump) { trigger OnAction() begin Log.Add('D:' + Rec.Describe()); end; }
            action(ToNoKey) { trigger OnAction() begin Rec.SetRange("Entry No.", 99); CurrPage.Update(false); end; }
            action(ToOtherKey) { trigger OnAction() begin Rec.SetRange("Entry No.", 3); CurrPage.Update(false); end; }
            action(ToNoInt) { trigger OnAction() begin Rec.SetRange(FInt, 5); CurrPage.Update(false); end; }
            action(ToOtherInt) { trigger OnAction() begin Rec.SetRange(FInt, 30); CurrPage.Update(false); end; }
            action(SetNoKey) { trigger OnAction() begin Rec.SetRange("Entry No.", 99); end; }
            action(SetOtherKey) { trigger OnAction() begin Rec.SetRange("Entry No.", 3); end; }
        }
    }

    var
        Log: Codeunit "XA HXO Log";

    trigger OnOpenPage()
    begin
        Rec.SetOpenFilter(Log.Op());
        Log.Add('O:' + Rec.Describe());
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec.Describe());
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec.Describe());
    end;
}

page 97331 "XA HXO Temp Part"
{
    ApplicationArea = All;
    PageType = CardPart;
    SourceTable = "XA HXO Row";
    SourceTableTemporary = true;

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    actions { area(Processing) { action(Dump) { trigger OnAction() begin Log.Add('D:' + Rec.Describe()); end; } } }

    var
        Log: Codeunit "XA HXO Log";

    trigger OnOpenPage()
    begin
        Rec.AddData(Log.Data());
        Clear(Rec);
        Rec.SetOpenFilter(Log.Op());
        Log.Add('O:' + Rec.Describe());
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec.Describe());
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec.Describe());
    end;
}

page 97332 "XA HXO Prov Part"
{
    ApplicationArea = All;
    PageType = CardPart;
    SourceTable = "XA HXB Prov";

    layout { area(Content) { field(IdF; Rec.Id) { } } }
}

page 97333 "XA HXO Host Field"
{
    ApplicationArea = All;
    PageType = Worksheet;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXO Part") { SubPageLink = "Group No." = field(Id); } }
    }
    actions { area(Processing) { action(Fill) { trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97334 "XA HXO Host Const"
{
    ApplicationArea = All;
    PageType = Worksheet;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXO Part") { SubPageLink = "Group No." = const(1); } }
    }
    actions { area(Processing) { action(Fill) { trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97335 "XA HXO Host Const Two"
{
    ApplicationArea = All;
    PageType = Worksheet;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXO Part") { SubPageLink = "Group No." = const(2); } }
    }
    actions { area(Processing) { action(Fill) { trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97336 "XA HXO Host Provider"
{
    ApplicationArea = All;
    PageType = Worksheet;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes)
        {
            part(Prov; "XA HXO Prov Part") { SubPageLink = Id = field(Id); }
            part(Info; "XA HXO Part") { Provider = Prov; SubPageLink = "Group No." = field(Id); }
        }
    }
    actions { area(Processing) { action(Fill) { trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97337 "XA HXO Host Temp"
{
    ApplicationArea = All;
    PageType = Worksheet;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXO Temp Part") { SubPageLink = "Group No." = field(Id); } }
    }
    actions { area(Processing) { action(Fill) { trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

// The two hosts below store their rows in their own OnOpenPage, so they open with rows.
page 97338 "XA HXO Host Rows"
{
    ApplicationArea = All;
    PageType = Worksheet;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXO Part") { SubPageLink = "Group No." = field(Id); } }
    }

    trigger OnOpenPage()
    begin
        Rec.AddRows();
        Rec.FindFirst();
    end;
}

page 97339 "XA HXO Host Rows Prov"
{
    ApplicationArea = All;
    PageType = Worksheet;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes)
        {
            part(Prov; "XA HXO Prov Part") { SubPageLink = Id = field(Id); }
            part(Info; "XA HXO Part") { Provider = Prov; SubPageLink = "Group No." = field(Id); }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.AddRows();
        Rec.FindFirst();
    end;
}
