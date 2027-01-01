// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-geturl-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe (al-runner issue 6924, runner pull request 10703): GetUrl(Client, Company, Page, 21, Record | RecordRef [, UseFilters]) on the set A
//   settings of GetUrlShapesA.al: a closed RecordRef; the RecordRef forms with a Boolean; Integer, two-field and mixed primary keys; filters on
//   an Integer field, on two fields, with wildcards, ranges and other characters.
// BC versions: 27, 28, 29

table 200100 "LT HS Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[50]) { }
        field(3; Qty; Integer) { }
        field(4; Cat; Code[10]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 200101 "LT HS Int Key"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Name; Text[50]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

table 200102 "LT HS Two Code Key"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Part A"; Code[20]) { }
        field(2; "Part B"; Code[20]) { }
        field(3; Name; Text[50]) { }
    }

    keys
    {
        key(PK; "Part A", "Part B") { Clustered = true; }
    }
}

table 200103 "LT HS Code Int Key"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Part A"; Code[20]) { }
        field(2; "Part N"; Integer) { }
        field(3; Name; Text[50]) { }
    }

    keys
    {
        key(PK; "Part A", "Part N") { Clustered = true; }
    }
}

codeunit 200103 "LT HS Closed RecordRef"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryRef(Form: Integer; Client: ClientType; Company: Text; var RecRef: RecordRef; var R: Text)
    begin
        case Form of
            1:
                R := GetUrl(Client, Company, ObjectType::Page, 21, RecRef);
            2:
                R := GetUrl(Client, Company, ObjectType::Page, 21, RecRef, false);
            3:
                R := GetUrl(Client, Company, ObjectType::Page, 21, RecRef, true);
        end;
    end;

    var
        Lib: Codeunit "LT HS Lib";

    // State 1: a RecordRef never opened. State 2: opened, then closed. State 3: open, on a record with key A1. State 4: open, no values set.
    local procedure Ref(State: Integer; Form: Integer; Client: ClientType; Company: Text): Text
    var
        RecRef: RecordRef;
        Row: Record "LT HS Row";
        R: Text;
    begin
        case State of
            2:
                begin
                    RecRef.Open(Database::"LT HS Row");
                    RecRef.Close();
                end;
            3:
                begin
                    Row.Init();
                    Row."No." := 'A1';
                    Row.Name := 'Alpha';
                    RecRef.GetTable(Row);
                end;
            4:
                RecRef.Open(Database::"LT HS Row");
        end;
        ClearLastError();
        if TryRef(Form, Client, Company, RecRef, R) then
            exit(Lib.Show(R));
        exit(Lib.Failed());
    end;

    local procedure Run(State: Integer; Form: Integer; FromIdx: Integer; ToIdx: Integer; Company: Text; var Observer: Codeunit "Probe Observer")
    var
        i: Integer;
    begin
        for i := FromIdx to ToIdx do
            Observer.Observe(Lib.ClientName(i), Ref(State, Form, Lib.ClientOf(i), Company));
    end;

    [Test]
    procedure NeverOpened_5Args_Default_To_Web()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 1, 1, 3, 'My Company', Observer);
        Observer.Expect('Default', 'ok|<empty>');
        Observer.Expect('Windows', 'ok|<empty>');
        Observer.Expect('Web', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure NeverOpened_5Args_SOAP_To_Api()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 1, 4, 7, 'My Company', Observer);
        Observer.Expect('SOAP', 'ok|<empty>');
        Observer.Expect('OData', 'ok|<empty>');
        Observer.Expect('ODataV4', 'ok|<empty>');
        Observer.Expect('Api', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure NeverOpened_5Args_Current_To_Desktop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 1, 8, 11, 'My Company', Observer);
        Observer.Expect('Current', 'ok|<empty>');
        Observer.Expect('Tablet', 'ok|<empty>');
        Observer.Expect('Phone', 'ok|<empty>');
        Observer.Expect('Desktop', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure NeverOpened_5Args_NoCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 1, 1, 1, '', Observer);
        Run(1, 1, 3, 3, '', Observer);
        Observer.Expect('Default', 'ok|<empty>');
        Observer.Expect('Web', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Closed_5Args_Default_To_Web()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 1, 1, 3, 'My Company', Observer);
        Observer.Expect('Default', 'ok|<empty>');
        Observer.Expect('Windows', 'ok|<empty>');
        Observer.Expect('Web', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Closed_5Args_SOAP_To_Api()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 1, 4, 7, 'My Company', Observer);
        Observer.Expect('SOAP', 'ok|<empty>');
        Observer.Expect('OData', 'ok|<empty>');
        Observer.Expect('ODataV4', 'ok|<empty>');
        Observer.Expect('Api', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Closed_5Args_Current_To_Desktop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 1, 8, 11, 'My Company', Observer);
        Observer.Expect('Current', 'ok|<empty>');
        Observer.Expect('Tablet', 'ok|<empty>');
        Observer.Expect('Phone', 'ok|<empty>');
        Observer.Expect('Desktop', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure NeverOpened_False_Default_To_Web()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 2, 1, 3, 'My Company', Observer);
        Observer.Expect('Default', 'ok|<empty>');
        Observer.Expect('Windows', 'ok|<empty>');
        Observer.Expect('Web', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure NeverOpened_False_SOAP_To_Api()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 2, 4, 7, 'My Company', Observer);
        Observer.Expect('SOAP', 'ok|<empty>');
        Observer.Expect('OData', 'ok|<empty>');
        Observer.Expect('ODataV4', 'ok|<empty>');
        Observer.Expect('Api', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure NeverOpened_True_Default_To_Web()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 3, 1, 3, 'My Company', Observer);
        Observer.Expect('Default', 'ok|<empty>');
        Observer.Expect('Windows', 'ok|<empty>');
        Observer.Expect('Web', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure NeverOpened_True_SOAP_To_Api()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 3, 4, 7, 'My Company', Observer);
        Observer.Expect('SOAP', 'ok|<empty>');
        Observer.Expect('OData', 'ok|<empty>');
        Observer.Expect('ODataV4', 'ok|<empty>');
        Observer.Expect('Api', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Closed_False_Default_To_Web()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 2, 1, 3, 'My Company', Observer);
        Observer.Expect('Default', 'ok|<empty>');
        Observer.Expect('Windows', 'ok|<empty>');
        Observer.Expect('Web', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Closed_True_Default_To_Web()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 3, 1, 3, 'My Company', Observer);
        Observer.Expect('Default', 'ok|<empty>');
        Observer.Expect('Windows', 'ok|<empty>');
        Observer.Expect('Web', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Open_False_Default_To_Web()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 2, 1, 3, 'My Company', Observer);
        Observer.Expect('Default', 'ok|https://s-win.test:79/BC/My%20Company/runpage?page=21&bookmark=15%3bpA0DAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Windows', 'ok|https://s-win.test:79/BC/My%20Company/runpage?page=21&bookmark=15%3bpA0DAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web', 'ok|https://s-web.test:1/?company=My%20Company&page=21&bookmark=15%3bpA0DAAJ7%2f0EAMQ%3d%3d');
        Observer.Verify();
    end;

    [Test]
    procedure Open_False_SOAP_To_Api()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 2, 4, 7, 'My Company', Observer);
        Observer.Expect('SOAP', 'ok|<empty>');
        Observer.Expect('OData', 'ok|<empty>');
        Observer.Expect('ODataV4', 'ok|<empty>');
        Observer.Expect('Api', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Open_False_Current_To_Desktop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 2, 8, 11, 'My Company', Observer);
        Observer.Expect('Current', 'ok|https://s-web.test:1/?company=My%20Company&page=21&bookmark=15%3bpA0DAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Tablet', 'ok|ms-dynamicsnav://s-web.test:1/?company=My%20Company&page=21&bookmark=15%3bpA0DAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Phone', 'ok|ms-dynamicsnav://s-web.test:1/?company=My%20Company&page=21&bookmark=15%3bpA0DAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Desktop', 'ok|ms-dynamicsnav://s-web.test:1/?company=My%20Company&page=21&bookmark=15%3bpA0DAAJ7%2f0EAMQ%3d%3d');
        Observer.Verify();
    end;

    [Test]
    procedure Open_True_Default_To_Web()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 3, 1, 3, 'My Company', Observer);
        Observer.Expect('Default', 'ok|https://s-win.test:79/BC/My%20Company/runpage?page=21');
        Observer.Expect('Windows', 'ok|https://s-win.test:79/BC/My%20Company/runpage?page=21');
        Observer.Expect('Web', 'ok|https://s-web.test:1/?company=My%20Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Open_True_SOAP_To_Api()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 3, 4, 7, 'My Company', Observer);
        Observer.Expect('SOAP', 'ok|<empty>');
        Observer.Expect('OData', 'ok|<empty>');
        Observer.Expect('ODataV4', 'ok|<empty>');
        Observer.Expect('Api', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Open_True_Current_To_Desktop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 3, 8, 11, 'My Company', Observer);
        Observer.Expect('Current', 'ok|https://s-web.test:1/?company=My%20Company&page=21');
        Observer.Expect('Tablet', 'ok|ms-dynamicsnav://s-web.test:1/?company=My%20Company&page=21');
        Observer.Expect('Phone', 'ok|ms-dynamicsnav://s-web.test:1/?company=My%20Company&page=21');
        Observer.Expect('Desktop', 'ok|ms-dynamicsnav://s-web.test:1/?company=My%20Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure OpenNoKeyValues_5Args_Default_Web_Tablet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 1, 1, 1, 'My Company', Observer);
        Run(4, 1, 3, 3, 'My Company', Observer);
        Run(4, 1, 9, 9, 'My Company', Observer);
        Observer.Expect('Default', 'ok|https://s-win.test:79/BC/My%20Company/runpage?page=21&bookmark=11%3bpA0DAAJ7');
        Observer.Expect('Web', 'ok|https://s-web.test:1/?company=My%20Company&page=21&bookmark=11%3bpA0DAAJ7');
        Observer.Expect('Tablet', 'ok|ms-dynamicsnav://s-web.test:1/?company=My%20Company&page=21&bookmark=11%3bpA0DAAJ7');
        Observer.Verify();
    end;
}

codeunit 200104 "LT HS Key Shapes"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "LT HS Lib";

    [TryFunction]
    local procedure TryInt(Form: Integer; Client: ClientType; var Rec: Record "LT HS Int Key"; var R: Text)
    begin
        case Form of
            1:
                R := GetUrl(Client, CompanyName(), ObjectType::Page, 21, Rec);
            2:
                R := GetUrl(Client, CompanyName(), ObjectType::Page, 21, Rec, false);
            3:
                R := GetUrl(Client, CompanyName(), ObjectType::Page, 21, Rec, true);
        end;
    end;

    [TryFunction]
    local procedure TryTwo(Form: Integer; Client: ClientType; var Rec: Record "LT HS Two Code Key"; var R: Text)
    begin
        case Form of
            1:
                R := GetUrl(Client, CompanyName(), ObjectType::Page, 21, Rec);
            2:
                R := GetUrl(Client, CompanyName(), ObjectType::Page, 21, Rec, false);
            3:
                R := GetUrl(Client, CompanyName(), ObjectType::Page, 21, Rec, true);
        end;
    end;

    [TryFunction]
    local procedure TryMixed(Form: Integer; Client: ClientType; var Rec: Record "LT HS Code Int Key"; var R: Text)
    begin
        case Form of
            1:
                R := GetUrl(Client, CompanyName(), ObjectType::Page, 21, Rec);
            2:
                R := GetUrl(Client, CompanyName(), ObjectType::Page, 21, Rec, false);
            3:
                R := GetUrl(Client, CompanyName(), ObjectType::Page, 21, Rec, true);
        end;
    end;

    local procedure IntKeyUrl(Form: Integer; Client: ClientType; var Rec: Record "LT HS Int Key"): Text
    var
        R: Text;
    begin
        ClearLastError();
        if TryInt(Form, Client, Rec, R) then
            exit(Lib.Show(R));
        exit(Lib.Failed());
    end;

    local procedure TwoKeyUrl(Form: Integer; Client: ClientType; var Rec: Record "LT HS Two Code Key"): Text
    var
        R: Text;
    begin
        ClearLastError();
        if TryTwo(Form, Client, Rec, R) then
            exit(Lib.Show(R));
        exit(Lib.Failed());
    end;

    local procedure MixedKeyUrl(Form: Integer; Client: ClientType; var Rec: Record "LT HS Code Int Key"): Text
    var
        R: Text;
    begin
        ClearLastError();
        if TryMixed(Form, Client, Rec, R) then
            exit(Lib.Show(R));
        exit(Lib.Failed());
    end;

    local procedure Clients(Index: Integer): Integer
    begin
        case Index of
            1:
                exit(1);
            2:
                exit(3);
            3:
                exit(4);
            4:
                exit(7);
            5:
                exit(9);
        end;
    end;

    [Test]
    procedure IntegerKey()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Int Key";
        i: Integer;
    begin
        Rec.Init();
        Rec."Entry No." := 17;
        Rec.Name := 'Alpha';
        for i := 1 to 5 do begin
            Observer.Observe(Lib.ClientName(Clients(i)) + ' record', IntKeyUrl(1, Lib.ClientOf(Clients(i)), Rec));
            Observer.Observe(Lib.ClientName(Clients(i)) + ' false', IntKeyUrl(2, Lib.ClientOf(Clients(i)), Rec));
            Observer.Observe(Lib.ClientName(Clients(i)) + ' true', IntKeyUrl(3, Lib.ClientOf(Clients(i)), Rec));
        end;
        Observer.Expect('Default record', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&bookmark=12%3bpQ0DAACHEQ%3d%3d');
        Observer.Expect('Default false', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&bookmark=12%3bpQ0DAACHEQ%3d%3d');
        Observer.Expect('Default true', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21');
        Observer.Expect('Web record', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=12%3bpQ0DAACHEQ%3d%3d');
        Observer.Expect('Web false', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=12%3bpQ0DAACHEQ%3d%3d');
        Observer.Expect('Web true', 'ok|https://s-web.test:1/?company=<Company>&page=21');
        Observer.Expect('SOAP record', 'ok|<empty>');
        Observer.Expect('SOAP false', 'ok|<empty>');
        Observer.Expect('SOAP true', 'ok|<empty>');
        Observer.Expect('Api record', 'ok|<empty>');
        Observer.Expect('Api false', 'ok|<empty>');
        Observer.Expect('Api true', 'ok|<empty>');
        Observer.Expect('Tablet record', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>&page=21&bookmark=12%3bpQ0DAACHEQ%3d%3d');
        Observer.Expect('Tablet false', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>&page=21&bookmark=12%3bpQ0DAACHEQ%3d%3d');
        Observer.Expect('Tablet true', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure IntegerKey_Filter()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Int Key";
        i: Integer;
    begin
        Rec.Init();
        Rec."Entry No." := 17;
        Rec.Name := 'Alpha';
        Rec.SetRange("Entry No.", 17);
        for i := 1 to 2 do
            Observer.Observe(Lib.ClientName(Clients(i)) + ' true, key filter', IntKeyUrl(3, Lib.ClientOf(Clients(i)), Rec));
        Rec.SetRange("Entry No.");
        Rec.SetRange(Name, 'Alpha');
        for i := 1 to 2 do
            Observer.Observe(Lib.ClientName(Clients(i)) + ' true, text filter', IntKeyUrl(3, Lib.ClientOf(Clients(i)), Rec));
        Observer.Expect('Default true, key filter', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&$filter=%27Entry%20No.%27%20IS%20%2717%27');
        Observer.Expect('Web true, key filter', 'ok|https://s-web.test:1/?company=<Company>&page=21&filter=%27Entry%20No.%27%20IS%20%2717%27');
        Observer.Expect('Default true, text filter', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&$filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('Web true, text filter', 'ok|https://s-web.test:1/?company=<Company>&page=21&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Verify();
    end;

    [Test]
    procedure IntegerKey_Zero_And_Negative()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Int Key";
    begin
        Rec.Init();
        Observer.Observe('Default zero', IntKeyUrl(1, ClientType::Default, Rec));
        Observer.Observe('Web zero', IntKeyUrl(1, ClientType::Web, Rec));
        Rec."Entry No." := -5;
        Observer.Observe('Default negative', IntKeyUrl(1, ClientType::Default, Rec));
        Observer.Observe('Web negative', IntKeyUrl(1, ClientType::Web, Rec));
        Rec."Entry No." := 2147483647;
        Observer.Observe('Default max', IntKeyUrl(1, ClientType::Default, Rec));
        Observer.Observe('Web max', IntKeyUrl(1, ClientType::Web, Rec));
        Observer.Expect('Default zero', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&bookmark=12%3bpQ0DAACH');
        Observer.Expect('Web zero', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=12%3bpQ0DAACH');
        Observer.Expect('Default negative', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&bookmark=12%3bpQ0DAACH%2b%2f%2f%2f%2fw%3d%3d');
        Observer.Expect('Web negative', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=12%3bpQ0DAACH%2b%2f%2f%2f%2fw%3d%3d');
        Observer.Expect('Default max', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&bookmark=12%3bpQ0DAACH%2f%2f%2f%2ffw%3d%3d');
        Observer.Expect('Web max', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=12%3bpQ0DAACH%2f%2f%2f%2ffw%3d%3d');
        Observer.Verify();
    end;

    [Test]
    procedure TwoCodeKey()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Two Code Key";
        i: Integer;
    begin
        Rec.Init();
        Rec."Part A" := 'A1';
        Rec."Part B" := 'B2';
        Rec.Name := 'Alpha';
        for i := 1 to 5 do begin
            Observer.Observe(Lib.ClientName(Clients(i)) + ' record', TwoKeyUrl(1, Lib.ClientOf(Clients(i)), Rec));
            Observer.Observe(Lib.ClientName(Clients(i)) + ' false', TwoKeyUrl(2, Lib.ClientOf(Clients(i)), Rec));
            Observer.Observe(Lib.ClientName(Clients(i)) + ' true', TwoKeyUrl(3, Lib.ClientOf(Clients(i)), Rec));
        end;
        Observer.Expect('Default record', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&bookmark=24%3bpg0DAAJ7%2f0EAMQAAAAJ7%2f0IAMg%3d%3d');
        Observer.Expect('Default false', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&bookmark=24%3bpg0DAAJ7%2f0EAMQAAAAJ7%2f0IAMg%3d%3d');
        Observer.Expect('Default true', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21');
        Observer.Expect('Web record', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=24%3bpg0DAAJ7%2f0EAMQAAAAJ7%2f0IAMg%3d%3d');
        Observer.Expect('Web false', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=24%3bpg0DAAJ7%2f0EAMQAAAAJ7%2f0IAMg%3d%3d');
        Observer.Expect('Web true', 'ok|https://s-web.test:1/?company=<Company>&page=21');
        Observer.Expect('SOAP record', 'ok|<empty>');
        Observer.Expect('SOAP false', 'ok|<empty>');
        Observer.Expect('SOAP true', 'ok|<empty>');
        Observer.Expect('Api record', 'ok|<empty>');
        Observer.Expect('Api false', 'ok|<empty>');
        Observer.Expect('Api true', 'ok|<empty>');
        Observer.Expect('Tablet record', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>&page=21&bookmark=24%3bpg0DAAJ7%2f0EAMQAAAAJ7%2f0IAMg%3d%3d');
        Observer.Expect('Tablet false', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>&page=21&bookmark=24%3bpg0DAAJ7%2f0EAMQAAAAJ7%2f0IAMg%3d%3d');
        Observer.Expect('Tablet true', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure TwoCodeKey_Filter()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Two Code Key";
        i: Integer;
    begin
        Rec.Init();
        Rec."Part A" := 'A1';
        Rec."Part B" := 'B2';
        Rec.Name := 'Alpha';
        Rec.SetRange("Part A", 'A1');
        for i := 1 to 2 do
            Observer.Observe(Lib.ClientName(Clients(i)) + ' true, first key field filter', TwoKeyUrl(3, Lib.ClientOf(Clients(i)), Rec));
        Rec.SetRange("Part B", 'B2');
        for i := 1 to 2 do
            Observer.Observe(Lib.ClientName(Clients(i)) + ' true, both key field filters', TwoKeyUrl(3, Lib.ClientOf(Clients(i)), Rec));
        Rec.Reset();
        Rec.SetRange(Name, 'Alpha');
        for i := 1 to 2 do
            Observer.Observe(Lib.ClientName(Clients(i)) + ' true, text filter', TwoKeyUrl(3, Lib.ClientOf(Clients(i)), Rec));
        Observer.Expect('Default true, first key field filter', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&$filter=%27Part%20A%27%20IS%20%27A1%27');
        Observer.Expect('Web true, first key field filter', 'ok|https://s-web.test:1/?company=<Company>&page=21&filter=%27Part%20A%27%20IS%20%27A1%27');
        Observer.Expect('Default true, both key field filters', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&$filter=%27Part%20A%27%20IS%20%27A1%27%20AND%20%27Part%20B%27%20IS%20%27B2%27');
        Observer.Expect('Web true, both key field filters', 'ok|https://s-web.test:1/?company=<Company>&page=21&filter=%27Part%20A%27%20IS%20%27A1%27%20AND%20%27Part%20B%27%20IS%20%27B2%27');
        Observer.Expect('Default true, text filter', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&$filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('Web true, text filter', 'ok|https://s-web.test:1/?company=<Company>&page=21&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Verify();
    end;

    [Test]
    procedure CodeIntegerKey()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Code Int Key";
        i: Integer;
    begin
        Rec.Init();
        Rec."Part A" := 'A1';
        Rec."Part N" := 3;
        Rec.Name := 'Alpha';
        for i := 1 to 5 do begin
            Observer.Observe(Lib.ClientName(Clients(i)) + ' record', MixedKeyUrl(1, Lib.ClientOf(Clients(i)), Rec));
            Observer.Observe(Lib.ClientName(Clients(i)) + ' false', MixedKeyUrl(2, Lib.ClientOf(Clients(i)), Rec));
            Observer.Observe(Lib.ClientName(Clients(i)) + ' true', MixedKeyUrl(3, Lib.ClientOf(Clients(i)), Rec));
        end;
        Rec.SetRange("Part N", 3);
        for i := 1 to 2 do
            Observer.Observe(Lib.ClientName(Clients(i)) + ' true, integer key field filter', MixedKeyUrl(3, Lib.ClientOf(Clients(i)), Rec));
        Observer.Expect('Default record', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&bookmark=21%3bpw0DAAJ7%2f0EAMQAAAACHAw%3d%3d');
        Observer.Expect('Default false', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&bookmark=21%3bpw0DAAJ7%2f0EAMQAAAACHAw%3d%3d');
        Observer.Expect('Default true', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21');
        Observer.Expect('Web record', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=21%3bpw0DAAJ7%2f0EAMQAAAACHAw%3d%3d');
        Observer.Expect('Web false', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=21%3bpw0DAAJ7%2f0EAMQAAAACHAw%3d%3d');
        Observer.Expect('Web true', 'ok|https://s-web.test:1/?company=<Company>&page=21');
        Observer.Expect('SOAP record', 'ok|<empty>');
        Observer.Expect('SOAP false', 'ok|<empty>');
        Observer.Expect('SOAP true', 'ok|<empty>');
        Observer.Expect('Api record', 'ok|<empty>');
        Observer.Expect('Api false', 'ok|<empty>');
        Observer.Expect('Api true', 'ok|<empty>');
        Observer.Expect('Tablet record', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>&page=21&bookmark=21%3bpw0DAAJ7%2f0EAMQAAAACHAw%3d%3d');
        Observer.Expect('Tablet false', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>&page=21&bookmark=21%3bpw0DAAJ7%2f0EAMQAAAACHAw%3d%3d');
        Observer.Expect('Tablet true', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>&page=21');
        Observer.Expect('Default true, integer key field filter', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&$filter=%27Part%20N%27%20IS%20%273%27');
        Observer.Expect('Web true, integer key field filter', 'ok|https://s-web.test:1/?company=<Company>&page=21&filter=%27Part%20N%27%20IS%20%273%27');
        Observer.Verify();
    end;
}

codeunit 200105 "LT HS Filter Shapes"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "LT HS Lib";

    [TryFunction]
    local procedure TryRow(Form: Integer; Client: ClientType; var Rec: Record "LT HS Row"; var R: Text)
    begin
        case Form of
            1:
                R := GetUrl(Client, CompanyName(), ObjectType::Page, 21, Rec);
            3:
                R := GetUrl(Client, CompanyName(), ObjectType::Page, 21, Rec, true);
        end;
    end;

    local procedure RowUrl(Form: Integer; Client: ClientType; var Rec: Record "LT HS Row"): Text
    var
        R: Text;
    begin
        ClearLastError();
        if TryRow(Form, Client, Rec, R) then
            exit(Lib.Show(R));
        exit(Lib.Failed());
    end;

    local procedure Fresh(var Rec: Record "LT HS Row")
    begin
        Rec.Reset();
        Rec.Init();
        Rec."No." := 'A1';
        Rec.Name := 'Alpha';
        Rec.Qty := 5;
        Rec.Cat := 'X1';
    end;

    // Default, Windows, Web, Current, Tablet and SOAP with UseFilters true.
    local procedure Show(Label: Text; var Rec: Record "LT HS Row"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe(Label + ' Default', RowUrl(3, ClientType::Default, Rec));
        Observer.Observe(Label + ' Windows', RowUrl(3, ClientType::Windows, Rec));
        Observer.Observe(Label + ' Web', RowUrl(3, ClientType::Web, Rec));
        Observer.Observe(Label + ' Current', RowUrl(3, ClientType::Current, Rec));
        Observer.Observe(Label + ' Tablet', RowUrl(3, ClientType::Tablet, Rec));
        Observer.Observe(Label + ' SOAP', RowUrl(3, ClientType::SOAP, Rec));
    end;

    [Test]
    procedure Text_Field()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Row";
    begin
        Fresh(Rec);
        Rec.SetRange(Name, 'Alpha');
        Show('text equal', Rec, Observer);
        Observer.Expect('text equal Default', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&$filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('text equal Windows', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&$filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('text equal Web', 'ok|https://s-web.test:1/?company=<Company>&page=21&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('text equal Current', 'ok|https://s-web.test:1/?company=<Company>&page=21&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('text equal Tablet', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>&page=21&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('text equal SOAP', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Integer_Field()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Row";
    begin
        Fresh(Rec);
        Rec.SetRange(Qty, 5);
        Show('integer equal', Rec, Observer);
        Rec.SetRange(Qty, 3, 7);
        Show('integer range', Rec, Observer);
        Observer.Expect('integer equal Default', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&$filter=%27Qty%27%20IS%20%275%27');
        Observer.Expect('integer equal Windows', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&$filter=%27Qty%27%20IS%20%275%27');
        Observer.Expect('integer equal Web', 'ok|https://s-web.test:1/?company=<Company>&page=21&filter=%27Qty%27%20IS%20%275%27');
        Observer.Expect('integer equal Current', 'ok|https://s-web.test:1/?company=<Company>&page=21&filter=%27Qty%27%20IS%20%275%27');
        Observer.Expect('integer equal Tablet', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>&page=21&filter=%27Qty%27%20IS%20%275%27');
        Observer.Expect('integer equal SOAP', 'ok|<empty>');
        Observer.Expect('integer range Default', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&$filter=%27Qty%27%20IS%20%273..7%27');
        Observer.Expect('integer range Windows', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&$filter=%27Qty%27%20IS%20%273..7%27');
        Observer.Expect('integer range Web', 'ok|https://s-web.test:1/?company=<Company>&page=21&filter=%27Qty%27%20IS%20%273..7%27');
        Observer.Expect('integer range Current', 'ok|https://s-web.test:1/?company=<Company>&page=21&filter=%27Qty%27%20IS%20%273..7%27');
        Observer.Expect('integer range Tablet', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>&page=21&filter=%27Qty%27%20IS%20%273..7%27');
        Observer.Expect('integer range SOAP', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Integer_Field_Other()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Row";
    begin
        Fresh(Rec);
        Rec.SetFilter(Qty, '>%1', 4);
        Show('integer greater', Rec, Observer);
        Rec.SetFilter(Qty, '<>%1', 4);
        Show('integer not equal', Rec, Observer);
        Observer.Expect('integer greater Default', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&$filter=%27Qty%27%20IS%20%27%3E4%27');
        Observer.Expect('integer greater Windows', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&$filter=%27Qty%27%20IS%20%27%3E4%27');
        Observer.Expect('integer greater Web', 'ok|https://s-web.test:1/?company=<Company>&page=21&filter=%27Qty%27%20IS%20%27%3E4%27');
        Observer.Expect('integer greater Current', 'ok|https://s-web.test:1/?company=<Company>&page=21&filter=%27Qty%27%20IS%20%27%3E4%27');
        Observer.Expect('integer greater Tablet', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>&page=21&filter=%27Qty%27%20IS%20%27%3E4%27');
        Observer.Expect('integer greater SOAP', 'ok|<empty>');
        Observer.Expect('integer not equal Default', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&$filter=%27Qty%27%20IS%20%27%3C%3E4%27');
        Observer.Expect('integer not equal Windows', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&$filter=%27Qty%27%20IS%20%27%3C%3E4%27');
        Observer.Expect('integer not equal Web', 'ok|https://s-web.test:1/?company=<Company>&page=21&filter=%27Qty%27%20IS%20%27%3C%3E4%27');
        Observer.Expect('integer not equal Current', 'ok|https://s-web.test:1/?company=<Company>&page=21&filter=%27Qty%27%20IS%20%27%3C%3E4%27');
        Observer.Expect('integer not equal Tablet', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>&page=21&filter=%27Qty%27%20IS%20%27%3C%3E4%27');
        Observer.Expect('integer not equal SOAP', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Two_Fields()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Row";
    begin
        Fresh(Rec);
        Rec.SetRange(Name, 'Alpha');
        Rec.SetRange(Qty, 5);
        Show('text and integer', Rec, Observer);
        Rec.Reset();
        Rec.SetRange(Name, 'Alpha');
        Rec.SetRange(Cat, 'X1');
        Show('text and code', Rec, Observer);
        Observer.Expect('text and integer Default', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&$filter=%27Name%27%20IS%20%27Alpha%27%20AND%20%27Qty%27%20IS%20%275%27');
        Observer.Expect('text and integer Windows', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&$filter=%27Name%27%20IS%20%27Alpha%27%20AND%20%27Qty%27%20IS%20%275%27');
        Observer.Expect('text and integer Web', 'ok|https://s-web.test:1/?company=<Company>&page=21&filter=%27Name%27%20IS%20%27Alpha%27%20AND%20%27Qty%27%20IS%20%275%27');
        Observer.Expect('text and integer Current', 'ok|https://s-web.test:1/?company=<Company>&page=21&filter=%27Name%27%20IS%20%27Alpha%27%20AND%20%27Qty%27%20IS%20%275%27');
        Observer.Expect('text and integer Tablet', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>&page=21&filter=%27Name%27%20IS%20%27Alpha%27%20AND%20%27Qty%27%20IS%20%275%27');
        Observer.Expect('text and integer SOAP', 'ok|<empty>');
        Observer.Expect('text and code Default', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&$filter=%27Name%27%20IS%20%27Alpha%27%20AND%20%27Cat%27%20IS%20%27X1%27');
        Observer.Expect('text and code Windows', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&$filter=%27Name%27%20IS%20%27Alpha%27%20AND%20%27Cat%27%20IS%20%27X1%27');
        Observer.Expect('text and code Web', 'ok|https://s-web.test:1/?company=<Company>&page=21&filter=%27Name%27%20IS%20%27Alpha%27%20AND%20%27Cat%27%20IS%20%27X1%27');
        Observer.Expect('text and code Current', 'ok|https://s-web.test:1/?company=<Company>&page=21&filter=%27Name%27%20IS%20%27Alpha%27%20AND%20%27Cat%27%20IS%20%27X1%27');
        Observer.Expect('text and code Tablet', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>&page=21&filter=%27Name%27%20IS%20%27Alpha%27%20AND%20%27Cat%27%20IS%20%27X1%27');
        Observer.Expect('text and code SOAP', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Code_Field_And_Key_Field()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Row";
    begin
        Fresh(Rec);
        Rec.SetRange(Cat, 'X1');
        Show('code', Rec, Observer);
        Rec.Reset();
        Rec.SetRange("No.", 'A1');
        Show('key field', Rec, Observer);
        Observer.Expect('code Default', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&$filter=%27Cat%27%20IS%20%27X1%27');
        Observer.Expect('code Windows', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&$filter=%27Cat%27%20IS%20%27X1%27');
        Observer.Expect('code Web', 'ok|https://s-web.test:1/?company=<Company>&page=21&filter=%27Cat%27%20IS%20%27X1%27');
        Observer.Expect('code Current', 'ok|https://s-web.test:1/?company=<Company>&page=21&filter=%27Cat%27%20IS%20%27X1%27');
        Observer.Expect('code Tablet', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>&page=21&filter=%27Cat%27%20IS%20%27X1%27');
        Observer.Expect('code SOAP', 'ok|<empty>');
        Observer.Expect('key field Default', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&$filter=%27No.%27%20IS%20%27A1%27');
        Observer.Expect('key field Windows', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&$filter=%27No.%27%20IS%20%27A1%27');
        Observer.Expect('key field Web', 'ok|https://s-web.test:1/?company=<Company>&page=21&filter=%27No.%27%20IS%20%27A1%27');
        Observer.Expect('key field Current', 'ok|https://s-web.test:1/?company=<Company>&page=21&filter=%27No.%27%20IS%20%27A1%27');
        Observer.Expect('key field Tablet', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>&page=21&filter=%27No.%27%20IS%20%27A1%27');
        Observer.Expect('key field SOAP', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Wildcards()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Row";
    begin
        Fresh(Rec);
        Rec.SetFilter(Name, 'A*');
        Show('prefix wildcard', Rec, Observer);
        Rec.SetFilter(Name, '*lph*');
        Show('inner wildcard', Rec, Observer);
        Observer.Expect('prefix wildcard Default', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&$filter=%27Name%27%20IS%20%27A%2A%27');
        Observer.Expect('prefix wildcard Windows', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&$filter=%27Name%27%20IS%20%27A%2A%27');
        Observer.Expect('prefix wildcard Web', 'ok|https://s-web.test:1/?company=<Company>&page=21&filter=%27Name%27%20IS%20%27A%2A%27');
        Observer.Expect('prefix wildcard Current', 'ok|https://s-web.test:1/?company=<Company>&page=21&filter=%27Name%27%20IS%20%27A%2A%27');
        Observer.Expect('prefix wildcard Tablet', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>&page=21&filter=%27Name%27%20IS%20%27A%2A%27');
        Observer.Expect('prefix wildcard SOAP', 'ok|<empty>');
        Observer.Expect('inner wildcard Default', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&$filter=%27Name%27%20IS%20%27%2Alph%2A%27');
        Observer.Expect('inner wildcard Windows', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&$filter=%27Name%27%20IS%20%27%2Alph%2A%27');
        Observer.Expect('inner wildcard Web', 'ok|https://s-web.test:1/?company=<Company>&page=21&filter=%27Name%27%20IS%20%27%2Alph%2A%27');
        Observer.Expect('inner wildcard Current', 'ok|https://s-web.test:1/?company=<Company>&page=21&filter=%27Name%27%20IS%20%27%2Alph%2A%27');
        Observer.Expect('inner wildcard Tablet', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>&page=21&filter=%27Name%27%20IS%20%27%2Alph%2A%27');
        Observer.Expect('inner wildcard SOAP', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Ranges_And_Operators()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Row";
    begin
        Fresh(Rec);
        Rec.SetFilter(Name, 'A..C');
        Show('text range', Rec, Observer);
        Rec.SetFilter(Name, '<>Beta');
        Show('text not equal', Rec, Observer);
        Rec.SetFilter(Name, 'Alpha|Beta');
        Show('text or', Rec, Observer);
        Observer.Expect('text range Default', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&$filter=%27Name%27%20IS%20%27A..C%27');
        Observer.Expect('text range Windows', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&$filter=%27Name%27%20IS%20%27A..C%27');
        Observer.Expect('text range Web', 'ok|https://s-web.test:1/?company=<Company>&page=21&filter=%27Name%27%20IS%20%27A..C%27');
        Observer.Expect('text range Current', 'ok|https://s-web.test:1/?company=<Company>&page=21&filter=%27Name%27%20IS%20%27A..C%27');
        Observer.Expect('text range Tablet', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>&page=21&filter=%27Name%27%20IS%20%27A..C%27');
        Observer.Expect('text range SOAP', 'ok|<empty>');
        Observer.Expect('text not equal Default', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&$filter=%27Name%27%20IS%20%27%3C%3EBeta%27');
        Observer.Expect('text not equal Windows', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&$filter=%27Name%27%20IS%20%27%3C%3EBeta%27');
        Observer.Expect('text not equal Web', 'ok|https://s-web.test:1/?company=<Company>&page=21&filter=%27Name%27%20IS%20%27%3C%3EBeta%27');
        Observer.Expect('text not equal Current', 'ok|https://s-web.test:1/?company=<Company>&page=21&filter=%27Name%27%20IS%20%27%3C%3EBeta%27');
        Observer.Expect('text not equal Tablet', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>&page=21&filter=%27Name%27%20IS%20%27%3C%3EBeta%27');
        Observer.Expect('text not equal SOAP', 'ok|<empty>');
        Observer.Expect('text or Default', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&$filter=%27Name%27%20IS%20%27Alpha%7CBeta%27');
        Observer.Expect('text or Windows', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&$filter=%27Name%27%20IS%20%27Alpha%7CBeta%27');
        Observer.Expect('text or Web', 'ok|https://s-web.test:1/?company=<Company>&page=21&filter=%27Name%27%20IS%20%27Alpha%7CBeta%27');
        Observer.Expect('text or Current', 'ok|https://s-web.test:1/?company=<Company>&page=21&filter=%27Name%27%20IS%20%27Alpha%7CBeta%27');
        Observer.Expect('text or Tablet', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>&page=21&filter=%27Name%27%20IS%20%27Alpha%7CBeta%27');
        Observer.Expect('text or SOAP', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Characters_Blank()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Row";
    begin
        Fresh(Rec);
        Rec.SetRange(Name, 'Alpha Beta');
        Show('blank', Rec, Observer);
        Observer.Expect('blank Default', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&$filter=%27Name%27%20IS%20%27Alpha%20Beta%27');
        Observer.Expect('blank Windows', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&$filter=%27Name%27%20IS%20%27Alpha%20Beta%27');
        Observer.Expect('blank Web', 'ok|https://s-web.test:1/?company=<Company>&page=21&filter=%27Name%27%20IS%20%27Alpha%20Beta%27');
        Observer.Expect('blank Current', 'ok|https://s-web.test:1/?company=<Company>&page=21&filter=%27Name%27%20IS%20%27Alpha%20Beta%27');
        Observer.Expect('blank Tablet', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>&page=21&filter=%27Name%27%20IS%20%27Alpha%20Beta%27');
        Observer.Expect('blank SOAP', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Characters_Ampersand()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Row";
    begin
        Fresh(Rec);
        Rec.SetRange(Name, 'A&B');
        Show('ampersand', Rec, Observer);
        Observer.Expect('ampersand Default', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&$filter=%27Name%27%20IS%20%27%27%27A%26B%27%27%27');
        Observer.Expect('ampersand Windows', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&$filter=%27Name%27%20IS%20%27%27%27A%26B%27%27%27');
        Observer.Expect('ampersand Web', 'ok|https://s-web.test:1/?company=<Company>&page=21&filter=%27Name%27%20IS%20%27%27%27A%26B%27%27%27');
        Observer.Expect('ampersand Current', 'ok|https://s-web.test:1/?company=<Company>&page=21&filter=%27Name%27%20IS%20%27%27%27A%26B%27%27%27');
        Observer.Expect('ampersand Tablet', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>&page=21&filter=%27Name%27%20IS%20%27%27%27A%26B%27%27%27');
        Observer.Expect('ampersand SOAP', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Characters_Letters_And_Digit()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Row";
    begin
        Fresh(Rec);
        Rec.SetRange(Name, 'Alpha1');
        Show('letters and digit', Rec, Observer);
        Observer.Expect('letters and digit Default', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&$filter=%27Name%27%20IS%20%27Alpha1%27');
        Observer.Expect('letters and digit Windows', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&$filter=%27Name%27%20IS%20%27Alpha1%27');
        Observer.Expect('letters and digit Web', 'ok|https://s-web.test:1/?company=<Company>&page=21&filter=%27Name%27%20IS%20%27Alpha1%27');
        Observer.Expect('letters and digit Current', 'ok|https://s-web.test:1/?company=<Company>&page=21&filter=%27Name%27%20IS%20%27Alpha1%27');
        Observer.Expect('letters and digit Tablet', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>&page=21&filter=%27Name%27%20IS%20%27Alpha1%27');
        Observer.Expect('letters and digit SOAP', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure No_Filter_And_Marked_Only()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Row";
    begin
        Fresh(Rec);
        Show('no filter', Rec, Observer);
        Rec.SetRange(Name, 'Alpha');
        Observer.Observe('Default record form, text filter', RowUrl(1, ClientType::Default, Rec));
        Observer.Observe('Web record form, text filter', RowUrl(1, ClientType::Web, Rec));
        Observer.Expect('no filter Default', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21');
        Observer.Expect('no filter Windows', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21');
        Observer.Expect('no filter Web', 'ok|https://s-web.test:1/?company=<Company>&page=21');
        Observer.Expect('no filter Current', 'ok|https://s-web.test:1/?company=<Company>&page=21');
        Observer.Expect('no filter Tablet', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>&page=21');
        Observer.Expect('no filter SOAP', 'ok|<empty>');
        Observer.Expect('Default record form, text filter', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&bookmark=15%3bpA0DAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web record form, text filter', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bpA0DAAJ7%2f0EAMQ%3d%3d');
        Observer.Verify();
    end;
}
