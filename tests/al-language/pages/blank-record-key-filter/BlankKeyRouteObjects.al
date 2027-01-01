// local object: the tables, pages and SingleInstance log of the blank-record route, page type, GoToKey and relation tests
// singleinstance-shared-on-purpose: the page triggers and the one test codeunit share one log; every cell resets it
table 97602 "BKO Item"
{
    fields
    {
        field(1; "Doc No."; Code[20])
        {
            trigger OnValidate()
            var
                Log: Codeunit "BKO Log";
            begin
                Log.Ran('D', Rec, xRec);
            end;
        }
        field(2; "Line No."; Integer)
        {
            trigger OnValidate()
            var
                Log: Codeunit "BKO Log";
            begin
                Log.Ran('L', Rec, xRec);
            end;
        }
        field(3; Flag; Boolean) { }
        field(4; Other; Code[10]) { }
    }
    keys
    {
        key(PK; "Doc No.", "Line No.") { Clustered = true; }
    }
}

table 97603 "BKO Mark"
{
    fields
    {
        field(1; N; Integer) { }
    }
    keys
    {
        key(PK; N) { Clustered = true; }
    }
}

table 97604 "BKO Three"
{
    fields
    {
        field(1; A; Code[10]) { }
        field(2; B; Code[10]) { }
        field(3; C; Code[10]) { }
    }
    keys
    {
        key(PK; A, B, C) { Clustered = true; }
    }
}

table 97605 "BKO Five"
{
    fields
    {
        field(1; A; Code[10]) { }
        field(2; B; Code[10]) { }
        field(3; C; Code[10]) { }
        field(4; D; Code[10]) { }
        field(5; E; Code[10]) { }
    }
    keys
    {
        key(PK; A, B, C, D, E) { Clustered = true; }
    }
}

