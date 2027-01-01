// Fixtures of "REC G1D Writers Set". Own tables: a filter in group 1 stays on the table for the session.
// The table names are part of the expected texts (a RecordId filter prints its table name).
table 84610 "R3 Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Cd; Code[10]) { }
        field(4; Opt; Option) { OptionMembers = A,B; }
        field(5; Gu; Guid) { }
        field(6; Dur; Duration) { }
        field(7; Big; BigInteger) { }
        field(8; Tm; Time) { }
        field(9; Dec; Decimal) { }
        field(10; DTm; DateTime) { }
        field(11; Grp; Code[10]) { }
        field(12; DF; DateFormula) { }
        field(13; RId; RecordId) { }
        field(14; Txt; Text[30]) { }
        field(20; FSum; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = sum("R3 Child".Amt where(P = field(Cd)));
        }
        field(21; FCnt; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("R3 Child" where(P = field(Cd)));
        }
        field(22; FMin; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = min("R3 Child".Amt where(P = field(Cd)));
        }
        field(23; FMax; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = max("R3 Child".Amt where(P = field(Cd)));
        }
        field(24; FAvg; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = average("R3 Child".Amt where(P = field(Cd)));
        }
        field(25; FOwn; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("R3 Row" where(Grp = field(Grp)));
        }
        field(30; Bl; Blob) { }
    }
    keys { key(PK; Id) { } }
}

table 84611 "R3 Child"
{
    fields
    {
        field(1; P; Code[10]) { }
        field(2; N; Integer) { }
        field(3; Amt; Integer) { }
    }
    keys { key(PK; P, N) { } }
}

codeunit 84600 "G1DLog"
{
    SingleInstance = true;

    var
        T: Text;
        M: Text;
        Done: Boolean;

    procedure Reset()
    begin
        T := '';
        M := '';
        Done := false;
    end;

    procedure Add(S: Text)
    begin
        T += S;
    end;

    procedure Get(): Text
    begin
        exit(T);
    end;

    procedure SetMode(S: Text)
    begin
        M := S;
    end;

    procedure Mode(): Text
    begin
        exit(M);
    end;

    procedure Once(): Boolean
    begin
        if Done then
            exit(false);
        Done := true;
        exit(true);
    end;
}

xmlport 84600 "G1DPort"
{
    Direction = Export;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "R3 Row")
            {
                fieldelement(Id; Row.Id) { }

                trigger OnAfterGetRecord()
                var
                    Log: Codeunit "G1DLog";
                    Cell: Codeunit "G1DCell";
                begin
                    if Log.Once() then
                        Cell.InExport(Log.Mode());
                end;
            }
        }
    }
}
