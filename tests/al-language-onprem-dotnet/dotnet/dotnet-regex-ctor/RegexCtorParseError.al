// BC Documentation: https://learn.microsoft.com/en-us/dotnet/api/system.text.regularexpressions.regex.-ctor
// Scope: in-scope, but ONLY for a Target = OnPrem app (DotNet), AL compiler 18.0 or newer (see TestDotNetValueKindsContracts.al)
// Fixtures used: Probe Observer (69160); test codeunit 99498 (al-runner issue 10497)
// Probe: the DotNet System.Text.RegularExpressions.Regex one-argument constructor Regex(String) called directly with a pattern .NET cannot
//   parse. Companion of the System Application Regex cells in errors/error-texts/ErTRuntimeErrors.al (Regex_InvalidPattern_*), which
//   reach the same constructor through codeunit Regex.
// Facts: asserterror around the constructor call; the error text and the error code. Neighbor: a valid pattern raises nothing.
// Results: the text is "A call to System.Text.RegularExpressions.Regex failed with this message: Invalid pattern '[a-' at offset 3.
//   Unterminated [] set." and the code is DotNetInvoke:RegexParse, the same as through the System Application codeunit.
// BC versions: 27, 28, 29 (27 and 28 by CI)

dotnet
{
    assembly(System)
    {
        type(System.Text.RegularExpressions.Regex; LtRxParseRegex) { }
    }
}

codeunit 99498 "LT Regex Ctor Parse Error"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Ctor_Regex_InvalidPattern()
    var
        Observer: Codeunit "Probe Observer";
        R: DotNet LtRxParseRegex;
    begin
        asserterror R := R.Regex('[a-');
        Observer.ObserveError('ctor');
        Observer.Expect('ctor|text', 'A call to System.Text.RegularExpressions.Regex failed with this message: Invalid pattern ''[a-'' at offset 3. Unterminated [] set.');
        Observer.Expect('ctor|code', 'DotNetInvoke:RegexParse');
        Observer.Verify();
    end;

    // Neighbor: a valid pattern raises nothing.
    [Test]
    procedure Ctor_Regex_ValidPattern_NoError()
    var
        Observer: Codeunit "Probe Observer";
        R: DotNet LtRxParseRegex;
    begin
        ClearLastError();
        R := R.Regex('[a-c]+');
        Observer.Observe('ismatch', Format(R.IsMatch('abc')));
        Observer.Observe('last error', GetLastErrorText());
        Observer.Expect('ismatch', 'Yes');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;
}
