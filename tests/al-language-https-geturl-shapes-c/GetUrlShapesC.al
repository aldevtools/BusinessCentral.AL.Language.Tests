// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-geturl-method
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/configure-server-instance
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe (al-runner issue 6924, runner pull request 10703): GetUrl with public base addresses whose host holds an empty label. This app runs
//   only in its own CI job "BC GetUrl Shapes C", which sets through bc-linux's server_settings input:
//     PublicWebBaseUrl=https://c-web.test./
//     PublicWinBaseUrl=https://c..win.test/BC/
//     PublicSOAPBaseUrl=https://soap.test../BC
//     PublicODataBaseUrl=https://.odata.test/BC
//   A single trailing dot (Web), an interior empty label (Win), two trailing dots (SOAP) and a leading dot (OData).
//   BC 27: its test runner (the websocket one) does not start when PublicODataBaseUrl has an empty label: the run stops with "FATAL: The following
//   URL is not valid: ..." before the first test (measured on 27.5; 28.5 and 29.0 start). So BC 27 runs with PublicODataBaseUrl=https://c-odata.test/BC (the other
//   three settings as above, ci.yml) and the cells of the OData, ODataV4 and Api clients are #if BC28PLUS; every other cell is equal on 27.5, 28.5 and 29.0.
// BC versions: 27, 28, 29

codeunit 200130 "LT HF Lib"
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
        exit('ok|' + MaskCompanyName(MaskCompanyId(R)));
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
}

codeunit 200131 "LT HF Base"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "LT HF Lib";

    [Test]
    procedure Base_Default_To_Web()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Bases(Observer, 1, 3);
        Observer.Expect('Default', 'ok|<empty>');
        Observer.Expect('Windows', 'ok|<empty>');
        Observer.Expect('Web', 'ok|https://c-web.test.:443/');
        Observer.Verify();
    end;

    [Test]
    procedure Base_SOAP_To_Api()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Bases(Observer, 4, 7);
        Observer.Expect('SOAP', 'ok|<empty>');
#if BC28PLUS
        Observer.Expect('OData', 'ok|<empty>');
        Observer.Expect('ODataV4', 'ok|<empty>');
        Observer.Expect('Api', 'ok|<empty>');
#else
        Observer.Expect('OData', 'ok|https://c-odata.test:443/BC/ODataV4');
        Observer.Expect('ODataV4', 'ok|https://c-odata.test:443/BC/ODataV4');
        Observer.Expect('Api', 'ok|https://c-odata.test:443/BC/api/');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Base_Current_To_Desktop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Bases(Observer, 8, 11);
        Observer.Expect('Current', 'ok|https://c-web.test.:443/');
        Observer.Expect('Tablet', 'ok|ms-dynamicsnav://c-web.test.:443/');
        Observer.Expect('Phone', 'ok|ms-dynamicsnav://c-web.test.:443/');
        Observer.Expect('Desktop', 'ok|ms-dynamicsnav://c-web.test.:443/');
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
        Observer.Expect('Web', 'ok|https://c-web.test.:443/?company=My%20Company');
        Observer.Verify();
    end;

    [Test]
    procedure Company_SOAP_To_Api()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Companies(Observer, 4, 7, 'My Company');
        Observer.Expect('SOAP', 'ok|<empty>');
#if BC28PLUS
        Observer.Expect('OData', 'ok|<empty>');
        Observer.Expect('ODataV4', 'ok|<empty>');
        Observer.Expect('Api', 'ok|<empty>');
#else
        Observer.Expect('OData', 'ok|https://c-odata.test:443/BC/ODataV4/Company(''My%20Company'')');
        Observer.Expect('ODataV4', 'ok|https://c-odata.test:443/BC/ODataV4/Company(''My%20Company'')');
        Observer.Expect('Api', 'ok|https://c-odata.test:443/BC/api//companies(<guid>)');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Company_Current_To_Desktop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Companies(Observer, 8, 11, 'My Company');
        Observer.Expect('Current', 'ok|https://c-web.test.:443/?company=My%20Company');
        Observer.Expect('Tablet', 'ok|ms-dynamicsnav://c-web.test.:443/?company=My%20Company');
        Observer.Expect('Phone', 'ok|ms-dynamicsnav://c-web.test.:443/?company=My%20Company');
        Observer.Expect('Desktop', 'ok|ms-dynamicsnav://c-web.test.:443/?company=My%20Company');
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
        Observer.Expect('Web', 'ok|https://c-web.test.:443/?company=My%20Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Page21_Current_To_Desktop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Objects(Observer, 8, 11, 'My Company', ObjectType::Page, 21);
        Observer.Expect('Current', 'ok|https://c-web.test.:443/?company=My%20Company&page=21');
        Observer.Expect('Tablet', 'ok|ms-dynamicsnav://c-web.test.:443/?company=My%20Company&page=21');
        Observer.Expect('Phone', 'ok|ms-dynamicsnav://c-web.test.:443/?company=My%20Company&page=21');
        Observer.Expect('Desktop', 'ok|ms-dynamicsnav://c-web.test.:443/?company=My%20Company&page=21');
        Observer.Verify();
    end;
}
