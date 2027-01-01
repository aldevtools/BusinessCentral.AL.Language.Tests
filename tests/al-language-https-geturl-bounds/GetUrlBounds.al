// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-geturl-method
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/configure-server-instance
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe (al-runner issue 6924, runner pull request 10703): GetUrl with public base addresses whose host is on a limit. This app runs only in its own CI job
//   "BC GetUrl Bounds", which sets through bc-linux's server_settings input (a run of 'a' is shown as <N a>):
//     PublicWebBaseUrl=https://<256 a>/        a label of 256 characters: the last length BC serves
//     PublicWinBaseUrl=https://<257 a>/        a label of 257 characters: the first length for which every client of the setting gets the empty text
//     PublicSOAPBaseUrl=https://1.2.3.256/     a fourth number above 255: not an address, served as written (no octet bound)
//     PublicODataBaseUrl=https://127.1/        an IPv4 shorthand: BC writes it as 127.0.0.1
//   One cell is the address of GetUrl for each of the 11 client types, with no argument, with a company and with Page 21, so each setting is read by its own client types.
//   The settings are independent: a refused Win address does not change the Web, SOAP or OData ones.
//   Measured locally on BC 27.5 and 28.5 (more values, each as its own set of four settings; every value on both, unless a version is named) and not asserted here, to keep this to one CI job:
//     labels served as written: 63, 64, 255 characters; hosts served as written: 253, 254, 256 (one label), about 1900 and 4000 characters (labels of 63; the 4000 on Web);
//     labels of 257, 264, 280, 290, 300, 512, 999 and 1000 characters: empty, set on each of the four settings (28.5);
//     dotted quads as written: 0.0.0.0, 255.255.255.255, 1.2.3.0, 1.2.3.255, and 256.2.3.4 and 1.2.3.4.5 too;
//     IPv4 shorthands written as a dotted quad: 1.2.3 -> 1.2.0.3, 1.2 -> 1.0.0.2, 1 -> 0.0.0.1, 0x7f.0.0.1 -> 127.0.0.1, 16909060 -> 1.2.3.4;
//     a hyphen at the edge of a label (a-.test, -a.test) and an underscore (a_b.test): as written;
//     hosts with an empty label next to another odd label (a-..test, -a..test, a..-b.test): empty on every client on 28.5 and 29.0.
//     No test asserts these three hosts. tests/al-language-https-geturl-shapes-b and -shapes-c assert hosts whose only odd part is an empty label; on BC 27 the test runner does not start with such an OData address (measured on 27.5).
// BC versions: 27, 28, 29

