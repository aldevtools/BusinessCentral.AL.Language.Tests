// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160, support app), DecimalCutValues.al
// Probe: values, rows and versions are in the header of DecimalCutValues.al.
// Facts:
// - TableRelation: Validate with L, E and D succeeds against the stored row, and the field keeps the value given.
// - CalcFormula count with a literal filter, FieldRef.CalcSum, CountApprox and Truncate compare the cut value.
// - Count and IsEmpty with a FlowField filter or MarkedOnly beside the value filter compare the cut value; FindSet fetches no row for an
//   equality filter with more than 20 decimals on the whole primary key.
// BC versions: 27+

table 74920 "DKV Relation"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; ToPk; Decimal) { TableRelation = "DKV Single".Dc; }
        field(3; ToPart; Decimal) { TableRelation = "DKV Pair".Dc; }
        field(4; ToNoKey; Decimal) { TableRelation = "DKV Single".Nk; }
        field(11; PkEqL; Integer) { FieldClass = FlowField; CalcFormula = count("DKV Single" where(Dc = const(0.0000000000123456789199999999))); }
        field(12; PkEqE; Integer) { FieldClass = FlowField; CalcFormula = count("DKV Single" where(Dc = const(0.00000000001234567891))); }
        field(13; PkEqD; Integer) { FieldClass = FlowField; CalcFormula = count("DKV Single" where(Dc = const(0.000000000012345678910001))); }
        field(14; PkGeL; Integer) { FieldClass = FlowField; CalcFormula = count("DKV Single" where(Dc = filter(>= 0.0000000000123456789199999999))); }
        field(15; PkLtL; Integer) { FieldClass = FlowField; CalcFormula = count("DKV Single" where(Dc = filter(< 0.0000000000123456789199999999))); }
        field(21; NkEqL; Integer) { FieldClass = FlowField; CalcFormula = count("DKV Single" where(Nk = const(0.0000000000123456789199999999))); }
        field(22; NkEqE; Integer) { FieldClass = FlowField; CalcFormula = count("DKV Single" where(Nk = const(0.00000000001234567891))); }
        field(23; NkEqD; Integer) { FieldClass = FlowField; CalcFormula = count("DKV Single" where(Nk = const(0.000000000012345678910001))); }
        field(24; NkGeL; Integer) { FieldClass = FlowField; CalcFormula = count("DKV Single" where(Nk = filter(>= 0.0000000000123456789199999999))); }
        field(25; NkLtL; Integer) { FieldClass = FlowField; CalcFormula = count("DKV Single" where(Nk = filter(< 0.0000000000123456789199999999))); }
        field(31; PartEqL; Integer) { FieldClass = FlowField; CalcFormula = count("DKV Pair" where(Dc = const(0.0000000000123456789199999999))); }
        field(32; PartEqE; Integer) { FieldClass = FlowField; CalcFormula = count("DKV Pair" where(Dc = const(0.00000000001234567891))); }
        field(33; PartEqD; Integer) { FieldClass = FlowField; CalcFormula = count("DKV Pair" where(Dc = const(0.000000000012345678910001))); }
        field(34; PartGeL; Integer) { FieldClass = FlowField; CalcFormula = count("DKV Pair" where(Dc = filter(>= 0.0000000000123456789199999999))); }
        field(35; PartLtL; Integer) { FieldClass = FlowField; CalcFormula = count("DKV Pair" where(Dc = filter(< 0.0000000000123456789199999999))); }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

codeunit 74921 "DKV Truncate State"
{
    SingleInstance = true;

    var
        Column: Text;
        F: Integer;

    procedure Start(NewColumn: Text; NewF: Integer)
    begin
        Column := NewColumn;
        F := NewF;
    end;

    procedure ColumnName(): Text
    begin
        exit(Column);
    end;

    procedure FilterNo(): Integer
    begin
        exit(F);
    end;
}

codeunit 74913 "DKV Truncate Run"
{
    trigger OnRun()
    var
        State: Codeunit "DKV Truncate State";
        V: Codeunit "DKV Values";
        Single: Record "DKV Single";
        Pair: Record "DKV Pair";
    begin
        if State.ColumnName() = 'PART' then begin
            V.ApplyPair(Pair, State.FilterNo());
            Pair.Truncate();
        end else begin
            V.ApplySingle(Single, State.ColumnName(), State.FilterNo());
            Single.Truncate();
        end;
    end;
}