// Relations without a condition. One const, the last key field unnamed.
table 97606 "BKO One Last"
{
    fields
    {
        field(1; K; Code[10])
        {
            TableRelation = "BKO Three".B where(A = const('A'));
        }
    }
    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

// One const, the middle key field unnamed.
table 97607 "BKO One Middle"
{
    fields
    {
        field(1; K; Code[10])
        {
            TableRelation = "BKO Three".C where(A = const('A'));
        }
    }
    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

// The related field is the first key field.
table 97608 "BKO One First"
{
    fields
    {
        field(1; K; Code[10])
        {
            TableRelation = "BKO Three".A where(B = const('A'));
        }
    }
    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

table 97609 "BKO Two Const"
{
    fields
    {
        field(1; K; Code[10])
        {
            TableRelation = "BKO Five".C where(A = const('A'), B = const('B'));
        }
    }
    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

table 97610 "BKO Three Const"
{
    fields
    {
        field(1; K; Code[10])
        {
            TableRelation = "BKO Five".D where(A = const('A'), B = const('B'), C = const('C'));
        }
    }
    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

// The same relations as arms with a condition.
table 97611 "BKO Arms"
{
    fields
    {
        field(1; Shape; Integer) { }
        field(2; K; Code[10])
        {
            TableRelation = if (Shape = const(1)) "BKO Three".B where(A = const('A'))
            else
            if (Shape = const(2)) "BKO Three".C where(A = const('A'))
            else
            if (Shape = const(3)) "BKO Three".A where(B = const('A'))
            else
            if (Shape = const(4)) "BKO Five".C where(A = const('A'), B = const('B'))
            else
            "BKO Five".D where(A = const('A'), B = const('B'), C = const('C'));
        }
    }
    keys
    {
        key(PK; Shape, K) { Clustered = true; }
    }
}

codeunit 97785 "BKO Log"
{
    SingleInstance = true;

    var
        T: Text;
        Point: Text;
        Kind: Integer;
        FilterOnOpen: Boolean;

    procedure Reset()
    begin
        T := '';
        Point := '';
        Kind := 0;
        FilterOnOpen := false;
    end;

    // The trigger named NewPoint raises the error of kind NewKind.
    procedure FailAt(NewPoint: Text; NewKind: Integer)
    begin
        Point := NewPoint;
        Kind := NewKind;
    end;

    procedure SetFilterOnOpen()
    begin
        FilterOnOpen := true;
    end;

    procedure Add(S: Text)
    begin
        T += S;
    end;

    procedure Get(): Text
    begin
        exit(T);
    end;

    procedure Opening(var Item: Record "BKO Item")
    begin
        if FilterOnOpen then
            Item.SetRange("Doc No.", 'D');
    end;

    procedure Ran(Name: Text; Item: Record "BKO Item"; XItem: Record "BKO Item")
    begin
        Add(Name + '(' + Values(Item) + '<' + Values(XItem) + ')');
        if Name = Point then
            Raise(Item);
    end;

    procedure Values(Item: Record "BKO Item"): Text
    begin
        exit(Item."Doc No." + ',' + Format(Item."Line No.") + ',' + Format(Item.Flag, 0, 2));
    end;

    // 0 Error, 1 a failed Get; 2, 3 TestField; 4 division by zero; 5 overflow; 6 a missing object; 7 Evaluate; 8 a second
    // Insert; 9 FieldError.
    local procedure Raise(Item: Record "BKO Item")
    var
        Mark: Record "BKO Mark";
        TempMark: Record "BKO Mark" temporary;
        I: Integer;
    begin
        case Kind of
            0:
                Error('BOOM');
            1:
                Mark.Get(77);
            2:
                Item.TestField(Other);
            3:
                Item.TestField(Other, 'Z');
            4:
                I := 1 div I;
            5:
                begin
                    I := 2147483647;
                    I += 1;
                end;
            6:
                Codeunit.Run(1999999);
            7:
                Evaluate(I, 'x');
            8:
                begin
                    TempMark.N := 1;
                    TempMark.Insert();
                    TempMark.Insert();
                end;
            9:
                Item.FieldError(Other, 'is bad');
        end;
    end;
}

codeunit 97784 "BKO Sub"
{
    [EventSubscriber(ObjectType::Page, Page::"BKO Sub List", 'OnNewRecordEvent', '', false, false)]
    local procedure OnNew(var Rec: Record "BKO Item"; BelowxRec: Boolean; var xRec: Record "BKO Item")
    var
        Log: Codeunit "BKO Log";
    begin
        Log.Ran('N', Rec, xRec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"BKO Sub List", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure OnCurr(var Rec: Record "BKO Item")
    var
        Log: Codeunit "BKO Log";
    begin
        Log.Ran('C', Rec, Rec);
    end;
}

page 97159 "BKO List"
{
    PageType = List;
    SourceTable = "BKO Item";
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Doc; Rec."Doc No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "BKO Log";
    begin
        Log.Opening(Rec);
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BKO Log";
    begin
        Log.Ran('N', Rec, xRec);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "BKO Log";
    begin
        Log.Ran('C', Rec, xRec);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKO Log";
    begin
        Log.Add(' q=' + Log.Values(Rec));
        exit(true);
    end;
}

page 97160 "BKO Sheet"
{
    PageType = Worksheet;
    SourceTable = "BKO Item";
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Doc; Rec."Doc No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "BKO Log";
    begin
        Log.Opening(Rec);
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BKO Log";
    begin
        Log.Ran('N', Rec, xRec);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "BKO Log";
    begin
        Log.Ran('C', Rec, xRec);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKO Log";
    begin
        Log.Add(' q=' + Log.Values(Rec));
        exit(true);
    end;
}

page 97161 "BKO Plus"
{
    PageType = ListPlus;
    SourceTable = "BKO Item";
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Doc; Rec."Doc No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "BKO Log";
    begin
        Log.Opening(Rec);
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BKO Log";
    begin
        Log.Ran('N', Rec, xRec);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "BKO Log";
    begin
        Log.Ran('C', Rec, xRec);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKO Log";
    begin
        Log.Add(' q=' + Log.Values(Rec));
        exit(true);
    end;
}

page 97162 "BKO Sheet All"
{
    PageType = Worksheet;
    SourceTable = "BKO Item";
    InsertAllowed = false;
    PopulateAllFields = true;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Doc; Rec."Doc No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BKO Log";
    begin
        Log.Ran('N', Rec, xRec);
    end;
}

// The repeater is not editable and InsertAllowed is not set.
page 97163 "BKO Sheet Denied"
{
    PageType = Worksheet;
    SourceTable = "BKO Item";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                Editable = false;
                field(Doc; Rec."Doc No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BKO Log";
    begin
        Log.Ran('N', Rec, xRec);
    end;
}

page 97164 "BKO New"
{
    PageType = List;
    SourceTable = "BKO Item";
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Doc; Rec."Doc No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BKO Log";
    begin
        Log.Ran('N', Rec, xRec);
    end;
}

page 97165 "BKO Curr"
{
    PageType = List;
    SourceTable = "BKO Item";
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Doc; Rec."Doc No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "BKO Log";
    begin
        Log.Ran('C', Rec, xRec);
    end;
}

page 97166 "BKO Get"
{
    PageType = List;
    SourceTable = "BKO Item";
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Doc; Rec."Doc No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "BKO Log";
    begin
        Log.Ran('G', Rec, xRec);
    end;
}

page 97167 "BKO Find"
{
    PageType = List;
    SourceTable = "BKO Item";
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Doc; Rec."Doc No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Rec.Find(Which));
    end;
}

page 97168 "BKO Bare Plus"
{
    PageType = ListPlus;
    SourceTable = "BKO Item";
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Doc; Rec."Doc No.") { ApplicationArea = All; }
            }
        }
    }
}

page 97169 "BKO Bare Sheet"
{
    PageType = Worksheet;
    SourceTable = "BKO Item";
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Doc; Rec."Doc No.") { ApplicationArea = All; }
            }
        }
    }
}