codeunit 200140 "LT HB Lib"
{
    procedure ClientOf(Index: Integer): ClientType
    begin
        case Index of
            1:
                exit(ClientType::Default);
            2:
                exit(ClientType::Windows);
            3:
                exit(ClientType::Web);
            4:
                exit(ClientType::SOAP);
            5:
                exit(ClientType::OData);
            6:
                exit(ClientType::ODataV4);
            7:
                exit(ClientType::Api);
            8:
                exit(ClientType::Current);
            9:
                exit(ClientType::Tablet);
            10:
                exit(ClientType::Phone);
            11:
                exit(ClientType::Desktop);
        end;
    end;

    procedure ClientName(Index: Integer): Text
    begin
        exit(Format(ClientOf(Index)));
    end;

    procedure Show(R: Text): Text
    begin
        if R = '' then
            exit('ok|<empty>');
        exit('ok|' + ShortRuns(MaskCompanyName(MaskCompanyId(R))));
    end;

    // The session company in other spellings, so that no company name is asserted (the exact spelling is masked by the Probe Observer).
    local procedure MaskCompanyName(R: Text): Text
    begin
        if CompanyName() = '' then
            exit(R);
        R := R.Replace(CompanyName().Replace(' ', '  ').Replace(' ', '%20'), '<company doubled blanks>');
        R := R.Replace(LowerCase(CompanyName()).Replace(' ', '%20'), '<company lower>');
        R := R.Replace(UpperCase(CompanyName()).Replace(' ', '%20'), '<company upper>');
        exit(R);
    end;

    // The Api form with a company carries a company id that differs per container: shown as companies(<guid>) when it is a Guid.
    procedure MaskCompanyId(R: Text): Text
    var
        Id: Guid;
        StartAt: Integer;
        EndAt: Integer;
    begin
        StartAt := R.IndexOf('companies(');
        if StartAt = 0 then
            exit(R);
        StartAt += StrLen('companies(');
        EndAt := R.IndexOf(')', StartAt);
        if EndAt = 0 then
            exit(R);
        if not Evaluate(Id, CopyStr(R, StartAt, EndAt - StartAt)) then
            exit(R);
        exit(CopyStr(R, 1, StartAt - 1) + '<guid>' + CopyStr(R, EndAt));
    end;

    procedure Failed(): Text
    begin
        exit('error|' + GetLastErrorCode() + '|' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryPlain(Form: Integer; Client: ClientType; Company: Text; ObjType: ObjectType; Id: Integer; var R: Text)
    begin
        case Form of
            1:
                R := GetUrl(Client);
            2:
                R := GetUrl(Client, Company);
            3:
                R := GetUrl(Client, Company, ObjType, Id);
        end;
    end;

    procedure Plain(Form: Integer; Client: ClientType; Company: Text; ObjType: ObjectType; Id: Integer): Text
    var
        R: Text;
    begin
        ClearLastError();
        if TryPlain(Form, Client, Company, ObjType, Id, R) then
            exit(Show(R));
        exit(Failed());
    end;

    procedure Bases(var Observer: Codeunit "Probe Observer"; FromIdx: Integer; ToIdx: Integer)
    var
        i: Integer;
    begin
        for i := FromIdx to ToIdx do
            Observer.Observe(ClientName(i), Plain(1, ClientOf(i), '', ObjectType::Page, 0));
    end;

    procedure Companies(var Observer: Codeunit "Probe Observer"; FromIdx: Integer; ToIdx: Integer; Company: Text)
    var
        i: Integer;
    begin
        for i := FromIdx to ToIdx do
            Observer.Observe(ClientName(i), Plain(2, ClientOf(i), Company, ObjectType::Page, 0));
    end;

    procedure Objects(var Observer: Codeunit "Probe Observer"; FromIdx: Integer; ToIdx: Integer; Company: Text; ObjType: ObjectType; Id: Integer)
    var
        i: Integer;
    begin
        for i := FromIdx to ToIdx do
            Observer.Observe(ClientName(i), Plain(3, ClientOf(i), Company, ObjType, Id));
    end;

    // A run of 20 or more 'a' (a long label or host) is shown as <N a>, so an observation stays short.
    local procedure ShortRuns(R: Text): Text
    var
        i: Integer;
        Run: Integer;
        Result: Text;
    begin
        for i := 1 to StrLen(R) do
            if R[i] = 'a' then
                Run += 1
            else begin
                if Run >= 20 then
                    Result += '<' + Format(Run) + ' a>'
                else
                    Result += PadStr('', Run, 'a');
                Run := 0;
                Result += CopyStr(R, i, 1);
            end;
        if Run >= 20 then
            Result += '<' + Format(Run) + ' a>'
        else
            Result += PadStr('', Run, 'a');
        exit(Result);
    end;
}

codeunit 200141 "LT HB Base"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "LT HB Lib";

    [Test]
    procedure Base_Default_To_Web()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Bases(Observer, 1, 3);
        Observer.Expect('Default', 'ok|<empty>');
        Observer.Expect('Windows', 'ok|<empty>');
        Observer.Expect('Web', 'ok|https://<256 a>:443/');
        Observer.Verify();
    end;

    [Test]
    procedure Base_SOAP_To_Api()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Bases(Observer, 4, 7);
        Observer.Expect('SOAP', 'ok|https://1.2.3.256:443/BC/WS/Services');
        Observer.Expect('OData', 'ok|https://127.0.0.1:443/BC/ODataV4');
        Observer.Expect('ODataV4', 'ok|https://127.0.0.1:443/BC/ODataV4');
        Observer.Expect('Api', 'ok|https://127.0.0.1:443/BC/api/');
        Observer.Verify();
    end;

    [Test]
    procedure Base_Current_To_Desktop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Bases(Observer, 8, 11);
        Observer.Expect('Current', 'ok|https://<256 a>:443/');
        Observer.Expect('Tablet', 'ok|ms-dynamicsnav://<256 a>:443/');
        Observer.Expect('Phone', 'ok|ms-dynamicsnav://<256 a>:443/');
        Observer.Expect('Desktop', 'ok|ms-dynamicsnav://<256 a>:443/');
        Observer.Verify();
    end;

    [Test]
    procedure Company_Default_To_Web()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Companies(Observer, 1, 3, 'My Company');
        Observer.Expect('Default', 'ok|<empty>');
        Observer.Expect('Windows', 'ok|<empty>');
        Observer.Expect('Web', 'ok|https://<256 a>:443/?company=My%20Company');
        Observer.Verify();
    end;

    [Test]
    procedure Company_SOAP_To_Api()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Companies(Observer, 4, 7, 'My Company');
        Observer.Expect('SOAP', 'ok|https://1.2.3.256:443/BC/WS/My%20Company/Services');
        Observer.Expect('OData', 'ok|https://127.0.0.1:443/BC/ODataV4/Company(''My%20Company'')');
        Observer.Expect('ODataV4', 'ok|https://127.0.0.1:443/BC/ODataV4/Company(''My%20Company'')');
        Observer.Expect('Api', 'ok|https://127.0.0.1:443/BC/api//companies(<guid>)');
        Observer.Verify();
    end;

    [Test]
    procedure Company_Current_To_Desktop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Companies(Observer, 8, 11, 'My Company');
        Observer.Expect('Current', 'ok|https://<256 a>:443/?company=My%20Company');
        Observer.Expect('Tablet', 'ok|ms-dynamicsnav://<256 a>:443/?company=My%20Company');
        Observer.Expect('Phone', 'ok|ms-dynamicsnav://<256 a>:443/?company=My%20Company');
        Observer.Expect('Desktop', 'ok|ms-dynamicsnav://<256 a>:443/?company=My%20Company');
        Observer.Verify();
    end;

    [Test]
    procedure Page21_Default_To_Web()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Objects(Observer, 1, 3, 'My Company', ObjectType::Page, 21);
        Observer.Expect('Default', 'ok|<empty>');
        Observer.Expect('Windows', 'ok|<empty>');
        Observer.Expect('Web', 'ok|https://<256 a>:443/?company=My%20Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Page21_SOAP_To_Api()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Objects(Observer, 4, 7, 'My Company', ObjectType::Page, 21);
        Observer.Expect('SOAP', 'ok|<empty>');
        Observer.Expect('OData', 'ok|<empty>');
        Observer.Expect('ODataV4', 'ok|<empty>');
        Observer.Expect('Api', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Page21_Current_To_Desktop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Objects(Observer, 8, 11, 'My Company', ObjectType::Page, 21);
        Observer.Expect('Current', 'ok|https://<256 a>:443/?company=My%20Company&page=21');
        Observer.Expect('Tablet', 'ok|ms-dynamicsnav://<256 a>:443/?company=My%20Company&page=21');
        Observer.Expect('Phone', 'ok|ms-dynamicsnav://<256 a>:443/?company=My%20Company&page=21');
        Observer.Expect('Desktop', 'ok|ms-dynamicsnav://<256 a>:443/?company=My%20Company&page=21');
        Observer.Verify();
    end;
}
