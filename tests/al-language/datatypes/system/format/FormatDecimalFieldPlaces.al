// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-format-joker-integer-integer-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a local BC 28.5 service tier. The corpus CI matrix confirms.
// BC versions: 27, 28, 29 (the amount fields of AutoFormatType 1 on 28 and 29 only: below, they round no value)
// Probe for al-runner issue 10643 (pull request 10661, review round 7): Format of a Decimal field with DecimalPlaces 0:0, 2:2, 3:5 or 0:5, or with AutoFormatType 1, 2 or 10, in a length of 0 to 10 and 16, in the standard format 0 and 9.
// Fact: the text the field has at length 0 is right-aligned in a positive length and cut to its first characters when it is longer.
table 66267 "LT DMR Fld Places"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; DP00; Decimal) { DecimalPlaces = 0 : 0; }
        field(3; DP22; Decimal) { DecimalPlaces = 2 : 2; }
        field(4; DP35; Decimal) { DecimalPlaces = 3 : 5; }
        field(5; DP05; Decimal) { DecimalPlaces = 0 : 5; }
        field(6; Amt1; Decimal) { AutoFormatType = 1; }
        field(7; Amt1B; Decimal) { AutoFormatType = 1; AutoFormatExpression = ''; }
        field(8; Unit2; Decimal) { AutoFormatType = 2; }
        field(9; Cust10; Decimal) { AutoFormatType = 10; AutoFormatExpression = '<Precision,1:1><Standard Format,0>'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 90897 "LT DMR Format Fld Places"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Fld_DP00_Pos()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Places";
    begin
        Rec.DP00 := 12.3456;
        Observer.Observe('f0len0', '[' + Format(Rec.DP00, 0, 0) + ']');
        Observer.Observe('f0len1', '[' + Format(Rec.DP00, 1, 0) + ']');
        Observer.Observe('f0len2', '[' + Format(Rec.DP00, 2, 0) + ']');
        Observer.Observe('f0len3', '[' + Format(Rec.DP00, 3, 0) + ']');
        Observer.Observe('f0len4', '[' + Format(Rec.DP00, 4, 0) + ']');
        Observer.Observe('f0len5', '[' + Format(Rec.DP00, 5, 0) + ']');
        Observer.Observe('f0len6', '[' + Format(Rec.DP00, 6, 0) + ']');
        Observer.Observe('f0len7', '[' + Format(Rec.DP00, 7, 0) + ']');
        Observer.Observe('f0len8', '[' + Format(Rec.DP00, 8, 0) + ']');
        Observer.Observe('f0len9', '[' + Format(Rec.DP00, 9, 0) + ']');
        Observer.Observe('f0len10', '[' + Format(Rec.DP00, 10, 0) + ']');
        Observer.Observe('f0len16', '[' + Format(Rec.DP00, 16, 0) + ']');
        Observer.Observe('f9len0', '[' + Format(Rec.DP00, 0, 9) + ']');
        Observer.Observe('f9len1', '[' + Format(Rec.DP00, 1, 9) + ']');
        Observer.Observe('f9len2', '[' + Format(Rec.DP00, 2, 9) + ']');
        Observer.Observe('f9len3', '[' + Format(Rec.DP00, 3, 9) + ']');
        Observer.Observe('f9len4', '[' + Format(Rec.DP00, 4, 9) + ']');
        Observer.Observe('f9len5', '[' + Format(Rec.DP00, 5, 9) + ']');
        Observer.Observe('f9len6', '[' + Format(Rec.DP00, 6, 9) + ']');
        Observer.Observe('f9len7', '[' + Format(Rec.DP00, 7, 9) + ']');
        Observer.Observe('f9len8', '[' + Format(Rec.DP00, 8, 9) + ']');
        Observer.Observe('f9len9', '[' + Format(Rec.DP00, 9, 9) + ']');
        Observer.Observe('f9len10', '[' + Format(Rec.DP00, 10, 9) + ']');
        Observer.Observe('f9len16', '[' + Format(Rec.DP00, 16, 9) + ']');
        Observer.Expect('f0len0', '[12]');
        Observer.Expect('f0len1', '[1]');
        Observer.Expect('f0len2', '[12]');
        Observer.Expect('f0len3', '[ 12]');
        Observer.Expect('f0len4', '[  12]');
        Observer.Expect('f0len5', '[   12]');
        Observer.Expect('f0len6', '[    12]');
        Observer.Expect('f0len7', '[     12]');
        Observer.Expect('f0len8', '[      12]');
        Observer.Expect('f0len9', '[       12]');
        Observer.Expect('f0len10', '[        12]');
        Observer.Expect('f0len16', '[              12]');
        Observer.Expect('f9len0', '[12]');
        Observer.Expect('f9len1', '[1]');
        Observer.Expect('f9len2', '[12]');
        Observer.Expect('f9len3', '[ 12]');
        Observer.Expect('f9len4', '[  12]');
        Observer.Expect('f9len5', '[   12]');
        Observer.Expect('f9len6', '[    12]');
        Observer.Expect('f9len7', '[     12]');
        Observer.Expect('f9len8', '[      12]');
        Observer.Expect('f9len9', '[       12]');
        Observer.Expect('f9len10', '[        12]');
        Observer.Expect('f9len16', '[              12]');
        Observer.Verify();
    end;

    [Test]
    procedure Fld_DP00_Neg()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Places";
    begin
        Rec.DP00 := -12.3456;
        Observer.Observe('f0len0', '[' + Format(Rec.DP00, 0, 0) + ']');
        Observer.Observe('f0len1', '[' + Format(Rec.DP00, 1, 0) + ']');
        Observer.Observe('f0len2', '[' + Format(Rec.DP00, 2, 0) + ']');
        Observer.Observe('f0len3', '[' + Format(Rec.DP00, 3, 0) + ']');
        Observer.Observe('f0len4', '[' + Format(Rec.DP00, 4, 0) + ']');
        Observer.Observe('f0len5', '[' + Format(Rec.DP00, 5, 0) + ']');
        Observer.Observe('f0len6', '[' + Format(Rec.DP00, 6, 0) + ']');
        Observer.Observe('f0len7', '[' + Format(Rec.DP00, 7, 0) + ']');
        Observer.Observe('f0len8', '[' + Format(Rec.DP00, 8, 0) + ']');
        Observer.Observe('f0len9', '[' + Format(Rec.DP00, 9, 0) + ']');
        Observer.Observe('f0len10', '[' + Format(Rec.DP00, 10, 0) + ']');
        Observer.Observe('f0len16', '[' + Format(Rec.DP00, 16, 0) + ']');
        Observer.Observe('f9len0', '[' + Format(Rec.DP00, 0, 9) + ']');
        Observer.Observe('f9len1', '[' + Format(Rec.DP00, 1, 9) + ']');
        Observer.Observe('f9len2', '[' + Format(Rec.DP00, 2, 9) + ']');
        Observer.Observe('f9len3', '[' + Format(Rec.DP00, 3, 9) + ']');
        Observer.Observe('f9len4', '[' + Format(Rec.DP00, 4, 9) + ']');
        Observer.Observe('f9len5', '[' + Format(Rec.DP00, 5, 9) + ']');
        Observer.Observe('f9len6', '[' + Format(Rec.DP00, 6, 9) + ']');
        Observer.Observe('f9len7', '[' + Format(Rec.DP00, 7, 9) + ']');
        Observer.Observe('f9len8', '[' + Format(Rec.DP00, 8, 9) + ']');
        Observer.Observe('f9len9', '[' + Format(Rec.DP00, 9, 9) + ']');
        Observer.Observe('f9len10', '[' + Format(Rec.DP00, 10, 9) + ']');
        Observer.Observe('f9len16', '[' + Format(Rec.DP00, 16, 9) + ']');
        Observer.Expect('f0len0', '[-12]');
        Observer.Expect('f0len1', '[-]');
        Observer.Expect('f0len2', '[-1]');
        Observer.Expect('f0len3', '[-12]');
        Observer.Expect('f0len4', '[ -12]');
        Observer.Expect('f0len5', '[  -12]');
        Observer.Expect('f0len6', '[   -12]');
        Observer.Expect('f0len7', '[    -12]');
        Observer.Expect('f0len8', '[     -12]');
        Observer.Expect('f0len9', '[      -12]');
        Observer.Expect('f0len10', '[       -12]');
        Observer.Expect('f0len16', '[             -12]');
        Observer.Expect('f9len0', '[-12]');
        Observer.Expect('f9len1', '[-]');
        Observer.Expect('f9len2', '[-1]');
        Observer.Expect('f9len3', '[-12]');
        Observer.Expect('f9len4', '[ -12]');
        Observer.Expect('f9len5', '[  -12]');
        Observer.Expect('f9len6', '[   -12]');
        Observer.Expect('f9len7', '[    -12]');
        Observer.Expect('f9len8', '[     -12]');
        Observer.Expect('f9len9', '[      -12]');
        Observer.Expect('f9len10', '[       -12]');
        Observer.Expect('f9len16', '[             -12]');
        Observer.Verify();
    end;

    [Test]
    procedure Fld_DP00_Zero()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Places";
    begin
        Rec.DP00 := 0;
        Observer.Observe('f0len0', '[' + Format(Rec.DP00, 0, 0) + ']');
        Observer.Observe('f0len1', '[' + Format(Rec.DP00, 1, 0) + ']');
        Observer.Observe('f0len2', '[' + Format(Rec.DP00, 2, 0) + ']');
        Observer.Observe('f0len3', '[' + Format(Rec.DP00, 3, 0) + ']');
        Observer.Observe('f0len4', '[' + Format(Rec.DP00, 4, 0) + ']');
        Observer.Observe('f0len5', '[' + Format(Rec.DP00, 5, 0) + ']');
        Observer.Observe('f0len6', '[' + Format(Rec.DP00, 6, 0) + ']');
        Observer.Observe('f0len7', '[' + Format(Rec.DP00, 7, 0) + ']');
        Observer.Observe('f0len8', '[' + Format(Rec.DP00, 8, 0) + ']');
        Observer.Observe('f0len9', '[' + Format(Rec.DP00, 9, 0) + ']');
        Observer.Observe('f0len10', '[' + Format(Rec.DP00, 10, 0) + ']');
        Observer.Observe('f0len16', '[' + Format(Rec.DP00, 16, 0) + ']');
        Observer.Observe('f9len0', '[' + Format(Rec.DP00, 0, 9) + ']');
        Observer.Observe('f9len1', '[' + Format(Rec.DP00, 1, 9) + ']');
        Observer.Observe('f9len2', '[' + Format(Rec.DP00, 2, 9) + ']');
        Observer.Observe('f9len3', '[' + Format(Rec.DP00, 3, 9) + ']');
        Observer.Observe('f9len4', '[' + Format(Rec.DP00, 4, 9) + ']');
        Observer.Observe('f9len5', '[' + Format(Rec.DP00, 5, 9) + ']');
        Observer.Observe('f9len6', '[' + Format(Rec.DP00, 6, 9) + ']');
        Observer.Observe('f9len7', '[' + Format(Rec.DP00, 7, 9) + ']');
        Observer.Observe('f9len8', '[' + Format(Rec.DP00, 8, 9) + ']');
        Observer.Observe('f9len9', '[' + Format(Rec.DP00, 9, 9) + ']');
        Observer.Observe('f9len10', '[' + Format(Rec.DP00, 10, 9) + ']');
        Observer.Observe('f9len16', '[' + Format(Rec.DP00, 16, 9) + ']');
        Observer.Expect('f0len0', '[0]');
        Observer.Expect('f0len1', '[0]');
        Observer.Expect('f0len2', '[ 0]');
        Observer.Expect('f0len3', '[  0]');
        Observer.Expect('f0len4', '[   0]');
        Observer.Expect('f0len5', '[    0]');
        Observer.Expect('f0len6', '[     0]');
        Observer.Expect('f0len7', '[      0]');
        Observer.Expect('f0len8', '[       0]');
        Observer.Expect('f0len9', '[        0]');
        Observer.Expect('f0len10', '[         0]');
        Observer.Expect('f0len16', '[               0]');
        Observer.Expect('f9len0', '[0]');
        Observer.Expect('f9len1', '[0]');
        Observer.Expect('f9len2', '[ 0]');
        Observer.Expect('f9len3', '[  0]');
        Observer.Expect('f9len4', '[   0]');
        Observer.Expect('f9len5', '[    0]');
        Observer.Expect('f9len6', '[     0]');
        Observer.Expect('f9len7', '[      0]');
        Observer.Expect('f9len8', '[       0]');
        Observer.Expect('f9len9', '[        0]');
        Observer.Expect('f9len10', '[         0]');
        Observer.Expect('f9len16', '[               0]');
        Observer.Verify();
    end;

    [Test]
    procedure Fld_DP22_Pos()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Places";
    begin
        Rec.DP22 := 12.3456;
        Observer.Observe('f0len0', '[' + Format(Rec.DP22, 0, 0) + ']');
        Observer.Observe('f0len1', '[' + Format(Rec.DP22, 1, 0) + ']');
        Observer.Observe('f0len2', '[' + Format(Rec.DP22, 2, 0) + ']');
        Observer.Observe('f0len3', '[' + Format(Rec.DP22, 3, 0) + ']');
        Observer.Observe('f0len4', '[' + Format(Rec.DP22, 4, 0) + ']');
        Observer.Observe('f0len5', '[' + Format(Rec.DP22, 5, 0) + ']');
        Observer.Observe('f0len6', '[' + Format(Rec.DP22, 6, 0) + ']');
        Observer.Observe('f0len7', '[' + Format(Rec.DP22, 7, 0) + ']');
        Observer.Observe('f0len8', '[' + Format(Rec.DP22, 8, 0) + ']');
        Observer.Observe('f0len9', '[' + Format(Rec.DP22, 9, 0) + ']');
        Observer.Observe('f0len10', '[' + Format(Rec.DP22, 10, 0) + ']');
        Observer.Observe('f0len16', '[' + Format(Rec.DP22, 16, 0) + ']');
        Observer.Observe('f9len0', '[' + Format(Rec.DP22, 0, 9) + ']');
        Observer.Observe('f9len1', '[' + Format(Rec.DP22, 1, 9) + ']');
        Observer.Observe('f9len2', '[' + Format(Rec.DP22, 2, 9) + ']');
        Observer.Observe('f9len3', '[' + Format(Rec.DP22, 3, 9) + ']');
        Observer.Observe('f9len4', '[' + Format(Rec.DP22, 4, 9) + ']');
        Observer.Observe('f9len5', '[' + Format(Rec.DP22, 5, 9) + ']');
        Observer.Observe('f9len6', '[' + Format(Rec.DP22, 6, 9) + ']');
        Observer.Observe('f9len7', '[' + Format(Rec.DP22, 7, 9) + ']');
        Observer.Observe('f9len8', '[' + Format(Rec.DP22, 8, 9) + ']');
        Observer.Observe('f9len9', '[' + Format(Rec.DP22, 9, 9) + ']');
        Observer.Observe('f9len10', '[' + Format(Rec.DP22, 10, 9) + ']');
        Observer.Observe('f9len16', '[' + Format(Rec.DP22, 16, 9) + ']');
        Observer.Expect('f0len0', '[12.35]');
        Observer.Expect('f0len1', '[1]');
        Observer.Expect('f0len2', '[12]');
        Observer.Expect('f0len3', '[12.]');
        Observer.Expect('f0len4', '[12.3]');
        Observer.Expect('f0len5', '[12.35]');
        Observer.Expect('f0len6', '[ 12.35]');
        Observer.Expect('f0len7', '[  12.35]');
        Observer.Expect('f0len8', '[   12.35]');
        Observer.Expect('f0len9', '[    12.35]');
        Observer.Expect('f0len10', '[     12.35]');
        Observer.Expect('f0len16', '[           12.35]');
        Observer.Expect('f9len0', '[12.35]');
        Observer.Expect('f9len1', '[1]');
        Observer.Expect('f9len2', '[12]');
        Observer.Expect('f9len3', '[12.]');
        Observer.Expect('f9len4', '[12.3]');
        Observer.Expect('f9len5', '[12.35]');
        Observer.Expect('f9len6', '[ 12.35]');
        Observer.Expect('f9len7', '[  12.35]');
        Observer.Expect('f9len8', '[   12.35]');
        Observer.Expect('f9len9', '[    12.35]');
        Observer.Expect('f9len10', '[     12.35]');
        Observer.Expect('f9len16', '[           12.35]');
        Observer.Verify();
    end;

    [Test]
    procedure Fld_DP22_Neg()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Places";
    begin
        Rec.DP22 := -12.3456;
        Observer.Observe('f0len0', '[' + Format(Rec.DP22, 0, 0) + ']');
        Observer.Observe('f0len1', '[' + Format(Rec.DP22, 1, 0) + ']');
        Observer.Observe('f0len2', '[' + Format(Rec.DP22, 2, 0) + ']');
        Observer.Observe('f0len3', '[' + Format(Rec.DP22, 3, 0) + ']');
        Observer.Observe('f0len4', '[' + Format(Rec.DP22, 4, 0) + ']');
        Observer.Observe('f0len5', '[' + Format(Rec.DP22, 5, 0) + ']');
        Observer.Observe('f0len6', '[' + Format(Rec.DP22, 6, 0) + ']');
        Observer.Observe('f0len7', '[' + Format(Rec.DP22, 7, 0) + ']');
        Observer.Observe('f0len8', '[' + Format(Rec.DP22, 8, 0) + ']');
        Observer.Observe('f0len9', '[' + Format(Rec.DP22, 9, 0) + ']');
        Observer.Observe('f0len10', '[' + Format(Rec.DP22, 10, 0) + ']');
        Observer.Observe('f0len16', '[' + Format(Rec.DP22, 16, 0) + ']');
        Observer.Observe('f9len0', '[' + Format(Rec.DP22, 0, 9) + ']');
        Observer.Observe('f9len1', '[' + Format(Rec.DP22, 1, 9) + ']');
        Observer.Observe('f9len2', '[' + Format(Rec.DP22, 2, 9) + ']');
        Observer.Observe('f9len3', '[' + Format(Rec.DP22, 3, 9) + ']');
        Observer.Observe('f9len4', '[' + Format(Rec.DP22, 4, 9) + ']');
        Observer.Observe('f9len5', '[' + Format(Rec.DP22, 5, 9) + ']');
        Observer.Observe('f9len6', '[' + Format(Rec.DP22, 6, 9) + ']');
        Observer.Observe('f9len7', '[' + Format(Rec.DP22, 7, 9) + ']');
        Observer.Observe('f9len8', '[' + Format(Rec.DP22, 8, 9) + ']');
        Observer.Observe('f9len9', '[' + Format(Rec.DP22, 9, 9) + ']');
        Observer.Observe('f9len10', '[' + Format(Rec.DP22, 10, 9) + ']');
        Observer.Observe('f9len16', '[' + Format(Rec.DP22, 16, 9) + ']');
        Observer.Expect('f0len0', '[-12.35]');
        Observer.Expect('f0len1', '[-]');
        Observer.Expect('f0len2', '[-1]');
        Observer.Expect('f0len3', '[-12]');
        Observer.Expect('f0len4', '[-12.]');
        Observer.Expect('f0len5', '[-12.3]');
        Observer.Expect('f0len6', '[-12.35]');
        Observer.Expect('f0len7', '[ -12.35]');
        Observer.Expect('f0len8', '[  -12.35]');
        Observer.Expect('f0len9', '[   -12.35]');
        Observer.Expect('f0len10', '[    -12.35]');
        Observer.Expect('f0len16', '[          -12.35]');
        Observer.Expect('f9len0', '[-12.35]');
        Observer.Expect('f9len1', '[-]');
        Observer.Expect('f9len2', '[-1]');
        Observer.Expect('f9len3', '[-12]');
        Observer.Expect('f9len4', '[-12.]');
        Observer.Expect('f9len5', '[-12.3]');
        Observer.Expect('f9len6', '[-12.35]');
        Observer.Expect('f9len7', '[ -12.35]');
        Observer.Expect('f9len8', '[  -12.35]');
        Observer.Expect('f9len9', '[   -12.35]');
        Observer.Expect('f9len10', '[    -12.35]');
        Observer.Expect('f9len16', '[          -12.35]');
        Observer.Verify();
    end;

    [Test]
    procedure Fld_DP22_Zero()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Places";
    begin
        Rec.DP22 := 0;
        Observer.Observe('f0len0', '[' + Format(Rec.DP22, 0, 0) + ']');
        Observer.Observe('f0len1', '[' + Format(Rec.DP22, 1, 0) + ']');
        Observer.Observe('f0len2', '[' + Format(Rec.DP22, 2, 0) + ']');
        Observer.Observe('f0len3', '[' + Format(Rec.DP22, 3, 0) + ']');
        Observer.Observe('f0len4', '[' + Format(Rec.DP22, 4, 0) + ']');
        Observer.Observe('f0len5', '[' + Format(Rec.DP22, 5, 0) + ']');
        Observer.Observe('f0len6', '[' + Format(Rec.DP22, 6, 0) + ']');
        Observer.Observe('f0len7', '[' + Format(Rec.DP22, 7, 0) + ']');
        Observer.Observe('f0len8', '[' + Format(Rec.DP22, 8, 0) + ']');
        Observer.Observe('f0len9', '[' + Format(Rec.DP22, 9, 0) + ']');
        Observer.Observe('f0len10', '[' + Format(Rec.DP22, 10, 0) + ']');
        Observer.Observe('f0len16', '[' + Format(Rec.DP22, 16, 0) + ']');
        Observer.Observe('f9len0', '[' + Format(Rec.DP22, 0, 9) + ']');
        Observer.Observe('f9len1', '[' + Format(Rec.DP22, 1, 9) + ']');
        Observer.Observe('f9len2', '[' + Format(Rec.DP22, 2, 9) + ']');
        Observer.Observe('f9len3', '[' + Format(Rec.DP22, 3, 9) + ']');
        Observer.Observe('f9len4', '[' + Format(Rec.DP22, 4, 9) + ']');
        Observer.Observe('f9len5', '[' + Format(Rec.DP22, 5, 9) + ']');
        Observer.Observe('f9len6', '[' + Format(Rec.DP22, 6, 9) + ']');
        Observer.Observe('f9len7', '[' + Format(Rec.DP22, 7, 9) + ']');
        Observer.Observe('f9len8', '[' + Format(Rec.DP22, 8, 9) + ']');
        Observer.Observe('f9len9', '[' + Format(Rec.DP22, 9, 9) + ']');
        Observer.Observe('f9len10', '[' + Format(Rec.DP22, 10, 9) + ']');
        Observer.Observe('f9len16', '[' + Format(Rec.DP22, 16, 9) + ']');
        Observer.Expect('f0len0', '[0.00]');
        Observer.Expect('f0len1', '[0]');
        Observer.Expect('f0len2', '[0.]');
        Observer.Expect('f0len3', '[0.0]');
        Observer.Expect('f0len4', '[0.00]');
        Observer.Expect('f0len5', '[ 0.00]');
        Observer.Expect('f0len6', '[  0.00]');
        Observer.Expect('f0len7', '[   0.00]');
        Observer.Expect('f0len8', '[    0.00]');
        Observer.Expect('f0len9', '[     0.00]');
        Observer.Expect('f0len10', '[      0.00]');
        Observer.Expect('f0len16', '[            0.00]');
        Observer.Expect('f9len0', '[0.00]');
        Observer.Expect('f9len1', '[0]');
        Observer.Expect('f9len2', '[0.]');
        Observer.Expect('f9len3', '[0.0]');
        Observer.Expect('f9len4', '[0.00]');
        Observer.Expect('f9len5', '[ 0.00]');
        Observer.Expect('f9len6', '[  0.00]');
        Observer.Expect('f9len7', '[   0.00]');
        Observer.Expect('f9len8', '[    0.00]');
        Observer.Expect('f9len9', '[     0.00]');
        Observer.Expect('f9len10', '[      0.00]');
        Observer.Expect('f9len16', '[            0.00]');
        Observer.Verify();
    end;

    [Test]
    procedure Fld_DP35_Pos()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Places";
    begin
        Rec.DP35 := 12.3456;
        Observer.Observe('f0len0', '[' + Format(Rec.DP35, 0, 0) + ']');
        Observer.Observe('f0len1', '[' + Format(Rec.DP35, 1, 0) + ']');
        Observer.Observe('f0len2', '[' + Format(Rec.DP35, 2, 0) + ']');
        Observer.Observe('f0len3', '[' + Format(Rec.DP35, 3, 0) + ']');
        Observer.Observe('f0len4', '[' + Format(Rec.DP35, 4, 0) + ']');
        Observer.Observe('f0len5', '[' + Format(Rec.DP35, 5, 0) + ']');
        Observer.Observe('f0len6', '[' + Format(Rec.DP35, 6, 0) + ']');
        Observer.Observe('f0len7', '[' + Format(Rec.DP35, 7, 0) + ']');
        Observer.Observe('f0len8', '[' + Format(Rec.DP35, 8, 0) + ']');
        Observer.Observe('f0len9', '[' + Format(Rec.DP35, 9, 0) + ']');
        Observer.Observe('f0len10', '[' + Format(Rec.DP35, 10, 0) + ']');
        Observer.Observe('f0len16', '[' + Format(Rec.DP35, 16, 0) + ']');
        Observer.Observe('f9len0', '[' + Format(Rec.DP35, 0, 9) + ']');
        Observer.Observe('f9len1', '[' + Format(Rec.DP35, 1, 9) + ']');
        Observer.Observe('f9len2', '[' + Format(Rec.DP35, 2, 9) + ']');
        Observer.Observe('f9len3', '[' + Format(Rec.DP35, 3, 9) + ']');
        Observer.Observe('f9len4', '[' + Format(Rec.DP35, 4, 9) + ']');
        Observer.Observe('f9len5', '[' + Format(Rec.DP35, 5, 9) + ']');
        Observer.Observe('f9len6', '[' + Format(Rec.DP35, 6, 9) + ']');
        Observer.Observe('f9len7', '[' + Format(Rec.DP35, 7, 9) + ']');
        Observer.Observe('f9len8', '[' + Format(Rec.DP35, 8, 9) + ']');
        Observer.Observe('f9len9', '[' + Format(Rec.DP35, 9, 9) + ']');
        Observer.Observe('f9len10', '[' + Format(Rec.DP35, 10, 9) + ']');
        Observer.Observe('f9len16', '[' + Format(Rec.DP35, 16, 9) + ']');
        Observer.Expect('f0len0', '[12.3456]');
        Observer.Expect('f0len1', '[1]');
        Observer.Expect('f0len2', '[12]');
        Observer.Expect('f0len3', '[12.]');
        Observer.Expect('f0len4', '[12.3]');
        Observer.Expect('f0len5', '[12.34]');
        Observer.Expect('f0len6', '[12.345]');
        Observer.Expect('f0len7', '[12.3456]');
        Observer.Expect('f0len8', '[ 12.3456]');
        Observer.Expect('f0len9', '[  12.3456]');
        Observer.Expect('f0len10', '[   12.3456]');
        Observer.Expect('f0len16', '[         12.3456]');
        Observer.Expect('f9len0', '[12.3456]');
        Observer.Expect('f9len1', '[1]');
        Observer.Expect('f9len2', '[12]');
        Observer.Expect('f9len3', '[12.]');
        Observer.Expect('f9len4', '[12.3]');
        Observer.Expect('f9len5', '[12.34]');
        Observer.Expect('f9len6', '[12.345]');
        Observer.Expect('f9len7', '[12.3456]');
        Observer.Expect('f9len8', '[ 12.3456]');
        Observer.Expect('f9len9', '[  12.3456]');
        Observer.Expect('f9len10', '[   12.3456]');
        Observer.Expect('f9len16', '[         12.3456]');
        Observer.Verify();
    end;

    [Test]
    procedure Fld_DP35_Neg()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Places";
    begin
        Rec.DP35 := -12.3456;
        Observer.Observe('f0len0', '[' + Format(Rec.DP35, 0, 0) + ']');
        Observer.Observe('f0len1', '[' + Format(Rec.DP35, 1, 0) + ']');
        Observer.Observe('f0len2', '[' + Format(Rec.DP35, 2, 0) + ']');
        Observer.Observe('f0len3', '[' + Format(Rec.DP35, 3, 0) + ']');
        Observer.Observe('f0len4', '[' + Format(Rec.DP35, 4, 0) + ']');
        Observer.Observe('f0len5', '[' + Format(Rec.DP35, 5, 0) + ']');
        Observer.Observe('f0len6', '[' + Format(Rec.DP35, 6, 0) + ']');
        Observer.Observe('f0len7', '[' + Format(Rec.DP35, 7, 0) + ']');
        Observer.Observe('f0len8', '[' + Format(Rec.DP35, 8, 0) + ']');
        Observer.Observe('f0len9', '[' + Format(Rec.DP35, 9, 0) + ']');
        Observer.Observe('f0len10', '[' + Format(Rec.DP35, 10, 0) + ']');
        Observer.Observe('f0len16', '[' + Format(Rec.DP35, 16, 0) + ']');
        Observer.Observe('f9len0', '[' + Format(Rec.DP35, 0, 9) + ']');
        Observer.Observe('f9len1', '[' + Format(Rec.DP35, 1, 9) + ']');
        Observer.Observe('f9len2', '[' + Format(Rec.DP35, 2, 9) + ']');
        Observer.Observe('f9len3', '[' + Format(Rec.DP35, 3, 9) + ']');
        Observer.Observe('f9len4', '[' + Format(Rec.DP35, 4, 9) + ']');
        Observer.Observe('f9len5', '[' + Format(Rec.DP35, 5, 9) + ']');
        Observer.Observe('f9len6', '[' + Format(Rec.DP35, 6, 9) + ']');
        Observer.Observe('f9len7', '[' + Format(Rec.DP35, 7, 9) + ']');
        Observer.Observe('f9len8', '[' + Format(Rec.DP35, 8, 9) + ']');
        Observer.Observe('f9len9', '[' + Format(Rec.DP35, 9, 9) + ']');
        Observer.Observe('f9len10', '[' + Format(Rec.DP35, 10, 9) + ']');
        Observer.Observe('f9len16', '[' + Format(Rec.DP35, 16, 9) + ']');
        Observer.Expect('f0len0', '[-12.3456]');
        Observer.Expect('f0len1', '[-]');
        Observer.Expect('f0len2', '[-1]');
        Observer.Expect('f0len3', '[-12]');
        Observer.Expect('f0len4', '[-12.]');
        Observer.Expect('f0len5', '[-12.3]');
        Observer.Expect('f0len6', '[-12.34]');
        Observer.Expect('f0len7', '[-12.345]');
        Observer.Expect('f0len8', '[-12.3456]');
        Observer.Expect('f0len9', '[ -12.3456]');
        Observer.Expect('f0len10', '[  -12.3456]');
        Observer.Expect('f0len16', '[        -12.3456]');
        Observer.Expect('f9len0', '[-12.3456]');
        Observer.Expect('f9len1', '[-]');
        Observer.Expect('f9len2', '[-1]');
        Observer.Expect('f9len3', '[-12]');
        Observer.Expect('f9len4', '[-12.]');
        Observer.Expect('f9len5', '[-12.3]');
        Observer.Expect('f9len6', '[-12.34]');
        Observer.Expect('f9len7', '[-12.345]');
        Observer.Expect('f9len8', '[-12.3456]');
        Observer.Expect('f9len9', '[ -12.3456]');
        Observer.Expect('f9len10', '[  -12.3456]');
        Observer.Expect('f9len16', '[        -12.3456]');
        Observer.Verify();
    end;

    [Test]
    procedure Fld_DP35_Zero()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Places";
    begin
        Rec.DP35 := 0;
        Observer.Observe('f0len0', '[' + Format(Rec.DP35, 0, 0) + ']');
        Observer.Observe('f0len1', '[' + Format(Rec.DP35, 1, 0) + ']');
        Observer.Observe('f0len2', '[' + Format(Rec.DP35, 2, 0) + ']');
        Observer.Observe('f0len3', '[' + Format(Rec.DP35, 3, 0) + ']');
        Observer.Observe('f0len4', '[' + Format(Rec.DP35, 4, 0) + ']');
        Observer.Observe('f0len5', '[' + Format(Rec.DP35, 5, 0) + ']');
        Observer.Observe('f0len6', '[' + Format(Rec.DP35, 6, 0) + ']');
        Observer.Observe('f0len7', '[' + Format(Rec.DP35, 7, 0) + ']');
        Observer.Observe('f0len8', '[' + Format(Rec.DP35, 8, 0) + ']');
        Observer.Observe('f0len9', '[' + Format(Rec.DP35, 9, 0) + ']');
        Observer.Observe('f0len10', '[' + Format(Rec.DP35, 10, 0) + ']');
        Observer.Observe('f0len16', '[' + Format(Rec.DP35, 16, 0) + ']');
        Observer.Observe('f9len0', '[' + Format(Rec.DP35, 0, 9) + ']');
        Observer.Observe('f9len1', '[' + Format(Rec.DP35, 1, 9) + ']');
        Observer.Observe('f9len2', '[' + Format(Rec.DP35, 2, 9) + ']');
        Observer.Observe('f9len3', '[' + Format(Rec.DP35, 3, 9) + ']');
        Observer.Observe('f9len4', '[' + Format(Rec.DP35, 4, 9) + ']');
        Observer.Observe('f9len5', '[' + Format(Rec.DP35, 5, 9) + ']');
        Observer.Observe('f9len6', '[' + Format(Rec.DP35, 6, 9) + ']');
        Observer.Observe('f9len7', '[' + Format(Rec.DP35, 7, 9) + ']');
        Observer.Observe('f9len8', '[' + Format(Rec.DP35, 8, 9) + ']');
        Observer.Observe('f9len9', '[' + Format(Rec.DP35, 9, 9) + ']');
        Observer.Observe('f9len10', '[' + Format(Rec.DP35, 10, 9) + ']');
        Observer.Observe('f9len16', '[' + Format(Rec.DP35, 16, 9) + ']');
        Observer.Expect('f0len0', '[0.000]');
        Observer.Expect('f0len1', '[0]');
        Observer.Expect('f0len2', '[0.]');
        Observer.Expect('f0len3', '[0.0]');
        Observer.Expect('f0len4', '[0.00]');
        Observer.Expect('f0len5', '[0.000]');
        Observer.Expect('f0len6', '[ 0.000]');
        Observer.Expect('f0len7', '[  0.000]');
        Observer.Expect('f0len8', '[   0.000]');
        Observer.Expect('f0len9', '[    0.000]');
        Observer.Expect('f0len10', '[     0.000]');
        Observer.Expect('f0len16', '[           0.000]');
        Observer.Expect('f9len0', '[0.000]');
        Observer.Expect('f9len1', '[0]');
        Observer.Expect('f9len2', '[0.]');
        Observer.Expect('f9len3', '[0.0]');
        Observer.Expect('f9len4', '[0.00]');
        Observer.Expect('f9len5', '[0.000]');
        Observer.Expect('f9len6', '[ 0.000]');
        Observer.Expect('f9len7', '[  0.000]');
        Observer.Expect('f9len8', '[   0.000]');
        Observer.Expect('f9len9', '[    0.000]');
        Observer.Expect('f9len10', '[     0.000]');
        Observer.Expect('f9len16', '[           0.000]');
        Observer.Verify();
    end;

    [Test]
    procedure Fld_DP05_Pos()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Places";
    begin
        Rec.DP05 := 12.3456;
        Observer.Observe('f0len0', '[' + Format(Rec.DP05, 0, 0) + ']');
        Observer.Observe('f0len1', '[' + Format(Rec.DP05, 1, 0) + ']');
        Observer.Observe('f0len2', '[' + Format(Rec.DP05, 2, 0) + ']');
        Observer.Observe('f0len3', '[' + Format(Rec.DP05, 3, 0) + ']');
        Observer.Observe('f0len4', '[' + Format(Rec.DP05, 4, 0) + ']');
        Observer.Observe('f0len5', '[' + Format(Rec.DP05, 5, 0) + ']');
        Observer.Observe('f0len6', '[' + Format(Rec.DP05, 6, 0) + ']');
        Observer.Observe('f0len7', '[' + Format(Rec.DP05, 7, 0) + ']');
        Observer.Observe('f0len8', '[' + Format(Rec.DP05, 8, 0) + ']');
        Observer.Observe('f0len9', '[' + Format(Rec.DP05, 9, 0) + ']');
        Observer.Observe('f0len10', '[' + Format(Rec.DP05, 10, 0) + ']');
        Observer.Observe('f0len16', '[' + Format(Rec.DP05, 16, 0) + ']');
        Observer.Observe('f9len0', '[' + Format(Rec.DP05, 0, 9) + ']');
        Observer.Observe('f9len1', '[' + Format(Rec.DP05, 1, 9) + ']');
        Observer.Observe('f9len2', '[' + Format(Rec.DP05, 2, 9) + ']');
        Observer.Observe('f9len3', '[' + Format(Rec.DP05, 3, 9) + ']');
        Observer.Observe('f9len4', '[' + Format(Rec.DP05, 4, 9) + ']');
        Observer.Observe('f9len5', '[' + Format(Rec.DP05, 5, 9) + ']');
        Observer.Observe('f9len6', '[' + Format(Rec.DP05, 6, 9) + ']');
        Observer.Observe('f9len7', '[' + Format(Rec.DP05, 7, 9) + ']');
        Observer.Observe('f9len8', '[' + Format(Rec.DP05, 8, 9) + ']');
        Observer.Observe('f9len9', '[' + Format(Rec.DP05, 9, 9) + ']');
        Observer.Observe('f9len10', '[' + Format(Rec.DP05, 10, 9) + ']');
        Observer.Observe('f9len16', '[' + Format(Rec.DP05, 16, 9) + ']');
        Observer.Expect('f0len0', '[12.3456]');
        Observer.Expect('f0len1', '[1]');
        Observer.Expect('f0len2', '[12]');
        Observer.Expect('f0len3', '[12.]');
        Observer.Expect('f0len4', '[12.3]');
        Observer.Expect('f0len5', '[12.34]');
        Observer.Expect('f0len6', '[12.345]');
        Observer.Expect('f0len7', '[12.3456]');
        Observer.Expect('f0len8', '[ 12.3456]');
        Observer.Expect('f0len9', '[  12.3456]');
        Observer.Expect('f0len10', '[   12.3456]');
        Observer.Expect('f0len16', '[         12.3456]');
        Observer.Expect('f9len0', '[12.3456]');
        Observer.Expect('f9len1', '[1]');
        Observer.Expect('f9len2', '[12]');
        Observer.Expect('f9len3', '[12.]');
        Observer.Expect('f9len4', '[12.3]');
        Observer.Expect('f9len5', '[12.34]');
        Observer.Expect('f9len6', '[12.345]');
        Observer.Expect('f9len7', '[12.3456]');
        Observer.Expect('f9len8', '[ 12.3456]');
        Observer.Expect('f9len9', '[  12.3456]');
        Observer.Expect('f9len10', '[   12.3456]');
        Observer.Expect('f9len16', '[         12.3456]');
        Observer.Verify();
    end;

    [Test]
    procedure Fld_DP05_Neg()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Places";
    begin
        Rec.DP05 := -12.3456;
        Observer.Observe('f0len0', '[' + Format(Rec.DP05, 0, 0) + ']');
        Observer.Observe('f0len1', '[' + Format(Rec.DP05, 1, 0) + ']');
        Observer.Observe('f0len2', '[' + Format(Rec.DP05, 2, 0) + ']');
        Observer.Observe('f0len3', '[' + Format(Rec.DP05, 3, 0) + ']');
        Observer.Observe('f0len4', '[' + Format(Rec.DP05, 4, 0) + ']');
        Observer.Observe('f0len5', '[' + Format(Rec.DP05, 5, 0) + ']');
        Observer.Observe('f0len6', '[' + Format(Rec.DP05, 6, 0) + ']');
        Observer.Observe('f0len7', '[' + Format(Rec.DP05, 7, 0) + ']');
        Observer.Observe('f0len8', '[' + Format(Rec.DP05, 8, 0) + ']');
        Observer.Observe('f0len9', '[' + Format(Rec.DP05, 9, 0) + ']');
        Observer.Observe('f0len10', '[' + Format(Rec.DP05, 10, 0) + ']');
        Observer.Observe('f0len16', '[' + Format(Rec.DP05, 16, 0) + ']');
        Observer.Observe('f9len0', '[' + Format(Rec.DP05, 0, 9) + ']');
        Observer.Observe('f9len1', '[' + Format(Rec.DP05, 1, 9) + ']');
        Observer.Observe('f9len2', '[' + Format(Rec.DP05, 2, 9) + ']');
        Observer.Observe('f9len3', '[' + Format(Rec.DP05, 3, 9) + ']');
        Observer.Observe('f9len4', '[' + Format(Rec.DP05, 4, 9) + ']');
        Observer.Observe('f9len5', '[' + Format(Rec.DP05, 5, 9) + ']');
        Observer.Observe('f9len6', '[' + Format(Rec.DP05, 6, 9) + ']');
        Observer.Observe('f9len7', '[' + Format(Rec.DP05, 7, 9) + ']');
        Observer.Observe('f9len8', '[' + Format(Rec.DP05, 8, 9) + ']');
        Observer.Observe('f9len9', '[' + Format(Rec.DP05, 9, 9) + ']');
        Observer.Observe('f9len10', '[' + Format(Rec.DP05, 10, 9) + ']');
        Observer.Observe('f9len16', '[' + Format(Rec.DP05, 16, 9) + ']');
        Observer.Expect('f0len0', '[-12.3456]');
        Observer.Expect('f0len1', '[-]');
        Observer.Expect('f0len2', '[-1]');
        Observer.Expect('f0len3', '[-12]');
        Observer.Expect('f0len4', '[-12.]');
        Observer.Expect('f0len5', '[-12.3]');
        Observer.Expect('f0len6', '[-12.34]');
        Observer.Expect('f0len7', '[-12.345]');
        Observer.Expect('f0len8', '[-12.3456]');
        Observer.Expect('f0len9', '[ -12.3456]');
        Observer.Expect('f0len10', '[  -12.3456]');
        Observer.Expect('f0len16', '[        -12.3456]');
        Observer.Expect('f9len0', '[-12.3456]');
        Observer.Expect('f9len1', '[-]');
        Observer.Expect('f9len2', '[-1]');
        Observer.Expect('f9len3', '[-12]');
        Observer.Expect('f9len4', '[-12.]');
        Observer.Expect('f9len5', '[-12.3]');
        Observer.Expect('f9len6', '[-12.34]');
        Observer.Expect('f9len7', '[-12.345]');
        Observer.Expect('f9len8', '[-12.3456]');
        Observer.Expect('f9len9', '[ -12.3456]');
        Observer.Expect('f9len10', '[  -12.3456]');
        Observer.Expect('f9len16', '[        -12.3456]');
        Observer.Verify();
    end;

    [Test]
    procedure Fld_DP05_Zero()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Places";
    begin
        Rec.DP05 := 0;
        Observer.Observe('f0len0', '[' + Format(Rec.DP05, 0, 0) + ']');
        Observer.Observe('f0len1', '[' + Format(Rec.DP05, 1, 0) + ']');
        Observer.Observe('f0len2', '[' + Format(Rec.DP05, 2, 0) + ']');
        Observer.Observe('f0len3', '[' + Format(Rec.DP05, 3, 0) + ']');
        Observer.Observe('f0len4', '[' + Format(Rec.DP05, 4, 0) + ']');
        Observer.Observe('f0len5', '[' + Format(Rec.DP05, 5, 0) + ']');
        Observer.Observe('f0len6', '[' + Format(Rec.DP05, 6, 0) + ']');
        Observer.Observe('f0len7', '[' + Format(Rec.DP05, 7, 0) + ']');
        Observer.Observe('f0len8', '[' + Format(Rec.DP05, 8, 0) + ']');
        Observer.Observe('f0len9', '[' + Format(Rec.DP05, 9, 0) + ']');
        Observer.Observe('f0len10', '[' + Format(Rec.DP05, 10, 0) + ']');
        Observer.Observe('f0len16', '[' + Format(Rec.DP05, 16, 0) + ']');
        Observer.Observe('f9len0', '[' + Format(Rec.DP05, 0, 9) + ']');
        Observer.Observe('f9len1', '[' + Format(Rec.DP05, 1, 9) + ']');
        Observer.Observe('f9len2', '[' + Format(Rec.DP05, 2, 9) + ']');
        Observer.Observe('f9len3', '[' + Format(Rec.DP05, 3, 9) + ']');
        Observer.Observe('f9len4', '[' + Format(Rec.DP05, 4, 9) + ']');
        Observer.Observe('f9len5', '[' + Format(Rec.DP05, 5, 9) + ']');
        Observer.Observe('f9len6', '[' + Format(Rec.DP05, 6, 9) + ']');
        Observer.Observe('f9len7', '[' + Format(Rec.DP05, 7, 9) + ']');
        Observer.Observe('f9len8', '[' + Format(Rec.DP05, 8, 9) + ']');
        Observer.Observe('f9len9', '[' + Format(Rec.DP05, 9, 9) + ']');
        Observer.Observe('f9len10', '[' + Format(Rec.DP05, 10, 9) + ']');
        Observer.Observe('f9len16', '[' + Format(Rec.DP05, 16, 9) + ']');
        Observer.Expect('f0len0', '[0]');
        Observer.Expect('f0len1', '[0]');
        Observer.Expect('f0len2', '[ 0]');
        Observer.Expect('f0len3', '[  0]');
        Observer.Expect('f0len4', '[   0]');
        Observer.Expect('f0len5', '[    0]');
        Observer.Expect('f0len6', '[     0]');
        Observer.Expect('f0len7', '[      0]');
        Observer.Expect('f0len8', '[       0]');
        Observer.Expect('f0len9', '[        0]');
        Observer.Expect('f0len10', '[         0]');
        Observer.Expect('f0len16', '[               0]');
        Observer.Expect('f9len0', '[0]');
        Observer.Expect('f9len1', '[0]');
        Observer.Expect('f9len2', '[ 0]');
        Observer.Expect('f9len3', '[  0]');
        Observer.Expect('f9len4', '[   0]');
        Observer.Expect('f9len5', '[    0]');
        Observer.Expect('f9len6', '[     0]');
        Observer.Expect('f9len7', '[      0]');
        Observer.Expect('f9len8', '[       0]');
        Observer.Expect('f9len9', '[        0]');
        Observer.Expect('f9len10', '[         0]');
        Observer.Expect('f9len16', '[               0]');
        Observer.Verify();
    end;

#if BC28PLUS
    [Test]
    procedure Fld_Amt1_Pos()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Places";
    begin
        Rec.Amt1 := 12.3456;
        Observer.Observe('f0len0', '[' + Format(Rec.Amt1, 0, 0) + ']');
        Observer.Observe('f0len1', '[' + Format(Rec.Amt1, 1, 0) + ']');
        Observer.Observe('f0len2', '[' + Format(Rec.Amt1, 2, 0) + ']');
        Observer.Observe('f0len3', '[' + Format(Rec.Amt1, 3, 0) + ']');
        Observer.Observe('f0len4', '[' + Format(Rec.Amt1, 4, 0) + ']');
        Observer.Observe('f0len5', '[' + Format(Rec.Amt1, 5, 0) + ']');
        Observer.Observe('f0len6', '[' + Format(Rec.Amt1, 6, 0) + ']');
        Observer.Observe('f0len7', '[' + Format(Rec.Amt1, 7, 0) + ']');
        Observer.Observe('f0len8', '[' + Format(Rec.Amt1, 8, 0) + ']');
        Observer.Observe('f0len9', '[' + Format(Rec.Amt1, 9, 0) + ']');
        Observer.Observe('f0len10', '[' + Format(Rec.Amt1, 10, 0) + ']');
        Observer.Observe('f0len16', '[' + Format(Rec.Amt1, 16, 0) + ']');
        Observer.Observe('f9len0', '[' + Format(Rec.Amt1, 0, 9) + ']');
        Observer.Observe('f9len1', '[' + Format(Rec.Amt1, 1, 9) + ']');
        Observer.Observe('f9len2', '[' + Format(Rec.Amt1, 2, 9) + ']');
        Observer.Observe('f9len3', '[' + Format(Rec.Amt1, 3, 9) + ']');
        Observer.Observe('f9len4', '[' + Format(Rec.Amt1, 4, 9) + ']');
        Observer.Observe('f9len5', '[' + Format(Rec.Amt1, 5, 9) + ']');
        Observer.Observe('f9len6', '[' + Format(Rec.Amt1, 6, 9) + ']');
        Observer.Observe('f9len7', '[' + Format(Rec.Amt1, 7, 9) + ']');
        Observer.Observe('f9len8', '[' + Format(Rec.Amt1, 8, 9) + ']');
        Observer.Observe('f9len9', '[' + Format(Rec.Amt1, 9, 9) + ']');
        Observer.Observe('f9len10', '[' + Format(Rec.Amt1, 10, 9) + ']');
        Observer.Observe('f9len16', '[' + Format(Rec.Amt1, 16, 9) + ']');
        Observer.Expect('f0len0', '[12.35]');
        Observer.Expect('f0len1', '[1]');
        Observer.Expect('f0len2', '[12]');
        Observer.Expect('f0len3', '[12.]');
        Observer.Expect('f0len4', '[12.3]');
        Observer.Expect('f0len5', '[12.35]');
        Observer.Expect('f0len6', '[ 12.35]');
        Observer.Expect('f0len7', '[  12.35]');
        Observer.Expect('f0len8', '[   12.35]');
        Observer.Expect('f0len9', '[    12.35]');
        Observer.Expect('f0len10', '[     12.35]');
        Observer.Expect('f0len16', '[           12.35]');
        Observer.Expect('f9len0', '[12.35]');
        Observer.Expect('f9len1', '[1]');
        Observer.Expect('f9len2', '[12]');
        Observer.Expect('f9len3', '[12.]');
        Observer.Expect('f9len4', '[12.3]');
        Observer.Expect('f9len5', '[12.35]');
        Observer.Expect('f9len6', '[ 12.35]');
        Observer.Expect('f9len7', '[  12.35]');
        Observer.Expect('f9len8', '[   12.35]');
        Observer.Expect('f9len9', '[    12.35]');
        Observer.Expect('f9len10', '[     12.35]');
        Observer.Expect('f9len16', '[           12.35]');
        Observer.Verify();
    end;

    [Test]
    procedure Fld_Amt1_Neg()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Places";
    begin
        Rec.Amt1 := -12.3456;
        Observer.Observe('f0len0', '[' + Format(Rec.Amt1, 0, 0) + ']');
        Observer.Observe('f0len1', '[' + Format(Rec.Amt1, 1, 0) + ']');
        Observer.Observe('f0len2', '[' + Format(Rec.Amt1, 2, 0) + ']');
        Observer.Observe('f0len3', '[' + Format(Rec.Amt1, 3, 0) + ']');
        Observer.Observe('f0len4', '[' + Format(Rec.Amt1, 4, 0) + ']');
        Observer.Observe('f0len5', '[' + Format(Rec.Amt1, 5, 0) + ']');
        Observer.Observe('f0len6', '[' + Format(Rec.Amt1, 6, 0) + ']');
        Observer.Observe('f0len7', '[' + Format(Rec.Amt1, 7, 0) + ']');
        Observer.Observe('f0len8', '[' + Format(Rec.Amt1, 8, 0) + ']');
        Observer.Observe('f0len9', '[' + Format(Rec.Amt1, 9, 0) + ']');
        Observer.Observe('f0len10', '[' + Format(Rec.Amt1, 10, 0) + ']');
        Observer.Observe('f0len16', '[' + Format(Rec.Amt1, 16, 0) + ']');
        Observer.Observe('f9len0', '[' + Format(Rec.Amt1, 0, 9) + ']');
        Observer.Observe('f9len1', '[' + Format(Rec.Amt1, 1, 9) + ']');
        Observer.Observe('f9len2', '[' + Format(Rec.Amt1, 2, 9) + ']');
        Observer.Observe('f9len3', '[' + Format(Rec.Amt1, 3, 9) + ']');
        Observer.Observe('f9len4', '[' + Format(Rec.Amt1, 4, 9) + ']');
        Observer.Observe('f9len5', '[' + Format(Rec.Amt1, 5, 9) + ']');
        Observer.Observe('f9len6', '[' + Format(Rec.Amt1, 6, 9) + ']');
        Observer.Observe('f9len7', '[' + Format(Rec.Amt1, 7, 9) + ']');
        Observer.Observe('f9len8', '[' + Format(Rec.Amt1, 8, 9) + ']');
        Observer.Observe('f9len9', '[' + Format(Rec.Amt1, 9, 9) + ']');
        Observer.Observe('f9len10', '[' + Format(Rec.Amt1, 10, 9) + ']');
        Observer.Observe('f9len16', '[' + Format(Rec.Amt1, 16, 9) + ']');
        Observer.Expect('f0len0', '[-12.35]');
        Observer.Expect('f0len1', '[-]');
        Observer.Expect('f0len2', '[-1]');
        Observer.Expect('f0len3', '[-12]');
        Observer.Expect('f0len4', '[-12.]');
        Observer.Expect('f0len5', '[-12.3]');
        Observer.Expect('f0len6', '[-12.35]');
        Observer.Expect('f0len7', '[ -12.35]');
        Observer.Expect('f0len8', '[  -12.35]');
        Observer.Expect('f0len9', '[   -12.35]');
        Observer.Expect('f0len10', '[    -12.35]');
        Observer.Expect('f0len16', '[          -12.35]');
        Observer.Expect('f9len0', '[-12.35]');
        Observer.Expect('f9len1', '[-]');
        Observer.Expect('f9len2', '[-1]');
        Observer.Expect('f9len3', '[-12]');
        Observer.Expect('f9len4', '[-12.]');
        Observer.Expect('f9len5', '[-12.3]');
        Observer.Expect('f9len6', '[-12.35]');
        Observer.Expect('f9len7', '[ -12.35]');
        Observer.Expect('f9len8', '[  -12.35]');
        Observer.Expect('f9len9', '[   -12.35]');
        Observer.Expect('f9len10', '[    -12.35]');
        Observer.Expect('f9len16', '[          -12.35]');
        Observer.Verify();
    end;

    [Test]
    procedure Fld_Amt1_Zero()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Places";
    begin
        Rec.Amt1 := 0;
        Observer.Observe('f0len0', '[' + Format(Rec.Amt1, 0, 0) + ']');
        Observer.Observe('f0len1', '[' + Format(Rec.Amt1, 1, 0) + ']');
        Observer.Observe('f0len2', '[' + Format(Rec.Amt1, 2, 0) + ']');
        Observer.Observe('f0len3', '[' + Format(Rec.Amt1, 3, 0) + ']');
        Observer.Observe('f0len4', '[' + Format(Rec.Amt1, 4, 0) + ']');
        Observer.Observe('f0len5', '[' + Format(Rec.Amt1, 5, 0) + ']');
        Observer.Observe('f0len6', '[' + Format(Rec.Amt1, 6, 0) + ']');
        Observer.Observe('f0len7', '[' + Format(Rec.Amt1, 7, 0) + ']');
        Observer.Observe('f0len8', '[' + Format(Rec.Amt1, 8, 0) + ']');
        Observer.Observe('f0len9', '[' + Format(Rec.Amt1, 9, 0) + ']');
        Observer.Observe('f0len10', '[' + Format(Rec.Amt1, 10, 0) + ']');
        Observer.Observe('f0len16', '[' + Format(Rec.Amt1, 16, 0) + ']');
        Observer.Observe('f9len0', '[' + Format(Rec.Amt1, 0, 9) + ']');
        Observer.Observe('f9len1', '[' + Format(Rec.Amt1, 1, 9) + ']');
        Observer.Observe('f9len2', '[' + Format(Rec.Amt1, 2, 9) + ']');
        Observer.Observe('f9len3', '[' + Format(Rec.Amt1, 3, 9) + ']');
        Observer.Observe('f9len4', '[' + Format(Rec.Amt1, 4, 9) + ']');
        Observer.Observe('f9len5', '[' + Format(Rec.Amt1, 5, 9) + ']');
        Observer.Observe('f9len6', '[' + Format(Rec.Amt1, 6, 9) + ']');
        Observer.Observe('f9len7', '[' + Format(Rec.Amt1, 7, 9) + ']');
        Observer.Observe('f9len8', '[' + Format(Rec.Amt1, 8, 9) + ']');
        Observer.Observe('f9len9', '[' + Format(Rec.Amt1, 9, 9) + ']');
        Observer.Observe('f9len10', '[' + Format(Rec.Amt1, 10, 9) + ']');
        Observer.Observe('f9len16', '[' + Format(Rec.Amt1, 16, 9) + ']');
        Observer.Expect('f0len0', '[0.00]');
        Observer.Expect('f0len1', '[0]');
        Observer.Expect('f0len2', '[0.]');
        Observer.Expect('f0len3', '[0.0]');
        Observer.Expect('f0len4', '[0.00]');
        Observer.Expect('f0len5', '[ 0.00]');
        Observer.Expect('f0len6', '[  0.00]');
        Observer.Expect('f0len7', '[   0.00]');
        Observer.Expect('f0len8', '[    0.00]');
        Observer.Expect('f0len9', '[     0.00]');
        Observer.Expect('f0len10', '[      0.00]');
        Observer.Expect('f0len16', '[            0.00]');
        Observer.Expect('f9len0', '[0.00]');
        Observer.Expect('f9len1', '[0]');
        Observer.Expect('f9len2', '[0.]');
        Observer.Expect('f9len3', '[0.0]');
        Observer.Expect('f9len4', '[0.00]');
        Observer.Expect('f9len5', '[ 0.00]');
        Observer.Expect('f9len6', '[  0.00]');
        Observer.Expect('f9len7', '[   0.00]');
        Observer.Expect('f9len8', '[    0.00]');
        Observer.Expect('f9len9', '[     0.00]');
        Observer.Expect('f9len10', '[      0.00]');
        Observer.Expect('f9len16', '[            0.00]');
        Observer.Verify();
    end;
#endif

#if BC28PLUS
    [Test]
    procedure Fld_Amt1B_Pos()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Places";
    begin
        Rec.Amt1B := 12.3456;
        Observer.Observe('f0len0', '[' + Format(Rec.Amt1B, 0, 0) + ']');
        Observer.Observe('f0len1', '[' + Format(Rec.Amt1B, 1, 0) + ']');
        Observer.Observe('f0len2', '[' + Format(Rec.Amt1B, 2, 0) + ']');
        Observer.Observe('f0len3', '[' + Format(Rec.Amt1B, 3, 0) + ']');
        Observer.Observe('f0len4', '[' + Format(Rec.Amt1B, 4, 0) + ']');
        Observer.Observe('f0len5', '[' + Format(Rec.Amt1B, 5, 0) + ']');
        Observer.Observe('f0len6', '[' + Format(Rec.Amt1B, 6, 0) + ']');
        Observer.Observe('f0len7', '[' + Format(Rec.Amt1B, 7, 0) + ']');
        Observer.Observe('f0len8', '[' + Format(Rec.Amt1B, 8, 0) + ']');
        Observer.Observe('f0len9', '[' + Format(Rec.Amt1B, 9, 0) + ']');
        Observer.Observe('f0len10', '[' + Format(Rec.Amt1B, 10, 0) + ']');
        Observer.Observe('f0len16', '[' + Format(Rec.Amt1B, 16, 0) + ']');
        Observer.Observe('f9len0', '[' + Format(Rec.Amt1B, 0, 9) + ']');
        Observer.Observe('f9len1', '[' + Format(Rec.Amt1B, 1, 9) + ']');
        Observer.Observe('f9len2', '[' + Format(Rec.Amt1B, 2, 9) + ']');
        Observer.Observe('f9len3', '[' + Format(Rec.Amt1B, 3, 9) + ']');
        Observer.Observe('f9len4', '[' + Format(Rec.Amt1B, 4, 9) + ']');
        Observer.Observe('f9len5', '[' + Format(Rec.Amt1B, 5, 9) + ']');
        Observer.Observe('f9len6', '[' + Format(Rec.Amt1B, 6, 9) + ']');
        Observer.Observe('f9len7', '[' + Format(Rec.Amt1B, 7, 9) + ']');
        Observer.Observe('f9len8', '[' + Format(Rec.Amt1B, 8, 9) + ']');
        Observer.Observe('f9len9', '[' + Format(Rec.Amt1B, 9, 9) + ']');
        Observer.Observe('f9len10', '[' + Format(Rec.Amt1B, 10, 9) + ']');
        Observer.Observe('f9len16', '[' + Format(Rec.Amt1B, 16, 9) + ']');
        Observer.Expect('f0len0', '[12.35]');
        Observer.Expect('f0len1', '[1]');
        Observer.Expect('f0len2', '[12]');
        Observer.Expect('f0len3', '[12.]');
        Observer.Expect('f0len4', '[12.3]');
        Observer.Expect('f0len5', '[12.35]');
        Observer.Expect('f0len6', '[ 12.35]');
        Observer.Expect('f0len7', '[  12.35]');
        Observer.Expect('f0len8', '[   12.35]');
        Observer.Expect('f0len9', '[    12.35]');
        Observer.Expect('f0len10', '[     12.35]');
        Observer.Expect('f0len16', '[           12.35]');
        Observer.Expect('f9len0', '[12.35]');
        Observer.Expect('f9len1', '[1]');
        Observer.Expect('f9len2', '[12]');
        Observer.Expect('f9len3', '[12.]');
        Observer.Expect('f9len4', '[12.3]');
        Observer.Expect('f9len5', '[12.35]');
        Observer.Expect('f9len6', '[ 12.35]');
        Observer.Expect('f9len7', '[  12.35]');
        Observer.Expect('f9len8', '[   12.35]');
        Observer.Expect('f9len9', '[    12.35]');
        Observer.Expect('f9len10', '[     12.35]');
        Observer.Expect('f9len16', '[           12.35]');
        Observer.Verify();
    end;

    [Test]
    procedure Fld_Amt1B_Neg()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Places";
    begin
        Rec.Amt1B := -12.3456;
        Observer.Observe('f0len0', '[' + Format(Rec.Amt1B, 0, 0) + ']');
        Observer.Observe('f0len1', '[' + Format(Rec.Amt1B, 1, 0) + ']');
        Observer.Observe('f0len2', '[' + Format(Rec.Amt1B, 2, 0) + ']');
        Observer.Observe('f0len3', '[' + Format(Rec.Amt1B, 3, 0) + ']');
        Observer.Observe('f0len4', '[' + Format(Rec.Amt1B, 4, 0) + ']');
        Observer.Observe('f0len5', '[' + Format(Rec.Amt1B, 5, 0) + ']');
        Observer.Observe('f0len6', '[' + Format(Rec.Amt1B, 6, 0) + ']');
        Observer.Observe('f0len7', '[' + Format(Rec.Amt1B, 7, 0) + ']');
        Observer.Observe('f0len8', '[' + Format(Rec.Amt1B, 8, 0) + ']');
        Observer.Observe('f0len9', '[' + Format(Rec.Amt1B, 9, 0) + ']');
        Observer.Observe('f0len10', '[' + Format(Rec.Amt1B, 10, 0) + ']');
        Observer.Observe('f0len16', '[' + Format(Rec.Amt1B, 16, 0) + ']');
        Observer.Observe('f9len0', '[' + Format(Rec.Amt1B, 0, 9) + ']');
        Observer.Observe('f9len1', '[' + Format(Rec.Amt1B, 1, 9) + ']');
        Observer.Observe('f9len2', '[' + Format(Rec.Amt1B, 2, 9) + ']');
        Observer.Observe('f9len3', '[' + Format(Rec.Amt1B, 3, 9) + ']');
        Observer.Observe('f9len4', '[' + Format(Rec.Amt1B, 4, 9) + ']');
        Observer.Observe('f9len5', '[' + Format(Rec.Amt1B, 5, 9) + ']');
        Observer.Observe('f9len6', '[' + Format(Rec.Amt1B, 6, 9) + ']');
        Observer.Observe('f9len7', '[' + Format(Rec.Amt1B, 7, 9) + ']');
        Observer.Observe('f9len8', '[' + Format(Rec.Amt1B, 8, 9) + ']');
        Observer.Observe('f9len9', '[' + Format(Rec.Amt1B, 9, 9) + ']');
        Observer.Observe('f9len10', '[' + Format(Rec.Amt1B, 10, 9) + ']');
        Observer.Observe('f9len16', '[' + Format(Rec.Amt1B, 16, 9) + ']');
        Observer.Expect('f0len0', '[-12.35]');
        Observer.Expect('f0len1', '[-]');
        Observer.Expect('f0len2', '[-1]');
        Observer.Expect('f0len3', '[-12]');
        Observer.Expect('f0len4', '[-12.]');
        Observer.Expect('f0len5', '[-12.3]');
        Observer.Expect('f0len6', '[-12.35]');
        Observer.Expect('f0len7', '[ -12.35]');
        Observer.Expect('f0len8', '[  -12.35]');
        Observer.Expect('f0len9', '[   -12.35]');
        Observer.Expect('f0len10', '[    -12.35]');
        Observer.Expect('f0len16', '[          -12.35]');
        Observer.Expect('f9len0', '[-12.35]');
        Observer.Expect('f9len1', '[-]');
        Observer.Expect('f9len2', '[-1]');
        Observer.Expect('f9len3', '[-12]');
        Observer.Expect('f9len4', '[-12.]');
        Observer.Expect('f9len5', '[-12.3]');
        Observer.Expect('f9len6', '[-12.35]');
        Observer.Expect('f9len7', '[ -12.35]');
        Observer.Expect('f9len8', '[  -12.35]');
        Observer.Expect('f9len9', '[   -12.35]');
        Observer.Expect('f9len10', '[    -12.35]');
        Observer.Expect('f9len16', '[          -12.35]');
        Observer.Verify();
    end;

    [Test]
    procedure Fld_Amt1B_Zero()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Places";
    begin
        Rec.Amt1B := 0;
        Observer.Observe('f0len0', '[' + Format(Rec.Amt1B, 0, 0) + ']');
        Observer.Observe('f0len1', '[' + Format(Rec.Amt1B, 1, 0) + ']');
        Observer.Observe('f0len2', '[' + Format(Rec.Amt1B, 2, 0) + ']');
        Observer.Observe('f0len3', '[' + Format(Rec.Amt1B, 3, 0) + ']');
        Observer.Observe('f0len4', '[' + Format(Rec.Amt1B, 4, 0) + ']');
        Observer.Observe('f0len5', '[' + Format(Rec.Amt1B, 5, 0) + ']');
        Observer.Observe('f0len6', '[' + Format(Rec.Amt1B, 6, 0) + ']');
        Observer.Observe('f0len7', '[' + Format(Rec.Amt1B, 7, 0) + ']');
        Observer.Observe('f0len8', '[' + Format(Rec.Amt1B, 8, 0) + ']');
        Observer.Observe('f0len9', '[' + Format(Rec.Amt1B, 9, 0) + ']');
        Observer.Observe('f0len10', '[' + Format(Rec.Amt1B, 10, 0) + ']');
        Observer.Observe('f0len16', '[' + Format(Rec.Amt1B, 16, 0) + ']');
        Observer.Observe('f9len0', '[' + Format(Rec.Amt1B, 0, 9) + ']');
        Observer.Observe('f9len1', '[' + Format(Rec.Amt1B, 1, 9) + ']');
        Observer.Observe('f9len2', '[' + Format(Rec.Amt1B, 2, 9) + ']');
        Observer.Observe('f9len3', '[' + Format(Rec.Amt1B, 3, 9) + ']');
        Observer.Observe('f9len4', '[' + Format(Rec.Amt1B, 4, 9) + ']');
        Observer.Observe('f9len5', '[' + Format(Rec.Amt1B, 5, 9) + ']');
        Observer.Observe('f9len6', '[' + Format(Rec.Amt1B, 6, 9) + ']');
        Observer.Observe('f9len7', '[' + Format(Rec.Amt1B, 7, 9) + ']');
        Observer.Observe('f9len8', '[' + Format(Rec.Amt1B, 8, 9) + ']');
        Observer.Observe('f9len9', '[' + Format(Rec.Amt1B, 9, 9) + ']');
        Observer.Observe('f9len10', '[' + Format(Rec.Amt1B, 10, 9) + ']');
        Observer.Observe('f9len16', '[' + Format(Rec.Amt1B, 16, 9) + ']');
        Observer.Expect('f0len0', '[0.00]');
        Observer.Expect('f0len1', '[0]');
        Observer.Expect('f0len2', '[0.]');
        Observer.Expect('f0len3', '[0.0]');
        Observer.Expect('f0len4', '[0.00]');
        Observer.Expect('f0len5', '[ 0.00]');
        Observer.Expect('f0len6', '[  0.00]');
        Observer.Expect('f0len7', '[   0.00]');
        Observer.Expect('f0len8', '[    0.00]');
        Observer.Expect('f0len9', '[     0.00]');
        Observer.Expect('f0len10', '[      0.00]');
        Observer.Expect('f0len16', '[            0.00]');
        Observer.Expect('f9len0', '[0.00]');
        Observer.Expect('f9len1', '[0]');
        Observer.Expect('f9len2', '[0.]');
        Observer.Expect('f9len3', '[0.0]');
        Observer.Expect('f9len4', '[0.00]');
        Observer.Expect('f9len5', '[ 0.00]');
        Observer.Expect('f9len6', '[  0.00]');
        Observer.Expect('f9len7', '[   0.00]');
        Observer.Expect('f9len8', '[    0.00]');
        Observer.Expect('f9len9', '[     0.00]');
        Observer.Expect('f9len10', '[      0.00]');
        Observer.Expect('f9len16', '[            0.00]');
        Observer.Verify();
    end;
#endif

    [Test]
    procedure Fld_Unit2_Pos()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Places";
    begin
        Rec.Unit2 := 12.3456;
        Observer.Observe('f0len0', '[' + Format(Rec.Unit2, 0, 0) + ']');
        Observer.Observe('f0len1', '[' + Format(Rec.Unit2, 1, 0) + ']');
        Observer.Observe('f0len2', '[' + Format(Rec.Unit2, 2, 0) + ']');
        Observer.Observe('f0len3', '[' + Format(Rec.Unit2, 3, 0) + ']');
        Observer.Observe('f0len4', '[' + Format(Rec.Unit2, 4, 0) + ']');
        Observer.Observe('f0len5', '[' + Format(Rec.Unit2, 5, 0) + ']');
        Observer.Observe('f0len6', '[' + Format(Rec.Unit2, 6, 0) + ']');
        Observer.Observe('f0len7', '[' + Format(Rec.Unit2, 7, 0) + ']');
        Observer.Observe('f0len8', '[' + Format(Rec.Unit2, 8, 0) + ']');
        Observer.Observe('f0len9', '[' + Format(Rec.Unit2, 9, 0) + ']');
        Observer.Observe('f0len10', '[' + Format(Rec.Unit2, 10, 0) + ']');
        Observer.Observe('f0len16', '[' + Format(Rec.Unit2, 16, 0) + ']');
        Observer.Observe('f9len0', '[' + Format(Rec.Unit2, 0, 9) + ']');
        Observer.Observe('f9len1', '[' + Format(Rec.Unit2, 1, 9) + ']');
        Observer.Observe('f9len2', '[' + Format(Rec.Unit2, 2, 9) + ']');
        Observer.Observe('f9len3', '[' + Format(Rec.Unit2, 3, 9) + ']');
        Observer.Observe('f9len4', '[' + Format(Rec.Unit2, 4, 9) + ']');
        Observer.Observe('f9len5', '[' + Format(Rec.Unit2, 5, 9) + ']');
        Observer.Observe('f9len6', '[' + Format(Rec.Unit2, 6, 9) + ']');
        Observer.Observe('f9len7', '[' + Format(Rec.Unit2, 7, 9) + ']');
        Observer.Observe('f9len8', '[' + Format(Rec.Unit2, 8, 9) + ']');
        Observer.Observe('f9len9', '[' + Format(Rec.Unit2, 9, 9) + ']');
        Observer.Observe('f9len10', '[' + Format(Rec.Unit2, 10, 9) + ']');
        Observer.Observe('f9len16', '[' + Format(Rec.Unit2, 16, 9) + ']');
        Observer.Expect('f0len0', '[12.3456]');
        Observer.Expect('f0len1', '[1]');
        Observer.Expect('f0len2', '[12]');
        Observer.Expect('f0len3', '[12.]');
        Observer.Expect('f0len4', '[12.3]');
        Observer.Expect('f0len5', '[12.34]');
        Observer.Expect('f0len6', '[12.345]');
        Observer.Expect('f0len7', '[12.3456]');
        Observer.Expect('f0len8', '[ 12.3456]');
        Observer.Expect('f0len9', '[  12.3456]');
        Observer.Expect('f0len10', '[   12.3456]');
        Observer.Expect('f0len16', '[         12.3456]');
        Observer.Expect('f9len0', '[12.3456]');
        Observer.Expect('f9len1', '[1]');
        Observer.Expect('f9len2', '[12]');
        Observer.Expect('f9len3', '[12.]');
        Observer.Expect('f9len4', '[12.3]');
        Observer.Expect('f9len5', '[12.34]');
        Observer.Expect('f9len6', '[12.345]');
        Observer.Expect('f9len7', '[12.3456]');
        Observer.Expect('f9len8', '[ 12.3456]');
        Observer.Expect('f9len9', '[  12.3456]');
        Observer.Expect('f9len10', '[   12.3456]');
        Observer.Expect('f9len16', '[         12.3456]');
        Observer.Verify();
    end;

    [Test]
    procedure Fld_Unit2_Neg()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Places";
    begin
        Rec.Unit2 := -12.3456;
        Observer.Observe('f0len0', '[' + Format(Rec.Unit2, 0, 0) + ']');
        Observer.Observe('f0len1', '[' + Format(Rec.Unit2, 1, 0) + ']');
        Observer.Observe('f0len2', '[' + Format(Rec.Unit2, 2, 0) + ']');
        Observer.Observe('f0len3', '[' + Format(Rec.Unit2, 3, 0) + ']');
        Observer.Observe('f0len4', '[' + Format(Rec.Unit2, 4, 0) + ']');
        Observer.Observe('f0len5', '[' + Format(Rec.Unit2, 5, 0) + ']');
        Observer.Observe('f0len6', '[' + Format(Rec.Unit2, 6, 0) + ']');
        Observer.Observe('f0len7', '[' + Format(Rec.Unit2, 7, 0) + ']');
        Observer.Observe('f0len8', '[' + Format(Rec.Unit2, 8, 0) + ']');
        Observer.Observe('f0len9', '[' + Format(Rec.Unit2, 9, 0) + ']');
        Observer.Observe('f0len10', '[' + Format(Rec.Unit2, 10, 0) + ']');
        Observer.Observe('f0len16', '[' + Format(Rec.Unit2, 16, 0) + ']');
        Observer.Observe('f9len0', '[' + Format(Rec.Unit2, 0, 9) + ']');
        Observer.Observe('f9len1', '[' + Format(Rec.Unit2, 1, 9) + ']');
        Observer.Observe('f9len2', '[' + Format(Rec.Unit2, 2, 9) + ']');
        Observer.Observe('f9len3', '[' + Format(Rec.Unit2, 3, 9) + ']');
        Observer.Observe('f9len4', '[' + Format(Rec.Unit2, 4, 9) + ']');
        Observer.Observe('f9len5', '[' + Format(Rec.Unit2, 5, 9) + ']');
        Observer.Observe('f9len6', '[' + Format(Rec.Unit2, 6, 9) + ']');
        Observer.Observe('f9len7', '[' + Format(Rec.Unit2, 7, 9) + ']');
        Observer.Observe('f9len8', '[' + Format(Rec.Unit2, 8, 9) + ']');
        Observer.Observe('f9len9', '[' + Format(Rec.Unit2, 9, 9) + ']');
        Observer.Observe('f9len10', '[' + Format(Rec.Unit2, 10, 9) + ']');
        Observer.Observe('f9len16', '[' + Format(Rec.Unit2, 16, 9) + ']');
        Observer.Expect('f0len0', '[-12.3456]');
        Observer.Expect('f0len1', '[-]');
        Observer.Expect('f0len2', '[-1]');
        Observer.Expect('f0len3', '[-12]');
        Observer.Expect('f0len4', '[-12.]');
        Observer.Expect('f0len5', '[-12.3]');
        Observer.Expect('f0len6', '[-12.34]');
        Observer.Expect('f0len7', '[-12.345]');
        Observer.Expect('f0len8', '[-12.3456]');
        Observer.Expect('f0len9', '[ -12.3456]');
        Observer.Expect('f0len10', '[  -12.3456]');
        Observer.Expect('f0len16', '[        -12.3456]');
        Observer.Expect('f9len0', '[-12.3456]');
        Observer.Expect('f9len1', '[-]');
        Observer.Expect('f9len2', '[-1]');
        Observer.Expect('f9len3', '[-12]');
        Observer.Expect('f9len4', '[-12.]');
        Observer.Expect('f9len5', '[-12.3]');
        Observer.Expect('f9len6', '[-12.34]');
        Observer.Expect('f9len7', '[-12.345]');
        Observer.Expect('f9len8', '[-12.3456]');
        Observer.Expect('f9len9', '[ -12.3456]');
        Observer.Expect('f9len10', '[  -12.3456]');
        Observer.Expect('f9len16', '[        -12.3456]');
        Observer.Verify();
    end;

    [Test]
    procedure Fld_Unit2_Zero()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Places";
    begin
        Rec.Unit2 := 0;
        Observer.Observe('f0len0', '[' + Format(Rec.Unit2, 0, 0) + ']');
        Observer.Observe('f0len1', '[' + Format(Rec.Unit2, 1, 0) + ']');
        Observer.Observe('f0len2', '[' + Format(Rec.Unit2, 2, 0) + ']');
        Observer.Observe('f0len3', '[' + Format(Rec.Unit2, 3, 0) + ']');
        Observer.Observe('f0len4', '[' + Format(Rec.Unit2, 4, 0) + ']');
        Observer.Observe('f0len5', '[' + Format(Rec.Unit2, 5, 0) + ']');
        Observer.Observe('f0len6', '[' + Format(Rec.Unit2, 6, 0) + ']');
        Observer.Observe('f0len7', '[' + Format(Rec.Unit2, 7, 0) + ']');
        Observer.Observe('f0len8', '[' + Format(Rec.Unit2, 8, 0) + ']');
        Observer.Observe('f0len9', '[' + Format(Rec.Unit2, 9, 0) + ']');
        Observer.Observe('f0len10', '[' + Format(Rec.Unit2, 10, 0) + ']');
        Observer.Observe('f0len16', '[' + Format(Rec.Unit2, 16, 0) + ']');
        Observer.Observe('f9len0', '[' + Format(Rec.Unit2, 0, 9) + ']');
        Observer.Observe('f9len1', '[' + Format(Rec.Unit2, 1, 9) + ']');
        Observer.Observe('f9len2', '[' + Format(Rec.Unit2, 2, 9) + ']');
        Observer.Observe('f9len3', '[' + Format(Rec.Unit2, 3, 9) + ']');
        Observer.Observe('f9len4', '[' + Format(Rec.Unit2, 4, 9) + ']');
        Observer.Observe('f9len5', '[' + Format(Rec.Unit2, 5, 9) + ']');
        Observer.Observe('f9len6', '[' + Format(Rec.Unit2, 6, 9) + ']');
        Observer.Observe('f9len7', '[' + Format(Rec.Unit2, 7, 9) + ']');
        Observer.Observe('f9len8', '[' + Format(Rec.Unit2, 8, 9) + ']');
        Observer.Observe('f9len9', '[' + Format(Rec.Unit2, 9, 9) + ']');
        Observer.Observe('f9len10', '[' + Format(Rec.Unit2, 10, 9) + ']');
        Observer.Observe('f9len16', '[' + Format(Rec.Unit2, 16, 9) + ']');
        Observer.Expect('f0len0', '[0.00]');
        Observer.Expect('f0len1', '[0]');
        Observer.Expect('f0len2', '[0.]');
        Observer.Expect('f0len3', '[0.0]');
        Observer.Expect('f0len4', '[0.00]');
        Observer.Expect('f0len5', '[ 0.00]');
        Observer.Expect('f0len6', '[  0.00]');
        Observer.Expect('f0len7', '[   0.00]');
        Observer.Expect('f0len8', '[    0.00]');
        Observer.Expect('f0len9', '[     0.00]');
        Observer.Expect('f0len10', '[      0.00]');
        Observer.Expect('f0len16', '[            0.00]');
        Observer.Expect('f9len0', '[0.00]');
        Observer.Expect('f9len1', '[0]');
        Observer.Expect('f9len2', '[0.]');
        Observer.Expect('f9len3', '[0.0]');
        Observer.Expect('f9len4', '[0.00]');
        Observer.Expect('f9len5', '[ 0.00]');
        Observer.Expect('f9len6', '[  0.00]');
        Observer.Expect('f9len7', '[   0.00]');
        Observer.Expect('f9len8', '[    0.00]');
        Observer.Expect('f9len9', '[     0.00]');
        Observer.Expect('f9len10', '[      0.00]');
        Observer.Expect('f9len16', '[            0.00]');
        Observer.Verify();
    end;

    [Test]
    procedure Fld_Cust10_Pos()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Places";
    begin
        Rec.Cust10 := 12.3456;
        Observer.Observe('f0len0', '[' + Format(Rec.Cust10, 0, 0) + ']');
        Observer.Observe('f0len1', '[' + Format(Rec.Cust10, 1, 0) + ']');
        Observer.Observe('f0len2', '[' + Format(Rec.Cust10, 2, 0) + ']');
        Observer.Observe('f0len3', '[' + Format(Rec.Cust10, 3, 0) + ']');
        Observer.Observe('f0len4', '[' + Format(Rec.Cust10, 4, 0) + ']');
        Observer.Observe('f0len5', '[' + Format(Rec.Cust10, 5, 0) + ']');
        Observer.Observe('f0len6', '[' + Format(Rec.Cust10, 6, 0) + ']');
        Observer.Observe('f0len7', '[' + Format(Rec.Cust10, 7, 0) + ']');
        Observer.Observe('f0len8', '[' + Format(Rec.Cust10, 8, 0) + ']');
        Observer.Observe('f0len9', '[' + Format(Rec.Cust10, 9, 0) + ']');
        Observer.Observe('f0len10', '[' + Format(Rec.Cust10, 10, 0) + ']');
        Observer.Observe('f0len16', '[' + Format(Rec.Cust10, 16, 0) + ']');
        Observer.Observe('f9len0', '[' + Format(Rec.Cust10, 0, 9) + ']');
        Observer.Observe('f9len1', '[' + Format(Rec.Cust10, 1, 9) + ']');
        Observer.Observe('f9len2', '[' + Format(Rec.Cust10, 2, 9) + ']');
        Observer.Observe('f9len3', '[' + Format(Rec.Cust10, 3, 9) + ']');
        Observer.Observe('f9len4', '[' + Format(Rec.Cust10, 4, 9) + ']');
        Observer.Observe('f9len5', '[' + Format(Rec.Cust10, 5, 9) + ']');
        Observer.Observe('f9len6', '[' + Format(Rec.Cust10, 6, 9) + ']');
        Observer.Observe('f9len7', '[' + Format(Rec.Cust10, 7, 9) + ']');
        Observer.Observe('f9len8', '[' + Format(Rec.Cust10, 8, 9) + ']');
        Observer.Observe('f9len9', '[' + Format(Rec.Cust10, 9, 9) + ']');
        Observer.Observe('f9len10', '[' + Format(Rec.Cust10, 10, 9) + ']');
        Observer.Observe('f9len16', '[' + Format(Rec.Cust10, 16, 9) + ']');
        Observer.Expect('f0len0', '[12.3]');
        Observer.Expect('f0len1', '[1]');
        Observer.Expect('f0len2', '[12]');
        Observer.Expect('f0len3', '[12.]');
        Observer.Expect('f0len4', '[12.3]');
        Observer.Expect('f0len5', '[ 12.3]');
        Observer.Expect('f0len6', '[  12.3]');
        Observer.Expect('f0len7', '[   12.3]');
        Observer.Expect('f0len8', '[    12.3]');
        Observer.Expect('f0len9', '[     12.3]');
        Observer.Expect('f0len10', '[      12.3]');
        Observer.Expect('f0len16', '[            12.3]');
        Observer.Expect('f9len0', '[12.3]');
        Observer.Expect('f9len1', '[1]');
        Observer.Expect('f9len2', '[12]');
        Observer.Expect('f9len3', '[12.]');
        Observer.Expect('f9len4', '[12.3]');
        Observer.Expect('f9len5', '[ 12.3]');
        Observer.Expect('f9len6', '[  12.3]');
        Observer.Expect('f9len7', '[   12.3]');
        Observer.Expect('f9len8', '[    12.3]');
        Observer.Expect('f9len9', '[     12.3]');
        Observer.Expect('f9len10', '[      12.3]');
        Observer.Expect('f9len16', '[            12.3]');
        Observer.Verify();
    end;

    [Test]
    procedure Fld_Cust10_Neg()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Places";
    begin
        Rec.Cust10 := -12.3456;
        Observer.Observe('f0len0', '[' + Format(Rec.Cust10, 0, 0) + ']');
        Observer.Observe('f0len1', '[' + Format(Rec.Cust10, 1, 0) + ']');
        Observer.Observe('f0len2', '[' + Format(Rec.Cust10, 2, 0) + ']');
        Observer.Observe('f0len3', '[' + Format(Rec.Cust10, 3, 0) + ']');
        Observer.Observe('f0len4', '[' + Format(Rec.Cust10, 4, 0) + ']');
        Observer.Observe('f0len5', '[' + Format(Rec.Cust10, 5, 0) + ']');
        Observer.Observe('f0len6', '[' + Format(Rec.Cust10, 6, 0) + ']');
        Observer.Observe('f0len7', '[' + Format(Rec.Cust10, 7, 0) + ']');
        Observer.Observe('f0len8', '[' + Format(Rec.Cust10, 8, 0) + ']');
        Observer.Observe('f0len9', '[' + Format(Rec.Cust10, 9, 0) + ']');
        Observer.Observe('f0len10', '[' + Format(Rec.Cust10, 10, 0) + ']');
        Observer.Observe('f0len16', '[' + Format(Rec.Cust10, 16, 0) + ']');
        Observer.Observe('f9len0', '[' + Format(Rec.Cust10, 0, 9) + ']');
        Observer.Observe('f9len1', '[' + Format(Rec.Cust10, 1, 9) + ']');
        Observer.Observe('f9len2', '[' + Format(Rec.Cust10, 2, 9) + ']');
        Observer.Observe('f9len3', '[' + Format(Rec.Cust10, 3, 9) + ']');
        Observer.Observe('f9len4', '[' + Format(Rec.Cust10, 4, 9) + ']');
        Observer.Observe('f9len5', '[' + Format(Rec.Cust10, 5, 9) + ']');
        Observer.Observe('f9len6', '[' + Format(Rec.Cust10, 6, 9) + ']');
        Observer.Observe('f9len7', '[' + Format(Rec.Cust10, 7, 9) + ']');
        Observer.Observe('f9len8', '[' + Format(Rec.Cust10, 8, 9) + ']');
        Observer.Observe('f9len9', '[' + Format(Rec.Cust10, 9, 9) + ']');
        Observer.Observe('f9len10', '[' + Format(Rec.Cust10, 10, 9) + ']');
        Observer.Observe('f9len16', '[' + Format(Rec.Cust10, 16, 9) + ']');
        Observer.Expect('f0len0', '[-12.3]');
        Observer.Expect('f0len1', '[-]');
        Observer.Expect('f0len2', '[-1]');
        Observer.Expect('f0len3', '[-12]');
        Observer.Expect('f0len4', '[-12.]');
        Observer.Expect('f0len5', '[-12.3]');
        Observer.Expect('f0len6', '[ -12.3]');
        Observer.Expect('f0len7', '[  -12.3]');
        Observer.Expect('f0len8', '[   -12.3]');
        Observer.Expect('f0len9', '[    -12.3]');
        Observer.Expect('f0len10', '[     -12.3]');
        Observer.Expect('f0len16', '[           -12.3]');
        Observer.Expect('f9len0', '[-12.3]');
        Observer.Expect('f9len1', '[-]');
        Observer.Expect('f9len2', '[-1]');
        Observer.Expect('f9len3', '[-12]');
        Observer.Expect('f9len4', '[-12.]');
        Observer.Expect('f9len5', '[-12.3]');
        Observer.Expect('f9len6', '[ -12.3]');
        Observer.Expect('f9len7', '[  -12.3]');
        Observer.Expect('f9len8', '[   -12.3]');
        Observer.Expect('f9len9', '[    -12.3]');
        Observer.Expect('f9len10', '[     -12.3]');
        Observer.Expect('f9len16', '[           -12.3]');
        Observer.Verify();
    end;

    [Test]
    procedure Fld_Cust10_Zero()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld Places";
    begin
        Rec.Cust10 := 0;
        Observer.Observe('f0len0', '[' + Format(Rec.Cust10, 0, 0) + ']');
        Observer.Observe('f0len1', '[' + Format(Rec.Cust10, 1, 0) + ']');
        Observer.Observe('f0len2', '[' + Format(Rec.Cust10, 2, 0) + ']');
        Observer.Observe('f0len3', '[' + Format(Rec.Cust10, 3, 0) + ']');
        Observer.Observe('f0len4', '[' + Format(Rec.Cust10, 4, 0) + ']');
        Observer.Observe('f0len5', '[' + Format(Rec.Cust10, 5, 0) + ']');
        Observer.Observe('f0len6', '[' + Format(Rec.Cust10, 6, 0) + ']');
        Observer.Observe('f0len7', '[' + Format(Rec.Cust10, 7, 0) + ']');
        Observer.Observe('f0len8', '[' + Format(Rec.Cust10, 8, 0) + ']');
        Observer.Observe('f0len9', '[' + Format(Rec.Cust10, 9, 0) + ']');
        Observer.Observe('f0len10', '[' + Format(Rec.Cust10, 10, 0) + ']');
        Observer.Observe('f0len16', '[' + Format(Rec.Cust10, 16, 0) + ']');
        Observer.Observe('f9len0', '[' + Format(Rec.Cust10, 0, 9) + ']');
        Observer.Observe('f9len1', '[' + Format(Rec.Cust10, 1, 9) + ']');
        Observer.Observe('f9len2', '[' + Format(Rec.Cust10, 2, 9) + ']');
        Observer.Observe('f9len3', '[' + Format(Rec.Cust10, 3, 9) + ']');
        Observer.Observe('f9len4', '[' + Format(Rec.Cust10, 4, 9) + ']');
        Observer.Observe('f9len5', '[' + Format(Rec.Cust10, 5, 9) + ']');
        Observer.Observe('f9len6', '[' + Format(Rec.Cust10, 6, 9) + ']');
        Observer.Observe('f9len7', '[' + Format(Rec.Cust10, 7, 9) + ']');
        Observer.Observe('f9len8', '[' + Format(Rec.Cust10, 8, 9) + ']');
        Observer.Observe('f9len9', '[' + Format(Rec.Cust10, 9, 9) + ']');
        Observer.Observe('f9len10', '[' + Format(Rec.Cust10, 10, 9) + ']');
        Observer.Observe('f9len16', '[' + Format(Rec.Cust10, 16, 9) + ']');
        Observer.Expect('f0len0', '[0.0]');
        Observer.Expect('f0len1', '[0]');
        Observer.Expect('f0len2', '[0.]');
        Observer.Expect('f0len3', '[0.0]');
        Observer.Expect('f0len4', '[ 0.0]');
        Observer.Expect('f0len5', '[  0.0]');
        Observer.Expect('f0len6', '[   0.0]');
        Observer.Expect('f0len7', '[    0.0]');
        Observer.Expect('f0len8', '[     0.0]');
        Observer.Expect('f0len9', '[      0.0]');
        Observer.Expect('f0len10', '[       0.0]');
        Observer.Expect('f0len16', '[             0.0]');
        Observer.Expect('f9len0', '[0.0]');
        Observer.Expect('f9len1', '[0]');
        Observer.Expect('f9len2', '[0.]');
        Observer.Expect('f9len3', '[0.0]');
        Observer.Expect('f9len4', '[ 0.0]');
        Observer.Expect('f9len5', '[  0.0]');
        Observer.Expect('f9len6', '[   0.0]');
        Observer.Expect('f9len7', '[    0.0]');
        Observer.Expect('f9len8', '[     0.0]');
        Observer.Expect('f9len9', '[      0.0]');
        Observer.Expect('f9len10', '[       0.0]');
        Observer.Expect('f9len16', '[             0.0]');
        Observer.Verify();
    end;
}
