// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-geturl-clienttype-string-objecttype-integer-recordref-boolean-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own tables 83670 to 83672, helper codeunit 83679 and test codeunits 83675 to 83678
// Probe: al-runner issue 6924 (a partner suite), follow-up of GetUrlRecordStates.al and GetUrlGuidCodeValues.al. Measured on BC 27.5, 28.5 and 29.0; every value below is identical on the three.
// Facts, one test codeunit each:
//   GUM Missing Ids (83675): GetUrl(Client, 'My Company', ObjectType, Id, RecordRef | Record [, UseFilters]) with an id that no object has (99999, 2147483647, -5) for Report, Table,
//     Codeunit, Query, XMLport and Page, on Web, Default and Windows. A Page with a positive id that no page has gives the URL of an existing page (the bookmark of the key at the
//     current position); a Page with -5 and every other object type, with any of the three ids, gives the empty text, for a RecordRef and for a Record, in the forms 5 arguments,
//     UseFilters false and true. The id is not looked up: the object type and the sign of the id decide.
//   GUM Wide Codes (83676): the bookmark of a Code key value with characters from U+0100 on, in a key of only a Code field, a Guid and a Code[10] field (Guid first) and a Code[10] and a
//     Guid field (Code first). Each character of the Code is written as two bytes, UTF-16 little endian after the upper case conversion of the Code (the umlaut gives C4 00, the
//     y with diaeresis gives 78 01, the A with a macron gives 00 01, the euro sign gives AC 20, the omega gives A9 03, a character outside the basic plane gives its two surrogates).
//   GUM Combined States (83677): page 21 with a record that has a filter and is marked, marked only or temporary (Record from GetTable, RecordRef.Open(.., true), a stored record), on Web,
//     Default and Windows. Neither a mark, nor marked only, nor a temporary table changes a URL: the 5 argument form and UseFilters false give the bookmark, UseFilters true gives the
//     filter text of the filter (and the empty URL part when there is none), exactly as for the same record without the mark.
//   GUM Closed RecordRef (83678): a RecordRef that was never opened and one that was opened and closed, 11 client types, forms 5 arguments, false and true, Page 21 with 'My Company',
//     Page 99999 with another company, Report 6 and Table 18: GetUrl returns the empty text and raises no error (a TryFunction around it returns true); GetLastErrorCode right after it
//     is RecordNotOpened (the error text is 'The record is not open.') and is a leftover, not a failure.
// The blocker it settles: runner pull requests 10675 (object ids) and 10703 (closed RecordRef). BC does not look an object up and does not raise for a closed RecordRef.
// BC versions: 27, 28, 29

table 83670 "GUM Row"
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

table 83671 "GUM GC10"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Guid) { }
        field(2; "Code"; Code[10]) { }
    }

    keys
    {
        key(PK; Id, "Code") { Clustered = true; }
    }
}

table 83672 "GUM CG10"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Id; Guid) { }
    }

    keys
    {
        key(PK; "Code", Id) { Clustered = true; }
    }
}

codeunit 83679 "GUM Helpers"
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

    [TryFunction]
    local procedure TryRow(Form: Integer; Client: ClientType; OT: ObjectType; Id: Integer; var Row: Record "GUM Row"; var R: Text)
    begin
        case Form of
            1:
                R := GetUrl(Client, 'My Company', OT, Id, Row);
            2:
                R := GetUrl(Client, 'My Company', OT, Id, Row, false);
            3:
                R := GetUrl(Client, 'My Company', OT, Id, Row, true);
        end;
    end;

    procedure RefUrl(Form: Integer; Client: ClientType; OT: ObjectType; Id: Integer; var RecRef: RecordRef): Text
    begin
        exit(RefUrlCo(Form, Client, 'My Company', OT, Id, RecRef));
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

    procedure RowUrl(Form: Integer; Client: ClientType; OT: ObjectType; Id: Integer; var Row: Record "GUM Row"): Text
    var
        R: Text;
    begin
        ClearLastError();
        if TryRow(Form, Client, OT, Id, Row, R) then
            exit('ok|' + Rel(R, GetUrl(Client)));
        exit('error|' + GetLastErrorCode() + '|' + GetLastErrorText());
    end;

    procedure Seed()
    var
        Row: Record "GUM Row";
    begin
        Row.DeleteAll();
        Row.Init();
        Row."No." := 'A1';
        Row.Name := 'x';
        Row.Insert();
        Row.Init();
        Row."No." := 'B2';
        Row.Name := 'y';
        Row.Insert();
    end;

    procedure ThreeClients(var Clients: List of [ClientType])
    begin
        Clear(Clients);
        Clients.Add(ClientType::Web);
        Clients.Add(ClientType::Default);
        Clients.Add(ClientType::Windows);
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

    procedure ObjectTypes(var Types: List of [ObjectType])
    begin
        Clear(Types);
        Types.Add(ObjectType::Report);
        Types.Add(ObjectType::Table);
        Types.Add(ObjectType::Codeunit);
        Types.Add(ObjectType::Query);
        Types.Add(ObjectType::XMLport);
        Types.Add(ObjectType::Page);
    end;
}

