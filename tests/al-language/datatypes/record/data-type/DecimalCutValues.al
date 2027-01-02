// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: own objects 74900-74932 (shared by the DecimalCut*.al files)
// local object: every reader and writer cell needs a table with a Decimal in the whole primary key, in no key and in the first field of a
//   two-field key; ids and names were free on master and on the open pull requests.
// Values: L = 0.0000000000123456789199999999 (28 decimals), E = its first 20 decimals, D = differs from both only after the 20th.
// Rows: Id 1 = 0.000000000001 (Amt 1), Id 2 = written from L (Amt 10), Id 3 = 0.5 (Amt 100). A row list is the Ids in read order.
// Each reader cell records five results: =L, =E, =D, >=L, <L.
// Probe: measured on local BC 28.5 and 29.0 (standalone app, identical results).
// BC versions: 27+

table 74901 "DKV Single"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Dc; Decimal) { }
        field(2; Id; Integer) { }
        field(3; Amt; Decimal) { }
        field(4; Nk; Decimal) { }
        field(5; Flag; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("DKV Other" where(Id = field(Id)));
        }
    }
    keys { key(PK; Dc) { Clustered = true; } }
}

table 74902 "DKV Pair"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Dc; Decimal) { }
        field(2; Id; Integer) { }
        field(3; Amt; Decimal) { }
        field(5; Flag; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("DKV Other" where(Id = field(Id)));
        }
    }
    keys { key(PK; Dc, Id) { Clustered = true; } }
}

table 74903 "DKV Other"
{
    DataClassification = SystemMetadata;

    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

table 74912 "DKV Blob"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Data; Blob) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

codeunit 74900 "DKV Values"
{
    procedure Parse(T: Text) D: Decimal
    begin
        Evaluate(D, T, 9);
    end;

    procedure LongText(): Text
    begin
        exit('0.0000000000123456789199999999');
    end;

    procedure L(): Decimal
    begin
        exit(0.0000000000123456789199999999);
    end;

    procedure E(): Decimal
    begin
        exit(0.00000000001234567891);
    end;

    procedure D(): Decimal
    begin
        exit(0.000000000012345678910001);
    end;

    procedure L2(): Decimal
    begin
        exit(0.0000000000223456789199999999);
    end;

    procedure E2(): Decimal
    begin
        exit(0.00000000002234567891);
    end;

    procedure Kind(V: Decimal): Text
    begin
        if V = L() then
            exit('long');
        if V = E() then
            exit('cut');
        if V = D() then
            exit('diff');
        if V = L2() then
            exit('long2');
        if V = E2() then
            exit('cut2');
        exit(Format(V, 0, 9));
    end;

    procedure FilterName(F: Integer): Text
    begin
        case F of
            1:
                exit('eqL');
            2:
                exit('eqE');
            3:
                exit('eqD');
            4:
                exit('geL');
            5:
                exit('ltL');
        end;
    end;

    procedure FilterText(F: Integer): Text
    begin
        case F of
            1:
                exit(LongText());
            2:
                exit('0.00000000001234567891');
            3:
                exit('0.000000000012345678910001');
            4:
                exit('>=' + LongText());
            5:
                exit('<' + LongText());
        end;
    end;

    procedure Seed()
    var
        Single: Record "DKV Single";
        Pair: Record "DKV Pair";
        Other: Record "DKV Other";
        I: Integer;
        V: Decimal;
    begin
        Single.DeleteAll();
        Pair.DeleteAll();
        Other.DeleteAll();
        for I := 1 to 3 do begin
            case I of
                1:
                    V := 0.000000000001;
                2:
                    V := L();
                3:
                    V := Parse('0.5');
            end;
            Single.Init();
            Single.Dc := V;
            Single.Nk := V;
            Single.Id := I;
            Single.Amt := 1;
            if I = 2 then
                Single.Amt := 10;
            if I = 3 then
                Single.Amt := 100;
            Single.Insert();
            Pair.Init();
            Pair.Dc := V;
            Pair.Id := I;
            Pair.Amt := Single.Amt;
            Pair.Insert();
            Other.Id := I;
            Other.Insert();
        end;
    end;

    // Column PK filters the primary key field, any other column value the field in no key.
    procedure ApplySingle(var R: Record "DKV Single"; Column: Text; F: Integer)
    begin
        if Column = 'PK' then
            case F of
                1:
                    R.SetRange(Dc, L());
                2:
                    R.SetRange(Dc, E());
                3:
                    R.SetRange(Dc, D());
                4:
                    R.SetFilter(Dc, '>=%1', L());
                5:
                    R.SetFilter(Dc, '<%1', L());
            end
        else
            case F of
                1:
                    R.SetRange(Nk, L());
                2:
                    R.SetRange(Nk, E());
                3:
                    R.SetRange(Nk, D());
                4:
                    R.SetFilter(Nk, '>=%1', L());
                5:
                    R.SetFilter(Nk, '<%1', L());
            end;
    end;

    procedure ApplyPair(var R: Record "DKV Pair"; F: Integer)
    begin
        case F of
            1:
                R.SetRange(Dc, L());
            2:
                R.SetRange(Dc, E());
            3:
                R.SetRange(Dc, D());
            4:
                R.SetFilter(Dc, '>=%1', L());
            5:
                R.SetFilter(Dc, '<%1', L());
        end;
    end;

    procedure IdsSingle(var R: Record "DKV Single") S: Text
    begin
        if R.FindSet() then
            repeat
                S += Format(R.Id);
            until R.Next() = 0;
    end;

    procedure IdsPair(var R: Record "DKV Pair") S: Text
    begin
        if R.FindSet() then
            repeat
                S += Format(R.Id);
            until R.Next() = 0;
    end;
}
