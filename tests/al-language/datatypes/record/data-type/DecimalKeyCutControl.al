// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: tables DKC Pk (Decimal primary key) and DKC Uq (Decimal unique secondary key, Integer primary key), Probe Observer (69160)
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers (standalone app); every literal asserted below is what those tiers produced, all three gave identical values.
// Facts: the control of DecimalKeyCutPk.al and DecimalKeyCutUq.al: the same Pk and Uq find modes (=, >=, <=, >, <) with key values of 2, 5, 12, 18 and 20 decimals (Find on a stored row with a neighbor on each side), which the 20 decimal cut does not touch.
//   The cut itself and the rules for 21 and 28 decimals are in the header of DecimalKeyCutPk.al.
// Version differences: none.
// BC versions: 27, 28, 29
// local object: the probe needs its own tables with a Decimal primary key and a unique Decimal key.


codeunit 76121 "DKC Control Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Unit(Decimals: Integer): Decimal
    var
        U: Decimal;
        I: Integer;
    begin
        U := 1;
        for I := 1 to Decimals do
            U := U / 10;
        exit(U);
    end;

    local procedure PkModes(Decimals: Integer)
    var
        R: Record "DKC Pk";
        U: Decimal;
        Base: Decimal;
        Mode: Text;
        Modes: List of [Text];
        Prefix: Text;
    begin
        U := Unit(Decimals);
        Base := 12345 * U;
        R.DeleteAll();
        R.Dc := Base - U;
        R.Info := 'lo';
        R.Insert();
        R.Dc := Base;
        R.Info := 'hit';
        R.Insert();
        R.Dc := Base + U;
        R.Info := 'hi';
        R.Insert();
        Modes.Add('=');
        Modes.Add('>=');
        Modes.Add('<=');
        Modes.Add('>');
        Modes.Add('<');
        foreach Mode in Modes do begin
            Clear(R);
            R.Dc := Base;
            R.Info := 'untouched';
            Observer.Observe('pk_d' + Format(Decimals) + '_find' + Mode, Format(R.Find(Mode)) + '|' + R.Info);
        end;
    end;

    local procedure UqModes(Decimals: Integer)
    var
        R: Record "DKC Uq";
        U: Decimal;
        Base: Decimal;
        Mode: Text;
        Modes: List of [Text];
    begin
        U := Unit(Decimals);
        Base := 12345 * U;
        R.DeleteAll();
        R.Id := 1;
        R.Dc := Base - U;
        R.Info := 'lo';
        R.Insert();
        R.Id := 2;
        R.Dc := Base;
        R.Info := 'hit';
        R.Insert();
        R.Id := 3;
        R.Dc := Base + U;
        R.Info := 'hi';
        R.Insert();
        Modes.Add('=');
        Modes.Add('>=');
        Modes.Add('<=');
        Modes.Add('>');
        Modes.Add('<');
        foreach Mode in Modes do begin
            Clear(R);
            R.SetCurrentKey(Dc);
            R.Id := 2;
            R.Dc := Base;
            R.Info := 'untouched';
            Observer.Observe('uq_d' + Format(Decimals) + '_find' + Mode, Format(R.Find(Mode)) + '|' + R.Info);
        end;
    end;

    [Test]
    procedure Control_Pk()
    begin
        PkModes(2);
        PkModes(5);
        PkModes(12);
        PkModes(18);
        PkModes(20);
        Observer.Expect('pk_d2_find=', 'Yes|hit');
        Observer.Expect('pk_d2_find>=', 'Yes|hi');
        Observer.Expect('pk_d2_find<=', 'Yes|lo');
        Observer.Expect('pk_d2_find>', 'Yes|hi');
        Observer.Expect('pk_d2_find<', 'Yes|lo');
        Observer.Expect('pk_d5_find=', 'Yes|hit');
        Observer.Expect('pk_d5_find>=', 'Yes|hi');
        Observer.Expect('pk_d5_find<=', 'Yes|lo');
        Observer.Expect('pk_d5_find>', 'Yes|hi');
        Observer.Expect('pk_d5_find<', 'Yes|lo');
        Observer.Expect('pk_d12_find=', 'Yes|hit');
        Observer.Expect('pk_d12_find>=', 'Yes|hi');
        Observer.Expect('pk_d12_find<=', 'Yes|lo');
        Observer.Expect('pk_d12_find>', 'Yes|hi');
        Observer.Expect('pk_d12_find<', 'Yes|lo');
        Observer.Expect('pk_d18_find=', 'Yes|hit');
        Observer.Expect('pk_d18_find>=', 'Yes|hi');
        Observer.Expect('pk_d18_find<=', 'Yes|lo');
        Observer.Expect('pk_d18_find>', 'Yes|hi');
        Observer.Expect('pk_d18_find<', 'Yes|lo');
        Observer.Expect('pk_d20_find=', 'Yes|hit');
        Observer.Expect('pk_d20_find>=', 'Yes|hi');
        Observer.Expect('pk_d20_find<=', 'Yes|lo');
        Observer.Expect('pk_d20_find>', 'Yes|hi');
        Observer.Expect('pk_d20_find<', 'Yes|lo');
        Observer.Verify();
    end;





    [Test]
    procedure Control_Uq()
    begin
        UqModes(2);
        UqModes(5);
        UqModes(12);
        UqModes(18);
        UqModes(20);
        Observer.Expect('uq_d2_find=', 'Yes|hit');
        Observer.Expect('uq_d2_find>=', 'Yes|hi');
        Observer.Expect('uq_d2_find<=', 'Yes|lo');
        Observer.Expect('uq_d2_find>', 'Yes|hi');
        Observer.Expect('uq_d2_find<', 'Yes|lo');
        Observer.Expect('uq_d5_find=', 'Yes|hit');
        Observer.Expect('uq_d5_find>=', 'Yes|hi');
        Observer.Expect('uq_d5_find<=', 'Yes|lo');
        Observer.Expect('uq_d5_find>', 'Yes|hi');
        Observer.Expect('uq_d5_find<', 'Yes|lo');
        Observer.Expect('uq_d12_find=', 'Yes|hit');
        Observer.Expect('uq_d12_find>=', 'Yes|hi');
        Observer.Expect('uq_d12_find<=', 'Yes|lo');
        Observer.Expect('uq_d12_find>', 'Yes|hi');
        Observer.Expect('uq_d12_find<', 'Yes|lo');
        Observer.Expect('uq_d18_find=', 'Yes|hit');
        Observer.Expect('uq_d18_find>=', 'Yes|hi');
        Observer.Expect('uq_d18_find<=', 'Yes|lo');
        Observer.Expect('uq_d18_find>', 'Yes|hi');
        Observer.Expect('uq_d18_find<', 'Yes|lo');
        Observer.Expect('uq_d20_find=', 'Yes|hit');
        Observer.Expect('uq_d20_find>=', 'Yes|hi');
        Observer.Expect('uq_d20_find<=', 'Yes|lo');
        Observer.Expect('uq_d20_find>', 'Yes|hi');
        Observer.Expect('uq_d20_find<', 'Yes|lo');
        Observer.Verify();
    end;




}
