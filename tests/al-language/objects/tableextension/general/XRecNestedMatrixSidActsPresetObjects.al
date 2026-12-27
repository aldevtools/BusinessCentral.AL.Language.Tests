table 79716 "LT XN7I Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; K; Code[20]) { }
        field(2; Val; Text[30])
        {
            trigger OnValidate()
            var
                Log: Codeunit "LT XN7I Log";
            begin
                Log.Read('V', Rec, xRec);
            end;
        }
        field(3; Qty; Integer) { }
        field(4; Cnt; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT XN7I Row");
        }
    }
    keys { key(PK; K) { Clustered = true; } }

    trigger OnInsert()
    var
        Log: Codeunit "LT XN7I Log";
        Setup: Codeunit "LT XN7I Setup";
        Other: Record "LT XN7I Row";
    begin
        if Setup.Place() = 3 then begin
            case Setup.Reader() of
                0:
                    begin
                    end;
                1:
                    begin
                        if Rec.Get('FIRST') then;
                        if Rec.Get('OUT') then;
                    end;
                2:
                    begin
                        Rec.Get('EX');
                    end;
                3:
                    begin
                        if Rec.Get('FIRST') then;
                        if Rec.Get('OUT') then;
                        Rec.K := 'NEW';
                    end;
                4:
                    begin
                        Rec.Get('EX');
                        Rec.K := 'NEW';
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
        Log: Codeunit "LT XN7I Log";
        Setup: Codeunit "LT XN7I Setup";
        Other: Record "LT XN7I Row";
    begin
        Log.Read('TM', Rec, xRec);
        if Setup.Place() = 8 then begin
            case Setup.Reader() of
                0:
                    begin
                    end;
                1:
                    begin
                        if Rec.Get('FIRST') then;
                        if Rec.Get('OUT') then;
                    end;
                2:
                    begin
                        Rec.Get('EX');
                    end;
                3:
                    begin
                        if Rec.Get('FIRST') then;
                        if Rec.Get('OUT') then;
                        Rec.K := 'NEW';
                    end;
                4:
                    begin
                        Rec.Get('EX');
                        Rec.K := 'NEW';
                    end;
            end;
            Rec.Val := 'mod';
        end;
    end;

    procedure ReadX(Tag: Text)
    var
        Log: Codeunit "LT XN7I Log";
    begin
        Log.Read('P' + Tag, Rec, xRec);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnInsertCheck(var Row: Record "LT XN7I Row"; xRow: Record "LT XN7I Row")
    begin
    end;

}

codeunit 79717 "LT XN7I Log"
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

    procedure Read(Tag: Text; R: Record "LT XN7I Row"; X: Record "LT XN7I Row")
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

codeunit 79718 "LT XN7I Setup"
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

codeunit 79719 "LT XN7I Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"LT XN7I Row", 'OnBeforeInsertEvent', '', false, false)]
    local procedure OnBeforeInsertEvent(var Rec: Record "LT XN7I Row"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XN7I Log";
        Setup: Codeunit "LT XN7I Setup";
        Other: Record "LT XN7I Row";
    begin
        if Setup.Place() = 1 then begin
            case Setup.Reader() of
                0:
                    begin
                    end;
                1:
                    begin
                        if Rec.Get('FIRST') then;
                        if Rec.Get('OUT') then;
                    end;
                2:
                    begin
                        Rec.Get('EX');
                    end;
                3:
                    begin
                        if Rec.Get('FIRST') then;
                        if Rec.Get('OUT') then;
                        Rec.K := 'NEW';
                    end;
                4:
                    begin
                        Rec.Get('EX');
                        Rec.K := 'NEW';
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

    [EventSubscriber(ObjectType::Table, Database::"LT XN7I Row", 'OnAfterInsertEvent', '', false, false)]
    local procedure OnAfterInsertEvent(var Rec: Record "LT XN7I Row"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XN7I Log";
        Setup: Codeunit "LT XN7I Setup";
        Other: Record "LT XN7I Row";
    begin
        if Setup.Place() = 7 then begin
            case Setup.Reader() of
                0:
                    begin
                    end;
                1:
                    begin
                        if Rec.Get('FIRST') then;
                        if Rec.Get('OUT') then;
                    end;
                2:
                    begin
                        Rec.Get('EX');
                    end;
                3:
                    begin
                        if Rec.Get('FIRST') then;
                        if Rec.Get('OUT') then;
                        Rec.K := 'NEW';
                    end;
                4:
                    begin
                        Rec.Get('EX');
                        Rec.K := 'NEW';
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

    [EventSubscriber(ObjectType::Table, Database::"LT XN7I Row", 'OnInsertCheck', '', false, false)]
    local procedure OnInsertCheck(var Row: Record "LT XN7I Row"; xRow: Record "LT XN7I Row")
    var
        Log: Codeunit "LT XN7I Log";
        Setup: Codeunit "LT XN7I Setup";
        Other: Record "LT XN7I Row";
    begin
        if Setup.Place() = 4 then begin
            case Setup.Reader() of
                0:
                    begin
                    end;
                1:
                    begin
                        if Row.Get('FIRST') then;
                        if Row.Get('OUT') then;
                    end;
                2:
                    begin
                        Row.Get('EX');
                    end;
                3:
                    begin
                        if Row.Get('FIRST') then;
                        if Row.Get('OUT') then;
                        Row.K := 'NEW';
                    end;
                4:
                    begin
                        Row.Get('EX');
                        Row.K := 'NEW';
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
