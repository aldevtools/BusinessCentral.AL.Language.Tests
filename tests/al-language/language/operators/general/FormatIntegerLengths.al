// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-operators-and-expressions
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers. The corpus CI matrix confirms.
// BC versions: 27, 28, 29
// Probe for al-runner issue 10643 (pull request 10661, review round 5): Format of an Integer value (5, 1234, -5, 0, -1234) with a length of 1, 2, 3, 4, 5, 6, 10 and 100 that is an integer literal, an Integer, a whole Decimal, a Variant that holds a whole Decimal, a Variant that holds a Decimal quotient (2 * length div 2) and a Variant that holds an Integer, in the standard format 9, in the standard format 0 and without a format number. Each test records the text for every length.
// Fact: the text is the number right-aligned (padded with blanks on the left) to the length; a text longer than the length is cut to its first characters, so Format(1234, 3, 9) is 123, Format(-5, 1, 9) is a minus sign and Format(5, 100, 9) is the 5 with 99 blanks before it. Zero is 0 and a negative value has its minus sign in the first position. The same for every length form (literal, Integer, whole Decimal, Variant of a Decimal, Variant of a quotient, Variant of an Integer) and for the standard format 9, 0 and no format.
codeunit 90895 "LT DMR Format Int Lens"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Int_P5_Lit_F9()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 5;
        Res := Format(I, 1, 9);
        Observer.Observe('len1', '[' + Res + ']');
        Res := Format(I, 2, 9);
        Observer.Observe('len2', '[' + Res + ']');
        Res := Format(I, 3, 9);
        Observer.Observe('len3', '[' + Res + ']');
        Res := Format(I, 4, 9);
        Observer.Observe('len4', '[' + Res + ']');
        Res := Format(I, 5, 9);
        Observer.Observe('len5', '[' + Res + ']');
        Res := Format(I, 6, 9);
        Observer.Observe('len6', '[' + Res + ']');
        Res := Format(I, 10, 9);
        Observer.Observe('len10', '[' + Res + ']');
        Res := Format(I, 100, 9);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[5]');
        Observer.Expect('len2', '[ 5]');
        Observer.Expect('len3', '[  5]');
        Observer.Expect('len4', '[   5]');
        Observer.Expect('len5', '[    5]');
        Observer.Expect('len6', '[     5]');
        Observer.Expect('len10', '[         5]');
        Observer.Expect('len100', '[                                                                                                   5]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_P5_Lit_F0()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 5;
        Res := Format(I, 1, 0);
        Observer.Observe('len1', '[' + Res + ']');
        Res := Format(I, 2, 0);
        Observer.Observe('len2', '[' + Res + ']');
        Res := Format(I, 3, 0);
        Observer.Observe('len3', '[' + Res + ']');
        Res := Format(I, 4, 0);
        Observer.Observe('len4', '[' + Res + ']');
        Res := Format(I, 5, 0);
        Observer.Observe('len5', '[' + Res + ']');
        Res := Format(I, 6, 0);
        Observer.Observe('len6', '[' + Res + ']');
        Res := Format(I, 10, 0);
        Observer.Observe('len10', '[' + Res + ']');
        Res := Format(I, 100, 0);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[5]');
        Observer.Expect('len2', '[ 5]');
        Observer.Expect('len3', '[  5]');
        Observer.Expect('len4', '[   5]');
        Observer.Expect('len5', '[    5]');
        Observer.Expect('len6', '[     5]');
        Observer.Expect('len10', '[         5]');
        Observer.Expect('len100', '[                                                                                                   5]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_P5_Lit_FNone()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 5;
        Res := Format(I, 1);
        Observer.Observe('len1', '[' + Res + ']');
        Res := Format(I, 2);
        Observer.Observe('len2', '[' + Res + ']');
        Res := Format(I, 3);
        Observer.Observe('len3', '[' + Res + ']');
        Res := Format(I, 4);
        Observer.Observe('len4', '[' + Res + ']');
        Res := Format(I, 5);
        Observer.Observe('len5', '[' + Res + ']');
        Res := Format(I, 6);
        Observer.Observe('len6', '[' + Res + ']');
        Res := Format(I, 10);
        Observer.Observe('len10', '[' + Res + ']');
        Res := Format(I, 100);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[5]');
        Observer.Expect('len2', '[ 5]');
        Observer.Expect('len3', '[  5]');
        Observer.Expect('len4', '[   5]');
        Observer.Expect('len5', '[    5]');
        Observer.Expect('len6', '[     5]');
        Observer.Expect('len10', '[         5]');
        Observer.Expect('len100', '[                                                                                                   5]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_P5_Int_F9()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 5;
        LI := 1;
        Res := Format(I, LI, 9);
        Observer.Observe('len1', '[' + Res + ']');
        LI := 2;
        Res := Format(I, LI, 9);
        Observer.Observe('len2', '[' + Res + ']');
        LI := 3;
        Res := Format(I, LI, 9);
        Observer.Observe('len3', '[' + Res + ']');
        LI := 4;
        Res := Format(I, LI, 9);
        Observer.Observe('len4', '[' + Res + ']');
        LI := 5;
        Res := Format(I, LI, 9);
        Observer.Observe('len5', '[' + Res + ']');
        LI := 6;
        Res := Format(I, LI, 9);
        Observer.Observe('len6', '[' + Res + ']');
        LI := 10;
        Res := Format(I, LI, 9);
        Observer.Observe('len10', '[' + Res + ']');
        LI := 100;
        Res := Format(I, LI, 9);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[5]');
        Observer.Expect('len2', '[ 5]');
        Observer.Expect('len3', '[  5]');
        Observer.Expect('len4', '[   5]');
        Observer.Expect('len5', '[    5]');
        Observer.Expect('len6', '[     5]');
        Observer.Expect('len10', '[         5]');
        Observer.Expect('len100', '[                                                                                                   5]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_P5_Int_F0()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 5;
        LI := 1;
        Res := Format(I, LI, 0);
        Observer.Observe('len1', '[' + Res + ']');
        LI := 2;
        Res := Format(I, LI, 0);
        Observer.Observe('len2', '[' + Res + ']');
        LI := 3;
        Res := Format(I, LI, 0);
        Observer.Observe('len3', '[' + Res + ']');
        LI := 4;
        Res := Format(I, LI, 0);
        Observer.Observe('len4', '[' + Res + ']');
        LI := 5;
        Res := Format(I, LI, 0);
        Observer.Observe('len5', '[' + Res + ']');
        LI := 6;
        Res := Format(I, LI, 0);
        Observer.Observe('len6', '[' + Res + ']');
        LI := 10;
        Res := Format(I, LI, 0);
        Observer.Observe('len10', '[' + Res + ']');
        LI := 100;
        Res := Format(I, LI, 0);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[5]');
        Observer.Expect('len2', '[ 5]');
        Observer.Expect('len3', '[  5]');
        Observer.Expect('len4', '[   5]');
        Observer.Expect('len5', '[    5]');
        Observer.Expect('len6', '[     5]');
        Observer.Expect('len10', '[         5]');
        Observer.Expect('len100', '[                                                                                                   5]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_P5_Int_FNone()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 5;
        LI := 1;
        Res := Format(I, LI);
        Observer.Observe('len1', '[' + Res + ']');
        LI := 2;
        Res := Format(I, LI);
        Observer.Observe('len2', '[' + Res + ']');
        LI := 3;
        Res := Format(I, LI);
        Observer.Observe('len3', '[' + Res + ']');
        LI := 4;
        Res := Format(I, LI);
        Observer.Observe('len4', '[' + Res + ']');
        LI := 5;
        Res := Format(I, LI);
        Observer.Observe('len5', '[' + Res + ']');
        LI := 6;
        Res := Format(I, LI);
        Observer.Observe('len6', '[' + Res + ']');
        LI := 10;
        Res := Format(I, LI);
        Observer.Observe('len10', '[' + Res + ']');
        LI := 100;
        Res := Format(I, LI);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[5]');
        Observer.Expect('len2', '[ 5]');
        Observer.Expect('len3', '[  5]');
        Observer.Expect('len4', '[   5]');
        Observer.Expect('len5', '[    5]');
        Observer.Expect('len6', '[     5]');
        Observer.Expect('len10', '[         5]');
        Observer.Expect('len100', '[                                                                                                   5]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_P5_Dec_F9()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 5;
        LD := 1.0;
        Res := Format(I, LD, 9);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 2.0;
        Res := Format(I, LD, 9);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 3.0;
        Res := Format(I, LD, 9);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 4.0;
        Res := Format(I, LD, 9);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 5.0;
        Res := Format(I, LD, 9);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 6.0;
        Res := Format(I, LD, 9);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 10.0;
        Res := Format(I, LD, 9);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 100.0;
        Res := Format(I, LD, 9);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[5]');
        Observer.Expect('len2', '[ 5]');
        Observer.Expect('len3', '[  5]');
        Observer.Expect('len4', '[   5]');
        Observer.Expect('len5', '[    5]');
        Observer.Expect('len6', '[     5]');
        Observer.Expect('len10', '[         5]');
        Observer.Expect('len100', '[                                                                                                   5]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_P5_Dec_F0()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 5;
        LD := 1.0;
        Res := Format(I, LD, 0);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 2.0;
        Res := Format(I, LD, 0);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 3.0;
        Res := Format(I, LD, 0);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 4.0;
        Res := Format(I, LD, 0);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 5.0;
        Res := Format(I, LD, 0);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 6.0;
        Res := Format(I, LD, 0);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 10.0;
        Res := Format(I, LD, 0);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 100.0;
        Res := Format(I, LD, 0);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[5]');
        Observer.Expect('len2', '[ 5]');
        Observer.Expect('len3', '[  5]');
        Observer.Expect('len4', '[   5]');
        Observer.Expect('len5', '[    5]');
        Observer.Expect('len6', '[     5]');
        Observer.Expect('len10', '[         5]');
        Observer.Expect('len100', '[                                                                                                   5]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_P5_Dec_FNone()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 5;
        LD := 1.0;
        Res := Format(I, LD);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 2.0;
        Res := Format(I, LD);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 3.0;
        Res := Format(I, LD);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 4.0;
        Res := Format(I, LD);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 5.0;
        Res := Format(I, LD);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 6.0;
        Res := Format(I, LD);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 10.0;
        Res := Format(I, LD);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 100.0;
        Res := Format(I, LD);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[5]');
        Observer.Expect('len2', '[ 5]');
        Observer.Expect('len3', '[  5]');
        Observer.Expect('len4', '[   5]');
        Observer.Expect('len5', '[    5]');
        Observer.Expect('len6', '[     5]');
        Observer.Expect('len10', '[         5]');
        Observer.Expect('len100', '[                                                                                                   5]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_P5_VarDec_F9()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 5;
        LD := 1.0;
        LV := LD;
        Res := Format(I, LV, 9);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 2.0;
        LV := LD;
        Res := Format(I, LV, 9);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 3.0;
        LV := LD;
        Res := Format(I, LV, 9);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 4.0;
        LV := LD;
        Res := Format(I, LV, 9);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 5.0;
        LV := LD;
        Res := Format(I, LV, 9);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 6.0;
        LV := LD;
        Res := Format(I, LV, 9);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 10.0;
        LV := LD;
        Res := Format(I, LV, 9);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 100.0;
        LV := LD;
        Res := Format(I, LV, 9);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[5]');
        Observer.Expect('len2', '[ 5]');
        Observer.Expect('len3', '[  5]');
        Observer.Expect('len4', '[   5]');
        Observer.Expect('len5', '[    5]');
        Observer.Expect('len6', '[     5]');
        Observer.Expect('len10', '[         5]');
        Observer.Expect('len100', '[                                                                                                   5]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_P5_VarDec_F0()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 5;
        LD := 1.0;
        LV := LD;
        Res := Format(I, LV, 0);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 2.0;
        LV := LD;
        Res := Format(I, LV, 0);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 3.0;
        LV := LD;
        Res := Format(I, LV, 0);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 4.0;
        LV := LD;
        Res := Format(I, LV, 0);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 5.0;
        LV := LD;
        Res := Format(I, LV, 0);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 6.0;
        LV := LD;
        Res := Format(I, LV, 0);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 10.0;
        LV := LD;
        Res := Format(I, LV, 0);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 100.0;
        LV := LD;
        Res := Format(I, LV, 0);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[5]');
        Observer.Expect('len2', '[ 5]');
        Observer.Expect('len3', '[  5]');
        Observer.Expect('len4', '[   5]');
        Observer.Expect('len5', '[    5]');
        Observer.Expect('len6', '[     5]');
        Observer.Expect('len10', '[         5]');
        Observer.Expect('len100', '[                                                                                                   5]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_P5_VarDec_FNone()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 5;
        LD := 1.0;
        LV := LD;
        Res := Format(I, LV);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 2.0;
        LV := LD;
        Res := Format(I, LV);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 3.0;
        LV := LD;
        Res := Format(I, LV);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 4.0;
        LV := LD;
        Res := Format(I, LV);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 5.0;
        LV := LD;
        Res := Format(I, LV);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 6.0;
        LV := LD;
        Res := Format(I, LV);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 10.0;
        LV := LD;
        Res := Format(I, LV);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 100.0;
        LV := LD;
        Res := Format(I, LV);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[5]');
        Observer.Expect('len2', '[ 5]');
        Observer.Expect('len3', '[  5]');
        Observer.Expect('len4', '[   5]');
        Observer.Expect('len5', '[    5]');
        Observer.Expect('len6', '[     5]');
        Observer.Expect('len10', '[         5]');
        Observer.Expect('len100', '[                                                                                                   5]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_P5_VarQuot_F9()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 5;
        LD := 2.0;
        LV := LD div 2;
        Res := Format(I, LV, 9);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 4.0;
        LV := LD div 2;
        Res := Format(I, LV, 9);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 6.0;
        LV := LD div 2;
        Res := Format(I, LV, 9);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 8.0;
        LV := LD div 2;
        Res := Format(I, LV, 9);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 10.0;
        LV := LD div 2;
        Res := Format(I, LV, 9);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 12.0;
        LV := LD div 2;
        Res := Format(I, LV, 9);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 20.0;
        LV := LD div 2;
        Res := Format(I, LV, 9);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 200.0;
        LV := LD div 2;
        Res := Format(I, LV, 9);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[5]');
        Observer.Expect('len2', '[ 5]');
        Observer.Expect('len3', '[  5]');
        Observer.Expect('len4', '[   5]');
        Observer.Expect('len5', '[    5]');
        Observer.Expect('len6', '[     5]');
        Observer.Expect('len10', '[         5]');
        Observer.Expect('len100', '[                                                                                                   5]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_P5_VarQuot_F0()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 5;
        LD := 2.0;
        LV := LD div 2;
        Res := Format(I, LV, 0);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 4.0;
        LV := LD div 2;
        Res := Format(I, LV, 0);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 6.0;
        LV := LD div 2;
        Res := Format(I, LV, 0);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 8.0;
        LV := LD div 2;
        Res := Format(I, LV, 0);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 10.0;
        LV := LD div 2;
        Res := Format(I, LV, 0);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 12.0;
        LV := LD div 2;
        Res := Format(I, LV, 0);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 20.0;
        LV := LD div 2;
        Res := Format(I, LV, 0);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 200.0;
        LV := LD div 2;
        Res := Format(I, LV, 0);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[5]');
        Observer.Expect('len2', '[ 5]');
        Observer.Expect('len3', '[  5]');
        Observer.Expect('len4', '[   5]');
        Observer.Expect('len5', '[    5]');
        Observer.Expect('len6', '[     5]');
        Observer.Expect('len10', '[         5]');
        Observer.Expect('len100', '[                                                                                                   5]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_P5_VarQuot_FNone()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 5;
        LD := 2.0;
        LV := LD div 2;
        Res := Format(I, LV);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 4.0;
        LV := LD div 2;
        Res := Format(I, LV);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 6.0;
        LV := LD div 2;
        Res := Format(I, LV);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 8.0;
        LV := LD div 2;
        Res := Format(I, LV);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 10.0;
        LV := LD div 2;
        Res := Format(I, LV);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 12.0;
        LV := LD div 2;
        Res := Format(I, LV);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 20.0;
        LV := LD div 2;
        Res := Format(I, LV);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 200.0;
        LV := LD div 2;
        Res := Format(I, LV);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[5]');
        Observer.Expect('len2', '[ 5]');
        Observer.Expect('len3', '[  5]');
        Observer.Expect('len4', '[   5]');
        Observer.Expect('len5', '[    5]');
        Observer.Expect('len6', '[     5]');
        Observer.Expect('len10', '[         5]');
        Observer.Expect('len100', '[                                                                                                   5]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_P5_VarInt_F9()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 5;
        LI := 1;
        LV := LI;
        Res := Format(I, LV, 9);
        Observer.Observe('len1', '[' + Res + ']');
        LI := 2;
        LV := LI;
        Res := Format(I, LV, 9);
        Observer.Observe('len2', '[' + Res + ']');
        LI := 3;
        LV := LI;
        Res := Format(I, LV, 9);
        Observer.Observe('len3', '[' + Res + ']');
        LI := 4;
        LV := LI;
        Res := Format(I, LV, 9);
        Observer.Observe('len4', '[' + Res + ']');
        LI := 5;
        LV := LI;
        Res := Format(I, LV, 9);
        Observer.Observe('len5', '[' + Res + ']');
        LI := 6;
        LV := LI;
        Res := Format(I, LV, 9);
        Observer.Observe('len6', '[' + Res + ']');
        LI := 10;
        LV := LI;
        Res := Format(I, LV, 9);
        Observer.Observe('len10', '[' + Res + ']');
        LI := 100;
        LV := LI;
        Res := Format(I, LV, 9);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[5]');
        Observer.Expect('len2', '[ 5]');
        Observer.Expect('len3', '[  5]');
        Observer.Expect('len4', '[   5]');
        Observer.Expect('len5', '[    5]');
        Observer.Expect('len6', '[     5]');
        Observer.Expect('len10', '[         5]');
        Observer.Expect('len100', '[                                                                                                   5]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_P5_VarInt_F0()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 5;
        LI := 1;
        LV := LI;
        Res := Format(I, LV, 0);
        Observer.Observe('len1', '[' + Res + ']');
        LI := 2;
        LV := LI;
        Res := Format(I, LV, 0);
        Observer.Observe('len2', '[' + Res + ']');
        LI := 3;
        LV := LI;
        Res := Format(I, LV, 0);
        Observer.Observe('len3', '[' + Res + ']');
        LI := 4;
        LV := LI;
        Res := Format(I, LV, 0);
        Observer.Observe('len4', '[' + Res + ']');
        LI := 5;
        LV := LI;
        Res := Format(I, LV, 0);
        Observer.Observe('len5', '[' + Res + ']');
        LI := 6;
        LV := LI;
        Res := Format(I, LV, 0);
        Observer.Observe('len6', '[' + Res + ']');
        LI := 10;
        LV := LI;
        Res := Format(I, LV, 0);
        Observer.Observe('len10', '[' + Res + ']');
        LI := 100;
        LV := LI;
        Res := Format(I, LV, 0);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[5]');
        Observer.Expect('len2', '[ 5]');
        Observer.Expect('len3', '[  5]');
        Observer.Expect('len4', '[   5]');
        Observer.Expect('len5', '[    5]');
        Observer.Expect('len6', '[     5]');
        Observer.Expect('len10', '[         5]');
        Observer.Expect('len100', '[                                                                                                   5]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_P5_VarInt_FNone()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 5;
        LI := 1;
        LV := LI;
        Res := Format(I, LV);
        Observer.Observe('len1', '[' + Res + ']');
        LI := 2;
        LV := LI;
        Res := Format(I, LV);
        Observer.Observe('len2', '[' + Res + ']');
        LI := 3;
        LV := LI;
        Res := Format(I, LV);
        Observer.Observe('len3', '[' + Res + ']');
        LI := 4;
        LV := LI;
        Res := Format(I, LV);
        Observer.Observe('len4', '[' + Res + ']');
        LI := 5;
        LV := LI;
        Res := Format(I, LV);
        Observer.Observe('len5', '[' + Res + ']');
        LI := 6;
        LV := LI;
        Res := Format(I, LV);
        Observer.Observe('len6', '[' + Res + ']');
        LI := 10;
        LV := LI;
        Res := Format(I, LV);
        Observer.Observe('len10', '[' + Res + ']');
        LI := 100;
        LV := LI;
        Res := Format(I, LV);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[5]');
        Observer.Expect('len2', '[ 5]');
        Observer.Expect('len3', '[  5]');
        Observer.Expect('len4', '[   5]');
        Observer.Expect('len5', '[    5]');
        Observer.Expect('len6', '[     5]');
        Observer.Expect('len10', '[         5]');
        Observer.Expect('len100', '[                                                                                                   5]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_P1234_Lit_F9()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 1234;
        Res := Format(I, 1, 9);
        Observer.Observe('len1', '[' + Res + ']');
        Res := Format(I, 2, 9);
        Observer.Observe('len2', '[' + Res + ']');
        Res := Format(I, 3, 9);
        Observer.Observe('len3', '[' + Res + ']');
        Res := Format(I, 4, 9);
        Observer.Observe('len4', '[' + Res + ']');
        Res := Format(I, 5, 9);
        Observer.Observe('len5', '[' + Res + ']');
        Res := Format(I, 6, 9);
        Observer.Observe('len6', '[' + Res + ']');
        Res := Format(I, 10, 9);
        Observer.Observe('len10', '[' + Res + ']');
        Res := Format(I, 100, 9);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[1]');
        Observer.Expect('len2', '[12]');
        Observer.Expect('len3', '[123]');
        Observer.Expect('len4', '[1234]');
        Observer.Expect('len5', '[ 1234]');
        Observer.Expect('len6', '[  1234]');
        Observer.Expect('len10', '[      1234]');
        Observer.Expect('len100', '[                                                                                                1234]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_P1234_Lit_F0()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 1234;
        Res := Format(I, 1, 0);
        Observer.Observe('len1', '[' + Res + ']');
        Res := Format(I, 2, 0);
        Observer.Observe('len2', '[' + Res + ']');
        Res := Format(I, 3, 0);
        Observer.Observe('len3', '[' + Res + ']');
        Res := Format(I, 4, 0);
        Observer.Observe('len4', '[' + Res + ']');
        Res := Format(I, 5, 0);
        Observer.Observe('len5', '[' + Res + ']');
        Res := Format(I, 6, 0);
        Observer.Observe('len6', '[' + Res + ']');
        Res := Format(I, 10, 0);
        Observer.Observe('len10', '[' + Res + ']');
        Res := Format(I, 100, 0);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[1]');
        Observer.Expect('len2', '[12]');
        Observer.Expect('len3', '[123]');
        Observer.Expect('len4', '[1234]');
        Observer.Expect('len5', '[ 1234]');
        Observer.Expect('len6', '[  1234]');
        Observer.Expect('len10', '[      1234]');
        Observer.Expect('len100', '[                                                                                                1234]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_P1234_Lit_FNone()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 1234;
        Res := Format(I, 1);
        Observer.Observe('len1', '[' + Res + ']');
        Res := Format(I, 2);
        Observer.Observe('len2', '[' + Res + ']');
        Res := Format(I, 3);
        Observer.Observe('len3', '[' + Res + ']');
        Res := Format(I, 4);
        Observer.Observe('len4', '[' + Res + ']');
        Res := Format(I, 5);
        Observer.Observe('len5', '[' + Res + ']');
        Res := Format(I, 6);
        Observer.Observe('len6', '[' + Res + ']');
        Res := Format(I, 10);
        Observer.Observe('len10', '[' + Res + ']');
        Res := Format(I, 100);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[1]');
        Observer.Expect('len2', '[12]');
        Observer.Expect('len3', '[123]');
        Observer.Expect('len4', '[1234]');
        Observer.Expect('len5', '[ 1234]');
        Observer.Expect('len6', '[  1234]');
        Observer.Expect('len10', '[      1234]');
        Observer.Expect('len100', '[                                                                                                1234]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_P1234_Int_F9()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 1234;
        LI := 1;
        Res := Format(I, LI, 9);
        Observer.Observe('len1', '[' + Res + ']');
        LI := 2;
        Res := Format(I, LI, 9);
        Observer.Observe('len2', '[' + Res + ']');
        LI := 3;
        Res := Format(I, LI, 9);
        Observer.Observe('len3', '[' + Res + ']');
        LI := 4;
        Res := Format(I, LI, 9);
        Observer.Observe('len4', '[' + Res + ']');
        LI := 5;
        Res := Format(I, LI, 9);
        Observer.Observe('len5', '[' + Res + ']');
        LI := 6;
        Res := Format(I, LI, 9);
        Observer.Observe('len6', '[' + Res + ']');
        LI := 10;
        Res := Format(I, LI, 9);
        Observer.Observe('len10', '[' + Res + ']');
        LI := 100;
        Res := Format(I, LI, 9);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[1]');
        Observer.Expect('len2', '[12]');
        Observer.Expect('len3', '[123]');
        Observer.Expect('len4', '[1234]');
        Observer.Expect('len5', '[ 1234]');
        Observer.Expect('len6', '[  1234]');
        Observer.Expect('len10', '[      1234]');
        Observer.Expect('len100', '[                                                                                                1234]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_P1234_Int_F0()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 1234;
        LI := 1;
        Res := Format(I, LI, 0);
        Observer.Observe('len1', '[' + Res + ']');
        LI := 2;
        Res := Format(I, LI, 0);
        Observer.Observe('len2', '[' + Res + ']');
        LI := 3;
        Res := Format(I, LI, 0);
        Observer.Observe('len3', '[' + Res + ']');
        LI := 4;
        Res := Format(I, LI, 0);
        Observer.Observe('len4', '[' + Res + ']');
        LI := 5;
        Res := Format(I, LI, 0);
        Observer.Observe('len5', '[' + Res + ']');
        LI := 6;
        Res := Format(I, LI, 0);
        Observer.Observe('len6', '[' + Res + ']');
        LI := 10;
        Res := Format(I, LI, 0);
        Observer.Observe('len10', '[' + Res + ']');
        LI := 100;
        Res := Format(I, LI, 0);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[1]');
        Observer.Expect('len2', '[12]');
        Observer.Expect('len3', '[123]');
        Observer.Expect('len4', '[1234]');
        Observer.Expect('len5', '[ 1234]');
        Observer.Expect('len6', '[  1234]');
        Observer.Expect('len10', '[      1234]');
        Observer.Expect('len100', '[                                                                                                1234]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_P1234_Int_FNone()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 1234;
        LI := 1;
        Res := Format(I, LI);
        Observer.Observe('len1', '[' + Res + ']');
        LI := 2;
        Res := Format(I, LI);
        Observer.Observe('len2', '[' + Res + ']');
        LI := 3;
        Res := Format(I, LI);
        Observer.Observe('len3', '[' + Res + ']');
        LI := 4;
        Res := Format(I, LI);
        Observer.Observe('len4', '[' + Res + ']');
        LI := 5;
        Res := Format(I, LI);
        Observer.Observe('len5', '[' + Res + ']');
        LI := 6;
        Res := Format(I, LI);
        Observer.Observe('len6', '[' + Res + ']');
        LI := 10;
        Res := Format(I, LI);
        Observer.Observe('len10', '[' + Res + ']');
        LI := 100;
        Res := Format(I, LI);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[1]');
        Observer.Expect('len2', '[12]');
        Observer.Expect('len3', '[123]');
        Observer.Expect('len4', '[1234]');
        Observer.Expect('len5', '[ 1234]');
        Observer.Expect('len6', '[  1234]');
        Observer.Expect('len10', '[      1234]');
        Observer.Expect('len100', '[                                                                                                1234]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_P1234_Dec_F9()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 1234;
        LD := 1.0;
        Res := Format(I, LD, 9);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 2.0;
        Res := Format(I, LD, 9);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 3.0;
        Res := Format(I, LD, 9);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 4.0;
        Res := Format(I, LD, 9);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 5.0;
        Res := Format(I, LD, 9);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 6.0;
        Res := Format(I, LD, 9);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 10.0;
        Res := Format(I, LD, 9);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 100.0;
        Res := Format(I, LD, 9);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[1]');
        Observer.Expect('len2', '[12]');
        Observer.Expect('len3', '[123]');
        Observer.Expect('len4', '[1234]');
        Observer.Expect('len5', '[ 1234]');
        Observer.Expect('len6', '[  1234]');
        Observer.Expect('len10', '[      1234]');
        Observer.Expect('len100', '[                                                                                                1234]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_P1234_Dec_F0()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 1234;
        LD := 1.0;
        Res := Format(I, LD, 0);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 2.0;
        Res := Format(I, LD, 0);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 3.0;
        Res := Format(I, LD, 0);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 4.0;
        Res := Format(I, LD, 0);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 5.0;
        Res := Format(I, LD, 0);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 6.0;
        Res := Format(I, LD, 0);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 10.0;
        Res := Format(I, LD, 0);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 100.0;
        Res := Format(I, LD, 0);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[1]');
        Observer.Expect('len2', '[12]');
        Observer.Expect('len3', '[123]');
        Observer.Expect('len4', '[1234]');
        Observer.Expect('len5', '[ 1234]');
        Observer.Expect('len6', '[  1234]');
        Observer.Expect('len10', '[      1234]');
        Observer.Expect('len100', '[                                                                                                1234]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_P1234_Dec_FNone()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 1234;
        LD := 1.0;
        Res := Format(I, LD);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 2.0;
        Res := Format(I, LD);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 3.0;
        Res := Format(I, LD);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 4.0;
        Res := Format(I, LD);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 5.0;
        Res := Format(I, LD);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 6.0;
        Res := Format(I, LD);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 10.0;
        Res := Format(I, LD);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 100.0;
        Res := Format(I, LD);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[1]');
        Observer.Expect('len2', '[12]');
        Observer.Expect('len3', '[123]');
        Observer.Expect('len4', '[1234]');
        Observer.Expect('len5', '[ 1234]');
        Observer.Expect('len6', '[  1234]');
        Observer.Expect('len10', '[      1234]');
        Observer.Expect('len100', '[                                                                                                1234]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_P1234_VarDec_F9()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 1234;
        LD := 1.0;
        LV := LD;
        Res := Format(I, LV, 9);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 2.0;
        LV := LD;
        Res := Format(I, LV, 9);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 3.0;
        LV := LD;
        Res := Format(I, LV, 9);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 4.0;
        LV := LD;
        Res := Format(I, LV, 9);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 5.0;
        LV := LD;
        Res := Format(I, LV, 9);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 6.0;
        LV := LD;
        Res := Format(I, LV, 9);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 10.0;
        LV := LD;
        Res := Format(I, LV, 9);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 100.0;
        LV := LD;
        Res := Format(I, LV, 9);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[1]');
        Observer.Expect('len2', '[12]');
        Observer.Expect('len3', '[123]');
        Observer.Expect('len4', '[1234]');
        Observer.Expect('len5', '[ 1234]');
        Observer.Expect('len6', '[  1234]');
        Observer.Expect('len10', '[      1234]');
        Observer.Expect('len100', '[                                                                                                1234]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_P1234_VarDec_F0()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 1234;
        LD := 1.0;
        LV := LD;
        Res := Format(I, LV, 0);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 2.0;
        LV := LD;
        Res := Format(I, LV, 0);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 3.0;
        LV := LD;
        Res := Format(I, LV, 0);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 4.0;
        LV := LD;
        Res := Format(I, LV, 0);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 5.0;
        LV := LD;
        Res := Format(I, LV, 0);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 6.0;
        LV := LD;
        Res := Format(I, LV, 0);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 10.0;
        LV := LD;
        Res := Format(I, LV, 0);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 100.0;
        LV := LD;
        Res := Format(I, LV, 0);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[1]');
        Observer.Expect('len2', '[12]');
        Observer.Expect('len3', '[123]');
        Observer.Expect('len4', '[1234]');
        Observer.Expect('len5', '[ 1234]');
        Observer.Expect('len6', '[  1234]');
        Observer.Expect('len10', '[      1234]');
        Observer.Expect('len100', '[                                                                                                1234]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_P1234_VarDec_FNone()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 1234;
        LD := 1.0;
        LV := LD;
        Res := Format(I, LV);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 2.0;
        LV := LD;
        Res := Format(I, LV);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 3.0;
        LV := LD;
        Res := Format(I, LV);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 4.0;
        LV := LD;
        Res := Format(I, LV);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 5.0;
        LV := LD;
        Res := Format(I, LV);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 6.0;
        LV := LD;
        Res := Format(I, LV);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 10.0;
        LV := LD;
        Res := Format(I, LV);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 100.0;
        LV := LD;
        Res := Format(I, LV);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[1]');
        Observer.Expect('len2', '[12]');
        Observer.Expect('len3', '[123]');
        Observer.Expect('len4', '[1234]');
        Observer.Expect('len5', '[ 1234]');
        Observer.Expect('len6', '[  1234]');
        Observer.Expect('len10', '[      1234]');
        Observer.Expect('len100', '[                                                                                                1234]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_P1234_VarQuot_F9()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 1234;
        LD := 2.0;
        LV := LD div 2;
        Res := Format(I, LV, 9);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 4.0;
        LV := LD div 2;
        Res := Format(I, LV, 9);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 6.0;
        LV := LD div 2;
        Res := Format(I, LV, 9);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 8.0;
        LV := LD div 2;
        Res := Format(I, LV, 9);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 10.0;
        LV := LD div 2;
        Res := Format(I, LV, 9);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 12.0;
        LV := LD div 2;
        Res := Format(I, LV, 9);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 20.0;
        LV := LD div 2;
        Res := Format(I, LV, 9);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 200.0;
        LV := LD div 2;
        Res := Format(I, LV, 9);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[1]');
        Observer.Expect('len2', '[12]');
        Observer.Expect('len3', '[123]');
        Observer.Expect('len4', '[1234]');
        Observer.Expect('len5', '[ 1234]');
        Observer.Expect('len6', '[  1234]');
        Observer.Expect('len10', '[      1234]');
        Observer.Expect('len100', '[                                                                                                1234]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_P1234_VarQuot_F0()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 1234;
        LD := 2.0;
        LV := LD div 2;
        Res := Format(I, LV, 0);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 4.0;
        LV := LD div 2;
        Res := Format(I, LV, 0);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 6.0;
        LV := LD div 2;
        Res := Format(I, LV, 0);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 8.0;
        LV := LD div 2;
        Res := Format(I, LV, 0);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 10.0;
        LV := LD div 2;
        Res := Format(I, LV, 0);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 12.0;
        LV := LD div 2;
        Res := Format(I, LV, 0);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 20.0;
        LV := LD div 2;
        Res := Format(I, LV, 0);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 200.0;
        LV := LD div 2;
        Res := Format(I, LV, 0);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[1]');
        Observer.Expect('len2', '[12]');
        Observer.Expect('len3', '[123]');
        Observer.Expect('len4', '[1234]');
        Observer.Expect('len5', '[ 1234]');
        Observer.Expect('len6', '[  1234]');
        Observer.Expect('len10', '[      1234]');
        Observer.Expect('len100', '[                                                                                                1234]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_P1234_VarQuot_FNone()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 1234;
        LD := 2.0;
        LV := LD div 2;
        Res := Format(I, LV);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 4.0;
        LV := LD div 2;
        Res := Format(I, LV);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 6.0;
        LV := LD div 2;
        Res := Format(I, LV);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 8.0;
        LV := LD div 2;
        Res := Format(I, LV);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 10.0;
        LV := LD div 2;
        Res := Format(I, LV);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 12.0;
        LV := LD div 2;
        Res := Format(I, LV);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 20.0;
        LV := LD div 2;
        Res := Format(I, LV);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 200.0;
        LV := LD div 2;
        Res := Format(I, LV);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[1]');
        Observer.Expect('len2', '[12]');
        Observer.Expect('len3', '[123]');
        Observer.Expect('len4', '[1234]');
        Observer.Expect('len5', '[ 1234]');
        Observer.Expect('len6', '[  1234]');
        Observer.Expect('len10', '[      1234]');
        Observer.Expect('len100', '[                                                                                                1234]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_P1234_VarInt_F9()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 1234;
        LI := 1;
        LV := LI;
        Res := Format(I, LV, 9);
        Observer.Observe('len1', '[' + Res + ']');
        LI := 2;
        LV := LI;
        Res := Format(I, LV, 9);
        Observer.Observe('len2', '[' + Res + ']');
        LI := 3;
        LV := LI;
        Res := Format(I, LV, 9);
        Observer.Observe('len3', '[' + Res + ']');
        LI := 4;
        LV := LI;
        Res := Format(I, LV, 9);
        Observer.Observe('len4', '[' + Res + ']');
        LI := 5;
        LV := LI;
        Res := Format(I, LV, 9);
        Observer.Observe('len5', '[' + Res + ']');
        LI := 6;
        LV := LI;
        Res := Format(I, LV, 9);
        Observer.Observe('len6', '[' + Res + ']');
        LI := 10;
        LV := LI;
        Res := Format(I, LV, 9);
        Observer.Observe('len10', '[' + Res + ']');
        LI := 100;
        LV := LI;
        Res := Format(I, LV, 9);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[1]');
        Observer.Expect('len2', '[12]');
        Observer.Expect('len3', '[123]');
        Observer.Expect('len4', '[1234]');
        Observer.Expect('len5', '[ 1234]');
        Observer.Expect('len6', '[  1234]');
        Observer.Expect('len10', '[      1234]');
        Observer.Expect('len100', '[                                                                                                1234]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_P1234_VarInt_F0()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 1234;
        LI := 1;
        LV := LI;
        Res := Format(I, LV, 0);
        Observer.Observe('len1', '[' + Res + ']');
        LI := 2;
        LV := LI;
        Res := Format(I, LV, 0);
        Observer.Observe('len2', '[' + Res + ']');
        LI := 3;
        LV := LI;
        Res := Format(I, LV, 0);
        Observer.Observe('len3', '[' + Res + ']');
        LI := 4;
        LV := LI;
        Res := Format(I, LV, 0);
        Observer.Observe('len4', '[' + Res + ']');
        LI := 5;
        LV := LI;
        Res := Format(I, LV, 0);
        Observer.Observe('len5', '[' + Res + ']');
        LI := 6;
        LV := LI;
        Res := Format(I, LV, 0);
        Observer.Observe('len6', '[' + Res + ']');
        LI := 10;
        LV := LI;
        Res := Format(I, LV, 0);
        Observer.Observe('len10', '[' + Res + ']');
        LI := 100;
        LV := LI;
        Res := Format(I, LV, 0);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[1]');
        Observer.Expect('len2', '[12]');
        Observer.Expect('len3', '[123]');
        Observer.Expect('len4', '[1234]');
        Observer.Expect('len5', '[ 1234]');
        Observer.Expect('len6', '[  1234]');
        Observer.Expect('len10', '[      1234]');
        Observer.Expect('len100', '[                                                                                                1234]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_P1234_VarInt_FNone()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 1234;
        LI := 1;
        LV := LI;
        Res := Format(I, LV);
        Observer.Observe('len1', '[' + Res + ']');
        LI := 2;
        LV := LI;
        Res := Format(I, LV);
        Observer.Observe('len2', '[' + Res + ']');
        LI := 3;
        LV := LI;
        Res := Format(I, LV);
        Observer.Observe('len3', '[' + Res + ']');
        LI := 4;
        LV := LI;
        Res := Format(I, LV);
        Observer.Observe('len4', '[' + Res + ']');
        LI := 5;
        LV := LI;
        Res := Format(I, LV);
        Observer.Observe('len5', '[' + Res + ']');
        LI := 6;
        LV := LI;
        Res := Format(I, LV);
        Observer.Observe('len6', '[' + Res + ']');
        LI := 10;
        LV := LI;
        Res := Format(I, LV);
        Observer.Observe('len10', '[' + Res + ']');
        LI := 100;
        LV := LI;
        Res := Format(I, LV);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[1]');
        Observer.Expect('len2', '[12]');
        Observer.Expect('len3', '[123]');
        Observer.Expect('len4', '[1234]');
        Observer.Expect('len5', '[ 1234]');
        Observer.Expect('len6', '[  1234]');
        Observer.Expect('len10', '[      1234]');
        Observer.Expect('len100', '[                                                                                                1234]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_N5_Lit_F9()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := -5;
        Res := Format(I, 1, 9);
        Observer.Observe('len1', '[' + Res + ']');
        Res := Format(I, 2, 9);
        Observer.Observe('len2', '[' + Res + ']');
        Res := Format(I, 3, 9);
        Observer.Observe('len3', '[' + Res + ']');
        Res := Format(I, 4, 9);
        Observer.Observe('len4', '[' + Res + ']');
        Res := Format(I, 5, 9);
        Observer.Observe('len5', '[' + Res + ']');
        Res := Format(I, 6, 9);
        Observer.Observe('len6', '[' + Res + ']');
        Res := Format(I, 10, 9);
        Observer.Observe('len10', '[' + Res + ']');
        Res := Format(I, 100, 9);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[-]');
        Observer.Expect('len2', '[-5]');
        Observer.Expect('len3', '[ -5]');
        Observer.Expect('len4', '[  -5]');
        Observer.Expect('len5', '[   -5]');
        Observer.Expect('len6', '[    -5]');
        Observer.Expect('len10', '[        -5]');
        Observer.Expect('len100', '[                                                                                                  -5]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_N5_Lit_F0()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := -5;
        Res := Format(I, 1, 0);
        Observer.Observe('len1', '[' + Res + ']');
        Res := Format(I, 2, 0);
        Observer.Observe('len2', '[' + Res + ']');
        Res := Format(I, 3, 0);
        Observer.Observe('len3', '[' + Res + ']');
        Res := Format(I, 4, 0);
        Observer.Observe('len4', '[' + Res + ']');
        Res := Format(I, 5, 0);
        Observer.Observe('len5', '[' + Res + ']');
        Res := Format(I, 6, 0);
        Observer.Observe('len6', '[' + Res + ']');
        Res := Format(I, 10, 0);
        Observer.Observe('len10', '[' + Res + ']');
        Res := Format(I, 100, 0);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[-]');
        Observer.Expect('len2', '[-5]');
        Observer.Expect('len3', '[ -5]');
        Observer.Expect('len4', '[  -5]');
        Observer.Expect('len5', '[   -5]');
        Observer.Expect('len6', '[    -5]');
        Observer.Expect('len10', '[        -5]');
        Observer.Expect('len100', '[                                                                                                  -5]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_N5_Lit_FNone()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := -5;
        Res := Format(I, 1);
        Observer.Observe('len1', '[' + Res + ']');
        Res := Format(I, 2);
        Observer.Observe('len2', '[' + Res + ']');
        Res := Format(I, 3);
        Observer.Observe('len3', '[' + Res + ']');
        Res := Format(I, 4);
        Observer.Observe('len4', '[' + Res + ']');
        Res := Format(I, 5);
        Observer.Observe('len5', '[' + Res + ']');
        Res := Format(I, 6);
        Observer.Observe('len6', '[' + Res + ']');
        Res := Format(I, 10);
        Observer.Observe('len10', '[' + Res + ']');
        Res := Format(I, 100);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[-]');
        Observer.Expect('len2', '[-5]');
        Observer.Expect('len3', '[ -5]');
        Observer.Expect('len4', '[  -5]');
        Observer.Expect('len5', '[   -5]');
        Observer.Expect('len6', '[    -5]');
        Observer.Expect('len10', '[        -5]');
        Observer.Expect('len100', '[                                                                                                  -5]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_N5_Int_F9()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := -5;
        LI := 1;
        Res := Format(I, LI, 9);
        Observer.Observe('len1', '[' + Res + ']');
        LI := 2;
        Res := Format(I, LI, 9);
        Observer.Observe('len2', '[' + Res + ']');
        LI := 3;
        Res := Format(I, LI, 9);
        Observer.Observe('len3', '[' + Res + ']');
        LI := 4;
        Res := Format(I, LI, 9);
        Observer.Observe('len4', '[' + Res + ']');
        LI := 5;
        Res := Format(I, LI, 9);
        Observer.Observe('len5', '[' + Res + ']');
        LI := 6;
        Res := Format(I, LI, 9);
        Observer.Observe('len6', '[' + Res + ']');
        LI := 10;
        Res := Format(I, LI, 9);
        Observer.Observe('len10', '[' + Res + ']');
        LI := 100;
        Res := Format(I, LI, 9);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[-]');
        Observer.Expect('len2', '[-5]');
        Observer.Expect('len3', '[ -5]');
        Observer.Expect('len4', '[  -5]');
        Observer.Expect('len5', '[   -5]');
        Observer.Expect('len6', '[    -5]');
        Observer.Expect('len10', '[        -5]');
        Observer.Expect('len100', '[                                                                                                  -5]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_N5_Int_F0()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := -5;
        LI := 1;
        Res := Format(I, LI, 0);
        Observer.Observe('len1', '[' + Res + ']');
        LI := 2;
        Res := Format(I, LI, 0);
        Observer.Observe('len2', '[' + Res + ']');
        LI := 3;
        Res := Format(I, LI, 0);
        Observer.Observe('len3', '[' + Res + ']');
        LI := 4;
        Res := Format(I, LI, 0);
        Observer.Observe('len4', '[' + Res + ']');
        LI := 5;
        Res := Format(I, LI, 0);
        Observer.Observe('len5', '[' + Res + ']');
        LI := 6;
        Res := Format(I, LI, 0);
        Observer.Observe('len6', '[' + Res + ']');
        LI := 10;
        Res := Format(I, LI, 0);
        Observer.Observe('len10', '[' + Res + ']');
        LI := 100;
        Res := Format(I, LI, 0);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[-]');
        Observer.Expect('len2', '[-5]');
        Observer.Expect('len3', '[ -5]');
        Observer.Expect('len4', '[  -5]');
        Observer.Expect('len5', '[   -5]');
        Observer.Expect('len6', '[    -5]');
        Observer.Expect('len10', '[        -5]');
        Observer.Expect('len100', '[                                                                                                  -5]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_N5_Int_FNone()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := -5;
        LI := 1;
        Res := Format(I, LI);
        Observer.Observe('len1', '[' + Res + ']');
        LI := 2;
        Res := Format(I, LI);
        Observer.Observe('len2', '[' + Res + ']');
        LI := 3;
        Res := Format(I, LI);
        Observer.Observe('len3', '[' + Res + ']');
        LI := 4;
        Res := Format(I, LI);
        Observer.Observe('len4', '[' + Res + ']');
        LI := 5;
        Res := Format(I, LI);
        Observer.Observe('len5', '[' + Res + ']');
        LI := 6;
        Res := Format(I, LI);
        Observer.Observe('len6', '[' + Res + ']');
        LI := 10;
        Res := Format(I, LI);
        Observer.Observe('len10', '[' + Res + ']');
        LI := 100;
        Res := Format(I, LI);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[-]');
        Observer.Expect('len2', '[-5]');
        Observer.Expect('len3', '[ -5]');
        Observer.Expect('len4', '[  -5]');
        Observer.Expect('len5', '[   -5]');
        Observer.Expect('len6', '[    -5]');
        Observer.Expect('len10', '[        -5]');
        Observer.Expect('len100', '[                                                                                                  -5]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_N5_Dec_F9()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := -5;
        LD := 1.0;
        Res := Format(I, LD, 9);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 2.0;
        Res := Format(I, LD, 9);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 3.0;
        Res := Format(I, LD, 9);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 4.0;
        Res := Format(I, LD, 9);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 5.0;
        Res := Format(I, LD, 9);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 6.0;
        Res := Format(I, LD, 9);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 10.0;
        Res := Format(I, LD, 9);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 100.0;
        Res := Format(I, LD, 9);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[-]');
        Observer.Expect('len2', '[-5]');
        Observer.Expect('len3', '[ -5]');
        Observer.Expect('len4', '[  -5]');
        Observer.Expect('len5', '[   -5]');
        Observer.Expect('len6', '[    -5]');
        Observer.Expect('len10', '[        -5]');
        Observer.Expect('len100', '[                                                                                                  -5]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_N5_Dec_F0()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := -5;
        LD := 1.0;
        Res := Format(I, LD, 0);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 2.0;
        Res := Format(I, LD, 0);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 3.0;
        Res := Format(I, LD, 0);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 4.0;
        Res := Format(I, LD, 0);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 5.0;
        Res := Format(I, LD, 0);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 6.0;
        Res := Format(I, LD, 0);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 10.0;
        Res := Format(I, LD, 0);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 100.0;
        Res := Format(I, LD, 0);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[-]');
        Observer.Expect('len2', '[-5]');
        Observer.Expect('len3', '[ -5]');
        Observer.Expect('len4', '[  -5]');
        Observer.Expect('len5', '[   -5]');
        Observer.Expect('len6', '[    -5]');
        Observer.Expect('len10', '[        -5]');
        Observer.Expect('len100', '[                                                                                                  -5]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_N5_Dec_FNone()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := -5;
        LD := 1.0;
        Res := Format(I, LD);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 2.0;
        Res := Format(I, LD);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 3.0;
        Res := Format(I, LD);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 4.0;
        Res := Format(I, LD);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 5.0;
        Res := Format(I, LD);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 6.0;
        Res := Format(I, LD);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 10.0;
        Res := Format(I, LD);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 100.0;
        Res := Format(I, LD);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[-]');
        Observer.Expect('len2', '[-5]');
        Observer.Expect('len3', '[ -5]');
        Observer.Expect('len4', '[  -5]');
        Observer.Expect('len5', '[   -5]');
        Observer.Expect('len6', '[    -5]');
        Observer.Expect('len10', '[        -5]');
        Observer.Expect('len100', '[                                                                                                  -5]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_N5_VarDec_F9()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := -5;
        LD := 1.0;
        LV := LD;
        Res := Format(I, LV, 9);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 2.0;
        LV := LD;
        Res := Format(I, LV, 9);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 3.0;
        LV := LD;
        Res := Format(I, LV, 9);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 4.0;
        LV := LD;
        Res := Format(I, LV, 9);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 5.0;
        LV := LD;
        Res := Format(I, LV, 9);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 6.0;
        LV := LD;
        Res := Format(I, LV, 9);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 10.0;
        LV := LD;
        Res := Format(I, LV, 9);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 100.0;
        LV := LD;
        Res := Format(I, LV, 9);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[-]');
        Observer.Expect('len2', '[-5]');
        Observer.Expect('len3', '[ -5]');
        Observer.Expect('len4', '[  -5]');
        Observer.Expect('len5', '[   -5]');
        Observer.Expect('len6', '[    -5]');
        Observer.Expect('len10', '[        -5]');
        Observer.Expect('len100', '[                                                                                                  -5]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_N5_VarDec_F0()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := -5;
        LD := 1.0;
        LV := LD;
        Res := Format(I, LV, 0);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 2.0;
        LV := LD;
        Res := Format(I, LV, 0);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 3.0;
        LV := LD;
        Res := Format(I, LV, 0);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 4.0;
        LV := LD;
        Res := Format(I, LV, 0);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 5.0;
        LV := LD;
        Res := Format(I, LV, 0);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 6.0;
        LV := LD;
        Res := Format(I, LV, 0);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 10.0;
        LV := LD;
        Res := Format(I, LV, 0);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 100.0;
        LV := LD;
        Res := Format(I, LV, 0);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[-]');
        Observer.Expect('len2', '[-5]');
        Observer.Expect('len3', '[ -5]');
        Observer.Expect('len4', '[  -5]');
        Observer.Expect('len5', '[   -5]');
        Observer.Expect('len6', '[    -5]');
        Observer.Expect('len10', '[        -5]');
        Observer.Expect('len100', '[                                                                                                  -5]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_N5_VarDec_FNone()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := -5;
        LD := 1.0;
        LV := LD;
        Res := Format(I, LV);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 2.0;
        LV := LD;
        Res := Format(I, LV);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 3.0;
        LV := LD;
        Res := Format(I, LV);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 4.0;
        LV := LD;
        Res := Format(I, LV);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 5.0;
        LV := LD;
        Res := Format(I, LV);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 6.0;
        LV := LD;
        Res := Format(I, LV);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 10.0;
        LV := LD;
        Res := Format(I, LV);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 100.0;
        LV := LD;
        Res := Format(I, LV);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[-]');
        Observer.Expect('len2', '[-5]');
        Observer.Expect('len3', '[ -5]');
        Observer.Expect('len4', '[  -5]');
        Observer.Expect('len5', '[   -5]');
        Observer.Expect('len6', '[    -5]');
        Observer.Expect('len10', '[        -5]');
        Observer.Expect('len100', '[                                                                                                  -5]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_N5_VarQuot_F9()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := -5;
        LD := 2.0;
        LV := LD div 2;
        Res := Format(I, LV, 9);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 4.0;
        LV := LD div 2;
        Res := Format(I, LV, 9);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 6.0;
        LV := LD div 2;
        Res := Format(I, LV, 9);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 8.0;
        LV := LD div 2;
        Res := Format(I, LV, 9);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 10.0;
        LV := LD div 2;
        Res := Format(I, LV, 9);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 12.0;
        LV := LD div 2;
        Res := Format(I, LV, 9);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 20.0;
        LV := LD div 2;
        Res := Format(I, LV, 9);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 200.0;
        LV := LD div 2;
        Res := Format(I, LV, 9);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[-]');
        Observer.Expect('len2', '[-5]');
        Observer.Expect('len3', '[ -5]');
        Observer.Expect('len4', '[  -5]');
        Observer.Expect('len5', '[   -5]');
        Observer.Expect('len6', '[    -5]');
        Observer.Expect('len10', '[        -5]');
        Observer.Expect('len100', '[                                                                                                  -5]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_N5_VarQuot_F0()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := -5;
        LD := 2.0;
        LV := LD div 2;
        Res := Format(I, LV, 0);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 4.0;
        LV := LD div 2;
        Res := Format(I, LV, 0);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 6.0;
        LV := LD div 2;
        Res := Format(I, LV, 0);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 8.0;
        LV := LD div 2;
        Res := Format(I, LV, 0);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 10.0;
        LV := LD div 2;
        Res := Format(I, LV, 0);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 12.0;
        LV := LD div 2;
        Res := Format(I, LV, 0);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 20.0;
        LV := LD div 2;
        Res := Format(I, LV, 0);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 200.0;
        LV := LD div 2;
        Res := Format(I, LV, 0);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[-]');
        Observer.Expect('len2', '[-5]');
        Observer.Expect('len3', '[ -5]');
        Observer.Expect('len4', '[  -5]');
        Observer.Expect('len5', '[   -5]');
        Observer.Expect('len6', '[    -5]');
        Observer.Expect('len10', '[        -5]');
        Observer.Expect('len100', '[                                                                                                  -5]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_N5_VarQuot_FNone()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := -5;
        LD := 2.0;
        LV := LD div 2;
        Res := Format(I, LV);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 4.0;
        LV := LD div 2;
        Res := Format(I, LV);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 6.0;
        LV := LD div 2;
        Res := Format(I, LV);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 8.0;
        LV := LD div 2;
        Res := Format(I, LV);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 10.0;
        LV := LD div 2;
        Res := Format(I, LV);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 12.0;
        LV := LD div 2;
        Res := Format(I, LV);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 20.0;
        LV := LD div 2;
        Res := Format(I, LV);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 200.0;
        LV := LD div 2;
        Res := Format(I, LV);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[-]');
        Observer.Expect('len2', '[-5]');
        Observer.Expect('len3', '[ -5]');
        Observer.Expect('len4', '[  -5]');
        Observer.Expect('len5', '[   -5]');
        Observer.Expect('len6', '[    -5]');
        Observer.Expect('len10', '[        -5]');
        Observer.Expect('len100', '[                                                                                                  -5]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_N5_VarInt_F9()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := -5;
        LI := 1;
        LV := LI;
        Res := Format(I, LV, 9);
        Observer.Observe('len1', '[' + Res + ']');
        LI := 2;
        LV := LI;
        Res := Format(I, LV, 9);
        Observer.Observe('len2', '[' + Res + ']');
        LI := 3;
        LV := LI;
        Res := Format(I, LV, 9);
        Observer.Observe('len3', '[' + Res + ']');
        LI := 4;
        LV := LI;
        Res := Format(I, LV, 9);
        Observer.Observe('len4', '[' + Res + ']');
        LI := 5;
        LV := LI;
        Res := Format(I, LV, 9);
        Observer.Observe('len5', '[' + Res + ']');
        LI := 6;
        LV := LI;
        Res := Format(I, LV, 9);
        Observer.Observe('len6', '[' + Res + ']');
        LI := 10;
        LV := LI;
        Res := Format(I, LV, 9);
        Observer.Observe('len10', '[' + Res + ']');
        LI := 100;
        LV := LI;
        Res := Format(I, LV, 9);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[-]');
        Observer.Expect('len2', '[-5]');
        Observer.Expect('len3', '[ -5]');
        Observer.Expect('len4', '[  -5]');
        Observer.Expect('len5', '[   -5]');
        Observer.Expect('len6', '[    -5]');
        Observer.Expect('len10', '[        -5]');
        Observer.Expect('len100', '[                                                                                                  -5]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_N5_VarInt_F0()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := -5;
        LI := 1;
        LV := LI;
        Res := Format(I, LV, 0);
        Observer.Observe('len1', '[' + Res + ']');
        LI := 2;
        LV := LI;
        Res := Format(I, LV, 0);
        Observer.Observe('len2', '[' + Res + ']');
        LI := 3;
        LV := LI;
        Res := Format(I, LV, 0);
        Observer.Observe('len3', '[' + Res + ']');
        LI := 4;
        LV := LI;
        Res := Format(I, LV, 0);
        Observer.Observe('len4', '[' + Res + ']');
        LI := 5;
        LV := LI;
        Res := Format(I, LV, 0);
        Observer.Observe('len5', '[' + Res + ']');
        LI := 6;
        LV := LI;
        Res := Format(I, LV, 0);
        Observer.Observe('len6', '[' + Res + ']');
        LI := 10;
        LV := LI;
        Res := Format(I, LV, 0);
        Observer.Observe('len10', '[' + Res + ']');
        LI := 100;
        LV := LI;
        Res := Format(I, LV, 0);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[-]');
        Observer.Expect('len2', '[-5]');
        Observer.Expect('len3', '[ -5]');
        Observer.Expect('len4', '[  -5]');
        Observer.Expect('len5', '[   -5]');
        Observer.Expect('len6', '[    -5]');
        Observer.Expect('len10', '[        -5]');
        Observer.Expect('len100', '[                                                                                                  -5]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_N5_VarInt_FNone()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := -5;
        LI := 1;
        LV := LI;
        Res := Format(I, LV);
        Observer.Observe('len1', '[' + Res + ']');
        LI := 2;
        LV := LI;
        Res := Format(I, LV);
        Observer.Observe('len2', '[' + Res + ']');
        LI := 3;
        LV := LI;
        Res := Format(I, LV);
        Observer.Observe('len3', '[' + Res + ']');
        LI := 4;
        LV := LI;
        Res := Format(I, LV);
        Observer.Observe('len4', '[' + Res + ']');
        LI := 5;
        LV := LI;
        Res := Format(I, LV);
        Observer.Observe('len5', '[' + Res + ']');
        LI := 6;
        LV := LI;
        Res := Format(I, LV);
        Observer.Observe('len6', '[' + Res + ']');
        LI := 10;
        LV := LI;
        Res := Format(I, LV);
        Observer.Observe('len10', '[' + Res + ']');
        LI := 100;
        LV := LI;
        Res := Format(I, LV);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[-]');
        Observer.Expect('len2', '[-5]');
        Observer.Expect('len3', '[ -5]');
        Observer.Expect('len4', '[  -5]');
        Observer.Expect('len5', '[   -5]');
        Observer.Expect('len6', '[    -5]');
        Observer.Expect('len10', '[        -5]');
        Observer.Expect('len100', '[                                                                                                  -5]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_Z_Lit_F9()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 0;
        Res := Format(I, 1, 9);
        Observer.Observe('len1', '[' + Res + ']');
        Res := Format(I, 2, 9);
        Observer.Observe('len2', '[' + Res + ']');
        Res := Format(I, 3, 9);
        Observer.Observe('len3', '[' + Res + ']');
        Res := Format(I, 4, 9);
        Observer.Observe('len4', '[' + Res + ']');
        Res := Format(I, 5, 9);
        Observer.Observe('len5', '[' + Res + ']');
        Res := Format(I, 6, 9);
        Observer.Observe('len6', '[' + Res + ']');
        Res := Format(I, 10, 9);
        Observer.Observe('len10', '[' + Res + ']');
        Res := Format(I, 100, 9);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[0]');
        Observer.Expect('len2', '[ 0]');
        Observer.Expect('len3', '[  0]');
        Observer.Expect('len4', '[   0]');
        Observer.Expect('len5', '[    0]');
        Observer.Expect('len6', '[     0]');
        Observer.Expect('len10', '[         0]');
        Observer.Expect('len100', '[                                                                                                   0]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_Z_Lit_F0()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 0;
        Res := Format(I, 1, 0);
        Observer.Observe('len1', '[' + Res + ']');
        Res := Format(I, 2, 0);
        Observer.Observe('len2', '[' + Res + ']');
        Res := Format(I, 3, 0);
        Observer.Observe('len3', '[' + Res + ']');
        Res := Format(I, 4, 0);
        Observer.Observe('len4', '[' + Res + ']');
        Res := Format(I, 5, 0);
        Observer.Observe('len5', '[' + Res + ']');
        Res := Format(I, 6, 0);
        Observer.Observe('len6', '[' + Res + ']');
        Res := Format(I, 10, 0);
        Observer.Observe('len10', '[' + Res + ']');
        Res := Format(I, 100, 0);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[0]');
        Observer.Expect('len2', '[ 0]');
        Observer.Expect('len3', '[  0]');
        Observer.Expect('len4', '[   0]');
        Observer.Expect('len5', '[    0]');
        Observer.Expect('len6', '[     0]');
        Observer.Expect('len10', '[         0]');
        Observer.Expect('len100', '[                                                                                                   0]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_Z_Lit_FNone()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 0;
        Res := Format(I, 1);
        Observer.Observe('len1', '[' + Res + ']');
        Res := Format(I, 2);
        Observer.Observe('len2', '[' + Res + ']');
        Res := Format(I, 3);
        Observer.Observe('len3', '[' + Res + ']');
        Res := Format(I, 4);
        Observer.Observe('len4', '[' + Res + ']');
        Res := Format(I, 5);
        Observer.Observe('len5', '[' + Res + ']');
        Res := Format(I, 6);
        Observer.Observe('len6', '[' + Res + ']');
        Res := Format(I, 10);
        Observer.Observe('len10', '[' + Res + ']');
        Res := Format(I, 100);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[0]');
        Observer.Expect('len2', '[ 0]');
        Observer.Expect('len3', '[  0]');
        Observer.Expect('len4', '[   0]');
        Observer.Expect('len5', '[    0]');
        Observer.Expect('len6', '[     0]');
        Observer.Expect('len10', '[         0]');
        Observer.Expect('len100', '[                                                                                                   0]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_Z_Int_F9()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 0;
        LI := 1;
        Res := Format(I, LI, 9);
        Observer.Observe('len1', '[' + Res + ']');
        LI := 2;
        Res := Format(I, LI, 9);
        Observer.Observe('len2', '[' + Res + ']');
        LI := 3;
        Res := Format(I, LI, 9);
        Observer.Observe('len3', '[' + Res + ']');
        LI := 4;
        Res := Format(I, LI, 9);
        Observer.Observe('len4', '[' + Res + ']');
        LI := 5;
        Res := Format(I, LI, 9);
        Observer.Observe('len5', '[' + Res + ']');
        LI := 6;
        Res := Format(I, LI, 9);
        Observer.Observe('len6', '[' + Res + ']');
        LI := 10;
        Res := Format(I, LI, 9);
        Observer.Observe('len10', '[' + Res + ']');
        LI := 100;
        Res := Format(I, LI, 9);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[0]');
        Observer.Expect('len2', '[ 0]');
        Observer.Expect('len3', '[  0]');
        Observer.Expect('len4', '[   0]');
        Observer.Expect('len5', '[    0]');
        Observer.Expect('len6', '[     0]');
        Observer.Expect('len10', '[         0]');
        Observer.Expect('len100', '[                                                                                                   0]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_Z_Int_F0()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 0;
        LI := 1;
        Res := Format(I, LI, 0);
        Observer.Observe('len1', '[' + Res + ']');
        LI := 2;
        Res := Format(I, LI, 0);
        Observer.Observe('len2', '[' + Res + ']');
        LI := 3;
        Res := Format(I, LI, 0);
        Observer.Observe('len3', '[' + Res + ']');
        LI := 4;
        Res := Format(I, LI, 0);
        Observer.Observe('len4', '[' + Res + ']');
        LI := 5;
        Res := Format(I, LI, 0);
        Observer.Observe('len5', '[' + Res + ']');
        LI := 6;
        Res := Format(I, LI, 0);
        Observer.Observe('len6', '[' + Res + ']');
        LI := 10;
        Res := Format(I, LI, 0);
        Observer.Observe('len10', '[' + Res + ']');
        LI := 100;
        Res := Format(I, LI, 0);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[0]');
        Observer.Expect('len2', '[ 0]');
        Observer.Expect('len3', '[  0]');
        Observer.Expect('len4', '[   0]');
        Observer.Expect('len5', '[    0]');
        Observer.Expect('len6', '[     0]');
        Observer.Expect('len10', '[         0]');
        Observer.Expect('len100', '[                                                                                                   0]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_Z_Int_FNone()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 0;
        LI := 1;
        Res := Format(I, LI);
        Observer.Observe('len1', '[' + Res + ']');
        LI := 2;
        Res := Format(I, LI);
        Observer.Observe('len2', '[' + Res + ']');
        LI := 3;
        Res := Format(I, LI);
        Observer.Observe('len3', '[' + Res + ']');
        LI := 4;
        Res := Format(I, LI);
        Observer.Observe('len4', '[' + Res + ']');
        LI := 5;
        Res := Format(I, LI);
        Observer.Observe('len5', '[' + Res + ']');
        LI := 6;
        Res := Format(I, LI);
        Observer.Observe('len6', '[' + Res + ']');
        LI := 10;
        Res := Format(I, LI);
        Observer.Observe('len10', '[' + Res + ']');
        LI := 100;
        Res := Format(I, LI);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[0]');
        Observer.Expect('len2', '[ 0]');
        Observer.Expect('len3', '[  0]');
        Observer.Expect('len4', '[   0]');
        Observer.Expect('len5', '[    0]');
        Observer.Expect('len6', '[     0]');
        Observer.Expect('len10', '[         0]');
        Observer.Expect('len100', '[                                                                                                   0]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_Z_Dec_F9()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 0;
        LD := 1.0;
        Res := Format(I, LD, 9);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 2.0;
        Res := Format(I, LD, 9);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 3.0;
        Res := Format(I, LD, 9);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 4.0;
        Res := Format(I, LD, 9);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 5.0;
        Res := Format(I, LD, 9);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 6.0;
        Res := Format(I, LD, 9);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 10.0;
        Res := Format(I, LD, 9);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 100.0;
        Res := Format(I, LD, 9);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[0]');
        Observer.Expect('len2', '[ 0]');
        Observer.Expect('len3', '[  0]');
        Observer.Expect('len4', '[   0]');
        Observer.Expect('len5', '[    0]');
        Observer.Expect('len6', '[     0]');
        Observer.Expect('len10', '[         0]');
        Observer.Expect('len100', '[                                                                                                   0]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_Z_Dec_F0()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 0;
        LD := 1.0;
        Res := Format(I, LD, 0);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 2.0;
        Res := Format(I, LD, 0);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 3.0;
        Res := Format(I, LD, 0);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 4.0;
        Res := Format(I, LD, 0);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 5.0;
        Res := Format(I, LD, 0);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 6.0;
        Res := Format(I, LD, 0);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 10.0;
        Res := Format(I, LD, 0);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 100.0;
        Res := Format(I, LD, 0);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[0]');
        Observer.Expect('len2', '[ 0]');
        Observer.Expect('len3', '[  0]');
        Observer.Expect('len4', '[   0]');
        Observer.Expect('len5', '[    0]');
        Observer.Expect('len6', '[     0]');
        Observer.Expect('len10', '[         0]');
        Observer.Expect('len100', '[                                                                                                   0]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_Z_Dec_FNone()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 0;
        LD := 1.0;
        Res := Format(I, LD);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 2.0;
        Res := Format(I, LD);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 3.0;
        Res := Format(I, LD);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 4.0;
        Res := Format(I, LD);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 5.0;
        Res := Format(I, LD);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 6.0;
        Res := Format(I, LD);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 10.0;
        Res := Format(I, LD);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 100.0;
        Res := Format(I, LD);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[0]');
        Observer.Expect('len2', '[ 0]');
        Observer.Expect('len3', '[  0]');
        Observer.Expect('len4', '[   0]');
        Observer.Expect('len5', '[    0]');
        Observer.Expect('len6', '[     0]');
        Observer.Expect('len10', '[         0]');
        Observer.Expect('len100', '[                                                                                                   0]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_Z_VarDec_F9()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 0;
        LD := 1.0;
        LV := LD;
        Res := Format(I, LV, 9);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 2.0;
        LV := LD;
        Res := Format(I, LV, 9);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 3.0;
        LV := LD;
        Res := Format(I, LV, 9);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 4.0;
        LV := LD;
        Res := Format(I, LV, 9);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 5.0;
        LV := LD;
        Res := Format(I, LV, 9);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 6.0;
        LV := LD;
        Res := Format(I, LV, 9);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 10.0;
        LV := LD;
        Res := Format(I, LV, 9);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 100.0;
        LV := LD;
        Res := Format(I, LV, 9);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[0]');
        Observer.Expect('len2', '[ 0]');
        Observer.Expect('len3', '[  0]');
        Observer.Expect('len4', '[   0]');
        Observer.Expect('len5', '[    0]');
        Observer.Expect('len6', '[     0]');
        Observer.Expect('len10', '[         0]');
        Observer.Expect('len100', '[                                                                                                   0]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_Z_VarDec_F0()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 0;
        LD := 1.0;
        LV := LD;
        Res := Format(I, LV, 0);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 2.0;
        LV := LD;
        Res := Format(I, LV, 0);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 3.0;
        LV := LD;
        Res := Format(I, LV, 0);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 4.0;
        LV := LD;
        Res := Format(I, LV, 0);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 5.0;
        LV := LD;
        Res := Format(I, LV, 0);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 6.0;
        LV := LD;
        Res := Format(I, LV, 0);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 10.0;
        LV := LD;
        Res := Format(I, LV, 0);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 100.0;
        LV := LD;
        Res := Format(I, LV, 0);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[0]');
        Observer.Expect('len2', '[ 0]');
        Observer.Expect('len3', '[  0]');
        Observer.Expect('len4', '[   0]');
        Observer.Expect('len5', '[    0]');
        Observer.Expect('len6', '[     0]');
        Observer.Expect('len10', '[         0]');
        Observer.Expect('len100', '[                                                                                                   0]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_Z_VarDec_FNone()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 0;
        LD := 1.0;
        LV := LD;
        Res := Format(I, LV);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 2.0;
        LV := LD;
        Res := Format(I, LV);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 3.0;
        LV := LD;
        Res := Format(I, LV);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 4.0;
        LV := LD;
        Res := Format(I, LV);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 5.0;
        LV := LD;
        Res := Format(I, LV);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 6.0;
        LV := LD;
        Res := Format(I, LV);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 10.0;
        LV := LD;
        Res := Format(I, LV);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 100.0;
        LV := LD;
        Res := Format(I, LV);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[0]');
        Observer.Expect('len2', '[ 0]');
        Observer.Expect('len3', '[  0]');
        Observer.Expect('len4', '[   0]');
        Observer.Expect('len5', '[    0]');
        Observer.Expect('len6', '[     0]');
        Observer.Expect('len10', '[         0]');
        Observer.Expect('len100', '[                                                                                                   0]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_Z_VarQuot_F9()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 0;
        LD := 2.0;
        LV := LD div 2;
        Res := Format(I, LV, 9);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 4.0;
        LV := LD div 2;
        Res := Format(I, LV, 9);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 6.0;
        LV := LD div 2;
        Res := Format(I, LV, 9);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 8.0;
        LV := LD div 2;
        Res := Format(I, LV, 9);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 10.0;
        LV := LD div 2;
        Res := Format(I, LV, 9);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 12.0;
        LV := LD div 2;
        Res := Format(I, LV, 9);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 20.0;
        LV := LD div 2;
        Res := Format(I, LV, 9);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 200.0;
        LV := LD div 2;
        Res := Format(I, LV, 9);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[0]');
        Observer.Expect('len2', '[ 0]');
        Observer.Expect('len3', '[  0]');
        Observer.Expect('len4', '[   0]');
        Observer.Expect('len5', '[    0]');
        Observer.Expect('len6', '[     0]');
        Observer.Expect('len10', '[         0]');
        Observer.Expect('len100', '[                                                                                                   0]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_Z_VarQuot_F0()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 0;
        LD := 2.0;
        LV := LD div 2;
        Res := Format(I, LV, 0);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 4.0;
        LV := LD div 2;
        Res := Format(I, LV, 0);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 6.0;
        LV := LD div 2;
        Res := Format(I, LV, 0);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 8.0;
        LV := LD div 2;
        Res := Format(I, LV, 0);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 10.0;
        LV := LD div 2;
        Res := Format(I, LV, 0);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 12.0;
        LV := LD div 2;
        Res := Format(I, LV, 0);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 20.0;
        LV := LD div 2;
        Res := Format(I, LV, 0);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 200.0;
        LV := LD div 2;
        Res := Format(I, LV, 0);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[0]');
        Observer.Expect('len2', '[ 0]');
        Observer.Expect('len3', '[  0]');
        Observer.Expect('len4', '[   0]');
        Observer.Expect('len5', '[    0]');
        Observer.Expect('len6', '[     0]');
        Observer.Expect('len10', '[         0]');
        Observer.Expect('len100', '[                                                                                                   0]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_Z_VarQuot_FNone()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 0;
        LD := 2.0;
        LV := LD div 2;
        Res := Format(I, LV);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 4.0;
        LV := LD div 2;
        Res := Format(I, LV);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 6.0;
        LV := LD div 2;
        Res := Format(I, LV);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 8.0;
        LV := LD div 2;
        Res := Format(I, LV);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 10.0;
        LV := LD div 2;
        Res := Format(I, LV);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 12.0;
        LV := LD div 2;
        Res := Format(I, LV);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 20.0;
        LV := LD div 2;
        Res := Format(I, LV);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 200.0;
        LV := LD div 2;
        Res := Format(I, LV);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[0]');
        Observer.Expect('len2', '[ 0]');
        Observer.Expect('len3', '[  0]');
        Observer.Expect('len4', '[   0]');
        Observer.Expect('len5', '[    0]');
        Observer.Expect('len6', '[     0]');
        Observer.Expect('len10', '[         0]');
        Observer.Expect('len100', '[                                                                                                   0]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_Z_VarInt_F9()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 0;
        LI := 1;
        LV := LI;
        Res := Format(I, LV, 9);
        Observer.Observe('len1', '[' + Res + ']');
        LI := 2;
        LV := LI;
        Res := Format(I, LV, 9);
        Observer.Observe('len2', '[' + Res + ']');
        LI := 3;
        LV := LI;
        Res := Format(I, LV, 9);
        Observer.Observe('len3', '[' + Res + ']');
        LI := 4;
        LV := LI;
        Res := Format(I, LV, 9);
        Observer.Observe('len4', '[' + Res + ']');
        LI := 5;
        LV := LI;
        Res := Format(I, LV, 9);
        Observer.Observe('len5', '[' + Res + ']');
        LI := 6;
        LV := LI;
        Res := Format(I, LV, 9);
        Observer.Observe('len6', '[' + Res + ']');
        LI := 10;
        LV := LI;
        Res := Format(I, LV, 9);
        Observer.Observe('len10', '[' + Res + ']');
        LI := 100;
        LV := LI;
        Res := Format(I, LV, 9);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[0]');
        Observer.Expect('len2', '[ 0]');
        Observer.Expect('len3', '[  0]');
        Observer.Expect('len4', '[   0]');
        Observer.Expect('len5', '[    0]');
        Observer.Expect('len6', '[     0]');
        Observer.Expect('len10', '[         0]');
        Observer.Expect('len100', '[                                                                                                   0]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_Z_VarInt_F0()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 0;
        LI := 1;
        LV := LI;
        Res := Format(I, LV, 0);
        Observer.Observe('len1', '[' + Res + ']');
        LI := 2;
        LV := LI;
        Res := Format(I, LV, 0);
        Observer.Observe('len2', '[' + Res + ']');
        LI := 3;
        LV := LI;
        Res := Format(I, LV, 0);
        Observer.Observe('len3', '[' + Res + ']');
        LI := 4;
        LV := LI;
        Res := Format(I, LV, 0);
        Observer.Observe('len4', '[' + Res + ']');
        LI := 5;
        LV := LI;
        Res := Format(I, LV, 0);
        Observer.Observe('len5', '[' + Res + ']');
        LI := 6;
        LV := LI;
        Res := Format(I, LV, 0);
        Observer.Observe('len6', '[' + Res + ']');
        LI := 10;
        LV := LI;
        Res := Format(I, LV, 0);
        Observer.Observe('len10', '[' + Res + ']');
        LI := 100;
        LV := LI;
        Res := Format(I, LV, 0);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[0]');
        Observer.Expect('len2', '[ 0]');
        Observer.Expect('len3', '[  0]');
        Observer.Expect('len4', '[   0]');
        Observer.Expect('len5', '[    0]');
        Observer.Expect('len6', '[     0]');
        Observer.Expect('len10', '[         0]');
        Observer.Expect('len100', '[                                                                                                   0]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_Z_VarInt_FNone()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := 0;
        LI := 1;
        LV := LI;
        Res := Format(I, LV);
        Observer.Observe('len1', '[' + Res + ']');
        LI := 2;
        LV := LI;
        Res := Format(I, LV);
        Observer.Observe('len2', '[' + Res + ']');
        LI := 3;
        LV := LI;
        Res := Format(I, LV);
        Observer.Observe('len3', '[' + Res + ']');
        LI := 4;
        LV := LI;
        Res := Format(I, LV);
        Observer.Observe('len4', '[' + Res + ']');
        LI := 5;
        LV := LI;
        Res := Format(I, LV);
        Observer.Observe('len5', '[' + Res + ']');
        LI := 6;
        LV := LI;
        Res := Format(I, LV);
        Observer.Observe('len6', '[' + Res + ']');
        LI := 10;
        LV := LI;
        Res := Format(I, LV);
        Observer.Observe('len10', '[' + Res + ']');
        LI := 100;
        LV := LI;
        Res := Format(I, LV);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[0]');
        Observer.Expect('len2', '[ 0]');
        Observer.Expect('len3', '[  0]');
        Observer.Expect('len4', '[   0]');
        Observer.Expect('len5', '[    0]');
        Observer.Expect('len6', '[     0]');
        Observer.Expect('len10', '[         0]');
        Observer.Expect('len100', '[                                                                                                   0]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_N1234_Lit_F9()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := -1234;
        Res := Format(I, 1, 9);
        Observer.Observe('len1', '[' + Res + ']');
        Res := Format(I, 2, 9);
        Observer.Observe('len2', '[' + Res + ']');
        Res := Format(I, 3, 9);
        Observer.Observe('len3', '[' + Res + ']');
        Res := Format(I, 4, 9);
        Observer.Observe('len4', '[' + Res + ']');
        Res := Format(I, 5, 9);
        Observer.Observe('len5', '[' + Res + ']');
        Res := Format(I, 6, 9);
        Observer.Observe('len6', '[' + Res + ']');
        Res := Format(I, 10, 9);
        Observer.Observe('len10', '[' + Res + ']');
        Res := Format(I, 100, 9);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[-]');
        Observer.Expect('len2', '[-1]');
        Observer.Expect('len3', '[-12]');
        Observer.Expect('len4', '[-123]');
        Observer.Expect('len5', '[-1234]');
        Observer.Expect('len6', '[ -1234]');
        Observer.Expect('len10', '[     -1234]');
        Observer.Expect('len100', '[                                                                                               -1234]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_N1234_Lit_F0()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := -1234;
        Res := Format(I, 1, 0);
        Observer.Observe('len1', '[' + Res + ']');
        Res := Format(I, 2, 0);
        Observer.Observe('len2', '[' + Res + ']');
        Res := Format(I, 3, 0);
        Observer.Observe('len3', '[' + Res + ']');
        Res := Format(I, 4, 0);
        Observer.Observe('len4', '[' + Res + ']');
        Res := Format(I, 5, 0);
        Observer.Observe('len5', '[' + Res + ']');
        Res := Format(I, 6, 0);
        Observer.Observe('len6', '[' + Res + ']');
        Res := Format(I, 10, 0);
        Observer.Observe('len10', '[' + Res + ']');
        Res := Format(I, 100, 0);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[-]');
        Observer.Expect('len2', '[-1]');
        Observer.Expect('len3', '[-12]');
        Observer.Expect('len4', '[-123]');
        Observer.Expect('len5', '[-1234]');
        Observer.Expect('len6', '[ -1234]');
        Observer.Expect('len10', '[     -1234]');
        Observer.Expect('len100', '[                                                                                               -1234]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_N1234_Lit_FNone()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := -1234;
        Res := Format(I, 1);
        Observer.Observe('len1', '[' + Res + ']');
        Res := Format(I, 2);
        Observer.Observe('len2', '[' + Res + ']');
        Res := Format(I, 3);
        Observer.Observe('len3', '[' + Res + ']');
        Res := Format(I, 4);
        Observer.Observe('len4', '[' + Res + ']');
        Res := Format(I, 5);
        Observer.Observe('len5', '[' + Res + ']');
        Res := Format(I, 6);
        Observer.Observe('len6', '[' + Res + ']');
        Res := Format(I, 10);
        Observer.Observe('len10', '[' + Res + ']');
        Res := Format(I, 100);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[-]');
        Observer.Expect('len2', '[-1]');
        Observer.Expect('len3', '[-12]');
        Observer.Expect('len4', '[-123]');
        Observer.Expect('len5', '[-1234]');
        Observer.Expect('len6', '[ -1234]');
        Observer.Expect('len10', '[     -1234]');
        Observer.Expect('len100', '[                                                                                               -1234]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_N1234_Int_F9()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := -1234;
        LI := 1;
        Res := Format(I, LI, 9);
        Observer.Observe('len1', '[' + Res + ']');
        LI := 2;
        Res := Format(I, LI, 9);
        Observer.Observe('len2', '[' + Res + ']');
        LI := 3;
        Res := Format(I, LI, 9);
        Observer.Observe('len3', '[' + Res + ']');
        LI := 4;
        Res := Format(I, LI, 9);
        Observer.Observe('len4', '[' + Res + ']');
        LI := 5;
        Res := Format(I, LI, 9);
        Observer.Observe('len5', '[' + Res + ']');
        LI := 6;
        Res := Format(I, LI, 9);
        Observer.Observe('len6', '[' + Res + ']');
        LI := 10;
        Res := Format(I, LI, 9);
        Observer.Observe('len10', '[' + Res + ']');
        LI := 100;
        Res := Format(I, LI, 9);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[-]');
        Observer.Expect('len2', '[-1]');
        Observer.Expect('len3', '[-12]');
        Observer.Expect('len4', '[-123]');
        Observer.Expect('len5', '[-1234]');
        Observer.Expect('len6', '[ -1234]');
        Observer.Expect('len10', '[     -1234]');
        Observer.Expect('len100', '[                                                                                               -1234]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_N1234_Int_F0()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := -1234;
        LI := 1;
        Res := Format(I, LI, 0);
        Observer.Observe('len1', '[' + Res + ']');
        LI := 2;
        Res := Format(I, LI, 0);
        Observer.Observe('len2', '[' + Res + ']');
        LI := 3;
        Res := Format(I, LI, 0);
        Observer.Observe('len3', '[' + Res + ']');
        LI := 4;
        Res := Format(I, LI, 0);
        Observer.Observe('len4', '[' + Res + ']');
        LI := 5;
        Res := Format(I, LI, 0);
        Observer.Observe('len5', '[' + Res + ']');
        LI := 6;
        Res := Format(I, LI, 0);
        Observer.Observe('len6', '[' + Res + ']');
        LI := 10;
        Res := Format(I, LI, 0);
        Observer.Observe('len10', '[' + Res + ']');
        LI := 100;
        Res := Format(I, LI, 0);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[-]');
        Observer.Expect('len2', '[-1]');
        Observer.Expect('len3', '[-12]');
        Observer.Expect('len4', '[-123]');
        Observer.Expect('len5', '[-1234]');
        Observer.Expect('len6', '[ -1234]');
        Observer.Expect('len10', '[     -1234]');
        Observer.Expect('len100', '[                                                                                               -1234]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_N1234_Int_FNone()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := -1234;
        LI := 1;
        Res := Format(I, LI);
        Observer.Observe('len1', '[' + Res + ']');
        LI := 2;
        Res := Format(I, LI);
        Observer.Observe('len2', '[' + Res + ']');
        LI := 3;
        Res := Format(I, LI);
        Observer.Observe('len3', '[' + Res + ']');
        LI := 4;
        Res := Format(I, LI);
        Observer.Observe('len4', '[' + Res + ']');
        LI := 5;
        Res := Format(I, LI);
        Observer.Observe('len5', '[' + Res + ']');
        LI := 6;
        Res := Format(I, LI);
        Observer.Observe('len6', '[' + Res + ']');
        LI := 10;
        Res := Format(I, LI);
        Observer.Observe('len10', '[' + Res + ']');
        LI := 100;
        Res := Format(I, LI);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[-]');
        Observer.Expect('len2', '[-1]');
        Observer.Expect('len3', '[-12]');
        Observer.Expect('len4', '[-123]');
        Observer.Expect('len5', '[-1234]');
        Observer.Expect('len6', '[ -1234]');
        Observer.Expect('len10', '[     -1234]');
        Observer.Expect('len100', '[                                                                                               -1234]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_N1234_Dec_F9()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := -1234;
        LD := 1.0;
        Res := Format(I, LD, 9);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 2.0;
        Res := Format(I, LD, 9);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 3.0;
        Res := Format(I, LD, 9);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 4.0;
        Res := Format(I, LD, 9);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 5.0;
        Res := Format(I, LD, 9);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 6.0;
        Res := Format(I, LD, 9);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 10.0;
        Res := Format(I, LD, 9);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 100.0;
        Res := Format(I, LD, 9);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[-]');
        Observer.Expect('len2', '[-1]');
        Observer.Expect('len3', '[-12]');
        Observer.Expect('len4', '[-123]');
        Observer.Expect('len5', '[-1234]');
        Observer.Expect('len6', '[ -1234]');
        Observer.Expect('len10', '[     -1234]');
        Observer.Expect('len100', '[                                                                                               -1234]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_N1234_Dec_F0()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := -1234;
        LD := 1.0;
        Res := Format(I, LD, 0);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 2.0;
        Res := Format(I, LD, 0);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 3.0;
        Res := Format(I, LD, 0);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 4.0;
        Res := Format(I, LD, 0);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 5.0;
        Res := Format(I, LD, 0);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 6.0;
        Res := Format(I, LD, 0);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 10.0;
        Res := Format(I, LD, 0);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 100.0;
        Res := Format(I, LD, 0);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[-]');
        Observer.Expect('len2', '[-1]');
        Observer.Expect('len3', '[-12]');
        Observer.Expect('len4', '[-123]');
        Observer.Expect('len5', '[-1234]');
        Observer.Expect('len6', '[ -1234]');
        Observer.Expect('len10', '[     -1234]');
        Observer.Expect('len100', '[                                                                                               -1234]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_N1234_Dec_FNone()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := -1234;
        LD := 1.0;
        Res := Format(I, LD);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 2.0;
        Res := Format(I, LD);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 3.0;
        Res := Format(I, LD);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 4.0;
        Res := Format(I, LD);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 5.0;
        Res := Format(I, LD);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 6.0;
        Res := Format(I, LD);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 10.0;
        Res := Format(I, LD);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 100.0;
        Res := Format(I, LD);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[-]');
        Observer.Expect('len2', '[-1]');
        Observer.Expect('len3', '[-12]');
        Observer.Expect('len4', '[-123]');
        Observer.Expect('len5', '[-1234]');
        Observer.Expect('len6', '[ -1234]');
        Observer.Expect('len10', '[     -1234]');
        Observer.Expect('len100', '[                                                                                               -1234]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_N1234_VarDec_F9()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := -1234;
        LD := 1.0;
        LV := LD;
        Res := Format(I, LV, 9);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 2.0;
        LV := LD;
        Res := Format(I, LV, 9);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 3.0;
        LV := LD;
        Res := Format(I, LV, 9);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 4.0;
        LV := LD;
        Res := Format(I, LV, 9);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 5.0;
        LV := LD;
        Res := Format(I, LV, 9);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 6.0;
        LV := LD;
        Res := Format(I, LV, 9);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 10.0;
        LV := LD;
        Res := Format(I, LV, 9);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 100.0;
        LV := LD;
        Res := Format(I, LV, 9);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[-]');
        Observer.Expect('len2', '[-1]');
        Observer.Expect('len3', '[-12]');
        Observer.Expect('len4', '[-123]');
        Observer.Expect('len5', '[-1234]');
        Observer.Expect('len6', '[ -1234]');
        Observer.Expect('len10', '[     -1234]');
        Observer.Expect('len100', '[                                                                                               -1234]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_N1234_VarDec_F0()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := -1234;
        LD := 1.0;
        LV := LD;
        Res := Format(I, LV, 0);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 2.0;
        LV := LD;
        Res := Format(I, LV, 0);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 3.0;
        LV := LD;
        Res := Format(I, LV, 0);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 4.0;
        LV := LD;
        Res := Format(I, LV, 0);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 5.0;
        LV := LD;
        Res := Format(I, LV, 0);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 6.0;
        LV := LD;
        Res := Format(I, LV, 0);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 10.0;
        LV := LD;
        Res := Format(I, LV, 0);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 100.0;
        LV := LD;
        Res := Format(I, LV, 0);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[-]');
        Observer.Expect('len2', '[-1]');
        Observer.Expect('len3', '[-12]');
        Observer.Expect('len4', '[-123]');
        Observer.Expect('len5', '[-1234]');
        Observer.Expect('len6', '[ -1234]');
        Observer.Expect('len10', '[     -1234]');
        Observer.Expect('len100', '[                                                                                               -1234]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_N1234_VarDec_FNone()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := -1234;
        LD := 1.0;
        LV := LD;
        Res := Format(I, LV);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 2.0;
        LV := LD;
        Res := Format(I, LV);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 3.0;
        LV := LD;
        Res := Format(I, LV);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 4.0;
        LV := LD;
        Res := Format(I, LV);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 5.0;
        LV := LD;
        Res := Format(I, LV);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 6.0;
        LV := LD;
        Res := Format(I, LV);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 10.0;
        LV := LD;
        Res := Format(I, LV);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 100.0;
        LV := LD;
        Res := Format(I, LV);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[-]');
        Observer.Expect('len2', '[-1]');
        Observer.Expect('len3', '[-12]');
        Observer.Expect('len4', '[-123]');
        Observer.Expect('len5', '[-1234]');
        Observer.Expect('len6', '[ -1234]');
        Observer.Expect('len10', '[     -1234]');
        Observer.Expect('len100', '[                                                                                               -1234]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_N1234_VarQuot_F9()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := -1234;
        LD := 2.0;
        LV := LD div 2;
        Res := Format(I, LV, 9);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 4.0;
        LV := LD div 2;
        Res := Format(I, LV, 9);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 6.0;
        LV := LD div 2;
        Res := Format(I, LV, 9);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 8.0;
        LV := LD div 2;
        Res := Format(I, LV, 9);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 10.0;
        LV := LD div 2;
        Res := Format(I, LV, 9);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 12.0;
        LV := LD div 2;
        Res := Format(I, LV, 9);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 20.0;
        LV := LD div 2;
        Res := Format(I, LV, 9);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 200.0;
        LV := LD div 2;
        Res := Format(I, LV, 9);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[-]');
        Observer.Expect('len2', '[-1]');
        Observer.Expect('len3', '[-12]');
        Observer.Expect('len4', '[-123]');
        Observer.Expect('len5', '[-1234]');
        Observer.Expect('len6', '[ -1234]');
        Observer.Expect('len10', '[     -1234]');
        Observer.Expect('len100', '[                                                                                               -1234]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_N1234_VarQuot_F0()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := -1234;
        LD := 2.0;
        LV := LD div 2;
        Res := Format(I, LV, 0);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 4.0;
        LV := LD div 2;
        Res := Format(I, LV, 0);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 6.0;
        LV := LD div 2;
        Res := Format(I, LV, 0);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 8.0;
        LV := LD div 2;
        Res := Format(I, LV, 0);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 10.0;
        LV := LD div 2;
        Res := Format(I, LV, 0);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 12.0;
        LV := LD div 2;
        Res := Format(I, LV, 0);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 20.0;
        LV := LD div 2;
        Res := Format(I, LV, 0);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 200.0;
        LV := LD div 2;
        Res := Format(I, LV, 0);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[-]');
        Observer.Expect('len2', '[-1]');
        Observer.Expect('len3', '[-12]');
        Observer.Expect('len4', '[-123]');
        Observer.Expect('len5', '[-1234]');
        Observer.Expect('len6', '[ -1234]');
        Observer.Expect('len10', '[     -1234]');
        Observer.Expect('len100', '[                                                                                               -1234]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_N1234_VarQuot_FNone()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := -1234;
        LD := 2.0;
        LV := LD div 2;
        Res := Format(I, LV);
        Observer.Observe('len1', '[' + Res + ']');
        LD := 4.0;
        LV := LD div 2;
        Res := Format(I, LV);
        Observer.Observe('len2', '[' + Res + ']');
        LD := 6.0;
        LV := LD div 2;
        Res := Format(I, LV);
        Observer.Observe('len3', '[' + Res + ']');
        LD := 8.0;
        LV := LD div 2;
        Res := Format(I, LV);
        Observer.Observe('len4', '[' + Res + ']');
        LD := 10.0;
        LV := LD div 2;
        Res := Format(I, LV);
        Observer.Observe('len5', '[' + Res + ']');
        LD := 12.0;
        LV := LD div 2;
        Res := Format(I, LV);
        Observer.Observe('len6', '[' + Res + ']');
        LD := 20.0;
        LV := LD div 2;
        Res := Format(I, LV);
        Observer.Observe('len10', '[' + Res + ']');
        LD := 200.0;
        LV := LD div 2;
        Res := Format(I, LV);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[-]');
        Observer.Expect('len2', '[-1]');
        Observer.Expect('len3', '[-12]');
        Observer.Expect('len4', '[-123]');
        Observer.Expect('len5', '[-1234]');
        Observer.Expect('len6', '[ -1234]');
        Observer.Expect('len10', '[     -1234]');
        Observer.Expect('len100', '[                                                                                               -1234]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_N1234_VarInt_F9()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := -1234;
        LI := 1;
        LV := LI;
        Res := Format(I, LV, 9);
        Observer.Observe('len1', '[' + Res + ']');
        LI := 2;
        LV := LI;
        Res := Format(I, LV, 9);
        Observer.Observe('len2', '[' + Res + ']');
        LI := 3;
        LV := LI;
        Res := Format(I, LV, 9);
        Observer.Observe('len3', '[' + Res + ']');
        LI := 4;
        LV := LI;
        Res := Format(I, LV, 9);
        Observer.Observe('len4', '[' + Res + ']');
        LI := 5;
        LV := LI;
        Res := Format(I, LV, 9);
        Observer.Observe('len5', '[' + Res + ']');
        LI := 6;
        LV := LI;
        Res := Format(I, LV, 9);
        Observer.Observe('len6', '[' + Res + ']');
        LI := 10;
        LV := LI;
        Res := Format(I, LV, 9);
        Observer.Observe('len10', '[' + Res + ']');
        LI := 100;
        LV := LI;
        Res := Format(I, LV, 9);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[-]');
        Observer.Expect('len2', '[-1]');
        Observer.Expect('len3', '[-12]');
        Observer.Expect('len4', '[-123]');
        Observer.Expect('len5', '[-1234]');
        Observer.Expect('len6', '[ -1234]');
        Observer.Expect('len10', '[     -1234]');
        Observer.Expect('len100', '[                                                                                               -1234]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_N1234_VarInt_F0()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := -1234;
        LI := 1;
        LV := LI;
        Res := Format(I, LV, 0);
        Observer.Observe('len1', '[' + Res + ']');
        LI := 2;
        LV := LI;
        Res := Format(I, LV, 0);
        Observer.Observe('len2', '[' + Res + ']');
        LI := 3;
        LV := LI;
        Res := Format(I, LV, 0);
        Observer.Observe('len3', '[' + Res + ']');
        LI := 4;
        LV := LI;
        Res := Format(I, LV, 0);
        Observer.Observe('len4', '[' + Res + ']');
        LI := 5;
        LV := LI;
        Res := Format(I, LV, 0);
        Observer.Observe('len5', '[' + Res + ']');
        LI := 6;
        LV := LI;
        Res := Format(I, LV, 0);
        Observer.Observe('len6', '[' + Res + ']');
        LI := 10;
        LV := LI;
        Res := Format(I, LV, 0);
        Observer.Observe('len10', '[' + Res + ']');
        LI := 100;
        LV := LI;
        Res := Format(I, LV, 0);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[-]');
        Observer.Expect('len2', '[-1]');
        Observer.Expect('len3', '[-12]');
        Observer.Expect('len4', '[-123]');
        Observer.Expect('len5', '[-1234]');
        Observer.Expect('len6', '[ -1234]');
        Observer.Expect('len10', '[     -1234]');
        Observer.Expect('len100', '[                                                                                               -1234]');
        Observer.Verify();
    end;

    [Test]
    procedure Int_N1234_VarInt_FNone()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        LI: Integer;
        LD: Decimal;
        LV: Variant;
        Res: Text;
    begin
        I := -1234;
        LI := 1;
        LV := LI;
        Res := Format(I, LV);
        Observer.Observe('len1', '[' + Res + ']');
        LI := 2;
        LV := LI;
        Res := Format(I, LV);
        Observer.Observe('len2', '[' + Res + ']');
        LI := 3;
        LV := LI;
        Res := Format(I, LV);
        Observer.Observe('len3', '[' + Res + ']');
        LI := 4;
        LV := LI;
        Res := Format(I, LV);
        Observer.Observe('len4', '[' + Res + ']');
        LI := 5;
        LV := LI;
        Res := Format(I, LV);
        Observer.Observe('len5', '[' + Res + ']');
        LI := 6;
        LV := LI;
        Res := Format(I, LV);
        Observer.Observe('len6', '[' + Res + ']');
        LI := 10;
        LV := LI;
        Res := Format(I, LV);
        Observer.Observe('len10', '[' + Res + ']');
        LI := 100;
        LV := LI;
        Res := Format(I, LV);
        Observer.Observe('len100', '[' + Res + ']');
        Observer.Expect('len1', '[-]');
        Observer.Expect('len2', '[-1]');
        Observer.Expect('len3', '[-12]');
        Observer.Expect('len4', '[-123]');
        Observer.Expect('len5', '[-1234]');
        Observer.Expect('len6', '[ -1234]');
        Observer.Expect('len10', '[     -1234]');
        Observer.Expect('len100', '[                                                                                               -1234]');
        Observer.Verify();
    end;
}
