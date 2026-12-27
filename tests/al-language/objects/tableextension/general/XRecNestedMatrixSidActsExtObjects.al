table 79710 "LT XN7E Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; K; Code[20]) { }
        field(2; Val; Text[30])
        {
            trigger OnValidate()
            var
                Log: Codeunit "LT XN7E Log";
            begin
                Log.Read('V', Rec, xRec);
            end;
        }
        field(3; Qty; Integer) { }
        field(4; Cnt; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT XN7E Row");
        }
    }
    keys { key(PK; K) { Clustered = true; } }

    trigger OnInsert()
    var
        Log: Codeunit "LT XN7E Log";
        Setup: Codeunit "LT XN7E Setup";
        Other: Record "LT XN7E Row";
    begin
        if Setup.Place() = 3 then begin
            case Setup.Reader() of
                0:
                    begin
                    end;
                1:
                    begin
                        Rec.SystemId := CreateGuid();
                    end;
                2:
                    begin
                        Clear(Rec.SystemId);
                    end;
                3:
                    begin
                        Other.SystemId := Rec.SystemId;
                        Rec.SystemId := CreateGuid();
                        Rec.SystemId := Other.SystemId;
                    end;
                4:
                    begin
                        Rec.Get('EX');
                        Rec.SystemId := CreateGuid();
                    end;
                5:
                    begin
                        Rec.Get('EX');
                        Clear(Rec.SystemId);
                    end;
                6:
                    begin
                        Rec.Init();
                        Rec.SystemId := CreateGuid();
                    end;
            end;
            Rec.Val := 'mod';
            if Setup.Writes() then
                Rec.Modify(true)
            else
                Rec.Modify();
            Log.Note('T modified ' + Rec.K);
        end;
        if Setup.Place() = 8 then begin
            Rec.Val := 'mod';
            Rec.Modify(true);
            Log.Note('TM modified ' + Rec.K);
        end;
        OnInsertCheck(Rec, xRec);
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT XN7E Log";
        Setup: Codeunit "LT XN7E Setup";
        Other: Record "LT XN7E Row";
    begin
        Log.Read('TM', Rec, xRec);
        if Setup.Place() = 8 then begin
            case Setup.Reader() of
                0:
                    begin
                    end;
                1:
                    begin
                        Rec.SystemId := CreateGuid();
                    end;
                2:
                    begin
                        Clear(Rec.SystemId);
                    end;
                3:
                    begin
                        Other.SystemId := Rec.SystemId;
                        Rec.SystemId := CreateGuid();
                        Rec.SystemId := Other.SystemId;
                    end;
                4:
                    begin
                        Rec.Get('EX');
                        Rec.SystemId := CreateGuid();
                    end;
                5:
                    begin
                        Rec.Get('EX');
                        Clear(Rec.SystemId);
                    end;
                6:
                    begin
                        Rec.Init();
                        Rec.SystemId := CreateGuid();
                    end;
            end;
            Rec.Val := 'mod';
        end;
    end;

    procedure ReadX(Tag: Text)
    var
        Log: Codeunit "LT XN7E Log";
    begin
        Log.Read('P' + Tag, Rec, xRec);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnInsertCheck(var Row: Record "LT XN7E Row"; xRow: Record "LT XN7E Row")
    begin
    end;

}

tableextension 79711 "LT XN7E Row Ext" extends "LT XN7E Row"
{
    trigger OnBeforeInsert()
    var
        Log: Codeunit "LT XN7E Log";
        Setup: Codeunit "LT XN7E Setup";
        Other: Record "LT XN7E Row";
    begin
        if Setup.Place() = 2 then begin
            case Setup.Reader() of
                0:
                    begin
                    end;
                1:
                    begin
                        Rec.SystemId := CreateGuid();
                    end;
                2:
                    begin
                        Clear(Rec.SystemId);
                    end;
                3:
                    begin
                        Other.SystemId := Rec.SystemId;
                        Rec.SystemId := CreateGuid();
                        Rec.SystemId := Other.SystemId;
                    end;
                4:
                    begin
                        Rec.Get('EX');
                        Rec.SystemId := CreateGuid();
                    end;
                5:
                    begin
                        Rec.Get('EX');
                        Clear(Rec.SystemId);
                    end;
                6:
                    begin
                        Rec.Init();
                        Rec.SystemId := CreateGuid();
                    end;
            end;
            Rec.Val := 'mod';
            if Setup.Writes() then
                Rec.Modify(true)
            else
                Rec.Modify();
            Log.Note('EB modified ' + Rec.K);
        end;
    end;

    trigger OnInsert()
    var
        Log: Codeunit "LT XN7E Log";
        Setup: Codeunit "LT XN7E Setup";
        Other: Record "LT XN7E Row";
    begin
        if Setup.Place() = 5 then begin
            case Setup.Reader() of
                0:
                    begin
                    end;
                1:
                    begin
                        Rec.SystemId := CreateGuid();
                    end;
                2:
                    begin
                        Clear(Rec.SystemId);
                    end;
                3:
                    begin
                        Other.SystemId := Rec.SystemId;
                        Rec.SystemId := CreateGuid();
                        Rec.SystemId := Other.SystemId;
                    end;
                4:
                    begin
                        Rec.Get('EX');
                        Rec.SystemId := CreateGuid();
                    end;
                5:
                    begin
                        Rec.Get('EX');
                        Clear(Rec.SystemId);
                    end;
                6:
                    begin
                        Rec.Init();
                        Rec.SystemId := CreateGuid();
                    end;
            end;
            Rec.Val := 'mod';
            if Setup.Writes() then
                Rec.Modify(true)
            else
                Rec.Modify();
            Log.Note('E modified ' + Rec.K);
        end;
    end;

    trigger OnAfterInsert()
    var
        Log: Codeunit "LT XN7E Log";
        Setup: Codeunit "LT XN7E Setup";
        Other: Record "LT XN7E Row";
    begin
        if Setup.Place() = 6 then begin
            case Setup.Reader() of
                0:
                    begin
                    end;
                1:
                    begin
                        Rec.SystemId := CreateGuid();
                    end;
                2:
                    begin
                        Clear(Rec.SystemId);
                    end;
                3:
                    begin
                        Other.SystemId := Rec.SystemId;
                        Rec.SystemId := CreateGuid();
                        Rec.SystemId := Other.SystemId;
                    end;
                4:
                    begin
                        Rec.Get('EX');
                        Rec.SystemId := CreateGuid();
                    end;
                5:
                    begin
                        Rec.Get('EX');
                        Clear(Rec.SystemId);
                    end;
                6:
                    begin
                        Rec.Init();
                        Rec.SystemId := CreateGuid();
                    end;
            end;
            Rec.Val := 'mod';
            if Setup.Writes() then
                Rec.Modify(true)
            else
                Rec.Modify();
            Log.Note('EA modified ' + Rec.K);
        end;
    end;

}

