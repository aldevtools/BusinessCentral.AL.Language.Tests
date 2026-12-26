// BC Documentation: https://learn.microsoft.com/en-us/dotnet/api/system.net.webrequest.headers
// Scope: in-scope, but ONLY for a Target = OnPrem app (DotNet), AL compiler 18.0 or newer (see TestDotNetValueKindsContracts.al)
// Fixtures used: Probe Observer (69160), from the AL Language Coverage Tests app; self-contained codeunit 99061
// Probe: al-runner pull request 10197 (issue 10182), review matrix, the shapes outside System.Xml that a .NET 8 scan of the framework and
//   the BC service folder found, and that a test can reach without network, files or OS-specific types:
//   - System.Net.FileWebRequest overrides Headers with a getter only; WebRequest.Headers has a public setter that throws.
//     BC compiles the write, on a FileWebRequest variable and on a WebRequest variable, in property form and call form, and at run time it
//     calls the base setter: the error is DotNetInvoke:NotImplemented "This property is not implemented by this class." with the runtime
//     type in the text. The read uses FileWebRequest's own getter.
//   - RSA.Create(2048).KeySize: BC reads 2048 on an RSA variable and on an AsymmetricAlgorithm variable, in property and call form.
//     On the BC 27-29 service tiers on Linux the runtime type is the internal RSAWrapper, which has its own getter, so these reads
//     are declared-type and form controls, not one-accessor overrides. The runtime type is not asserted (it may differ per OS).
//   - System.IO.Pipes.AnonymousPipeServerStream overrides ReadMode with a setter only (getter from PipeStream). BC reads Byte on an
//     AnonymousPipeServerStream variable and on a PipeStream variable, in property and call form.
//   - SortedList.Synchronized returns the private SortedList+SyncSortedList, which overrides Capacity with a getter only (it reads the
//     wrapped list). BC compiles a write in property and call form and calls SortedList's own setter on the wrapper: no error, and both
//     the wrapper and the wrapped list still read 0. A write below Count raises DotNetInvoke:ArgumentOutOfRange with the wrapper type in
//     the text (Count is the wrapped list's). Control: SortedList's own setter on a plain list reads 10.
//   An internal-type scan (BC 29 service folder and .NET 8) found no indexer with one overridden accessor that AL can reach.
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
    assembly("System.Collections.NonGeneric")
    {
        type("System.Collections.SortedList"; LtOaSortedList) { }
    }
    assembly("System.IO.Pipes")
    {
        type("System.IO.Pipes.AnonymousPipeServerStream"; LtOaPipeServer) { }
        type("System.IO.Pipes.PipeStream"; LtOaPipeStream) { }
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

    [Test]
    procedure FileWebRequestHeaders_WebRequestVariable_CallWrite()
    var
        Req: DotNet LtOaWebRequest;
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
    procedure RsaKeySize_AsymmetricVariable_CallRead()
    var
        Rsa: DotNet LtOaRsa;
        Alg: DotNet LtOaAsymAlg;
    begin
        Rsa := Rsa.Create(2048);
        Alg := Rsa;
        Observer.Observe('call', Format(Alg.KeySize()));
        Observer.Expect('call', '2048');
        Observer.Verify();
    end;

    [Test]
    procedure PipeReadMode_ServerVariable_Read()
    var
        Pipe: DotNet LtOaPipeServer;
    begin
        Pipe := Pipe.AnonymousPipeServerStream();
        Observer.Observe('runtime type', Format(Pipe.GetType().FullName()));
        Observer.Observe('property', Format(Pipe.ReadMode));
        Observer.Observe('call', Format(Pipe.ReadMode()));
        Pipe.Dispose();
        Observer.Expect('runtime type', 'System.IO.Pipes.AnonymousPipeServerStream');
        Observer.Expect('property', 'Byte');
        Observer.Expect('call', 'Byte');
        Observer.Verify();
    end;

    [Test]
    procedure PipeReadMode_PipeStreamVariable_Read()
    var
        Pipe: DotNet LtOaPipeServer;
        Stream: DotNet LtOaPipeStream;
    begin
        Pipe := Pipe.AnonymousPipeServerStream();
        Stream := Pipe;
        Observer.Observe('property', Format(Stream.ReadMode));
        Observer.Observe('call', Format(Stream.ReadMode()));
        Pipe.Dispose();
        Observer.Expect('property', 'Byte');
        Observer.Expect('call', 'Byte');
        Observer.Verify();
    end;

    [Test]
    procedure SyncSortedListCapacity_PropertyWrite()
    var
        List: DotNet LtOaSortedList;
        Sync: DotNet LtOaSortedList;
    begin
        List := List.SortedList();
        Sync := List.Synchronized(List);
        Observer.Observe('runtime type', Format(Sync.GetType().FullName()));
        Observer.Observe('sync before', Format(Sync.Capacity));
        Observer.Observe('list before', Format(List.Capacity));
        Sync.Capacity := 10;
        Observer.Observe('sync after', Format(Sync.Capacity));
        Observer.Observe('list after', Format(List.Capacity));
        Observer.Expect('runtime type', 'System.Collections.SortedList+SyncSortedList');
        Observer.Expect('sync before', '0');
        Observer.Expect('list before', '0');
        Observer.Expect('sync after', '0');
        Observer.Expect('list after', '0');
        Observer.Verify();
    end;

    [Test]
    procedure SyncSortedListCapacity_CallWrite()
    var
        List: DotNet LtOaSortedList;
        Sync: DotNet LtOaSortedList;
    begin
        List := List.SortedList();
        Sync := List.Synchronized(List);
        Sync.Capacity(12);
        Observer.Observe('sync after', Format(Sync.Capacity()));
        Observer.Observe('list after', Format(List.Capacity()));
        Observer.Expect('sync after', '0');
        Observer.Expect('list after', '0');
        Observer.Verify();
    end;

    [Test]
    procedure SyncSortedListCapacity_WriteBelowCount()
    var
        List: DotNet LtOaSortedList;
        Sync: DotNet LtOaSortedList;
    begin
        List := List.SortedList();
        Sync := List.Synchronized(List);
        Sync.Add('a', 1);
        Sync.Add('b', 2);
        asserterror Sync.Capacity := 1;
        Observer.ObserveError('write below count');
        Observer.Observe('sync count', Format(Sync.Count()));
        Observer.Observe('sync capacity', Format(Sync.Capacity));
        Observer.Expect('write below count|text', 'A call to System.Collections.SortedList+SyncSortedList.Capacity failed with this message: capacity was less than the current size. (Parameter ''value'')');
        Observer.Expect('write below count|code', 'DotNetInvoke:ArgumentOutOfRange');
        Observer.Expect('sync count', '2');
        Observer.Expect('sync capacity', '16');
        Observer.Verify();
    end;

    [Test]
    procedure ListCapacity_OwnSetter_Control()
    var
        List: DotNet LtOaSortedList;
    begin
        List := List.SortedList();
        List.Capacity := 10;
        Observer.Observe('list after', Format(List.Capacity));
        Observer.Expect('list after', '10');
        Observer.Verify();
    end;
}
