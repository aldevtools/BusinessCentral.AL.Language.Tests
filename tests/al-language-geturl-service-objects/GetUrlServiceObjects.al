// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-geturl-clienttype-string-objecttype-integer-recordref-boolean-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe (al-runner issue 6924, runner pull request 10703): GetUrl of the service client types (SOAP, OData, ODataV4, Api; Web as a control) on a service tier with no
//   public base addresses (its own CI job "BC GetUrl Service Objects", no server_settings): the same cells as LT HS Svc Records and LT HS Svc Published of
//   tests/al-language-https-geturl-shapes-a/GetUrlShapesAServices.al. Page 22 and Page 21 with a stored Record, a temporary Record, RecordRef.GetTable of each,
//   RecordRef.Open(18) and RecordRef.Open(18, true); Page 42 (a published page web service), Page 43 (the same table, not published), Codeunit 1801 and Query 100
//   (published) with no record, a RecordRef never opened, opened and closed, open, open temporary, a stored and a temporary Sales Header.
//   Measured on BC 27.5, 28.5 and 29.0, in a test-client session only. Masked: the company id of the Api form (<guid>) and the session company in other spellings.
// BC versions: 27, 28, 29

codeunit 200180 "LT SO Svc Lib"
{
    procedure ClientName(Client: ClientType): Text
    begin
        exit(Format(Client));
    end;

    procedure Show(R: Text): Text
    begin
        if R = '' then
            exit('ok|<empty>');
        exit('ok|' + MaskCompanyName(MaskCompanyId(MaskHost(R))));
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

    // Without public base addresses the address starts with the name of the service tier, which differs per container: shown as <host> (the ports stay).
    local procedure MaskHost(R: Text): Text
    var
        EndAt: Integer;
    begin
        if not R.StartsWith('http://') then
            exit(R);
        EndAt := R.IndexOf(':', 8);
        if EndAt = 0 then
            exit(R);
        exit('http://<host>' + CopyStr(R, EndAt));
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
}

