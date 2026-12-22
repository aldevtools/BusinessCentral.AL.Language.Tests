// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-geturl-clienttype-string-objecttype-integer-recordref-boolean-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: al-runner issue 6924, runner pull request 10703 (closed RecordRef). Measured on BC 27.5, 28.5 and 29.0; every value is identical on the three.
//   LT SO Closed RecordRef: a RecordRef that was never opened and one that was opened and closed, 11 client types, forms 5 arguments, false and true, Page 21 with
//   'My Company', Page 99999 with another company, Report 6 and Table 18: GetUrl returns the empty text and raises no error (a TryFunction around it returns true);
//   GetLastErrorCode right after it is RecordNotOpened (the error text is 'The record is not open.') and is a leftover, not a failure. A tier with no public base
//   addresses (its own CI job "BC GetUrl Service Objects"). Moved here from the probe of corpus pull request 2365 (codeunit "GUM Closed RecordRef").
// BC versions: 27, 28, 29

codeunit 200183 "LT SO Closed Helpers"
{
    procedure Rel(Url: Text; Base: Text): Text
    begin
        if Url = '' then
            exit('<empty>');
        if Base.EndsWith('/') then
            Base := CopyStr(Base, 1, StrLen(Base) - 1);
        if Url.StartsWith(Base) then
            Url := '<base>' + CopyStr(Url, StrLen(Base) + 1);
        exit(Url.Replace('%20', '<sp>'));
    end;

    [TryFunction]
    local procedure TryRef(Form: Integer; Client: ClientType; Company: Text; OT: ObjectType; Id: Integer; var RecRef: RecordRef; var R: Text)
    begin
        case Form of
            1:
                R := GetUrl(Client, Company, OT, Id, RecRef);
            2:
                R := GetUrl(Client, Company, OT, Id, RecRef, false);
            3:
                R := GetUrl(Client, Company, OT, Id, RecRef, true);
        end;
    end;

    procedure RefUrlCo(Form: Integer; Client: ClientType; Company: Text; OT: ObjectType; Id: Integer; var RecRef: RecordRef): Text
    var
        R: Text;
    begin
        ClearLastError();
        if TryRef(Form, Client, Company, OT, Id, RecRef, R) then
            exit('ok|' + Rel(R, GetUrl(Client)));
        exit('error|' + GetLastErrorCode() + '|' + GetLastErrorText());
    end;

    procedure AllClients(var Clients: List of [ClientType])
    begin
        Clear(Clients);
        Clients.Add(ClientType::Web);
        Clients.Add(ClientType::Default);
        Clients.Add(ClientType::Windows);
        Clients.Add(ClientType::Current);
        Clients.Add(ClientType::SOAP);
        Clients.Add(ClientType::OData);
        Clients.Add(ClientType::ODataV4);
        Clients.Add(ClientType::Api);
        Clients.Add(ClientType::Phone);
        Clients.Add(ClientType::Tablet);
        Clients.Add(ClientType::Desktop);
    end;
}

