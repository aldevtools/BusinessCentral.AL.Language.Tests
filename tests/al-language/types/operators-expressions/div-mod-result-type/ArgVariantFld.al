// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-operators-and-expressions
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT DMR Kind (codeunit 84953); LT DMR Fld (table 66266)
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers. The corpus CI matrix confirms.
// BC versions: 27, 28, 29
// Probe for al-runner issue 10643 (review of the result type of div and mod): Format of a table field that has DecimalPlaces 2:5 (12.3 and 12.3456789) with a length that is an Integer 8, a Decimal 8.0, a Variant that holds a Decimal 8.0 and a Variant that holds 16.0 div 2; with no format number, with 0 and with 9.
codeunit 66267 "LT DMR Arg Variant Fld"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Len_LInt8_V12p3()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld";
        L: Integer;
        Res: Text;
    begin
        Rec.DecField := 12.3;
        L := 8;
        Res := Format(Rec.DecField, L);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[   12.30]');
        Observer.Verify();
    end;

    [Test]
    procedure Len_LInt8_V12p3456789()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld";
        L: Integer;
        Res: Text;
    begin
        Rec.DecField := 12.3456789;
        L := 8;
        Res := Format(Rec.DecField, L);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[12.34568]');
        Observer.Verify();
    end;

    [Test]
    procedure Len_LDec8_V12p3()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld";
        L: Decimal;
        Res: Text;
    begin
        Rec.DecField := 12.3;
        L := 8.0;
        Res := Format(Rec.DecField, L);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[   12.30]');
        Observer.Verify();
    end;

    [Test]
    procedure Len_LDec8_V12p3456789()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld";
        L: Decimal;
        Res: Text;
    begin
        Rec.DecField := 12.3456789;
        L := 8.0;
        Res := Format(Rec.DecField, L);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[12.34568]');
        Observer.Verify();
    end;

    [Test]
    procedure Len_LVarDec8_V12p3()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld";
        L: Variant;
        D: Decimal;
        Res: Text;
    begin
        Rec.DecField := 12.3;
        D := 8.0;
        L := D;
        Res := Format(Rec.DecField, L);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[   12.30]');
        Observer.Verify();
    end;

    [Test]
    procedure Len_LVarDec8_V12p3456789()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld";
        L: Variant;
        D: Decimal;
        Res: Text;
    begin
        Rec.DecField := 12.3456789;
        D := 8.0;
        L := D;
        Res := Format(Rec.DecField, L);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[12.34568]');
        Observer.Verify();
    end;

    [Test]
    procedure Len_LVarQuot16_V12p3()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld";
        L: Variant;
        D: Decimal;
        Res: Text;
    begin
        Rec.DecField := 12.3;
        D := 16.0;
        L := D div 2;
        Res := Format(Rec.DecField, L);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[   12.30]');
        Observer.Verify();
    end;

    [Test]
    procedure Len_LVarQuot16_V12p3456789()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld";
        L: Variant;
        D: Decimal;
        Res: Text;
    begin
        Rec.DecField := 12.3456789;
        D := 16.0;
        L := D div 2;
        Res := Format(Rec.DecField, L);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[12.34568]');
        Observer.Verify();
    end;

    [Test]
    procedure LenNum0_LInt8_V12p3()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld";
        L: Integer;
        Res: Text;
    begin
        Rec.DecField := 12.3;
        L := 8;
        Res := Format(Rec.DecField, L, 0);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[   12.30]');
        Observer.Verify();
    end;

    [Test]
    procedure LenNum0_LInt8_V12p3456789()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld";
        L: Integer;
        Res: Text;
    begin
        Rec.DecField := 12.3456789;
        L := 8;
        Res := Format(Rec.DecField, L, 0);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[12.34568]');
        Observer.Verify();
    end;

    [Test]
    procedure LenNum0_LDec8_V12p3()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld";
        L: Decimal;
        Res: Text;
    begin
        Rec.DecField := 12.3;
        L := 8.0;
        Res := Format(Rec.DecField, L, 0);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[   12.30]');
        Observer.Verify();
    end;

    [Test]
    procedure LenNum0_LDec8_V12p3456789()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld";
        L: Decimal;
        Res: Text;
    begin
        Rec.DecField := 12.3456789;
        L := 8.0;
        Res := Format(Rec.DecField, L, 0);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[12.34568]');
        Observer.Verify();
    end;

    [Test]
    procedure LenNum0_LVarDec8_V12p3()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld";
        L: Variant;
        D: Decimal;
        Res: Text;
    begin
        Rec.DecField := 12.3;
        D := 8.0;
        L := D;
        Res := Format(Rec.DecField, L, 0);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[   12.30]');
        Observer.Verify();
    end;

    [Test]
    procedure LenNum0_LVarDec8_V12p3456789()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld";
        L: Variant;
        D: Decimal;
        Res: Text;
    begin
        Rec.DecField := 12.3456789;
        D := 8.0;
        L := D;
        Res := Format(Rec.DecField, L, 0);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[12.34568]');
        Observer.Verify();
    end;

    [Test]
    procedure LenNum0_LVarQuot16_V12p3()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld";
        L: Variant;
        D: Decimal;
        Res: Text;
    begin
        Rec.DecField := 12.3;
        D := 16.0;
        L := D div 2;
        Res := Format(Rec.DecField, L, 0);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[   12.30]');
        Observer.Verify();
    end;

    [Test]
    procedure LenNum0_LVarQuot16_V12p3456789()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld";
        L: Variant;
        D: Decimal;
        Res: Text;
    begin
        Rec.DecField := 12.3456789;
        D := 16.0;
        L := D div 2;
        Res := Format(Rec.DecField, L, 0);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[12.34568]');
        Observer.Verify();
    end;

    [Test]
    procedure LenNum9_LInt8_V12p3()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld";
        L: Integer;
        Res: Text;
    begin
        Rec.DecField := 12.3;
        L := 8;
        Res := Format(Rec.DecField, L, 9);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[   12.30]');
        Observer.Verify();
    end;

    [Test]
    procedure LenNum9_LInt8_V12p3456789()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld";
        L: Integer;
        Res: Text;
    begin
        Rec.DecField := 12.3456789;
        L := 8;
        Res := Format(Rec.DecField, L, 9);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[12.34568]');
        Observer.Verify();
    end;

    [Test]
    procedure LenNum9_LDec8_V12p3()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld";
        L: Decimal;
        Res: Text;
    begin
        Rec.DecField := 12.3;
        L := 8.0;
        Res := Format(Rec.DecField, L, 9);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[   12.30]');
        Observer.Verify();
    end;

    [Test]
    procedure LenNum9_LDec8_V12p3456789()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld";
        L: Decimal;
        Res: Text;
    begin
        Rec.DecField := 12.3456789;
        L := 8.0;
        Res := Format(Rec.DecField, L, 9);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[12.34568]');
        Observer.Verify();
    end;

    [Test]
    procedure LenNum9_LVarDec8_V12p3()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld";
        L: Variant;
        D: Decimal;
        Res: Text;
    begin
        Rec.DecField := 12.3;
        D := 8.0;
        L := D;
        Res := Format(Rec.DecField, L, 9);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[   12.30]');
        Observer.Verify();
    end;

    [Test]
    procedure LenNum9_LVarDec8_V12p3456789()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld";
        L: Variant;
        D: Decimal;
        Res: Text;
    begin
        Rec.DecField := 12.3456789;
        D := 8.0;
        L := D;
        Res := Format(Rec.DecField, L, 9);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[12.34568]');
        Observer.Verify();
    end;

    [Test]
    procedure LenNum9_LVarQuot16_V12p3()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld";
        L: Variant;
        D: Decimal;
        Res: Text;
    begin
        Rec.DecField := 12.3;
        D := 16.0;
        L := D div 2;
        Res := Format(Rec.DecField, L, 9);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[   12.30]');
        Observer.Verify();
    end;

    [Test]
    procedure LenNum9_LVarQuot16_V12p3456789()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DMR Fld";
        L: Variant;
        D: Decimal;
        Res: Text;
    begin
        Rec.DecField := 12.3456789;
        D := 16.0;
        L := D div 2;
        Res := Format(Rec.DecField, L, 9);
        Observer.Observe('r', '[' + Res + ']');
        Observer.Expect('r', '[12.34568]');
        Observer.Verify();
    end;
}
