// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: local tables REC DecKeyOps Pk, Comp, Uq, Probe Observer (69160)
// Probe: written against BC 29.0, observed on BC 27.5, 28.5 and 29.0 (local observation).
// Decimal columns hold 20 decimal places. Insert, Modify and Get cut a longer Decimal key value to 20 places (RcAGetFind.al). This file measures the
// key operations that file does not: Delete(), Find with each search mode, and (DecimalKeyFilters.al) SetRange/SetFilter on a key field.
// Facts, equal on BC 27.5, 28.5 and 29.0 (Linux containers; see DecimalKeyFilters.al for the platform note). Value_Over20, Value_Exact20 and
// Value_Over20OtherTail partly repeat Record_Insert_HighScaleDecimal_TruncatesStoredValue of RcAGetFind.al (Insert and read of the same value); what is new
// here is the primary key table, Get() and Delete() of the same literal, and the matrix below.
// - Value_Matrix_Insert (first significant digit at place 4, 20-place value 0.00012345678901234567): the extra places 1, 4, 49, 499, 4999, 5, 50, 51, 6, 9, 91
//   and 891 store ...567; the extra places 99, 999 and 9999 store ...568. Get() and Delete() of the same literal find the row in every cell.
// - The matrix by position of the first significant digit and by extra places 49, 5, 50, 51, 99, 999 (each test inserts the value, compares the stored value
//   with the 20-place value Lo and with Lo + 1E-20 Hi, then Get() and Delete() of the same literal; every cell finds the row):
//   Value_Matrix_Place1 (0.12345678901234567890 and extra places): the stored value equals Lo and Hi in every cell.
//   Value_Matrix_Place19 (0.00000000000000000012), Value_Matrix_Place20 (0.00000000000000000001) and Value_Matrix_Zero (0): the stored value is Lo in every
//   cell, including 99 and 999; none of them stores Hi.
//   So the carry seen at place 4 with 99, 999 and 9999 is not seen at place 19, place 20 or at a zero base. The cells state no rule beyond these values.
// - Delete() and every Find mode (=, >, <, >=, <=) convert the key value the way Insert does: Delete of ...567891 removes the ...567 row; of a value
//   with 22 places that Insert stores as 0 it removes the 0 row. A Delete of a missing key returns false.
// BC versions: 27, 28, 29
// local object: the probe needs its own tables with a Decimal primary key, a composite primary key ending in a Decimal and a unique Decimal key.

table 64680 "REC DecKeyOps Pk"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Dc; Decimal) { }
        field(2; Info; Text[30]) { }
    }

    keys
    {
        key(PK; Dc) { Clustered = true; }
    }
}

table 64681 "REC DecKeyOps Comp"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Grp; Integer) { }
        field(2; Dc; Decimal) { }
        field(3; Info; Text[30]) { }
    }

    keys
    {
        key(PK; Grp, Dc) { Clustered = true; }
    }
}

table 64682 "REC DecKeyOps Uq"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Dc; Decimal) { }
        field(3; Info; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(UniqueDc; Dc) { Unique = true; }
    }
}

