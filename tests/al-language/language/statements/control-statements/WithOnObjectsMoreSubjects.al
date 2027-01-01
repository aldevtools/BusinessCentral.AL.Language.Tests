// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-control-statements
// Scope: in-scope
// Fixtures used: the objects in this file and in WithOnObjectsMoreFixtures.al, Library Assert
// Probe: measured on a BC 28.5 service tier with a standalone app; every literal is what that tier produced.
// Values that depend on the environment are compared with the qualified call instead.
// Facts: "with X do" where X is a further built-in value type, a TestPage field, action, part or filter, a static type
// name, "this.<global>" or "CurrPage.<protected global>". The bare names in the block are members of X.
// Not here: a File or Debugger subject (their members are OnPrem only and this app targets Cloud). The compiler error
// for a private global through CurrPage (AL0161) is not a test case.
// Not measured: other BC versions; SaaS target; most members of each type.
codeunit 86116 "WOBMore"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        LastMsg: Text;
        Title: Text;
        Num: Integer;
        Sub: Codeunit "WOBMoreSub";
        Err: ErrorInfo;
        L: List of [Integer];

    [Test]
    procedure XmlAttributeSubject()
    var
        X: XmlAttribute;
        R: Text;
    begin
        X := XmlAttribute.Create('n', 'v');
        with X do
            R := Name() + '/' + Value();
        Assert.AreEqual('n/v', R, 'T01');
    end;

    [Test]
    procedure XmlAttributeCollectionSubject()
    var
        E: XmlElement;
        X: XmlAttributeCollection;
        R: Text;
    begin
        E := XmlElement.Create('r');
        E.SetAttribute('a', '1');
        X := E.Attributes();
        with X do
            R := Format(Count());
        Assert.AreEqual('1', R, 'T02');
    end;

    [Test]
    procedure XmlCDataSubject()
    var
        X: XmlCData;
        R: Text;
    begin
        X := XmlCData.Create('cd');
        with X do
            R := Value();
        Assert.AreEqual('cd', R, 'T03');
    end;

    [Test]
    procedure XmlCommentSubject()
    var
        X: XmlComment;
        R: Text;
    begin
        X := XmlComment.Create('cm');
        with X do
            R := Value();
        Assert.AreEqual('cm', R, 'T04');
    end;

    [Test]
    procedure XmlDeclarationSubject()
    var
        X: XmlDeclaration;
        R: Text;
    begin
        X := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        with X do
            R := Version() + '/' + Encoding();
        Assert.AreEqual('1.0/utf-8', R, 'T05');
    end;

    [Test]
    procedure XmlDocumentTypeSubject()
    var
        X: XmlDocumentType;
        R: Text;
        N: Text;
    begin
        X := XmlDocumentType.Create('root');
        with X do
            if GetName(N) then
                R := N;
        Assert.AreEqual('root', R, 'T06');
    end;

    [Test]
    procedure XmlNamespaceManagerSubject()
    var
        X: XmlNamespaceManager;
        R: Text;
    begin
        with X do begin
            AddNamespace('p', 'urn:u');
            R := Format(HasNamespace('p'));
        end;
        Assert.AreEqual('Yes', R, 'T07');
    end;

    [Test]
    procedure XmlNameTableSubject()
    var
        X: XmlNameTable;
        R: Text;
        N: Text;
    begin
        with X do begin
            Add('atom');
            if Get('atom', N) then
                R := N;
        end;
        Assert.AreEqual('atom', R, 'T08');
    end;

    [Test]
    procedure XmlNodeListSubject()
    var
        E: XmlElement;
        X: XmlNodeList;
        R: Text;
    begin
        E := XmlElement.Create('r');
        E.Add(XmlElement.Create('c'));
        X := E.GetChildNodes();
        with X do
            R := Format(Count());
        Assert.AreEqual('1', R, 'T09');
    end;

    [Test]
    procedure XmlProcessingInstructionSubject()
    var
        X: XmlProcessingInstruction;
        R: Text;
        N: Text;
    begin
        X := XmlProcessingInstruction.Create('tg', 'dt');
        with X do
            if GetTarget(N) then
                R := N;
        Assert.AreEqual('tg', R, 'T10');
    end;

    [Test]
    procedure XmlTextSubject()
    var
        X: XmlText;
        R: Text;
    begin
        X := XmlText.Create('tx');
        with X do
            R := Value();
        Assert.AreEqual('tx', R, 'T11');
    end;

    [Test]
    procedure ModuleDependencyInfoSubject()
    var
        X: ModuleDependencyInfo;
        R: Text;
    begin
        with X do
            R := '[' + Name() + '][' + Publisher() + ']';
        Assert.AreEqual('[][]', R, 'T12');
    end;

    [Test]
    procedure TestPageFieldSubject()
    var
        P: TestPage "WOBMorePage";
        R: Text;
    begin
        P.OpenEdit();
        with P.Fld do begin
            SetValue('typed');
            R := Value();
        end;
        Assert.AreEqual('typed', R, 'T13');
    end;

    [Test]
    [HandlerFunctions('MoreMessageHandler')]
    procedure TestPageActionSubject()
    var
        P: TestPage "WOBMorePage";
        R: Text;
    begin
        LastMsg := '';
        P.OpenEdit();
        with P.Act do begin
            R := Format(Enabled());
            Invoke();
        end;
        Assert.AreEqual('Yes/act', R + '/' + LastMsg, 'T14');
    end;

    [MessageHandler]
    procedure MoreMessageHandler(M: Text[1024])
    begin
        LastMsg := M;
    end;

    [Test]
    procedure TestPagePartSubject_MemberWinsOverCallerName()
    var
        W: Record "WOBMoreRow";
        P: TestPage "WOBMoreHost";
        R: Text;
    begin
        W.DeleteAll();
        W."No." := 'A';
        W.Insert();
        P.OpenEdit();
        with P.Sub do begin
            First();
            R := "No.".Value();
        end;
        Assert.AreEqual('A', R, 'T15');
    end;

    [Test]
    procedure TestPageFilterSubject()
    var
        P: TestPage "WOBMorePage";
        R: Text;
    begin
        P.OpenEdit();
        with P.Filter do begin
            SetFilter("No.", 'A*');
            R := GetFilter("No.");
        end;
        Assert.AreEqual('A*', R, 'T16');
    end;

    [Test]
    procedure TestHttpResponseMessageSubject()
    var
        X: TestHttpResponseMessage;
        R: Text;
    begin
        with X do begin
            HttpStatusCode := 201;
            R := Format(HttpStatusCode());
        end;
        Assert.AreEqual('201', R, 'T17');
    end;

    [Test]
    procedure TestHttpRequestMessageSubject()
    var
        X: TestHttpRequestMessage;
        R: Text;
    begin
        with X do
            R := '[' + Path() + ']';
        Assert.AreEqual('[]', R, 'T18');
    end;

    [Test]
    procedure WebServiceActionContextSubject()
    var
        X: WebServiceActionContext;
        R: Text;
    begin
        with X do begin
            SetObjectId(50100);
            R := Format(GetObjectId(), 0, 9);
        end;
        Assert.AreEqual('50100', R, 'T19');
    end;

    [Test]
    procedure FileUploadSubject_EmptyVariableRaisesNoError()
    var
        X: FileUpload;
        I: InStream;
        Reached: Boolean;
    begin
        with X do
            CreateInStream(I);
        Reached := true;
        Assert.IsTrue(Reached, 'T20');
    end;

    [Test]
    procedure CodeunitTypeNameSubject()
    begin
        asserterror
            with Codeunit do
                Run(86118);
        Assert.ExpectedError('cu ran');
    end;

    [Test]
    procedure PageTypeNameSubject()
    begin
        asserterror
            with Page do
                Run(86120);
        Assert.ExpectedError('Unhandled UI: Page 86120');
    end;

    [Test]
    procedure ReportTypeNameSubject()
    begin
        asserterror
            with Report do
                Run(86116);
        Assert.ExpectedError('report ran');
    end;

    [Test]
    procedure XmlportTypeNameSubject()
    var
        Qualified: Text;
    begin
        asserterror Xmlport.Run(86116);
        Qualified := GetLastErrorText();
        ClearLastError();
        asserterror
            with Xmlport do
                Run(86116);
        Assert.AreEqual(Qualified, GetLastErrorText(), 'S04');
    end;

    [Test]
    procedure QueryTypeNameSubject()
    var
        Rw: Record "WOBMoreRow";
        O: OutStream;
        R: Text;
    begin
        Rw.B.CreateOutStream(O);
        with Query do
            R := Format(SaveAsCsv(86116, O));
        Assert.AreEqual('Yes', R, 'S05');
    end;

    [Test]
    procedure TaskSchedulerTypeNameSubject()
    var
        R: Text;
    begin
        with TaskScheduler do
            R := Format(CanCreateTask());
        Assert.AreEqual(Format(TaskScheduler.CanCreateTask()), R, 'S07');
    end;

    [Test]
    procedure DialogTypeNameSubject()
    begin
        asserterror
            with Dialog do
                Error('dialog error');
        Assert.ExpectedError('dialog error');
    end;

    [Test]
    procedure TextTypeNameSubject()
    var
        R: Text;
    begin
        with Text do
            R := StrSubstNo('%1', 7);
        Assert.AreEqual('7', R, 'S10');
    end;

    [Test]
    procedure VersionTypeNameSubject()
    var
        V: Version;
    begin
        with Version do
            V := Create('1.2.3.4');
        Assert.AreEqual('1.2.3.4', Format(V), 'S11');
    end;

    [Test]
    procedure XmlElementTypeNameSubject()
    var
        E: XmlElement;
    begin
        with XmlElement do
            E := Create('zz');
        Assert.AreEqual('zz', E.Name(), 'S12');
    end;

    [Test]
    procedure XmlDocumentTypeNameSubject()
    var
        D: XmlDocument;
        R: Text;
    begin
        with XmlDocument do
            R := Format(ReadFrom('<a/>', D));
        Assert.AreEqual('Yes', R, 'S13');
    end;

    [Test]
    procedure ThisTextGlobalSubject()
    var
        R: Text;
    begin
        Title := 'abc';
        with this.Title do
            R := ToUpper();
        Assert.AreEqual('ABC', R, 'H01');
    end;

    [Test]
    procedure ThisTextGlobalSubject_ReassignedInBody()
    var
        R: Text;
    begin
        Title := 'abc';
        with this.Title do begin
            R := ToUpper();
            Title := 'zz';
            R += '/' + ToUpper();
        end;
        Assert.AreEqual('ABC/ZZ', R, 'H02');
    end;

    [Test]
    procedure ThisIntegerGlobalSubject()
    var
        R: Text;
    begin
        Num := 41;
        with this.Num do begin
            R := ToText();
            Num := 42;
            R += '/' + ToText();
        end;
        Assert.AreEqual('41/42', R, 'H03');
    end;

    [Test]
    procedure ThisCodeunitGlobalSubject()
    var
        R: Text;
    begin
        with this.Sub do
            R := Who();
        Assert.AreEqual('sub', R, 'H04');
    end;

    [Test]
    procedure ThisErrorInfoGlobalSubject()
    begin
        with this.Err do
            Message := 'set';
        Assert.AreEqual('set', Err.Message, 'H05');
    end;

    [Test]
    procedure ThisListGlobalSubject()
    var
        R: Text;
    begin
        Clear(L);
        with this.L do begin
            Add(5);
            R := Format(Count());
        end;
        Assert.AreEqual('1/1', R + '/' + Format(L.Count()), 'H06');
    end;

    [Test]
    procedure CurrPageProtectedGlobalSubject()
    var
        P: TestPage "WOBMoreCurrPage";
    begin
        P.OpenEdit();
        Assert.AreEqual('sub', P.Out.Value(), 'H07');
    end;
}
