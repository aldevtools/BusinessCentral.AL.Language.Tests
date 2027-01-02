// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-dotnet-interoperability
// Scope: in-scope, but ONLY for a Target = OnPrem app (DotNet), AL compiler 18.0 or newer (see TestDotNetValueKindsContracts.al)
// Fixtures used: Probe Observer (69160), from the AL Language Coverage Tests app; self-contained codeunit 99499
// Probe: al-runtime-rs issue 11501: which spelling of the member the error text holds when AL writes `FromXmlString` in another
//   letter case, on the RSA object of RSA.Create() and on an RSACryptoServiceProvider. Measured on BC 28.5 with a standalone app:
//   the text of the empty key holds `FromXmlString` in all three AL spellings. Each other input is written in one spelling; the
//   mismatched end tag as `FromXmlString`. Companion of RsaKeyXmlErrorsTests.al (the System Application route).
// RISKY (compile): the AL member name written in another case than the .NET name.
// BC versions: 27, 28, 29
dotnet
{
    assembly("mscorlib")
    {
        type("System.Security.Cryptography.RSA"; LtRsaCaseRsa) { }
        type("System.Security.Cryptography.RSACryptoServiceProvider"; LtRsaCaseCsp) { }
    }
}

codeunit 99499 "LT Rsa FromXml Member Case"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure RsaEmptyKey_AnyCase_TextHoldsTheDotNetName()
    var
        Rsa: DotNet LtRsaCaseRsa;
    begin
        Rsa := Rsa.Create();
        asserterror Rsa.FromXmlString('');
        ObserveLastError('exact');
        asserterror Rsa.fromxmlstring('');
        ObserveLastError('lower');
        asserterror Rsa.FROMXMLSTRING('');
        ObserveLastError('upper');
        Observer.Expect('exact', 'DotNetInvoke:Cryptographic | A call to System.Security.Cryptography.RSAWrapper.FromXmlString failed with this message: The provided XML could not be read.');
        Observer.Expect('lower', 'DotNetInvoke:Cryptographic | A call to System.Security.Cryptography.RSAWrapper.FromXmlString failed with this message: The provided XML could not be read.');
        Observer.Expect('upper', 'DotNetInvoke:Cryptographic | A call to System.Security.Cryptography.RSAWrapper.FromXmlString failed with this message: The provided XML could not be read.');
        Observer.Verify();
    end;

    [Test]
    procedure CspEmptyKey_AnyCase_TextHoldsTheDotNetName()
    var
        Csp: DotNet LtRsaCaseCsp;
    begin
        Csp := Csp.RSACryptoServiceProvider();
        asserterror Csp.FromXmlString('');
        ObserveLastError('exact');
        asserterror Csp.fromxmlstring('');
        ObserveLastError('lower');
        asserterror Csp.FROMXMLSTRING('');
        ObserveLastError('upper');
        Observer.Expect('exact', 'DotNetInvoke:Cryptographic | A call to System.Security.Cryptography.RSACryptoServiceProvider.FromXmlString failed with this message: The provided XML could not be read.');
        Observer.Expect('lower', 'DotNetInvoke:Cryptographic | A call to System.Security.Cryptography.RSACryptoServiceProvider.FromXmlString failed with this message: The provided XML could not be read.');
        Observer.Expect('upper', 'DotNetInvoke:Cryptographic | A call to System.Security.Cryptography.RSACryptoServiceProvider.FromXmlString failed with this message: The provided XML could not be read.');
        Observer.Verify();
    end;

    [Test]
    procedure RsaOtherErrors_AnyCase_TextHoldsTheDotNetName()
    var
        Rsa: DotNet LtRsaCaseRsa;
    begin
        Rsa := Rsa.Create();
        asserterror Rsa.fromxmlstring('<RSAKeyValue><Modulus>!!!</Modulus><Exponent>AQAB</Exponent></RSAKeyValue>');
        ObserveLastError('lower not base64');
        asserterror Rsa.FROMXMLSTRING('<RSAKeyValue></RSAKeyValue>');
        ObserveLastError('upper no modulus');
        asserterror Rsa.FromXmlString('<RSAKeyValue></Other>');
        ObserveLastError('mismatched end tag');
        Observer.Expect('lower not base64', 'DotNetInvoke:Format | A call to System.Security.Cryptography.RSAWrapper.FromXmlString failed with this message: The input is not a valid Base-64 string as it contains a non-base 64 character, more than two padding characters, or an illegal character among the padding characters.');
        Observer.Expect('upper no modulus', 'DotNetInvoke:Cryptographic | A call to System.Security.Cryptography.RSAWrapper.FromXmlString failed with this message: Input string does not contain a valid encoding of the ''RSA'' ''Modulus'' parameter.');
        Observer.Expect('mismatched end tag', 'DotNetInvoke:Cryptographic | A call to System.Security.Cryptography.RSAWrapper.FromXmlString failed with this message: The provided XML could not be read.');
        Observer.Verify();
    end;

    local procedure ObserveLastError(Cell: Text)
    begin
        Observer.Observe(Cell, GetLastErrorCode() + ' | ' + GetLastErrorText());
        ClearLastError();
    end;
}
