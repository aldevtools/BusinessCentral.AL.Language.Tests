// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-writeto-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); Xml Invalid Chars Helper (96920); ALTFixtureCleanup
// Probe: the maintainer measured the 40 tests on a BC 28.5 service tier for runner pull request 11419, and this file passed on a local BC 28.5.54976.60484; they continue the OutStream_AfterWriteTo_* tests of
//   codeunit 96922, which cover the same OutStream after the other first writes.
// Area: the bytes of a Blob after a WriteTo into one OutStream and the next write, for the two parts 96922 has no cell for:
//   - *_NewOutStream_*: the next write goes through a second OutStream of the same Blob: the same first write again, a document with and without XmlWriteOptions, an element, CopyStream from another
//     Blob and from the same Blob (also after ReadText(T, 5)), JsonObject.WriteTo, Write('t') and WriteText(). First writes: six stops at U+0001, two valid documents, and the two below.
//   - StoppedElemNamespace and StoppedElemOptNamespace: XmlElement.WriteTo, without and with XmlWriteOptions, stops at U+0001 in the namespace of the element; every next step of 96922 on the same OutStream.
// Facts: a write through a new OutStream starts at the first byte of the Blob and replaces only as many bytes as it writes. CopyStream from another Blob leaves only the copy, CopyStream from the same
//   Blob leaves its bytes twice. The same stop again raises Argument and changes no byte. The namespace stop of an element leaves 13 bytes, \xEF\xBB\xBF<a xmlns=", with and without options.
// BC versions: 27.5, 28.5, 29.0