codeunit 74923 "DKV Set Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        V: Codeunit "DKV Values";

    [TryFunction]
    local procedure TryValidate(Column: Text; Value: Decimal; var Got: Decimal)
    var
        Relation: Record "DKV Relation";
    begin
        case Column of
            'PK':
                begin
                    Relation.Validate(ToPk, Value);
                    Got := Relation.ToPk;
                end;
            'PART':
                begin
                    Relation.Validate(ToPart, Value);
                    Got := Relation.ToPart;
                end;
            'NK':
                begin
                    Relation.Validate(ToNoKey, Value);
                    Got := Relation.ToNoKey;
                end;
        end;
    end;

    local procedure Relations(Column: Text)
    var
        Value: Decimal;
        Got: Decimal;
        I: Integer;
    begin
        V.Seed();
        for I := 1 to 3 do begin
            case I of
                1:
                    Value := V.L();
                2:
                    Value := V.E();
                3:
                    Value := V.D();
            end;
            if TryValidate(Column, Value, Got) then
                Observer.Observe(V.FilterName(I), 'ok:' + V.Kind(Got))
            else
                Observer.Observe(V.FilterName(I), GetLastErrorText());
        end;
        Observer.Expect('eqL', 'ok:long');
        Observer.Expect('eqE', 'ok:cut');
        Observer.Expect('eqD', 'ok:diff');
    end;

    // What one reader gives for filter F: CalcSum, CountApprox, a FlowField filter or MarkedOnly.
    local procedure One(Reader: Text; Column: Text; F: Integer): Text
    var
        Single: Record "DKV Single";
        Pair: Record "DKV Pair";
        Ref: RecordRef;
        Amt: FieldRef;
    begin
        if Reader = 'marked' then begin
            if Single.FindSet() then
                repeat
                    Single.Mark(true);
                until Single.Next() = 0;
            Single.MarkedOnly(true);
            if Pair.FindSet() then
                repeat
                    Pair.Mark(true);
                until Pair.Next() = 0;
            Pair.MarkedOnly(true);
        end;
        if Column = 'PART' then
            V.ApplyPair(Pair, F)
        else
            V.ApplySingle(Single, Column, F);
        case Reader of
            'calcsum':
                begin
                    if Column = 'PART' then
                        Ref.GetTable(Pair)
                    else
                        Ref.GetTable(Single);
                    Amt := Ref.Field(3);
                    Amt.CalcSum();
                    exit(Format(Amt.Value()));
                end;
            'countapprox':
                if Column = 'PART' then
                    exit(Format(Pair.CountApprox()))
                else
                    exit(Format(Single.CountApprox()));
            'flowfilter', 'marked':
                if Column = 'PART' then begin
                    if Reader = 'flowfilter' then
                        Pair.SetRange(Flag, true);
                    exit(Format(Pair.Count()) + '/' + Format(Pair.IsEmpty(), 0, 9) + '/' + V.IdsPair(Pair));
                end else begin
                    if Reader = 'flowfilter' then
                        Single.SetRange(Flag, true);
                    exit(Format(Single.Count()) + '/' + Format(Single.IsEmpty(), 0, 9) + '/' + V.IdsSingle(Single));
                end;
        end;
    end;

    local procedure All(Reader: Text; Column: Text)
    var
        F: Integer;
    begin
        V.Seed();
        for F := 1 to 5 do
            Observer.Observe(V.FilterName(F), One(Reader, Column, F));
        case Reader of
            'calcsum':
                ExpectRows('10', '10', '10', '110', '1');
            'countapprox':
                ExpectRows('1', '1', '1', '2', '1');
            'flowfilter', 'marked':
                // Count / IsEmpty / rows that FindSet reads.
                if Column = 'PK' then
                    ExpectRows('1/false/', '1/false/2', '1/false/', '2/false/23', '1/false/1')
                else
                    ExpectRows('1/false/2', '1/false/2', '1/false/2', '2/false/23', '1/false/1');
        end;
    end;

    local procedure ExpectRows(EqL: Text; EqE: Text; EqD: Text; GeL: Text; LtL: Text)
    begin
        Observer.Expect('eqL', EqL);
        Observer.Expect('eqE', EqE);
        Observer.Expect('eqD', EqD);
        Observer.Expect('geL', GeL);
        Observer.Expect('ltL', LtL);
    end;

    local procedure Truncates(Column: Text)
    var
        Single: Record "DKV Single";
        Pair: Record "DKV Pair";
        State: Codeunit "DKV Truncate State";
        F: Integer;
    begin
        for F := 1 to 5 do begin
            V.Seed();
            Commit();
            State.Start(Column, F);
            if not Codeunit.Run(Codeunit::"DKV Truncate Run") then
                Observer.Observe(V.FilterName(F), GetLastErrorText())
            else begin
                Single.Reset();
                Pair.Reset();
                if Column = 'PART' then
                    Observer.Observe(V.FilterName(F), 'left ' + V.IdsPair(Pair))
                else
                    Observer.Observe(V.FilterName(F), 'left ' + V.IdsSingle(Single));
            end;
        end;
        ExpectRows('left 13', 'left 13', 'left 13', 'left 1', 'left 23');
    end;

    local procedure Formulas(E1: Integer; E2: Integer; E3: Integer; E4: Integer; E5: Integer)
    begin
        Observer.Observe('eqL', Format(E1));
        Observer.Observe('eqE', Format(E2));
        Observer.Observe('eqD', Format(E3));
        Observer.Observe('geL', Format(E4));
        Observer.Observe('ltL', Format(E5));
        ExpectRows('1', '1', '1', '2', '1');
    end;

    [Test]
    procedure TableRelation_ToWholePrimaryKey()
    begin
        Relations('PK');
        Observer.Verify();
    end;

    [Test]
    procedure TableRelation_ToFieldInNoKey()
    begin
        Relations('NK');
        Observer.Verify();
    end;

    [Test]
    procedure TableRelation_ToFirstOfTwoKeyFields()
    begin
        Relations('PART');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFormulaLiteral_WholePrimaryKey()
    var
        R: Record "DKV Relation";
    begin
        V.Seed();
        R.CalcFields(PkEqL, PkEqE, PkEqD, PkGeL, PkLtL);
        Formulas(R.PkEqL, R.PkEqE, R.PkEqD, R.PkGeL, R.PkLtL);
        Observer.Verify();
    end;

    [Test]
    procedure CalcFormulaLiteral_FieldInNoKey()
    var
        R: Record "DKV Relation";
    begin
        V.Seed();
        R.CalcFields(NkEqL, NkEqE, NkEqD, NkGeL, NkLtL);
        Formulas(R.NkEqL, R.NkEqE, R.NkEqD, R.NkGeL, R.NkLtL);
        Observer.Verify();
    end;

    [Test]
    procedure CalcFormulaLiteral_FirstOfTwoKeyFields()
    var
        R: Record "DKV Relation";
    begin
        V.Seed();
        R.CalcFields(PartEqL, PartEqE, PartEqD, PartGeL, PartLtL);
        Formulas(R.PartEqL, R.PartEqE, R.PartEqD, R.PartGeL, R.PartLtL);
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefCalcSum_WholePrimaryKey()
    begin
        All('calcsum', 'PK');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefCalcSum_FieldInNoKey()
    begin
        All('calcsum', 'NK');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefCalcSum_FirstOfTwoKeyFields()
    begin
        All('calcsum', 'PART');
        Observer.Verify();
    end;

    [Test]
    procedure CountApprox_WholePrimaryKey()
    begin
        All('countapprox', 'PK');
        Observer.Verify();
    end;

    [Test]
    procedure CountApprox_FieldInNoKey()
    begin
        All('countapprox', 'NK');
        Observer.Verify();
    end;

    [Test]
    procedure CountApprox_FirstOfTwoKeyFields()
    begin
        All('countapprox', 'PART');
        Observer.Verify();
    end;

    [Test]
    procedure Truncate_WholePrimaryKey()
    begin
        Truncates('PK');
        Observer.Verify();
    end;

    [Test]
    procedure Truncate_FieldInNoKey()
    begin
        Truncates('NK');
        Observer.Verify();
    end;

    [Test]
    procedure Truncate_FirstOfTwoKeyFields()
    begin
        Truncates('PART');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldFilter_WholePrimaryKey()
    begin
        All('flowfilter', 'PK');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldFilter_FieldInNoKey()
    begin
        All('flowfilter', 'NK');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldFilter_FirstOfTwoKeyFields()
    begin
        All('flowfilter', 'PART');
        Observer.Verify();
    end;

    [Test]
    procedure MarkedOnly_WholePrimaryKey()
    begin
        All('marked', 'PK');
        Observer.Verify();
    end;

    [Test]
    procedure MarkedOnly_FieldInNoKey()
    begin
        All('marked', 'NK');
        Observer.Verify();
    end;

    [Test]
    procedure MarkedOnly_FirstOfTwoKeyFields()
    begin
        All('marked', 'PART');
        Observer.Verify();
    end;
}