codeunit 200184 "LT SO Closed RecordRef"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT SO Closed Helpers";

    local procedure Both(Form: Integer; Client: ClientType; Company: Text; OT: ObjectType; Id: Integer; var RecRef: RecordRef): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        Shown := H.RefUrlCo(Form, Client, Company, OT, Id, RecRef);
        exit(Shown + '|last=' + GetLastErrorCode());
    end;

    local procedure Run(State: Text; Company: Text; OT: ObjectType; Id: Integer; Form: Integer)
    var
        Never: RecordRef;
        Closed: RecordRef;
        Clients: List of [ClientType];
        Client: ClientType;
    begin
        Closed.Open(18);
        Closed.Close();
        H.AllClients(Clients);
        foreach Client in Clients do
            if State = 'never' then
                Observer.Observe(State + ' ' + Format(OT) + ' ' + Format(Client) + ' form' + Format(Form), Both(Form, Client, Company, OT, Id, Never))
            else
                Observer.Observe(State + ' ' + Format(OT) + ' ' + Format(Client) + ' form' + Format(Form), Both(Form, Client, Company, OT, Id, Closed));
    end;

    [Test]
    procedure NeverPage21MyCompany()
    begin
        Clear(Observer);
        Run('never', 'My Company', ObjectType::Page, 21, 1);
        Observer.Expect('never Page Web form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Page Default form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Page Windows form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Page Current form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Page SOAP form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Page OData form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Page ODataV4 form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Page Api form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Page Phone form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Page Tablet form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Page Desktop form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure ClosedPage21MyCompany()
    begin
        Clear(Observer);
        Run('closed', 'My Company', ObjectType::Page, 21, 1);
        Observer.Expect('closed Page Web form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Page Default form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Page Windows form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Page Current form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Page SOAP form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Page OData form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Page ODataV4 form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Page Api form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Page Phone form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Page Tablet form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Page Desktop form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure NeverPage99999Other()
    begin
        Clear(Observer);
        Run('never', 'LTP109CO', ObjectType::Page, 99999, 1);
        Observer.Expect('never Page Web form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Page Default form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Page Windows form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Page Current form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Page SOAP form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Page OData form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Page ODataV4 form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Page Api form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Page Phone form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Page Tablet form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Page Desktop form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure ClosedPage99999Other()
    begin
        Clear(Observer);
        Run('closed', 'LTP109CO', ObjectType::Page, 99999, 1);
        Observer.Expect('closed Page Web form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Page Default form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Page Windows form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Page Current form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Page SOAP form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Page OData form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Page ODataV4 form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Page Api form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Page Phone form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Page Tablet form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Page Desktop form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure NeverFormsFalseTrue()
    begin
        Clear(Observer);
        Run('never', 'My Company', ObjectType::Page, 21, 2);
        Run('never', 'My Company', ObjectType::Page, 21, 3);
        Observer.Expect('never Page Web form2', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Page Default form2', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Page Windows form2', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Page Current form2', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Page SOAP form2', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Page OData form2', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Page ODataV4 form2', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Page Api form2', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Page Phone form2', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Page Tablet form2', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Page Desktop form2', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Page Web form3', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Page Default form3', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Page Windows form3', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Page Current form3', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Page SOAP form3', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Page OData form3', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Page ODataV4 form3', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Page Api form3', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Page Phone form3', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Page Tablet form3', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Page Desktop form3', 'ok|<empty>|last=RecordNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure ClosedFormsFalseTrue()
    begin
        Clear(Observer);
        Run('closed', 'My Company', ObjectType::Page, 21, 2);
        Run('closed', 'My Company', ObjectType::Page, 21, 3);
        Observer.Expect('closed Page Web form2', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Page Default form2', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Page Windows form2', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Page Current form2', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Page SOAP form2', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Page OData form2', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Page ODataV4 form2', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Page Api form2', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Page Phone form2', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Page Tablet form2', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Page Desktop form2', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Page Web form3', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Page Default form3', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Page Windows form3', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Page Current form3', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Page SOAP form3', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Page OData form3', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Page ODataV4 form3', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Page Api form3', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Page Phone form3', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Page Tablet form3', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Page Desktop form3', 'ok|<empty>|last=RecordNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure NeverReportAndTable()
    begin
        Clear(Observer);
        Run('never', 'My Company', ObjectType::Report, 6, 1);
        Run('never', 'My Company', ObjectType::Table, 18, 1);
        Observer.Expect('never Report Web form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Report Default form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Report Windows form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Report Current form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Report SOAP form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Report OData form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Report ODataV4 form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Report Api form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Report Phone form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Report Tablet form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Report Desktop form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Table Web form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Table Default form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Table Windows form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Table Current form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Table SOAP form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Table OData form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Table ODataV4 form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Table Api form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Table Phone form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Table Tablet form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('never Table Desktop form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure ClosedReportAndTable()
    begin
        Clear(Observer);
        Run('closed', 'My Company', ObjectType::Report, 6, 1);
        Run('closed', 'My Company', ObjectType::Table, 18, 1);
        Observer.Expect('closed Report Web form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Report Default form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Report Windows form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Report Current form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Report SOAP form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Report OData form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Report ODataV4 form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Report Api form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Report Phone form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Report Tablet form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Report Desktop form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Table Web form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Table Default form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Table Windows form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Table Current form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Table SOAP form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Table OData form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Table ODataV4 form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Table Api form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Table Phone form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Table Tablet form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Expect('closed Table Desktop form1', 'ok|<empty>|last=RecordNotOpened');
        Observer.Verify();
    end;
}
