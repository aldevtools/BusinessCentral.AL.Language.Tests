// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-geturl-method
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/configure-server-instance
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe (al-runner issue 6924, runner pull request 10703): GetUrl with public base addresses whose host is on a limit: a label of 63 and of 64 characters, a host of 253 and of 254 characters. This app runs only in its own
//   CI job "BC GetUrl Bounds A", which sets through bc-linux's server_settings input (a run of 'a' is written as <N a>):
//     PublicWebBaseUrl=https://<63 a>.test/
//     PublicWinBaseUrl=https://<64 a>.test/
//     PublicSOAPBaseUrl=https://<63 a>.<63 a>.<63 a>.<61 a>/
//     PublicODataBaseUrl=https://<63 a>.<63 a>.<63 a>.<62 a>/
//   One cell is the address of GetUrl for each of the 11 client types, with no argument, with a company and with Page 21, so each setting is read by its own client types.
// BC versions: 27, 28, 29

codeunit 200140 "LT HBA Lib"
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

codeunit 200141 "LT HBA Base"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "LT HBA Lib";

    [Test]
    procedure Base_Default_To_Web()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Bases(Observer, 1, 3);
        Observer.Finish();
    end;

    [Test]
    procedure Base_SOAP_To_Api()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Bases(Observer, 4, 7);
        Observer.Finish();
    end;

    [Test]
    procedure Base_Current_To_Desktop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Bases(Observer, 8, 11);
        Observer.Finish();
    end;

    [Test]
    procedure Company_Default_To_Web()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Companies(Observer, 1, 3, 'My Company');
        Observer.Finish();
    end;

    [Test]
    procedure Company_SOAP_To_Api()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Companies(Observer, 4, 7, 'My Company');
        Observer.Finish();
    end;

    [Test]
    procedure Company_Current_To_Desktop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Companies(Observer, 8, 11, 'My Company');
        Observer.Finish();
    end;

    [Test]
    procedure Page21_Default_To_Web()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Objects(Observer, 1, 3, 'My Company', ObjectType::Page, 21);
        Observer.Finish();
    end;

    [Test]
    procedure Page21_SOAP_To_Api()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Objects(Observer, 4, 7, 'My Company', ObjectType::Page, 21);
        Observer.Finish();
    end;

    [Test]
    procedure Page21_Current_To_Desktop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Lib.Objects(Observer, 8, 11, 'My Company', ObjectType::Page, 21);
        Observer.Finish();
    end;
}