codeunit 79712 "LT XN7E Log"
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

    procedure Read(Tag: Text; R: Record "LT XN7E Row"; X: Record "LT XN7E Row")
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

codeunit 79713 "LT XN7E Setup"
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

codeunit 79714 "LT XN7E Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"LT XN7E Row", 'OnBeforeInsertEvent', '', false, false)]
    local procedure OnBeforeInsertEvent(var Rec: Record "LT XN7E Row"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XN7E Log";
        Setup: Codeunit "LT XN7E Setup";
        Other: Record "LT XN7E Row";
    begin
        if Setup.Place() = 1 then begin
            case Setup.Reader() of
                0:
                    begin
                    end;
                1:
                    begin
                        Rec.SystemId := CreateGuid();
                    end;
                2:
                    begin
                        Clear(Rec.SystemId);
                    end;
                3:
                    begin
                        Other.SystemId := Rec.SystemId;
                        Rec.SystemId := CreateGuid();
                        Rec.SystemId := Other.SystemId;
                    end;
                4:
                    begin
                        Rec.Get('EX');
                        Rec.SystemId := CreateGuid();
                    end;
                5:
                    begin
                        Rec.Get('EX');
                        Clear(Rec.SystemId);
                    end;
                6:
                    begin
                        Rec.Init();
                        Rec.SystemId := CreateGuid();
                    end;
            end;
            Rec.Val := 'mod';
            if Setup.Writes() then
                Rec.Modify(true)
            else
                Rec.Modify();
            Log.Note('SB modified ' + Rec.K);
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XN7E Row", 'OnAfterInsertEvent', '', false, false)]
    local procedure OnAfterInsertEvent(var Rec: Record "LT XN7E Row"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XN7E Log";
        Setup: Codeunit "LT XN7E Setup";
        Other: Record "LT XN7E Row";
    begin
        if Setup.Place() = 7 then begin
            case Setup.Reader() of
                0:
                    begin
                    end;
                1:
                    begin
                        Rec.SystemId := CreateGuid();
                    end;
                2:
                    begin
                        Clear(Rec.SystemId);
                    end;
                3:
                    begin
                        Other.SystemId := Rec.SystemId;
                        Rec.SystemId := CreateGuid();
                        Rec.SystemId := Other.SystemId;
                    end;
                4:
                    begin
                        Rec.Get('EX');
                        Rec.SystemId := CreateGuid();
                    end;
                5:
                    begin
                        Rec.Get('EX');
                        Clear(Rec.SystemId);
                    end;
                6:
                    begin
                        Rec.Init();
                        Rec.SystemId := CreateGuid();
                    end;
            end;
            Rec.Val := 'mod';
            if Setup.Writes() then
                Rec.Modify(true)
            else
                Rec.Modify();
            Log.Note('SA modified ' + Rec.K);
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XN7E Row", 'OnInsertCheck', '', false, false)]
    local procedure OnInsertCheck(var Row: Record "LT XN7E Row"; xRow: Record "LT XN7E Row")
    var
        Log: Codeunit "LT XN7E Log";
        Setup: Codeunit "LT XN7E Setup";
        Other: Record "LT XN7E Row";
    begin
        if Setup.Place() = 4 then begin
            case Setup.Reader() of
                0:
                    begin
                    end;
                1:
                    begin
                        Row.SystemId := CreateGuid();
                    end;
                2:
                    begin
                        Clear(Row.SystemId);
                    end;
                3:
                    begin
                        Other.SystemId := Row.SystemId;
                        Row.SystemId := CreateGuid();
                        Row.SystemId := Other.SystemId;
                    end;
                4:
                    begin
                        Row.Get('EX');
                        Row.SystemId := CreateGuid();
                    end;
                5:
                    begin
                        Row.Get('EX');
                        Clear(Row.SystemId);
                    end;
                6:
                    begin
                        Row.Init();
                        Row.SystemId := CreateGuid();
                    end;
            end;
            Row.Val := 'mod';
            if Setup.Writes() then
                Row.Modify(true)
            else
                Row.Modify();
            Log.Note('I modified ' + Row.K);
        end;
    end;

}
