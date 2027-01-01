// local object: the tables, extensions, pages, subscriber and SingleInstance log of the blank-record error matrix
// singleinstance-shared-on-purpose: the triggers and the one test codeunit share one log; every cell resets it
table 51313 "BKM Line"
{
    fields
    {
        field(1; "Doc No."; Code[20])
        {
            trigger OnValidate()
            var
                Log: Codeunit "BKM Err Log";
            begin
                Log.Raise(1, 'V', Rec);
            end;
        }
        field(2; "Line No."; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Other; Code[10]) { }
    }
    keys
    {
        key(PK; "Doc No.", "Line No.") { Clustered = true; }
    }
}

table 51314 "BKM Mark"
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

tableextension 51313 "BKM Line Ext" extends "BKM Line"
{
    fields
    {
        modify("Doc No.")
        {
            trigger OnAfterValidate()
            var
                Log: Codeunit "BKM Err Log";
            begin
                Log.Raise(3, 'X', Rec);
            end;
        }
    }
}

codeunit 51313 "BKM Err Log"
{
    SingleInstance = true;

    var
        T: Text;
        Point: Integer;
        Kind: Integer;

    procedure Reset()
    begin
        T := '';
    end;

    procedure Cell(NewPoint: Integer; NewKind: Integer)
    begin
        Point := NewPoint;
        Kind := NewKind;
    end;

    procedure Add(S: Text)
    begin
        T += S;
    end;

    procedure Get(): Text
    begin
        exit(T);
    end;

    procedure Raise(AtPoint: Integer; Letter: Text; var L: Record "BKM Line")
    var
        Mark: Record "BKM Mark";
        Dup: Record "BKM Mark";
        Zero: Integer;
    begin
        Add(Letter);
        if AtPoint <> Point then
            exit;
        Mark.N := Mark.Count() + 1;
        Mark.Insert();
        case Kind of
            1:
                L.TestField(Other);
            2:
                Zero := 1 div Zero;
            3:
                L.FieldError(Other);
            4:
                Error('BOOM');
            5:
                begin
                    Dup.N := 999;
                    // The read after each insert sends a buffered insert to the database inside the trigger.
                    Dup.Insert();
                    if Dup.Get(999) then;
                    Dup.Insert();
                    if Dup.Get(999) then;
                end;
        end;
    end;
}

codeunit 51314 "BKM Err Sub"
{
    [EventSubscriber(ObjectType::Table, Database::"BKM Line", 'OnAfterValidateEvent', 'Doc No.', false, false)]
    local procedure OnValidated(var Rec: Record "BKM Line")
    var
        Log: Codeunit "BKM Err Log";
    begin
        Log.Raise(4, 'S', Rec);
    end;
}

page 51313 "BKM Err"
{
    PageType = List;
    SourceTable = "BKM Line";
    InsertAllowed = false;
    DeleteAllowed = false;
    layout { area(Content) { repeater(R) { field(Flag; Rec.Flag) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BKM Err Log";
    begin
        Log.Raise(2, 'N', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "BKM Err Log";
    begin
        Log.Add('a');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKM Err Log";
    begin
        Log.Add(' q=' + Rec."Doc No.");
        exit(true);
    end;
}

page 51314 "BKM Err View"
{
    PageType = List;
    SourceTable = "BKM Line";
    SourceTableView = where("Doc No." = const('D'));
    InsertAllowed = false;
    DeleteAllowed = false;
    layout { area(Content) { repeater(R) { field(Flag; Rec.Flag) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BKM Err Log";
    begin
        Log.Raise(2, 'N', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "BKM Err Log";
    begin
        Log.Add('a');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKM Err Log";
    begin
        Log.Add(' q=' + Rec."Doc No.");
        exit(true);
    end;
}

page 51315 "BKM Err Open"
{
    PageType = List;
    SourceTable = "BKM Line";
    InsertAllowed = false;
    DeleteAllowed = false;
    layout { area(Content) { repeater(R) { field(Flag; Rec.Flag) { ApplicationArea = All; } } } }
    trigger OnOpenPage()
    begin
        Rec.SetRange("Doc No.", 'D');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BKM Err Log";
    begin
        Log.Raise(2, 'N', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "BKM Err Log";
    begin
        Log.Add('a');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKM Err Log";
    begin
        Log.Add(' q=' + Rec."Doc No.");
        exit(true);
    end;
}

pageextension 51313 "BKM Err PExt" extends "BKM Err"
{
    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BKM Err Log";
    begin
        Log.Raise(5, 'E', Rec);
    end;
}

pageextension 51314 "BKM Err View PExt" extends "BKM Err View"
{
    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BKM Err Log";
    begin
        Log.Raise(5, 'E', Rec);
    end;
}

pageextension 51315 "BKM Err Open PExt" extends "BKM Err Open"
{
    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BKM Err Log";
    begin
        Log.Raise(5, 'E', Rec);
    end;
}
