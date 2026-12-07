// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-readfrom-instream-xmldocument-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-readfrom-instream-xmlreadoptions-xmldocument-method
// Scope: in-scope
// Fixtures used: codeunit 69160 "Probe Observer"; own table 77580 "XML StreamState Row".
// Probe (al-runner issues 10094, 10084), written against BC 29.0, 28.5 and 27.5 (same values on all three):
//   XmlDocument.ReadFrom(InStream) in four forms (return value, return value with XmlReadOptions, statement in a TryFunction,
//   statement with options in a TryFunction) over InStreams in different states: never opened, opened on an empty Temp Blob,
//   from a Blob field with no value, read to the end by ReadText, partly read (1 byte into '<r>a</r>', 2 bytes before it, one
//   line before it), after a first successful ReadFrom, assigned from an opened or a never-opened InStream, unread.
//   Each cell records the result, the error text and code, the document (also when it held '<old/>' before), and EOS, Position,
//   Length and the text left in the stream before (without the text left) and after the call.
//   Facts: ReadFrom parses from the current position and leaves Position and EOS as they were; a failed ReadFrom keeps the old
//   document. A never-opened InStream gives NotInitialized for ReadFrom and for EOS, Position and Length. Cells of corpus
//   XmlReadFromUntouchedInStream.al (SShadowS) are not repeated here except as part of a wider form matrix.
// BC versions: 27, 28, 29
// local object: a record with a Blob field, so a stream can come from a Blob that holds no value.
table 77580 "XML StreamState Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Data; Blob) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 77581 "XML ReadFrom States"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    // State: 1 never opened, 2 opened and empty (Temp Blob with nothing written), 3 a Blob field with no value, 4 read to the end with
    // ReadText, 5 one byte of '<r>a</r>' read, 6 two bytes of 'xy<r>a</r>' read, 7 one line 'ab' of 'ab' CR LF '<r>a</r>' read with
    // ReadText, 8 '<r>a</r>' already read by a first ReadFrom, 9 assigned from a stream opened over '<r>a</r>', 10 '<r>a</r>' unread,
    // 11 assigned from a never-opened stream.
    // Form: 1 ReadFrom(InS, Doc) as a value, 2 ReadFrom(InS, Options, Doc) as a value, 3 ReadFrom(InS, Doc) as a statement in a TryFunction,
    // 4 ReadFrom(InS, Options, Doc) as a statement in a TryFunction.
    local procedure Cell(Name: Text; State: Integer; Form: Integer; Prefill: Boolean)
    var
        TempBlob: Codeunit "Temp Blob";
        Row: Record "XML StreamState Row";
        Source: InStream;
        InS: InStream;
        OutS: OutStream;
        Doc: XmlDocument;
        First: XmlDocument;
        Options: XmlReadOptions;
        T: Text;
        B: Byte;
        Ok: Boolean;
    begin
        case State of
            2:
                TempBlob.CreateInStream(InS);
            3:
                Row.Data.CreateInStream(InS);
            4, 5, 8, 9, 10:
                begin
                    TempBlob.CreateOutStream(OutS);
                    OutS.WriteText('<r>a</r>');
                    if State = 9 then begin
                        TempBlob.CreateInStream(Source);
                        InS := Source;
                    end else
                        TempBlob.CreateInStream(InS);
                    case State of
                        4:
                            InS.ReadText(T);
                        5:
                            InS.Read(B);
                        8:
                            Observer.Observe(Name + ' first', Format(XmlDocument.ReadFrom(InS, First)));
                    end;
                end;
            6:
                begin
                    TempBlob.CreateOutStream(OutS);
                    OutS.WriteText('xy<r>a</r>');
                    TempBlob.CreateInStream(InS);
                    InS.Read(B);
                    InS.Read(B);
                end;
            7:
                begin
                    TempBlob.CreateOutStream(OutS);
                    OutS.WriteText('ab');
                    OutS.WriteText();
                    OutS.WriteText('<r>a</r>');
                    TempBlob.CreateInStream(InS);
                    InS.ReadText(T);
                end;
            11:
                InS := Source;
        end;
        if State in [4, 5, 6, 7, 8, 9, 10] then
            Info(Name + ' before', InS, false);
        if Prefill then
            XmlDocument.ReadFrom('<old/>', Doc);
        Options.PreserveWhitespace := true;
        ClearLastError();
        case Form of
            1:
                Ok := XmlDocument.ReadFrom(InS, Doc);
            2:
                Ok := XmlDocument.ReadFrom(InS, Options, Doc);
            3:
                Ok := TryStatement(InS, Doc);
            4:
                Ok := TryStatementOptions(InS, Doc);
        end;
        Observer.Observe(Name + ' ok', Format(Ok));
        if not Ok then
            Observer.ObserveError(Name);
        Observer.Observe(Name + ' doc', DocText(Doc));
        Info(Name + ' after', InS, true);
        if State = 9 then
            Info(Name + ' source after', Source, true);
    end;

    local procedure DocText(Doc: XmlDocument): Text
    var
        Root: XmlElement;
        S: Text;
    begin
        S := 'nodes=' + Format(Doc.GetChildNodes().Count());
        if Doc.GetRoot(Root) then
            S += ' root=' + Root.Name() + ':' + Root.InnerText();
        exit(S);
    end;

    // EOS, Position, Length and (WithRest) the text left in the stream; a member that raises is shown as raised <code>.
    // The 'before' reading leaves out the rest: reading it would move the stream to its end before ReadFrom.
    local procedure Info(Name: Text; var InS: InStream; WithRest: Boolean)
    var
        S: Text;
        V: Text;
    begin
        ClearLastError();
        if TryEos(InS, V) then S := 'eos=' + V else S := 'eos raised ' + GetLastErrorCode();
        ClearLastError();
        if TryPosition(InS, V) then S += ' pos=' + V else S += ' pos raised ' + GetLastErrorCode();
        ClearLastError();
        if TryLength(InS, V) then S += ' len=' + V else S += ' len raised ' + GetLastErrorCode();
        ClearLastError();
        if WithRest then
            if TryRest(InS, V) then S += ' rest=[' + V + ']' else S += ' rest raised ' + GetLastErrorCode();
        ClearLastError();
        Observer.Observe(Name, S);
    end;

    [TryFunction]
    local procedure TryEos(var InS: InStream; var V: Text)
    begin
        V := Format(InS.EOS());
    end;

    [TryFunction]
    local procedure TryPosition(var InS: InStream; var V: Text)
    begin
        V := Format(InS.Position());
    end;

    [TryFunction]
    local procedure TryLength(var InS: InStream; var V: Text)
    begin
        V := Format(InS.Length());
    end;

    [TryFunction]
    local procedure TryRest(var InS: InStream; var V: Text)
    var
        Line: Text;
    begin
        V := '';
        while not InS.EOS() do begin
            InS.ReadText(Line);
            V += Line + '/';
        end;
    end;

    [TryFunction]
    local procedure TryStatement(var InS: InStream; var Doc: XmlDocument)
    begin
        XmlDocument.ReadFrom(InS, Doc);
    end;

    [TryFunction]
    local procedure TryStatementOptions(var InS: InStream; var Doc: XmlDocument)
    var
        Options: XmlReadOptions;
    begin
        Options.PreserveWhitespace := true;
        XmlDocument.ReadFrom(InS, Options, Doc);
    end;

    [Test]
    procedure NeverOpened_Info()
    var
        InS: InStream;
    begin
        Info('never', InS, true);
        Observer.Expect('never', 'eos raised NotInitialized pos raised NotInitialized len raised NotInitialized rest raised NotInitialized');
        Observer.Verify();
    end;

    [Test]
    procedure NeverOpened_PrefilledDoc()
    begin
        Cell('value', 1, 1, true);
        Cell('options', 1, 2, true);
        Cell('statement', 1, 3, true);
        Observer.Expect('value ok', 'No');
        Observer.Expect('value|text', 'Microsoft.Dynamics.Nav.Runtime.NavInStream variable not initialized.');
        Observer.Expect('value|code', 'NotInitialized');
        Observer.Expect('value doc', 'nodes=1 root=old:');
        Observer.Expect('value after', 'eos raised NotInitialized pos raised NotInitialized len raised NotInitialized rest raised NotInitialized');
        Observer.Expect('options ok', 'No');
        Observer.Expect('options|text', 'Microsoft.Dynamics.Nav.Runtime.NavInStream variable not initialized.');
        Observer.Expect('options|code', 'NotInitialized');
        Observer.Expect('options doc', 'nodes=1 root=old:');
        Observer.Expect('options after', 'eos raised NotInitialized pos raised NotInitialized len raised NotInitialized rest raised NotInitialized');
        Observer.Expect('statement ok', 'No');
        Observer.Expect('statement|text', 'Microsoft.Dynamics.Nav.Runtime.NavInStream variable not initialized.');
        Observer.Expect('statement|code', 'NotInitialized');
        Observer.Expect('statement doc', 'nodes=1 root=old:');
        Observer.Expect('statement after', 'eos raised NotInitialized pos raised NotInitialized len raised NotInitialized rest raised NotInitialized');
        Observer.Verify();
    end;

    [Test]
    procedure NeverOpened_AssertError()
    var
        InS: InStream;
        Options: XmlReadOptions;
        Doc: XmlDocument;
    begin
        asserterror XmlDocument.ReadFrom(InS, Doc);
        Observer.ObserveError('plain');
        asserterror XmlDocument.ReadFrom(InS, Options, Doc);
        Observer.ObserveError('options');
        Observer.Expect('plain|text', 'Microsoft.Dynamics.Nav.Runtime.NavInStream variable not initialized.');
        Observer.Expect('plain|code', 'NotInitialized');
        Observer.Expect('options|text', 'Microsoft.Dynamics.Nav.Runtime.NavInStream variable not initialized.');
        Observer.Expect('options|code', 'NotInitialized');
        Observer.Verify();
    end;

    [Test]
    procedure OpenedEmpty_Values()
    begin
        Cell('value', 2, 1, false);
        Cell('options', 2, 2, false);
        Observer.Expect('value ok', 'No');
        Observer.Expect('value|text', 'The following exception was encountered when processing XML data: ''Root element is missing.'' at line 0 and position 0.');
        Observer.Expect('value|code', 'Xml:Xml');
        Observer.Expect('value doc', 'nodes=0');
        Observer.Expect('value after', 'eos=Yes pos=1 len=0 rest=[]');
        Observer.Expect('options ok', 'No');
        Observer.Expect('options|text', 'The following exception was encountered when processing XML data: ''Root element is missing.'' at line 0 and position 0.');
        Observer.Expect('options|code', 'Xml:Xml');
        Observer.Expect('options doc', 'nodes=0');
        Observer.Expect('options after', 'eos=Yes pos=1 len=0 rest=[]');
        Observer.Verify();
    end;

    [Test]
    procedure OpenedEmpty_Statements()
    begin
        Cell('statement', 2, 3, false);
        Cell('options', 2, 4, false);
        Observer.Expect('statement ok', 'No');
        Observer.Expect('statement|text', 'The following exception was encountered when processing XML data: ''Root element is missing.'' at line 0 and position 0.');
        Observer.Expect('statement|code', 'Xml:Xml');
        Observer.Expect('statement doc', 'nodes=0');
        Observer.Expect('statement after', 'eos=Yes pos=1 len=0 rest=[]');
        Observer.Expect('options ok', 'No');
        Observer.Expect('options|text', 'The following exception was encountered when processing XML data: ''Root element is missing.'' at line 0 and position 0.');
        Observer.Expect('options|code', 'Xml:Xml');
        Observer.Expect('options doc', 'nodes=0');
        Observer.Expect('options after', 'eos=Yes pos=1 len=0 rest=[]');
        Observer.Verify();
    end;

    [Test]
    procedure OpenedEmpty_PrefilledDoc()
    begin
        Cell('value', 2, 1, true);
        Cell('statement', 2, 3, true);
        Observer.Expect('value ok', 'No');
        Observer.Expect('value|text', 'The following exception was encountered when processing XML data: ''Root element is missing.'' at line 0 and position 0.');
        Observer.Expect('value|code', 'Xml:Xml');
        Observer.Expect('value doc', 'nodes=1 root=old:');
        Observer.Expect('value after', 'eos=Yes pos=1 len=0 rest=[]');
        Observer.Expect('statement ok', 'No');
        Observer.Expect('statement|text', 'The following exception was encountered when processing XML data: ''Root element is missing.'' at line 0 and position 0.');
        Observer.Expect('statement|code', 'Xml:Xml');
        Observer.Expect('statement doc', 'nodes=1 root=old:');
        Observer.Expect('statement after', 'eos=Yes pos=1 len=0 rest=[]');
        Observer.Verify();
    end;

    [Test]
    procedure BlobNoValue_Values()
    begin
        Cell('value', 3, 1, false);
        Cell('options', 3, 2, false);
        Observer.Expect('value ok', 'No');
        Observer.Expect('value|text', 'The following exception was encountered when processing XML data: ''Root element is missing.'' at line 0 and position 0.');
        Observer.Expect('value|code', 'Xml:Xml');
        Observer.Expect('value doc', 'nodes=0');
        Observer.Expect('value after', 'eos=Yes pos=1 len=0 rest=[]');
        Observer.Expect('options ok', 'No');
        Observer.Expect('options|text', 'The following exception was encountered when processing XML data: ''Root element is missing.'' at line 0 and position 0.');
        Observer.Expect('options|code', 'Xml:Xml');
        Observer.Expect('options doc', 'nodes=0');
        Observer.Expect('options after', 'eos=Yes pos=1 len=0 rest=[]');
        Observer.Verify();
    end;

    [Test]
    procedure BlobNoValue_Statements()
    begin
        Cell('statement', 3, 3, false);
        Cell('options', 3, 4, false);
        Observer.Expect('statement ok', 'No');
        Observer.Expect('statement|text', 'The following exception was encountered when processing XML data: ''Root element is missing.'' at line 0 and position 0.');
        Observer.Expect('statement|code', 'Xml:Xml');
        Observer.Expect('statement doc', 'nodes=0');
        Observer.Expect('statement after', 'eos=Yes pos=1 len=0 rest=[]');
        Observer.Expect('options ok', 'No');
        Observer.Expect('options|text', 'The following exception was encountered when processing XML data: ''Root element is missing.'' at line 0 and position 0.');
        Observer.Expect('options|code', 'Xml:Xml');
        Observer.Expect('options doc', 'nodes=0');
        Observer.Expect('options after', 'eos=Yes pos=1 len=0 rest=[]');
        Observer.Verify();
    end;

    [Test]
    procedure ReadToEnd_Values()
    begin
        Cell('value', 4, 1, false);
        Cell('options', 4, 2, false);
        Observer.Expect('value before', 'eos=Yes pos=9 len=8');
        Observer.Expect('value ok', 'No');
        Observer.Expect('value|text', 'The following exception was encountered when processing XML data: ''Root element is missing.'' at line 0 and position 0.');
        Observer.Expect('value|code', 'Xml:Xml');
        Observer.Expect('value doc', 'nodes=0');
        Observer.Expect('value after', 'eos=Yes pos=9 len=8 rest=[]');
        Observer.Expect('options before', 'eos=Yes pos=9 len=8');
        Observer.Expect('options ok', 'No');
        Observer.Expect('options|text', 'The following exception was encountered when processing XML data: ''Root element is missing.'' at line 0 and position 0.');
        Observer.Expect('options|code', 'Xml:Xml');
        Observer.Expect('options doc', 'nodes=0');
        Observer.Expect('options after', 'eos=Yes pos=9 len=8 rest=[]');
        Observer.Verify();
    end;

    [Test]
    procedure ReadToEnd_Statements()
    begin
        Cell('statement', 4, 3, false);
        Cell('options', 4, 4, false);
        Observer.Expect('statement before', 'eos=Yes pos=9 len=8');
        Observer.Expect('statement ok', 'No');
        Observer.Expect('statement|text', 'The following exception was encountered when processing XML data: ''Root element is missing.'' at line 0 and position 0.');
        Observer.Expect('statement|code', 'Xml:Xml');
        Observer.Expect('statement doc', 'nodes=0');
        Observer.Expect('statement after', 'eos=Yes pos=9 len=8 rest=[]');
        Observer.Expect('options before', 'eos=Yes pos=9 len=8');
        Observer.Expect('options ok', 'No');
        Observer.Expect('options|text', 'The following exception was encountered when processing XML data: ''Root element is missing.'' at line 0 and position 0.');
        Observer.Expect('options|code', 'Xml:Xml');
        Observer.Expect('options doc', 'nodes=0');
        Observer.Expect('options after', 'eos=Yes pos=9 len=8 rest=[]');
        Observer.Verify();
    end;

    [Test]
    procedure ReadToEnd_PrefilledDoc()
    begin
        Cell('value', 4, 1, true);
        Cell('statement', 4, 3, true);
        Observer.Expect('value before', 'eos=Yes pos=9 len=8');
        Observer.Expect('value ok', 'No');
        Observer.Expect('value|text', 'The following exception was encountered when processing XML data: ''Root element is missing.'' at line 0 and position 0.');
        Observer.Expect('value|code', 'Xml:Xml');
        Observer.Expect('value doc', 'nodes=1 root=old:');
        Observer.Expect('value after', 'eos=Yes pos=9 len=8 rest=[]');
        Observer.Expect('statement before', 'eos=Yes pos=9 len=8');
        Observer.Expect('statement ok', 'No');
        Observer.Expect('statement|text', 'The following exception was encountered when processing XML data: ''Root element is missing.'' at line 0 and position 0.');
        Observer.Expect('statement|code', 'Xml:Xml');
        Observer.Expect('statement doc', 'nodes=1 root=old:');
        Observer.Expect('statement after', 'eos=Yes pos=9 len=8 rest=[]');
        Observer.Verify();
    end;

    [Test]
    procedure PartlyReadIntoXml_Values()
    begin
        Cell('value', 5, 1, false);
        Cell('options', 5, 2, false);
        Observer.Expect('value before', 'eos=No pos=2 len=8');
        Observer.Expect('value ok', 'No');
        Observer.Expect('value|text', 'The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1.');
        Observer.Expect('value|code', 'Xml:Xml');
        Observer.Expect('value doc', 'nodes=0');
        Observer.Expect('value after', 'eos=No pos=2 len=8 rest=[r>a</r>/]');
        Observer.Expect('options before', 'eos=No pos=2 len=8');
        Observer.Expect('options ok', 'No');
        Observer.Expect('options|text', 'The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1.');
        Observer.Expect('options|code', 'Xml:Xml');
        Observer.Expect('options doc', 'nodes=0');
        Observer.Expect('options after', 'eos=No pos=2 len=8 rest=[r>a</r>/]');
        Observer.Verify();
    end;

    [Test]
    procedure PartlyReadIntoXml_Statements()
    begin
        Cell('statement', 5, 3, false);
        Cell('options', 5, 4, false);
        Observer.Expect('statement before', 'eos=No pos=2 len=8');
        Observer.Expect('statement ok', 'No');
        Observer.Expect('statement|text', 'The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1.');
        Observer.Expect('statement|code', 'Xml:Xml');
        Observer.Expect('statement doc', 'nodes=0');
        Observer.Expect('statement after', 'eos=No pos=2 len=8 rest=[r>a</r>/]');
        Observer.Expect('options before', 'eos=No pos=2 len=8');
        Observer.Expect('options ok', 'No');
        Observer.Expect('options|text', 'The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1.');
        Observer.Expect('options|code', 'Xml:Xml');
        Observer.Expect('options doc', 'nodes=0');
        Observer.Expect('options after', 'eos=No pos=2 len=8 rest=[r>a</r>/]');
        Observer.Verify();
    end;

    [Test]
    procedure PartlyReadBeforeXml_Values()
    begin
        Cell('value', 6, 1, false);
        Cell('options', 6, 2, false);
        Observer.Expect('value before', 'eos=No pos=3 len=10');
        Observer.Expect('value ok', 'Yes');
        Observer.Expect('value doc', 'nodes=1 root=r:a');
        Observer.Expect('value after', 'eos=No pos=3 len=10 rest=[<r>a</r>/]');
        Observer.Expect('options before', 'eos=No pos=3 len=10');
        Observer.Expect('options ok', 'Yes');
        Observer.Expect('options doc', 'nodes=1 root=r:a');
        Observer.Expect('options after', 'eos=No pos=3 len=10 rest=[<r>a</r>/]');
        Observer.Verify();
    end;

    [Test]
    procedure PartlyReadBeforeXml_Statements()
    begin
        Cell('statement', 6, 3, false);
        Cell('options', 6, 4, false);
        Observer.Expect('statement before', 'eos=No pos=3 len=10');
        Observer.Expect('statement ok', 'Yes');
        Observer.Expect('statement doc', 'nodes=1 root=r:a');
        Observer.Expect('statement after', 'eos=No pos=3 len=10 rest=[<r>a</r>/]');
        Observer.Expect('options before', 'eos=No pos=3 len=10');
        Observer.Expect('options ok', 'Yes');
        Observer.Expect('options doc', 'nodes=1 root=r:a');
        Observer.Expect('options after', 'eos=No pos=3 len=10 rest=[<r>a</r>/]');
        Observer.Verify();
    end;

    [Test]
    procedure PartlyReadByLine_Values()
    begin
        Cell('value', 7, 1, false);
        Cell('options', 7, 2, false);
        Observer.Expect('value before', 'eos=No pos=5 len=12');
        Observer.Expect('value ok', 'Yes');
        Observer.Expect('value doc', 'nodes=1 root=r:a');
        Observer.Expect('value after', 'eos=No pos=5 len=12 rest=[<r>a</r>/]');
        Observer.Expect('options before', 'eos=No pos=5 len=12');
        Observer.Expect('options ok', 'Yes');
        Observer.Expect('options doc', 'nodes=1 root=r:a');
        Observer.Expect('options after', 'eos=No pos=5 len=12 rest=[<r>a</r>/]');
        Observer.Verify();
    end;

    [Test]
    procedure PartlyReadByLine_Statements()
    begin
        Cell('statement', 7, 3, false);
        Cell('options', 7, 4, false);
        Observer.Expect('statement before', 'eos=No pos=5 len=12');
        Observer.Expect('statement ok', 'Yes');
        Observer.Expect('statement doc', 'nodes=1 root=r:a');
        Observer.Expect('statement after', 'eos=No pos=5 len=12 rest=[<r>a</r>/]');
        Observer.Expect('options before', 'eos=No pos=5 len=12');
        Observer.Expect('options ok', 'Yes');
        Observer.Expect('options doc', 'nodes=1 root=r:a');
        Observer.Expect('options after', 'eos=No pos=5 len=12 rest=[<r>a</r>/]');
        Observer.Verify();
    end;

    [Test]
    procedure AfterReadFrom_Values()
    begin
        Cell('value', 8, 1, false);
        Cell('options', 8, 2, false);
        Observer.Expect('value first', 'Yes');
        Observer.Expect('value before', 'eos=No pos=1 len=8');
        Observer.Expect('value ok', 'Yes');
        Observer.Expect('value doc', 'nodes=1 root=r:a');
        Observer.Expect('value after', 'eos=No pos=1 len=8 rest=[<r>a</r>/]');
        Observer.Expect('options first', 'Yes');
        Observer.Expect('options before', 'eos=No pos=1 len=8');
        Observer.Expect('options ok', 'Yes');
        Observer.Expect('options doc', 'nodes=1 root=r:a');
        Observer.Expect('options after', 'eos=No pos=1 len=8 rest=[<r>a</r>/]');
        Observer.Verify();
    end;

    [Test]
    procedure AfterReadFrom_Statements()
    begin
        Cell('statement', 8, 3, false);
        Cell('options', 8, 4, false);
        Observer.Expect('statement first', 'Yes');
        Observer.Expect('statement before', 'eos=No pos=1 len=8');
        Observer.Expect('statement ok', 'Yes');
        Observer.Expect('statement doc', 'nodes=1 root=r:a');
        Observer.Expect('statement after', 'eos=No pos=1 len=8 rest=[<r>a</r>/]');
        Observer.Expect('options first', 'Yes');
        Observer.Expect('options before', 'eos=No pos=1 len=8');
        Observer.Expect('options ok', 'Yes');
        Observer.Expect('options doc', 'nodes=1 root=r:a');
        Observer.Expect('options after', 'eos=No pos=1 len=8 rest=[<r>a</r>/]');
        Observer.Verify();
    end;

    [Test]
    procedure AssignedFromOpened_Values()
    begin
        Cell('value', 9, 1, false);
        Cell('options', 9, 2, false);
        Observer.Expect('value before', 'eos=No pos=1 len=8');
        Observer.Expect('value ok', 'Yes');
        Observer.Expect('value doc', 'nodes=1 root=r:a');
        Observer.Expect('value after', 'eos=No pos=1 len=8 rest=[<r>a</r>/]');
        Observer.Expect('value source after', 'eos=Yes pos=9 len=8 rest=[]');
        Observer.Expect('options before', 'eos=No pos=1 len=8');
        Observer.Expect('options ok', 'Yes');
        Observer.Expect('options doc', 'nodes=1 root=r:a');
        Observer.Expect('options after', 'eos=No pos=1 len=8 rest=[<r>a</r>/]');
        Observer.Expect('options source after', 'eos=Yes pos=9 len=8 rest=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Unread_Values()
    begin
        Cell('value', 10, 1, false);
        Cell('options', 10, 2, false);
        Observer.Expect('value before', 'eos=No pos=1 len=8');
        Observer.Expect('value ok', 'Yes');
        Observer.Expect('value doc', 'nodes=1 root=r:a');
        Observer.Expect('value after', 'eos=No pos=1 len=8 rest=[<r>a</r>/]');
        Observer.Expect('options before', 'eos=No pos=1 len=8');
        Observer.Expect('options ok', 'Yes');
        Observer.Expect('options doc', 'nodes=1 root=r:a');
        Observer.Expect('options after', 'eos=No pos=1 len=8 rest=[<r>a</r>/]');
        Observer.Verify();
    end;

    [Test]
    procedure Unread_Statements()
    begin
        Cell('statement', 10, 3, false);
        Cell('options', 10, 4, false);
        Observer.Expect('statement before', 'eos=No pos=1 len=8');
        Observer.Expect('statement ok', 'Yes');
        Observer.Expect('statement doc', 'nodes=1 root=r:a');
        Observer.Expect('statement after', 'eos=No pos=1 len=8 rest=[<r>a</r>/]');
        Observer.Expect('options before', 'eos=No pos=1 len=8');
        Observer.Expect('options ok', 'Yes');
        Observer.Expect('options doc', 'nodes=1 root=r:a');
        Observer.Expect('options after', 'eos=No pos=1 len=8 rest=[<r>a</r>/]');
        Observer.Verify();
    end;

    [Test]
    procedure AssignedFromNeverOpened_Forms()
    begin
        Cell('options', 11, 2, false);
        Cell('statement', 11, 3, false);
        Cell('statementoptions', 11, 4, false);
        Observer.Expect('options ok', 'No');
        Observer.Expect('options|text', 'Microsoft.Dynamics.Nav.Runtime.NavInStream variable not initialized.');
        Observer.Expect('options|code', 'NotInitialized');
        Observer.Expect('options doc', 'nodes=0');
        Observer.Expect('options after', 'eos raised NotInitialized pos raised NotInitialized len raised NotInitialized rest raised NotInitialized');
        Observer.Expect('statement ok', 'No');
        Observer.Expect('statement|text', 'Microsoft.Dynamics.Nav.Runtime.NavInStream variable not initialized.');
        Observer.Expect('statement|code', 'NotInitialized');
        Observer.Expect('statement doc', 'nodes=0');
        Observer.Expect('statement after', 'eos raised NotInitialized pos raised NotInitialized len raised NotInitialized rest raised NotInitialized');
        Observer.Expect('statementoptions ok', 'No');
        Observer.Expect('statementoptions|text', 'Microsoft.Dynamics.Nav.Runtime.NavInStream variable not initialized.');
        Observer.Expect('statementoptions|code', 'NotInitialized');
        Observer.Expect('statementoptions doc', 'nodes=0');
        Observer.Expect('statementoptions after', 'eos raised NotInitialized pos raised NotInitialized len raised NotInitialized rest raised NotInitialized');
        Observer.Verify();
    end;
}
