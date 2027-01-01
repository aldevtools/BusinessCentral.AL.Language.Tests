// local object: the tables, pages and SingleInstance log of the blank-record key filter shape matrix
// singleinstance-shared-on-purpose: the triggers and the one test codeunit share one log; every cell resets it
table 51315 "BKM Item"
{
    fields
    {
        field(1; "Doc No."; Code[20]) { }
        field(2; "Line No."; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; "Code Filter"; Code[20])
        {
            FieldClass = FlowFilter;
            trigger OnValidate()
            var
                Log: Codeunit "BKM Shape Log";
            begin
                Log.Add(' vF');
            end;
        }
        field(5; Cnt; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("BKM Head" where("No." = field("Doc No.")));
            trigger OnValidate()
            var
                Log: Codeunit "BKM Shape Log";
            begin
                Log.Add(' vC');
            end;
        }
        field(6; Name; Code[20])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("BKM Head"."No." where("No." = field("Doc No.")));
            trigger OnValidate()
            var
                Log: Codeunit "BKM Shape Log";
            begin
                Log.Add(' vN');
            end;
        }
    }
    keys
    {
        key(PK; "Doc No.", "Line No.") { Clustered = true; }
    }
}

table 51316 "BKM Head"
{
    fields
    {
        field(1; "No."; Code[20]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 51317 "BKM Swap"
{
    fields
    {
        field(1; A; Code[10])
        {
            trigger OnValidate()
            var
                Log: Codeunit "BKM Shape Log";
            begin
                Log.Add(StrSubstNo(' vA(%1,%2|%3,%4)', A, B, xRec.A, xRec.B));
            end;
        }
        field(2; B; Code[10])
        {
            trigger OnValidate()
            var
                Log: Codeunit "BKM Shape Log";
            begin
                Log.Add(StrSubstNo(' vB(%1,%2|%3,%4)', A, B, xRec.A, xRec.B));
            end;
        }
        field(3; C; Code[10])
        {
            trigger OnValidate()
            var
                Log: Codeunit "BKM Shape Log";
            begin
                Log.Add(StrSubstNo(' vC(%1,%2,%3|%4,%5,%6)', A, B, C, xRec.A, xRec.B, xRec.C));
            end;
        }
    }
    keys
    {
        key(PK; B, A) { Clustered = true; }
    }
}

table 51318 "BKM Same"
{
    fields
    {
        field(1; A; Code[10])
        {
            trigger OnValidate()
            var
                Log: Codeunit "BKM Shape Log";
            begin
                Log.Add(StrSubstNo(' vA(%1,%2|%3,%4)', A, B, xRec.A, xRec.B));
            end;
        }
        field(2; B; Code[10])
        {
            trigger OnValidate()
            var
                Log: Codeunit "BKM Shape Log";
            begin
                Log.Add(StrSubstNo(' vB(%1,%2|%3,%4)', A, B, xRec.A, xRec.B));
            end;
        }
    }
    keys
    {
        key(PK; A, B) { Clustered = true; }
    }
}

table 51319 "BKM Detail"
{
    fields
    {
        field(1; Grp; Code[10]) { }
        field(2; "Code"; Code[20]) { }
    }
    keys
    {
        key(PK; Grp, "Code") { Clustered = true; }
    }
}

table 51340 "BKM Pair"
{
    fields
    {
        field(1; K1; Code[20])
        {
            TableRelation = "BKM Head"."No.";
            trigger OnValidate()
            var
                Log: Codeunit "BKM Shape Log";
            begin
                if Log.Is(1) then
                    Grp := 'G1';
                if Log.Is(2) then
                    Grp := 'G9';
                Log.Add(StrSubstNo(' v1(%1,%2,%3)', K1, K2, Grp));
            end;
        }
        field(2; K2; Code[20])
        {
            TableRelation = "BKM Detail"."Code" where(Grp = field(Grp));
            trigger OnValidate()
            var
                Log: Codeunit "BKM Shape Log";
            begin
                Log.Add(StrSubstNo(' v2(%1,%2,%3)', K1, K2, Grp));
            end;
        }
        field(3; Grp; Code[10]) { }
    }
    keys
    {
        key(PK; K1, K2) { Clustered = true; }
    }
}

codeunit 51316 "BKM Shape Log"
{
    SingleInstance = true;

    var
        T: Text;
        Mode: Integer;

    procedure Reset()
    begin
        T := '';
    end;

    procedure SetMode(NewMode: Integer)
    begin
        Mode := NewMode;
    end;

    procedure Is(Asked: Integer): Boolean
    begin
        exit(Mode = Asked);
    end;

    procedure GetMode(): Integer
    begin
        exit(Mode);
    end;

    procedure Add(S: Text)
    begin
        T += S;
    end;

    procedure Get(): Text
    begin
        exit(T);
    end;

    procedure Note(Where: Text; var L: Record "BKM Item")
    begin
        Add(StrSubstNo(' %1(%2,%3)', Where, L."Doc No.", L."Line No."));
    end;

    procedure Fields(var L: Record "BKM Item")
    begin
        Add(StrSubstNo(' q(%1,%2,%3,f=%4,c=%5,n=%6)', L."Doc No.", L."Line No.", L.Flag, L."Code Filter", L.Cnt, L.Name));
    end;

    procedure Swap(Where: Text; A: Code[10]; B: Code[10]; XA: Code[10]; XB: Code[10])
    begin
        Add(StrSubstNo(' %1(%2,%3|%4,%5)', Where, A, B, XA, XB));
    end;
}

page 51316 "BKM Plus TF"
{
    PageType = ListPlus;
    SourceTable = "BKM Item";
    layout { area(Content) { repeater(R) { Editable = false; field(Flag; Rec.Flag) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BKM Shape Log";
    begin
        Log.Note('N', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "BKM Shape Log";
    begin
        Log.Note('a', Rec);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKM Shape Log";
    begin
        Log.Note('q', Rec);
        exit(true);
    end;
}

page 51317 "BKM Plus FF"
{
    PageType = ListPlus;
    SourceTable = "BKM Item";
    InsertAllowed = false;
    layout { area(Content) { repeater(R) { Editable = false; field(Flag; Rec.Flag) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BKM Shape Log";
    begin
        Log.Note('N', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "BKM Shape Log";
    begin
        Log.Note('a', Rec);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKM Shape Log";
    begin
        Log.Note('q', Rec);
        exit(true);
    end;
}

page 51318 "BKM Plus TT"
{
    PageType = ListPlus;
    SourceTable = "BKM Item";
    layout { area(Content) { repeater(R) { field(Flag; Rec.Flag) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BKM Shape Log";
    begin
        Log.Note('N', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "BKM Shape Log";
    begin
        Log.Note('a', Rec);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKM Shape Log";
    begin
        Log.Note('q', Rec);
        exit(true);
    end;
}

page 51319 "BKM Plus FT"
{
    PageType = ListPlus;
    SourceTable = "BKM Item";
    InsertAllowed = false;
    layout { area(Content) { repeater(R) { field(Flag; Rec.Flag) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BKM Shape Log";
    begin
        Log.Note('N', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "BKM Shape Log";
    begin
        Log.Note('a', Rec);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKM Shape Log";
    begin
        Log.Note('q', Rec);
        exit(true);
    end;
}

page 51340 "BKM Bare"
{
    PageType = List;
    SourceTable = "BKM Item";
    InsertAllowed = false;
    DeleteAllowed = false;
    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Doc; Rec."Doc No.") { ApplicationArea = All; }
                field(Flag; Rec.Flag) { ApplicationArea = All; }
            }
        }
    }
}

page 51321 "BKM FF"
{
    PageType = List;
    SourceTable = "BKM Item";
    InsertAllowed = false;
    layout { area(Content) { repeater(R) { field(Flag; Rec.Flag) { ApplicationArea = All; } } } }
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKM Shape Log";
    begin
        Log.Fields(Rec);
        exit(true);
    end;
}

page 51342 "BKM FF Pop"
{
    PageType = List;
    SourceTable = "BKM Item";
    InsertAllowed = false;
    PopulateAllFields = true;
    layout { area(Content) { repeater(R) { field(Flag; Rec.Flag) { ApplicationArea = All; } } } }
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKM Shape Log";
    begin
        Log.Fields(Rec);
        exit(true);
    end;
}

page 51343 "BKM Swap List"
{
    PageType = List;
    SourceTable = "BKM Swap";
    InsertAllowed = false;
    layout { area(Content) { repeater(R) { field(C; Rec.C) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BKM Shape Log";
    begin
        Log.Swap('N' + Format(BelowxRec, 0, 9), Rec.A, Rec.B, xRec.A, xRec.B);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "BKM Shape Log";
    begin
        Log.Swap('a', Rec.A, Rec.B, xRec.A, xRec.B);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKM Shape Log";
    begin
        Log.Swap('q', Rec.A, Rec.B, xRec.A, xRec.B);
        exit(true);
    end;
}

page 51344 "BKM Swap View"
{
    PageType = List;
    SourceTable = "BKM Swap";
    SourceTableView = where(A = const('a'), B = const('b'));
    InsertAllowed = false;
    layout { area(Content) { repeater(R) { field(C; Rec.C) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BKM Shape Log";
    begin
        Log.Swap('N' + Format(BelowxRec, 0, 9), Rec.A, Rec.B, xRec.A, xRec.B);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "BKM Shape Log";
    begin
        Log.Swap('a', Rec.A, Rec.B, xRec.A, xRec.B);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKM Shape Log";
    begin
        Log.Swap('q', Rec.A, Rec.B, xRec.A, xRec.B);
        exit(true);
    end;
}

page 51345 "BKM Swap Pop"
{
    PageType = List;
    SourceTable = "BKM Swap";
    InsertAllowed = false;
    PopulateAllFields = true;
    layout { area(Content) { repeater(R) { field(C; Rec.C) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BKM Shape Log";
    begin
        Log.Swap('N' + Format(BelowxRec, 0, 9), Rec.A, Rec.B, xRec.A, xRec.B);
    end;
}

page 51346 "BKM Same List"
{
    PageType = List;
    SourceTable = "BKM Same";
    InsertAllowed = false;
    layout { area(Content) { repeater(R) { field(A; Rec.A) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BKM Shape Log";
    begin
        Log.Swap('N' + Format(BelowxRec, 0, 9), Rec.A, Rec.B, xRec.A, xRec.B);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "BKM Shape Log";
    begin
        Log.Swap('a', Rec.A, Rec.B, xRec.A, xRec.B);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKM Shape Log";
    begin
        Log.Swap('q', Rec.A, Rec.B, xRec.A, xRec.B);
        exit(true);
    end;
}

page 51347 "BKM Pair List"
{
    PageType = List;
    SourceTable = "BKM Pair";
    InsertAllowed = false;
    layout { area(Content) { repeater(R) { field(Grp; Rec.Grp) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BKM Shape Log";
    begin
        Log.Add(StrSubstNo(' N(%1,%2,%3)', Rec.K1, Rec.K2, Rec.Grp));
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKM Shape Log";
    begin
        Log.Add(StrSubstNo(' q(%1,%2,%3)', Rec.K1, Rec.K2, Rec.Grp));
        exit(true);
    end;
}