codeunit 96938 "Xml Stop Next Write Cells"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "Xml Invalid Chars Helper";

    [Test]
    procedure OutStream_AfterWriteTo_StoppedElemNamespace_Same_NoWriteOrText()
    begin
        Initialize();
        Observer.Observe('Nothing', NextStep(9, 0));
        Observer.Observe('CopyZero', NextStep(9, 1));
        Observer.Observe('UnassignedNode', NextStep(9, 2));
        Observer.Observe('WriteText', NextStep(9, 3));
        Observer.Observe('WriteEmptyText', NextStep(9, 4));
        Observer.Expect('Nothing', 'first Argument; next ok; length 13; blob \xEF\xBB\xBF<a xmlns="');
        Observer.Expect('CopyZero', 'first Argument; next ok copied Yes; length 13; blob \xEF\xBB\xBF<a xmlns="');
        Observer.Expect('UnassignedNode', 'first Argument; next code=NotInitialized text=Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.; length 13; blob \xEF\xBB\xBF<a xmlns="');
        Observer.Expect('WriteText', 'first Argument; next ok; length 13; blob t\xBB\xBF<a xmlns="');
        Observer.Expect('WriteEmptyText', 'first Argument; next ok; length 13; blob \xEF\xBB\xBF<a xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedElemNamespace_Same_XmlAndCopy()
    begin
        Initialize();
        Observer.Observe('DocOpt', NextStep(9, 5));
        Observer.Observe('Doc', NextStep(9, 6));
        Observer.Observe('CopyAll', NextStep(9, 7));
        Observer.Observe('CopySameBlob', NextStep(9, 21));
        Observer.Observe('NewOutStream', NextStep(9, 8));
        Observer.Expect('DocOpt', 'first Argument; next ok; length 46; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><b />');
        Observer.Expect('Doc', 'first Argument; next ok; length 48; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<b />');
        Observer.Expect('CopyAll', 'first Argument; next ok; length 4; blob copy');
        Observer.Expect('CopySameBlob', 'first Argument; next ok; length 26; blob \xEF\xBB\xBF<a xmlns="\xEF\xBB\xBF<a xmlns="');
        Observer.Expect('NewOutStream', 'first Argument; next ok; length 13; blob \xEF\xBB\xBF<a xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedElemNamespace_Same_RepeatedAndChainedWrites()
    begin
        Initialize();
        Observer.Observe('NewOutStreamText', NextStep(9, 9));
        Observer.Observe('ReadThenCopy', NextStep(9, 10));
        Observer.Observe('SameAgain', NextStep(9, 11));
        Observer.Observe('Element', NextStep(9, 12));
        Observer.Observe('TextThenDocOpt', NextStep(9, 13));
        Observer.Expect('NewOutStreamText', 'first Argument; next ok; length 13; blob t\xBB\xBF<a xmlns="');
        Observer.Expect('ReadThenCopy', 'first Argument; next ok read \u00D9\u2039\u008F<a; length 26; blob \xEF\xBB\xBF<a xmlns="\xEF\xBB\xBF<a xmlns="');
        Observer.Expect('SameAgain', 'first Argument; next code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.; length 13; blob \xEF\xBB\xBF<a xmlns="');
        Observer.Expect('Element', 'first Argument; next ok; length 13; blob \xEF\xBB\xBF<b />lns="');
        Observer.Expect('TextThenDocOpt', 'first Argument; next ok; length 44; blob t<?xml version="1.0" encoding="utf-8"?><b />');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedElemNamespace_Same_OtherWrites()
    begin
        Initialize();
        Observer.Observe('TextThenText', NextStep(9, 14));
        Observer.Observe('LineBreak', NextStep(9, 15));
        Observer.Observe('WriteBinary', NextStep(9, 16));
        Observer.Observe('Json', NextStep(9, 17));
        Observer.Observe('CopyEmpty', NextStep(9, 18));
        Observer.Expect('TextThenText', 'first Argument; next ok; length 13; blob tu\xBF<a xmlns="');
        Observer.Expect('LineBreak', 'first Argument; next ok; length 13; blob \x0D\x0A\xBF<a xmlns="');
        Observer.Expect('WriteBinary', 'first Argument; next ok; length 13; blob t\x00\xBF<a xmlns="');
        Observer.Expect('Json', 'first Argument; next ok; length 13; blob {}\xBF<a xmlns="');
        Observer.Expect('CopyEmpty', 'first Argument; next ok; length 0; blob ');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedElemNamespace_Same_ReadAndClear()
    begin
        Initialize();
        Observer.Observe('ReadThenText', NextStep(9, 19));
        Observer.Observe('ClearOutStream', NextStep(9, 20));
        Observer.Expect('ReadThenText', 'first Argument; next ok read \xEF\xBB\xBF<a xmlns="; length 13; blob t\xBB\xBF<a xmlns="');
        Observer.Expect('ClearOutStream', 'first Argument; next ok; length 13; blob \xEF\xBB\xBF<a xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedElemOptNamespace_Same_NoWriteOrText()
    begin
        Initialize();
        Observer.Observe('Nothing', NextStep(10, 0));
        Observer.Observe('CopyZero', NextStep(10, 1));
        Observer.Observe('UnassignedNode', NextStep(10, 2));
        Observer.Observe('WriteText', NextStep(10, 3));
        Observer.Observe('WriteEmptyText', NextStep(10, 4));
        Observer.Expect('Nothing', 'first Argument; next ok; length 13; blob \xEF\xBB\xBF<a xmlns="');
        Observer.Expect('CopyZero', 'first Argument; next ok copied Yes; length 13; blob \xEF\xBB\xBF<a xmlns="');
        Observer.Expect('UnassignedNode', 'first Argument; next code=NotInitialized text=Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.; length 13; blob \xEF\xBB\xBF<a xmlns="');
        Observer.Expect('WriteText', 'first Argument; next ok; length 13; blob t\xBB\xBF<a xmlns="');
        Observer.Expect('WriteEmptyText', 'first Argument; next ok; length 13; blob \xEF\xBB\xBF<a xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedElemOptNamespace_Same_XmlAndCopy()
    begin
        Initialize();
        Observer.Observe('DocOpt', NextStep(10, 5));
        Observer.Observe('Doc', NextStep(10, 6));
        Observer.Observe('CopyAll', NextStep(10, 7));
        Observer.Observe('CopySameBlob', NextStep(10, 21));
        Observer.Observe('NewOutStream', NextStep(10, 8));
        Observer.Expect('DocOpt', 'first Argument; next ok; length 46; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><b />');
        Observer.Expect('Doc', 'first Argument; next ok; length 48; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<b />');
        Observer.Expect('CopyAll', 'first Argument; next ok; length 4; blob copy');
        Observer.Expect('CopySameBlob', 'first Argument; next ok; length 26; blob \xEF\xBB\xBF<a xmlns="\xEF\xBB\xBF<a xmlns="');
        Observer.Expect('NewOutStream', 'first Argument; next ok; length 13; blob \xEF\xBB\xBF<a xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedElemOptNamespace_Same_RepeatedAndChainedWrites()
    begin
        Initialize();
        Observer.Observe('NewOutStreamText', NextStep(10, 9));
        Observer.Observe('ReadThenCopy', NextStep(10, 10));
        Observer.Observe('SameAgain', NextStep(10, 11));
        Observer.Observe('Element', NextStep(10, 12));
        Observer.Observe('TextThenDocOpt', NextStep(10, 13));
        Observer.Expect('NewOutStreamText', 'first Argument; next ok; length 13; blob t\xBB\xBF<a xmlns="');
        Observer.Expect('ReadThenCopy', 'first Argument; next ok read \u00D9\u2039\u008F<a; length 26; blob \xEF\xBB\xBF<a xmlns="\xEF\xBB\xBF<a xmlns="');
        Observer.Expect('SameAgain', 'first Argument; next code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.; length 13; blob \xEF\xBB\xBF<a xmlns="');
        Observer.Expect('Element', 'first Argument; next ok; length 13; blob \xEF\xBB\xBF<b />lns="');
        Observer.Expect('TextThenDocOpt', 'first Argument; next ok; length 44; blob t<?xml version="1.0" encoding="utf-8"?><b />');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedElemOptNamespace_Same_OtherWrites()
    begin
        Initialize();
        Observer.Observe('TextThenText', NextStep(10, 14));
        Observer.Observe('LineBreak', NextStep(10, 15));
        Observer.Observe('WriteBinary', NextStep(10, 16));
        Observer.Observe('Json', NextStep(10, 17));
        Observer.Observe('CopyEmpty', NextStep(10, 18));
        Observer.Expect('TextThenText', 'first Argument; next ok; length 13; blob tu\xBF<a xmlns="');
        Observer.Expect('LineBreak', 'first Argument; next ok; length 13; blob \x0D\x0A\xBF<a xmlns="');
        Observer.Expect('WriteBinary', 'first Argument; next ok; length 13; blob t\x00\xBF<a xmlns="');
        Observer.Expect('Json', 'first Argument; next ok; length 13; blob {}\xBF<a xmlns="');
        Observer.Expect('CopyEmpty', 'first Argument; next ok; length 0; blob ');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedElemOptNamespace_Same_ReadAndClear()
    begin
        Initialize();
        Observer.Observe('ReadThenText', NextStep(10, 19));
        Observer.Observe('ClearOutStream', NextStep(10, 20));
        Observer.Expect('ReadThenText', 'first Argument; next ok read \xEF\xBB\xBF<a xmlns="; length 13; blob t\xBB\xBF<a xmlns="');
        Observer.Expect('ClearOutStream', 'first Argument; next ok; length 13; blob \xEF\xBB\xBF<a xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedDocOptText_NewOutStream_XmlWrites()
    begin
        Initialize();
        Observer.Observe('New_SameStop', NextStep(1, 30));
        Observer.Observe('New_DocOpt', NextStep(1, 31));
        Observer.Observe('New_Doc', NextStep(1, 32));
        Observer.Observe('New_Element', NextStep(1, 33));
        Observer.Expect('New_SameStop', 'first Argument; next code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.; length 44; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>');
        Observer.Expect('New_DocOpt', 'first Argument; next ok; length 46; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><b />');
        Observer.Expect('New_Doc', 'first Argument; next ok; length 48; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<b />');
        Observer.Expect('New_Element', 'first Argument; next ok; length 44; blob \xEF\xBB\xBF<b /> version="1.0" encoding="utf-8"?><a>');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedDocOptText_NewOutStream_Copies()
    begin
        Initialize();
        Observer.Observe('New_CopyAll', NextStep(1, 34));
        Observer.Observe('New_CopySameBlob', NextStep(1, 35));
        Observer.Observe('New_ReadThenCopy', NextStep(1, 36));
        Observer.Expect('New_CopyAll', 'first Argument; next ok; length 4; blob copy');
        Observer.Expect('New_CopySameBlob', 'first Argument; next ok; length 88; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>');
        Observer.Expect('New_ReadThenCopy', 'first Argument; next ok read \u00D9\u2039\u008F<?; length 88; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedDocOptText_NewOutStream_OtherWrites()
    begin
        Initialize();
        Observer.Observe('New_Json', NextStep(1, 37));
        Observer.Observe('New_WriteBinary', NextStep(1, 38));
        Observer.Observe('New_LineBreak', NextStep(1, 39));
        Observer.Expect('New_Json', 'first Argument; next ok; length 44; blob {}\xBF<?xml version="1.0" encoding="utf-8"?><a>');
        Observer.Expect('New_WriteBinary', 'first Argument; next ok; length 44; blob t\x00\xBF<?xml version="1.0" encoding="utf-8"?><a>');
        Observer.Expect('New_LineBreak', 'first Argument; next ok; length 44; blob \x0D\x0A\xBF<?xml version="1.0" encoding="utf-8"?><a>');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedDocNamespace_NewOutStream_XmlWrites()
    begin
        Initialize();
        Observer.Observe('New_SameStop', NextStep(2, 30));
        Observer.Observe('New_DocOpt', NextStep(2, 31));
        Observer.Observe('New_Doc', NextStep(2, 32));
        Observer.Observe('New_Element', NextStep(2, 33));
        Observer.Expect('New_SameStop', 'first Argument; next code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.; length 53; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a xmlns="');
        Observer.Expect('New_DocOpt', 'first Argument; next ok; length 53; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><b />xmlns="');
        Observer.Expect('New_Doc', 'first Argument; next ok; length 53; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<b />lns="');
        Observer.Expect('New_Element', 'first Argument; next ok; length 53; blob \xEF\xBB\xBF<b /> version="1.0" encoding="utf-8"?>\x0D\x0A<a xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedDocNamespace_NewOutStream_Copies()
    begin
        Initialize();
        Observer.Observe('New_CopyAll', NextStep(2, 34));
        Observer.Observe('New_CopySameBlob', NextStep(2, 35));
        Observer.Observe('New_ReadThenCopy', NextStep(2, 36));
        Observer.Expect('New_CopyAll', 'first Argument; next ok; length 4; blob copy');
        Observer.Expect('New_CopySameBlob', 'first Argument; next ok; length 106; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a xmlns="\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a xmlns="');
        Observer.Expect('New_ReadThenCopy', 'first Argument; next ok read \u00D9\u2039\u008F<?; length 106; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a xmlns="\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedDocNamespace_NewOutStream_OtherWrites()
    begin
        Initialize();
        Observer.Observe('New_Json', NextStep(2, 37));
        Observer.Observe('New_WriteBinary', NextStep(2, 38));
        Observer.Observe('New_LineBreak', NextStep(2, 39));
        Observer.Expect('New_Json', 'first Argument; next ok; length 53; blob {}\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a xmlns="');
        Observer.Expect('New_WriteBinary', 'first Argument; next ok; length 53; blob t\x00\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a xmlns="');
        Observer.Expect('New_LineBreak', 'first Argument; next ok; length 53; blob \x0D\x0A\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedDocText_NewOutStream_XmlWrites()
    begin
        Initialize();
        Observer.Observe('New_SameStop', NextStep(3, 30));
        Observer.Observe('New_DocOpt', NextStep(3, 31));
        Observer.Observe('New_Doc', NextStep(3, 32));
        Observer.Observe('New_Element', NextStep(3, 33));
        Observer.Expect('New_SameStop', 'first Argument; next code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.; length 46; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>');
        Observer.Expect('New_DocOpt', 'first Argument; next ok; length 46; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><b />');
        Observer.Expect('New_Doc', 'first Argument; next ok; length 48; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<b />');
        Observer.Expect('New_Element', 'first Argument; next ok; length 46; blob \xEF\xBB\xBF<b /> version="1.0" encoding="utf-8"?>\x0D\x0A<a>');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedDocText_NewOutStream_Copies()
    begin
        Initialize();
        Observer.Observe('New_CopyAll', NextStep(3, 34));
        Observer.Observe('New_CopySameBlob', NextStep(3, 35));
        Observer.Observe('New_ReadThenCopy', NextStep(3, 36));
        Observer.Expect('New_CopyAll', 'first Argument; next ok; length 4; blob copy');
        Observer.Expect('New_CopySameBlob', 'first Argument; next ok; length 92; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>');
        Observer.Expect('New_ReadThenCopy', 'first Argument; next ok read \u00D9\u2039\u008F<?; length 92; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedDocText_NewOutStream_OtherWrites()
    begin
        Initialize();
        Observer.Observe('New_Json', NextStep(3, 37));
        Observer.Observe('New_WriteBinary', NextStep(3, 38));
        Observer.Observe('New_LineBreak', NextStep(3, 39));
        Observer.Expect('New_Json', 'first Argument; next ok; length 46; blob {}\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>');
        Observer.Expect('New_WriteBinary', 'first Argument; next ok; length 46; blob t\x00\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>');
        Observer.Expect('New_LineBreak', 'first Argument; next ok; length 46; blob \x0D\x0A\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedDocOptNamespace_NewOutStream_XmlWrites()
    begin
        Initialize();
        Observer.Observe('New_SameStop', NextStep(4, 30));
        Observer.Observe('New_DocOpt', NextStep(4, 31));
        Observer.Observe('New_Doc', NextStep(4, 32));
        Observer.Observe('New_Element', NextStep(4, 33));
        Observer.Expect('New_SameStop', 'first Argument; next code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.; length 51; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a xmlns="');
        Observer.Expect('New_DocOpt', 'first Argument; next ok; length 51; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><b />lns="');
        Observer.Expect('New_Doc', 'first Argument; next ok; length 51; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<b />s="');
        Observer.Expect('New_Element', 'first Argument; next ok; length 51; blob \xEF\xBB\xBF<b /> version="1.0" encoding="utf-8"?><a xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedDocOptNamespace_NewOutStream_Copies()
    begin
        Initialize();
        Observer.Observe('New_CopyAll', NextStep(4, 34));
        Observer.Observe('New_CopySameBlob', NextStep(4, 35));
        Observer.Observe('New_ReadThenCopy', NextStep(4, 36));
        Observer.Expect('New_CopyAll', 'first Argument; next ok; length 4; blob copy');
        Observer.Expect('New_CopySameBlob', 'first Argument; next ok; length 102; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a xmlns="\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a xmlns="');
        Observer.Expect('New_ReadThenCopy', 'first Argument; next ok read \u00D9\u2039\u008F<?; length 102; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a xmlns="\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedDocOptNamespace_NewOutStream_OtherWrites()
    begin
        Initialize();
        Observer.Observe('New_Json', NextStep(4, 37));
        Observer.Observe('New_WriteBinary', NextStep(4, 38));
        Observer.Observe('New_LineBreak', NextStep(4, 39));
        Observer.Expect('New_Json', 'first Argument; next ok; length 51; blob {}\xBF<?xml version="1.0" encoding="utf-8"?><a xmlns="');
        Observer.Expect('New_WriteBinary', 'first Argument; next ok; length 51; blob t\x00\xBF<?xml version="1.0" encoding="utf-8"?><a xmlns="');
        Observer.Expect('New_LineBreak', 'first Argument; next ok; length 51; blob \x0D\x0A\xBF<?xml version="1.0" encoding="utf-8"?><a xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedElemText_NewOutStream_XmlWrites()
    begin
        Initialize();
        Observer.Observe('New_SameStop', NextStep(5, 30));
        Observer.Observe('New_DocOpt', NextStep(5, 31));
        Observer.Observe('New_Doc', NextStep(5, 32));
        Observer.Observe('New_Element', NextStep(5, 33));
        Observer.Expect('New_SameStop', 'first Argument; next code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.; length 6; blob \xEF\xBB\xBF<a>');
        Observer.Expect('New_DocOpt', 'first Argument; next ok; length 46; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><b />');
        Observer.Expect('New_Doc', 'first Argument; next ok; length 48; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<b />');
        Observer.Expect('New_Element', 'first Argument; next ok; length 8; blob \xEF\xBB\xBF<b />');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedElemText_NewOutStream_Copies()
    begin
        Initialize();
        Observer.Observe('New_CopyAll', NextStep(5, 34));
        Observer.Observe('New_CopySameBlob', NextStep(5, 35));
        Observer.Observe('New_ReadThenCopy', NextStep(5, 36));
        Observer.Expect('New_CopyAll', 'first Argument; next ok; length 4; blob copy');
        Observer.Expect('New_CopySameBlob', 'first Argument; next ok; length 12; blob \xEF\xBB\xBF<a>\xEF\xBB\xBF<a>');
        Observer.Expect('New_ReadThenCopy', 'first Argument; next ok read \u00D9\u2039\u008F<a; length 12; blob \xEF\xBB\xBF<a>\xEF\xBB\xBF<a>');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedElemText_NewOutStream_OtherWrites()
    begin
        Initialize();
        Observer.Observe('New_Json', NextStep(5, 37));
        Observer.Observe('New_WriteBinary', NextStep(5, 38));
        Observer.Observe('New_LineBreak', NextStep(5, 39));
        Observer.Expect('New_Json', 'first Argument; next ok; length 6; blob {}\xBF<a>');
        Observer.Expect('New_WriteBinary', 'first Argument; next ok; length 6; blob t\x00\xBF<a>');
        Observer.Expect('New_LineBreak', 'first Argument; next ok; length 6; blob \x0D\x0A\xBF<a>');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedTextNode_NewOutStream_XmlWrites()
    begin
        Initialize();
        Observer.Observe('New_SameStop', NextStep(6, 30));
        Observer.Observe('New_DocOpt', NextStep(6, 31));
        Observer.Observe('New_Doc', NextStep(6, 32));
        Observer.Observe('New_Element', NextStep(6, 33));
        Observer.Expect('New_SameStop', 'first Argument; next code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.; length 3; blob \xEF\xBB\xBF');
        Observer.Expect('New_DocOpt', 'first Argument; next ok; length 46; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><b />');
        Observer.Expect('New_Doc', 'first Argument; next ok; length 48; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<b />');
        Observer.Expect('New_Element', 'first Argument; next ok; length 8; blob \xEF\xBB\xBF<b />');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedTextNode_NewOutStream_Copies()
    begin
        Initialize();
        Observer.Observe('New_CopyAll', NextStep(6, 34));
        Observer.Observe('New_CopySameBlob', NextStep(6, 35));
        Observer.Observe('New_ReadThenCopy', NextStep(6, 36));
        Observer.Expect('New_CopyAll', 'first Argument; next ok; length 4; blob copy');
        Observer.Expect('New_CopySameBlob', 'first Argument; next ok; length 6; blob \xEF\xBB\xBF\xEF\xBB\xBF');
        Observer.Expect('New_ReadThenCopy', 'first Argument; next ok read \u00D9\u2039\u008F; length 6; blob \xEF\xBB\xBF\xEF\xBB\xBF');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedTextNode_NewOutStream_OtherWrites()
    begin
        Initialize();
        Observer.Observe('New_Json', NextStep(6, 37));
        Observer.Observe('New_WriteBinary', NextStep(6, 38));
        Observer.Observe('New_LineBreak', NextStep(6, 39));
        Observer.Expect('New_Json', 'first Argument; next ok; length 3; blob {}\xBF');
        Observer.Expect('New_WriteBinary', 'first Argument; next ok; length 3; blob t\x00\xBF');
        Observer.Expect('New_LineBreak', 'first Argument; next ok; length 3; blob \x0D\x0A\xBF');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_ValidDocOpt_NewOutStream_XmlWrites()
    begin
        Initialize();
        Observer.Observe('New_SameStop', NextStep(7, 30));
        Observer.Observe('New_DocOpt', NextStep(7, 31));
        Observer.Observe('New_Doc', NextStep(7, 32));
        Observer.Observe('New_Element', NextStep(7, 33));
        Observer.Expect('New_SameStop', 'first ok; next ok; length 50; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>xy</a>');
        Observer.Expect('New_DocOpt', 'first ok; next ok; length 50; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><b /></a>');
        Observer.Expect('New_Doc', 'first ok; next ok; length 50; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<b />a>');
        Observer.Expect('New_Element', 'first ok; next ok; length 50; blob \xEF\xBB\xBF<b /> version="1.0" encoding="utf-8"?><a>xy</a>');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_ValidDocOpt_NewOutStream_Copies()
    begin
        Initialize();
        Observer.Observe('New_CopyAll', NextStep(7, 34));
        Observer.Observe('New_CopySameBlob', NextStep(7, 35));
        Observer.Observe('New_ReadThenCopy', NextStep(7, 36));
        Observer.Expect('New_CopyAll', 'first ok; next ok; length 4; blob copy');
        Observer.Expect('New_CopySameBlob', 'first ok; next ok; length 100; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>xy</a>\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>xy</a>');
        Observer.Expect('New_ReadThenCopy', 'first ok; next ok read \u00D9\u2039\u008F<?; length 100; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>xy</a>\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>xy</a>');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_ValidDocOpt_NewOutStream_OtherWrites()
    begin
        Initialize();
        Observer.Observe('New_Json', NextStep(7, 37));
        Observer.Observe('New_WriteBinary', NextStep(7, 38));
        Observer.Observe('New_LineBreak', NextStep(7, 39));
        Observer.Expect('New_Json', 'first ok; next ok; length 50; blob {}\xBF<?xml version="1.0" encoding="utf-8"?><a>xy</a>');
        Observer.Expect('New_WriteBinary', 'first ok; next ok; length 50; blob t\x00\xBF<?xml version="1.0" encoding="utf-8"?><a>xy</a>');
        Observer.Expect('New_LineBreak', 'first ok; next ok; length 50; blob \x0D\x0A\xBF<?xml version="1.0" encoding="utf-8"?><a>xy</a>');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_ValidDoc_NewOutStream_XmlWrites()
    begin
        Initialize();
        Observer.Observe('New_SameStop', NextStep(8, 30));
        Observer.Observe('New_DocOpt', NextStep(8, 31));
        Observer.Observe('New_Doc', NextStep(8, 32));
        Observer.Observe('New_Element', NextStep(8, 33));
        Observer.Expect('New_SameStop', 'first ok; next ok; length 52; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>xy</a>');
        Observer.Expect('New_DocOpt', 'first ok; next ok; length 52; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><b />xy</a>');
        Observer.Expect('New_Doc', 'first ok; next ok; length 52; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<b /></a>');
        Observer.Expect('New_Element', 'first ok; next ok; length 52; blob \xEF\xBB\xBF<b /> version="1.0" encoding="utf-8"?>\x0D\x0A<a>xy</a>');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_ValidDoc_NewOutStream_Copies()
    begin
        Initialize();
        Observer.Observe('New_CopyAll', NextStep(8, 34));
        Observer.Observe('New_CopySameBlob', NextStep(8, 35));
        Observer.Observe('New_ReadThenCopy', NextStep(8, 36));
        Observer.Expect('New_CopyAll', 'first ok; next ok; length 4; blob copy');
        Observer.Expect('New_CopySameBlob', 'first ok; next ok; length 104; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>xy</a>\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>xy</a>');
        Observer.Expect('New_ReadThenCopy', 'first ok; next ok read \u00D9\u2039\u008F<?; length 104; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>xy</a>\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>xy</a>');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_ValidDoc_NewOutStream_OtherWrites()
    begin
        Initialize();
        Observer.Observe('New_Json', NextStep(8, 37));
        Observer.Observe('New_WriteBinary', NextStep(8, 38));
        Observer.Observe('New_LineBreak', NextStep(8, 39));
        Observer.Expect('New_Json', 'first ok; next ok; length 52; blob {}\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>xy</a>');
        Observer.Expect('New_WriteBinary', 'first ok; next ok; length 52; blob t\x00\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>xy</a>');
        Observer.Expect('New_LineBreak', 'first ok; next ok; length 52; blob \x0D\x0A\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>xy</a>');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedElemNamespace_NewOutStream_XmlWrites()
    begin
        Initialize();
        Observer.Observe('New_SameStop', NextStep(9, 30));
        Observer.Observe('New_DocOpt', NextStep(9, 31));
        Observer.Observe('New_Doc', NextStep(9, 32));
        Observer.Observe('New_Element', NextStep(9, 33));
        Observer.Expect('New_SameStop', 'first Argument; next code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.; length 13; blob \xEF\xBB\xBF<a xmlns="');
        Observer.Expect('New_DocOpt', 'first Argument; next ok; length 46; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><b />');
        Observer.Expect('New_Doc', 'first Argument; next ok; length 48; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<b />');
        Observer.Expect('New_Element', 'first Argument; next ok; length 13; blob \xEF\xBB\xBF<b />lns="');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedElemNamespace_NewOutStream_Copies()
    begin
        Initialize();
        Observer.Observe('New_CopyAll', NextStep(9, 34));
        Observer.Observe('New_CopySameBlob', NextStep(9, 35));
        Observer.Observe('New_ReadThenCopy', NextStep(9, 36));
        Observer.Expect('New_CopyAll', 'first Argument; next ok; length 4; blob copy');
        Observer.Expect('New_CopySameBlob', 'first Argument; next ok; length 26; blob \xEF\xBB\xBF<a xmlns="\xEF\xBB\xBF<a xmlns="');
        Observer.Expect('New_ReadThenCopy', 'first Argument; next ok read \u00D9\u2039\u008F<a; length 26; blob \xEF\xBB\xBF<a xmlns="\xEF\xBB\xBF<a xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedElemNamespace_NewOutStream_OtherWrites()
    begin
        Initialize();
        Observer.Observe('New_Json', NextStep(9, 37));
        Observer.Observe('New_WriteBinary', NextStep(9, 38));
        Observer.Observe('New_LineBreak', NextStep(9, 39));
        Observer.Expect('New_Json', 'first Argument; next ok; length 13; blob {}\xBF<a xmlns="');
        Observer.Expect('New_WriteBinary', 'first Argument; next ok; length 13; blob t\x00\xBF<a xmlns="');
        Observer.Expect('New_LineBreak', 'first Argument; next ok; length 13; blob \x0D\x0A\xBF<a xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedElemOptNamespace_NewOutStream_XmlWrites()
    begin
        Initialize();
        Observer.Observe('New_SameStop', NextStep(10, 30));
        Observer.Observe('New_DocOpt', NextStep(10, 31));
        Observer.Observe('New_Doc', NextStep(10, 32));
        Observer.Observe('New_Element', NextStep(10, 33));
        Observer.Expect('New_SameStop', 'first Argument; next code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.; length 13; blob \xEF\xBB\xBF<a xmlns="');
        Observer.Expect('New_DocOpt', 'first Argument; next ok; length 46; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><b />');
        Observer.Expect('New_Doc', 'first Argument; next ok; length 48; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<b />');
        Observer.Expect('New_Element', 'first Argument; next ok; length 13; blob \xEF\xBB\xBF<b />lns="');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedElemOptNamespace_NewOutStream_Copies()
    begin
        Initialize();
        Observer.Observe('New_CopyAll', NextStep(10, 34));
        Observer.Observe('New_CopySameBlob', NextStep(10, 35));
        Observer.Observe('New_ReadThenCopy', NextStep(10, 36));
        Observer.Expect('New_CopyAll', 'first Argument; next ok; length 4; blob copy');
        Observer.Expect('New_CopySameBlob', 'first Argument; next ok; length 26; blob \xEF\xBB\xBF<a xmlns="\xEF\xBB\xBF<a xmlns="');
        Observer.Expect('New_ReadThenCopy', 'first Argument; next ok read \u00D9\u2039\u008F<a; length 26; blob \xEF\xBB\xBF<a xmlns="\xEF\xBB\xBF<a xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedElemOptNamespace_NewOutStream_OtherWrites()
    begin
        Initialize();
        Observer.Observe('New_Json', NextStep(10, 37));
        Observer.Observe('New_WriteBinary', NextStep(10, 38));
        Observer.Observe('New_LineBreak', NextStep(10, 39));
        Observer.Expect('New_Json', 'first Argument; next ok; length 13; blob {}\xBF<a xmlns="');
        Observer.Expect('New_WriteBinary', 'first Argument; next ok; length 13; blob t\x00\xBF<a xmlns="');
        Observer.Expect('New_LineBreak', 'first Argument; next ok; length 13; blob \x0D\x0A\xBF<a xmlns="');
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        Cleanup: Codeunit "ALTFixtureCleanup";
    begin
        Cleanup.Initialize();
    end;

    // First writes to an OutStream on an empty Blob on the way Kind, then takes the next step on the same OutStream, and reads the Blob
    // through an InStream created last. 1 to 6, 9 and 10 stop at U+0001, 7 and 8 are valid documents.
    local procedure NextStep(Kind: Integer; Step: Integer): Text
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        Result: Text;
        Note: Text;
    begin
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        if TryFirstWrite(Kind, OutS) then
            Result := 'first ok; '
        else
            Result := 'first ' + GetLastErrorCode() + '; ';
        ClearLastError();
        if TryNextStep(Kind, Step, TempBlob, OutS, Note) then
            Result += 'next ok' + Note
        else
            Result += 'next code=' + GetLastErrorCode() + ' text=' + Helper.FirstLine(GetLastErrorText()) + Note;
        exit(Result + '; length ' + Format(TempBlob.Length(), 0, 9) + '; blob ' + BlobBytes(TempBlob));
    end;

    [TryFunction]
    local procedure TryFirstWrite(Kind: Integer; var OutS: OutStream)
    begin
        FirstWrite(Kind, OutS);
    end;

    local procedure FirstWrite(Kind: Integer; var OutS: OutStream)
    var
        Doc: XmlDocument;
        Root: XmlElement;
        Node: XmlNode;
        Opt: XmlWriteOptions;
        Bad: Text;
    begin
        Bad := 'x' + Helper.Ch(1) + 'y';
        Opt.PreserveWhitespace(true);
        case Kind of
            1, 3, 5, 6:
                Helper.Build(2, Bad, Doc);
            2, 4, 9, 10:
                Helper.Build(12, Bad, Doc);
            7, 8:
                Helper.Build(2, 'xy', Doc);
        end;
        Doc.GetRoot(Root);
        case Kind of
            1, 4, 7:
                Doc.WriteTo(Opt, OutS);
            2, 3, 8:
                Doc.WriteTo(OutS);
            5, 9:
                Root.WriteTo(OutS);
            10:
                Root.WriteTo(Opt, OutS);
            6:
                begin
                    Helper.BadNode(2, Doc, Node);
                    Node.WriteTo(OutS);
                end;
        end;
    end;

    [TryFunction]
    local procedure TryNextStep(Kind: Integer; Step: Integer; var TempBlob: Codeunit "Temp Blob"; var OutS: OutStream; var Note: Text)
    var
        OtherBlob: Codeunit "Temp Blob";
        Doc: XmlDocument;
        NoNode: XmlNode;
        Opt: XmlWriteOptions;
        Json: JsonObject;
        OtherOutS: OutStream;
        Again: OutStream;
        InS: InStream;
        Part: Text;
    begin
        Opt.PreserveWhitespace(true);
        Doc := XmlDocument.Create();
        Doc.Add(XmlElement.Create('b'));
        if Step <> 18 then begin
            OtherBlob.CreateOutStream(OtherOutS);
            OtherOutS.WriteText('copy');
        end;
        case Step of
            1:
                begin
                    OtherBlob.CreateInStream(InS);
                    Note := ' copied ' + Format(CopyStream(OutS, InS, 0));
                end;
            2:
                NoNode.WriteTo(OutS);
            3:
                OutS.WriteText('t');
            4:
                OutS.WriteText('');
            5:
                Doc.WriteTo(Opt, OutS);
            6:
                Doc.WriteTo(OutS);
            7, 18:
                begin
                    OtherBlob.CreateInStream(InS);
                    CopyStream(OutS, InS);
                end;
            8:
                TempBlob.CreateOutStream(OtherOutS);
            9:
                begin
                    TempBlob.CreateOutStream(OtherOutS);
                    OtherOutS.WriteText('t');
                end;
            10:
                begin
                    TempBlob.CreateInStream(InS);
                    InS.ReadText(Part, 5);
                    Note := ' read ' + Helper.Esc(Part);
                    CopyStream(OutS, InS);
                end;
            11:
                FirstWrite(Kind, OutS);
            12:
                XmlElement.Create('b').WriteTo(OutS);
            13:
                begin
                    OutS.WriteText('t');
                    Doc.WriteTo(Opt, OutS);
                end;
            14:
                begin
                    OutS.WriteText('t');
                    OutS.WriteText('u');
                end;
            15:
                OutS.WriteText();
            16:
                OutS.Write('t');
            17:
                Json.WriteTo(OutS);
            19:
                begin
                    Note := ' read ' + BlobBytes(TempBlob);
                    OutS.WriteText('t');
                end;
            20:
                Clear(OutS);
            21:
                begin
                    TempBlob.CreateInStream(InS);
                    CopyStream(OutS, InS);
                end;
            30 .. 39:
                begin
                    TempBlob.CreateOutStream(Again);
                    case Step of
                        30:
                            FirstWrite(Kind, Again);
                        31:
                            Doc.WriteTo(Opt, Again);
                        32:
                            Doc.WriteTo(Again);
                        33:
                            XmlElement.Create('b').WriteTo(Again);
                        34:
                            begin
                                OtherBlob.CreateInStream(InS);
                                CopyStream(Again, InS);
                            end;
                        35:
                            begin
                                TempBlob.CreateInStream(InS);
                                CopyStream(Again, InS);
                            end;
                        36:
                            begin
                                TempBlob.CreateInStream(InS);
                                InS.ReadText(Part, 5);
                                Note := ' read ' + Helper.Esc(Part);
                                CopyStream(Again, InS);
                            end;
                        37:
                            Json.WriteTo(Again);
                        38:
                            Again.Write('t');
                        39:
                            Again.WriteText();
                    end;
                end;
        end;
    end;

    // The bytes of the Blob: printable ASCII as is, every other byte as \xHH.
    local procedure BlobBytes(var TempBlob: Codeunit "Temp Blob"): Text
    var
        InS: InStream;
        B: Byte;
        Code: Integer;
        Hex: Text;
        C: Text[1];
        Result: Text;
    begin
        Hex := '0123456789ABCDEF';
        TempBlob.CreateInStream(InS);
        while not InS.EOS() do begin
            InS.Read(B);
            Code := B;
            if (Code < 32) or (Code > 126) then
                Result += '\x' + CopyStr(Hex, (Code div 16) + 1, 1) + CopyStr(Hex, (Code mod 16) + 1, 1)
            else begin
                C[1] := Code;
                Result += C;
            end;
        end;
        exit(Result);
    end;
}

