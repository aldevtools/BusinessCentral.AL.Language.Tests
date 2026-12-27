table 79774 "LT XNAE Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; K; Code[20]) { }
        field(2; Val; Text[30])
        {
            trigger OnValidate()
            var
                Log: Codeunit "LT XNAE Log";
            begin
                Log.Read('V', Rec, xRec);
            end;
        }
        field(3; Qty; Integer) { }
        field(4; Cnt; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT XNAE Row");
        }
    }
    keys { key(PK; K) { Clustered = true; } }

    trigger OnInsert()
    var
        Log: Codeunit "LT XNAE Log";
        Setup: Codeunit "LT XNAE Setup";
        Other: Record "LT XNAE Row";
    begin
        if Setup.Place() = 3 then begin
            case Setup.Reader() of
                0:
                    begin
                        Rec.Get('EX');
                    end;
                1:
                    begin
                        if Rec.Get('ZZ') then;
                    end;
                2:
                    begin
                        Rec.Find('-');
                    end;
                3:
                    begin
                        if Rec.Find('=') then;
                    end;
                4:
                    begin
                        Other.Get('EX');
                        Rec.TransferFields(Other);
                    end;
                5:
                    begin
                        Rec.Init();
                    end;
                6:
                    begin
                        Rec.Init();
                        Rec.K := 'EX';
                    end;
                7:
                    begin
                        Rec.K := 'EX';
                    end;
                8:
                    begin
                        Rec.Get('EX');
                        Rec.K := 'NEW';
                    end;
                9:
                    begin
                        Rec.Get('EX');
                        Rec.Init();
                    end;
                10:
                    begin
                        Rec.Get('EX');
                        if Rec.Get('ZZ') then;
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
        Log: Codeunit "LT XNAE Log";
        Setup: Codeunit "LT XNAE Setup";
        Other: Record "LT XNAE Row";
    begin
        Log.Read('TM', Rec, xRec);
        if Setup.Place() = 8 then begin
            case Setup.Reader() of
                0:
                    begin
                        Rec.Get('EX');
                    end;
                1:
                    begin
                        if Rec.Get('ZZ') then;
                    end;
                2:
                    begin
                        Rec.Find('-');
                    end;
                3:
                    begin
                        if Rec.Find('=') then;
                    end;
                4:
                    begin
                        Other.Get('EX');
                        Rec.TransferFields(Other);
                    end;
                5:
                    begin
                        Rec.Init();
                    end;
                6:
                    begin
                        Rec.Init();
                        Rec.K := 'EX';
                    end;
                7:
                    begin
                        Rec.K := 'EX';
                    end;
                8:
                    begin
                        Rec.Get('EX');
                        Rec.K := 'NEW';
                    end;
                9:
                    begin
                        Rec.Get('EX');
                        Rec.Init();
                    end;
                10:
                    begin
                        Rec.Get('EX');
                        if Rec.Get('ZZ') then;
                    end;
            end;
            Rec.Val := 'mod';
        end;
    end;

    procedure ReadX(Tag: Text)
    var
        Log: Codeunit "LT XNAE Log";
    begin
        Log.Read('P' + Tag, Rec, xRec);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnInsertCheck(var Row: Record "LT XNAE Row"; xRow: Record "LT XNAE Row")
    begin
    end;

}