page 97170 "BKO Ext List"
{
    PageType = List;
    SourceTable = "BKO Item";
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Doc; Rec."Doc No.") { ApplicationArea = All; }
            }
        }
    }
}

pageextension 97711 "BKO Ext" extends "BKO Ext List"
{
    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BKO Log";
    begin
        Log.Ran('N', Rec, xRec);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "BKO Log";
    begin
        Log.Ran('C', Rec, xRec);
    end;
}

page 97171 "BKO Sub List"
{
    PageType = List;
    SourceTable = "BKO Item";
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Doc; Rec."Doc No.") { ApplicationArea = All; }
            }
        }
    }
}

page 97172 "BKO List Denied"
{
    PageType = List;
    SourceTable = "BKO Item";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                Editable = false;
                field(Doc; Rec."Doc No.") { ApplicationArea = All; }
            }
        }
    }
}

page 97173 "BKO Plus Denied"
{
    PageType = ListPlus;
    SourceTable = "BKO Item";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                Editable = false;
                field(Doc; Rec."Doc No.") { ApplicationArea = All; }
            }
        }
    }
}

page 97174 "BKO One Last"
{
    PageType = List;
    SourceTable = "BKO One Last";
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(K; Rec.K) { ApplicationArea = All; }
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKO Log";
    begin
        Log.Add(' q=' + Rec.K);
        exit(true);
    end;
}

page 97175 "BKO One Middle"
{
    PageType = List;
    SourceTable = "BKO One Middle";
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(K; Rec.K) { ApplicationArea = All; }
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKO Log";
    begin
        Log.Add(' q=' + Rec.K);
        exit(true);
    end;
}

page 97176 "BKO One First"
{
    PageType = List;
    SourceTable = "BKO One First";
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(K; Rec.K) { ApplicationArea = All; }
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKO Log";
    begin
        Log.Add(' q=' + Rec.K);
        exit(true);
    end;
}

page 97177 "BKO Two Const"
{
    PageType = List;
    SourceTable = "BKO Two Const";
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(K; Rec.K) { ApplicationArea = All; }
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKO Log";
    begin
        Log.Add(' q=' + Rec.K);
        exit(true);
    end;
}

page 97178 "BKO Three Const"
{
    PageType = List;
    SourceTable = "BKO Three Const";
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(K; Rec.K) { ApplicationArea = All; }
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKO Log";
    begin
        Log.Add(' q=' + Rec.K);
        exit(true);
    end;
}

page 97179 "BKO Arms"
{
    PageType = List;
    SourceTable = "BKO Arms";
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(K; Rec.K) { ApplicationArea = All; }
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKO Log";
    begin
        Log.Add(' q=' + Format(Rec.Shape) + ',' + Rec.K);
        exit(true);
    end;
}
