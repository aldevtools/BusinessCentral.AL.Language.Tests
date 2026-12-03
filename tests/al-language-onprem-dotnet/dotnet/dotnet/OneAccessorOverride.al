// BC Documentation: https://learn.microsoft.com/en-us/dotnet/api/system.net.webrequest.headers
// Scope: in-scope, but ONLY for a Target = OnPrem app (DotNet), AL compiler 18.0 or newer (see TestDotNetValueKindsContracts.al)
// Fixtures used: Probe Observer (69160), from the AL Language Coverage Tests app; self-contained codeunit 99061
// Probe: al-runner pull request 10197 (issue 10182), review matrix, the shapes outside System.Xml that a .NET 8 scan of the framework and
//   the BC service folder found, and that a test can reach without network, files or OS-specific types:
//   - System.Net.FileWebRequest overrides Headers with a getter only; WebRequest.Headers has a public setter that throws.
//     BC compiles the write, on a FileWebRequest variable and on a WebRequest variable, in property form and call form, and at run time it
//     calls the base setter: the error is DotNetInvoke:NotImplemented "This property is not implemented by this class." with the runtime
//     type in the text. The read uses FileWebRequest's own getter.
//   - RSA.Create(2048).KeySize: the runtime type is RSAOpenSsl on Linux (a setter-only override of AsymmetricAlgorithm.KeySize) and
//     RSACng on Windows (own getter). BC reads 2048 on an RSA variable (property and call form) and on an AsymmetricAlgorithm variable.
//     The runtime type itself is not asserted, because it depends on the OS of the service tier.
// BC versions: 27, 28, 29
dotnet
{
    assembly("System.Net.Requests")
    {
        type("System.Net.WebRequest"; LtOaWebRequest) { }
        type("System.Net.FileWebRequest"; LtOaFileWebRequest) { }
    }
    assembly("System.Net.WebHeaderCollection")
    {
        type("System.Net.WebHeaderCollection"; LtOaWebHeaders) { }
    }
    assembly("System.Security.Cryptography")
    {
        type("System.Security.Cryptography.RSA"; LtOaRsa) { }
        type("System.Security.Cryptography.AsymmetricAlgorithm"; LtOaAsymAlg) { }
    }
}

codeunit 99061 "LT DotNet OneAccessor Override"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure FileWebRequestHeaders_FileVariable_PropertyWrite()
    var
        Req: DotNet LtOaFileWebRequest;
        Hdrs: DotNet LtOaWebHeaders;
    begin
        Req := Req.Create('file:///probe-10197-not-read.txt');
        Observer.Observe('runtime type', Format(Req.GetType().FullName()));
        Hdrs := Hdrs.WebHeaderCollection();
        asserterror Req.Headers := Hdrs;
        Observer.ObserveError('property write');
        Observer.Expect('runtime type', 'System.Net.FileWebRequest');
        Observer.Expect('property write|text', 'A call to System.Net.FileWebRequest.Headers failed with this message: This property is not implemented by this class.');
        Observer.Expect('property write|code', 'DotNetInvoke:NotImplemented');
        Observer.Verify();
    end;

    [Test]
    procedure FileWebRequestHeaders_FileVariable_CallWrite()
    var
        Req: DotNet LtOaFileWebRequest;
        Hdrs: DotNet LtOaWebHeaders;
    begin
        Req := Req.Create('file:///probe-10197-not-read.txt');
        Hdrs := Hdrs.WebHeaderCollection();
        asserterror Req.Headers(Hdrs);
        Observer.ObserveError('call write');
        Observer.Expect('call write|text', 'A call to System.Net.FileWebRequest.Headers failed with this message: This property is not implemented by this class.');
        Observer.Expect('call write|code', 'DotNetInvoke:NotImplemented');
        Observer.Verify();
    end;

    [Test]
    procedure FileWebRequestHeaders_WebRequestVariable_PropertyWrite()
    var
        Req: DotNet LtOaWebRequest;
        Hdrs: DotNet LtOaWebHeaders;
    begin
        Req := Req.Create('file:///probe-10197-not-read.txt');
        Hdrs := Hdrs.WebHeaderCollection();
        asserterror Req.Headers := Hdrs;
        Observer.ObserveError('property write');
        Observer.Expect('property write|text', 'A call to System.Net.FileWebRequest.Headers failed with this message: This property is not implemented by this class.');
        Observer.Expect('property write|code', 'DotNetInvoke:NotImplemented');
        Observer.Verify();
    end;

    [Test]
    procedure FileWebRequestHeaders_FileVariable_Read()
    var
        Req: DotNet LtOaFileWebRequest;
        Hdrs: DotNet LtOaWebHeaders;
    begin
        Req := Req.Create('file:///probe-10197-not-read.txt');
        Hdrs := Req.Headers;
        Observer.Observe('count', Format(Hdrs.Count()));
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    procedure RsaKeySize_RsaVariable_Read()
    var
        Rsa: DotNet LtOaRsa;
    begin
        Rsa := Rsa.Create(2048);
        Observer.Observe('property', Format(Rsa.KeySize));
        Observer.Observe('call', Format(Rsa.KeySize()));
        Observer.Expect('property', '2048');
        Observer.Expect('call', '2048');
        Observer.Verify();
    end;

    [Test]
    procedure RsaKeySize_AsymmetricVariable_Read()
    var
        Rsa: DotNet LtOaRsa;
        Alg: DotNet LtOaAsymAlg;
    begin
        Rsa := Rsa.Create(2048);
        Alg := Rsa;
        Observer.Observe('property', Format(Alg.KeySize));
        Observer.Expect('property', '2048');
        Observer.Verify();
    end;
}
