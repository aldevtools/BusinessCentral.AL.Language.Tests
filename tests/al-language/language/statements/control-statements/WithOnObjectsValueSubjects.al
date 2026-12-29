// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-control-statements
// Scope: in-scope
// Fixtures used: table 86001 and codeunit 86033 in this file, Library Assert
// Probe: measured on a BC 28.5 service tier with a standalone app; every literal is what that tier produced.
// Values that depend on the environment are compared with the qualified call instead.
// Facts: "with X do" on a simple value type, a platform object, a Blob, Media, MediaSet or Text field, and a static
// class. A bare name that X's type has means X.Name, also when the caller has a variable or procedure of that name.
// X is evaluated at every such reference, and a setter changes the variable itself.
// Not accepted by the compiler (AL0140), so not testable here: Code, Char, Option, enum variable, enum type, DateFormula.
// Not measured: other BC versions; SaaS target; most members of each type; DataTransfer copy run.
table 86001 "WOBValueRow"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; B; Blob) { }
        field(3; M; Media) { }
        field(4; MS; MediaSet) { }
        field(5; T; Text[30]) { }
        field(6; Message; Text[30]) { }
    }
    keys
    {
        key(PK; "No.") { }
    }
}

codeunit 86033 "WOBValues"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Calls: Integer;

    [Test]
    procedure TextSubjects_MemberWinsOverCallerName()
    var
        V: Text;
        L: Label 'lab';
        TC: TextConst ENU = 'tc';
        Rw: Record "WOBValueRow";
        R: Text;
        ToLower: Text;
    begin
        ToLower := 'local';
        V := 'ab';
        with V do begin
            R := ToUpper() + '/' + Format(Contains('b')) + '/' + ToLower;
            V := 'zz';
            R += '/' + ToUpper();
        end;
        Assert.AreEqual('AB/Yes/ab/ZZ', R, 'T01');

        with L do
            R := ToUpper() + '/' + Format(Contains('a'));
        Assert.AreEqual('LAB/Yes', R, 'T02');

        with TC do
            R := ToUpper();
        Assert.AreEqual('TC', R, 'T03');

        Rw.T := 'fld';
        with Rw.T do begin
            R := ToUpper();
            Rw.T := 'two';
            R += '/' + ToUpper();
        end;
        Assert.AreEqual('FLD/TWO', R, 'T45');

        V := 'subject';
        with V do
            R := ToUpper() + '/' + ToUpper;
        Assert.AreEqual('SUBJECT/SUBJECT', R, 'X3');
    end;

    [Test]
    procedure NumberAndSimpleValueSubjects()
    var
        I: Integer;
        BigI: BigInteger;
        D: Decimal;
        Bo: Boolean;
        By: Byte;
        G: Guid;
        Va: Variant;
        R: Text;
    begin
        I := 41;
        with I do begin
            R := ToText();
            I := 42;
            R += '/' + ToText();
        end;
        Assert.AreEqual('41/42', R, 'T04');

        BigI := 9000000000L;
        with BigI do
            R := ToText();
        Assert.AreEqual('9000000000', R, 'T05');

        D := 1234.5;
        with D do
            R := ToText();
        Assert.AreEqual('1,234.5', R, 'T06');

        Bo := true;
        with Bo do
            R := ToText();
        Assert.AreEqual('Yes', R, 'T11');

        By := 65;
        with By do
            R := ToText();
        Assert.AreEqual('A', R, 'T12');

        G := '{11111111-2222-3333-4444-555555555555}';
        with G do
            R := ToText();
        Assert.AreEqual('{11111111-2222-3333-4444-555555555555}', R, 'T13');

        Va := 5;
        with Va do begin
            R := Format(IsInteger()) + '/' + Format(IsText());
            Va := 'x';
            R += '/' + Format(IsInteger()) + '/' + Format(IsText());
        end;
        Assert.AreEqual('Yes/No/No/No', R, 'T14');
    end;

    [Test]
    procedure DateAndTimeSubjects()
    var
        D: Date;
        T: Time;
        DT: DateTime;
        Du: Duration;
        R: Text;
    begin
        D := 20240315D;
        with D do
            R := Format(Year()) + '/' + Format(Month()) + '/' + Format(Day());
        Assert.AreEqual('2024/3/15', R, 'T07');

        T := 134501T;
        with T do
            R := Format(Hour()) + '/' + Format(Minute()) + '/' + Format(Second());
        Assert.AreEqual('13/45/1', R, 'T08');

        DT := CreateDateTime(20240315D, 120000T);
        with DT do
            R := Format(Date(), 0, 9) + '/' + Format(Time(), 0, 9);
        Assert.AreEqual('2024-03-15/12:00:00', R, 'T09');

        Du := 61000;
        with Du do
            R := ToText();
        Assert.AreEqual('1 minute 1 second', R, 'T10');
    end;

    [Test]
    procedure ReferenceAndMetadataSubjects()
    var
        Rw: Record "WOBValueRow";
        RecId: RecordId;
        RR: RecordRef;
        FR: FieldRef;
        KR: KeyRef;
        MI: ModuleInfo;
        Ver: Version;
        Secret: SecretText;
        R: Text;
    begin
        Rw."No." := 1;
        RecId := Rw.RecordId();
        with RecId do
            R := Format(TableNo(), 0, 9);
        Assert.AreEqual('86001', R, 'T16');

        RR.GetTable(Rw);
        FR := RR.Field(5);
        with FR do begin
            Value('fr');
            R := Name() + '/' + Format(Value());
        end;
        Assert.AreEqual('T/fr/fr', R + '/' + Format(RR.Field(5).Value()), 'T17');

        KR := RR.KeyIndex(1);
        with KR do
            R := Format(FieldCount());
        Assert.AreEqual('1', R, 'T18');

        NavApp.GetCurrentModuleInfo(MI);
        with MI do
            R := Name() + '/' + Publisher();
        Assert.AreEqual(MI.Name() + '/' + MI.Publisher(), R, 'T25');

        Ver := Version.Create(2, 3);
        with Ver do
            R := Format(Major()) + '/' + Format(Minor());
        Assert.AreEqual('2/3', R, 'T26');

        with Secret do
            R := Format(IsEmpty());
        Assert.AreEqual('Yes', R, 'T24');
    end;

    [Test]
    procedure StreamTextAndFileSubjects()
    var
        Rw: Record "WOBValueRow";
        OutS: OutStream;
        InS: InStream;
        Big: BigText;
        F: File;
        Dlg: Dialog;
        R: Text;
        L: Text;
    begin
        Rw.B.CreateOutStream(OutS);
        with OutS do
            WriteText('written');
        Rw.B.CreateInStream(InS);
        InS.ReadText(L);
        Assert.AreEqual('written', L, 'T20');

        Clear(Rw);
        Rw.B.CreateOutStream(OutS);
        OutS.WriteText('line');
        Rw.B.CreateInStream(InS);
        with InS do begin
            R := Format(EOS());
            ReadText(L);
            R += '/' + L + '/' + Format(EOS());
        end;
        Assert.AreEqual('No/line/Yes/Yes', R + '/' + Format(InS.EOS()), 'T19');

        with Big do begin
            AddText('abc');
            R := Format(Length());
        end;
        Assert.AreEqual('3/3', R + '/' + Format(Big.Length()), 'T23');

        with F do begin
            CreateTempFile();
            Write('abc');
            R := Format(Len()) + '/' + Format(Pos());
            Close();
        end;
        Assert.AreEqual('4/4', R, 'T37');

        // the dialog cell is only that the three calls run
        with Dlg do begin
            Open('a #1##');
            Update(1, 2);
            Close();
        end;
    end;

    [Test]
    procedure FieldSubjects_BlobMediaAndMediaSet()
    var
        Rw: Record "WOBValueRow";
        OutS: OutStream;
        R: Text;
    begin
        with Rw.B do begin
            R := Format(HasValue());
            CreateOutStream(OutS);
            OutS.WriteText('abc');
            R += '/' + Format(HasValue()) + '/' + Format(Length());
        end;
        Assert.AreEqual('No/Yes/3/Yes', R + '/' + Format(Rw.B.HasValue()), 'T42');

        with Rw.M do
            R := Format(HasValue());
        Assert.AreEqual('No', R, 'T43');

        with Rw.MS do
            R := Format(Count());
        Assert.AreEqual('0', R, 'T44');
    end;

    [Test]
    procedure PlatformObjectSubjects_SettersChangeTheVariable()
    var
        E: ErrorInfo;
        N: Notification;
        FPB: FilterPageBuilder;
        SS: SessionSettings;
        DT: DataTransfer;
        R: Text;
    begin
        with E do begin
            Message('set');
            R := Message();
        end;
        Assert.AreEqual('set/set', R + '/' + E.Message(), 'T15');

        with N do begin
            Message('nm');
            SetData('k', 'v');
            R := Message() + '/' + Format(HasData('k'));
        end;
        Assert.AreEqual('nm/Yes/nm/v', R + '/' + N.Message() + '/' + N.GetData('k'), 'T21');

        with FPB do begin
            AddTable('a', Database::"WOBValueRow");
            R := Format(Count());
        end;
        Assert.AreEqual('1/1', R + '/' + Format(FPB.Count()), 'T38');

        with SS do begin
            Init();
            LanguageId(1031);
            R := Format(LanguageId());
        end;
        Assert.AreEqual('1031/1031', R + '/' + Format(SS.LanguageId()), 'T39');

        // the DataTransfer cell is only that the call compiles and runs
        with DT do
            SetTables(Database::"WOBValueRow", Database::"WOBValueRow");
    end;

    [Test]
    procedure HttpSubjects()
    var
        Client: HttpClient;
        Content: HttpContent;
        Headers: HttpHeaders;
        Request: HttpRequestMessage;
        Response: HttpResponseMessage;
        Ck: Cookie;
        R: Text;
    begin
        with Client do begin
            Timeout(5000);
            R := Format(Timeout(), 0, 9);
        end;
        Assert.AreEqual('P0DT0H0M5.0S/P0DT0H0M5.0S', R + '/' + Format(Client.Timeout(), 0, 9), 'T27');

        with Content do
            WriteFrom('body');
        Content.ReadAs(R);
        Assert.AreEqual('body', R, 'T28');

        Headers := Client.DefaultRequestHeaders();
        with Headers do begin
            Add('X-A', '1');
            R := Format(Contains('X-A'));
        end;
        Assert.AreEqual('Yes/Yes', R + '/' + Format(Client.DefaultRequestHeaders().Contains('X-A')), 'T29');

        with Request do begin
            Method('PUT');
            R := Method();
        end;
        Assert.AreEqual('PUT/PUT', R + '/' + Request.Method(), 'T30');

        with Response do
            R := Format(IsSuccessStatusCode()) + '/' + Format(HttpStatusCode());
        Assert.AreEqual('Yes/200', R, 'T31');

        with Ck do begin
            Name := 'cn';
            R := Name();
        end;
        Assert.AreEqual('cn/cn', R + '/' + Ck.Name(), 'T41');
    end;

    [Test]
    procedure JsonAndXmlSubjects()
    var
        O: JsonObject;
        Token: JsonToken;
        Arr: JsonArray;
        Val: JsonValue;
        Doc: XmlDocument;
        Root: XmlElement;
        Node: XmlNode;
        R: Text;
    begin
        O.Add('a', 1);
        O.Get('a', Token);
        with Token do
            R := Format(IsValue()) + '/' + Format(IsObject());
        Assert.AreEqual('Yes/No', R, 'T32');

        with Arr do begin
            Add(1);
            Add(2);
            R := Format(Count());
        end;
        Assert.AreEqual('2/2', R + '/' + Format(Arr.Count()), 'T33');

        with Val do begin
            SetValue('jv');
            R := AsText();
        end;
        Assert.AreEqual('jv/jv', R + '/' + Val.AsText(), 'T34');

        Doc := XmlDocument.Create();
        with Doc do begin
            Add(XmlElement.Create('root'));
            R := Format(GetRoot(Root)) + '/' + Root.Name();
        end;
        Assert.AreEqual('Yes/root', R, 'T35');

        Node := XmlElement.Create('r').AsXmlNode();
        with Node do
            R := Format(IsXmlElement()) + '/' + AsXmlElement().Name();
        Assert.AreEqual('Yes/r', R, 'T36');
    end;

    [Test]
    procedure StaticClassSubjects()
    var
        MI: ModuleInfo;
        R: Text;
    begin
        with Session do
            R := Format(CurrentClientType()) + '/' + Format(CurrentExecutionMode());
        Assert.AreEqual(Format(Session.CurrentClientType()) + '/' + Format(Session.CurrentExecutionMode()), R, 'S1');

        with System do
            R := Format(IsNullGuid(CreateGuid())) + '/' + Format(Round(1.6, 1));
        Assert.AreEqual('No/2', R, 'S2');

        with CompanyProperty do
            R := UrlName();
        Assert.AreEqual(CompanyProperty.UrlName(), R, 'S3');

        with NumberSequence do
            R := Format(Exists('t-with-none'));
        Assert.AreEqual('No', R, 'S4');

        with IsolatedStorage do
            R := Format(Contains('t-with-none'));
        Assert.AreEqual('No', R, 'S5');

        with NavApp do
            GetCurrentModuleInfo(MI);
        Assert.AreNotEqual('', MI.Name(), 'S6');

        with ProductName do
            R := Short();
        Assert.AreEqual(ProductName.Short(), R, 'S7');

        with SessionInformation do
            R := Format(SqlRowsRead() >= 0);
        Assert.AreEqual('Yes', R, 'S8');
    end;

    local procedure ToUpper(): Text
    begin
        exit('caller');
    end;

    local procedure MakeText(): Text
    begin
        Calls += 1;
        exit('m' + Format(Calls));
    end;

    local procedure MakeErrorInfo(): ErrorInfo
    var
        E: ErrorInfo;
    begin
        Calls += 1;
        E.Message('fresh');
        exit(E);
    end;

    [Test]
    procedure ValueInsideRecord_InnermostSubjectWins()
    var
        Rw: Record "WOBValueRow";
        E: ErrorInfo;
        R: Text;
    begin
        Rw.Message := 'field';
        with Rw do
            with E do begin
                Message := 'inner';
                R := Message + '/' + T;
            end;
        Assert.AreEqual('inner//rec=field/err=inner', R + '/rec=' + Rw.Message + '/err=' + E.Message(), 'X1');

        Clear(E);
        with E do
            with Rw do begin
                Message := 'inner';
                R := Message;
            end;
        Assert.AreEqual('inner/rec=inner/err=', R + '/rec=' + Rw.Message + '/err=' + E.Message(), 'X2');
    end;

    [Test]
    procedure FunctionResultSubject_EvaluatedAtEveryReference()
    var
        R: Text;
    begin
        Calls := 0;
        with MakeText() do begin
            R := ToUpper();
            R += '/' + ToUpper();
        end;
        with MakeText() do;
        Assert.AreEqual('M1/M2/2', R + '/' + Format(Calls), 'X4');

        Calls := 0;
        with MakeErrorInfo() do begin
            Message('changed');
            R := Message();
        end;
        Assert.AreEqual('fresh/2', R + '/' + Format(Calls), 'X5');
    end;
}
