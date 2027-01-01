// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-geturl-method
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/configure-server-instance
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe (al-runner issue 6924, runner pull request 10703): shapes of GetUrl with public base addresses that corpus pull request 2176
//   (tests/al-language-https-geturl-hosts-a to -f) does not cover. This app runs only in its own CI job "BC GetUrl Shapes A", which
//   sets through bc-linux's server_settings input:
//     PublicWebBaseUrl=https://s-web.test:1/
//     PublicWinBaseUrl=https://s-win.test:79/BC/
//     PublicSOAPBaseUrl=https://s-soap.test:9/BC
//     PublicODataBaseUrl=https://s-odata.test:43/BC
//   Questions: ports 1 to 79 (one port per setting); Report 1 and Codeunit 6 next to Report 6 and Codeunit 1; Api company names with 0 to 3
//   trailing blanks; company names that no Company row has, for every client type; a closed RecordRef and the RecordRef forms with a Boolean;
//   Integer and two-field primary keys; filters on an Integer field, on two fields, with wildcards and ranges (see GetUrlShapesARecords.al);
//   a plus or a slash in each of the first four Base64 characters of the table number in the bookmark (see GetUrlShapesAPrefix.al).
//   Measured on BC 27.5, 28.5 and 29.0, in a test-client session only. Masked: the company id of the Api form (<guid>) and the session company in the spellings with doubled blanks,
//   lower case and upper case (<company doubled blanks>, <company lower>, <company upper>).
// BC versions: 27, 28, 29

codeunit 200100 "LT HS Lib"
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

