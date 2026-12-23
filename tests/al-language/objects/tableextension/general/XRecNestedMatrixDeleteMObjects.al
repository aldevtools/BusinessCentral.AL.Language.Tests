table 77007 "LT XN5MD Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; K; Code[20]) { }
        field(2; Val; Text[30])
        {
            trigger OnValidate()
            var
                Log: Codeunit "LT XN5MD Log";
            begin
                Log.Read('V', Rec, xRec);
            end;
        }
        field(3; Qty; Integer) { }
    }
    keys { key(PK; K) { Clustered = true; } }

    trigger OnModify()
    var
        Log: Codeunit "LT XN5MD Log";
    begin
        Log.Read('TM', Rec, xRec);
    end;

    procedure ReadX(Tag: Text)
    var
        Log: Codeunit "LT XN5MD Log";
    begin
        Log.Read('P' + Tag, Rec, xRec);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnDeleteCheck(var Row: Record "LT XN5MD Row"; xRow: Record "LT XN5MD Row")
    begin
    end;

    trigger OnDelete()
    begin
        OnDeleteCheck(Rec, xRec);
    end;
}

codeunit 77008 "LT XN5MD Log"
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

    procedure Read(Tag: Text; R: Record "LT XN5MD Row"; X: Record "LT XN5MD Row")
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

codeunit 77009 "LT XN5MD Setup"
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

codeunit 77010 "LT XN5MD Subs"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Table, Database::"LT XN5MD Row", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure OnBeforeDeleteEvent(var Rec: Record "LT XN5MD Row"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XN5MD Log";
        Setup: Codeunit "LT XN5MD Setup";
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

    [EventSubscriber(ObjectType::Table, Database::"LT XN5MD Row", 'OnAfterDeleteEvent', '', false, false)]
    local procedure OnAfterDeleteEvent(var Rec: Record "LT XN5MD Row"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XN5MD Log";
        Setup: Codeunit "LT XN5MD Setup";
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

    [EventSubscriber(ObjectType::Table, Database::"LT XN5MD Row", 'OnDeleteCheck', '', false, false)]
    local procedure OnDeleteCheck(var Row: Record "LT XN5MD Row"; xRow: Record "LT XN5MD Row")
    var
        Log: Codeunit "LT XN5MD Log";
        Setup: Codeunit "LT XN5MD Setup";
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
