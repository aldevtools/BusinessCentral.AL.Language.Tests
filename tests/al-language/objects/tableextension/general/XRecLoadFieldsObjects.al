// Objects of the SetLoadFields xRec probe (XRecLoadFieldsTests.Codeunit.al, al-runner issue 6924): a table with two text fields, its own
// OnInsert and OnDelete, and a table extension with the six insert and delete triggers. Every trigger logs the key, a loaded field
// and an unloaded field of Rec and xRec: once read inline in the trigger, once read in a codeunit that gets Rec and xRec by value.
// BC versions: 27, 28, 29
table 89157 "LT XRL Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Code[20]) { }
        field(2; A; Text[30]) { }
        field(3; B; Text[30]) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT XRL Log";
    begin
        Log.AddInline('T.OnInsert', Rec.K, Rec.A, Rec.B, xRec.K, xRec.A, xRec.B);
        Log.AddByValue('T.OnInsert', Rec, xRec);
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT XRL Log";
    begin
        Log.AddInline('T.OnDelete', Rec.K, Rec.A, Rec.B, xRec.K, xRec.A, xRec.B);
        Log.AddByValue('T.OnDelete', Rec, xRec);
    end;
}

tableextension 89158 "LT XRL Row Ext" extends "LT XRL Row"
{
    trigger OnBeforeInsert()
    var
        Log: Codeunit "LT XRL Log";
    begin
        Log.AddInline('E.OnBeforeInsert', Rec.K, Rec.A, Rec.B, xRec.K, xRec.A, xRec.B);
        Log.AddByValue('E.OnBeforeInsert', Rec, xRec);
    end;

    trigger OnInsert()
    var
        Log: Codeunit "LT XRL Log";
    begin
        Log.AddInline('E.OnInsert', Rec.K, Rec.A, Rec.B, xRec.K, xRec.A, xRec.B);
        Log.AddByValue('E.OnInsert', Rec, xRec);
    end;

    trigger OnAfterInsert()
    var
        Log: Codeunit "LT XRL Log";
    begin
        Log.AddInline('E.OnAfterInsert', Rec.K, Rec.A, Rec.B, xRec.K, xRec.A, xRec.B);
        Log.AddByValue('E.OnAfterInsert', Rec, xRec);
    end;

    trigger OnBeforeDelete()
    var
        Log: Codeunit "LT XRL Log";
    begin
        Log.AddInline('E.OnBeforeDelete', Rec.K, Rec.A, Rec.B, xRec.K, xRec.A, xRec.B);
        Log.AddByValue('E.OnBeforeDelete', Rec, xRec);
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT XRL Log";
    begin
        Log.AddInline('E.OnDelete', Rec.K, Rec.A, Rec.B, xRec.K, xRec.A, xRec.B);
        Log.AddByValue('E.OnDelete', Rec, xRec);
    end;

    trigger OnAfterDelete()
    var
        Log: Codeunit "LT XRL Log";
    begin
        Log.AddInline('E.OnAfterDelete', Rec.K, Rec.A, Rec.B, xRec.K, xRec.A, xRec.B);
        Log.AddByValue('E.OnAfterDelete', Rec, xRec);
    end;
}

codeunit 89159 "LT XRL Log"
{
    SingleInstance = true;

    var
        Lines: List of [Text];

    procedure Reset()
    begin
        Clear(Lines);
    end;

    procedure AddInline(Where: Text; RK: Code[20]; RA: Text; RB: Text; XK: Code[20]; XA: Text; XB: Text)
    begin
        Lines.Add(StrSubstNo('%1 inline R=%2/%3/%4 X=%5/%6/%7', Where, RK, RA, RB, XK, XA, XB));
    end;

    procedure AddByValue(Where: Text; R: Record "LT XRL Row"; X: Record "LT XRL Row")
    begin
        Lines.Add(StrSubstNo('%1 byval R=%2/%3/%4 X=%5/%6/%7', Where, R.K, R.A, R.B, X.K, X.A, X.B));
    end;

    procedure Count(): Integer
    begin
        exit(Lines.Count());
    end;

    procedure Line(Index: Integer): Text
    begin
        exit(Lines.Get(Index));
    end;
}
