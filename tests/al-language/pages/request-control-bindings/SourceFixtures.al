enum 62220 "LT PQ Enum"
{
    Extensible = false;
    value(0; Alpha) { }
    value(5; Beta) { }
    value(9; Gamma) { }
}

table 62220 "LT PQ Rec"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Integer) { }
        field(2; "Cd"; Code[10]) { }
        field(3; "Nu"; Integer) { }
        field(4; "En"; Enum "LT PQ Enum") { }
        field(5; "Da"; Date) { }
        field(6; "Bo"; Boolean) { }
        field(7; "Ti"; Time) { }
        field(8; Out; Blob) { }
    }

    keys { key(PK; K) { Clustered = true; } }
}

table 62221 "LT PQ Rel"
{
    DataClassification = SystemMetadata;

    fields { field(1; K; Code[10]) { } }
    keys { key(PK; K) { Clustered = true; } }
}

table 62222 "LT PQ Codes"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Integer) { }
        field(2; Plain; Code[10]) { }
        field(3; Editable; Code[10]) { }
        field(4; Modified; Code[10]) { }
    }

    keys { key(PK; K) { Clustered = true; } }
}

table 62223 "LT PQ Prop"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Integer) { }
        field(2; Oc; Option) { OptionMembers = Alpha,Beta,Gamma; OptionCaption = 'Uno,Dos,Tres'; }
        field(3; Mm; Integer) { MinValue = 5; MaxValue = 10; }
        field(4; D0; Decimal) { DecimalPlaces = 0 : 0; }
        field(5; D3; Decimal) { DecimalPlaces = 3 : 3; }
        field(6; Bz; Integer) { BlankZero = true; }
        field(7; Nb; Code[10]) { NotBlank = true; }
        field(8; Tr; Code[10]) { TableRelation = "LT PQ Rel".K; }
        field(9; Iv; Integer) { InitValue = 42; }
        field(10; Ff; Integer) { FieldClass = FlowField; CalcFormula = count("LT PQ Rel"); }
        field(11; Cp; Integer) { Caption = 'My Field Cap'; }
        field(12; Oc2; Option) { OptionMembers = Alpha,Beta,Gamma; }
    }

    keys { key(PK; K) { Clustered = true; } }
}

// the log of "LT PQ Source Tests" only
codeunit 62220 "LT PQ Log"
{
    SingleInstance = true;

    var
        T: Text;
        W: Integer;
        M: Integer;

    procedure Reset(Which: Integer; Mode: Integer)
    begin
        T := '';
        W := Which;
        M := Mode;
    end;

    procedure Restart()
    begin
        T := '';
        M := 0;
    end;

    procedure Which(): Integer
    begin
        exit(W);
    end;

    procedure Mode(): Integer
    begin
        exit(M);
    end;

    procedure Add(Part: Text)
    begin
        T += Part + '|';
    end;

    // after `asserterror begin <step>; Error('ok'); end`
    procedure Err(Step: Text)
    var
        E: Text;
    begin
        E := GetLastErrorText();
        if E = 'ok' then
            Add(Step + ' ok')
        else
            if StrPos(E, 'AssertEquals for Field') > 0 then
                Add(Step + ' NE ' + CopyStr(E, StrPos(E, 'Expected')))
            else
                Add(Step + ' ERR [' + GetLastErrorCode() + '] ' + E);
    end;

    procedure Get(): Text
    begin
        exit(T);
    end;

    // the first part that starts with Prefix
    procedure Line(Prefix: Text): Text
    var
        Part: Text;
    begin
        foreach Part in T.Split('|') do
            if Part.StartsWith(Prefix) then
                exit(Part);
    end;
}