tableextension 79775 "LT XNAE Row Ext" extends "LT XNAE Row"
{
    trigger OnBeforeInsert()
    var
        Log: Codeunit "LT XNAE Log";
        Setup: Codeunit "LT XNAE Setup";
        Other: Record "LT XNAE Row";
    begin
        if Setup.Place() = 2 then begin
            case Setup.Reader() of
                0:
                    begin
                        Rec.Get('EX');
                    end;
                1:
                    begin
                        if Rec.Get('ZZ') then;
                    end;
                2:
                    begin
                        Rec.Find('-');
                    end;
                3:
                    begin
                        if Rec.Find('=') then;
                    end;
                4:
                    begin
                        Other.Get('EX');
                        Rec.TransferFields(Other);
                    end;
                5:
                    begin
                        Rec.Init();
                    end;
                6:
                    begin
                        Rec.Init();
                        Rec.K := 'EX';
                    end;
                7:
                    begin
                        Rec.K := 'EX';
                    end;
                8:
                    begin
                        Rec.Get('EX');
                        Rec.K := 'NEW';
                    end;
                9:
                    begin
                        Rec.Get('EX');
                        Rec.Init();
                    end;
                10:
                    begin
                        Rec.Get('EX');
                        if Rec.Get('ZZ') then;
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
        Log: Codeunit "LT XNAE Log";
        Setup: Codeunit "LT XNAE Setup";
        Other: Record "LT XNAE Row";
    begin
        if Setup.Place() = 5 then begin
            case Setup.Reader() of
                0:
                    begin
                        Rec.Get('EX');
                    end;
                1:
                    begin
                        if Rec.Get('ZZ') then;
                    end;
                2:
                    begin
                        Rec.Find('-');
                    end;
                3:
                    begin
                        if Rec.Find('=') then;
                    end;
                4:
                    begin
                        Other.Get('EX');
                        Rec.TransferFields(Other);
                    end;
                5:
                    begin
                        Rec.Init();
                    end;
                6:
                    begin
                        Rec.Init();
                        Rec.K := 'EX';
                    end;
                7:
                    begin
                        Rec.K := 'EX';
                    end;
                8:
                    begin
                        Rec.Get('EX');
                        Rec.K := 'NEW';
                    end;
                9:
                    begin
                        Rec.Get('EX');
                        Rec.Init();
                    end;
                10:
                    begin
                        Rec.Get('EX');
                        if Rec.Get('ZZ') then;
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
        Log: Codeunit "LT XNAE Log";
        Setup: Codeunit "LT XNAE Setup";
        Other: Record "LT XNAE Row";
    begin
        if Setup.Place() = 6 then begin
            case Setup.Reader() of
                0:
                    begin
                        Rec.Get('EX');
                    end;
                1:
                    begin
                        if Rec.Get('ZZ') then;
                    end;
                2:
                    begin
                        Rec.Find('-');
                    end;
                3:
                    begin
                        if Rec.Find('=') then;
                    end;
                4:
                    begin
                        Other.Get('EX');
                        Rec.TransferFields(Other);
                    end;
                5:
                    begin
                        Rec.Init();
                    end;
                6:
                    begin
                        Rec.Init();
                        Rec.K := 'EX';
                    end;
                7:
                    begin
                        Rec.K := 'EX';
                    end;
                8:
                    begin
                        Rec.Get('EX');
                        Rec.K := 'NEW';
                    end;
                9:
                    begin
                        Rec.Get('EX');
                        Rec.Init();
                    end;
                10:
                    begin
                        Rec.Get('EX');
                        if Rec.Get('ZZ') then;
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

codeunit 79776 "LT XNAE Log"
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

    procedure Read(Tag: Text; R: Record "LT XNAE Row"; X: Record "LT XNAE Row")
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

codeunit 79777 "LT XNAE Setup"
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

codeunit 79778 "LT XNAE Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"LT XNAE Row", 'OnBeforeInsertEvent', '', false, false)]
    local procedure OnBeforeInsertEvent(var Rec: Record "LT XNAE Row"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XNAE Log";
        Setup: Codeunit "LT XNAE Setup";
        Other: Record "LT XNAE Row";
    begin
        if Setup.Place() = 1 then begin
            case Setup.Reader() of
                0:
                    begin
                        Rec.Get('EX');
                    end;
                1:
                    begin
                        if Rec.Get('ZZ') then;
                    end;
                2:
                    begin
                        Rec.Find('-');
                    end;
                3:
                    begin
                        if Rec.Find('=') then;
                    end;
                4:
                    begin
                        Other.Get('EX');
                        Rec.TransferFields(Other);
                    end;
                5:
                    begin
                        Rec.Init();
                    end;
                6:
                    begin
                        Rec.Init();
                        Rec.K := 'EX';
                    end;
                7:
                    begin
                        Rec.K := 'EX';
                    end;
                8:
                    begin
                        Rec.Get('EX');
                        Rec.K := 'NEW';
                    end;
                9:
                    begin
                        Rec.Get('EX');
                        Rec.Init();
                    end;
                10:
                    begin
                        Rec.Get('EX');
                        if Rec.Get('ZZ') then;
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

    [EventSubscriber(ObjectType::Table, Database::"LT XNAE Row", 'OnAfterInsertEvent', '', false, false)]
    local procedure OnAfterInsertEvent(var Rec: Record "LT XNAE Row"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XNAE Log";
        Setup: Codeunit "LT XNAE Setup";
        Other: Record "LT XNAE Row";
    begin
        if Setup.Place() = 7 then begin
            case Setup.Reader() of
                0:
                    begin
                        Rec.Get('EX');
                    end;
                1:
                    begin
                        if Rec.Get('ZZ') then;
                    end;
                2:
                    begin
                        Rec.Find('-');
                    end;
                3:
                    begin
                        if Rec.Find('=') then;
                    end;
                4:
                    begin
                        Other.Get('EX');
                        Rec.TransferFields(Other);
                    end;
                5:
                    begin
                        Rec.Init();
                    end;
                6:
                    begin
                        Rec.Init();
                        Rec.K := 'EX';
                    end;
                7:
                    begin
                        Rec.K := 'EX';
                    end;
                8:
                    begin
                        Rec.Get('EX');
                        Rec.K := 'NEW';
                    end;
                9:
                    begin
                        Rec.Get('EX');
                        Rec.Init();
                    end;
                10:
                    begin
                        Rec.Get('EX');
                        if Rec.Get('ZZ') then;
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

    [EventSubscriber(ObjectType::Table, Database::"LT XNAE Row", 'OnInsertCheck', '', false, false)]
    local procedure OnInsertCheck(var Row: Record "LT XNAE Row"; xRow: Record "LT XNAE Row")
    var
        Log: Codeunit "LT XNAE Log";
        Setup: Codeunit "LT XNAE Setup";
        Other: Record "LT XNAE Row";
    begin
        if Setup.Place() = 4 then begin
            case Setup.Reader() of
                0:
                    begin
                        Row.Get('EX');
                    end;
                1:
                    begin
                        if Row.Get('ZZ') then;
                    end;
                2:
                    begin
                        Row.Find('-');
                    end;
                3:
                    begin
                        if Row.Find('=') then;
                    end;
                4:
                    begin
                        Other.Get('EX');
                        Row.TransferFields(Other);
                    end;
                5:
                    begin
                        Row.Init();
                    end;
                6:
                    begin
                        Row.Init();
                        Row.K := 'EX';
                    end;
                7:
                    begin
                        Row.K := 'EX';
                    end;
                8:
                    begin
                        Row.Get('EX');
                        Row.K := 'NEW';
                    end;
                9:
                    begin
                        Row.Get('EX');
                        Row.Init();
                    end;
                10:
                    begin
                        Row.Get('EX');
                        if Row.Get('ZZ') then;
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
