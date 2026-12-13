// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-readfrom-instream-xmldocument-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-readfrom-instream-xmlreadoptions-xmldocument-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects 75750-75751.
// Probe (al-runner issue 10094): XmlDocument.ReadFrom of an InStream that was never opened: no CreateInStream and no assignment.
//   XmlDocReadWrite.al measures the empty stream of a Temp Blob (ReadFrom_InStream_Empty, :393-406: ReadFrom returns No and
//   GetLastErrorText is 'Root element is missing.' at line 0 and position 0); an InStream that was never opened is not measured.
//   Cells, one test each:
//   - the untouched InStream, the return-value form, without and with XmlReadOptions: the result, the document's child-node count
//     and GetLastErrorText (cleared before the call);
//   - the statement form, without and with XmlReadOptions, inside a TryFunction: 'returned' or 'raised <code>/<text>', and the
//     document's child-node count;
//   - neighbors: the InStream of an empty Blob field (CreateInStream on a record's Blob that holds nothing), and an InStream
//     assigned from an untouched one, both in the return-value form.
//   Values measured by the corpus CI of the observe round (27.5, 28.5 and 29.0, the same on all three) and asserted here.
//   Neighbors (EOS/Position of the never-opened stream, a pre-filled document, asserterror, other stream states): XmlReadFromStreamStates.al.
// BC versions: 27, 28, 29 by CI

// local object: a record with a Blob field that holds nothing, for the empty-Blob neighbor.
table 75750 "XML ReadUntouched Row"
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

codeunit 75751 "XML ReadUntouched Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ReadFrom_UntouchedInStream_ReturnForm()
    var
        Observer: Codeunit "Probe Observer";
        InS: InStream;
        Doc: XmlDocument;
    begin
        ClearLastError();
        Observer.Observe('ok', Format(XmlDocument.ReadFrom(InS, Doc)));
        Observer.Observe('nodes', Format(Doc.GetChildNodes().Count()));
        Observer.Observe('last_error', GetLastErrorText());
        Observer.Expect('ok', 'No');
        Observer.Expect('nodes', '0');
        Observer.Expect('last_error', 'Microsoft.Dynamics.Nav.Runtime.NavInStream variable not initialized.');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_UntouchedInStream_Options_ReturnForm()
    var
        Observer: Codeunit "Probe Observer";
        InS: InStream;
        Options: XmlReadOptions;
        Doc: XmlDocument;
    begin
        ClearLastError();
        Observer.Observe('ok', Format(XmlDocument.ReadFrom(InS, Options, Doc)));
        Observer.Observe('nodes', Format(Doc.GetChildNodes().Count()));
        Observer.Observe('last_error', GetLastErrorText());
        Observer.Expect('ok', 'No');
        Observer.Expect('nodes', '0');
        Observer.Expect('last_error', 'Microsoft.Dynamics.Nav.Runtime.NavInStream variable not initialized.');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_UntouchedInStream_StatementForm()
    var
        Observer: Codeunit "Probe Observer";
        InS: InStream;
        Doc: XmlDocument;
    begin
        ClearLastError();
        if TryStatement(InS, Doc) then
            Observer.Observe('statement', 'returned')
        else
            Observer.Observe('statement', 'raised ' + GetLastErrorCode() + '/' + GetLastErrorText());
        Observer.Observe('nodes', Format(Doc.GetChildNodes().Count()));
        Observer.Expect('statement', 'raised NotInitialized/Microsoft.Dynamics.Nav.Runtime.NavInStream variable not initialized.');
        Observer.Expect('nodes', '0');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_UntouchedInStream_Options_StatementForm()
    var
        Observer: Codeunit "Probe Observer";
        InS: InStream;
        Doc: XmlDocument;
    begin
        ClearLastError();
        if TryStatementOptions(InS, Doc) then
            Observer.Observe('statement', 'returned')
        else
            Observer.Observe('statement', 'raised ' + GetLastErrorCode() + '/' + GetLastErrorText());
        Observer.Observe('nodes', Format(Doc.GetChildNodes().Count()));
        Observer.Expect('statement', 'raised NotInitialized/Microsoft.Dynamics.Nav.Runtime.NavInStream variable not initialized.');
        Observer.Expect('nodes', '0');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_EmptyBlobInStream_ReturnForm()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XML ReadUntouched Row";
        InS: InStream;
        Doc: XmlDocument;
    begin
        Row.Data.CreateInStream(InS);
        ClearLastError();
        Observer.Observe('ok', Format(XmlDocument.ReadFrom(InS, Doc)));
        Observer.Observe('nodes', Format(Doc.GetChildNodes().Count()));
        Observer.Observe('last_error', GetLastErrorText());
        Observer.Expect('ok', 'No');
        Observer.Expect('nodes', '0');
        Observer.Expect('last_error', 'The following exception was encountered when processing XML data: ''Root element is missing.'' at line 0 and position 0.');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_InStreamAssignedFromUntouched_ReturnForm()
    var
        Observer: Codeunit "Probe Observer";
        Untouched: InStream;
        InS: InStream;
        Doc: XmlDocument;
    begin
        InS := Untouched;
        ClearLastError();
        Observer.Observe('ok', Format(XmlDocument.ReadFrom(InS, Doc)));
        Observer.Observe('nodes', Format(Doc.GetChildNodes().Count()));
        Observer.Observe('last_error', GetLastErrorText());
        Observer.Expect('ok', 'No');
        Observer.Expect('nodes', '0');
        Observer.Expect('last_error', 'Microsoft.Dynamics.Nav.Runtime.NavInStream variable not initialized.');
        Observer.Verify();
    end;

    // The statement form: the result of ReadFrom is not used.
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
        XmlDocument.ReadFrom(InS, Options, Doc);
    end;
}