codeunit 200181 "LT SO Svc Records"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "LT SO Svc Lib";

    [TryFunction]
    local procedure TryRecord(Form: Integer; Client: ClientType; Id: Integer; var Cust: Record Customer; var R: Text)
    begin
        case Form of
            1:
                R := GetUrl(Client, 'My Company', ObjectType::Page, Id, Cust);
            2:
                R := GetUrl(Client, 'My Company', ObjectType::Page, Id, Cust, false);
            3:
                R := GetUrl(Client, 'My Company', ObjectType::Page, Id, Cust, true);
        end;
    end;

    [TryFunction]
    local procedure TryRef(Form: Integer; Client: ClientType; Id: Integer; var RecRef: RecordRef; var R: Text)
    begin
        case Form of
            1:
                R := GetUrl(Client, 'My Company', ObjectType::Page, Id, RecRef);
            2:
                R := GetUrl(Client, 'My Company', ObjectType::Page, Id, RecRef, false);
            3:
                R := GetUrl(Client, 'My Company', ObjectType::Page, Id, RecRef, true);
        end;
    end;

    // Kind 1: a stored Record. 2: a temporary Record. 3: RecordRef.GetTable of a stored Record. 4: RecordRef.GetTable of a temporary Record.
    // 5: RecordRef.Open(18). 6: RecordRef.Open(18, true).
    local procedure Cell(Kind: Integer; Form: Integer; Client: ClientType; Id: Integer): Text
    var
        Stored: Record Customer;
        Temp: Record Customer temporary;
        RecRef: RecordRef;
        R: Text;
        Done: Boolean;
    begin
        Stored."No." := 'A1';
        Temp."No." := 'A1';
        Temp.Insert();
        case Kind of
            3:
                RecRef.GetTable(Stored);
            4:
                RecRef.GetTable(Temp);
            5:
                RecRef.Open(Database::Customer);
            6:
                RecRef.Open(Database::Customer, true);
        end;
        ClearLastError();
        case Kind of
            1:
                Done := TryRecord(Form, Client, Id, Stored, R);
            2:
                Done := TryRecord(Form, Client, Id, Temp, R);
            else
                Done := TryRef(Form, Client, Id, RecRef, R);
        end;
        if Done then
            exit(Lib.Show(R));
        exit(Lib.Failed());
    end;

    local procedure Run(var Observer: Codeunit "Probe Observer"; Kind: Integer; Id: Integer)
    var
        Client: ClientType;
        Form: Integer;
        Clients: List of [ClientType];
    begin
        Clients.Add(ClientType::SOAP);
        Clients.Add(ClientType::OData);
        Clients.Add(ClientType::ODataV4);
        Clients.Add(ClientType::Api);
        foreach Client in Clients do
            for Form := 1 to 3 do
                Observer.Observe(Lib.ClientName(Client) + ' form' + Format(Form), Cell(Kind, Form, Client, Id));
    end;

    [Test]
    procedure Page22_Record_Stored()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 22);
        Observer.Expect('SOAP form1', 'ok|<empty>');
        Observer.Expect('SOAP form2', 'ok|<empty>');
        Observer.Expect('SOAP form3', 'ok|<empty>');
        Observer.Expect('OData form1', 'ok|<empty>');
        Observer.Expect('OData form2', 'ok|<empty>');
        Observer.Expect('OData form3', 'ok|<empty>');
        Observer.Expect('ODataV4 form1', 'ok|<empty>');
        Observer.Expect('ODataV4 form2', 'ok|<empty>');
        Observer.Expect('ODataV4 form3', 'ok|<empty>');
        Observer.Expect('Api form1', 'ok|<empty>');
        Observer.Expect('Api form2', 'ok|<empty>');
        Observer.Expect('Api form3', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Page22_Record_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 2, 22);
        Observer.Expect('SOAP form1', 'ok|<empty>');
        Observer.Expect('SOAP form2', 'ok|<empty>');
        Observer.Expect('SOAP form3', 'ok|<empty>');
        Observer.Expect('OData form1', 'ok|<empty>');
        Observer.Expect('OData form2', 'ok|<empty>');
        Observer.Expect('OData form3', 'ok|<empty>');
        Observer.Expect('ODataV4 form1', 'ok|<empty>');
        Observer.Expect('ODataV4 form2', 'ok|<empty>');
        Observer.Expect('ODataV4 form3', 'ok|<empty>');
        Observer.Expect('Api form1', 'ok|<empty>');
        Observer.Expect('Api form2', 'ok|<empty>');
        Observer.Expect('Api form3', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Page22_RecordRef_GetTable_Stored()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 3, 22);
        Observer.Expect('SOAP form1', 'ok|<empty>');
        Observer.Expect('SOAP form2', 'ok|<empty>');
        Observer.Expect('SOAP form3', 'ok|<empty>');
        Observer.Expect('OData form1', 'ok|<empty>');
        Observer.Expect('OData form2', 'ok|<empty>');
        Observer.Expect('OData form3', 'ok|<empty>');
        Observer.Expect('ODataV4 form1', 'ok|<empty>');
        Observer.Expect('ODataV4 form2', 'ok|<empty>');
        Observer.Expect('ODataV4 form3', 'ok|<empty>');
        Observer.Expect('Api form1', 'ok|<empty>');
        Observer.Expect('Api form2', 'ok|<empty>');
        Observer.Expect('Api form3', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Page22_RecordRef_GetTable_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 4, 22);
        Observer.Expect('SOAP form1', 'ok|<empty>');
        Observer.Expect('SOAP form2', 'ok|<empty>');
        Observer.Expect('SOAP form3', 'ok|<empty>');
        Observer.Expect('OData form1', 'ok|<empty>');
        Observer.Expect('OData form2', 'ok|<empty>');
        Observer.Expect('OData form3', 'ok|<empty>');
        Observer.Expect('ODataV4 form1', 'ok|<empty>');
        Observer.Expect('ODataV4 form2', 'ok|<empty>');
        Observer.Expect('ODataV4 form3', 'ok|<empty>');
        Observer.Expect('Api form1', 'ok|<empty>');
        Observer.Expect('Api form2', 'ok|<empty>');
        Observer.Expect('Api form3', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Page22_RecordRef_Open()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 5, 22);
        Observer.Expect('SOAP form1', 'ok|<empty>');
        Observer.Expect('SOAP form2', 'ok|<empty>');
        Observer.Expect('SOAP form3', 'ok|<empty>');
        Observer.Expect('OData form1', 'ok|<empty>');
        Observer.Expect('OData form2', 'ok|<empty>');
        Observer.Expect('OData form3', 'ok|<empty>');
        Observer.Expect('ODataV4 form1', 'ok|<empty>');
        Observer.Expect('ODataV4 form2', 'ok|<empty>');
        Observer.Expect('ODataV4 form3', 'ok|<empty>');
        Observer.Expect('Api form1', 'ok|<empty>');
        Observer.Expect('Api form2', 'ok|<empty>');
        Observer.Expect('Api form3', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Page22_RecordRef_Open_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 6, 22);
        Observer.Expect('SOAP form1', 'ok|<empty>');
        Observer.Expect('SOAP form2', 'ok|<empty>');
        Observer.Expect('SOAP form3', 'ok|<empty>');
        Observer.Expect('OData form1', 'ok|<empty>');
        Observer.Expect('OData form2', 'ok|<empty>');
        Observer.Expect('OData form3', 'ok|<empty>');
        Observer.Expect('ODataV4 form1', 'ok|<empty>');
        Observer.Expect('ODataV4 form2', 'ok|<empty>');
        Observer.Expect('ODataV4 form3', 'ok|<empty>');
        Observer.Expect('Api form1', 'ok|<empty>');
        Observer.Expect('Api form2', 'ok|<empty>');
        Observer.Expect('Api form3', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Page21_Record_Stored()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 21);
        Observer.Expect('SOAP form1', 'ok|<empty>');
        Observer.Expect('SOAP form2', 'ok|<empty>');
        Observer.Expect('SOAP form3', 'ok|<empty>');
        Observer.Expect('OData form1', 'ok|<empty>');
        Observer.Expect('OData form2', 'ok|<empty>');
        Observer.Expect('OData form3', 'ok|<empty>');
        Observer.Expect('ODataV4 form1', 'ok|<empty>');
        Observer.Expect('ODataV4 form2', 'ok|<empty>');
        Observer.Expect('ODataV4 form3', 'ok|<empty>');
        Observer.Expect('Api form1', 'ok|<empty>');
        Observer.Expect('Api form2', 'ok|<empty>');
        Observer.Expect('Api form3', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Page21_Record_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 2, 21);
        Observer.Expect('SOAP form1', 'ok|<empty>');
        Observer.Expect('SOAP form2', 'ok|<empty>');
        Observer.Expect('SOAP form3', 'ok|<empty>');
        Observer.Expect('OData form1', 'ok|<empty>');
        Observer.Expect('OData form2', 'ok|<empty>');
        Observer.Expect('OData form3', 'ok|<empty>');
        Observer.Expect('ODataV4 form1', 'ok|<empty>');
        Observer.Expect('ODataV4 form2', 'ok|<empty>');
        Observer.Expect('ODataV4 form3', 'ok|<empty>');
        Observer.Expect('Api form1', 'ok|<empty>');
        Observer.Expect('Api form2', 'ok|<empty>');
        Observer.Expect('Api form3', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Page21_RecordRef_GetTable_Stored()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 3, 21);
        Observer.Expect('SOAP form1', 'ok|<empty>');
        Observer.Expect('SOAP form2', 'ok|<empty>');
        Observer.Expect('SOAP form3', 'ok|<empty>');
        Observer.Expect('OData form1', 'ok|<empty>');
        Observer.Expect('OData form2', 'ok|<empty>');
        Observer.Expect('OData form3', 'ok|<empty>');
        Observer.Expect('ODataV4 form1', 'ok|<empty>');
        Observer.Expect('ODataV4 form2', 'ok|<empty>');
        Observer.Expect('ODataV4 form3', 'ok|<empty>');
        Observer.Expect('Api form1', 'ok|<empty>');
        Observer.Expect('Api form2', 'ok|<empty>');
        Observer.Expect('Api form3', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Page21_RecordRef_GetTable_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 4, 21);
        Observer.Expect('SOAP form1', 'ok|<empty>');
        Observer.Expect('SOAP form2', 'ok|<empty>');
        Observer.Expect('SOAP form3', 'ok|<empty>');
        Observer.Expect('OData form1', 'ok|<empty>');
        Observer.Expect('OData form2', 'ok|<empty>');
        Observer.Expect('OData form3', 'ok|<empty>');
        Observer.Expect('ODataV4 form1', 'ok|<empty>');
        Observer.Expect('ODataV4 form2', 'ok|<empty>');
        Observer.Expect('ODataV4 form3', 'ok|<empty>');
        Observer.Expect('Api form1', 'ok|<empty>');
        Observer.Expect('Api form2', 'ok|<empty>');
        Observer.Expect('Api form3', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Page21_RecordRef_Open()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 5, 21);
        Observer.Expect('SOAP form1', 'ok|<empty>');
        Observer.Expect('SOAP form2', 'ok|<empty>');
        Observer.Expect('SOAP form3', 'ok|<empty>');
        Observer.Expect('OData form1', 'ok|<empty>');
        Observer.Expect('OData form2', 'ok|<empty>');
        Observer.Expect('OData form3', 'ok|<empty>');
        Observer.Expect('ODataV4 form1', 'ok|<empty>');
        Observer.Expect('ODataV4 form2', 'ok|<empty>');
        Observer.Expect('ODataV4 form3', 'ok|<empty>');
        Observer.Expect('Api form1', 'ok|<empty>');
        Observer.Expect('Api form2', 'ok|<empty>');
        Observer.Expect('Api form3', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Page21_RecordRef_Open_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 6, 21);
        Observer.Expect('SOAP form1', 'ok|<empty>');
        Observer.Expect('SOAP form2', 'ok|<empty>');
        Observer.Expect('SOAP form3', 'ok|<empty>');
        Observer.Expect('OData form1', 'ok|<empty>');
        Observer.Expect('OData form2', 'ok|<empty>');
        Observer.Expect('OData form3', 'ok|<empty>');
        Observer.Expect('ODataV4 form1', 'ok|<empty>');
        Observer.Expect('ODataV4 form2', 'ok|<empty>');
        Observer.Expect('ODataV4 form3', 'ok|<empty>');
        Observer.Expect('Api form1', 'ok|<empty>');
        Observer.Expect('Api form2', 'ok|<empty>');
        Observer.Expect('Api form3', 'ok|<empty>');
        Observer.Verify();
    end;
}

