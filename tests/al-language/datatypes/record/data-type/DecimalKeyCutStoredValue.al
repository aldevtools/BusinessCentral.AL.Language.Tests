// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160, support app); own objects codeunit 52383, table extension 52373
// Probe: AL Runner pull request 10988. What an Insert of Long leaves in a Decimal field, read back from the database: every Decimal column holds 20 decimals,
// in the whole primary key, in a unique key, in a plain key, in no key and in a table extension field.
// local object: the table extension adds the field to the trigger host table, which no statement cell seeds.
// Values: Hit = 0.00000000001234567891 (20 decimals), Long = 0.0000000000123456789199999999 (28 decimals, cut to 20 it is Hit), Lo and Hi
//   one unit of the 20th decimal below and above Hit. Rows: Id 1 = Lo (Amt 1), Id 2 = Hit (Amt 10), Id 3 = Hi (Amt 100).
// BC versions: 27+

tableextension 52373 "DKR Ext Field" extends "DKR Trigger Host"
{
    fields
    {
        field(52360; ExtDc; Decimal) { }
    }
}

codeunit 52383 "DKR Stored Value Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Kind(V: Decimal): Text
    var
        Fix: Codeunit "DKR Fixture";
    begin
        if V = Fix.Long() then
            exit('long');
        if V = Fix.Hit() then
            exit('hit');
        exit(Format(V, 0, 9));
    end;

    [Test]
    procedure Insert_EveryColumnKeyOrNotHoldsTwentyDecimals()
    var
        P: Record "DKR P None";
        S: Record "DKR S None";
        Fix: Codeunit "DKR Fixture";
    begin
        P.DeleteAll();
        S.DeleteAll();
        P.Id := 1;
        P.Dc := Fix.Long();
        P.Insert();
        S.Id := 1;
        S.Uq := Fix.Long();
        S.Nk := Fix.Long();
        S.Loose := Fix.Long();
        S.Insert();
        P.FindFirst();
        S.Get(1);
        Observer.Observe('Pk', Kind(P.Dc));
        Observer.Observe('Uq', Kind(S.Uq));
        Observer.Observe('Plain', Kind(S.Nk));
        Observer.Observe('NoKey', Kind(S.Loose));
        Observer.Expect('Pk', 'hit');
        Observer.Expect('Uq', 'hit');
        Observer.Expect('Plain', 'hit');
        Observer.Expect('NoKey', 'hit');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TableExtensionFieldHoldsTwentyDecimals()
    var
        H: Record "DKR Trigger Host";
        Fix: Codeunit "DKR Fixture";
    begin
        H.DeleteAll();
        H.Id := 1;
        H.ExtDc := Fix.Long();
        H.Insert();
        H.Get(1);
        Observer.Observe('Extension field', Kind(H.ExtDc));
        Observer.Expect('Extension field', 'hit');
        Observer.Verify();
    end;
}
