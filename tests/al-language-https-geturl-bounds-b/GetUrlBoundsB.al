// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-geturl-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe (al-runner issue 6924, runner pull request 10703): GetUrl reads the host of a public base address as the .NET Uri class does. This app runs
//   only in its own CI job "BC GetUrl Bounds B", which sets through bc-linux's server_settings input (a run of 'a' is shown as <N a>):
//     PublicWebBaseUrl=https://<64 a>.<192 a>/   257 characters and a label above 63: no address, every client of the setting gets the empty text
//     PublicWinBaseUrl=https://loopback/         written as localhost
//     PublicSOAPBaseUrl=https://0377.1/          an octal IPv4 form: 255.0.0.1
//     PublicODataBaseUrl=https://1.2.65535/      an IPv4 form of three parts: 1.2.255.255
//   The last test asks for the address of a report and a table with a RecordRef that is not open.
// BC versions: 27, 28, 29

codeunit 200150 "LT HBB Base"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Base_Default_To_Web()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Default', Show(GetUrl(ClientType::Default)));
        Observer.Observe('Windows', Show(GetUrl(ClientType::Windows)));
        Observer.Observe('Web', Show(GetUrl(ClientType::Web)));
        Observer.Expect('Default', 'https://localhost:443/BC//');
        Observer.Expect('Windows', 'https://localhost:443/BC//');
        Observer.Expect('Web', '<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Base_SOAP_To_OData()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('SOAP', Show(GetUrl(ClientType::SOAP)));
        Observer.Observe('OData', Show(GetUrl(ClientType::OData)));
        Observer.Expect('SOAP', 'https://255.0.0.1:443/BC/WS/Services');
        Observer.Expect('OData', 'https://1.2.255.255:443/BC/ODataV4');
        Observer.Verify();
    end;

    [Test]
    procedure ClosedRecordRef_Report_Table()
    var
        Observer: Codeunit "Probe Observer";
        Never: RecordRef;
        Closed: RecordRef;
    begin
        Closed.Open(18);
        Closed.Close();
        Observer.Observe('never report 6', Cells(ObjectType::Report, 6, Never));
        Observer.Observe('never table 18', Cells(ObjectType::Table, 18, Never));
        Observer.Observe('closed report 6', Cells(ObjectType::Report, 6, Closed));
        Observer.Observe('closed table 18', Cells(ObjectType::Table, 18, Closed));
        Observer.Expect('never report 6', 'bad=0;');
        Observer.Expect('never table 18', 'bad=0;');
        Observer.Expect('closed report 6', 'bad=0;');
        Observer.Expect('closed table 18', 'bad=0;');
        Observer.Verify();
    end;

    local procedure Show(Url: Text): Text
    begin
        if Url = '' then
            exit('<empty>');
        exit(Url);
    end;

    // The 11 client types with 5 arguments, UseFilters false and true: how many cells are not "empty text, RecordNotOpened".
    local procedure Cells(ObjType: ObjectType; Id: Integer; var R: RecordRef): Text
    var
        Client: ClientType;
        Url: Text;
        First: Text;
        i: Integer;
        Form: Integer;
        Bad: Integer;
    begin
        for i := 1 to 11 do
            for Form := 1 to 3 do begin
                case i of
                    1:
                        Client := ClientType::Default;
                    2:
                        Client := ClientType::Windows;
                    3:
                        Client := ClientType::Web;
                    4:
                        Client := ClientType::SOAP;
                    5:
                        Client := ClientType::OData;
                    6:
                        Client := ClientType::ODataV4;
                    7:
                        Client := ClientType::Api;
                    8:
                        Client := ClientType::Current;
                    9:
                        Client := ClientType::Tablet;
                    10:
                        Client := ClientType::Phone;
                    11:
                        Client := ClientType::Desktop;
                end;
                ClearLastError();
                case Form of
                    1:
                        Url := GetUrl(Client, CompanyName(), ObjType, Id, R);
                    2:
                        Url := GetUrl(Client, CompanyName(), ObjType, Id, R, false);
                    3:
                        Url := GetUrl(Client, CompanyName(), ObjType, Id, R, true);
                end;
                if (Url <> '') or (GetLastErrorCode() <> 'RecordNotOpened') or (GetLastErrorText() <> 'The record is not open.') then begin
                    Bad += 1;
                    if Bad = 1 then
                        First := StrSubstNo(' %1 form %2 url=%3 code=%4', Client, Form, Url, GetLastErrorCode());
                end;
            end;
        exit(StrSubstNo('bad=%1;%2', Bad, First));
    end;
}
