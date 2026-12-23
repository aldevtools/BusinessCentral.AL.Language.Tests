// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160, support app); own objects table 52396, codeunit 52381
// Probe: AL Runner pull request 10988. Exist, Lookup, Min, Max, Average, Sum and Count FlowFields whose where-condition gets Long or Hit from a field of the host
// row (K) or from a FlowFilter (KF), over the four columns. A key is <column> <method> <source> <decimals of the value>.
// Fact: Lookup on the whole primary key with the 28-decimal value finds nothing; every other method and column finds row 2.
// Values: Hit = 0.00000000001234567891 (20 decimals), Long = 0.0000000000123456789199999999 (28 decimals, cut to 20 it is Hit), Lo and Hi
//   one unit of the 20th decimal below and above Hit. Rows: Id 1 = Lo (Amt 1), Id 2 = Hit (Amt 10), Id 3 = Hi (Amt 100).
// BC versions: 27+

table 52396 "DKR Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; K; Decimal) { }
        field(3; KF; Decimal) { FieldClass = FlowFilter; }
        field(10; "Pk Exist K"; Boolean) { FieldClass = FlowField; CalcFormula = exist("DKR P None" where(Dc = field(K))); }
        field(11; "Pk Lookup K"; Decimal) { FieldClass = FlowField; CalcFormula = lookup("DKR P None".Amt where(Dc = field(K))); }
        field(12; "Pk Min K"; Decimal) { FieldClass = FlowField; CalcFormula = min("DKR P None".Amt where(Dc = field(K))); }
        field(13; "Pk Max K"; Decimal) { FieldClass = FlowField; CalcFormula = max("DKR P None".Amt where(Dc = field(K))); }
        field(14; "Pk Average K"; Decimal) { FieldClass = FlowField; CalcFormula = average("DKR P None".Amt where(Dc = field(K))); }
        field(15; "Pk Sum K"; Decimal) { FieldClass = FlowField; CalcFormula = sum("DKR P None".Amt where(Dc = field(K))); }
        field(16; "Pk Count K"; Integer) { FieldClass = FlowField; CalcFormula = count("DKR P None" where(Dc = field(K))); }
        field(17; "Pk Exist KF"; Boolean) { FieldClass = FlowField; CalcFormula = exist("DKR P None" where(Dc = field(KF))); }
        field(18; "Pk Lookup KF"; Decimal) { FieldClass = FlowField; CalcFormula = lookup("DKR P None".Amt where(Dc = field(KF))); }
        field(19; "Pk Min KF"; Decimal) { FieldClass = FlowField; CalcFormula = min("DKR P None".Amt where(Dc = field(KF))); }
        field(20; "Pk Max KF"; Decimal) { FieldClass = FlowField; CalcFormula = max("DKR P None".Amt where(Dc = field(KF))); }
        field(21; "Pk Average KF"; Decimal) { FieldClass = FlowField; CalcFormula = average("DKR P None".Amt where(Dc = field(KF))); }
        field(22; "Pk Sum KF"; Decimal) { FieldClass = FlowField; CalcFormula = sum("DKR P None".Amt where(Dc = field(KF))); }
        field(23; "Pk Count KF"; Integer) { FieldClass = FlowField; CalcFormula = count("DKR P None" where(Dc = field(KF))); }
        field(24; "Uq Exist K"; Boolean) { FieldClass = FlowField; CalcFormula = exist("DKR S None" where(Uq = field(K))); }
        field(25; "Uq Lookup K"; Decimal) { FieldClass = FlowField; CalcFormula = lookup("DKR S None".Amt where(Uq = field(K))); }
        field(26; "Uq Min K"; Decimal) { FieldClass = FlowField; CalcFormula = min("DKR S None".Amt where(Uq = field(K))); }
        field(27; "Uq Max K"; Decimal) { FieldClass = FlowField; CalcFormula = max("DKR S None".Amt where(Uq = field(K))); }
        field(28; "Uq Average K"; Decimal) { FieldClass = FlowField; CalcFormula = average("DKR S None".Amt where(Uq = field(K))); }
        field(29; "Uq Sum K"; Decimal) { FieldClass = FlowField; CalcFormula = sum("DKR S None".Amt where(Uq = field(K))); }
        field(30; "Uq Count K"; Integer) { FieldClass = FlowField; CalcFormula = count("DKR S None" where(Uq = field(K))); }
        field(31; "Uq Exist KF"; Boolean) { FieldClass = FlowField; CalcFormula = exist("DKR S None" where(Uq = field(KF))); }
        field(32; "Uq Lookup KF"; Decimal) { FieldClass = FlowField; CalcFormula = lookup("DKR S None".Amt where(Uq = field(KF))); }
        field(33; "Uq Min KF"; Decimal) { FieldClass = FlowField; CalcFormula = min("DKR S None".Amt where(Uq = field(KF))); }
        field(34; "Uq Max KF"; Decimal) { FieldClass = FlowField; CalcFormula = max("DKR S None".Amt where(Uq = field(KF))); }
        field(35; "Uq Average KF"; Decimal) { FieldClass = FlowField; CalcFormula = average("DKR S None".Amt where(Uq = field(KF))); }
        field(36; "Uq Sum KF"; Decimal) { FieldClass = FlowField; CalcFormula = sum("DKR S None".Amt where(Uq = field(KF))); }
        field(37; "Uq Count KF"; Integer) { FieldClass = FlowField; CalcFormula = count("DKR S None" where(Uq = field(KF))); }
        field(38; "Plain Exist K"; Boolean) { FieldClass = FlowField; CalcFormula = exist("DKR S None" where(Nk = field(K))); }
        field(39; "Plain Lookup K"; Decimal) { FieldClass = FlowField; CalcFormula = lookup("DKR S None".Amt where(Nk = field(K))); }
        field(40; "Plain Min K"; Decimal) { FieldClass = FlowField; CalcFormula = min("DKR S None".Amt where(Nk = field(K))); }
        field(41; "Plain Max K"; Decimal) { FieldClass = FlowField; CalcFormula = max("DKR S None".Amt where(Nk = field(K))); }
        field(42; "Plain Average K"; Decimal) { FieldClass = FlowField; CalcFormula = average("DKR S None".Amt where(Nk = field(K))); }
        field(43; "Plain Sum K"; Decimal) { FieldClass = FlowField; CalcFormula = sum("DKR S None".Amt where(Nk = field(K))); }
        field(44; "Plain Count K"; Integer) { FieldClass = FlowField; CalcFormula = count("DKR S None" where(Nk = field(K))); }
        field(45; "Plain Exist KF"; Boolean) { FieldClass = FlowField; CalcFormula = exist("DKR S None" where(Nk = field(KF))); }
        field(46; "Plain Lookup KF"; Decimal) { FieldClass = FlowField; CalcFormula = lookup("DKR S None".Amt where(Nk = field(KF))); }
        field(47; "Plain Min KF"; Decimal) { FieldClass = FlowField; CalcFormula = min("DKR S None".Amt where(Nk = field(KF))); }
        field(48; "Plain Max KF"; Decimal) { FieldClass = FlowField; CalcFormula = max("DKR S None".Amt where(Nk = field(KF))); }
        field(49; "Plain Average KF"; Decimal) { FieldClass = FlowField; CalcFormula = average("DKR S None".Amt where(Nk = field(KF))); }
        field(50; "Plain Sum KF"; Decimal) { FieldClass = FlowField; CalcFormula = sum("DKR S None".Amt where(Nk = field(KF))); }
        field(51; "Plain Count KF"; Integer) { FieldClass = FlowField; CalcFormula = count("DKR S None" where(Nk = field(KF))); }
        field(52; "NoKey Exist K"; Boolean) { FieldClass = FlowField; CalcFormula = exist("DKR S None" where(Loose = field(K))); }
        field(53; "NoKey Lookup K"; Decimal) { FieldClass = FlowField; CalcFormula = lookup("DKR S None".Amt where(Loose = field(K))); }
        field(54; "NoKey Min K"; Decimal) { FieldClass = FlowField; CalcFormula = min("DKR S None".Amt where(Loose = field(K))); }
        field(55; "NoKey Max K"; Decimal) { FieldClass = FlowField; CalcFormula = max("DKR S None".Amt where(Loose = field(K))); }
        field(56; "NoKey Average K"; Decimal) { FieldClass = FlowField; CalcFormula = average("DKR S None".Amt where(Loose = field(K))); }
        field(57; "NoKey Sum K"; Decimal) { FieldClass = FlowField; CalcFormula = sum("DKR S None".Amt where(Loose = field(K))); }
        field(58; "NoKey Count K"; Integer) { FieldClass = FlowField; CalcFormula = count("DKR S None" where(Loose = field(K))); }
        field(59; "NoKey Exist KF"; Boolean) { FieldClass = FlowField; CalcFormula = exist("DKR S None" where(Loose = field(KF))); }
        field(60; "NoKey Lookup KF"; Decimal) { FieldClass = FlowField; CalcFormula = lookup("DKR S None".Amt where(Loose = field(KF))); }
        field(61; "NoKey Min KF"; Decimal) { FieldClass = FlowField; CalcFormula = min("DKR S None".Amt where(Loose = field(KF))); }
        field(62; "NoKey Max KF"; Decimal) { FieldClass = FlowField; CalcFormula = max("DKR S None".Amt where(Loose = field(KF))); }
        field(63; "NoKey Average KF"; Decimal) { FieldClass = FlowField; CalcFormula = average("DKR S None".Amt where(Loose = field(KF))); }
        field(64; "NoKey Sum KF"; Decimal) { FieldClass = FlowField; CalcFormula = sum("DKR S None".Amt where(Loose = field(KF))); }
        field(65; "NoKey Count KF"; Integer) { FieldClass = FlowField; CalcFormula = count("DKR S None" where(Loose = field(KF))); }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 52381 "DKR FlowField Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure FlowField_LongValueCutToTwentyDecimals_FindsRowTwo()
    var
        Fix: Codeunit "DKR Fixture";
        H: Record "DKR Host";
    begin
        H.DeleteAll();
        H.Reset();
        Fix.Seed(Database::"DKR P None");
        H.Init();
        H.Id := 1;
        H.Insert();
        H.K := Fix.Long();
        H.CalcFields("Pk Exist K");
        Observer.Observe('Pk Exist K 28', Format(H."Pk Exist K", 0, 9));
        H.CalcFields("Pk Min K");
        Observer.Observe('Pk Min K 28', Format(H."Pk Min K", 0, 9));
        H.CalcFields("Pk Max K");
        Observer.Observe('Pk Max K 28', Format(H."Pk Max K", 0, 9));
        H.CalcFields("Pk Average K");
        Observer.Observe('Pk Average K 28', Format(H."Pk Average K", 0, 9));
        H.CalcFields("Pk Sum K");
        Observer.Observe('Pk Sum K 28', Format(H."Pk Sum K", 0, 9));
        H.CalcFields("Pk Count K");
        Observer.Observe('Pk Count K 28', Format(H."Pk Count K", 0, 9));
        H.DeleteAll();
        H.Reset();
        Fix.Seed(Database::"DKR P None");
        H.Init();
        H.Id := 1;
        H.Insert();
        H.SetRange(KF, Fix.Long());
        H.CalcFields("Pk Exist KF");
        Observer.Observe('Pk Exist KF 28', Format(H."Pk Exist KF", 0, 9));
        H.CalcFields("Pk Min KF");
        Observer.Observe('Pk Min KF 28', Format(H."Pk Min KF", 0, 9));
        H.CalcFields("Pk Max KF");
        Observer.Observe('Pk Max KF 28', Format(H."Pk Max KF", 0, 9));
        H.CalcFields("Pk Average KF");
        Observer.Observe('Pk Average KF 28', Format(H."Pk Average KF", 0, 9));
        H.CalcFields("Pk Sum KF");
        Observer.Observe('Pk Sum KF 28', Format(H."Pk Sum KF", 0, 9));
        H.CalcFields("Pk Count KF");
        Observer.Observe('Pk Count KF 28', Format(H."Pk Count KF", 0, 9));
        H.DeleteAll();
        H.Reset();
        Fix.Seed(Database::"DKR S None");
        H.Init();
        H.Id := 1;
        H.Insert();
        H.K := Fix.Long();
        H.CalcFields("Uq Exist K");
        Observer.Observe('Uq Exist K 28', Format(H."Uq Exist K", 0, 9));
        H.CalcFields("Uq Lookup K");
        Observer.Observe('Uq Lookup K 28', Format(H."Uq Lookup K", 0, 9));
        H.CalcFields("Uq Min K");
        Observer.Observe('Uq Min K 28', Format(H."Uq Min K", 0, 9));
        H.CalcFields("Uq Max K");
        Observer.Observe('Uq Max K 28', Format(H."Uq Max K", 0, 9));
        H.CalcFields("Uq Average K");
        Observer.Observe('Uq Average K 28', Format(H."Uq Average K", 0, 9));
        H.CalcFields("Uq Sum K");
        Observer.Observe('Uq Sum K 28', Format(H."Uq Sum K", 0, 9));
        H.CalcFields("Uq Count K");
        Observer.Observe('Uq Count K 28', Format(H."Uq Count K", 0, 9));
        H.DeleteAll();
        H.Reset();
        Fix.Seed(Database::"DKR S None");
        H.Init();
        H.Id := 1;
        H.Insert();
        H.SetRange(KF, Fix.Long());
        H.CalcFields("Uq Exist KF");
        Observer.Observe('Uq Exist KF 28', Format(H."Uq Exist KF", 0, 9));
        H.CalcFields("Uq Lookup KF");
        Observer.Observe('Uq Lookup KF 28', Format(H."Uq Lookup KF", 0, 9));
        H.CalcFields("Uq Min KF");
        Observer.Observe('Uq Min KF 28', Format(H."Uq Min KF", 0, 9));
        H.CalcFields("Uq Max KF");
        Observer.Observe('Uq Max KF 28', Format(H."Uq Max KF", 0, 9));
        H.CalcFields("Uq Average KF");
        Observer.Observe('Uq Average KF 28', Format(H."Uq Average KF", 0, 9));
        H.CalcFields("Uq Sum KF");
        Observer.Observe('Uq Sum KF 28', Format(H."Uq Sum KF", 0, 9));
        H.CalcFields("Uq Count KF");
        Observer.Observe('Uq Count KF 28', Format(H."Uq Count KF", 0, 9));
        H.DeleteAll();
        H.Reset();
        Fix.Seed(Database::"DKR S None");
        H.Init();
        H.Id := 1;
        H.Insert();
        H.K := Fix.Long();
        H.CalcFields("Plain Exist K");
        Observer.Observe('Plain Exist K 28', Format(H."Plain Exist K", 0, 9));
        H.CalcFields("Plain Lookup K");
        Observer.Observe('Plain Lookup K 28', Format(H."Plain Lookup K", 0, 9));
        H.CalcFields("Plain Min K");
        Observer.Observe('Plain Min K 28', Format(H."Plain Min K", 0, 9));
        H.CalcFields("Plain Max K");
        Observer.Observe('Plain Max K 28', Format(H."Plain Max K", 0, 9));
        H.CalcFields("Plain Average K");
        Observer.Observe('Plain Average K 28', Format(H."Plain Average K", 0, 9));
        H.CalcFields("Plain Sum K");
        Observer.Observe('Plain Sum K 28', Format(H."Plain Sum K", 0, 9));
        H.CalcFields("Plain Count K");
        Observer.Observe('Plain Count K 28', Format(H."Plain Count K", 0, 9));
        H.DeleteAll();
        H.Reset();
        Fix.Seed(Database::"DKR S None");
        H.Init();
        H.Id := 1;
        H.Insert();
        H.SetRange(KF, Fix.Long());
        H.CalcFields("Plain Exist KF");
        Observer.Observe('Plain Exist KF 28', Format(H."Plain Exist KF", 0, 9));
        H.CalcFields("Plain Lookup KF");
        Observer.Observe('Plain Lookup KF 28', Format(H."Plain Lookup KF", 0, 9));
        H.CalcFields("Plain Min KF");
        Observer.Observe('Plain Min KF 28', Format(H."Plain Min KF", 0, 9));
        H.CalcFields("Plain Max KF");
        Observer.Observe('Plain Max KF 28', Format(H."Plain Max KF", 0, 9));
        H.CalcFields("Plain Average KF");
        Observer.Observe('Plain Average KF 28', Format(H."Plain Average KF", 0, 9));
        H.CalcFields("Plain Sum KF");
        Observer.Observe('Plain Sum KF 28', Format(H."Plain Sum KF", 0, 9));
        H.CalcFields("Plain Count KF");
        Observer.Observe('Plain Count KF 28', Format(H."Plain Count KF", 0, 9));
        H.DeleteAll();
        H.Reset();
        Fix.Seed(Database::"DKR S None");
        H.Init();
        H.Id := 1;
        H.Insert();
        H.K := Fix.Long();
        H.CalcFields("NoKey Exist K");
        Observer.Observe('NoKey Exist K 28', Format(H."NoKey Exist K", 0, 9));
        H.CalcFields("NoKey Lookup K");
        Observer.Observe('NoKey Lookup K 28', Format(H."NoKey Lookup K", 0, 9));
        H.CalcFields("NoKey Min K");
        Observer.Observe('NoKey Min K 28', Format(H."NoKey Min K", 0, 9));
        H.CalcFields("NoKey Max K");
        Observer.Observe('NoKey Max K 28', Format(H."NoKey Max K", 0, 9));
        H.CalcFields("NoKey Average K");
        Observer.Observe('NoKey Average K 28', Format(H."NoKey Average K", 0, 9));
        H.CalcFields("NoKey Sum K");
        Observer.Observe('NoKey Sum K 28', Format(H."NoKey Sum K", 0, 9));
        H.CalcFields("NoKey Count K");
        Observer.Observe('NoKey Count K 28', Format(H."NoKey Count K", 0, 9));
        H.DeleteAll();
        H.Reset();
        Fix.Seed(Database::"DKR S None");
        H.Init();
        H.Id := 1;
        H.Insert();
        H.SetRange(KF, Fix.Long());
        H.CalcFields("NoKey Exist KF");
        Observer.Observe('NoKey Exist KF 28', Format(H."NoKey Exist KF", 0, 9));
        H.CalcFields("NoKey Lookup KF");
        Observer.Observe('NoKey Lookup KF 28', Format(H."NoKey Lookup KF", 0, 9));
        H.CalcFields("NoKey Min KF");
        Observer.Observe('NoKey Min KF 28', Format(H."NoKey Min KF", 0, 9));
        H.CalcFields("NoKey Max KF");
        Observer.Observe('NoKey Max KF 28', Format(H."NoKey Max KF", 0, 9));
        H.CalcFields("NoKey Average KF");
        Observer.Observe('NoKey Average KF 28', Format(H."NoKey Average KF", 0, 9));
        H.CalcFields("NoKey Sum KF");
        Observer.Observe('NoKey Sum KF 28', Format(H."NoKey Sum KF", 0, 9));
        H.CalcFields("NoKey Count KF");
        Observer.Observe('NoKey Count KF 28', Format(H."NoKey Count KF", 0, 9));
        Observer.Expect('Pk Exist K 28', 'true');
        Observer.Expect('Pk Min K 28', '10');
        Observer.Expect('Pk Max K 28', '10');
        Observer.Expect('Pk Average K 28', '10');
        Observer.Expect('Pk Sum K 28', '10');
        Observer.Expect('Pk Count K 28', '1');
        Observer.Expect('Pk Exist KF 28', 'true');
        Observer.Expect('Pk Min KF 28', '10');
        Observer.Expect('Pk Max KF 28', '10');
        Observer.Expect('Pk Average KF 28', '10');
        Observer.Expect('Pk Sum KF 28', '10');
        Observer.Expect('Pk Count KF 28', '1');
        Observer.Expect('Uq Exist K 28', 'true');
        Observer.Expect('Uq Lookup K 28', '10');
        Observer.Expect('Uq Min K 28', '10');
        Observer.Expect('Uq Max K 28', '10');
        Observer.Expect('Uq Average K 28', '10');
        Observer.Expect('Uq Sum K 28', '10');
        Observer.Expect('Uq Count K 28', '1');
        Observer.Expect('Uq Exist KF 28', 'true');
        Observer.Expect('Uq Lookup KF 28', '10');
        Observer.Expect('Uq Min KF 28', '10');
        Observer.Expect('Uq Max KF 28', '10');
        Observer.Expect('Uq Average KF 28', '10');
        Observer.Expect('Uq Sum KF 28', '10');
        Observer.Expect('Uq Count KF 28', '1');
        Observer.Expect('Plain Exist K 28', 'true');
        Observer.Expect('Plain Lookup K 28', '10');
        Observer.Expect('Plain Min K 28', '10');
        Observer.Expect('Plain Max K 28', '10');
        Observer.Expect('Plain Average K 28', '10');
        Observer.Expect('Plain Sum K 28', '10');
        Observer.Expect('Plain Count K 28', '1');
        Observer.Expect('Plain Exist KF 28', 'true');
        Observer.Expect('Plain Lookup KF 28', '10');
        Observer.Expect('Plain Min KF 28', '10');
        Observer.Expect('Plain Max KF 28', '10');
        Observer.Expect('Plain Average KF 28', '10');
        Observer.Expect('Plain Sum KF 28', '10');
        Observer.Expect('Plain Count KF 28', '1');
        Observer.Expect('NoKey Exist K 28', 'true');
        Observer.Expect('NoKey Lookup K 28', '10');
        Observer.Expect('NoKey Min K 28', '10');
        Observer.Expect('NoKey Max K 28', '10');
        Observer.Expect('NoKey Average K 28', '10');
        Observer.Expect('NoKey Sum K 28', '10');
        Observer.Expect('NoKey Count K 28', '1');
        Observer.Expect('NoKey Exist KF 28', 'true');
        Observer.Expect('NoKey Lookup KF 28', '10');
        Observer.Expect('NoKey Min KF 28', '10');
        Observer.Expect('NoKey Max KF 28', '10');
        Observer.Expect('NoKey Average KF 28', '10');
        Observer.Expect('NoKey Sum KF 28', '10');
        Observer.Expect('NoKey Count KF 28', '1');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldLookup_WholePrimaryKeyFindsNothing()
    var
        Fix: Codeunit "DKR Fixture";
        H: Record "DKR Host";
    begin
        H.DeleteAll();
        H.Reset();
        Fix.Seed(Database::"DKR P None");
        H.Init();
        H.Id := 1;
        H.Insert();
        H.K := Fix.Long();
        H.CalcFields("Pk Lookup K");
        Observer.Observe('Pk Lookup K 28', Format(H."Pk Lookup K", 0, 9));
        H.DeleteAll();
        H.Reset();
        Fix.Seed(Database::"DKR P None");
        H.Init();
        H.Id := 1;
        H.Insert();
        H.SetRange(KF, Fix.Long());
        H.CalcFields("Pk Lookup KF");
        Observer.Observe('Pk Lookup KF 28', Format(H."Pk Lookup KF", 0, 9));
        Observer.Expect('Pk Lookup K 28', '0');
        Observer.Expect('Pk Lookup KF 28', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FlowField_TwentyDecimalValue_FindsRowTwo()
    var
        Fix: Codeunit "DKR Fixture";
        H: Record "DKR Host";
    begin
        H.DeleteAll();
        H.Reset();
        Fix.Seed(Database::"DKR P None");
        H.Init();
        H.Id := 1;
        H.Insert();
        H.K := Fix.Hit();
        H.CalcFields("Pk Exist K");
        Observer.Observe('Pk Exist K 20', Format(H."Pk Exist K", 0, 9));
        H.CalcFields("Pk Lookup K");
        Observer.Observe('Pk Lookup K 20', Format(H."Pk Lookup K", 0, 9));
        H.CalcFields("Pk Min K");
        Observer.Observe('Pk Min K 20', Format(H."Pk Min K", 0, 9));
        H.CalcFields("Pk Max K");
        Observer.Observe('Pk Max K 20', Format(H."Pk Max K", 0, 9));
        H.CalcFields("Pk Average K");
        Observer.Observe('Pk Average K 20', Format(H."Pk Average K", 0, 9));
        H.CalcFields("Pk Sum K");
        Observer.Observe('Pk Sum K 20', Format(H."Pk Sum K", 0, 9));
        H.CalcFields("Pk Count K");
        Observer.Observe('Pk Count K 20', Format(H."Pk Count K", 0, 9));
        H.DeleteAll();
        H.Reset();
        Fix.Seed(Database::"DKR P None");
        H.Init();
        H.Id := 1;
        H.Insert();
        H.SetRange(KF, Fix.Hit());
        H.CalcFields("Pk Exist KF");
        Observer.Observe('Pk Exist KF 20', Format(H."Pk Exist KF", 0, 9));
        H.CalcFields("Pk Lookup KF");
        Observer.Observe('Pk Lookup KF 20', Format(H."Pk Lookup KF", 0, 9));
        H.CalcFields("Pk Min KF");
        Observer.Observe('Pk Min KF 20', Format(H."Pk Min KF", 0, 9));
        H.CalcFields("Pk Max KF");
        Observer.Observe('Pk Max KF 20', Format(H."Pk Max KF", 0, 9));
        H.CalcFields("Pk Average KF");
        Observer.Observe('Pk Average KF 20', Format(H."Pk Average KF", 0, 9));
        H.CalcFields("Pk Sum KF");
        Observer.Observe('Pk Sum KF 20', Format(H."Pk Sum KF", 0, 9));
        H.CalcFields("Pk Count KF");
        Observer.Observe('Pk Count KF 20', Format(H."Pk Count KF", 0, 9));
        H.DeleteAll();
        H.Reset();
        Fix.Seed(Database::"DKR S None");
        H.Init();
        H.Id := 1;
        H.Insert();
        H.K := Fix.Hit();
        H.CalcFields("Uq Exist K");
        Observer.Observe('Uq Exist K 20', Format(H."Uq Exist K", 0, 9));
        H.CalcFields("Uq Lookup K");
        Observer.Observe('Uq Lookup K 20', Format(H."Uq Lookup K", 0, 9));
        H.CalcFields("Uq Min K");
        Observer.Observe('Uq Min K 20', Format(H."Uq Min K", 0, 9));
        H.CalcFields("Uq Max K");
        Observer.Observe('Uq Max K 20', Format(H."Uq Max K", 0, 9));
        H.CalcFields("Uq Average K");
        Observer.Observe('Uq Average K 20', Format(H."Uq Average K", 0, 9));
        H.CalcFields("Uq Sum K");
        Observer.Observe('Uq Sum K 20', Format(H."Uq Sum K", 0, 9));
        H.CalcFields("Uq Count K");
        Observer.Observe('Uq Count K 20', Format(H."Uq Count K", 0, 9));
        H.DeleteAll();
        H.Reset();
        Fix.Seed(Database::"DKR S None");
        H.Init();
        H.Id := 1;
        H.Insert();
        H.SetRange(KF, Fix.Hit());
        H.CalcFields("Uq Exist KF");
        Observer.Observe('Uq Exist KF 20', Format(H."Uq Exist KF", 0, 9));
        H.CalcFields("Uq Lookup KF");
        Observer.Observe('Uq Lookup KF 20', Format(H."Uq Lookup KF", 0, 9));
        H.CalcFields("Uq Min KF");
        Observer.Observe('Uq Min KF 20', Format(H."Uq Min KF", 0, 9));
        H.CalcFields("Uq Max KF");
        Observer.Observe('Uq Max KF 20', Format(H."Uq Max KF", 0, 9));
        H.CalcFields("Uq Average KF");
        Observer.Observe('Uq Average KF 20', Format(H."Uq Average KF", 0, 9));
        H.CalcFields("Uq Sum KF");
        Observer.Observe('Uq Sum KF 20', Format(H."Uq Sum KF", 0, 9));
        H.CalcFields("Uq Count KF");
        Observer.Observe('Uq Count KF 20', Format(H."Uq Count KF", 0, 9));
        H.DeleteAll();
        H.Reset();
        Fix.Seed(Database::"DKR S None");
        H.Init();
        H.Id := 1;
        H.Insert();
        H.K := Fix.Hit();
        H.CalcFields("Plain Exist K");
        Observer.Observe('Plain Exist K 20', Format(H."Plain Exist K", 0, 9));
        H.CalcFields("Plain Lookup K");
        Observer.Observe('Plain Lookup K 20', Format(H."Plain Lookup K", 0, 9));
        H.CalcFields("Plain Min K");
        Observer.Observe('Plain Min K 20', Format(H."Plain Min K", 0, 9));
        H.CalcFields("Plain Max K");
        Observer.Observe('Plain Max K 20', Format(H."Plain Max K", 0, 9));
        H.CalcFields("Plain Average K");
        Observer.Observe('Plain Average K 20', Format(H."Plain Average K", 0, 9));
        H.CalcFields("Plain Sum K");
        Observer.Observe('Plain Sum K 20', Format(H."Plain Sum K", 0, 9));
        H.CalcFields("Plain Count K");
        Observer.Observe('Plain Count K 20', Format(H."Plain Count K", 0, 9));
        H.DeleteAll();
        H.Reset();
        Fix.Seed(Database::"DKR S None");
        H.Init();
        H.Id := 1;
        H.Insert();
        H.SetRange(KF, Fix.Hit());
        H.CalcFields("Plain Exist KF");
        Observer.Observe('Plain Exist KF 20', Format(H."Plain Exist KF", 0, 9));
        H.CalcFields("Plain Lookup KF");
        Observer.Observe('Plain Lookup KF 20', Format(H."Plain Lookup KF", 0, 9));
        H.CalcFields("Plain Min KF");
        Observer.Observe('Plain Min KF 20', Format(H."Plain Min KF", 0, 9));
        H.CalcFields("Plain Max KF");
        Observer.Observe('Plain Max KF 20', Format(H."Plain Max KF", 0, 9));
        H.CalcFields("Plain Average KF");
        Observer.Observe('Plain Average KF 20', Format(H."Plain Average KF", 0, 9));
        H.CalcFields("Plain Sum KF");
        Observer.Observe('Plain Sum KF 20', Format(H."Plain Sum KF", 0, 9));
        H.CalcFields("Plain Count KF");
        Observer.Observe('Plain Count KF 20', Format(H."Plain Count KF", 0, 9));
        H.DeleteAll();
        H.Reset();
        Fix.Seed(Database::"DKR S None");
        H.Init();
        H.Id := 1;
        H.Insert();
        H.K := Fix.Hit();
        H.CalcFields("NoKey Exist K");
        Observer.Observe('NoKey Exist K 20', Format(H."NoKey Exist K", 0, 9));
        H.CalcFields("NoKey Lookup K");
        Observer.Observe('NoKey Lookup K 20', Format(H."NoKey Lookup K", 0, 9));
        H.CalcFields("NoKey Min K");
        Observer.Observe('NoKey Min K 20', Format(H."NoKey Min K", 0, 9));
        H.CalcFields("NoKey Max K");
        Observer.Observe('NoKey Max K 20', Format(H."NoKey Max K", 0, 9));
        H.CalcFields("NoKey Average K");
        Observer.Observe('NoKey Average K 20', Format(H."NoKey Average K", 0, 9));
        H.CalcFields("NoKey Sum K");
        Observer.Observe('NoKey Sum K 20', Format(H."NoKey Sum K", 0, 9));
        H.CalcFields("NoKey Count K");
        Observer.Observe('NoKey Count K 20', Format(H."NoKey Count K", 0, 9));
        H.DeleteAll();
        H.Reset();
        Fix.Seed(Database::"DKR S None");
        H.Init();
        H.Id := 1;
        H.Insert();
        H.SetRange(KF, Fix.Hit());
        H.CalcFields("NoKey Exist KF");
        Observer.Observe('NoKey Exist KF 20', Format(H."NoKey Exist KF", 0, 9));
        H.CalcFields("NoKey Lookup KF");
        Observer.Observe('NoKey Lookup KF 20', Format(H."NoKey Lookup KF", 0, 9));
        H.CalcFields("NoKey Min KF");
        Observer.Observe('NoKey Min KF 20', Format(H."NoKey Min KF", 0, 9));
        H.CalcFields("NoKey Max KF");
        Observer.Observe('NoKey Max KF 20', Format(H."NoKey Max KF", 0, 9));
        H.CalcFields("NoKey Average KF");
        Observer.Observe('NoKey Average KF 20', Format(H."NoKey Average KF", 0, 9));
        H.CalcFields("NoKey Sum KF");
        Observer.Observe('NoKey Sum KF 20', Format(H."NoKey Sum KF", 0, 9));
        H.CalcFields("NoKey Count KF");
        Observer.Observe('NoKey Count KF 20', Format(H."NoKey Count KF", 0, 9));
        Observer.Expect('Pk Exist K 20', 'true');
        Observer.Expect('Pk Lookup K 20', '10');
        Observer.Expect('Pk Min K 20', '10');
        Observer.Expect('Pk Max K 20', '10');
        Observer.Expect('Pk Average K 20', '10');
        Observer.Expect('Pk Sum K 20', '10');
        Observer.Expect('Pk Count K 20', '1');
        Observer.Expect('Pk Exist KF 20', 'true');
        Observer.Expect('Pk Lookup KF 20', '10');
        Observer.Expect('Pk Min KF 20', '10');
        Observer.Expect('Pk Max KF 20', '10');
        Observer.Expect('Pk Average KF 20', '10');
        Observer.Expect('Pk Sum KF 20', '10');
        Observer.Expect('Pk Count KF 20', '1');
        Observer.Expect('Uq Exist K 20', 'true');
        Observer.Expect('Uq Lookup K 20', '10');
        Observer.Expect('Uq Min K 20', '10');
        Observer.Expect('Uq Max K 20', '10');
        Observer.Expect('Uq Average K 20', '10');
        Observer.Expect('Uq Sum K 20', '10');
        Observer.Expect('Uq Count K 20', '1');
        Observer.Expect('Uq Exist KF 20', 'true');
        Observer.Expect('Uq Lookup KF 20', '10');
        Observer.Expect('Uq Min KF 20', '10');
        Observer.Expect('Uq Max KF 20', '10');
        Observer.Expect('Uq Average KF 20', '10');
        Observer.Expect('Uq Sum KF 20', '10');
        Observer.Expect('Uq Count KF 20', '1');
        Observer.Expect('Plain Exist K 20', 'true');
        Observer.Expect('Plain Lookup K 20', '10');
        Observer.Expect('Plain Min K 20', '10');
        Observer.Expect('Plain Max K 20', '10');
        Observer.Expect('Plain Average K 20', '10');
        Observer.Expect('Plain Sum K 20', '10');
        Observer.Expect('Plain Count K 20', '1');
        Observer.Expect('Plain Exist KF 20', 'true');
        Observer.Expect('Plain Lookup KF 20', '10');
        Observer.Expect('Plain Min KF 20', '10');
        Observer.Expect('Plain Max KF 20', '10');
        Observer.Expect('Plain Average KF 20', '10');
        Observer.Expect('Plain Sum KF 20', '10');
        Observer.Expect('Plain Count KF 20', '1');
        Observer.Expect('NoKey Exist K 20', 'true');
        Observer.Expect('NoKey Lookup K 20', '10');
        Observer.Expect('NoKey Min K 20', '10');
        Observer.Expect('NoKey Max K 20', '10');
        Observer.Expect('NoKey Average K 20', '10');
        Observer.Expect('NoKey Sum K 20', '10');
        Observer.Expect('NoKey Count K 20', '1');
        Observer.Expect('NoKey Exist KF 20', 'true');
        Observer.Expect('NoKey Lookup KF 20', '10');
        Observer.Expect('NoKey Min KF 20', '10');
        Observer.Expect('NoKey Max KF 20', '10');
        Observer.Expect('NoKey Average KF 20', '10');
        Observer.Expect('NoKey Sum KF 20', '10');
        Observer.Expect('NoKey Count KF 20', '1');
        Observer.Verify();
    end;
}