codeunit 200182 "LT SO Svc Published"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "LT SO Svc Lib";

    [TryFunction]
    local procedure TryRecord(Form: Integer; Client: ClientType; OT: ObjectType; Id: Integer; var Header: Record "Sales Header"; var R: Text)
    begin
        case Form of
            1:
                R := GetUrl(Client, 'My Company', OT, Id, Header);
            2:
                R := GetUrl(Client, 'My Company', OT, Id, Header, false);
            3:
                R := GetUrl(Client, 'My Company', OT, Id, Header, true);
        end;
    end;

    [TryFunction]
    local procedure TryRef(Form: Integer; Client: ClientType; OT: ObjectType; Id: Integer; var RecRef: RecordRef; var R: Text)
    begin
        case Form of
            0:
                R := GetUrl(Client, 'My Company', OT, Id);
            1:
                R := GetUrl(Client, 'My Company', OT, Id, RecRef);
            2:
                R := GetUrl(Client, 'My Company', OT, Id, RecRef, false);
            3:
                R := GetUrl(Client, 'My Company', OT, Id, RecRef, true);
        end;
    end;

    // Kind 0: no record (4 arguments). 1: a RecordRef never opened. 2: opened, then closed. 3: RecordRef.Open(36). 4: RecordRef.Open(36, true).
    // 5: a stored Sales Header. 6: a temporary Sales Header.
    local procedure Cell(Kind: Integer; Form: Integer; Client: ClientType; OT: ObjectType; Id: Integer): Text
    var
        Stored: Record "Sales Header";
        Temp: Record "Sales Header" temporary;
        RecRef: RecordRef;
        R: Text;
        Done: Boolean;
    begin
        Stored."No." := 'A1';
        Temp."No." := 'A1';
        Temp.Insert();
        case Kind of
            2:
                begin
                    RecRef.Open(Database::"Sales Header");
                    RecRef.Close();
                end;
            3:
                RecRef.Open(Database::"Sales Header");
            4:
                RecRef.Open(Database::"Sales Header", true);
        end;
        ClearLastError();
        case Kind of
            5:
                Done := TryRecord(Form, Client, OT, Id, Stored, R);
            6:
                Done := TryRecord(Form, Client, OT, Id, Temp, R);
            else
                Done := TryRef(Form, Client, OT, Id, RecRef, R);
        end;
        if Done then
            exit(Lib.Show(R));
        exit(Lib.Failed());
    end;

    local procedure Run(var Observer: Codeunit "Probe Observer"; Kind: Integer; OT: ObjectType; Id: Integer)
    var
        Client: ClientType;
        Form: Integer;
        Clients: List of [ClientType];
    begin
        Clients.Add(ClientType::Web);
        Clients.Add(ClientType::SOAP);
        Clients.Add(ClientType::OData);
        Clients.Add(ClientType::ODataV4);
        Clients.Add(ClientType::Api);
        foreach Client in Clients do
            if Kind = 0 then
                Observer.Observe(Lib.ClientName(Client) + ' form0', Cell(0, 0, Client, OT, Id))
            else
                for Form := 1 to 3 do
                    Observer.Observe(Lib.ClientName(Client) + ' form' + Format(Form), Cell(Kind, Form, Client, OT, Id));
    end;

    [Test]
    procedure P42Published_NoRecord()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 0, ObjectType::Page, 42);
        Observer.Expect('Web form0', 'ok|http://<host>:48900/BC/?company=My%20Company&page=42');
        Observer.Expect('SOAP form0', 'ok|http://<host>:7047/BC/WS/My%20Company/Page/SalesOrder');
        Observer.Expect('OData form0', 'ok|http://<host>:7048/BC/ODataV4/Company(''My%20Company'')/SalesOrder');
        Observer.Expect('ODataV4 form0', 'ok|http://<host>:7048/BC/ODataV4/Company(''My%20Company'')/SalesOrder');
        Observer.Expect('Api form0', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure P42Published_RecordRef_Never()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, ObjectType::Page, 42);
        Observer.Expect('Web form1', 'ok|<empty>');
        Observer.Expect('Web form2', 'ok|<empty>');
        Observer.Expect('Web form3', 'ok|<empty>');
        Observer.Expect('SOAP form1', 'ok|<empty>');
        Observer.Expect('SOAP form2', 'ok|<empty>');
        Observer.Expect('SOAP form3', 'ok|<empty>');
        Observer.Expect('OData form1', 'ok|<empty>');
        Observer.Expect('OData form2', 'ok|<empty>');
        Observer.Expect('OData form3', 'ok|<empty>');
        Observer.Expect('ODataV4 form1', 'ok|<empty>');
        Observer.Expect('ODataV4 form2', 'ok|<empty>');
        Observer.Expect('ODataV4 form3', 'ok|<empty>');
        Observer.Expect('Api form1', 'ok|<empty>');
        Observer.Expect('Api form2', 'ok|<empty>');
        Observer.Expect('Api form3', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure P42Published_RecordRef_Closed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 2, ObjectType::Page, 42);
        Observer.Expect('Web form1', 'ok|<empty>');
        Observer.Expect('Web form2', 'ok|<empty>');
        Observer.Expect('Web form3', 'ok|<empty>');
        Observer.Expect('SOAP form1', 'ok|<empty>');
        Observer.Expect('SOAP form2', 'ok|<empty>');
        Observer.Expect('SOAP form3', 'ok|<empty>');
        Observer.Expect('OData form1', 'ok|<empty>');
        Observer.Expect('OData form2', 'ok|<empty>');
        Observer.Expect('OData form3', 'ok|<empty>');
        Observer.Expect('ODataV4 form1', 'ok|<empty>');
        Observer.Expect('ODataV4 form2', 'ok|<empty>');
        Observer.Expect('ODataV4 form3', 'ok|<empty>');
        Observer.Expect('Api form1', 'ok|<empty>');
        Observer.Expect('Api form2', 'ok|<empty>');
        Observer.Expect('Api form3', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure P42Published_RecordRef_Open()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 3, ObjectType::Page, 42);
        Observer.Expect('Web form1', 'ok|http://<host>:48900/BC/?company=My%20Company&page=42&bookmark=17%3bJAAAAACLAAAAAAJ7');
        Observer.Expect('Web form2', 'ok|http://<host>:48900/BC/?company=My%20Company&page=42&bookmark=17%3bJAAAAACLAAAAAAJ7');
        Observer.Expect('Web form3', 'ok|http://<host>:48900/BC/?company=My%20Company&page=42');
        Observer.Expect('SOAP form1', 'ok|<empty>');
        Observer.Expect('SOAP form2', 'ok|<empty>');
        Observer.Expect('SOAP form3', 'ok|<empty>');
        Observer.Expect('OData form1', 'ok|http://<host>:7048/BC/ODataV4/Company(''My%20Company'')/SalesOrder(Document_Type=''Quote'',No='''')');
        Observer.Expect('OData form2', 'ok|http://<host>:7048/BC/ODataV4/Company(''My%20Company'')/SalesOrder(Document_Type=''Quote'',No='''')');
        Observer.Expect('OData form3', 'ok|http://<host>:7048/BC/ODataV4/Company(''My%20Company'')/SalesOrder(Document_Type=''Quote'',No='''')?$filter=');
        Observer.Expect('ODataV4 form1', 'ok|http://<host>:7048/BC/ODataV4/Company(''My%20Company'')/SalesOrder(Document_Type=''Quote'',No='''')');
        Observer.Expect('ODataV4 form2', 'ok|http://<host>:7048/BC/ODataV4/Company(''My%20Company'')/SalesOrder(Document_Type=''Quote'',No='''')');
        Observer.Expect('ODataV4 form3', 'ok|http://<host>:7048/BC/ODataV4/Company(''My%20Company'')/SalesOrder(Document_Type=''Quote'',No='''')?$filter=');
        Observer.Expect('Api form1', 'ok|<empty>');
        Observer.Expect('Api form2', 'ok|<empty>');
        Observer.Expect('Api form3', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure P42Published_RecordRef_Open_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 4, ObjectType::Page, 42);
        Observer.Expect('Web form1', 'ok|http://<host>:48900/BC/?company=My%20Company&page=42&bookmark=17%3bJAAAAACLAAAAAAJ7');
        Observer.Expect('Web form2', 'ok|http://<host>:48900/BC/?company=My%20Company&page=42&bookmark=17%3bJAAAAACLAAAAAAJ7');
        Observer.Expect('Web form3', 'ok|http://<host>:48900/BC/?company=My%20Company&page=42');
        Observer.Expect('SOAP form1', 'ok|<empty>');
        Observer.Expect('SOAP form2', 'ok|<empty>');
        Observer.Expect('SOAP form3', 'ok|<empty>');
        Observer.Expect('OData form1', 'ok|http://<host>:7048/BC/ODataV4/Company(''My%20Company'')/SalesOrder(Document_Type=''Quote'',No='''')');
        Observer.Expect('OData form2', 'ok|http://<host>:7048/BC/ODataV4/Company(''My%20Company'')/SalesOrder(Document_Type=''Quote'',No='''')');
        Observer.Expect('OData form3', 'ok|http://<host>:7048/BC/ODataV4/Company(''My%20Company'')/SalesOrder(Document_Type=''Quote'',No='''')?$filter=');
        Observer.Expect('ODataV4 form1', 'ok|http://<host>:7048/BC/ODataV4/Company(''My%20Company'')/SalesOrder(Document_Type=''Quote'',No='''')');
        Observer.Expect('ODataV4 form2', 'ok|http://<host>:7048/BC/ODataV4/Company(''My%20Company'')/SalesOrder(Document_Type=''Quote'',No='''')');
        Observer.Expect('ODataV4 form3', 'ok|http://<host>:7048/BC/ODataV4/Company(''My%20Company'')/SalesOrder(Document_Type=''Quote'',No='''')?$filter=');
        Observer.Expect('Api form1', 'ok|<empty>');
        Observer.Expect('Api form2', 'ok|<empty>');
        Observer.Expect('Api form3', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure P42Published_Record_Stored()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 5, ObjectType::Page, 42);
        Observer.Expect('Web form1', 'ok|http://<host>:48900/BC/?company=My%20Company&page=42&bookmark=21%3bJAAAAACLAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web form2', 'ok|http://<host>:48900/BC/?company=My%20Company&page=42&bookmark=21%3bJAAAAACLAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web form3', 'ok|http://<host>:48900/BC/?company=My%20Company&page=42');
        Observer.Expect('SOAP form1', 'ok|<empty>');
        Observer.Expect('SOAP form2', 'ok|<empty>');
        Observer.Expect('SOAP form3', 'ok|<empty>');
        Observer.Expect('OData form1', 'ok|http://<host>:7048/BC/ODataV4/Company(''My%20Company'')/SalesOrder(Document_Type=''Quote'',No=''A1'')');
        Observer.Expect('OData form2', 'ok|http://<host>:7048/BC/ODataV4/Company(''My%20Company'')/SalesOrder(Document_Type=''Quote'',No=''A1'')');
        Observer.Expect('OData form3', 'ok|http://<host>:7048/BC/ODataV4/Company(''My%20Company'')/SalesOrder(Document_Type=''Quote'',No=''A1'')?$filter=');
        Observer.Expect('ODataV4 form1', 'ok|http://<host>:7048/BC/ODataV4/Company(''My%20Company'')/SalesOrder(Document_Type=''Quote'',No=''A1'')');
        Observer.Expect('ODataV4 form2', 'ok|http://<host>:7048/BC/ODataV4/Company(''My%20Company'')/SalesOrder(Document_Type=''Quote'',No=''A1'')');
        Observer.Expect('ODataV4 form3', 'ok|http://<host>:7048/BC/ODataV4/Company(''My%20Company'')/SalesOrder(Document_Type=''Quote'',No=''A1'')?$filter=');
        Observer.Expect('Api form1', 'ok|<empty>');
        Observer.Expect('Api form2', 'ok|<empty>');
        Observer.Expect('Api form3', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure P42Published_Record_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 6, ObjectType::Page, 42);
        Observer.Expect('Web form1', 'ok|http://<host>:48900/BC/?company=My%20Company&page=42&bookmark=21%3bJAAAAACLAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web form2', 'ok|http://<host>:48900/BC/?company=My%20Company&page=42&bookmark=21%3bJAAAAACLAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web form3', 'ok|http://<host>:48900/BC/?company=My%20Company&page=42');
        Observer.Expect('SOAP form1', 'ok|<empty>');
        Observer.Expect('SOAP form2', 'ok|<empty>');
        Observer.Expect('SOAP form3', 'ok|<empty>');
        Observer.Expect('OData form1', 'ok|http://<host>:7048/BC/ODataV4/Company(''My%20Company'')/SalesOrder(Document_Type=''Quote'',No=''A1'')');
        Observer.Expect('OData form2', 'ok|http://<host>:7048/BC/ODataV4/Company(''My%20Company'')/SalesOrder(Document_Type=''Quote'',No=''A1'')');
        Observer.Expect('OData form3', 'ok|http://<host>:7048/BC/ODataV4/Company(''My%20Company'')/SalesOrder(Document_Type=''Quote'',No=''A1'')?$filter=');
        Observer.Expect('ODataV4 form1', 'ok|http://<host>:7048/BC/ODataV4/Company(''My%20Company'')/SalesOrder(Document_Type=''Quote'',No=''A1'')');
        Observer.Expect('ODataV4 form2', 'ok|http://<host>:7048/BC/ODataV4/Company(''My%20Company'')/SalesOrder(Document_Type=''Quote'',No=''A1'')');
        Observer.Expect('ODataV4 form3', 'ok|http://<host>:7048/BC/ODataV4/Company(''My%20Company'')/SalesOrder(Document_Type=''Quote'',No=''A1'')?$filter=');
        Observer.Expect('Api form1', 'ok|<empty>');
        Observer.Expect('Api form2', 'ok|<empty>');
        Observer.Expect('Api form3', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure P43NotPublished_NoRecord()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 0, ObjectType::Page, 43);
        Observer.Expect('Web form0', 'ok|http://<host>:48900/BC/?company=My%20Company&page=43');
        Observer.Expect('SOAP form0', 'ok|<empty>');
        Observer.Expect('OData form0', 'ok|<empty>');
        Observer.Expect('ODataV4 form0', 'ok|<empty>');
        Observer.Expect('Api form0', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure P43NotPublished_RecordRef_Never()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, ObjectType::Page, 43);
        Observer.Expect('Web form1', 'ok|<empty>');
        Observer.Expect('Web form2', 'ok|<empty>');
        Observer.Expect('Web form3', 'ok|<empty>');
        Observer.Expect('SOAP form1', 'ok|<empty>');
        Observer.Expect('SOAP form2', 'ok|<empty>');
        Observer.Expect('SOAP form3', 'ok|<empty>');
        Observer.Expect('OData form1', 'ok|<empty>');
        Observer.Expect('OData form2', 'ok|<empty>');
        Observer.Expect('OData form3', 'ok|<empty>');
        Observer.Expect('ODataV4 form1', 'ok|<empty>');
        Observer.Expect('ODataV4 form2', 'ok|<empty>');
        Observer.Expect('ODataV4 form3', 'ok|<empty>');
        Observer.Expect('Api form1', 'ok|<empty>');
        Observer.Expect('Api form2', 'ok|<empty>');
        Observer.Expect('Api form3', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure P43NotPublished_RecordRef_Closed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 2, ObjectType::Page, 43);
        Observer.Expect('Web form1', 'ok|<empty>');
        Observer.Expect('Web form2', 'ok|<empty>');
        Observer.Expect('Web form3', 'ok|<empty>');
        Observer.Expect('SOAP form1', 'ok|<empty>');
        Observer.Expect('SOAP form2', 'ok|<empty>');
        Observer.Expect('SOAP form3', 'ok|<empty>');
        Observer.Expect('OData form1', 'ok|<empty>');
        Observer.Expect('OData form2', 'ok|<empty>');
        Observer.Expect('OData form3', 'ok|<empty>');
        Observer.Expect('ODataV4 form1', 'ok|<empty>');
        Observer.Expect('ODataV4 form2', 'ok|<empty>');
        Observer.Expect('ODataV4 form3', 'ok|<empty>');
        Observer.Expect('Api form1', 'ok|<empty>');
        Observer.Expect('Api form2', 'ok|<empty>');
        Observer.Expect('Api form3', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure P43NotPublished_RecordRef_Open()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 3, ObjectType::Page, 43);
        Observer.Expect('Web form1', 'ok|http://<host>:48900/BC/?company=My%20Company&page=43&bookmark=17%3bJAAAAACLAAAAAAJ7');
        Observer.Expect('Web form2', 'ok|http://<host>:48900/BC/?company=My%20Company&page=43&bookmark=17%3bJAAAAACLAAAAAAJ7');
        Observer.Expect('Web form3', 'ok|http://<host>:48900/BC/?company=My%20Company&page=43');
        Observer.Expect('SOAP form1', 'ok|<empty>');
        Observer.Expect('SOAP form2', 'ok|<empty>');
        Observer.Expect('SOAP form3', 'ok|<empty>');
        Observer.Expect('OData form1', 'ok|<empty>');
        Observer.Expect('OData form2', 'ok|<empty>');
        Observer.Expect('OData form3', 'ok|<empty>');
        Observer.Expect('ODataV4 form1', 'ok|<empty>');
        Observer.Expect('ODataV4 form2', 'ok|<empty>');
        Observer.Expect('ODataV4 form3', 'ok|<empty>');
        Observer.Expect('Api form1', 'ok|<empty>');
        Observer.Expect('Api form2', 'ok|<empty>');
        Observer.Expect('Api form3', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure P43NotPublished_RecordRef_Open_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 4, ObjectType::Page, 43);
        Observer.Expect('Web form1', 'ok|http://<host>:48900/BC/?company=My%20Company&page=43&bookmark=17%3bJAAAAACLAAAAAAJ7');
        Observer.Expect('Web form2', 'ok|http://<host>:48900/BC/?company=My%20Company&page=43&bookmark=17%3bJAAAAACLAAAAAAJ7');
        Observer.Expect('Web form3', 'ok|http://<host>:48900/BC/?company=My%20Company&page=43');
        Observer.Expect('SOAP form1', 'ok|<empty>');
        Observer.Expect('SOAP form2', 'ok|<empty>');
        Observer.Expect('SOAP form3', 'ok|<empty>');
        Observer.Expect('OData form1', 'ok|<empty>');
        Observer.Expect('OData form2', 'ok|<empty>');
        Observer.Expect('OData form3', 'ok|<empty>');
        Observer.Expect('ODataV4 form1', 'ok|<empty>');
        Observer.Expect('ODataV4 form2', 'ok|<empty>');
        Observer.Expect('ODataV4 form3', 'ok|<empty>');
        Observer.Expect('Api form1', 'ok|<empty>');
        Observer.Expect('Api form2', 'ok|<empty>');
        Observer.Expect('Api form3', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure P43NotPublished_Record_Stored()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 5, ObjectType::Page, 43);
        Observer.Expect('Web form1', 'ok|http://<host>:48900/BC/?company=My%20Company&page=43&bookmark=21%3bJAAAAACLAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web form2', 'ok|http://<host>:48900/BC/?company=My%20Company&page=43&bookmark=21%3bJAAAAACLAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web form3', 'ok|http://<host>:48900/BC/?company=My%20Company&page=43');
        Observer.Expect('SOAP form1', 'ok|<empty>');
        Observer.Expect('SOAP form2', 'ok|<empty>');
        Observer.Expect('SOAP form3', 'ok|<empty>');
        Observer.Expect('OData form1', 'ok|<empty>');
        Observer.Expect('OData form2', 'ok|<empty>');
        Observer.Expect('OData form3', 'ok|<empty>');
        Observer.Expect('ODataV4 form1', 'ok|<empty>');
        Observer.Expect('ODataV4 form2', 'ok|<empty>');
        Observer.Expect('ODataV4 form3', 'ok|<empty>');
        Observer.Expect('Api form1', 'ok|<empty>');
        Observer.Expect('Api form2', 'ok|<empty>');
        Observer.Expect('Api form3', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure P43NotPublished_Record_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 6, ObjectType::Page, 43);
        Observer.Expect('Web form1', 'ok|http://<host>:48900/BC/?company=My%20Company&page=43&bookmark=21%3bJAAAAACLAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web form2', 'ok|http://<host>:48900/BC/?company=My%20Company&page=43&bookmark=21%3bJAAAAACLAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web form3', 'ok|http://<host>:48900/BC/?company=My%20Company&page=43');
        Observer.Expect('SOAP form1', 'ok|<empty>');
        Observer.Expect('SOAP form2', 'ok|<empty>');
        Observer.Expect('SOAP form3', 'ok|<empty>');
        Observer.Expect('OData form1', 'ok|<empty>');
        Observer.Expect('OData form2', 'ok|<empty>');
        Observer.Expect('OData form3', 'ok|<empty>');
        Observer.Expect('ODataV4 form1', 'ok|<empty>');
        Observer.Expect('ODataV4 form2', 'ok|<empty>');
        Observer.Expect('ODataV4 form3', 'ok|<empty>');
        Observer.Expect('Api form1', 'ok|<empty>');
        Observer.Expect('Api form2', 'ok|<empty>');
        Observer.Expect('Api form3', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Cu1801Published_NoRecord()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 0, ObjectType::Codeunit, 1801);
        Observer.Expect('Web form0', 'ok|<empty>');
        Observer.Expect('SOAP form0', 'ok|http://<host>:7047/BC/WS/My%20Company/Codeunit/CompanySetupService');
        Observer.Expect('OData form0', 'ok|<empty>');
        Observer.Expect('ODataV4 form0', 'ok|<empty>');
        Observer.Expect('Api form0', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Cu1801Published_RecordRef_Never()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, ObjectType::Codeunit, 1801);
        Observer.Expect('Web form1', 'ok|<empty>');
        Observer.Expect('Web form2', 'ok|<empty>');
        Observer.Expect('Web form3', 'ok|<empty>');
        Observer.Expect('SOAP form1', 'ok|<empty>');
        Observer.Expect('SOAP form2', 'ok|<empty>');
        Observer.Expect('SOAP form3', 'ok|<empty>');
        Observer.Expect('OData form1', 'ok|<empty>');
        Observer.Expect('OData form2', 'ok|<empty>');
        Observer.Expect('OData form3', 'ok|<empty>');
        Observer.Expect('ODataV4 form1', 'ok|<empty>');
        Observer.Expect('ODataV4 form2', 'ok|<empty>');
        Observer.Expect('ODataV4 form3', 'ok|<empty>');
        Observer.Expect('Api form1', 'ok|<empty>');
        Observer.Expect('Api form2', 'ok|<empty>');
        Observer.Expect('Api form3', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Cu1801Published_RecordRef_Closed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 2, ObjectType::Codeunit, 1801);
        Observer.Expect('Web form1', 'ok|<empty>');
        Observer.Expect('Web form2', 'ok|<empty>');
        Observer.Expect('Web form3', 'ok|<empty>');
        Observer.Expect('SOAP form1', 'ok|<empty>');
        Observer.Expect('SOAP form2', 'ok|<empty>');
        Observer.Expect('SOAP form3', 'ok|<empty>');
        Observer.Expect('OData form1', 'ok|<empty>');
        Observer.Expect('OData form2', 'ok|<empty>');
        Observer.Expect('OData form3', 'ok|<empty>');
        Observer.Expect('ODataV4 form1', 'ok|<empty>');
        Observer.Expect('ODataV4 form2', 'ok|<empty>');
        Observer.Expect('ODataV4 form3', 'ok|<empty>');
        Observer.Expect('Api form1', 'ok|<empty>');
        Observer.Expect('Api form2', 'ok|<empty>');
        Observer.Expect('Api form3', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Q100Published_NoRecord()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 0, ObjectType::Query, 100);
        Observer.Expect('Web form0', 'ok|http://<host>:48900/BC/?company=My%20Company&query=100');
        Observer.Expect('SOAP form0', 'ok|<empty>');
        Observer.Expect('OData form0', 'ok|http://<host>:7048/BC/ODataV4/Company(''My%20Company'')/TopCustomerOverview');
        Observer.Expect('ODataV4 form0', 'ok|http://<host>:7048/BC/ODataV4/Company(''My%20Company'')/TopCustomerOverview');
        Observer.Expect('Api form0', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Q100Published_RecordRef_Never()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, ObjectType::Query, 100);
        Observer.Expect('Web form1', 'ok|<empty>');
        Observer.Expect('Web form2', 'ok|<empty>');
        Observer.Expect('Web form3', 'ok|<empty>');
        Observer.Expect('SOAP form1', 'ok|<empty>');
        Observer.Expect('SOAP form2', 'ok|<empty>');
        Observer.Expect('SOAP form3', 'ok|<empty>');
        Observer.Expect('OData form1', 'ok|<empty>');
        Observer.Expect('OData form2', 'ok|<empty>');
        Observer.Expect('OData form3', 'ok|<empty>');
        Observer.Expect('ODataV4 form1', 'ok|<empty>');
        Observer.Expect('ODataV4 form2', 'ok|<empty>');
        Observer.Expect('ODataV4 form3', 'ok|<empty>');
        Observer.Expect('Api form1', 'ok|<empty>');
        Observer.Expect('Api form2', 'ok|<empty>');
        Observer.Expect('Api form3', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Q100Published_RecordRef_Closed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 2, ObjectType::Query, 100);
        Observer.Expect('Web form1', 'ok|<empty>');
        Observer.Expect('Web form2', 'ok|<empty>');
        Observer.Expect('Web form3', 'ok|<empty>');
        Observer.Expect('SOAP form1', 'ok|<empty>');
        Observer.Expect('SOAP form2', 'ok|<empty>');
        Observer.Expect('SOAP form3', 'ok|<empty>');
        Observer.Expect('OData form1', 'ok|<empty>');
        Observer.Expect('OData form2', 'ok|<empty>');
        Observer.Expect('OData form3', 'ok|<empty>');
        Observer.Expect('ODataV4 form1', 'ok|<empty>');
        Observer.Expect('ODataV4 form2', 'ok|<empty>');
        Observer.Expect('ODataV4 form3', 'ok|<empty>');
        Observer.Expect('Api form1', 'ok|<empty>');
        Observer.Expect('Api form2', 'ok|<empty>');
        Observer.Expect('Api form3', 'ok|<empty>');
        Observer.Verify();
    end;
}