// Delete and Find on a Decimal primary key (alone and last in a composite key).
codeunit 64683 "REC DecKeyOps Delete Find"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure SeedPk()
    var
        R: Record "REC DecKeyOps Pk";
    begin
        R.DeleteAll();
        Clear(R);
        R.Dc := 0;
        R.Info := 'lo';
        R.Insert();
        Clear(R);
        R.Dc := 0.00000000000000000001;
        R.Info := 'tiny';
        R.Insert();
        Clear(R);
        R.Dc := 0.00012345678901234567891;
        R.Info := 'target';
        R.Insert();
        Clear(R);
        R.Dc := 0.00012345678901234568;
        R.Info := 'next';
        R.Insert();
        Clear(R);
        R.Dc := 1;
        R.Info := 'one';
        R.Insert();
    end;

    local procedure InfosPk(): Text
    var
        R: Record "REC DecKeyOps Pk";
        Result: Text;
    begin
        if R.FindSet() then
            repeat
                Result += R.Info + ',';
            until R.Next() = 0;
        exit(Result);
    end;

    local procedure Scaled(Amount: Decimal): Text
    begin
        if (Amount >= 1) or (Amount <= -1) then
            exit(Format(Amount, 0, 9));
        exit(Format((Amount * 100000000000000.0) * 10000.0, 0, 9));
    end;

    local procedure SeedComp()
    var
        R: Record "REC DecKeyOps Comp";
    begin
        R.DeleteAll();
        Clear(R);
        R.Grp := 1;
        R.Dc := 0;
        R.Info := 'lo';
        R.Insert();
        Clear(R);
        R.Grp := 1;
        R.Dc := 0.00000000000000000001;
        R.Info := 'tiny';
        R.Insert();
        Clear(R);
        R.Grp := 1;
        R.Dc := 0.00012345678901234567891;
        R.Info := 'target';
        R.Insert();
        Clear(R);
        R.Grp := 1;
        R.Dc := 0.00012345678901234568;
        R.Info := 'next';
        R.Insert();
        Clear(R);
        R.Grp := 1;
        R.Dc := 1;
        R.Info := 'one';
        R.Insert();
    end;

    local procedure InfosComp(): Text
    var
        R: Record "REC DecKeyOps Comp";
        Result: Text;
    begin
        if R.FindSet() then
            repeat
                Result += R.Info + ',';
            until R.Next() = 0;
        exit(Result);
    end;

    [Test]
    procedure Delete_Pk_Over20()
    var
        R: Record "REC DecKeyOps Pk";
        Rows: Integer;
    begin
        SeedPk();
        Rows := R.Count();
        Clear(R);

        R.Dc := 0.00012345678901234567891;
        Observer.Observe('delete', Format(R.Delete()));
        Observer.Observe('rows_before_after', Format(Rows) + '>' + Format(R.Count()));
        Observer.Observe('left', InfosPk());
        Observer.Observe('buffer_dc', Scaled(R.Dc));
        Observer.Expect('delete', 'Yes');
        Observer.Expect('rows_before_after', '5>4');
        Observer.Expect('left', 'lo,tiny,next,one,');
        Observer.Expect('buffer_dc', '123456789012345.679');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_Pk_Exact20()
    var
        R: Record "REC DecKeyOps Pk";
        Rows: Integer;
    begin
        SeedPk();
        Rows := R.Count();
        Clear(R);

        R.Dc := 0.00012345678901234567;
        Observer.Observe('delete', Format(R.Delete()));
        Observer.Observe('rows_before_after', Format(Rows) + '>' + Format(R.Count()));
        Observer.Observe('left', InfosPk());
        Observer.Observe('buffer_dc', Scaled(R.Dc));
        Observer.Expect('delete', 'Yes');
        Observer.Expect('rows_before_after', '5>4');
        Observer.Expect('left', 'lo,tiny,next,one,');
        Observer.Expect('buffer_dc', '123456789012345.67');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_Pk_Over20OtherTail()
    var
        R: Record "REC DecKeyOps Pk";
        Rows: Integer;
    begin
        SeedPk();
        Rows := R.Count();
        Clear(R);

        R.Dc := 0.00012345678901234567999;
        Observer.Observe('delete', Format(R.Delete()));
        Observer.Observe('rows_before_after', Format(Rows) + '>' + Format(R.Count()));
        Observer.Observe('left', InfosPk());
        Observer.Observe('buffer_dc', Scaled(R.Dc));
        Observer.Expect('delete', 'Yes');
        Observer.Expect('rows_before_after', '5>4');
        Observer.Expect('left', 'lo,tiny,target,one,');
        Observer.Expect('buffer_dc', '123456789012345.68');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_Pk_Over20CutsToTiny()
    var
        R: Record "REC DecKeyOps Pk";
        Rows: Integer;
    begin
        SeedPk();
        Rows := R.Count();
        Clear(R);

        R.Dc := 0.000000000000000000019;
        Observer.Observe('delete', Format(R.Delete()));
        Observer.Observe('rows_before_after', Format(Rows) + '>' + Format(R.Count()));
        Observer.Observe('left', InfosPk());
        Observer.Observe('buffer_dc', Scaled(R.Dc));
        Observer.Expect('delete', 'Yes');
        Observer.Expect('rows_before_after', '5>4');
        Observer.Expect('left', 'lo,target,next,one,');
        Observer.Expect('buffer_dc', '0.019');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_Pk_Over20CutsToZero()
    var
        R: Record "REC DecKeyOps Pk";
        Rows: Integer;
    begin
        SeedPk();
        Rows := R.Count();
        Clear(R);

        R.Dc := 0.0000000000000000000099;
        Observer.Observe('delete', Format(R.Delete()));
        Observer.Observe('rows_before_after', Format(Rows) + '>' + Format(R.Count()));
        Observer.Observe('left', InfosPk());
        Observer.Observe('buffer_dc', Scaled(R.Dc));
        Observer.Expect('delete', 'Yes');
        Observer.Expect('rows_before_after', '5>4');
        Observer.Expect('left', 'tiny,target,next,one,');
        Observer.Expect('buffer_dc', '0.0099');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_Pk_NoRow()
    var
        R: Record "REC DecKeyOps Pk";
    begin
        SeedPk();
        Clear(R);

        R.Dc := 2.5;
        Observer.Observe('delete', Format(R.Delete()));
        Observer.Observe('left', InfosPk());
        Observer.Expect('delete', 'No');
        Observer.Expect('left', 'lo,tiny,target,next,one,');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_Pk_AfterGetOver20()
    var
        R: Record "REC DecKeyOps Pk";
    begin
        SeedPk();
        Observer.Observe('get', Format(R.Get(0.00012345678901234567891)));
        Observer.Observe('got_info', R.Info);
        Observer.Observe('delete', Format(R.Delete()));
        Observer.Observe('left', InfosPk());
        Observer.Expect('get', 'Yes');
        Observer.Expect('got_info', 'target');
        Observer.Expect('delete', 'Yes');
        Observer.Expect('left', 'lo,tiny,next,one,');
        Observer.Verify();
    end;

    [Test]
    procedure Find_Pk_Over20()
    var
        R: Record "REC DecKeyOps Pk";
    begin
        SeedPk();
        Observer.Observe('eq', FindModePk('=', 0.00012345678901234567891));
        Observer.Observe('gt', FindModePk('>', 0.00012345678901234567891));
        Observer.Observe('lt', FindModePk('<', 0.00012345678901234567891));
        Observer.Observe('ge', FindModePk('>=', 0.00012345678901234567891));
        Observer.Observe('le', FindModePk('<=', 0.00012345678901234567891));
        Observer.Expect('eq', 'Yes|target|123456789012345.67');
        Observer.Expect('gt', 'Yes|next|123456789012345.68');
        Observer.Expect('lt', 'Yes|tiny|0.01');
        Observer.Expect('ge', 'Yes|next|123456789012345.68');
        Observer.Expect('le', 'Yes|tiny|0.01');
        Observer.Verify();
    end;

    [Test]
    procedure Find_Pk_Exact20()
    var
        R: Record "REC DecKeyOps Pk";
    begin
        SeedPk();
        Observer.Observe('eq', FindModePk('=', 0.00012345678901234567));
        Observer.Observe('gt', FindModePk('>', 0.00012345678901234567));
        Observer.Observe('lt', FindModePk('<', 0.00012345678901234567));
        Observer.Observe('ge', FindModePk('>=', 0.00012345678901234567));
        Observer.Observe('le', FindModePk('<=', 0.00012345678901234567));
        Observer.Expect('eq', 'Yes|target|123456789012345.67');
        Observer.Expect('gt', 'Yes|next|123456789012345.68');
        Observer.Expect('lt', 'Yes|tiny|0.01');
        Observer.Expect('ge', 'Yes|next|123456789012345.68');
        Observer.Expect('le', 'Yes|tiny|0.01');
        Observer.Verify();
    end;

    [Test]
    procedure Find_Pk_Over20OtherTail()
    var
        R: Record "REC DecKeyOps Pk";
    begin
        SeedPk();
        Observer.Observe('eq', FindModePk('=', 0.00012345678901234567999));
        Observer.Observe('gt', FindModePk('>', 0.00012345678901234567999));
        Observer.Observe('lt', FindModePk('<', 0.00012345678901234567999));
        Observer.Observe('ge', FindModePk('>=', 0.00012345678901234567999));
        Observer.Observe('le', FindModePk('<=', 0.00012345678901234567999));
        Observer.Expect('eq', 'Yes|next|123456789012345.68');
        Observer.Expect('gt', 'Yes|one|1');
        Observer.Expect('lt', 'Yes|target|123456789012345.67');
        Observer.Expect('ge', 'Yes|one|1');
        Observer.Expect('le', 'Yes|target|123456789012345.67');
        Observer.Verify();
    end;

    [Test]
    procedure Find_Pk_Over20CutsToTiny()
    var
        R: Record "REC DecKeyOps Pk";
    begin
        SeedPk();
        Observer.Observe('eq', FindModePk('=', 0.000000000000000000019));
        Observer.Observe('gt', FindModePk('>', 0.000000000000000000019));
        Observer.Observe('lt', FindModePk('<', 0.000000000000000000019));
        Observer.Observe('ge', FindModePk('>=', 0.000000000000000000019));
        Observer.Observe('le', FindModePk('<=', 0.000000000000000000019));
        Observer.Expect('eq', 'Yes|tiny|0.01');
        Observer.Expect('gt', 'Yes|target|123456789012345.67');
        Observer.Expect('lt', 'Yes|lo|0');
        Observer.Expect('ge', 'Yes|target|123456789012345.67');
        Observer.Expect('le', 'Yes|lo|0');
        Observer.Verify();
    end;

    [Test]
    procedure Find_Pk_Over20CutsToZero()
    var
        R: Record "REC DecKeyOps Pk";
    begin
        SeedPk();
        Observer.Observe('eq', FindModePk('=', 0.0000000000000000000099));
        Observer.Observe('gt', FindModePk('>', 0.0000000000000000000099));
        Observer.Observe('lt', FindModePk('<', 0.0000000000000000000099));
        Observer.Observe('ge', FindModePk('>=', 0.0000000000000000000099));
        Observer.Observe('le', FindModePk('<=', 0.0000000000000000000099));
        Observer.Expect('eq', 'Yes|lo|0');
        Observer.Expect('gt', 'Yes|tiny|0.01');
        Observer.Expect('lt', 'No|untouched|0.0099');
        Observer.Expect('ge', 'Yes|tiny|0.01');
        Observer.Expect('le', 'Yes|lo|0');
        Observer.Verify();
    end;

    local procedure FindModePk(Mode: Text; Value: Decimal): Text
    var
        R: Record "REC DecKeyOps Pk";
    begin

        R.Dc := Value;
        R.Info := 'untouched';
        exit(Format(R.Find(Mode)) + '|' + R.Info + '|' + Scaled(R.Dc));
    end;

    [Test]
    procedure Delete_Comp_Over20()
    var
        R: Record "REC DecKeyOps Comp";
        Rows: Integer;
    begin
        SeedComp();
        Rows := R.Count();
        Clear(R);
        R.Grp := 1;
        R.Dc := 0.00012345678901234567891;
        Observer.Observe('delete', Format(R.Delete()));
        Observer.Observe('rows_before_after', Format(Rows) + '>' + Format(R.Count()));
        Observer.Observe('left', InfosComp());
        Observer.Observe('buffer_dc', Scaled(R.Dc));
        Observer.Expect('delete', 'Yes');
        Observer.Expect('rows_before_after', '5>4');
        Observer.Expect('left', 'lo,tiny,next,one,');
        Observer.Expect('buffer_dc', '123456789012345.679');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_Comp_Exact20()
    var
        R: Record "REC DecKeyOps Comp";
        Rows: Integer;
    begin
        SeedComp();
        Rows := R.Count();
        Clear(R);
        R.Grp := 1;
        R.Dc := 0.00012345678901234567;
        Observer.Observe('delete', Format(R.Delete()));
        Observer.Observe('rows_before_after', Format(Rows) + '>' + Format(R.Count()));
        Observer.Observe('left', InfosComp());
        Observer.Observe('buffer_dc', Scaled(R.Dc));
        Observer.Expect('delete', 'Yes');
        Observer.Expect('rows_before_after', '5>4');
        Observer.Expect('left', 'lo,tiny,next,one,');
        Observer.Expect('buffer_dc', '123456789012345.67');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_Comp_Over20OtherTail()
    var
        R: Record "REC DecKeyOps Comp";
        Rows: Integer;
    begin
        SeedComp();
        Rows := R.Count();
        Clear(R);
        R.Grp := 1;
        R.Dc := 0.00012345678901234567999;
        Observer.Observe('delete', Format(R.Delete()));
        Observer.Observe('rows_before_after', Format(Rows) + '>' + Format(R.Count()));
        Observer.Observe('left', InfosComp());
        Observer.Observe('buffer_dc', Scaled(R.Dc));
        Observer.Expect('delete', 'Yes');
        Observer.Expect('rows_before_after', '5>4');
        Observer.Expect('left', 'lo,tiny,target,one,');
        Observer.Expect('buffer_dc', '123456789012345.68');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_Comp_Over20CutsToTiny()
    var
        R: Record "REC DecKeyOps Comp";
        Rows: Integer;
    begin
        SeedComp();
        Rows := R.Count();
        Clear(R);
        R.Grp := 1;
        R.Dc := 0.000000000000000000019;
        Observer.Observe('delete', Format(R.Delete()));
        Observer.Observe('rows_before_after', Format(Rows) + '>' + Format(R.Count()));
        Observer.Observe('left', InfosComp());
        Observer.Observe('buffer_dc', Scaled(R.Dc));
        Observer.Expect('delete', 'Yes');
        Observer.Expect('rows_before_after', '5>4');
        Observer.Expect('left', 'lo,target,next,one,');
        Observer.Expect('buffer_dc', '0.019');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_Comp_Over20CutsToZero()
    var
        R: Record "REC DecKeyOps Comp";
        Rows: Integer;
    begin
        SeedComp();
        Rows := R.Count();
        Clear(R);
        R.Grp := 1;
        R.Dc := 0.0000000000000000000099;
        Observer.Observe('delete', Format(R.Delete()));
        Observer.Observe('rows_before_after', Format(Rows) + '>' + Format(R.Count()));
        Observer.Observe('left', InfosComp());
        Observer.Observe('buffer_dc', Scaled(R.Dc));
        Observer.Expect('delete', 'Yes');
        Observer.Expect('rows_before_after', '5>4');
        Observer.Expect('left', 'tiny,target,next,one,');
        Observer.Expect('buffer_dc', '0.0099');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_Comp_NoRow()
    var
        R: Record "REC DecKeyOps Comp";
    begin
        SeedComp();
        Clear(R);
        R.Grp := 1;
        R.Dc := 2.5;
        Observer.Observe('delete', Format(R.Delete()));
        Observer.Observe('left', InfosComp());
        Observer.Expect('delete', 'No');
        Observer.Expect('left', 'lo,tiny,target,next,one,');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_Comp_AfterGetOver20()
    var
        R: Record "REC DecKeyOps Comp";
    begin
        SeedComp();
        Observer.Observe('get', Format(R.Get(1, 0.00012345678901234567891)));
        Observer.Observe('got_info', R.Info);
        Observer.Observe('delete', Format(R.Delete()));
        Observer.Observe('left', InfosComp());
        Observer.Expect('get', 'Yes');
        Observer.Expect('got_info', 'target');
        Observer.Expect('delete', 'Yes');
        Observer.Expect('left', 'lo,tiny,next,one,');
        Observer.Verify();
    end;

    [Test]
    procedure Find_Comp_Over20()
    var
        R: Record "REC DecKeyOps Comp";
    begin
        SeedComp();
        Observer.Observe('eq', FindModeComp('=', 0.00012345678901234567891));
        Observer.Observe('gt', FindModeComp('>', 0.00012345678901234567891));
        Observer.Observe('lt', FindModeComp('<', 0.00012345678901234567891));
        Observer.Observe('ge', FindModeComp('>=', 0.00012345678901234567891));
        Observer.Observe('le', FindModeComp('<=', 0.00012345678901234567891));
        Observer.Expect('eq', 'Yes|target|123456789012345.67');
        Observer.Expect('gt', 'Yes|next|123456789012345.68');
        Observer.Expect('lt', 'Yes|tiny|0.01');
        Observer.Expect('ge', 'Yes|next|123456789012345.68');
        Observer.Expect('le', 'Yes|tiny|0.01');
        Observer.Verify();
    end;

    [Test]
    procedure Find_Comp_Exact20()
    var
        R: Record "REC DecKeyOps Comp";
    begin
        SeedComp();
        Observer.Observe('eq', FindModeComp('=', 0.00012345678901234567));
        Observer.Observe('gt', FindModeComp('>', 0.00012345678901234567));
        Observer.Observe('lt', FindModeComp('<', 0.00012345678901234567));
        Observer.Observe('ge', FindModeComp('>=', 0.00012345678901234567));
        Observer.Observe('le', FindModeComp('<=', 0.00012345678901234567));
        Observer.Expect('eq', 'Yes|target|123456789012345.67');
        Observer.Expect('gt', 'Yes|next|123456789012345.68');
        Observer.Expect('lt', 'Yes|tiny|0.01');
        Observer.Expect('ge', 'Yes|next|123456789012345.68');
        Observer.Expect('le', 'Yes|tiny|0.01');
        Observer.Verify();
    end;

    [Test]
    procedure Find_Comp_Over20OtherTail()
    var
        R: Record "REC DecKeyOps Comp";
    begin
        SeedComp();
        Observer.Observe('eq', FindModeComp('=', 0.00012345678901234567999));
        Observer.Observe('gt', FindModeComp('>', 0.00012345678901234567999));
        Observer.Observe('lt', FindModeComp('<', 0.00012345678901234567999));
        Observer.Observe('ge', FindModeComp('>=', 0.00012345678901234567999));
        Observer.Observe('le', FindModeComp('<=', 0.00012345678901234567999));
        Observer.Expect('eq', 'Yes|next|123456789012345.68');
        Observer.Expect('gt', 'Yes|one|1');
        Observer.Expect('lt', 'Yes|target|123456789012345.67');
        Observer.Expect('ge', 'Yes|one|1');
        Observer.Expect('le', 'Yes|target|123456789012345.67');
        Observer.Verify();
    end;

    [Test]
    procedure Find_Comp_Over20CutsToTiny()
    var
        R: Record "REC DecKeyOps Comp";
    begin
        SeedComp();
        Observer.Observe('eq', FindModeComp('=', 0.000000000000000000019));
        Observer.Observe('gt', FindModeComp('>', 0.000000000000000000019));
        Observer.Observe('lt', FindModeComp('<', 0.000000000000000000019));
        Observer.Observe('ge', FindModeComp('>=', 0.000000000000000000019));
        Observer.Observe('le', FindModeComp('<=', 0.000000000000000000019));
        Observer.Expect('eq', 'Yes|tiny|0.01');
        Observer.Expect('gt', 'Yes|target|123456789012345.67');
        Observer.Expect('lt', 'Yes|lo|0');
        Observer.Expect('ge', 'Yes|target|123456789012345.67');
        Observer.Expect('le', 'Yes|lo|0');
        Observer.Verify();
    end;

    [Test]
    procedure Find_Comp_Over20CutsToZero()
    var
        R: Record "REC DecKeyOps Comp";
    begin
        SeedComp();
        Observer.Observe('eq', FindModeComp('=', 0.0000000000000000000099));
        Observer.Observe('gt', FindModeComp('>', 0.0000000000000000000099));
        Observer.Observe('lt', FindModeComp('<', 0.0000000000000000000099));
        Observer.Observe('ge', FindModeComp('>=', 0.0000000000000000000099));
        Observer.Observe('le', FindModeComp('<=', 0.0000000000000000000099));
        Observer.Expect('eq', 'Yes|lo|0');
        Observer.Expect('gt', 'Yes|tiny|0.01');
        Observer.Expect('lt', 'No|untouched|0.0099');
        Observer.Expect('ge', 'Yes|tiny|0.01');
        Observer.Expect('le', 'Yes|lo|0');
        Observer.Verify();
    end;

    local procedure FindModeComp(Mode: Text; Value: Decimal): Text
    var
        R: Record "REC DecKeyOps Comp";
    begin
        R.Grp := 1;
        R.Dc := Value;
        R.Info := 'untouched';
        exit(Format(R.Find(Mode)) + '|' + R.Info + '|' + Scaled(R.Dc));
    end;

    [Test]
    procedure Value_Over20()
    var
        R: Record "REC DecKeyOps Pk";
        Stored: Record "REC DecKeyOps Pk";
        Value: Decimal;
    begin
        R.DeleteAll();
        Value := 0.00012345678901234567891;
        Observer.Observe('value_scaled', Scaled(Value));
        R.Dc := Value;
        R.Insert();
        Observer.Observe('buffer_equal', Format(R.Dc = Value));
        Stored.FindFirst();
        Observer.Observe('stored_scaled', Scaled(Stored.Dc));
        Observer.Observe('stored_equal', Format(Stored.Dc = Value));
        Observer.Observe('get_value', Format(Stored.Get(Value)));
        Observer.Expect('value_scaled', '123456789012345.679');
        Observer.Expect('buffer_equal', 'Yes');
        Observer.Expect('stored_scaled', '123456789012345.67');
        Observer.Expect('stored_equal', 'No');
        Observer.Expect('get_value', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Value_Exact20()
    var
        R: Record "REC DecKeyOps Pk";
        Stored: Record "REC DecKeyOps Pk";
        Value: Decimal;
    begin
        R.DeleteAll();
        Value := 0.00012345678901234567;
        Observer.Observe('value_scaled', Scaled(Value));
        R.Dc := Value;
        R.Insert();
        Observer.Observe('buffer_equal', Format(R.Dc = Value));
        Stored.FindFirst();
        Observer.Observe('stored_scaled', Scaled(Stored.Dc));
        Observer.Observe('stored_equal', Format(Stored.Dc = Value));
        Observer.Observe('get_value', Format(Stored.Get(Value)));
        Observer.Expect('value_scaled', '123456789012345.67');
        Observer.Expect('buffer_equal', 'Yes');
        Observer.Expect('stored_scaled', '123456789012345.67');
        Observer.Expect('stored_equal', 'Yes');
        Observer.Expect('get_value', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Value_Over20OtherTail()
    var
        R: Record "REC DecKeyOps Pk";
        Stored: Record "REC DecKeyOps Pk";
        Value: Decimal;
    begin
        R.DeleteAll();
        Value := 0.00012345678901234567999;
        Observer.Observe('value_scaled', Scaled(Value));
        R.Dc := Value;
        R.Insert();
        Observer.Observe('buffer_equal', Format(R.Dc = Value));
        Stored.FindFirst();
        Observer.Observe('stored_scaled', Scaled(Stored.Dc));
        Observer.Observe('stored_equal', Format(Stored.Dc = Value));
        Observer.Observe('get_value', Format(Stored.Get(Value)));
        Observer.Expect('value_scaled', '123456789012345.68');
        Observer.Expect('buffer_equal', 'Yes');
        Observer.Expect('stored_scaled', '123456789012345.68');
        Observer.Expect('stored_equal', 'Yes');
        Observer.Expect('get_value', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Value_Over20CutsToTiny()
    var
        R: Record "REC DecKeyOps Pk";
        Stored: Record "REC DecKeyOps Pk";
        Value: Decimal;
    begin
        R.DeleteAll();
        Value := 0.000000000000000000019;
        Observer.Observe('value_scaled', Scaled(Value));
        R.Dc := Value;
        R.Insert();
        Observer.Observe('buffer_equal', Format(R.Dc = Value));
        Stored.FindFirst();
        Observer.Observe('stored_scaled', Scaled(Stored.Dc));
        Observer.Observe('stored_equal', Format(Stored.Dc = Value));
        Observer.Observe('get_value', Format(Stored.Get(Value)));
        Observer.Expect('value_scaled', '0.019');
        Observer.Expect('buffer_equal', 'Yes');
        Observer.Expect('stored_scaled', '0.01');
        Observer.Expect('stored_equal', 'No');
        Observer.Expect('get_value', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Value_Over20CutsToZero()
    var
        R: Record "REC DecKeyOps Pk";
        Stored: Record "REC DecKeyOps Pk";
        Value: Decimal;
    begin
        R.DeleteAll();
        Value := 0.0000000000000000000099;
        Observer.Observe('value_scaled', Scaled(Value));
        R.Dc := Value;
        R.Insert();
        Observer.Observe('buffer_equal', Format(R.Dc = Value));
        Stored.FindFirst();
        Observer.Observe('stored_scaled', Scaled(Stored.Dc));
        Observer.Observe('stored_equal', Format(Stored.Dc = Value));
        Observer.Observe('get_value', Format(Stored.Get(Value)));
        Observer.Expect('value_scaled', '0.0099');
        Observer.Expect('buffer_equal', 'Yes');
        Observer.Expect('stored_scaled', '0');
        Observer.Expect('stored_equal', 'No');
        Observer.Expect('get_value', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Value_Matrix_Insert()
    var
        Lo: Decimal;
        Hi: Decimal;
    begin
        Lo := 0.00012345678901234567;
        Hi := 0.00012345678901234568;
        ObserveInsert('1', 0.000123456789012345671, Lo, Hi);
        ObserveInsert('4', 0.000123456789012345674, Lo, Hi);
        ObserveInsert('49', 0.0001234567890123456749, Lo, Hi);
        ObserveInsert('499', 0.00012345678901234567499, Lo, Hi);
        ObserveInsert('4999', 0.000123456789012345674999, Lo, Hi);
        ObserveInsert('5', 0.000123456789012345675, Lo, Hi);
        ObserveInsert('50', 0.0001234567890123456750, Lo, Hi);
        ObserveInsert('51', 0.0001234567890123456751, Lo, Hi);
        ObserveInsert('6', 0.000123456789012345676, Lo, Hi);
        ObserveInsert('9', 0.000123456789012345679, Lo, Hi);
        ObserveInsert('91', 0.0001234567890123456791, Lo, Hi);
        ObserveInsert('99', 0.0001234567890123456799, Lo, Hi);
        ObserveInsert('891', 0.00012345678901234567891, Lo, Hi);
        ObserveInsert('999', 0.00012345678901234567999, Lo, Hi);
        ObserveInsert('9999', 0.000123456789012345679999, Lo, Hi);
        Observer.Expect('1', 'lo=Yes,hi=No,get=Yes,del=Yes');
        Observer.Expect('4', 'lo=Yes,hi=No,get=Yes,del=Yes');
        Observer.Expect('49', 'lo=Yes,hi=No,get=Yes,del=Yes');
        Observer.Expect('499', 'lo=Yes,hi=No,get=Yes,del=Yes');
        Observer.Expect('4999', 'lo=Yes,hi=No,get=Yes,del=Yes');
        Observer.Expect('5', 'lo=Yes,hi=No,get=Yes,del=Yes');
        Observer.Expect('50', 'lo=Yes,hi=No,get=Yes,del=Yes');
        Observer.Expect('51', 'lo=Yes,hi=No,get=Yes,del=Yes');
        Observer.Expect('6', 'lo=Yes,hi=No,get=Yes,del=Yes');
        Observer.Expect('9', 'lo=Yes,hi=No,get=Yes,del=Yes');
        Observer.Expect('91', 'lo=Yes,hi=No,get=Yes,del=Yes');
        Observer.Expect('99', 'lo=No,hi=Yes,get=Yes,del=Yes');
        Observer.Expect('891', 'lo=Yes,hi=No,get=Yes,del=Yes');
        Observer.Expect('999', 'lo=No,hi=Yes,get=Yes,del=Yes');
        Observer.Expect('9999', 'lo=No,hi=Yes,get=Yes,del=Yes');
        Observer.Verify();
    end;

    // First significant digit at place 1: the 20-place value ends in ...890; the extra places follow it.
    [Test]
    procedure Value_Matrix_Place1()
    var
        Lo: Decimal;
        Hi: Decimal;
    begin
        Lo := 0.12345678901234567890;
        Hi := 0.12345678901234567891;
        ObserveInsert('49', 0.1234567890123456789049, Lo, Hi);
        ObserveInsert('5', 0.123456789012345678905, Lo, Hi);
        ObserveInsert('50', 0.1234567890123456789050, Lo, Hi);
        ObserveInsert('51', 0.1234567890123456789051, Lo, Hi);
        ObserveInsert('99', 0.1234567890123456789099, Lo, Hi);
        ObserveInsert('999', 0.12345678901234567890999, Lo, Hi);
        Observer.Expect('49', 'lo=Yes,hi=Yes,get=Yes,del=Yes');
        Observer.Expect('5', 'lo=Yes,hi=Yes,get=Yes,del=Yes');
        Observer.Expect('50', 'lo=Yes,hi=Yes,get=Yes,del=Yes');
        Observer.Expect('51', 'lo=Yes,hi=Yes,get=Yes,del=Yes');
        Observer.Expect('99', 'lo=Yes,hi=Yes,get=Yes,del=Yes');
        Observer.Expect('999', 'lo=Yes,hi=Yes,get=Yes,del=Yes');
        Observer.Verify();
    end;

    // First significant digit at place 19: the 20-place value is 0.00000000000000000012.
    [Test]
    procedure Value_Matrix_Place19()
    var
        Lo: Decimal;
        Hi: Decimal;
    begin
        Lo := 0.00000000000000000012;
        Hi := 0.00000000000000000013;
        ObserveInsert('49', 0.0000000000000000001249, Lo, Hi);
        ObserveInsert('5', 0.000000000000000000125, Lo, Hi);
        ObserveInsert('50', 0.0000000000000000001250, Lo, Hi);
        ObserveInsert('51', 0.0000000000000000001251, Lo, Hi);
        ObserveInsert('99', 0.0000000000000000001299, Lo, Hi);
        ObserveInsert('999', 0.00000000000000000012999, Lo, Hi);
        Observer.Expect('49', 'lo=Yes,hi=No,get=Yes,del=Yes');
        Observer.Expect('5', 'lo=Yes,hi=No,get=Yes,del=Yes');
        Observer.Expect('50', 'lo=Yes,hi=No,get=Yes,del=Yes');
        Observer.Expect('51', 'lo=Yes,hi=No,get=Yes,del=Yes');
        Observer.Expect('99', 'lo=Yes,hi=No,get=Yes,del=Yes');
        Observer.Expect('999', 'lo=Yes,hi=No,get=Yes,del=Yes');
        Observer.Verify();
    end;

    // First significant digit at place 20: the 20-place value is 0.00000000000000000001.
    [Test]
    procedure Value_Matrix_Place20()
    var
        Lo: Decimal;
        Hi: Decimal;
    begin
        Lo := 0.00000000000000000001;
        Hi := 0.00000000000000000002;
        ObserveInsert('49', 0.0000000000000000000149, Lo, Hi);
        ObserveInsert('5', 0.000000000000000000015, Lo, Hi);
        ObserveInsert('50', 0.0000000000000000000150, Lo, Hi);
        ObserveInsert('51', 0.0000000000000000000151, Lo, Hi);
        ObserveInsert('99', 0.0000000000000000000199, Lo, Hi);
        ObserveInsert('999', 0.00000000000000000001999, Lo, Hi);
        Observer.Expect('49', 'lo=Yes,hi=No,get=Yes,del=Yes');
        Observer.Expect('5', 'lo=Yes,hi=No,get=Yes,del=Yes');
        Observer.Expect('50', 'lo=Yes,hi=No,get=Yes,del=Yes');
        Observer.Expect('51', 'lo=Yes,hi=No,get=Yes,del=Yes');
        Observer.Expect('99', 'lo=Yes,hi=No,get=Yes,del=Yes');
        Observer.Expect('999', 'lo=Yes,hi=No,get=Yes,del=Yes');
        Observer.Verify();
    end;

    // No significant digit within 20 places: the 20-place value is 0 and the extra places are places 21 and 22 (or 21 to 23).
    [Test]
    procedure Value_Matrix_Zero()
    var
        Lo: Decimal;
        Hi: Decimal;
    begin
        Lo := 0;
        Hi := 0.00000000000000000001;
        ObserveInsert('49', 0.0000000000000000000049, Lo, Hi);
        ObserveInsert('5', 0.000000000000000000005, Lo, Hi);
        ObserveInsert('50', 0.0000000000000000000050, Lo, Hi);
        ObserveInsert('51', 0.0000000000000000000051, Lo, Hi);
        ObserveInsert('99', 0.0000000000000000000099, Lo, Hi);
        ObserveInsert('999', 0.00000000000000000000999, Lo, Hi);
        Observer.Expect('49', 'lo=Yes,hi=No,get=Yes,del=Yes');
        Observer.Expect('5', 'lo=Yes,hi=No,get=Yes,del=Yes');
        Observer.Expect('50', 'lo=Yes,hi=No,get=Yes,del=Yes');
        Observer.Expect('51', 'lo=Yes,hi=No,get=Yes,del=Yes');
        Observer.Expect('99', 'lo=Yes,hi=No,get=Yes,del=Yes');
        Observer.Expect('999', 'lo=Yes,hi=No,get=Yes,del=Yes');
        Observer.Verify();
    end;

    local procedure ObserveInsert(Name: Text; Value: Decimal; Lo: Decimal; Hi: Decimal)
    var
        R: Record "REC DecKeyOps Pk";
        Result: Text;
    begin
        R.DeleteAll();
        R.Dc := Value;
        R.Insert();
        R.FindFirst();
        Result := 'lo=' + Format(R.Dc = Lo) + ',hi=' + Format(R.Dc = Hi);
        Result += ',get=' + Format(R.Get(Value));
        R.Dc := Value;
        Result += ',del=' + Format(R.Delete());
        Observer.Observe(Name, Result);
    end;
}
