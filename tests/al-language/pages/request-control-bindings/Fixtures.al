enum 62265 "LT RqM Enum"
{
    Extensible = false;
    value(0; Alpha) { }
    value(5; Beta) { }
    value(9; Gamma) { }
}

enum 62266 "LT RqM Cap"
{
    Extensible = false;
    value(0; One) { Caption = 'Uno'; }
    value(3; Two) { Caption = 'Dos'; }
    value(7; Three) { Caption = 'Tres'; }
}

table 62265 "LT RqM Setup"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tx; Text[50]) { }
        field(3; Cd; Code[20]) { }
        field(4; "In"; Integer) { }
        field(5; Bi; BigInteger) { }
        field(6; De; Decimal) { }
        field(7; Bo; Boolean) { }
        field(8; Da; Date) { }
        field(9; Ti; Time) { }
        field(10; Dt; DateTime) { }
        field(11; Du; Duration) { }
        field(12; Gu; Guid) { }
        field(13; Df; DateFormula) { }
        field(14; Op; Option) { OptionMembers = Alpha,Beta,Gamma; }
        field(15; En; Enum "LT RqM Enum") { }
        field(16; Vi; Integer)
        {
            trigger OnValidate()
            var
                L: Codeunit "LT RqM Log";
            begin
                L.Add('table ' + Format(Vi) + ' x ' + Format(xRec.Vi));
                "In" := Vi + 1;
            end;
        }
        field(17; Ve; Enum "LT RqM Cap") { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 62265 "LT RqM Log"
{
    SingleInstance = true;

    var
        T: Text;
        W: Integer;

    procedure Reset(NewWhich: Integer)
    begin
        T := '';
        W := NewWhich;
    end;

    procedure Which(): Integer
    begin
        exit(W);
    end;

    procedure Add(Part: Text)
    begin
        T += Part + '|';
    end;

    // after `asserterror begin <step>; Error('ok'); end`
    procedure Err(Step: Text)
    begin
        if GetLastErrorText() = 'ok' then
            Add(Step + ' ok')
        else
            Add(Step + ' [' + GetLastErrorCode() + '] ' + GetLastErrorText());
        ClearLastError();
    end;

    procedure Get(): Text
    begin
        exit(T);
    end;
}