codeunit 200101 "LT HS Base"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "LT HS Lib";

    [Test]
    procedure Base_Default_To_Web()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Bases(Observer, 1, 3);
        Observer.Expect('Default', 'ok|https://s-win.test:79/BC//');
        Observer.Expect('Windows', 'ok|https://s-win.test:79/BC//');
        Observer.Expect('Web', 'ok|https://s-web.test:1/');
        Observer.Verify();
    end;

    [Test]
    procedure Base_SOAP_To_Api()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Bases(Observer, 4, 7);
        Observer.Expect('SOAP', 'ok|https://s-soap.test:9/BC/WS/Services');
        Observer.Expect('OData', 'ok|https://s-odata.test:43/BC/ODataV4');
        Observer.Expect('ODataV4', 'ok|https://s-odata.test:43/BC/ODataV4');
        Observer.Expect('Api', 'ok|https://s-odata.test:43/BC/api/');
        Observer.Verify();
    end;

    [Test]
    procedure Base_Current_To_Desktop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Bases(Observer, 8, 11);
        Observer.Expect('Current', 'ok|https://s-web.test:1/');
        Observer.Expect('Tablet', 'ok|ms-dynamicsnav://s-web.test:1/');
        Observer.Expect('Phone', 'ok|ms-dynamicsnav://s-web.test:1/');
        Observer.Expect('Desktop', 'ok|ms-dynamicsnav://s-web.test:1/');
        Observer.Verify();
    end;

    [Test]
    procedure Company_Default_To_Web()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Companies(Observer, 1, 3, 'My Company');
        Observer.Expect('Default', 'ok|https://s-win.test:79/BC/My%20Company/');
        Observer.Expect('Windows', 'ok|https://s-win.test:79/BC/My%20Company/');
        Observer.Expect('Web', 'ok|https://s-web.test:1/?company=My%20Company');
        Observer.Verify();
    end;

    [Test]
    procedure Company_SOAP_To_Api()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Companies(Observer, 4, 7, 'My Company');
        Observer.Expect('SOAP', 'ok|https://s-soap.test:9/BC/WS/My%20Company/Services');
        Observer.Expect('OData', 'ok|https://s-odata.test:43/BC/ODataV4/Company(''My%20Company'')');
        Observer.Expect('ODataV4', 'ok|https://s-odata.test:43/BC/ODataV4/Company(''My%20Company'')');
        Observer.Expect('Api', 'ok|https://s-odata.test:43/BC/api//companies(<guid>)');
        Observer.Verify();
    end;

    [Test]
    procedure Company_Current_To_Desktop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Companies(Observer, 8, 11, 'My Company');
        Observer.Expect('Current', 'ok|https://s-web.test:1/?company=My%20Company');
        Observer.Expect('Tablet', 'ok|ms-dynamicsnav://s-web.test:1/?company=My%20Company');
        Observer.Expect('Phone', 'ok|ms-dynamicsnav://s-web.test:1/?company=My%20Company');
        Observer.Expect('Desktop', 'ok|ms-dynamicsnav://s-web.test:1/?company=My%20Company');
        Observer.Verify();
    end;

    [Test]
    procedure Page21_Default_To_Web()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Objects(Observer, 1, 3, 'My Company', ObjectType::Page, 21);
        Observer.Expect('Default', 'ok|https://s-win.test:79/BC/My%20Company/runpage?page=21');
        Observer.Expect('Windows', 'ok|https://s-win.test:79/BC/My%20Company/runpage?page=21');
        Observer.Expect('Web', 'ok|https://s-web.test:1/?company=My%20Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Page21_Current_To_Desktop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Objects(Observer, 8, 11, 'My Company', ObjectType::Page, 21);
        Observer.Expect('Current', 'ok|https://s-web.test:1/?company=My%20Company&page=21');
        Observer.Expect('Tablet', 'ok|ms-dynamicsnav://s-web.test:1/?company=My%20Company&page=21');
        Observer.Expect('Phone', 'ok|ms-dynamicsnav://s-web.test:1/?company=My%20Company&page=21');
        Observer.Expect('Desktop', 'ok|ms-dynamicsnav://s-web.test:1/?company=My%20Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Report1_Default_To_Web()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Objects(Observer, 1, 3, 'My Company', ObjectType::Report, 1);
        Observer.Expect('Default', 'ok|https://s-win.test:79/BC/My%20Company/runreport?report=1');
        Observer.Expect('Windows', 'ok|https://s-win.test:79/BC/My%20Company/runreport?report=1');
        Observer.Expect('Web', 'ok|https://s-web.test:1/?company=My%20Company&report=1');
        Observer.Verify();
    end;

    [Test]
    procedure Report1_SOAP_To_Api()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Objects(Observer, 4, 7, 'My Company', ObjectType::Report, 1);
        Observer.Expect('SOAP', 'ok|<empty>');
        Observer.Expect('OData', 'ok|<empty>');
        Observer.Expect('ODataV4', 'ok|<empty>');
        Observer.Expect('Api', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Report1_Current_To_Desktop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Objects(Observer, 8, 11, 'My Company', ObjectType::Report, 1);
        Observer.Expect('Current', 'ok|https://s-web.test:1/?company=My%20Company&report=1');
        Observer.Expect('Tablet', 'ok|ms-dynamicsnav://s-web.test:1/?company=My%20Company&report=1');
        Observer.Expect('Phone', 'ok|ms-dynamicsnav://s-web.test:1/?company=My%20Company&report=1');
        Observer.Expect('Desktop', 'ok|ms-dynamicsnav://s-web.test:1/?company=My%20Company&report=1');
        Observer.Verify();
    end;

    [Test]
    procedure Report1_NoCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Objects(Observer, 1, 1, '', ObjectType::Report, 1);
        Lib.Objects(Observer, 3, 3, '', ObjectType::Report, 1);
        Lib.Objects(Observer, 9, 9, '', ObjectType::Report, 1);
        Observer.Expect('Default', 'ok|https://s-win.test:79/BC//runreport?report=1');
        Observer.Expect('Web', 'ok|https://s-web.test:1/?report=1');
        Observer.Expect('Tablet', 'ok|ms-dynamicsnav://s-web.test:1/?report=1');
        Observer.Verify();
    end;

    [Test]
    procedure Codeunit6_Default_To_Web()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Objects(Observer, 1, 3, 'My Company', ObjectType::Codeunit, 6);
        Observer.Expect('Default', 'ok|https://s-win.test:79/BC/My%20Company/runcodeunit?codeunit=6');
        Observer.Expect('Windows', 'ok|https://s-win.test:79/BC/My%20Company/runcodeunit?codeunit=6');
        Observer.Expect('Web', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Codeunit6_SOAP_To_Api()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Objects(Observer, 4, 7, 'My Company', ObjectType::Codeunit, 6);
        Observer.Expect('SOAP', 'ok|<empty>');
        Observer.Expect('OData', 'ok|<empty>');
        Observer.Expect('ODataV4', 'ok|<empty>');
        Observer.Expect('Api', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Codeunit6_Current_To_Desktop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Objects(Observer, 8, 11, 'My Company', ObjectType::Codeunit, 6);
        Observer.Expect('Current', 'ok|<empty>');
        Observer.Expect('Tablet', 'ok|<empty>');
        Observer.Expect('Phone', 'ok|<empty>');
        Observer.Expect('Desktop', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Codeunit6_NoCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Objects(Observer, 1, 1, '', ObjectType::Codeunit, 6);
        Lib.Objects(Observer, 3, 3, '', ObjectType::Codeunit, 6);
        Lib.Objects(Observer, 9, 9, '', ObjectType::Codeunit, 6);
        Observer.Expect('Default', 'ok|https://s-win.test:79/BC//runcodeunit?codeunit=6');
        Observer.Expect('Web', 'ok|<empty>');
        Observer.Expect('Tablet', 'ok|<empty>');
        Observer.Verify();
    end;
}

// Company names: the session company in other spellings with trailing blanks, a name with no Company row, for every client type.
codeunit 200102 "LT HS Company Names"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "LT HS Lib";

    local procedure Names(Name: Text; var Observer: Codeunit "Probe Observer")
    begin
        Lib.Companies(Observer, 1, 11, Name);
    end;

    [Test]
    procedure Unknown_Name()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Names('No Such Company 123', Observer);
        Observer.Expect('Default', 'ok|https://s-win.test:79/BC/No%20Such%20Company%20123/');
        Observer.Expect('Windows', 'ok|https://s-win.test:79/BC/No%20Such%20Company%20123/');
        Observer.Expect('Web', 'ok|https://s-web.test:1/?company=No%20Such%20Company%20123');
        Observer.Expect('SOAP', 'ok|https://s-soap.test:9/BC/WS/No%20Such%20Company%20123/Services');
        Observer.Expect('OData', 'ok|https://s-odata.test:43/BC/ODataV4/Company(''No%20Such%20Company%20123'')');
        Observer.Expect('ODataV4', 'ok|https://s-odata.test:43/BC/ODataV4/Company(''No%20Such%20Company%20123'')');
        Observer.Expect('Api', 'ok|<empty>');
        Observer.Expect('Current', 'ok|https://s-web.test:1/?company=No%20Such%20Company%20123');
        Observer.Expect('Tablet', 'ok|ms-dynamicsnav://s-web.test:1/?company=No%20Such%20Company%20123');
        Observer.Expect('Phone', 'ok|ms-dynamicsnav://s-web.test:1/?company=No%20Such%20Company%20123');
        Observer.Expect('Desktop', 'ok|ms-dynamicsnav://s-web.test:1/?company=No%20Such%20Company%20123');
        Observer.Verify();
    end;

    [Test]
    procedure Session_Name_Lower_Case()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Names(LowerCase(CompanyName()), Observer);
        Observer.Expect('Default', 'ok|https://s-win.test:79/BC/<company lower>/');
        Observer.Expect('Windows', 'ok|https://s-win.test:79/BC/<company lower>/');
        Observer.Expect('Web', 'ok|https://s-web.test:1/?company=<company lower>');
        Observer.Expect('SOAP', 'ok|https://s-soap.test:9/BC/WS/<company lower>/Services');
        Observer.Expect('OData', 'ok|https://s-odata.test:43/BC/ODataV4/Company(''<company lower>'')');
        Observer.Expect('ODataV4', 'ok|https://s-odata.test:43/BC/ODataV4/Company(''<company lower>'')');
        Observer.Expect('Api', 'ok|<empty>');
        Observer.Expect('Current', 'ok|https://s-web.test:1/?company=<company lower>');
        Observer.Expect('Tablet', 'ok|ms-dynamicsnav://s-web.test:1/?company=<company lower>');
        Observer.Expect('Phone', 'ok|ms-dynamicsnav://s-web.test:1/?company=<company lower>');
        Observer.Expect('Desktop', 'ok|ms-dynamicsnav://s-web.test:1/?company=<company lower>');
        Observer.Verify();
    end;

    [Test]
    procedure Session_Name_Upper_Case()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Names(UpperCase(CompanyName()), Observer);
        Observer.Expect('Default', 'ok|https://s-win.test:79/BC/<company upper>/');
        Observer.Expect('Windows', 'ok|https://s-win.test:79/BC/<company upper>/');
        Observer.Expect('Web', 'ok|https://s-web.test:1/?company=<company upper>');
        Observer.Expect('SOAP', 'ok|https://s-soap.test:9/BC/WS/<company upper>/Services');
        Observer.Expect('OData', 'ok|https://s-odata.test:43/BC/ODataV4/Company(''<company upper>'')');
        Observer.Expect('ODataV4', 'ok|https://s-odata.test:43/BC/ODataV4/Company(''<company upper>'')');
        Observer.Expect('Api', 'ok|<empty>');
        Observer.Expect('Current', 'ok|https://s-web.test:1/?company=<company upper>');
        Observer.Expect('Tablet', 'ok|ms-dynamicsnav://s-web.test:1/?company=<company upper>');
        Observer.Expect('Phone', 'ok|ms-dynamicsnav://s-web.test:1/?company=<company upper>');
        Observer.Expect('Desktop', 'ok|ms-dynamicsnav://s-web.test:1/?company=<company upper>');
        Observer.Verify();
    end;

    [Test]
    procedure Session_Name_One_Trailing_Blank()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Names(CompanyName() + ' ', Observer);
        Observer.Expect('Default', 'ok|https://s-win.test:79/BC/<Company>%20/');
        Observer.Expect('Windows', 'ok|https://s-win.test:79/BC/<Company>%20/');
        Observer.Expect('Web', 'ok|https://s-web.test:1/?company=<Company>%20');
        Observer.Expect('SOAP', 'ok|https://s-soap.test:9/BC/WS/<Company>%20/Services');
        Observer.Expect('OData', 'ok|https://s-odata.test:43/BC/ODataV4/Company(''<Company>%20'')');
        Observer.Expect('ODataV4', 'ok|https://s-odata.test:43/BC/ODataV4/Company(''<Company>%20'')');
        Observer.Expect('Api', 'ok|https://s-odata.test:43/BC/api//companies(<guid>)');
        Observer.Expect('Current', 'ok|https://s-web.test:1/?company=<Company>%20');
        Observer.Expect('Tablet', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>%20');
        Observer.Expect('Phone', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>%20');
        Observer.Expect('Desktop', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>%20');
        Observer.Verify();
    end;

    [Test]
    procedure Session_Name_Two_Trailing_Blanks()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Names(CompanyName() + '  ', Observer);
        Observer.Expect('Default', 'ok|https://s-win.test:79/BC/<Company>%20%20/');
        Observer.Expect('Windows', 'ok|https://s-win.test:79/BC/<Company>%20%20/');
        Observer.Expect('Web', 'ok|https://s-web.test:1/?company=<Company>%20%20');
        Observer.Expect('SOAP', 'ok|https://s-soap.test:9/BC/WS/<Company>%20%20/Services');
        Observer.Expect('OData', 'ok|https://s-odata.test:43/BC/ODataV4/Company(''<Company>%20%20'')');
        Observer.Expect('ODataV4', 'ok|https://s-odata.test:43/BC/ODataV4/Company(''<Company>%20%20'')');
        Observer.Expect('Api', 'ok|https://s-odata.test:43/BC/api//companies(<guid>)');
        Observer.Expect('Current', 'ok|https://s-web.test:1/?company=<Company>%20%20');
        Observer.Expect('Tablet', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>%20%20');
        Observer.Expect('Phone', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>%20%20');
        Observer.Expect('Desktop', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>%20%20');
        Observer.Verify();
    end;

    [Test]
    procedure Session_Name_Three_Trailing_Blanks()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Names(CompanyName() + '   ', Observer);
        Observer.Expect('Default', 'ok|https://s-win.test:79/BC/<Company>%20%20%20/');
        Observer.Expect('Windows', 'ok|https://s-win.test:79/BC/<Company>%20%20%20/');
        Observer.Expect('Web', 'ok|https://s-web.test:1/?company=<Company>%20%20%20');
        Observer.Expect('SOAP', 'ok|https://s-soap.test:9/BC/WS/<Company>%20%20%20/Services');
        Observer.Expect('OData', 'ok|https://s-odata.test:43/BC/ODataV4/Company(''<Company>%20%20%20'')');
        Observer.Expect('ODataV4', 'ok|https://s-odata.test:43/BC/ODataV4/Company(''<Company>%20%20%20'')');
        Observer.Expect('Api', 'ok|https://s-odata.test:43/BC/api//companies(<guid>)');
        Observer.Expect('Current', 'ok|https://s-web.test:1/?company=<Company>%20%20%20');
        Observer.Expect('Tablet', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>%20%20%20');
        Observer.Expect('Phone', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>%20%20%20');
        Observer.Expect('Desktop', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>%20%20%20');
        Observer.Verify();
    end;

    [Test]
    procedure Session_Name_Leading_Blank()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Names(' ' + CompanyName(), Observer);
        Observer.Expect('Default', 'ok|https://s-win.test:79/BC/%20<Company>/');
        Observer.Expect('Windows', 'ok|https://s-win.test:79/BC/%20<Company>/');
        Observer.Expect('Web', 'ok|https://s-web.test:1/?company=%20<Company>');
        Observer.Expect('SOAP', 'ok|https://s-soap.test:9/BC/WS/%20<Company>/Services');
        Observer.Expect('OData', 'ok|https://s-odata.test:43/BC/ODataV4/Company(''%20<Company>'')');
        Observer.Expect('ODataV4', 'ok|https://s-odata.test:43/BC/ODataV4/Company(''%20<Company>'')');
        Observer.Expect('Api', 'ok|<empty>');
        Observer.Expect('Current', 'ok|https://s-web.test:1/?company=%20<Company>');
        Observer.Expect('Tablet', 'ok|ms-dynamicsnav://s-web.test:1/?company=%20<Company>');
        Observer.Expect('Phone', 'ok|ms-dynamicsnav://s-web.test:1/?company=%20<Company>');
        Observer.Expect('Desktop', 'ok|ms-dynamicsnav://s-web.test:1/?company=%20<Company>');
        Observer.Verify();
    end;

    [Test]
    procedure Session_Name_Doubled_Inner_Blank()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Names(CompanyName().Replace(' ', '  '), Observer);
        Observer.Expect('Default', 'ok|https://s-win.test:79/BC/<company doubled blanks>/');
        Observer.Expect('Windows', 'ok|https://s-win.test:79/BC/<company doubled blanks>/');
        Observer.Expect('Web', 'ok|https://s-web.test:1/?company=<company doubled blanks>');
        Observer.Expect('SOAP', 'ok|https://s-soap.test:9/BC/WS/<company doubled blanks>/Services');
        Observer.Expect('OData', 'ok|https://s-odata.test:43/BC/ODataV4/Company(''<company doubled blanks>'')');
        Observer.Expect('ODataV4', 'ok|https://s-odata.test:43/BC/ODataV4/Company(''<company doubled blanks>'')');
        Observer.Expect('Api', 'ok|<empty>');
        Observer.Expect('Current', 'ok|https://s-web.test:1/?company=<company doubled blanks>');
        Observer.Expect('Tablet', 'ok|ms-dynamicsnav://s-web.test:1/?company=<company doubled blanks>');
        Observer.Expect('Phone', 'ok|ms-dynamicsnav://s-web.test:1/?company=<company doubled blanks>');
        Observer.Expect('Desktop', 'ok|ms-dynamicsnav://s-web.test:1/?company=<company doubled blanks>');
        Observer.Verify();
    end;

    [Test]
    procedure Session_Name_Exact()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Names(CompanyName(), Observer);
        Observer.Expect('Default', 'ok|https://s-win.test:79/BC/<Company>/');
        Observer.Expect('Windows', 'ok|https://s-win.test:79/BC/<Company>/');
        Observer.Expect('Web', 'ok|https://s-web.test:1/?company=<Company>');
        Observer.Expect('SOAP', 'ok|https://s-soap.test:9/BC/WS/<Company>/Services');
        Observer.Expect('OData', 'ok|https://s-odata.test:43/BC/ODataV4/Company(''<Company>'')');
        Observer.Expect('ODataV4', 'ok|https://s-odata.test:43/BC/ODataV4/Company(''<Company>'')');
        Observer.Expect('Api', 'ok|https://s-odata.test:43/BC/api//companies(<guid>)');
        Observer.Expect('Current', 'ok|https://s-web.test:1/?company=<Company>');
        Observer.Expect('Tablet', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>');
        Observer.Expect('Phone', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>');
        Observer.Expect('Desktop', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>');
        Observer.Verify();
    end;

    [Test]
    procedure Page21_Unknown_And_Blanks()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Default unknown', Lib.Plain(3, ClientType::Default, 'No Such Company 123', ObjectType::Page, 21));
        Observer.Observe('Web unknown', Lib.Plain(3, ClientType::Web, 'No Such Company 123', ObjectType::Page, 21));
        Observer.Observe('Tablet unknown', Lib.Plain(3, ClientType::Tablet, 'No Such Company 123', ObjectType::Page, 21));
        Observer.Observe('Default two blanks', Lib.Plain(3, ClientType::Default, CompanyName() + '  ', ObjectType::Page, 21));
        Observer.Observe('Web two blanks', Lib.Plain(3, ClientType::Web, CompanyName() + '  ', ObjectType::Page, 21));
        Observer.Observe('Default lower case', Lib.Plain(3, ClientType::Default, LowerCase(CompanyName()), ObjectType::Page, 21));
        Observer.Observe('Web lower case', Lib.Plain(3, ClientType::Web, LowerCase(CompanyName()), ObjectType::Page, 21));
        Observer.Expect('Default unknown', 'ok|https://s-win.test:79/BC/No%20Such%20Company%20123/runpage?page=21');
        Observer.Expect('Web unknown', 'ok|https://s-web.test:1/?company=No%20Such%20Company%20123&page=21');
        Observer.Expect('Tablet unknown', 'ok|ms-dynamicsnav://s-web.test:1/?company=No%20Such%20Company%20123&page=21');
        Observer.Expect('Default two blanks', 'ok|https://s-win.test:79/BC/<Company>%20%20/runpage?page=21');
        Observer.Expect('Web two blanks', 'ok|https://s-web.test:1/?company=<Company>%20%20&page=21');
        Observer.Expect('Default lower case', 'ok|https://s-win.test:79/BC/<company lower>/runpage?page=21');
        Observer.Expect('Web lower case', 'ok|https://s-web.test:1/?company=<company lower>&page=21');
        Observer.Verify();
    end;
}
