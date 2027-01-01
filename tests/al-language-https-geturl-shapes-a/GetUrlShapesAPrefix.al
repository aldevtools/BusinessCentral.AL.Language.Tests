// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-geturl-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe (al-runner issue 6924, runner pull request 10703): the bookmark GetUrl appends for a record whose table number has a plus or a slash
//   in the first, second, third or fourth Base64 character (the first three bytes of the table number, low byte first, make those four
//   characters). Tables 196856 and 196860 (character 1), 253955 and 258051 (2), 8392452 and 12586756 (3), 4063236 and 4128772 (4) and a
//   plain table 200104. Each has the key No. Code[20] and the value A1. Set A settings of GetUrlShapesA.al.
// BC versions: 27, 28, 29

table 200104 "LT HS Pfx Control"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[50]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 196856 "LT HS Pfx Plus 1"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[50]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 196860 "LT HS Pfx Slash 1"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[50]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 253955 "LT HS Pfx Plus 2"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[50]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 258051 "LT HS Pfx Slash 2"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[50]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 8392452 "LT HS Pfx Plus 3"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[50]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 12586756 "LT HS Pfx Slash 3"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[50]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 4063236 "LT HS Pfx Plus 4"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[50]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 4128772 "LT HS Pfx Slash 4"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[50]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 200106 "LT HS Prefix"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "LT HS Lib";

    [TryFunction]
    local procedure TryRef(Client: ClientType; Company: Text; Form: Integer; var RecRef: RecordRef; var R: Text)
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

    local procedure RefUrl(Client: ClientType; Form: Integer; var RecRef: RecordRef): Text
    var
        R: Text;
    begin
        ClearLastError();
        if TryRef(Client, CompanyName(), Form, RecRef, R) then
            exit(Lib.Show(R));
        exit(Lib.Failed());
    end;

    // Default, Web, Current, Tablet and SOAP: the open RecordRef form, the Boolean forms with false and true.
    local procedure Show(TableNo: Integer; var Observer: Codeunit "Probe Observer")
    var
        RecRef: RecordRef;
        KeyRef: FieldRef;
    begin
        RecRef.Open(TableNo);
        KeyRef := RecRef.Field(1);
        KeyRef.Value := 'A1';
        Observer.Observe('Default recordref', RefUrl(ClientType::Default, 1, RecRef));
        Observer.Observe('Web recordref', RefUrl(ClientType::Web, 1, RecRef));
        Observer.Observe('Current recordref', RefUrl(ClientType::Current, 1, RecRef));
        Observer.Observe('Tablet recordref', RefUrl(ClientType::Tablet, 1, RecRef));
        Observer.Observe('SOAP recordref', RefUrl(ClientType::SOAP, 1, RecRef));
        Observer.Observe('Default recordref false', RefUrl(ClientType::Default, 2, RecRef));
        Observer.Observe('Web recordref false', RefUrl(ClientType::Web, 2, RecRef));
        Observer.Observe('Default recordref true', RefUrl(ClientType::Default, 3, RecRef));
        Observer.Observe('Web recordref true', RefUrl(ClientType::Web, 3, RecRef));
    end;


    [Test]
    procedure RecordRef_Control()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Show(200104, Observer);
        Observer.Expect('Default recordref', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&bookmark=15%3bqA0DAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web recordref', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bqA0DAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Current recordref', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bqA0DAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Tablet recordref', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bqA0DAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('SOAP recordref', 'ok|<empty>');
        Observer.Expect('Default recordref false', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&bookmark=15%3bqA0DAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web recordref false', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bqA0DAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Default recordref true', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21');
        Observer.Expect('Web recordref true', 'ok|https://s-web.test:1/?company=<Company>&page=21');
        Observer.Verify();
    end;


    [Test]
    procedure RecordRef_Plus_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Show(196856, Observer);
        Observer.Expect('Default recordref', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&bookmark=15%3b%2bAADAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web recordref', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3b%2bAADAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Current recordref', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3b%2bAADAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Tablet recordref', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>&page=21&bookmark=15%3b%2bAADAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('SOAP recordref', 'ok|<empty>');
        Observer.Expect('Default recordref false', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&bookmark=15%3b%2bAADAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web recordref false', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3b%2bAADAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Default recordref true', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21');
        Observer.Expect('Web recordref true', 'ok|https://s-web.test:1/?company=<Company>&page=21');
        Observer.Verify();
    end;


    [Test]
    procedure RecordRef_Slash_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Show(196860, Observer);
        Observer.Expect('Default recordref', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&bookmark=15%3b%2fAADAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web recordref', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3b%2fAADAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Current recordref', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3b%2fAADAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Tablet recordref', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>&page=21&bookmark=15%3b%2fAADAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('SOAP recordref', 'ok|<empty>');
        Observer.Expect('Default recordref false', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&bookmark=15%3b%2fAADAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web recordref false', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3b%2fAADAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Default recordref true', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21');
        Observer.Expect('Web recordref true', 'ok|https://s-web.test:1/?company=<Company>&page=21');
        Observer.Verify();
    end;


    [Test]
    procedure RecordRef_Plus_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Show(253955, Observer);
        Observer.Expect('Default recordref', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&bookmark=15%3bA%2bADAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web recordref', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bA%2bADAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Current recordref', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bA%2bADAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Tablet recordref', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bA%2bADAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('SOAP recordref', 'ok|<empty>');
        Observer.Expect('Default recordref false', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&bookmark=15%3bA%2bADAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web recordref false', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bA%2bADAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Default recordref true', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21');
        Observer.Expect('Web recordref true', 'ok|https://s-web.test:1/?company=<Company>&page=21');
        Observer.Verify();
    end;


    [Test]
    procedure RecordRef_Slash_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Show(258051, Observer);
        Observer.Expect('Default recordref', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&bookmark=15%3bA%2fADAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web recordref', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bA%2fADAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Current recordref', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bA%2fADAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Tablet recordref', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bA%2fADAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('SOAP recordref', 'ok|<empty>');
        Observer.Expect('Default recordref false', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&bookmark=15%3bA%2fADAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web recordref false', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bA%2fADAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Default recordref true', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21');
        Observer.Expect('Web recordref true', 'ok|https://s-web.test:1/?company=<Company>&page=21');
        Observer.Verify();
    end;


    [Test]
    procedure RecordRef_Plus_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Show(8392452, Observer);
        Observer.Expect('Default recordref', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&bookmark=15%3bBA%2bAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web recordref', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bBA%2bAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Current recordref', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bBA%2bAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Tablet recordref', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bBA%2bAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('SOAP recordref', 'ok|<empty>');
        Observer.Expect('Default recordref false', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&bookmark=15%3bBA%2bAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web recordref false', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bBA%2bAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Default recordref true', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21');
        Observer.Expect('Web recordref true', 'ok|https://s-web.test:1/?company=<Company>&page=21');
        Observer.Verify();
    end;


    [Test]
    procedure RecordRef_Slash_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Show(12586756, Observer);
        Observer.Expect('Default recordref', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&bookmark=15%3bBA%2fAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web recordref', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bBA%2fAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Current recordref', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bBA%2fAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Tablet recordref', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bBA%2fAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('SOAP recordref', 'ok|<empty>');
        Observer.Expect('Default recordref false', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&bookmark=15%3bBA%2fAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web recordref false', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bBA%2fAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Default recordref true', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21');
        Observer.Expect('Web recordref true', 'ok|https://s-web.test:1/?company=<Company>&page=21');
        Observer.Verify();
    end;


    [Test]
    procedure RecordRef_Plus_4()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Show(4063236, Observer);
        Observer.Expect('Default recordref', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&bookmark=15%3bBAA%2bAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web recordref', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bBAA%2bAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Current recordref', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bBAA%2bAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Tablet recordref', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bBAA%2bAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('SOAP recordref', 'ok|<empty>');
        Observer.Expect('Default recordref false', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&bookmark=15%3bBAA%2bAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web recordref false', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bBAA%2bAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Default recordref true', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21');
        Observer.Expect('Web recordref true', 'ok|https://s-web.test:1/?company=<Company>&page=21');
        Observer.Verify();
    end;


    [Test]
    procedure RecordRef_Slash_4()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Show(4128772, Observer);
        Observer.Expect('Default recordref', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&bookmark=15%3bBAA%2fAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web recordref', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bBAA%2fAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Current recordref', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bBAA%2fAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Tablet recordref', 'ok|ms-dynamicsnav://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bBAA%2fAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('SOAP recordref', 'ok|<empty>');
        Observer.Expect('Default recordref false', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&bookmark=15%3bBAA%2fAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web recordref false', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bBAA%2fAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Default recordref true', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21');
        Observer.Expect('Web recordref true', 'ok|https://s-web.test:1/?company=<Company>&page=21');
        Observer.Verify();
    end;


    [TryFunction]
    local procedure TryRecControl(Client: ClientType; Form: Integer; var Rec: Record "LT HS Pfx Control"; var R: Text)
    begin
        case Form of
            1:
                R := GetUrl(Client, CompanyName(), ObjectType::Page, 21, Rec);
            2:
                R := GetUrl(Client, CompanyName(), ObjectType::Page, 21, Rec, false);
        end;
    end;

    [Test]
    procedure Record_Control()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Pfx Control";
        R: Text;
    begin
        Rec.Init();
        Rec."No." := 'A1';
        ClearLastError();
        if TryRecControl(ClientType::Default, 1, Rec, R) then
            Observer.Observe('Default record', Lib.Show(R))
        else
            Observer.Observe('Default record', Lib.Failed());
        ClearLastError();
        if TryRecControl(ClientType::Web, 1, Rec, R) then
            Observer.Observe('Web record', Lib.Show(R))
        else
            Observer.Observe('Web record', Lib.Failed());
        ClearLastError();
        if TryRecControl(ClientType::Web, 2, Rec, R) then
            Observer.Observe('Web record false', Lib.Show(R))
        else
            Observer.Observe('Web record false', Lib.Failed());
        Observer.Expect('Default record', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&bookmark=15%3bqA0DAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web record', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bqA0DAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web record false', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bqA0DAAJ7%2f0EAMQ%3d%3d');
        Observer.Verify();
    end;


    [TryFunction]
    local procedure TryRecPlus_1(Client: ClientType; Form: Integer; var Rec: Record "LT HS Pfx Plus 1"; var R: Text)
    begin
        case Form of
            1:
                R := GetUrl(Client, CompanyName(), ObjectType::Page, 21, Rec);
            2:
                R := GetUrl(Client, CompanyName(), ObjectType::Page, 21, Rec, false);
        end;
    end;

    [Test]
    procedure Record_Plus_1()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Pfx Plus 1";
        R: Text;
    begin
        Rec.Init();
        Rec."No." := 'A1';
        ClearLastError();
        if TryRecPlus_1(ClientType::Default, 1, Rec, R) then
            Observer.Observe('Default record', Lib.Show(R))
        else
            Observer.Observe('Default record', Lib.Failed());
        ClearLastError();
        if TryRecPlus_1(ClientType::Web, 1, Rec, R) then
            Observer.Observe('Web record', Lib.Show(R))
        else
            Observer.Observe('Web record', Lib.Failed());
        ClearLastError();
        if TryRecPlus_1(ClientType::Web, 2, Rec, R) then
            Observer.Observe('Web record false', Lib.Show(R))
        else
            Observer.Observe('Web record false', Lib.Failed());
        Observer.Expect('Default record', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&bookmark=15%3b%2bAADAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web record', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3b%2bAADAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web record false', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3b%2bAADAAJ7%2f0EAMQ%3d%3d');
        Observer.Verify();
    end;


    [TryFunction]
    local procedure TryRecSlash_1(Client: ClientType; Form: Integer; var Rec: Record "LT HS Pfx Slash 1"; var R: Text)
    begin
        case Form of
            1:
                R := GetUrl(Client, CompanyName(), ObjectType::Page, 21, Rec);
            2:
                R := GetUrl(Client, CompanyName(), ObjectType::Page, 21, Rec, false);
        end;
    end;

    [Test]
    procedure Record_Slash_1()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Pfx Slash 1";
        R: Text;
    begin
        Rec.Init();
        Rec."No." := 'A1';
        ClearLastError();
        if TryRecSlash_1(ClientType::Default, 1, Rec, R) then
            Observer.Observe('Default record', Lib.Show(R))
        else
            Observer.Observe('Default record', Lib.Failed());
        ClearLastError();
        if TryRecSlash_1(ClientType::Web, 1, Rec, R) then
            Observer.Observe('Web record', Lib.Show(R))
        else
            Observer.Observe('Web record', Lib.Failed());
        ClearLastError();
        if TryRecSlash_1(ClientType::Web, 2, Rec, R) then
            Observer.Observe('Web record false', Lib.Show(R))
        else
            Observer.Observe('Web record false', Lib.Failed());
        Observer.Expect('Default record', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&bookmark=15%3b%2fAADAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web record', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3b%2fAADAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web record false', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3b%2fAADAAJ7%2f0EAMQ%3d%3d');
        Observer.Verify();
    end;


    [TryFunction]
    local procedure TryRecPlus_2(Client: ClientType; Form: Integer; var Rec: Record "LT HS Pfx Plus 2"; var R: Text)
    begin
        case Form of
            1:
                R := GetUrl(Client, CompanyName(), ObjectType::Page, 21, Rec);
            2:
                R := GetUrl(Client, CompanyName(), ObjectType::Page, 21, Rec, false);
        end;
    end;

    [Test]
    procedure Record_Plus_2()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Pfx Plus 2";
        R: Text;
    begin
        Rec.Init();
        Rec."No." := 'A1';
        ClearLastError();
        if TryRecPlus_2(ClientType::Default, 1, Rec, R) then
            Observer.Observe('Default record', Lib.Show(R))
        else
            Observer.Observe('Default record', Lib.Failed());
        ClearLastError();
        if TryRecPlus_2(ClientType::Web, 1, Rec, R) then
            Observer.Observe('Web record', Lib.Show(R))
        else
            Observer.Observe('Web record', Lib.Failed());
        ClearLastError();
        if TryRecPlus_2(ClientType::Web, 2, Rec, R) then
            Observer.Observe('Web record false', Lib.Show(R))
        else
            Observer.Observe('Web record false', Lib.Failed());
        Observer.Expect('Default record', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&bookmark=15%3bA%2bADAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web record', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bA%2bADAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web record false', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bA%2bADAAJ7%2f0EAMQ%3d%3d');
        Observer.Verify();
    end;


    [TryFunction]
    local procedure TryRecSlash_2(Client: ClientType; Form: Integer; var Rec: Record "LT HS Pfx Slash 2"; var R: Text)
    begin
        case Form of
            1:
                R := GetUrl(Client, CompanyName(), ObjectType::Page, 21, Rec);
            2:
                R := GetUrl(Client, CompanyName(), ObjectType::Page, 21, Rec, false);
        end;
    end;

    [Test]
    procedure Record_Slash_2()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Pfx Slash 2";
        R: Text;
    begin
        Rec.Init();
        Rec."No." := 'A1';
        ClearLastError();
        if TryRecSlash_2(ClientType::Default, 1, Rec, R) then
            Observer.Observe('Default record', Lib.Show(R))
        else
            Observer.Observe('Default record', Lib.Failed());
        ClearLastError();
        if TryRecSlash_2(ClientType::Web, 1, Rec, R) then
            Observer.Observe('Web record', Lib.Show(R))
        else
            Observer.Observe('Web record', Lib.Failed());
        ClearLastError();
        if TryRecSlash_2(ClientType::Web, 2, Rec, R) then
            Observer.Observe('Web record false', Lib.Show(R))
        else
            Observer.Observe('Web record false', Lib.Failed());
        Observer.Expect('Default record', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&bookmark=15%3bA%2fADAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web record', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bA%2fADAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web record false', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bA%2fADAAJ7%2f0EAMQ%3d%3d');
        Observer.Verify();
    end;


    [TryFunction]
    local procedure TryRecPlus_3(Client: ClientType; Form: Integer; var Rec: Record "LT HS Pfx Plus 3"; var R: Text)
    begin
        case Form of
            1:
                R := GetUrl(Client, CompanyName(), ObjectType::Page, 21, Rec);
            2:
                R := GetUrl(Client, CompanyName(), ObjectType::Page, 21, Rec, false);
        end;
    end;

    [Test]
    procedure Record_Plus_3()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Pfx Plus 3";
        R: Text;
    begin
        Rec.Init();
        Rec."No." := 'A1';
        ClearLastError();
        if TryRecPlus_3(ClientType::Default, 1, Rec, R) then
            Observer.Observe('Default record', Lib.Show(R))
        else
            Observer.Observe('Default record', Lib.Failed());
        ClearLastError();
        if TryRecPlus_3(ClientType::Web, 1, Rec, R) then
            Observer.Observe('Web record', Lib.Show(R))
        else
            Observer.Observe('Web record', Lib.Failed());
        ClearLastError();
        if TryRecPlus_3(ClientType::Web, 2, Rec, R) then
            Observer.Observe('Web record false', Lib.Show(R))
        else
            Observer.Observe('Web record false', Lib.Failed());
        Observer.Expect('Default record', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&bookmark=15%3bBA%2bAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web record', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bBA%2bAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web record false', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bBA%2bAAAJ7%2f0EAMQ%3d%3d');
        Observer.Verify();
    end;


    [TryFunction]
    local procedure TryRecSlash_3(Client: ClientType; Form: Integer; var Rec: Record "LT HS Pfx Slash 3"; var R: Text)
    begin
        case Form of
            1:
                R := GetUrl(Client, CompanyName(), ObjectType::Page, 21, Rec);
            2:
                R := GetUrl(Client, CompanyName(), ObjectType::Page, 21, Rec, false);
        end;
    end;

    [Test]
    procedure Record_Slash_3()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Pfx Slash 3";
        R: Text;
    begin
        Rec.Init();
        Rec."No." := 'A1';
        ClearLastError();
        if TryRecSlash_3(ClientType::Default, 1, Rec, R) then
            Observer.Observe('Default record', Lib.Show(R))
        else
            Observer.Observe('Default record', Lib.Failed());
        ClearLastError();
        if TryRecSlash_3(ClientType::Web, 1, Rec, R) then
            Observer.Observe('Web record', Lib.Show(R))
        else
            Observer.Observe('Web record', Lib.Failed());
        ClearLastError();
        if TryRecSlash_3(ClientType::Web, 2, Rec, R) then
            Observer.Observe('Web record false', Lib.Show(R))
        else
            Observer.Observe('Web record false', Lib.Failed());
        Observer.Expect('Default record', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&bookmark=15%3bBA%2fAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web record', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bBA%2fAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web record false', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bBA%2fAAAJ7%2f0EAMQ%3d%3d');
        Observer.Verify();
    end;


    [TryFunction]
    local procedure TryRecPlus_4(Client: ClientType; Form: Integer; var Rec: Record "LT HS Pfx Plus 4"; var R: Text)
    begin
        case Form of
            1:
                R := GetUrl(Client, CompanyName(), ObjectType::Page, 21, Rec);
            2:
                R := GetUrl(Client, CompanyName(), ObjectType::Page, 21, Rec, false);
        end;
    end;

    [Test]
    procedure Record_Plus_4()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Pfx Plus 4";
        R: Text;
    begin
        Rec.Init();
        Rec."No." := 'A1';
        ClearLastError();
        if TryRecPlus_4(ClientType::Default, 1, Rec, R) then
            Observer.Observe('Default record', Lib.Show(R))
        else
            Observer.Observe('Default record', Lib.Failed());
        ClearLastError();
        if TryRecPlus_4(ClientType::Web, 1, Rec, R) then
            Observer.Observe('Web record', Lib.Show(R))
        else
            Observer.Observe('Web record', Lib.Failed());
        ClearLastError();
        if TryRecPlus_4(ClientType::Web, 2, Rec, R) then
            Observer.Observe('Web record false', Lib.Show(R))
        else
            Observer.Observe('Web record false', Lib.Failed());
        Observer.Expect('Default record', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&bookmark=15%3bBAA%2bAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web record', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bBAA%2bAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web record false', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bBAA%2bAAJ7%2f0EAMQ%3d%3d');
        Observer.Verify();
    end;


    [TryFunction]
    local procedure TryRecSlash_4(Client: ClientType; Form: Integer; var Rec: Record "LT HS Pfx Slash 4"; var R: Text)
    begin
        case Form of
            1:
                R := GetUrl(Client, CompanyName(), ObjectType::Page, 21, Rec);
            2:
                R := GetUrl(Client, CompanyName(), ObjectType::Page, 21, Rec, false);
        end;
    end;

    [Test]
    procedure Record_Slash_4()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Pfx Slash 4";
        R: Text;
    begin
        Rec.Init();
        Rec."No." := 'A1';
        ClearLastError();
        if TryRecSlash_4(ClientType::Default, 1, Rec, R) then
            Observer.Observe('Default record', Lib.Show(R))
        else
            Observer.Observe('Default record', Lib.Failed());
        ClearLastError();
        if TryRecSlash_4(ClientType::Web, 1, Rec, R) then
            Observer.Observe('Web record', Lib.Show(R))
        else
            Observer.Observe('Web record', Lib.Failed());
        ClearLastError();
        if TryRecSlash_4(ClientType::Web, 2, Rec, R) then
            Observer.Observe('Web record false', Lib.Show(R))
        else
            Observer.Observe('Web record false', Lib.Failed());
        Observer.Expect('Default record', 'ok|https://s-win.test:79/BC/<Company>/runpage?page=21&bookmark=15%3bBAA%2fAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web record', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bBAA%2fAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Web record false', 'ok|https://s-web.test:1/?company=<Company>&page=21&bookmark=15%3bBAA%2fAAJ7%2f0EAMQ%3d%3d');
        Observer.Verify();
    end;

}