codeunit 83675 "GUM Missing Ids"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "GUM Helpers";

    local procedure AllTypes(Id: Integer)
    var
        Row: Record "GUM Row";
        RecRef: RecordRef;
        Clients: List of [ClientType];
        Types: List of [ObjectType];
        Client: ClientType;
        OT: ObjectType;
    begin
        H.Seed();
        Row.Get('A1');
        RecRef.GetTable(Row);
        H.ThreeClients(Clients);
        H.ObjectTypes(Types);
        foreach OT in Types do
            foreach Client in Clients do
                Observer.Observe(Format(OT) + ' ' + Format(Client) + ' ' + Format(Id), H.RefUrl(1, Client, OT, Id, RecRef));
    end;

    local procedure Forms(Id: Integer)
    var
        Row: Record "GUM Row";
        RecRef: RecordRef;
        Types: List of [ObjectType];
        OT: ObjectType;
        Form: Integer;
    begin
        H.Seed();
        Row.Get('A1');
        RecRef.GetTable(Row);
        H.ObjectTypes(Types);
        foreach OT in Types do
            for Form := 2 to 3 do
                Observer.Observe(Format(OT) + ' web ' + Format(Id) + ' form' + Format(Form), H.RefUrl(Form, ClientType::Web, OT, Id, RecRef));
    end;

    [Test]
    procedure RefId99999()
    begin
        Clear(Observer);
        AllTypes(99999);
        Observer.Expect('Report Web 99999', 'ok|<empty>');
        Observer.Expect('Report Default 99999', 'ok|<empty>');
        Observer.Expect('Report Windows 99999', 'ok|<empty>');
        Observer.Expect('Table Web 99999', 'ok|<empty>');
        Observer.Expect('Table Default 99999', 'ok|<empty>');
        Observer.Expect('Table Windows 99999', 'ok|<empty>');
        Observer.Expect('Codeunit Web 99999', 'ok|<empty>');
        Observer.Expect('Codeunit Default 99999', 'ok|<empty>');
        Observer.Expect('Codeunit Windows 99999', 'ok|<empty>');
        Observer.Expect('Query Web 99999', 'ok|<empty>');
        Observer.Expect('Query Default 99999', 'ok|<empty>');
        Observer.Expect('Query Windows 99999', 'ok|<empty>');
        Observer.Expect('XmlPort Web 99999', 'ok|<empty>');
        Observer.Expect('XmlPort Default 99999', 'ok|<empty>');
        Observer.Expect('XmlPort Windows 99999', 'ok|<empty>');
        Observer.Expect('Page Web 99999', 'ok|<base>/?company=My<sp>Company&page=99999&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Page Default 99999', 'ok|<base>My<sp>Company/runpage?page=99999&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Page Windows 99999', 'ok|<base>My<sp>Company/runpage?page=99999&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Verify();
    end;

    [Test]
    procedure RefIdMaxInt()
    begin
        Clear(Observer);
        AllTypes(2147483647);
        Observer.Expect('Report Web 2147483647', 'ok|<empty>');
        Observer.Expect('Report Default 2147483647', 'ok|<empty>');
        Observer.Expect('Report Windows 2147483647', 'ok|<empty>');
        Observer.Expect('Table Web 2147483647', 'ok|<empty>');
        Observer.Expect('Table Default 2147483647', 'ok|<empty>');
        Observer.Expect('Table Windows 2147483647', 'ok|<empty>');
        Observer.Expect('Codeunit Web 2147483647', 'ok|<empty>');
        Observer.Expect('Codeunit Default 2147483647', 'ok|<empty>');
        Observer.Expect('Codeunit Windows 2147483647', 'ok|<empty>');
        Observer.Expect('Query Web 2147483647', 'ok|<empty>');
        Observer.Expect('Query Default 2147483647', 'ok|<empty>');
        Observer.Expect('Query Windows 2147483647', 'ok|<empty>');
        Observer.Expect('XmlPort Web 2147483647', 'ok|<empty>');
        Observer.Expect('XmlPort Default 2147483647', 'ok|<empty>');
        Observer.Expect('XmlPort Windows 2147483647', 'ok|<empty>');
        Observer.Expect('Page Web 2147483647', 'ok|<base>/?company=My<sp>Company&page=2147483647&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Page Default 2147483647', 'ok|<base>My<sp>Company/runpage?page=2147483647&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Page Windows 2147483647', 'ok|<base>My<sp>Company/runpage?page=2147483647&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Verify();
    end;

    [Test]
    procedure RefIdMinus5()
    begin
        Clear(Observer);
        AllTypes(-5);
        Observer.Expect('Report Web -5', 'ok|<empty>');
        Observer.Expect('Report Default -5', 'ok|<empty>');
        Observer.Expect('Report Windows -5', 'ok|<empty>');
        Observer.Expect('Table Web -5', 'ok|<empty>');
        Observer.Expect('Table Default -5', 'ok|<empty>');
        Observer.Expect('Table Windows -5', 'ok|<empty>');
        Observer.Expect('Codeunit Web -5', 'ok|<empty>');
        Observer.Expect('Codeunit Default -5', 'ok|<empty>');
        Observer.Expect('Codeunit Windows -5', 'ok|<empty>');
        Observer.Expect('Query Web -5', 'ok|<empty>');
        Observer.Expect('Query Default -5', 'ok|<empty>');
        Observer.Expect('Query Windows -5', 'ok|<empty>');
        Observer.Expect('XmlPort Web -5', 'ok|<empty>');
        Observer.Expect('XmlPort Default -5', 'ok|<empty>');
        Observer.Expect('XmlPort Windows -5', 'ok|<empty>');
        Observer.Expect('Page Web -5', 'ok|<empty>');
        Observer.Expect('Page Default -5', 'ok|<empty>');
        Observer.Expect('Page Windows -5', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure RefFormsId99999()
    begin
        Clear(Observer);
        Forms(99999);
        Observer.Expect('Report web 99999 form2', 'ok|<empty>');
        Observer.Expect('Report web 99999 form3', 'ok|<empty>');
        Observer.Expect('Table web 99999 form2', 'ok|<empty>');
        Observer.Expect('Table web 99999 form3', 'ok|<empty>');
        Observer.Expect('Codeunit web 99999 form2', 'ok|<empty>');
        Observer.Expect('Codeunit web 99999 form3', 'ok|<empty>');
        Observer.Expect('Query web 99999 form2', 'ok|<empty>');
        Observer.Expect('Query web 99999 form3', 'ok|<empty>');
        Observer.Expect('XmlPort web 99999 form2', 'ok|<empty>');
        Observer.Expect('XmlPort web 99999 form3', 'ok|<empty>');
        Observer.Expect('Page web 99999 form2', 'ok|<base>/?company=My<sp>Company&page=99999&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Page web 99999 form3', 'ok|<base>/?company=My<sp>Company&page=99999');
        Observer.Verify();
    end;

    [Test]
    procedure RefFormsIdMinus5()
    begin
        Clear(Observer);
        Forms(-5);
        Observer.Expect('Report web -5 form2', 'ok|<empty>');
        Observer.Expect('Report web -5 form3', 'ok|<empty>');
        Observer.Expect('Table web -5 form2', 'ok|<empty>');
        Observer.Expect('Table web -5 form3', 'ok|<empty>');
        Observer.Expect('Codeunit web -5 form2', 'ok|<empty>');
        Observer.Expect('Codeunit web -5 form3', 'ok|<empty>');
        Observer.Expect('Query web -5 form2', 'ok|<empty>');
        Observer.Expect('Query web -5 form3', 'ok|<empty>');
        Observer.Expect('XmlPort web -5 form2', 'ok|<empty>');
        Observer.Expect('XmlPort web -5 form3', 'ok|<empty>');
        Observer.Expect('Page web -5 form2', 'ok|<empty>');
        Observer.Expect('Page web -5 form3', 'ok|<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure RecordId99999()
    var
        Row: Record "GUM Row";
        Clients: List of [ClientType];
        Types: List of [ObjectType];
        Client: ClientType;
        OT: ObjectType;
    begin
        Clear(Observer);
        H.Seed();
        Row.Get('A1');
        H.ThreeClients(Clients);
        H.ObjectTypes(Types);
        foreach OT in Types do
            foreach Client in Clients do
                Observer.Observe(Format(OT) + ' ' + Format(Client) + ' rec', H.RowUrl(1, Client, OT, 99999, Row));
        Observer.Expect('Report Web rec', 'ok|<empty>');
        Observer.Expect('Report Default rec', 'ok|<empty>');
        Observer.Expect('Report Windows rec', 'ok|<empty>');
        Observer.Expect('Table Web rec', 'ok|<empty>');
        Observer.Expect('Table Default rec', 'ok|<empty>');
        Observer.Expect('Table Windows rec', 'ok|<empty>');
        Observer.Expect('Codeunit Web rec', 'ok|<empty>');
        Observer.Expect('Codeunit Default rec', 'ok|<empty>');
        Observer.Expect('Codeunit Windows rec', 'ok|<empty>');
        Observer.Expect('Query Web rec', 'ok|<empty>');
        Observer.Expect('Query Default rec', 'ok|<empty>');
        Observer.Expect('Query Windows rec', 'ok|<empty>');
        Observer.Expect('XmlPort Web rec', 'ok|<empty>');
        Observer.Expect('XmlPort Default rec', 'ok|<empty>');
        Observer.Expect('XmlPort Windows rec', 'ok|<empty>');
        Observer.Expect('Page Web rec', 'ok|<base>/?company=My<sp>Company&page=99999&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Page Default rec', 'ok|<base>My<sp>Company/runpage?page=99999&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Page Windows rec', 'ok|<base>My<sp>Company/runpage?page=99999&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Verify();
    end;

    [Test]
    procedure RecordFormsId99999()
    var
        Row: Record "GUM Row";
        Types: List of [ObjectType];
        OT: ObjectType;
        Form: Integer;
    begin
        Clear(Observer);
        H.Seed();
        Row.Get('A1');
        H.ObjectTypes(Types);
        foreach OT in Types do
            for Form := 2 to 3 do
                Observer.Observe(Format(OT) + ' web rec form' + Format(Form), H.RowUrl(Form, ClientType::Web, OT, 99999, Row));
        Observer.Expect('Report web rec form2', 'ok|<empty>');
        Observer.Expect('Report web rec form3', 'ok|<empty>');
        Observer.Expect('Table web rec form2', 'ok|<empty>');
        Observer.Expect('Table web rec form3', 'ok|<empty>');
        Observer.Expect('Codeunit web rec form2', 'ok|<empty>');
        Observer.Expect('Codeunit web rec form3', 'ok|<empty>');
        Observer.Expect('Query web rec form2', 'ok|<empty>');
        Observer.Expect('Query web rec form3', 'ok|<empty>');
        Observer.Expect('XmlPort web rec form2', 'ok|<empty>');
        Observer.Expect('XmlPort web rec form3', 'ok|<empty>');
        Observer.Expect('Page web rec form2', 'ok|<base>/?company=My<sp>Company&page=99999&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('Page web rec form3', 'ok|<base>/?company=My<sp>Company&page=99999');
        Observer.Verify();
    end;
}

codeunit 83676 "GUM Wide Codes"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "GUM Helpers";

    local procedure RowCode(Name: Text; Value: Text)
    var
        Row: Record "GUM Row";
    begin
        Row."No." := CopyStr(Value, 1, MaxStrLen(Row."No."));
        Observer.Observe(Name, H.RowUrl(1, ClientType::Web, ObjectType::Page, 21, Row));
    end;

    local procedure GuidFirst(Name: Text; Value: Text)
    var
        Gc: Record "GUM GC10";
        RecRef: RecordRef;
    begin
        Evaluate(Gc.Id, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
        Gc."Code" := CopyStr(Value, 1, MaxStrLen(Gc."Code"));
        RecRef.GetTable(Gc);
        Observer.Observe(Name, H.RefUrl(1, ClientType::Web, ObjectType::Page, 21, RecRef));
    end;

    local procedure CodeFirst(Name: Text; Value: Text)
    var
        Cg: Record "GUM CG10";
        RecRef: RecordRef;
    begin
        Evaluate(Cg.Id, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
        Cg."Code" := CopyStr(Value, 1, MaxStrLen(Cg."Code"));
        RecRef.GetTable(Cg);
        Observer.Observe(Name, H.RefUrl(1, ClientType::Web, ObjectType::Page, 21, RecRef));
    end;

    [Test]
    procedure WideCodeOnlyKey()
    begin
        Clear(Observer);
        RowCode('ascii A1', 'A1');
        RowCode('umlaut A1', 'Ä1');
        RowCode('latin1 ydieresis', 'ÿ1');
        RowCode('u0100 A macron', 'Ā1');
        RowCode('euro', 'A€1');
        RowCode('omega', 'AΩ');
        RowCode('emoji', 'A😀');
        Observer.Expect('ascii A1', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('umlaut A1', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3b1kYBAAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('latin1 ydieresis', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3b1kYBAAJ7%2f3gBMQ%3d%3d');
        Observer.Expect('u0100 A macron', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3b1kYBAAJ7%2fwABMQ%3d%3d');
        Observer.Expect('euro', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=17%3b1kYBAAJ7%2f0EArCAx');
        Observer.Expect('omega', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3b1kYBAAJ7%2f0EAqQM%3d');
        Observer.Expect('emoji', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=17%3b1kYBAAJ7%2f0EAPdgA3g%3d%3d');
        Observer.Verify();
    end;

    [Test]
    procedure WideCodeGuidFirst()
    begin
        Clear(Observer);
        GuidFirst('ascii A1', 'A1');
        GuidFirst('umlaut O', 'Ö1');
        GuidFirst('sharp s', 'ß1');
        GuidFirst('latin1 ydieresis', 'ÿ1');
        GuidFirst('u0100 A macron', 'Ā1');
        GuidFirst('euro', 'A€1');
        GuidFirst('omega', 'AΩ');
        GuidFirst('emoji', 'A😀');
        Observer.Expect('ascii A1', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3b10YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('umlaut O', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3b10YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f9YAMQ%3d%3d');
        Observer.Expect('sharp s', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3b10YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f98AMQ%3d%3d');
        Observer.Expect('latin1 ydieresis', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3b10YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f3gBMQ%3d%3d');
        Observer.Expect('u0100 A macron', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3b10YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2fwABMQ%3d%3d');
        Observer.Expect('euro', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3b10YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EArCAx');
        Observer.Expect('omega', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3b10YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAqQM%3d');
        Observer.Expect('emoji', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3b10YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAPdgA3g%3d%3d');
        Observer.Verify();
    end;

    [Test]
    procedure WideCodeCodeFirst()
    begin
        Clear(Observer);
        CodeFirst('ascii A1', 'A1');
        CodeFirst('umlaut O', 'Ö1');
        CodeFirst('latin1 ydieresis', 'ÿ1');
        CodeFirst('u0100 A macron', 'Ā1');
        CodeFirst('euro', 'A€1');
        CodeFirst('omega', 'AΩ');
        CodeFirst('emoji', 'A😀');
        Observer.Expect('ascii A1', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3b2EYBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('umlaut O', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3b2EYBAAJ7%2f9YAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('latin1 ydieresis', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3b2EYBAAJ7%2f3gBMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('u0100 A macron', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3b2EYBAAJ7%2fwABMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('euro', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3b2EYBAAJ7%2f0EArCAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('omega', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3b2EYBAAJ7%2f0EAqQMAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('emoji', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3b2EYBAAJ7%2f0EAPdgA3gAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Verify();
    end;
}

codeunit 83677 "GUM Combined States"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "GUM Helpers";

    local procedure Forms(State: Text; Client: ClientType; var Row: Record "GUM Row")
    var
        Form: Integer;
    begin
        for Form := 1 to 3 do
            Observer.Observe(State + ' ' + Format(Client) + ' form' + Format(Form), H.RowUrl(Form, Client, ObjectType::Page, 21, Row));
    end;

    local procedure RefForms(State: Text; Client: ClientType; var RecRef: RecordRef)
    var
        Form: Integer;
    begin
        for Form := 1 to 3 do
            Observer.Observe(State + ' ' + Format(Client) + ' form' + Format(Form), H.RefUrl(Form, Client, ObjectType::Page, 21, RecRef));
    end;

    local procedure RecTemp(Client: ClientType)
    var
        Tmp: Record "GUM Row" temporary;
    begin
        H.Seed();
        Tmp."No." := 'A1';
        Tmp.Name := 'x';
        Tmp.Insert();
        Tmp."No." := 'B2';
        Tmp.Name := 'y';
        Tmp.Insert();
        Tmp.SetRange(Name, 'x');
        Tmp.FindFirst();
        Forms('temp filtered name', Client, Tmp);
        Tmp.Mark(true);
        Forms('temp filtered marked', Client, Tmp);
        Tmp.MarkedOnly(true);
        Forms('temp filtered markedonly', Client, Tmp);
        Tmp.Reset();
        Tmp.SetRange("No.", 'A1');
        Tmp.FindFirst();
        Forms('temp filtered pk', Client, Tmp);
        Tmp.Reset();
        Tmp.FindFirst();
        Tmp.Mark(true);
        Tmp.MarkedOnly(true);
        Forms('temp markedonly nofilter', Client, Tmp);
    end;

    local procedure RecStored(Client: ClientType)
    var
        Row: Record "GUM Row";
    begin
        H.Seed();
        Row.SetRange(Name, 'x');
        Row.FindFirst();
        Forms('stored filtered name', Client, Row);
        Row.Mark(true);
        Forms('stored filtered marked', Client, Row);
        Row.MarkedOnly(true);
        Forms('stored filtered markedonly', Client, Row);
        Row.Reset();
        Row.SetRange("No.", 'A1');
        Row.FindFirst();
        Forms('stored filtered pk', Client, Row);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Forms('stored filtered pk markedonly', Client, Row);
    end;

    local procedure RefTemp(Client: ClientType)
    var
        Tmp: Record "GUM Row" temporary;
        RecRef: RecordRef;
        Open: RecordRef;
    begin
        H.Seed();
        Tmp."No." := 'A1';
        Tmp.Name := 'x';
        Tmp.Insert();
        Tmp.SetRange(Name, 'x');
        Tmp.FindFirst();
        RecRef.GetTable(Tmp);
        RefForms('temp getTable filtered', Client, RecRef);
        RecRef.Mark(true);
        RecRef.MarkedOnly(true);
        RefForms('temp getTable markedonly', Client, RecRef);
        Open.Open(83670, true);
        Open.Field(1).Value := 'A1';
        Open.Field(2).Value := 'x';
        Open.Insert();
        Open.Field(2).SetRange('x');
        Open.FindFirst();
        RefForms('opentemp filtered', Client, Open);
        Open.Mark(true);
        RefForms('opentemp filtered marked', Client, Open);
        Open.MarkedOnly(true);
        RefForms('opentemp filtered markedonly', Client, Open);
    end;

    local procedure RefStored(Client: ClientType)
    var
        Row: Record "GUM Row";
        RecRef: RecordRef;
    begin
        H.Seed();
        Row.SetRange(Name, 'x');
        Row.FindFirst();
        RecRef.GetTable(Row);
        RefForms('stored filtered', Client, RecRef);
        RecRef.Mark(true);
        RefForms('stored filtered marked', Client, RecRef);
        RecRef.MarkedOnly(true);
        RefForms('stored filtered markedonly', Client, RecRef);
    end;

    [Test]
    procedure RecTempWeb()
    begin
        Clear(Observer);
        RecTemp(ClientType::Web);
        Observer.Expect('temp filtered name Web form1', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('temp filtered name Web form2', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('temp filtered name Web form3', 'ok|<base>/?company=My<sp>Company&page=21&filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Expect('temp filtered marked Web form1', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('temp filtered marked Web form2', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('temp filtered marked Web form3', 'ok|<base>/?company=My<sp>Company&page=21&filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Expect('temp filtered markedonly Web form1', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('temp filtered markedonly Web form2', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('temp filtered markedonly Web form3', 'ok|<base>/?company=My<sp>Company&page=21&filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Expect('temp filtered pk Web form1', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('temp filtered pk Web form2', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('temp filtered pk Web form3', 'ok|<base>/?company=My<sp>Company&page=21&filter=%27No.%27<sp>IS<sp>%27A1%27');
        Observer.Expect('temp markedonly nofilter Web form1', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('temp markedonly nofilter Web form2', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('temp markedonly nofilter Web form3', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure RecTempDefault()
    begin
        Clear(Observer);
        RecTemp(ClientType::Default);
        Observer.Expect('temp filtered name Default form1', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('temp filtered name Default form2', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('temp filtered name Default form3', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Expect('temp filtered marked Default form1', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('temp filtered marked Default form2', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('temp filtered marked Default form3', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Expect('temp filtered markedonly Default form1', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('temp filtered markedonly Default form2', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('temp filtered markedonly Default form3', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Expect('temp filtered pk Default form1', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('temp filtered pk Default form2', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('temp filtered pk Default form3', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27No.%27<sp>IS<sp>%27A1%27');
        Observer.Expect('temp markedonly nofilter Default form1', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('temp markedonly nofilter Default form2', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('temp markedonly nofilter Default form3', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure RecTempWindows()
    begin
        Clear(Observer);
        RecTemp(ClientType::Windows);
        Observer.Expect('temp filtered name Windows form1', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('temp filtered name Windows form2', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('temp filtered name Windows form3', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Expect('temp filtered marked Windows form1', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('temp filtered marked Windows form2', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('temp filtered marked Windows form3', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Expect('temp filtered markedonly Windows form1', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('temp filtered markedonly Windows form2', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('temp filtered markedonly Windows form3', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Expect('temp filtered pk Windows form1', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('temp filtered pk Windows form2', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('temp filtered pk Windows form3', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27No.%27<sp>IS<sp>%27A1%27');
        Observer.Expect('temp markedonly nofilter Windows form1', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('temp markedonly nofilter Windows form2', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('temp markedonly nofilter Windows form3', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure RecStoredWeb()
    begin
        Clear(Observer);
        RecStored(ClientType::Web);
        Observer.Expect('stored filtered name Web form1', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered name Web form2', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered name Web form3', 'ok|<base>/?company=My<sp>Company&page=21&filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Expect('stored filtered marked Web form1', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered marked Web form2', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered marked Web form3', 'ok|<base>/?company=My<sp>Company&page=21&filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Expect('stored filtered markedonly Web form1', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered markedonly Web form2', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered markedonly Web form3', 'ok|<base>/?company=My<sp>Company&page=21&filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Expect('stored filtered pk Web form1', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered pk Web form2', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered pk Web form3', 'ok|<base>/?company=My<sp>Company&page=21&filter=%27No.%27<sp>IS<sp>%27A1%27');
        Observer.Expect('stored filtered pk markedonly Web form1', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered pk markedonly Web form2', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered pk markedonly Web form3', 'ok|<base>/?company=My<sp>Company&page=21&filter=%27No.%27<sp>IS<sp>%27A1%27');
        Observer.Verify();
    end;

    [Test]
    procedure RecStoredDefault()
    begin
        Clear(Observer);
        RecStored(ClientType::Default);
        Observer.Expect('stored filtered name Default form1', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered name Default form2', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered name Default form3', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Expect('stored filtered marked Default form1', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered marked Default form2', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered marked Default form3', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Expect('stored filtered markedonly Default form1', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered markedonly Default form2', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered markedonly Default form3', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Expect('stored filtered pk Default form1', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered pk Default form2', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered pk Default form3', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27No.%27<sp>IS<sp>%27A1%27');
        Observer.Expect('stored filtered pk markedonly Default form1', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered pk markedonly Default form2', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered pk markedonly Default form3', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27No.%27<sp>IS<sp>%27A1%27');
        Observer.Verify();
    end;

    [Test]
    procedure RecStoredWindows()
    begin
        Clear(Observer);
        RecStored(ClientType::Windows);
        Observer.Expect('stored filtered name Windows form1', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered name Windows form2', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered name Windows form3', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Expect('stored filtered marked Windows form1', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered marked Windows form2', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered marked Windows form3', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Expect('stored filtered markedonly Windows form1', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered markedonly Windows form2', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered markedonly Windows form3', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Expect('stored filtered pk Windows form1', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered pk Windows form2', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered pk Windows form3', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27No.%27<sp>IS<sp>%27A1%27');
        Observer.Expect('stored filtered pk markedonly Windows form1', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered pk markedonly Windows form2', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered pk markedonly Windows form3', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27No.%27<sp>IS<sp>%27A1%27');
        Observer.Verify();
    end;

    [Test]
    procedure RefTempWeb()
    begin
        Clear(Observer);
        RefTemp(ClientType::Web);
        Observer.Expect('temp getTable filtered Web form1', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('temp getTable filtered Web form2', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('temp getTable filtered Web form3', 'ok|<base>/?company=My<sp>Company&page=21&filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Expect('temp getTable markedonly Web form1', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('temp getTable markedonly Web form2', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('temp getTable markedonly Web form3', 'ok|<base>/?company=My<sp>Company&page=21&filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Expect('opentemp filtered Web form1', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('opentemp filtered Web form2', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('opentemp filtered Web form3', 'ok|<base>/?company=My<sp>Company&page=21&filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Expect('opentemp filtered marked Web form1', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('opentemp filtered marked Web form2', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('opentemp filtered marked Web form3', 'ok|<base>/?company=My<sp>Company&page=21&filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Expect('opentemp filtered markedonly Web form1', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('opentemp filtered markedonly Web form2', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('opentemp filtered markedonly Web form3', 'ok|<base>/?company=My<sp>Company&page=21&filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Verify();
    end;

    [Test]
    procedure RefTempDefault()
    begin
        Clear(Observer);
        RefTemp(ClientType::Default);
        Observer.Expect('temp getTable filtered Default form1', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('temp getTable filtered Default form2', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('temp getTable filtered Default form3', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Expect('temp getTable markedonly Default form1', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('temp getTable markedonly Default form2', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('temp getTable markedonly Default form3', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Expect('opentemp filtered Default form1', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('opentemp filtered Default form2', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('opentemp filtered Default form3', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Expect('opentemp filtered marked Default form1', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('opentemp filtered marked Default form2', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('opentemp filtered marked Default form3', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Expect('opentemp filtered markedonly Default form1', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('opentemp filtered markedonly Default form2', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('opentemp filtered markedonly Default form3', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Verify();
    end;

    [Test]
    procedure RefTempWindows()
    begin
        Clear(Observer);
        RefTemp(ClientType::Windows);
        Observer.Expect('temp getTable filtered Windows form1', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('temp getTable filtered Windows form2', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('temp getTable filtered Windows form3', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Expect('temp getTable markedonly Windows form1', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('temp getTable markedonly Windows form2', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('temp getTable markedonly Windows form3', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Expect('opentemp filtered Windows form1', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('opentemp filtered Windows form2', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('opentemp filtered Windows form3', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Expect('opentemp filtered marked Windows form1', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('opentemp filtered marked Windows form2', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('opentemp filtered marked Windows form3', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Expect('opentemp filtered markedonly Windows form1', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('opentemp filtered markedonly Windows form2', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('opentemp filtered markedonly Windows form3', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Verify();
    end;

    [Test]
    procedure RefStoredWeb()
    begin
        Clear(Observer);
        RefStored(ClientType::Web);
        Observer.Expect('stored filtered Web form1', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered Web form2', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered Web form3', 'ok|<base>/?company=My<sp>Company&page=21&filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Expect('stored filtered marked Web form1', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered marked Web form2', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered marked Web form3', 'ok|<base>/?company=My<sp>Company&page=21&filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Expect('stored filtered markedonly Web form1', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered markedonly Web form2', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered markedonly Web form3', 'ok|<base>/?company=My<sp>Company&page=21&filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Verify();
    end;

    [Test]
    procedure RefStoredDefault()
    begin
        Clear(Observer);
        RefStored(ClientType::Default);
        Observer.Expect('stored filtered Default form1', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered Default form2', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered Default form3', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Expect('stored filtered marked Default form1', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered marked Default form2', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered marked Default form3', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Expect('stored filtered markedonly Default form1', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered markedonly Default form2', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered markedonly Default form3', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Verify();
    end;

    [Test]
    procedure RefStoredWindows()
    begin
        Clear(Observer);
        RefStored(ClientType::Windows);
        Observer.Expect('stored filtered Windows form1', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered Windows form2', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered Windows form3', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Expect('stored filtered marked Windows form1', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered marked Windows form2', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered marked Windows form3', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Expect('stored filtered markedonly Windows form1', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered markedonly Windows form2', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=15%3b1kYBAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('stored filtered markedonly Windows form3', 'ok|<base>My<sp>Company/runpage?page=21&$filter=%27Name%27<sp>IS<sp>%27x%27');
        Observer.Verify();
    end;
}

codeunit 83678 "GUM Closed RecordRef"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "GUM Helpers";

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
