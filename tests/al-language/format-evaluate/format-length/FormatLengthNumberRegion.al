// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/reportinstance-formatregion-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe: written against a local BC 28.5 observe host; 27.5 and 29.0 are covered by the corpus CI matrix. Every literal asserted below is what BC produced.
// Facts: Format(Value, Length, FormatString) of an Integer, a BigInteger and a Decimal inside OnPreReport after CurrReport.FormatRegion := 'de-DE',
//   'fr-FR' or 'en-US', and without setting it (al-runner 8652). The format string writes the region's thousands and decimal separators, at Length 0 too,
//   and the length then fits that text. The fr-FR thousands separator is the no-break space (U+00A0).
// BC versions: 28.5 measured locally.

codeunit 87506 "FLN Num Region Log"
{
    SingleInstance = true;

    var
        Names: List of [Text];
        Values: List of [Text];

    procedure Add(Name: Text; Value: Text)
    begin
        Names.Add(Name);
        Values.Add(Value);
    end;

    procedure MoveTo(var Observer: Codeunit "Probe Observer")
    var
        N: Integer;
    begin
        for N := 1 to Names.Count() do
            Observer.Observe(Names.Get(N), Values.Get(N));
        Clear(Names);
        Clear(Values);
    end;
}

report 87506 "FLN Num Region Lengths"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    trigger OnPreReport()
    var
        Log: Codeunit "FLN Num Region Log";
        I: Integer;
        B: BigInteger;
        D: Decimal;
        N: Decimal;
    begin
        if Region <> '' then
            CurrReport.FormatRegion := Region;
        I := 1234567;
        B := 1234567;
        D := 1234567.5;
        N := -1234.5;
        Log.Add('I1 L0', '[' + Format(I, 0, '<Integer Thousand>') + ']');
        Log.Add('I1 L5', '[' + Format(I, 5, '<Integer Thousand>') + ']');
        Log.Add('I1 L14', '[' + Format(I, 14, '<Integer Thousand>') + ']');
        Log.Add('I1 L-5', '[' + Format(I, -5, '<Integer Thousand>') + ']');
        Log.Add('I4 L0', '[' + Format(I, 0, '<Precision,2:2><Standard Format,0>') + ']');
        Log.Add('I4 L5', '[' + Format(I, 5, '<Precision,2:2><Standard Format,0>') + ']');
        Log.Add('I4 L14', '[' + Format(I, 14, '<Precision,2:2><Standard Format,0>') + ']');
        Log.Add('I4 L-5', '[' + Format(I, -5, '<Precision,2:2><Standard Format,0>') + ']');
        Log.Add('B1 L0', '[' + Format(B, 0, '<Integer Thousand>') + ']');
        Log.Add('B1 L5', '[' + Format(B, 5, '<Integer Thousand>') + ']');
        Log.Add('B1 L14', '[' + Format(B, 14, '<Integer Thousand>') + ']');
        Log.Add('B1 L-5', '[' + Format(B, -5, '<Integer Thousand>') + ']');
        Log.Add('B4 L0', '[' + Format(B, 0, '<Precision,2:2><Standard Format,0>') + ']');
        Log.Add('B4 L5', '[' + Format(B, 5, '<Precision,2:2><Standard Format,0>') + ']');
        Log.Add('B4 L14', '[' + Format(B, 14, '<Precision,2:2><Standard Format,0>') + ']');
        Log.Add('B4 L-5', '[' + Format(B, -5, '<Precision,2:2><Standard Format,0>') + ']');
        Log.Add('D1 L0', '[' + Format(D, 0, '<Integer Thousand>') + ']');
        Log.Add('D1 L5', '[' + Format(D, 5, '<Integer Thousand>') + ']');
        Log.Add('D1 L14', '[' + Format(D, 14, '<Integer Thousand>') + ']');
        Log.Add('D1 L-5', '[' + Format(D, -5, '<Integer Thousand>') + ']');
        Log.Add('D2 L0', '[' + Format(D, 0, '<Integer Thousand><Decimals>') + ']');
        Log.Add('D2 L5', '[' + Format(D, 5, '<Integer Thousand><Decimals>') + ']');
        Log.Add('D2 L14', '[' + Format(D, 14, '<Integer Thousand><Decimals>') + ']');
        Log.Add('D2 L-5', '[' + Format(D, -5, '<Integer Thousand><Decimals>') + ']');
        Log.Add('D3 L0', '[' + Format(D, 0, '<Sign><Integer><Decimals>') + ']');
        Log.Add('D3 L5', '[' + Format(D, 5, '<Sign><Integer><Decimals>') + ']');
        Log.Add('D3 L14', '[' + Format(D, 14, '<Sign><Integer><Decimals>') + ']');
        Log.Add('D3 L-5', '[' + Format(D, -5, '<Sign><Integer><Decimals>') + ']');
        Log.Add('D4 L0', '[' + Format(D, 0, '<Precision,2:2><Standard Format,0>') + ']');
        Log.Add('D4 L5', '[' + Format(D, 5, '<Precision,2:2><Standard Format,0>') + ']');
        Log.Add('D4 L14', '[' + Format(D, 14, '<Precision,2:2><Standard Format,0>') + ']');
        Log.Add('D4 L-5', '[' + Format(D, -5, '<Precision,2:2><Standard Format,0>') + ']');
        Log.Add('N1 L0', '[' + Format(N, 0, '<Integer Thousand>') + ']');
        Log.Add('N1 L5', '[' + Format(N, 5, '<Integer Thousand>') + ']');
        Log.Add('N1 L14', '[' + Format(N, 14, '<Integer Thousand>') + ']');
        Log.Add('N1 L-5', '[' + Format(N, -5, '<Integer Thousand>') + ']');
        Log.Add('N2 L0', '[' + Format(N, 0, '<Integer Thousand><Decimals>') + ']');
        Log.Add('N2 L5', '[' + Format(N, 5, '<Integer Thousand><Decimals>') + ']');
        Log.Add('N2 L14', '[' + Format(N, 14, '<Integer Thousand><Decimals>') + ']');
        Log.Add('N2 L-5', '[' + Format(N, -5, '<Integer Thousand><Decimals>') + ']');
        Log.Add('N3 L0', '[' + Format(N, 0, '<Sign><Integer><Decimals>') + ']');
        Log.Add('N3 L5', '[' + Format(N, 5, '<Sign><Integer><Decimals>') + ']');
        Log.Add('N3 L14', '[' + Format(N, 14, '<Sign><Integer><Decimals>') + ']');
        Log.Add('N3 L-5', '[' + Format(N, -5, '<Sign><Integer><Decimals>') + ']');
        Log.Add('N4 L0', '[' + Format(N, 0, '<Precision,2:2><Standard Format,0>') + ']');
        Log.Add('N4 L5', '[' + Format(N, 5, '<Precision,2:2><Standard Format,0>') + ']');
        Log.Add('N4 L14', '[' + Format(N, 14, '<Precision,2:2><Standard Format,0>') + ']');
        Log.Add('N4 L-5', '[' + Format(N, -5, '<Precision,2:2><Standard Format,0>') + ']');
    end;

    var
        Region: Text;

    procedure SetRegion(NewRegion: Text)
    begin
        Region := NewRegion;
    end;
}

