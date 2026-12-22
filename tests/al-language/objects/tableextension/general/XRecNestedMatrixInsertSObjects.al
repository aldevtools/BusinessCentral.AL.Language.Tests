table 77012 "LT XN5SI Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; K; Code[20]) { }
        field(2; Val; Text[30])
        {
            trigger OnValidate()
            var
                Log: Codeunit "LT XN5SI Log";
            begin
                Log.Read('V', Rec, xRec);
            end;
        }
        field(3; Qty; Integer) { }
    }
    keys { key(PK; K) { Clustered = true; } }

    trigger OnInsert()
    var
        Log: Codeunit "LT XN5SI Log";
        Setup: Codeunit "LT XN5SI Setup";
    begin
        if Setup.Place() = 3 then begin
            if Setup.Writes() then
                Rec.Val := 'mod';
            case Setup.Reader() of
                1:
                    Rec.ReadX('T');
                2:
                    begin
                        Log.Where('T');
                        Rec.Validate(Val);
                    end;
                3:
                    begin
                        Rec.Modify();
                        Log.Note('T modified');
                    end;
                4:
                    begin
                        Rec.Modify(true);
                        Log.Note('T modified true');
                    end;
            end;
        end;
        OnInsertCheck(Rec, xRec);
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT XN5SI Log";
    begin
        Log.Read('TM', Rec, xRec);
    end;

    procedure ReadX(Tag: Text)
    var
        Log: Codeunit "LT XN5SI Log";
    begin
        Log.Read('P' + Tag, Rec, xRec);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnInsertCheck(var Row: Record "LT XN5SI Row"; xRow: Record "LT XN5SI Row")
    begin
    end;

}

tableextension 76991 "LT XN5SI Row Ext" extends "LT XN5SI Row"
{
    trigger OnBeforeInsert()
    var
        Log: Codeunit "LT XN5SI Log";
        Setup: Codeunit "LT XN5SI Setup";
    begin
        if Setup.Place() = 2 then begin
            if Setup.Writes() then
                Rec.Val := 'mod';
            case Setup.Reader() of
                1:
                    Rec.ReadX('EB');
                2:
                    begin
                        Log.Where('EB');
                        Rec.Validate(Val);
                    end;
                3:
                    begin
                        Rec.Modify();
                        Log.Note('EB modified');
                    end;
                4:
                    begin
                        Rec.Modify(true);
                        Log.Note('EB modified true');
                    end;
            end;
        end;
    end;

    trigger OnInsert()
    var
        Log: Codeunit "LT XN5SI Log";
        Setup: Codeunit "LT XN5SI Setup";
    begin
        if Setup.Place() = 5 then begin
            if Setup.Writes() then
                Rec.Val := 'mod';
            case Setup.Reader() of
                1:
                    Rec.ReadX('E');
                2:
                    begin
                        Log.Where('E');
                        Rec.Validate(Val);
                    end;
                3:
                    begin
                        Rec.Modify();
                        Log.Note('E modified');
                    end;
                4:
                    begin
                        Rec.Modify(true);
                        Log.Note('E modified true');
                    end;
            end;
        end;
    end;

    trigger OnAfterInsert()
    var
        Log: Codeunit "LT XN5SI Log";
        Setup: Codeunit "LT XN5SI Setup";
    begin
        if Setup.Place() = 6 then begin
            if Setup.Writes() then
                Rec.Val := 'mod';
            case Setup.Reader() of
                1:
                    Rec.ReadX('EA');
                2:
                    begin
                        Log.Where('EA');
                        Rec.Validate(Val);
                    end;
                3:
                    begin
                        Rec.Modify();
                        Log.Note('EA modified');
                    end;
                4:
                    begin
                        Rec.Modify(true);
                        Log.Note('EA modified true');
                    end;
            end;
        end;
    end;

}

codeunit 76992 "LT XN5SI Log"
{
    SingleInstance = true;

    var
        Lines: Text;
        Point: Text;

    procedure Reset()
    begin
        Lines := '';
        Point := '';
    end;

    procedure Where(NewPoint: Text)
    begin
        Point := NewPoint;
    end;

    procedure Read(Tag: Text; R: Record "LT XN5SI Row"; X: Record "LT XN5SI Row")
    begin
        if Tag = 'V' then
            Tag := 'V' + Point;
        Lines += StrSubstNo('%1 X=%2/%3 R=%4/%5;', Tag, X.K, X.Val, R.K, R.Val);
    end;

    procedure Note(Line: Text)
    begin
        Lines += Line + ';';
    end;

    procedure Dump(): Text
    begin
        exit(Lines);
    end;
}

codeunit 76993 "LT XN5SI Setup"
{
    SingleInstance = true;

    var
        APlace: Integer;
        AReader: Integer;
        AWrites: Boolean;

    procedure Arm(NewPlace: Integer; NewReader: Integer; NewWrites: Boolean)
    begin
        APlace := NewPlace;
        AReader := NewReader;
        AWrites := NewWrites;
    end;

    procedure Place(): Integer
    begin
        exit(APlace);
    end;

    procedure Reader(): Integer
    begin
        exit(AReader);
    end;

    procedure Writes(): Boolean
    begin
        exit(AWrites);
    end;
}

codeunit 76994 "LT XN5SI Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"LT XN5SI Row", 'OnBeforeInsertEvent', '', false, false)]
    local procedure OnBeforeInsertEvent(var Rec: Record "LT XN5SI Row"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XN5SI Log";
        Setup: Codeunit "LT XN5SI Setup";
    begin
        if Setup.Place() = 1 then begin
            if Setup.Writes() then
                Rec.Val := 'mod';
            case Setup.Reader() of
                1:
                    Rec.ReadX('SB');
                2:
                    begin
                        Log.Where('SB');
                        Rec.Validate(Val);
                    end;
                3:
                    begin
                        Rec.Modify();
                        Log.Note('SB modified');
                    end;
                4:
                    begin
                        Rec.Modify(true);
                        Log.Note('SB modified true');
                    end;
            end;
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XN5SI Row", 'OnAfterInsertEvent', '', false, false)]
    local procedure OnAfterInsertEvent(var Rec: Record "LT XN5SI Row"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XN5SI Log";
        Setup: Codeunit "LT XN5SI Setup";
    begin
        if Setup.Place() = 7 then begin
            if Setup.Writes() then
                Rec.Val := 'mod';
            case Setup.Reader() of
                1:
                    Rec.ReadX('SA');
                2:
                    begin
                        Log.Where('SA');
                        Rec.Validate(Val);
                    end;
                3:
                    begin
                        Rec.Modify();
                        Log.Note('SA modified');
                    end;
                4:
                    begin
                        Rec.Modify(true);
                        Log.Note('SA modified true');
                    end;
            end;
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XN5SI Row", 'OnInsertCheck', '', false, false)]
    local procedure OnInsertCheck(var Row: Record "LT XN5SI Row"; xRow: Record "LT XN5SI Row")
    var
        Log: Codeunit "LT XN5SI Log";
        Setup: Codeunit "LT XN5SI Setup";
    begin
        if Setup.Place() = 4 then begin
            if Setup.Writes() then
                Row.Val := 'mod';
            case Setup.Reader() of
                1:
                    Row.ReadX('I');
                2:
                    begin
                        Log.Where('I');
                        Row.Validate(Val);
                    end;
                3:
                    begin
                        Row.Modify();
                        Log.Note('I modified');
                    end;
                4:
                    begin
                        Row.Modify(true);
                        Log.Note('I modified true');
                    end;
            end;
        end;
    end;

}
