// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlelement/xmlelement-hasattributes-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); System Application codeunits "Temp Blob" and "Data Compression"; own object
//   codeunit 82936 "LT UHC Unset Handle Calls"
// Probe: five calls on a value that was never set, which the files that pin their neighbors do not cover (AL Runner issues 7760
// and 8486). Writes nothing.
//   - XmlElement.HasAttributes() on an unassigned XmlElement (datatypes/xmlelement/data-type/UhUnassignedXmlElement.al pins Attributes().Count(), not
//     HasAttributes).
//   - FieldRef.Class() on a FieldRef that no RecordRef.Field call filled (types/PSUnassignedFieldRef.al pins Name, Number,
//     Value, Type, Length, Record).
//   - InStream.Read(Byte) on an InStream never created, used and as a statement (streams/instream-outstream/
//     StreamUncreatedUse.al pins Read(Text)).
//   - Data Compression AddEntry from an InStream never created, after CreateZipArchive; control: a created, empty InStream.
//   - XmlAttributeCollection.Get(Name, Attr) on a collection never assigned, its result used in an if (AL Runner issue 8486
//     item 2; datatypes/xmlelement/data-type/UhUnassignedXmlElement.al pins Attributes() of an unassigned element, not a method of an unassigned
//     collection).
// Facts: every expectation below was measured by this pull request's CI on 27.5, 28.5 and 29.0, the same on all three.
// BC versions: 27, 28, 29 by CI
codeunit 82936 "LT UHC Unset Handle Calls"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Res: Text;

    local procedure Outcome(Ok: Boolean): Text
    begin
        if Ok then
            exit('ok:' + Res);
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryHasAttributes()
    var
        E: XmlElement;
    begin
        Res := Format(E.HasAttributes());
    end;

    [TryFunction]
    local procedure TryClass()
    var
        FR: FieldRef;
    begin
        Res := Format(FR.Class());
    end;

    [TryFunction]
    local procedure TryReadByteUsed()
    var
        S: InStream;
        B: Byte;
        N: Integer;
    begin
        N := S.Read(B);
        Res := Format(N);
    end;

    [TryFunction]
    local procedure TryReadByteStatement()
    var
        S: InStream;
        B: Byte;
    begin
        S.Read(B);
        Res := Format(B);
    end;

    [TryFunction]
    local procedure TryAddEntry(Created: Boolean)
    var
        DataCompression: Codeunit "Data Compression";
        TempBlob: Codeunit "Temp Blob";
        S: InStream;
    begin
        if Created then
            TempBlob.CreateInStream(S);
        DataCompression.CreateZipArchive();
        DataCompression.AddEntry(S, 'a.txt');
        Res := 'added';
    end;

    [TryFunction]
    local procedure TryAttrCollectionGet()
    var
        Attrs: XmlAttributeCollection;
        A: XmlAttribute;
    begin
        if Attrs.Get('kind', A) then
            Res := 'found'
        else
            Res := 'not found';
    end;

    [Test]
    procedure Unassigned_XmlAttributeCollection_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('get', Outcome(TryAttrCollectionGet()));
        Observer.Expect('get', 'error:Microsoft.Dynamics.Nav.Runtime.NavXmlAttributeCollection variable not initialized.|NotInitialized');
        Observer.Verify();
    end;

    [Test]
    procedure Unassigned_XmlElement_HasAttributes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('hasattributes', Outcome(TryHasAttributes()));
        Observer.Expect('hasattributes', 'error:Microsoft.Dynamics.Nav.Runtime.NavXmlElement variable not initialized.|NotInitialized');
        Observer.Verify();
    end;

    [Test]
    procedure Unassigned_FieldRef_Class()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('class', Outcome(TryClass()));
        Observer.Expect('class', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Verify();
    end;

    [Test]
    procedure Uncreated_InStream_ReadByte()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('read_used', Outcome(TryReadByteUsed()));
        ClearLastError();
        Observer.Observe('read_statement', Outcome(TryReadByteStatement()));
        Observer.Expect('read_used', 'error:Microsoft.Dynamics.Nav.Runtime.NavInStream variable not initialized.|NotInitialized');
        Observer.Expect('read_statement', 'error:Microsoft.Dynamics.Nav.Runtime.NavInStream variable not initialized.|NotInitialized');
        Observer.Verify();
    end;

    [Test]
    procedure Uncreated_InStream_DataCompressionAddEntry()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('addentry_uncreated', Outcome(TryAddEntry(false)));
        ClearLastError();
        Res := '';
        Observer.Observe('addentry_created', Outcome(TryAddEntry(true)));
        Observer.Expect('addentry_uncreated', 'error:Microsoft.Dynamics.Nav.Runtime.NavInStream variable not initialized.|NotInitialized');
        Observer.Expect('addentry_created', 'ok:added');
        Observer.Verify();
    end;
}