codeunit 87507 "FLN Number Str Region"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Region_DeDE()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('de-DE', Observer);
        Observer.Expect('I1 L0', '[1.234.567]');
        Observer.Expect('I1 L5', '[1.234]');
        Observer.Expect('I1 L14', '[     1.234.567]');
        Observer.Expect('I1 L-5', '[1.234]');
        Observer.Expect('I4 L0', '[1234567]');
        Observer.Expect('I4 L5', '[12345]');
        Observer.Expect('I4 L14', '[       1234567]');
        Observer.Expect('I4 L-5', '[12345]');
        Observer.Expect('B1 L0', '[1.234.567]');
        Observer.Expect('B1 L5', '[1.234]');
        Observer.Expect('B1 L14', '[     1.234.567]');
        Observer.Expect('B1 L-5', '[1.234]');
        Observer.Expect('B4 L0', '[1234567]');
        Observer.Expect('B4 L5', '[12345]');
        Observer.Expect('B4 L14', '[       1234567]');
        Observer.Expect('B4 L-5', '[12345]');
        Observer.Expect('D1 L0', '[1.234.567]');
        Observer.Expect('D1 L5', '[1.234]');
        Observer.Expect('D1 L14', '[     1.234.567]');
        Observer.Expect('D1 L-5', '[1.234]');
        Observer.Expect('D2 L0', '[1.234.567,5]');
        Observer.Expect('D2 L5', '[1.234]');
        Observer.Expect('D2 L14', '[   1.234.567,5]');
        Observer.Expect('D2 L-5', '[1.234]');
        Observer.Expect('D3 L0', '[1234567,5]');
        Observer.Expect('D3 L5', '[12345]');
        Observer.Expect('D3 L14', '[     1234567,5]');
        Observer.Expect('D3 L-5', '[12345]');
        Observer.Expect('D4 L0', '[1.234.567,50]');
        Observer.Expect('D4 L5', '[1.234]');
        Observer.Expect('D4 L14', '[  1.234.567,50]');
        Observer.Expect('D4 L-5', '[1.234]');
        Observer.Expect('N1 L0', '[1.234]');
        Observer.Expect('N1 L5', '[1.234]');
        Observer.Expect('N1 L14', '[         1.234]');
        Observer.Expect('N1 L-5', '[1.234]');
        Observer.Expect('N2 L0', '[1.234,5]');
        Observer.Expect('N2 L5', '[1.234]');
        Observer.Expect('N2 L14', '[       1.234,5]');
        Observer.Expect('N2 L-5', '[1.234]');
        Observer.Expect('N3 L0', '[-1234,5]');
        Observer.Expect('N3 L5', '[-1234]');
        Observer.Expect('N3 L14', '[       -1234,5]');
        Observer.Expect('N3 L-5', '[-1234]');
        Observer.Expect('N4 L0', '[-1.234,50]');
        Observer.Expect('N4 L5', '[-1.23]');
        Observer.Expect('N4 L14', '[     -1.234,50]');
        Observer.Expect('N4 L-5', '[-1.23]');
        Observer.Verify();
    end;

    [Test]
    procedure Region_FrFR()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('fr-FR', Observer);
        Observer.Expect('I1 L0', '[1 234 567]');
        Observer.Expect('I1 L5', '[1 234]');
        Observer.Expect('I1 L14', '[     1 234 567]');
        Observer.Expect('I1 L-5', '[1 234]');
        Observer.Expect('I4 L0', '[1234567]');
        Observer.Expect('I4 L5', '[12345]');
        Observer.Expect('I4 L14', '[       1234567]');
        Observer.Expect('I4 L-5', '[12345]');
        Observer.Expect('B1 L0', '[1 234 567]');
        Observer.Expect('B1 L5', '[1 234]');
        Observer.Expect('B1 L14', '[     1 234 567]');
        Observer.Expect('B1 L-5', '[1 234]');
        Observer.Expect('B4 L0', '[1234567]');
        Observer.Expect('B4 L5', '[12345]');
        Observer.Expect('B4 L14', '[       1234567]');
        Observer.Expect('B4 L-5', '[12345]');
        Observer.Expect('D1 L0', '[1 234 567]');
        Observer.Expect('D1 L5', '[1 234]');
        Observer.Expect('D1 L14', '[     1 234 567]');
        Observer.Expect('D1 L-5', '[1 234]');
        Observer.Expect('D2 L0', '[1 234 567,5]');
        Observer.Expect('D2 L5', '[1 234]');
        Observer.Expect('D2 L14', '[   1 234 567,5]');
        Observer.Expect('D2 L-5', '[1 234]');
        Observer.Expect('D3 L0', '[1234567,5]');
        Observer.Expect('D3 L5', '[12345]');
        Observer.Expect('D3 L14', '[     1234567,5]');
        Observer.Expect('D3 L-5', '[12345]');
        Observer.Expect('D4 L0', '[1 234 567,50]');
        Observer.Expect('D4 L5', '[1 234]');
        Observer.Expect('D4 L14', '[  1 234 567,50]');
        Observer.Expect('D4 L-5', '[1 234]');
        Observer.Expect('N1 L0', '[1 234]');
        Observer.Expect('N1 L5', '[1 234]');
        Observer.Expect('N1 L14', '[         1 234]');
        Observer.Expect('N1 L-5', '[1 234]');
        Observer.Expect('N2 L0', '[1 234,5]');
        Observer.Expect('N2 L5', '[1 234]');
        Observer.Expect('N2 L14', '[       1 234,5]');
        Observer.Expect('N2 L-5', '[1 234]');
        Observer.Expect('N3 L0', '[-1234,5]');
        Observer.Expect('N3 L5', '[-1234]');
        Observer.Expect('N3 L14', '[       -1234,5]');
        Observer.Expect('N3 L-5', '[-1234]');
        Observer.Expect('N4 L0', '[-1 234,50]');
        Observer.Expect('N4 L5', '[-1 23]');
        Observer.Expect('N4 L14', '[     -1 234,50]');
        Observer.Expect('N4 L-5', '[-1 23]');
        Observer.Verify();
    end;

    [Test]
    procedure Region_EnUS()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('en-US', Observer);
        Observer.Expect('I1 L0', '[1,234,567]');
        Observer.Expect('I1 L5', '[1,234]');
        Observer.Expect('I1 L14', '[     1,234,567]');
        Observer.Expect('I1 L-5', '[1,234]');
        Observer.Expect('I4 L0', '[1234567]');
        Observer.Expect('I4 L5', '[12345]');
        Observer.Expect('I4 L14', '[       1234567]');
        Observer.Expect('I4 L-5', '[12345]');
        Observer.Expect('B1 L0', '[1,234,567]');
        Observer.Expect('B1 L5', '[1,234]');
        Observer.Expect('B1 L14', '[     1,234,567]');
        Observer.Expect('B1 L-5', '[1,234]');
        Observer.Expect('B4 L0', '[1234567]');
        Observer.Expect('B4 L5', '[12345]');
        Observer.Expect('B4 L14', '[       1234567]');
        Observer.Expect('B4 L-5', '[12345]');
        Observer.Expect('D1 L0', '[1,234,567]');
        Observer.Expect('D1 L5', '[1,234]');
        Observer.Expect('D1 L14', '[     1,234,567]');
        Observer.Expect('D1 L-5', '[1,234]');
        Observer.Expect('D2 L0', '[1,234,567.5]');
        Observer.Expect('D2 L5', '[1,234]');
        Observer.Expect('D2 L14', '[   1,234,567.5]');
        Observer.Expect('D2 L-5', '[1,234]');
        Observer.Expect('D3 L0', '[1234567.5]');
        Observer.Expect('D3 L5', '[12345]');
        Observer.Expect('D3 L14', '[     1234567.5]');
        Observer.Expect('D3 L-5', '[12345]');
        Observer.Expect('D4 L0', '[1,234,567.50]');
        Observer.Expect('D4 L5', '[1,234]');
        Observer.Expect('D4 L14', '[  1,234,567.50]');
        Observer.Expect('D4 L-5', '[1,234]');
        Observer.Expect('N1 L0', '[1,234]');
        Observer.Expect('N1 L5', '[1,234]');
        Observer.Expect('N1 L14', '[         1,234]');
        Observer.Expect('N1 L-5', '[1,234]');
        Observer.Expect('N2 L0', '[1,234.5]');
        Observer.Expect('N2 L5', '[1,234]');
        Observer.Expect('N2 L14', '[       1,234.5]');
        Observer.Expect('N2 L-5', '[1,234]');
        Observer.Expect('N3 L0', '[-1234.5]');
        Observer.Expect('N3 L5', '[-1234]');
        Observer.Expect('N3 L14', '[       -1234.5]');
        Observer.Expect('N3 L-5', '[-1234]');
        Observer.Expect('N4 L0', '[-1,234.50]');
        Observer.Expect('N4 L5', '[-1,23]');
        Observer.Expect('N4 L14', '[     -1,234.50]');
        Observer.Expect('N4 L-5', '[-1,23]');
        Observer.Verify();
    end;

    [Test]
    procedure Region_NotSet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('', Observer);
        Observer.Expect('I1 L0', '[1,234,567]');
        Observer.Expect('I1 L5', '[1,234]');
        Observer.Expect('I1 L14', '[     1,234,567]');
        Observer.Expect('I1 L-5', '[1,234]');
        Observer.Expect('I4 L0', '[1234567]');
        Observer.Expect('I4 L5', '[12345]');
        Observer.Expect('I4 L14', '[       1234567]');
        Observer.Expect('I4 L-5', '[12345]');
        Observer.Expect('B1 L0', '[1,234,567]');
        Observer.Expect('B1 L5', '[1,234]');
        Observer.Expect('B1 L14', '[     1,234,567]');
        Observer.Expect('B1 L-5', '[1,234]');
        Observer.Expect('B4 L0', '[1234567]');
        Observer.Expect('B4 L5', '[12345]');
        Observer.Expect('B4 L14', '[       1234567]');
        Observer.Expect('B4 L-5', '[12345]');
        Observer.Expect('D1 L0', '[1,234,567]');
        Observer.Expect('D1 L5', '[1,234]');
        Observer.Expect('D1 L14', '[     1,234,567]');
        Observer.Expect('D1 L-5', '[1,234]');
        Observer.Expect('D2 L0', '[1,234,567.5]');
        Observer.Expect('D2 L5', '[1,234]');
        Observer.Expect('D2 L14', '[   1,234,567.5]');
        Observer.Expect('D2 L-5', '[1,234]');
        Observer.Expect('D3 L0', '[1234567.5]');
        Observer.Expect('D3 L5', '[12345]');
        Observer.Expect('D3 L14', '[     1234567.5]');
        Observer.Expect('D3 L-5', '[12345]');
        Observer.Expect('D4 L0', '[1,234,567.50]');
        Observer.Expect('D4 L5', '[1,234]');
        Observer.Expect('D4 L14', '[  1,234,567.50]');
        Observer.Expect('D4 L-5', '[1,234]');
        Observer.Expect('N1 L0', '[1,234]');
        Observer.Expect('N1 L5', '[1,234]');
        Observer.Expect('N1 L14', '[         1,234]');
        Observer.Expect('N1 L-5', '[1,234]');
        Observer.Expect('N2 L0', '[1,234.5]');
        Observer.Expect('N2 L5', '[1,234]');
        Observer.Expect('N2 L14', '[       1,234.5]');
        Observer.Expect('N2 L-5', '[1,234]');
        Observer.Expect('N3 L0', '[-1234.5]');
        Observer.Expect('N3 L5', '[-1234]');
        Observer.Expect('N3 L14', '[       -1234.5]');
        Observer.Expect('N3 L-5', '[-1234]');
        Observer.Expect('N4 L0', '[-1,234.50]');
        Observer.Expect('N4 L5', '[-1,23]');
        Observer.Expect('N4 L14', '[     -1,234.50]');
        Observer.Expect('N4 L-5', '[-1,23]');
        Observer.Verify();
    end;

    local procedure Run(Region: Text; var Observer: Codeunit "Probe Observer")
    var
        Log: Codeunit "FLN Num Region Log";
        Lengths: Report "FLN Num Region Lengths";
    begin
        Lengths.SetRegion(Region);
        Lengths.UseRequestPage(false);
        Lengths.Run();
        Log.MoveTo(Observer);
    end;
}
